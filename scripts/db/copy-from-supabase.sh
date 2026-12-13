#!/usr/bin/env bash
# Phase 0: copy every 2nd-Brain row from the Supabase database (schema `public`)
# into the Railway Postgres (schema `app`). Read-only on the source.
#
#   SOURCE_DATABASE_URL=<Supabase direct or session-pooler URL, port 5432> \
#   DATABASE_URL=<Railway Postgres URL> \
#   scripts/db/copy-from-supabase.sh [--dry-run] [--replace]
#
#   --dry-run   compare the schemas and print source row counts; copy nothing
#   --replace   empty the target `app` tables first (otherwise they must be empty)
#
# Needs pg_dump and psql at least as new as the Supabase server (check with
# `psql "$SOURCE_DATABASE_URL" -c 'show server_version'`). Run
# `node scripts/db/migrate.mjs` against the target first.
#
# What it does:
#   1. Compares columns. Any source column with no home in the target stops the
#      run, because copying would silently drop it.
#   2. Writes a full custom-format backup of the source to $BACKUP_DIR, and a
#      data-only plain dump of the tables the target has.
#   3. Rewrites the dump's COPY headers from public.* to app.* (only header
#      lines; row data is never touched) and loads it with psql in ONE
#      transaction, with session_replication_role = replica so foreign keys and
#      the sync triggers do not fire while loading (updated_at keeps its value).
#   4. Compares row counts table by table and fails loudly on any mismatch.
set -euo pipefail

DRY_RUN=0
REPLACE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --replace) REPLACE=1 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

: "${SOURCE_DATABASE_URL:?Set SOURCE_DATABASE_URL to the Supabase database}"
: "${DATABASE_URL:?Set DATABASE_URL to the Railway database}"
if [ "$SOURCE_DATABASE_URL" = "$DATABASE_URL" ]; then
  echo "SOURCE_DATABASE_URL and DATABASE_URL are the same database." >&2
  exit 1
fi

SRC_SCHEMA="${SOURCE_SCHEMA:-public}"
BACKUP_DIR="${BACKUP_DIR:-./db-backups}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

src() { psql "$SOURCE_DATABASE_URL" -X -At -v ON_ERROR_STOP=1 "$@"; }
dst() { psql "$DATABASE_URL" -X -At -v ON_ERROR_STOP=1 "$@"; }

cols() { # $1 = src|dst, $2 = schema
  "$1" -c "select table_name || '.' || column_name from information_schema.columns
    where table_schema = '$2' and is_generated = 'NEVER' and table_name <> 'schema_migrations'
    order by 1"
}
cols src "$SRC_SCHEMA" > "$WORK/src_cols"
cols dst app > "$WORK/dst_cols"
if [ ! -s "$WORK/dst_cols" ]; then
  echo "The target has no app tables. Run: node scripts/db/migrate.mjs" >&2
  exit 1
fi

cut -d. -f1 "$WORK/dst_cols" | sort -u > "$WORK/dst_tables"
cut -d. -f1 "$WORK/src_cols" | sort -u > "$WORK/src_tables"
comm -12 "$WORK/src_tables" "$WORK/dst_tables" > "$WORK/tables"
LOST="$(comm -23 <(sort "$WORK/src_cols") <(sort "$WORK/dst_cols") || true)"
EMPTY="$(comm -13 "$WORK/src_tables" "$WORK/dst_tables" || true)"

[ -n "$EMPTY" ] && { echo "Target tables with no source (left empty):"; sed 's/^/  · /' <<<"$EMPTY"; }
if [ -n "$LOST" ]; then
  echo "Source columns with no home in the target (data would be lost):"
  sed 's/^/  ✗ /' <<<"$LOST"
  [ "$DRY_RUN" = 1 ] || { echo "Refusing to copy. Add them to a migration first." >&2; exit 1; }
fi

count_all() { # $1 = src|dst, $2 = schema
  local q=""
  while read -r t; do
    q+="select '$t', count(*) from \"$2\".\"$t\" union all "
  done < "$WORK/tables"
  "$1" -F' ' -c "${q% union all } order by 1"
}

if [ "$DRY_RUN" = 1 ]; then
  echo "Rows in source:"
  count_all src "$SRC_SCHEMA" | awk '{printf "  %-28s %10s\n", $1, $2}'
  exit 0
fi

EXISTING="$(count_all dst app | awk '$2 > 0')"
if [ -n "$EXISTING" ] && [ "$REPLACE" = 0 ]; then
  echo "Target app tables already hold rows (use --replace to empty them first):" >&2
  echo "$EXISTING" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
echo "Backing up the source to $BACKUP_DIR/supabase-$STAMP.dump …"
pg_dump "$SOURCE_DATABASE_URL" -Fc --no-owner --no-acl -f "$BACKUP_DIR/supabase-$STAMP.dump"

TABLE_ARGS=()
while read -r t; do TABLE_ARGS+=(--table="$SRC_SCHEMA.\"$t\""); done < "$WORK/tables"

echo "Dumping data …"
pg_dump "$SOURCE_DATABASE_URL" --data-only --no-owner --no-acl "${TABLE_ARGS[@]}" -f "$WORK/data.sql"

# Only COPY header lines name a schema; row lines are tab-separated values and
# are left byte-for-byte alone. Any setval() (none today) is rewritten too.
sed -E \
  -e "s/^COPY ${SRC_SCHEMA}\\./COPY app./" \
  -e "s/pg_catalog\\.setval\\('${SRC_SCHEMA}\\./pg_catalog.setval('app./" \
  "$WORK/data.sql" > "$WORK/data.app.sql"
if grep -qE "^COPY ${SRC_SCHEMA}\\." "$WORK/data.app.sql"; then
  echo "A COPY header was not rewritten; stopping." >&2
  exit 1
fi

TRUNCATE=""
if [ "$REPLACE" = 1 ]; then
  TRUNCATE="truncate $(sed 's/.*/app."&"/' "$WORK/tables" | paste -sd, -);"
fi

echo "Loading into app (one transaction) …"
{
  echo "set session_replication_role = replica;"
  echo "$TRUNCATE"
  cat "$WORK/data.app.sql"
} | psql "$DATABASE_URL" -X -q -v ON_ERROR_STOP=1 --single-transaction >/dev/null

echo "Comparing row counts …"
count_all src "$SRC_SCHEMA" > "$WORK/src_counts"
count_all dst app > "$WORK/dst_counts"
join "$WORK/src_counts" "$WORK/dst_counts" | awk '
  { ok = ($2 == $3); bad += !ok; printf "  %s %-28s %10s %10s\n", (ok ? "✓" : "✗"), $1, $2, $3 }
  END { exit bad > 0 }' || { echo "Row counts differ." >&2; exit 1; }

echo "Done. The source is untouched; its backup is $BACKUP_DIR/supabase-$STAMP.dump"
