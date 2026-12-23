#!/usr/bin/env bash
# ONLY if you have no SunGrid database yet. Never overwrites an existing one.
source "$(dirname "$0")/common.sh"
ssh "$REMOTE" "test ! -e '$LIVE_DB'" || die "a database already exists (or SSH failed). Nothing changed."
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
sqlite3 "$tmp/s.db" <<'SQL'
CREATE TABLE sites(id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE readings(id INTEGER PRIMARY KEY, site_id INTEGER, kwh REAL, read_at TEXT);
INSERT INTO sites(name) VALUES ('Site A'),('Site B'),('Site C');
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i<200)
INSERT INTO readings(site_id,kwh,read_at)
SELECT (i%3)+1, (i%50)+0.5, datetime('2026-12-01','+'||i||' hours') FROM n;
SQL
ssh "$REMOTE" "mkdir -p \"\$(dirname '$LIVE_DB')\""
scp -q "$tmp/s.db" "$REMOTE:$LIVE_DB"
echo "Sample database created at $REMOTE:$LIVE_DB"
