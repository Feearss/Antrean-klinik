import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../services/dokumen_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 33 / 70 - Detail Pemeriksaan (rekam medis satu kunjungan).
/// Dipakai pasien (dengan tombol resep, PDF, ulasan) dan dokter/admin.
class DetailPemeriksaanScreen extends StatelessWidget {
  final String pemeriksaanId;
  final UserProfile? pasien; // diisi bila dibuka oleh pasien pemilik
  const DetailPemeriksaanScreen({
    super.key,
    required this.pemeriksaanId,
    this.pasien,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Pemeriksaan?>(
      stream: DbService.instance.pemeriksaanById(pemeriksaanId),
      builder: (context, s) {
        final p = s.data;
        return Halaman(
          judul: pasien == null ? 'Detail Rekam Medis' : 'Detail Pemeriksaan',
          sub: p == null
              ? null
              : '${formatTanggalPendek(p.tanggal)} • ${p.dokterNama}',
          bawah: p == null || pasien == null
              ? null
              : _TombolUlasan(p: p, pasien: pasien!),
          body: s.hasError
              ? GagalMemuat(s.error!)
              : s.connectionState == ConnectionState.waiting
              ? const Memuat()
              : p == null
              ? const StatusKosong(
                  judul: 'Rekam Medis Tidak Ditemukan',
                  pesan: 'Data pemeriksaan tidak tersedia.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Kartu(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (pasien == null) ...[
                            BarisInfo('Pasien', '${p.pasienNama} (${p.noRm})'),
                            const Divider(),
                          ],
                          kolomLabel('Keluhan Utama', p.keluhanUtama),
                          if (p.riwayatSekarang.isNotEmpty) ...[
                            const Divider(),
                            kolomLabel(
                              'Riwayat Penyakit Sekarang',
                              p.riwayatSekarang,
                            ),
                          ],
                          const Divider(),
                          kolomLabel(
                            'Catatan Pemeriksaan',
                            [
                              p.catatanPemeriksaan,
                              p.catatanFisik,
                            ].where((e) => e.isNotEmpty).join('. '),
                          ),
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Diagnosis',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  p.diagnosis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                    fontSize: 15,
                                  ),
                                ),
                                if (p.kategoriDiagnosis.isNotEmpty)
                                  Text(
                                    p.kategoriDiagnosis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Divider(),
                          kolomLabel('Tindakan Medis', p.tindakanText),
                          if (p.catatanDiagnosis.isNotEmpty) ...[
                            const Divider(),
                            kolomLabel('Catatan Dokter', p.catatanDiagnosis),
                          ],
                          if (pasien == null) ...[
                            const Divider(),
                            kolomLabel('Resep', p.resepText),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TombolLembut(
                            'Resep Digital',
                            ikon: Icons.medication_outlined,
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ResepDigitalScreen(p: p),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _unduh(context, p),
                            icon: const Icon(Icons.download, size: 18),
                            label: const Text('Unduh PDF'),
                          ),
                        ),
                      ],
                    ),
                    if (p.adaSurat || p.adaRujukan) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (p.adaSurat)
                            Expanded(
                              child: TombolLembut(
                                'Surat Ket. Sakit',
                                ikon: Icons.description_outlined,
                                onPressed: () => bukaPdf(
                                  context,
                                  'Surat Keterangan Sakit',
                                  DokumenService.instance.suratKeterangan(p),
                                  'surat-sakit-${p.noRm}.pdf',
                                ),
                              ),
                            ),
                          if (p.adaSurat && p.adaRujukan)
                            const SizedBox(width: 10),
                          if (p.adaRujukan)
                            Expanded(
                              child: TombolLembut(
                                'Surat Rujukan',
                                ikon: Icons.local_hospital_outlined,
                                onPressed: () => bukaPdf(
                                  context,
                                  'Surat Rujukan',
                                  DokumenService.instance.suratRujukan(p),
                                  'rujukan-${p.noRm}.pdf',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  /// Overlay • Unduh Hasil PDF
  Future<void> _unduh(BuildContext context, Pemeriksaan p) async {
    final lanjut = await dialogAksi(
      context,
      judulDialog: 'Unduh Hasil PDF',
      isi: 'Pratinjau resume medis sebelum menyimpan.',
      aksi: 'Pratinjau PDF',
    );
    if (lanjut && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PratinjauHasilScreen(p: p)),
      );
    }
  }
}

class _TombolUlasan extends StatelessWidget {
  final Pemeriksaan p;
  final UserProfile pasien;
  const _TombolUlasan({required this.p, required this.pasien});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Antrean?>(
      stream: DbService.instance.antreanStream(p.antreanId),
      builder: (context, s) {
        final a = s.data;
        if (a == null) return const SizedBox.shrink();
        if (a.diulas) {
          return const OutlinedButton(
            onPressed: null,
            child: Text('Ulasan sudah dikirim ✓'),
          );
        }
        return OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.border),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UlasanScreen(antrean: a, pasien: pasien),
            ),
          ),
          icon: const Icon(Icons.star_outline),
          label: const Text('Beri Rating & Ulasan Dokter'),
        );
      },
    );
  }
}

