import Link from 'next/link';
import { notFound } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';
import { requireAdmin } from '@/lib/auth';
import Notice from '@/components/Notice';
import ConfirmButton from '@/components/ConfirmButton';
import { updateLesson, deleteLesson, saveQuestion, deleteQuestion } from '@/lib/actions/admin';

export const metadata = { title: 'Edit lesson' };

function QuestionFields({ q }) {
  return (
    <>
      <label className="field">
        <span>Question</span>
        <textarea name="question" rows={2} required defaultValue={q?.question || ''} />
      </label>
      <label className="field">
        <span>Answer options (one per line, 2 to 6 lines)</span>
        <textarea name="options" rows={4} required defaultValue={(q?.options || []).join('\n')} />
      </label>
      <div className="form-grid">
        <label className="field">
          <span>Number of the correct option (1 = first line)</span>
          <input type="number" name="correct" min={1} max={6} required defaultValue={q ? q.correct_index + 1 : 1} />
        </label>
        <label className="field">
          <span>Explanation (shown after submitting)</span>
          <input name="explanation" defaultValue={q?.explanation || ''} />
        </label>
      </div>
    </>
  );
}

export default async function EditLessonPage({ params, searchParams }) {
  await requireAdmin();
  const { id } = await params;
  const sp = await searchParams;
  const supabase = await createClient();

  const { data: lesson } = await supabase.from('lessons').select('*').eq('id', id).maybeSingle();
  if (!lesson) notFound();

  const [{ data: course }, { data: questions }] = await Promise.all([
    supabase.from('courses').select('id, slug, title').eq('id', lesson.course_id).maybeSingle(),
    supabase.from('quiz_questions').select('*').eq('lesson_id', id).order('position'),
  ]);

  return (
    <div className="stack-lg">
      <nav className="crumbs">
        <Link href="/admin">Admin</Link> <span>/</span>{' '}
        <Link href={`/admin/courses/${course.id}`}>{course.title}</Link> <span>/</span> <span>Lesson {lesson.position}</span>
      </nav>

      <header className="row-between">
        <div>
          <p className="eyebrow">Edit lesson</p>
          <h1>{lesson.title}</h1>
        </div>
        <Link href={`/courses/${course.slug}/lessons/${lesson.position}`} className="btn btn-ghost">Preview as learner ↗</Link>
      </header>

      <Notice saved={sp?.saved} error={sp?.error} />

      <form action={updateLesson} className="card stack">
        <h2>Lesson details &amp; notes</h2>
        <input type="hidden" name="id" value={lesson.id} />

        <div className="form-grid">
          <label className="field span-2">
            <span>Title</span>
            <input name="title" required defaultValue={lesson.title} />
          </label>
          <label className="field">
            <span>Module name (lessons with the same name are grouped)</span>
            <input name="module_title" defaultValue={lesson.module_title} />
          </label>
          <label className="field">
            <span>Lesson number</span>
            <input type="number" name="position" min={1} defaultValue={lesson.position} />
          </label>
          <label className="field span-2">
            <span>Short summary (one or two lines)</span>
            <input name="summary" defaultValue={lesson.summary} />
          </label>
          <label className="field">
            <span>Estimated minutes</span>
            <input type="number" name="estimated_minutes" min={1} defaultValue={lesson.estimated_minutes} />
          </label>
          <label className="field">
            <span>Video link (YouTube or Vimeo, optional)</span>
            <input name="video_url" defaultValue={lesson.video_url || ''} placeholder="https://www.youtube.com/watch?v=..." />
          </label>
          <label className="field span-2">
            <span>Lesson notes (Markdown)</span>
            <textarea name="content_md" rows={26} className="mono" defaultValue={lesson.content_md} />
          </label>
        </div>

        <details className="tips">
          <summary>Formatting cheat-sheet</summary>
          <pre>{`## Heading
**bold**   *italic*   [link text](https://example.com)
- bullet point
1. numbered step
> A tip or callout shows in a coloured box

| Column A | Column B |
|----------|----------|
| value    | value    |`}</pre>
        </details>

        <div className="row-between">
          <button className="btn btn-primary">Save lesson</button>
        </div>
      </form>

      <section className="card stack">
        <h2>Quiz questions ({(questions || []).length})</h2>

        {(questions || []).map((q) => (
          <details key={q.id} className="question-edit">
            <summary>
              <span className="tick tick-sm">{q.position}</span> {q.question}
            </summary>
            <form action={saveQuestion} className="stack">
              <input type="hidden" name="id" value={q.id} />
              <input type="hidden" name="lessonId" value={lesson.id} />
              <QuestionFields q={q} />
              <div className="row-between">
                <button className="btn btn-primary btn-sm">Save question</button>
              </div>
            </form>
            <form action={deleteQuestion}>
              <input type="hidden" name="id" value={q.id} />
              <input type="hidden" name="lessonId" value={lesson.id} />
              <ConfirmButton message="Delete this question?">Delete question</ConfirmButton>
            </form>
          </details>
        ))}

        <form action={saveQuestion} className="stack new-question">
          <h3>+ Add a question</h3>
          <input type="hidden" name="id" value="" />
          <input type="hidden" name="lessonId" value={lesson.id} />
          <QuestionFields />
          <div className="row-between">
            <button className="btn btn-primary">Add question</button>
          </div>
        </form>
      </section>

      <section className="card danger-zone">
        <h2>Danger zone</h2>
        <p className="muted">Deleting a lesson also deletes its quiz and everyone&apos;s progress on it.</p>
        <form action={deleteLesson}>
          <input type="hidden" name="id" value={lesson.id} />
          <input type="hidden" name="courseId" value={course.id} />
          <ConfirmButton message={`Delete "${lesson.title}"? This cannot be undone.`}>Delete this lesson</ConfirmButton>
        </form>
      </section>
    </div>
  );
}
