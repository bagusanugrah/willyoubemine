# 💖 Will You Be Mine — Web Romantis & Aplikasi Android Admin (Sistem Berbasis Sesi)

> ### 💌 Dedicated with Love to Sondang Anjelina
> **Alasan projek ini dibuat oleh sang developer adalah khusus untuk Sondang Anjelina, crush dan wanita pujaan hati sang developer.** Setiap baris kode, animasi hati yang berdetak, dan kata-kata di dalamnya dirangkai setulus hati untuk mengungkapkan perasaan cinta terdalam kepadanya. ❤️✨

Aplikasi web romantis (**Next.js 16 + Tailwind CSS**) siap deploy ke Vercel dengan notifikasi otomatis ke WhatsApp via **Fonnte**, serta **Aplikasi Android Admin (Flutter + Material Design 3)** untuk membuat dan mengelola banyak paket **Sesi Pertanyaan** (misal: Sesi Nembak Pacar, Sesi Dinner Anniversary, Sesi Lamaran Nikah), lengkap dengan amplop surat interaktif, musik latar, riwayat surat kenangan, status jawaban, logika percabangan, proteksi anti-spam, dan layar kunci autentikasi — semuanya tersinkronisasi rapi dengan **Supabase**.

---

## 🌟 Fitur Utama

### 1. Sistem Berbasis Sesi (Multi-Campaigns)
- **Paket Sesi Fleksibel**: Buat banyak sesi berbeda sesuai momen perjalanan cintamu:
  1. *Sesi 1:* **Nembak Dia ❤️** (Pertanyaan *"Mau ga jadi pacar aku?"*)
  2. *Sesi 2:* **Ngajak Dinner Malam Minggu 🍷✨** (Pertanyaan pilihan tempat & waktu dinner)
  3. *Sesi 3:* **Will You Marry Me? 💍** (Pertanyaan melamar untuk menikah)
- **Konfigurasi Mandiri per Sesi**:
  - Nama Sesi.
  - Surat Pembuka (`intro_title` & `intro_text`) yang dibaca si dia sebelum menjawab.
  - Pesan Akhir Default (`default_ending_text`).
  - **Kunci Akses Kustom per Sesi (`access_key`, opsional)**: Cegah orang lain/teman mengisi pertanyaan sebelum si dia — penerima wajib mengetik kunci kustom (disensor layaknya password dengan tombol ikon mata untuk tampil/sembunyikan) tepat di atas tombol **"Mulai Pertanyaan"**.
  - Toggle **Batasi Hanya 1 Kali Isi (Anti-Spam WA)**.
  - Daftar pertanyaan khusus beserta alur percabangan (*branching logic*).
  - Riwayat jawaban masuk khusus untuk sesi tersebut.
- **Publish Instan & Auto-Fallback**:
  - Cukup 1 klik tombol **"Publish ke Web"** di aplikasi Android untuk menentukan sesi yang tayang di halaman utama web (`is_published = true`).
  - Jika sesi yang sedang tayang dihapus, sistem otomatis mem-publish sesi terbaru yang tersisa di daftar draft agar halaman web tidak pernah kosong.
- **Indikator Status & Reset Jawaban**:
  - Setiap sesi menampilkan badge status **`TAYANG DI WEB` / `DRAFT`** serta **`SUDAH DIJAWAB ❤️` / `BELUM DIJAWAB`**.
  - Menghapus seluruh jawaban pada suatu sesi (atau menekan tombol **Reset Jawaban**) otomatis mengembalikan status sesi ke **`BELUM DIJAWAB`** sehingga web bisa diisi kembali.

---

### 2. Web Romantis (Next.js 16 + Tailwind CSS)
- **Amplop Surat Cinta Interaktif**:
  - Halaman pembuka berbentuk amplop surat minimalis dengan segel lilin hati berdenyut bertuliskan *"Dari ... untuk ..."* yang dapat dikustomisasi kapan saja melalui Pengaturan Global di Aplikasi Admin (default database: *Bagus* & *Sondang*).
  - Saat amplop diketuk, animasi membuka surat berjalan mulus sekaligus langsung menyalakan musik latar.
  - **Mode Surat Saja (Tanpa Pertanyaan)**: Jika sesi yang dipublish belum memiliki pertanyaan sama sekali, halaman otomatis tampil bersih sebagai surat romantis saja — tanpa peringatan sekali isi, input kunci akses, maupun tombol **"Mulai Pertanyaan"**.
