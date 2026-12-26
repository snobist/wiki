# stillcasting — backlink outreach kit

`Last-verified: 2026-10-15`. Why: Google judges the site "crawled – currently not indexed" at scale because the domain has close to no authority
(see [[gsc-performance]]). Internal linking alone has not moved it in six growth runs. The site needs real links.
Asset: **https://stillcasting.app/last-survivors**, live since 2026-10-15 in v1.267.51 (commit d2c40cf). Verified as Googlebot: 200, `index, follow`, canonical, ItemList JSON-LD, in `/sitemap/0.xml`, linked from `/`.
Rule: Alex sends every email or post himself. Nothing here has been sent.

## The asset: "Last Surviving Stars of Classic Films"
- Of the 982 most popular English-language films from 1930–1985 that have a fully verified top-10 billed cast, **359 (37 %) have no
  top-billed star left alive**. **146 have exactly one**, and those films are listed. Data as of 2026-10-15 (prod DB, read-only).
  The page recomputes from the DB with a one-hour cache, so after deploy the exact numbers may shift slightly.
- Quotable lines. Each was checked against the DB's top-10 cast, and the survivor was confirmed alive by 2026 news (sources below):
  - **Kim Novak** (93) is the last surviving top-billed star of *Vertigo* (1958).
  - **Ursula Andress** (90 in March 2026) is the last of *Dr. No* (1962), the first Bond film.
  - **Vera Miles** is the last of *Psycho*, *The Searchers* and *The Man Who Shot Liberty Valance*: three canonical films, one survivor.
    (Her birth year is given as 1929 by some sources and 1930 by others; the DB says 1930.)
  - ~~**Clint Eastwood** is the last of *Where Eagles Dare* and *Kelly's Heroes*~~ **Do not use: he died 2026-12-22.** Both films now have no top-billed star left on our list.
  - **Rita Moreno** (94) is the last of *Singin' in the Rain*. The Plaza Classic Film Festival says the same.
  - **Hayley Mills** (80) is the last of *The Parent Trap* (1961). ~~**Michael Caine** is the last of *The Italian Job* (1969)~~ **do not use: he died 2026-12-01 (our DB).**
  - **Angie Dickinson** (95) is the last of five: *Rio Bravo*, *Ocean's Eleven*, *Point Blank*, *The Killers*, *Jessica*. This is the strongest hook, but there was no reliable 2026 confirmation that she is alive (and no death report), so check before naming her.
  - Live page (2026-10-15): 983 films checked, 359 with none left, **147** with one left, 22 people who are the last survivor of 2+ films (Margaret O'Brien 4, Kim Novak 4, Debra Paget 3).
  - 2026 deaths that created survivors: Robert Duvall (2026-02-15), which leaves Kim Darby in *True Grit*; Valerie Perrine (2026-03-23), which leaves Jack O'Halloran in *Superman* (1978).
- Caveat to state honestly when asked: "top-billed" means the first 10 credited cast in TMDb billing order. Rita Moreno is #8 in *Singin' in
  the Rain*, and for some films TMDb's order puts bit players in the top 10 (Bess Flowers in *Vertigo*). Films with any
  unverified top-billed credit are excluded.
- Fact-check sources (2026-10-15): Duvall death ([legacy.com](https://www.legacy.com/legacy/notable-deaths/robert-duvall)); Perrine death
  ([KTTC](https://www.kttc.com/2026/03/23/superman-actress-valerie-perrine-dies-82)); Novak alive ([ACMI MIFF 2026](https://www.acmi.net.au/whats-on/miff-2026/kim-novaks-vertigo/));
  Andress turned 90 ([nau.ch](https://www.nau.ch/news/schweiz/bondikone-ursula-andress-wird-90-67107679)); Eastwood 96, retirement claim
  ([3dvf](https://3dvf.com/en/at-96-clint-eastwood-retires-as-actor-and-director-son-kyle-confirms/)); Moreno
  ([BroadwayWorld, Oct 2026 event](https://www.broadwayworld.com/article/Rita-Moreno-to-Join-ICONIC-DIALOGUES-at-Lehman-College-20261001),
  [Plaza Classic](https://plazaclassic.com/news/rita-moreno-returning-to-the-plaza-classic-film-festival)); Mills
  ([Hello!, BFI screening Sep 2026](https://www.hellomagazine.com/us/921814/the-parent-trap-star-hayley-mills-80-looks-incredible-in-rare-appearance-65-years-after-child-stardom/));
  Caine ([AOL](https://www.aol.com/articles/latest-post-93-old-michael-022234289.html)); Vera Miles: no 2026 news, biography published 2025
  ([Kirkus](https://kirkusreviews.com/book-reviews/christopher-mckittrick/vera-miles/print)).
  **Re-check that the survivor is alive on the day you send any pitch that names them.**

## Targets (researched 2026-10-15; recency checked; nobody contacted)
Send in this order. One personal email each, spaced over 1–2 weeks after the page is live.

### A. Send first
| Target | Why | Route | Template |
|---|---|---|---|
| Laura's Miscellaneous Musings, https://laurasmiscmusings.blogspot.com/ | Weekly "Around the Blogosphere" classic-film links post (latest 2026-10-10; next 2026-10-24) | Contact Me email on the blog | A, ask for the links roundup |
| Classic Movie Blog Association, https://clamba.blogspot.com/ | Hub for about 100 classic-film blogs; member features (latest 2026-10-05) | classic.movie.blog.assoc@gmail.com | A |
| Classic Movie Hub, https://www.classicmoviehub.com/blog/contact/ | Big hub; asks for "a brief description of your idea and any relevant links" | classicmoviehub@gmail.com | A, short, no sales tone |
| MovieFanFare, https://www.moviefanfare.com/ | Ran "Sole Survivors: Last Living Cast Members of 14 Classic Sitcoms" (2024-12-13), the same topic | submissions@moviefanfare.com | A, mention that piece |
| Comet Over Hollywood, https://cometoverhollywood.com/ | Very active (2026-10-12) | email on /about/ | A |
| The List: Tara Edwards (Psycho, 2026-07-26), O. Z. Reyes (Goldfinger, 2026-07-16), Heather Baver (To Kill a Mockingbird, 2026-07-16) | A 2026 series in exactly this format: "Only surviving cast member of hit '60s classic X" | Find each writer's contact or social; no tips route found | B: "146 more films for your series" |
| Remind Magazine, "Who Is Still Alive From…" series (e.g. The Searchers, Gabrielle Moss, 2025-05-26) | Recurring series in this format; posts daily | https://www.remindmagazine.com/contact-us/ | B |
| r/dataisbeautiful | [OC] chart of the 37 % / one-left split | Post yourself; data source + tool in the first comment | D |

### B. Second wave
- Greenbriar Picture Shows (grbrpix@aol.com, active 2026-10-12): data-curiosity angle.
- 50 Westerns From The 50s (comments/social only): Vera Miles westerns; use a birthday post as the hook (Vera Miles's birthday is Aug 23).
- Silver Screenings; Out of the Past (Raquel Stecher, also writes for TCM); I See a Dark Theater (form at /contact).
- ScreenCrush, "shows with one surviving star" (Stephen Lenz, updated 2025-12-22): TV angle; our page is films only.
- Looper / Slashfilm 2023–24 "only major actor still alive from Dr. No / Psycho" writers: offer the data for the next one.
- Straight Dope "Who are our current Abe Vigodas?" thread (page 69, active 2026-07): join the conversation with specific facts; site promotion only as a reply, never a new thread (rules: own ventures go in Marketplace).
- ResearchBuzz: covered "Who's Alive and Who's Dead" tools in 2011 and still runs. **Dead or Alive Info (deadoraliveinfo.com) is down** (DB crash error), so pages that still link to it are broken-link-replacement pitches.
- Show HN: borderline (Show HN excludes reading material), so submit as a plain link if at all.

### Skip or check first
- r/classicfilms, r/oldhollywood, r/TrueFilm: rules were not retrievable (Reddit blocked the researcher). Read each sidebar before posting; r/TrueFilm bans self-promotion outside its weekly plug thread.
- Data Is Plural: looks paused (last edition 2025-08-27). Home Theater Forum: needs owners' permission. Nitrateville, DVDTalk, Classic Horror Film Board: unverified.
- Competitor to watch: whosaliveandwhosdead.com (since 1997, updated 2026-10-09).

### Freshness proof for pitches
Eva Marie Saint died 2026-10-06; our pipeline recorded it the same day. Use this as the "updated daily" proof.


## Templates (Alex edits and sends; keep each one personal)
**Before sending: check every named person on https://stillcasting.app/last-survivors the same day** (Clint Eastwood was still in these texts after he died, corrected 2026-12-26), and update the counts.

### A. Classic-film blogger / newsletter (email or contact form)
Subject: Vera Miles is the last one standing from Psycho, The Searchers and Liberty Valance

> Hi {first name},
>
> I read your piece on {specific post} and thought you might like a dataset I built.
>
> I run StillCasting, a small site that tracks which cast members of a film are still alive. I took the top-billed casts of about 1,000 classic
> English-language films (1930–1985) and checked who is left. 37 % have no top-billed star alive. In 146 there is exactly one left:
> Kim Novak for *Vertigo*, Ursula Andress for *Dr. No*, Hayley Mills for *The Parent Trap*, and Vera Miles for three John Ford and
> Hitchcock classics at once.
>
> The full list, updated daily: https://stillcasting.app/last-survivors
>
> If it's useful for a post or a links roundup, feel free to use any of it. If you spot an error I'd really like to hear about it.
>
> Alex

### B. Journalist who wrote a "last surviving cast member" story
Subject: Data for your "last surviving" beat: 146 classics down to one star

> Hi {name}, I saw your {date} piece on {article}. I maintain a dataset that answers that question across about 1,000 classic films and updates
> daily. Right now 146 classics have exactly one top-billed star alive, and 37 % have none. When another death happens, the page shows which
> films lost their last link to the original cast: https://stillcasting.app/last-survivors. Happy to pull a custom cut (by decade,
> studio or genre) if it helps a story. Alex

### C. Reddit: r/classicfilms (check the sub's self-promotion rule first; post as a discussion, not an ad)
Title: I checked the top-billed casts of ~1,000 classic films: 146 are down to their last surviving star

> Some I didn't expect: Vera Miles is the last top-billed actor alive from Psycho, The Searchers *and* Liberty Valance. Hayley Mills is the last
> from The Parent Trap. Rita Moreno is the last from Singin' in the Rain.
>
> Method: the first 10 billed cast (TMDb order) of the 1,500 most popular English-language films from 1930–1985. A film is skipped if any of
> those 10 has an unverified status. 37 % have nobody left.
>
> Full list (my site, updated daily): https://stillcasting.app/last-survivors. Which ones surprised you, and did I get any wrong?

### D. r/dataisbeautiful (needs an [OC] chart image + a source comment)
Chart: a stacked bar or histogram of 982 classic films by number of top-billed cast still alive (0 / 1 / 2–3 / 4+), by decade.
Title: [OC] How many top-billed stars are still alive from ~1,000 classic films (1930–1985)
Source comment: data = TMDb credits + Wikidata/Wikipedia death records via StillCasting; tool = {matplotlib}. I can make this chart on request.

### E. Data Is Plural (looks paused since 2025-08; only if it resumes)
> "Last surviving stars of classic films": a daily-updated list of ~150 classic films (1930–1985) with exactly one top-billed cast member alive,
> plus the share with none (37 %). Built from TMDb credits and Wikidata/Wikipedia death records. https://stillcasting.app/last-survivors

### F. Event playbook (when a top-billed star on the list dies)
Within 24 h: check that the page has updated (the film drops off, or the survivor changes). Post a short "{film} has lost its last
top-billed star" note with the link in r/classicfilms (if the rules allow) and reply to journalists covering the death with the "which classics
does this leave with one star" angle. No mass emails.

## Do not
Buy links, use link exchanges or PBNs, post the same text across many subreddits, or post on Wikipedia (conflict of interest; it would also be reverted).
