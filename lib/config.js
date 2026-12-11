// Server-side settings read from environment variables.

// How many tutor questions each person may ask per day.
// The Groq free tier is shared by the whole team (roughly 80 questions a day in total),
// so keep this modest while on the free tier.
export const TUTOR_DAILY_LIMIT = Math.max(
  1,
  parseInt(process.env.TUTOR_DAILY_LIMIT || '10', 10) || 10
);

// Which AI service answers tutor questions: 'groq' (free tier available) or 'anthropic' (Claude, paid).
export const TUTOR_PROVIDER =
  (process.env.TUTOR_PROVIDER || 'groq').toLowerCase() === 'anthropic' ? 'anthropic' : 'groq';

export const GROQ_MODEL = process.env.GROQ_MODEL || 'openai/gpt-oss-20b';
export const ANTHROPIC_MODEL = process.env.ANTHROPIC_MODEL || 'claude-haiku-5-5';

export const ACCENTS = ['lavender', 'mint', 'peach', 'sky', 'rose'];
