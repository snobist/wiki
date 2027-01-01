# Log

## 2027-01-01 — release | stillcasting v1.267.144: FAQPage structured data on every cast story
- `articles/[slug]/page.tsx` adds a FAQPage block built from the printed "Questions people ask" (`plainText()` in `content/articles/cast.tsx` strips links and italics), so answers follow the database like the page does. Alex's go-ahead.
- Harness: 508 backend / 48 worker / 227 jest (16 new, one per story) / build OK. Live: parsed on 3 stories, question counts match, no markup in answers.
- Not checked: Google's Rich Results Test. Google shows FAQ rich results only for a few government and health sites since 2023, so expect no visible change in Google; the data serves Bing and AI crawlers.

## 2027-01-01 — release | stillcasting v1.267.142 + .143: American Pie story; articles newest first, /articles scales
- v1.267.142: `/articles/american-pie-cast` ("Where Are They Now?" framing, Alex's request: what happened to the actors, same page layout). 39 main cast, 37 alive, 2 dead. `shortTitle` now also strips ": Where/What…". Also carries the two January test fixes.
- v1.267.143: `ARTICLES` is sorted newest first (add new stories at the end of `WRITTEN` in `content/articles/index.ts`). `/articles`: card grid (1–3 columns), pages of 24 (`?page=N`, 404 past the end), "All cast stories, A to Z" link list on every page. Homepage names the 20 newest (`HOME_STORIES`), each story links the 8 newest others (`MORE_STORIES`) + "All cast stories".
- Harness: 508 backend / 48 worker / 211 jest / build OK. Live checked in the browser at 1680 px and phone width.
- Gotcha: a Next page component must not give its props a default (`= {}`); jest passes, the build fails.
- Open: FAQ sections have no FAQPage structured data; Alex to request indexing for the new stories.

## 2027-01-01 — infra | outside check of stillcasting.app on the home router
- `/jffs/scripts/sitecheck.sh` on the RT-BE92U (master copy `bin/router-sitecheck.sh`), cron `sitecheck` every 5 min, re-registered by one line added to `/jffs/scripts/services-start` (backup `/jffs/services-start.bak.202701011400`, and `~/Documents/router-backups/jffs-scripts.202701011353.tgz`).
- Checks homepage, `/api/homepage/milestone-birthdays`, an article, a film page, a person page, search, `/api/health`: 200 within 15 s plus expected text. Two failed runs in a row → Telegram via @stillcasting_bot; hourly reminder; one "back up" message. Silent when the home line is down.
- Bot token + chat id copied from the box `.env` to `/jffs/configs/sitecheck.env` (600) on the router, Alex's choice. `--status` prints, `--test` sends a test; last run in `/tmp/sitecheck/last`.
- Tested: test message sent; simulated failure alerted on run 2 only and cleared on recovery; cron run seen 13:55. Not tested: a reboot of the router.
- Not done (Alex: router only for now): the detailed check on the server.

## 2027-01-01 — incident | stillcasting homepage down since New Year, fixed in v1.267.141
- Cause: `/api/homepage/milestone-birthdays` built `MAKE_DATE(2027, 2, 29)` for a living person born on 29 February (1932 + 95) → HTTP 500, and the homepage timed out. Other pages and `/api/health` stayed up. Not caused by v1.267.140.
- Fix 6365b6b (first of the month + day - 1) was committed on develop at 09:54 UTC by another session but not released; released as v1.267.141 about 12:25 UTC. Homepage 200, endpoint 200, no more errors in the backend log.
- Two worker tests failed only because of the date (January reads last year's page too; a fixture's age no longer fitted 2027). Test-only fixes 3534593, e8b2e89 on develop, not tagged. Harness: 508 / 48 / 205 / build OK.
- Open: health check looks only at `/api/health`, so a dead homepage is not noticed; no alert exists.

## 2027-01-01 — growth | homepage down since midnight UTC (leap-day bug), fix on develop not deployed
- `/` and `/milestones` time out since 2027-01-01 00:00 UTC: `/homepage/milestone-birthdays` 500s on `MAKE_DATE(2027, 2, 29)` (born 1932-02-29, turning 95). `/api/health` stayed 200.
- Fix `6365b6b` on `develop` (first of month + day − 1) with a test; box harness: backend 508 passed, jest 205 passed, build ok. NOT deployed (unhealthy site = report only). Alex: release as v1.267.141.
- Two worker tests in `test_wikipedia_deaths_matching.py` fail since the year change (not touched). Prod deaths checker handles 2027 fine.
- Audits: 46 deaths, 1 day-level mismatch (alain-jerome, rescan no-op), 0 missed of 311. Searches: 7 new, last_log_id 375. Report: `analyses/stillcasting-growth/2027-01-01.md`.

## 2026-12-31 — release | stillcasting v1.267.140: Terminator cast story
- New article `/articles/terminator-cast` (The Terminator + Terminator 2; `frontend/src/content/articles/terminator.tsx`), Alex's request. 37 main cast: 17 alive, 11 dead, 9 unverified.
- Harness: 507 backend / 48 worker / 205 jest / build OK. Live: 200, canonical, Article JSON-LD, in sitemap/0.xml, llms.txt, /articles, homepage.
- The tag also released f0d0c28 (social: sarcastic third version for outreach replies), which another session had left on develop.
- Harness note: start it as `nohup bash ~/.dev-round/predeploy.sh` (the file is no longer executable).
- Open: Alex to request indexing in Search Console.

## 2026-12-31 — growth | stillcasting run 46: Google impressions 32 → 56 (homepage only), ChatGPT halved for two days, no change
- Report: `analyses/stillcasting-growth/2026-12-31.md`. Prod v1.267.139, healthy, backup ok. Nothing released.
- Human sessions 605 → 601; ChatGPT 21 and 27 on 12-29/12-30 after six days at 37–53. Cast stories still "Crawled - currently not indexed" (call it about 01-05).
- False-death audit 47/47: one day-level WIKIDATA_MISMATCH (`alain-jerome`, 12-30 vs 12-29), rescan queued, no change. Missed deaths 0 of 310.
- Searches: 48 new (last_log_id 368), 36 opened, 2 not found (film + actor in one query). Three adult titles reachable from search: for Alex.
- Open: year rollover of the deaths checker on 01-01, to be checked by the next run.

## 2026-12-29 — release | stillcasting v1.267.139: false-death fixes from the audit (Alex: "Fix false deaths")
- Audit findings 12 and 16 (commits 0f210bc…4c3a96f). Alex chose both rules.
- Scanner: a TMDb death of a person with popularity 5+ needs IMDb's death list or Wikidata, whatever the claimed date (the old 7-day window was keyed on the date the vandal picks). Wikidata is now also asked by IMDb id. Fresh date: re-scan in 6 h; old date: next regular scan, logged, not published.
- Wikipedia deaths page: popularity 5+ is published at once if Wikidata has the death, else after the line has stayed 2 hours (Redis `wp_deaths_hold:<year>`). Everybody else as before.
- Withdrawal: a death published from that page alone in the last 7 days (`wp_deaths_written_at:<year>`) is withdrawn when the line is gone on two runs in a row and TMDb, IMDb and Wikidata all show no death; a source that does not answer = retry. Provenance `wikipedia_retraction`. Deaths published before this release are never withdrawn.
- Harness green: 507 backend, 48 worker, 200 jest, build OK. Live: checks verified in the worker (Rickman confirmed, Willis and Gadot not); the hourly task ran clean on the new code (held 0, withdrawn 0). A real hold or withdrawal has not happened yet, so those paths are tested only by unit tests.
- Known cost: a well-known person whose real death only TMDb reports stays unpublished until IMDb or Wikidata has it. About 580 persons have popularity 5+; 7 such deaths came from the Wikipedia page in 60 days.

## 2026-12-29 — release | stillcasting v1.267.138: backend refuses to start on placeholder admin secrets
- Alex set a new `ADMIN_PASSWORD` and `JWT_SECRET_KEY` on the box with the new command `stillcasting-set-admin-secrets` (`bin/stillcasting-set-admin-secrets.sh`, linked in `~/.local/bin`; `--check` reports the state without printing values, `--key-only` rotates the signing key). This closes audit finding 3.
- Commit 0508f75: `require_real_admin_secrets()` in `config.py`, called first in `main.py`; stops the server when either value is empty or `change-me-before-deploy`. Harness green: 501 backend, 39 worker, 200 jest, build OK. Live: health 200, 0 restarts, check refuses the placeholder. Dev site rebuilt so it no longer runs on the old values.
- All six high findings of the audit are now closed. Open: 18 mediums, 84 lows (`~/security-audit-skill/stillcasting/run-1/FINAL-REPORT.md`).

## 2026-12-29 — release | stillcasting v1.267.137: fixes for the audit's high findings (Alex: "Fix the highs")
- Commit 1398aa3. Frontend: every JSON-LD block goes through `jsonLdHtml()` (`frontend/src/lib/jsonld.ts`, escapes `<`, `>`, `&`); sitemap encodes title slugs. Backend: `POST /import-jobs` accepts only a numeric TMDb id. FoodFit (sw kcal-v34): `date`/`meal`/`mode` from the address validated, Back link escaped. Split Money (sw split-money-v11): `ret` must be an existing group id, Back link escaped.
- Harness green: 491 backend, 39 worker, 200 jest, build OK. Verified live: JSON-LD blocks parse and hold no raw `<`; a non-numeric import id gets 422; new PWA files served.
- Covers audit findings 1, 2, 4, 5, 6 and mediums 20, 23, 24, 25. NOT fixed: finding 3 (production still on the placeholder admin password and signing key; Alex must set new values in the box `.env`, then a startup check can be added). 21 other mediums and 84 lows open; report in `~/security-audit-skill/stillcasting/run-1/FINAL-REPORT.md`.

## 2026-12-29 — audit | stillcasting: Cloudflare security-audit skill, full plan, on commit e8b4563
- Skill installed at `~/.claude/skills/security-audit` (from github.com/cloudflare/security-audit-skill, commit ff8913c). Source-code audit, not a live scan. All files in `~/security-audit-skill/stillcasting/run-1/` (outside the repo and OneDrive; lists unfixed defects, keep private): `FINAL-REPORT.md`, `report/findings.json`, `report/baseline.json`.
- Result: 112 findings (0 critical, 6 high, 22 medium, 84 low), 27 primitives, 64 facts for the owner, 5 refuted. About 160 sub-agents, about 16.5 M sub-agent tokens; it used up one 5-hour limit. Reviewers ran at effort medium as sub-agents of the session (the Claude CLI cannot use the app's sign-in), so read-only was by instruction only; some used read-only shell commands.
- Report is marked INCOMPLETE by the script: dependency check read nothing from `social/requirements.txt`; cross-unit round 2 not run (needs library sources downloaded); variant search capped at 10 of 24.
- Finding 3 (admin password / signing key) was checked read-only on the box and holds in production: needs Alex now. Nothing fixed yet.

## 2026-12-29 — release | stillcasting v1.267.136: llms.txt entries are Markdown links (Alex: "Fix llms.txt")
- Lighthouse's agentic-browsing audit said "File does not appear to contain any links": the entries were bare URLs. Now `- [name](url): notes` for the 9 key pages and all 14 cast stories (`frontend/src/app/llms.txt/route.ts`, commit e8b4563); the `/persons/{slug}` and `/titles/{slug}` patterns moved to the Format section. Test in `article-seo.test.tsx`. Harness green: 483 backend, 39 worker, 197 jest, build OK. Live: 23 links.
- Open: Alex re-runs Lighthouse to confirm the audit passes (not re-run by Claude). Other Lighthouse items left as they are: Next.js CSS, GA tag weight, TMDb poster size.

## 2026-12-29 — release | stillcasting v1.267.135: Home Alone and Die Hard cast stories live (Alex: "Publish both")
- `/articles/home-alone-cast` and `/articles/die-hard-cast` (commits ff720c6, f35bad6). Harness on f35bad6 green: 483 backend, 39 worker, 197 jest, build OK. Live: both 200 as Googlebot, self-canonical, Article JSON-LD; 14 article URLs in sitemap 0, on the homepage and in llms.txt. Images pruned, `/data` 58 %.
- Open: Alex requests indexing for the two new URLs and the eight never-crawled stories, and resubmits the sitemap. Career details not source-checked. Lighthouse (Alex's screenshots): llms.txt has bare URLs, the audit wants Markdown links — small fix offered, not done.

## 2026-12-29 — content | stillcasting: Home Alone and Die Hard cast stories written, on dev, NOT published
- Alex: "write two more articles today" (Home Alone, first two films; Die Hard series). `frontend/src/content/articles/home-alone.tsx` (`/articles/home-alone-cast`, 2 films, 26 main actors, 19 alive) and `die-hard.tsx` (`/articles/die-hard-cast`, 5 films, 92 main actors, 60 alive, 10 unconfirmed). Commits ff720c6 + f35bad6 on `develop`, pushed.
- Harness on ff720c6: 483 backend, 39 worker, 197 jest, build OK. f35bad6 changes one FAQ sentence only and was not re-tested. Both pages 200 on dev.stillcasting.app:8081.
- Open: Alex's "publish" (next tag after v1.267.134; re-run the harness first). Career details are from general knowledge, not source-checked. Then request indexing for the two new URLs plus the eight stories Google has never fetched (list in `analyses/stillcasting-growth/2026-12-29.md` follow-up: 2001, Dollars, Once Upon a Time in the West, Psycho, GBU, Great Escape, Karate Kid, Sound of Music).

## 2026-12-29 — ops | Weekly OCI disk backups on
Policy `weekly-keep-2` on both volumes plus two first backups ([[backups]]). On 12-28 a CLI login landed in the work tenancy; two create requests were refused there, nothing made.

## 2026-12-29 — growth | stillcasting run 45 (second today): no change; nothing moved since the morning run
- Same data windows as run 44, so identical numbers: human 611/wk, GSC 32 impressions / 1 click, `/` only; nothing re-crawled; cast stories still "crawled, not indexed".
- Audit 48 of 48, no false deaths, no rescan; missed 0 of 288. Site healthy on v1.267.134, `/data` 58 %, backup 8 h old.
- 0 new searches (last_log_id still 320); Caddy shows only the Threads bot on `/api/search`. Appended to `analyses/stillcasting-growth/2026-12-29.md`.

## 2026-12-29 — growth | stillcasting run 44: no change; human traffic +20 %, Google still homepage only
- Human sessions 508 → 611 a week; ChatGPT 220 → 282 (37–53 a day for six days), organic 142 → 164 (best day 35 on 12-27). GSC 32 impressions / 1 click, `/` only; `/` re-crawled 12-28. Four cast stories still "crawled, not indexed" (crawled 12-26).
- Audit 48 of 48, no false deaths (2 obscure unconfirmed, no rescan queued); missed 0 of 284. Site healthy on v1.267.134, `/data` 58 %, backup 7 h old. 82.80/16 scraper stopped on its own.
- 15 searches (last_log_id 320), 13 opened, 1 empty (typo "leave vit to beaver"). *Dracula* (1931) is now in the database. Report: `analyses/stillcasting-growth/2026-12-29.md`.

## 2026-12-28 — release | stillcasting v1.267.134: seven more names in "Remembered in 2026" (Alex: "Add all seven")
- Frankie Valli, Geneviève Bujold, Lance Henriksen, Stacy Keach, Tom Skerritt, Eric Dane, James Van Der Beek, with captions written by Claude (`backend/src/stillcasting_api/remembered.py`). The list now has 19 names.

## 2026-12-28 — release | stillcasting v1.267.133: Clint Eastwood added to "Remembered in 2026" (Alex: "missing Clint")
- He died 2026-12-22 and was `deceased` in the database from the Wikipedia check (TMDb and Wikidata agree), but the homepage list is hand-curated (`backend/src/stillcasting_api/remembered.py`) and nobody had added him. Caption: "The Man with No Name · Dirty Harry".
- Gap: nothing prompts for a new entry when a very famous person dies. The candidates script (`bin/stillcasting-remembered-candidates.py`) also lists, not added: Frankie Valli (12-20), Geneviève Bujold (12-18), Lance Henriksen (12-17), Stacy Keach, Tom Skerritt, Eric Dane, James Van Der Beek. Alex decides.

## 2026-12-28 — release | stillcasting v1.267.132: a title followed by its year finds that film (Alex: "2. fix")
- "frankenstein 1931" found nothing although the film exists (growth run 43). Now, when a search finds no title and ends in a year, the name is searched and that year comes first, then a year either side, then the rest (`search_service._split_year`, `search(..., _year)`). Its cast leads the actors.
- Titles that end in a year ("Wonder Woman 1984", "Blade Runner 2049") are found as typed, as before. Tests in `backend/tests/test_search_ranking.py`. Harness green: 483 backend, 39 worker, 187 jest, build OK.
- Also released with it: two Threads bot commits from other sessions (80a560e, c732646). Still open from run 43: *Dracula* (1931) missing, `cherry-potter` pair, 82.80/16, deaths checker on 01-01.

## 2026-12-27 — ops | Nightly database backups on the OCI box
Set up and restore-tested (Alex's ask): [[backups]]. Open: no copy off the server yet.

## 2026-12-27 — query | OCI box: state and backups
Two disks, not mirrored: `sda` 47 G system, `sdb` 75 G `/data` (all of Docker, all databases). OCI: no backup policy on either volume, no boot volume backup; the only data-volume backup is `StillCastinBackup`, 2026-06-03. No dump job on the box. Nightly `pg_dump` proposed to Alex, not set up.
`kasm_db` main process has used ~1 core since about 2026-12-04 (restart proposed). `oci` CLI works after `oci session authenticate`; "port 8181 in use" = an older login attempt still running.

## 2026-12-27 — ops | stillcasting: 1,450 more films and 1,180 series imported
Same method and cause as the entry below (Alex's go). The 10,000 most rated films (381+ votes) and the 5,000 most rated series (87+ votes) on TMDb are now all in the database with a cast; recount shows 0 missing. 12,016 new people scanned. No code change.

## 2026-12-27 — ship | stillcasting v1.267.131: films ranked by TMDb votes; 851 missing films imported
Known for = `titles.vote_count` (new, migration 0034) x size of the part, a series counts x8, two per film series; filmography within a year: real parts by votes, then appearances as oneself. Votes refresh weekly (`refresh_title_votes_task`, Sun 04:20 UTC, ~2.5 min).
Imported (Alex's go) all 851 of the 5,000 most rated films that were absent or without cast, by setting their cancelled jobs back to `pending` in batches; ~5,000 new people scanned. Import itself does not cascade (one title, max 50 credits per job).
Open: the other ~287,000 cancelled jobs stay cancelled and `import_filmography` still never retries a failed job.

## 2026-12-27 — query | stillcasting: well-known films missing from the database
Found via Ralph Fiennes (no In Bruges, The English Patient, Conclave). The import-cascade cleanup of 2026-09-09 set 291,007 movie and 38,919 series jobs to `failed`; `import_filmography` skips a title that has any job, failed ones too, so they are never retried.
Of the 5,000 films with most TMDb votes 851 are absent or have no cast (82 of the top 1,000: Wonder Woman, Get Out, 1917...). Known-for order also favours new releases (current `popularity`, no vote count stored). Fixed the same day, see the entry above.

## 2026-12-27 — ship | stillcasting v1.267.129, "Known for" row on actor pages
Up to 8 famous films/series above the filmography, each with "7 of 48 alive" (same counting rule as the film's page). `backend services/known_for.py`: TMDb popularity x size of the part; no self/archive/host roles, no series guest spots, none for fewer than 3 titles. v1.267.130: compact on desktop (`ui-rail--compact`, 8 in one line, 527 → 386 px; Alex's ask), phone unchanged. Closes the open item below.

## 2026-12-27 — ship | stillcasting v1.267.128, article SEO + clickable photos
Four SEO gaps fixed ([[seo-indexing]]); in articles the actor's photo now opens the actor (reader feedback).
Open: "known films" row on actor pages (same reader). Ranking tried read-only: `popularity` × billing weight, no self/archive roles, gives sensible picks. Alex undecided.

## 2026-12-27 — query | SEO check of the stillcasting articles
On-page clean; 5 of 13 URLs crawled but not indexed, 8 unknown to Google. Details in [[seo-indexing]]. Small fixes offered to Alex, none made.

## 2026-12-27 — growth | stillcasting run 43: no change; ChatGPT holds at 42–55 a day, human traffic +24 %
- Human 512/wk (+24 %): ChatGPT 162 → 220, organic 137 → 142, Direct 99 → 136. GSC 43 impr / 3 clicks, homepage only; inspection sample unchanged (eleventh run); the 4 sampled cast stories were crawled 12-26, not indexed yet.
- Audit 51 of 51, no false deaths (1 day-level mismatch, rescan no-op; 2 obscure unconfirmed); missed 0 of 293. Site healthy on v1.267.127, `/data` 56 %; new scraper network 82.80/16 ≈ 4,460 req/h.
- 59 searches (last_log_id 305), 39 opened, 3 empty. *Dracula* (1931) is missing from the database (searched three times); "frankenstein 1931" finds nothing though the film exists. Report: `analyses/stillcasting-growth/2026-12-27.md`.
- No change and no deploy: Mac dozing on battery; cast stories need two runs to read.

## 2026-12-27 — release | Threads bot: "Tune my question" (Alex's ask)
- Button 🎛 under the daily question and `/tuneidea <line>` (alone it asks for the line). Alex writes a rough line; its first word is the tone ("Provocative. ..."), the rest is his idea. The bot finishes it into a normal draft; nothing is posted without his tap. `talk.tune`, `TUNE_SYSTEM`, `bot.tune_post`; edits keep the tone.
- Rule in the prompt: the tone changes how he says it, never how much he claims (first try turned "better for me" into "no Odyssey beats it").
- Telegram command menu set at start (`bot.MENU`). Commit 7b7aa15 on develop; `social/` on the box checked out from develop, so it is staged there until the next site release. Tests: `social/tests/test_tune.py`.

## 2026-12-27 — release | stillcasting v1.267.127: story link moved into the header (Alex: "looks duplicated and not well placed")
- Film pages: one "Read the cast story" button under the intro, no poster or headline. Actor pages: a "Cast stories" row in the details list. The card of .125 is gone.
- Rule for later: do not repeat the page's own poster or title in a card, and keep the cast directly under the header.
- Also fixed: the 2001 story was labelled just "2001" on the homepage and in its breadcrumb.

## 2026-12-27 — release | stillcasting v1.267.125 + .126: story links, living lists checked against the database (Alex's go)
- Links: all 29 films of the 12 cast stories and every actor with a paragraph in one now show "Read the story" (`StoryLinks`, driven by the article's own film list and profiles).
- Lists: every 15 min (cache warmer) and after each Wikipedia death, all cached lists are compared with the database (`worker/.../living_lists.py`); wrong ones are rebuilt at once. Before, only the Wikipedia check refreshed lists (103 of 285 deaths in 60 days came another way), and never Legends, Last survivors, Careers or birth years.
- .125 found 16 wrong lists but left the rebuild to the backend's refresh, which was crowded out; .126 rebuilds them itself. Verified: 13 wrong → 0. Article film data is now cached 15 min, not 1 h.
- Open: 9 living records of people who have died, see [[stillcasting-duplicate-pairs-2026-12-27]]; Alex decides. "38 failed" in the warm-up log is old and harmless (birth years like 1025).

## 2026-12-26 — release | stillcasting v1.267.124: article teasers and descriptions follow the live data (Alex's go)
- `teaser` is now a function of the cast: the hand-written line while it is true, else a live count (`Cast.tally()`). Same for the living names in the descriptions of 2001, Karate Kid and Sound of Music. A test kills every survivor of each article and fails if a teaser still claims somebody is alive.
- `/articles` and each story now read all 29 films (cached 1 h): first load after a deploy 3.6 s, then about 0.2 s.

## 2026-12-26 — release | stillcasting v1.267.123: /last-survivors description from live data (Alex's go)
- It was typed by hand and still named Clint Eastwood (died 2026-12-22) as living. Now built by `lib/lastSurvivors.ts`: Psycho, Vertigo and Dr. No while on the list, then the most popular films. Outreach templates in [[backlinks-outreach]] corrected too.
- Rivals looked at: whosaliveandwhosdead.com (since 1997, 4,213 people, updated 12-24), DMDB gone (dmdb.cc now unrelated), deadoraliveinfo.com broken; in search the competition is IMDb lists, Looper, SlashFilm, AOL/Yahoo, Ranker.
- Same risk, fixed the same evening in v1.267.124: article teasers were plain text, e.g. Psycho's "Vera Miles is the last of the cast".

## 2026-12-26 — release | stillcasting v1.267.122: seven more cast stories live (12 articles)
- On Alex's "Publish all seven" (he chose not to read them on dev first): once-upon-a-time-in-the-west-cast, the-great-escape-cast, 2001-a-space-odyssey-cast, psycho-cast, the-sound-of-music-cast, dollars-trilogy-cast, the-karate-kid-cast. All 200 live; 12 article URLs in sitemap 0, 12 homepage links, 12 posters on /articles.
- Career details in them are from general knowledge, not source-checked. Open: Alex to request indexing in Search Console (12 articles + /articles); "Claude Cardinale" name, Portia Nelson unverified, Kulikovich / Yang Lin TMDb dates.

## 2026-12-26 — release | stillcasting v1.267.121: GBU cast article + posters on /articles; seven more articles on dev
- v1.267.121 live on Alex's "Publish it": `/articles/the-good-the-bad-and-the-ugly-cast` and film posters on the /articles list (`LinkCard poster`, `loadPoster`). Verified live (200, in sitemap and homepage links).
- On develop (2b2723e), on dev, NOT released: seven articles Alex ordered — once-upon-a-time-in-the-west-cast, the-great-escape-cast, 2001-a-space-odyssey-cast, psycho-cast, the-sound-of-music-cast, dollars-trilogy-cast (first two Dollars films), the-karate-kid-cast (four films). Backend 460, worker 21, jest 154, build green. Career details are from general knowledge, not source-checked; Alex reads them on dev first.
- Data oddities seen while writing: Claudia Cardinale is stored as "Claude Cardinale" (slug `claude-cardinale`); Portia Nelson (`portia-nelson-2`, died 2001) is `unverified`; Rada Rassimov's birth date may be her brother's.

## 2026-12-26 — change | stillcasting: media cleanup (78 → 59 %), search v1.267.120, GBU article on dev
- Media cleanup on Alex's go: local paths nulled for 86,557 titles with popularity < 1 and 47,298 noindex persons that TMDb also has a photo for, then 152,589 folders no DB row points to deleted (14 G). 8,429 Wikipedia-only portraits of noindex people kept (no fallback). Old paths and lists in `/home/ubuntu/media-cleanup-2026-12-26/` on the box. A missing local image shows TMDb's copy (`lib/images.ts`, `ui/Photo`); posters are re-downloaded only when an import job finishes for an indexable title, photos of noindex people never.
- Lesson: popularity < 1 also cleared well-known films (Home Alone was 0.9958 that week). They show TMDb's poster. Godfather, Star Wars, Back to the Future had no local path before the cleanup either.
- v1.267.120: search matches typed words that skip words of the title ("the bad the" → The Good, the Bad and the Ugly first; `WORDS_IN_ORDER` in name_index.py, titles only).
- On develop (c8aad8d), on dev, NOT released: article `/articles/the-good-the-bad-and-the-ugly-cast` (Eastwood died 2026-12-22) and film posters on the /articles list (`LinkCard poster`). Tests green (jest 126). Waits for Alex to read.
- Open: Rada Rassimov's birth date in our DB (1938-05-07) is her brother Ivan's on some sources (hers may be 1941); TMDb death dates of Kulikovich and Yang Lin still stand.

## 2026-12-26 — release | stillcasting v1.267.119: deaths checker reads the finished month's page; search knows every film with 100+ votes
- Alex's go ("fix deploy") on the four open items of the 12-25 growth run. Backend 459 + worker 21 passed, jest 121, build green; live 10:30 UTC, verified.
- Checker: also reads "Deaths in <previous Month> <year>" (December 2026 after New Year); month pages use `==November 2026==` headers. 41 late November entries had never been seen. `_wiki_deaths_month_pages` in worker tasks.py.
- Search: `title_votes.json` now 24,044 films (100+ votes, fetched year by year; TMDb discover stops at 10,000) — On the Beach (1959), On the Town (1949) first. `bin/stillcasting-title-votes.sh` fixed (a lost newline had broken it) and extended.
- Scanner fix 2b51635 was already live: another session released v1.267.117/.118 on 12-25/26.
- `oleg-kulikovich`, `yang-lin-3`: almost certainly false deaths. TMDb change log: Yang Lin's date was added 12-19 for 12-20 (a future date); Kulikovich's was changed from 11-22 to 12-18. No obituary anywhere, ru/zh Wikipedia and Wikidata have none, a Taiwan paper wrote about Yang Lin as alive on 12-21. Not changed; Alex to decide (TMDb still carries both dates, so a revert would not hold).
- /data audit (78 %, 54 of 74 G), nothing deleted: media 32.3 G = posters w500 14.5, w300 6.3, profiles w342 7.5, w185 2.7, wiki 1.1, display 0.3. Candidates: files no DB row points to 1.8 G (16,560 poster + 2,259 profile folders); photos of noindex people 2.2 G (55,776 folders, 1.9 G also on TMDb); posters of titles with popularity < 1: 9.6 G (86,523 titles). File list kept on the box: `/tmp/media-files.tsv`, `/tmp/db-titles.tsv`, `/tmp/db-persons.tsv`. Open: Alex's choice.

## 2026-12-26 — release | stillcasting v1.267.118: reworked Harry Potter story, Back to the Future story (Alex's go)
- Live since 00:17 UTC; four cast stories in the sitemap, menu and homepage text. Suites green on the released commit (backend 459, worker 18, frontend 121, build).
- Open: Alex requests indexing for the four article URLs in Search Console. Untracked leftovers from May–June lie in the production checkout (`Dockerfile`, `connectors/persons.py`, `routers/{scanner_service,search_service,tmdb}.py`, `services/persons.py`, `worker/.../Dockerfile`, three `.bak`): not touched, Alex's call.

## 2026-12-26 — draft | stillcasting: Harry Potter story reworked, Back to the Future added (branch `articles`, not live)
- Alex's angle: "Harry Potter: The Boy, and the Cast, Who Survived" (characters who die while their actors live, and the reverse). The Google title and URL are unchanged. New: `/articles/back-to-the-future-cast` (43 main cast, 24 alive, 12 died, 7 unconfirmed bit players).
- On `dev.stillcasting.app:8081/articles`; 121 frontend tests green. To publish: Alex's go → merge into develop, v1.267.118.
- Left out on purpose: the 2026 civil lawsuits around Crispin Glover (allegations, both sides suing).

## 2026-12-26 — release | stillcasting v1.267.117: three cast stories + scanner fix (Alex's go)
- Live since 12-25 23:43 UTC: `/articles`, Harry Potter, original Star Wars and Godfather cast stories; in the sitemap, menu and homepage text. Branch `articles` merged into develop and main.
- Also live: scanner fix of 12-22 (withdrawn deaths without a birthday go back to unverified). Next growth run: check `charles-bernard`, `shelley-elizabeth-skinner`, `alexander-blok`.
- Suites green on the merged commit (backend 459, worker 18, frontend 117, build). Open: Alex requests indexing for the three URLs in Search Console; growth runs should add them to the inspection list.

## 2026-12-26 — draft | stillcasting: articles section with three cast stories (branch `articles`, NOT on production)
- `/articles`, `/articles/{harry-potter-cast-then-and-now, original-star-wars-cast, the-godfather-cast}` in `frontend/src/content/articles/`. Ages, counts and "still alive" come from the title API: a death moves the actor to the losses and drops the "now" text. Main cast = first 20 credited per film.
- Drafts to read on `https://dev.stillcasting.app:8081/articles` (dev frontend now runs branch `articles`; `stillcasting-dev-up.sh` puts it back on develop). 117 frontend tests and the build green. Facts checked against Wikipedia + our DB on 12-25/26.
- To publish: Alex's go, merge `articles` into develop, release v1.267.117 (also carries the undeployed scanner fix), then request indexing for the three URLs in Search Console. Timing: HBO's Harry Potter series started 12-25.
- Found, not fixed: `harry-potter-and-the-prisoner-of-azkaban-2004-movie` stores its 17 leads after the small parts, so its page lists them last. Dates that differ from Wikipedia: Michael Pennington 05-10 (05-07), David Prowse 11-29 (11-28), Roger Lloyd Pack 01-15 (01-16), John Cazale born 12-08 (08-12), Michael Byrne born 1943 (1939), Morgana King born 07-04 (06-04).

## 2026-12-25 — growth | stillcasting run 42: no change; ChatGPT back on 12-23, human traffic +17 %
- Human 413/wk (+17 %): ChatGPT 125 → 162 (53 and 44 on 12-23/24, cause unknown as with the fall), organic 116 → 137 (highest). GSC 43 impr / 2 clicks, homepage only, positions 40–50; sitemap index fetched 12-24; inspection sample unchanged (tenth run).
- Audit 53 of 53, no false deaths (2 day-level mismatches, rescans no-op; 3 obscure unconfirmed); missed 0 of 308. Site healthy, no 5xx; HTML scraper down to ≈ 500/h.
- 20 searches (last_log_id 246), none empty; Christmas-morning sitting of eight classics; "On the Beach" (1959) ranks third under namesakes. Report: `analyses/stillcasting-growth/2026-12-25.md`.
- Open: deaths checker year rollover before 01-01; scanner fix 2b51635 on develop not deployed.

## 2026-12-23 — growth | stillcasting run 41: no change; ChatGPT down again, organic at its highest
- Human 356/wk (−8 %): ChatGPT 173 → 125 (13–22 a day, no fault on our side), organic 97 → 116. GSC 38 impr / 3 clicks, homepage now shown for generic queries ("whos alive", "actors still alive"); inspection sample unchanged (ninth run).
- Audit 56 of 56, no false deaths (2 day-level mismatches, rescans no-op; 3 obscure unconfirmed); missed 0 of 318. Site healthy; image scraper gone, new HTML scraper on ~11k addresses (≈ 3,600 pages/h).
- 36 searches (last_log_id 226), 4 found nothing ("clam bake", a character name, a name in Chinese script, junk). Report: `analyses/stillcasting-growth/2026-12-23.md`.
- Open: deaths checker year rollover before 01-01; scanner fix 2b51635 on develop not deployed.

## 2026-12-22 — fix | Scanner: withdrawn deaths without a birthday (Alex's go; on develop, NOT deployed)
- Guard 2 now also reverts when TMDb gives no birthday → `unverified`. Needs a `tmdb_scan` death row, no other source, no IMDb and no Wikidata death (≈ 9,800 IMDb-sync deaths have neither birthday nor provenance; they stay). Suites and frontend build green.
- Dry run on prod 12-22: 3 of 1,180 candidates have no death date on TMDb now: `charles-bernard`, `shelley-elizabeth-skinner`, `alexander-blok`; they go to unverified on their next scan after release, unless Wikidata has a death.
- Still open: with a birthday, guard 2 does not look at IMDb (~400 persons flip-flop, since 11-19).

## 2026-12-22 — fix | Tyler Van Buren false death reverted (Alex's go)
- `tyler-van-buren` (663372) deceased 12-04 → `living` via ORM in the worker (provenance `manual`, caches refreshed), verified live. Open: scanner never retracts a death when TMDb has no birth date.
- Correction: Greta Thunberg was shown dead again 12-18 00:30–12:30 UTC; the scanner reverted it itself. Details: addendum in `analyses/stillcasting-growth/2026-12-21.md`.

## 2026-12-21 — growth | stillcasting run 40: no change; ChatGPT visits down about 30 %
- Human 389/wk (was 452), all of it ChatGPT (246 → 173, sliding since 12-14; crawlers get 200s, cause unknown); organic 97 (+12). GSC 22 impr / 2 clicks, `/` re-crawled 12-20, sample still 1 · 11 · 7.
- Audit 56 of 56: 51 OK, 2 day-level mismatches (rescans no-op), 3 unconfirmed obscure; missed 0 of 307. TMDb dropped Greta Thunberg's vandal date. 15 searches (last_log_id 190), none empty.
- Healthy; 23.230/16 scraper gone, new image scraper on ~17k addresses (≈ 5.9k/h, no load). Open: `tyler-van-buren` still deceased; deaths-checker year rollover in 10 days. Report: `analyses/stillcasting-growth/2026-12-21.md`.

## 2026-12-19 — growth | stillcasting run 39: no change; audit tool gave a false pass on a cut connection
- Mac slept (lid closed, battery) through the run: 4 h instead of 20 min. First false-death audit printed "7 OK" of 63; redone in batches: 57 OK, 4 day-level mismatches (new: `faramarz-sadighi`), rescans no-op, 2 unconfirmed obscure. Missed deaths 0 of 325. Greta Thunberg still living.
- Human 454/wk (was 469), Bing 45, ChatGPT 246; GSC 14 impr, no new Google crawl. Google Cloud scraper gone; new one on 23.230/16 ≈ 4k/h. 32 searches (last_log_id 175), none empty.
- Open: checker should fail on partial input; `tyler-van-buren` still deceased and now outside the audit window. Report: `analyses/stillcasting-growth/2026-12-19.md`.

## 2026-12-17 — update | Threads bot: outreach replies, search permission
- stillcasting social: replies under other people's posts (outreach.py, Mac task `threads-replies`, Telegram approval); fame filter; specific topic tags; auto-replies kept on.
- Meta app: threads_keyword_search added, OAuth redirect https://localhost/, new token via `stillsocial.settoken`. Search returns only own posts until App Review. Open: submit App Review or stay on the Chrome route.

## 2026-12-17 — fix | Greta Thunberg false death reverted (Alex's go)
- `greta-thunberg` (70919) back to `living` via ORM in the worker (provenance `manual`, caches flushed); verified live. TMDb 2297949 still has the vandal date, so a rescan would re-mark her: fix on TMDb is open (Alex).
- Found: scanner guard 2 cannot revert a retracted death when TMDb has no birth date (`tyler-van-buren`). Details in `analyses/stillcasting-growth/2026-12-17.md` addendum.

## 2026-12-17 — growth | stillcasting run 38: no change; Greta Thunberg false death needs Alex
- Audit: `greta-thunberg` (70919) deceased 12-16 from a TMDb vandal date (UNCONFIRMED, pop 0.7 → no action allowed); live on homepage and /died-this-week. `tyler-van-buren` TMDB_RETRACTED, rescan did not revert. 4 day-level mismatches, rescans no-op. Missed deaths 0 of 315.
- Numbers: GSC 17 impr / 2 clicks, `/` re-crawled 12-17, sitemap fetched 12-15; human 470/wk (engaged 316, flat), organic + AI 337.
- Health OK but a Google Cloud scraper (35.208/35.209, 2 addresses) runs at ≈ 57k req/h, load to 4.7. Searches: 71 new (last_log_id 143), half adult; "1953 the wild ones …" found nothing though we have The Wild One.
- Report: `analyses/stillcasting-growth/2026-12-17.md`. Prod stays v1.267.116.

## 2026-12-15 — growth | stillcasting run 37: people +5 %, Google flat, no change
- GSC 24 impr / 2 clicks (12-06…12-12), nothing re-crawled since 12-06, inspection 1 · 11 · 7 unchanged. Human 560/wk (+3 %), organic + AI 347 (+5 %), ChatGPT 273, Organic Social 8. Bots 97.4 %; new top client: Mac Chrome/150 UA ≈ 2,860 req/h.
- False-death audit: 65 deaths, 59 OK, 4 day-level Wikidata mismatches (same people, rescans no-op), 1 TMDb mismatch (elisabeta-bostan: rescan moved 12-13 → TMDb's 12-14, now disagrees with Wikidata), 1 unconfirmed (pop 0.7); missed 0 of 334. Searches: 16 (last_log_id 72), 1 not found ("the bishops life" = The Bishop's Wife), "anette haven" missed Annette Haven.
- No change, no deploy (prod v1.267.116, healthy). Needs Alex: search typo tolerance (3 lost searches in 3 runs); stop rescanning day-level mismatches; Chrome/150 scraper; deaths-checker year rollover in 16 days.

## 2026-12-14 — decision | Threads bot: star and film first, memory second
Numbers for 7 posts: star-first 136-685 views, memory-first 34-149; living stars beat dead ones (43, 38); 4 link clicks from 1,265 views. Alex approved: first line = star + film + still alive, memory second, end on a fan question, no 'guess who'. Small sample, recheck after about 10 more posts.

## 2026-12-14 — fix | Threads bot: dead bit player named as living
Dr. No draft (#15, scheduled) said Byron Lee was alive at 91; he died 2008-11-04. Site DB still has persons.byron-lee as living with no wikidata_id. Draft text and card fixed; facts.title_facts now names living cast below the top billing only with a Wikidata id. Then/now photo of Ursula Andress added to the link comment. Open: correct Byron Lee in the DB, look for similar rows; /born-in/<year> has no og:image.

## 2026-12-13 — growth | stillcasting run 36: people +9 %, Google flat, no change
- GSC 25 impr / 2 clicks (12-05…12-11), nothing re-crawled since 12-06, inspection 1 · 11 · 7 unchanged. Human 559/wk (+5 %), organic + AI 329 (+9 %), ChatGPT 252, Organic Social 1 → 6 (Threads).
- False-death audit: 59 deaths, 54 OK, 4 day-level Wikidata mismatches (same people, rescans no-op), 1 unconfirmed (robert-craig-morgan, pop 0.7); missed 0 of 303. Searches: 19 (last_log_id 56), all found something.
- No change, no deploy (prod v1.267.115). Mac was asleep on battery (45 s awake per 15 min): run took 4 h and the audit ran on the box (`/tmp/fdc/` left there). Needs Alex: keep the Mac awake for runs or move them to the box.

## 2026-12-12 — fix | stillcasting v1.267.115: nobody born after a film counts as its cast
- Alex: The Gold Rush (1925) said "1 still alive". TMDb person 964006 (Joe Smith, an uncredited 1925 extra) carries a namesake's 1975 birthday; no check existed. 436 living + 180 deceased people have a birth date later than a film they act in.
- First idea (wipe the birth date, set the person unverified) dropped: about half are real people with one stray old credit (John Beck b. 1943 with a 1940 film, Christopher Nolan), and the DB cannot tell which side is wrong. Rule now works per credit (`services/credit_guard.py`): film (not series), year >= 1880, birth year > film year, role not archive/self/voice/narration -> on that film the credit shows as unverified, no dates or photo (`born_after_film: true`), and is out of the living/deceased counts (`get_survivorship_stats`), the `/titles/{slug}/cast` status and year filters, and the last-survivors query. Person records untouched.
- Not covered (same rule could go there later): per-year film bars, search `living_count`, sitemap/indexable counts, the person page's own filmography.
- Box tests 453 / 18 / jest 101, build OK; checked on dev against the prod DB (Gold Rush 0 living, last-survivors list unchanged, The Godfather unchanged). Threads check same day: 5 posts, 663 views, 4 site visits.

## 2026-12-12 — update | Threads bot: edits answer back, year link, film row on the span card
Alex: "bot does not digest my requests" (asked for a link to the birth year). Edits now start with a ✏️ note saying what changed and where; birth_year_cohort carries /born-in/<year>; links are validated against the facts; messages are logged in sqlite `inbox` (text, action, draft); voice notes and edited messages get an answer; photo captions are read. Draft messages are labelled main post / comment / link comment. Career card has a row of 5 films under the span (drafts.gallery). His photo goes on part 2 when there is one, else on the link comment.
Also since 2026-12-11: the memory question sits inside each draft message; the cast card always shows and rings the last survivors; a photo sent while a draft is open is posted in a comment. Open: photo comment not yet tried on Threads; not in a release tag.

## 2026-12-11 — fix | Threads bot: custom posting times
'Reschedule it to 18-00 NY time' went to the writer as an edit (rewrote the text, time unchanged). bot.parse_when now catches schedule/post/move + a time (NY default, 'my time' = Warsaw) before routing. Draft #8 Vera Miles set to 18:00 NY Dec 11.

## 2026-12-11 — update | Threads bot: image follows the subject, gallery layout
Person post → 'gallery' (photo left, 3-5 films right with year · role; writer fills `gallery` with filmography lines, validated), 'career' only for first-to-latest span stories, 'portrait' only on request. Film post → always 'cast'. card.render enforces it from packs[0].

## 2026-12-11 — fix | Threads bot: repeat filter covers people inside film topics
Rita Moreno came back as 'Singin' in the Rain last survivor' (title subject). Now last-survivor candidates check the survivor too; publish marks only the main subject, plus a film post's named living survivors, as used (bot.featured), 90 days. Side mentions (co-stars) stay free, per Alex. Backfilled posts #2-#6.

## 2026-12-11 — growth | stillcasting run 35: no change
GSC 36 impressions / 3 clicks (7 d), three person pages got a first impression on 12-08; inspection 1 · 11 · 7 unchanged. Human sessions 538 (+13 %), organic + AI 302 (+6 %).
False-death audit: 63 OK, 6 day-level Wikidata mismatches (same six, rescans no-op); missed deaths 0 of 300. Searches: 12 new (log id 37), "marry pop" missed Mary Poppins.
No change: nothing actionable on the allowed list; another session released v1.267.113/.114 the same morning. Report: `analyses/stillcasting-growth/2026-12-11.md`.

## 2026-12-11 — update | Threads bot: comments CLI, bigger images
New `python -m stillsocial.comments list|reply|hide` in stillsocial, run by hand on Alex's request only (no schedule). Reading conversations works with the current token; hide (threads_manage_replies) untested. Card images: career drops the panel, bigger posters/photo; portrait photo 760x900.

## 2026-12-11 — release | stillcasting v1.267.114: candles live
- Alex approved the tall slim candle. `feature/candle` merged into develop (6a17e25), box tests 448 / 18 / jest 101, build OK, tagged, deployed. Migration 0033 ran (`person_candles`). Live checks: `GET /api/candles/{id}` 200 for a confirmed death, 404 for a living actor, bad token POST 403; candle shows on the homepage Remembered cards, list cards, cast rows and the person photo; no console errors. First real candle: Michael Caine, 09:32 UTC (not lit by Claude; no test candle was lit on prod).
- `bin/stillcasting-dev-up.sh` now passes `-e CANDLES_IN_REDIS=1` to the dev backend (dev DB session is read-only, counts live in dev Redis). Branch `feature/candle` kept on origin.

## 2026-12-11 — fix | stillcasting v1.267.113: a tall photo no longer stretches its card row
- Alex saw one taller row on `/recently-deceased` (wide window). Cause: `.ui-card-media` had `height: auto`, so a tall narrow photo (Ursula Hinrichs, 104×251) set its card's height and the grid stretched the row. Old bug, not the candle. Now the photo is absolutely placed and fills the card (`.ui-card-media + .ui-card-body { margin-left: 76px }`); cards are 114 px (were 116). Test `card-photo-height.test.ts`.
- Box tests 432 / 18 / jest 95, build OK. The 12 `social:` commits that were on develop went into the tag too; the bot already ran that code (server `social/` matched develop).
- Candle: icon is now a tall slim candle (ba277dd); develop merged into `feature/candle` (bf7e7c3), on dev. Still not released, waiting for Alex.

## 2026-12-10 — update | Threads bot: quieter image brand
Post images no longer have the StillCasting header or the stillcasting.app footer bar; a small grey mark sits in the bottom-right corner (card.mark). card.trim cuts empty dark rows: images are 1080 wide, between 1080 and 1350 tall. On develop, deployed to stillsocial.

## 2026-12-10 — change | stillcasting candle, third round with Alex: tiny, frameless, clickable everywhere (branch `feature/candle` 4d48958, on dev)
- Alex: votive-type candle (not a drop), tinier, see-through backing on photos, top right corner of list cards, a click on any candle counts. `GET /candles?ids=` now returns {count, lit, token} per person, so lists light candles without opening the page; one `Candle` component with `place` photo / corner / inline.
- Box tests 448 / 18 / jest 99, build OK. Not on develop or prod.

## 2026-12-10 — change | stillcasting candle redesigned after Alex's review: small pill in the top right corner of the photo (branch `feature/candle` fb7fc04, on dev)
- Alex rejected the first version (large candle with text under the name). Now: pill with candle + number on the person photo (click lights it), and the same pill, not clickable, on the homepage "Remembered" cards (`PosterCard candleId`). Texts live in the tooltip / aria-label. Box tests 448 / 18 / jest 101, build OK. Not on develop or prod.

## 2026-12-10 — update | stillcasting GA report + Threads UTM
GA4 Exploration "StillCasting: real visitors at a glance" (4 tabs: sources, daily trend, landing pages, countries/bots), sorted by engaged sessions; ~96% of sessions are China/Singapore desktop bots (Direct). Bot reply links now carry utm_source=threads&utm_medium=social&utm_campaign=post-<id>. On develop + live, not tagged.

## 2026-12-10 — change | stillcasting dev runs branch `feature/candle` (92bd75f); candle seen working in a browser
- Dev is on the read-only prod DB, so counts there live in dev Redis (`CANDLES_IN_REDIS=1`, hash `candle:counts`); prod will use `person_candles`. Deployed with a copy of the dev-up script pointed at the branch; the next normal dev-up puts dev back on develop.
- Dev's nginx passes Caddy's address as the client IP, so on dev every visitor counts as one address. Box tests: backend 448, worker 18, jest 100, build OK. Still not on develop or prod.

## 2026-12-10 — change | stillcasting: candles for deceased actors, branch `feature/candle` (80bf5e1), NOT on develop or prod — waits for Alex's go
- Alex's choices: limit by IP hash AND browser id (either blocks), all-time count, once per actor per 24 h, on the person page + cast rows + person cards, no consent notice, click + signed token, confirmed deceased only, stays lit, no undo.
- Box tests on the branch: backend 447, worker 18, jest 100, build OK. Never seen in a browser (dev runs on the read-only prod DB, so a branch with a migration cannot start there).
- Kept off develop on purpose: growth runs and other sessions release develop as it is.

## 2026-12-10 — update | stillcasting Threads bot: memory prompt + full filmography
Each new draft is followed by "💭 Any memory of X?" unless Alex's words already have one; a memory routes as an edit and the writer builds a split post (memory + 'guess who' in part 1, answer in part 2). Filmography in fact packs: cap 320, uncredited/archive dropped first (was first 160 only, lost post-1960 roles). Rooney #5 rewritten on Alex's 2008 memory, open draft. On develop + live, not tagged.

## 2026-12-10 — update | stillcasting Threads bot: two-part posts
Drafts have optional part2 ("split it in two"): hook ≤200 chars with image, part 2 as a reply, link+follow reply under part 2. Captions >1024 chars go as a text message. Rooney #5 split, scheduled 15:00 Warsaw. On develop + live, not tagged; first real split post not yet seen.

## 2026-12-10 — update | stillcasting Threads bot: edit scheduled drafts
Chat edits now apply to a scheduled draft (store.open_draft(include_scheduled=True)); it keeps status and post_at, and the caption shows the post time. New drafts still replace only status 'draft'. On develop + live in stillsocial, not tagged.

## 2026-12-10 — change | stillcasting social bot: posting slots in New York time
- Buttons: Post now / 09:00 New York / 20:00 New York (config SOCIAL_POST_SLOTS, SOCIAL_POST_TZ=America/New_York; DST-safe, checked across the March gap). Old "night" buttons map to 20:00 NY. On develop, bot rebuilt by hand.

## 2026-12-10 — change | stillcasting social bot: follow line + niche
- Every link reply ends with a rotating "Follow me…" line (config.FOLLOW_LINES, appended by the bot, not the writer). Niche set in prompts: classic films (pre-1990) and their surviving actors; morning picks ≥3 of 4 in niche. On develop, bot rebuilt by hand.

## 2026-12-10 — change | stillcasting social bot: topic tags, /stats, Wikipedia bios, Alex voice rules
- Writer picks one Threads topic_tag per draft (verified: API accepts topic_tag on IMAGE containers); Alex overrides with "topic: X". /stats = followers + views/likes/replies/reposts per post (threads_manage_insights). Follower demographics need ≥100 followers (55 on 2026-12-10).
- Person facts carry the Wikipedia lead section (via Wikidata sitelink). Voice: "gone" over "died", no big ratios, pasted full text kept verbatim, voice-typo tolerant.
- On develop, bot rebuilt by hand on the box; not in a tag yet.

## 2026-12-09 — fix | stillcasting: Caren Marsh DOB, social bot card + race fixes
- DB: persons 98897 (caren-marsh) date_of_birth 1919-04-16 → 1919-04-06 (Wikipedia/Wikidata/LA Times 1949). TMDb still says 04-16 and the scanner copies TMDb on every rescan, so it reverts unless TMDb is corrected or Wikidata DOB is preferred.
- social/ (develop 5f73682..): cast card features living cast billed below the stars; billing_order 0 (the lead) was dropped from top_billed; age at death on cast rows; cast_total in facts; SQLite results read inside the lock (startup crash). Bot rebuilt by hand from ~/stillcasting/social; not in a tag yet.

## 2026-12-09 — release | stillcasting v1.267.111: Threads bot live (social/ + Caddy /social/ image route)
- Built in worktree `~/Documents/Private_Projects/stillcasting-social` (branch feature/threads-social), tested on the box in dry run, then fast-forwarded develop+main and tagged. Caddy recreated by the deploy (new /srv/social mount); site, /api/health and image URL checked 200, other /social/ paths 404.
- Bot container `stillsocial` started by hand (separate compose project). Details on [[stillcasting-index]]. Open: first real post is Alex's tap.

## 2026-12-09 — setup | stillcasting Threads posting: Meta app + tester + token, Telegram bot, Claude key on the box
- Meta app StillCasting: Threads use case with basic/publish/replies/insights; @snobist accepted as Threads Tester; long-lived token valid to 2027-02-07.
- Creds in `/home/ubuntu/stillcasting/.env` (now chmod 600, also .env.bak*/.env.staging); pointers in [[access]]. Bot @stillcasting_bot getMe ok.
- Plan: daily drafts (news + date + site ideas) → Telegram chat with Alex (own ideas, edit by chat) → approve → Threads post + link reply. First draft: Jeff Bridges 75-year career card (`social-drafts/` in the OneDrive stillcasting folder).

## 2026-12-09 — release | stillcasting v1.267.110 live 11:54 UTC: Caddy 403s the single scraping address 74.38.13.14 (Alex: "block it if it's anonymous and really a bot")
- Checked first: one Frontier home-broadband address (West Virginia), ~95 req/min, plain Chrome/152 UA, no robots.txt / static / API, follows links from title pages. Blocked as /32 only; the /16 is ordinary broadband. It had already stopped at ~08:56 UTC, so the block is untested against it. Caddyfile-only release, checked with `caddy validate` in the running container (no full test round). 167 × 502 in the switchover (11:53–11:54).

## 2026-12-09 — growth | stillcasting run 34: v1.267.109 live 10:05 UTC, `/favicon.ico` exists (was 404); GSC 34 impr / 2 clicks, human 481/wk, organic+AI flat 284
- False-death audit: 6 day-level mismatches, kevin-godley fixed by rescan (12-05 → 12-06), 5 unchanged; missed 0 of 278. Searches: 25 since the log began (20 opened, 1 not found: Ayşe Vural), last_log_id 25.
- Open: single-IP scraper 74.38/16 at 4.4k req/h (Caddy block = Alex's call). Favicon generator: `bin/stillcasting-favicon.py`.

## 2026-12-08 — change | growth run now reports new searches (runbook 2c, task prompt, `bin/stillcasting-searches.sh after <id>`); first time on 2026-12-09

## 2026-12-08 — release | stillcasting v1.267.108 live 12:36 UTC: banner pool of 102 films (IMDb top 100 + Titanic, Home Alone), random 12 per load (GitHub Action)

## 2026-12-08 — change | stillcasting: banner pool = IMDb's 100 best-rated films (≥250k votes, ≥5 faces), random 12 per load
- Rebuild the list about once a year with `bin/stillcasting-banner-films.sh` (paste into `spotlight.py`). Not held by us: 3 Idiots, Dangal, Incendies, The Kashmir Files. Titanic and Home Alone are extras (`FAVOURITES` in spotlight.py).

## 2026-12-07 — release | stillcasting v1.267.107 live 23:05 UTC: banner opens the film from anywhere, every cast column sorts (deployed by the GitHub Action)

## 2026-12-07 — change | stillcasting: banner opens the film from anywhere (real link over the slide, for phones); every cast column sorts
- Sort rules live twice and must match: `frontend/src/lib/castSort.ts` (small casts) and `_SORT_COLUMNS` in `routers/titles.py` (paged casts). Phones have a sort menu + "died at N".

## 2026-12-07 — release | stillcasting v1.267.106 live 22:13 UTC: whole list rows clickable (RowLink), portrait frame, /statistics Movies/TV filter causes
- The GitHub Action deployed it by itself this time (box at the tag ~80 s after the push). 2 × 502 in the switchover second, then clean.

## 2026-12-07 — change | stillcasting: lists open from anywhere in the row (visitor feedback via Alex)
- `ui/RowLink` wraps cast rows, filmography rows and MediaCard; on touch the text is not selectable, so a tap no longer starts Google's search. Use it for every new list.

## 2026-12-07 — change | stillcasting: portrait fills its frame; /statistics Movies/TV also filter causes of death
- /data audit (76 %, 53 of 74 G), nothing deleted: media volume 36 G = posters w500 15.9, posters w300 7.1, profiles w342 8.5, profiles w185 3.3, wiki photos 1.3, display 0.4. Not referenced by any DB row: 2.0 G. Photos of noindex people that TMDb also has: 2.3 G. Kasm chromium image 2.6 G is probably re-pulled after every hourly prune (log shows the same 2.638 G). MAS prod + staging images 2 G each. Open: Alex's choice.

## 2026-12-07 — release | stillcasting v1.267.105 live 19:29 UTC: redesign, new search, search log (migration 0032), honesty fixes, death-date rule
- The GitHub deploy Action had not reached the box after 10 min (same as 11-04, cause not visible without Actions access), so on Alex's "deploy to prod" the workflow script was run by hand (`~/.prod-round/deploy.sh`). 5 × 502 during the switchover, then clean. Open: why the Action did not deploy; first disputed death dates are queued by the 05:00 UTC IMDb sync on 12-08.

## 2026-12-07 — change | stillcasting: Wikidata + IMDb overrule a wrong TMDb death date (develop 4e13e01, not on prod)
- `_agreed_death_date` in scanner_service: IMDb death year ≠ TMDb, IMDb birth year = ours, Wikidata has one exact date in IMDb's year → that date, with provenance `wikidata_imdb_date`. daily_imdb_sync queues up to 100 disputed people a day. Dry run: 174 of 405 disputed would change (242 before the birth-year check, which blocks namesakes such as charles-simon). Box tests 429 / 18 / jest 84. Starts on release.

## 2026-12-07 — change | stillcasting honesty fixes after ChatGPT/Claude assessments (develop 9da8197 + follow-up, dev only)
- Film pages say how many cast members are confirmed; year-only deaths are shown, counted and filterable; dead people are never aged to today ("87 or 88"); meta descriptions no longer claim unverified people are alive. Remembered list sorts by date, newest first.
- Measured: 1.07M unverified people; a Wikidata/IMDb pass could supply a birth year for only a few per cent. Bob Penny: TMDb 2023-01-25 is wrong, Wikidata + IMDb say 2022-12-25; 737 people have a death year that differs from IMDb. Date rule: see entry above.

## 2026-12-07 — change | stillcasting search rebuilt (votes ranking, typo-tolerant names, people first), green removed, film/person/statistics polish (develop, dev only)
- 33 trial searches correct on dev. Open: Alex's review, then release (migration 0032 search_log).

## 2026-12-07 — change | stillcasting: shared page blocks on every page, 25-film banner pool, search log, phone clean-up (develop, dev only)
- Box tests 388 / worker 18 / jest 80. Open: Alex's review, then release (adds table search_log via migration 0032).

## 2026-12-07 — change | stillcasting redesign on all pages, new homepage banner + Discover tiles (develop 243e754, dev only)
- Box tests 384 / jest 70 / build green. New bin/stillcasting-dev-up.sh. Open: Alex's review, then release to prod.

## 2026-12-07 — growth | GSC 27 impr / 1 click; human 277/wk (+26 %, ChatGPT 192); false-death audit same 3 day-level mismatches (rescans no-op); missed 0/272 after audit-script fix; no change
Report: analyses/stillcasting-growth/2026-12-07.md. Fixed bin/stillcasting-missed-death-check.py: it skipped months Wikipedia had moved to "Deaths in <Month> <year>". Open: the production deaths checker reads only the year page too (needs Alex); redesign release decision.

## 2026-12-05 — growth | GSC 15 impr / 1 click flat; human 219/wk (+13 %); false-death audit 3 day-level mismatches (rescans no-op); missed 0; no change
Report: analyses/stillcasting-growth/2026-12-05.md. No change: develop carries 9 unreleased homepage-redesign commits, so a release would ship them without Alex's go. SSH to the box hung intermittently. Open: dicken-ashworth date (WD 11-20 vs 11-27), redesign release decision.

Append-only, newest at top. Format: `## 2026-12-03 — change | stillcasting: curated 'Remembered in 2026' (43 widely known actors, Wikidata-checked) + sidebar/top bar redesign on develop 5be938e; dev only
- New bin/stillcasting-remembered-candidates.py for future additions. Box tests 382 passed / jest 67 / build green. Not released.

## 2026-12-03 — change | stillcasting homepage redesign on develop + dev.stillcasting.app:8081 revived (read-only prod DB); not released
- develop 201b1ff..7f6b72d: hero, Explore circles, Remembered in <year> section + endpoint; box tests green (381 / jest 67 / build). Prod untouched.

## 2026-12-03 — growth | stillcasting: GSC 12 impr / 1 click flat; real human 193/wk (+25 %, AI 117); healthy v1.267.104; false-death audit 5 day-level mismatches (5 rescans: marva-nabili fixed, 4 need Alex incl. dicken-ashworth 7 days off); missed deaths 0/263; no change
- Report: analyses/stillcasting-growth/2026-12-03.md

## YYYY-MM-DD — <op> | <title>`.

## 2026-12-02 — change | MAS portfolio: IBKR lots refreshed from Flex XML (as of 2026-12-01)
- Source `~/Downloads/PortfolioLots.xml` (Flex OpenPositions, LOT detail, **XML** — the bot only parses CSV). Converted to the
  Flex CSV shape (ListingExchange reused per ISIN from existing lots; FXRateToBase = 2026-12-01 close: EUR 1.0883, GBP 1.3041),
  then `parse_flex_lots` + `replace_portfolio_lots` (IBKR only) + watchlist/synonym refresh — same path as /update_portfolio.
- Diff: +2 EQAC lots (15 @ $462.40 on 2026-11-09; 12 @ $467.36 on 2026-11-18); nothing removed. IBKR 37 lots / 9 positions;
  Fidelity RSU untouched (6 lots, 649 ORCL). Dashboard: EQAC.SW 124.9448 sh; Investments cost $346,728, value $382,021 (+10.2%).

## 2026-12-02 — fix | stillcasting missed deaths: Wikipedia checker now matches by Wikidata item (v1.267.103, hotfix .104 section-redirect + DOB guard); 7 rescans; Buffett/Weikert/Maceo Parker/Meheut/Duthilleul caught; new bin/stillcasting-missed-death-check.py → 0 missed (30 d); runbook 2b adds Missed-death audit; duplicate host cron for the checker removed (crontab backup on the box)

## 2026-12-01 — growth | GSC flat (9 impr / 2 clicks), no re-crawls; real human 112 → 154 (AI 78, organic 76); OAI-SearchBot burst over (11k → 1.1k req/h); box healthy, /data 73 %; audit 49 OK + 3 Wikidata ±day mismatches (new: marva-nabili), rescans no-op → needs Alex; no change

## 2026-11-29 — growth | GSC flat (8 impr / 2 clicks), no re-crawls; human 234 (AI 49 ↑); box healthy after 11-28 hang/reboot; audit: magda-tsagani + gerbert-morales Wikidata ±1 day, rescans no-op → needs Alex; no change
Report: analyses/stillcasting-growth/2026-11-29.md. OAI-SearchBot ~11k req/h left unthrottled (load fine). New Unassigned bot cohort (35 sessions) passed GA filter — watch.

## 2026-11-28 — incident | OCI box hung (all sites down ~11:23–12:58 UTC, degraded from 05:00 UTC) → rebooted from the console
- Symptom: no ping/SSH/HTTPS; console showed instance **Running**, public IP intact, monitoring charts empty (agent silent) → OS hang.
  Journal of the dead boot: trouble starts 06:00 CET (05:00 UTC): docker health-check timeouts, log timestamps hours late, snapd start
  timeouts, `kasm_db` (53 events) / `kasm_api` (23) restart-looping; last line 12:23 CET. **No OOM/hung-task/I-O kernel lines** — cause
  unconfirmed. Suspects: Kasm restart loop + 05:00 UTC `daily_imdb_sync_task` (loads the 300 MB IMDb dump in RAM); 2 GB swap, swappiness 60,
  no container memory limits, no oomd/earlyoom. Disk was fine (/data 69 %). Uptime before: 225 days.
- Fix: graceful Reboot via the Oracle console in Alex's Chrome (he said "you can use cli"; the CLI session token from 11-20 was expired,
  config region is us-phoenix-1 but the box is eu-frankfurt-1). OS ignored ACPI → powered off at the 15-min mark; SSH back 12:57:56Z; all 23
  containers auto-started; Postgres WAL recovery clean. First 5 min: homepage 504 while ~10 copies of the deaths duplicate-filter query
  (`NOT EXISTS ... lower(dt.name)=lower(p.name)`) ran 1–3 min each on cold buffers (load 15) → drained by 13:02Z, homepage 200 in 0.1 s.
- Access facts: tenancy / cloud account name **grytsenkoa** (root compartment `grytsenkoa (root)`), instance `instance-20260318-1649`,
  VM.Standard.A1.Flex 4 OCPU / 24 GB, AD-3, private IP 10.0.0.33. Hostname on the box: `openclaw`.
- Open: decide Kasm (remove or fix the loop); memory limits or earlyoom; an index for the duplicate-death filter (cold-start pile-up);
  an external uptime check (nobody noticed for hours); `oci session authenticate --region eu-frankfurt-1` whenever CLI access is wanted.

## 2026-11-27 — growth | GSC 8 impr / 2 clicks, `/` re-crawled 11-27; OAI-SearchBot ≈10–12k req/h (not throttled: it feeds ChatGPT referrals); audit 44 OK, gerbert-morales WIKIDATA_MISMATCH rescanned (unchanged); no change
Report `analyses/stillcasting-growth/2026-11-27.md`. Prod v1.267.102 healthy, /data 69 % (−3). Real human 114 (−3). Needs Alex: gerbert-morales + ray-tintori dates, guard/IMDb-sync flip-flop (open), OAI-SearchBot throttle call.

## 2026-11-25 — growth | GSC 5 impr / 1 click, no re-crawls, sitemap re-fetched 11-25; audit 40 OK + 1 low-pop UNCONFIRMED; no change
Report `analyses/stillcasting-growth/2026-11-25.md`. Prod v1.267.102 healthy, /data 72 % (−3). Real human 117 (−3). Numeric /persons/<id> URLs verified 308 + canonical OK. Needs Alex: guard/IMDb-sync flip-flop (open).

## 2026-11-23 — growth | GSC 10 impr flat, no re-crawls; audit 42 OK, yevhen-shakh WIKIDATA_MISMATCH fixed by rescan (11-14→11-13); no change
Report `analyses/stillcasting-growth/2026-11-23.md`. Prod v1.267.102 healthy, /data 75 % (+3), ClaudeBot 1.8k/h. Real human 120 (−6). Needs Alex: guard/IMDb-sync flip-flop (open), /data trend.

## 2026-11-22 — growth | GSC 11 impr flat, Google re-crawled `/` 11-20; audit 46 OK, 2 WIKIDATA_MISMATCH rescanned (ray-tintori 11-10→11-16, yevhen-shakh unchanged); no change
Report `analyses/stillcasting-growth/2026-11-22.md`. Prod v1.267.101 healthy, /data 72 %, ClaudeBot 1.8k/h. Real human 126 (+11). Needs Alex: guard/IMDb-sync flip-flop (open), yevhen-shakh date, brew python 3.15 lacks packages.

## 2026-11-19 — growth | GSC 11 impr flat; "retracted" deaths were real (checker missed Wikidata-by-IMDb) → no rescan, checker fixed; guard/IMDb-sync flip-flop on ~400 persons; no change
Report `analyses/stillcasting-growth/2026-11-19.md`. Prod v1.267.101 healthy, /data 72 %, ClaudeBot 3.6k/h. Needs Alex: scanner retraction guard vs `daily_imdb_sync_task` (no provenance) — 398 persons reverted then re-killed, 75 more than once.

## 2026-11-17 — growth | GSC 9 impr / 6 pages; retracted deaths (irmelin-krause, jorge-montejo) reappeared after 11-15 revert, rescanned again; no change
Report `analyses/stillcasting-growth/2026-11-17.md`. Prod v1.267.101 healthy, /data 72 %. Unknown writer re-sets status/DOD without provenance → needs Alex. Fixed token refresh in `bin/gsc-ga4-pull.py`.

## 2026-11-15 — growth | GSC 5 impr (`/` only), sitemap re-fetched 11-14; audit: 2 TMDB_RETRACTED (irmelin-krause, jorge-montejo) reverted by rescan; no change
Prod v1.267.95 healthy, /data 71 %, ClaudeBot 1.6k/h, Lightpanda gone. Real human (organic+AI) 109 (+8). Report: analyses/stillcasting-growth/2026-11-15.md.


## 2026-11-12 — ops | stillcasting v1.267.88: Lightpanda blocked at Caddy, nginx worker_connections 2048
Fixes the nightly 502 minute (Lightpanda bursts filled nginx's 512 default). Verified live; next growth run checks 00:xx UTC.

## 2026-11-11 — growth | GSC 4 impr (`/` only, re-crawled 11-10); ClaudeBot 39k → 1.8k req/h after Crawl-delay; audit 47 OK + eddie-deezen UNCONFIRMED (pop 1.7); no change
Prod v1.267.74 healthy, /data 71 %. Open for Alex: Lightpanda/nginx worker_connections (00:08 again), GA4 Direct leak, scope question. Report: analyses/stillcasting-growth/2026-11-11.md.

## 2026-11-09 — growth | GSC 3 impr (only `/`), no re-crawls; audit 46/46 OK; ClaudeBot 39k req/h → Crawl-delay 2 shipped (v1.267.70)
- Report: analyses/stillcasting-growth/2026-11-09.md. Healthy, /data 71 %. Real human GA4 ≈ 120 flat (Direct bot leak doubled to ~108).
- ClaudeBot volume shrank Caddy's log window to ~1–2 h. Box harness green (378 / jest 65 / build); live robots.txt verified.
- Lightpanda → nginx worker_connections exhaustion twice more (11-08 00:21, 23:27) — still needs Alex.

## 2026-11-07 — growth | GSC 14 impr; Google re-crawled `/` + Terminator; audit 55/55 OK; Lightpanda swarm → nightly 502 minute; no change
- Report: analyses/stillcasting-growth/2026-11-07.md. Prod v1.267.69, healthy, /data 71 %. Human GA4 ≈ 124 real (164 incl. a Direct bot leaking under the filter).
- 00:32 UTC 502 burst: Lightpanda/1.0 headless swarm (4.6k residential IPs) exhausted nginx worker_connections 512. Server config → needs Alex.

## 2026-11-05 — release | v1.267.69 Next.js 14.2.35; audit checker honours Wikidata date precision
- Alex's go on both items from the 11-05 growth report. Box harness green (378 backend, jest 61/61, build). Action deployed 12:48 UTC; probe POSTs no longer 500.
- false-death-check: P570 truncated to its precision → year/month-only Wikidata dates stop raising WIKIDATA_MISMATCH (50/50 OK).

## 2026-11-05 — growth | GSC 19 impr flat; Google re-crawled `/` today + Googlebot 44 req/24 h; audit clean; no change
- Report: analyses/stillcasting-growth/2026-11-05.md. Prod v1.267.68, healthy, /data 71 %. Human GA4 122 (was 117).
- Audit: 50 checked, no false deaths; lucia-modugno + gisela-marx Wikidata-precision FPs rescanned, unchanged.
- One-minute 502 burst 00:03 UTC; Next-Action exploit probes → 500s (Next 14.2.15, not affected; upgrade suggested to Alex).

## 2026-11-04 — fix | scanner ignores future death dates (v1.267.68); GA4 human filter tightened; Emmy Williams rescan
- Alex's go: guard 3 in scanner_service (future deathday = no death → TMDb-only future deaths revert). 378 backend tests + build green on the box.
- bin/stillcasting-ga-human.py: drops Direct rows ≥10 sessions <10 % engaged (Iran/Russia bots). Human 7 d ≈ 117 (was mis-counted 220).
- /data back to 69 % (hourly cleanup cron pruned 3 G of stale images at 10:00 UTC). Extra growth runs are Alex's own, not a duplicate trigger.

## 2026-11-04 — growth | GSC 21 impr flat, Google fetched sitemap index 11-03 (first in 10 d) but no page re-crawls; audit clean; no change
- Report: analyses/stillcasting-growth/2026-11-04.md. Prod v1.267.67, healthy (containers restarted 08:40 by Kasm fix), /data 73 % (+3 G).
- Audit: 51 checked, no false deaths; lucia-modugno + gisela-marx Wikidata mismatches rescanned, unchanged (checker FPs). PerplexityBot burst over.
- Open for Alex: emmy-williams 2060; schedule firing daily; growth-run scope; GA4 filter leaks Iran/Russia Direct bots.

## 2026-11-04 — fix | Kasm repaired + admin password reset
- Cause: kasm_db stopped 2026-09-17 (No space left on /data), restart 09-21 failed (veth/bridge error). `docker start kasm_db` → api/share/manager healthy.
- Login failed with 0 failed attempts recorded → /api 502 via Caddy (stale nginx upstream in kasm_proxy). `sudo systemctl restart docker` (Alex OK'd): all 22 containers back, Kasm /api 200, dockerd CPU ~100% → ~1%.
- No saved install creds anywhere → reset `admin@kasm.local` via kasm_db (sha256(pw+salt), verified against Kasm docs); password in `.secrets/kasm-admin`, pointer in [[access]].

## 2026-11-03 — growth | second (duplicate) firing: healthy, PerplexityBot plateau ≈4.7k/h, audit unchanged (2 mismatches rescanned again, unchanged); no change
- Addendum appended to analyses/stillcasting-growth/2026-11-03.md. Open for Alex: schedule fired twice today; emmy-williams 2060; growth-run scope.

## 2026-11-03 — growth | GSC 21 impr, Google still idle; PerplexityBot burst 4.7k/h; audit clean (Emmy Williams 2060 persists); no site change
- Report: analyses/stillcasting-growth/2026-11-03.md. Prod v1.267.67; develop = main (backlog released by another session 11-02).
- Audit: 51 checked, no false deaths; 2 Wikidata date mismatches rescanned, unchanged. Healthy, /data 69 %.
- Open for Alex: emmy-williams + scanner future-date guard; growth-run scope. Watch PerplexityBot (Crawl-delay if > 5k/h sustained).

## 2026-11-01 — growth | GSC 17 impr, Google still not re-crawling; audit finds Emmy Williams dead in 2060; no site change
- Report: analyses/stillcasting-growth/2026-11-01.md. Prod v1.267.65; develop +13 tv-player commits.
- bin/gsc-ga4-pull.py: retries added (connection resets killed the pull twice). bin/stillcasting-false-death-check.py: new FUTURE_DATE verdict.
- Open for Alex: emmy-williams 2060-12-31 + scanner future-date guard; growth-run scope; tv-player release.

## 2026-10-31 — growth | GSC 14 impr; nothing re-crawled; organic Bing/Yahoo/DDG 108; false-death audit clean (3 Wikidata date mismatches rescanned, unchanged); no change. Report: analyses/stillcasting-growth/2026-10-31.md

## 2026-10-29 — growth | no change; still no Google re-crawl; false-death audit clean
- Report: `analyses/stillcasting-growth/2026-10-29.md`. GSC 10 impr/0 clicks (10-21…10-27); inspection 1/11/7, nothing re-crawled since `/` on 10-23. Human GA4 sessions 251 (−19), engaged 92 (+15); Bing 54 / Yahoo 22 / DDG 23 / Google 0. Healthy, /data 68 %, prod v1.267.65 (deployed by another session 07:05 UTC, 500s only during restart).
- False-death audit: 49 checked, 44 OK, 3 Wikidata mismatches (rescans queued, unchanged; adam-wolke is a checker false positive from a year-precision P570), 2 low-pop unconfirmed. No false deaths.
- No change: scope question (IndexNow / backlinks / weekly) still with Alex. Mac-UA scraper up to ~1.5k req/h.

## 2026-10-27 — growth | no change; still no Google re-crawl; false-death audit clean
- Report: `analyses/stillcasting-growth/2026-10-27.md`. GSC 9 impr/0 clicks (10-19…10-25); inspection 1/11/7, nothing re-crawled since `/` on 10-23. Human GA4 sessions 270 (+91, US Direct suspect), engaged 77 (+10); Bing 47 / Yahoo 17 / DDG 20 / Google 0. GA4 bot flood gone (11k vs 355k sessions). Healthy, /data 68 %, prod v1.267.64.
- False-death audit: 46 checked, 42 OK, same 2 date-only Wikidata mismatches (rescans queued, unchanged), 2 low-pop unconfirmed. No false deaths.
- No change: on-site levers look exhausted; Google isn't following links. Asked Alex to pick IndexNow / backlinks / weekly cadence.

## 2026-10-25 — growth | no change; hubs still not discovered; false-death audit clean
- Report: `analyses/stillcasting-growth/2026-10-25.md`. GSC 23 impr/0 clicks (10-17…10-23); inspection 1/11/7, nothing re-crawled since `/` on 10-23; sitemap index re-fetched 10-24. Human GA4 sessions 179 (+36), engaged 67 (+14); Bing 39 / Yahoo 19 / DDG 14 / Google 0. Healthy, /data 68 %, prod v1.267.63.
- False-death audit: 51 checked, 46 OK, same 2 date-only Wikidata mismatches (rescans queued, unchanged) and 3 low-pop unconfirmed. No false deaths.
- No change: waiting for Google to follow the homepage hub links; develop holds 7 unreleased tv-player/split-money commits.
- Open: release develop (Alex); backlinks; IndexNow; Googlebot 0 hits in 6 h sample.

## 2026-10-23 — growth | no change; Google re-crawled `/`; false-death audit clean
- Report: `analyses/stillcasting-growth/2026-10-23.md`. GSC 20 impr/0 clicks (10-14…10-20); inspection 1/11/7, `/` re-crawled 10-23 (first since 10-11). Human GA4 sessions 143 (+28), engaged 53 (−12); Bing 33 / Yahoo 17 / DDG 9 / Google 0. Caddy 403s down 93 % (Tencent scraper gave up). Healthy, /data 69 %.
- False-death audit: 53 checked, 48 OK, 2 date-only Wikidata mismatches (rescans queued, unchanged: Price, Sabesh), 3 low-pop unconfirmed. No false deaths.
- No change: waiting to see the effect of the `/` re-crawl; develop has 14 unreleased worth-watching/home-weather commits a growth deploy would carry.
- Open: release develop from its owning sessions (Alex); backlinks; Loyd Price date.

## 2026-10-21 — growth | no change; Tencent block verified in GA4; false-death audit clean
- Report: `analyses/stillcasting-growth/2026-10-21.md`. GSC 17 impr/0 clicks (10-12…10-18); inspection 1/11/7, Godfather re-crawled 10-20 (not indexed), `/` still 10-11. Human GA4 sessions 115 (+16), engaged 65; Bing 38 / Yahoo 16 / DDG 11 / Google 0. Singapore Direct 136k (10-19) → 1 (10-20). Healthy, /data 68 %, prod v1.267.58.
- False-death audit: 58 checked, 52 OK, 3 Wikidata date mismatches (rescans: Bracardi fixed, Price + Sabesh unchanged), 3 low-pop unconfirmed. No false deaths.
- No change: Google hasn't re-read `/` since the last homepage-link changes; no metadata defect found; no bot over the Crawl-delay threshold.
- Open: request indexing for `/` (Alex); watch Alibaba 8.216/8.211/47.x ranges.

## 2026-10-19 — release | stillcasting v1.267.55: Tencent scraper blocked, sc605 tests fixed
- On Alex's go: Caddy 403 for 43.172.0.0/16 + 43.173.0.0/16 (source of the 199k GA4 sessions); verified live (1,066 × 403 in 2 min, others 200).
- sc605 search-dropdown suite: tests waited on the listbox, not results; actor links /persons/; loading row role=status; jest setupFilesAfterEnv typo. Jest 61/61, backend 370, build green.

## 2026-10-19 — growth | /last-survivors double period fixed (v1.267.54); false-death audit clean
- Report: `analyses/stillcasting-growth/2026-10-19.md`. GSC 17 impr/0 clicks (10-11…10-17), first person/title impressions since Sept (10 pages on 10-17); inspection 1/11/7, nothing re-crawled. Human GA4 sessions 99, engaged 62; Bing 35 / Yahoo 15 / DDG 11 / Google 0. GA4 bot spike: 199k Singapore Direct sessions on 10-18 (Tencent 43.172–173/16 scraper). Healthy, /data 67 %.
- False-death audit: 58 checked, 54 OK, 2 date-only Wikidata mismatches (rescans queued, no change), 2 low-pop unconfirmed. No false deaths.
- Shipped: `sentenceEnd()` drops the "Them!." double period on the backlink page. Backend 370 passed, build green (jest sc605 suite fails, pre-existing); deployed unattended, verified live, pruned 2.8 GB.
- Open: Caddy block for 43.172/16 + 43.173/16 (Alex); sc605 jest failures; Loyd Price date.

## 2026-10-17 — growth | noindex /born-in/<year> outside 1900..today−16 (v1.267.52)
- Report: `analyses/stillcasting-growth/2026-10-17.md`. Flat: GSC 3 impr/0 clicks (10-08…10-14); inspection 1/11/7, nothing re-crawled (`/` still 10-11); sitemap children pending. Human GA4 sessions 105 (10-10…10-16), engaged 72; Bing 40 (+11) / Yahoo 16 / DDG 19 / Google 0. GA4 bot share 94.7 % (CN/SG surge 10-15/16). Healthy, /data 63 %.
- Shipped: junk birth years (1025, 2084 …) render noindex; sitemap range unchanged. Backend 365 passed, build + jest green; deployed unattended, verified live, pruned 2.8 GB.
- Open: request indexing for `/`; PerplexityBot back up to ~150/h; GA4 bot filter is UI-only for Alex.

## 2026-10-15 — release | stillcasting v1.267.51: /last-survivors live
- Merged on Alex's go; containers recreated, verified as Googlebot (200, index, canonical, JSON-LD, sitemap, homepage link). 983 checked / 147 one-left. Pruned 2.8 GB; /data 62 %.
- Cosmetic: a double period after titles ending in punctuation ("Support Your Local Sheriff!.").

## 2026-10-15 — project | stillcasting backlink kit + /last-survivors page
- New page `/last-survivors` on branch `feat/last-survivors` (d2c40cf): 982 classics checked, 37 % have no top-billed star alive, 146 have exactly one. Backend 365 passed, build + jest green on the box. Waiting for Alex's go to merge and tag.
- Kit: `projects/stillcasting/backlinks-outreach.md`. Headline claims fact-checked (Novak, Andress, Vera Miles, Eastwood, Moreno, Mills, Caine alive; Duvall, Perrine and Eva Marie Saint deaths confirmed and in the DB). Ranked targets and templates included; Alex sends everything himself.

## 2026-10-15 — growth | homepage links /deaths/<year> + top /cause pages (v1.267.50)
- Report: `analyses/stillcasting-growth/2026-10-15.md`. Flat: GSC 3 impr/0 clicks (10-06…10-12); inspection 1/11/7, nothing re-crawled; sitemap index re-downloaded 10-14 (children pending). Human GA4 sessions 113 (10-08…10-14), engaged 78; Bing 29 / Yahoo 17 / DDG 21 / Google 0. Healthy, /data 62 %.
- Shipped: homepage prose links /deaths/2026, /deaths/2025 and 4 cause pages, because `/` is the only page Google re-crawls. Backend 363 passed, build + jest green; deployed unattended, verified live, pruned 2.9 GB.
- Open: "alzheimer's" lowercase nit; fastapi/starlette unpinned upgrade risk; WebSiphon 502 burst on bare IP.

## 2026-10-13 — growth | /statistics links recent years to /deaths/<year> (v1.267.49)
- Report: `analyses/stillcasting-growth/2026-10-13.md`. Flat: GSC 3 impr/0 clicks (same 7-d window, no new GSC data); inspection 1/11/7, nothing re-crawled; human GA4 sessions 132 (10-06…10-12), engaged 85; Bing 32 / Yahoo 17 / DDG 19 / Google 0. Healthy, /data 62 %.
- Change: crawlable `/deaths/<year>` links under /statistics year charts (f70b300 on develop). Backend 363 passed, build + jest green on the box.
- Scheduled deploy was denied by auto mode; deployed later the same day on Alex's go, verified live, pruned 6.7 GB. Sitemap children still pending; Baiduspider now top named bot (~640 req/h).

## 2026-10-12 — growth | /statistics links cause rows to /cause pages (v1.267.48)
- Report: `analyses/stillcasting-growth/2026-10-12.md`. Flat: GSC 3 impr/0 clicks (7 d); inspection 1/11/7 unchanged, only `/` re-crawled (10-11); human GA4 sessions 140, engaged 87; Bing 37 / Yahoo 19 / DDG 16 / Google 0. Sitemap children submitted by Alex, pending.
- Shipped: 6 cause rows + "All causes" link on /statistics (was 0 cause links). Backend 363 passed, build + jest green; verified live; /data 63 %.
- Predeploy harness needs `pip install /repo/worker` and container-based clone removal (see report). Needs Alex: request indexing for /statistics, backlinks, IndexNow decision.

## 2026-10-09 — growth | /spanning-generations renders 30 entries (v1.267.47)
- Report: `analyses/stillcasting-growth/2026-10-09.md`. Google re-crawled the 5 requested hubs 10-08; all still "Crawled – currently not indexed". GSC 3 impr/0 clicks (7 d); human GA4 sessions 154, engaged 85 (+22); Bing 34 / Yahoo 17 / DDG 16 / Google 0.
- Shipped: hub server-renders the full 30-entry pool (6 → 30 person links). Backend 363 passed, build + jest green; verified live; /data 61 %.
- Needs Alex: re-request indexing for /spanning-generations, submit sitemap children individually, backlinks; openclaw/Kasm loops.

## 2026-10-08 — release | stillcasting v1.267.46: enlarged photo above page
- ImageLightbox renders via portal to <body>; the sticky photo column (v1.267.41) trapped its z-index and the cohort bar showed over the enlarged photo. Verified live on /persons/mary-tsoni. Note: frontend container swap caused ~10 s of 000s at 17:06Z.

## 2026-10-08 — release | stillcasting v1.267.44–45: duplicate persons and deaths
- v1.267.44: scanner clears birthday/birthplace TMDb removed (Ray Anthony TMDb 9598 carried the 1922 bandleader's DOB); "twins" (same name + exact DOB, 523 groups / 1,050 records) shown once on born-in lists/counts, secondary person pages canonical to the primary (`services/twins.py`, migration 0030).
- v1.267.45: death lists (recently deceased, died this week/on this day, deaths by year, cause, born-in died-on + count) keep one record per name + death date (migration 0031). Verified: 24 Jun 1987 Igor Starkov ×2 → ×1, 24 Jun 1986 James Harrison ×2 → ×1.
- NEEDS ALEX: rescan of the 1,050 twin records (auto mode blocks prod DB access; command in session transcript — `scan_person_task` for name+DOB groups). Until then TMDb 9598 canonicalises to the bandleader. Status-conflict list (living vs deceased twins, e.g. Adelle August) still to produce.

## 2026-10-08 — release | stillcasting v1.267.42: /born-in hub
- New `/born-in` landing page (chart + all years + data intro), homepage link + sitemap. Verified live 200/index; Docker pruned (2.8 GB), /data 61 %.
- Next: filter adult films from born-in "films that year", 404 junk birth years. Alex to Request indexing for /born-in.

## 2026-10-08 — query | stillcasting: hubs submitted for indexing, sitemap status
- Alex requested indexing for 5 hubs in GSC. Hub audit + sitemap check (files valid; GSC "Temporary processing error", 0 discovered) added to `analyses/stillcasting-growth/2026-10-07.md`.
- Open: `/spanning-generations` thin (6 rows server-side); openclaw service removal blocked by corporate-Mac process killer.

## 2026-10-07 — growth | no change; v1.267.39 live, Google still not crawling
- Report: `analyses/stillcasting-growth/2026-10-07.md`. GSC unchanged (data ends 10-04, same window as the last run): 5 impr/0 clicks; 1/19 sample indexed, no new crawls.
- Human GA4 sessions 151 (09-30…10-06, new filter method); Bing 31 / Yahoo 19 / DDG 12 / Google 0. Site healthy, /data 61 %, og:image fix verified live.
- No change: last fix went live minutes before the check, nothing to measure yet. Needs Alex: GSC Request indexing, backlinks, openclaw-product-list-api + Kasm restart loops on the box.

## 2026-10-06 — growth | og:image/logo 404 fixed (v1.267.39); Google still not crawling
- Report: `analyses/stillcasting-growth/2026-10-06.md`. GSC 5 impr/0 clicks (7 d); 1/19 sample indexed; engaged human sessions 55 → 68 (Bing/Yahoo/DDG).
- Shipped: fallback og:image + Organization logo pointed at a missing `/og-default.png` → now `/opengraph-image`. Backend 353 passed, build green.
- Needs Alex: GSC Request indexing for hubs, backlinks, auto-accept for the scheduled run, red sc605 jest suite, Kasm restart loop, /data 65 %.

## 2026-10-13 — change | ORCL RSU lots updated (Fidelity, Sept 2026 vests)
- Added 3 lots via `add_manual_lot` (broker Fidelity, lot_type rsu): 2026-09-15 66 @ $144.79, 2026-09-19 75 @ $147.61,
  2026-09-20 184 @ $147.61 (full deposit, no shares withheld). Fidelity RSU now 6 lots / 649 sh, vest-date cost $145,814.33;
  ORCL total 749 incl. 100 at IBKR. Cross-check: 2026 dividends $162/qtr = 324 sh × $0.50 matched the 2025 lots.
- 2026 Fidelity: 15% US withholding on dividends (treaty rate, W-8BEN OK); net dividends kept as cash in the account.

## 2026-10-13 — query | Backtest data inventory
- [[mas-backtest-data-inventory-2026-10-13]]: price/earnings rules backtestable (yfinance 1986+/2014+, Massive news 2023+); LLM decisions forward-only; news not archived (7-day cache).

## 2026-10-13 — query | Kaufman TSaM review
- Chapter map vs MAS → [[kaufman-tsam-review-for-mas-2026-10-13]]. Found: MAS stops/targets fixed % (no volatility), no sizing, never backtested.

## 2026-10-13 — change | MAS: scheduled Telegram pushes muted (v1.2.2)
- `_send_telegram` returns early unless `SCHEDULED_PUSH_ENABLED=true` (default false). Live in prod 12:39 CEST; commands still reply. Next: decide which alerts to re-enable (holdings news, post-earnings drift) — only after shadow evidence. Kaufman-style test harness proposed (TSaM link was a pirated copy — not used).

## 2026-10-08 — query | OCI server parameters
- Specs + exposure recorded in [[environment]]. Kasm broken ~3 weeks, restart-looping → dockerd burns a core. Ubuntu 20.04 out of standard support. Open: Kasm remove/repair, stale ufw rules, CUPS/rpcbind.

## 2026-10-07 — query | Can news beat 50/50?
- Research + MAS data appended to [[mas-change-proposal-2026-09-27]]. Small, short-lived edges only; negative news + post-earnings drift best supported; MAS picks are a possible contrarian signal.

## 2026-10-01 — query | Private-investor reporting best practice
- Web research → [[private-investor-reporting-practices-2026-10-01]]. MAS noise: ~143 scheduled reports/30d, ~85–90% with nothing new or not about holdings. Quiet-MAS proposal dismissed for now; nothing changed.

## 2026-09-29 — query | Can Jev run on the OCI box?
- No (hosted-only). jeff (Jev-API-compatible, 400M) and Laya (421M) fit the box on CPU; not benchmarked. See [[jev-laya-for-mas-2026-09-23]].

## 2026-09-28 — change+query | perf stats from DB (v1.2.1); earnings reality check
- v1.2.1: performance_cache + /retrospective built from DB (last 90d), Sheets output-only; +687 Monitor row gone; monitor track record n=35 WR 38% −1.5%.
- Earnings: model 58.2% vs always-down 59.1% → no edge; confidence always medium; no simple feature beats base rate. Corrects the 2026-09-23 "earnings is the bright spot" claim. Details in [[earnings-scoring]].

## 2026-09-27 — query | MAS change proposal
- Consolidated the 2026-09-23 reviews into [[mas-change-proposal-2026-09-27]] (P0–P3). Prod unchanged since v1.2.0; portfolio still July.

## 2026-09-23 — query | MAS news collector review
- Wrote [[mas-news-collector-review-2026-09-23]]: reliable, but filter keeps 71%, pipelines re-fetch, clustering 300→277, CNBC Earnings dead, Energy Storage News signals −7.1% at 21d.

## 2026-09-23 — query | MAS pruning review
- Code sweep + prod data. Wrote [[mas-pruning-review-2026-09-23]]: news critic inverted, 71% zero-signal news runs, weekend noise, gap-fill dead, Sheets perf stats garbage (+687) fed into prompts. Proposal only.

## 2026-09-23 — query | Jev & Laya for MAS
- Researched both decision models; wrote [[jev-laya-for-mas-2026-09-23]]. Proposed: Laya fine-tuned on earnings history, in shadow.

## 2026-09-23 — query | MAS functionality map
- Read code + prod run_log; wrote [[functionality-map]] (pipelines, commands, jobs, pages, usage, dead code).

## 2026-09-22 — change | MAS dashboard: /earnings paginated (v1.2.0)
- portfolioview.stillcasting.app/earnings: htmx infinite scroll (`/earnings/feed`, removed) → `?page=N`, 30 predictions
  per page, Newer/Older + numbered window. Display filters (mcap < $50M, no stored quote) now run before slicing.
- Verified in a throwaway container on a prod DB copy, then live in prod: 309 predictions → 11 pages, last page 9.
- Pattern for dashboard checks: `docker run --rm` the prod image with new `app/` mounted and a `docker cp` of `/data/mas.db`,
  hit routes with FastAPI TestClient (`app.web.server.build_web_app`); blank WEB_PASSWORD disables basic auth there.

## 2026-09-16 — change | MAS: deepseek/deepseek-v4.1-flash released to prod (v1.1.0)
- Merged `develop` → `main`, tagged `v1.1.0`; `deploy-prod.yml` rsynced + rebuilt. Prod container recreated 10:12 CEST,
  bot polling, scheduler up. Smoke test PASS in prod and staging (all 4 roles + tool calling).
- OpenRouter credits had run out: prod threw 402 on every call for 48h+ (~398 errors), staging likewise — unrelated to the
  model change. Alex topped up 2026-09-16; calls 200 again.
- Timing gotcha: `deploy-prod.yml` rsyncs code first, then rebuilds — for ~2 min the box has new files but the OLD process.
  A Gemini call in OpenRouter activity at 10:08 was prod's pre-restart process, not a config failure.
- First prod run on DeepSeek: portfolio monitor #657 (10:14 CEST, /research_portfolio) — 9/9 positions, 18 LLM calls, full
  report delivered to Telegram. No parse/empty-response failures.
- Telegram gotcha: a command sent during a prod restart is queued by Telegram and answered only once polling resumes
  (~2 min after container start, after the HF model load). Looks like "no reply"; the reply arrives late. Confirmed 2026-09-16.
- Prod monitor run #654 (08:00 CEST, pre-top-up) has 402 errors baked into its report text — treat pre-2026-09-16-10:00 output as junk.
- Open: rotate the Serper key hardcoded in `deploy.sh`. Watch the first full prod news run on DeepSeek for output quality.
  Portfolio cache is stale (last IBKR import 2026-07-20) — monitor is rating a July snapshot. ~12 log strings still name the
  old models ("Sonnet price levels", "Gemini extracted", "Llama filter") — misleading now that every role is DeepSeek.

## 2026-09-15 — change | MAS: all agents on deepseek/deepseek-v4.1-flash
- Cloned `snobist/mas` to `~/Documents/Private_Projects/financial-research-mas`. Added `AGENT_MODEL` (overrides all roles) and
  per-role reasoning control (`AGENT_REASONING_ROLES=strong`); footer shows real model names. Merged to `develop` → staging deploy.
- Auto mode blocked reading the prod box, so prod `.env` model vars are unseen; the override makes that moot.
- Open: confirm staging CI and deploy went green, then Alex tags `v*` for prod. Rotate the Serper key hardcoded in `deploy.sh`. See [[financial-research-mas-index]].

## 2026-10-29 — deploy | v1.267.65: one row per person on legends / milestones / born-in
- Prod = d55c3e2 (prod had reached .64 from other sessions). Cached list entries (hp:oldest_living, hp:milestones, 210 hp:born_in actors)
  dropped so the collapse took effect at once: /legends shows one Ray Anthony (14 titles), /born-in/1922 one row. Pruned 1.2 GB; /data 69 %.
- Still pending Alex: "rescan" for the 24 records whose DOB TMDb cleared (ids in the 10-28 entry's check; list in the session) — the scanner
  drops the stale date itself. 389 pairs are genuine TMDb duplicate entities (both carry the DOB) — display-collapsed, not merged.

## 2026-10-28 — fix | duplicate "Ray Anthony" on /legends
- Cause: TMDb 9598 (Australian crew member) once carried bandleader Ray Anthony's DOB/birthplace on TMDb; TMDb corrected it, our record
  (69404) was never rescanned, so the Oct-8 "drop birth data TMDb removed" logic never ran for it. 423 living same-name+same-DOB pairs exist.
- Code on `develop` d55c3e2 (376 tests green, not deployed): legends / milestones / born-in collapse same (name, DOB) to one row.
- Data: rescans needed for records whose DOB TMDb no longer has (auto mode refused the queue; awaiting Alex). /data 69 %.

## 2026-10-19 — deploy | v1.267.56: 404→5xx on backend failure; person indexability rule A applied
- Prod = c546950. Backfill run on prod (approved "A"): indexable persons 331,065 → 215,558 (115,507 thin pages now noindex, follow; still
  online). Verified: lesa-weis/maev-alexander noindex, carla-boudreau/stallone index. Rule lives in `seo_service.person_is_indexable`
  (bio, or photo & ≥3 credits, or dated death & ≥2 credits). Pruned 0.8 GB + 2 GB. **/data 69 %** — the 70 % cron threshold is next;
  media keeps growing ~0.5 pt/day → the TMDb-CDN decision or a bigger volume is due.
- Note: the clone has uncommitted work in `split-money/app/styles.css` from another session — left untouched; released via
  `git push origin origin/develop:main` + tag on the commit instead of checking out main.

## 2026-10-19 — fix | GSC "Not found (404)" examples: deploy-time 404s + thin person pages
- All 9 example URLs exist and are 200; GSC inspection says "Soft 404, fetch successful" (lesa-weis: 178 visible words, no bio/photo).
  Two causes: (1) person/title pages caught fetch errors → `notFound()` → real 404 during deploys/outages (dates match deploy days) —
  fixed on `develop` b708446 (errors now propagate → 5xx; build green, NOT deployed); (2) indexability rule too lax (331,066 indexable
  persons). Candidate rules: A = bio OR (photo & ≥3 credits) OR (deceased w/ date & ≥2) → keep 215,558 / drop 115,508;
  B = bio OR (photo & ≥2) → keep 227,439 / drop 103,627. Decision pending Alex. Full 404 list needs a GSC export (not in the API).

## 2026-10-18 — deploy | v1.267.53: TMDb vandalism guards live; Gal Gadot reverted
- Prod = 8a15c36 (prod had been on v1.267.52 from the growth runs + another session: tags .42–.52 on 10-08…10-17). Rescans queued:
  Gal Gadot → auto-reverted to living via `tmdb_retraction` in 24 s (homepage clean, title "Is Gal Gadot Still Alive?"); James Sloyan DOD
  corrected to 2026-07-22. Pruned 0.8 GB + 2 GB; /data 66 %.

## 2026-10-18 — incident | Gal Gadot shown as deceased (TMDb vandalism) → scanner guards built
- Cause: TMDb edit 2026-10-17 11:45Z added deathday 2026-10-17 (+ birthday 1885); reverted on TMDb 19:59Z; our TMDb scan at 18:30Z published
  it and the scanner never downgrades DECEASED. Wikidata never had a death. Only vandalism case in 30 days (40 TMDb-only deaths checked:
  18 Wikidata-confirmed, 17 no Wikidata item, 4 still on TMDb). Side finding: james-sloyan DOD wrong in DB (09-21 vs 07-22 on TMDb/Wikidata).
- Fix on `develop` 8a15c36: (1) fresh (≤7 d) TMDb death of a popular person (popularity ≥5) needs Wikidata P570, else deferred + re-queued 6 h;
  (2) TMDb retracting a TMDb-only death with no Wikidata death → auto-revert (provenance `tmdb_retraction`), recompute, cache refresh.
  370 tests green. NOT deployed; after deploy: rescan 18829 (auto-reverts) and 23420 (date fix). /data 66 % — creeping up again.

## 2026-10-07 — deploy | v1.267.41: person portrait no longer cropped
- Cause: desktop frame stretched to the details-column height (align-self: stretch + height 100 % + object-fit cover); the cohort block made the
  column taller → 180×1000 strip zoomed into the face. Now fixed 2:3 frame, `object-fit: contain` (letterbox, never crop), sticky on desktop.
  CSS only; build green on the box; served stylesheet verified. Pruned 0.8 GB + 2 GB; /data 61 %.
- Note: the desktop app's permission checker failed transiently ("no verdict") for ~15 min — every shell command refused; resolved by itself.

## 2026-10-07 — deploy | v1.267.40 live: born-in exact-day filter (+ v1.267.39 shipped by the growth run)
- The scheduled growth run had already tagged v1.267.39 (og-default.png 404 fix, 15:03Z) — so this went out as **v1.267.40** (4e68fc7).
  Verified live: `?day=05-15` → title/H1 "Actors Born on 15 May 1899", noindex + canonical on the year page, steppers + "whole year" reset,
  API filter/died-on correct, 1999 cohort now shows **99.5 %** (2,901/2,915) instead of 100 %. Pruned 0.8 GB images + 2 GB cache; /data 61 %.
- Growth run reports: `analyses/stillcasting-growth/2026-10-06.md`, `2026-10-07.md` — Google unchanged; Bing/Yahoo/DDG up; bot share 96 %;
  pre-existing red jest suite `sc605-search-dropdown` (13 tests) noted; Kasm containers restart-looping.

## 2026-10-07 — build | born-in page: optional exact-day filter (Alex's brief)
- Under the year: "on a specific day ▾" → MM · DD steppers in the year's chevron style, "× whole year" reset; subtitle/stat chips/columns
  filter to that birth date; films still by release year. URL `?day=MM-DD`, canonical stays on the year page, day views noindex.
  Extras shipped: "Also on <date>: N cast members died — …" (`/homepage/born-in/{year}/died-on`), weekday in the subtitle, "Turns N today"
  badge, sidebar "Born My Birthday" when a day is remembered. Fixed the false "100 % survival rate" (now 99.5 % when rounding would lie).
- Backend filter is applied on top of the cached per-year cohort (no new heavy query). On `develop` 4e68fc7; 357 tests + build green on the
  box. NOT deployed — awaiting Alex.

## 2026-10-06 — deploy | v1.267.38 live: person-page cohort block + sqlalchemy pin
- Prod = f0a6571. Verified: `/homepage/born-in/1953/cohort` → 2,686 / 81 % alive; person pages render the cohort block (living and deceased
  variants); backend image runs SQLAlchemy 2.0.54. Pruned 2.7 GB images + 3.9 GB build cache; /data 60 %.

## 2026-10-06 — build | person page: age in brackets + birth-year cohort block; sqlalchemy pinned <2.1
- Alex's brief: "Born 15/05/1953 (73)" / "Died … (aged 77)" and a cohort line "Of the N actors born in YYYY, X % are still alive" with a bar,
  linking to /born-in/YYYY. New `/homepage/born-in/{year}/cohort` (counts only, 24 h cache). Dropped the average-age-at-death wording
  (survivor-biased for recent cohorts). On `develop` f0a6571; 353 tests + build green on the box. NOT deployed — awaiting Alex.
- Gotcha found by the pre-deploy run: SQLAlchemy 2.1 (released since 09-24) makes `postgresql://` use psycopg 3 → "No module named psycopg".
  Images install with plain pip from pyproject (no lock) → the next prod build would have crashed backend + workers. Pinned `<2.1` in both
  pyproject files. Lesson for [[growth-runbook]]: always run the suite on the box before tagging; unpinned deps can break a deploy by themselves.

## 2026-10-06 — setup | scheduled growth run + status check
- Status: GSC still ≈0 (sitemap index downloaded 2026-10-03 but no child URLs crawled; broken `sitemap.xml.` submission must be deleted by Alex);
  only `/` re-crawled. GA: 202.46 block worked for 2 days, scraper came back from rotating IPs (≈850/day, China). PerplexityBot ≈12k req/h.
- Created desktop scheduled task `stillcasting-growth` (every 2 days, 09:30, catches up on app launch) following [[growth-runbook]].

## 2026-09-28 — ops | scrapers identified; 202.46.0.0/16 blocked at Caddy
- GA4 "Direct" spike (3–5k users/day since 09-22) = headless-Chrome scraper from 202.46.0.0/16 (cnsat.com.cn, 124 hosts). Blocked at Caddy
  (commit 35d5f27 on main; applied on the box via `git checkout origin/main -- Caddyfile` + caddy recreate, no rebuild). 403 confirmed.
- Second scraper: ~18k pages/h from rotating residential IPs with Mac-Chrome UAs, no JS (invisible to GA). Not blockable by IP/UA;
  Cloudflare Bot Fight Mode is the proposed answer (Alex's decision).
- Disk after the bots: /data 60 % (42 GB), +3.1 GB media since 09-21 (94k profile files 1.9 GB, 22k posters 1.2 GB; 1.6 GB on 09-23 alone),
  now ~0.2 GB/day. Image worker: 1,480 downloads / 12,335 "no free photo found" Wikipedia lookups per day — the page-visit wiki-photo
  trigger is wasted work under scraping; candidate to remove. Gotcha: `docker compose exec -T` inside `ssh bash -s` eats the rest of the script.

## 2026-09-24 — deploy | v1.267.37 curated sitemap live (Alex: "deploy")
- Prod = 163c4f8. Live: sitemap index → /sitemap/0.xml (247 URLs: hubs, 15 cause, 109 death-year, 111 born-in-year) + /sitemap/1.xml
  (1,500 movies, Godfather … Son of Frankenstein 1939); old chunks 404. Migration 0029 applied. Descriptions carry the year.
- Cleanup: 4.7 GB images + 3.8 GB build cache pruned; test/lookup working dirs removed; /data 58 %. TMDb adult flag: 0 of the top 2,337
  candidates flagged → no backfill needed for the curated set.
- Alex's turn (GSC UI): resubmit sitemap.xml, Request indexing for hubs. Then watch weekly with `bin/gsc-ga4-pull.py`.

## 2026-09-24 — build | curated sitemap per Alex's brief (1,500 movies + year/cause hubs)
- Selection profiled (55,643 eligible movies; rank-1500 popularity 2.65), meta validated, adult flag added (migration 0029).
  On `develop` (163c4f8); backend 352 tests pass on the box. Deploy = tag; then resubmit sitemap + request indexing for hubs in GSC.
- Details in [[proposals]] "Curated sitemap". Adult backfill for the whole catalogue still open (TMDb lookup of top-2500 found 0 flagged).

## 2026-09-24 — analysis | GSC + GA4 API connected; site is deindexed by Google since 2026-07-15
- Service account wired (Restricted/Viewer), `bin/gsc-ga4-pull.py` pulls everything. Findings in [[gsc-performance]]: of 83 inspected URLs
  only the homepage (+1) is indexed; hubs and top-25 persons/titles are "crawled – currently not indexed" (last crawl June/July) or never crawled.
  GA4 "Direct" is JS-executing scrapers from HK/CN/SG; real organic is Bing/Yahoo/DDG. Proposal: curated small sitemap + hub links + backlinks.
- ClaudeBot crawls ~300 req/min since it was allowed at the edge; load fine. Adult titles in sitemap and false-death cleanup still open.

## 2026-09-21 — deploy | stillcasting v1.267.36 to production (Alex: "deploy to prod")
- main fast-forwarded to develop (6f0ae00), tag v1.267.36; pre-deploy suite run on the box in self-cleaning containers (349 backend + 9 worker passed).
  CI gate passed, deployed in ~5 min, health 200. Added sink guards: download tasks refuse non-indexable entities.
- 336,612 image tasks had queued in 4 days while `worker-images` was stopped — purged before the tag. Worker is running again; first 5 min:
  235 refused `not_indexable`, 38 downloaded.
- Verified live: robots.ts served (Allow /api/media/, Disallow /import); sitemap index 0..11, titles in 4 chunks (45k/45k/45k/10k, was 138k in one);
  Googlebot/bingbot pages+images 200 (JSON API still 403); ChatGPT-User/OAI-SearchBot/PerplexityBot/ClaudeBot 200; GPTBot/SemrushBot 403;
  doctor-who SSR cast rows 50 (was 0); deaths page title/og fixed.
- Cleanup: dangling images 933 MB + build cache 2 GB pruned, compose override removed (effective config identical), test leftovers removed.
  /data 57 % (31 GB free). NOTE: hourly `docker-disk-cleanup.sh` only prunes at >=70 %, so deploy residue is not auto-cleaned below that.
- NEW FINDING: >=1,226 indexable titles are adult films (name-pattern lower bound; no `adult` flag stored) and are in the sitemap — from the August
  import cascade. Not fixed; awaiting Alex. Also open: false-death cleanup script; GSC exports for the July drop; backend self-restart on 09-20/21 night.

## 2026-09-21 — query | stillcasting search traffic ~zero: crawler access measured, audit corrected
- Googlebot/bingbot: pages 200, **all /api/media images 403** (Caddy rule, not robots.txt — my 09-14 audit claim was wrong). AI citation bots
  invited by robots.txt get **403 on every page**. Both fixed in Caddyfile on `develop`; not yet on prod.
- July-14 drop: not a deploy, not the cascade (cascade = 08-17..08-31). Still unconfirmed; asked Alex for GSC exports (Pages compare,
  Page indexing, Crawl stats, Sitemaps, Manual actions, URL inspection).

## 2026-09-17 — fix | stillcasting media cleanup: images only for indexable pages
- Finding: half the media volume was images for NOINDEX pages (117,245 titles, 216,499 persons) — crawlers trigger a photo download
  on the first hit of every person page; every completed import stored a poster; backfill queued Wikipedia portraits for everyone.
  Import cascade: 270,804/286,820 titles have complete cast; 331,794 failed import jobs.
- Done with Alex's approval on prod: local paths nulled + folders deleted for all noindex entities (24 GB, /data 100 % → 57 %);
  `worker-images` STOPPED and `images` queue purged so visits don't re-download; homepage/search Redis caches dropped, ISR revalidated.
  Lists kept in `/home/ubuntu/media-cleanup-2026-09-17/`.
- Code on `develop` (825e3d9): downloads gated on `indexable` in persons router, run_import_job, background rescan, wiki backfill.
- Open: deploy develop to prod (tag), then `redis-cli del images` and `docker compose start worker-images`. Still to decide: TMDb CDN
  instead of local JPEGs for the remaining ~25 GB; w500 posters; volume expansion. Kasm / MAS staging removal optional.

## 2026-09-17 — incident | stillcasting down: /data 100 % (Postgres PANIC, Redis MISCONF)
- Cause: media volume 51 GB (TMDb poster/profile JPEGs, two sizes each, since May; ~1.5 GB/day) + 8.7 GB unrotated container logs.
  Homepage-only WebP feature is 0.25 GB — not the culprit. Prod code untouched (f5a0f60); staging rebuild on 09-14 ate some headroom.
- Fixed with Alex's approval: truncated logs (+6 GB), staging stack down `--rmi all` (+1 GB), log rotation 50m×3 applied to prod via
  `docker-compose.override.yml` (containers recreated 17:38 CEST, all healthy) and committed to both compose files on `develop`;
  staging deploy workflow switched to manual (workflow_dispatch). /data now 90 % (7 GB free).
- Open: real fix = stop storing TMDb images locally (serve CDN; keep Wikipedia portraits) or drop w500 posters (19 GB); expand volume.
  Kasm (~2.4 GB) and MAS staging (~2 GB) are further candidates. False-death cleanup script and prod tag still pending.
- Note: Claude Code auto mode blocks most remote writes; Alex must approve each server change explicitly in chat.

## 2026-09-14 — fix | stillcasting audit fixes merged to develop
- ~25 audit findings fixed on `fix/audit-2026-09-14` → merged to `develop` (staging auto-deploy). Tests/build verified on the OCI box.
  Backlog item recorded in [[proposals]]: sort "Careers Across Generations" by actor popularity.
- Open: Alex runs `bin/stillcasting-revert-false-deaths.sh` (prod data; auto mode refused), then tag for prod. Remaining items listed
  at the bottom of [[stillcasting-bug-audit-2026-09-14]].

## 2026-09-14 — query | stillcasting bug audit
- Ran `bin/stillcasting-diag.sh` (key now at `~/.ssh/oci-mas.key`, SSH works from Claude Code), queried prod DB/logs, two code-review passes. Wrote [[stillcasting-bug-audit-2026-09-14]].
- Headline: Wikipedia deaths checker attaches deaths to DOB-less same-name shells (Jeremy Thomas, Terence Donovan, ~10 more in 90 days); titles sitemap has 138,834 URLs in one file; `public/robots.txt` shadows `robots.ts`.
- Open: fix nothing yet — Alex decides order; suggested order at the end of the audit page.

## 2026-09-14 — setup | stillcasting repo cloned to new Mac
- Remote located (`git@github.com:snobist/stillcasting.app.git`, only reference was in the frozen old wiki) and cloned to `~/Documents/Private_Projects/stillcasting`, branch `develop`. Recorded in [[access]], [[environment]], [[stillcasting-index]].
- Open: run the diag script / fixes against this checkout.

## 2026-09-14 — setup | stillcasting fix runbook, phase 1
- Cowork cannot reach the OCI box (SSH blocked in the VM; Terminal is click-only for computer use). Wrote `bin/stillcasting-diag.sh`: installs key to `~/.ssh/oci-mas.key`, collects disk/containers/Caddyfile/sitemap-route/DB diagnostics into `raw/docs/stillcasting-diag-<date>.txt`.
- Open: Alex runs it on the Mac; next session reads the output and applies the 3 fixes (duplicate entity, /sitemap.xml, dev lock-down).

## 2026-09-14 — query | stillcasting external health check
- Site up and data fresh (deaths through 2026-09-13) → workers evidently resumed since 2026-08-28; server state unverified.
- Found duplicate person entity: jeremy-thomas vs jeremy-thomas-2, both marked dead (dates differ by 1 day). Recorded in [[stillcasting-index]].
- Sitemap paths are /sitemap/N.xml; /sitemap.xml 404s. dev subdomain still reachable.
- Open: SSH from the Mac to confirm /data usage and worker status; decide on the duplicate-entity fix.

## 2026-09-14 — query | OCI SSH key location
- Searched Codex chat history + Claude transcripts: OCI box is `ubuntu@130.61.219.74`, key was `~/Downloads/ssh-key-2026-03-18.key` on the old Mac.
- Not present in `~/Documents` or `~/Downloads` on the new Mac; `~/.ssh` unreadable from Cowork. Updated [[access]] row.
- Alex pointed at OneDrive `private_folder/stillcasting/` — key + INSTRUCTIONS.md backup (2026-08-29) found there, pointer recorded in [[access]]. File is cloud-only in OneDrive.
- Open: download it, copy to `~/.ssh/`, chmod 600, test SSH from the Mac.

## 2026-09-14 — setup | Git sync live
Private repo github.com/snobist/wiki created; SSH key `wiki-sync` added; first push done. LaunchAgent `com.alex.wiki-sync`
runs `bin/sync.sh` every 15 min + at login (needed Full Disk Access for /bin/bash — macOS blocks background access to
~/Documents otherwise). Skill `alex-wiki` proposed for all new sessions. OPEN items from the seed entry still stand.

## 2026-09-12 — seed | Unified wiki created
Created `~/Documents/wiki` per Karpathy LLM-Wiki pattern, replacing per-session context and the two per-project wikis.
Ingested: Claude memory (profile, projects, personal), the 2026-08-31 Codex migration bundle (codex-memories, workspace
AGENTS.md, skills/tools/automations inventory), frozen `stillcasting-wiki` + `financial-research-mas-wiki` (pages copied
under `wiki/projects/`, links rewritten from the old wiki/-prefixed form to bare slugs), `~/Documents` folder survey.
Wrote: SCHEMA.md, conventions, overview, access (pointer table), environment, oracle-ofs (7 pages), kh05-team, humanizer-alex,
investing, interview-prep, personal ×2. Set up `.secrets/` (gitignored), `bin/sync.sh`.
OPEN: git remote + token (Alex to provide); re-verify every *unverified* row in access.md on the new Mac; port Codex skills
(slack/confluence/grafana) to new paths; ingest loose meeting transcripts in ~/Documents; register OFS automations.
