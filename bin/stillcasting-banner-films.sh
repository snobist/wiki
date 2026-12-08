#!/usr/bin/env bash
# Prints the homepage banner pool (backend/src/stillcasting_api/spotlight.py): IMDb's 100 best-rated films we hold. Read-only.
set -euo pipefail
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
for f in title.ratings title.basics; do curl -sf -o "$D/$f.tsv.gz" "https://datasets.imdbws.com/$f.tsv.gz"; done
python3 - "$D" > "$D/ids" <<'P'
import gzip, sys
d = sys.argv[1]; r = {}; m = []
for l in gzip.open(f"{d}/title.ratings.tsv.gz", "rt"):
    a = l.rstrip("\n").split("\t")
    if a[0] != "tconst" and int(a[2]) >= 250_000: r[a[0]] = (float(a[1]), int(a[2]))
for l in gzip.open(f"{d}/title.basics.tsv.gz", "rt"):
    a = l.rstrip("\n").split("\t")
    if a[0] in r and a[1] == "movie" and "Documentary" not in a[8]:
        R, v = r[a[0]]; m.append((v/(v+25000)*R + 25000/(v+25000)*7.0, a[0]))
print(" ".join(i for _, i in sorted(m, reverse=True)[:150]))
P
{ echo "IDS = '$(cat "$D/ids")'.split()"; cat <<'P'
import os, sys, httpx
from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from stillcasting_api.models import Title
from stillcasting_api.services.cast_service import get_headline_cast
key = os.environ.get("TMDB_API_KEY"); tok = os.environ.get("TMDB_READ_ACCESS_TOKEN") or os.environ.get("TMDB_ACCESS_TOKEN")
n = 0
with Session(create_engine(os.environ["DATABASE_URL"])) as db, httpx.Client(timeout=20, headers={"Authorization": f"Bearer {tok}"} if tok else {}) as c:
    for i in IDS:
        m = c.get(f"https://api.themoviedb.org/3/find/{i}", params={"external_source": "imdb_id", **({"api_key": key} if key else {})}).json().get("movie_results") or []
        t = db.query(Title).filter(Title.tmdb_id == str(m[0]["id"]), Title.title_type == "movie").first() if m else None
        if not t: print("not held:", i, m[0]["title"] if m else "", file=sys.stderr); continue
        faces = sum(1 for x in get_headline_cast(db, t.id) if getattr(x.person.status, "value", x.person.status) in ("living", "deceased") and (x.person.profile_path or x.person.profile_path_local))
        if t.poster_path and faces >= 5:
            print(f'    "{t.slug}",'); n += 1
        if n == 100: break
P
} | ssh -i ~/.ssh/oci-mas.key ubuntu@130.61.219.74 'docker exec -i stillcasting-backend-1 python -'
