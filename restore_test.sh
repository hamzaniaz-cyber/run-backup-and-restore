#!/usr/bin/env bash
# Delete the live database, restore the newest backup, compare.
source "$(dirname "$0")/common.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
LOG="$ROOT/logs/restore-test.log"
say() { echo "$(date '+%F %T') $*" | tee -a "$LOG"; }
stop() { say "RESULT: FAIL - $*"; exit 1; }

echo "This will DELETE $REMOTE:$LIVE_DB"
read -r -p "Type DELETE to continue: " answer
[ "$answer" = "DELETE" ] || die "cancelled, nothing changed"

say "===== RESTORE TEST on $REMOTE:$LIVE_DB ====="
newest="$(ls -1 "$BACKUP_DIR"/sungrid-*.db.gz 2>/dev/null | sort | tail -n 1)" || stop "no backup found"
say "Newest backup: $(basename "$newest")"
(cd "$BACKUP_DIR" && sha256sum -c "$(basename "$newest").sha256") 2>&1 | tee -a "$LOG" || stop "archive hash mismatch"
gunzip -c "$newest" > "$tmp/restore.db" || stop "cannot decompress"

pre_hash="$(remote_hash)" || stop "cannot read live database"
scp -q "$REMOTE:$LIVE_DB" "$tmp/pre.db" || stop "cannot copy live database"
pre_rows="$(row_counts "$tmp/pre.db")"
say "BEFORE sha256=$pre_hash"
say "BEFORE rows: $(echo $pre_rows)"
[ "$(sha256sum "$tmp/restore.db" | cut -d' ' -f1)" = "$pre_hash" ] \
    || stop "newest backup differs from live database, run backup.sh again (nothing deleted)"

ssh "$REMOTE" "rm '$LIVE_DB'" || stop "delete failed"
ssh "$REMOTE" "test ! -e '$LIVE_DB'" || stop "file still exists"
say "DELETED: live database. Proof:"
ssh "$REMOTE" "ls -l '$LIVE_DB'" 2>&1 | tee -a "$LOG" || true

scp -q "$tmp/restore.db" "$REMOTE:$LIVE_DB" || stop "restore copy failed. Backup is safe at $newest"
say "RESTORED from $(basename "$newest")"
post_hash="$(remote_hash)" || stop "cannot read restored database"
scp -q "$REMOTE:$LIVE_DB" "$tmp/post.db" || stop "cannot copy restored database"
post_rows="$(row_counts "$tmp/post.db")"
say "AFTER  sha256=$post_hash"
say "AFTER  rows: $(echo $post_rows)"

[ "$pre_hash" = "$post_hash" ] || stop "hashes differ"
[ "$pre_rows" = "$post_rows" ] || stop "row counts differ"
say "RESULT: PASS - hash and row counts match"
