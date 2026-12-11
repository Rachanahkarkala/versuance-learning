'use server';

import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';
import { requireAdmin } from '@/lib/auth';
import { slugify } from '@/lib/slug';
import { ACCENTS } from '@/lib/config';
import { isHttpUrl } from '@/lib/video';

// Every action below starts with requireAdmin(). The database ALSO refuses these writes for
// non-admins (row-level security), so there are two locks on every door.

function text(formData, key) {
  return String(formData.get(key) ?? '').trim();
}

function go(path, params = {}) {
  const query = new URLSearchParams(params).toString();
  redirect(query ? `${path}?${query}` : path);
}

function refresh() {
  revalidatePath('/', 'layout');
}

function friendlyDbError(error) {
  if (!error) return '';
  if (error.code === '23505') return 'That value is already used by something else (for example the same address or lesson number).';
  if (error.code === '22P02') return 'One of the values is not in the right format.';
  return `Could not save: ${error.message}`;
}

/* ------------------------------ Courses ------------------------------ */

export async function createCourse(formData) {
  await requireAdmin();
  const title = text(formData, 'title');
  if (!title) go('/admin', { error: 'Please give the course a title.' });

  const supabase = await createClient();
  const baseSlug = slugify(title) || 'course';
  const { count } = await supabase.from('courses').select('id', { count: 'exact', head: true });

  let slug = baseSlug;
  let created = null;
  for (let i = 0; i < 5 && !created; i++) {
    const { data, error } = await supabase
      .from('courses')
      .insert({ title, slug, sort_order: (count || 0) + 1 })
      .select('id')
      .single();
    if (!error) created = data;
    else if (error.code === '23505') slug = `${baseSlug}-${i + 2}`;
    else go('/admin', { error: friendlyDbError(error) });
  }
  if (!created) go('/admin', { error: 'Could not create the course. Try a different title.' });

  refresh();
  go(`/admin/courses/${created.id}`, { saved: 'Course created. Add its details and lessons below.' });
}

export async function updateCourse(formData) {
  await requireAdmin();
  const id = text(formData, 'id');
  const path = `/admin/courses/${id}`;

  const title = text(formData, 'title');
  const slug = slugify(text(formData, 'slug') || title);
  if (!title || !slug) go(path, { error: 'Title and address (slug) are required.' });

  const accent = ACCENTS.includes(text(formData, 'accent')) ? text(formData, 'accent') : 'lavender';
  const outcomes = text(formData, 'outcomes')
    .split('\n')
    .map((l) => l.trim())
    .filter(Boolean);

  // One FAQ per line, written as:  Question :: Answer
  const faqs = text(formData, 'faqs')
    .split('\n')
    .map((l) => l.trim())
    .filter((l) => l.includes('::'))
    .map((l) => {
      const [q, ...rest] = l.split('::');
      return { q: q.trim(), a: rest.join('::').trim() };
    })
    .filter((f) => f.q && f.a);

  const sortOrder = parseInt(text(formData, 'sort_order'), 10);

  const supabase = await createClient();
  const { error } = await supabase
    .from('courses')
    .update({
      title,
      slug,
      subtitle: text(formData, 'subtitle'),
      description: text(formData, 'description'),
      level: text(formData, 'level') || 'Beginner',
      duration_label: text(formData, 'duration_label'),
      emoji: text(formData, 'emoji') || '📘',
      accent,
      outcomes,
      faqs,
      sort_order: Number.isFinite(sortOrder) ? sortOrder : 0,
      is_published: formData.get('is_published') === 'on',
    })
    .eq('id', id);

  if (error) go(path, { error: friendlyDbError(error) });
  refresh();
  go(path, { saved: '1' });
}

export async function deleteCourse(formData) {
  await requireAdmin();
  const id = text(formData, 'id');
  const supabase = await createClient();
  const { error } = await supabase.from('courses').delete().eq('id', id);
  if (error) go(`/admin/courses/${id}`, { error: friendlyDbError(error) });
  refresh();
  go('/admin', { saved: 'Course deleted.' });
}

