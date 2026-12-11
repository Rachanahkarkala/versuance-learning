// Pure helpers that turn raw rows into the numbers the UI shows.

export function buildStats(courses = [], lessons = [], progress = []) {
  const progressByLesson = new Map(progress.map((p) => [p.lesson_id, p]));
  const lessonsById = new Map(lessons.map((l) => [l.id, l]));

  const perCourse = courses.map((course) => {
    const courseLessons = lessons
      .filter((l) => l.course_id === course.id)
      .sort((a, b) => a.position - b.position);
    const done = courseLessons.filter((l) => progressByLesson.get(l.id)?.completed_at).length;
    const next = courseLessons.find((l) => !progressByLesson.get(l.id)?.completed_at) || null;
    const minutesLeft = courseLessons
      .filter((l) => !progressByLesson.get(l.id)?.completed_at)
      .reduce((sum, l) => sum + (l.estimated_minutes || 0), 0);
    return {
      course,
      lessons: courseLessons,
      total: courseLessons.length,
      done,
      pct: courseLessons.length ? Math.round((done / courseLessons.length) * 100) : 0,
      next,
      minutesLeft,
    };
  });

  const validCourseIds = new Set(courses.map((c) => c.id));
  const relevant = progress.filter((p) => {
    const lesson = lessonsById.get(p.lesson_id);
    return lesson && validCourseIds.has(lesson.course_id);
  });

  const lessonsDone = relevant.filter((p) => p.completed_at).length;
  const totalLessons = perCourse.reduce((s, c) => s + c.total, 0);
  const quizScore = relevant.reduce((s, p) => s + (p.quiz_score || 0), 0);
  const quizTotal = relevant.reduce((s, p) => s + (p.quiz_total || 0), 0);
  const quizPct = quizTotal ? Math.round((quizScore / quizTotal) * 100) : null;
  const coursesStarted = perCourse.filter((c) => c.done > 0).length;

  // "Continue learning": the course you touched most recently that still has lessons left.
  const recent = [...relevant]
    .filter((p) => p.updated_at)
    .sort((a, b) => new Date(b.updated_at) - new Date(a.updated_at));
  let resume = null;
  for (const p of recent) {
    const lesson = lessonsById.get(p.lesson_id);
    const entry = perCourse.find((c) => c.course.id === lesson.course_id);
    if (entry && entry.next) {
      resume = entry;
      break;
    }
  }
  if (!resume) resume = perCourse.find((c) => c.next && c.done > 0) || null;

  return { perCourse, lessonsDone, totalLessons, quizPct, coursesStarted, resume };
}

export function greeting() {
  const hour = parseInt(
    new Intl.DateTimeFormat('en-US', { hour: 'numeric', hour12: false, timeZone: 'Asia/Kolkata' }).format(
      new Date()
    ),
    10
  );
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

export function firstName(profile) {
  const name = profile?.full_name || profile?.email?.split('@')[0] || 'there';
  return name.split(' ')[0];
}
