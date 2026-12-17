import SubmitButton from '@/components/SubmitButton';
import Link from 'next/link';
import { notFound } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';
import { getProfile } from '@/lib/auth';
import { TUTOR_DAILY_LIMIT } from '@/lib/config';
import { toEmbedUrl, isHttpUrl } from '@/lib/video';
import { toggleComplete } from '@/lib/actions/learn';
import Markdown from '@/components/Markdown';
import Quiz from '@/components/Quiz';
import TutorChat from '@/components/TutorChat';
import ProgressBar from '@/components/ProgressBar';

export async function generateMetadata({ params }) {
  const { slug, position } = await params;
  const supabase = await createClient();
  const { data: course } = await supabase.from('courses').select('id, title').eq('slug', slug).maybeSingle();
  if (!course) return { title: 'Lesson' };
  const { data } = await supabase
    .from('lessons')
    .select('title')
    .eq('course_id', course.id)
    .eq('position', parseInt(position, 10) || 0)
    .maybeSingle();
  return { title: data ? `${data.title} · ${course.title}` : 'Lesson' };
}

export default async function LessonPage({ params }) {
  const { slug, position } = await params;
  const pos = parseInt(position, 10);
  if (!Number.isInteger(pos)) notFound();

  const supabase = await createClient();

  // Step 1: who am I + which course (independent, so they run at the same time).
  const [profile, { data: course }] = await Promise.all([
    getProfile(),
    supabase
      .from('courses')
      .select('id, slug, title, emoji, accent, is_published')
      .eq('slug', slug)
      .maybeSingle(),
  ]);
  if (!course) notFound();

  // Step 2: everything else at the same time (one round trip instead of five).
  // Note: we deliberately do NOT select correct_index/explanation. Grading happens on the server.
  const [{ data: lessons }, { data: lesson }, { data: progress }, { data: remaining }] = await Promise.all([
    supabase
      .from('lessons')
      .select('id, position, module_title, title, estimated_minutes')
      .eq('course_id', course.id)
      .order('position'),
    supabase
      .from('lessons')
      .select('*, quiz_questions(position, question, options)')
      .eq('course_id', course.id)
      .eq('position', pos)
      .order('position', { referencedTable: 'quiz_questions' })
      .maybeSingle(),
    supabase
      .from('progress')
      .select('lesson_id, completed_at, quiz_score, quiz_total')
      .eq('user_id', profile.id),
    supabase.rpc('tutor_remaining', { daily_limit: TUTOR_DAILY_LIMIT }),
  ]);
  if (!lesson) notFound();
  const questions = lesson.quiz_questions || [];

  const progressByLesson = new Map((progress || []).map((p) => [p.lesson_id, p]));
  const mine = progressByLesson.get(lesson.id);
  const isComplete = !!mine?.completed_at;
  const done = (lessons || []).filter((l) => progressByLesson.get(l.id)?.completed_at).length;
  const pct = lessons?.length ? Math.round((done / lessons.length) * 100) : 0;

  const index = (lessons || []).findIndex((l) => l.id === lesson.id);
  const prev = index > 0 ? lessons[index - 1] : null;
  const next = index < (lessons || []).length - 1 ? lessons[index + 1] : null;

  const embed = toEmbedUrl(lesson.video_url);
  const hasLink = !embed && lesson.video_url && isHttpUrl(lesson.video_url);

  // Group the outline by module.
  const modules = [];
  for (const l of lessons || []) {
    const last = modules[modules.length - 1];
    if (last && last.title === l.module_title) last.items.push(l);
    else modules.push({ title: l.module_title, items: [l] });
  }

  const basePath = `/courses/${course.slug}/lessons`;

  return (
    <div className="lesson-layout">
      <article className="lesson-main stack">
        <nav className="crumbs">
          <Link href="/courses">Courses</Link> <span>/</span>{' '}
          <Link href={`/courses/${course.slug}`}>{course.title}</Link> <span>/</span>{' '}
          <span>Lesson {lesson.position}</span>
        </nav>

        {!course.is_published && (
          <div className="alert alert-warn">Draft preview: learners cannot see this course until you publish it.</div>
        )}

        <header className="lesson-head" data-accent={course.accent}>
          <p className="eyebrow">
            {lesson.module_title} · Lesson {index + 1} of {lessons.length}
          </p>
          <h1>{lesson.title}</h1>
          {lesson.summary && <p className="lead">{lesson.summary}</p>}
          <div className="meta-row">
            <span>⏱ {lesson.estimated_minutes} min</span>
            {questions?.length ? <span>📝 {questions.length}-question quiz</span> : null}
            <span>{isComplete ? '✅ Completed' : '⏳ Not completed yet'}</span>
          </div>
        </header>

        {embed && (
          <div className="video-wrap">
            <div className="video">
              <iframe
                src={embed}
                title={`${lesson.title} video`}
                loading="lazy"
                allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
                referrerPolicy="strict-origin-when-cross-origin"
                allowFullScreen
              />
            </div>
            <p className="muted small">
              Video not playing? <a href={lesson.video_url} target="_blank" rel="noopener noreferrer" className="link">Open it in a new tab ↗</a>
            </p>
          </div>
        )}
        {hasLink && (
          <a href={lesson.video_url} target="_blank" rel="noopener noreferrer" className="video-link">
            <span aria-hidden="true">▶</span>
            <span>
              <strong>Watch the video for this lesson</strong>
              <small>Opens in a new tab ↗</small>
            </span>
          </a>
        )}

        <section className="card">
          <Markdown>{lesson.content_md}</Markdown>
        </section>

        <section className="card" id="quiz">
          <h2>📝 Check your understanding</h2>
          <Quiz
            key={lesson.id}
            lessonId={lesson.id}
            questions={questions || []}
            best={mine ? { quiz_score: mine.quiz_score, quiz_total: mine.quiz_total } : null}
          />
        </section>

        <section className="card" id="tutor">
          <TutorChat
            key={lesson.id}
            lessonId={lesson.id}
            initialRemaining={typeof remaining === 'number' ? remaining : TUTOR_DAILY_LIMIT}
            dailyLimit={TUTOR_DAILY_LIMIT}
          />
        </section>

        <section className="complete-bar">
          <form action={toggleComplete}>
            <input type="hidden" name="lessonId" value={lesson.id} />
            <input type="hidden" name="done" value={isComplete ? '0' : '1'} />
            <SubmitButton className={`btn ${isComplete ? 'btn-ghost' : 'btn-primary'}`} pendingText="Saving…">
              {isComplete ? '✓ Completed · Undo' : 'Mark lesson complete'}
            </SubmitButton>
          </form>
          <div className="pager">
            {prev ? (
              <Link href={`${basePath}/${prev.position}`} className="btn btn-ghost">← Previous</Link>
            ) : <span />}
            {next ? (
              <Link href={`${basePath}/${next.position}`} className="btn btn-primary">Next lesson →</Link>
            ) : (
              <Link href={`/courses/${course.slug}`} className="btn btn-primary">Back to course</Link>
            )}
          </div>
        </section>
      </article>

      <aside className="lesson-side">
        <div className="card side-card">
          <p className="eyebrow">{course.emoji} {course.title}</p>
          <ProgressBar pct={pct} label="Course progress" />
          <p className="muted small">{done} of {lessons.length} complete</p>
          <div className="outline">
            {modules.map((mod, mi) => (
              <div key={mod.title + mi}>
                <p className="outline-module">{mod.title}</p>
                <ul>
                  {mod.items.map((l) => {
                    const complete = !!progressByLesson.get(l.id)?.completed_at;
                    return (
                      <li key={l.id}>
                        <Link
                          href={`${basePath}/${l.position}`}
                          className={`outline-link ${l.id === lesson.id ? 'is-current' : ''}`}
                          aria-current={l.id === lesson.id ? 'page' : undefined}
                        >
                          <span className={`tick tick-sm ${complete ? 'is-done' : ''}`} aria-hidden="true">
                            {complete ? '✓' : l.position}
                          </span>
                          <span>{l.title}</span>
                        </Link>
                      </li>
                    );
                  })}
                </ul>
              </div>
            ))}
          </div>
        </div>
      </aside>
    </div>
  );
}
