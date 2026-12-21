import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import '../auth/lupa_sandi_screen.dart';
import '../pasien/profil_pasien_screen.dart';
import '../umum/hasil_pemeriksaan_screen.dart';
import '../umum/notifikasi_screen.dart';
import 'pemeriksaan_screen.dart';

/// Navigasi utama dokter: Beranda, Jadwal, Antrean, Rekam Medis, Profil.
class DokterHome extends StatefulWidget {
  final UserProfile profil;
  const DokterHome({super.key, required this.profil});

  @override
  State<DokterHome> createState() => _DokterHomeState();
}

class _DokterHomeState extends State<DokterHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.profil;
    return StreamBuilder<Dokter?>(
      stream: DbService.instance.dokterById(p.dokterId),
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: Memuat()));
        }
        final d = s.data;
        if (d == null) {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const StatusKosong(
                      ikon: Icons.gpp_bad_outlined,
                      judul: 'Data Dokter Tidak Ditemukan',
                      pesan: 'Akun ini belum terhubung ke data dokter. Hubungi admin klinik.',
                    ),
                    TombolLembut(
                      'Keluar',
                      bahaya: true,
                      onPressed: () => keluarAkun(context),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final halaman = [
          DasborDokterScreen(
            profil: p,
            dokter: d,
            keTab: (i) => setState(() => _tab = i),
          ),
          JadwalDokterScreen(dokter: d),
          AntreanDokterScreen(dokter: d),
          RiwayatPemeriksaanScreen(dokter: d),
          ProfilDokterScreen(profil: p, dokter: d),
        ];
        return PendengarNotifikasi(
          uid: p.uid,
          child: Scaffold(
            body: IndexedStack(index: _tab, children: halaman),
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Beranda',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calendar_month_outlined),
                    selectedIcon: Icon(Icons.calendar_month),
                    label: 'Jadwal',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.groups_outlined),
                    selectedIcon: Icon(Icons.groups),
                    label: 'Antrean',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment),
                    label: 'Rekam Medis',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

List<Antrean> _hariIni(List<Antrean> l) {
  final h = formatYmd(DateTime.now());
  return l.where((a) => a.tanggal == h && !a.batal).toList()..sort((a, b) {
    final j = a.jamMulai.compareTo(b.jamMulai);
    return j != 0 ? j : a.nomor.compareTo(b.nomor);
  });
}

/// 56 - Dasbor Dokter
class DasborDokterScreen extends StatelessWidget {
  final UserProfile profil;
  final Dokter dokter;
  final ValueChanged<int> keTab;
  const DasborDokterScreen({
    super.key,
    required this.profil,
    required this.dokter,
    required this.keTab,
  });

  @override
  Widget build(BuildContext context) {
    final d = dokter;
    return StreamBuilder<List<Antrean>>(
      stream: DbService.instance.antreanDokter(d.id),
      builder: (context, s) {
        final hari = _hariIni(s.data ?? const []);
        final menunggu = hari.where((a) => a.aktif).toList();
        final selesai = hari.where((a) => a.selesai).length;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.of(context).padding.top + 18,
                8,
                20,
              ),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Text(
                      d.inisial,
                      style: judul(20, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Selamat Bertugas,',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        Text(d.nama, style: judul(17, color: Colors.white)),
                        const SizedBox(height: 4),
                        Lencana(
                          d.poliNama,
                          bg: const Color(0x33FFFFFF),
                          fg: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  LoncengNotifikasi(uid: profil.uid, warna: Colors.white),
                  IconButton(
                    onPressed: () => keluarAkun(context),
                    icon: const Icon(Icons.logout, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DataKlinik(
                    builder: (context, k) {
                      final js = k
                          .jadwalDokter(d.id)
                          .where(
                            (j) => j.weekdays.contains(DateTime.now().weekday),
                          )
                          .toList();
                      final libur = k.tanggalLibur.contains(
                        formatYmd(DateTime.now()),
                      );
                      return Kartu(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Jadwal Praktik Hari Ini',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    libur
                                        ? 'Klinik Libur'
                                        : js.isEmpty
                                        ? 'Tidak ada jadwal'
                                        : js
                                              .map((j) => '${j.jamText} WIB')
                                              .join(', '),
                                    style: judul(18),
                                  ),
                                  Text(
                                    formatTanggalPanjang(
                                      formatYmd(DateTime.now()),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (js.isNotEmpty && !libur) const Lencana('Aktif'),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Angka(
                          '${hari.length}',
                          'Total Pasien',
                          AppColors.text,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Angka(
                          '${menunggu.length}',
                          'Menunggu',
                          AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Angka('$selesai', 'Selesai', AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  JudulBagian(
                    'Antrean Pasien Berikutnya',
                    aksi: 'Lihat Semua',
                    onAksi: () => keTab(2),
                  ),
                  if (s.hasError)
                    GagalMemuat(s.error!)
                  else if (!s.hasData)
                    const Memuat()
                  else if (menunggu.isEmpty)
                    const StatusKosong(
                      judul: 'Belum Ada Antrean',
                      pesan:
                          'Pasien yang terdaftar hari ini akan muncul di sini.',
                    )
                  else
                    for (final a in menunggu.take(3)) ...[
                      KartuAntreanDokter(antrean: a, dokter: d),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Angka extends StatelessWidget {
  final String nilai;
  final String label;
  final Color warna;
  const _Angka(this.nilai, this.label, this.warna);

  @override
  Widget build(BuildContext context) => Kartu(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Column(
      children: [
        Text(nilai, style: judul(22, color: warna)),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    ),
  );
}

/// Kartu antrean di sisi dokter: Detail Pasien / Mulai Periksa.
class KartuAntreanDokter extends StatelessWidget {
  final Antrean antrean;
  final Dokter dokter;
  const KartuAntreanDokter({
    super.key,
    required this.antrean,
    required this.dokter,
  });

  @override
  Widget build(BuildContext context) {
    final a = antrean;
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Lencana(a.kode),
              const SizedBox(width: 10),
              Expanded(child: Text(a.pasienNama, style: judul(16))),
              if (a.dilewati && a.status == StatusAntrean.terdaftar)
                const Lencana(
                  'Dilewati',
                  bg: Color(0xFFF1F5F9),
                  fg: AppColors.muted,
                )
              else
                StatusBadge(a.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${a.noRm} • ${a.jamMulai} WIB',
            style: mono(12, color: AppColors.muted, weight: FontWeight.w500),
          ),
          if (a.keluhan.isNotEmpty)
            Text(
              'Keluhan: ${a.keluhan}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          const SizedBox(height: 10),
          if (a.selesai)
            TombolLembut(
              'Lihat Rekam Medis',
              tinggi: 42,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DetailPemeriksaanScreen(pemeriksaanId: a.pemeriksaanId),
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TombolLembut(
                    'Detail Pasien',
                    tinggi: 42,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailPasienDokterScreen(
                          antrean: a,
                          dokter: dokter,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(42),
                    ),
                    onPressed: () => mulaiPemeriksaan(context, a, dokter),
                    child: const Text('Mulai Periksa'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// 57 - Jadwal Praktik Mingguan
class JadwalDokterScreen extends StatelessWidget {
  final Dokter dokter;
  const JadwalDokterScreen({super.key, required this.dokter});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Jadwal Praktik Mingguan',
      sub: '${dokter.nama} • ${dokter.poliNama}',
      kembali: false,
      body: DataKlinik(
        semua: true,
        builder: (context, k) {
          final js = k.jadwalDokter(dokter.id);
          final hariIni = DateTime.now().weekday;
          final libur = k.libur
              .where((l) => l.tanggal.compareTo(formatYmd(DateTime.now())) >= 0)
              .toList();
          if (js.isEmpty && libur.isEmpty) {
            return const StatusKosong(
              ikon: Icons.event_busy_outlined,
              judul: 'Belum Ada Jadwal',
              pesan: 'Jadwal praktik diatur oleh admin klinik.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final j in js) ...[
                Kartu(
                  garis: j.weekdays.contains(hariIni)
                      ? AppColors.splash
                      : AppColors.border,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (j.weekdays.contains(hariIni))
                              Lencana('Hari Ini • ${daftarHari[hariIni - 1]}')
                            else
                              Text(
                                j.hari.join(', '),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text('${j.jamText} WIB', style: judul(17)),
                            if (j.weekdays.contains(hariIni))
                              StreamBuilder<InfoSesi>(
                                stream: DbService.instance.sesiStream(
                                  '${j.id}_${formatYmd(DateTime.now())}',
                                ),
                                builder: (context, s) => Text(
                                  'Kuota: ${s.data?.jumlah ?? 0} / ${j.kuota} pasien terdaftar',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                              )
                            else
                              Text(
                                'Kuota: ${j.kuota} pasien / hari',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Lencana(
                        j.weekdays.contains(hariIni) ? 'Aktif' : 'Rutin',
                        bg: j.weekdays.contains(hariIni)
                            ? AppColors.soft
                            : const Color(0xFFF1F5F9),
                        fg: j.weekdays.contains(hariIni)
                            ? AppColors.primary
                            : AppColors.muted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              for (final l in libur) ...[
                Kartu(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatTanggalPanjang(l.tanggal),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(l.keterangan, style: judul(17)),
                            const Text(
                              'Klinik Tutup',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Lencana(
                        'Libur',
                        bg: AppColors.dangerSoft,
                        fg: AppColors.danger,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// 58 - Antrean Pasien (hari ini / semua tanggal)
class AntreanDokterScreen extends StatefulWidget {
  final Dokter dokter;
  const AntreanDokterScreen({super.key, required this.dokter});

  @override
  State<AntreanDokterScreen> createState() => _AntreanDokterScreenState();
}

class _AntreanDokterScreenState extends State<AntreanDokterScreen> {
  int _tab = 0; // 0 Hari ini, 1 Mendatang, 2 Selesai

  @override
  Widget build(BuildContext context) {
    final hari = formatYmd(DateTime.now());
    return StreamBuilder<List<Antrean>>(
      stream: DbService.instance.antreanDokter(widget.dokter.id),
      builder: (context, s) {
        final semua = (s.data ?? const <Antrean>[])
            .where((a) => !a.batal)
            .toList();
        final hariIni = _hariIni(semua);
        final list = switch (_tab) {
          0 => hariIni.where((a) => a.aktif).toList(),
          1 =>
            semua
                .where((a) => a.aktif && a.tanggal.compareTo(hari) > 0)
                .toList()
              ..sort((a, b) => a.tanggal.compareTo(b.tanggal)),
          _ => semua.where((a) => a.selesai).toList(),
        };
        return Halaman(
          judul: 'Antrean Pasien ${widget.dokter.poliNama}',
          sub:
              '${formatTanggalPendek(hari)} • ${hariIni.where((a) => a.aktif).length} Menunggu',
          kembali: false,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TabSegmen(
                  label: const ['Hari Ini', 'Mendatang', 'Selesai'],
                  pilih: _tab,
                  onPilih: (i) => setState(() => _tab = i),
                ),
              ),
              Expanded(
                child: s.hasError
                    ? GagalMemuat(s.error!)
                    : !s.hasData
                    ? const Memuat()
                    : list.isEmpty
                    ? const StatusKosong(
                        judul: 'Tidak Ada Antrean',
                        pesan: 'Belum ada pasien pada daftar ini.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_tab != 0)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 4,
                                  left: 4,
                                ),
                                child: Text(
                                  formatTanggalPanjang(list[i].tanggal),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                            KartuAntreanDokter(
                              antrean: list[i],
                              dokter: widget.dokter,
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 59 - Detail Pasien (Dokter)
class DetailPasienDokterScreen extends StatelessWidget {
  final Antrean antrean;
  final Dokter dokter;
  const DetailPasienDokterScreen({
    super.key,
    required this.antrean,
    required this.dokter,
  });

  @override
  Widget build(BuildContext context) {
    final a = antrean;
    return Halaman(
      judul: 'Detail Pasien',
      bawah: a.aktif
          ? TombolUtama(
              'Mulai Pemeriksaan',
              onPressed: () => mulaiPemeriksaan(context, a, dokter),
            )
          : null,
      body: StreamBuilder<UserProfile?>(
        stream: DbService.instance.userById(a.pasienId),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData && s.connectionState == ConnectionState.waiting) {
            return const Memuat();
          }
          final p = s.data;
          return FutureBuilder<AnggotaKeluarga?>(
            future: a.keluargaId.isEmpty
                ? Future.value(null)
                : DbService.instance.anggotaKeluarga(a.pasienId, a.keluargaId),
            builder: (context, kf) {
              final kel = kf.data;
              final umur = kel?.umur ?? p?.umur;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Kartu(
                    child: Column(
                      children: [
                        BarisInfo(
                          'Nama',
                          '${a.pasienNama}${umur == null ? '' : ' ($umur Thn)'}',
                        ),
                        BarisInfo('No. RM', a.noRm, gaya: mono(13)),
                        BarisInfo(
                          'Jenis Kelamin',
                          kel?.jenisKelamin ?? p?.jenisKelamin ?? '',
                        ),
                        if (kel == null) ...[
                          BarisInfo('Golongan Darah', p?.golDarah ?? ''),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                const Text(
                                  'Alergi',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const Spacer(),
                                if ((p?.alergi ?? '').isEmpty)
                                  const Text('-')
                                else
                                  Lencana(
                                    p!.alergi,
                                    bg: AppColors.dangerSoft,
                                    fg: AppColors.danger,
                                  ),
                              ],
                            ),
                          ),
                        ] else
                          BarisInfo(
                            'Hubungan',
                            '${kel.hubungan} dari ${p?.nama ?? '-'}',
                          ),
                        BarisInfo(
                          'Keluhan',
                          a.keluhan,
                          gaya: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Kartu(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RiwayatMedisPasienScreen(
                          noRm: a.noRm,
                          nama: a.pasienNama,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Riwayat Medis Sebelumnya',
                                style: judul(15),
                              ),
                              StreamBuilder<List<Pemeriksaan>>(
                                stream: DbService.instance.pemeriksaanNoRm(
                                  a.noRm,
                                ),
                                builder: (context, r) => Text(
                                  '${r.data?.length ?? 0} kunjungan tercatat',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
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
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// 60 - Riwayat Medis Pasien
class RiwayatMedisPasienScreen extends StatelessWidget {
  final String noRm;
  final String nama;
  const RiwayatMedisPasienScreen({
    super.key,
    required this.noRm,
    required this.nama,
  });

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Riwayat Medis Pasien',
      sub: '$nama • $noRm',
      body: StreamBuilder<List<Pemeriksaan>>(
        stream: DbService.instance.pemeriksaanNoRm(noRm),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          if (s.data!.isEmpty) {
            return const StatusKosong(
              judul: 'Belum Ada Riwayat Medis',
              pesan: 'Pasien ini belum pernah diperiksa.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: s.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => KartuRekamMedis(p: s.data![i]),
          );
        },
      ),
    );
  }
}

class KartuRekamMedis extends StatelessWidget {
  final Pemeriksaan p;
  final bool tampilPasien;
  const KartuRekamMedis({
    super.key,
    required this.p,
    this.tampilPasien = false,
  });

  @override
  Widget build(BuildContext context) {
    return Kartu(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailPemeriksaanScreen(pemeriksaanId: p.id),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${formatTanggalPendek(p.tanggal)}${tampilPasien ? '' : ' • ${p.poliNama}'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (tampilPasien) ...[
                      const SizedBox(width: 8),
                      const Lencana('Selesai'),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  tampilPasien ? p.pasienNama : p.diagnosis,
                  style: judul(16),
                ),
                Text(
                  tampilPasien
                      ? '${p.diagnosis} • ${p.poliNama}'
                      : 'Tindakan: ${p.tindakanText} • Resep: ${p.resepText}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.primary),
        ],
      ),
    );
  }
}

/// 69 - Riwayat Pemeriksaan (tab Rekam Medis)
class RiwayatPemeriksaanScreen extends StatefulWidget {
  final Dokter dokter;
  const RiwayatPemeriksaanScreen({super.key, required this.dokter});

  @override
  State<RiwayatPemeriksaanScreen> createState() =>
      _RiwayatPemeriksaanScreenState();
}

class _RiwayatPemeriksaanScreenState extends State<RiwayatPemeriksaanScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Riwayat Pemeriksaan',
      sub: 'Catatan rekam medis yang telah diselesaikan',
      kembali: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: KolomCari(
              hint: 'Cari nama pasien, No. RM, atau diagnosis',
              onChanged: (v) => setState(() => _cari = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Pemeriksaan>>(
              stream: DbService.instance.pemeriksaanDokter(widget.dokter.id),
              builder: (context, s) {
                if (s.hasError) return GagalMemuat(s.error!);
                if (!s.hasData) return const Memuat();
                final list = s.data!
                    .where(
                      (p) =>
                          p.pasienNama.toLowerCase().contains(_cari) ||
                          p.noRm.toLowerCase().contains(_cari) ||
                          p.diagnosis.toLowerCase().contains(_cari),
                    )
                    .toList();
                if (list.isEmpty) {
                  return StatusKosong(
                    judul: s.data!.isEmpty
                        ? 'Belum Ada Rekam Medis'
                        : 'Tidak Ditemukan',
                    pesan: s.data!.isEmpty
                        ? 'Pemeriksaan yang Anda selesaikan akan tercatat di sini.'
                        : 'Tidak ada rekam medis yang cocok dengan "$_cari".',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) =>
                      KartuRekamMedis(p: list[i], tampilPasien: true),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 70b - Profil Dokter
class ProfilDokterScreen extends StatelessWidget {
  final UserProfile profil;
  final Dokter dokter;
  const ProfilDokterScreen({
    super.key,
    required this.profil,
    required this.dokter,
  });

  @override
  Widget build(BuildContext context) {
    final d = dokter;
    return Halaman(
      judul: 'Profil Dokter',
      kembali: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Kartu(
            child: Row(
              children: [
                AvatarDokter(d.nama, ukuran: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.nama, style: judul(17)),
                      Text(
                        '${d.poliNama}${d.sip.isEmpty ? '' : ' • SIP: ${d.sip}'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      StreamBuilder<List<Ulasan>>(
                        stream: DbService.instance.ulasanDokter(d.id),
                        builder: (context, s) {
                          final (r, n) = ringkasRating(s.data ?? const []);
                          return LencanaRating(r, n);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Kartu(
            child: Column(
              children: [
                BarisInfo('Spesialisasi', d.spesialisasi),
                BarisInfo('Email', profil.email),
                BarisInfo('Username', profil.username),
                BarisInfo('No. Telepon', d.noHp),
              ],
            ),
          ),
          const SizedBox(height: 12),
          KartuMenu([
            (
              'Notifikasi',
              Icons.notifications_none,
              () => buka(context, NotifikasiScreen(uid: profil.uid)),
            ),
            (
              'Ubah Kata Sandi',
              Icons.lock_outline,
              () => buka(context, const UbahKataSandiScreen()),
            ),
          ]),
          const SizedBox(height: 16),
          TombolLembut(
            'Keluar Akun Dokter',
            ikon: Icons.logout,
            bahaya: true,
            onPressed: () => keluarAkun(context),
          ),
        ],
      ),
    );
  }
}
