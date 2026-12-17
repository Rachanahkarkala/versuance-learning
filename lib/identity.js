// Who is logged in? Answered WITHOUT a network call to Supabase whenever possible.
//
// Supabase signs every login token. getClaims() checks that signature on our own server
// (using the public keys it caches), so it is both secure and fast. The older getUser() asks
// Supabase over the internet every single time, which added a full round trip to every page
// and every click. If this version of the library has no getClaims, we fall back to getUser().
// No imports on purpose: this file is also used by the middleware.
export async function readUser(supabase) {
  const auth = supabase.auth;

  if (typeof auth.getClaims === 'function') {
    try {
      const { data } = await auth.getClaims();
      const sub = data?.claims?.sub;
      if (sub) return { id: sub, email: data.claims.email || null };
    } catch {
      // fall through to getUser()
    }
  }

  const {
    data: { user },
  } = await auth.getUser();
  return user ? { id: user.id, email: user.email || null } : null;
}
