'use client';

import { useState, useTransition } from 'react';
import { submitQuiz } from '@/lib/actions/learn';

const LETTERS = ['A', 'B', 'C', 'D', 'E', 'F'];

export default function Quiz({ lessonId, questions, best }) {
  const [phase, setPhase] = useState('intro'); // intro | answering | result
  const [index, setIndex] = useState(0);
  const [answers, setAnswers] = useState(() => questions.map(() => null));
  const [result, setResult] = useState(null);
  const [error, setError] = useState('');
  const [pending, startTransition] = useTransition();

  if (!questions.length) {
    return <p className="muted">There is no quiz for this lesson yet.</p>;
  }

  const current = questions[index];
  const isLast = index === questions.length - 1;
  const answeredAll = answers.every((a) => a !== null);

  function start() {
    setAnswers(questions.map(() => null));
    setIndex(0);
    setResult(null);
    setError('');
    setPhase('answering');
  }

  function choose(optionIndex) {
    setAnswers((prev) => prev.map((a, i) => (i === index ? optionIndex : a)));
  }

  function submit() {
    setError('');
    startTransition(async () => {
      const res = await submitQuiz(lessonId, answers);
      if (!res || res.error) {
        setError(res?.error || 'Could not submit the quiz. Please try again.');
        return;
      }
      setResult(res);
      setPhase('result');
    });
  }

  if (phase === 'intro') {
    return (
      <div className="quiz-intro">
        <p>
          {questions.length} questions · pick the best answer for each, then submit to see explanations.
        </p>
        {best?.quiz_total ? (
          <p className="muted">
            Your best score so far: <strong>{best.quiz_score}/{best.quiz_total}</strong>
          </p>
        ) : null}
        <button className="btn btn-primary" onClick={start}>
          {best?.quiz_total ? 'Take the quiz again' : 'Start quiz'}
        </button>
      </div>
    );
  }

  if (phase === 'result' && result) {
    const pct = Math.round((result.score / result.total) * 100);
    const message =
      pct === 100 ? 'Perfect score! 🎉' : pct >= 75 ? 'Great work! 👏' : pct >= 50 ? 'Good effort. Review the notes below and try again.' : 'Keep going. Re-read the notes and try once more.';
    return (
      <div className="quiz-result">
        <div className="score-badge" data-good={pct >= 75}>
          <strong>{result.score}</strong>
          <span>/ {result.total}</span>
        </div>
        <p className="quiz-message">{message}</p>

        <ol className="review-list">
          {questions.map((q, i) => {
            const r = result.results[i];
            return (
              <li key={i} className={`review ${r.correct ? 'is-correct' : 'is-wrong'}`}>
                <p className="review-q">
                  <span className="review-icon" aria-hidden="true">{r.correct ? '✓' : '✗'}</span>
                  {q.question}
                </p>
                <p className="review-a">
                  Your answer:{' '}
                  <strong>{r.picked === null ? 'No answer' : q.options[r.picked]}</strong>
                </p>
                {!r.correct && (
                  <p className="review-a">
                    Correct answer: <strong>{q.options[r.correctIndex]}</strong>
                  </p>
                )}
                {r.explanation && <p className="review-exp">💡 {r.explanation}</p>}
              </li>
            );
          })}
        </ol>

        <button className="btn btn-ghost" onClick={start}>
          Try again
        </button>
      </div>
    );
  }

  return (
    <div className="quiz">
      <div className="quiz-top">
        <span className="muted">
          Question {index + 1} of {questions.length}
        </span>
        <div className="dots" aria-hidden="true">
          {questions.map((_, i) => (
            <i key={i} className={i === index ? 'is-current' : answers[i] !== null ? 'is-done' : ''} />
          ))}
        </div>
      </div>

      <h3 className="quiz-q">{current.question}</h3>

      <div className="options" role="radiogroup" aria-label={current.question}>
        {current.options.map((opt, i) => (
          <button
            key={i}
            type="button"
            role="radio"
            aria-checked={answers[index] === i}
            className={`option ${answers[index] === i ? 'is-selected' : ''}`}
            onClick={() => choose(i)}
          >
            <span className="option-letter">{LETTERS[i] || i + 1}</span>
            <span>{opt}</span>
          </button>
        ))}
      </div>

      {error && <div className="alert alert-error" role="alert">{error}</div>}

      <div className="quiz-nav">
        <button className="btn btn-ghost" onClick={() => setIndex((i) => Math.max(0, i - 1))} disabled={index === 0 || pending}>
          ← Back
        </button>
        {isLast ? (
          <button className="btn btn-primary" onClick={submit} disabled={!answeredAll || pending}>
            {pending ? 'Checking…' : 'Submit answers'}
          </button>
        ) : (
          <button className="btn btn-primary" onClick={() => setIndex((i) => i + 1)} disabled={answers[index] === null}>
            Next →
          </button>
        )}
      </div>
      {isLast && !answeredAll && <p className="muted small">Answer every question to submit. Use Back to find the ones you skipped.</p>}
    </div>
  );
}
