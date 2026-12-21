import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../umum/notifikasi_screen.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import 'detail_reservasi_screen.dart';
import 'poli_screen.dart';
import 'tiket_screen.dart';

/// Ikon poli berdasarkan namanya.
IconData ikonPoli(String nama) {
  final n = nama.toLowerCase();
  if (n.contains('gigi')) return Icons.sentiment_satisfied_alt;
  if (n.contains('fisio')) return Icons.accessibility_new;
  if (n.contains('anak')) return Icons.child_care;
  if (n.contains('mata')) return Icons.visibility_outlined;
  if (n.contains('kia') || n.contains('ibu')) return Icons.pregnant_woman;
  return Icons.monitor_heart_outlined;
}

String salam() {
  final h = DateTime.now().hour;
  if (h < 11) return 'Selamat Pagi,';
  if (h < 15) return 'Selamat Siang,';
  if (h < 18) return 'Selamat Sore,';
  return 'Selamat Malam,';
}

/// Antrean aktif terdekat (hari ini atau setelahnya).
Antrean? antreanTerdekat(List<Antrean> list) {
  final hariIni = formatYmd(DateTime.now());
  final aktif =
      list.where((a) => a.aktif && a.tanggal.compareTo(hariIni) >= 0).toList()
        ..sort((a, b) {
          final c = a.tanggal.compareTo(b.tanggal);
          return c != 0 ? c : a.jamMulai.compareTo(b.jamMulai);
        });
  return aktif.firstOrNull;
}

/// 13 - Dasbor Pasien
class BerandaPasien extends StatelessWidget {
  final UserProfile profil;
  final ValueChanged<int> keTab;
  const BerandaPasien({super.key, required this.profil, required this.keTab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Antrean>>(
        stream: DbService.instance.antreanPasien(profil.uid),
        builder: (context, s) {
          final list = s.data ?? const <Antrean>[];
          final aktif = antreanTerdekat(list);
          final selesai = list.where((a) => a.selesai).toList();
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              _Header(profil: profil),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (s.hasError) GagalMemuat(s.error!),
                    if (aktif != null) ...[
                      _KartuReservasiAktif(antrean: aktif, profil: profil),
                      const SizedBox(height: 14),
                    ],
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: aktif == null
                                ? const _KotakTanpaAntrean()
                                : _KotakAntreanAnda(antrean: aktif),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Kartu(
                              warna: const Color(0xFFDCFCE7),
                              garis: AppColors.softBorder,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DaftarPoliScreen(profil: profil),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const KotakIkon(
                                    Icons.add_circle_outline,
                                    bg: AppColors.primary,
                                    fg: Colors.white,
                                    ukuran: 40,
                                  ),
                                  const SizedBox(height: 28),
                                  Text(
                                    'Buat Reservasi',
                                    style: judul(15, color: AppColors.primary),
                                  ),
                                  const Text(
                                    'Daftar poli & pilih jadwal dokter',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    JudulBagian(
                      'Layanan Poli Klinik',
                      aksi: 'Lihat Semua',
                      onAksi: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DaftarPoliScreen(profil: profil),
                        ),
                      ),
                    ),
                    DataKlinik(
                      builder: (context, k) {
                        if (k.poli.isEmpty) {
                          return const Text(
                            'Belum ada data poli.',
                            style: TextStyle(color: AppColors.muted),
                          );
                        }
                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.3,
                          children: [
                            for (final p in k.poli.take(4))
                              Kartu(
                                padding: const EdgeInsets.all(12),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailPoliScreen(
                                      profil: profil,
                                      poliId: p.id,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    KotakIkon(ikonPoli(p.nama), ukuran: 38),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            p.nama,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${k.dokterDiPoli(p.id).length} Dokter',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    const JudulBagian('Riwayat Kunjungan Terbaru'),
                    if (selesai.isEmpty)
                      const Kartu(
                        child: Text(
                          'Belum ada kunjungan yang selesai.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      )
                    else
                      Kartu(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailReservasiScreen(
                              antreanId: selesai.first.id,
                              profil: profil,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const StatusBadge(StatusAntrean.selesai),
                                      const SizedBox(width: 8),
                                      Text(
                                        formatTanggalPendek(
                                          selesai.first.tanggal,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Pemeriksaan ${selesai.first.poliNama}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${selesai.first.dokterNama} • ${selesai.first.poliNama}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const KotakIkon(
                              Icons.description_outlined,
                              ukuran: 40,
                            ),
                          ],
                        ),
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

class _Header extends StatelessWidget {
  final UserProfile profil;
  const _Header({required this.profil});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 18,
        16,
        22,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            child: Text(
              profil.nama.isEmpty ? '?' : profil.nama[0].toUpperCase(),
              style: judul(20, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salam(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                Text(profil.nama, style: judul(17, color: Colors.white)),
                const SizedBox(height: 2),
                Text(
                  'No. RM: ${profil.noRm.isEmpty ? '-' : profil.noRm}',
                  style: mono(11, color: Colors.white, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
          LoncengNotifikasi(uid: profil.uid, warna: Colors.white),
        ],
      ),
    );
  }
}

class _KartuReservasiAktif extends StatelessWidget {
  final Antrean antrean;
  final UserProfile profil;
  const _KartuReservasiAktif({required this.antrean, required this.profil});

  @override
  Widget build(BuildContext context) {
    final a = antrean;
    final hariIni = a.tanggal == formatYmd(DateTime.now());
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Reservasi Aktif',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Lencana(hariIni ? 'Hari Ini' : formatTanggalPendek(a.tanggal)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              AvatarDokter(a.dokterNama, ukuran: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.dokterNama, style: judul(16)),
                    Text(
                      '${a.poliNama} • ${formatTanggalPendek(a.tanggal)}, ${a.jamMulai} WIB',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    Text('Kode: ${a.kodeBooking}', style: mono(11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TiketScreen(antreanId: a.id),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_2, size: 18),
                  label: const Text('Tiket Antrean'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TombolLembut(
                  'Detail',
                  ikon: Icons.event_note_outlined,
                  tinggi: 44,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailReservasiScreen(
                        antreanId: a.id,
                        profil: profil,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KotakAntreanAnda extends StatelessWidget {
  final Antrean antrean;
  const _KotakAntreanAnda({required this.antrean});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<InfoSesi>(
      stream: DbService.instance.sesiStream(antrean.sesiId),
      builder: (context, s) {
        final info = s.data ?? const InfoSesi();
        final depan = (antrean.nomor - info.dipanggil - 1).clamp(0, 999);
        final dipanggil = antrean.status == StatusAntrean.dipanggil;
        return Kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Text(
                    'Antrean Anda',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  Spacer(),
                  Icon(Icons.circle, size: 8, color: AppColors.splash),
                ],
              ),
              const SizedBox(height: 4),
              Text(antrean.kode, style: mono(26)),
              Text(
                dipanggil
                    ? 'Giliran Anda sekarang!'
                    : info.dipanggil == 0
                    ? 'Belum ada yang dipanggil'
                    : 'Saat ini: A-${info.dipanggil.toString().padLeft(2, '0')} ($depan di depan)',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              Lencana(
                dipanggil ? 'Menuju ruang periksa' : 'Est. ~${depan * 7} menit',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KotakTanpaAntrean extends StatelessWidget {
  const _KotakTanpaAntrean();

  @override
  Widget build(BuildContext context) {
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Antrean Anda',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text('—', style: mono(26, color: AppColors.muted)),
          const Text(
            'Belum ada antrean aktif.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
