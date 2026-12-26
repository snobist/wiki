# stillcasting.app — project index

Cast-survivorship reference site (which movie/TV cast members are still alive). `Last-verified: 2026-08-28`.
Migrated 2026-09-12 from `~/Documents/ClaudeProjects/stillcasting-wiki` (frozen copy in `raw/project-wikis/`).

**Stack**: Next.js App Router (ISR) frontend, Python backend, PostgreSQL, Redis; data from TMDb + Wikidata/Wikipedia,
updated daily; Caddy/nginx; Docker on an OCI box. ~24.7k title pages + ~100k+ person pages (~162k sitemap URLs).
Built in ~3 weeks, spec-driven / vertical slices, with Claude Code. GSC domain property `sc-domain:stillcasting.app`.

**Repo**: `git@github.com:snobist/stillcasting.app.git` (private, SSH; see [[access]]). Local clone on the new Mac:
`~/Documents/Private_Projects/stillcasting`, branch `develop` (cloned 2026-09-14; HEAD f5a0f60 = main). Top level:
`backend/`, `frontend/`, `worker/`, `nginx/`, `Caddyfile`, `docker-compose.yml`, `docker-compose.staging.yml`, `Makefile`, `docs/`.

## Pages
- [[seo-indexing]] — indexability gates, soft-404 fix, sitemap/robots, dev-subdomain exposure, canonicals.
- [[gsc-performance]] — Search Console metrics timeline, mid-July impression drop, traffic/ad-revenue model.
- [[proposals]] — every change proposal with status.
- [[pipeline-science]] — actuarial survival modelling, Bayesian death fusion, record linkage, false-death risk.

## State as of 2026-08-28 (from log)
- Shipped: title + person indexability gates, status-aware person headline.
- Approved not shipped: title-page "How Many … Still Alive?" headline (blocked on mockup).
- **Infra**: `/data` (74 GB) hit 100% twice (08-26, 08-28) → Postgres death-spiral. Workers STOPPED; data updates
  paused. Pending decisions: expand OCI volume (real fix), reclaim ~9 GB (staging media + chromium image), Docker log
  rotation, whether MAS staging needs this box. Do not resume workers without headroom.
- Deploy pipeline was broken (blocks scanner future-date guard).
- Open: GSC API keys; lock down `dev.stillcasting.app`; backlinks; Marjane Satrapi false-death check; `MIN_CREDITS`.

Full history: `raw/project-wikis/stillcasting-wiki/log.md`. Related: [[environment]], [[access]].

## Candles — live since v1.267.114 (2026-12-11)
- Table `person_candles` (migration 0033: person_id, count, last_lit_at; no visitor data). Router `routers/candles.py`: `GET /candles/{id}` (count, lit, token), `POST /candles/{id}`, `GET /candles?ids=` for lists.
- One candle per visitor per actor per 24 h. Visitor = IP or the browser's random id (`localStorage sc_candle_id`, created on the first click); both only as keyed hashes in Redis (`candle:lit:*`, 24 h). Token: signed, bound to person + IP, single use, at least 2 s old. 30 candles/hour per address. Redis down = no candles (503).
- Only `status = deceased`. A reverted death hides the candle and keeps the number.
- Look (Alex, 2026-12-10, three rounds): tiny tall slim candle (not a drop, not a short votive: "not recognizable") + number, no frame; top right corner of a photo (faint see-through backing) or of a list card, inline in cast rows; grey until someone lights one; a click anywhere lights it. One component `Candle` with `place` photo / corner / inline (`PersonCard id`, `PosterCard candleId`). He rejected a large candle with text and a bordered pill.
- Frontend: `components/Candle.tsx` (`Candle` on the person page, `CandleBadge` in cast rows and `PersonCard` via its `id` prop), `lib/candles.ts` (badges of one page leave as one request). Privacy page has the sentence about it.
- Dev: `CANDLES_IN_REDIS=1` keeps the counts in dev Redis (the dev DB session is read-only); `bin/stillcasting-dev-up.sh` sets it.

## Release 2026-12-26 — v1.267.118: Harry Potter story reworked ("The Boy, and the Cast, Who Survived"), Back to the Future story added.

