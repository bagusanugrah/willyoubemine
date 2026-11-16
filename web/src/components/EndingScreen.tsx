'use client';

import React, { useEffect } from 'react';
import confetti from 'canvas-confetti';
import { Heart, Sparkles, CheckCircle, MessageCircleHeart } from 'lucide-react';

interface EndingScreenProps {
  endingText: string;
}

export default function EndingScreen({ endingText }: EndingScreenProps) {
  useEffect(() => {
    // Fire confetti celebration on load
    const duration = 3.5 * 1000;
    const animationEnd = Date.now() + duration;

    const frame = () => {
      confetti({
        particleCount: 4,
        angle: 60,
        spread: 60,
        origin: { x: 0, y: 0.7 },
        colors: ['#f43f5e', '#e11d48', '#fda4af', '#fbcfe8', '#fef08a'],
      });
      confetti({
        particleCount: 4,
        angle: 120,
        spread: 60,
        origin: { x: 1, y: 0.7 },
        colors: ['#f43f5e', '#e11d48', '#fda4af', '#fbcfe8', '#fef08a'],
      });

      if (Date.now() < animationEnd) {
        requestAnimationFrame(frame);
      }
    };

    frame();
  }, []);

  return (
    <div className="w-full max-w-xl mx-auto px-4 py-8 animate-soft-float">
      <div className="glass-card rounded-3xl p-6 sm:p-10 text-center relative overflow-hidden shadow-2xl">
        {/* Glow circles */}
        <div className="absolute -top-10 -left-10 w-36 h-36 bg-rose-300/40 rounded-full blur-3xl pointer-events-none" />
        <div className="absolute -bottom-10 -right-10 w-36 h-36 bg-pink-400/30 rounded-full blur-3xl pointer-events-none" />

        {/* Big Heart Animation */}
        <div className="relative inline-flex items-center justify-center mb-6">
          <div className="w-24 h-24 sm:w-28 sm:h-28 rounded-full bg-gradient-to-tr from-rose-600 via-rose-500 to-pink-400 p-1 shadow-xl shadow-rose-500/30 animate-heart-pulse">
            <div className="w-full h-full rounded-full bg-white flex items-center justify-center">
              <Heart className="w-12 h-12 sm:w-14 sm:h-14 fill-rose-500 text-rose-500" />
            </div>
          </div>
          <div className="absolute -bottom-1 -right-1 bg-emerald-500 text-white rounded-full p-2 shadow-md">
            <CheckCircle className="w-5 h-5 text-white" />
          </div>
        </div>

        {/* Title */}
        <h2 className="text-2xl sm:text-3xl font-extrabold text-rose-950 mb-3 tracking-tight">
          Terima Kasih Banyak... ❤️
        </h2>
        <p className="text-xs sm:text-sm text-rose-500 font-medium mb-6">
          Jawabanmu sudah berhasil tersimpan & terkirim ke WhatsApp
        </p>

        {/* Ending Text Box */}
        <div className="my-6 p-6 sm:p-8 rounded-2xl bg-white/80 border border-rose-100 shadow-md">
          <p className="text-rose-950 text-base sm:text-lg leading-relaxed whitespace-pre-line font-serif italic">
            "{endingText || 'Makasih udah mau mengisi pertanyaan ini dengan tulus :)'}"
          </p>
        </div>

        {/* Romantic Status Badge */}
        <div className="mt-8 inline-flex items-center gap-2 px-5 py-2.5 rounded-full bg-rose-50 border border-rose-200 text-rose-700 text-xs sm:text-sm font-medium shadow-sm">
          <MessageCircleHeart className="w-4 h-4 text-rose-600" />
          <span>Notifikasi sudah meluncur ke WhatsApp dia</span>
          <Sparkles className="w-3.5 h-3.5 text-amber-500" />
        </div>
      </div>
    </div>
  );
}
