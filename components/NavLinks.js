'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';

export default function NavLinks({ isAdmin }) {
  const pathname = usePathname() || '/';
  const items = [
    { href: '/', label: 'Home', active: pathname === '/' },
    { href: '/courses', label: 'Courses', active: pathname.startsWith('/courses') },
  ];
  if (isAdmin) items.push({ href: '/admin', label: 'Admin', active: pathname.startsWith('/admin') });

  return (
    <nav className="nav" aria-label="Main">
      {items.map((item) => (
        <Link
          key={item.href}
          href={item.href}
          className={`nav-link ${item.active ? 'is-active' : ''}`}
          aria-current={item.active ? 'page' : undefined}
        >
          {item.label}
        </Link>
      ))}
    </nav>
  );
}
