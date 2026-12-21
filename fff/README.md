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

### Fitur tambahan (di luar tugas, mengikuti desain Figma)

| Fitur | Implementasi |
|---|---|
| Role Dokter | Akun dibuat admin (Dokter → Tambah: email, username, kata sandi awal). Dokter masuk lewat **Portal Internal → Dokter** dengan username atau email. Dasbor, jadwal, antrean pasiennya, riwayat pemeriksaan, profil. |
| Rekam medis | Dokter memeriksa pasien dalam 4 langkah (anamnesis & vital, diagnosis, tindakan, resep) + surat keterangan sakit + surat rujukan, lalu antrean otomatis selesai. Pasien melihat hasil, resep digital, dan mengunduh/mencetak PDF. |
| Mode Guest | Lihat poli, dokter, jadwal tanpa login; reservasi meminta login. |
| Verifikasi OTP email | Kode 6 digit saat daftar (lihat bagian "Kode OTP email"). |
| Lupa / ubah kata sandi | Lupa sandi mengirim tautan reset Firebase ke email. Ubah sandi di Profil (perlu sandi lama). |
| Ubah jadwal & pembatalan | Pasien bisa ubah jadwal atau batal (dengan alasan) selama status masih terdaftar dan paling lambat 2 jam sebelum praktik. Admin bisa batal manual. |
| Validasi reservasi | Reservasi baru berstatus "Perlu Validasi"; admin mengonfirmasi di tab **Reservasi**. |
| Panggil ulang / lewati | Admin → Lainnya → Antrean & Panggilan. |
| Anggota keluarga | Pasien menambah anggota keluarga (dapat No. RM sendiri) dan memesan untuk mereka. |
| Informasi kesehatan & kontak darurat | Di Profil pasien; terlihat oleh dokter dan admin. |
| Notifikasi inbox | Lonceng di beranda; notifikasi saat reservasi dikonfirmasi, dipanggil, dibatalkan, hasil pemeriksaan, balasan keluhan/ulasan. Muncul juga sebagai notifikasi lokal saat aplikasi terbuka. |
| Rating & ulasan | Pasien memberi bintang 1–5 setelah selesai; rating tampil di detail dokter; admin membalas. |
| Keluhan | Pasien mengirim keluhan; admin menandai selesai + tanggapan. |
| Laporan & ekspor | Admin → Lainnya → Laporan: statistik bulan ini, detail per bulan, ekspor **PDF** dan **Excel**. |
| Admin lain | Tambah/edit pasien tanpa akun, dokter & poli aktif/nonaktif, hari libur klinik (tanggal libur tidak bisa dipesan). |

### Daftar layar
Splash, Onboarding, Pilih Portal, Login Pasien, Login Internal (Admin/Dokter),
Daftar Akun, Verifikasi OTP, Lengkapi Profil, Lupa / Ubah Kata Sandi,
Guest (beranda, poli, dokter, akun), Beranda Pasien, Daftar Poli, Pilih Dokter,
Detail Dokter, Pilih Jadwal, Konfirmasi Reservasi, Reservasi Berhasil, Tiket
(QR), Reservasi Saya, Detail Reservasi, Ubah Jadwal, Batalkan Janji, Antrean
Real-time, Riwayat Kunjungan, Hasil Pemeriksaan, Resep Digital, Pratinjau PDF,
Ulasan, Notifikasi, Profil, Edit Profil, Informasi Kesehatan, Kontak Darurat,
Anggota Keluarga, Keluhan, Pengingat; Dokter: Dasbor, Jadwal, Antrean, Detail
Pasien, Riwayat Medis, Pemeriksaan 1–4, Surat Sakit, Rujukan, Ringkasan,
Riwayat Pemeriksaan, Profil; Admin: Dasbor, Pasien (+ detail, tambah, edit),
Dokter (+ form), Reservasi (+ validasi), Antrean & Panggil, Poli, Jadwal, Hari
Libur, Laporan (+ detail & ekspor), Rating & Ulasan, Keluhan.

## Struktur kode

