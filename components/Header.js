import Link from 'next/link';
import Brand from '@/components/Brand';
import NavLinks from '@/components/NavLinks';
import SubmitButton from '@/components/SubmitButton';
import { signOut } from '@/lib/actions/session';

export default function Header({ profile }) {
  const name = profile.full_name || profile.email;
  const initial = (name || '?').trim().charAt(0).toUpperCase();

  return (
    <header className="topbar">
      <div className="topbar-inner">
        <Brand small />
        <NavLinks isAdmin={profile.role === 'admin'} />
        <div className="topbar-user">
          <Link href="/account" className="user-chip" title="Your account">
            <span className="avatar">{initial}</span>
            <span className="user-name">{name}</span>
            {profile.role === 'admin' && <span className="chip chip-admin">Admin</span>}
          </Link>
          <form action={signOut}>
            <SubmitButton className="btn btn-ghost btn-sm" pendingText="Logging out…">Log out</SubmitButton>
          </form>
        </div>
      </div>
    </header>
  );
}
