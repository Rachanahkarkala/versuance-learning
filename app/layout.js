import { Inter, Fraunces } from 'next/font/google';
import './globals.css';

const inter = Inter({ subsets: ['latin'], variable: '--font-sans', display: 'swap' });
const fraunces = Fraunces({ subsets: ['latin'], variable: '--font-serif', display: 'swap' });

export const metadata = {
  title: { default: 'Versuance Learning Hub', template: '%s · Versuance Learning Hub' },
  description: 'Learn with courses, quizzes and an AI tutor.',
  robots: { index: false, follow: false }, // internal launch: keep out of search engines
};

export const viewport = {
  width: 'device-width',
  initialScale: 1,
  themeColor: '#FFFAF6',
};

export default function RootLayout({ children }) {
  return (
    <html lang="en" className={`${inter.variable} ${fraunces.variable}`}>
      <body>{children}</body>
    </html>
  );
}
