# Doppelgänger development plan

Dec 12, 2026 · @Ernest · user journey revised Dec 13, 2026

## Summary

Doppelgänger is one installable web app for 3 people, built on the 2nd-Brain codebase. Home is a character sheet: three stats scored 0–100 (Strength, Stamina, Knowledge) and skills that take 10,000 hours to master. Body, Mind and Money sit behind it.

This plan turns the [Doppelgänger build plan](https://claude.ai/artifact/YGk9JdK7JgBfj9vATsez5b) into engineering work, with these decisions:

- **Four tabs:** Home (stats and skills), Body, Mind, Money. Skills live on Home.
- **Money is built into Doppelgänger, modelled on [Sure](https://github.com/we-promise/sure).** Its screens, data model and IBKR approach are the reference; no Sure code is copied and no Sure service runs. Aureus is retired.
- **Design follows [Astryx](https://github.com/meta/astryx)**, Meta's open-source design system, everywhere except Mind, which keeps its current fonts and feel.
- **Skill hours are counted automatically where possible** (Garmin activities, flashcard reviews, reading time) and confirmed in a 10-second evening check-in. No timer.
- **The gym logger stays**, pre-filled from Garmin's own exercise sets.
- **Garmin data must be complete** before Body is built: Vitals' login works but misses data.
- **One XP system:** skill hours. 2nd-Brain's fast XP layer is removed.
- **Cut:** Rabbithole, ThinkTank, Map, Books, the desktop app, receipt scanning and the skill timer. Trending stays.

|  |  |
| --- | --- |
| Users | 3 (you plus 2 invited), each with a Garmin watch |
| Platform | Web app installed to the home screen (PWA), on phone and desktop |
| Tabs | Home, Body, Mind, Money |
| Codebases | Doppelgänger (TypeScript, from 2nd-Brain) and the Vitals engine (Python) |
| Retired | Vitals frontend, 2nd-Brain desktop app, Aureus |

## Core user journey

A user opens Home in the morning, logs a workout right after training, and spends 10 seconds confirming the day's skill hours in the evening. The app does the counting: Garmin activities, flashcard reviews and reading time become skill hours by themselves, and the check-in only confirms them and adds what the app can't see. Bank transactions and IBKR holdings arrive on their own and are reviewed once a week.

**First run (once per user, about 2 minutes):**

1. **Accept the invite.** Only the 3 allowed emails can register.
2. **Install to the home screen.** Needed for the check-in reminder on iPhone; skippable on desktop.
3. **Create your double.** Name it, pick 3 to 5 skills, and say where each skill's hours come from: a Garmin activity type (running, cycling, strength, swimming…), Mind (flashcards, reading or quizzes with a given tag), or "I'll log it". A skill can have more than one source.
4. **Land on Home.** Knowledge is scored straight away from existing flashcards. Strength and Stamina show "Connect Garmin" until Body is set up.

Nothing else is asked up front. Each connection is set up where it's first needed, and a short setup list on Home shows what's left until it's all done:

| Setup | Asked | Takes | Available from |
| --- | --- | --- | --- |
| Connect Garmin | First time Body opens, or when a skill gets a Garmin source | 1 minute; history backfills in the background | Phase 3 |
| Race goal | First time Stamina's detail opens | 30 seconds | Phase 3 |
| Bodyweight (without a Garmin-linked scale) | First time Strength's detail opens | 10 seconds | Phase 3 |
| Accounts and starting balances | First time Money opens | 3 minutes | Phase 4 |
| Bank alert forwarding (guided Gmail filter) | Right after accounts | 2 minutes | Phase 4 |
| IBKR Flex token and query ID | Money → Investments, optional | 2 minutes | Phase 4 |

**Day one isn't empty.** Strength and Stamina are computed from the Garmin history the backfill brings in, usually within the first night, rather than after weeks of new data. A stat whose data is still thin shows how far calibration has got ("calibrating · 4 of 6 weeks"), never a confident score.

**Where skill hours come from:**

| Source | What counts | Example |
| --- | --- | --- |
| Garmin activity | The activity's moving time, on the day it happened | A 45-minute run → Running 45m |
| Mind flashcards | Review time on cards with the skill's tag | 12 minutes of Japanese cards → Japanese 12m |
| Mind reading | Active reading time on items with the skill's tag (articles, documents, notes) | 30 minutes on a tagged ML paper → Machine learning 30m |
| Mind quizzes | Time on quizzes for the skill's tag | — |
| Check-in | Anything the app can't see | Guitar 1h |

Detected hours count as soon as they are seen; the check-in confirms or corrects them. Reading counts only while the page is visible and the user has scrolled or tapped within the last 2 minutes, so an open tab earns nothing. Every skill is capped at 8 hours a day, whatever the source.

**The daily loop:**

| When | What the user does | What happens without them |
| --- | --- | --- |
| Morning | Opens Home: Strength, Stamina and Knowledge with their changes, plus skill levels; the day's brief is one tap away in Mind | Overnight: Garmin sync, IBKR sync, brief, stat snapshot |
| After training | Opens the gym logger, which fetches the session from Garmin on the spot and pre-fills the sets; fixes weights and saves (about 30 seconds) | Runs and other activities sync and become skill hours |
| During the day | Reads, reviews flashcards and studies in Mind whenever they like; nothing required | Reading, review and quiz time accrue to linked skills; forwarded bank alerts become transactions |
| Evening | Opens the check-in: the day's detected hours are already listed. One tap confirms; tapping a row adjusts it; "I'll log it" skills take a duration (15m, 30m, 1h, 2h+). About 10 seconds | Hours roll into skill levels; level-ups are recorded |
| Weekly (Sunday) | Reads the weekly review on Home and clears Money's review queue in one pass | Review built from the week's snapshots and hours |

Flashcards and the transaction review are no longer evening chores: cards are reviewed in Mind whenever they are due, and uncertain transactions wait for the weekly pass. Money nudges sooner only if more than 20 are waiting.

**The check-in.** One reminder at a time the user picks (default 9pm), sent only if the day isn't confirmed yet. An unconfirmed day keeps its detected hours; "I'll log it" skills get nothing until the user fills them in, which they can do from Home up to a week back. A level-up or rank change gets a short full-screen moment, because at square-root pacing they are rare.

**When Garmin is slow.** Opening the gym logger pulls that user's activities for today on demand (at most once every 10 minutes, within the rate governor). If the watch hasn't synced to Garmin Connect yet, the logger says so, offers "Check again", and allows a manual log. When the Garmin activity arrives later, it attaches to the manual workout instead of creating a second one, and the user's weights are kept.

**Each double is private.** No user sees another's stats, skills, body or money data.

## Base design

The design is phone-first, calm and sparse: four tabs, one main action per tab, and Home readable at a glance. Astryx sets the look everywhere except Mind, which keeps its current fonts and feel.

**Principles:**

- **Home is a character sheet.** Three 0–100 stats and the skill levels, nothing else: no daily score, no feed, no money.
- **Fewer screens.** Each tab has at most three sub-screens. Anything rarer lives in Settings.
- **Thumb reach.** A bottom tab bar, plus one floating action button per tab.
- **Honest numbers.** A stat built on too little data says "calibrating" instead of showing a confident score.
- **Game touches, sparingly.** Levels, ranks and a level-up moment; no streak guilt or badge clutter.
- **Private by default.** Money never appears outside the Money tab, and no user sees another user's double.

**Look: Astryx, with Mind kept as it is.** Use [Astryx](https://github.com/meta/astryx) components (`@astryxdesign/core`, React 19) for the app shell, Home, Body and Money. It accepts Tailwind class names, so it sits beside Mind's existing Tailwind and shadcn code. Start from one of its themes, then override its colour variables so the stat colours and accent match across both systems. Mind keeps its current components, fonts and reading feel inside the shared shell. Astryx is in beta, so pin its version.

**Navigation:** four bottom tabs. Body, Mind and Money use a segmented control for their sub-screens; search and the account menu sit in the top bar.

| Tab | Screens | Main action button |
| --- | --- | --- |
| Home | Character sheet (stats and skills), skill detail, weekly review | Evening check-in |
| Body | Today (readiness and recent activities), Gym log, Trends | Log a workout |
| Mind | Today (brief), Read (Feeds, Trending, Directory, Documents), Ask, Study | Ask a question |
| Money | Overview (net worth, cash flow, spending by category, budgets), Transactions (with review queue and rules), Investments | Add a transaction |
| Everywhere | Onboarding, search, settings (connections, accounts, check-in time, export, delete account), level-up moment | — |

**Money borrows from Sure's design:** a two-column dashboard of net worth and cash flow beside spending by category; a single transaction list where categories, merchants and rules are edited in place; and investments shown as holdings with performance over time.

**Home, wireframe:**

&#91;embedded content: Home wireframe · stats, skills, check-in, four tabs\]

The values are examples. Tapping a stat opens its detail in Body or Mind; tapping a skill opens its hours, level history and rank.

## Architecture

One Next.js app serves every tab, including Money. One Python service, Vitals, computes body data. One Railway Postgres stores everything, and Supabase handles login only.

&#91;embedded content: Doppelgänger architecture · 1 app, 1 engine, 1 database\]

- **App to its own data:** the `app` schema (Mind, Money, skills, check-ins, snapshots), directly through Drizzle.
- **App to Vitals:** over HTTPS with the signed-in user's Supabase token. Vitals owns the `vitals` schema, including gym sets.
- **Bank emails:** the app receives forwarded alerts, parses them per bank, and books them as transactions in Money.
- **IBKR:** a daily job fetches each user's Flex report (the same token-and-query-ID approach Sure uses) and updates holdings, trades and cash.
- **Scheduled work:** GitHub Actions calls the app's protected cron routes (feeds, IBKR, nightly snapshot, check-in reminders). A Railway cron runs Vitals' Garmin sync.

Inside the app, each tab is a module under `src/modules/<tab>`. A module may call another module's exported functions but never query its tables, so money can't leak into a Home query.

## Why this architecture

Every choice optimises for one developer, three users and low running cost. Where a mature open-source project already solved a problem (Sure for money, Astryx for design), Doppelgänger borrows its ideas rather than running or copying it.

| Decision | Chosen | Alternatives considered | Why | Trade-off accepted |
| --- | --- | --- | --- | --- |
| How many apps | One app, built from 2nd-Brain, with Vitals behind it | Separate apps per area; a rewrite | Users open one thing. 2nd-Brain already has login, a PWA and invite-only signup | A bigger codebase; a bad deploy affects every tab |
| Internal structure | A modular monolith, one module per tab | Separate services | One deploy and repo; modules can be split later | Boundaries are kept by lint rules, not the network |
| Body engine | Vitals stays a separate Python service | Rewrite in TypeScript | Tested analytics, and the Garmin library is Python | Two languages, one internal API |
| Money | Built into Doppelgänger, modelled on Sure's screens, data model and IBKR approach | Run Sure itself; port Aureus | One app and one login; no Rails, worker or Redis to pay for (about $10–15 a month saved); Sure is a proven reference for what to build | Money code to write and maintain. Sure is AGPL-3.0, so its code is studied, never copied |
| Database | One Railway Postgres: `app` and `vitals` schemas | Supabase's database; separate servers | Already paid for, no 500 MB cap, pgvector available, one thing to back up | No Supabase dashboard; per-user access enforced in code |
| Login | Supabase Auth for the app and Vitals | Vitals' own tokens; a self-hosted auth library | Already wired in, free, handles invites | One extra vendor for a small job |
| Design | Astryx for the shell, Home, Body and Money; Mind unchanged | shadcn everywhere; Astryx everywhere | Accessible, themeable components with a consistent look; Mind's reading feel is already right | Two component sets; Astryx is in beta, so its version is pinned |
| Skill hours | Detected from Garmin and Mind, confirmed in a 10-second evening check-in | Manual check-in only; a timer | Most practice is already measured, so the check-in only covers what isn't; nothing to start or forget | Each skill needs its sources set; Mind must track active reading time; manual hours are self-reported, so every skill is capped at 8 hours a day |
| Strength input | Gym logger pre-filled from Garmin's exercise sets | Manual only; Garmin only | The watch captures sets and reps; the user corrects weights, which watches get wrong | One short step after each gym session |
| Stats | Each module computes its 0–100 stat; Home shows nightly snapshots | Home computes everything | Each formula sits beside its data and tests | Home can lag by up to a day |
| Bank data | Forwarded alert emails, parsed per bank | Bank aggregators | No practical Singapore bank feed for a personal app; email alerts arrive within minutes | One parser per bank to maintain |

## Data model

Every table carries a `user_id`, and only its owning module or engine reads or writes it. The Money tables follow Sure's shape: accounts hold balances, transactions belong to accounts, and rules and budgets sit on top.

| Owner | Where | Tables | Status |
| --- | --- | --- | --- |
| Mind | `app` schema | profiles, feeds, articles, documents, document\_chunks (half-precision vectors), tags, Ask threads and memory, daily\_briefs, trending\_runs, flashcards and reviews, quizzes, tasks | Existing, minus Rabbithole, ThinkTank, Map and Books |
| Mind (removed) | `app` schema | player\_profile, skills, xp\_events | Dropped: skill hours replace the fast XP layer |
| Home | `app` schema | `mastery_skills`, `skill_sources` (skill, kind: Garmin activity type, flashcard tag, reading tag or quiz tag), `skill_checkins` (skill, date, detected minutes, minutes, corrected, confirmed), `stat_snapshots`, `level_events` | New |
| Mind | `app` schema | `reading_sessions` (item, date, active minutes) | New |
| Money | `app` schema | `accounts` (cash, card, investment, loan; currency) and `account_balances` (one row per account per day, for net worth history) | New |
| Money | `app` schema | `transactions` (account, date, amount, currency, merchant, category, note, source, external ID, needs review), `categories`, `merchants` | New |
| Money | `app` schema | `rules` (match on merchant or text, then set category or merchant) and `budgets` with per-category limits | New |
| Money | `app` schema | `holdings`, `trades`, `securities` and `security_prices` | New |
| Money | `app` schema | `broker_connections` (IBKR token encrypted, query ID, expiry, last sync), `inbound_addresses`, `email_ingest_log` | New |
| Body | `vitals` schema | raw payloads, activities, daily metrics, sleep, derived metrics, scores, credentials, source connections | Existing in Vitals |
| Body | `vitals` schema | `gym_sets` (exercise, weight, reps, time, source: Garmin or manual, Garmin activity ID) and `user_goals` | New |

**Key rules in the schema:**

- One `skill_checkins` row per user, skill and day, capped at 480 minutes, editable up to 7 days back. Detected minutes are recomputed from the skill's sources; once the user corrects a row, detection never overwrites it.
- `transactions.external_id` (email message ID or IBKR trade ID) is unique per user, so a re-run never double-books.
- Balances are derived from transactions plus occasional "set actual balance" anchors, the way Sure keeps them honest.
- `gym_sets` from Garmin keep their activity ID, so a re-sync updates them and manual corrections are kept. A manual workout is matched to a later Garmin strength activity by time window and takes its activity ID instead of becoming a second workout.
- `stat_snapshots` is keyed on user and date; Money never feeds it, so no query outside Money touches balances.

## Integrations and API contracts

Seven data flows feed the app, and each one is idempotent, so a retry or a double run never creates duplicates.

**Vitals stats endpoint.** Body screens call Vitals' dashboard and detail routes with `Authorization: Bearer <Supabase token>`. The nightly snapshot calls one new route:

```json
GET /stats  →  200
{
  "as_of": "2026-12-12",
  "strength": { "value": 54, "coverage": 0.82 },
  "stamina":  { "value": 61, "coverage": 0.95 }
}
```

A stat whose coverage is under a set threshold shows as "calibrating".

| Flow | Trigger | Steps | Duplicate guard |
| --- | --- | --- | --- |
| Garmin | Railway cron, nightly, users spaced apart | Pull every data type Vitals catalogues, including the newly added ones; run a repair pass over missed days; rebuild metrics and scores | Raw payloads hash-deduplicated; activities keyed by Garmin's ID |
| Gym logger | The user opens the logger (and the nightly sync) | The app calls Vitals `POST /sync/today`, rate-limited to once per user per 10 minutes; Vitals fetches today's strength activities and their exercise sets as a draft workout; the user corrects weights and saves | Sets keyed by activity ID and set number; a manual workout in the same time window is attached, not duplicated |
| Skill detection | The check-in opens, and nightly | Sum each skill's sources for the day: Garmin moving time from Vitals `GET /activities?date=`, and Mind's flashcard review, reading and quiz time per tag | Recomputed per user, skill and day; rows the user corrected are left alone |
| Bank emails | Email-to-webhook service posts to `/api/inbound/email` with a shared secret | Recipient address identifies the user; the sender picks the bank parser; rules set category and merchant; low-confidence results wait for review | Email message ID as `external_id` |
| IBKR | GitHub Actions calls `/api/cron/ibkr` daily | Request the Flex report with the user's token and query ID, collect the XML, update holdings, trades, dividends and cash | Trades keyed by IBKR's trade ID; holdings replaced per day |
| Check-in reminder | GitHub Actions calls `/api/cron/checkin` every 15 minutes | Send a web push to users whose chosen time falls in the window and who haven't confirmed today | One reminder per user per day |
| Nightly snapshot | GitHub Actions calls `/api/cron/snapshot` | Read Vitals `/stats` and Mind's Knowledge function, write one row per user, record level-ups | Keyed on user and date |

Web push on iPhone works only when the app is installed to the home screen, so onboarding asks users to install it first. All cron routes check a shared secret, using `cron-auth.ts`, which 2nd-Brain already has.

## Development phases

Six phases, done strictly in order, each ending in a check you can see working. The database move comes first because everything writes to it, and complete Garmin data comes before Body because every body stat depends on it.

### Phase 0: Groundwork and the database move

- [ ] Rename the repo and app to Doppelgänger.
- [ ] Check the Railway Postgres has the `vector` and `pg_trgm` extensions; if `vector` is missing, move to Railway's pgvector Postgres image first.
- [ ] Move Vitals' tables into a `vitals` schema and point Alembic's version table there.
- [ ] Adapt 2nd-Brain's migrations to an `app` schema: keep the search and FSRS triggers, drop the `auth.uid()` policies and the foreign key to `auth.users`, and create profiles on first login instead.
- [ ] Copy the data across with `pg_dump` and `pg_restore`, switch `DATABASE_URL`, and keep the Supabase copy for two weeks.
- [ ] Point Vitals at Supabase tokens and set the 3-email allowlist in both.

**Done when:** one sign-in reads your notes from Railway Postgres, and Supabase holds only logins.

### Phase 1: Clean up 2nd-Brain and build the shell

- [ ] Remove Rabbithole, ThinkTank, Map, Books and the fast XP layer (pages, routes, libraries, tables). Trending stays.
- [ ] Remove the desktop app: `electron/`, the local database, the sync engine, `/api/desktop`, `DESKTOP.md`.
- [ ] Restructure into `src/modules/<tab>`.
- [ ] Add Astryx, pick and adjust a theme, and build the four-tab shell with it. Mind's pages keep their current components and fonts inside it.
- [ ] Track active reading time in the reader (`reading_sessions`), and keep review and quiz durations, so history exists by the time skills arrive.
- [ ] Finish the open optimisation items; extend the smoke tests to sign-in, Today, Ask and a flashcard review.

**Done when:** tests pass with no trace of the cut features, and the four tabs exist (Body and Money as placeholders).

### Phase 2: Complete the Garmin data

- [ ] Upgrade `garminconnect` from 0.3.11 to the current release, and re-run Vitals' Garmin tests.
- [ ] Add a `vitals coverage` command: for each data type, which days exist and which are missing. Spot-check a week against the Garmin Connect app.
- [ ] Backfill history for the eight day-only types (readiness, training status, detailed sleep, stress, SpO2, respiration, Body Battery events, daily summary). Use `get_training_readiness_range` where a range call now exists, and spread the rest over several nights within the rate governor.
- [ ] Add a nightly repair pass that re-fetches any missing day in the last 30 days.
- [ ] Add the missing types the stats need: strength exercise sets, one-rep-max history, personal records, lactate threshold, and heart-rate zones per activity.
- [ ] Optional, later: FIT file download for per-second data (Vitals' unfinished phase 3b).

**Done when:** the coverage report shows no unexplained gaps for two weeks, and spot checks match Garmin Connect.

### Phase 3: Body

- [ ] Multi-user sync: loop over connected users, give each a rate budget, and space the syncs apart.
- [ ] The gym logger: draft workouts from Garmin's exercise sets, quick weight fixes, manual workouts too.
- [ ] Strength (estimated one-rep maxes relative to bodyweight, plus a rolling volume load) and Stamina (VO2max trend, 42-day fitness, race prediction against the user's goal), both with coverage, plus `GET /stats`.
- [ ] `POST /sync/today` (on-demand pull for the gym logger) and `GET /activities?date=` (for skill detection).
- [ ] Body's first-open setup: connect Garmin, race goal, bodyweight.
- [ ] Body screens in Astryx: Today, Gym log, Trends. Retire the Vitals frontend.

**Done when:** your Strength and Stamina look right for two weeks, and a test proves one user can't read another's body data.

### Phase 4: Money

- [ ] Study Sure's dashboard, transactions, rules, budgets and investments screens, and its account and transaction model. Write down what to borrow; copy no code.
- [ ] Build the Money tables: accounts, balances, transactions, categories, merchants, rules, budgets, holdings, trades.
- [ ] Overview (net worth, cash flow, spending by category, budgets), Transactions (review queue, rules edited in place) and Investments, in Astryx.
- [ ] Bank email ingestion: the forwarding address, a parser registry starting with DBS/POSB, rules applied on arrival.
- [ ] IBKR: token and query ID stored encrypted, a daily Flex sync, and an expiry warning two weeks ahead.
- [ ] Money's first-open setup (accounts, forwarding, IBKR), and the review queue as a weekly pass with a nudge past 20 items.
- [ ] Retire Aureus once a month of your data is in Money.

**Done when:** a month of your money is tracked with no manual entry beyond clearing the review queue.

### Phase 5: Home and skills

- [ ] First run: install prompt, create your double, skills with their sources; the setup list on Home.
- [ ] `mastery_skills`, `skill_sources` and `skill_checkins`; skill detection; the pre-filled check-in screen and the reminder push.
- [ ] Square-root levels, ranks, `level_events` and the level-up moment.
- [ ] The Knowledge function, `stat_snapshots`, the nightly job, Home in Astryx and the weekly review.

**Done when:** you use all four tabs daily for two weeks and the check-in rarely needs a correction. Then invite the other two users.

## Engineering practices and resources

Keep the tooling the two repos already use, and add just enough to make the database move and multi-user access safe.

**Running cost (estimate).** Everything runs on your existing Railway plan, with no new service: Money lives inside the app. Railway bills [memory at $10 per GB, CPU at $20 per vCPU and volumes at $0.15 per GB each month](https://modelence.com/compare/railway-pricing).

| Resource | Change | Approximate monthly cost |
| --- | --- | --- |
| Postgres storage | About 0.5–1 GB more from 2nd-Brain, plus Money data (small) | Under $0.20 |
| Postgres memory | About 0.25–0.5 GB more for vector search and more tables | $2.50–$5 |
| Vitals frontend and Aureus | Removed | Saves their share |
| Supabase | Login only, free plan | $0 |

Check Railway's usage page a week after the database move, and replace these estimates with real numbers.

**Practices:**

| Area | Practice |
| --- | --- |
| Repos | `doppelganger` (TypeScript) and `vitals` (Python) |
| Dependencies | Pin Astryx (beta) and upgrade it deliberately after reading its release notes |
| Licences | Sure (AGPL-3.0) is a design reference only; keep its code out of the repo so Doppelgänger's licence stays your choice |
| Environments | Local (Docker Postgres with pgvector) and production; a Railway staging environment for the database move |
| CI | Doppelgänger: lint with zero warnings, typecheck, Vitest, Playwright smoke. Vitals: its existing tests |
| Migrations | Plain SQL for `app`, Alembic for `vitals`. Take a database dump before each production migration |
| Tests | Unit tests for parsers, rules, balances, scores and levels; a fixture test per bank email format; a Garmin coverage check; an access test per module proving user A can't read user B; Playwright for the first-run and daily journeys |
| Deploys | Railway deploys `main` after CI passes; unfinished tabs stay hidden behind a flag |
| Monitoring | Structured logs; an email when any cron job or the Garmin sync fails |
| Backups | An encrypted nightly `pg_dump` to storage outside Railway; restore-tested monthly |

## Security and privacy

The app will hold three people's health, money and broker data, so each user's data is kept apart in code, credentials are encrypted, and anyone can export or delete their data.

| Threat | Control |
| --- | --- |
| One user sees another's data | Every module takes the user's ID from the session, never from the request; access tests per module run in CI |
| A stranger signs up | Invite-only signup capped at 3 emails, checked in both the app and Vitals |
| Stolen credentials | Garmin logins (Vitals' vault) and IBKR tokens encrypted at rest, with keys only in Railway's environment variables |
| A fake bank email | The inbound webhook needs a shared secret; unknown senders and low-confidence parses wait in the review queue, never straight into balances |
| Cron routes called by anyone | Shared-secret check on every `/api/cron` route |
| Lost data | Encrypted nightly backups outside Railway, restore-tested monthly |
| AI providers seeing money data | No money data is sent to AI; bank emails are parsed by rules, not a model |
| Licence breach | Sure's AGPL code is never copied into Doppelgänger; only ideas and screen patterns are reused |

**For the other two users:**

- [ ] A one-page privacy note: what is stored, where, who can see it (only them, plus you as the operator with database access), and how to leave.
- [ ] Settings → Export my data, and Delete my account across Doppelgänger and Vitals.
- [ ] Their explicit OK for their Garmin login to go through an unofficial connection.

## Risks and open questions

The biggest risks are incomplete Garmin data, the database move and the size of the Money build, so the first two come first and Money is scoped to three screens.

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Garmin data stays incomplete | Medium | Wrong Strength and Stamina | Phase 2's coverage report and repair pass, checked against Garmin Connect before Body is built |
| Garmin blocks the unofficial login | Medium | Body stops syncing | Raw history is kept; proven on one account before three depend on it |
| The Railway Postgres lacks pgvector | Unknown until checked | Phase 0 blocked | Check first; move to Railway's pgvector image if needed |
| A migration loses data | Low | High | Staging run, a dump before each step, Supabase copy kept two weeks |
| Money grows into a full Sure clone | High | Phase 4 drags on | Three screens only; anything else waits until all phases are done |
| Astryx changes during beta | Medium | UI breakage on upgrade | Pin the version; upgrade deliberately |
| Check-ins get skipped | Medium | Manual skills under-counted | Detected hours count without a check-in; the reminder fires only on unconfirmed days; a week of back-fill |
| Reading time over-counts | Medium | Inflated skill levels | Counts only visible, recently active time; 8-hour daily cap; corrections in the check-in |
| Scope creep alongside NS | High | Phases drag on | Strict phase order and "done when" checks; hide unfinished tabs |

**Open questions:**

- [ ] How is Knowledge scaled to 0–100? Calibrate after a month of real flashcard data.
- [ ] Where does bodyweight for Strength come from: a Garmin-linked scale, or manual entry?
- [ ] Which banks and cards do the other two users have?
- [ ] Which Astryx theme is the starting point?
- [ ] Which Garmin activity types and Mind tags feed your starting skills?
- [ ] The domain name, which also sets the forwarding email addresses.
