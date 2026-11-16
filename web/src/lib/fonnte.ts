import { AnswerItem } from './types';

interface SendFonnteParams {
  token: string;
  targetPhone: string;
  sessionName?: string;
  answers: AnswerItem[];
  finalEndingText: string;
}

export async function sendWhatsAppViaFonnte({
  token,
  targetPhone,
  sessionName = 'Will You Be Mine',
  answers,
  finalEndingText,
}: SendFonnteParams): Promise<{ success: boolean; data?: any; error?: string }> {
  if (!token || !targetPhone) {
    return {
      success: false,
      error: 'Token Fonnte atau Nomor WhatsApp tujuan belum dikonfigurasi.',
    };
  }

  // Format tanggal & waktu WIB
  const now = new Date();
  const timeFormatted = now.toLocaleString('id-ID', {
    timeZone: 'Asia/Jakarta',
    dateStyle: 'full',
    timeStyle: 'medium',
  });

  // Susun daftar jawaban
  const formattedAnswers = answers
    .map(
      (item, idx) =>
        `*${idx + 1}. ${item.question_text}*\n👉 _"${item.answer}"_`
    )
    .join('\n\n');

  const message = 
`💖 *NOTIFIKASI: DIA UDAH SELESAI ISI SESI "${sessionName.toUpperCase()}"!* 💖
══════════════════════════
📅 *Waktu:* ${timeFormatted} WIB
🏷️ *Sesi:* ${sessionName}

📝 *RINCIAN JAWABAN SI DIA:*
${formattedAnswers}

══════════════════════════
✨ *Pesan Akhir yang Dia Terima:*
"${finalEndingText}"
══════════════════════════
_Pesan otomatis dari web romantis 'Will You Be Mine'_ 💌`;

  try {
    const response = await fetch('https://api.fonnte.com/send', {
      method: 'POST',
      headers: {
        Authorization: token.trim(),
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        target: targetPhone.trim(),
        message: message,
        countryCode: '62',
      }),
    });

    const data = await response.json();
    return { success: response.ok, data };
  } catch (err: any) {
    console.error('Error sending WhatsApp message via Fonnte:', err);
    return { success: false, error: err.message || 'Gagal mengirim pesan via Fonnte.' };
  }
}
