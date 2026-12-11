// Small banner for "Saved" / error messages that come back in the URL (?saved=1 or ?error=...).
export default function Notice({ saved, error }) {
  if (error) {
    return (
      <div className="alert alert-error" role="alert">
        {error}
      </div>
    );
  }
  if (saved) {
    return (
      <div className="alert alert-ok" role="status">
        {saved === '1' ? 'Saved ✓' : saved}
      </div>
    );
  }
  return null;
}
