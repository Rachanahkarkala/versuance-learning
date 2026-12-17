// Shown instantly while a page's data is loading, so clicks feel immediate.
export default function Loading() {
  return (
    <div className="stack-lg" aria-busy="true" aria-label="Loading">
      <div className="skeleton" style={{ height: 38, width: '46%' }} />
      <div className="skeleton" style={{ height: 18, width: '62%' }} />
      <div className="grid">
        <div className="skeleton" style={{ height: 220 }} />
        <div className="skeleton" style={{ height: 220 }} />
        <div className="skeleton" style={{ height: 220 }} />
      </div>
    </div>
  );
}
