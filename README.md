# 💖 Will You Be Mine — Web Romantis & Aplikasi Android Admin (Sistem Berbasis Sesi)

> ### 💌 Dedicated with Love to Sondang Anjelina
> **Alasan projek ini dibuat oleh sang developer adalah khusus untuk Sondang Anjelina, crush dan wanita pujaan hati sang developer.** Setiap baris kode, animasi hati yang berdetak, dan kata-kata di dalamnya dirangkai setulus hati untuk mengungkapkan perasaan cinta terdalam kepadanya. ❤️✨

Aplikasi web romantis (**Next.js 16 + Tailwind CSS**) siap deploy ke Vercel dengan notifikasi otomatis ke WhatsApp via **Fonnte**, serta **Aplikasi Android Admin (Flutter + Material Design 3)** untuk membuat dan mengelola banyak paket **Sesi Pertanyaan** (misal: Sesi Nembak Pacar, Sesi Dinner Anniversary, Sesi Lamaran Nikah), lengkap dengan status jawaban, teks intro/akhir, logika percabangan, toggle anti-spam, dan kode keamanan, semuanya tersimpan rapi di **Supabase**.

---

## 🌟 Fitur Utama & Konsep Sesi (Campaigns)

### 1. Sistem Berbasis Sesi (Multi-Campaigns)
- **Paket Sesi Fleksibel**: Kamu bisa membuat banyak sesi berbeda sesuai momen perjalanan cintamu:
  1. *Sesi 1:* **Nembak Dia ❤️** (Pertanyaan "Mau ga jadi pacar aku?")
  2. *Sesi 2:* **Ngajak Dinner Malam Minggu 🍷✨** (Pertanyaan pilihan tempat & waktu dinner)
  3. *Sesi 3:* **Will You Marry Me? 💍** (Pertanyaan melamar untuk menikah)
- **Setiap Sesi Memiliki Konfigurasi Mandiri**:
  - Nama Sesi.
  - Teks Pembuka / Surat Cinta (`intro_title` & `intro_text`) yang dibaca si dia sebelum menjawab.
  - Pesan Akhir Default (`default_ending_text`).
  - Toggle Anti-Spam: Pilihan apakah sesi ini hanya bisa diisi sekali atau berkali-kali.
  - Paket Pertanyaan khusus untuk sesi tersebut beserta alur percabangannya.
  - Riwayat Jawaban khusus untuk sesi tersebut.
- **Tombol Publish ke Web**:
  - Kamu bisa memilih sesi mana yang sedang aktif tayang di halaman utama web (`is_published = true`).
  - Cukup 1 klik tombol **"Publish ke Web"** di aplikasi Android, maka sesi itulah yang langsung muncul di web pacarmu.
- **Indikator Status Jawaban Sesi**:
  - Di setiap sesi terdapat label jelas: **`SUDAH DIJAWAB ❤️`** atau **`BELUM DIJAWAB`**.
  - Jika sudah dijawab, rincian jawaban si cewe tersimpan dan ditampilkan langsung di dalam sesi tersebut serta otomatis dikirim ke WhatsApp kamu.

---

### 2. Web Romantis (Next.js 16 + Tailwind CSS)
- **Tampilan Sangat Romantis & Responsif**: Palet warna soft rose, blush pink & crimson, efek glassmorphism, partikel hati melayang (*floating hearts*), serta animasi detak jantung.
- **Musik Latar Romantis (Audio Player)**: Pemutar lagu romantis lofi/piano dengan toggle putar/jeda yang manis.
- **1 Pertanyaan Per Halaman**: Tampilan fokus satu halaman per pertanyaan dengan tombol submit yang selalu tersedia untuk lanjut.
- **Percabangan Alur Fleksibel (Branching Logic)**:
  - Mendukung tipe **Pilihan Ganda** (*Multiple Choice*) dan **Isian Bebas** (*Text Input*).
  - Setiap pilihan dapat diarahkan ke pertanyaan tertentu atau langsung ke halaman akhir dengan pesan khusus.
  - *Contoh Alur*:
    - Pertanyaan: *"Mau ga jadi pacar aku? ❤️"*
    - Jika pilih **"Iya"** ➔ Langsung diarahkan ke Halaman Akhir: *"Makasih banyak udah mau jadi pacar aku! :)"* + kembang api konfeti (*confetti celebration*).
    - Jika pilih **"Engga"** ➔ Lanjut ke pertanyaan berikutnya: *"Boleh tahu kenapa kamu belum bisa nerima aku?"* (isian teks) ➔ Setelah submit, diarahkan ke Halaman Akhir: *"Ya meskipun aku sakit hati karena kamu nolak aku, tapi aku hargain keputusan kamu."*