- **Musik Latar Romantis + Tombol Mute/Unmute**:
  - Memutar audio lokal (`/music.mp3`) secara otomatis saat surat dibuka, dengan tombol **Mute / Unmute** melayang di pojok kanan atas sehingga nyaman diatur tanpa mengubah volume HP.
- **1 Pertanyaan Per Halaman & Percabangan Alur (*Branching Logic*)**:
  - Mendukung tipe **Pilihan Ganda** (*Multiple Choice*) dan **Isian Bebas** (*Text Input*).
  - Setiap pilihan dapat diarahkan ke pertanyaan lanjutan tertentu atau langsung ke halaman akhir (*Ending Screen*) dengan pesan penutup kustom + animasi konfeti (*confetti celebration*).
  - Dilengkapi keterangan *refresh halaman* di setiap kartu pertanyaan agar si dia bisa me-refresh halaman kapan saja untuk mengulang dan membaca ulang surat dari awal.
- **Peringatan & Mode Kenangan untuk Sesi Sekali Isi**:
  - Sebelum dijawab, sesi sekali isi menampilkan kotak **"Catatan Penting: Hanya Bisa Diisi 1 Kali Saja"** dan badge **`Hanya 1x Isi`** agar tidak asal dijawab oleh orang lain.
  - Setelah dijawab dan halaman di-refresh (atau dibuka dari perangkat lain), amplop awal dan isi surat **tetap bisa dibuka dan dibaca kapan saja** dengan badge **`Sudah Dijawab ❤️`**, sementara tombol mulai pertanyaan & catatan penting otomatis disembunyikan.
  - **Privasi Jawaban & Respon Penutup Sepaket**: Baik rincian jawaban si dia maupun **Pesan Penutup Untukmu ❤️** (respon kamu atas jawabannya) tidak pernah tampil ke publik begitu saja. Jika sesi menggunakan **Kunci Akses**, tersedia tombol **"Lihat Jawaban & Respon"** agar penerima bisa membuka keduanya sepaket secara aman setelah memasukkan kunci akses.
- **Riwayat Surat Sebelumnya (*Letter History*) dengan Privasi Terjaga**:
  - Saat kamu mem-publish sesi baru, surat-surat lama yang sudah dijawab dan belum dihapus otomatis tersimpan di tombol **Riwayat Surat** di pojok kiri atas.
  - **Privasi 100% terjaga**: Secara default riwayat hanya menampilkan teks surat lama — jawaban privasi si dia maupun respon penutup dari developer tidak pernah dikirim ke browser tanpa verifikasi. Untuk surat yang memiliki **Kunci Akses**, penerima dapat menekan **"Lihat Jawaban & Respon"** dan memasukkan kunci akses sesi tersebut agar server memuat jawaban beserta respon penutupnya sepaket.
  - Jika tidak ada surat lama yang sudah dijawab (atau sesi lama sudah dihapus), tombol riwayat tidak ditampilkan sama sekali sehingga web tampil bersih seperti surat baru.
- **Notifikasi Otomatis ke WhatsApp via Fonnte**:
  - Setiap jawaban yang masuk langsung diteruskan ke WhatsApp kamu lengkap dengan nama sesi dan rincian jawabannya.

---

### 3. Aplikasi Android Admin (Flutter + Material Design 3)
- **Desain Modern Material 3 & Responsif**: Tampilan rapi untuk berbagai ukuran layar HP hingga tablet, lengkap dengan dukungan Dark Mode.
- **Keamanan Layar Kunci Autentikasi (*Passcode Gate*)**:
  - Wajib memasukkan kode autentikasi saat aplikasi pertama kali dijalankan (*cold start*) atau saat dikunci manual lewat ikon gembok di pojok kanan atas.
  - Pindah aplikasi sebentar ke latar belakang (misalnya untuk copy-paste URL/Key dari browser) tidak akan mengunci ulang atau menghapus form yang sedang diisi.
  - Kode bawaan (*default*): **`password123`** *(tidak ditampilkan di layar aplikasi demi keamanan; segera ubah di menu Pengaturan Global)*.
