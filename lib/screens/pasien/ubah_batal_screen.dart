import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../services/notification_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';

/// 27 - Ubah Jadwal Janji (hanya > 2 jam sebelum praktik).
class UbahJadwalScreen extends StatefulWidget {
  final Antrean antrean;
  const UbahJadwalScreen({super.key, required this.antrean});

  @override
  State<UbahJadwalScreen> createState() => _UbahJadwalScreenState();
}

class _UbahJadwalScreenState extends State<UbahJadwalScreen> {
  (Jadwal, DateTime)? _pilih;
  bool _loading = false;

  Future<void> _simpan() async {
    final p = _pilih!;
    setState(() => _loading = true);
    final ok = await jalankan(context, () async {
      final baru = await DbService.instance.ubahJadwal(
        widget.antrean,
        p.$1,
        p.$2,
      );
      await NotificationService.instance.batalkanPengingat(baru.id);
      await NotificationService.instance.jadwalkanPengingat(baru);
    }, sukses: 'Jadwal reservasi berhasil diperbarui.');
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.antrean;
    final bisa = a.bisaDiubah;
    return Halaman(
      judul: 'Ubah Jadwal Janji',
      bawah: TombolUtama(
        bisa ? 'Konfirmasi Ubah Jadwal' : 'Tidak tersedia kurang dari 2 jam',
        loading: _loading,
        onPressed: bisa && _pilih != null ? _simpan : null,
      ),
      body: DataKlinik(
        builder: (context, k) {
          final js = k.jadwalDokter(a.dokterId);
          final slot =
              <(Jadwal, DateTime)>[
                for (final j in js)
                  for (final t in j.tanggalBerikut(
                    jumlah: 4,
                    libur: k.tanggalLibur,
                  ))
                    if (!(j.id == a.jadwalId && formatYmd(t) == a.tanggal))
                      (j, t),
              ]..sort((x, y) {
                final c = x.$2.compareTo(y.$2);
                return c != 0 ? c : x.$1.jamMulai.compareTo(y.$1.jamMulai);
              });
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Kartu(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jadwal Saat Ini',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatTanggalPanjang(a.tanggal)} • ${a.jamMulai} WIB',
                      style: judul(17),
                    ),
                    Text(
                      '${a.poliNama} • ${a.dokterNama}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (!bisa)
                const KotakInfo(
                  'Jadwal hanya dapat diubah paling lambat 2 jam sebelum jam praktik dimulai.',
                  bahaya: true,
                )
              else
                Kartu(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pilih Jadwal Pengganti',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      if (slot.isEmpty)
                        const Text(
                          'Belum ada jadwal lain dari dokter ini.',
                          style: TextStyle(color: AppColors.muted),
                        )
                      else
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 3.2,
                          children: [
                            for (final sl in slot)
                              _Slot(
                                teks:
                                    '${DateFormat('EEE, d MMM', 'id_ID').format(sl.$2)} • ${sl.$1.jamMulai}',
                                pilih:
                                    _pilih?.$1.id == sl.$1.id &&
                                    _pilih?.$2 == sl.$2,
                                onTap: () => setState(() => _pilih = sl),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              const KotakInfo(
                'Nomor antrean akan diterbitkan ulang sesuai jadwal baru dan '
                'reservasi perlu divalidasi kembali oleh admin.',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  final String teks;
  final bool pilih;
  final VoidCallback onTap;
  const _Slot({required this.teks, required this.pilih, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: pilih ? AppColors.soft : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: pilih ? AppColors.splash : AppColors.border,
          width: pilih ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Center(
          child: Text(
            teks,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: pilih ? AppColors.primary : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

const alasanPembatalan = [
  'Berhalangan hadir / jadwal bentrok',
  'Sudah sembuh / tidak perlu periksa',
  'Ingin ganti dokter atau poli',
  'Salah memilih jadwal',
  'Lainnya',
];

/// 28 - Batalkan Janji Temu (hanya > 2 jam sebelum praktik).
class BatalkanJanjiScreen extends StatefulWidget {
  final Antrean antrean;
  const BatalkanJanjiScreen({super.key, required this.antrean});

  @override
  State<BatalkanJanjiScreen> createState() => _BatalkanJanjiScreenState();
}

class _BatalkanJanjiScreenState extends State<BatalkanJanjiScreen> {
  String _alasan = alasanPembatalan.first;
  bool _loading = false;

  Future<void> _batal() async {
    final a = widget.antrean;
    final yakin = await konfirmasi(
      context,
      'Batalkan Reservasi?',
      'Reservasi ${a.kodeBooking} akan dibatalkan dan nomor antrean ${a.kode} tidak berlaku lagi.',
      ya: 'Batalkan',
      bahaya: true,
    );
    if (!yakin || !mounted) return;
    setState(() => _loading = true);
    final ok = await jalankan(context, () async {
      await DbService.instance.batalkan(a, _alasan, olehAdmin: false);
      await NotificationService.instance.batalkanPengingat(a.id);
    });
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PembatalanBerhasilScreen(antrean: a)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.antrean;
    final bisa = a.bisaDiubah;
    return Halaman(
      judul: 'Batalkan Janji Temu',
      bawah: bisa
          ? TombolLembut(
              'Batalkan Reservasi',
              bahaya: true,
              onPressed: _loading ? null : _batal,
            )
          : const FilledButton(
              onPressed: null,
              child: Text('Tidak tersedia kurang dari 2 jam'),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${a.kodeBooking} • Antrean ${a.kode}', style: mono(12)),
                const SizedBox(height: 4),
                Text('${a.dokterNama} (${a.poliNama})', style: judul(17)),
                Text(
                  '${formatTanggalPendek(a.tanggal)} • ${a.jamMulai} WIB',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Kartu(
            child: IsianBerlabel(
              'Alasan Pembatalan',
              child: DropdownButtonFormField<String>(
                initialValue: _alasan,
                isExpanded: true,
                items: [
                  for (final x in alasanPembatalan)
                    DropdownMenuItem(value: x, child: Text(x)),
                ],
                onChanged: bisa ? (v) => setState(() => _alasan = v!) : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (!bisa)
            const KotakInfo(
              'Pembatalan hanya dapat dilakukan paling lambat 2 jam sebelum jam praktik. '
              'Silakan hubungi klinik.',
              bahaya: true,
            ),
        ],
      ),
    );
  }
}

/// Reservasi • Pembatalan Berhasil
class PembatalanBerhasilScreen extends StatelessWidget {
  final Antrean antrean;
  const PembatalanBerhasilScreen({super.key, required this.antrean});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              const CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.dangerSoft,
                child: Icon(
                  Icons.event_busy,
                  size: 38,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Reservasi Dibatalkan',
                style: judul(22, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Reservasi ${antrean.kodeBooking} telah dibatalkan. Anda dapat membuat '
                'reservasi baru kapan saja.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const Spacer(),
              TombolUtama('Kembali', onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
      ),
    );
  }
}