```
lib/
  main.dart                 inisialisasi + AuthGate (arahkan sesuai role)
  config.dart               pengaturan EmailJS untuk OTP
  theme.dart                nama klinik, warna, font, tema
  models/models.dart        semua model data + status
  services/
    auth_service.dart       login pasien/staf, daftar, OTP, sandi, akun dokter
    db_service.dart         semua query & transaksi Firestore
    dokumen_service.dart    PDF (hasil, surat, rujukan, laporan) & Excel
    notification_service.dart  notifikasi lokal
  screens/auth/             splash, onboarding, portal, login, daftar, OTP, sandi
  screens/guest/            mode tamu
  screens/pasien/           beranda, reservasi, ubah/batal, riwayat, profil lanjutan
  screens/dokter/           beranda dokter, alur pemeriksaan
  screens/umum/             notifikasi, hasil pemeriksaan & PDF, ulasan
  screens/admin/            dasbor, pasien, dokter, reservasi, antrean, layanan & laporan
  widgets/                  komponen UI bersama, validator, data klinik
assets/google_fonts/        font offline (dipakai juga di PDF)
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
   `firestore.rules`, lalu **Publish**. Ulangi setiap kali file ini berubah.
   Bila muncul error "requires an index", klik tautan di pesan error untuk
   membuat indeks yang diminta.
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
   - `aktif` (boolean): `true`
3. Di aplikasi tekan **Portal Internal → Admin Klinik** lalu login dengan email. Buka **Lainnya → Data Poli**,
   tekan **Isi data poli awal**, lalu tambahkan dokter dan jadwal praktik.

## Akun dokter

Admin → tab **Dokter** → Tambah / Edit → bagian **Akun Login Dokter**: isi email,
username, dan kata sandi awal (min. 8 karakter). Akun dibuat tanpa membuat admin
keluar. Admin tidak bisa melihat atau mengganti sandi dokter langsung; gunakan
tombol **Kirim Email Reset Kata Sandi**. Menonaktifkan atau menghapus dokter
juga menonaktifkan akunnya.

## Kode OTP email

Secara bawaan aplikasi berjalan dalam **mode demo**: kode OTP ditampilkan di
layar verifikasi (cocok untuk presentasi). Agar kode benar-benar dikirim ke
email:

1. Daftar gratis di https://www.emailjs.com, tambahkan **Email Service** (mis. Gmail).
2. Buat **Email Template** dengan To Email `{{to_email}}` dan isi yang memakai
   `{{to_name}}`, `{{otp}}`, `{{menit}}`.
3. Account → Security: aktifkan **Allow EmailJS API for non-browser applications**.
4. Isi `emailjsServiceId`, `emailjsTemplateId`, `emailjsPublicKey` (dan
   `emailjsPrivateKey` bila Strict mode aktif) di `lib/config.dart`.

Catatan: OTP diperiksa di aplikasi (hash disimpan di koleksi `otp`), jadi ini
verifikasi sederhana untuk tugas, bukan keamanan setara server.

## Struktur data Firestore

| Koleksi | Field utama |
|---|---|
| `users/{uid}` | nama, email, noHp, nik, jenisKelamin, tanggalLahir, alamat, noRm, role (`admin`/`dokter`/`pasien`), aktif, emailTerverifikasi, punyaAkun, dokterId, username, data kesehatan, kontak darurat, createdAt |
| `users/{uid}/keluarga/{id}` | nama, hubungan, nik, jenisKelamin, tanggalLahir, noRm |
| `usernames/{username}` | email, uid (login staf dengan username) |
| `otp/{uid}` | hash kode, kedaluwarsa, percobaan |
| `poli/{id}` | nama, deskripsi, jamOperasional, urutan, aktif |
| `dokter/{id}` | nama, namaLower, spesialisasi, poliId, poliNama, noHp, tentang, sip, aktif, uid, email, username |
| `jadwal/{id}` | dokterId, dokterNama, poliId, poliNama, hari (daftar hari), jamMulai, jamSelesai, kuota |
| `antrean/{id}` | kodeBooking, pasienId, pasienNama, noRm, jadwalId, dokterId, dokterNama, poliNama, tanggal (yyyy-MM-dd), jamMulai, jamSelesai, nomor, keluhan, status (+ `dibatalkan`), keluargaId, dikonfirmasi, dilewati, alasanBatal, dibatalkanOleh, pemeriksaanId, diulas, createdAt, updatedAt |
| `pemeriksaan/{id}` | antreanId, pasien, dokter, anamnesis, tanda vital, diagnosis, tindakan, resep, surat sakit, rujukan |
| `ulasan/{antreanId}` | bintang, komentar, dokterId, balasan |
| `keluhan/{id}` | pasienId, judul, isi, status (`diproses`/`selesai`), tanggapan |
| `notifikasi/{id}` | userId, judul, isi, jenis, refId, dibaca |
| `libur/{yyyy-MM-dd}` | tanggal, keterangan |
| `sesi/{jadwalId_tanggal}` | jumlah (nomor terakhir), dipanggil (nomor yang sedang dipanggil) |
| `counter/{id}` | nilai. `rm_{tahun}` untuk No. RM, `booking_{yyMM}` untuk kode booking |

## Catatan perbedaan dengan desain Figma

- Nama di desain "Klinik MMC"; aplikasi memakai "Klinik MNC" (ubah `namaKlinik` di `lib/theme.dart` bila perlu).
- Lupa kata sandi di desain memakai OTP; di aplikasi memakai tautan reset email Firebase, karena mengganti sandi lewat OTP butuh server. Layar "Buat Kata Sandi Baru" dipakai untuk **Ubah Kata Sandi** di Profil.
- Hal yang ditebak karena tidak jelas di desain: aturan batas 2 jam untuk ubah/batal, reservasi menunggu validasi admin, "Lewati" hanya menandai antrean (status tetap terdaftar), dokter bisa memanggil & menyelesaikan pasiennya sendiri.