/// 34 - Resep Digital
class ResepDigitalScreen extends StatelessWidget {
  final Pemeriksaan p;
  const ResepDigitalScreen({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Resep Digital',
      sub: '${p.dokterNama} • ${formatTanggalPendek(p.tanggal)}',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (p.resep.isEmpty)
            const StatusKosong(
              ikon: Icons.medication_outlined,
              judul: 'Tidak Ada Resep',
              pesan: 'Dokter tidak memberikan resep obat pada kunjungan ini.',
            )
          else
            for (final r in p.resep) ...[
              Kartu(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(r.nama, style: judul(16))),
                        if (r.jumlah.isNotEmpty) Lencana(r.jumlah),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (r.dosis.isNotEmpty) 'Dosis: ${r.dosis}',
                        if (r.aturan.isNotEmpty) 'Aturan Pakai: ${r.aturan}',
                      ].join('. '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          if (p.catatanDiagnosis.isNotEmpty)
            Kartu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Catatan Dokter', style: judul(15)),
                  const SizedBox(height: 4),
                  Text(
                    p.catatanDiagnosis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                      height: 1.5,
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

/// 35 - Pratinjau Hasil Medis (Simpan PDF / Cetak)
class PratinjauHasilScreen extends StatelessWidget {
  final Pemeriksaan p;
  const PratinjauHasilScreen({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    final nama = 'resume-medis-${p.noRm}-${p.tanggal}.pdf';
    return Halaman(
      judul: 'Pratinjau Hasil Medis',
      bawah: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => jalankan(
                context,
                () async => DokumenService.instance.bagikanPdf(
                  await DokumenService.instance.resumeMedis(p),
                  nama,
                ),
              ),
              icon: const Icon(Icons.save_alt, size: 18),
              label: const Text('Simpan PDF'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TombolLembut(
              'Cetak',
              ikon: Icons.print_outlined,
              onPressed: () => jalankan(
                context,
                () async => DokumenService.instance.cetakPdf(
                  await DokumenService.instance.resumeMedis(p),
                  nama,
                ),
              ),
            ),
          ),
        ],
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            namaKlinik.toUpperCase(),
                            style: judul(16, color: AppColors.primary),
                          ),
                          const Text(
                            'Medical Management Clinic',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'RESUME MEDIS',
                      style: mono(10, color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(color: AppColors.primary, thickness: 1.5),
                const SizedBox(height: 6),
                BarisInfo('Pasien:', p.pasienNama),
                BarisInfo('No. RM:', p.noRm),
                BarisInfo('Tanggal:', formatTanggalPanjang(p.tanggal)),
                BarisInfo('Dokter:', p.dokterNama),
                const Divider(),
                const SizedBox(height: 6),
                _ringkas('Diagnosis', p.diagnosis),
                _ringkas('Tindakan', p.tindakanText),
                _ringkas('Resep', p.resepText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkas(String l, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 12),
        children: [
          TextSpan(
            text: '$l: ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: v),
        ],
      ),
    ),
  );
}

/// Membuat PDF lalu menawarkan simpan/bagikan atau cetak.
Future<void> bukaPdf(
  BuildContext context,
  String judulDok,
  Future<Uint8List> buat,
  String nama,
) async {
  final pilih = await showModalBottomSheet<int>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    builder: (c) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(judulDok, style: judul(18)),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => Navigator.pop(c, 0),
            icon: const Icon(Icons.save_alt),
            label: const Text('Simpan / Bagikan PDF'),
          ),
          const SizedBox(height: 8),
          TombolLembut(
            'Cetak',
            ikon: Icons.print_outlined,
            onPressed: () => Navigator.pop(c, 1),
          ),
        ],
      ),
    ),
  );
  if (pilih == null || !context.mounted) return;
  await jalankan(context, () async {
    final bytes = await buat;
    if (pilih == 0) {
      await DokumenService.instance.bagikanPdf(bytes, nama);
    } else {
      await DokumenService.instance.cetakPdf(bytes, nama);
    }
  });
}

/// 35b - Beri Rating & Ulasan
class UlasanScreen extends StatefulWidget {
  final Antrean antrean;
  final UserProfile pasien;
  const UlasanScreen({super.key, required this.antrean, required this.pasien});

  @override
  State<UlasanScreen> createState() => _UlasanScreenState();
}

class _UlasanScreenState extends State<UlasanScreen> {
  int _bintang = 5;
  final _komentar = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _komentar.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_komentar.text.trim().length < 5) {
      tampilPesan(context, 'Tulis ulasan minimal 5 karakter.', error: true);
      return;
    }
    setState(() => _loading = true);
    final ok = await jalankan(
      context,
      () => DbService.instance.kirimUlasan(
        widget.antrean,
        widget.pasien,
        _bintang,
        _komentar.text,
      ),
      sukses: 'Terima kasih! Ulasan Anda terkirim.',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.antrean;
    return Halaman(
      judul: 'Beri Rating & Ulasan',
      bawah: TombolUtama('Kirim Ulasan', loading: _loading, onPressed: _kirim),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Kartu(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AvatarDokter(a.dokterNama, ukuran: 64),
                const SizedBox(height: 10),
                Text(a.dokterNama, style: judul(17)),
                Text(
                  '${a.poliNama} • ${formatTanggalPendek(a.tanggal)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                BarisBintang(
                  _bintang,
                  ukuran: 36,
                  onPilih: (v) => setState(() => _bintang = v),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _komentar,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    hintText: 'Ceritakan pengalaman Anda dengan pelayanan dokter dan klinik',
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
