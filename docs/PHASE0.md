# Phase 0 runbook: one Railway Postgres, Supabase for sign-in only

At the end of this, one sign-in reads your notes from the Railway Postgres, Vitals
reads and writes in the same database, and Supabase holds only logins (and, until
Phase 1 removes Books, the EPUB files in Supabase Storage).

```
Railway pgvector Postgres
├── public   extensions only: vector, pg_trgm, pgcrypto
├── app      Doppelgänger web app   (db/migrations, scripts/db/migrate.mjs)
└── vitals   Vitals engine          (Alembic, version table inside vitals)
```

Nothing below writes to the Supabase database or the old Vitals database. Both stay
as they are for two weeks as the way back.

## What you need

- `psql`, `pg_dump` and `pg_restore` at least as new as the **newest** server involved
  (check each with `psql "<url>" -c 'show server_version'`; Supabase runs 15 or 17).
  If your laptop's are older, run them from a `postgres:17` container.
- Node 20 and `npm ci` in this repo; `uv sync` in `vitals/backend`.
- The public (proxy) URLs of the databases. From a laptop, use Railway's
  `DATABASE_PUBLIC_URL`. For Supabase, use the **direct** or **session pooler** URL
  (port 5432), never the transaction pooler (6543).

Shell variables used below:

```bash
export SUPABASE_DB=<Supabase direct/session URL>
export OLD_VITALS_DB=<current Vitals Postgres public URL>
export SHARED_DB=<new pgvector Postgres public URL>
```

## 1. Create the shared database (staging first)

1. In the Railway project, add a Postgres from the **pgvector** template (the standard
   Postgres image has no `vector`). Name it `postgres-shared`. Turn on backups.
2. Check it:

   ```bash
   DATABASE_URL=$SHARED_DB node scripts/db/migrate.mjs check
   ```

   Both `vector` (0.7 or newer, for `halfvec`) and `pg_trgm` must show ✓.

Do steps 2–4 against a **staging** copy first: a second pgvector Postgres in a Railway
staging environment, with the same commands. Only when staging passes step 5's checks,
repeat against production.

## 2. Move 2nd-Brain's data (app schema)

```bash
DATABASE_URL=$SHARED_DB node scripts/db/migrate.mjs            # creates app.*
SOURCE_DATABASE_URL=$SUPABASE_DB DATABASE_URL=$SHARED_DB \
  scripts/db/copy-from-supabase.sh --dry-run                   # schema diff + row counts
SOURCE_DATABASE_URL=$SUPABASE_DB DATABASE_URL=$SHARED_DB \
  scripts/db/copy-from-supabase.sh                             # backup, copy, compare
```

The dry run must show no "source columns with no home" lines. If it does, the live
Supabase schema has drifted from `db/migrations/0001_app_baseline.sql`: add the column
to a new migration (`db/migrations/0002_*.sql`), apply it, and rerun. The copy keeps a
full backup in `./db-backups/` (git-ignored), loads everything in one transaction and
fails if any table's row count differs.

## 3. Move Vitals' data (vitals schema)

Pause the Vitals `sync` cron in Railway first, so nothing writes to the old database.

```bash
cd ../vitals/backend
OLD_DATABASE_URL=$OLD_VITALS_DB DATABASE_URL=$SHARED_DB scripts/move_to_shared_db.sh
```

It backs up the old database, restores it into the shared one, moves the tables into
`vitals`, runs `alembic upgrade head` and compares row counts.

## 4. Switch the services

**Doppelgänger web app** (Railway variables):

| Variable | Value |
|---|---|
| `DATABASE_URL` | `${{postgres-shared.DATABASE_URL}}` (private network) |
| `ALLOWED_EMAILS` | your email, plus the two invited ones when they join |

Keep `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` and
`SUPABASE_SERVICE_ROLE_KEY`: sign-in, invite sign-up and Books storage still use them.

**Vitals** `api` and `sync` services:

| Variable | Value |
|---|---|
| `DATABASE_URL` | `${{postgres-shared.DATABASE_URL}}` |
| `VITALS_AUTH_ISSUER` | `https://<project-ref>.supabase.co/auth/v1` |
| `VITALS_AUTH_JWKS_URL` | `https://<project-ref>.supabase.co/auth/v1/.well-known/jwks.json` |
| `VITALS_ALLOWED_EMAILS` | same list as `ALLOWED_EMAILS` |

Remove `VITALS_AUTH_JWT_SECRET`, unless the Supabase project still signs with the
legacy shared secret (Supabase dashboard → Project Settings → JWT Keys); then set it to
that secret instead of the JWKS URL. `vitals doctor` reports which path is active.

Redeploy both, then re-key your Garmin history to your Supabase id. Your Supabase
user id is in Supabase → Authentication → Users, or:
`psql $SHARED_DB -c "select id from app.profiles where email = 'you@example.com'"`.

```bash
DATABASE_URL=$SHARED_DB uv run vitals users rekey --email you@example.com --to-id <supabase id>
```

It does nothing if the ids already match. Unpause the `sync` cron.

## 5. Check

- [ ] Sign in to Doppelgänger: Today, a note, Ask and a flashcard review all work.
- [ ] A different, non-allowed Supabase account cannot get past the login page.
- [ ] `curl -H "Authorization: Bearer <Supabase access token>" https://<vitals-api>/auth/me`
      returns your Supabase id; the Vitals dashboard shows your history.
- [ ] The next `sync` cron run writes a `sync_run` row with `status=success`.
- [ ] `psql $SHARED_DB -c '\dn'` lists `app` and `vitals`; `public` holds no tables.
- [ ] The GitHub Actions crons (feeds, trending, embeddings) succeed on their next run.

**Done when** one sign-in reads your notes from Railway Postgres, and Supabase holds
only logins.

## Rolling back

Point `DATABASE_URL` back at the Supabase URL **and** set
`DATABASE_SEARCH_PATH=public` on the web app; point Vitals back at the old database
and `VITALS_DB_SCHEMA=public`. Neither old database was written to. Writes made in the
shared database after the switch are lost on rollback.

## After two weeks

Delete the old Vitals Postgres service and, in Supabase, the 2nd-Brain tables (or the
whole database, once Books' files are gone in Phase 1). Keep the dumps in
`db-backups/` somewhere outside Railway.

## What changed in code

- `db/migrations/0001_app_baseline.sql`: the schema after Supabase migrations
  0001–0038, in `app`, without RLS policies or the `auth.users` trigger. New schema
  changes go in `db/migrations/`, applied by `node scripts/db/migrate.mjs`
  (`supabase/migrations/` is history).
- The app's connection sets `search_path=app,public`.
- A profile row is created on first sign-in, not by a database trigger.
- `ALLOWED_EMAILS` is checked in the middleware, in every server-side auth check and in
  invite sign-up.
- Vitals: `VITALS_DB_SCHEMA` (default `vitals`) on every connection and for Alembic's
  version table; extensions are always created in `public`; `vitals db adopt-schema`
  and `vitals users rekey` for the move.
