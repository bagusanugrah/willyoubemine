'use client';

import React, { useState } from 'react';
import { Question, QuestionOption } from '@/lib/types';
import {
  Heart,
  CheckCircle2,
  Send,
  Sparkles,
  AlertCircle,
  ShieldAlert,
  MailOpen,
  RotateCcw,
} from 'lucide-react';

interface QuestionScreenProps {
  question: Question;
  currentIndex: number;
  totalQuestions?: number;
  isSubmitting?: boolean;
  singleSubmission?: boolean;
  onBackToIntro?: () => void;
  onSubmit: (answerData: {
    answer: string;
    nextAction: 'question' | 'ending';
    targetQuestionId?: string | null;
    endingText?: string | null;
  }) => void;
}

export default function QuestionScreen({
  question,
  currentIndex,
  totalQuestions,
  isSubmitting = false,
  singleSubmission = false,
  onBackToIntro,
  onSubmit,
}: QuestionScreenProps) {
  const [selectedOptionId, setSelectedOptionId] = useState<string>('');
  const [textAnswer, setTextAnswer] = useState<string>('');
  const [errorMsg, setErrorMsg] = useState<string>('');

  const isChoice = question.type === 'choice';

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg('');

    if (isChoice) {
      if (!selectedOptionId) {
        setErrorMsg('Pilih salah satu jawaban dulu yaa manis ❤️');
        return;
      }

      const chosenOption = (question.options || []).find(
        (opt) => opt.id === selectedOptionId
      );

      if (!chosenOption) {
        setErrorMsg('Jawaban tidak valid.');
        return;
      }

      onSubmit({
        answer: chosenOption.text,
        nextAction: chosenOption.next_action || 'ending',
        targetQuestionId: chosenOption.target_question_id || null,
        endingText: chosenOption.ending_text || null,
      });
    } else {
      if (!textAnswer.trim()) {
        setErrorMsg('Tolong tuliskan jawabanmu dulu yaa 🥺');
        return;
      }

      onSubmit({
        answer: textAnswer.trim(),
        nextAction: question.next_action || 'ending',
        targetQuestionId: question.target_question_id || null,
        endingText: question.ending_text || null,
      });
    }
  };

  return (
    <div className="w-full max-w-xl mx-auto px-0 sm:px-4 py-2 sm:py-4">
      <div className="glass-card rounded-3xl p-5 sm:p-8 md:p-10 relative overflow-hidden shadow-2xl transition-all duration-300">
        {/* Tombol Kembali Baca Teks Surat & Info Refresh Halaman */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 mb-5 pb-4 border-b border-rose-100/80">
          {onBackToIntro ? (
            <button
              type="button"
              onClick={onBackToIntro}
              className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-xl bg-rose-50 hover:bg-rose-100/80 text-rose-800 hover:text-rose-950 border border-rose-200 text-xs font-semibold shadow-sm transition-all duration-200 hover:scale-[1.02] active:scale-[0.98] cursor-pointer w-fit"
            >
              <MailOpen className="w-4 h-4 text-rose-600 shrink-0" />
              <span>Kembali Baca Teks Surat 💌</span>
            </button>
          ) : (
            <div />
          )}

          <div className="flex items-center gap-1.5 text-[11px] text-rose-400 font-sans italic">
            <RotateCcw className="w-3.5 h-3.5 text-rose-400 shrink-0" />
            <span>Refresh halaman untuk baca ulang dari awal</span>
          </div>
        </div>

        {/* Top Badges: Step Indicator & Heart Accent */}
        <div className="flex items-center justify-between gap-2 mb-5">
          <div className="flex flex-wrap items-center gap-2">
            <div className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-rose-100/80 border border-rose-200 text-rose-700 text-[11px] sm:text-xs font-semibold tracking-wide uppercase whitespace-nowrap">
              <Sparkles className="w-3.5 h-3.5 text-rose-500 shrink-0" />
              <span>Pertanyaan #{currentIndex}</span>
            </div>

            {singleSubmission && (
              <div className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-amber-50 border border-amber-200 text-amber-900 text-[11px] font-semibold whitespace-nowrap">
                <ShieldAlert className="w-3.5 h-3.5 text-amber-600 shrink-0" />
                <span>Hanya 1x Isi</span>
              </div>
            )}
          </div>

          <div className="flex items-center text-rose-400 shrink-0">
            <Heart className="w-4 h-4 fill-rose-500 text-rose-500 animate-heart-pulse" />
          </div>
        </div>

        {/* Question Text */}
        <div className="mb-8">
          <h2 className="text-xl sm:text-2xl font-bold text-rose-950 leading-relaxed text-left">
            {question.question_text}
          </h2>
          <div className="h-1 w-14 bg-gradient-to-r from-rose-500 to-pink-300 rounded-full mt-3" />
        </div>

        {/* Form Body */}
        <form onSubmit={handleSubmit} className="space-y-4">
          {/* Multiple Choice Mode */}
          {isChoice && (
            <div className="space-y-3">
              {(question.options || []).map((option: QuestionOption, index: number) => {
                const isSelected = selectedOptionId === option.id;
                return (
                  <button
                    key={option.id || index}
                    type="button"
                    onClick={() => {
                      setSelectedOptionId(option.id);
                      setErrorMsg('');
                    }}
                    className={`w-full text-left p-4 sm:p-5 rounded-2xl transition-all duration-200 border flex items-center justify-between gap-3 group cursor-pointer ${
                      isSelected
                        ? 'bg-rose-500 text-white border-rose-600 shadow-lg shadow-rose-500/30 scale-[1.01]'
                        : 'bg-white/80 text-rose-950 border-rose-100 hover:border-rose-300 hover:bg-rose-50/50'
                    }`}
                  >
                    <div className="flex items-center gap-3">
                      <span
                        className={`flex items-center justify-center w-7 h-7 rounded-full text-xs font-bold transition-colors ${
                          isSelected
                            ? 'bg-white text-rose-600 shadow-sm'
                            : 'bg-rose-100 text-rose-700 group-hover:bg-rose-200'
                        }`}
                      >
                        {String.fromCharCode(65 + index)}
                      </span>
                      <span className="font-medium text-sm sm:text-base leading-snug">
                        {option.text}
                      </span>
                    </div>

                    <div className="flex-shrink-0">
                      {isSelected ? (
                        <CheckCircle2 className="w-5 h-5 text-white" />
                      ) : (
                        <div className="w-5 h-5 rounded-full border-2 border-rose-200 group-hover:border-rose-400" />
                      )}
                    </div>
                  </button>
                );
              })}
            </div>
          )}

          {/* Text Input Mode */}
          {!isChoice && (
            <div className="space-y-2">
              <label className="block text-xs font-medium text-rose-700 text-left">
                Ketik jawabanmu di bawah ini:
              </label>
              <textarea
                value={textAnswer}
                onChange={(e) => {
                  setTextAnswer(e.target.value);
                  setErrorMsg('');
                }}
                rows={4}
                placeholder="Tulis apa aja yang ada di hatimu... Jujur aja yaa :)"
                className="w-full p-4 rounded-2xl glass-input text-rose-950 placeholder-rose-300 text-sm sm:text-base resize-none focus:ring-2 focus:ring-rose-400"
              />
              <div className="flex justify-between items-center text-xs text-rose-400 px-1">
                <span>Jawabanmu tersampaikan dengan aman</span>
                <span>{textAnswer.length} karakter</span>
              </div>
            </div>
          )}

          {/* Error Message */}
          {errorMsg && (
            <div className="flex items-center gap-2 p-3 rounded-xl bg-rose-100/90 border border-rose-300 text-rose-800 text-xs sm:text-sm animate-fade-in">
              <AlertCircle className="w-4 h-4 text-rose-600 flex-shrink-0" />
              <span>{errorMsg}</span>
            </div>
          )}

          {/* Always Available Submit Button */}
          <div className="pt-4">
            <button
              type="submit"
              disabled={isSubmitting}
              className={`w-full py-4 px-6 rounded-2xl font-semibold text-base sm:text-lg flex items-center justify-center gap-2.5 transition-all duration-300 shadow-xl ${
                isSubmitting
                  ? 'bg-rose-300 text-white cursor-not-allowed'
                  : 'bg-gradient-to-r from-rose-600 via-rose-500 to-pink-500 text-white shadow-rose-500/30 hover:shadow-rose-500/50 hover:scale-[1.02] active:scale-[0.98]'
              }`}
            >
              {isSubmitting ? (
                <>
                  <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin" />
                  <span>Menyimpan & Mengirim...</span>
                </>
              ) : (
                <>
                  <span>Kirim Jawaban & Lanjut</span>
                  <Send className="w-4 h-4 sm:w-5 sm:h-5" />
                </>
              )}
            </button>
            {singleSubmission ? (
              <p className="text-center text-[11px] sm:text-xs text-amber-700/90 mt-2.5 font-medium leading-relaxed">
                ⚠️ Hanya bisa diisi 1 kali &amp; langsung terkirim. Pastikan ini murni jawabanmu yaa ❤️
              </p>
            ) : (
              <p className="text-center text-xs text-rose-400 mt-2">
                Jawabanmu akan langsung dikirim ke WhatsApp ❤️
              </p>
            )}
          </div>
        </form>
      </div>
    </div>
  );
}
