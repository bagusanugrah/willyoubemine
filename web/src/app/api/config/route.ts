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
        is_mock: true,
      });
    }

    // 1. Fetch global app config
    const { data: globalConfig } = await db
      .from('app_config')
      .select('id, auth_passcode, fonnte_token, target_phone')
      .eq('id', 1)
      .maybeSingle();

    // 2. Fetch Session:
    // If specific session requested, load it.
    // Otherwise load the published session (is_published = true), newest first.
    let sessionQuery = db.from('sessions').select('*');

    if (requestedSessionId) {
      sessionQuery = sessionQuery.eq('id', requestedSessionId);
    } else {
      sessionQuery = sessionQuery.eq('is_published', true).order('updated_at', { ascending: false });
    }

    const { data: sessionData, error: sessionError } = await sessionQuery.limit(1).maybeSingle();

    if (sessionError) {
      console.warn('Error fetching session:', sessionError.message);
    }

    const currentSession = sessionData || defaultMockSession;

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

    return NextResponse.json({
      config: globalConfig || defaultMockConfig,
      session: currentSession,
      questions: questions,
      is_mock: false,
    });
  } catch (err: any) {
    console.error('Error in /api/config:', err);
    return NextResponse.json({
      config: defaultMockConfig,
      session: defaultMockSession,
      questions: defaultMockQuestions,
      is_mock: true,
    });
  }
}
