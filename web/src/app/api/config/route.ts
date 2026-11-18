import { NextRequest, NextResponse } from 'next/server';
import {
  supabase,
  supabaseAdmin,
  isSupabaseConfigured,
  defaultMockConfig,
  defaultMockSession,
  defaultMockQuestions,
} from '@/lib/supabase';

export async function GET(req: NextRequest) {
  try {
    const requestedSessionId = req.nextUrl.searchParams.get('session');
    const db = supabaseAdmin || supabase;

    if (!isSupabaseConfigured || !db) {
      return NextResponse.json({
        config: defaultMockConfig,
        session: defaultMockSession,
        questions: defaultMockQuestions,
        answered_ending_text: '',
        history: [],
        is_mock: true,
      });
    }

    // 1. Fetch global app config (hanya kirim nama pengirim & penerima yang aman ke publik)
    const { data: globalConfig } = await db
      .from('app_config')
      .select('*')
      .eq('id', 1)
      .maybeSingle();

    const safeConfig = {
      id: globalConfig?.id ?? 1,
      sender_name:
        typeof globalConfig?.sender_name === 'string' && globalConfig.sender_name.trim()
          ? globalConfig.sender_name.trim()
          : 'Bagus',
      recipient_name:
        typeof globalConfig?.recipient_name === 'string' && globalConfig.recipient_name.trim()
          ? globalConfig.recipient_name.trim()
          : 'Sondang',
    };

    // 2. Fetch Session:
    // If specific session requested, load it.
    // Otherwise load the published session (is_published = true), newest first.
    let sessionQuery = db.from('sessions').select('*');

    if (requestedSessionId) {
      sessionQuery = sessionQuery.eq('id', requestedSessionId);
    } else {
      sessionQuery = sessionQuery.eq('is_published', true).order('updated_at', { ascending: false });
    }

    let { data: sessionData, error: sessionError } = await sessionQuery.limit(1).maybeSingle();

    if (sessionError) {
      console.warn('Error fetching session:', sessionError.message);
    }

    // Auto-fallback: Jika tidak ada sesi yang berstatus is_published = true
    // (misalnya sesi yang sedang publish baru saja dihapus),
    // otomatis ambil sesi terbaru dari daftar draft dan jadikan is_published = true!
    if (!sessionData && !requestedSessionId) {
      const { data: latestDraft } = await db
        .from('sessions')
        .select('*')
        .order('created_at', { ascending: false })
        .limit(1)
        .maybeSingle();

      if (latestDraft) {
        sessionData = { ...latestDraft, is_published: true };
        await db
          .from('sessions')
          .update({ is_published: true, updated_at: new Date().toISOString() })
          .eq('id', latestDraft.id);
      }
    }

    // Jika benar-benar belum ada sesi sama sekali di database Supabase, tampilkan state 'no_session'
    if (!sessionData) {
      return NextResponse.json({
        config: safeConfig,
        session: null,
        questions: [],
        answered_ending_text: '',
        history: [],
        is_mock: false,
      });
    }

    const currentSession = sessionData;

    // Auto-sync & ambil respon akhir (tanpa mengirim jawaban privasi user):
    // Jika session ditandai is_answered = true, tapi jawabannya sudah dihapus dari tabel submissions,
    // kembalikan is_answered menjadi false agar web otomatis bisa diisi kembali.
    // Sebaliknya jika ada submission di DB tapi is_answered = false, sinkronkan jadi true.
    let answeredEndingText = '';
    if (currentSession && currentSession.id) {
      const { data: subs } = await db
        .from('submissions')
        .select('id, final_ending_text, created_at')
        .eq('session_id', currentSession.id)
        .order('created_at', { ascending: false });

      const actualCount = subs ? subs.length : 0;
      if (actualCount > 0) {
        answeredEndingText = subs?.[0]?.final_ending_text || '';
        if (!currentSession.is_answered) {
          currentSession.is_answered = true;
          await db
            .from('sessions')
            .update({ is_answered: true, updated_at: new Date().toISOString() })
            .eq('id', currentSession.id);
        }
      } else if (currentSession.is_answered && actualCount === 0) {
        currentSession.is_answered = false;
        await db
          .from('sessions')
          .update({ is_answered: false, updated_at: new Date().toISOString() })
          .eq('id', currentSession.id);
      }
    }

    // 3. Fetch questions belonging to this session
    const { data: questionsData, error: questionsError } = await db
      .from('questions')
      .select('*')
      .eq('session_id', currentSession.id)
      .order('order_index', { ascending: true });

    if (questionsError) {
      console.warn('Error fetching questions for session:', questionsError.message);
    }

    const questions =
      questionsData && questionsData.length > 0
        ? questionsData
        : (currentSession.id === defaultMockSession.id ? defaultMockQuestions : []);

    // 4. Fetch letter history:
    // Hanya sesi lain (selain sesi yang sedang aktif saat ini) yang MASIH ADA di tabel sessions
    // DAN benar-benar memiliki minimal 1 jawaban di tabel submissions.
    // Privasi: JANGAN kirim kolom 'answers' ke publik, cukup respon penutup ('final_ending_text') saja.
    let history: Array<{
      id: string;
      name: string;
      intro_title: string;
      intro_text: string;
      answered_at: string;
      final_ending_text: string;
      requires_access_key: boolean;
    }> = [];

    if (currentSession && currentSession.id && currentSession.id !== defaultMockSession.id) {
      const { data: allSubmissions, error: histSubError } = await db
        .from('submissions')
        .select('session_id, final_ending_text, created_at')
        .neq('session_id', currentSession.id)
        .order('created_at', { ascending: false });

      if (!histSubError && allSubmissions && allSubmissions.length > 0) {
        const latestSubBySession = new Map<
          string,
          { session_id: string; final_ending_text?: string; created_at?: string }
        >();
        for (const sub of allSubmissions) {
          if (sub.session_id && !latestSubBySession.has(sub.session_id)) {
            latestSubBySession.set(sub.session_id, sub);
          }
        }

        const answeredSessionIds = Array.from(latestSubBySession.keys());
        if (answeredSessionIds.length > 0) {
          const { data: historySessionsData, error: histSessError } = await db
            .from('sessions')
            .select('*')
            .in('id', answeredSessionIds);

          if (!histSessError && historySessionsData && historySessionsData.length > 0) {
            history = historySessionsData
              .map((sess) => {
                const sub = latestSubBySession.get(sess.id);
                const hasKey =
                  typeof sess.access_key === 'string' && sess.access_key.trim().length > 0;
                return {
                  id: sess.id,
                  name: sess.name,
                  intro_title: sess.intro_title,
                  intro_text: sess.intro_text,
                  answered_at: sub?.created_at || sess.created_at || '',
                  final_ending_text: sub?.final_ending_text || '',
                  requires_access_key: hasKey,
                };
              })
              .sort(
                (a, b) =>
                  new Date(b.answered_at || 0).getTime() - new Date(a.answered_at || 0).getTime()
              );
          }
        }
      }
    }

    // Privasi & Keamanan: Jangan pernah kirim nilai access_key asli ke browser!
    // Cukup kirim boolean requires_access_key agar tidak bisa diintip lewat DevTools.
    const rawAccessKey =
      typeof currentSession.access_key === 'string' ? currentSession.access_key.trim() : '';
    const safeSession = { ...currentSession, requires_access_key: rawAccessKey.length > 0 };
    delete safeSession.access_key;

    return NextResponse.json({
      config: safeConfig,
      session: safeSession,
      questions: questions,
      answered_ending_text: answeredEndingText,
      history: history,
      is_mock: false,
    });
  } catch (err: any) {
    console.error('Error in /api/config:', err);
    return NextResponse.json({
      config: defaultMockConfig,
      session: defaultMockSession,
      questions: defaultMockQuestions,
      answered_ending_text: '',
      history: [],
      is_mock: true,
    });
  }
}
