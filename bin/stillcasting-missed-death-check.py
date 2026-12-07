"""Missed-death audit for stillcasting.app (read-only) — the other half of the false-death audit.

Takes every entry on Wikipedia "Deaths in <year>" from the last N days, maps it to its Wikidata item
(enwiki pageprops; {{ill}} entries and section links skipped), and lists the people we hold under that
item who are still NOT deceased on the site. Added 2026-12-02 after the Wikipedia checker silently missed
Ralf Weikert, Paul McGuinness, Thomas Noguchi, Richard Drummie and Warren Buffett.
Usage: python3 stillcasting-missed-death-check.py [--days 14] [--json OUT]
Exit code 0 always; prints one line per missed person (slug, our status, Wikipedia date, description).
"""
import argparse, datetime as dt, json, re, subprocess, sys, time, urllib.parse, urllib.request

HOST, KEY = "ubuntu@130.61.219.74", "~/.ssh/oci-mas.key"
UA = {"User-Agent": "StillCastingAudit/1.0 (+https://stillcasting.app)"}
API = "https://en.wikipedia.org/w/api.php"
MONTHS = {m: i for i, m in enumerate(["january", "february", "march", "april", "may", "june", "july", "august",
                                      "september", "october", "november", "december"], 1)}


def _get(params, post=False):
    data = urllib.parse.urlencode(params).encode()
    for attempt in range(5):
        try:
            req = urllib.request.Request(API if post else f"{API}?{data.decode()}", data=data if post else None, headers=UA)
            return json.load(urllib.request.urlopen(req, timeout=40))
        except urllib.error.HTTPError as e:
            if e.code != 429:
                raise
            time.sleep(5 * (attempt + 1))
    raise RuntimeError("Wikipedia keeps rate-limiting (429)")


def pages(since, today):
    """"Deaths in <year>" holds only the current month; early in a month the previous ones are moved to
    "Deaths in <Month> <year>" (2026-12-07: 23-30 November silently dropped out of the audit). Read both."""
    names = list(MONTHS)
    out = [(y, f"Deaths_in_{y}") for y in sorted({since.year, today.year})]
    y, m = since.year, since.month
    while (y, m) <= (today.year, today.month):
        out.append((y, f"Deaths_in_{names[m - 1].capitalize()}_{y}"))
        y, m = (y + 1, 1) if m == 12 else (y, m + 1)
    return out


def entries(year, title, since):
    page = _get({"action": "query", "titles": title, "prop": "revisions", "rvprop": "content",
                 "format": "json", "formatversion": 2})["query"]["pages"][0]
    if not page.get("revisions"):   # month page not created yet
        return
    text = page["revisions"][0]["content"]
    month = day = None
    for line in text.splitlines():
        line = line.strip()
        if m := re.match(r"^==\s*([A-Za-z]+)(?:\s+\d{4})?\s*==$", line):
            month, day = MONTHS.get(m.group(1).lower()), None
            continue
        if m := re.match(r"^===\s*(\d+)\s*===$", line):
            day = int(m.group(1))
            continue
        m = re.match(r"^\*\s*\[\[([^\]|#]+)(?:\|[^\]]*)?\]\]\s*,(.*)", line)   # [[Article]] entries only, no {{ill}}
        if not (m and month and day):
            continue
        d = dt.date(year, month, day)
        if d >= since:
            desc = re.sub(r"<ref.*?(</ref>|/>)", "", m.group(2))
            desc = re.sub(r"\[\[(?:[^\]|]+\|)?([^\]]+)\]\]", r"\1", desc).strip(" ,.")
            yield m.group(1).strip(), d, desc[:90]


def qids(titles):
    out = {}
    for i in range(0, len(titles), 50):
        batch = titles[i:i + 50]
        q = _get({"action": "query", "prop": "pageprops", "ppprop": "wikibase_item", "redirects": 1,
                  "titles": "|".join(batch), "format": "json", "formatversion": 2}, post=True)["query"]
        origin = {t: t for t in batch}
        for x in q.get("normalized", []):
            origin[x["to"]] = origin.get(x["from"], x["from"])
        # a redirect into a section ("Chris Campbell (bassist)" → "Bob Seger#…") is not the person
        unsafe = {origin.get(x["from"], x["from"]) for x in q.get("redirects", []) if x.get("tofragment")}
        for x in q.get("redirects", []):
            if not x.get("tofragment"):
                origin[x["to"]] = origin.get(x["from"], x["from"])
        for p in q.get("pages", []):
            qid = (p.get("pageprops") or {}).get("wikibase_item")
            if qid and p.get("title") in origin and origin[p["title"]] not in unsafe:
                out[origin[p["title"]]] = qid
        time.sleep(1)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--days", type=int, default=14)
    ap.add_argument("--json")
    a = ap.parse_args()
    today = dt.date.today()
    since = today - dt.timedelta(days=a.days)
    rows = []
    for year, title in pages(since, today):
        rows += list(entries(year, title, since))
    rows = list(dict.fromkeys(rows))
    covered = {d for _, d, _ in rows}
    gaps = [str(since + dt.timedelta(days=i)) for i in range(a.days) if since + dt.timedelta(days=i) not in covered]
    if gaps:
        print("WARNING: no Wikipedia entries parsed for", ", ".join(gaps), "- the audit does not cover these days")
    by_title = {t: (d, desc) for t, d, desc in rows}
    title_qid = qids(list(by_title))
    if not title_qid:
        print("no Wikidata items resolved — Wikipedia unreachable?"); return
    inlist = ",".join(f"'{q}'" for q in sorted(set(title_qid.values())) if re.fullmatch(r"Q\d+", q))
    sql = (f"select wikidata_id, slug, status from persons where wikidata_id in ({inlist}) "
           f"and status <> 'deceased'")
    out = subprocess.run(["ssh", "-i", KEY, "-o", "ConnectTimeout=25", HOST,
                          f'docker exec stillcasting-postgres-1 psql -U postgres -d stillcasting -AtF"|" -c "{sql}" </dev/null'],
                         capture_output=True, text=True, timeout=120)
    if out.returncode:
        print("DB query failed:", out.stderr.strip()[:200]); sys.exit(1)
    held = {}
    for line in out.stdout.splitlines():
        qid, slug, status = line.split("|")
        held.setdefault(qid, []).append((slug, status))
    missed = []
    for title, qid in title_qid.items():
        for slug, status in held.get(qid, []):
            d, desc = by_title[title]
            missed.append({"slug": slug, "status": status, "wikipedia_date": d.isoformat(), "article": title,
                           "wikidata_id": qid, "description": desc})
    print(f"checked {len(rows)} Wikipedia deaths since {since} ({len(title_qid)} with a Wikidata item): "
          f"{len(missed)} we still show as not deceased")
    for m in sorted(missed, key=lambda m: m["wikipedia_date"]):
        print(f"  MISSED  {m['slug']:32} ours={m['status']:12} wikipedia={m['wikipedia_date']}  {m['wikidata_id']}  {m['description']}")
    if a.json:
        json.dump(missed, open(a.json, "w"), indent=1)


if __name__ == "__main__":
    main()
