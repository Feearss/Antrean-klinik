import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'daftar_reservasi_screen.dart';

const golonganDarah = [
  'A+',
  'A-',
  'B+',
  'B-',
  'AB+',
  'AB-',
  'O+',
  'O-',
  'Belum diketahui',
];

/// 16 - Informasi Kesehatan & Alergi (lihat).
class InformasiKesehatanScreen extends StatelessWidget {
  final UserProfile profil;
  const InformasiKesehatanScreen({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: DbService.instance.userById(profil.uid),
      initialData: profil,
      builder: (context, s) {
        final p = s.data ?? profil;
        return Halaman(
          judul: 'Informasi Kesehatan',
          aksi: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EditKesehatanScreen(profil: p)),
            ),
            child: const Lencana('✎ Edit'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Kartu(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Golongan Darah',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(
                            p.golDarah.isEmpty ? '-' : p.golDarah,
                            style: judul(22, weight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    if (p.alergi.isNotEmpty)
                      Lencana(
                        'Alergi ${p.alergi}',
                        bg: AppColors.dangerSoft,
                        fg: AppColors.danger,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Kartu(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bagian(
                      'Riwayat Alergi',
                      p.alergi.isEmpty
                          ? 'Tidak ada alergi tercatat.'
                          : p.alergi,
                    ),
                    const Divider(),
                    _bagian('Riwayat Penyakit', p.riwayatPenyakit),
                    const Divider(),
                    _bagian('Obat yang Sedang Dikonsumsi', p.obatDikonsumsi),
                    const Divider(),
                    _bagian('Riwayat Operasi', p.riwayatOperasi),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bagian(String j, String isi) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(j, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          isi.isEmpty ? '-' : isi,
          style: const TextStyle(color: AppColors.muted, height: 1.5),
        ),
      ],
    ),
  );
}

class EditKesehatanScreen extends StatefulWidget {
  final UserProfile profil;
  const EditKesehatanScreen({super.key, required this.profil});

  @override
  State<EditKesehatanScreen> createState() => _EditKesehatanScreenState();
}

class _EditKesehatanScreenState extends State<EditKesehatanScreen> {
  late String? _gol = widget.profil.golDarah.isEmpty
      ? null
      : widget.profil.golDarah;
  late final _alergi = TextEditingController(text: widget.profil.alergi);
  late final _penyakit = TextEditingController(
    text: widget.profil.riwayatPenyakit,
  );
  late final _obat = TextEditingController(text: widget.profil.obatDikonsumsi);
  late final _operasi = TextEditingController(
    text: widget.profil.riwayatOperasi,
  );
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_alergi, _penyakit, _obat, _operasi]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _loading = true);
    final ok = await jalankan(
      context,
      () => AuthService.instance.updateData(widget.profil.uid, {
        'golDarah': _gol ?? '',
        'alergi': _alergi.text.trim(),
        'riwayatPenyakit': _penyakit.text.trim(),
        'obatDikonsumsi': _obat.text.trim(),
        'riwayatOperasi': _operasi.text.trim(),
      }),
      sukses: 'Informasi kesehatan disimpan.',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  Widget _isian(String l, TextEditingController c, String hint) =>
      IsianBerlabel(
        l,
        child: TextFormField(
          controller: c,
          maxLines: 2,
          decoration: InputDecoration(hintText: hint),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Edit Informasi Kesehatan',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IsianBerlabel(
                'Golongan Darah',
                child: DropdownButtonFormField<String>(
                  initialValue: _gol,
                  hint: const Text('Pilih golongan darah'),
                  items: [
                    for (final g in golonganDarah)
                      DropdownMenuItem(value: g, child: Text(g)),
                  ],
                  onChanged: (v) => setState(() => _gol = v),
                ),
              ),
              _isian(
                'Riwayat Alergi',
                _alergi,
                'Contoh: Penisilin, debu dingin',
              ),
              _isian(
                'Riwayat Penyakit',
                _penyakit,
                'Contoh: Asma ringan sejak 2021',
              ),
              _isian(
                'Obat yang Sedang Dikonsumsi',
                _obat,
                'Contoh: Vitamin D3 1000 IU',
              ),
              _isian('Riwayat Operasi', _operasi, 'Contoh: Tidak ada'),
              TombolUtama(
                'Simpan Informasi',
                loading: _loading,
                onPressed: _simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 17 - Kontak Darurat
class KontakDaruratScreen extends StatefulWidget {
  final UserProfile profil;
  const KontakDaruratScreen({super.key, required this.profil});

  @override
  State<KontakDaruratScreen> createState() => _KontakDaruratScreenState();
}

class _KontakDaruratScreenState extends State<KontakDaruratScreen> {
  static const hubungan = [
    'Suami / Pasangan',
    'Istri / Pasangan',
    'Orang Tua',
    'Anak',
    'Saudara',
    'Teman',
    'Lainnya',
  ];
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.profil.kontakNama);
  late final _hp = TextEditingController(text: widget.profil.kontakHp);
  late String? _hub = hubungan.contains(widget.profil.kontakHubungan)
      ? widget.profil.kontakHubungan
      : null;
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await jalankan(
      context,
      () => AuthService.instance.updateData(widget.profil.uid, {
        'kontakNama': _nama.text.trim(),
        'kontakHubungan': _hub,
        'kontakHp': _hp.text.trim(),
      }),
      sukses: 'Kontak darurat disimpan.',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Kontak Darurat',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IsianBerlabel(
                  'Nama Kontak Darurat',
                  child: TextFormField(
                    controller: _nama,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => Validasi.wajib(v, 'Nama kontak'),
                  ),
                ),
                IsianBerlabel(
                  'Hubungan',
                  child: DropdownButtonFormField<String>(
                    initialValue: _hub,
                    hint: const Text('Pilih hubungan'),
                    items: [
                      for (final h in hubungan)
                        DropdownMenuItem(value: h, child: Text(h)),
                    ],
                    onChanged: (v) => setState(() => _hub = v),
                    validator: (v) => v == null ? 'Pilih hubungan' : null,
                  ),
                ),
                IsianBerlabel(
                  'Nomor Telepon Aktif',
                  child: TextFormField(
                    controller: _hp,
                    keyboardType: TextInputType.phone,
                    validator: Validasi.noHp,
                  ),
                ),
                TombolUtama(
                  'Simpan Kontak Darurat',
                  loading: _loading,
                  onPressed: _simpan,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 35c - Anggota Keluarga
class AnggotaKeluargaScreen extends StatelessWidget {
  final UserProfile profil;
  const AnggotaKeluargaScreen({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Anggota Keluarga',
      bawah: TombolUtama(
        'Daftarkan Anggota Keluarga',
        ikon: Icons.person_add_alt,
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          showDragHandle: true,
          builder: (_) => _FormKeluarga(uid: profil.uid),
        ),
      ),
      body: StreamBuilder<List<AnggotaKeluarga>>(
        stream: DbService.instance.keluargaStream(profil.uid),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          if (s.data!.isEmpty) {
            return const StatusKosong(
              ikon: Icons.family_restroom,
              judul: 'Belum Ada Anggota Keluarga',
              pesan: 'Daftarkan anggota keluarga agar bisa membuat reservasi atas nama mereka.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: s.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final k = s.data![i];
              return Kartu(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(k.nama, style: judul(16)),
                          Text(
                            '${k.hubungan}${k.umur != null ? ' (${k.umur} Thn)' : ''} • No. RM: ${k.noRm}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              RiwayatKeluargaScreen(profil: profil, anggota: k),
                        ),
                      ),
                      child: const Lencana('Riwayat'),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      onPressed: () async {
                        final ok = await konfirmasi(
                          context,
                          'Hapus ${k.nama}?',
                          'Anggota keluarga dihapus dari daftar. Riwayat kunjungan tetap tersimpan.',
                          ya: 'Hapus',
                          bahaya: true,
                        );
                        if (ok && context.mounted) {
                          await jalankan(
                            context,
                            () => DbService.instance.hapusKeluarga(
                              profil.uid,
                              k.id,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _FormKeluarga extends StatefulWidget {
  final String uid;
  const _FormKeluarga({required this.uid});

  @override
  State<_FormKeluarga> createState() => _FormKeluargaState();
}

class _FormKeluargaState extends State<_FormKeluarga> {
  static const hubungan = [
    'Suami',
    'Istri',
    'Anak',
    'Ayah',
    'Ibu',
    'Saudara',
    'Lainnya',
  ];
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  String? _hub;
  String? _jk;
  DateTime? _lahir;
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await jalankan(
      context,
      () => DbService.instance.tambahKeluarga(
        widget.uid,
        nama: _nama.text,
        hubungan: _hub!,
        jenisKelamin: _jk!,
        tanggalLahir: formatYmd(_lahir!),
      ),
      sukses: 'Anggota keluarga didaftarkan dengan No. RM baru.',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Daftarkan Anggota Keluarga', style: judul(18)),
              const SizedBox(height: 4),
              const Text(
                'Anggota keluarga mendapat No. RM sendiri.',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              IsianBerlabel(
                'Nama Lengkap',
                child: TextFormField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => Validasi.wajib(v, 'Nama'),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: IsianBerlabel(
                      'Hubungan',
                      child: DropdownButtonFormField<String>(
                        initialValue: _hub,
                        hint: const Text('Pilih'),
                        items: [
                          for (final h in hubungan)
                            DropdownMenuItem(value: h, child: Text(h)),
                        ],
                        onChanged: (v) => setState(() => _hub = v),
                        validator: (v) => v == null ? 'Pilih' : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: IsianBerlabel(
                      'Jenis Kelamin',
                      child: DropdownButtonFormField<String>(
                        initialValue: _jk,
                        hint: const Text('Pilih'),
                        items: const [
                          DropdownMenuItem(
                            value: 'Laki-laki',
                            child: Text('Laki-laki'),
                          ),
                          DropdownMenuItem(
                            value: 'Perempuan',
                            child: Text('Perempuan'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _jk = v),
                        validator: (v) => v == null ? 'Pilih' : null,
                      ),
                    ),
                  ),
                ],
              ),
              IsianBerlabel(
                'Tanggal Lahir',
                child: FormField<DateTime>(
                  validator: (_) =>
                      _lahir == null ? 'Pilih tanggal lahir' : null,
                  builder: (f) => InkWell(
                    onTap: () async {
                      final t = await showDatePicker(
                        context: context,
                        initialDate: _lahir ?? DateTime(2015),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (t != null) {
                        setState(() => _lahir = t);
                        f.didChange(t);
                      }
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(errorText: f.errorText),
                      child: Text(
                        _lahir == null
                            ? 'dd/mm/yyyy'
                            : DateFormat('dd/MM/yyyy').format(_lahir!),
                      ),
                    ),
                  ),
                ),
              ),
              TombolUtama(
                'Simpan Anggota',
                loading: _loading,
                onPressed: _simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Overlay • Riwayat anggota keluarga
class RiwayatKeluargaScreen extends StatelessWidget {
  final UserProfile profil;
  final AnggotaKeluarga anggota;
  const RiwayatKeluargaScreen({
    super.key,
    required this.profil,
    required this.anggota,
  });

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Riwayat • ${anggota.nama}',
      sub: 'No. RM: ${anggota.noRm}',
      body: StreamBuilder<List<Antrean>>(
        stream: DbService.instance.antreanPasien(profil.uid),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          final list = s.data!
              .where((a) => a.keluargaId == anggota.id)
              .toList();
          if (list.isEmpty) {
            return const StatusKosong(
              judul: 'Belum Ada Riwayat',
              pesan: 'Reservasi atas nama anggota ini akan muncul di sini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) =>
                KartuReservasi(antrean: list[i], profil: profil),
          );
        },
      ),
    );
  }
}

/// Keluhan & masukan pasien (dikelola admin di 53 - Manajemen Keluhan).
class KeluhanSayaScreen extends StatelessWidget {
  final UserProfile profil;
  const KeluhanSayaScreen({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Keluhan & Masukan',
      sub: 'Sampaikan keluhan layanan klinik',
      bawah: TombolUtama(
        'Tulis Keluhan Baru',
        ikon: Icons.edit_outlined,
        onPressed: () => _tulis(context),
      ),
      body: StreamBuilder<List<Keluhan>>(
        stream: DbService.instance.keluhanSaya(profil.uid),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          if (s.data!.isEmpty) {
            return const StatusKosong(
              ikon: Icons.feedback_outlined,
              judul: 'Belum Ada Keluhan',
              pesan: 'Keluhan yang Anda kirim dan tanggapan klinik akan muncul di sini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: s.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => KartuKeluhan(keluhan: s.data![i]),
          );
        },
      ),
    );
  }

  void _tulis(BuildContext context) {
    final c = TextEditingController();
    final form = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(sheet).bottom,
        ),
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tulis Keluhan', style: judul(18)),
              const SizedBox(height: 12),
              TextFormField(
                controller: c,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Ceritakan keluhan Anda terhadap layanan klinik',
                ),
                validator: (v) {
                  final w = Validasi.wajib(v, 'Keluhan');
                  if (w != null) return w;
                  return v!.trim().length < 10
                      ? 'Keluhan minimal 10 karakter'
                      : null;
                },
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () async {
                  if (!form.currentState!.validate()) return;
                  final ok = await jalankan(
                    sheet,
                    () => DbService.instance.kirimKeluhan(profil, c.text),
                    sukses: 'Keluhan terkirim. Terima kasih atas masukan Anda.',
                  );
                  if (ok && sheet.mounted) Navigator.pop(sheet);
                },
                child: const Text('Kirim Keluhan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KartuKeluhan extends StatelessWidget {
  final Keluhan keluhan;
  final Widget? aksi;
  const KartuKeluhan({super.key, required this.keluhan, this.aksi});

  @override
  Widget build(BuildContext context) {
    final k = keluhan;
    final selesai = k.status == Keluhan.selesai;
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  k.pasienNama,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              selesai
                  ? const Lencana('Selesai')
                  : const Lencana(
                      'Diproses',
                      bg: AppColors.warningSoft,
                      fg: AppColors.warning,
                    ),
            ],
          ),
          const SizedBox(height: 6),
          Text('"${k.isi}"', style: const TextStyle(height: 1.5)),
          const SizedBox(height: 4),
          Text(
            waktuRelatif(k.createdAt),
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          if (k.tanggapan.isNotEmpty) ...[
            const SizedBox(height: 8),
            KotakInfo('Tanggapan klinik: ${k.tanggapan}'),
          ],
          if (aksi != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(),
            ),
            aksi!,
          ],
        ],
      ),
    );
  }
}
