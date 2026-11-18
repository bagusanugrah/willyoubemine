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
      return NextResponse.json({ valid: true });
    }

    const { data: sessionData, error } = await db
      .from('sessions')
      .select('id, access_key')
      .eq('id', session_id)
      .maybeSingle();

    if (error || !sessionData) {
      return NextResponse.json(
        { valid: false, error: 'Sesi tidak ditemukan.' },
        { status: 404 }
      );
    }

    const expectedKey =
      typeof sessionData.access_key === 'string' ? sessionData.access_key.trim() : '';

    // Jika sesi tidak memiliki kunci akses, langsung izinkan
    if (!expectedKey) {
      return NextResponse.json({ valid: true });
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

    return NextResponse.json({ valid: true });
  } catch (err) {
    console.error('Error in /api/verify-key:', err);
    return NextResponse.json(
      { valid: false, error: 'Gagal memverifikasi kunci akses.' },
      { status: 500 }
    );
  }
}
