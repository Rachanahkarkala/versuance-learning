// Picks the parts of a lesson that matter for the learner's question, so we send fewer tokens
// to the AI (cheaper, faster, and fits the Groq free-tier limits).
// Always keeps the first section (the lesson's introduction), then adds the sections that share
// the most words with the question, in their original order, until the character budget is used.

const STOP = new Set([
  'the', 'and', 'for', 'are', 'but', 'not', 'you', 'your', 'with', 'this', 'that', 'what', 'how', 'why',
  'does', 'did', 'can', 'could', 'would', 'should', 'about', 'from', 'into', 'than', 'then', 'them',
  'explain', 'give', 'tell', 'example', 'please', 'quiz', 'question', 'lesson', 'first', 'next',
]);

function words(text) {
  return (String(text).toLowerCase().match(/[a-z0-9]{3,}/g) || []).filter((w) => !STOP.has(w));
}

export function pickLessonContext(markdown, question, budget = 3200) {
  const text = String(markdown || '').trim();
  if (text.length <= budget) return text;

  // Split into sections at "## " headings. The first piece is the introduction.
  const parts = text.split(/\n(?=## )/).map((p) => p.trim()).filter(Boolean);
  if (parts.length < 2) return text.slice(0, budget);

  const introMax = Math.floor(budget * 0.35);
  const chosen = new Map([[0, parts[0].slice(0, introMax)]]);
  let used = chosen.get(0).length;

  const questionWords = new Set(words(question));
  const ranked = parts
    .slice(1)
    .map((section, i) => {
      const ws = words(section);
      let hits = 0;
      for (const w of ws) if (questionWords.has(w)) hits++;
      return { index: i + 1, section, score: hits / Math.sqrt(ws.length + 1) };
    })
    .sort((a, b) => b.score - a.score || a.index - b.index);

  let truncatedOne = false;
  for (const { index, section, score } of ranked) {
    const room = budget - used;
    if (section.length <= room) {
      chosen.set(index, section);
      used += section.length;
    } else if (score > 0 && room > 500 && !truncatedOne) {
      chosen.set(index, section.slice(0, room));
      used += room;
      truncatedOne = true;
    }
  }

  return [...chosen.entries()]
    .sort((a, b) => a[0] - b[0])
    .map(([, value]) => value)
    .join('\n\n');
}
