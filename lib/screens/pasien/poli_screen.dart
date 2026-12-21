import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import '../../services/db_service.dart';
import '../guest/guest_home.dart';
import 'beranda_pasien.dart';
import 'reservasi_flow.dart';

/// 18 - Daftar Poli Klinik (dengan pencarian)
class DaftarPoliScreen extends StatefulWidget {
  final UserProfile? profil;
  final bool kembali;
  const DaftarPoliScreen({
    super.key,
    required this.profil,
    this.kembali = true,
  });

  @override
  State<DaftarPoliScreen> createState() => _DaftarPoliScreenState();
}

class _DaftarPoliScreenState extends State<DaftarPoliScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Daftar Poli Klinik',
      sub: 'Pilih poli sesuai keluhan kesehatan Anda',
      kembali: widget.kembali,
      body: DataKlinik(
        builder: (context, k) {
          final list = k.poli
              .where(
                (p) =>
                    p.nama.toLowerCase().contains(_cari) ||
                    p.deskripsi.toLowerCase().contains(_cari),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              KolomCari(
                hint: 'Cari poli (Umum, Gigi, Fisioterapi...)',
                onChanged: (v) =>
                    setState(() => _cari = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 14),
              if (k.poli.isEmpty)
                const StatusKosong(
                  judul: 'Belum Ada Poli',
                  pesan: 'Data poli akan muncul setelah diisi admin.',
                )
              else if (list.isEmpty)
                StatusKosong(
                  ikon: Icons.search_off,
                  judul: 'Poli Tidak Ditemukan',
                  pesan: 'Tidak ada poli yang cocok dengan "$_cari".',
                )
              else
                for (final p in list) ...[
                  Kartu(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailPoliScreen(
                          profil: widget.profil,
                          poliId: p.id,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        KotakIkon(ikonPoli(p.nama), ukuran: 48),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.nama, style: judul(16)),
                              const SizedBox(height: 2),
                              Text(
                                p.deskripsi,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${k.dokterDiPoli(p.id).length} Dokter Tersedia',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.text),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        },
      ),
    );
  }
}

/// 19 - Detail Poli
class DetailPoliScreen extends StatelessWidget {
  final UserProfile? profil;
  final String poliId;
  const DetailPoliScreen({
    super.key,
    required this.profil,
    required this.poliId,
  });

  @override
  Widget build(BuildContext context) {
    return DataKlinik(
      builder: (context, k) {
        final p = k.poliById(poliId);
        if (p == null) {
          return const Halaman(
            judul: 'Detail Poli',
            body: StatusKosong(
              judul: 'Poli Tidak Ditemukan',
              pesan: 'Data poli sudah dihapus.',
            ),
          );
        }
        final dokter = k.dokterDiPoli(p.id);
        final buka = k.jadwal.any(
          (j) =>
              j.poliId == p.id && j.weekdays.contains(DateTime.now().weekday),
        );
        return Halaman(
          judul: 'Detail ${p.nama}',
          bawah: dokter.isEmpty
              ? null
              : TombolUtama(
                  profil == null
                      ? 'Lihat Dokter & Jadwal'
                      : 'Pilih Dokter & Buat Janji',
                  ikon: Icons.arrow_forward,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PilihDokterScreen(profil: profil, poliId: p.id),
                    ),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Kartu(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KotakIkon(ikonPoli(p.nama), ukuran: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.nama, style: judul(19)),
                              const SizedBox(height: 4),
                              buka
                                  ? const Lencana('Buka Hari Ini')
                                  : const Lencana(
                                      'Tutup Hari Ini',
                                      bg: Color(0xFFF1F5F9),
                                      fg: AppColors.muted,
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      p.deskripsi,
                      style: const TextStyle(
                        color: AppColors.muted,
                        height: 1.6,
                      ),
                    ),
                    if (p.jamOperasional.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                          children: [
                            const TextSpan(text: 'Jam Operasional: '),
                            TextSpan(
                              text: p.jamOperasional,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const JudulBagian('Dokter yang Bertugas'),
              if (dokter.isEmpty)
                const StatusKosong(
                  judul: 'Belum Ada Dokter',
                  pesan: 'Belum ada dokter yang bertugas di poli ini.',
                )
              else
                for (final d in dokter) ...[
                  Kartu(
                    padding: const EdgeInsets.all(12),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DetailDokterScreen(profil: profil, dokterId: d.id),
                      ),
                    ),
                    child: Row(
                      children: [
                        AvatarDokter(d.nama, ukuran: 46),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                ringkasJadwal(k.jadwalDokter(d.id)),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }
}

String ringkasJadwal(List<Jadwal> js) {
  if (js.isEmpty) return 'Belum ada jadwal praktik';
  return js.map((j) => '${j.hariSingkatText} • ${j.jamText}').join(' | ');
}

/// 20 - Pilih Dokter
class PilihDokterScreen extends StatelessWidget {
  final UserProfile? profil;
  final String? poliId; // null = semua dokter (Dokter & Jadwal Praktik)
  final bool kembali;
  const PilihDokterScreen({
    super.key,
    required this.profil,
    this.poliId,
    this.kembali = true,
  });

  @override
  Widget build(BuildContext context) {
    return DataKlinik(
      builder: (context, k) {
        final p = poliId == null ? null : k.poliById(poliId!);
        final dokter = poliId == null ? k.dokter : k.dokterDiPoli(poliId!);
        final hariIni = DateTime.now().weekday;
        return Halaman(
          judul: poliId == null || profil == null
              ? 'Dokter & Jadwal Praktik'
              : 'Pilih Dokter',
          sub: '${p?.nama ?? 'Semua Poli'} • $namaKlinik',
          kembali: kembali,
          body: dokter.isEmpty
              ? const StatusKosong(
                  judul: 'Belum Ada Dokter',
                  pesan: 'Belum ada dokter yang bertugas.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: dokter.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final d = dokter[i];
                    final js = k.jadwalDokter(d.id);
                    final hari = js.expand((j) => j.weekdays).toSet();
                    final besok = hariIni % 7 + 1;
                    return Kartu(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AvatarDokter(d.nama, ukuran: 54),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(d.nama, style: judul(16)),
                                    Text(
                                      d.spesialisasi,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (hari.contains(hariIni))
                                      const Lencana('Tersedia Hari Ini')
                                    else if (hari.contains(besok))
                                      const Lencana('Besok Tersedia')
                                    else if (hari.isEmpty)
                                      const Lencana(
                                        'Belum Ada Jadwal',
                                        bg: Color(0xFFF1F5F9),
                                        fg: AppColors.muted,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Jadwal: ${ringkasJadwal(js)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TombolLembut(
                                  'Profil Dokter',
                                  tinggi: 44,
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DetailDokterScreen(
                                        profil: profil,
                                        dokterId: d.id,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(44),
                                  ),
                                  onPressed: js.isEmpty
                                      ? null
                                      : () => profil == null
                                            ? mintaLogin(context)
                                            : Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      PilihJadwalScreen(
                                                        profil: profil!,
                                                        dokterId: d.id,
                                                      ),
                                                ),
                                              ),
                                  child: Text(
                                    profil == null
                                        ? 'Reservasi'
                                        : 'Pilih Jadwal',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// 21 - Detail Dokter
class DetailDokterScreen extends StatelessWidget {
  final UserProfile? profil;
  final String dokterId;
  const DetailDokterScreen({
    super.key,
    required this.profil,
    required this.dokterId,
  });

  @override
  Widget build(BuildContext context) {
    return DataKlinik(
      builder: (context, k) {
        final d = k.dokterById(dokterId);
        if (d == null) {
          return const Halaman(
            judul: 'Detail Dokter',
            body: StatusKosong(
              judul: 'Dokter Tidak Ditemukan',
              pesan: 'Data dokter sudah dihapus.',
            ),
          );
        }
        final js = k.jadwalDokter(d.id);
        return Halaman(
          judul: 'Detail Dokter',
          bawah: js.isEmpty
              ? null
              : TombolUtama(
                  profil == null
                      ? 'Login untuk Reservasi'
                      : 'Pilih Jadwal Kunjungan',
                  ikon: Icons.calendar_month_outlined,
                  onPressed: () => profil == null
                      ? mintaLogin(context)
                      : Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PilihJadwalScreen(
                              profil: profil!,
                              dokterId: d.id,
                            ),
                          ),
                        ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Kartu(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    AvatarDokter(d.nama, ukuran: 92),
                    const SizedBox(height: 14),
                    Text(d.nama, textAlign: TextAlign.center, style: judul(20)),
                    const SizedBox(height: 2),
                    Text(
                      '${d.spesialisasi} • ${d.poliNama}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 8),
                    StreamBuilder<List<Ulasan>>(
                      stream: DbService.instance.ulasanDokter(d.id),
                      builder: (context, s) {
                        final (rata, n) = ringkasRating(s.data ?? const []);
                        return LencanaRating(rata, n);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Kartu(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tentang Dokter',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d.tentang.isEmpty ? 'Belum ada keterangan.' : d.tentang,
                      style: const TextStyle(
                        color: AppColors.muted,
                        height: 1.6,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                    const Text(
                      'Jadwal Praktik Mingguan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    if (js.isEmpty)
                      const Text(
                        'Belum ada jadwal praktik.',
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      )
                    else
                      for (final j in js)
                        BarisInfo(j.hari.join(', '), '${j.jamText} WIB'),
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
