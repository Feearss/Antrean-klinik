import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../config.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 08 - Verifikasi OTP Email (setelah registrasi pasien).
class VerifikasiOtpScreen extends StatefulWidget {
  final UserProfile profil;
  const VerifikasiOtpScreen({super.key, required this.profil});

  @override
  State<VerifikasiOtpScreen> createState() => _VerifikasiOtpScreenState();
}

class _VerifikasiOtpScreenState extends State<VerifikasiOtpScreen> {
  final _kode = TextEditingController();
  final _fokus = FocusNode();
  Timer? _timer;
  int _sisa = 0;
  bool _mengirim = false;
  bool _memeriksa = false;
  String? _kodeDemo;

  @override
  void initState() {
    super.initState();
    _kirim();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _kode.dispose();
    _fokus.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    setState(() => _mengirim = true);
    try {
      final demo = await AuthService.instance.kirimOtp(widget.profil);
      if (!mounted) return;
      setState(() => _kodeDemo = demo);
      _mulaiHitung();
      tampilPesan(
        context,
        demo == null
            ? 'Kode OTP dikirim ke ${widget.profil.email}.'
            : 'Kode OTP dibuat (mode demo).',
      );
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  void _mulaiHitung() {
    _timer?.cancel();
    setState(() => _sisa = Konfig.jedaKirimUlang.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _sisa--);
      if (_sisa <= 0) t.cancel();
    });
  }

  Future<void> _verifikasi() async {
    if (_kode.text.length != 6) {
      tampilPesan(context, 'Masukkan 6 digit kode OTP.', error: true);
      return;
    }
    setState(() => _memeriksa = true);
    try {
      await AuthService.instance.verifikasiOtp(widget.profil.uid, _kode.text);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => RegistrasiBerhasilScreen(profil: widget.profil),
        ),
      );
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _memeriksa = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_sisa ~/ 60).toString().padLeft(2, '0');
    final ss = (_sisa % 60).toString().padLeft(2, '0');
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TombolKembali(onTap: AuthService.instance.logout),
              const SizedBox(height: 20),
              const KotakIkon(Icons.mark_email_unread_outlined, ukuran: 48),
              const SizedBox(height: 14),
              Text(
                'Verifikasi OTP Email',
                style: judul(24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  style: const TextStyle(color: AppColors.muted, height: 1.5),
                  children: [
                    const TextSpan(
                      text: 'Masukkan 6 digit kode verifikasi yang telah dikirim ke ',
                    ),
                    TextSpan(
                      text: widget.profil.email,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              if (_kodeDemo != null) ...[
                KotakInfo(
                  'MODE DEMO: layanan email belum diatur (lib/config.dart). '
                  'Kode OTP Anda: $_kodeDemo',
                ),
                const SizedBox(height: 12),
              ],
              Kartu(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _KotakOtp(
                      controller: _kode,
                      fokus: _fokus,
                      onLengkap: _verifikasi,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text.rich(
                          TextSpan(
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                            children: [
                              const TextSpan(text: 'Kirim ulang dalam '),
                              TextSpan(
                                text: '$mm:$ss',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _sisa > 0 || _mengirim ? null : _kirim,
                          child: Text(
                            'Kirim Ulang OTP',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _sisa > 0
                                  ? AppColors.muted
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TombolUtama(
                      'Verifikasi Kode',
                      ikon: Icons.check_circle_outline,
                      loading: _memeriksa,
                      onPressed: _verifikasi,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              const Center(
                child: Text(
                  'Tidak menerima email? Periksa folder spam Anda.',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KotakOtp extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode fokus;
  final VoidCallback onLengkap;
  const _KotakOtp({
    required this.controller,
    required this.fokus,
    required this.onLengkap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Opacity(
          opacity: 0,
          child: TextField(
            controller: controller,
            focusNode: fokus,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) {
              if (v.length == 6) onLengkap();
            },
          ),
        ),
        GestureDetector(
          onTap: () => fokus.requestFocus(),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, v, _) => Row(
              children: [
                for (var i = 0; i < 6; i++) ...[
                  Expanded(
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: i == v.text.length
                              ? AppColors.primary
                              : AppColors.border,
                          width: i == v.text.length ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        i < v.text.length ? v.text[i] : '',
                        style: judul(18),
                      ),
                    ),
                  ),
                  if (i < 5) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 09 - Registrasi Berhasil
class RegistrasiBerhasilScreen extends StatelessWidget {
  final UserProfile profil;
  const RegistrasiBerhasilScreen({super.key, required this.profil});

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
                backgroundColor: AppColors.soft,
                child: Icon(
                  Icons.how_to_reg,
                  size: 38,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Registrasi Berhasil!',
                style: judul(24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Akun pasien Anda sudah aktif dan siap digunakan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              Kartu(
                child: Column(
                  children: [
                    BarisInfo('Nama', profil.nama),
                    BarisInfo('No. Rekam Medis', profil.noRm, gaya: mono(14)),
                    BarisInfo('Email', profil.email),
                  ],
                ),
              ),
              const Spacer(),
              TombolUtama(
                'Mulai Gunakan Aplikasi',
                ikon: Icons.arrow_forward,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pasien • Lengkapi Profil: akun login yang belum memiliki data profil.
class LengkapiProfilScreen extends StatefulWidget {
  const LengkapiProfilScreen({super.key});

  @override
  State<LengkapiProfilScreen> createState() => _LengkapiProfilScreenState();
}

class _LengkapiProfilScreenState extends State<LengkapiProfilScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController(
    text: AuthService.instance.userSaatIni?.displayName,
  );
  final _hp = TextEditingController();
  final _alamat = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nama, _hp, _alamat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await jalankan(
      context,
      () => AuthService.instance.lengkapiProfil(
        nama: _nama.text,
        noHp: _hp.text,
        alamat: _alamat.text,
      ),
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HeaderHalaman(
              judul: 'Lengkapi Profil Pasien',
              kembali: false,
              aksi: TextButton(
                onPressed: AuthService.instance.logout,
                child: const Text('Keluar'),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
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
                            validator: (v) => Validasi.wajib(v, 'Nama lengkap'),
                          ),
                        ),
                        IsianBerlabel(
                          'Nomor Telepon',
                          child: TextFormField(
                            controller: _hp,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              hintText: '081234567890',
                            ),
                            validator: Validasi.noHp,
                          ),
                        ),
                        IsianBerlabel(
                          'Email',
                          child: TextFormField(
                            initialValue:
                                AuthService.instance.userSaatIni?.email,
                            enabled: false,
                          ),
                        ),
                        IsianBerlabel(
                          'Alamat Lengkap',
                          child: TextFormField(
                            controller: _alamat,
                            maxLines: 3,
                            validator: (v) => Validasi.wajib(v, 'Alamat'),
                          ),
                        ),
                        TombolUtama(
                          'Simpan Profil',
                          loading: _loading,
                          onPressed: _simpan,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
