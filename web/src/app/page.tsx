'use client';

import React, { useState, useEffect, useRef, Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import FloatingHearts from '@/components/FloatingHearts';
import AudioPlayer, { AudioPlayerRef } from '@/components/AudioPlayer';
import IntroScreen from '@/components/IntroScreen';
import QuestionScreen from '@/components/QuestionScreen';
import EndingScreen from '@/components/EndingScreen';
import LetterHistoryModal from '@/components/LetterHistoryModal';
import { AppSession, Question, AnswerItem, HistoryLetter } from '@/lib/types';
import { Heart, Sparkles, ExternalLink, BookHeart } from 'lucide-react';

function RomanticFlow() {
  const searchParams = useSearchParams();
  const requestedSessionId = searchParams.get('session') || searchParams.get('s') || '';

  const [session, setSession] = useState<AppSession | null>(null);
  const [questions, setQuestions] = useState<Question[]>([]);
  const [currentQuestion, setCurrentQuestion] = useState<Question | null>(null);
  const [answers, setAnswers] = useState<AnswerItem[]>([]);
  const [step, setStep] = useState<
    'loading' | 'intro' | 'question' | 'ending' | 'no_session'
  >('loading');
  const [finalEndingText, setFinalEndingText] = useState<string>('');
  const [isSubmitting, setIsSubmitting] = useState<boolean>(false);
  const [questionCount, setQuestionCount] = useState<number>(1);
  const [clientSessionId, setClientSessionId] = useState<string>('');
  const [isEnvelopeOpened, setIsEnvelopeOpened] = useState<boolean>(false);
  const [isAlreadyAnswered, setIsAlreadyAnswered] = useState<boolean>(false);
  const [answeredEndingText, setAnsweredEndingText] = useState<string>('');
  const [senderName, setSenderName] = useState<string>('Bagus');
  const [recipientName, setRecipientName] = useState<string>('Sondang');
  const [verifiedAccessKey, setVerifiedAccessKey] = useState<string>('');
  const verifiedAccessKeyRef = useRef<string>('');
  const [history, setHistory] = useState<HistoryLetter[]>([]);
  const [isHistoryOpen, setIsHistoryOpen] = useState<boolean>(false);
  const audioPlayerRef = useRef<AudioPlayerRef | null>(null);

  const handleOpenEnvelope = () => {
    audioPlayerRef.current?.playWithSound();
  };

  useEffect(() => {
    // 1. Client Session ID setup for anti-spam tracking
    let cid = localStorage.getItem('willyoubemine_client_id');
    if (!cid) {
      cid = 'client_' + Math.random().toString(36).substring(2, 12) + Date.now().toString(36);
      localStorage.setItem('willyoubemine_client_id', cid);
    }
    setClientSessionId(cid);

    // 2. Fetch active/requested session & its questions
    async function init() {
      try {
        const query = requestedSessionId ? `?session=${encodeURIComponent(requestedSessionId)}` : '';
        const res = await fetch(`/api/config${query}`, { cache: 'no-store' });
        const data = await res.json();

        const currentSession: AppSession = data.session;
        const currentQuestions: Question[] = data.questions || [];
        const historyLetters: HistoryLetter[] = Array.isArray(data.history) ? data.history : [];

        setHistory(historyLetters);
        setAnsweredEndingText(typeof data.answered_ending_text === 'string' ? data.answered_ending_text : '');
        if (typeof data.config?.sender_name === 'string' && data.config.sender_name.trim()) {
          setSenderName(data.config.sender_name.trim());
        }
        if (typeof data.config?.recipient_name === 'string' && data.config.recipient_name.trim()) {
          setRecipientName(data.config.recipient_name.trim());
        }

        if (!currentSession) {
          setStep('no_session');
          return;
        }

        setSession(currentSession);
        setQuestions(currentQuestions);

        // Cek status jawaban sesi:
        // Jika sesi belum dijawab (atau admin baru saja menghapus riwayat jawaban di admin app):
        // Bersihkan status tersimpan di localStorage agar user bisa mengisi ulang dari awal.
        const isSubmittedLocally =
          localStorage.getItem(`willyoubemine_submitted_${currentSession.id}`) === 'true';

        if (!currentSession.is_answered && !data.is_mock) {
          localStorage.removeItem(`willyoubemine_submitted_${currentSession.id}`);
          setIsAlreadyAnswered(false);
        } else if (
          !currentSession.allow_multiple_submissions &&
          (currentSession.is_answered || isSubmittedLocally)
        ) {
          // Untuk sesi sekali isi yang sudah dijawab:
          // Tetap tampilkan animasi surat awal & isi surat agar bisa dibaca & dipamerkan kapan saja,
          // tanpa tombol mulai pertanyaan maupun catatan penting (diganti keterangan sudah dijawab).
          setIsAlreadyAnswered(true);
        } else {
          setIsAlreadyAnswered(false);
        }

        // Determine starting question
        const firstQ =
          currentQuestions.find((q) => q.is_first) ||
          currentQuestions[0] ||
          null;

        setCurrentQuestion(firstQ);
        setStep('intro');
      } catch (err) {
        console.error('Failed to load session:', err);
        setStep('intro');
      }
    }

    init();
  }, [requestedSessionId]);

  const handleVerifyKey = async (inputKey: string): Promise<{ valid: boolean; error?: string }> => {
    if (!session) return { valid: false, error: 'Sesi tidak ditemukan.' };
    try {
      const res = await fetch('/api/verify-key', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          session_id: session.id,
          access_key: inputKey,
        }),
      });
      const data = await res.json();
      if (res.ok && data.valid) {
        verifiedAccessKeyRef.current = inputKey;
        setVerifiedAccessKey(inputKey);
        return { valid: true };
      }
      return { valid: false, error: data.error || 'Kunci akses salah. Periksa kembali ketikanmu yaa.' };
    } catch {
      return { valid: false, error: 'Gagal memeriksa kunci akses. Coba lagi yaa.' };
    }
  };

  const handleStartQuestions = () => {
    if (isAlreadyAnswered) return;
    if (session?.requires_access_key && !verifiedAccessKeyRef.current) return;
    if (!currentQuestion && questions.length > 0) {
      setCurrentQuestion(questions[0]);
    }
    if (questions.length === 0) {
      // If session has no questions yet, show ending directly
      setFinalEndingText(
        session?.default_ending_text || 'Terima kasih sudah membaca pesan ini dengan tulus ❤️'
      );
      setStep('ending');
      return;
    }
    setStep('question');
  };

  const handleQuestionSubmit = async (answerData: {
    answer: string;
    nextAction: 'question' | 'ending';
    targetQuestionId?: string | null;
    endingText?: string | null;
  }) => {
    if (!currentQuestion || !session) return;

    const newAnswer: AnswerItem = {
      question_id: currentQuestion.id,
      question_text: currentQuestion.question_text,
      answer: answerData.answer,
      answered_at: new Date().toISOString(),
    };

    const updatedAnswers = [...answers, newAnswer];
    setAnswers(updatedAnswers);

    // Branching logic:
    if (answerData.nextAction === 'question' && answerData.targetQuestionId) {
      const nextQ = questions.find((q) => q.id === answerData.targetQuestionId);
      if (nextQ) {
        setCurrentQuestion(nextQ);
        setQuestionCount((prev) => prev + 1);
        window.scrollTo({ top: 0, behavior: 'smooth' });
        return;
      }
    }

    // Reach ending:
    setIsSubmitting(true);
    const resolvedEnding =
      answerData.endingText ||
      currentQuestion.ending_text ||
      session.default_ending_text ||
      'Makasih udah mau mengisi pertanyaan ini dengan jujur yaa :)';

    setFinalEndingText(resolvedEnding);

    try {
      await fetch('/api/submit', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          session_id: session.id,
          client_session_id: clientSessionId,
          answers: updatedAnswers,
          final_ending_text: resolvedEnding,
          device_info: typeof navigator !== 'undefined' ? navigator.userAgent : 'web',
          access_key: verifiedAccessKeyRef.current || verifiedAccessKey || undefined,
        }),
      });

      // Mark this session as submitted in localStorage
      localStorage.setItem(`willyoubemine_submitted_${session.id}`, 'true');
    } catch (err) {
      console.error('Error submitting answers:', err);
    } finally {
      setIsSubmitting(false);
      setStep('ending');
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
  };

  return (
    <main className="relative min-h-screen flex flex-col justify-between items-center pt-16 pb-6 px-4 sm:pt-20 sm:pb-8 sm:px-6 md:px-8">
      {/* Floating Hearts Animation */}
      <FloatingHearts />

      {/* Music Player */}
      <AudioPlayer
        ref={audioPlayerRef}
        url={session?.sound_url}
        isReady={step !== 'loading' && step !== 'no_session'}
      />

      {/* Tombol Riwayat Surat Sebelumnya (hanya tampil jika ada sesi terdahulu yg sudah dijawab & belum dihapus) */}
      {history.length > 0 && step !== 'loading' && (
        <button
          type="button"
          onClick={() => setIsHistoryOpen(true)}
          className="fixed top-4 left-4 z-40 flex items-center gap-2 px-3 py-2 rounded-full glass-card bg-white/85 backdrop-blur-md border border-rose-200 text-rose-700 hover:bg-rose-50 hover:border-rose-300 shadow-md hover:scale-105 active:scale-95 transition-all duration-200 cursor-pointer"
          title="Baca surat-surat sebelumnya"
        >
          <BookHeart className="w-4 h-4 text-rose-500 shrink-0" />
          <span className="text-xs font-semibold hidden sm:inline">Riwayat Surat</span>
          <span className="text-xs font-semibold sm:hidden">Riwayat</span>
          <span className="inline-flex items-center justify-center min-w-[18px] h-[18px] px-1 rounded-full bg-rose-500 text-white text-[10px] font-bold">
            {history.length}
          </span>
        </button>
      )}

      {/* Modal Pembaca Riwayat Surat Sebelumnya */}
      <LetterHistoryModal
        isOpen={isHistoryOpen}
        history={history}
        onClose={() => setIsHistoryOpen(false)}
      />

      {/* Main Container */}
      <div className="w-full flex-1 flex items-center justify-center z-10 my-auto">
        {step === 'loading' && (
          <div className="flex flex-col items-center justify-center gap-4 text-center">
            <div className="w-16 h-16 rounded-full bg-rose-500/20 flex items-center justify-center animate-heart-pulse">
              <Heart className="w-8 h-8 fill-rose-500 text-rose-500" />
            </div>
            <p className="text-rose-900 font-medium text-sm sm:text-base animate-pulse">
              Mempersiapkan pesan spesial untukmu... ✨
            </p>
          </div>
        )}

        {step === 'no_session' && (
          <div className="glass-card rounded-3xl p-8 text-center max-w-md mx-auto shadow-2xl">
            <div className="w-16 h-16 rounded-full bg-rose-100 flex items-center justify-center mx-auto mb-4">
              <Sparkles className="w-8 h-8 text-rose-500" />
            </div>
            <h2 className="text-xl font-bold text-rose-950 mb-2">Tunggu Kejutan Berikutnya ❤️</h2>
            <p className="text-sm text-rose-800 leading-relaxed">
              Belum ada sesi pertanyaan yang sedang aktif saat ini. Tunggu kabar spesial dari dia yaa!
            </p>
          </div>
        )}

        {step === 'intro' && session && (
          <IntroScreen
            title={session.intro_title || 'Hai Kamu... ❤️'}
            text={session.intro_text || 'Ada sesuatu yang mau aku omongin dari hati ke hati...'}
            senderName={senderName}
            recipientName={recipientName}
            singleSubmission={!session.allow_multiple_submissions}
            isAlreadyAnswered={isAlreadyAnswered}
            endingResponse={answeredEndingText}
            requiresAccessKey={Boolean(session.requires_access_key)}
            isKeyVerified={Boolean(verifiedAccessKey)}
            onVerifyKey={handleVerifyKey}
            defaultOpened={isEnvelopeOpened}
            hasStartedQuestions={answers.length > 0}
            onNext={handleStartQuestions}
            onOpenEnvelope={() => {
              setIsEnvelopeOpened(true);
              handleOpenEnvelope();
            }}
          />
        )}

        {step === 'question' && currentQuestion && (
          <QuestionScreen
            question={currentQuestion}
            currentIndex={questionCount}
            isSubmitting={isSubmitting}
            singleSubmission={!session?.allow_multiple_submissions}
            onBackToIntro={() => setStep('intro')}
            onSubmit={handleQuestionSubmit}
          />
        )}

        {step === 'ending' && <EndingScreen endingText={finalEndingText} />}
      </div>

      {/* Footer with credit to GitHub repo */}
      <footer className="z-10 py-4 px-4 text-center text-xs text-rose-500 font-sans flex items-center justify-center">
        <a
          href="https://github.com/bagusanugrah/willyoubemine"
          target="_blank"
          rel="noopener noreferrer"
          className="inline-flex items-center gap-1.5 text-rose-600 hover:text-rose-900 font-semibold underline underline-offset-4 decoration-rose-300 hover:decoration-rose-600 transition-all hover:scale-105 active:scale-95"
          title="Lihat Source Code di GitHub"
        >
          <svg className="w-3.5 h-3.5 fill-current inline" viewBox="0 0 24 24">
            <path
              fillRule="evenodd"
              clipRule="evenodd"
              d="M12 2C6.477 2 2 6.484 2 12.017c0 4.425 2.865 8.18 6.839 9.504.5.092.682-.217.682-.483 0-.237-.008-.868-.013-1.703-2.782.605-3.369-1.343-3.369-1.343-.454-1.158-1.11-1.466-1.11-1.466-.908-.62.069-.608.069-.608 1.003.07 1.53 1.032 1.53 1.032.892 1.53 2.341 1.088 2.91.832.092-.647.35-1.088.636-1.338-2.22-.253-4.555-1.113-4.555-4.951 0-1.093.39-1.988 1.029-2.688-.103-.253-.446-1.272.098-2.65 0 0 .84-.27 2.75 1.026A9.564 9.564 0 0112 6.844c.85.004 1.705.115 2.504.337 1.909-1.296 2.747-1.027 2.747-1.027.546 1.379.202 2.398.1 2.651.64.7 1.028 1.595 1.028 2.688 0 3.848-2.339 4.695-4.566 4.943.359.309.678.92.678 1.855 0 1.338-.012 2.419-.012 2.747 0 .268.18.58.688.482A10.019 10.019 0 0022 12.017C22 6.484 17.522 2 12 2z"
            />
          </svg>
          <span>Source Code di GitHub</span>
          <ExternalLink className="w-3 h-3 inline" />
        </a>
      </footer>
    </main>
  );
}

export default function Home() {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen flex items-center justify-center">
          <div className="w-12 h-12 rounded-full border-4 border-rose-300 border-t-rose-600 animate-spin" />
        </div>
      }
    >
      <RomanticFlow />
    </Suspense>
  );
}
