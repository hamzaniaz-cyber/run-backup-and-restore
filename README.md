# SunGrid Solar: Backup and Restore Proof (Task 3)

Scripts run on the **lab machine**. The live SQLite database is on the **field server**;
backups are stored on the lab machine (the second location) over the host-only network.

| File | Purpose |
|---|---|
| `config.sh` | Username, IP and paths |
| `common.sh` | Shared helper functions |
| `backup.sh` | Copy, verify, gzip, SHA-256, dated log line |
| `restore_test.sh` | Delete the live database, restore the newest backup, compare |
| `make_sample_db.sh` | Optional sample data, never overwrites |
| `logs/backup.log` | Created by `backup.sh` |
| `logs/restore-test.log` | Created by `restore_test.sh` |

## Run
Needs `sqlite3`, `ssh`, `scp`, `gzip` on the lab machine; SSH server and `sha256sum` on the field server.

    bash backup.sh
    bash backup.sh
    bash restore_test.sh

## Notes
- The backup stops if a `-wal` or `-journal` file exists, so a database in use is not copied.
- The restore test deletes nothing unless the newest backup matches the live database.
