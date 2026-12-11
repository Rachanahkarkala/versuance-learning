import Link from 'next/link';
import { createClient } from '@/lib/supabase/server';
import { requireAdmin } from '@/lib/auth';
import Notice from '@/components/Notice';
import ConfirmButton from '@/components/ConfirmButton';
import {
  createCourse,
  addAllowedEmail,
  removeAllowedEmail,
  setUserRole,
} from '@/lib/actions/admin';

export const metadata = { title: 'Admin' };

export default async function AdminPage({ searchParams }) {
  const me = await requireAdmin();
  const sp = await searchParams;
  const supabase = await createClient();

  const [{ data: courses }, { data: lessons }, { data: profiles }, { data: allowed }, { data: progress }] =
    await Promise.all([
      supabase.from('courses').select('id, slug, title, emoji, is_published, sort_order').order('sort_order'),
      supabase.from('lessons').select('id, course_id'),
      supabase.from('profiles').select('id, email, full_name, role, created_at'),
      supabase.from('allowed_emails').select('email, role, created_at').order('created_at'),
      supabase.from('progress').select('user_id, completed_at, quiz_score, quiz_total'),
    ]);

  const lessonCount = new Map();
  for (const l of lessons || []) lessonCount.set(l.course_id, (lessonCount.get(l.course_id) || 0) + 1);

  const profileByEmail = new Map((profiles || []).map((p) => [p.email, p]));
  const stats = new Map();
  for (const p of progress || []) {
    const s = stats.get(p.user_id) || { done: 0, score: 0, total: 0 };
    if (p.completed_at) s.done += 1;
    s.score += p.quiz_score || 0;
    s.total += p.quiz_total || 0;
    stats.set(p.user_id, s);
  }

  // Team = everyone on the invite list (used to pre-assign roles), plus everyone else who has signed up.
  const team = (allowed || []).map((a) => ({ email: a.email, role: a.role, listed: true, profile: profileByEmail.get(a.email) || null }));
  for (const p of profiles || []) {
    if (!team.find((t) => t.email === p.email)) team.push({ email: p.email, role: p.role, profile: p });
  }

  const publishedCount = (courses || []).filter((c) => c.is_published).length;
  const signedUp = (profiles || []).length;
  const totalCompletions = (progress || []).filter((p) => p.completed_at).length;

  return (
    <div className="stack-lg">
      <header>
        <p className="eyebrow">Admin</p>
        <h1>Manage the Learning Hub</h1>
        <p className="lead">Add courses and lessons, edit quizzes, and control who is on the team. No code needed.</p>
      </header>

      <Notice saved={sp?.saved} error={sp?.error} />

      <section className="stat-row">
        <div className="stat" data-accent="lavender">
          <span className="stat-num">{signedUp}</span>
          <span className="stat-label">Team members signed up</span>
        </div>
        <div className="stat" data-accent="mint">
          <span className="stat-num">
            {publishedCount}
            <small> / {(courses || []).length}</small>
          </span>
          <span className="stat-label">Courses published</span>
        </div>
        <div className="stat" data-accent="peach">
          <span className="stat-num">{(lessons || []).length}</span>
          <span className="stat-label">Lessons in total</span>
        </div>
        <div className="stat" data-accent="sky">
          <span className="stat-num">{totalCompletions}</span>
          <span className="stat-label">Lessons completed (everyone)</span>
        </div>
      </section>

      <section className="card stack">
        <div className="section-head">
          <h2>Courses</h2>
        </div>
        <div className="table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th>Course</th>
                <th>Status</th>
                <th>Lessons</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {(courses || []).map((c) => (
                <tr key={c.id}>
                  <td>
                    <strong>{c.emoji} {c.title}</strong>
                    <div className="muted small">/courses/{c.slug}</div>
                  </td>
                  <td>
                    <span className={`chip ${c.is_published ? 'chip-live' : ''}`}>{c.is_published ? 'Published' : 'Draft'}</span>
                  </td>
                  <td>{lessonCount.get(c.id) || 0}</td>
                  <td className="actions">
                    <Link href={`/courses/${c.slug}`} className="btn btn-ghost btn-sm">View</Link>
                    <Link href={`/admin/courses/${c.id}`} className="btn btn-primary btn-sm">Edit</Link>
                  </td>
                </tr>
              ))}
              {!(courses || []).length && (
                <tr><td colSpan={4} className="muted">No courses yet. Create the first one below.</td></tr>
              )}
            </tbody>
          </table>
        </div>

        <form action={createCourse} className="inline-form">
          <label className="field grow">
            <span>New course title</span>
            <input name="title" required placeholder="e.g. SAP Fundamentals" />
          </label>
          <button className="btn btn-primary">+ Create course</button>
        </form>
      </section>

      <section className="card stack">
        <div className="section-head">
          <h2>Team &amp; progress</h2>
        </div>
        <p className="muted">
          Only emails on this list can create an account. Add someone here first, then ask them to open{' '}
          <strong>Create your account</strong> on the login page.
        </p>

        <div className="table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th>Person</th>
                <th>Role</th>
                <th>Status</th>
                <th>Lessons done</th>
                <th>Quiz accuracy</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {team.map((t) => {
                const s = t.profile ? stats.get(t.profile.id) : null;
                const isMe = t.profile?.id === me.id;
                return (
                  <tr key={t.email}>
                    <td>
                      <strong>{t.profile?.full_name || t.email.split('@')[0]}</strong>
                      <div className="muted small">{t.email}</div>
                    </td>
                    <td><span className={`chip ${t.role === 'admin' ? 'chip-admin' : ''}`}>{t.role === 'admin' ? 'Admin' : 'Learner'}</span></td>
                    <td>{t.profile ? <span className="chip chip-live">Signed up</span> : <span className="chip">Invited</span>}</td>
                    <td>{t.profile ? s?.done || 0 : '—'}</td>
                    <td>{s && s.total ? `${Math.round((s.score / s.total) * 100)}%` : '—'}</td>
                    <td className="actions">
                      {t.profile && !isMe && (
                        <form action={setUserRole}>
                          <input type="hidden" name="userId" value={t.profile.id} />
                          <input type="hidden" name="email" value={t.email} />
                          <input type="hidden" name="role" value={t.role === 'admin' ? 'learner' : 'admin'} />
                          <button className="btn btn-ghost btn-sm">{t.role === 'admin' ? 'Make learner' : 'Make admin'}</button>
                        </form>
                      )}
                      {!isMe && t.listed && (
                        <form action={removeAllowedEmail}>
                          <input type="hidden" name="email" value={t.email} />
                          <ConfirmButton message={`Remove ${t.email} from the allowed list?`}>Remove</ConfirmButton>
                        </form>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>

        <form action={addAllowedEmail} className="inline-form">
          <label className="field grow">
            <span>Add a team member&apos;s email</span>
            <input type="email" name="email" required placeholder="name@versuance.com" />
          </label>
          <label className="field">
            <span>Role</span>
            <select name="role" defaultValue="learner">
              <option value="learner">Learner</option>
              <option value="admin">Admin</option>
            </select>
          </label>
          <button className="btn btn-primary">+ Add to team</button>
        </form>
      </section>
    </div>
  );
}
