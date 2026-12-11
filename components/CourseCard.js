import Link from 'next/link';
import ProgressBar from '@/components/ProgressBar';

export default function CourseCard({ entry }) {
  const { course, total, done, pct } = entry;
  const status =
    total === 0 ? 'Coming soon' : done === 0 ? 'Not started' : done === total ? 'Completed 🎉' : `${done} of ${total} lessons done`;

  return (
    <Link href={`/courses/${course.slug}`} className="course-card" data-accent={course.accent}>
      <div className="course-card-top">
        <span className="course-emoji" aria-hidden="true">{course.emoji}</span>
        <span className="chip">{course.level}</span>
      </div>
      <h3>{course.title}</h3>
      <p>{course.subtitle}</p>
      <div className="meta-row">
        <span>{total} {total === 1 ? 'lesson' : 'lessons'}</span>
        {course.duration_label && <span>· {course.duration_label}</span>}
      </div>
      <ProgressBar pct={pct} label={`${course.title} progress`} />
      <div className="progress-label">{status}</div>
    </Link>
  );
}
