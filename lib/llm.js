// One small function that asks an AI service for a reply.
// Supports Groq (OpenAI-style API) and Anthropic (Claude). Server-side only: it needs a secret key.
// Pure on purpose (no imports) so it is easy to test.

const ENDPOINTS = {
  groq: 'https://api.groq.com/openai/v1/chat/completions',
  anthropic: 'https://api.anthropic.com/v1/messages',
};

export class LlmError extends Error {
  constructor(message, status = 0) {
    super(message);
    this.name = 'LlmError';
    this.status = status; // HTTP status from the AI service (0 = network error / timeout / empty reply)
  }
}

export function buildRequest({ provider, key, model, system, messages }) {
  if (provider === 'groq') {
    const body = {
      model,
      messages: [{ role: 'system', content: system }, ...messages],
      temperature: 0.4,
      // Reasoning models (gpt-oss) spend part of this budget "thinking", so leave room for the answer.
      max_completion_tokens: 1000,
    };
    // 'low' keeps reasoning short (saves tokens, avoids empty answers). Only some models accept it.
    if (model.startsWith('openai/gpt-oss')) body.reasoning_effort = 'low';
    return {
      url: ENDPOINTS.groq,
      headers: { 'content-type': 'application/json', authorization: `Bearer ${key}` },
      body,
    };
  }

  return {
    url: ENDPOINTS.anthropic,
    headers: {
      'content-type': 'application/json',
      'x-api-key': key,
      'anthropic-version': '2023-06-01',
    },
    body: { model, max_tokens: 600, system, messages },
  };
}

export function extractText(provider, data) {
  let text;
  if (provider === 'groq') {
    text = data?.choices?.[0]?.message?.content || '';
  } else {
    text = (data?.content || [])
      .filter((b) => b.type === 'text')
      .map((b) => b.text)
      .join('\n');
  }
  // Some models put their thinking inside <think> tags. Learners should never see that.
  return String(text)
    .replace(/<think>[\s\S]*?<\/think>/g, '')
    .trim();
}

// Calls the AI service. Retries once on rate limits (429), server errors (5xx), timeouts and empty replies.
export async function generateReply({ provider, key, model, system, messages }) {
  const { url, headers, body } = buildRequest({ provider, key, model, system, messages });
  let lastError = new LlmError('AI request failed');

  for (let attempt = 0; attempt < 2; attempt++) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 22000);
    try {
      const res = await fetch(url, {
        method: 'POST',
        headers,
        body: JSON.stringify(body),
        signal: controller.signal,
      });

      if (res.ok) {
        const data = await res.json();
        const text = extractText(provider, data);
        if (text) return text;
        lastError = new LlmError('Empty reply from the model', 0);
      } else {
        lastError = new LlmError(`AI service returned status ${res.status}`, res.status);
        // Only worth retrying for rate limits and server errors.
        if (res.status !== 429 && res.status < 500) break;
      }
    } catch (err) {
      lastError = new LlmError(err?.name === 'AbortError' ? 'AI request timed out' : 'Network error', 0);
    } finally {
      clearTimeout(timer);
    }
    if (attempt === 0) await new Promise((r) => setTimeout(r, 1000));
  }
  throw lastError;
}
