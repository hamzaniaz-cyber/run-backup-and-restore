#!/usr/bin/env bash
# Copy the live database to the lab machine, compress, hash, log.
source "$(dirname "$0")/common.sh"
stamp="$(date +%Y%m%d-%H%M%S)"
archive="$BACKUP_DIR/sungrid-$stamp.db.gz"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

fail() { echo "$(date '+%F %T') FAILED $*" >> "$ROOT/logs/backup.log"; die "$*"; }

[ ! -e "$archive" ] || fail "archive already exists, wait one second"
ssh "$REMOTE" "test -s '$LIVE_DB' && test ! -e '$LIVE_DB-wal' && test ! -e '$LIVE_DB-journal'" \
    || fail "database missing, in use, or SSH failed"
before="$(remote_hash)" || fail "cannot hash live database"
scp -q "$REMOTE:$LIVE_DB" "$tmp/copy.db" || fail "copy failed"
db_hash="$(sha256sum "$tmp/copy.db" | cut -d' ' -f1)"
[ "$db_hash" = "$before" ] || fail "copy does not match live database"
[ "$(sqlite3 "$tmp/copy.db" 'PRAGMA integrity_check;')" = "ok" ] || fail "integrity check failed"

gzip -c "$tmp/copy.db" > "$archive" || fail "compression failed"
arch_hash="$(sha256sum "$archive" | cut -d' ' -f1)"
(cd "$BACKUP_DIR" && sha256sum "$(basename "$archive")" > "$(basename "$archive").sha256")

echo "$(date '+%F %T') OK archive=$(basename "$archive") sha256=$arch_hash db_sha256=$db_hash" \
    | tee -a "$ROOT/logs/backup.log"