## Release 2026-12-26 — v1.267.117: `/articles` with three cast stories (see [[seo-indexing]]); scanner reverts withdrawn deaths without a birthday.

## Articles (cast stories) — `/articles`, since 2026-12-26
- One file per article in `frontend/src/content/articles/` (type `Article`), registered in `index.ts`; counts, ages and "still alive" come from the title API through `Cast` (first 20 credited per film), so a death moves a person to the losses without an edit. Every living person in `groups` needs a profile, and one of them a `now`. Sitemap, homepage links and the /articles list (with the first film's poster) follow `ARTICLES` by themselves.
- Alex reads new articles on dev before release. Twelve live since v1.267.122 (2026-12-26): Harry Potter, Back to the Future, Star Wars, Godfather, The Good, the Bad and the Ugly, first two Dollars films, Once Upon a Time in the West, Karate Kid, Great Escape, Sound of Music, Psycho, 2001.

## Release 2026-12-26 — v1.267.120 (search: typed words may skip words of the title) and v1.267.121 (GBU article, list posters).

## Release 2026-12-26 — v1.267.119: the Wikipedia deaths checker also reads the finished month's page ("Deaths in <Month> <year>", December after New Year; `_wiki_deaths_month_pages`); search ranks by a votes list of every film with 100+ TMDb votes (24,044; `bin/stillcasting-title-votes.sh` goes year by year). Alex's go.

## Release 2026-12-12 — v1.267.115: a cast member born after the film (TMDb namesake mix-ups, e.g. Joe Smith b. 1975 in The Gold Rush 1925) shows as unverified on that film and is not counted as living or dead there (`services/credit_guard.py`; person record untouched).

## Release 2026-12-11 — v1.267.114: candles live.

## Release 2026-12-11 — v1.267.113: list cards keep one height (photo fills the card, `.ui-card-media` absolute; a tall photo used to stretch its row). Also carries the Threads-bot commits of 12-10, already running.

## Release 2026-12-09 — v1.267.110: Caddy blocks one scraping address, 74.38.13.14/32 (`@scraper_frontier`; home broadband, may be reassigned — remove if a real visitor turns up).

## Release 2026-12-09 — v1.267.109: `/favicon.ico` (app/favicon.ico, 16/32/48 px; rebuild with `bin/stillcasting-favicon.py`). Growth run.

## Release 2026-12-09 — v1.267.111: Threads bot live (`social/`, container `stillsocial`, own compose project in `~/stillcasting/social`)
- Drafts Threads posts for @snobist from site data; talks to Alex via Telegram @stillcasting_bot (answers only `SOCIAL_TELEGRAM_CHAT_ID`); posts ONLY after Alex taps Post (now or 02:00). Morning ideas 09:00 (news: TMDb trending/now playing + Variety/Deadline/THR headlines; dates: milestone birthdays, Wikipedia births, film anniversaries; site: careers, last survivors, oldest). Alex's own ideas and edits in plain text; "save … for <date>" queue.
- Facts only from the site API (`facts.py`); every number in a draft must appear in the fact pack (`writer.check_numbers`), else one rewrite, then a ⚠️. Deaths < 48 h are not drafted. Nobody repeated within 90 days (`used` table). Model claude-opus-5-5 with server-side refusal fallback.
- Cards drawn with Pillow (1080×1350: career / portrait / cast), saved to `social/data/public`, served by Caddy at `stillcasting.app/social/*.jpg` (only .jpg, noindex; the Threads API needs a public image URL). State in `social/data/social.db`.
- Redeploy the bot: `cd ~/stillcasting/social && docker compose up -d --build` (the tag deploy does not touch it). Test mode: `SOCIAL_DRY_RUN=1`. Threads token auto-refreshes weekly (stored in social.db; .env value is the fallback).

## Release 2026-12-08 — v1.267.108: banner pool = IMDb top 100 + favourites (`spotlight.py`; rebuild with `bin/stillcasting-banner-films.sh`).

## Release 2026-12-07 — v1.267.107: banner film link covers the slide; sortable cast columns (`lib/castSort.ts` and `_SORT_COLUMNS` in routers/titles.py must match).

## Release 2026-12-07 — v1.267.106: list rows open from anywhere (`ui/RowLink`, use it for new lists), portrait frame exact 2:3, cause counts follow Movies/TV.

## Release 2026-12-07 — v1.267.105: redesign on every page, search rebuild, `search_log`, honest counts/ages, Wikidata+IMDb death-date rule. Deployed by hand (Action did not reach the box).

## Search rebuilt 2026-12-07 (night) — released in v1.267.105
- Ranking = how many people ever rated a title (TMDb votes) × how well the name fits. `popularity` is weekly traffic and put a 2023 namesake above Home Alone (1990).
- `backend/.../data/title_votes.json`: ~9,760 most-rated films + ~9,780 series with names; refresh with `bin/stillcasting-title-votes.sh` 1–2×/year. Newer titles rank by popularity.
- `services/name_index.py`: matching without accents/punctuation/spaces, only from word starts (spiderman, xmen, et, amelie, penelope cruz). Person index = popularity ≥ 1, rebuilt every 6 h in memory.
- `people_first` when the query is a person; films and series share one `rank`; adult titles excluded; a failed save of TMDb results no longer breaks search. Tests: `test_search_ranking.py`.
- No green anywhere (`no-green.test.ts` guards it; TMDb logo excepted). Test + dev deploy now run detached on the box (`~/.dev-round`), since dropped SSH killed two rounds.

## One page pattern + search log 2026-12-07 (evening) — released in v1.267.105
- Every page is built from `frontend/src/components/ui` + `app/ui.css` (Page, PageHeader, StatRow, Section, PersonCard, FilmCard, Pills, rails). Do not add page-specific cards/headers. ~1,300 lines of old CSS removed.
- One accent: amber = living/interactive, grey/b&w = gone (Alex rejected green). Banner = random 12 of 25 films (`spotlight.py`). Phones: no Explore tiles, short banner.
- Film walls/actor lists end on full rows (`ui/useColumns.ts`). /born-in films now exclude adult titles.
- **Search log**: `POST /search/log` → table `search_log` (migration 0032, created on the prod release; no visitor data). Read with `bin/stillcasting-searches.sh [days]`. Nothing is recorded on dev (read-only DB, `SKIP_MIGRATIONS=1`).
- Dev gotcha: the hourly prune cron can delete a freshly built image; `stillcasting-dev-up.sh` now holds images with placeholder containers.

## Redesign on every page 2026-12-07 — released in v1.267.105
- Banner: `/homepage/spotlight` + `backend/.../spotlight.py` (6 famous films; living in colour, died in b&w; counts from the title-page helpers).
- Explore circles replaced by `DiscoverTiles` (last survivor, next big birthday, lost this week, birth-year field). Alex disliked the portrait-collage hero and the circles.
- Site-wide look: dark tokens in `globals.css` + `frontend/src/app/redesign.css`. Amber = interactive, **green = living only**. ThemeToggle is disabled in code, so visitors only see dark.
- Dev redeploy script: `bin/stillcasting-dev-up.sh`. It keeps dev-redis: a cold dev cache runs heavy queries on the prod DB (load 8, 504s for minutes).

## Dev environment 2026-12-03 — dev.stillcasting.app:8081 revived (Alex's go)
Light dev stack, no compose/Caddyfile change: containers `stillcasting-dev-{frontend,backend,redis,nginx}` on `stillcasting_default`,
built from `/home/ubuntu/stillcasting-dev` (develop). Backend uses the **production DB read-only** (`PGOPTIONS=-c default_transaction_read_only=on`),
own Redis (`dev-redis`), prod media mounted `:ro`. `stillcasting-dev-nginx` carries the aliases `staging-nginx` (80 → frontend) and
`staging-backend` (8000: `/media/` from the volume, rest → dev backend), which Caddy's existing dev block already proxies to.
Redeploy: run the dev-up script again (git reset to origin/develop, rebuild, recreate). Costs ~3 GB on /data (72 → 78 %). Old full staging stack stays down.
Note: backend runs `alembic upgrade head` on start — read-only session means a develop branch with a new migration will fail to start on dev (by design).
- Death dates: TMDb, unless IMDb + Wikidata agree against it (`_agreed_death_date`, scanner_service; live since v1.267.105). Do not "fix" such dates by hand.
- Ages: frontend `ageText` (lib/utils) and backend `person_age` (utils.py) are the only age rules; death known by year only (`death_year`, IMDb) prints "87 or 88".
- "Remembered in <year>" is a **hand-curated** list since 5be938e: `backend/src/stillcasting_api/remembered.py` (2026: 11 household names with curated role captions, since 4141b90; Alex rejected the 43-name list as too obscure).
  Top up with `bin/stillcasting-remembered-candidates.py` (Wikidata sitelinks + actor occupation + P570 date check). Popularity-only
  ranking was rejected by Alex (soap actors, politicians with documentary credits). Sidebar/top bar restyled (amber active, icons).
- First use: homepage redesign on develop (7f6b72d): dark hero, Explore circles, "Remembered in <year>" (`/homepage/remembered-this-year`). Not on prod.

## Release 2026-12-02 — v1.267.103 + v1.267.104: Wikipedia deaths checker matches people we hold by Wikidata item even without an entertainment keyword ({{ill}} entries excluded), re-reads non-keyword entries for 24 runs (descriptions grow: Drummie "guitarist" → "songwriter"), one-time 60-day backfill (Redis `wp_deaths_qid_backfill:<year>`, SET NX). .104: section redirects never resolve ("Chris Campbell (bassist)" → "Bob Seger#…" would have killed Bob Seger), DOB must agree with Wikipedia age on the Wikidata path. First run marked Weikert, Duthilleul, Meheut, Maceo Parker, **Warren Buffett** (12-01, verified: CNBC + Wikidata). Alex's go. Host cron `/home/ubuntu/death_check.sh` removed 2026-12-02 on Alex's go (crontab backup `/home/ubuntu/crontab-backup-2026-12-02.txt`; script + log kept); the checker now runs only from Celery beat (`hourly-wikipedia-deaths-check`, :15).

## Release 2026-11-12 — v1.267.88: Caddy 403s `User-Agent ~ (?i)lightpanda` (headless swarm, nightly 502 minute); nginx `worker_connections 2048` (was default 512). Alex's go, not a growth run.

## Release 2026-11-09 — v1.267.70: robots.txt `Crawl-delay: 2` for ClaudeBot (was ~39k req/h; growth run).

## Release 2026-11-05 — v1.267.69: Next.js 14.2.15 → 14.2.35 (latest 14.2.x security patch; server-action probes no longer 500).

## Release 2026-11-04 — v1.267.68: scanner ignores TMDb death dates in the future (guard 3; Emmy Williams 2060-12-31 case).

## Release 2026-10-19 — v1.267.55: Caddy blocks Tencent scraper 43.172/16 + 43.173/16; SC-605 search tests green again (full jest suite now passes).

## Release 2026-10-19 — v1.267.54: `/last-survivors` no double period after titles ending in !/? (growth run).

## Release 2026-10-18 — v1.267.53: scanner guards against TMDb vandalism (defer unconfirmed fresh deaths of popular people; revert retracted TMDb-only deaths). v1.267.42–.52 shipped by the growth runs / other sessions 10-08…10-17 (see growth reports).

## Releases 2026-10-07 — v1.267.41 (portrait frame: 2:3, never crops, sticky), v1.267.39 (growth run: og-default fix) and v1.267.40 (born-in exact-day filter, deaths on date, weekday, birthday badge, honest survival rate).

## Release 2026-10-17 — v1.267.52: `/born-in/<year>` outside 1900..today−16 is noindex (growth run; closes the "junk years indexable" born-in item).

## Release 2026-10-15 — v1.267.51: `/last-survivors` data page (classic films with one top-billed star left; backlink asset, see [[backlinks-outreach]]). Endpoint `/homepage/last-survivors` (1 h cache). Linked from `/` and sitemap 0.

## Release 2026-10-15 — v1.267.50: homepage SEO prose links `/deaths/<year>` (current + previous) and `/cause/{cancer,heart_disease,stroke,alzheimers}` (growth run).

## Release 2026-10-13 — v1.267.49: `/statistics` year charts link the 10 most recent years to `/deaths/<year>` (growth run).

## Release 2026-10-12 — v1.267.48: `/statistics` cause-of-death rows link to `/cause/<category>` + `/cause` (growth run).

## Release 2026-10-09 — v1.267.47: `/spanning-generations` server-renders all 30 entries (growth run).

## Release 2026-10-08 — v1.267.43: `/born-in` year cards equal height (stats on two lines).

## Release 2026-10-08 — v1.267.42: `/born-in` hub (was 404): survival-by-birth-year chart, 111 linked years (sitemap rule), data intro; linked from homepage + sitemap 0. Endpoint `/homepage/born-in/summary`. Backend 358 passed, build green. Prod tag push needed Alex's explicit go (auto mode blocks `git push origin v*`).
- Open on born-in: adult/exploitation films in "Films released this year" (e.g. 1987), junk years `/born-in/1025|2030|2084` are 200 + indexable, Lise Davidsen shown deceased (likely false death), intro sentence on the hub reads clunky.

## Release 2026-10-06 — v1.267.38: age in brackets + birth-year cohort block on person pages; sqlalchemy<2.1 pin (2.1 would have broken the next build).

## Release 2026-09-24 — v1.267.37: curated sitemap (1,500 movies + year/cause hubs). GSC resubmission pending on Alex.

## Release 2026-09-21 — v1.267.36 on prod
- All audit fixes + crawler-access + indexable-only image downloads are LIVE. `worker-images` running. /data 57 %.
- Open: adult titles in the indexable set/sitemap (>=1,226); false-death cleanup script not yet run; July search drop unexplained (needs GSC exports).

## Incident 2026-09-17 — /data full again (see log)
- Media 51 GB = TMDb JPEGs (posters w500 19 GB / w300 8 GB, profiles w342 8.6 GB / w185 3 GB, wiki portraits 5.4 GB); WebP display set 0.25 GB.
- Log rotation now on (prod override + compose files on develop). Staging stack is DOWN; deploy is manual (Actions → "Deploy → Staging").
- 2026-09-17 evening: images for noindex titles/persons deleted (24 GB, now 57 % used); `worker-images` is STOPPED until the
  indexable-gated download code (develop 825e3d9) reaches prod — then purge `images` queue and start it.
- Decision pending: serve TMDb CDN instead of local JPEGs for the rest (~25 GB) / expand volume.

## Audit 2026-09-14 (Claude Code, with server access)
- Full findings + fix status: [[stillcasting-bug-audit-2026-09-14]]. Fixes merged to `develop` 2026-09-14 (staging); prod not tagged;
  prod data cleanup script `bin/stillcasting-revert-false-deaths.sh` awaiting Alex. Workers confirmed RUNNING; `/data` at 92 %. Jeremy Thomas duplicate = false death
  from the Wikipedia deaths checker (name-only match, DOB-less shells skip the birth-year gate); recurring (Terence Donovan 07-19, ~10 more).

## External check 2026-09-14 (from Cowork; no server access)
- Site up; homepage stats: 283,564 titles / 1,154,852 cast / 72% alive / 87,090 deceased.
- Data is FRESH — "Remembered This Week" has deaths dated up to 2026-09-13 → workers are running again (contradicts
  the 2026-08-28 "workers stopped" state above; server-side confirmation still needed: /data headroom, worker status).
- robots.txt: Allow / (blocks /api/); citation bots allowed, training/SEO bots blocked; sitemaps at `/sitemap/0..4.xml`
  (`/sitemap.xml` and `/sitemap-0.xml` are NOT valid paths). `/sitemap/0.xml` = 28 static URLs, latest lastmod 2026-06-06.
- **Data-quality finding**: `/persons/jeremy-thomas` (1 credit, "Not Quite Hollywood" 2008, no bio, death 2026-09-12)
  vs `/persons/jeremy-thomas-2` (the producer, b. 1949-07-26, death 2026-09-11 Oxfordshire). Looks like a duplicate
  TMDb entity fused with the same death via name match, with a date off by one day — candidate for the record-linkage /
  false-death checks in [[pipeline-science]]. Both appear on /died-this-week.
- `dev.stillcasting.app` still resolves and serves something (binary/non-HTML response to the fetcher) — lock-down
  item remains open.
- Network note: stillcasting.app is blocked by the Cowork proxy (curl from both cloud and Mac VM → 403); only the
  WebFetch tool reaches it. SSH to the OCI box is impossible from Cowork — use Claude Code / Terminal on the Mac.
