import { getProfile } from '@/lib/auth';
import PasswordForm from '@/components/PasswordForm';

export const metadata = { title: 'Your account' };

export default async function AccountPage() {
  const profile = await getProfile();

  return (
    <div className="stack-lg narrow">
      <header>
        <p className="eyebrow">Account</p>
        <h1>Your account</h1>
      </header>

      <div className="card stack">
        <h2>Profile</h2>
        <dl className="kv">
          <dt>Name</dt>
          <dd>{profile.full_name || '—'}</dd>
          <dt>Email</dt>
          <dd>{profile.email}</dd>
          <dt>Role</dt>
          <dd>{profile.role === 'admin' ? 'Admin' : 'Learner'}</dd>
        </dl>
      </div>

      <div className="card stack">
        <h2>Change password</h2>
        <PasswordForm />
      </div>
    </div>
  );
}
