'use client';

import { useState } from 'react';
import { createClient } from '@/lib/supabase/client';

export default function PasswordForm() {
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [msg, setMsg] = useState({ type: '', text: '' });
  const [loading, setLoading] = useState(false);

  async function onSubmit(e) {
    e.preventDefault();
    setMsg({ type: '', text: '' });
    if (password.length < 8) {
      setMsg({ type: 'error', text: 'Please use at least 8 characters.' });
      return;
    }
    if (password !== confirm) {
      setMsg({ type: 'error', text: 'The two passwords do not match.' });
      return;
    }
    setLoading(true);
    const supabase = createClient();
    const { error } = await supabase.auth.updateUser({ password });
    setLoading(false);
    if (error) {
      setMsg({ type: 'error', text: 'Could not change the password. Try logging in again, then retry.' });
      return;
    }
    setPassword('');
    setConfirm('');
    setMsg({ type: 'ok', text: 'Password updated ✓' });
  }

  return (
    <form onSubmit={onSubmit} className="stack" style={{ maxWidth: 420 }}>
      <label className="field">
        <span>New password</span>
        <input type="password" autoComplete="new-password" minLength={8} required value={password} onChange={(e) => setPassword(e.target.value)} />
      </label>
      <label className="field">
        <span>Confirm new password</span>
        <input type="password" autoComplete="new-password" minLength={8} required value={confirm} onChange={(e) => setConfirm(e.target.value)} />
      </label>
      {msg.text && (
        <div className={`alert ${msg.type === 'ok' ? 'alert-ok' : 'alert-error'}`} role={msg.type === 'ok' ? 'status' : 'alert'}>
          {msg.text}
        </div>
      )}
      <button className="btn btn-primary" disabled={loading}>
        {loading ? 'Saving…' : 'Update password'}
      </button>
    </form>
  );
}