/* ------------------------------ Lessons ------------------------------ */

export async function createLesson(formData) {
  await requireAdmin();
  const courseId = text(formData, 'courseId');
  const title = text(formData, 'title');
  const path = `/admin/courses/${courseId}`;
  if (!title) go(path, { error: 'Please give the lesson a title.' });

  const supabase = await createClient();
  const { data: last } = await supabase
    .from('lessons')
    .select('position, module_title')
    .eq('course_id', courseId)
    .order('position', { ascending: false })
    .limit(1)
    .maybeSingle();

  const { data, error } = await supabase
    .from('lessons')
    .insert({
      course_id: courseId,
      title,
      position: (last?.position || 0) + 1,
      module_title: last?.module_title || 'Module 1',
    })
    .select('id')
    .single();

  if (error) go(path, { error: friendlyDbError(error) });
  refresh();
  go(`/admin/lessons/${data.id}`, { saved: 'Lesson created. Write the notes and add quiz questions below.' });
}

export async function updateLesson(formData) {
  await requireAdmin();
  const id = text(formData, 'id');
  const path = `/admin/lessons/${id}`;

  const title = text(formData, 'title');
  if (!title) go(path, { error: 'The lesson needs a title.' });

  const videoUrl = text(formData, 'video_url');
  if (videoUrl && !isHttpUrl(videoUrl)) {
    go(path, { error: 'The video link must start with https:// (for example a YouTube or Vimeo link).' });
  }

  const position = parseInt(text(formData, 'position'), 10);
  const minutes = parseInt(text(formData, 'estimated_minutes'), 10);

  const supabase = await createClient();
  const { error } = await supabase
    .from('lessons')
    .update({
      title,
      position: Number.isFinite(position) && position > 0 ? position : 1,
      module_title: text(formData, 'module_title') || 'Lessons',
      summary: text(formData, 'summary'),
      content_md: String(formData.get('content_md') ?? ''),
      video_url: videoUrl || null,
      estimated_minutes: Number.isFinite(minutes) && minutes > 0 ? minutes : 10,
      updated_at: new Date().toISOString(),
    })
    .eq('id', id);

  if (error) {
    go(path, {
      error:
        error.code === '23505'
          ? 'Another lesson in this course already uses that lesson number. Pick a free number (or use the up/down arrows on the course page).'
          : friendlyDbError(error),
    });
  }
  refresh();
  go(path, { saved: '1' });
}

export async function deleteLesson(formData) {
  await requireAdmin();
  const id = text(formData, 'id');
  const courseId = text(formData, 'courseId');
  const supabase = await createClient();
  const { error } = await supabase.from('lessons').delete().eq('id', id);
  if (error) go(`/admin/lessons/${id}`, { error: friendlyDbError(error) });
  refresh();
  go(`/admin/courses/${courseId}`, { saved: 'Lesson deleted.' });
}

// Swap a lesson's position with its neighbour (up or down).
export async function moveLesson(formData) {
  await requireAdmin();
  const id = text(formData, 'id');
  const courseId = text(formData, 'courseId');
  const dir = text(formData, 'dir') === 'up' ? -1 : 1;
  const path = `/admin/courses/${courseId}`;

  const supabase = await createClient();
  const { data: lessons } = await supabase
    .from('lessons')
    .select('id, position')
    .eq('course_id', courseId)
    .order('position');

  const list = lessons || [];
  const i = list.findIndex((l) => l.id === id);
  const j = i + dir;
  if (i < 0 || j < 0 || j >= list.length) go(path);

  const a = list[i];
  const b = list[j];
  // Three steps because (course, position) must stay unique at every moment.
  await supabase.from('lessons').update({ position: -1 }).eq('id', a.id);
  await supabase.from('lessons').update({ position: a.position }).eq('id', b.id);
  const { error } = await supabase.from('lessons').update({ position: b.position }).eq('id', a.id);

  if (error) go(path, { error: friendlyDbError(error) });
  refresh();
  go(path);
}

