import Link from 'next/link';
import { createClient } from '@/lib/supabase/server';
import { getProfile } from '@/lib/auth';
import { buildStats, greeting, firstName } from '@/lib/progress';
import CourseCard from '@/components/CourseCard';
import ProgressBar from '@/components/ProgressBar';

export const metadata = { title: 'Home' };

export default async function Dashboard() {
  const profile = await getProfile();
  const supabase = await createClient();

  const [{ data: courses }, { data: lessons }, { data: progress }] = await Promise.all([
    supabase.from('courses').select('*').eq('is_published', true).order('sort_order').order('created_at'),
    supabase.from('lessons').select('id, course_id, position, title, estimated_minutes').order('position'),
    supabase
      .from('progress')
      .select('lesson_id, completed_at, quiz_score, quiz_total, updated_at')
      .eq('user_id', profile.id),
  ]);

  const stats = buildStats(courses || [], lessons || [], progress || []);
  const { resume } = stats;
  const firstCourse = stats.perCourse.find((c) => c.next);

  return (
    <div className="stack-lg">
      <section className="hero">
        <div>
          <p className="eyebrow">{greeting()}</p>
          <h1>
            {firstName(profile)}, ready to learn something new today?
          </h1>
          <p className="lead">
            Pick up where you left off, or start a new course. Short lessons, quick quizzes, and a
            tutor on call.
          </p>
        </div>

        {resume ? (
          <div className="resume-card" data-accent={resume.course.accent}>
            <p className="eyebrow">Continue learning</p>
            <h3>
              <span aria-hidden="true">{resume.course.emoji}</span> {resume.course.title}
            </h3>
            <p className="muted">
              Next up: <strong>{resume.next.title}</strong>
              {resume.minutesLeft ? ` · about ${resume.minutesLeft} min left in this course` : ''}
            </p>
            <ProgressBar pct={resume.pct} label="Course progress" />
            <Link
              href={`/courses/${resume.course.slug}/lessons/${resume.next.position}`}
              className="btn btn-primary"
            >
              Continue →
            </Link>
          </div>
        ) : firstCourse ? (
          <div className="resume-card" data-accent={firstCourse.course.accent}>
            <p className="eyebrow">Start here</p>
            <h3>
              <span aria-hidden="true">{firstCourse.course.emoji}</span> {firstCourse.course.title}
            </h3>
            <p className="muted">{firstCourse.course.subtitle}</p>
            <Link href={`/courses/${firstCourse.course.slug}`} className="btn btn-primary">
              Open course →
            </Link>
          </div>
        ) : (
          <div className="resume-card">
            <p className="eyebrow">All caught up</p>
            <h3>No lessons waiting</h3>
            <p className="muted">New courses will show up here as soon as they are published.</p>
          </div>
        )}
      </section>

      <section className="stat-row" aria-label="Your progress">
        <div className="stat" data-accent="mint">
          <span className="stat-num">
            {stats.lessonsDone}
            <small> / {stats.totalLessons}</small>
          </span>
          <span className="stat-label">Lessons completed</span>
        </div>
        <div className="stat" data-accent="sky">
          <span className="stat-num">{stats.quizPct === null ? '—' : `${stats.quizPct}%`}</span>
          <span className="stat-label">Quiz accuracy</span>
        </div>
        <div className="stat" data-accent="peach">
          <span className="stat-num">{stats.coursesStarted}</span>
          <span className="stat-label">Courses started</span>
        </div>
      </section>

      <section>
        <div className="section-head">
          <h2>Your courses</h2>
          <Link href="/courses" className="link">See all →</Link>
        </div>
        {stats.perCourse.length ? (
          <div className="grid">
            {stats.perCourse.map((entry) => (
              <CourseCard key={entry.course.id} entry={entry} />
            ))}
          </div>
        ) : (
          <div className="card center muted">No courses are published yet.</div>
        )}
      </section>
    </div>
  );
}
