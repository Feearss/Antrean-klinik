import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../services/dokumen_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../pasien/profil_lanjutan_screen.dart';
import 'antrean_admin_screen.dart';

/// 48 - Manajemen Reservasi: validasi & kelola seluruh janji temu.
class ReservasiAdminScreen extends StatefulWidget {
  const ReservasiAdminScreen({super.key});

  @override
  State<ReservasiAdminScreen> createState() => _ReservasiAdminScreenState();
}

class _ReservasiAdminScreenState extends State<ReservasiAdminScreen> {
  int _tab = 0; // Perlu Validasi, Dikonfirmasi, Dibatalkan, Semua
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Manajemen Reservasi',
      sub: 'Validasi & kelola seluruh janji temu pasien',
      kembali: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: KolomCari(
              hint: 'Cari kode booking, pasien, atau dokter',
              onChanged: (v) => setState(() => _cari = v.trim().toLowerCase()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: TabSegmen(
              label: const ['Validasi', 'Dikonfirmasi', 'Batal', 'Semua'],
              pilih: _tab,
              onPilih: (i) => setState(() => _tab = i),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Antrean>>(
              stream: DbService.instance.semuaAntrean(),
              builder: (context, s) {
                if (s.hasError) return GagalMemuat(s.error!);
                if (!s.hasData) return const Memuat();
                final list = s.data!.where((a) {
                  final ok = switch (_tab) {
                    0 => a.aktif && !a.dikonfirmasi,
                    1 => !a.batal && a.dikonfirmasi,
                    2 => a.batal,
                    _ => true,
                  };
                  if (!ok) return false;
                  if (_cari.isEmpty) return true;
                  return a.kodeBooking.toLowerCase().contains(_cari) ||
                      a.pasienNama.toLowerCase().contains(_cari) ||
                      a.dokterNama.toLowerCase().contains(_cari) ||
                      a.noRm.toLowerCase().contains(_cari);
                }).toList();
                if (_tab == 0) {
                  list.sort((a, b) => a.tanggal.compareTo(b.tanggal));
                }
                if (list.isEmpty) {
                  return StatusKosong(
                    judul: _tab == 0
                        ? 'Semua Reservasi Sudah Divalidasi'
                        : 'Tidak Ada Reservasi',
                    pesan: 'Belum ada reservasi pada daftar ini.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _KartuReservasiAdmin(a: list[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuReservasiAdmin extends StatelessWidget {
  final Antrean a;
  const _KartuReservasiAdmin({required this.a});

  @override
  Widget build(BuildContext context) {
    final Widget lencana = a.batal
        ? const Lencana(
            'Dibatalkan',
            bg: AppColors.dangerSoft,
            fg: AppColors.danger,
          )
        : a.selesai
        ? const Lencana('Selesai')
        : a.dikonfirmasi
        ? Lencana('Dikonfirmasi (${a.kode})')
        : const Lencana(
            'Perlu Validasi',
            bg: AppColors.warningSoft,
            fg: AppColors.warning,
          );
    return Kartu(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ValidasiReservasiScreen(antreanId: a.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(a.kodeBooking, style: mono(12)),
              const Spacer(),
              lencana,
            ],
          ),
          const SizedBox(height: 6),
          Text(a.pasienNama, style: judul(16)),
          Text(
            '${a.poliNama} • ${a.dokterNama} • ${formatTanggalPendek(a.tanggal)}, ${a.jamMulai}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// 49 - Validasi / Detail Reservasi (Admin)
class ValidasiReservasiScreen extends StatelessWidget {
  final String antreanId;
  const ValidasiReservasiScreen({super.key, required this.antreanId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Antrean?>(
      stream: DbService.instance.antreanStream(antreanId),
      builder: (context, s) {
        final a = s.data;
        return Halaman(
          judul: 'Validasi Reservasi',
          bawah: a == null || !a.aktif
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!a.dikonfirmasi)
                      TombolUtama(
                        'Konfirmasi & Terbitkan Antrean',
                        onPressed: () => jalankan(
                          context,
                          () => DbService.instance.konfirmasiReservasi(a),
                          sukses: 'Reservasi ${a.kodeBooking} dikonfirmasi.',
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TombolLembut(
                            'Kelola Antrean',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AntreanAdminScreen(kembali: true),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (a.status == StatusAntrean.terdaftar)
                          Expanded(
                            child: TombolLembut(
                              'Batalkan Manual',
                              bahaya: true,
                              onPressed: () => _batal(context, a),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
          body: s.hasError
              ? GagalMemuat(s.error!)
              : a == null
              ? const Memuat()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Kartu(
                      child: Column(
                        children: [
                          BarisInfo(
                            'Kode Booking',
                            a.kodeBooking,
                            gaya: mono(13),
                          ),
                          BarisInfo('Pasien', '${a.pasienNama} (${a.noRm})'),
                          BarisInfo(
                            'Poli & Dokter',
                            '${a.poliNama} • ${a.dokterNama}',
                          ),
                          BarisInfo(
                            'Jadwal',
                            '${formatTanggalPanjang(a.tanggal)} • ${a.jamMulai} WIB',
                          ),
                          BarisInfo('Nomor Antrean', a.kode, gaya: mono(13)),
                          BarisInfo(
                            'Keluhan',
                            a.keluhan,
                            gaya: const TextStyle(fontSize: 13),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                const Text(
                                  'Status',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const Spacer(),
                                StatusBadge(a.status),
                                if (a.aktif) ...[
                                  const SizedBox(width: 6),
                                  a.dikonfirmasi
                                      ? const Lencana('Tervalidasi')
                                      : const Lencana(
                                          'Perlu Validasi',
                                          bg: AppColors.warningSoft,
                                          fg: AppColors.warning,
                                        ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (a.batal) ...[
                      const SizedBox(height: 12),
                      KotakInfo(
                        'Dibatalkan oleh ${a.dibatalkanOleh}. Alasan: ${a.alasanBatal.isEmpty ? '-' : a.alasanBatal}',
                        bahaya: true,
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  Future<void> _batal(BuildContext context, Antrean a) async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Batalkan ${a.kodeBooking}?', style: judul(18)),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(
            hintText: 'Alasan pembatalan (wajib)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Tutup'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(100, 40),
            ),
            onPressed: () => Navigator.pop(d, c.text.trim().isNotEmpty),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await jalankan(
        context,
        () => DbService.instance.batalkan(a, c.text.trim(), olehAdmin: true),
        sukses: 'Reservasi dibatalkan dan pasien diberi tahu.',
      );
    }
  }
}

/// 52 - Rating & Ulasan Pasien
class UlasanAdminScreen extends StatelessWidget {
  const UlasanAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Rating & Ulasan Pasien',
      body: StreamBuilder<List<Ulasan>>(
        stream: DbService.instance.semuaUlasan(),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          final (rata, n) = ringkasRating(s.data!);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Kartu(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rata-rata Klinik',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(
                            '${rata.toStringAsFixed(1)} / 5.0',
                            style: judul(
                              24,
                              color: AppColors.primary,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Lencana('$n Ulasan'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (s.data!.isEmpty)
                const StatusKosong(
                  ikon: Icons.star_outline,
                  judul: 'Belum Ada Ulasan',
                  pesan: 'Ulasan pasien setelah pemeriksaan selesai akan muncul di sini.',
                )
              else
                for (final u in s.data!) ...[
                  Kartu(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                u.pasienNama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Lencana(
                              '★ ${u.bintang}.0',
                              bg: AppColors.warningSoft,
                              fg: AppColors.warning,
                            ),
                          ],
                        ),
                        Text(
                          '${u.dokterNama} • ${u.poliNama}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"${u.komentar}"',
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 6),
                        if (u.balasan.isNotEmpty)
                          KotakInfo('Balasan klinik: ${u.balasan}')
                        else
                          GestureDetector(
                            onTap: () => _balas(context, u),
                            child: const Text(
                              'Balas Ulasan',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          );
        },
      ),
    );
  }

  /// Overlay • Balas Ulasan
  Future<void> _balas(BuildContext context, Ulasan u) async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Balas Ulasan', style: judul(18)),
        content: TextField(
          controller: c,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Tulis balasan untuk ${u.pasienNama}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Tutup'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(90, 40)),
            onPressed: () => Navigator.pop(d, c.text.trim().isNotEmpty),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await jalankan(
        context,
        () => DbService.instance.balasUlasan(u, c.text),
        sukses: 'Balasan terkirim ke pasien.',
      );
    }
  }
}

/// 53 - Manajemen Keluhan
class KeluhanAdminScreen extends StatelessWidget {
  const KeluhanAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Manajemen Keluhan',
      body: StreamBuilder<List<Keluhan>>(
        stream: DbService.instance.semuaKeluhan(),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          if (s.data!.isEmpty) {
            return const StatusKosong(
              ikon: Icons.feedback_outlined,
              judul: 'Belum Ada Keluhan',
              pesan: 'Keluhan yang dikirim pasien dari menu Profil akan muncul di sini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: s.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final k = s.data![i];
              return KartuKeluhan(
                keluhan: k,
                aksi: k.status == Keluhan.selesai
                    ? null
                    : FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                        ),
                        onPressed: () => _selesai(context, k),
                        child: const Text('Tandai Selesai'),
                      ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _selesai(BuildContext context, Keluhan k) async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Tandai Keluhan Selesai', style: judul(18)),
        content: TextField(
          controller: c,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tanggapan untuk pasien (opsional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Tutup'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(90, 40)),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await jalankan(
        context,
        () => DbService.instance.selesaikanKeluhan(k, c.text),
        sukses: 'Keluhan ditandai selesai.',
      );
    }
  }
}

/// Hari Libur Klinik (dipakai di jadwal dokter dan pemilihan tanggal reservasi).
class LiburAdminScreen extends StatelessWidget {
  const LiburAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Hari Libur Klinik',
      sub: 'Tanggal libur tidak dapat dipilih untuk reservasi',
      aksi: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const StadiumBorder(),
        ),
        onPressed: () => _tambah(context),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Libur'),
      ),
      body: StreamBuilder<List<Libur>>(
        stream: DbService.instance.liburStream(),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          if (s.data!.isEmpty) {
            return const StatusKosong(
              ikon: Icons.event_available,
              judul: 'Belum Ada Hari Libur',
              pesan:
                  'Tambahkan tanggal libur nasional atau cuti bersama klinik.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: s.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final l = s.data![i];
              return Kartu(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatTanggalPanjang(l.tanggal),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(l.keterangan, style: judul(16)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.danger,
                      ),
                      onPressed: () => jalankan(
                        context,
                        () => DbService.instance.hapusLibur(l.tanggal),
                        sukses: 'Hari libur dihapus.',
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _tambah(BuildContext context) async {
    final now = DateTime.now();
    final t = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (t == null || !context.mounted) return;
    final c = TextEditingController(text: 'Hari Libur Nasional');
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Libur ${DateFormat('d MMM yyyy', 'id_ID').format(t)}',
          style: judul(18),
        ),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: 'Keterangan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(90, 40)),
            onPressed: () => Navigator.pop(d, c.text.trim().isNotEmpty),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await jalankan(
        context,
        () => DbService.instance.simpanLibur(t, c.text),
        sukses: 'Hari libur ditambahkan.',
      );
    }
  }
}

/// 54 - Laporan & Statistik
class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final bulan = DateFormat('yyyy-MM').format(now);
    final hariIni = formatYmd(now);
    return Halaman(
      judul: 'Laporan & Statistik',
      bawah: TombolUtama(
        'Buka Detail & Ekspor Laporan',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DetailLaporanScreen()),
        ),
      ),
      body: StreamBuilder<List<Antrean>>(
        stream: DbService.instance.semuaAntrean(),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          final bulanIni = s.data!
              .where((a) => a.tanggal.startsWith(bulan) && !a.batal)
              .toList();
          final lewat = bulanIni
              .where((a) => a.tanggal.compareTo(hariIni) <= 0)
              .toList();
          final hadir = lewat.where((a) => a.selesai).length;
          final persen = lewat.isEmpty ? 0.0 : hadir * 100 / lewat.length;
          final perPoli = <String, int>{};
          for (final a in bulanIni) {
            perPoli[a.poliNama] = (perPoli[a.poliNama] ?? 0) + 1;
          }
          final urut = perPoli.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Angka('Kunjungan Bulan Ini', '${bulanIni.length}'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Angka(
                      'Tingkat Kehadiran',
                      '${persen.toStringAsFixed(1)}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Kartu(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan per Poli (${DateFormat('MMMM yyyy', 'id_ID').format(now)})',
                      style: judul(15),
                    ),
                    const SizedBox(height: 6),
                    if (urut.isEmpty)
                      const Text(
                        'Belum ada kunjungan bulan ini.',
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      )
                    else
                      for (final e in urut)
                        BarisInfo(e.key, '${e.value} Kunjungan'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Kartu(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status Antrean Bulan Ini', style: judul(15)),
                    const SizedBox(height: 6),
                    for (final st in [
                      ...StatusAntrean.semua,
                      StatusAntrean.dibatalkan,
                    ])
                      BarisInfo(
                        StatusAntrean.label(st),
                        '${s.data!.where((a) => a.tanggal.startsWith(bulan) && a.status == st).length} Antrean',
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Angka extends StatelessWidget {
  final String label;
  final String nilai;
  const _Angka(this.label, this.nilai);

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text(nilai, style: judul(22, color: AppColors.primary)),
        ],
      ),
    );
  }
}

/// 55 - Detail Laporan Bulanan + Ekspor PDF / Excel
class DetailLaporanScreen extends StatefulWidget {
  const DetailLaporanScreen({super.key});

  @override
  State<DetailLaporanScreen> createState() => _DetailLaporanScreenState();
}

class _DetailLaporanScreenState extends State<DetailLaporanScreen> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final kunci = DateFormat('yyyy-MM').format(_bulan);
    final akhir = DateTime(_bulan.year, _bulan.month + 1, 0);
    final periode =
        '1 – ${akhir.day} ${DateFormat('MMMM yyyy', 'id_ID').format(_bulan)}';
    return StreamBuilder<List<Antrean>>(
      stream: DbService.instance.semuaAntrean(),
      builder: (context, s) {
        final data =
            (s.data ?? const <Antrean>[])
                .where((a) => a.tanggal.startsWith(kunci))
                .toList()
              ..sort((a, b) => a.tanggal.compareTo(b.tanggal));
        final nama = 'laporan-$kunci';
        return Halaman(
          judul: 'Detail Laporan Bulanan',
          bawah: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: data.isEmpty
                      ? null
                      : () => jalankan(
                          context,
                          () async => DokumenService.instance.bagikanPdf(
                            await DokumenService.instance.laporan(
                              periode,
                              data,
                            ),
                            '$nama.pdf',
                          ),
                        ),
                  child: const Text('Ekspor PDF'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TombolLembut(
                  'Ekspor Excel',
                  onPressed: data.isEmpty
                      ? null
                      : () => jalankan(
                          context,
                          () => DokumenService.instance.bagikanBerkas(
                            DokumenService.instance.laporanExcel(periode, data),
                            '$nama.xlsx',
                            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                          ),
                        ),
                ),
              ),
            ],
          ),
          body: s.hasError
              ? GagalMemuat(s.error!)
              : !s.hasData
              ? const Memuat()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(
                            () => _bulan = DateTime(
                              _bulan.year,
                              _bulan.month - 1,
                            ),
                          ),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Text(
                            DateFormat('MMMM yyyy', 'id_ID').format(_bulan),
                            textAlign: TextAlign.center,
                            style: judul(16),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(
                            () => _bulan = DateTime(
                              _bulan.year,
                              _bulan.month + 1,
                            ),
                          ),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    Kartu(
                      child: Column(
                        children: [
                          BarisInfo('Periode', periode),
                          BarisInfo('Total Reservasi', '${data.length}'),
                          BarisInfo(
                            'Pemeriksaan Selesai',
                            '${data.where((a) => a.selesai).length}',
                            gaya: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          BarisInfo(
                            'Dibatalkan',
                            '${data.where((a) => a.batal).length}',
                            gaya: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (data.isEmpty)
                      const StatusKosong(
                        judul: 'Tidak Ada Data',
                        pesan: 'Belum ada reservasi pada bulan ini.',
                      )
                    else
                      Kartu(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rincian Reservasi', style: judul(15)),
                            const SizedBox(height: 6),
                            for (final a in data)
                              BarisInfo(
                                '${formatTanggalPendek(a.tanggal)} • ${a.pasienNama}',
                                StatusAntrean.label(a.status),
                                gaya: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
