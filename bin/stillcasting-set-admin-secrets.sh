#!/bin/bash
# stillcasting-set-admin-secrets — set a new admin password and token signing key on the production box.
#
# Why: the security audit of 2026-12-29 found production running on the placeholder value of
# ADMIN_PASSWORD and JWT_SECRET_KEY. This asks for new values, writes them to the box's .env,
# recreates the backend and checks the result.
#
# The values are typed here (hidden) or generated here. They travel over ssh on standard input:
# never on a command line, never in a file on the Mac, never printed. The old .env is kept as
# .env.bak.<time> on the box (mode 600).
#
# Usage:  stillcasting-set-admin-secrets            # asks for both
#         stillcasting-set-admin-secrets --key-only  # new signing key, password unchanged
#         stillcasting-set-admin-secrets --check     # only report whether production is on the placeholder
set -u
HOST=ubuntu@130.61.219.74
KEY=~/.ssh/oci-mas.key
DIR=/home/ubuntu/stillcasting
PLACEHOLDER=change-me-before-deploy
SITE=https://stillcasting.app
SSH=(ssh -i "$KEY" -o ConnectTimeout=15 -o ServerAliveInterval=10 "$HOST")
MODE=${1:-both}

say() { printf '%s\n' "$*"; }
die() { printf 'Stopped: %s\n' "$*" >&2; exit 1; }

# Reports each value as "placeholder" or "set (N characters)"; prints no value.
check() {
  "${SSH[@]}" "docker exec stillcasting-backend-1 sh -c '
    for v in ADMIN_PASSWORD JWT_SECRET_KEY; do
      eval x=\\\$\$v
      if [ \"\$x\" = $PLACEHOLDER ] || [ -z \"\$x\" ]; then echo \"  \$v: PLACEHOLDER or empty\"; else echo \"  \$v: set (\${#x} characters)\"; fi
    done' </dev/null"
}

case "$MODE" in
  --check) say "Production backend now:"; check; exit 0 ;;
  both|--key-only) ;;
  *) die "unknown option $MODE (use --key-only or --check)" ;;
esac

[ -t 0 ] || die "run this in a terminal: it asks for the values with hidden input."
say "Production backend now:"; check || die "cannot reach the box or the backend container."
say ""

