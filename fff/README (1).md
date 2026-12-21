# Klinik MNC – Reservasi dan Antrean Klinik

Aplikasi mobile Flutter + Firebase (Authentication + Cloud Firestore) untuk
tugas kelompok Pemrograman Mobile, judul no. 14 "Reservasi dan Antrean Klinik".
Tampilan mengikuti desain Figma kelompok (palet hijau, font Lexend / Inter /
JetBrains Mono).

## Fitur

| Kebutuhan tugas | Implementasi |
|---|---|
| Role Admin & Pasien | Koleksi `users` dengan field `role`. Pasien daftar sendiri (dapat No. RM otomatis), admin dibuat langsung di Firebase. |
| Login tetap tersimpan | Sesi Firebase Auth tersimpan di perangkat; aplikasi langsung masuk ke beranda sesuai role. |
| Master Dokter (CRUD) | Admin → tab **Dokter** (tambah, ubah, hapus, cari). |
| Master Jadwal praktik (CRUD) | Admin → **Lainnya → Jadwal Praktik** (dokter, beberapa hari, jam, kuota). |
| Referensi Poli | Admin → **Lainnya → Data Poli** (tombol isi data awal: Umum, Gigi, Fisioterapi, Anak). |
| Transaksi Antrean | Pasien buat reservasi → nomor antrean otomatis per jadwal per tanggal + kode booking + QR. Status `terdaftar → dipanggil → selesai`, admin hanya bisa maju satu langkah. |
| Riwayat | Pasien melihat reservasi & riwayat kunjungannya; admin melihat semua antrean. |
| Antrean real-time | Pasien melihat nomor yang sedang dipanggil dan perkiraan waktu tunggu. |
| Notifikasi lokal | Notifikasi konfirmasi saat reservasi dibuat + pengingat sebelum jam praktik (30 menit – 1 hari, diatur di Profil → Pengingat). |
| Pencarian | Poli, riwayat kunjungan (pasien); pasien, dokter, jadwal, antrean (admin). |
| Ringkasan admin | Dasbor: total pasien, dokter, reservasi hari ini, antrean aktif, jumlah antrean per status, grafik 6 hari, statistik poli. |
| Validasi & list kosong | Semua form tervalidasi; setiap daftar punya pesan saat kosong. |

### Daftar layar
Splash, Onboarding, Pilih Portal, Login Pasien, Login Admin, Daftar Akun,
Beranda Pasien, Daftar Poli, Detail Poli, Pilih Dokter, Detail Dokter,
Pilih Jadwal, Konfirmasi Reservasi, Reservasi Berhasil, Tiket (QR),
Reservasi Saya, Detail Reservasi, Antrean Real-time, Riwayat Kunjungan,
Profil, Edit Profil, Pengaturan Pengingat, Dasbor Admin, Data Pasien,
Data Dokter + Form, Kelola Antrean, Panggil Pasien, Data Poli, Jadwal Praktik
+ Form, Laporan.

## Struktur kode

```
lib/
  main.dart                 inisialisasi + AuthGate (splash, onboarding, arahkan sesuai role)
  theme.dart                nama klinik, warna, font, tema
  models/models.dart        UserProfile, Poli, Dokter, Jadwal, Antrean, status
  services/
    auth_service.dart       login, daftar, reset sandi, logout, profil
    db_service.dart         semua query & transaksi Firestore
    notification_service.dart  notifikasi lokal pengingat jadwal
  screens/auth/             splash, onboarding, portal, login, daftar
  screens/pasien/           beranda, poli & dokter, reservasi, tiket, antrean, riwayat, profil
  screens/admin/            dasbor, pasien, dokter, antrean, lainnya (poli, jadwal, laporan)
  widgets/ui.dart           komponen UI bersama + validator
  widgets/data_klinik.dart  gabungan data poli/dokter/jadwal
assets/google_fonts/        font Lexend, Inter, JetBrains Mono (offline)
firestore.rules             aturan keamanan Firestore
```

## Cara menjalankan

1. **Buat project Firebase** di https://console.firebase.google.com
   - Build → **Authentication** → Get started → aktifkan **Email/Password**.
   - Build → **Firestore Database** → Create database (lokasi `asia-southeast2` / Jakarta).
2. **Hubungkan aplikasi ke Firebase** (di folder proyek ini):
   ```
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Pilih project tadi dan platform **android**. Perintah ini menimpa
   `lib/firebase_options.dart` dan menambah `android/app/google-services.json`.
3. **Pasang aturan keamanan**: buka Firestore → tab **Rules**, salin isi
   `firestore.rules`, lalu **Publish**.
4. **Jalankan** (butuh Flutter 3.50 atau lebih baru):
   ```
   flutter pub get
   flutter run
   ```
   Pada Android 13+, izinkan notifikasi saat diminta agar pengingat muncul.

## Membuat akun admin

Admin tidak bisa mendaftar dari aplikasi. Buat langsung di Firebase:

1. Authentication → **Add user** → isi email & kata sandi admin. Salin **User UID**-nya.
2. Firestore → koleksi `users` → **Add document** dengan Document ID = UID tadi, isi field:
   - `nama` (string): `Admin Klinik`
   - `email` (string): email admin
   - `noHp` (string): `081234567890`
   - `role` (string): `admin`
3. Di aplikasi pilih **Admin Klinik** lalu login. Buka **Lainnya → Data Poli**,
   tekan **Isi data poli awal**, lalu tambahkan dokter dan jadwal praktik.

## Struktur data Firestore

| Koleksi | Field utama |
|---|---|
| `users/{uid}` | nama, email, noHp, nik, jenisKelamin, tanggalLahir, alamat, noRm, role (`admin`/`pasien`), createdAt |
| `poli/{id}` | nama, deskripsi, jamOperasional, urutan |
| `dokter/{id}` | nama, namaLower, spesialisasi, poliId, poliNama, noHp, tentang |
| `jadwal/{id}` | dokterId, dokterNama, poliId, poliNama, hari (daftar hari), jamMulai, jamSelesai, kuota |
| `antrean/{id}` | kodeBooking, pasienId, pasienNama, noRm, jadwalId, dokterId, dokterNama, poliNama, tanggal (yyyy-MM-dd), jamMulai, jamSelesai, nomor, keluhan, status, createdAt, updatedAt |
| `sesi/{jadwalId_tanggal}` | jumlah (nomor terakhir), dipanggil (nomor yang sedang dipanggil) |
| `counter/{id}` | nilai. `rm_{tahun}` untuk No. RM, `booking_{yyMM}` untuk kode booking |

## Catatan perbedaan dengan desain Figma

- Nama di desain "Klinik MMC"; aplikasi memakai "Klinik MNC" (ubah `namaKlinik` di `lib/theme.dart` bila perlu).
- Opsi "Guest" di halaman portal diganti "Admin Klinik", karena tugas hanya meminta role Admin dan Pasien.
- Alur di luar lingkup tugas tidak dibuat: role Dokter, rating, keluhan/ulasan, OTP, rekam medis, dan pembatalan reservasi.
