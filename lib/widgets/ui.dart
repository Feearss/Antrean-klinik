import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/auth_service.dart';
import '../theme.dart';

/// Komponen UI bersama yang mengikuti desain Figma.

class TombolKembali extends StatelessWidget {
  final VoidCallback? onTap;
  const TombolKembali({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap ?? () => Navigator.maybePop(context),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.arrow_back, size: 20, color: AppColors.text),
        ),
      ),
    );
  }
}

/// Header halaman: tombol kembali (opsional), judul, subjudul, aksi kanan.
class HeaderHalaman extends StatelessWidget {
  final String judul;
  final String? sub;
  final bool kembali;
  final Widget? aksi;
  const HeaderHalaman({
    super.key,
    required this.judul,
    this.sub,
    this.kembali = true,
    this.aksi,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          if (kembali) ...[const TombolKembali(), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: judul_(20)),
                if (sub != null)
                  Text(
                    sub!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
              ],
            ),
          ),
          ?aksi,
        ],
      ),
    );
  }
}

// Alias agar tidak bentrok dengan parameter bernama "judul".
TextStyle judul_(
  double size, {
  Color color = AppColors.text,
  FontWeight weight = FontWeight.w600,
}) => judul(size, color: color, weight: weight);

/// Scaffold standar: header + isi + tombol bawah opsional.
class Halaman extends StatelessWidget {
  final String judul;
  final String? sub;
  final bool kembali;
  final Widget? aksi;
  final Widget body;
  final Widget? bawah;
  const Halaman({
    super.key,
    required this.judul,
    required this.body,
    this.sub,
    this.kembali = true,
    this.aksi,
    this.bawah,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HeaderHalaman(judul: judul, sub: sub, kembali: kembali, aksi: aksi),
            Expanded(child: body),
            if (bawah != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: bawah,
              ),
          ],
        ),
      ),
    );
  }
}

class Kartu extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color warna;
  final Color garis;
  const Kartu({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.warna = Colors.white,
    this.garis = AppColors.border,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: warna,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: garis),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class Lencana extends StatelessWidget {
  final String teks;
  final Color bg;
  final Color fg;
  const Lencana(
    this.teks, {
    super.key,
    this.bg = AppColors.soft,
    this.fg = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teks,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  static (Color, Color) warna(String s) => switch (s) {
    StatusAntrean.terdaftar => (AppColors.warningSoft, AppColors.warning),
    StatusAntrean.dipanggil => (AppColors.infoSoft, AppColors.info),
    StatusAntrean.dibatalkan => (AppColors.dangerSoft, AppColors.danger),
    _ => (AppColors.soft, AppColors.primary),
  };

  static String teks(String s) => switch (s) {
    StatusAntrean.terdaftar => 'Menunggu',
    StatusAntrean.dipanggil => 'Dipanggil',
    StatusAntrean.dibatalkan => 'Dibatalkan',
    _ => 'Selesai',
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = warna(status);
    return Lencana(teks(status), bg: bg, fg: fg);
  }
}

class KotakIkon extends StatelessWidget {
  final IconData ikon;
  final double ukuran;
  final Color bg;
  final Color fg;
  const KotakIkon(
    this.ikon, {
    super.key,
    this.ukuran = 44,
    this.bg = AppColors.soft,
    this.fg = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ukuran * 0.27),
      ),
      child: Icon(ikon, color: fg, size: ukuran * 0.5),
    );
  }
}

class AvatarDokter extends StatelessWidget {
  final String nama;
  final double ukuran;
  const AvatarDokter(this.nama, {super.key, this.ukuran = 52});

  @override
  Widget build(BuildContext context) {
    final bersih = nama.replaceAll(
      RegExp(r'^(dr|drg)\.?\s*', caseSensitive: false),
      '',
    );
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(ukuran * 0.25),
      ),
      alignment: Alignment.center,
      child: Text(
        bersih.isEmpty ? '?' : bersih[0].toUpperCase(),
        style: judul(ukuran * 0.4, color: AppColors.primary),
      ),
    );
  }
}

/// Tombol utama hijau dengan ikon di kanan dan status loading.
class TombolUtama extends StatelessWidget {
  final String label;
  final IconData? ikon;
  final VoidCallback? onPressed;
  final bool loading;
  const TombolUtama(
    this.label, {
    super.key,
    this.ikon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (ikon != null) ...[
                  const SizedBox(width: 8),
                  Icon(ikon, size: 20),
                ],
              ],
            ),
    );
  }
}

