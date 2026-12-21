import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../umum/hasil_pemeriksaan_screen.dart';
import 'tiket_screen.dart';
import 'ubah_batal_screen.dart';

/// 26 - Detail Reservasi (pasien)
class DetailReservasiScreen extends StatelessWidget {
  final String antreanId;
  final UserProfile profil;
  const DetailReservasiScreen({
    super.key,
    required this.antreanId,
    required this.profil,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Antrean?>(
      stream: DbService.instance.antreanStream(antreanId),
      builder: (context, s) {
        final a = s.data;
        return Halaman(
          judul: 'Detail Reservasi',
          bawah: a == null || !a.aktif ? null : _AksiReservasi(a: a),
          body: s.hasError
              ? GagalMemuat(s.error!)
              : s.connectionState == ConnectionState.waiting
              ? const Memuat()
              : a == null
              ? const StatusKosong(
                  judul: 'Reservasi Tidak Ditemukan',
                  pesan: 'Data tidak tersedia.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Kartu(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Kode Booking',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    Text(a.kodeBooking, style: mono(16)),
                                  ],
                                ),
                              ),
                              StatusBadge(a.status),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(),
                          ),
                          if (a.keluargaId.isNotEmpty)
                            BarisInfo('Pasien', '${a.pasienNama} (${a.noRm})'),
                          BarisInfo('Dokter', a.dokterNama),
                          BarisInfo('Poli', a.poliNama),
                          BarisInfo(
                            'Tanggal & Jam',
                            '${formatTanggalPendek(a.tanggal)} • ${a.jamMulai} WIB',
                          ),
                          BarisInfo('Nomor Antrean', a.kode, gaya: mono(16)),
                          BarisInfo(
                            'Keluhan',
                            a.keluhan,
                            gaya: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (a.batal)
                      KotakInfo(
                        'Reservasi dibatalkan oleh ${a.dibatalkanOleh == 'admin' ? 'klinik' : 'Anda'}.'
                        '${a.alasanBatal.isEmpty ? '' : ' Alasan: ${a.alasanBatal}'}',
                        bahaya: true,
                      )
                    else
                      _Progres(status: a.status),
                    if (a.aktif && !a.dikonfirmasi) ...[
                      const SizedBox(height: 10),
                      const KotakInfo(
                        'Reservasi sedang menunggu validasi admin. Anda akan menerima notifikasi setelah dikonfirmasi.',
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (a.pemeriksaanId.isNotEmpty)
                      FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailPemeriksaanScreen(
                              pemeriksaanId: a.pemeriksaanId,
                              pasien: profil,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.description_outlined),
                        label: const Text('Lihat Hasil Pemeriksaan'),
                      )
                    else if (!a.batal)
                      FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TiketScreen(antreanId: a.id),
                          ),
                        ),
                        icon: const Icon(Icons.qr_code_2),
                        label: const Text('Buka Tiket Antrean Digital'),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

/// Progres status antrean: Terdaftar → Dipanggil → Selesai.
class _Progres extends StatelessWidget {
  final String status;
  const _Progres({required this.status});

  @override
  Widget build(BuildContext context) {
    final idx = StatusAntrean.semua.indexOf(status);
    return Kartu(
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            Expanded(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: i <= idx
                        ? AppColors.primary
                        : AppColors.border,
                    child: Icon(
                      i < idx || idx == 2 ? Icons.check : Icons.circle,
                      size: i < idx || idx == 2 ? 16 : 8,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    StatusAntrean.label(StatusAntrean.semua[i]),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: i == idx ? FontWeight.w700 : FontWeight.w500,
                      color: i <= idx ? AppColors.text : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tombol Ubah Jadwal / Batalkan Janji (aturan 2 jam).
class _AksiReservasi extends StatelessWidget {
  final Antrean a;
  const _AksiReservasi({required this.a});

  @override
  Widget build(BuildContext context) {
    if (a.status != StatusAntrean.terdaftar) return const SizedBox.shrink();
    if (!a.bisaDiubah) {
      return const FilledButton(
        onPressed: null,
        child: Text('Ubah / batal tidak tersedia kurang dari 2 jam'),
      );
    }
    return Row(
      children: [
        Expanded(
          child: TombolLembut(
            'Ubah Jadwal',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => UbahJadwalScreen(antrean: a)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TombolLembut(
            'Batalkan Janji',
            bahaya: true,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BatalkanJanjiScreen(antrean: a),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
