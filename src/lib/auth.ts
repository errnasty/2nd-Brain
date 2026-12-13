import { cache } from "react";
import { headers } from "next/headers";
import { redirect } from "next/navigation";
import type { User } from "@supabase/supabase-js";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import { VERIFIED_USER_HEADER } from "@/lib/supabase/middleware";
import { isEmailAllowed } from "@/lib/allowed-emails";
import { ensureProfile } from "@/lib/profile/ensure";

const isDesktop = process.env.APP_RUNTIME === "desktop";

/**
 * React.cache() memoizes by argument identity for the lifetime of a single
 * server request. Layout + page + nested server actions all share the same
 * Supabase client + auth round-trip instead of running it 2-3 times.
 *
 * Desktop: use getSession() (reads the locally stored token, NO network) so
 * navigation stays instant/offline; the renderer refreshes the token in the
 * background while online.
 *
 * Every path ends in withProfile(): a user outside ALLOWED_EMAILS is treated
 * as signed out, and an allowed user's `profiles` row is created on first
 * sight (there is no auth.users trigger in the app's database).
 */
async function withProfile<T extends { user: User | null }>(auth: T): Promise<T> {
  const { user } = auth;
  if (!user) return auth;
  if (!isEmailAllowed(user.email)) return { ...auth, user: null };
  await ensureProfile(user.id, user.email ?? null);
  return auth;
}

const getAuthOnce = cache(async () => withProfile(await resolveAuth()));

async function resolveAuth() {
  const supabase = await createSupabaseServerClient();
  if (isDesktop) {
    const {
      data: { session },
    } = await supabase.auth.getSession();
    const user = session?.user ?? null;
    return { user, supabase };
  }
  // The middleware verified this request's JWT via getUser() moments ago and
  // forwarded the result (spoof-proof: it strips any incoming copy of the
  // header). Reusing it skips a second Auth-server round-trip per render —
  // previously every navigation paid the auth latency twice.
  try {
    const verified = (await headers()).get(VERIFIED_USER_HEADER);
    if (verified) {
      const user = JSON.parse(decodeURIComponent(verified)) as User;
      if (user?.id) return { user, supabase };
    }
  } catch {
    // headers() unavailable (unexpected caller) or malformed value — fall
    // through to a direct verification.
  }
  const {
    data: { user },
  } = await supabase.auth.getUser();
  return { user, supabase };
}

/** Returns the current Supabase user or redirects to /login. Use in server components & server actions. */
export async function requireUser() {
  const { user, supabase } = await getAuthOnce();
  if (!user) redirect("/login");
  return { user, supabase };
}

/** Same as requireUser but returns a JSON-shaped error for API routes (no redirect). */
export async function getApiUser() {
  const { user, supabase } = await getAuthOnce();
  if (!user) {
    return { user: null as null, supabase, error: { status: 401, message: "Unauthorized" } };
  }
  return { user, supabase, error: null };
}
