import Link from 'next/link';

export default function Brand({ href = '/', small = false }) {
  return (
    <Link href={href} className={`brand ${small ? 'brand-sm' : ''}`}>
      <span className="logo-mark" aria-hidden="true">V</span>
      <span className="brand-text">
        Versuance <span>Learning Hub</span>
      </span>
    </Link>
  );
}
