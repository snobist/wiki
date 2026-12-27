#!/usr/bin/env bash
# Nightly backup of the databases on the OCI box. Runs there from ubuntu's crontab as ~/bin/stillcasting-backup.sh;
# this copy lives in Alex's wiki (bin/). Data is on /data (sdb), the backups are on the system disk (sda).
# A backup is a folder ~/backups/YYYY-MM-DD_HHMM; it only gets that name once every file in it was checked.
# Restore: see wiki, projects/stillcasting/backups.md
set -euo pipefail
umask 077
DIR=${BACKUP_DIR:-$HOME/backups}; KEEP=7; MIN_FREE_MB=6000
PG=${BACKUP_PG:-stillcasting-postgres-1}
LOG=$DIR/backup.log
mkdir -p "$DIR"
exec 9>"$DIR/.lock"; flock -n 9 || { echo "$(date '+%F %T') another backup is running" >> "$LOG"; exit 0; }
TMP=$DIR/.partial; STEP=start

alert() {  # Telegram message from the bot to Alex; the token stays inside the bot's container
  docker exec -i stillsocial python - "$1" >/dev/null 2>&1 <<'P' || echo "$(date '+%F %T') could not send the alert" >> "$LOG"
import os, sys, urllib.parse, urllib.request
data = urllib.parse.urlencode({"chat_id": os.environ["SOCIAL_TELEGRAM_CHAT_ID"], "text": sys.argv[1]}).encode()
urllib.request.urlopen(f"https://api.telegram.org/bot{os.environ['SOCIAL_TELEGRAM_TOKEN']}/sendMessage", data, timeout=20)
P
}
finish() {
  rc=$?
  [ $rc -eq 0 ] && return
  rm -rf "$TMP"
  echo "$(date '+%F %T') FAILED at: $STEP" >> "$LOG"
  alert "⚠️ StillCasting nightly backup failed at: $STEP. Older backups are untouched. Log: ~/backups/backup.log"
}
trap finish EXIT

STEP="free space on the system disk"
[ "$(df -m --output=avail "$DIR" | tail -1)" -ge "$MIN_FREE_MB" ]
rm -rf "$TMP"; mkdir "$TMP"; START=$(date +%s)

STEP="StillCasting database"
nice -n 10 docker exec "$PG" pg_dump -U postgres -Fc -Z6 stillcasting </dev/null > "$TMP/stillcasting.dump"
STEP="reading the StillCasting backup"
docker exec -i "$PG" pg_restore -f /dev/null < "$TMP/stillcasting.dump"   # unpacks every row, writes nothing
[ "$(stat -c %s "$TMP/stillcasting.dump")" -gt 100000000 ]

sqlite_copy() {  # container, path inside it, file name
  STEP="$3"
  docker exec -i "$1" python - "$2" > "$TMP/$3" <<'P'
import os, sqlite3, sys, tempfile
fd, tmp = tempfile.mkstemp(); os.close(fd)
try:
    src, dst = sqlite3.connect(sys.argv[1]), sqlite3.connect(tmp)
    src.backup(dst); src.close()
    assert dst.execute("pragma integrity_check").fetchone()[0] == "ok"
    dst.close()
    sys.stdout.buffer.write(open(tmp, "rb").read())
finally:
    os.remove(tmp)
P
  python3 -c 'import sqlite3,sys; c=sqlite3.connect(sys.argv[1]); assert c.execute("pragma integrity_check").fetchone()[0]=="ok"; assert c.execute("select count(*) from sqlite_master").fetchone()[0]>0' "$TMP/$3"
  gzip "$TMP/$3"
}
sqlite_copy stillcasting-foodfit-sync-1 /data/foodfit.sqlite foodfit.sqlite
sqlite_copy stillsocial /app/data/social.db social.db

STEP="saving"
sync
mv "$TMP" "$DIR/$(date +%F_%H%M)"
# Only after a good backup: drop all but the newest $KEEP
find "$DIR" -mindepth 1 -maxdepth 1 -type d -name '20??-??-??_????' | sort -r | tail -n +$((KEEP + 1)) | while read -r old; do rm -rf -- "$old"; done
echo "$(date '+%F %T') ok $(du -sh "$(find "$DIR" -mindepth 1 -maxdepth 1 -type d -name '20*' | sort | tail -1)" | cut -f1) in $(($(date +%s) - START)) s" >> "$LOG"
