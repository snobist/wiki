# Index

Catalog of every page. One line each. Update on every ingest. (Wiki root: `~/Documents/wiki`; contract: `../SCHEMA.md`.)

## Core
- [[overview]] — who Alex is, active threads, current priorities. Read second.
- [[conventions]] — how Alex wants sessions to behave and how the wiki is kept. Read third.
- [[access]] — service → auth route → credential pointer table. Read before asking about keys.
- [[environment]] — machines (new Mac `alexgrtsenko`, old Mac paths are stale), folders, tooling, where sessions run.
- [[log]] — chronological record of operations.

## Projects
### Oracle Field Service (day job) — `projects/oracle-ofs/`
- [[oracle-ofs-index]] — hub: team, repos, Jira, Confluence/Slack/Grafana access, automations.
- [[ofs-repos]] — local OFS repo checkouts and owners.
- [[jira-workflow]] — bug template, @RR@ note template, CLI ticket tools, MR risk review.
- [[confluence-access]] — MCP config, OAuth recovery cookbook, browser fallback.
- [[slack-access]] — browser-derived Slack API auth.
- [[grafana-access]] — Loki queries via Chrome cookie.
- [[ofs-automations]] — 10 Codex automations awaiting re-registration.

### stillcasting.app — `projects/stillcasting/`
- [[stillcasting-index]] — hub + state as of 2026-08-28 (infra: /data full, workers stopped).
- [[seo-indexing]] — indexability system, soft-404 fix, sitemap/robots, canonicals.
- [[backups]] — nightly database backups on the OCI box, how to restore
- [[gsc-performance]] — Search Console timeline; 2026-09-24: site deindexed by Google since Jul 15 (API analysis), GA4 bot noise, proposal.
- [[proposals]] — change proposals with status.
- [[pipeline-science]] — survival modelling, death-data fusion, false-death risk.
- [[growth-runbook]] — procedure for the scheduled 2-day growth run (data pull, health, one safe change, test, deploy, report).
- [[backlinks-outreach]] — /last-survivors data page + fact-checked claims, ranked outreach targets, pitch templates (2026-10-15; nothing sent).

### financial-research-mas — `projects/financial-research-mas/`
- [[financial-research-mas-index]] — hub + state as of 2026-08-09.
- [[functionality-map]] — MAS pipelines, Telegram commands, jobs, dashboard pages, usage, dead code.
- [[signal-quality]] — track records, calibration, contamination fix.
- [[earnings-scoring]] — decision-aware grading, reaction baseline, direction gates.
- [[infra-deploys]] — OCI/Docker deploy gotchas.

### Other
- [[investing]] — IBKR, options overlays, UCITS bond ETFs, Polish tax.
- [[interview-prep]] — EM job targets, LeetCode practice, conference talk.

## Entities
- [[kh05-team]] — KH05 roster, roles, repo-ownership weights.

## Concepts
- [[humanizer-alex]] — Alex's work voice (skill to port).