- **Penyimpanan Pengaturan Lokal (Seperti `.env` di Perangkat)**:
  - Kredensial **Supabase Project URL**, **Supabase Anon Key**, **Kode Autentikasi**, **Token Fonnte**, dan **Nomor WA Target** tersimpan aman di penyimpanan lokal HP (`SharedPreferences`) dan tidak pernah di-commit ke GitHub.
  - Siapa pun yang meng-install APK akan menghubungkan aplikasinya ke proyek Supabase milik mereka sendiri.
- **Validasi Cek Koneksi Supabase**:
  - Tombol simpan pengaturan terkunci sebelum koneksi diuji melalui tombol **"Cek Koneksi Supabase"** dan dinyatakan berhasil terhubung.
- **Perlindungan Pop-up Konfirmasi Hapus**:
  - Dilengkapi dialog konfirmasi sebelum menghapus sesi, pertanyaan, maupun jawaban masuk agar data penting tidak terhapus secara tidak sengaja.
- **Pengaturan WhatsApp Fonnte & Test Kirim**:
  - Token Fonnte dan nomor WA tujuan tersimpan lokal sekaligus tersinkronisasi ke tabel `app_config` Supabase (agar dapat dibaca langsung oleh backend web Vercel tanpa perlu redeploy), lengkap dengan tombol **Test Kirim Notifikasi WhatsApp**.

---

## 📁 Struktur Direktori

