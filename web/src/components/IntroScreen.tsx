'use client';

import React, { useState } from 'react';
import { Heart, Sparkles, ArrowRight, Mail, MailOpen } from 'lucide-react';

interface IntroScreenProps {
  title: string;
  text: string;
  recipientName?: string;
  onNext: () => void;
  onOpenEnvelope?: () => void;
}

export default function IntroScreen({
  title,
  text,
  recipientName = 'Sondang Anjelina',
  onNext,
  onOpenEnvelope,
}: IntroScreenProps) {
  const [isOpened, setIsOpened] = useState(false);
  const [isAnimating, setIsAnimating] = useState(false);

  const handleOpen = () => {
    // 1. Panggil pemutar musik langsung di dalam event klik ini agar suara nyala otomatis
    if (onOpenEnvelope) {
      onOpenEnvelope();
    }

    // 2. Jalankan animasi pembukaan amplop
    setIsAnimating(true);
    setTimeout(() => {
      setIsOpened(true);
      setIsAnimating(false);
    }, 450);
  };

  // =========================================================================
  // TAMPILAN 1: AMPLOP TERTUTUP BERSEGEL (COVER SEBELUM DIKLIK)
  // =========================================================================
  if (!isOpened) {
    return (
      <div className="w-full max-w-lg mx-auto px-4 py-8 animate-soft-float">
        <div className="glass-card rounded-3xl p-6 sm:p-10 text-center relative overflow-hidden shadow-2xl transition-all duration-500">
          {/* Efek pendaran cahaya romantis */}
          <div className="absolute -top-12 -left-12 w-32 h-32 bg-rose-300/40 rounded-full blur-2xl pointer-events-none" />
          <div className="absolute -bottom-12 -right-12 w-32 h-32 bg-pink-300/40 rounded-full blur-2xl pointer-events-none" />

          {/* Badge Penerima Pesan */}
          <div className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-rose-100/90 border border-rose-200 text-rose-700 text-xs sm:text-sm font-medium mb-6 shadow-sm">
            <Sparkles className="w-3.5 h-3.5 text-rose-500" />
            <span>Spesial Untukmu: <strong className="font-semibold text-rose-900">{recipientName}</strong></span>
            <Heart className="w-3.5 h-3.5 fill-rose-500 text-rose-500" />
          </div>

          {/* Desain Amplop Bersegel Lilin Hati */}
          <div className="relative my-4 flex justify-center">
            <div
              className={`relative w-48 h-36 sm:w-56 sm:h-40 rounded-2xl bg-gradient-to-br from-rose-100 via-pink-50 to-rose-200 border-2 border-rose-200/80 shadow-xl flex items-center justify-center transition-transform duration-500 ${
                isAnimating ? 'scale-110 rotate-1' : 'hover:scale-105'
              }`}
            >
              {/* Garis lipatan amplop */}
              <div className="absolute inset-x-0 top-0 h-1/2 border-b border-rose-200/60 pointer-events-none" />

              {/* Segel Lilin Romantis dengan Hati Berdenyut */}
              <div className="relative z-10 w-16 h-16 sm:w-20 sm:h-20 rounded-full bg-gradient-to-tr from-rose-600 via-rose-500 to-pink-500 p-1 shadow-lg shadow-rose-500/40 flex items-center justify-center animate-heart-pulse">
                <div className="w-full h-full rounded-full bg-rose-600 border-2 border-amber-200/60 flex items-center justify-center">
                  <Mail className="w-8 h-8 text-white drop-shadow-md" />
                </div>
              </div>

              {/* Tag pita kecil di amplop */}
              <div className="absolute bottom-3 text-[11px] sm:text-xs text-rose-600/80 font-medium tracking-wide">
                Sentuh untuk membuka 💌
              </div>
            </div>
          </div>

          {/* Judul & Pengantar */}
          <h1 className="text-2xl sm:text-3xl font-extrabold text-rose-950 mt-4 mb-2 tracking-tight leading-snug">
            Ada Sepucuk Surat Rahasia Untukmu... 💌
          </h1>
          <p className="text-sm sm:text-base text-rose-800/80 max-w-sm mx-auto mb-8 leading-relaxed">
            Seseorang telah menuangkan perasaannya yang paling tulus dalam surat ini. Buka sekarang untuk mendengarkan kisahnya...
          </p>

          {/* Tombol Utama: Buka Surat (Memicu Lagu Otomatis) */}
          <button
            onClick={handleOpen}
            disabled={isAnimating}
            className="group relative inline-flex items-center justify-center gap-3 px-8 py-4 w-full sm:w-auto min-w-[240px] rounded-2xl bg-gradient-to-r from-rose-600 via-rose-500 to-pink-500 text-white font-semibold text-base sm:text-lg shadow-xl shadow-rose-500/35 hover:shadow-rose-500/55 hover:scale-[1.03] active:scale-[0.98] transition-all duration-300 cursor-pointer"
          >
            <Heart className="w-5 h-5 fill-white text-white animate-bounce" />
            <span>{isAnimating ? 'Membuka Surat...' : 'Buka Surat Cinta'}</span>
            <Sparkles className="w-4 h-4 text-amber-200" />
          </button>
        </div>
      </div>
    );
  }

  // =========================================================================
  // TAMPILAN 2: SURAT TERBUKA (LAGU SUDAH BERPUTAR INDAH)
  // =========================================================================
  return (
    <div className="w-full max-w-xl mx-auto px-4 py-8 animate-soft-float">
      <div className="glass-card rounded-3xl p-6 sm:p-10 text-center relative overflow-hidden shadow-2xl transition-all duration-500">
        {/* Decorative corner glows */}
        <div className="absolute -top-12 -left-12 w-32 h-32 bg-rose-200/50 rounded-full blur-2xl pointer-events-none" />
        <div className="absolute -bottom-12 -right-12 w-32 h-32 bg-pink-300/40 rounded-full blur-2xl pointer-events-none" />

        {/* Heart Envelope Opened Icon */}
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
        <div className="relative my-6 px-4 py-6 sm:px-6 sm:py-8 rounded-2xl bg-white/80 border border-rose-100 shadow-inner">
          <p className="text-rose-950/90 text-base sm:text-lg leading-relaxed whitespace-pre-line text-left font-serif">
            {text}
          </p>
          <div className="mt-4 flex items-center justify-end gap-1.5 text-xs text-rose-400 font-sans italic">
            <span>Ditulis setulus hati</span>
            <Heart className="w-3.5 h-3.5 fill-rose-400 text-rose-400 inline" />
          </div>
        </div>

        {/* Action Button: Lanjut ke pertanyaan */}
        <div className="mt-8 flex flex-col items-center">
          <button
            onClick={onNext}
            className="group relative inline-flex items-center justify-center gap-3 px-8 py-4 w-full sm:w-auto min-w-[220px] rounded-2xl bg-gradient-to-r from-rose-600 via-rose-500 to-pink-500 text-white font-semibold text-base sm:text-lg shadow-xl shadow-rose-500/30 hover:shadow-rose-500/50 hover:scale-[1.02] active:scale-[0.98] transition-all duration-300 cursor-pointer"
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
