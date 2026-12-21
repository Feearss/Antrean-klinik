import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'antrean_realtime_screen.dart';

/// 29 - Tiket Antrean Digital
class TiketScreen extends StatelessWidget {
  final String antreanId;
  const TiketScreen({super.key, required this.antreanId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Antrean?>(
      stream: DbService.instance.antreanStream(antreanId),
      builder: (context, s) {
        final a = s.data;
        return Halaman(
          judul: 'Tiket Antrean Digital',
          bawah: a == null || !a.aktif
              ? null
              : TombolUtama(
                  'Pantau Antrean Real-Time',
                  ikon: Icons.sensors,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        body: SafeArea(
                          child: PantauAntrean(antrean: a, denganKembali: true),
                        ),
                      ),
                    ),
                  ),
                ),
          body: s.hasError
              ? GagalMemuat(s.error!)
              : s.connectionState == ConnectionState.waiting
              ? const Memuat()
              : a == null
              ? const StatusKosong(
                  judul: 'Tiket Tidak Ditemukan',
                  pesan: 'Reservasi ini tidak tersedia.',
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Kartu(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _LencanaStatusTiket(status: a.status),
                          const SizedBox(height: 12),
                          const Text(
                            'Nomor Antrean Anda',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                          Text(a.kode, style: mono(34)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: QrImageView(
                              data: a.kodeBooking.isEmpty
                                  ? a.id
                                  : a.kodeBooking,
                              size: 140,
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            a.kodeBooking,
                            style: mono(
                              13,
                              color: AppColors.muted,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Divider(),
                          ),
                          BarisInfo('Pasien', a.pasienNama),
                          BarisInfo('Poli', a.poliNama),
                          BarisInfo('Dokter', a.dokterNama),
                          BarisInfo(
                            'Jam Kunjungan',
                            '${formatTanggalPendek(a.tanggal)} • ${a.jamMulai} WIB',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _LencanaStatusTiket extends StatelessWidget {
  final String status;
  const _LencanaStatusTiket({required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      StatusAntrean.terdaftar => const Lencana('Menunggu Panggilan'),
      StatusAntrean.dipanggil => const Lencana(
        'Sedang Dipanggil',
        bg: AppColors.infoSoft,
        fg: AppColors.info,
      ),
      _ => const Lencana(
        'Pemeriksaan Selesai',
        bg: Color(0xFFF1F5F9),
        fg: AppColors.muted,
      ),
    };
  }
}