# A value goes into .env inside single quotes, so these characters are refused.
bad_chars() { case "$1" in *"'"*|*'\'*|*$'\n'*|*$'\r'*) return 0 ;; esac; return 1; }

PASS=""
if [ "$MODE" = both ]; then
  say "New admin password (at least 16 characters; no ' or \\). Nothing is shown while you type."
  while :; do
    read -r -s -p "  Password: " PASS; echo
    read -r -s -p "  Again:    " PASS2; echo
    [ "$PASS" = "$PASS2" ] || { say "  The two entries differ. Try again."; continue; }
    [ ${#PASS} -ge 16 ] || { say "  Too short (${#PASS}). Try again."; continue; }
    [ "$PASS" != "$PLACEHOLDER" ] || { say "  That is the placeholder. Try again."; continue; }
    bad_chars "$PASS" && { say "  It holds a ' or a \\. Try again."; continue; }
    break
  done
  unset PASS2
fi

say ""
say "Token signing key: press Enter to generate a random one (recommended), or paste your own (32+ characters)."
while :; do
  read -r -s -p "  Key: " JWT; echo
  if [ -z "$JWT" ]; then JWT=$(openssl rand -hex 32) || die "openssl failed"; say "  Generated a random 64-character key."; break; fi
  [ ${#JWT} -ge 32 ] || { say "  Too short (${#JWT}). Try again."; continue; }
  bad_chars "$JWT" && { say "  It holds a ' or a \\. Try again."; continue; }
  break
done

say ""
say "This will, on $HOST:"
say "  - copy $DIR/.env to .env.bak.<time>"
[ "$MODE" = both ] && say "  - set ADMIN_PASSWORD (${#PASS} characters)"
say "  - set JWT_SECRET_KEY (${#JWT} characters); every admin session ends"
say "  - recreate the backend container (a few seconds of API downtime)"
read -r -p "Go ahead? [y/N] " OK
[ "$OK" = y ] || [ "$OK" = Y ] || die "nothing changed."

# base64 keeps the values intact inside the script text that ssh reads on standard input
B64P=$(printf '%s' "$PASS" | base64 | tr -d '\n')
B64J=$(printf '%s' "$JWT" | base64 | tr -d '\n')

"${SSH[@]}" 'bash -s' <<REMOTE || die "the remote step failed; .env.bak.* on the box holds the previous file."
set -e
cd $DIR
printf '%s\n%s\n' '$B64P' '$B64J' | python3 /dev/fd/3 3<<'PY'
import base64, os, sys, time, shutil, re
p, j = [base64.b64decode(x).decode() for x in sys.stdin.read().split("\n")[:2]]
env = ".env"
bak = env + ".bak." + time.strftime("%Y%m%d-%H%M%S")
shutil.copy2(env, bak); os.chmod(bak, 0o600)
new = {"JWT_SECRET_KEY": j}
if p: new["ADMIN_PASSWORD"] = p
out, seen = [], set()
for line in open(env).read().split("\n"):
    m = re.match(r"\s*(?:export\s+)?([A-Z_]+)\s*=", line)
    if m and m.group(1) in new:
        if m.group(1) in seen: continue          # a second definition would win over the new one
        seen.add(m.group(1)); line = "%s='%s'" % (m.group(1), new[m.group(1)])
    out.append(line)
for k in new:
    if k not in seen: out.append("%s='%s'" % (k, new[k]))
tmp = env + ".new"
fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
with os.fdopen(fd, "w") as f: f.write("\n".join(out))
os.replace(tmp, env)
print("  .env written (%s); previous file kept as %s" % (", ".join(sorted(new)), bak))
PY
docker compose up -d backend </dev/null 2>&1 | tail -2
REMOTE
unset B64P B64J JWT

say ""
say "Waiting for the API..."
CODE=000
for i in $(seq 1 30); do
  CODE=$(curl -s -o /dev/null -w '%{http_code}' "$SITE/api/health")
  [ "$CODE" = 200 ] && break; sleep 3
done
[ "$CODE" = 200 ] || die "the API answers $CODE after 90 s. Restore with: cp .env.bak.<time> .env && docker compose up -d backend"
say "  API health: 200"
say "Production backend now:"; check

# Log in from here: the placeholder must be refused, the new password accepted.
login() { /usr/bin/python3 -c '
import json,sys,urllib.request,urllib.error
body=json.dumps({"username":sys.argv[2],"password":sys.stdin.read()}).encode()
try: print(urllib.request.urlopen(urllib.request.Request(sys.argv[1]+"/api/admin/auth/login",body,{"Content-Type":"application/json"}),timeout=20).status)
except urllib.error.HTTPError as e: print(e.code)
except Exception as e: print("error")' "$SITE" "$1"; }
USER_NAME=$("${SSH[@]}" "docker exec stillcasting-backend-1 sh -c 'printf %s \"\$ADMIN_USERNAME\"' </dev/null")
[ -n "$USER_NAME" ] || USER_NAME=admin
if [ "$MODE" = both ]; then
  OLD=$(printf '%s' "$PLACEHOLDER" | login "$USER_NAME"); NEW=$(printf '%s' "$PASS" | login "$USER_NAME")
  say "  Login with the placeholder: $OLD (401 expected)"
  say "  Login with the new password: $NEW (200 expected)"
  [ "$OLD" = 401 ] && [ "$NEW" = 200 ] && say "Done." || say "CHECK THIS: the logins did not answer as expected."
else
  say "Done (signing key only; the password was not changed)."
fi
unset PASS