/// Tombol sekunder (hijau muda) atau bahaya (merah muda).
class TombolLembut extends StatelessWidget {
  final String label;
  final IconData? ikon;
  final VoidCallback? onPressed;
  final bool bahaya;
  final double tinggi;
  const TombolLembut(
    this.label, {
    super.key,
    this.ikon,
    this.onPressed,
    this.bahaya = false,
    this.tinggi = 48,
  });

  @override
  Widget build(BuildContext context) {
    final bg = bahaya ? AppColors.dangerSoft : AppColors.soft;
    final fg = bahaya ? AppColors.danger : AppColors.primary;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        minimumSize: Size.fromHeight(tinggi),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[Icon(ikon, size: 18), const SizedBox(width: 6)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

/// Label tebal di atas kolom isian, sesuai desain form.
class IsianBerlabel extends StatelessWidget {
  final String label;
  final Widget child;
  const IsianBerlabel(this.label, {super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class BarisInfo extends StatelessWidget {
  final String label;
  final String nilai;
  final TextStyle? gaya;
  const BarisInfo(this.label, this.nilai, {super.key, this.gaya});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              nilai.isEmpty ? '-' : nilai,
              textAlign: TextAlign.right,
              style:
                  gaya ??
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class JudulBagian extends StatelessWidget {
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;
  const JudulBagian(this.teks, {super.key, this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(teks, style: judul(17))),
          if (aksi != null)
            GestureDetector(
              onTap: onAksi,
              child: Text(
                aksi!,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Status kosong (desain "Belum Ada Antrean / Riwayat").
class StatusKosong extends StatelessWidget {
  final String judul;
  final String pesan;
  final IconData ikon;
  const StatusKosong({
    super.key,
    required this.judul,
    required this.pesan,
    this.ikon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Kartu(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Icon(ikon, size: 30, color: AppColors.muted),
              const SizedBox(height: 10),
              Text(
                judul,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Memuat extends StatelessWidget {
  const Memuat({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Kartu(
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.splash,
              ),
            ),
            SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Memuat Data Klinik...',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Mohon tunggu sebentar.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GagalMemuat extends StatelessWidget {
  final Object error;
  const GagalMemuat(this.error, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Kartu(
        warna: AppColors.dangerSoft,
        garis: const Color(0xFFFECACA),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.wifi_off, color: AppColors.danger),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gagal Memuat Data',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                  Text(
                    AuthService.pesanError(error),
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KolomCari extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  const KolomCari({super.key, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search, color: AppColors.muted),
        isDense: true,
      ),
    );
  }
}

void tampilPesan(BuildContext context, String pesan, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? AppColors.danger : AppColors.text,
      ),
    );
}

Future<bool> konfirmasi(
  BuildContext context,
  String judulDialog,
  String isi, {
  String ya = 'Ya',
  bool bahaya = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(judulDialog, style: judul(18)),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal', style: TextStyle(color: AppColors.muted)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(90, 40),
            backgroundColor: bahaya ? AppColors.danger : AppColors.primary,
          ),
          onPressed: () => Navigator.pop(c, true),
          child: Text(ya),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Validator form.
class Validasi {
  static String? wajib(String? v, String nama) =>
      (v == null || v.trim().isEmpty) ? '$nama wajib diisi' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v.trim());
    return ok ? null : 'Format email tidak valid';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 8) return 'Kata sandi minimal 8 karakter';
    return null;
  }

  static String? noHp(String? v) {
    if (v == null || v.trim().isEmpty) return 'Nomor telepon wajib diisi';
    final ok = RegExp(r'^(\+62|62|0)8[0-9]{7,11}$')
        .hasMatch(v.trim().replaceAll('-', ''));
    return ok ? null : 'Nomor telepon tidak valid (contoh: 081234567890)';
  }

  static String? nik(String? v) {
    if (v == null || v.trim().isEmpty) return 'NIK wajib diisi';
    return RegExp(r'^\d{16}$').hasMatch(v.trim())
        ? null
        : 'NIK harus 16 digit angka';
  }
}

/// Bintang rating (tampilan atau pilihan bila [onPilih] diisi).
class BarisBintang extends StatelessWidget {
  final int nilai;
  final double ukuran;
  final ValueChanged<int>? onPilih;
  const BarisBintang(this.nilai, {super.key, this.ukuran = 18, this.onPilih});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            onTap: onPilih == null ? null : () => onPilih!(i),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: onPilih == null ? 0 : 4,
              ),
              child: Icon(
                i <= nilai ? Icons.star_rounded : Icons.star_outline_rounded,
                size: ukuran,
                color: const Color(0xFFF59E0B),
              ),
            ),
          ),
      ],
    );
  }
}

/// Lencana rating "★ 4.9 (142 Ulasan)".
class LencanaRating extends StatelessWidget {
  final double rata;
  final int jumlah;
  const LencanaRating(this.rata, this.jumlah, {super.key});

  @override
  Widget build(BuildContext context) => Lencana(
    jumlah == 0
        ? '★ Belum ada ulasan'
        : '★ ${rata.toStringAsFixed(1)} ($jumlah Ulasan)',
  );
}

/// Daftar menu dalam satu kartu (Profil, Menu Lainnya).
class KartuMenu extends StatelessWidget {
  final List<(String, IconData, VoidCallback)> menu;
  const KartuMenu(this.menu, {super.key});

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < menu.length; i++) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 2,
              ),
              leading: KotakIkon(menu[i].$2, ukuran: 38),
              title: Text(
                menu[i].$1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: menu[i].$3,
            ),
            if (i < menu.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

/// Dialog informasi dua tombol (desain overlay).
Future<bool> dialogAksi(
  BuildContext context, {
  required String judulDialog,
  required String isi,
  String tutup = 'Tutup',
  String? aksi,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judulDialog, style: judul(18)),
            const SizedBox(height: 10),
            Text(
              isi,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TombolLembut(
                    tutup,
                    onPressed: () => Navigator.pop(c, false),
                  ),
                ),
                if (aksi != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(aksi),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return r ?? false;
}

/// Kotak teks hijau muda berisi info singkat.
class KotakInfo extends StatelessWidget {
  final String teks;
  final bool bahaya;
  const KotakInfo(this.teks, {super.key, this.bahaya = false});

  @override
  Widget build(BuildContext context) {
    final fg = bahaya ? AppColors.danger : AppColors.primary;
    return Kartu(
      warna: bahaya ? AppColors.dangerSoft : AppColors.soft,
      garis: bahaya ? const Color(0xFFFECACA) : AppColors.softBorder,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            bahaya ? Icons.error_outline : Icons.info_outline,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: TextStyle(fontSize: 12, color: fg, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab bersegmen (Mendatang / Selesai / Dibatalkan).
class TabSegmen extends StatelessWidget {
  final List<String> label;
  final int pilih;
  final ValueChanged<int> onPilih;
  const TabSegmen({
    super.key,
    required this.label,
    required this.pilih,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (var i = 0; i < label.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onPilih(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: i == pilih ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label[i],
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: i == pilih ? Colors.white : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dua tombol berdampingan Batal / Simpan pada form.
class TombolBatalSimpan extends StatelessWidget {
  final String simpan;
  final bool loading;
  final VoidCallback onSimpan;
  const TombolBatalSimpan({
    super.key,
    this.simpan = 'Simpan',
    required this.loading,
    required this.onSimpan,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.text,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TombolUtama(simpan, loading: loading, onPressed: onSimpan),
        ),
      ],
    );
  }
}

/// Menjalankan aksi async dengan pesan sukses / gagal.
Future<bool> jalankan(
  BuildContext context,
  Future<void> Function() aksi, {
  String? sukses,
}) async {
  try {
    await aksi();
    if (context.mounted && sukses != null) tampilPesan(context, sukses);
    return true;
  } catch (e) {
    if (context.mounted) {
      tampilPesan(context, AuthService.pesanError(e), error: true);
    }
    return false;
  }
}

/// Header hijau di beranda pasien/dokter.
Widget kolomLabel(String label, String nilai) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      const SizedBox(height: 3),
      Text(
        nilai.isEmpty ? '-' : nilai,
        style: const TextStyle(fontSize: 14, height: 1.5),
      ),
    ],
  ),
);
