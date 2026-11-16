'use client';

import React, { useState, useEffect, Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import FloatingHearts from '@/components/FloatingHearts';
import AudioPlayer from '@/components/AudioPlayer';
import IntroScreen from '@/components/IntroScreen';
import QuestionScreen from '@/components/QuestionScreen';
import EndingScreen from '@/components/EndingScreen';
import AlreadySubmitted from '@/components/AlreadySubmitted';
import { AppSession, Question, AnswerItem } from '@/lib/types';
import { Heart, Sparkles } from 'lucide-react';

function RomanticFlow() {
  const searchParams = useSearchParams();
  const requestedSessionId = searchParams.get('session') || searchParams.get('s') || '';

  const [session, setSession] = useState<AppSession | null>(null);
  const [questions, setQuestions] = useState<Question[]>([]);
  const [currentQuestion, setCurrentQuestion] = useState<Question | null>(null);
  const [answers, setAnswers] = useState<AnswerItem[]>([]);
  const [step, setStep] = useState<
    'loading' | 'intro' | 'question' | 'ending' | 'already_submitted' | 'no_session'
  >('loading');
  const [finalEndingText, setFinalEndingText] = useState<string>('');
  const [isSubmitting, setIsSubmitting] = useState<boolean>(false);
  const [questionCount, setQuestionCount] = useState<number>(1);
  const [clientSessionId, setClientSessionId] = useState<string>('');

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

        if (!currentSession) {
          setStep('no_session');
          return;
        }

        setSession(currentSession);
        setQuestions(currentQuestions);

        // Check if single-submission is enforced for this session
        const isSubmittedForThisSession =
          localStorage.getItem(`willyoubemine_submitted_${currentSession.id}`) === 'true';

        if (!currentSession.allow_multiple_submissions && isSubmittedForThisSession) {
          setStep('already_submitted');
          return;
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

  const handleStartQuestions = () => {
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
    <main className="relative min-h-screen flex flex-col justify-between items-center p-4 sm:p-6 md:p-8">
      {/* Floating Hearts Animation */}
      <FloatingHearts />

      {/* Music Player */}
      <AudioPlayer url={session?.sound_url} />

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

        {step === 'already_submitted' && <AlreadySubmitted />}

        {step === 'intro' && session && (
          <IntroScreen
            title={session.intro_title || 'Hai Kamu... ❤️'}
            text={session.intro_text || 'Ada sesuatu yang mau aku omongin dari hati ke hati...'}
            onNext={handleStartQuestions}
          />
        )}

        {step === 'question' && currentQuestion && (
          <QuestionScreen
            question={currentQuestion}
            currentIndex={questionCount}
            isSubmitting={isSubmitting}
            onSubmit={handleQuestionSubmit}
          />
        )}

        {step === 'ending' && <EndingScreen endingText={finalEndingText} />}
      </div>

      {/* Footer */}
      <footer className="z-10 py-3 text-center text-xs text-rose-400 font-sans flex items-center gap-1.5 opacity-80">
        <span>Dibuat dengan</span>
        <Heart className="w-3.5 h-3.5 fill-rose-400 text-rose-400 inline" />
        <span>hanya untuk kamu</span>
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
