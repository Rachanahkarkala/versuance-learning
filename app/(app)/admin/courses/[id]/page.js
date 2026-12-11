import Link from 'next/link';
import { notFound } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';
import { requireAdmin } from '@/lib/auth';
import { ACCENTS } from '@/lib/config';
import Notice from '@/components/Notice';
import ConfirmButton from '@/components/ConfirmButton';
import { updateCourse, deleteCourse, createLesson, moveLesson } from '@/lib/actions/admin';

export const metadata = { title: 'Edit course' };

export default async function EditCoursePage({ params, searchParams }) {
  await requireAdmin();
  const { id } = await params;
  const sp = await searchParams;
  const supabase = await createClient();

  const { data: course } = await supabase.from('courses').select('*').eq('id', id).maybeSingle();
  if (!course) notFound();

  const { data: lessons } = await supabase
    .from('lessons')
    .select('id, position, module_title, title')
    .eq('course_id', id)
    .order('position');

  const lessonIds = (lessons || []).map((l) => l.id);
  const { data: questions } = lessonIds.length
    ? await supabase.from('quiz_questions').select('lesson_id').in('lesson_id', lessonIds)
    : { data: [] };
  const questionCount = new Map();
  for (const q of questions || []) questionCount.set(q.lesson_id, (questionCount.get(q.lesson_id) || 0) + 1);

  const faqText = (Array.isArray(course.faqs) ? course.faqs : []).map((f) => `${f.q} :: ${f.a}`).join('\n');

  return (
    <div className="stack-lg">
      <nav className="crumbs">
        <Link href="/admin">Admin</Link> <span>/</span> <span>{course.title}</span>
      </nav>

      <header className="row-between">
        <div>
          <p className="eyebrow">Edit course</p>
          <h1>{course.emoji} {course.title}</h1>
        </div>
        <Link href={`/courses/${course.slug}`} className="btn btn-ghost">View as learner ↗</Link>
      </header>

      <Notice saved={sp?.saved} error={sp?.error} />

      <section className="card stack">
        <h2>Lessons</h2>
        <div className="table-wrap">
          <table className="table">
            <thead>
              <tr>
                <th>#</th>
                <th>Lesson</th>
                <th>Module</th>
                <th>Quiz Qs</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {(lessons || []).map((l, i) => (
                <tr key={l.id}>
                  <td>{l.position}</td>
                  <td><strong>{l.title}</strong></td>
                  <td className="muted">{l.module_title}</td>
                  <td>{questionCount.get(l.id) || 0}</td>
                  <td className="actions">
                    <form action={moveLesson}>
                      <input type="hidden" name="id" value={l.id} />
                      <input type="hidden" name="courseId" value={course.id} />
                      <input type="hidden" name="dir" value="up" />
                      <button className="btn btn-ghost btn-sm" disabled={i === 0} title="Move up" aria-label="Move up">↑</button>
                    </form>
                    <form action={moveLesson}>
                      <input type="hidden" name="id" value={l.id} />
                      <input type="hidden" name="courseId" value={course.id} />
                      <input type="hidden" name="dir" value="down" />
                      <button className="btn btn-ghost btn-sm" disabled={i === lessons.length - 1} title="Move down" aria-label="Move down">↓</button>
                    </form>
                    <Link href={`/admin/lessons/${l.id}`} className="btn btn-primary btn-sm">Edit</Link>
                  </td>
                </tr>
              ))}
              {!(lessons || []).length && (
                <tr><td colSpan={5} className="muted">No lessons yet. Add the first one below.</td></tr>
              )}
            </tbody>
          </table>
        </div>

        <form action={createLesson} className="inline-form">
          <input type="hidden" name="courseId" value={course.id} />
          <label className="field grow">
            <span>New lesson title</span>
            <input name="title" required placeholder="e.g. Introduction to the SAP landscape" />
          </label>
          <button className="btn btn-primary">+ Add lesson</button>
        </form>
      </section>

      <form action={updateCourse} className="card stack">
        <h2>Course details</h2>
        <input type="hidden" name="id" value={course.id} />

        <div className="form-grid">
          <label className="field">
            <span>Title</span>
            <input name="title" required defaultValue={course.title} />
          </label>
          <label className="field">
            <span>Web address (slug)</span>
            <input name="slug" required defaultValue={course.slug} pattern="[a-z0-9\-]+" title="Lowercase letters, numbers and dashes only" />
          </label>
          <label className="field span-2">
            <span>One-line subtitle (shown on the course card)</span>
            <input name="subtitle" defaultValue={course.subtitle} />
          </label>
          <label className="field span-2">
            <span>About this course</span>
            <textarea name="description" rows={4} defaultValue={course.description} />
          </label>
          <label className="field">
            <span>Level</span>
            <select name="level" defaultValue={course.level}>
              <option>Beginner</option>
              <option>Intermediate</option>
              <option>Advanced</option>
              <option>All levels</option>
            </select>
          </label>
          <label className="field">
            <span>Duration label (optional)</span>
            <input name="duration_label" defaultValue={course.duration_label} placeholder="e.g. 1 week" />
          </label>
          <label className="field">
            <span>Emoji</span>
            <input name="emoji" defaultValue={course.emoji} maxLength={4} />
          </label>
          <label className="field">
            <span>Colour</span>
            <select name="accent" defaultValue={course.accent}>
              {ACCENTS.map((a) => (
                <option key={a} value={a}>{a[0].toUpperCase() + a.slice(1)}</option>
              ))}
            </select>
          </label>
          <label className="field">
            <span>Order in catalogue (small number = first)</span>
            <input type="number" name="sort_order" defaultValue={course.sort_order} />
          </label>
          <label className="check">
            <input type="checkbox" name="is_published" defaultChecked={course.is_published} />
            <span>
              <strong>Published</strong>
              <small>Learners can see published courses. Drafts are admin-only.</small>
            </span>
          </label>
          <label className="field span-2">
            <span>What you will learn (one point per line)</span>
            <textarea name="outcomes" rows={5} defaultValue={(course.outcomes || []).join('\n')} />
          </label>
          <label className="field span-2">
            <span>FAQs (one per line, written as: Question :: Answer)</span>
            <textarea name="faqs" rows={5} defaultValue={faqText} />
          </label>
        </div>

        <div className="row-between">
          <button className="btn btn-primary">Save course</button>
        </div>
      </form>

      <section className="card danger-zone">
        <h2>Danger zone</h2>
        <p className="muted">Deleting a course also deletes its lessons, quizzes and everyone&apos;s progress in it. This cannot be undone.</p>
        <form action={deleteCourse}>
          <input type="hidden" name="id" value={course.id} />
          <ConfirmButton message={`Delete "${course.title}" and everything in it? This cannot be undone.`}>Delete this course</ConfirmButton>
        </form>
      </section>
    </div>
  );
}
