import Link from 'next/link';
import { notFound } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';
import { getProfile } from '@/lib/auth';
import ProgressBar from '@/components/ProgressBar';

export async function generateMetadata({ params }) {
  const { slug } = await params;
  const supabase = await createClient();
  const { data } = await supabase.from('courses').select('title').eq('slug', slug).maybeSingle();
  return { title: data?.title || 'Course' };
}

export default async function CoursePage({ params }) {
  const { slug } = await params;
  const profile = await getProfile();
  const supabase = await createClient();

  const { data: course } = await supabase.from('courses').select('*').eq('slug', slug).maybeSingle();
  if (!course) notFound();

  const { data: lessons } = await supabase
    .from('lessons')
    .select('id, position, module_title, title, summary, estimated_minutes')
    .eq('course_id', course.id)
    .order('position');

  const lessonIds = (lessons || []).map((l) => l.id);
  const { data: progress } = lessonIds.length
    ? await supabase
        .from('progress')
        .select('lesson_id, completed_at, quiz_score, quiz_total')
        .eq('user_id', profile.id)
        .in('lesson_id', lessonIds)
    : { data: [] };

  const progressByLesson = new Map((progress || []).map((p) => [p.lesson_id, p]));
  const done = (lessons || []).filter((l) => progressByLesson.get(l.id)?.completed_at).length;
  const total = (lessons || []).length;
  const pct = total ? Math.round((done / total) * 100) : 0;
  const next = (lessons || []).find((l) => !progressByLesson.get(l.id)?.completed_at) || (lessons || [])[0];
  const totalMinutes = (lessons || []).reduce((s, l) => s + (l.estimated_minutes || 0), 0);

  // Group lessons by module, keeping the order.
  const modules = [];
  for (const lesson of lessons || []) {
    const last = modules[modules.length - 1];
    if (last && last.title === lesson.module_title) last.items.push(lesson);
    else modules.push({ title: lesson.module_title, items: [lesson] });
  }

  const faqs = Array.isArray(course.faqs) ? course.faqs : [];

  return (
    <div className="stack-lg">
      <nav className="crumbs">
        <Link href="/courses">Courses</Link> <span>/</span> <span>{course.title}</span>
      </nav>

      {!course.is_published && (
        <div className="alert alert-warn">This course is a draft. Only admins can see it. Publish it from the Admin screen.</div>
      )}

      <section className="course-hero" data-accent={course.accent}>
        <div className="course-hero-copy">
          <span className="chip">{course.level}</span>
          <h1>
            <span aria-hidden="true">{course.emoji}</span> {course.title}
          </h1>
          <p className="lead">{course.subtitle}</p>
          <div className="meta-row">
            <span>📖 {total} lessons</span>
            <span>⏱ about {totalMinutes} min</span>
            {course.duration_label && <span>🗓 {course.duration_label}</span>}
          </div>
          <div className="course-cta">
            {next ? (
              <Link href={`/courses/${course.slug}/lessons/${next.position}`} className="btn btn-primary">
                {done === 0 ? 'Start course →' : done === total ? 'Review course →' : 'Continue →'}
              </Link>
            ) : (
              <span className="muted">Lessons are coming soon.</span>
            )}
          </div>
        </div>
        <div className="course-hero-progress">
          <div className="ring" style={{ '--pct': pct }}>
            <span>{pct}%</span>
          </div>
          <p className="muted">
            {done} of {total} lessons complete
          </p>
        </div>
      </section>

      <div className="two-col">
        <section className="stack">
          {course.description && (
            <div className="card">
              <h2>About this course</h2>
              <p className="prose-p">{course.description}</p>
            </div>
          )}

          <div className="card">
            <h2>Course outline</h2>
            <div className="stack">
              {modules.map((mod, mi) => (
                <div key={mod.title + mi} className="module">
                  <h3 className="module-title">{mod.title}</h3>
                  <ul className="lesson-list">
                    {mod.items.map((lesson) => {
                      const p = progressByLesson.get(lesson.id);
                      const complete = !!p?.completed_at;
                      return (
                        <li key={lesson.id}>
                          <Link href={`/courses/${course.slug}/lessons/${lesson.position}`} className="lesson-row">
                            <span className={`tick ${complete ? 'is-done' : ''}`} aria-hidden="true">
                              {complete ? '✓' : lesson.position}
                            </span>
                            <span className="lesson-row-main">
                              <strong>{lesson.title}</strong>
                              {lesson.summary && <small>{lesson.summary}</small>}
                            </span>
                            <span className="lesson-row-meta">
                              {p?.quiz_total ? <span className="chip chip-quiz">Quiz {p.quiz_score}/{p.quiz_total}</span> : null}
                              <span className="muted">{lesson.estimated_minutes} min</span>
                            </span>
                          </Link>
                        </li>
                      );
                    })}
                  </ul>
                </div>
              ))}
              {!modules.length && <p className="muted">No lessons yet.</p>}
            </div>
          </div>
        </section>

        <aside className="stack">
          {course.outcomes?.length > 0 && (
            <div className="card" data-accent="mint">
              <h2>What you will learn</h2>
              <ul className="check-list">
                {course.outcomes.map((o, i) => (
                  <li key={i}>{o}</li>
                ))}
              </ul>
            </div>
          )}

          <div className="card">
            <h2>Your progress</h2>
            <ProgressBar pct={pct} label="Course progress" />
            <p className="muted" style={{ marginTop: 8 }}>
              {done === total && total > 0 ? 'Course complete. Well done! 🎉' : `${total - done} lessons to go.`}
            </p>
          </div>

          {faqs.length > 0 && (
            <div className="card">
              <h2>Common questions</h2>
              <div className="faq">
                {faqs.map((f, i) => (
                  <details key={i}>
                    <summary>{f.q}</summary>
                    <p>{f.a}</p>
                  </details>
                ))}
              </div>
            </div>
          )}
        </aside>
      </div>
    </div>
  );
}
