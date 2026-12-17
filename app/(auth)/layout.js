import Brand from '@/components/Brand';

export default function AuthLayout({ children }) {
  return (
    <div className="auth-shell">
      <aside className="auth-side">
        <Brand href="/login" full />
        <div className="auth-side-copy">
          <h1>Learn it. Practise it. Ask when you are stuck.</h1>
          <p>
            Bite-sized lessons, quick quizzes and an AI tutor that knows exactly what you are
            studying.
          </p>
          <ul className="auth-bullets">
            <li><span>📚</span> Structured courses, module by module</li>
            <li><span>✅</span> Quizzes with instant explanations</li>
            <li><span>🤖</span> A tutor that quizzes you back</li>
          </ul>
        </div>
        <div className="auth-blobs" aria-hidden="true">
          <i /><i /><i />
        </div>
      </aside>
      <main className="auth-main">
        <div className="auth-card">{children}</div>
      </main>
    </div>
  );
}
