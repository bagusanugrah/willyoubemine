'use client';

import React, { useEffect, useState } from 'react';
import { HistoryLetter } from '@/lib/types';
import {
  X,
  BookHeart,
  Heart,
  MailOpen,
  ArrowLeft,
  Calendar,
  CheckCircle2,
  ChevronDown,
  ChevronUp,
  Sparkles,
} from 'lucide-react';

interface LetterHistoryModalProps {
  isOpen: boolean;
  history: HistoryLetter[];
  onClose: () => void;
}

function formatIndonesianDate(isoString?: string): string {
  if (!isoString) return '';
  try {
    const date = new Date(isoString);
    if (isNaN(date.getTime())) return '';
    return new Intl.DateTimeFormat('id-ID', {
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    }).format(date);
  } catch {
    return '';
  }
}

export default function LetterHistoryModal({
  isOpen,
  history,
  onClose,
}: LetterHistoryModalProps) {
  const [selectedLetter, setSelectedLetter] = useState<HistoryLetter | null>(null);
  const [showAnswers, setShowAnswers] = useState<boolean>(false);

  // Jika hanya ada 1 surat di history, langsung buka surat tersebut saat modal dibuka
  useEffect(() => {
    if (isOpen) {
      if (history.length === 1) {
        setSelectedLetter(history[0]);
      } else {
        setSelectedLetter(null);
      }
      setShowAnswers(false);
    }
  }, [isOpen, history]);

  // Tutup modal saat tombol Escape ditekan
  useEffect(() => {
    if (!isOpen) return;
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [isOpen, onClose]);

  if (!isOpen || history.length === 0) return null;

  const handleSelectLetter = (letter: HistoryLetter) => {
    setSelectedLetter(letter);
    setShowAnswers(false);
  };

  const handleBackToList = () => {
    setSelectedLetter(null);
    setShowAnswers(false);
  };

  return (
    <div
      className="fixed inset-0 z-[60] bg-rose-950/45 backdrop-blur-md flex items-center justify-center p-3 sm:p-5"
      onClick={onClose}
      role="dialog"
      aria-modal="true"
      aria-label="Riwayat Surat Sebelumnya"
    >
      <div
        className="w-full max-w-xl max-h-[86vh] rounded-3xl bg-gradient-to-b from-[#fffbf7] via-[#fff5f6] to-[#fdeef2] border-2 border-rose-200/90 shadow-2xl flex flex-col overflow-hidden"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Header Sticky */}
        <div className="px-5 py-4 border-b border-rose-200/70 bg-white/85 backdrop-blur-sm flex items-center justify-between gap-3 shrink-0">
          <div className="flex items-center gap-2.5 min-w-0">
            {selectedLetter && history.length > 1 ? (
              <button
                type="button"
                onClick={handleBackToList}
                className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-xl bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 text-xs font-semibold transition-colors cursor-pointer shrink-0"
              >
                <ArrowLeft className="w-3.5 h-3.5" />
                <span>Daftar</span>
              </button>
            ) : (
              <div className="w-9 h-9 rounded-full bg-rose-100 border border-rose-200 flex items-center justify-center shrink-0">
                <BookHeart className="w-4 h-4 text-rose-600" />
              </div>
            )}

            <div className="min-w-0">
              <h2 className="text-sm sm:text-base font-extrabold text-rose-950 truncate">
                {selectedLetter ? selectedLetter.name : 'Riwayat Surat Sebelumnya'}
              </h2>
              <p className="text-[11px] text-rose-500 truncate">
                {selectedLetter
                  ? formatIndonesianDate(selectedLetter.answered_at) || 'Kenangan Surat ❤️'
                  : `${history.length} surat kenangan yang sudah dijawab ❤️`}
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={onClose}
            aria-label="Tutup riwayat surat"
            className="w-8 h-8 rounded-full bg-rose-50 hover:bg-rose-100 text-rose-600 flex items-center justify-center transition-colors cursor-pointer shrink-0"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        {/* Body Scrollable */}
        <div className="overflow-y-auto p-5 sm:p-6 space-y-4">
          {!selectedLetter ? (
            // =================================================================
            // DAFTAR SURAT SEBELUMNYA
            // =================================================================
            <div className="space-y-3">
              {history.map((letter) => {
                const dateLabel = formatIndonesianDate(letter.answered_at);
                return (
                  <button
                    key={letter.id}
                    type="button"
                    onClick={() => handleSelectLetter(letter)}
                    className="w-full text-left p-4 sm:p-5 rounded-2xl bg-white/90 hover:bg-white border border-rose-200/80 hover:border-rose-300 shadow-sm hover:shadow-md transition-all duration-200 group cursor-pointer"
                  >
                    <div className="flex flex-wrap items-center justify-between gap-2 mb-2">
                      <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-rose-100/80 text-rose-800 text-xs font-bold">
                        <MailOpen className="w-3.5 h-3.5 text-rose-600" />
                        <span>{letter.name}</span>
                      </span>

                      {dateLabel && (
                        <span className="inline-flex items-center gap-1 text-[11px] text-rose-400 font-medium">
                          <Calendar className="w-3 h-3" />
                          <span>{dateLabel}</span>
                        </span>
                      )}
                    </div>

                    <h3 className="text-sm sm:text-base font-bold text-rose-950 mb-1.5 line-clamp-2 group-hover:text-rose-700 transition-colors">
                      {letter.intro_title || 'Surat Untukmu ❤️'}
                    </h3>

                    <p className="text-xs sm:text-sm text-rose-900/75 font-serif line-clamp-2 leading-relaxed">
                      {letter.intro_text}
                    </p>

                    <div className="mt-3 pt-2.5 border-t border-rose-100 flex items-center justify-between text-xs">
                      <span className="inline-flex items-center gap-1 text-emerald-700 font-semibold">
                        <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600" />
                        <span>Sudah Dijawab</span>
                      </span>
                      <span className="text-rose-600 font-semibold group-hover:translate-x-0.5 transition-transform">
                        Baca Surat ➔
                      </span>
                    </div>
                  </button>
                );
              })}
            </div>
          ) : (
            // =================================================================
            // DETAIL ISI SURAT KENANGAN
            // =================================================================
            <div className="text-center">
              {/* Top Icon & Badges */}
              <div className="inline-flex items-center justify-center mb-4">
                <div className="w-16 h-16 rounded-full bg-gradient-to-tr from-rose-500 to-pink-400 p-0.5 shadow-md shadow-rose-500/20">
                  <div className="w-full h-full rounded-full bg-white flex items-center justify-center">
                    <MailOpen className="w-7 h-7 text-rose-500" />
                  </div>
                </div>
              </div>

              <div className="flex flex-wrap items-center justify-center gap-2 mb-3">
                <span className="inline-flex items-center gap-1 px-3 py-1 rounded-full bg-rose-100/90 border border-rose-200 text-rose-800 text-xs font-bold">
                  <Sparkles className="w-3 h-3 text-rose-500" />
                  <span>{selectedLetter.name}</span>
                </span>
                <span className="inline-flex items-center gap-1 px-3 py-1 rounded-full bg-emerald-100/90 border border-emerald-200 text-emerald-800 text-xs font-bold">
                  <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600" />
                  <span>Sudah Dijawab ❤️</span>
                </span>
              </div>

              {/* Letter Title */}
              <h3 className="text-xl sm:text-2xl font-extrabold text-rose-900 mb-4 tracking-tight leading-snug">
                {selectedLetter.intro_title || 'Hai Kamu... ❤️'}
              </h3>

              {/* Full Letter Content */}
              <div className="my-4 px-4 py-5 sm:px-6 sm:py-6 rounded-2xl bg-white/95 border border-rose-100 shadow-inner text-left">
                <p className="text-rose-950/90 text-sm sm:text-base leading-relaxed whitespace-pre-line font-serif">
                  {selectedLetter.intro_text}
                </p>
                <div className="mt-4 flex items-center justify-end gap-1.5 text-xs text-rose-400 font-sans italic">
                  <span>Ditulis setulus hati</span>
                  <Heart className="w-3.5 h-3.5 fill-rose-400 text-rose-400 inline" />
                </div>
              </div>

              {/* Final Ending Message (jika ada) */}
              {selectedLetter.final_ending_text && (
                <div className="my-4 p-4 sm:p-5 rounded-2xl bg-rose-50/90 border border-rose-200/80 text-center shadow-xs">
                  <p className="text-[11px] uppercase tracking-wider font-bold text-rose-500 mb-1.5">
                    Pesan Penutup Untukmu
                  </p>
                  <p className="text-rose-950 text-sm sm:text-base font-serif italic leading-relaxed whitespace-pre-line">
                    &ldquo;{selectedLetter.final_ending_text}&rdquo;
                  </p>
                </div>
              )}

              {/* Collapsible: Jawaban yang pernah dipilih */}
              {selectedLetter.answers && selectedLetter.answers.length > 0 && (
                <div className="mt-4 text-left">
                  <button
                    type="button"
                    onClick={() => setShowAnswers((prev) => !prev)}
                    className="w-full px-4 py-2.5 rounded-xl bg-white/80 hover:bg-white border border-rose-200/80 text-rose-700 text-xs sm:text-sm font-semibold flex items-center justify-between transition-colors cursor-pointer"
                  >
                    <span>Lihat Jawabanmu di Surat Ini ({selectedLetter.answers.length})</span>
                    {showAnswers ? (
                      <ChevronUp className="w-4 h-4 text-rose-500" />
                    ) : (
                      <ChevronDown className="w-4 h-4 text-rose-500" />
                    )}
                  </button>

                  {showAnswers && (
                    <div className="mt-2.5 space-y-2.5 p-4 rounded-2xl bg-white/90 border border-rose-100">
                      {selectedLetter.answers.map((ans, idx) => (
                        <div
                          key={`${ans.question_id}-${idx}`}
                          className="pb-2.5 last:pb-0 border-b last:border-b-0 border-rose-100"
                        >
                          <p className="text-xs font-semibold text-rose-500 mb-1">
                            {ans.question_text}
                          </p>
                          <p className="text-sm font-bold text-rose-950">
                            {ans.answer}
                          </p>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
