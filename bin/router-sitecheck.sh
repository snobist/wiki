#!/bin/sh
# Outside check of stillcasting.app, run every 5 minutes by cron on the home router (RT-BE92U, Merlin).
# Installed as /jffs/scripts/sitecheck.sh; the master copy is ~/Documents/wiki/bin/router-sitecheck.sh.
#   sitecheck.sh            one run: alert on Telegram after two failed runs in a row, again every hour,
#                           and once when everything is back
#   sitecheck.sh --status   check now and print the result; sends nothing, changes no state
#   sitecheck.sh --test     send a test message
# Reads TG_TOKEN and TG_CHAT from /jffs/configs/sitecheck.env (mode 600). Changes nothing on the site.

CONF=/jffs/configs/sitecheck.env
STATE=/tmp/sitecheck
BASE=https://stillcasting.app
ALERT_AFTER=2      # failed runs in a row before the first message (a deploy restart lasts about a minute)
REMIND_EVERY=12    # runs between reminders: 12 x 5 minutes = 1 hour

# name|path|text the answer must contain
CHECKS='homepage|/|Legends Still With Us
homepage birthdays block|/api/homepage/milestone-birthdays|
article|/articles/home-alone-cast|Full main cast
film page|/titles/the-terminator-1984-movie|Survivorship
person page|/persons/arnold-schwarzenegger|Filmography
search|/api/search?q=alien|alien-1979-movie
api health|/api/health|'

[ -r "$CONF" ] && . "$CONF"
mkdir -p "$STATE"

send() {
    [ -n "$TG_TOKEN" ] && [ -n "$TG_CHAT" ] || { logger -t sitecheck "no Telegram settings in $CONF"; return 1; }
    curl -s -m 20 -o /dev/null -w '%{http_code}' "https://api.telegram.org/bot$TG_TOKEN/sendMessage" \
        -d "chat_id=$TG_CHAT" -d disable_web_page_preview=true --data-urlencode "text=$1" | grep -q '^200$'
}

# Prints one line per failed check; nothing when all is well.
run_checks() {
    echo "$CHECKS" | while IFS='|' read -r name path needle; do
        [ -n "$name" ] || continue
        code=$(curl -s -m 15 -o "$STATE/body" -w '%{http_code}' -A 'sitecheck/1.0 (home router)' "$BASE$path")
        if [ "$code" != 200 ]; then
            [ "$code" = 000 ] && code='no answer in 15 s'
            echo "$name ($path): $code"
        elif [ -n "$needle" ] && ! grep -q "$needle" "$STATE/body"; then
            echo "$name ($path): 200, but \"$needle\" is not on the page"
        fi
    done
    rm -f "$STATE/body"
}

case "$1" in
    --test) send "stillcasting check: test message from the router." && echo sent || echo "not sent"; exit ;;
    --status) failed=$(run_checks); [ -z "$failed" ] && echo "all ok" || echo "$failed"; exit ;;
esac

# No internet at home: say nothing, the site may be fine.
curl -s -m 8 -o /dev/null https://www.google.com/generate_204 || curl -s -m 8 -o /dev/null https://1.1.1.1/ || exit 0

failed=$(run_checks)
date "+%Y-%m-%d %H:%M ${failed:+FAILED}" > "$STATE/last"   # when cron last ran it: cat /tmp/sitecheck/last
count=$(cat "$STATE/count" 2>/dev/null || echo 0)
now=$(date +%s)

if [ -n "$failed" ]; then
    count=$((count + 1))
    echo "$count" > "$STATE/count"
    [ -f "$STATE/since" ] || echo "$now" > "$STATE/since"
    since=$(cat "$STATE/since")
    if [ ! -f "$STATE/alerted" ]; then
        if [ "$count" -ge "$ALERT_AFTER" ]; then
            logger -t sitecheck "DOWN: $(echo "$failed" | tr '\n' ';')"
            send "stillcasting.app is failing since $(date -d "@$since" '+%H:%M'):
$failed" && echo "$count" > "$STATE/alerted"
        fi
    elif [ $(( (count - $(cat "$STATE/alerted")) % REMIND_EVERY )) -eq 0 ]; then
        send "stillcasting.app is still failing, $(( (now - since) / 60 )) minutes now:
$failed"
    fi
else
    if [ -f "$STATE/alerted" ]; then
        since=$(cat "$STATE/since" 2>/dev/null || echo "$now")
        logger -t sitecheck "back up after $(( (now - since) / 60 )) minutes"
        send "stillcasting.app is back up. It was failing for $(( (now - since) / 60 )) minutes." || exit 0   # try again next run
    fi
    rm -f "$STATE/count" "$STATE/since" "$STATE/alerted"
fi
