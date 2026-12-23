# SunGrid Solar: Task 3 requirements

**Due:** Thursday 24 December 2026

## Goal
Back up the SunGrid SQLite database from the field server to a second lab location, then prove that a deleted live database can be fully restored.

## Setup
- Two lab machines on a host-only network
- **Lab machine:** runs the scripts and stores the backups
- **Field server:** holds the live database
- Tools: Bash, SSH and SCP, gzip or tar, sha256sum, SQLite CLI, Git and GitHub

## Backup script
- [ ] Copies the database and checks its SHA-256 hash against the live file
- [ ] Runs an SQLite integrity check, then compresses the copy
- [ ] Records the archive name and hash in a dated log line
- [ ] Stops with a clear error message if the database file is missing
- [ ] Runs without errors, twice

## Restore test
- [ ] Verifies the newest backup
- [ ] Records row counts and hash of the live database before deleting it
- [ ] Deletes the live database and confirms it is gone
- [ ] Restores it from the newest backup
- [ ] Row counts and hash match the values from before deletion

## Evidence (from a real run, not edited)
- [ ] `logs/backup.log` committed
- [ ] `logs/restore-test.log` committed, showing the whole test and its result

## Submission
- [ ] Public GitHub repository for this task, with a README
- [ ] Note of at least 60 characters: what you did, what was hard, what you left out
- [ ] Repository link submitted on the portal

**Good practice (will not send the work back):** at least 3 commits on at least 2 different days.
