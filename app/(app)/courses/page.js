import { createClient } from '@/lib/supabase/server';
import { getProfile } from '@/lib/auth';
import { buildStats } from '@/lib/progress';
import CourseCard from '@/components/CourseCard';

export const metadata = { title: 'Courses' };

export default async function CoursesPage() {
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

  const { perCourse } = buildStats(courses || [], lessons || [], progress || []);

  return (
    <div className="stack-lg">
      <header>
        <p className="eyebrow">Course catalogue</p>
        <h1>All courses</h1>
        <p className="lead">Choose a course to see what you will learn, then start with lesson one.</p>
      </header>

      {perCourse.length ? (
        <div className="grid">
          {perCourse.map((entry) => (
            <CourseCard key={entry.course.id} entry={entry} />
          ))}
        </div>
      ) : (
        <div className="card center muted">No courses are published yet.</div>
      )}
    </div>
  );
}
