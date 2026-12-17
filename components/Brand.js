import Link from 'next/link';

// Logo files live in /public (small WebP copies of the official Versuance logo).
// full = the complete logo (used on the login screens); otherwise the round mark + name.
export default function Brand({ href = '/', small = false, full = false }) {
  if (full) {
    return (
      <Link href={href} className="brand" aria-label="Versuance Learning Hub">
        <img src="/logo-full.webp" width="230" height="127" alt="Versuance - Technology, Spaces, People" className="logo-full" fetchPriority="high" />
      </Link>
    );
  }
  return (
    <Link href={href} className={`brand ${small ? 'brand-sm' : ''}`}>
      <img src="/logo-mark.webp" width="44" height="44" alt="" className="logo-mark" aria-hidden="true" />
      <span className="brand-text">
        Versuance <span>Learning Hub</span>
      </span>
    </Link>
  );
}
