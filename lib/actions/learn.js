'use server';

import { revalidatePath } from 'next/cache';
import { createClient } from '@/lib/supabase/server';
import { requireUser } from '@/lib/auth';

// Grades a quiz ON THE SERVER, so correct answers are never sent to the browser before submitting.
// Saves the best score for the lesson.
export async function submitQuiz(lessonId, answers) {
  const user = await requireUser();
  if (typeof lessonId !== 'string' || !Array.isArray(answers)) {
    return { error: 'Something went wrong. Please refresh the page and try again.' };
  }

  const supabase = await createClient();
  const { data: questions, error } = await supabase
    .from('quiz_questions')
    .select('position, correct_index, explanation')
    .eq('lesson_id', lessonId)
    .order('position');

  if (error || !questions?.length) {
    return { error: 'We could not load this quiz. Please refresh the page and try again.' };
  }

  const results = questions.map((q, i) => {
    const picked = Number.isInteger(answers[i]) ? answers[i] : null;
    return {
      picked,
      correct: picked === q.correct_index,
      correctIndex: q.correct_index,
      explanation: q.explanation,
    };
  });
  const score = results.filter((r) => r.correct).length;
  const total = questions.length;

  const { data: existing } = await supabase
    .from('progress')
    .select('quiz_score, quiz_total, quiz_attempts')
    .eq('user_id', user.id)
    .eq('lesson_id', lessonId)
    .maybeSingle();

  // Keep the best score, unless the quiz was edited and now has a different length.
  const best = existing?.quiz_total === total ? Math.max(existing.quiz_score ?? 0, score) : score;

  const { error: saveError } = await supabase.from('progress').upsert(
    {
      user_id: user.id,
      lesson_id: lessonId,
      quiz_score: best,
      quiz_total: total,
      quiz_attempts: (existing?.quiz_attempts ?? 0) + 1,
      updated_at: new Date().toISOString(),
    },
    { onConflict: 'user_id,lesson_id' }
  );

  if (saveError) {
    return { error: 'We graded your quiz but could not save the score. Please try again.' };
  }

  revalidatePath('/', 'layout');
  return { score, total, best, results };
}

// <form action={toggleComplete}> with hidden fields lessonId and done ("1" = mark complete, "0" = undo).
export async function toggleComplete(formData) {
  const user = await requireUser();
  const lessonId = String(formData.get('lessonId') || '');
  const done = formData.get('done') === '1';
  if (!lessonId) return;

  const supabase = await createClient();
  const now = new Date().toISOString();
  await supabase.from('progress').upsert(
    {
      user_id: user.id,
      lesson_id: lessonId,
      completed_at: done ? now : null,
      updated_at: now,
    },
    { onConflict: 'user_id,lesson_id' }
  );

  revalidatePath('/', 'layout');
}