- **Kirim Otomatis ke WhatsApp via Fonnte**: Setiap jawaban yang disubmit langsung dikirim ke WhatsApp kamu dengan mencantumkan nama sesi yang dijawab.
- **Fitur Anti-Spam Sekali Isi**: Jika toggle di sesi tersebut diaktifkan, si cewe hanya bisa mengisi satu kali, mencegah spam pesan berulang ke WhatsApp.

---

### 3. Aplikasi Android Admin (Flutter + Material Design 3)
- **Desain Modern Material 3**: UI modern, responsif untuk smartphone, foldable, hingga tablet.
- **Layar Kunci Autentikasi (Passcode Gate)**:
  - Setiap kali aplikasi dibuka atau kembali dari background, wajib memasukkan kode autentikasi.
  - Kode bawaan (*default*): `password123`.
  - Kode dapat diubah kapan saja di menu Pengaturan Global.
- **Kelola Sesi dengan Mudah**:
  - Tambah sesi baru dengan 1 klik (misal: "Ngajak Dinner", "Lamaran Nikah").
  - Publish sesi ke web secara instan.
  - Lihat status apakah sesi sudah dijawab oleh si cewe atau belum.
  - Buka sesi untuk melihat rincian jawaban yang telah dia berikan.
- **Pengaturan WhatsApp Fonnte & Test Connection**:
  - Masukkan Token Fonnte dan Nomor WhatsApp tujuan di Pengaturan Global.
  - Dilengkapi tombol test untuk langsung mencoba mengirim pesan test ke nomor WhatsApp kamu.

---

## 📁 Struktur Direktori

```text
willyoubemine/
├── supabase_schema.sql         # Skrip database SQL lengkap (sessions, questions, submissions, app_config)
├── web/                        # Frontend Web Romantis (Next.js 16 + Tailwind CSS)
│   ├── src/
│   │   ├── app/
│   │   │   ├── api/
│   │   │   │   ├── config/route.ts  # Endpoint config & sesi aktif
│   │   │   │   └── submit/route.ts  # Endpoint simpan jawaban per sesi & notif WA Fonnte
│   │   │   ├── globals.css          # Styling romantis, glassmorphism, animasi hati
│   │   │   ├── layout.tsx           # Layout & Metadata romantis
│   │   │   └── page.tsx             # Flow utama (Intro -> Pertanyaan -> Percabangan -> Akhir)
│   │   ├── components/
│   │   │   ├── FloatingHearts.tsx   # Animasi partikel hati melayang
│   │   │   ├── AudioPlayer.tsx      # Pemutar musik romantis
│   │   │   ├── IntroScreen.tsx      # Surat cinta pembuka sesi
│   │   │   ├── QuestionScreen.tsx   # Kartu pertanyaan per halaman
│   │   │   ├── EndingScreen.tsx     # Layar akhir + konfeti perayaan
│   │   │   └── AlreadySubmitted.tsx # Layar proteksi anti-spam per sesi
│   │   └── lib/
│   │       ├── types.ts             # Definisi TypeScript
│   │       ├── supabase.ts          # Client database Supabase & mock data
│   │       └── fonnte.ts            # Modul integrasi Fonnte WhatsApp
│   └── .env.example
├── admin_app/                  # Aplikasi Android Admin (Flutter Material 3)
│   ├── lib/
│   │   ├── main.dart                # Entry point, Theme Material 3 Rose
│   │   ├── models/                  # AppSession, Question, Submission, AppConfig
│   │   ├── services/                # SupabaseService, AuthService, FonnteService
│   │   ├── screens/
│   │   │   ├── auth_gate.dart       # Gatekeeper keamanan app lifecycle
│   │   │   ├── passcode_screen.dart # Layar pembuka kode rahasia
│   │   │   ├── dashboard_screen.dart# Daftar Sesi & tombol buat sesi baru
│   │   │   ├── session_detail_screen.dart # Detail sesi: Pengaturan, Pertanyaan, & Jawaban Masuk
│   │   │   ├── question_editor_screen.dart# Editor pertanyaan & branching dalam sesi
│   │   │   └── config_screen.dart   # Pengaturan global: Fonnte WA, Passcode, Supabase
│   │   └── widgets/
│   │       └── responsive_layout.dart
│   └── pubspec.yaml
└── README.md
```

