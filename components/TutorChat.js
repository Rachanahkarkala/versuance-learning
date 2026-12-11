'use client';

import { useEffect, useRef, useState } from 'react';
import ReactMarkdown from 'react-markdown';

const SUGGESTIONS = [
  'Explain this lesson in simple words',
  'Give me a real-life example',
  'What mistakes do beginners make here?',
];

export default function TutorChat({ lessonId, initialRemaining, dailyLimit }) {
  const [mode, setMode] = useState('ask'); // ask | quiz
  const [messages, setMessages] = useState([]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [remaining, setRemaining] = useState(initialRemaining);
  const endRef = useRef(null);

  useEffect(() => {
    if (messages.length || loading) endRef.current?.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  }, [messages, loading]);

  async function send(text, useMode = mode, history = messages) {
    const clean = text.trim();
    if (!clean || loading) return;
    const next = [...history, { role: 'user', content: clean }];
    setMessages(next);
    setInput('');
    setError('');
    setLoading(true);

    try {
      const res = await fetch('/api/tutor', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ lessonId, mode: useMode, messages: next }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) {
        // Put the question back in the box so nothing is lost.
        setMessages(history);
        setInput(clean);
        setError(data.error || 'The tutor is unavailable right now. Please try again in a moment.');
        if (typeof data.remaining === 'number') setRemaining(data.remaining);
      } else {
        setMessages([...next, { role: 'assistant', content: data.reply }]);
        if (typeof data.remaining === 'number') setRemaining(data.remaining);
      }
    } catch {
      setMessages(history);
      setInput(clean);
      setError('Could not reach the tutor. Check your internet connection and try again.');
    } finally {
      setLoading(false);
    }
  }

  function startQuiz() {
    setMode('quiz');
    setMessages([]);
    send('Quiz me on this lesson. Ask me the first question.', 'quiz', []);
  }

  function backToAsk() {
    setMode('ask');
    setMessages([]);
    setError('');
    setInput('');
  }

  const outOfQuestions = remaining <= 0;

  return (
    <div className="tutor">
      <div className="tutor-head">
        <div>
          <h2>🤖 AI tutor</h2>
          <p className="muted">
            {mode === 'quiz'
              ? 'Quiz mode: answer each question in your own words.'
              : 'Ask anything about this lesson, or let the tutor quiz you.'}
          </p>
        </div>
        <span className="chip" title={`You can ask up to ${dailyLimit} questions a day`}>
          {remaining} left today
        </span>
      </div>

      <div className="chat" aria-live="polite">
        {messages.length === 0 && !loading && (
          <div className="chat-empty">
            <p>Try one of these:</p>
            <div className="suggestions">
              {SUGGESTIONS.map((s) => (
                <button key={s} className="suggestion" onClick={() => send(s)} disabled={outOfQuestions}>
                  {s}
                </button>
              ))}
              <button className="suggestion suggestion-quiz" onClick={startQuiz} disabled={outOfQuestions}>
                🎯 Quiz me on this lesson
              </button>
            </div>
          </div>
        )}

        {messages.map((m, i) => (
          <div key={i} className={`bubble ${m.role === 'user' ? 'bubble-user' : 'bubble-ai'}`}>
            {m.role === 'assistant' ? <ReactMarkdown>{m.content}</ReactMarkdown> : <p>{m.content}</p>}
          </div>
        ))}

        {loading && (
          <div className="bubble bubble-ai typing" aria-label="Tutor is typing">
            <i /><i /><i />
          </div>
        )}
        <div ref={endRef} />
      </div>

      {error && <div className="alert alert-error" role="alert">{error}</div>}
      {outOfQuestions && (
        <div className="alert alert-warn">
          You have used all of today&apos;s tutor questions. They reset at midnight (India time). The lesson notes and quiz are still open.
        </div>
      )}

      <form
        className="chat-form"
        onSubmit={(e) => {
          e.preventDefault();
          send(input);
        }}
      >
        <textarea
          value={input}
          onChange={(e) => setInput(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter' && !e.shiftKey) {
              e.preventDefault();
              send(input);
            }
          }}
          rows={2}
          maxLength={1000}
          placeholder={mode === 'quiz' ? 'Type your answer…' : 'Type your question…'}
          disabled={loading || outOfQuestions}
        />
        <div className="chat-actions">
          {mode === 'quiz' ? (
            <button type="button" className="btn btn-ghost btn-sm" onClick={backToAsk}>
              End quiz
            </button>
          ) : messages.length > 0 ? (
            <button type="button" className="btn btn-ghost btn-sm" onClick={startQuiz} disabled={outOfQuestions || loading}>
              🎯 Quiz me
            </button>
          ) : (
            <span />
          )}
          <button className="btn btn-primary btn-sm" disabled={loading || outOfQuestions || !input.trim()}>
            Send
          </button>
        </div>
      </form>
    </div>
  );
}
