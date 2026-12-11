'use client';

import { useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { createClient } from '@/lib/supabase/client';

export default function SignupPage() {
  const router = useRouter();
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [info, setInfo] = useState('');
  const [loading, setLoading] = useState(false);

  async function onSubmit(e) {
    e.preventDefault();
    setError('');
    setInfo('');
    if (password.length < 8) {
      setError('Please choose a password with at least 8 characters.');
      return;
    }
    setLoading(true);
    const supabase = createClient();
    const { data, error: err } = await supabase.auth.signUp({
      email: email.trim().toLowerCase(),
      password,
      options: {
        data: { full_name: name.trim() },
        emailRedirectTo: `${window.location.origin}/auth/callback`,
      },
    });
    setLoading(false);

    if (err) {
      const msg = err.message.toLowerCase();
      if (msg.includes('database error') || msg.includes('allowed list')) {
        setError('This email is not on the team list yet. Ask Snehith to add you, then try again.');
      } else if (msg.includes('already registered')) {
        setError('An account with this email already exists. Try logging in instead.');
      } else if (msg.includes('rate limit')) {
        setError('Too many attempts. Please wait a few minutes and try again.');
      } else {
        setError('Could not create your account right now. Please try again.');
      }
      return;
    }

    if (data.session) {
      router.push('/');
      router.refresh();
    } else {
      setInfo('Almost done! We sent a confirmation link to your email. Open it to finish creating your account.');
    }
  }

  return (
    <>
      <h2 className="auth-title">Create your account</h2>
      <p className="auth-sub">Use the same email address Snehith added for you.</p>

      <form onSubmit={onSubmit} className="stack">
        <label className="field">
          <span>Your name</span>
          <input
            type="text"
            autoComplete="name"
            required
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g. Neha Sharma"
          />
        </label>
        <label className="field">
          <span>Email</span>
          <input
            type="email"
            autoComplete="email"
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="you@versuance.com"
          />
        </label>
        <label className="field">
          <span>Password</span>
          <input
            type="password"
            autoComplete="new-password"
            required
            minLength={8}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="At least 8 characters"
          />
        </label>

        {error && <div className="alert alert-error" role="alert">{error}</div>}
        {info && <div className="alert alert-ok" role="status">{info}</div>}

        <button className="btn btn-primary btn-block" disabled={loading || !!info}>
          {loading ? 'Creating account…' : 'Create account'}
        </button>
      </form>

      <div className="auth-links">
        <span>
          Already have an account? <Link href="/login" className="link">Log in</Link>
        </span>
      </div>
    </>
  );
}
