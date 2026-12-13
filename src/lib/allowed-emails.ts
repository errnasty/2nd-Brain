/**
 * Who may use this deployment. Doppelgänger is for a fixed handful of people,
 * so beyond Supabase's own sign-up settings the app checks every signed-in
 * user against ALLOWED_EMAILS (comma-separated, case-insensitive). Vitals
 * enforces the same list through VITALS_ALLOWED_EMAILS.
 *
 * Unset or empty means no restriction, which keeps local development and tests
 * working with nothing configured. Production sets it.
 */
export function parseAllowedEmails(raw: string | undefined): string[] {
  return (raw ?? "")
    .split(",")
    .map((e) => e.trim().toLowerCase())
    .filter(Boolean);
}

export function isEmailAllowed(
  email: string | null | undefined,
  raw: string | undefined = process.env.ALLOWED_EMAILS,
): boolean {
  const list = parseAllowedEmails(raw);
  if (list.length === 0) return true;
  return !!email && list.includes(email.trim().toLowerCase());
}
