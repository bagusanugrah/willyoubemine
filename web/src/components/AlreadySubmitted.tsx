'use client';

import React from 'react';
import { Heart, ShieldCheck, Sparkles } from 'lucide-react';

export default function AlreadySubmitted() {
  return (
    <div className="w-full max-w-lg mx-auto px-4 py-8 animate-soft-float">
      <div className="glass-card rounded-3xl p-6 sm:p-10 text-center relative overflow-hidden shadow-2xl">
        <div className="w-20 h-20 rounded-full bg-rose-100 border border-rose-200 mx-auto flex items-center justify-center mb-6 shadow-inner">
          <ShieldCheck className="w-10 h-10 text-rose-600" />
        </div>

        <h2 className="text-2xl font-bold text-rose-950 mb-3">
          Jawabanmu Sudah Diterima ❤️
        </h2>

        <p className="text-rose-800 text-sm sm:text-base leading-relaxed mb-6 font-serif">
          Kamu sudah pernah mengisi pertanyaan ini sebelumnya. Untuk menjaga ketulusan dan pesan di WhatsApp, pengisian dibatasi satu kali.
        </p>

        <div className="p-4 rounded-2xl bg-white/70 border border-rose-100 flex items-center justify-center gap-2 text-rose-600 text-xs sm:text-sm font-medium">
          <Heart className="w-4 h-4 fill-rose-500 text-rose-500" />
          <span>Terima kasih banyak atas waktu & jawaban tulusmu!</span>
          <Sparkles className="w-4 h-4 text-amber-500" />
        </div>
      </div>
    </div>
  );
}
