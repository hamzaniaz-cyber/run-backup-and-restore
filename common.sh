# Shared settings and helpers (loaded by the other scripts)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT/config.sh"
REMOTE="$FIELD_USER@$FIELD_IP"
mkdir -p "$ROOT/logs" "$BACKUP_DIR"

die() { echo "ERROR: $*" >&2; exit 1; }

remote_hash() {
    local out
    out="$(ssh "$REMOTE" "sha256sum '$LIVE_DB'")" || return 1
    echo "${out%% *}"
}

# Prints "table=rows" for every table in a local database file
row_counts() {
    local t n tables
    tables="$(sqlite3 "$1" "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name;")"
    [ -n "$tables" ] || die "no tables found in $1"
    for t in $tables; do
        n="$(sqlite3 "$1" "SELECT COUNT(*) FROM \"$t\";")"
        echo "$t=$n"
    done
}
