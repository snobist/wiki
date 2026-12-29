# Backups

`Last-verified: 2026-12-27` (restored into a temporary database, row counts equal)

- **What:** every night at 01:50 Warsaw time, `~/bin/stillcasting-backup.sh` on the OCI box (ubuntu's crontab; copy in this wiki: `bin/stillcasting-backup.sh`).
  Databases: StillCasting (`stillcasting.dump`, pg_dump custom format), FoodFit (`foodfit.sqlite.gz`), Threads bot (`social.db.gz`). ~390 MB, ~1 min.
- **Where:** `~/backups/YYYY-MM-DD_HHMM` on the system disk (`sda`); the data itself is on `sdb`. Newest 7 are kept; old ones go only after a good new one. Log: `~/backups/backup.log`.
- **Failure:** Telegram message from @stillcasting_bot to Alex. If the bot or cron itself is down there is no message, so the growth run checks the age of the newest folder.
- **Whole disks (since 2026-12-29):** OCI policy `weekly-keep-2` on both volumes: Sunday 04:00, incremental, kept 13 days, so at most 2 per disk. First ones made by hand on 2026-12-29 (data 62 GB, boot 26 GB) with a 4-day retention.
  Free limit is 5 backups in all (4 + the empty `StillCastinBackup` of 2026-06-03). **Check after 2 January that both `*-manual-2026-12-29` are gone** (Oracle showed no expiry date); if not, delete them before Sunday 10 January, when the count would pass 5. Check the cost page too.
- **Not covered:** losing the Oracle account; redis.

## Restore StillCasting (about 4 min)
Into a new database first, never over the live one:
```
B=~/backups/<folder>; P=stillcasting-postgres-1
docker exec $P createdb -U postgres stillcasting_restored
docker exec -i $P pg_restore -U postgres -d stillcasting_restored --exit-on-error < $B/stillcasting.dump
```
Check it, then stop backend, workers and beat and swap the names with `ALTER DATABASE … RENAME TO …`.
SQLite files: stop the container, `gunzip -k`, replace the file (and remove its `-wal`/`-shm`), start the container.
