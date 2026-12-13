import { db } from "@/lib/db";
import { profiles } from "@/lib/db/schema";

// There is no `auth` schema in the app's database (Supabase handles sign-in
// only; the data lives in the Railway Postgres), so no trigger can create a
// profile when an account is made. Instead the first authenticated request
// creates it. Every user-owned table has a foreign key to profiles.id, so this
// must run before anything else writes for the user.
//
// Memoised per process: after the first success it costs nothing.
const ensured = new Set<string>();

export async function ensureProfile(userId: string, email?: string | null): Promise<void> {
  if (ensured.has(userId)) return;
  try {
    await db.insert(profiles).values({ id: userId, email: email ?? null }).onConflictDoNothing();
    ensured.add(userId);
  } catch (err) {
    console.warn("ensureProfile failed:", err instanceof Error ? err.message : err);
  }
}
