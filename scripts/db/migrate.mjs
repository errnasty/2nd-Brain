#!/usr/bin/env node
// Applies db/migrations/*.sql to DATABASE_URL, in name order, once each.
//
//   node scripts/db/migrate.mjs          apply anything not yet applied
//   node scripts/db/migrate.mjs status   list applied / pending, change nothing
//   node scripts/db/migrate.mjs check    report the Postgres extensions Phase 0
//                                        needs (vector >= 0.7, pg_trgm), change nothing
//
// Each file runs in its own transaction and is recorded in app.schema_migrations,
// so a failure leaves the database at the last good file and a re-run resumes.
// Take a dump before running this against production (see docs/PHASE0.md).
import { readdirSync, readFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { config } from "dotenv";
import postgres from "postgres";

config({ path: ".env.local", quiet: true });

const DIR = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "db", "migrations");
const mode = process.argv[2] ?? "apply";
const url = process.env.DATABASE_URL;
if (!url) {
  console.error("DATABASE_URL is not set");
  process.exit(1);
}

const sql = postgres(url, { max: 1, onnotice: () => {} });

async function check() {
  const available = await sql`
    select name, default_version, installed_version
    from pg_available_extensions where name in ('vector', 'pg_trgm')`;
  const byName = Object.fromEntries(available.map((r) => [r.name, r]));
  let ok = true;
  for (const name of ["vector", "pg_trgm"]) {
    const r = byName[name];
    if (!r) {
      ok = false;
      console.log(`✗ ${name}: not available on this server`);
    } else {
      console.log(`✓ ${name}: available ${r.default_version}, installed ${r.installed_version ?? "no"}`);
    }
  }
  const v = byName.vector?.default_version;
  if (v) {
    const [maj, min] = v.split(".").map(Number);
    if (maj === 0 && min < 7) {
      ok = false;
      console.log(`✗ vector ${v} has no halfvec type; 0.7 or newer is needed`);
    }
  }
  if (!ok) console.log("\nUse Railway's pgvector Postgres template for this database.");
  return ok;
}

async function main() {
  if (mode === "check") {
    process.exitCode = (await check()) ? 0 : 1;
    return;
  }

  await sql`create schema if not exists app`;
  await sql`
    create table if not exists app.schema_migrations (
      name text primary key,
      applied_at timestamptz not null default now()
    )`;
  const applied = new Set((await sql`select name from app.schema_migrations`).map((r) => r.name));
  const files = readdirSync(DIR).filter((f) => f.endsWith(".sql")).sort();
  const pending = files.filter((f) => !applied.has(f));

  if (mode === "status") {
    for (const f of files) console.log(`${applied.has(f) ? "applied" : "pending"}  ${f}`);
    return;
  }
  if (mode !== "apply") throw new Error(`unknown mode "${mode}"`);

  if (!pending.length) {
    console.log("Up to date.");
    return;
  }
  for (const f of pending) {
    const body = readFileSync(join(DIR, f), "utf8");
    process.stdout.write(`Applying ${f} … `);
    await sql.begin(async (tx) => {
      await tx.unsafe(body);
      await tx`insert into app.schema_migrations (name) values (${f})`;
    });
    console.log("done");
  }
}

main()
  .catch((err) => {
    console.error(`\n${err.message}`);
    process.exitCode = 1;
  })
  .finally(() => sql.end());
