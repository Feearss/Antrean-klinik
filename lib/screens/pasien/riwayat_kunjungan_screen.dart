import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../widgets/ui.dart';
import 'daftar_reservasi_screen.dart';

/// 32 - Riwayat Kunjungan: semua antrean milik pasien, bisa dicari.
class RiwayatKunjunganScreen extends StatefulWidget {
  final UserProfile profil;
  const RiwayatKunjunganScreen({super.key, required this.profil});

  @override
  State<RiwayatKunjunganScreen> createState() => _RiwayatKunjunganScreenState();
}

class _RiwayatKunjunganScreenState extends State<RiwayatKunjunganScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Riwayat Kunjungan',
      sub: 'Kunjungan yang telah selesai diperiksa',
      kembali: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: KolomCari(
              hint: 'Cari dokter, poli, atau kode booking',
              onChanged: (v) => setState(() => _cari = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Antrean>>(
              stream: DbService.instance.antreanPasien(widget.profil.uid),
              builder: (context, s) {
                if (s.hasError) return GagalMemuat(s.error!);
                if (!s.hasData) return const Memuat();
                final semua = s.data!.where((a) => a.selesai).toList();
                final list = semua
                    .where(
                      (a) =>
                          a.dokterNama.toLowerCase().contains(_cari) ||
                          a.poliNama.toLowerCase().contains(_cari) ||
                          a.kodeBooking.toLowerCase().contains(_cari) ||
                          a.pasienNama.toLowerCase().contains(_cari),
                    )
                    .toList();
                if (semua.isEmpty) {
                  return const StatusKosong(
                    judul: 'Belum Ada Antrean / Riwayat',
                    pesan: 'Jadwal atau riwayat kunjungan yang tersedia akan muncul di sini.',
                  );
                }
                if (list.isEmpty) {
                  return StatusKosong(
                    ikon: Icons.search_off,
                    judul: 'Tidak Ditemukan',
                    pesan: 'Tidak ada riwayat yang cocok dengan "$_cari".',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) =>
                      KartuReservasi(antrean: list[i], profil: widget.profil),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
