import Header from '@/components/Header';
import { requireUser, getProfile } from '@/lib/auth';
import { signOut } from '@/lib/actions/session';

export default async function AppLayout({ children }) {
  await requireUser();
  const profile = await getProfile();

  // Logged in but no profile: the person is not on the allowed list (or the setup SQL was not run).
  if (!profile) {
    return (
      <div className="container narrow" style={{ paddingTop: 80 }}>
        <div className="card center">
          <h1>Your account is not set up yet</h1>
          <p className="muted">
            You are signed in, but your email is not on the team list. Ask Snehith to add it, then log in again.
          </p>
          <form action={signOut}>
            <button className="btn btn-primary">Log out</button>
          </form>
        </div>
      </div>
    );
  }

  return (
    <div className="app-shell">
      <Header profile={profile} />
      <main className="container">{children}</main>
      <footer className="footer">
        <span>Versuance Learning Hub · Internal launch</span>
        <span>Stuck? Ask the AI tutor inside any lesson, or message Snehith.</span>
      </footer>
    </div>
  );
}
