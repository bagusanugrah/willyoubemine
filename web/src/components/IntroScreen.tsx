'use client';

import React from 'react';
import { Heart, Sparkles, ArrowRight, MailOpen } from 'lucide-react';

interface IntroScreenProps {
  title: string;
  text: string;
  onNext: () => void;
}

export default function IntroScreen({ title, text, onNext }: IntroScreenProps) {
  return (
    <div className="w-full max-w-xl mx-auto px-4 py-8 animate-soft-float">
      <div className="glass-card rounded-3xl p-6 sm:p-10 text-center relative overflow-hidden shadow-2xl">
        {/* Decorative corner glows */}
        <div className="absolute -top-12 -left-12 w-32 h-32 bg-rose-200/50 rounded-full blur-2xl pointer-events-none" />
        <div className="absolute -bottom-12 -right-12 w-32 h-32 bg-pink-300/40 rounded-full blur-2xl pointer-events-none" />

        {/* Heart Envelope Icon */}
        <div className="relative inline-flex items-center justify-center mb-6">
          <div className="w-20 h-20 sm:w-24 sm:h-24 rounded-full bg-gradient-to-tr from-rose-500 to-pink-400 p-0.5 shadow-lg shadow-rose-500/25 animate-heart-pulse">
            <div className="w-full h-full rounded-full bg-white/95 flex items-center justify-center">
              <MailOpen className="w-10 h-10 sm:w-12 sm:h-12 text-rose-500" />
            </div>
          </div>
          <div className="absolute -top-1 -right-1 bg-rose-500 text-white rounded-full p-1.5 shadow-md">
            <Sparkles className="w-4 h-4 text-amber-200" />
          </div>
        </div>

        {/* Title */}
        <h1 className="text-2xl sm:text-3xl font-extrabold text-rose-900 mb-4 tracking-tight leading-snug">
          {title || 'Hai Kamu... ❤️'}
        </h1>

        {/* Letter content */}
        <div className="relative my-6 px-4 py-6 sm:px-6 sm:py-8 rounded-2xl bg-white/70 border border-rose-100 shadow-inner">
          <p className="text-rose-950/85 text-base sm:text-lg leading-relaxed whitespace-pre-line text-left font-serif">
            {text}
          </p>
          <div className="mt-4 flex items-center justify-end gap-1.5 text-xs text-rose-400 font-sans italic">
            <span>Ditulis setulus hati</span>
            <Heart className="w-3.5 h-3.5 fill-rose-400 text-rose-400 inline" />
          </div>
        </div>

        {/* Action Button */}
        <div className="mt-8 flex flex-col items-center">
          <button
            onClick={onNext}
            className="group relative inline-flex items-center justify-center gap-3 px-8 py-4 w-full sm:w-auto min-w-[220px] rounded-2xl bg-gradient-to-r from-rose-600 via-rose-500 to-pink-500 text-white font-semibold text-base sm:text-lg shadow-xl shadow-rose-500/30 hover:shadow-rose-500/50 hover:scale-[1.02] active:scale-[0.98] transition-all duration-300"
          >
            <span>Mulai Pertanyaan</span>
            <ArrowRight className="w-5 h-5 transition-transform duration-300 group-hover:translate-x-1" />
          </button>
          <p className="text-xs text-rose-400/80 mt-3 flex items-center gap-1">
            <Heart className="w-3 h-3 fill-rose-300 text-rose-300" />
            <span>Jawab dengan jujur dari hati kamu yaa</span>
          </p>
        </div>
      </div>
    </div>
  );
}
