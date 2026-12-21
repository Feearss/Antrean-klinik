import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import '../pasien/profil_pasien_screen.dart';
import '../auth/lupa_sandi_screen.dart';
import 'antrean_admin_screen.dart';
import 'dokter_admin_screen.dart';
import 'layanan_admin_screen.dart';

/// 55b - Menu Operasional Admin
class LainnyaAdminScreen extends StatelessWidget {
  final UserProfile profil;
  const LainnyaAdminScreen({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    void buka(Widget w) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    final menu = <(String, IconData, VoidCallback)>[
      (
        'Manajemen Poli',
        Icons.local_hospital_outlined,
        () => buka(const PoliAdminScreen()),
      ),
      (
        'Manajemen Jadwal Praktik',
        Icons.calendar_month_outlined,
        () => buka(const JadwalAdminScreen()),
      ),
      (
        'Hari Libur Klinik',
        Icons.event_busy_outlined,
        () => buka(const LiburAdminScreen()),
      ),
      (
        'Manajemen Antrean & Panggilan',
        Icons.campaign_outlined,
        () => buka(const AntreanAdminScreen(kembali: true)),
      ),
      (
        'Laporan & Statistik',
        Icons.bar_chart,
        () => buka(const LaporanScreen()),
      ),
      (
        'Rating & Ulasan Pasien',
        Icons.star_outline,
        () => buka(const UlasanAdminScreen()),
      ),
      (
        'Manajemen Keluhan',
        Icons.feedback_outlined,
        () => buka(const KeluhanAdminScreen()),
      ),
      (
        'Edit Profil Admin',
        Icons.person_outline,
        () => buka(EditProfilScreen(profil: profil)),
      ),
      (
        'Ubah Kata Sandi',
        Icons.lock_outline,
        () => buka(const UbahKataSandiScreen()),
      ),
    ];
    return Halaman(
      judul: 'Menu Operasional Admin',
      kembali: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Kartu(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < menu.length; i++) ...[
                  ListTile(
                    leading: KotakIkon(menu[i].$2, ukuran: 36),
                    title: Text(
                      menu[i].$1,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: menu[i].$3,
                  ),
                  if (i < menu.length - 1) const Divider(),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          TombolLembut(
            'Keluar Admin',
            ikon: Icons.logout,
            bahaya: true,
            onPressed: () => keluarAkun(context),
          ),
        ],
      ),
    );
  }
}

/// 44/45 - Manajemen Poli (data referensi).
class PoliAdminScreen extends StatelessWidget {
  const PoliAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Manajemen Poli',
      aksi: TombolTambah('Poli', onPressed: () => _form(context, null)),
      body: DataKlinik(
        semua: true,
        builder: (context, k) {
          if (k.poli.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const StatusKosong(
                    judul: 'Belum Ada Poli',
                    pesan: 'Tambah poli satu per satu, atau isi data poli awal sekaligus.',
                  ),
                  TombolLembut(
                    'Isi Data Poli Awal',
                    ikon: Icons.playlist_add,
                    onPressed: () async {
                      try {
                        await DbService.instance.seedPoliBilaKosong();
                        if (context.mounted) {
                          tampilPesan(context, 'Data poli awal ditambahkan.');
                        }
                      } catch (e) {
                        if (context.mounted) {
                          tampilPesan(
                            context,
                            AuthService.pesanError(e),
                            error: true,
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: k.poli.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = k.poli[i];
              final n = k.dokterDiPoli(p.id).length;
              return Kartu(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.nama, style: judul(16)),
                          Text(
                            p.deskripsi,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              p.aktif
                                  ? const Lencana('Aktif')
                                  : const Lencana(
                                      'Nonaktif',
                                      bg: AppColors.dangerSoft,
                                      fg: AppColors.danger,
                                    ),
                              const SizedBox(width: 6),
                              Lencana(
                                '$n Dokter',
                                bg: const Color(0xFFF1F5F9),
                                fg: AppColors.muted,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    TombolEdit(onPressed: () => _form(context, p)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _form(BuildContext context, Poli? p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => _FormPoli(poli: p),
    );
  }
}

class _FormPoli extends StatefulWidget {
  final Poli? poli;
  const _FormPoli({this.poli});

  @override
  State<_FormPoli> createState() => _FormPoliState();
}

class _FormPoliState extends State<_FormPoli> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.poli?.nama);
  late final _desk = TextEditingController(text: widget.poli?.deskripsi);
  late final _jam = TextEditingController(
    text: widget.poli?.jamOperasional ?? 'Senin – Sabtu, 08:00 – 20:00 WIB',
  );
  bool _loading = false;
  late bool _aktif = widget.poli?.aktif ?? true;

  @override
  void dispose() {
    _nama.dispose();
    _desk.dispose();
    _jam.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await DbService.instance.simpanPoli(
        Poli(
          id: widget.poli?.id ?? '',
          nama: _nama.text.trim(),
          deskripsi: _desk.text.trim(),
          jamOperasional: _jam.text.trim(),
          urutan: widget.poli?.urutan ?? 99,
          aktif: _aktif,
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
      tampilPesan(context, 'Data poli disimpan.');
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _hapus() async {
    final p = widget.poli!;
    final ok = await konfirmasi(
      context,
      'Hapus ${p.nama}?',
      'Data poli akan dihapus permanen.',
      ya: 'Hapus',
      bahaya: true,
    );
    if (!ok) return;
    try {
      await DbService.instance.hapusPoli(p.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Tambah / Edit Poli', style: judul(19))),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Lencana('Tutup'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            IsianBerlabel(
              'Nama Poli',
              child: TextFormField(
                controller: _nama,
                decoration: const InputDecoration(hintText: 'Contoh: Poli THT'),
                validator: (v) => Validasi.wajib(v, 'Nama poli'),
              ),
            ),
            IsianBerlabel(
              'Deskripsi Layanan',
              child: TextFormField(
                controller: _desk,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Jelaskan cakupan layanan poli...',
                ),
                validator: (v) => Validasi.wajib(v, 'Deskripsi'),
              ),
            ),
            IsianBerlabel(
              'Jam Operasional',
              child: TextFormField(
                controller: _jam,
                validator: (v) => Validasi.wajib(v, 'Jam operasional'),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primary,
              title: const Text(
                'Poli aktif',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Poli nonaktif tidak tampil untuk pasien dan tamu.',
                style: TextStyle(fontSize: 12),
              ),
              value: _aktif,
              onChanged: (v) => setState(() => _aktif = v),
            ),
            const SizedBox(height: 8),
            TombolUtama('Simpan Poli', loading: _loading, onPressed: _simpan),
            if (widget.poli != null) ...[
              const SizedBox(height: 10),
              TombolLembut('Hapus Poli', bahaya: true, onPressed: _hapus),
            ],
          ],
        ),
      ),
    );
  }
}

/// 46 - Jadwal Praktik (CRUD + cari).
class JadwalAdminScreen extends StatefulWidget {
  const JadwalAdminScreen({super.key});

  @override
  State<JadwalAdminScreen> createState() => _JadwalAdminScreenState();
}

class _JadwalAdminScreenState extends State<JadwalAdminScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Jadwal Praktik',
      aksi: TombolTambah(
        'Jadwal',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormJadwalScreen()),
        ),
      ),
      body: DataKlinik(
        semua: true,
        builder: (context, k) {
          final list = k.jadwal
              .where(
                (j) =>
                    j.dokterNama.toLowerCase().contains(_cari) ||
                    j.poliNama.toLowerCase().contains(_cari) ||
                    j.hari.any((h) => h.toLowerCase().contains(_cari)),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              KolomCari(
                hint: 'Cari dokter, poli, atau hari',
                onChanged: (v) =>
                    setState(() => _cari = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 12),
              if (k.jadwal.isEmpty)
                const StatusKosong(
                  judul: 'Belum Ada Jadwal',
                  pesan: 'Tekan "+ Jadwal" untuk membuat jadwal praktik.',
                )
              else if (list.isEmpty)
                StatusKosong(
                  ikon: Icons.search_off,
                  judul: 'Jadwal Tidak Ditemukan',
                  pesan: 'Tidak ada jadwal yang cocok dengan "$_cari".',
                )
              else
                for (final j in list) ...[
                  Kartu(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FormJadwalScreen(jadwal: j),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(j.dokterNama, style: judul(16)),
                            ),
                            const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${j.poliNama} • ${j.hariSingkatText} • ${j.jamText} WIB',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kuota: ${j.kuota} Pasien / Hari',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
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

/// 47 - Atur Jadwal Dokter
class FormJadwalScreen extends StatefulWidget {
  final Jadwal? jadwal;
  const FormJadwalScreen({super.key, this.jadwal});

  @override
  State<FormJadwalScreen> createState() => _FormJadwalScreenState();
}

class _FormJadwalScreenState extends State<FormJadwalScreen> {
  final _form = GlobalKey<FormState>();
  late String? _dokterId = widget.jadwal?.dokterId;
  late final Set<String> _hari = {...?widget.jadwal?.hari};
  late TimeOfDay? _mulai = _parse(widget.jadwal?.jamMulai);
  late TimeOfDay? _selesai = _parse(widget.jadwal?.jamSelesai);
  late final _kuota = TextEditingController(
    text: '${widget.jadwal?.kuota ?? 20}',
  );
  bool _loading = false;

  static TimeOfDay? _parse(String? s) {
    if (s == null) return null;
    final p = s.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  static String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _kuota.dispose();
    super.dispose();
  }

  Future<void> _simpan(Katalog k) async {
    if (!_form.currentState!.validate()) return;
    final d = k.dokterById(_dokterId!)!;
    setState(() => _loading = true);
    try {
      await DbService.instance.simpanJadwal(
        Jadwal(
          id: widget.jadwal?.id ?? '',
          dokterId: d.id,
          dokterNama: d.nama,
          poliId: d.poliId,
          poliNama: d.poliNama,
          hari: daftarHari.where(_hari.contains).toList(),
          jamMulai: _fmt(_mulai!),
          jamSelesai: _fmt(_selesai!),
          kuota: int.parse(_kuota.text.trim()),
        ),
      );
      if (!mounted) return;
      tampilPesan(context, 'Jadwal praktik disimpan.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _hapus() async {
    final ok = await konfirmasi(
      context,
      'Hapus Jadwal?',
      'Jadwal praktik ini akan dihapus. Reservasi yang sudah ada tidak ikut terhapus.',
      ya: 'Hapus',
      bahaya: true,
    );
    if (!ok) return;
    try {
      await DbService.instance.hapusJadwal(widget.jadwal!.id);
      if (!mounted) return;
      tampilPesan(context, 'Jadwal dihapus.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    }
  }

  Widget _jam(String label, TimeOfDay? nilai, bool mulai) {
    return Expanded(
      child: IsianBerlabel(
        label,
        child: FormField<TimeOfDay>(
          validator: (_) {
            if (nilai == null) return 'Pilih jam';
            if (!mulai &&
                _mulai != null &&
                nilai.hour * 60 + nilai.minute <=
                    _mulai!.hour * 60 + _mulai!.minute) {
              return 'Harus setelah jam mulai';
            }
            return null;
          },
          builder: (f) => InkWell(
            onTap: () async {
              final t = await showTimePicker(
                context: context,
                initialTime:
                    nilai ?? TimeOfDay(hour: mulai ? 8 : 14, minute: 0),
                builder: (c, child) => MediaQuery(
                  data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
                  child: child!,
                ),
              );
              if (t == null) return;
              setState(() => mulai ? _mulai = t : _selesai = t);
              f.didChange(t);
            },
            child: InputDecorator(
              decoration: InputDecoration(
                errorText: f.errorText,
                suffixIcon: const Icon(Icons.access_time, size: 18),
              ),
              child: Text(nilai == null ? '--:--' : _fmt(nilai)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: widget.jadwal == null
          ? 'Atur Jadwal Dokter'
          : 'Edit Jadwal Dokter',
      body: DataKlinik(
        semua: true,
        builder: (context, k) {
          if (k.dokter.isEmpty) {
            return const StatusKosong(
              judul: 'Belum Ada Dokter',
              pesan: 'Tambahkan dokter terlebih dahulu sebelum membuat jadwal.',
            );
          }
          if (_dokterId != null && k.dokterById(_dokterId!) == null) {
            _dokterId = null;
          }
          final poli = _dokterId == null
              ? '-'
              : k.dokterById(_dokterId!)!.poliNama;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Kartu(
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IsianBerlabel(
                      'Pilih Dokter',
                      child: DropdownButtonFormField<String>(
                        initialValue: _dokterId,
                        isExpanded: true,
                        hint: const Text('Pilih dokter'),
                        items: [
                          for (final d in k.dokter)
                            DropdownMenuItem(value: d.id, child: Text(d.nama)),
                        ],
                        onChanged: (v) => setState(() => _dokterId = v),
                        validator: (v) => v == null ? 'Pilih dokter' : null,
                      ),
                    ),
                    IsianBerlabel(
                      'Poli',
                      child: InputDecorator(
                        decoration: const InputDecoration(enabled: false),
                        child: Text(poli),
                      ),
                    ),
                    IsianBerlabel(
                      'Hari Praktik',
                      child: FormField<Set<String>>(
                        validator: (_) =>
                            _hari.isEmpty ? 'Pilih minimal satu hari' : null,
                        builder: (f) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final h in daftarHari)
                                  FilterChip(
                                    label: Text(h.substring(0, 3)),
                                    selected: _hari.contains(h),
                                    selectedColor: AppColors.soft,
                                    checkmarkColor: AppColors.primary,
                                    onSelected: (v) {
                                      setState(
                                        () =>
                                            v ? _hari.add(h) : _hari.remove(h),
                                      );
                                      f.didChange(_hari);
                                    },
                                  ),
                              ],
                            ),
                            if (f.hasError)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  f.errorText!,
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _jam('Jam Mulai', _mulai, true),
                        const SizedBox(width: 10),
                        _jam('Jam Selesai', _selesai, false),
                      ],
                    ),
                    IsianBerlabel(
                      'Kuota Pasien per Hari',
                      child: TextFormField(
                        controller: _kuota,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          if (n == null) return 'Kuota harus berupa angka';
                          if (n < 1 || n > 200) {
                            return 'Kuota antara 1 sampai 200';
                          }
                          return null;
                        },
                      ),
                    ),
                    TombolUtama(
                      'Simpan Jadwal',
                      loading: _loading,
                      onPressed: () => _simpan(k),
                    ),
                    if (widget.jadwal != null) ...[
                      const SizedBox(height: 10),
                      TombolLembut(
                        'Hapus Jadwal',
                        ikon: Icons.delete_outline,
                        bahaya: true,
                        onPressed: _hapus,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