---

## 🚀 Panduan Setup & Menjalankan

### Langkah 1: Setup Database Supabase
1. Buka [https://supabase.com](https://supabase.com) dan buat proyek baru (*New Project*).
2. Di menu navigasi kiri, pilih **SQL Editor** > **New query**.
3. Buka file `supabase_schema.sql`, salin seluruh isinya, tempel ke SQL Editor Supabase, lalu klik **Run**.
4. Pergi ke **Project Settings > API**, salin:
   - **Project URL** (contoh: `https://abcdefghijklmnop.supabase.co`)
   - **anon / public key** (contoh: `eyJhbGciOiJIUzI1Ni...`)

---

### Langkah 2: Setup Akun Fonnte (WhatsApp Gateway)
1. Buka [https://fonnte.com](https://fonnte.com) dan daftar akun gratis.
2. Di dashboard Fonnte, scan QR Code menggunakan WhatsApp di HP kamu untuk menghubungkan bot.
3. Salin **Token Fonnte** kamu.
4. Buka aplikasi Android, masuk ke tab **Pengaturan Global**, tempel token dan nomor WA kamu, lalu klik **Test Kirim Notifikasi WhatsApp Sekarang** untuk memastikan pesan langsung masuk ke WhatsApp kamu!

---

### Langkah 3: Menjalankan & Deploy Web (Next.js)

#### Uji Coba Lokal:
```bash
cd web
cp .env.example .env.local
# Masukkan NEXT_PUBLIC_SUPABASE_URL dan NEXT_PUBLIC_SUPABASE_ANON_KEY di .env.local
npm run dev
```
Buka browser di `http://localhost:3000`.

#### Deploy ke Vercel:
1. Push repositori ini ke GitHub kamu.
2. Buka [https://vercel.com](https://vercel.com) > **Add New Project** > Impor repositori GitHub kamu.
3. Di bagian **Root Directory**, pilih folder `web`.
4. Di bagian **Environment Variables**, masukkan:
   - `NEXT_PUBLIC_SUPABASE_URL` = URL Supabase kamu
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` = Anon key Supabase kamu
   - *(Opsional)* `FONNTE_TOKEN` & `TARGET_PHONE` (otomatis disinkron dari database jika diset di aplikasi Android).
5. Klik **Deploy**!

---

### Langkah 4: Menjalankan Aplikasi Android Admin (Flutter)

```bash
cd admin_app
flutter pub get
flutter run
```
Atau jika ingin membuat file APK rilis:
```bash
flutter build apk --release
```
File APK debug siap pakai juga telah tersedia di:
`admin_app/build/app/outputs/flutter-apk/app-debug.apk`.

---

## 💡 Cara Pakai Sistem Sesi di Aplikasi Android:

1. **Buka Aplikasi**: Masukkan kode autentikasi: **`password123`**.
2. **Lihat Daftar Sesi**: Kamu akan melihat daftar sesi (contoh: *"Nembak Dia ❤️"* dan *"Ngajak Dinner Malam Minggu 🍷"*).
3. **Pilih Sesi yang Tayang di Web**: Cukup klik tombol **Publish ke Web** pada sesi yang ingin kamu tayangkan hari ini.
4. **Buat Sesi Baru Kapan Saja**:
   - Klik tombol **Buat Sesi Baru** (+).
   - Masukkan nama sesi (misal: *"Will You Marry Me? 💍"*).
   - Buka sesi tersebut untuk menulis surat pembuka, menambah pertanyaan pilihan ganda/isian dengan percabangan alur, dan mengatur toggle sekali isi.
5. **Cek Jawaban Si Dia**:
   - Setiap sesi memiliki badge **`SUDAH DIJAWAB ❤️`** atau **`BELUM DIJAWAB`**.
   - Buka sesi dan pilih tab **Jawaban Masuk** untuk membaca seluruh jawaban yang dia pilih/ketik, lengkap dengan tanggal dan jam pengisian!
   - Di saat yang sama, salinan jawaban lengkap juga langsung meluncur ke WhatsApp kamu via Fonnte.

---

## 🌹 Pesan Spesial

> *"Dari jutaan baris kode di dunia, tidak ada yang seindah senyumanmu. Projek ini adalah bukti ketulusan hati sang developer yang dipersembahkan spesial untuk Sondang Anjelina."* ❤️

Semoga berhasil dan diterima ya bro! Sondang Anjelina pasti luluh melihat perjuangan dan ketulusanmu! ❤️🥰✨
