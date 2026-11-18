'use client';

import React, { useEffect, useState } from 'react';
import { AnswerItem } from '@/lib/types';
import { KeyRound, Lock, LockOpen, AlertCircle, Eye, EyeOff } from 'lucide-react';

interface ProtectedAnswersViewerProps {
  sessionId: string;
}

export default function ProtectedAnswersViewer({
  sessionId,
}: ProtectedAnswersViewerProps) {
  const [isPromptOpen, setIsPromptOpen] = useState(false);
  const [keyInput, setKeyInput] = useState('');
  const [showKey, setShowKey] = useState(false);
  const [errorMsg, setErrorMsg] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [unlockedAnswers, setUnlockedAnswers] = useState<AnswerItem[] | null>(null);
  const [unlockedEndingText, setUnlockedEndingText] = useState<string>('');

  // Otomatis kunci ulang setiap kali berganti surat/sesi
  useEffect(() => {
    setIsPromptOpen(false);
    setKeyInput('');
    setShowKey(false);
    setErrorMsg('');
    setIsLoading(false);
    setUnlockedAnswers(null);
    setUnlockedEndingText('');
  }, [sessionId]);

  const handleUnlock = async (e?: React.FormEvent) => {
    if (e) e.preventDefault();
    const trimmed = keyInput.trim();
    if (!trimmed) {
      setErrorMsg('Masukkan kunci akses terlebih dahulu yaa.');
      return;
    }

    setIsLoading(true);
    setErrorMsg('');

    try {
      const res = await fetch('/api/session-answers', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          session_id: sessionId,
          access_key: trimmed,
        }),
      });
      const data = await res.json();

      if (res.ok && data.valid) {
        setUnlockedAnswers(Array.isArray(data.answers) ? data.answers : []);
        setUnlockedEndingText(
          typeof data.final_ending_text === 'string' ? data.final_ending_text : ''
        );
        setKeyInput('');
        setShowKey(false);
        setIsPromptOpen(false);
      } else {
        setErrorMsg(data.error || 'Kunci akses salah. Periksa kembali ketikanmu yaa.');
      }
    } catch {
      setErrorMsg('Gagal menghubungi server. Coba lagi yaa.');
    } finally {
      setIsLoading(false);
    }
  };

  const handleLockAgain = () => {
    setUnlockedAnswers(null);
    setUnlockedEndingText('');
    setIsPromptOpen(false);
    setKeyInput('');
    setShowKey(false);
    setErrorMsg('');
  };

  // =========================================================================
  // STATE 3: JAWABAN & RESPON SUDAH TERBUKA
  // =========================================================================
  if (unlockedAnswers !== null) {
    return (
      <div className="mt-4 rounded-2xl bg-white/95 border border-rose-200 p-4 sm:p-5 text-left shadow-sm">
        <div className="flex items-center justify-between gap-2 pb-3 mb-3 border-b border-rose-100">
          <div className="flex items-center gap-1.5 text-xs sm:text-sm font-bold text-rose-800">
            <LockOpen className="w-4 h-4 text-emerald-600 shrink-0" />
            <span>Jawaban &amp; Respon di Surat Ini</span>
          </div>
          <button
            type="button"
            onClick={handleLockAgain}
            className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-rose-50 hover:bg-rose-100 text-rose-700 text-xs font-semibold transition-colors cursor-pointer"
          >
            <EyeOff className="w-3.5 h-3.5" />
            <span>Sembunyikan</span>
          </button>
        </div>

        {unlockedAnswers.length === 0 ? (
          <p className="text-xs text-rose-500 italic text-center py-2">
            Belum ada rincian jawaban tersimpan.
          </p>
        ) : (
          <div className="space-y-3">
            {unlockedAnswers.map((ans, idx) => (
              <div
                key={`${ans.question_id}-${idx}`}
                className="pb-3 last:pb-0 border-b last:border-b-0 border-rose-100"
              >
                <p className="text-xs font-semibold text-rose-500 mb-1">
                  {ans.question_text}
                </p>
                <p className="text-sm font-bold text-rose-950 whitespace-pre-line">
                  {ans.answer}
                </p>
              </div>
            ))}
          </div>
        )}

        {unlockedEndingText && (
          <div className="mt-4 pt-4 border-t border-rose-100">
            <div className="p-4 sm:p-5 rounded-xl bg-rose-50/95 border border-rose-200/80 text-center">
              <p className="text-[11px] uppercase tracking-wider font-bold text-rose-500 mb-1.5">
                Pesan Penutup Untukmu ❤️
              </p>
              <p className="text-rose-950 text-sm sm:text-base font-serif italic leading-relaxed whitespace-pre-line">
                &ldquo;{unlockedEndingText}&rdquo;
              </p>
            </div>
          </div>
        )}
      </div>
    );
  }

  // =========================================================================
  // STATE 2: FORM INPUT KUNCI AKSES
  // =========================================================================
  if (isPromptOpen) {
    return (
      <form
        onSubmit={handleUnlock}
        className="mt-4 p-4 rounded-2xl bg-white/90 border border-rose-200/90 text-left shadow-sm"
      >
        <div className="flex items-center justify-between gap-2 mb-2">
          <label
            htmlFor={`unlock-key-${sessionId}`}
            className="flex items-center gap-1.5 text-xs font-bold text-rose-800"
          >
            <KeyRound className="w-3.5 h-3.5 text-rose-500 shrink-0" />
            <span>Masukkan Kunci Akses untuk Melihat Jawaban &amp; Respon</span>
          </label>
          <button
            type="button"
            onClick={() => {
              setIsPromptOpen(false);
              setErrorMsg('');
              setKeyInput('');
              setShowKey(false);
            }}
            className="text-xs text-rose-400 hover:text-rose-700 font-medium cursor-pointer"
          >
            Batal
          </button>
        </div>

        <div className="flex flex-col sm:flex-row gap-2">
          <div className="relative flex-1">
            <input
              id={`unlock-key-${sessionId}`}
              type={showKey ? 'text' : 'password'}
              value={keyInput}
              onChange={(e) => {
                setKeyInput(e.target.value);
                if (errorMsg) setErrorMsg('');
              }}
              placeholder="Ketik kunci akses..."
              autoComplete="off"
              autoCorrect="off"
              autoCapitalize="off"
              spellCheck={false}
              disabled={isLoading}
              className={`w-full pl-3.5 pr-10 py-2.5 rounded-xl bg-white border text-rose-950 placeholder:text-rose-300 text-sm font-medium focus:outline-none focus:ring-2 transition-all ${
                errorMsg
                  ? 'border-red-400 focus:border-red-500 focus:ring-red-200'
                  : 'border-rose-200 focus:border-rose-400 focus:ring-rose-200'
              }`}
            />
            <button
              type="button"
              onClick={() => setShowKey((prev) => !prev)}
              disabled={isLoading}
              aria-label={showKey ? 'Sembunyikan kunci akses' : 'Tampilkan kunci akses'}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 p-1 rounded-lg text-rose-400 hover:text-rose-600 focus:outline-none transition-colors cursor-pointer"
            >
              {showKey ? (
                <EyeOff className="w-4 h-4" />
              ) : (
                <Eye className="w-4 h-4" />
              )}
            </button>
          </div>
          <button
            type="submit"
            disabled={isLoading}
            className={`px-4 py-2.5 rounded-xl text-white text-xs sm:text-sm font-semibold inline-flex items-center justify-center gap-1.5 transition-all shrink-0 ${
              isLoading
                ? 'bg-rose-300 cursor-not-allowed'
                : 'bg-rose-600 hover:bg-rose-700 active:scale-95 cursor-pointer'
            }`}
          >
            {isLoading ? (
              <>
                <div className="w-3.5 h-3.5 border-2 border-white border-t-transparent rounded-full animate-spin" />
                <span>Membuka...</span>
              </>
            ) : (
              <>
                <LockOpen className="w-3.5 h-3.5" />
                <span>Buka</span>
              </>
            )}
          </button>
        </div>

        {errorMsg && (
          <p className="mt-2 text-xs font-semibold text-red-600 flex items-center gap-1">
            <AlertCircle className="w-3.5 h-3.5 shrink-0" />
            <span>{errorMsg}</span>
          </p>
        )}
      </form>
    );
  }

  // =========================================================================
  // STATE 1: TOMBOL TERKUNCI (DEFAULT)
  // =========================================================================
  return (
    <div className="mt-4 flex justify-center">
      <button
        type="button"
        onClick={() => setIsPromptOpen(true)}
        className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-white/90 hover:bg-rose-50 text-rose-700 hover:text-rose-900 border border-rose-200 text-xs sm:text-sm font-semibold shadow-xs transition-all duration-200 hover:scale-[1.02] active:scale-[0.98] cursor-pointer"
      >
        <Lock className="w-3.5 h-3.5 text-rose-500 shrink-0" />
        <span>Lihat Jawaban &amp; Respon</span>
      </button>
    </div>
  );
}
