#!/usr/bin/env python3
"""Candidates for the homepage "Remembered in <year>" list (stillcasting_api/remembered.py).

Read-only. Pulls this year's deaths from the prod DB (over SSH, read-only session), asks Wikidata
how many Wikipedia language editions each person has (sitelinks = how widely known) and whether
their occupation (P106) is an actor, and checks our death date against Wikidata P570.
Prints actors not yet in the curated list, most widely known first.

  python3 ~/Documents/wiki/bin/stillcasting-remembered-candidates.py [--min-sitelinks 25]

Add a slug only if: occupation is actor, date says OK, and the person is broadly known
(sitelinks >= ~25 is a good bar). Never add a MISMATCH / NO-WD-DOD row without checking a news source.
"""
import argparse, ast, json, os, subprocess, sys, time, urllib.error, urllib.request
from datetime import date

REPO = os.path.expanduser("~/Documents/Private_Projects/stillcasting")
SSH = ["ssh", "-i", os.path.expanduser("~/.ssh/oci-mas.key"), "ubuntu@130.61.219.74", "bash -s"]
UA = {"User-Agent": "StillCastingCuration/1.0 (+https://stillcasting.app)"}
ACTOR = {"Q33999", "Q10800557", "Q10798782", "Q2405480", "Q2259451", "Q948329", "Q11481802"}


def curated(year: int) -> set[str]:
    src = open(f"{REPO}/backend/src/stillcasting_api/remembered.py").read()
    tree = ast.parse(src)
    for node in ast.walk(tree):
        if isinstance(node, ast.AnnAssign) and getattr(node.target, "id", "") == "REMEMBERED":
            return {e[0] if isinstance(e, tuple) else e for e in ast.literal_eval(node.value).get(year, [])}
    return set()


def deaths(year: int) -> list[list[str]]:
    sql = (f"SET default_transaction_read_only = on; COPY (SELECT p.slug, p.name, p.date_of_death, p.wikidata_id "
           f"FROM persons p WHERE p.status='deceased' AND p.date_of_death >= '{year}-01-01' "
           f"AND p.date_of_death <= current_date AND p.wikidata_id IS NOT NULL) TO STDOUT;")
    script = ("cat > /tmp/rc.sql <<'Q'\n" + sql + "\nQ\n"
              "docker cp /tmp/rc.sql stillcasting-postgres-1:/tmp/rc.sql\n"
              "docker exec stillcasting-postgres-1 sh -c 'psql -U \"$POSTGRES_USER\" -d \"$POSTGRES_DB\" -q -f /tmp/rc.sql' </dev/null\n")
    out = subprocess.run(SSH, input=script, capture_output=True, text=True, check=True).stdout
    return [l.split("\t") for l in out.splitlines() if l.count("\t") == 3]


def wikidata(qids: list[str], props: str) -> dict:
    res = {}
    for i in range(0, len(qids), 50):
        url = f"https://www.wikidata.org/w/api.php?action=wbgetentities&ids={'|'.join(qids[i:i+50])}&props={props}&format=json"
        for attempt in range(6):
            try:
                res.update(json.load(urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60))["entities"])
                break
            except urllib.error.HTTPError:
                time.sleep(5 * (attempt + 1))
        time.sleep(1.5)
    return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--year", type=int, default=date.today().year)
    ap.add_argument("--min-sitelinks", type=int, default=25)
    a = ap.parse_args()
    have = curated(a.year)
    rows = [r for r in deaths(a.year) if r[0] not in have]
    ents = wikidata([r[3] for r in rows], "sitelinks|claims")
    out = []
    for slug, name, dod, qid in rows:
        e = ents.get(qid, {})
        sl = len([s for s in e.get("sitelinks", {}) if s.endswith("wiki") and s not in ("commonswiki", "specieswiki", "metawiki", "wikidatawiki")])
        if sl < a.min_sitelinks:
            continue
        c = e.get("claims", {})
        occ = {s["mainsnak"].get("datavalue", {}).get("value", {}).get("id") for s in c.get("P106", [])}
        if not occ & ACTOR:
            continue
        wd = [s["mainsnak"].get("datavalue", {}).get("value", {}).get("time", "")[1:11] for s in c.get("P570", [])]
        check = "OK" if dod in wd else ("NO-WD-DOD" if not wd else "MISMATCH " + ",".join(wd))
        out.append((sl, slug, name, dod, check))
    print(f"{len(have)} already curated for {a.year}; {len(out)} new actor candidates with >= {a.min_sitelinks} sitelinks:")
    for sl, slug, name, dod, check in sorted(out, reverse=True):
        print(f"  {sl:4d}  {slug:32} {dod}  {check:12} {name}")


if __name__ == "__main__":
    sys.exit(main())
