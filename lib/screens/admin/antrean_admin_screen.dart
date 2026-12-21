import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 50 - Manajemen Antrean: admin melihat semua antrean dan
/// memajukan status satu langkah (Panggil → Selesai).
class AntreanAdminScreen extends StatefulWidget {
  final bool kembali;
  const AntreanAdminScreen({super.key, this.kembali = false});

  @override
  State<AntreanAdminScreen> createState() => _AntreanAdminScreenState();
}

class _AntreanAdminScreenState extends State<AntreanAdminScreen> {
  String _cari = '';
  String? _status;
  bool _hariIni = true;

  @override
  Widget build(BuildContext context) {
    final hariIni = formatYmd(DateTime.now());
    return Halaman(
      judul: 'Manajemen Antrean',
      sub: _hariIni
          ? 'Hari ini • ${formatTanggalPanjang(hariIni)}'
          : 'Semua tanggal',
      kembali: widget.kembali,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: KolomCari(
              hint: 'Cari pasien, dokter, poli, atau nomor',
              onChanged: (v) => setState(() => _cari = v.trim().toLowerCase()),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              children: [
                _chip(
                  _hariIni ? 'Hari Ini' : 'Semua Tanggal',
                  true,
                  () => setState(() => _hariIni = !_hariIni),
                  ikon: Icons.swap_horiz,
                ),
                const SizedBox(width: 12),
                for (final s in <String?>[null, ...StatusAntrean.semua]) ...[
                  _chip(
                    s == null ? 'Semua' : StatusBadge.teks(s),
                    _status == s,
                    () => setState(() => _status = s),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Antrean>>(
              stream: DbService.instance.semuaAntrean(),
              builder: (context, s) {
                if (s.hasError) return GagalMemuat(s.error!);
                if (!s.hasData) return const Memuat();
                final list = s.data!.where((a) {
                  if (a.batal) return false;
                  if (_hariIni && a.tanggal != hariIni) return false;
                  if (_status != null && a.status != _status) return false;
                  if (_cari.isEmpty) return true;
                  return a.pasienNama.toLowerCase().contains(_cari) ||
                      a.dokterNama.toLowerCase().contains(_cari) ||
                      a.poliNama.toLowerCase().contains(_cari) ||
                      a.kode.toLowerCase().contains(_cari) ||
                      a.kodeBooking.toLowerCase().contains(_cari);
                }).toList();
                if (list.isEmpty) {
                  return const StatusKosong(
                    judul: 'Tidak Ada Antrean',
                    pesan: 'Belum ada antrean yang sesuai dengan filter.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) =>
                      KartuAntreanAdmin(antrean: list[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool pilih, VoidCallback onTap, {IconData? ikon}) {
    return ChoiceChip(
      avatar: ikon == null ? null : Icon(ikon, size: 16),
      showCheckmark: false,
      label: Text(label),
      selected: pilih,
      selectedColor: AppColors.soft,
      side: BorderSide(color: pilih ? AppColors.softBorder : AppColors.border),
      labelStyle: TextStyle(
        color: pilih ? AppColors.primary : AppColors.muted,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

/// Kartu antrean untuk admin, dengan tombol aksi satu langkah.
class KartuAntreanAdmin extends StatelessWidget {
  final Antrean antrean;
  const KartuAntreanAdmin({super.key, required this.antrean});

  @override
  Widget build(BuildContext context) {
    final a = antrean;
    final next = StatusAntrean.berikutnya(a.status);
    return Kartu(
      onTap: () => _detail(context, a),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Lencana(a.kode),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.pasienNama, style: judul(15)),
                    Text(
                      '${a.poliNama} • ${a.dokterNama}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    Text(
                      '${formatTanggalPendek(a.tanggal)} • ${a.jamMulai} WIB',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(a.status),
            ],
          ),
          if (!a.dikonfirmasi || a.dilewati)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 6,
                children: [
                  if (!a.dikonfirmasi)
                    const Lencana(
                      'Belum divalidasi',
                      bg: AppColors.warningSoft,
                      fg: AppColors.warning,
                    ),
                  if (a.dilewati)
                    const Lencana(
                      'Dilewati',
                      bg: AppColors.dangerSoft,
                      fg: AppColors.danger,
                    ),
                ],
              ),
            ),
          if (next != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(),
            ),
            if (a.status == StatusAntrean.terdaftar)
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PanggilPasienScreen(antrean: a),
                        ),
                      ),
                      icon: const Icon(Icons.campaign_outlined, size: 18),
                      label: const Text('Panggil'),
                    ),
                  ),
                  if (!a.dilewati) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                        ),
                        onPressed: () => jalankan(
                          context,
                          () => DbService.instance.lewati(a),
                          sukses: 'Antrean ${a.kode} dilewati.',
                        ),
                        child: const Text('Lewati'),
                      ),
                    ),
                  ],
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                      ),
                      onPressed: () => jalankan(
                        context,
                        () => DbService.instance.panggilUlang(a),
                        sukses: 'Pasien ${a.kode} dipanggil ulang.',
                      ),
                      icon: const Icon(Icons.replay, size: 18),
                      label: const Text('Panggil Ulang'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                        backgroundColor: AppColors.info,
                      ),
                      onPressed: () => majukan(context, a),
                      icon: const Icon(Icons.task_alt, size: 18),
                      label: const Text('Selesai'),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  void _detail(BuildContext context, Antrean a) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Reservasi ${a.kodeBooking}', style: judul(17)),
                ),
                StatusBadge(a.status),
              ],
            ),
            const SizedBox(height: 8),
            BarisInfo('Pasien', a.pasienNama),
            BarisInfo('No. RM', a.noRm, gaya: mono(13)),
            BarisInfo('Nomor Antrean', a.kode, gaya: mono(13)),
            BarisInfo('Poli & Dokter', '${a.poliNama} • ${a.dokterNama}'),
            BarisInfo(
              'Jadwal',
              '${formatTanggalPanjang(a.tanggal)} • ${a.jamMulai} WIB',
            ),
            BarisInfo(
              'Keluhan',
              a.keluhan,
              gaya: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> majukan(BuildContext context, Antrean a) async {
  final next = StatusAntrean.berikutnya(a.status)!;
  final ok = await konfirmasi(
    context,
    'Ubah Status Antrean',
    'Ubah status ${a.kode} (${a.pasienNama}) dari "${StatusAntrean.label(a.status)}" '
        'menjadi "${StatusAntrean.label(next)}"?',
  );
  if (!ok) return;
  try {
    await DbService.instance.majukanStatus(a);
    if (context.mounted) {
      tampilPesan(
        context,
        'Antrean ${a.kode} kini berstatus ${StatusAntrean.label(next)}.',
      );
    }
  } catch (e) {
    if (context.mounted) {
      tampilPesan(context, AuthService.pesanError(e), error: true);
    }
  }
}

/// 51 - Panggil Pasien
class PanggilPasienScreen extends StatefulWidget {
  final Antrean antrean;
  const PanggilPasienScreen({super.key, required this.antrean});

  @override
  State<PanggilPasienScreen> createState() => _PanggilPasienScreenState();
}

class _PanggilPasienScreenState extends State<PanggilPasienScreen> {
  bool _loading = false;

  Future<void> _panggil() async {
    setState(() => _loading = true);
    try {
      await DbService.instance.majukanStatus(widget.antrean);
      if (!mounted) return;
      tampilPesan(context, 'Pasien ${widget.antrean.kode} dipanggil.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.antrean;
    return Halaman(
      judul: 'Panggil Pasien',
      bawah: TombolUtama(
        'Konfirmasi Panggilan Pasien',
        loading: _loading,
        onPressed: _panggil,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Kartu(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.soft,
                  child: Icon(
                    Icons.campaign_outlined,
                    color: AppColors.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Nomor Antrean',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                Text(a.kode, style: mono(36)),
                const SizedBox(height: 12),
                Text(a.pasienNama, style: judul(19)),
                const SizedBox(height: 2),
                Text(
                  '${a.poliNama} • ${a.dokterNama}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
