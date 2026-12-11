export default function ProgressBar({ pct = 0, label }) {
  const value = Math.max(0, Math.min(100, pct));
  return (
    <div
      className="bar"
      role="progressbar"
      aria-valuenow={value}
      aria-valuemin={0}
      aria-valuemax={100}
      aria-label={label || 'Progress'}
    >
      <span style={{ width: `${value}%` }} />
    </div>
  );
}
