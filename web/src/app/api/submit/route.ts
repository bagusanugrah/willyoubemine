import { NextResponse } from 'next/server';
import { supabase, supabaseAdmin, isSupabaseConfigured } from '@/lib/supabase';
import { sendWhatsAppViaFonnte } from '@/lib/fonnte';
import { SubmissionPayload } from '@/lib/types';

export async function POST(req: Request) {
  try {
    const body: SubmissionPayload = await req.json();
    const { session_id, client_session_id, answers, final_ending_text, device_info, access_key } = body;

    if (!answers || answers.length === 0) {
      return NextResponse.json(
        { error: 'Jawaban tidak boleh kosong' },
        { status: 400 }
      );
    }

    let fonnteToken = process.env.FONNTE_TOKEN || '';
    let targetPhone = process.env.TARGET_PHONE || '';
    let sessionName = 'Will You Be Mine';

    const db = supabaseAdmin || supabase;

    if (isSupabaseConfigured && db) {
      // 1. Ambil config global untuk token Fonnte & nomor WA langsung dari Supabase
      const { data: configData } = await db
        .from('app_config')
        .select('*')
        .eq('id', 1)
        .maybeSingle();

      if (configData) {
        if (configData.fonnte_token) fonnteToken = configData.fonnte_token.trim();
        if (configData.target_phone) targetPhone = configData.target_phone.trim();
      }

      // 2. Ambil detail sesi yang sedang dijawab
      let allowMultiple = true;
      if (session_id) {
        const { data: sessionData } = await db
          .from('sessions')
          .select('*')
          .eq('id', session_id)
          .maybeSingle();

        if (sessionData) {
          allowMultiple = sessionData.allow_multiple_submissions ?? true;
          sessionName = sessionData.name || sessionName;

          // Validasi kunci akses kustom di server jika sesi diproteksi kunci
          const expectedKey =
            typeof sessionData.access_key === 'string' ? sessionData.access_key.trim() : '';
          if (expectedKey) {
            const providedKey = typeof access_key === 'string' ? access_key.trim() : '';
            if (providedKey.toLowerCase() !== expectedKey.toLowerCase()) {
              return NextResponse.json(
                { error: 'Kunci akses sesi tidak valid.' },
                { status: 403 }
              );
            }
          }
        }

        // Cek anti-spam per sesi jika allow_multiple_submissions = false
        if (!allowMultiple) {
          const { data: existingSubmissions } = await db
            .from('submissions')
            .select('id')
            .eq('session_id', session_id)
            .limit(1);

          if ((existingSubmissions && existingSubmissions.length > 0) || sessionData?.is_answered) {
            return NextResponse.json(
              { error: 'Sesi ini hanya boleh diisi satu kali untuk mencegah spam.' },
              { status: 403 }
            );
          }
        }

        // 3. Simpan jawaban ke tabel submissions
        const { error: insertError } = await db.from('submissions').insert([
          {
            session_id: session_id,
            client_session_id: client_session_id || 'anonymous',
            answers: answers,
            final_ending_text: final_ending_text || '',
            device_info: device_info || 'web-client',
          },
        ]);

        if (insertError) {
          console.error('Error inserting submission to Supabase:', insertError);
        }

        // 4. Tandai sesi sebagai SUDAH DIJAWAB (is_answered = true)
        await db
          .from('sessions')
          .update({
            is_answered: true,
            updated_at: new Date().toISOString(),
          })
          .eq('id', session_id);
      }
    }

    // 5. Kirim notifikasi WA ke nomor target pengguna via Fonnte
    let fonnteResult = null;
    if (fonnteToken && targetPhone) {
      fonnteResult = await sendWhatsAppViaFonnte({
        token: fonnteToken,
        targetPhone: targetPhone,
        sessionName: sessionName,
        answers: answers,
        finalEndingText: final_ending_text,
      });
    }

    return NextResponse.json({
      success: true,
      message: 'Jawaban sesi berhasil disimpan dan dikirim ke WhatsApp!',
      fonnte: fonnteResult,
    });
  } catch (error: any) {
    console.error('Submit API error:', error);
    return NextResponse.json(
      { error: error.message || 'Internal Server Error' },
      { status: 500 }
    );
  }
}
