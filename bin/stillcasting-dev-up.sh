# Run from the Mac: ssh -i ~/.ssh/oci-mas.key ubuntu@130.61.219.74 'bash -s' < ~/Documents/wiki/bin/stillcasting-dev-up.sh
# dev.stillcasting.app:8081 — develop frontend + backend on the PRODUCTION database in a
# read-only session (default_transaction_read_only=on), own Redis, prod media read-only.
# Caddy's existing dev block proxies /api/* -> staging-backend:8000 and the rest -> staging-nginx:80;
# one nginx container answers to both aliases. No Caddyfile / compose change.
set -e
D=/home/ubuntu/stillcasting-dev; NET=stillcasting_default
if [ -d $D/.git ]; then cd $D && git fetch -q origin develop && git reset -q --hard origin/develop; else git clone -q --branch develop git@github.com:snobist/stillcasting.app.git $D; cd $D; fi
git log --oneline -1
DBURL=$(docker inspect stillcasting-backend-1 --format '{{range .Config.Env}}{{println .}}{{end}}' | grep ^DATABASE_URL=)
docker build -q -t stillcasting-dev-backend ./backend >/dev/null
docker rm -f hold-stillcasting-dev-backend >/dev/null 2>&1 || true; docker create --name hold-stillcasting-dev-backend stillcasting-dev-backend >/dev/null  # an image without a container is fair game for the hourly prune cron
docker build -q -t stillcasting-dev-frontend --build-arg NEXT_PUBLIC_BACKEND_URL=https://dev.stillcasting.app:8081/api --build-arg NEXT_PUBLIC_GA_ID= ./frontend >/dev/null
docker rm -f hold-stillcasting-dev-frontend >/dev/null 2>&1 || true; docker create --name hold-stillcasting-dev-frontend stillcasting-dev-frontend >/dev/null  # an image without a container is fair game for the hourly prune cron
docker rm -f stillcasting-dev-backend stillcasting-dev-frontend stillcasting-dev-nginx >/dev/null 2>&1 || true
LOG="--log-driver json-file --log-opt max-size=20m --log-opt max-file=2 --restart unless-stopped --network $NET"
docker inspect stillcasting-dev-redis >/dev/null 2>&1 || docker run -d --name stillcasting-dev-redis $LOG --network-alias dev-redis redis:7-alpine >/dev/null
docker run -d --name stillcasting-dev-backend $LOG --env-file /home/ubuntu/stillcasting/.env \
  -e "$DBURL" -e "PGOPTIONS=-c default_transaction_read_only=on" \
  -e CANDLES_IN_REDIS=1 -e REDIS_URL=redis://dev-redis:6379/0 -e MEDIA_ROOT=/app/media -e SKIP_MIGRATIONS=1 \
  -v stillcasting_media_data:/app/media:ro stillcasting-dev-backend >/dev/null
docker run -d --name stillcasting-dev-frontend $LOG --env-file /home/ubuntu/stillcasting/.env \
  -e BACKEND_URL=http://stillcasting-dev-backend:8000 stillcasting-dev-frontend >/dev/null
mkdir -p $D/.devproxy
cat > $D/.devproxy/default.conf <<'N'
resolver 127.0.0.11 valid=10s;
server { listen 80;
  location / { set $u http://stillcasting-dev-frontend:3000; proxy_pass $u; proxy_read_timeout 180s; proxy_set_header Host $host; proxy_set_header X-Forwarded-For $remote_addr; proxy_set_header X-Forwarded-Proto https; } }
server { listen 8000; client_max_body_size 2m;
  location /media/ { alias /media/; expires 7d; }
  location / { set $u http://stillcasting-dev-backend:8000; proxy_pass $u; proxy_read_timeout 180s; proxy_set_header Host $host; proxy_set_header X-Forwarded-For $remote_addr; } }
N
docker run -d --name stillcasting-dev-nginx $LOG --network-alias staging-nginx --network-alias staging-backend \
  -v $D/.devproxy/default.conf:/etc/nginx/conf.d/default.conf:ro -v stillcasting_media_data:/media:ro nginx:alpine >/dev/null
for i in $(seq 1 40); do c=$(curl -s -o /dev/null -w %{http_code} https://dev.stillcasting.app:8081/api/health); [ "$c" = 200 ] && break; sleep 3; done
echo "dev api health $c"
for i in $(seq 1 40); do c=$(curl -s -o /dev/null -w %{http_code} https://dev.stillcasting.app:8081/); [ "$c" = 200 ] && break; sleep 3; done
echo "dev home $c"
curl -s https://dev.stillcasting.app:8081/api/homepage/remembered-this-year?limit=12 | head -c 600; echo
curl -s -o /dev/null -w "prod health %{http_code}\n" https://stillcasting.app/api/health
docker rm -f hold-stillcasting-dev-backend hold-stillcasting-dev-frontend >/dev/null 2>&1 || true
docker image prune -f >/dev/null; docker builder prune -af >/dev/null 2>&1; sleep 1; df -h /data | tail -1
docker logs --tail 15 stillcasting-dev-backend 2>&1 | grep -iE "error|readonly|read-only" | head
