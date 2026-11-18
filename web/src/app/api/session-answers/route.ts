import { NextResponse } from 'next/server';
import { supabase, supabaseAdmin, isSupabaseConfigured } from '@/lib/supabase';

export async function POST(req: Request) {
  try {
    const body = await req.json();
    const { session_id, access_key } = body || {};

    if (!session_id) {
      return NextResponse.json(
        { valid: false, error: 'Sesi tidak ditemukan.' },
        { status: 400 }
      );
    }

    const db = supabaseAdmin || supabase;
    if (!isSupabaseConfigured || !db) {
      return NextResponse.json(
        { valid: false, error: 'Database belum terhubung.' },
        { status: 503 }
      );
    }

    // 1. Cek kunci akses sesi langsung di server
    const { data: sessionData, error: sessionErr } = await db
      .from('sessions')
      .select('id, access_key')
      .eq('id', session_id)
      .maybeSingle();

    if (sessionErr || !sessionData) {
      return NextResponse.json(
        { valid: false, error: 'Sesi tidak ditemukan.' },
        { status: 404 }
      );
    }

    const expectedKey =
      typeof sessionData.access_key === 'string' ? sessionData.access_key.trim() : '';

    // Privasi: jawaban hanya boleh dibuka jika sesi memang diproteksi kunci akses
    if (!expectedKey) {
      return NextResponse.json(
        { valid: false, error: 'Sesi ini tidak memiliki kunci akses untuk membuka jawaban.' },
        { status: 403 }
      );
    }

    const providedKey = typeof access_key === 'string' ? access_key.trim() : '';
    if (!providedKey) {
      return NextResponse.json(
        { valid: false, error: 'Masukkan kunci akses terlebih dahulu yaa.' },
        { status: 400 }
      );
    }

    if (providedKey.toLowerCase() !== expectedKey.toLowerCase()) {
      return NextResponse.json(
        { valid: false, error: 'Kunci akses salah. Periksa kembali ketikanmu yaa.' },
        { status: 401 }
      );
    }

    // 2. Kunci valid -> ambil jawaban & respon penutup terbaru untuk sesi ini
    const { data: subData, error: subErr } = await db
      .from('submissions')
      .select('answers, final_ending_text, created_at')
      .eq('session_id', session_id)
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle();

    if (subErr || !subData) {
      return NextResponse.json({
        valid: true,
        answers: [],
        final_ending_text: '',
      });
    }

    return NextResponse.json({
      valid: true,
      answers: Array.isArray(subData.answers) ? subData.answers : [],
      final_ending_text:
        typeof subData.final_ending_text === 'string' ? subData.final_ending_text : '',
      answered_at: subData.created_at || '',
    });
  } catch (err) {
    console.error('Error in /api/session-answers:', err);
    return NextResponse.json(
      { valid: false, error: 'Gagal memuat jawaban. Coba lagi yaa.' },
      { status: 500 }
    );
  }
}
