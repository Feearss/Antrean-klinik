import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../umum/hasil_pemeriksaan_screen.dart';
import 'detail_reservasi_screen.dart';
import 'poli_screen.dart';

/// 25 - Daftar Reservasi: tab Mendatang / Selesai.
class DaftarReservasiScreen extends StatefulWidget {
  final UserProfile profil;
  const DaftarReservasiScreen({super.key, required this.profil});

  @override
  State<DaftarReservasiScreen> createState() => _DaftarReservasiScreenState();
}

class _DaftarReservasiScreenState extends State<DaftarReservasiScreen> {
  int _tab = 0; // 0 Mendatang, 1 Selesai, 2 Dibatalkan

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Daftar Reservasi',
      kembali: false,
      aksi: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const StadiumBorder(),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DaftarPoliScreen(profil: widget.profil),
          ),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Baru'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TabSegmen(
              label: const ['Mendatang', 'Selesai', 'Dibatalkan'],
              pilih: _tab,
              onPilih: (i) => setState(() => _tab = i),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<Antrean>>(
              stream: DbService.instance.antreanPasien(widget.profil.uid),
              builder: (context, s) {
                if (s.hasError) return GagalMemuat(s.error!);
                if (!s.hasData) return const Memuat();
                final list = s.data!
                    .where(
                      (a) => switch (_tab) {
                        0 => a.aktif,
                        1 => a.selesai,
                        _ => a.batal,
                      },
                    )
                    .toList();
                if (_tab == 0) {
                  list.sort((a, b) => a.tanggal.compareTo(b.tanggal));
                }
                if (list.isEmpty) {
                  return StatusKosong(
                    judul: switch (_tab) {
                      0 => 'Belum Ada Reservasi',
                      1 => 'Belum Ada Kunjungan Selesai',
                      _ => 'Belum Ada yang Dibatalkan',
                    },
                    pesan: switch (_tab) {
                      0 => 'Tekan "Baru" untuk membuat reservasi kunjungan.',
                      1 => 'Kunjungan yang selesai juga tampil di tab Riwayat.',
                      _ => 'Belum ada reservasi yang dibatalkan.',
                    },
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

class KartuReservasi extends StatelessWidget {
  final Antrean antrean;
  final UserProfile profil;
  const KartuReservasi({
    super.key,
    required this.antrean,
    required this.profil,
  });

  @override
  Widget build(BuildContext context) {
    final a = antrean;
    return Kartu(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => a.pemeriksaanId.isNotEmpty
              ? DetailPemeriksaanScreen(
                  pemeriksaanId: a.pemeriksaanId,
                  pasien: profil,
                )
              : DetailReservasiScreen(antreanId: a.id, profil: profil),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(a.kodeBooking, style: mono(12)),
              const Spacer(),
              StatusBadge(a.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            a.keluargaId.isEmpty
                ? a.dokterNama
                : '${a.pasienNama} • ${a.dokterNama}',
            style: judul(16),
          ),
          const SizedBox(height: 2),
          Text(
            '${a.poliNama} • ${formatTanggalPendek(a.tanggal)} • ${a.jamMulai} WIB',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Text(
            a.batal
                ? 'Dibatalkan${a.alasanBatal.isEmpty ? '' : ': ${a.alasanBatal}'}'
                : a.selesai
                ? 'Selesai → Lihat Hasil Pemeriksaan'
                : 'Antrean: ${a.kode}${a.dikonfirmasi ? '' : ' (menunggu validasi)'} → Lihat Detail',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
