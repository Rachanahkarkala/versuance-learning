'use client';

import { useState } from 'react';
import Link from 'next/link';
import { createClient } from '@/lib/supabase/client';

export default function ForgotPage() {
  const [email, setEmail] = useState('');
  const [sent, setSent] = useState(false);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  async function onSubmit(e) {
    e.preventDefault();
    setError('');
    setLoading(true);
    const supabase = createClient();
    const { error: err } = await supabase.auth.resetPasswordForEmail(email.trim().toLowerCase(), {
      redirectTo: `${window.location.origin}/auth/callback?next=/account`,
    });
    setLoading(false);
    if (err) {
      setError('Could not send the email right now. Please try again in a few minutes.');
      return;
    }
    setSent(true);
  }

  return (
    <>
      <h2 className="auth-title">Reset your password</h2>
      <p className="auth-sub">Enter your email and we will send you a link to choose a new password.</p>

      {sent ? (
        <div className="alert alert-ok" role="status">
          If that email has an account, a reset link is on its way. Check your inbox (and spam folder).
        </div>
      ) : (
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
          {error && <div className="alert alert-error" role="alert">{error}</div>}
          <button className="btn btn-primary btn-block" disabled={loading}>
            {loading ? 'Sending…' : 'Send reset link'}
          </button>
        </form>
      )}

      <div className="auth-links">
        <Link href="/login" className="link">← Back to log in</Link>
      </div>
    </>
  );
}
