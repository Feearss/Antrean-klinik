import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';

/// 41 - Manajemen Dokter (CRUD + cari).
class DokterAdminScreen extends StatefulWidget {
  const DokterAdminScreen({super.key});

  @override
  State<DokterAdminScreen> createState() => _DokterAdminScreenState();
}

class _DokterAdminScreenState extends State<DokterAdminScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Manajemen Dokter',
      kembali: false,
      aksi: TombolTambah(
        'Tambah',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormDokterScreen()),
        ),
      ),
      body: DataKlinik(
        semua: true,
        builder: (context, k) {
          final list = k.dokter
              .where(
                (d) =>
                    d.nama.toLowerCase().contains(_cari) ||
                    d.poliNama.toLowerCase().contains(_cari) ||
                    d.spesialisasi.toLowerCase().contains(_cari),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              KolomCari(
                hint: 'Cari nama dokter, poli, atau spesialisasi',
                onChanged: (v) =>
                    setState(() => _cari = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 12),
              if (k.dokter.isEmpty)
                const StatusKosong(
                  judul: 'Belum Ada Dokter',
                  pesan: 'Tekan "Tambah" untuk menambahkan dokter.',
                )
              else if (list.isEmpty)
                StatusKosong(
                  ikon: Icons.search_off,
                  judul: 'Dokter Tidak Ditemukan',
                  pesan: 'Tidak ada dokter yang cocok dengan "$_cari".',
                )
              else
                for (final d in list) ...[
                  Kartu(
                    child: Row(
                      children: [
                        AvatarDokter(d.nama, ukuran: 52),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.nama, style: judul(16)),
                              Text(
                                '${d.poliNama} • ${k.jadwalDokter(d.id).length} jadwal',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              d.aktif
                                  ? const Lencana('Aktif')
                                  : const Lencana(
                                      'Nonaktif',
                                      bg: AppColors.dangerSoft,
                                      fg: AppColors.danger,
                                    ),
                            ],
                          ),
                        ),
                        TombolEdit(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FormDokterScreen(dokter: d),
                            ),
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

class TombolTambah extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const TombolTambah(this.label, {super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 18),
      label: Text(label),
    );
  }
}

class TombolEdit extends StatelessWidget {
  final VoidCallback onPressed;
  const TombolEdit({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.soft,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.edit, size: 18, color: AppColors.primary),
        ),
      ),
    );
  }
}

/// 42/43 - Tambah / Edit Dokter
class FormDokterScreen extends StatefulWidget {
  final Dokter? dokter;
  const FormDokterScreen({super.key, this.dokter});

  @override
  State<FormDokterScreen> createState() => _FormDokterScreenState();
}

