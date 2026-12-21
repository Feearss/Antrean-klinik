import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../auth/lupa_sandi_screen.dart';
import 'profil_lanjutan_screen.dart';

void buka(BuildContext context, Widget w) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => w));

Future<void> keluarAkun(BuildContext context) async {
  final ok = await konfirmasi(
    context,
    'Keluar dari Akun',
    'Anda yakin ingin keluar?',
    ya: 'Keluar',
    bahaya: true,
  );
  if (!ok) return;
  await NotificationService.instance.batalkanSemua();
  await AuthService.instance.logout();
}

/// 14 - Profil Pasien
class ProfilPasienScreen extends StatelessWidget {
  final UserProfile profil;
  const ProfilPasienScreen({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    final p = profil;
    final lahir = p.tanggalLahir.isEmpty
        ? '-'
        : DateFormat(
            'd MMMM yyyy',
            'id_ID',
          ).format(DateTime.parse(p.tanggalLahir));
    return Halaman(
      judul: 'Profil Pasien',
      kembali: false,
      aksi: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EditProfilScreen(profil: p)),
        ),
        child: const Lencana('✎ Edit'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Kartu(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.soft,
                  child: Text(
                    p.nama.isEmpty ? '?' : p.nama[0].toUpperCase(),
                    style: judul(24, color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.nama, style: judul(19)),
                      Text('No. RM: ${p.noRm}', style: mono(12)),
                      Text(
                        'NIK: ${p.nik}',
                        style: mono(
                          11,
                          color: AppColors.muted,
                          weight: FontWeight.w500,
                        ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Biodata Pasien',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                BarisInfo('Jenis Kelamin', p.jenisKelamin),
                BarisInfo('Tanggal Lahir', lahir),
                BarisInfo('No. Telepon', p.noHp),
                BarisInfo('Email', p.email),
                if (p.kontakNama.isNotEmpty)
                  BarisInfo(
                    'Kontak Darurat',
                    '${p.kontakNama} (${p.kontakHubungan})',
                  ),
                const SizedBox(height: 6),
                const Text(
                  'Alamat Lengkap',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  p.alamat.isEmpty ? '-' : p.alamat,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          KartuMenu([
            (
              'Informasi Kesehatan & Alergi',
              Icons.monitor_heart_outlined,
              () => buka(context, InformasiKesehatanScreen(profil: p)),
            ),
            (
              'Kontak Darurat',
              Icons.emergency_outlined,
              () => buka(context, KontakDaruratScreen(profil: p)),
            ),
            (
              'Profil Anggota Keluarga',
              Icons.family_restroom,
              () => buka(context, AnggotaKeluargaScreen(profil: p)),
            ),
            (
              'Notifikasi & Pengingat',
              Icons.notifications_none,
              () => buka(context, const PengaturanPengingatScreen()),
            ),
            (
              'Keluhan & Masukan',
              Icons.feedback_outlined,
              () => buka(context, KeluhanSayaScreen(profil: p)),
            ),
            (
              'Ubah Kata Sandi',
              Icons.lock_outline,
              () => buka(context, const UbahKataSandiScreen()),
            ),
          ]),
          const SizedBox(height: 16),
          TombolLembut(
            'Keluar dari Akun',
            ikon: Icons.logout,
            bahaya: true,
            onPressed: () => keluarAkun(context),
          ),
        ],
      ),
    );
  }
}

/// 15 - Edit Profil Pasien
class EditProfilScreen extends StatefulWidget {
  final UserProfile profil;
  const EditProfilScreen({super.key, required this.profil});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.profil.nama);
  late final _hp = TextEditingController(text: widget.profil.noHp);
  late final _alamat = TextEditingController(text: widget.profil.alamat);
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.updateProfil(
        widget.profil.uid,
        nama: _nama.text,
        noHp: _hp.text,
        alamat: _alamat.text,
      );
      if (!mounted) return;
      tampilPesan(context, 'Profil berhasil diperbarui.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: widget.profil.isPasien ? 'Edit Profil Pasien' : 'Edit Profil',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IsianBerlabel(
                  'Nama Lengkap',
                  child: TextFormField(
                    controller: _nama,
                    validator: (v) => Validasi.wajib(v, 'Nama'),
                  ),
                ),
                IsianBerlabel(
                  'Nomor Telepon',
                  child: TextFormField(
                    controller: _hp,
                    keyboardType: TextInputType.phone,
                    validator: Validasi.noHp,
                  ),
                ),
                IsianBerlabel(
                  'Email',
                  child: TextFormField(
                    initialValue: widget.profil.email,
                    enabled: false,
                  ),
                ),
                IsianBerlabel(
                  'Alamat Lengkap',
                  child: TextFormField(
                    controller: _alamat,
                    maxLines: 3,
                    validator: (v) => widget.profil.isPasien
                        ? Validasi.wajib(v, 'Alamat')
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: AppColors.text,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TombolUtama(
                        'Simpan Perubahan',
                        loading: _loading,
                        onPressed: _simpan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pengaturan pengingat jadwal (notifikasi lokal).
class PengaturanPengingatScreen extends StatefulWidget {
  const PengaturanPengingatScreen({super.key});

  @override
  State<PengaturanPengingatScreen> createState() =>
      _PengaturanPengingatScreenState();
}

class _PengaturanPengingatScreenState extends State<PengaturanPengingatScreen> {
  bool? _aktif;
  int _menit = 60;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final n = NotificationService.instance;
    final a = await n.aktif;
    final m = await n.menitSebelum;
    if (mounted) {
      setState(() {
        _aktif = a;
        _menit = m;
      });
    }
  }

  Future<void> _simpan() => NotificationService.instance.simpanPengaturan(
    aktif: _aktif ?? true,
    menit: _menit,
  );

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Notifikasi & Pengingat',
      body: _aktif == null
          ? const Memuat()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Kartu(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppColors.primary,
                    title: const Text(
                      'Pengingat jadwal periksa',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Notifikasi muncul sebelum jam praktik dimulai.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _aktif!,
                    onChanged: (v) {
                      setState(() => _aktif = v);
                      _simpan();
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Kartu(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Waktu pengingat',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final m in [30, 60, 120, 1440])
                            ChoiceChip(
                              label: Text(
                                m == 1440
                                    ? '1 hari'
                                    : (m >= 60 ? '${m ~/ 60} jam' : '$m menit'),
                              ),
                              selected: _menit == m,
                              selectedColor: AppColors.soft,
                              onSelected: _aktif!
                                  ? (_) {
                                      setState(() => _menit = m);
                                      _simpan();
                                    }
                                  : null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Berlaku untuk reservasi yang dibuat setelah pengaturan diubah.',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TombolLembut(
                  'Kirim Notifikasi Uji Coba',
                  ikon: Icons.notifications_active_outlined,
                  onPressed: () => NotificationService.instance.tesNotifikasi(),
                ),
              ],
            ),
    );
  }
}
