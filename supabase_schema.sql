-- ====================================================================
-- SUPABASE SCHEMA: WILL YOU BE MINE (Sistem Berbasis Sesi / Kampanye)
-- ====================================================================
-- Cara pakai:
-- 1. Buka Supabase Dashboard > SQL Editor > New query
-- 2. Paste seluruh isi script ini dan klik "Run"
-- ====================================================================

-- 1. Enable extension UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. TABEL: app_config (Konfigurasi global: auth passcode, Fonnte WA API, dll)
DROP TABLE IF EXISTS app_config CASCADE;
CREATE TABLE app_config (
    id INT PRIMARY KEY DEFAULT 1,
    auth_passcode TEXT NOT NULL DEFAULT 'password123',
    fonnte_token TEXT DEFAULT '',
    target_phone TEXT DEFAULT '',
    sender_name TEXT NOT NULL DEFAULT 'Bagus',
    recipient_name TEXT NOT NULL DEFAULT 'Sondang',
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT single_row_check CHECK (id = 1)
);

-- 3. TABEL: sessions (Paket Sesi Pertanyaan, misal: 'Nembak Dia', 'Ngajak Dinner', 'Lamaran Nikah')
DROP TABLE IF EXISTS sessions CASCADE;
CREATE TABLE sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    intro_title TEXT NOT NULL DEFAULT 'Hai Manis... ❤️',
    intro_text TEXT NOT NULL DEFAULT 'Ada sesuatu yang udah lama banget tersimpan di lubuk hatiku, dan hari ini aku pengen ungkapin semuanya ke kamu. Baca pelan-pelan yaa... 🥰',
    default_ending_text TEXT DEFAULT 'Makasih banyak udah mau mengisi dengan tulus yaa :)',
    allow_multiple_submissions BOOLEAN NOT NULL DEFAULT false,
    is_published BOOLEAN NOT NULL DEFAULT false,
    is_answered BOOLEAN NOT NULL DEFAULT false,
    access_key TEXT DEFAULT '',
    sound_url TEXT DEFAULT '/music.mp3',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. TABEL: questions (Daftar pertanyaan yang terikat ke suatu session_id)
DROP TABLE IF EXISTS questions CASCADE;
CREATE TABLE questions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_id UUID NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
    order_index INT NOT NULL DEFAULT 1,
    question_text TEXT NOT NULL,
    type TEXT NOT NULL DEFAULT 'choice' CHECK (type IN ('choice', 'text')),
    options JSONB DEFAULT '[]'::jsonb, 
    -- Format options (untuk type 'choice'):
    -- [
    --   {
    --     "id": "opt_1",
    --     "text": "Iya ❤️",
    --     "next_action": "ending",       -- 'question' atau 'ending'
    --     "target_question_id": null,     -- ID pertanyaan tujuan jika 'question'
    --     "ending_text": "Makasih mau jadi pacar aku :)" -- Pesan jika 'ending'
    --   }
    -- ]
    next_action TEXT DEFAULT 'ending' CHECK (next_action IN ('question', 'ending')), -- untuk type 'text'
    target_question_id UUID REFERENCES questions(id) ON DELETE SET NULL,             -- untuk type 'text'
    ending_text TEXT,                                                               -- untuk type 'text'
    is_first BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. TABEL: submissions (Menampung jawaban si cewe per sesi)
DROP TABLE IF EXISTS submissions CASCADE;
CREATE TABLE submissions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_id UUID NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
    client_session_id TEXT NOT NULL,
    answers JSONB NOT NULL DEFAULT '[]'::jsonb,
    -- Format answers:
    -- [
    --   {
    --     "question_id": "...",
    --     "question_text": "Mau ga jadi pacar aku?",
    --     "answer": "Iya ❤️",
    --     "answered_at": "2026-11-16T17:00:00Z"
    --   }
    -- ]
    final_ending_text TEXT,
    device_info TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ====================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ====================================================================
ALTER TABLE app_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE submissions ENABLE ROW LEVEL SECURITY;

-- Allow public read & write for app and web
CREATE POLICY "Allow public on app_config" ON app_config FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow public on sessions" ON sessions FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow public on questions" ON questions FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow public on submissions" ON submissions FOR ALL USING (true) WITH CHECK (true);

-- ====================================================================
-- SEED DATA: SESI DEFAULT
-- ====================================================================

-- 1. Global config
INSERT INTO app_config (id, auth_passcode, fonnte_token, target_phone, sender_name, recipient_name)
VALUES (1, 'password123', '', '', 'Bagus', 'Sondang')
ON CONFLICT (id) DO NOTHING;

-- 2. Buat Sesi 1: "Nembak Dia ❤️" (Published / Live di Web)
DO $$
DECLARE
    sesi_nembak_id UUID := uuid_generate_v4();
    sesi_dinner_id UUID := uuid_generate_v4();
    q_kenapa_id UUID := uuid_generate_v4();
    q_nembak_id UUID := uuid_generate_v4();
    q_pemanasan_id UUID := uuid_generate_v4();
    q_dinner_1 UUID := uuid_generate_v4();
