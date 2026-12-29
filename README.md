# RawatKebun Frontend (Flutter Mobile)

Aplikasi mobile Android berbasis **Flutter** untuk mencatat koleksi tanaman, memantau jadwal siram otomatis, melihat foto & rekomendasi perawatan setiap jenis tumbuhan, terhubung ke Google Calendar, mengirim pengingat notifikasi lokal, dan berkonsultasi dengan Asisten Kebun AI.

Dibuat untuk memenuhi **Tugas Besar Mata Kuliah Pemrograman IV (Pemrograman Mobile)** — D4 Teknik Informatika, Universitas Logistik dan Bisnis Internasional (ULBI).

## Tim Pengembang

| Nama | NPM | Peran |
| :--- | :--- | :--- |
| Zahra Nur'azijah Lutfiani | 714240052 | Auth/JWT, Session & Notifikasi Lokal, DevOps |
| Keyla Sun | 714240048 | Kebun UI/UX, CRUD Plants, Foto Tanaman & Google Calendar |

## URL API & Akun Demo

- **Base URL API:** `https://rawatkebun-backend-production.up.railway.app` *(perbarui di `lib/config/app_config.dart` atau lewat `--dart-define=API_BASE_URL=...`)*
- **Username Demo:** `demo`
- **Password Demo:** `demo123`
- **Link Video Demo:** *(isi setelah video demo diunggah ke YouTube/Google Drive)*

## Fitur Utama

- **Autentikasi & Sesi:** Register, Login (3 skenario: sukses, salah kredensial, server tak terjangkau), auto-login dengan JWT + `shared_preferences`, penanganan sesi 401, dan Logout berkonfirmasi.
- **CRUD Tanaman via Dio REST API:** Tambah, Lihat Detail, Ubah, Hapus, serta tombol cepat **Siram Sekarang** dengan auto-refresh dan validasi form ketat.
- **Foto Setiap Jenis Tumbuhan:** Foto preset untuk `Indoor`, `Outdoor`, dan `Hidroponik`, plus dukungan ambil foto dari kamera/galeri atau URL gambar.
- **Rekomendasi Perawatan Tiap Tumbuhan:** Panduan cahaya, penyiraman, pemupukan, media tanam, penanganan kondisi, serta *checklist* perawatan interaktif.
- **Connect Google Calendar:** Simpan jadwal siram berulang langsung via tombol instan Google Calendar atau sinkronisasi Google Calendar REST API (OAuth2).
- **Asisten Kebun AI:** Konsultasi perawatan tanaman berbasis konteks koleksi kebun pengguna.
- **Profil Tim & Tentang Aplikasi:** Halaman data diri anggota kelompok dan informasi aplikasi.

## Cara Menjalankan & Pengujian

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Untuk uji cepat dengan backend lokal melalui USB (`scrcpy`):

```bash
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Untuk build APK release dengan URL API tertentu:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR-RAILWAY-URL.up.railway.app
```

Sebelum push ke GitHub atau mengompres ZIP tugas besar:

```bash
flutter clean
```
