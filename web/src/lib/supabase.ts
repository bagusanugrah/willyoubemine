import { createClient } from '@supabase/supabase-js';
import { AppConfig, AppSession, Question } from './types';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || process.env.SUPABASE_URL || '';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || process.env.SUPABASE_PUBLISHABLE_KEY || '';
const supabaseSecretKey = process.env.SUPABASE_SECRET_KEY || '';

export const isSupabaseConfigured = Boolean(
  supabaseUrl && 
  (supabaseAnonKey || supabaseSecretKey) && 
  !supabaseUrl.includes('your-supabase-url')
);

// Client publik (browser/anon)
export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseAnonKey || supabaseSecretKey)
  : null;

// Client admin/server (service role) jika tersedia
export const supabaseAdmin = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseSecretKey || supabaseAnonKey)
  : null;

// Mock fallback global config
export const defaultMockConfig: AppConfig = {
  id: 1,
  auth_passcode: 'password123',
  fonnte_token: '',
  target_phone: '',
};

// Mock fallback session
export const defaultMockSession: AppSession = {
  id: 'sesi-demo-nembak',
  name: 'Nembak Dia ❤️',
  intro_title: 'Hai Kamu yang Selalu di Hatiku... ❤️',
  intro_text: 'Sebelum kamu jawab pertanyaan-pertanyaan ini, ada satu hal yang mau aku jujurin. Dari awal kita ketemu sampai hari ini, kamu selalu berhasil bikin hari-hariku jadi lebih berwarna. Terima kasih ya udah hadir dalam hidupku. Klik tombol di bawah untuk mulai yaa...',
  default_ending_text: 'Makasih banyak udah mau mengisi dengan tulus yaa :)',
  allow_multiple_submissions: false,
  is_published: true,
  is_answered: false,
  sound_url: 'https://cdn.pixabay.com/download/audio/2022/05/27/audio_1808fbf07a.mp3?filename=romantic-piano-112199.mp3',
};

export const defaultMockQuestions: Question[] = [
  {
    id: 'q-1',
    session_id: 'sesi-demo-nembak',
    order_index: 1,
    question_text: 'Jujur ya, selama ini kamu ngerasa nyaman dan bahagia ga pas ngobrol bareng aku? 😊',
    type: 'choice',
    is_first: true,
    options: [
      {
        id: 'opt-1-1',
        text: 'Nyaman dan seneng banget kok! 🥰',
        next_action: 'question',
        target_question_id: 'q-2',
      },
      {
        id: 'opt-1-2',
        text: 'Biasa aja sih sebenernya hehe 🙈',
        next_action: 'question',
        target_question_id: 'q-2',
      },
    ],
  },
  {
    id: 'q-2',
    session_id: 'sesi-demo-nembak',
    order_index: 2,
    question_text: 'Mau ga jadi pacar aku? ❤️',
    type: 'choice',
    options: [
      {
        id: 'opt-2-iya',
        text: 'Iya, aku mau jadi pacar kamu! 🥰❤️',
        next_action: 'ending',
        ending_text: 'Makasih banyak udah mau jadi pacar aku! :) Aku janji bakal selalu berusaha jadi yang terbaik buat kamu, selalu jagain kamu, dan ga bakal bikin kamu nyesel. I love you so much! ❤️✨',
      },
      {
        id: 'opt-2-engga',
        text: 'Engga dulu yaa... 🥺',
        next_action: 'question',
        target_question_id: 'q-3',
      },
    ],
  },
  {
    id: 'q-3',
    session_id: 'sesi-demo-nembak',
    order_index: 3,
    question_text: 'Boleh tahu kenapa kamu belum bisa nerima aku? 🥺',
    type: 'text',
    next_action: 'ending',
    ending_text: 'Ya meskipun aku sakit hati karena kamu nolak aku, tapi aku hargain keputusan kamu. Makasih ya udah jujur sama perasaan kamu, kamu tetap orang baik di mataku. Semoga kamu selalu bahagia! 😊',
    options: [],
  },
];