```text
willyoubemine/
├── supabase_schema.sql              # Skrip database SQL lengkap (sessions, questions, submissions, app_config)
├── web/                             # Frontend Web Romantis (Next.js 16 + Tailwind CSS)
│   ├── public/
│   │   └── music.mp3                # Musik latar romantis
│   ├── src/
│   │   ├── app/
│   │   │   ├── api/
│   │   │   │   ├── config/route.ts    # Endpoint sesi aktif, auto-fallback, respon akhir & riwayat surat
│   │   │   │   ├── verify-key/route.ts# Endpoint verifikasi kunci akses kustom per sesi
│   │   │   │   ├── session-answers/route.ts # Endpoint baca ulang jawaban sesi dengan verifikasi kunci akses
│   │   │   │   └── submit/route.ts    # Endpoint simpan jawaban, validasi kunci, anti-spam & notif WA Fonnte
│   │   │   ├── globals.css          # Styling romantis, glassmorphism, animasi hati
│   │   │   ├── layout.tsx           # Layout & Metadata ("Will you be mine?")
│   │   │   └── page.tsx             # Flow utama (Amplop -> Surat -> Pertanyaan -> Akhir + Riwayat)
│   │   ├── components/
│   │   │   ├── FloatingHearts.tsx   # Animasi partikel hati melayang
│   │   │   ├── AudioPlayer.tsx      # Pemutar musik otomatis dengan tombol Mute/Unmute
│   │   │   ├── IntroScreen.tsx      # Amplop surat interaktif, surat pembuka & mode sudah dijawab
│   │   │   ├── QuestionScreen.tsx   # Kartu pertanyaan, badge 1x isi & petunjuk refresh ulang surat
│   │   │   ├── EndingScreen.tsx     # Layar penutup romantis + konfeti perayaan
│   │   │   ├── ProtectedAnswersViewer.tsx # Pembuka rincian jawaban terproteksi kunci akses
│   │   │   └── LetterHistoryModal.tsx # Modal pembaca riwayat surat sebelumnya (privasi terjaga)
│   │   └── lib/
│   │       ├── types.ts             # Definisi TypeScript (AppSession, Question, HistoryLetter, dll.)
│   │       ├── supabase.ts          # Client database Supabase
│   │       └── fonnte.ts            # Modul integrasi Fonnte WhatsApp
│   └── .env.example
├── admin_app/                       # Aplikasi Android Admin (Flutter Material 3)
│   ├── lib/
│   │   ├── main.dart                # Entry point, init intl id_ID, Theme Material 3 & ErrorWidget
│   │   ├── models/                  # AppSession, Question, Submission, AppConfig
│   │   ├── services/                # SupabaseService, AuthService, FonnteService
│   │   ├── screens/
│   │   │   ├── auth_gate.dart       # Gatekeeper autentikasi cold-start & kunci manual
│   │   │   ├── passcode_screen.dart # Layar pembuka kode rahasia (tanpa bocoran kode default)
│   │   │   ├── dashboard_screen.dart# Daftar Sesi, status tayang/jawaban & tombol buat sesi
│   │   │   ├── session_detail_screen.dart # Detail sesi: Pengaturan, Pertanyaan, Jawaban & Reset
│   │   │   ├── question_editor_screen.dart# Editor pertanyaan & percabangan alur
│   │   │   └── config_screen.dart   # Pengaturan lokal: Fonnte WA, Passcode, Cek Koneksi Supabase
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
   - **anon / public key** (contoh: `eyJhbGciOiJIUzI1Ni...` atau `sb_publishable_...`)

---

### Langkah 2: Setup Akun Fonnte (WhatsApp Gateway)
1. Buka [https://fonnte.com](https://fonnte.com) dan daftar akun gratis.
2. Di dashboard Fonnte, scan QR Code menggunakan WhatsApp di HP kamu untuk menghubungkan perangkat.
3. Salin **Token Fonnte** kamu.
4. Masukkan Token Fonnte dan nomor WA tujuan di tab **Pengaturan Global** pada aplikasi Android, lalu klik **Test Kirim Notifikasi WhatsApp Sekarang** untuk memastikan pesan langsung masuk ke WhatsApp kamu.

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
   *(💡 Token Fonnte & Nomor WhatsApp tidak perlu di-hardcode di Vercel karena tersinkronisasi di tabel `app_config` Supabase dan bisa diubah kapan saja langsung dari aplikasi Android)*.
5. Klik **Deploy**!

---

### Langkah 4: Menjalankan & Build Aplikasi Android Admin (Flutter)

```bash
cd admin_app
flutter pub get
flutter run
```
Untuk membuat file APK rilis siap install di HP Android:
```bash
cd admin_app
flutter build apk --release
```
Hasil build APK rilis tersimpan di:
`admin_app/build/app/outputs/flutter-apk/app-release.apk`.

---

## 💡 Cara Pakai Aplikasi Android Admin

1. **Buka Aplikasi**: Masukkan kode autentikasi bawaan **`password123`**.
2. **Hubungkan Supabase (Pengaturan Global)**:
   - Masuk ke tab **Pengaturan Global**.
   - Masukkan **Supabase Project URL** dan **Supabase Anon Key** milikmu.
   - Klik **"Cek Koneksi Supabase"** hingga muncul notifikasi koneksi berhasil.
   - Isi **Token Fonnte**, **Nomor WhatsApp Target**, serta ganti **Kode Autentikasi Admin** sesuai keinginanmu.
   - Klik **"Simpan Pengaturan (Lokal Perangkat)"**.
3. **Kelola & Publish Sesi**:
   - Masuk ke tab **Sesi Pertanyaan** untuk melihat seluruh sesi yang tersinkronisasi dari Supabase.
   - Klik **Buat Sesi Baru (+)** untuk membuat momen baru (misal: *"Ngajak Dinner"*, *"Will You Marry Me? 💍"*).
   - Klik **Buka & Kelola Sesi** untuk menulis surat pembuka, menambah/mengedit pertanyaan & percabangan, serta mengatur toggle **Batasi Hanya 1 Kali Isi**.
   - Klik **Publish ke Web** pada sesi yang ingin kamu tayangkan saat ini (sesi lama yang sudah dijawab otomatis masuk ke menu **Riwayat Surat** di web selama tidak kamu hapus).
4. **Pantau & Kelola Jawaban Masuk**:
   - Buka sesi lalu pilih tab **Jawaban Masuk** untuk membaca rincian jawaban si dia lengkap dengan tanggal & jam pengisian.
   - Salinan jawaban juga otomatis masuk ke WhatsApp kamu via Fonnte.
   - Jika ingin mengulang pengisian suatu sesi, hapus jawabannya (dengan pop-up konfirmasi) atau klik tombol **Reset Jawaban**.

---

## 🌹 Pesan Spesial

> *"Dari jutaan baris kode di dunia, tidak ada yang seindah senyumanmu". Projek ini adalah bukti ketulusan hati sang developer yang dipersembahkan spesial untuk Sondang Anjelina.* ❤️
