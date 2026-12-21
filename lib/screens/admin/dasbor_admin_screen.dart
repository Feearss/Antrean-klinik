import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import '../pasien/profil_pasien_screen.dart';
import 'antrean_admin_screen.dart';

/// 36 - Dasbor Admin: ringkasan total data dan jumlah antrean per status.
class DasborAdminScreen extends StatelessWidget {
  final UserProfile profil;
  final ValueChanged<int> keTab;
  const DasborAdminScreen({
    super.key,
    required this.profil,
    required this.keTab,
  });

  void _keAntrean(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AntreanAdminScreen(kembali: true)),
  );

  @override
  Widget build(BuildContext context) {
    final hariIni = formatYmd(DateTime.now());
    return Scaffold(
      body: StreamBuilder<List<Antrean>>(
        stream: DbService.instance.semuaAntrean(),
        builder: (context, sa) {
          return StreamBuilder<List<UserProfile>>(
            stream: DbService.instance.pasienStream(),
            builder: (context, sp) {
              final antrean = sa.data;
              final pasien = sp.data;
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  _Header(onKeluar: () => keluarAkun(context)),
                  if (sa.hasError) GagalMemuat(sa.error!),
                  if (antrean == null || pasien == null)
                    const Memuat()
                  else
                    DataKlinik(
                      semua: true,
                      builder: (context, k) {
                        final hariIniList = antrean
                            .where((a) => a.tanggal == hariIni && !a.batal)
                            .toList();
                        int status(String s) =>
                            antrean.where((a) => a.status == s).length;
                        final pasienBaru = pasien.length;
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Grid(
                                children: [
                                  _Stat(
                                    'Total Pasien',
                                    '${pasien.length}',
                                    catatan: '$pasienBaru terdaftar',
                                    onTap: () => keTab(1),
                                  ),
                                  _Stat(
                                    'Total Dokter',
                                    '${k.dokter.length}',
                                    catatan:
                                        '${k.poli.length} poli • ${k.jadwal.length} jadwal',
                                    onTap: () => keTab(2),
                                  ),
                                  _Stat(
                                    'Reservasi Hari Ini',
                                    '${hariIniList.length}',
                                    catatan:
                                        '${antrean.length} total reservasi',
                                    warna: AppColors.primary,
                                    onTap: () => keTab(3),
                                  ),
                                  _Stat(
                                    'Antrean Aktif',
                                    '${status(StatusAntrean.terdaftar) + status(StatusAntrean.dipanggil)}',
                                    catatan: 'menunggu & dipanggil',
                                    warna: AppColors.warning,
                                    onTap: () => _keAntrean(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const JudulBagian('Antrean per Status'),
                              Row(
                                children: [
                                  for (final s in StatusAntrean.semua) ...[
                                    Expanded(
                                      child: _KotakStatus(
                                        status: s,
                                        jumlah: status(s),
                                        hariIni: hariIniList
                                            .where((a) => a.status == s)
                                            .length,
                                      ),
                                    ),
                                    if (s != StatusAntrean.selesai)
                                      const SizedBox(width: 10),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 12),
                              _Grafik(antrean: antrean),
                              const SizedBox(height: 12),
                              _StatPoli(k: k, hariIni: hariIniList),
                              const SizedBox(height: 12),
                              JudulBagian(
                                'Antrean Terbaru',
                                aksi: 'Kelola',
                                onAksi: () => _keAntrean(context),
                              ),
                              ..._terbaru(antrean),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<Widget> _terbaru(List<Antrean> antrean) {
    final list = [...antrean]
      ..sort(
        (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
          a.createdAt ?? DateTime(2000),
        ),
      );
    if (list.isEmpty) {
      return [
        const StatusKosong(
          judul: 'Belum Ada Antrean',
          pesan: 'Reservasi pasien akan tampil di sini.',
        ),
      ];
    }
    return [
      for (final a in list.take(3)) ...[
        KartuAntreanAdmin(antrean: a),
        const SizedBox(height: 10),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onKeluar;
  const _Header({required this.onKeluar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 18,
        8,
        20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Administrator Klinik',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dasbor $namaKlinik',
                  style: judul(
                    21,
                    color: Colors.white,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat(
                    'EEEE, d MMMM yyyy',
                    'id_ID',
                  ).format(DateTime.now()),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: onKeluar,
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  final List<Widget> children;
  const _Grid({required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[i]),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < children.length
                      ? children[i + 1]
                      : const SizedBox(),
                ),
              ],
            ),
          ),
          if (i + 2 < children.length) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String nilai;
  final String catatan;
  final Color warna;
  final VoidCallback? onTap;
  const _Stat(
    this.label,
    this.nilai, {
    this.catatan = '',
    this.warna = AppColors.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Kartu(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 2),
          Text(nilai, style: judul(22, color: warna)),
          const SizedBox(height: 2),
          Text(
            catatan,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _KotakStatus extends StatelessWidget {
  final String status;
  final int jumlah;
  final int hariIni;
  const _KotakStatus({
    required this.status,
    required this.jumlah,
    required this.hariIni,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = StatusBadge.warna(status);
    return Kartu(
      warna: bg,
      garis: bg,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StatusAntrean.label(status),
            style: TextStyle(
              fontSize: 12,
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text('$jumlah', style: judul(22, color: fg)),
          Text('$hariIni hari ini', style: TextStyle(fontSize: 11, color: fg)),
        ],
      ),
    );
  }
}

/// Grafik batang kunjungan 6 hari terakhir (termasuk hari ini).
class _Grafik extends StatelessWidget {
  final List<Antrean> antrean;
  const _Grafik({required this.antrean});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hari = [for (var i = 5; i >= 0; i--) now.subtract(Duration(days: i))];
    final jumlah = [
      for (final h in hari)
        antrean.where((a) => a.tanggal == formatYmd(h)).length,
    ];
    final maks = jumlah.fold<int>(1, (m, v) => v > m ? v : m);
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Grafik Kunjungan Harian', style: judul(16)),
              ),
              const Lencana('6 Hari'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < hari.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${jumlah[i]}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            height: 8 + 80 * jumlah[i] / maks,
                            decoration: BoxDecoration(
                              color: i == hari.length - 1
                                  ? AppColors.primary
                                  : AppColors.soft,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('EEE', 'id_ID').format(hari[i]),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: i == hari.length - 1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == hari.length - 1
                                  ? AppColors.primary
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Statistik per poli hari ini: jumlah antrean dibanding kuota.
class _StatPoli extends StatelessWidget {
  final Katalog k;
  final List<Antrean> hariIni;
  const _StatPoli({required this.k, required this.hariIni});

  @override
  Widget build(BuildContext context) {
    final w = DateTime.now().weekday;
    final baris = <(String, int, int)>[];
    for (final p in k.poli) {
      final kuota = k.jadwal
          .where((j) => j.poliId == p.id && j.weekdays.contains(w))
          .fold<int>(0, (s, j) => s + j.kuota);
      final isi = hariIni.where((a) => a.poliNama == p.nama).length;
      if (kuota > 0 || isi > 0) baris.add((p.nama, isi, kuota));
    }
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistik Poli Hari Ini', style: judul(16)),
          const SizedBox(height: 10),
          if (baris.isEmpty)
            const Text(
              'Tidak ada jadwal praktik hari ini.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            )
          else
            for (final (nama, isi, kuota) in baris) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(nama, style: const TextStyle(fontSize: 13)),
                  ),
                  Text(
                    '$isi / $kuota kuota',
                    style: mono(
                      12,
                      color: AppColors.muted,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: kuota == 0 ? 0 : (isi / kuota).clamp(0, 1),
                  minHeight: 7,
                  color: AppColors.primary,
                  backgroundColor: const Color(0xFFF1F5F9),
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
