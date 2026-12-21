import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 37 - Manajemen Pasien (lihat & cari data pasien terdaftar).
class PasienAdminScreen extends StatefulWidget {
  const PasienAdminScreen({super.key});

  @override
  State<PasienAdminScreen> createState() => _PasienAdminScreenState();
}

class _PasienAdminScreenState extends State<PasienAdminScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Manajemen Pasien',
      sub: 'Data pasien yang terdaftar melalui aplikasi',
      kembali: false,
      aksi: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const StadiumBorder(),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TambahPasienScreen()),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: KolomCari(
              hint: 'Cari nama, No. RM, atau NIK',
              onChanged: (v) => setState(() => _cari = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<UserProfile>>(
              stream: DbService.instance.pasienStream(),
              builder: (context, s) {
                if (s.hasError) return GagalMemuat(s.error!);
                if (!s.hasData) return const Memuat();
                if (s.data!.isEmpty) {
                  return const StatusKosong(
                    judul: 'Belum Ada Pasien',
                    pesan: 'Pasien yang mendaftar dari aplikasi akan muncul di sini.',
                  );
                }
                final list = s.data!
                    .where(
                      (p) =>
                          p.nama.toLowerCase().contains(_cari) ||
                          p.noRm.toLowerCase().contains(_cari) ||
                          p.nik.contains(_cari),
                    )
                    .toList();
                if (list.isEmpty) {
                  return StatusKosong(
                    ikon: Icons.search_off,
                    judul: 'Pasien Tidak Ditemukan',
                    pesan: 'Tidak ada pasien yang cocok dengan "$_cari".',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return Kartu(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPasienAdmin(uid: p.uid),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.soft,
                            child: Text(
                              p.nama.isEmpty ? '?' : p.nama[0].toUpperCase(),
                              style: judul(16, color: AppColors.primary),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(p.noRm, style: mono(12)),
                                Text(
                                  p.noHp,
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
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 38 - Detail Pasien (Admin)
class DetailPasienAdmin extends StatelessWidget {
  final String uid;
  const DetailPasienAdmin({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: DbService.instance.userById(uid),
      builder: (context, s) {
        final p = s.data;
        return Halaman(
          judul: 'Detail Pasien',
          bawah: p == null
              ? null
              : TombolUtama(
                  'Edit Data Pasien',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditPasienScreen(pasien: p),
                    ),
                  ),
                ),
          body: s.hasError
              ? GagalMemuat(s.error!)
              : p == null
              ? const Memuat()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Kartu(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(p.nama, style: judul(19))),
                              p.punyaAkun
                                  ? const Lencana('Akun Aplikasi')
                                  : const Lencana(
                                      'Tanpa Akun',
                                      bg: AppColors.infoSoft,
                                      fg: AppColors.info,
                                    ),
                            ],
                          ),
                          Text(p.noRm, style: mono(13)),
                          const SizedBox(height: 8),
                          BarisInfo('NIK', p.nik.isEmpty ? '-' : p.nik),
                          BarisInfo(
                            'Jenis Kelamin',
                            p.jenisKelamin.isEmpty ? '-' : p.jenisKelamin,
                          ),
                          BarisInfo(
                            'Tanggal Lahir',
                            p.tanggalLahir.isEmpty
                                ? '-'
                                : DateFormat(
                                    'd MMMM yyyy',
                                    'id_ID',
                                  ).format(DateTime.parse(p.tanggalLahir)),
                          ),
                          BarisInfo(
                            'No. Telepon',
                            p.noHp.isEmpty ? '-' : p.noHp,
                          ),
                          BarisInfo('Email', p.email.isEmpty ? '-' : p.email),
                          BarisInfo(
                            'Alamat',
                            p.alamat.isEmpty ? '-' : p.alamat,
                            gaya: const TextStyle(fontSize: 13),
                          ),
                          BarisInfo(
                            'Golongan Darah',
                            p.golDarah.isEmpty ? '-' : p.golDarah,
                          ),
                          BarisInfo(
                            'Alergi',
                            p.alergi.isEmpty ? '-' : p.alergi,
                          ),
                          BarisInfo(
                            'Kontak Darurat',
                            p.kontakNama.isEmpty
                                ? '-'
                                : '${p.kontakNama} (${p.kontakHubungan}) • ${p.kontakHp}',
                            gaya: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const JudulBagian('Riwayat Kunjungan'),
                    StreamBuilder<List<Antrean>>(
                      stream: DbService.instance.semuaAntrean(),
                      builder: (context, sa) {
                        if (!sa.hasData) return const Memuat();
                        final list = sa.data!
                            .where(
                              (a) =>
                                  a.pasienId == p.uid && a.keluargaId.isEmpty,
                            )
                            .toList();
                        if (list.isEmpty) {
                          return const StatusKosong(
                            ikon: Icons.history,
                            judul: 'Belum Ada Kunjungan',
                            pesan:
                                'Pasien ini belum pernah melakukan reservasi.',
                          );
                        }
                        return Column(
                          children: [
                            for (final a in list) ...[
                              Kartu(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${formatTanggalPendek(a.tanggal)} • ${a.poliNama}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            a.dokterNama,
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
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
        );
      },
    );
  }
}

/// 39 - Tambah Pasien (pasien datang langsung, tanpa akun aplikasi)
class TambahPasienScreen extends StatefulWidget {
  const TambahPasienScreen({super.key});

  @override
  State<TambahPasienScreen> createState() => _TambahPasienScreenState();
}

class _TambahPasienScreenState extends State<TambahPasienScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nik = TextEditingController();
  final _hp = TextEditingController();
  final _alamat = TextEditingController();
  bool _loading = false;

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await jalankan(
      context,
      () => DbService.instance.tambahPasien(
        nama: _nama.text,
        nik: _nik.text,
        noHp: _hp.text,
        alamat: _alamat.text,
      ),
      sukses: 'Pasien baru ditambahkan.',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Tambah Pasien',
      bawah: TombolBatalSimpan(loading: _loading, onSimpan: _simpan),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            const KotakInfo(
              'Untuk pasien yang datang langsung tanpa akun aplikasi. '
              'Nomor rekam medis dibuat otomatis.',
            ),
            const SizedBox(height: 14),
            IsianBerlabel(
              'Nama Lengkap',
              child: TextFormField(
                controller: _nama,
                validator: (v) => Validasi.wajib(v, 'Nama'),
              ),
            ),
            IsianBerlabel(
              'NIK',
              child: TextFormField(
                controller: _nik,
                keyboardType: TextInputType.number,
                maxLength: 16,
                validator: Validasi.nik,
              ),
            ),
            IsianBerlabel(
              'No. Telepon',
              child: TextFormField(
                controller: _hp,
                keyboardType: TextInputType.phone,
                validator: Validasi.noHp,
              ),
            ),
            IsianBerlabel(
              'Alamat',
              child: TextFormField(
                controller: _alamat,
                maxLines: 2,
                validator: (v) => Validasi.wajib(v, 'Alamat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 40 - Edit Pasien (Admin)
class EditPasienScreen extends StatefulWidget {
  final UserProfile pasien;
  const EditPasienScreen({super.key, required this.pasien});

  @override
  State<EditPasienScreen> createState() => _EditPasienScreenState();
}

class _EditPasienScreenState extends State<EditPasienScreen> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pasien.nama);
  late final _hp = TextEditingController(text: widget.pasien.noHp);
  late final _alamat = TextEditingController(text: widget.pasien.alamat);
  bool _loading = false;

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await jalankan(
      context,
      () => AuthService.instance.updateData(widget.pasien.uid, {
        'nama': _nama.text.trim(),
        'noHp': _hp.text.trim(),
        'alamat': _alamat.text.trim(),
      }),
      sukses: 'Data pasien diperbarui.',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Edit Data Pasien',
      bawah: TombolBatalSimpan(loading: _loading, onSimpan: _simpan),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            IsianBerlabel(
              'No. Rekam Medis',
              child: TextFormField(
                initialValue: widget.pasien.noRm,
                enabled: false,
              ),
            ),
            IsianBerlabel(
              'Nama Lengkap',
              child: TextFormField(
                controller: _nama,
                validator: (v) => Validasi.wajib(v, 'Nama'),
              ),
            ),
            IsianBerlabel(
              'No. Telepon',
              child: TextFormField(
                controller: _hp,
                keyboardType: TextInputType.phone,
                validator: Validasi.noHp,
              ),
            ),
            IsianBerlabel(
              'Alamat',
              child: TextFormField(
                controller: _alamat,
                maxLines: 2,
                validator: (v) => Validasi.wajib(v, 'Alamat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
