import { drizzle as pgDrizzle, type PostgresJsDatabase } from "drizzle-orm/postgres-js";
import postgres from "postgres";
import { type SQL } from "drizzle-orm";
import * as schema from "./schema";

type Schema = typeof schema;

// Desktop (Electron) runs an embedded local Postgres (PGlite) for instant,
// offline reads/writes; the cloud (Railway) keeps the Supabase postgres-js
// connection. Same Drizzle schema + query builder either way. PGlite is loaded
// lazily so the cloud bundle never instantiates the WASM engine.
const isDesktop = process.env.APP_RUNTIME === "desktop";

// Kept so the schema bootstrap + sync engine can talk to the raw PGlite client.
type PgliteClient = {
  exec(sql: string): Promise<unknown>;
  query(sql: string, params?: unknown[]): Promise<{ rows: unknown[] }>;
  waitReady?: Promise<void>;
};
let pgliteClient: PgliteClient | null = null;

function build(): PostgresJsDatabase<Schema> {
  if (isDesktop) {
    // eslint-disable-next-line @typescript-eslint/no-require-imports
    const { PGlite } = require("@electric-sql/pglite");
    // eslint-disable-next-line @typescript-eslint/no-require-imports
    const { vector } = require("@electric-sql/pglite/vector");
    // eslint-disable-next-line @typescript-eslint/no-require-imports
    const { drizzle: pgliteDrizzle } = require("drizzle-orm/pglite");
    const dir = process.env.LOCAL_DB_DIR || "./.pglite-data";
    // Cache the PGlite instance on globalThis: Next dev/HMR re-evaluates this
    // module, and a second PGlite on the same data dir corrupts/locks it.
    const g = globalThis as unknown as { __sbPglite?: unknown };
    const client = (g.__sbPglite ??= new PGlite(dir, { extensions: { vector } }));
    pgliteClient = client as PgliteClient;

    const instance = pgliteDrizzle(client, { schema });
    // Normalize raw `db.execute(sql\`…\`)`: PGlite returns `{ rows, … }` whereas
    // postgres-js returns an array-like RowList. We make PGlite return the rows
    // ARRAY too, so every existing `(await db.execute(...)) as Row[]` call site
    // works unchanged on both drivers. The query builder (.select/.insert/…)
    // does NOT go through this method, so it is unaffected.
    const realExecute = instance.execute.bind(instance) as (q: SQL) => Promise<unknown>;
    (instance as unknown as { execute: (q: SQL) => Promise<unknown> }).execute = async (q: SQL) => {
      const r = (await realExecute(q)) as { rows?: unknown };
      return r && Array.isArray(r.rows) ? r.rows : r;
    };

    return instance as unknown as PostgresJsDatabase<Schema>;
  }

  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) {
    throw new Error("DATABASE_URL is not set");
  }
  // prepare: false is required by Supabase's transaction-mode pooler (6543).
  //
  // max: 10 because this is ONE long-lived server process, not a fleet of
  // serverless instances that each opened their own pool — the old max of 3 was
  // sized for a world where multiplying it by the number of warm functions was
  // how you exhausted Supabase's connection limit. Here the opposite bites:
  // pages that fan out (the Study hub fires ten queries through one
  // Promise.allSettled) were queueing four deep against a pool of three.
  //
  // search_path: the app's tables live in the `app` schema of the shared Railway
  // Postgres (Vitals owns `vitals` beside it). The Drizzle schema names tables
  // unqualified, so the connection resolves them in `app` first; `public` stays
  // on the path because that is where the vector extension's halfvec type and
  // operators are installed. Override with DATABASE_SEARCH_PATH (e.g. "public"
  // to point an old build at the pre-move Supabase database).
  const client = postgres(connectionString, {
    prepare: false,
    max: 10,
    idle_timeout: 20,
    connection: { search_path: process.env.DATABASE_SEARCH_PATH || "app,public" },
  });
  return pgDrizzle(client, { schema });
}

// Built on FIRST USE, not on import. `next build`'s "Collecting page data" step
// imports every route module in the build container, where runtime secrets may
// legitimately be absent — an eager build() turned a missing DATABASE_URL into
// a hard build failure attributed to whichever route happened to be collected
// first. Nothing here connects until a query actually runs, so a build no
// longer depends on production database credentials.
let instance: PostgresJsDatabase<Schema> | null = null;

function getDb(): PostgresJsDatabase<Schema> {
  return (instance ??= build());
}

/**
 * Drizzle client. A Proxy so every call site keeps using `db.select()` etc.
 * unchanged while construction stays deferred. Methods are bound to the real
 * instance because Drizzle's builders rely on internal `this` state.
 */
export const db = new Proxy({} as PostgresJsDatabase<Schema>, {
  get(_target, prop) {
    const real = getDb() as unknown as Record<PropertyKey, unknown>;
    const value = real[prop];
    return typeof value === "function" ? value.bind(real) : value;
  },
  has(_target, prop) {
    return prop in (getDb() as unknown as object);
  },
  set(_target, prop, value) {
    (getDb() as unknown as Record<PropertyKey, unknown>)[prop] = value;
    return true;
  },
});

export { schema };

export const dbKind: "pglite" | "postgres-js" = isDesktop ? "pglite" : "postgres-js";

/** Raw PGlite client (desktop only) — for schema bootstrap + the sync engine. */
export function getPgliteClient(): PgliteClient | null {
  // Forces construction: `pgliteClient` is a side effect of build(), and these
  // callers (schema bootstrap, sync engine) can run before any query has.
  getDb();
  return pgliteClient;
}
