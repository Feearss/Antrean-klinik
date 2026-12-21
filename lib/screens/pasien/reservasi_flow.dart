import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/db_service.dart';
import '../../services/notification_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import 'tiket_screen.dart';

/// 22 - Pilih Jadwal Kunjungan
class PilihJadwalScreen extends StatefulWidget {
  final UserProfile profil;
  final String dokterId;
  const PilihJadwalScreen({
    super.key,
    required this.profil,
    required this.dokterId,
  });

  @override
  State<PilihJadwalScreen> createState() => _PilihJadwalScreenState();
}

class _PilihJadwalScreenState extends State<PilihJadwalScreen> {
  DateTime? _tanggal;
  Jadwal? _sesi;

  /// Tanggal praktik terdekat dari semua jadwal dokter (maks. 8).
  List<DateTime> _tanggalTersedia(List<Jadwal> js, Set<String> libur) {
    final set = <DateTime>{
      for (final j in js) ...j.tanggalBerikut(jumlah: 6, libur: libur),
    };
    return (set.toList()..sort()).take(8).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DataKlinik(
      builder: (context, k) {
        final d = k.dokterById(widget.dokterId);
        final js = k.jadwalDokter(widget.dokterId);
        final daftarTgl = _tanggalTersedia(js, k.tanggalLibur);
        _tanggal ??= daftarTgl.firstOrNull;
        final sesiHariItu = _tanggal == null
            ? <Jadwal>[]
            : (js
                  .where(
                    (j) => j
                        .tanggalBerikut(jumlah: 6, libur: k.tanggalLibur)
                        .contains(_tanggal),
                  )
                  .toList()
                ..sort((a, b) => a.jamMulai.compareTo(b.jamMulai)));
        if (_sesi != null && !sesiHariItu.any((j) => j.id == _sesi!.id)) {
          _sesi = null;
        }

        return Halaman(
          judul: 'Pilih Jadwal Kunjungan',
          sub: d == null ? null : '${d.nama} • ${d.poliNama}',
          bawah: TombolUtama(
            'Lanjut Konfirmasi',
            ikon: Icons.arrow_forward,
            onPressed: _sesi == null || _tanggal == null
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => KonfirmasiReservasiScreen(
                        profil: widget.profil,
                        jadwal: _sesi!,
                        tanggal: _tanggal!,
                      ),
                    ),
                  ),
          ),
          body: daftarTgl.isEmpty
              ? const StatusKosong(
                  ikon: Icons.event_busy_outlined,
                  judul: 'Belum Ada Jadwal',
                  pesan: 'Dokter ini belum memiliki jadwal praktik dalam 4 minggu ke depan.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(
                      'Tanggal Tersedia (${DateFormat('MMMM yyyy', 'id_ID').format(_tanggal!)})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 76,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: daftarTgl.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final t = daftarTgl[i];
                          final pilih = t == _tanggal;
                          return _KotakPilihan(
                            pilih: pilih,
                            lebar: 78,
                            onTap: () => setState(() {
                              _tanggal = t;
                              _sesi = null;
                            }),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('EEE', 'id_ID').format(t),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: pilih
                                        ? AppColors.primary
                                        : AppColors.muted,
                                  ),
                                ),
                                Text(
                                  '${t.day}',
                                  style: judul(
                                    18,
                                    color: pilih
                                        ? AppColors.primary
                                        : AppColors.text,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM', 'id_ID').format(t),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: pilih
                                        ? AppColors.primary
                                        : AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Jam Praktik & Sisa Kuota',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    for (final j in sesiHariItu) ...[
                      FutureBuilder<InfoSesi>(
                        key: ValueKey('${j.id}_$_tanggal'),
                        future: DbService.instance.sesi(j.id, _tanggal!),
                        builder: (context, s) {
                          final terisi = s.data?.jumlah ?? 0;
                          final sisa = (j.kuota - terisi).clamp(0, 9999);
                          final penuh = s.hasData && sisa == 0;
                          final pilih = _sesi?.id == j.id;
                          return _KotakPilihan(
                            pilih: pilih,
                            nonaktif: penuh,
                            onTap: penuh
                                ? null
                                : () => setState(() => _sesi = j),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${j.jamText} WIB',
                                    style:
                                        mono(
                                          14,
                                          color: penuh
                                              ? AppColors.muted
                                              : (pilih
                                                    ? AppColors.primary
                                                    : AppColors.text),
                                          weight: FontWeight.w600,
                                        ).copyWith(
                                          decoration: penuh
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                  ),
                                  const Spacer(),
                                  if (!s.hasData)
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  else
                                    Lencana(
                                      penuh ? 'Penuh' : 'Sisa $sisa Kuota',
                                      bg: penuh
                                          ? AppColors.dangerSoft
                                          : AppColors.soft,
                                      fg: penuh
                                          ? AppColors.danger
                                          : AppColors.primary,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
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

class _KotakPilihan extends StatelessWidget {
  final bool pilih;
  final bool nonaktif;
  final double? lebar;
  final VoidCallback? onTap;
  final Widget child;
  const _KotakPilihan({
    required this.pilih,
    required this.child,
    this.onTap,
    this.lebar,
    this.nonaktif = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: nonaktif
          ? const Color(0xFFF1F5F9)
          : (pilih ? AppColors.soft : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: pilih ? AppColors.splash : AppColors.border,
          width: pilih ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(width: lebar, child: child),
      ),
    );
  }
}

/// 23 - Konfirmasi Reservasi
class KonfirmasiReservasiScreen extends StatefulWidget {
  final UserProfile profil;
  final Jadwal jadwal;
  final DateTime tanggal;
  const KonfirmasiReservasiScreen({
    super.key,
    required this.profil,
    required this.jadwal,
    required this.tanggal,
  });

  @override
  State<KonfirmasiReservasiScreen> createState() =>
      _KonfirmasiReservasiScreenState();
}

class _KonfirmasiReservasiScreenState extends State<KonfirmasiReservasiScreen> {
  final _form = GlobalKey<FormState>();
  final _keluhan = TextEditingController();
  bool _loading = false;
  AnggotaKeluarga? _untuk; // null = pemilik akun

  @override
  void dispose() {
    _keluhan.dispose();
    super.dispose();
  }

  Future<void> _konfirmasi() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final a = await DbService.instance.buatAntrean(
        pasien: widget.profil,
        jadwal: widget.jadwal,
        tanggal: widget.tanggal,
        keluhan: _keluhan.text,
        keluarga: _untuk,
      );
      await NotificationService.instance.jadwalkanPengingat(a);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => ReservasiBerhasilScreen(antrean: a)),
        (r) => r.isFirst,
      );
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = widget.jadwal;
    final p = widget.profil;
    final tgl = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(widget.tanggal);
    return Halaman(
      judul: 'Konfirmasi Reservasi',
      bawah: TombolUtama(
        'Konfirmasi Reservasi',
        ikon: Icons.check_circle_outline,
        loading: _loading,
        onPressed: _konfirmasi,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Kartu(
              child: StreamBuilder<List<AnggotaKeluarga>>(
                stream: DbService.instance.keluargaStream(p.uid),
                builder: (context, s) {
                  final kel = s.data ?? const <AnggotaKeluarga>[];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Data Pasien',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (kel.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          initialValue: _untuk?.id ?? '',
                          decoration: const InputDecoration(
                            labelText: 'Reservasi untuk',
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '',
                              child: Text('${p.nama} (Saya)'),
                            ),
                            for (final k in kel)
                              DropdownMenuItem(
                                value: k.id,
                                child: Text('${k.nama} (${k.hubungan})'),
                              ),
                          ],
                          onChanged: (v) => setState(
                            () => _untuk = kel
                                .where((k) => k.id == v)
                                .firstOrNull,
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      BarisInfo('Nama Pasien', _untuk?.nama ?? p.nama),
                      const Divider(),
                      BarisInfo(
                        'No. Rekam Medis',
                        _untuk?.noRm ?? p.noRm,
                        gaya: mono(13),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Kartu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Jadwal',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  BarisInfo('Poli Tujuan', j.poliNama),
                  BarisInfo('Dokter', j.dokterNama),
                  BarisInfo('Tanggal', tgl),
                  BarisInfo('Jam Praktik', '${j.jamText} WIB', gaya: mono(13)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Kartu(
              child: IsianBerlabel(
                'Keluhan',
                child: TextFormField(
                  controller: _keluhan,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    hintText: 'Ceritakan keluhan Anda secara singkat',
                  ),
                  validator: (v) {
                    final w = Validasi.wajib(v, 'Keluhan');
                    if (w != null) return w;
                    return v!.trim().length < 5
                        ? 'Keluhan minimal 5 karakter'
                        : null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Kartu(
              warna: AppColors.soft,
              garis: AppColors.softBorder,
              padding: EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Nomor antrean diterbitkan otomatis dan akan divalidasi oleh admin klinik. '
                      'Pengingat dikirim ke ponsel Anda sebelum jadwal periksa.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 24 - Reservasi Berhasil
class ReservasiBerhasilScreen extends StatelessWidget {
  final Antrean antrean;
  const ReservasiBerhasilScreen({super.key, required this.antrean});

  @override
  Widget build(BuildContext context) {
    final a = antrean;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              const KotakIkon(Icons.event_available, ukuran: 80),
              const SizedBox(height: 20),
              Text(
                'Reservasi Berhasil!',
                style: judul(24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Jadwal kunjungan Anda telah tercatat dan nomor antrean telah diterbitkan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const SizedBox(height: 20),
              Kartu(
                warna: AppColors.background,
                child: Column(
                  children: [
                    BarisInfo('Kode Booking', a.kodeBooking, gaya: mono(16)),
                    BarisInfo('Nomor Antrean', a.kode, gaya: mono(16)),
                    BarisInfo(
                      'Poli & Dokter',
                      '${a.poliNama} • ${a.dokterNama}',
                      gaya: const TextStyle(fontSize: 13),
                    ),
                    BarisInfo(
                      'Jadwal',
                      '${formatTanggalPendek(a.tanggal)} • ${a.jamMulai} WIB',
                      gaya: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TombolUtama(
                'Lihat Tiket Antrean',
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TiketScreen(antreanId: a.id),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TombolLembut(
                'Kembali ke Beranda',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