## Analyses
- `analyses/stillcasting-growth/` — dated reports from the scheduled growth run (from 2026-10-06).
  - `stillcasting-growth/2026-12-31.md` — no change; GSC 56 impr / 2 clicks (12 and 15 on the last two days), homepage only; human 601/wk (flat), ChatGPT 258 (21 and 27 on 12-29/30), organic 169; cast stories still not indexed; audit 47 of 47, one day-level mismatch (`alain-jerome`, rescan no-op), missed 0 of 310; 48 searches (last_log_id 368), adult titles reachable.
  - `stillcasting-growth/2027-01-01.md` — **homepage and /milestones down since 00:00 UTC** (29 February birthday in the milestone query); fix `6365b6b` on develop, tested, not deployed; GSC 55 impr / 2 clicks; human 632/wk (flat), ChatGPT 250; audit 46 of 46, one day-level mismatch, missed 0 of 311; 7 searches (last_log_id 375); 2 worker tests fail since the year change.
  - `stillcasting-growth/2026-12-29.md` — two runs (second: nothing moved, 0 searches, missed 0 of 288); no change; human 611/wk (+20 %), ChatGPT 282, organic 164; GSC 32 impr / 1 click, homepage only, `/` re-crawled 12-28; cast stories crawled but not indexed; audit 48 of 48, missed 0 of 284; 15 searches (last_log_id 320)
  - `stillcasting-growth/2026-12-27.md` — no change; ChatGPT 162 → 220 (42–55/day), human 512/wk (+24 %); GSC 43 impr / 3 clicks, homepage only; cast stories crawled 12-26, not indexed; audit 51 of 51, missed 0 of 293; 59 searches (id 305), Dracula 1931 missing.
  - `stillcasting-growth/2026-12-25.md` — no change; ChatGPT back (125 → 162, 53/day on 12-23), organic 137 (highest), human 413/wk (+17 %); GSC 43 impr / 2 clicks, homepage only; audit 53 of 53, no false deaths; missed 0 of 308; 20 searches (last_log_id 246), none empty.
  - `stillcasting-growth/2026-12-23.md` — no change; ChatGPT 173 → 125 (no fault found), organic 116 (highest), human 356/wk; GSC 38 impr / 3 clicks, homepage shown for generic "who is alive" queries; audit 56 of 56, no false deaths; missed 0 of 318; HTML scraper on ~11k addresses; 36 searches (last_log_id 226), 4 empty.
  - `stillcasting-growth/2026-12-21.md` — no change; ChatGPT visits −30 % (cause unknown, no fault found), human 389/wk, organic 97; GSC 22 impr, `/` re-crawled 12-20; audit 56 of 56, no false deaths, Thunberg date gone from TMDb; image scraper on ~17k addresses; 15 searches (last_log_id 190), none empty.
  - `stillcasting-growth/2026-12-19.md` — no change; Mac slept through the run, false-death checker passed on 7 of 63 rows (redone: no false deaths); human 454/wk, GSC 14 impr; scraper 23.230/16; 32 searches (last_log_id 175), none empty.
  - `stillcasting-growth/2026-12-17.md` — no change; **Greta Thunberg shown dead (TMDb vandal date, needs Alex)**; human 470/wk (engaged flat), GSC 17 impr, `/` re-crawled 12-17; Google Cloud scraper 57k req/h; 71 searches (last_log_id 143), half adult, Wild One query missed.
  - `stillcasting-growth/2026-12-15.md` — no change; people +5 % (organic + AI 347), Google flat; audit: Bostan date moved to TMDb's by the rescan; 16 searches, typo tolerance lost 2.
  - `stillcasting-growth/2026-12-13.md` — GSC 25 impr / 2 clicks, nothing re-crawled; human 559/wk (+5 %, organic+AI 329, +9 %); audit 4 day-level mismatches (rescans no-op), 1 unconfirmed; missed 0 of 303; 19 searches (last_log_id 56); no change; Mac asleep on battery, audit run on the box.
  - `stillcasting-growth/2026-12-11.md` — GSC 36 impr / 3 clicks, three person pages got a first impression (12-08); human 538/wk (+13 %, organic+AI 302, +6 %); audit same 6 day-level mismatches (rescans no-op); missed 0 of 300; 12 searches (last_log_id 37, "marry pop" missed Mary Poppins); no change.
  - `stillcasting-growth/2026-12-09.md` — GSC 34 impr / 2 clicks (`/` only); human 481/wk (+16 %, organic+AI flat at 284); audit 6 day-level mismatches (1 fixed by rescan); missed 0; first search-log section (25 searches, last_log_id 25); shipped `/favicon.ico` in v1.267.109.
  - `stillcasting-growth/2026-12-07.md` — GSC 27 impr / 1 click (`/` only, re-crawled 12-06); real human 277/wk (+26 %, ChatGPT 192); audit same 3 day-level mismatches (rescans no-op); missed 0 after fixing the audit script's month blind spot; prod checker shares it, needs Alex; no change.
  - `stillcasting-growth/2026-12-05.md` — GSC 15 impr / 1 click (`/` only); real human 219/wk (+13 %, AI 141); audit 3 day-level mismatches (rescans no-op, needs Alex); missed 0; no change (develop holds unreleased homepage redesign).
  - `stillcasting-growth/2026-12-03.md` — GSC 12 impr / 1 click flat; real human 193/wk (+25 %, AI 117); audit 5 mismatches (1 fixed by rescan, 4 needs Alex); missed 0; no change.
  - `stillcasting-growth/2026-12-01.md` — GSC 9 impr / 2 clicks flat; real human +38 % (AI 78, organic 76); OAI-SearchBot burst ended; audit 3 day-level mismatches (rescans no-op, needs Alex); no change.
  - `stillcasting-growth/2026-11-29.md` — GSC 8 impr / 2 clicks flat; post-11-28-incident box healthy; OAI-SearchBot ~11k/h unthrottled; audit 2 day-level mismatches (rescans no-op, needs Alex); no change.
  - `stillcasting-growth/2026-11-27.md` — GSC 8 impr / 2 clicks; OAI-SearchBot ~10k/h left unthrottled; audit 1 mismatch rescanned; no change.
  - `stillcasting-growth/2026-11-25.md` — GSC 5 impr / 1 click, sitemap re-fetched; audit clean; numeric person URLs OK; no change.
  - `stillcasting-growth/2026-11-23.md` — GSC 10 impr flat, no re-crawls; audit: yevhen-shakh date fixed by rescan; /data 75 %; no change.
  - `stillcasting-growth/2026-11-22.md` — GSC 11 impr flat, `/` re-crawled 11-20; audit: 2 WIKIDATA_MISMATCH rescanned (ray-tintori date refreshed, yevhen-shakh needs Alex); no change.
  - `stillcasting-growth/2026-11-19.md` — GSC 11 impr flat; audit TMDB_RETRACTED was a checker false positive (real deaths, Wikidata via IMDb id) → no rescan, checker fixed; scanner guard ↔ IMDb sync flip-flop on ~400 persons, needs Alex; no change.
  - `stillcasting-growth/2026-11-17.md` — GSC 9 impr, 6 pages (first deep pages since 10-17); audit: same 2 TMDB_RETRACTED as 11-15 came back without provenance → rescan reverted again, needs Alex; no change.
  - `stillcasting-growth/2026-11-15.md` — GSC 5 impr; sitemap re-fetched 11-14; audit: 2 TMDB_RETRACTED reverted by rescan; Lightpanda gone; no change.
  - `stillcasting-growth/2026-11-11.md` — GSC 4 impr; Google re-crawled `/` 11-10; ClaudeBot Crawl-delay works (39k → 1.8k req/h); audit 47 OK + eddie-deezen UNCONFIRMED (pop 1.7); no change.
  - `stillcasting-growth/2026-11-09.md` — GSC 3 impr (`/` only); no re-crawls; audit 46/46 OK; ClaudeBot 39k req/h → robots Crawl-delay 2 (v1.267.70, deployed).
  - `stillcasting-growth/2026-11-07.md` — GSC 14 impr; Google re-crawled `/` + Terminator; audit 55/55 OK; Lightpanda swarm → 00:32 UTC 502 minute (nginx worker_connections); no change.
  - `stillcasting-growth/2026-11-05.md` — GSC 19 impr; Google re-crawled `/` 11-05, Googlebot ×22; audit clean (2 checker FPs); no change. Addendum: v1.267.69 Next 14.2.35 + checker precision fix.
  - `stillcasting-growth/2026-11-04.md` — GSC 21 impr; sitemap index fetched 11-03, no page re-crawls; audit clean (2 checker FPs); no change.
  - `stillcasting-growth/2026-11-03.md` — GSC 21 impr; nothing re-crawled; PerplexityBot 4.7k/h burst (under threshold); audit clean, emmy-williams 2060 persists; no change.
  - `stillcasting-growth/2026-11-01.md` — GSC 17 impr; nothing re-crawled; bingbot ×10; audit: Emmy Williams dated 2060 (FUTURE_DATE, needs Alex); no change.
  - `stillcasting-growth/2026-10-31.md` — GSC 14 impr; nothing re-crawled; organic 108 sessions; audit clean; no change (7 tv-player commits unreleased on develop).
  - `stillcasting-growth/2026-10-29.md` — GSC 10 impr; nothing re-crawled; organic Bing/Yahoo/DDG 99 sessions; audit clean (adam-wolke checker FP); no change.
  - `stillcasting-growth/2026-10-27.md` — GSC 9 impr; nothing re-crawled; GA4 bot flood gone; audit clean; no change (on-site levers exhausted, scope question to Alex).
  - `stillcasting-growth/2026-10-25.md` — GSC 23 impr; nothing re-crawled; sitemap index fetched 10-24; audit clean; no change (7 foreign commits on develop).
  - `stillcasting-growth/2026-10-23.md` — GSC 20 impr; Google re-crawled `/` 10-23; Tencent 403s −93 %; audit clean; no change (develop holds 14 unreleased foreign commits).
  - `stillcasting-growth/2026-10-21.md` — flat GSC (17 impr); Godfather re-crawled 10-20; Tencent block cut GA4 Singapore junk to ~0; audit clean (Bracardi date refreshed); no change.
  - `stillcasting-growth/2026-10-19.md` — GSC 17 impr (deep pages back on 10-17); false-death audit clean; /last-survivors double period fixed (v1.267.54); Tencent scraper → GA4 199k-session spike.
  - `stillcasting-growth/2026-10-17.md` — flat; GA4 CN/SG bot surge; /born-in junk years (1025, 2084…) now noindex (v1.267.52, deployed unattended).
  - `stillcasting-growth/2026-10-15.md` — flat; homepage links /deaths/<year> + top /cause pages (v1.267.50, deployed unattended).
  - `stillcasting-growth/2026-10-13.md` — flat; /statistics links recent years to /deaths/<year> (v1.267.49, deployed on Alex's go).
  - `stillcasting-growth/2026-10-12.md` — flat metrics; /statistics cause rows now link /cause/* (v1.267.48); predeploy harness fixes.
  - `stillcasting-growth/2026-10-09.md` — 5 hubs re-crawled 10-08, still not indexed; /spanning-generations now SSRs 30 entries (v1.267.47).
  - `stillcasting-growth/2026-10-07.md` — no change; v1.267.39 verified live; GSC/inspection flat; openclaw + Kasm restart loops on the box.
  - `stillcasting-growth/2026-10-06.md` — first run: Google still 0 (only `/` re-crawled); fixed 404 default og:image/Organization logo (v1.267.39).
- [[mas-backtest-data-inventory-2026-10-13]] — what data MAS has for system testing; what's backtestable vs forward-only; gaps.
- [[kaufman-tsam-review-for-mas-2026-10-13]] — Kaufman Trading Systems and Methods, chapter-by-chapter vs MAS: test harness, volatility units, risk layer.
- [[private-investor-reporting-practices-2026-10-01]] — how private/family-office systems report: policy, cadence, exception alerts, behavioural evidence.
- [[mas-change-proposal-2026-09-27]] — MAS: prioritised change proposal P0–P3 + decisions needed.
- [[mas-news-collector-review-2026-09-23]] — MAS news collector: reliability, filter, clustering, per-source signal outcomes.
- [[mas-pruning-review-2026-09-23]] — MAS: dead code, runs with no payoff, broken perf stats, proposed schedule.
- [[jev-laya-for-mas-2026-09-23]] — Jev/Laya decision models vs MAS: where they fit, the Laya-on-earnings-history experiment.
- [[stillcasting-duplicate-pairs-2026-12-27]] — 23 same-name, same-birthday pairs with one dead and one living record: 9 same person, 11 different, 3 unclear.
- [[stillcasting-bug-audit-2026-09-14]] — full site/code/prod audit: false-death matcher bug (Jeremy Thomas), sitemap >50k URLs, robots.txt shadowing, 30+ findings.

## Personal
- [[tenerife-cruise-2027]] — Jan 2027 cruise dates and flight plan.
- [[transport]] — e-scooter.

## Raw sources (not pages)
- `raw/codex-memories/` — 2026-08-31 Codex bundle memory/access notes, templates, team JSONs, workspace AGENTS.md.
- `raw/project-wikis/` — frozen originals of the two per-project wikis (with their full logs).
