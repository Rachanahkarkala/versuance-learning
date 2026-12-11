'use client';

import { useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { createClient } from '@/lib/supabase/client';

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  async function onSubmit(e) {
    e.preventDefault();
    setError('');
    setLoading(true);
    const supabase = createClient();
    const { error: err } = await supabase.auth.signInWithPassword({
      email: email.trim().toLowerCase(),
      password,
    });
    if (err) {
      setLoading(false);
      setError(
        err.message.toLowerCase().includes('invalid login')
          ? 'That email and password do not match. Please try again.'
          : err.message.toLowerCase().includes('not confirmed')
          ? 'Please confirm your email first. Check your inbox for the link.'
          : 'Could not log in right now. Please try again in a moment.'
      );
      return;
    }
    // Only follow ?next= if it is a path on this site.
    const next = new URLSearchParams(window.location.search).get('next');
    router.push(next && next.startsWith('/') && !next.startsWith('//') ? next : '/');
    router.refresh();
  }

  return (
    <>
      <h2 className="auth-title">Welcome back</h2>
      <p className="auth-sub">Log in to continue learning.</p>

      <form onSubmit={onSubmit} className="stack">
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
            autoComplete="current-password"
            required
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Your password"
          />
        </label>

        {error && <div className="alert alert-error" role="alert">{error}</div>}

        <button className="btn btn-primary btn-block" disabled={loading}>
          {loading ? 'Logging in…' : 'Log in'}
        </button>
      </form>

      <div className="auth-links">
        <Link href="/forgot" className="link">Forgot password?</Link>
        <span>
          First time here? <Link href="/signup" className="link">Create your account</Link>
        </span>
      </div>
      <p className="auth-note">This is an invite-only workspace. Only team members on the allowed list can sign up.</p>
    </>
  );
}
