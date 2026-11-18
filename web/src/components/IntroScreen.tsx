'use client';

import React, { useState } from 'react';
import ProtectedAnswersViewer from './ProtectedAnswersViewer';
import {
  Heart,
  Sparkles,
  ArrowRight,
  MailOpen,
  ShieldAlert,
  RotateCcw,
  CheckCircle2,
  KeyRound,
  AlertCircle,
  Eye,
  EyeOff,
} from 'lucide-react';

interface IntroScreenProps {
  sessionId?: string;
  title: string;
  text: string;
  senderName?: string;
  recipientName?: string;
  singleSubmission?: boolean;
  isAlreadyAnswered?: boolean;
  endingResponse?: string;
  requiresAccessKey?: boolean;
  isKeyVerified?: boolean;
  onVerifyKey?: (key: string) => Promise<{ valid: boolean; error?: string }>;
  defaultOpened?: boolean;
  hasStartedQuestions?: boolean;
  onNext: () => void;
  onOpenEnvelope?: () => void;
}

export default function IntroScreen({
  sessionId = '',
  title,
  text,
  senderName = 'Bagus',
  recipientName = 'Sondang',
  singleSubmission = false,
  isAlreadyAnswered = false,
  endingResponse = '',
  requiresAccessKey = false,
  isKeyVerified = false,
  onVerifyKey,
  defaultOpened = false,
  hasStartedQuestions = false,
  onNext,
  onOpenEnvelope,
}: IntroScreenProps) {
  const [isOpened, setIsOpened] = useState(defaultOpened);
  const [isAnimating, setIsAnimating] = useState(false);
  const [accessKeyInput, setAccessKeyInput] = useState('');
  const [showAccessKey, setShowAccessKey] = useState(false);
  const [keyError, setKeyError] = useState('');
  const [isVerifyingKey, setIsVerifyingKey] = useState(false);

  const handleStartClick = async () => {
    if (requiresAccessKey && !isKeyVerified && onVerifyKey) {
      const trimmed = accessKeyInput.trim();
      if (!trimmed) {
        setKeyError('Masukkan kunci akses dulu yaa sebelum memulai.');
        return;
      }
      setIsVerifyingKey(true);
      setKeyError('');
      try {
        const res = await onVerifyKey(trimmed);
        if (!res.valid) {
          setKeyError(res.error || 'Kunci akses salah. Periksa kembali ketikanmu yaa.');
          return;
        }
        onNext();
      } catch {
        setKeyError('Gagal memeriksa kunci akses. Coba lagi yaa.');
      } finally {
        setIsVerifyingKey(false);
      }
      return;
    }

    onNext();
  };

  const handleOpen = () => {
    // 1. Putar musik langsung di dalam event klik ini agar browser langsung mengizinkan audio
    if (onOpenEnvelope) {
      onOpenEnvelope();
    }

    // 2. Jalankan animasi pembukaan amplop
    setIsAnimating(true);
    setTimeout(() => {
      setIsOpened(true);
      setIsAnimating(false);
    }, 400);
  };

  // =========================================================================
  // TAMPILAN 1: AMPLOP SURAT CINTA MINIMALIS DARI BAGUS UNTUK SONDANG
  // =========================================================================
  if (!isOpened) {
    return (
      <div className="w-full max-w-md mx-auto px-4 py-6 sm:py-8 animate-soft-float">
        <div
          onClick={handleOpen}
          role="button"
          tabIndex={0}
          onKeyDown={(e) => {
            if (e.key === 'Enter' || e.key === ' ') handleOpen();
          }}
          className={`relative w-full min-h-[280px] sm:min-h-[310px] rounded-3xl bg-gradient-to-b from-[#fffbf5] via-[#fff5f6] to-[#fde8ec] border-2 border-rose-200/90 shadow-2xl p-5 sm:p-6 pb-6 flex flex-col justify-between items-center text-center overflow-hidden cursor-pointer group transition-all duration-500 hover:shadow-rose-500/30 hover:border-rose-300 hover:scale-[1.02] active:scale-[0.98] ${
            isAnimating ? 'scale-105 rotate-1 opacity-90' : ''
          }`}
        >
          {/* Efek pendaran cahaya lembut di belakang */}
          <div className="absolute -top-12 -left-12 w-32 h-32 bg-rose-300/30 rounded-full blur-2xl pointer-events-none" />
          <div className="absolute -bottom-12 -right-12 w-32 h-32 bg-pink-300/30 rounded-full blur-2xl pointer-events-none" />

          {/* Lipatan Segitiga Amplop Bagian Atas (SVG Envelope Flap) */}
          <div className="absolute top-0 inset-x-0 h-1/2 overflow-hidden pointer-events-none">
            <svg
              viewBox="0 0 400 200"
              preserveAspectRatio="none"
              className="w-full h-full drop-shadow-md"
            >
              {/* Segitiga penutup amplop */}
              <polygon
                points="0,0 400,0 200,160"
                fill="#fff1f3"
                stroke="#fecdd3"
                strokeWidth="2"
              />
              {/* Gradien bayangan lipatan kiri & kanan */}
              <polygon
                points="0,0 200,160 0,200"
                fill="#fde2e7"
                opacity="0.4"
              />
              <polygon
                points="400,0 400,200 200,160"
                fill="#fde2e7"
                opacity="0.4"
              />
            </svg>
          </div>

          {/* Segel Lilin Romantis dengan Hati Berdenyut */}
          <div className="relative z-10 mt-10 sm:mt-12 mb-3">
            <div className="w-14 h-14 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-rose-700 via-rose-600 to-rose-800 p-1 shadow-xl shadow-rose-900/35 flex items-center justify-center animate-heart-pulse group-hover:scale-110 transition-transform duration-300">
              <div className="w-full h-full rounded-full border-2 border-amber-200/50 flex items-center justify-center bg-rose-600 shadow-inner">
                <Heart className="w-7 h-7 sm:w-8 sm:h-8 fill-amber-200 text-amber-200 drop-shadow-md" />
              </div>
            </div>
          </div>

          {/* Tulisan Minimalis Elegan: "Dari {senderName} untuk {recipientName}" */}
          <div className="relative z-10 mb-2 px-2 flex flex-col items-center">
            <h1 className="font-serif italic text-xl sm:text-2xl md:text-3xl text-rose-950 font-bold tracking-tight drop-shadow-sm leading-snug">
              Dari {senderName || 'Bagus'} untuk {recipientName || 'Sondang'}
            </h1>
            <p className="text-xs sm:text-sm text-rose-500 font-sans tracking-wider uppercase mt-2 flex items-center justify-center gap-1.5 opacity-90 group-hover:opacity-100 transition-opacity">
              <span>Ketuk untuk membuka</span>
              <span className="text-sm">💌</span>
            </p>
          </div>
        </div>
      </div>
    );
  }

  // =========================================================================
  // TAMPILAN 2: SURAT TERBUKA (ISI PESAN DENGAN MUSIK LATAR)
  // =========================================================================
  return (
    <div className="w-full max-w-xl mx-auto px-0 sm:px-4 py-2 sm:py-4 animate-soft-float">
      <div className="glass-card rounded-3xl p-5 sm:p-8 md:p-10 text-center relative overflow-hidden shadow-2xl transition-all duration-500">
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
        <div className="relative my-6 px-4 py-6 sm:px-6 sm:py-8 rounded-2xl bg-white/85 border border-rose-100 shadow-inner">
          <p className="text-rose-950/90 text-base sm:text-lg leading-relaxed whitespace-pre-line text-left font-serif">
            {text}
          </p>
          <div className="mt-4 flex items-center justify-end gap-1.5 text-xs text-rose-400 font-sans italic">
            <span>Ditulis setulus hati</span>
            <Heart className="w-3.5 h-3.5 fill-rose-400 text-rose-400 inline" />
          </div>
        </div>

        {isAlreadyAnswered ? (
          <div className="mt-6 space-y-4">
            {endingResponse && (
              <div className="p-5 sm:p-6 rounded-2xl bg-rose-50/95 border border-rose-200/90 text-center shadow-sm">
                <p className="text-[11px] uppercase tracking-wider font-bold text-rose-500 mb-2">
                  Pesan Penutup Untukmu ❤️
                </p>
                <p className="text-rose-950 text-sm sm:text-base font-serif italic leading-relaxed whitespace-pre-line">
                  &ldquo;{endingResponse}&rdquo;
                </p>
              </div>
            )}

            <div className="p-4 sm:p-5 rounded-2xl bg-white/80 border border-rose-200/80 flex flex-col items-center justify-center gap-2 text-center shadow-xs">
              <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-emerald-100/90 border border-emerald-200 text-emerald-800 text-xs sm:text-sm font-bold shadow-xs">
                <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
                <span>Sudah Dijawab ❤️</span>
              </div>
              <p className="text-xs sm:text-sm text-rose-800/85 font-sans leading-relaxed max-w-sm mt-1">
                Pertanyaan pada surat ini sudah dijawab. Kamu tetap bisa membuka dan membaca surat ini kapan saja. ✨
              </p>
            </div>

            {requiresAccessKey && sessionId && (
              <ProtectedAnswersViewer sessionId={sessionId} />
            )}
          </div>
        ) : (
          <>
            {/* Peringatan Pengisian Sekali Saja (Anti-Asal Isi) */}
            {singleSubmission && (
              <div className="my-5 p-4 sm:p-5 rounded-2xl bg-amber-50/95 border-2 border-amber-200/90 text-left shadow-sm flex items-start gap-3">
                <div className="p-2 rounded-xl bg-amber-100 text-amber-800 shrink-0 mt-0.5">
                  <ShieldAlert className="w-5 h-5 text-amber-700" />
                </div>
                <div className="text-xs sm:text-sm text-amber-950 leading-relaxed font-sans">
                  <p className="font-bold text-amber-900 text-sm flex items-center gap-1.5 mb-1">
                    <span>Catatan Penting: Hanya Bisa Diisi 1 Kali Saja</span>
                    <span>⚠️</span>
                  </p>
                  <p className="text-amber-900/90">
                    Pertanyaan di dalam surat ini <strong>hanya bisa dijawab 1 kali</strong> dan jawabanmu akan langsung terkirim ke {senderName || 'Bagus'}. Mohon diisi sendiri dengan jujur dari hati kamu yaa, jangan sampai asal dijawab atau diisikan oleh orang lain. ❤️
                  </p>
                  <div className="mt-2.5 pt-2 border-t border-amber-200/60 text-[11px] sm:text-xs text-amber-800/90 flex items-center gap-1.5">
                    <RotateCcw className="w-3.5 h-3.5 text-amber-700 shrink-0" />
                    <span>Jika belum selesai membaca atau terlanjur tertekan lanjut, kamu bisa me-refresh halaman kapan saja untuk membaca ulang dari awal.</span>
                  </div>
                </div>
              </div>
            )}

            {/* Action Button: Input Kunci Akses (opsional) + Lanjut ke pertanyaan */}
            <div className="mt-8 flex flex-col items-center">
              {requiresAccessKey && !isKeyVerified && (
                <div className="w-full max-w-sm mb-4 text-left">
                  <label
                    htmlFor="session-access-key"
                    className="flex items-center gap-1.5 text-xs font-bold text-rose-800 mb-1.5 px-1"
                  >
                    <KeyRound className="w-3.5 h-3.5 text-rose-500 shrink-0" />
                    <span>Masukkan Kunci Akses</span>
                  </label>
                  <div className="relative">
                    <input
                      id="session-access-key"
                      type={showAccessKey ? 'text' : 'password'}
                      value={accessKeyInput}
                      onChange={(e) => {
                        setAccessKeyInput(e.target.value);
                        if (keyError) setKeyError('');
                      }}
                      onKeyDown={(e) => {
                        if (e.key === 'Enter') {
                          e.preventDefault();
                          handleStartClick();
                        }
                      }}
                      placeholder="Ketik kunci akses di sini..."
                      autoComplete="off"
                      autoCorrect="off"
                      autoCapitalize="off"
                      spellCheck={false}
                      disabled={isVerifyingKey}
                      className={`w-full pl-4 pr-11 py-3 rounded-2xl bg-white/95 border-2 text-rose-950 placeholder:text-rose-300 text-sm sm:text-base font-medium tracking-wide focus:outline-none focus:ring-2 transition-all shadow-inner ${
                        keyError
                          ? 'border-red-400 focus:border-red-500 focus:ring-red-200'
                          : 'border-rose-200 focus:border-rose-400 focus:ring-rose-200'
                      }`}
                    />
                    <button
                      type="button"
                      onClick={() => setShowAccessKey((prev) => !prev)}
                      disabled={isVerifyingKey}
                      aria-label={showAccessKey ? 'Sembunyikan kunci akses' : 'Tampilkan kunci akses'}
                      className="absolute right-3 top-1/2 -translate-y-1/2 p-1 rounded-lg text-rose-400 hover:text-rose-600 focus:outline-none transition-colors cursor-pointer"
                    >
                      {showAccessKey ? (
                        <EyeOff className="w-4 h-4 sm:w-5 sm:h-5" />
                      ) : (
                        <Eye className="w-4 h-4 sm:w-5 sm:h-5" />
                      )}
                    </button>
                  </div>
                  {keyError && (
                    <p className="mt-1.5 px-1 text-xs font-semibold text-red-600 flex items-center gap-1">
                      <AlertCircle className="w-3.5 h-3.5 shrink-0" />
                      <span>{keyError}</span>
                    </p>
                  )}
                </div>
              )}

              <button
                type="button"
                onClick={handleStartClick}
                disabled={isVerifyingKey}
                className={`group relative inline-flex items-center justify-center gap-3 px-8 py-4 w-full sm:w-auto min-w-[220px] rounded-2xl text-white font-semibold text-base sm:text-lg shadow-xl transition-all duration-300 ${
                  isVerifyingKey
                    ? 'bg-rose-300 cursor-not-allowed'
                    : 'bg-gradient-to-r from-rose-600 via-rose-500 to-pink-500 shadow-rose-500/30 hover:shadow-rose-500/50 hover:scale-[1.02] active:scale-[0.98] cursor-pointer'
                }`}
              >
                {isVerifyingKey ? (
                  <>
                    <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin" />
                    <span>Memeriksa Kunci...</span>
                  </>
                ) : (
                  <>
                    <span>{hasStartedQuestions ? 'Lanjut Menjawab Pertanyaan' : 'Mulai Pertanyaan'}</span>
                    <ArrowRight className="w-5 h-5 transition-transform duration-300 group-hover:translate-x-1" />
                  </>
                )}
              </button>
              <p className="text-xs text-rose-400/80 mt-3 flex items-center gap-1">
                <Heart className="w-3 h-3 fill-rose-300 text-rose-300" />
                <span>Jawab dengan jujur dari hati kamu yaa</span>
              </p>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
