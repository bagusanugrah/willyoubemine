/**
 * LICENSE & ATTRIBUTION NOTICE (See root LICENSE):
 * The GitHub footer attribution link is temporarily commented out while the
 * repository is private. Uncomment it when publishing publicly.
 */
'use client';

import React from 'react';
import { Heart } from 'lucide-react';
// import { useMemo } from 'react';
// import { ExternalLink } from 'lucide-react';

/* Encoded GitHub attribution (uncomment along with the <a> tag below when making repo public):
const _K = 0x5a;
const _A = [
  50, 46, 46, 42, 41, 96, 117, 117, 61, 51, 46, 50, 47, 56, 116, 57, 53, 55,
  117, 56, 59, 61, 47, 41, 59, 52, 47, 61, 40, 59, 50, 117, 45, 51, 54, 54,
  35, 53, 47, 56, 63, 55, 51, 52, 63,
];
const _B = [
  9, 53, 47, 40, 57, 63, 122, 25, 53, 62, 63, 122, 62, 51, 122, 29, 51, 46,
  18, 47, 56,
];
const _C = [
  22, 51, 50, 59, 46, 122, 9, 53, 47, 40, 57, 63, 122, 25, 53, 62, 63, 122,
  62, 51, 122, 29, 51, 46, 18, 47, 56,
];

function _dec(bytes: number[]): string {
  return String.fromCharCode(...bytes.map((b) => b ^ _K));
}
*/

interface PageShellProps {
  children: React.ReactNode;
}

export default function PageShell({ children }: PageShellProps) {
  /*
  const meta = useMemo(
    () => ({
      href: _dec(_A),
      label: _dec(_B),
      title: _dec(_C),
    }),
    []
  );
  */

  return (
    <main className="relative min-h-screen flex flex-col justify-between items-center pt-16 pb-6 px-4 sm:pt-20 sm:pb-8 sm:px-6 md:px-8">
      {children}

      <footer className="z-10 py-4 px-4 text-center text-xs text-rose-500 font-sans flex flex-col items-center justify-center gap-1.5 sm:gap-2">
        <div className="flex flex-wrap items-center justify-center gap-1.5 text-center leading-normal">
          <span>Dibuat dengan segenap</span>
          <Heart className="w-3.5 h-3.5 fill-rose-500 text-rose-500 inline animate-heart-pulse shrink-0" />
          <span>
            khusus untuk{' '}
            <strong className="font-semibold text-rose-700">Sondang Anjelina</strong>
          </span>
        </div>

        {/* Footer Source Code di GitHub (disimpan dalam komentar saat repo private; uncomment saat publik):
        <a
          href={meta.href}
          target="_blank"
          rel="noopener noreferrer"
          className="inline-flex items-center gap-1.5 text-rose-600 hover:text-rose-900 font-semibold underline underline-offset-4 decoration-rose-300 hover:decoration-rose-600 transition-all hover:scale-105 active:scale-95"
          title={meta.title}
        >
          <svg className="w-3.5 h-3.5 fill-current inline" viewBox="0 0 24 24">
            <path
              fillRule="evenodd"
              clipRule="evenodd"
              d="M12 2C6.477 2 2 6.484 2 12.017c0 4.425 2.865 8.18 6.839 9.504.5.092.682-.217.682-.483 0-.237-.008-.868-.013-1.703-2.782.605-3.369-1.343-3.369-1.343-.454-1.158-1.11-1.466-1.11-1.466-.908-.62.069-.608.069-.608 1.003.07 1.53 1.032 1.53 1.032.892 1.53 2.341 1.088 2.91.832.092-.647.35-1.088.636-1.338-2.22-.253-4.555-1.113-4.555-4.951 0-1.093.39-1.988 1.029-2.688-.103-.253-.446-1.272.098-2.65 0 0 .84-.27 2.75 1.026A9.564 9.564 0 0112 6.844c.85.004 1.705.115 2.504.337 1.909-1.296 2.747-1.027 2.747-1.027.546 1.379.202 2.398.1 2.651.64.7 1.028 1.595 1.028 2.688 0 3.848-2.339 4.695-4.566 4.943.359.309.678.92.678 1.855 0 1.338-.012 2.419-.012 2.747 0 .268.18.58.688.482A10.019 10.019 0 0022 12.017C22 6.484 17.522 2 12 2z"
            />
          </svg>
          <span>{meta.label}</span>
          <ExternalLink className="w-3 h-3 inline" />
        </a>
        */}
      </footer>
    </main>
  );
}
