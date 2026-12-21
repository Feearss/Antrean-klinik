import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'beranda_pasien.dart';
import 'tiket_screen.dart';

/// 30 - Antrean Real-Time (tab Antrean)
class AntreanRealtimeScreen extends StatelessWidget {
  final UserProfile profil;
  const AntreanRealtimeScreen({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Antrean>>(
          stream: DbService.instance.antreanPasien(profil.uid),
          builder: (context, s) {
            if (s.hasError) {
              return Column(children: [_judul(), GagalMemuat(s.error!)]);
            }
            if (!s.hasData) return Column(children: [_judul(), const Memuat()]);
            final a = antreanTerdekat(s.data!);
            if (a == null) {
              return Column(
                children: [
                  _judul(),
                  const StatusKosong(
                    ikon: Icons.confirmation_number_outlined,
                    judul: 'Belum Ada Antrean',
                    pesan: 'Buat reservasi terlebih dahulu untuk memantau antrean secara real-time.',
                  ),
                ],
              );
            }
            return PantauAntrean(antrean: a);
          },
        ),
      ),
    );
  }

  Widget _judul() =>
      const HeaderHalaman(judul: 'Antrean Real-Time', kembali: false);
}

/// Tampilan pantau antrean untuk satu reservasi.
class PantauAntrean extends StatelessWidget {
  final Antrean antrean;
  final bool denganKembali;
  const PantauAntrean({
    super.key,
    required this.antrean,
    this.denganKembali = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Antrean?>(
      stream: DbService.instance.antreanStream(antrean.id),
      initialData: antrean,
      builder: (context, sa) {
        final a = sa.data ?? antrean;
        return StreamBuilder<InfoSesi>(
          stream: DbService.instance.sesiStream(a.sesiId),
          builder: (context, s) {
            final info = s.data ?? const InfoSesi();
            final depan = (a.nomor - info.dipanggil - 1).clamp(0, 999);
            final kodeDipanggil = info.dipanggil == 0
                ? '—'
                : 'A-${info.dipanggil.toString().padLeft(2, '0')}';
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                HeaderHalaman(
                  judul: 'Antrean Real-Time',
                  kembali: denganKembali,
                  aksi: const Lencana('● Live'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 22,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Antrean Sedang Dipanggil (${a.poliNama})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              kodeDipanggil,
                              style: mono(36, color: Colors.white),
                            ),
                            Text(
                              '${formatTanggalPendek(a.tanggal)} • ${a.dokterNama}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Kartu(
                        child: Column(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        const Text(
                                          'Nomor Anda',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(a.kode, style: mono(26)),
                                      ],
                                    ),
                                  ),
                                  const VerticalDivider(
                                    color: AppColors.border,
                                  ),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        const Text(
                                          'Pasien di Depan',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          a.aktif &&
                                                  a.status ==
                                                      StatusAntrean.terdaftar
                                              ? '$depan'
                                              : '0',
                                          style: mono(
                                            26,
                                            color: AppColors.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(),
                            ),
                            Row(
                              children: [
                                Text(
                                  a.status == StatusAntrean.terdaftar
                                      ? 'Estimasi Waktu Tunggu'
                                      : 'Status',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const Spacer(),
                                switch (a.status) {
                                  StatusAntrean.terdaftar => Lencana(
                                    '~${depan * 7} Menit',
                                  ),
                                  StatusAntrean.dipanggil => const Lencana(
                                    'Giliran Anda!',
                                    bg: AppColors.infoSoft,
                                    fg: AppColors.info,
                                  ),
                                  _ => const Lencana('Selesai'),
                                },
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (a.status == StatusAntrean.dipanggil) ...[
                        const SizedBox(height: 12),
                        const Kartu(
                          warna: AppColors.infoSoft,
                          garis: Color(0xFFBFDBFE),
                          child: Row(
                            children: [
                              Icon(
                                Icons.campaign_outlined,
                                color: AppColors.info,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Nomor Anda sedang dipanggil. Silakan menuju ruang pemeriksaan.',
                                  style: TextStyle(
                                    color: AppColors.info,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TombolLembut(
                              'Perbarui Status',
                              ikon: Icons.refresh,
                              onPressed: () => tampilPesan(
                                context,
                                'Status antrean diperbarui otomatis secara real-time.',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                foregroundColor: AppColors.text,
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TiketScreen(antreanId: a.id),
                                ),
                              ),
                              icon: const Icon(Icons.qr_code_2, size: 18),
                              label: const Text('Lihat Tiket'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