BEGIN
    -- Sesi 1: Nembak
    INSERT INTO sessions (
        id,
        name,
        intro_title,
        intro_text,
        default_ending_text,
        allow_multiple_submissions,
        is_published,
        is_answered
    ) VALUES (
        sesi_nembak_id,
        'Nembak Dia ❤️',
        'Hai Kamu yang Selalu di Hatiku... ❤️',
        'Sebelum kamu jawab pertanyaan-pertanyaan ini, ada satu hal yang mau aku jujurin. Dari awal kita ketemu sampai hari ini, kamu selalu berhasil bikin hari-hariku jadi lebih berwarna. Terima kasih ya udah hadir dalam hidupku. Klik tombol di bawah untuk mulai yaa...',
        'Makasih banyak udah mau mengisi dengan tulus :)',
        false,
        true, -- Sesi ini yang tayang di web secara live
        false
    );

    -- Pertanyaan Sesi 1: Kenapa? (Isian jika ditolak)
    INSERT INTO questions (
        id,
        session_id,
        order_index,
        question_text,
        type,
        next_action,
        ending_text,
        is_first
    ) VALUES (
        q_kenapa_id,
        sesi_nembak_id,
        3,
        'Boleh tahu kenapa kamu belum bisa nerima aku?',
        'text',
        'ending',
        'Ya meskipun aku sakit hati karena kamu nolak aku, tapi aku hargain keputusan kamu. Makasih ya udah jujur sama perasaan kamu, kamu tetap orang baik di mataku :")',
        false
    );

    -- Pertanyaan Sesi 1: Nembak inti
    INSERT INTO questions (
        id,
        session_id,
        order_index,
        question_text,
        type,
        options,
        is_first
    ) VALUES (
        q_nembak_id,
        sesi_nembak_id,
        2,
        'Mau ga jadi pacar aku? ❤️',
        'choice',
        jsonb_build_array(
            jsonb_build_object(
                'id', 'opt_iya',
                'text', 'Iya, aku mau jadi pacar kamu! 🥰❤️',
                'next_action', 'ending',
                'target_question_id', NULL,
                'ending_text', 'Makasih banyak udah mau jadi pacar aku! :) Aku janji bakal berusaha jadi pasangan yang terbaik buat kamu, selalu ada buat kamu, dan ga bakal bikin kamu nyesel. I love you! ❤️✨'
            ),
            jsonb_build_object(
                'id', 'opt_engga',
                'text', 'Engga dulu yaa...',
                'next_action', 'question',
                'target_question_id', q_kenapa_id::text,
                'ending_text', NULL
            )
        ),
        false
    );

    -- Pertanyaan Sesi 1: Pemanasan
    INSERT INTO questions (
        id,
        session_id,
        order_index,
        question_text,
        type,
        options,
        is_first
    ) VALUES (
        q_pemanasan_id,
        sesi_nembak_id,
        1,
        'Jujur ya, selama ini kamu ngerasa nyaman dan bahagia ga pas ngobrol bareng aku?',
        'choice',
        jsonb_build_array(
            jsonb_build_object(
                'id', 'opt_nyaman',
                'text', 'Nyaman dan seneng banget kok! 😊',
                'next_action', 'question',
                'target_question_id', q_nembak_id::text,
                'ending_text', NULL
            ),
            jsonb_build_object(
                'id', 'opt_biasa',
                'text', 'Biasa aja sih sebenernya hehe',
                'next_action', 'question',
                'target_question_id', q_nembak_id::text,
                'ending_text', NULL
            )
        ),
        true
    );

    -- Sesi 2: Contoh Sesi Lain (Draft: Ngajak Dinner Date)
    INSERT INTO sessions (
        id,
        name,
        intro_title,
        intro_text,
        default_ending_text,
        allow_multiple_submissions,
        is_published,
        is_answered
    ) VALUES (
        sesi_dinner_id,
        'Ngajak Dinner Malam Minggu 🍷✨',
        'Hai Cantik... Mau Jalan Bareng Ga? 🌹',
        'Weekend ini kamu ada acara ga? Aku pengen ajak kamu dinner di tempat yang spesial...',
        'Yeay! Nanti aku jemput jam 7 malam yaa ❤️',
        false,
        false, -- Masih draft, bisa di-publish nanti
        false
    );

    INSERT INTO questions (
        id,
        session_id,
        order_index,
        question_text,
        type,
        options,
        is_first
    ) VALUES (
        q_dinner_1,
        sesi_dinner_id,
        1,
        'Sabtu malam ini kamu luang ga buat dinner bareng aku? 🍽️',
        'choice',
        jsonb_build_array(
            jsonb_build_object(
                'id', 'opt_d1',
                'text', 'Mau banget! Aku luang kok 🥰',
                'next_action', 'ending',
                'ending_text', 'Asyik! Siap-siap ya, aku yang reservasi tempatnya ❤️'
            ),
            jsonb_build_object(
                'id', 'opt_d2',
                'text', 'Kayaknya ada urusan lain deh 🥺',
                'next_action', 'ending',
                'ending_text', 'Yah gapapa, next time kita atur jadwal lagi yaa sayang 😊'
            )
        ),
        true
    );
END $$;