/* ------------------------------ Quiz questions ------------------------------ */

export async function saveQuestion(formData) {
  await requireAdmin();
  const id = text(formData, 'id'); // empty = new question
  const lessonId = text(formData, 'lessonId');
  const path = `/admin/lessons/${lessonId}`;

  const question = text(formData, 'question');
  const options = text(formData, 'options')
    .split('\n')
    .map((l) => l.trim())
    .filter(Boolean);
  const correct = parseInt(text(formData, 'correct'), 10);

  if (!question) go(path, { error: 'Please write the question.' });
  if (options.length < 2 || options.length > 6) go(path, { error: 'Give between 2 and 6 answer options, one per line.' });
  if (!Number.isInteger(correct) || correct < 1 || correct > options.length) {
    go(path, { error: `"Correct option number" must be between 1 and ${options.length}.` });
  }

  const supabase = await createClient();
  const row = {
    question,
    options,
    correct_index: correct - 1,
    explanation: text(formData, 'explanation'),
  };

  let error;
  if (id) {
    ({ error } = await supabase.from('quiz_questions').update(row).eq('id', id));
  } else {
    const { data: last } = await supabase
      .from('quiz_questions')
      .select('position')
      .eq('lesson_id', lessonId)
      .order('position', { ascending: false })
      .limit(1)
      .maybeSingle();
    ({ error } = await supabase
      .from('quiz_questions')
      .insert({ ...row, lesson_id: lessonId, position: (last?.position || 0) + 1 }));
  }

  if (error) go(path, { error: friendlyDbError(error) });
  refresh();
  go(path, { saved: id ? 'Question updated ✓' : 'Question added ✓' });
}

export async function deleteQuestion(formData) {
  await requireAdmin();
  const id = text(formData, 'id');
  const lessonId = text(formData, 'lessonId');
  const supabase = await createClient();
  const { error } = await supabase.from('quiz_questions').delete().eq('id', id);
  if (error) go(`/admin/lessons/${lessonId}`, { error: friendlyDbError(error) });
  refresh();
  go(`/admin/lessons/${lessonId}`, { saved: 'Question deleted.' });
}

/* ------------------------------ Team ------------------------------ */

export async function addAllowedEmail(formData) {
  await requireAdmin();
  const email = text(formData, 'email').toLowerCase();
  const role = text(formData, 'role') === 'admin' ? 'admin' : 'learner';
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) go('/admin', { error: 'That does not look like a valid email address.' });

  const supabase = await createClient();
  const { error } = await supabase.from('allowed_emails').upsert({ email, role }, { onConflict: 'email' });
  if (error) go('/admin', { error: friendlyDbError(error) });
  refresh();
  go('/admin', { saved: `${email} can now create an account.` });
}

export async function removeAllowedEmail(formData) {
  const me = await requireAdmin();
  const email = text(formData, 'email').toLowerCase();
  if (email === me.email) go('/admin', { error: 'You cannot remove yourself.' });
  const supabase = await createClient();
  const { error } = await supabase.from('allowed_emails').delete().eq('email', email);
  if (error) go('/admin', { error: friendlyDbError(error) });
  refresh();
  go('/admin', {
    saved: `${email} removed from the allowed list. (If they already have an account, remove them in Supabase > Authentication to block login.)`,
  });
}

export async function setUserRole(formData) {
  const me = await requireAdmin();
  const userId = text(formData, 'userId');
  const email = text(formData, 'email').toLowerCase();
  const role = text(formData, 'role') === 'admin' ? 'admin' : 'learner';
  if (userId === me.id) go('/admin', { error: 'You cannot change your own role.' });

  const supabase = await createClient();
  const { error } = await supabase.from('profiles').update({ role }).eq('id', userId);
  if (error) go('/admin', { error: friendlyDbError(error) });
  if (email) await supabase.from('allowed_emails').update({ role }).eq('email', email);
  refresh();
  go('/admin', { saved: 'Role updated ✓' });
}