class _FormDokterScreenState extends State<FormDokterScreen> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.dokter?.nama);
  late final _spesialis = TextEditingController(
    text: widget.dokter?.spesialisasi,
  );
  late final _hp = TextEditingController(text: widget.dokter?.noHp);
  late final _tentang = TextEditingController(text: widget.dokter?.tentang);
  late final _sip = TextEditingController(text: widget.dokter?.sip);
  late final _email = TextEditingController(text: widget.dokter?.email);
  late final _username = TextEditingController(text: widget.dokter?.username);
  final _sandi = TextEditingController();
  late String? _poliId = widget.dokter?.poliId;
  late bool _aktif = widget.dokter?.aktif ?? true;
  bool _loading = false;

  bool get _punyaAkun => (widget.dokter?.uid ?? '').isNotEmpty;

  @override
  void dispose() {
    for (final c in [
      _nama,
      _spesialis,
      _hp,
      _tentang,
      _sip,
      _email,
      _username,
      _sandi,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan(List<Poli> poli) async {
    if (!_form.currentState!.validate()) return;
    final p = poli.firstWhere((x) => x.id == _poliId);
    setState(() => _loading = true);
    try {
      await DbService.instance.simpanDokter(
        Dokter(
          id: widget.dokter?.id ?? '',
          nama: _nama.text.trim(),
          spesialisasi: _spesialis.text.trim(),
          poliId: p.id,
          poliNama: p.nama,
          noHp: _hp.text.trim(),
          tentang: _tentang.text.trim(),
          sip: _sip.text.trim(),
          aktif: _aktif,
          uid: widget.dokter?.uid ?? '',
          email: _email.text.trim(),
          username: _username.text.trim(),
        ),
        password: _punyaAkun ? null : _sandi.text,
      );
      if (!mounted) return;
      tampilPesan(
        context,
        widget.dokter == null
            ? 'Dokter baru ditambahkan.'
            : 'Data dokter diperbarui.',
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _hapus() async {
    final d = widget.dokter!;
    final ok = await konfirmasi(
      context,
      'Hapus ${d.nama}?',
      'Data dokter akan dihapus dan akun loginnya dinonaktifkan. '
          'Hapus jadwal praktiknya terlebih dahulu. Tindakan ini tidak dapat dibatalkan.',
      ya: 'Hapus',
      bahaya: true,
    );
    if (!ok) return;
    try {
      await DbService.instance.hapusDokter(d);
      if (!mounted) return;
      tampilPesan(context, '${d.nama} dihapus.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: widget.dokter == null ? 'Tambah Dokter Baru' : 'Edit Dokter',
      body: DataKlinik(
        semua: true,
        builder: (context, k) {
          if (k.poli.isEmpty) {
            return const StatusKosong(
              judul: 'Data Poli Masih Kosong',
              pesan: 'Tambahkan poli terlebih dahulu dari menu Lainnya → Manajemen Poli.',
            );
          }
          if (_poliId != null && k.poliById(_poliId!) == null) _poliId = null;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Kartu(
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IsianBerlabel(
                      'Nama Lengkap & Gelar',
                      child: TextFormField(
                        controller: _nama,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(hintText: 'dr. ...'),
                        validator: (v) {
                          final w = Validasi.wajib(v, 'Nama dokter');
                          if (w != null) return w;
                          return v!.trim().length < 4
                              ? 'Nama minimal 4 karakter'
                              : null;
                        },
                      ),
                    ),
                    IsianBerlabel(
                      'Spesialisasi',
                      child: TextFormField(
                        controller: _spesialis,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Penyakit Dalam',
                        ),
                        validator: (v) => Validasi.wajib(v, 'Spesialisasi'),
                      ),
                    ),
                    IsianBerlabel(
                      'Poli Tujuan',
                      child: DropdownButtonFormField<String>(
                        initialValue: _poliId,
                        hint: const Text('Pilih poli'),
                        items: [
                          for (final p in k.poli)
                            DropdownMenuItem(value: p.id, child: Text(p.nama)),
                        ],
                        onChanged: (v) => setState(() => _poliId = v),
                        validator: (v) => v == null ? 'Pilih poli' : null,
                      ),
                    ),
                    IsianBerlabel(
                      'Nomor Telepon',
                      child: TextFormField(
                        controller: _hp,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(hintText: '0812...'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? null
                            : Validasi.noHp(v),
                      ),
                    ),
                    IsianBerlabel(
                      'Nomor SIP',
                      child: TextFormField(
                        controller: _sip,
                        decoration: const InputDecoration(
                          hintText: 'Surat Izin Praktik (opsional)',
                        ),
                      ),
                    ),
                    IsianBerlabel(
                      'Tentang Dokter',
                      child: TextFormField(
                        controller: _tentang,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Pengalaman dan bidang keahlian (opsional)',
                        ),
                      ),
                    ),
                    const Divider(height: 24),
                    Text('Akun Login Dokter', style: judul(15)),
                    const SizedBox(height: 4),
                    Text(
                      _punyaAkun
                          ? 'Dokter masuk lewat Portal Internal dengan username atau email ini.'
                          : 'Isi email, username, dan kata sandi awal agar dokter bisa masuk. '
                                'Kosongkan bila dokter belum memakai aplikasi.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    IsianBerlabel(
                      'Email Akun',
                      child: TextFormField(
                        controller: _email,
                        enabled: !_punyaAkun,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          final isi =
                              (v ?? '').trim().isNotEmpty ||
                              _sandi.text.isNotEmpty;
                          return isi && !_punyaAkun ? Validasi.email(v) : null;
                        },
                      ),
                    ),
                    IsianBerlabel(
                      'Username',
                      child: TextFormField(
                        controller: _username,
                        decoration: const InputDecoration(
                          hintText: 'contoh: dr.andi',
                        ),
                        validator: (v) {
                          final t = (v ?? '').trim();
                          if (t.isEmpty) {
                            return _sandi.text.isNotEmpty
                                ? 'Username wajib diisi'
                                : null;
                          }
                          return RegExp(r'^[a-zA-Z0-9._]{4,}$').hasMatch(t)
                              ? null
                              : 'Minimal 4 karakter: huruf, angka, titik, garis bawah';
                        },
                      ),
                    ),
                    if (!_punyaAkun)
                      IsianBerlabel(
                        'Kata Sandi Awal',
                        child: TextFormField(
                          controller: _sandi,
                          obscureText: true,
                          validator: (v) {
                            if ((v ?? '').isEmpty) {
                              return _email.text.trim().isNotEmpty
                                  ? 'Kata sandi awal wajib diisi'
                                  : null;
                            }
                            return Validasi.password(v);
                          },
                        ),
                      ),
                    if (widget.dokter != null)
                      IsianBerlabel(
                        'Status Akun',
                        child: DropdownButtonFormField<bool>(
                          initialValue: _aktif,
                          items: const [
                            DropdownMenuItem(value: true, child: Text('Aktif')),
                            DropdownMenuItem(
                              value: false,
                              child: Text('Nonaktif'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _aktif = v ?? true),
                        ),
                      ),
                    if (_punyaAkun && widget.dokter!.email.isNotEmpty) ...[
                      TombolLembut(
                        'Kirim Email Reset Kata Sandi',
                        ikon: Icons.lock_reset,
                        onPressed: () => jalankan(
                          context,
                          () => AuthService.instance.kirimResetPassword(
                            widget.dokter!.email,
                          ),
                          sukses:
                              'Tautan reset dikirim ke ${widget.dokter!.email}.',
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    const SizedBox(height: 4),
                    TombolUtama(
                      'Simpan Dokter',
                      loading: _loading,
                      onPressed: () => _simpan(k.poli),
                    ),
                    if (widget.dokter != null) ...[
                      const SizedBox(height: 10),
                      TombolLembut(
                        'Hapus Dokter',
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
