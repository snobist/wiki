#!/bin/bash
# Refresh the list that search ranks by: every film with 100+ TMDb votes and the ~10,000 most-rated series (tmdb id -> votes).
# Reads TMDb with the site's own token inside the backend container (token never leaves the box), changes
# nothing on the server. Review the diff, commit on develop, release. Once or twice a year is enough.
set -e
OUT=~/Documents/Private_Projects/stillcasting/backend/src/stillcasting_api/data/title_votes.json
ssh -i ~/.ssh/oci-mas.key -o ServerAliveInterval=20 ubuntu@130.61.219.74 'docker exec -i -e PYTHONIOENCODING=utf-8 stillcasting-backend-1 python -' > /tmp/title_votes.new <<'PY'
import json, sys, time, urllib.request, urllib.parse
from concurrent.futures import ThreadPoolExecutor
from stillcasting_api.config import get_settings
s = get_settings(); KEY = s.tmdb_read_access_token
def page(kind, n, extra=None):
    q = {"sort_by": "vote_count.desc", "page": n, "include_adult": "false", **(extra or {})}
    h = {"Accept": "application/json"}
    h["Authorization"] = "Bearer " + KEY
    for i in range(5):
        try:
            r = urllib.request.urlopen(urllib.request.Request(f"https://api.themoviedb.org/3/discover/{kind}?" + urllib.parse.urlencode(q), headers=h), timeout=30)
            return [(x["id"], x["vote_count"], x.get("title") or x.get("name"), x.get("original_title") or x.get("original_name")) for x in json.load(r)["results"]]
        except Exception as e: time.sleep(2 * (i + 1))
    return []
out = {}
for kind, name in (("movie", "movie"), ("tv", "series")):
    with ThreadPoolExecutor(8) as ex: rows = [r for p in ex.map(lambda n: page(kind, n), range(1, 501)) for r in p]
    if kind == "movie":
        # TMDb lists at most 500 pages (10,000 titles, down to ~380 votes), which left out classics such as
        # On the Beach (1959) and On the Town (1949). Go year by year for every film with 100+ votes (2026-12-26).
        def year(y):
            got, n = [], 1
            while n <= 500:
                p = page(kind, n, {"primary_release_year": y, "vote_count.gte": 100})
                got += p; n += 1
                if len(p) < 20: break
            return got
        with ThreadPoolExecutor(8) as ex: rows += [r for p in ex.map(year, range(1900, time.gmtime().tm_year + 1)) for r in p]
    out[name] = {str(i): [v, t] + ([o] if o != t else []) for i, v, t, o in rows}
json.dump(out, sys.stdout, separators=(",", ":"), ensure_ascii=False)
PY
python3 -c "import json;d=json.load(open('/tmp/title_votes.new'));assert all(len(v)>9000 for v in d.values()),'incomplete';print({k:len(v) for k,v in d.items()})"
mv /tmp/title_votes.new $OUT && echo "written: $OUT"
