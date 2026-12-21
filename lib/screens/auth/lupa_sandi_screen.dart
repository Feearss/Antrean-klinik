import 'package:material_ui/material_ui.dart';

import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 10 - Lupa Kata Sandi: Firebase mengirim tautan atur ulang ke email.
class LupaKataSandiScreen extends StatefulWidget {
  final String emailAwal;
  const LupaKataSandiScreen({super.key, this.emailAwal = ''});

  @override
  State<LupaKataSandiScreen> createState() => _LupaKataSandiScreenState();
}

class _LupaKataSandiScreenState extends State<LupaKataSandiScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.emailAwal);
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.kirimResetPassword(_email.text);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HasilKataSandiScreen(
            judulHasil: 'Cek Email Anda',
            pesan:
                'Tautan untuk mengatur ulang kata sandi telah dikirim ke '
                '${_email.text.trim()}. Buka tautan tersebut, buat kata sandi baru, '
                'lalu masuk kembali.',
            ikon: Icons.mark_email_read_outlined,
          ),
        ),
      );
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TombolKembali(),
              const SizedBox(height: 20),
              const KotakIkon(Icons.lock_reset, ukuran: 48),
              const SizedBox(height: 14),
              Text(
                'Lupa Kata Sandi?',
                style: judul(24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Masukkan email terdaftar Anda. Kami akan mengirimkan tautan untuk mengatur ulang kata sandi.',
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const Spacer(),
              Kartu(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      IsianBerlabel(
                        'Alamat Email Terdaftar',
                        child: TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'nama@email.com',
                            prefixIcon: Icon(
                              Icons.mail_outline,
                              color: AppColors.muted,
                            ),
                          ),
                          validator: Validasi.email,
                        ),
                      ),
                      TombolUtama(
                        'Kirim Tautan Reset',
                        ikon: Icons.send_outlined,
                        loading: _loading,
                        onPressed: _kirim,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 2),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali ke Halaman Masuk'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 11 - Atur Ulang Kata Sandi (untuk pengguna yang sedang login).
class UbahKataSandiScreen extends StatefulWidget {
  const UbahKataSandiScreen({super.key});

  @override
  State<UbahKataSandiScreen> createState() => _UbahKataSandiScreenState();
}

class _UbahKataSandiScreenState extends State<UbahKataSandiScreen> {
  final _form = GlobalKey<FormState>();
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _ulang = TextEditingController();
  bool _loading = false;
  bool _sembunyi = true;

  @override
  void dispose() {
    for (final c in [_lama, _baru, _ulang]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.ubahKataSandi(_lama.text, _baru.text);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HasilKataSandiScreen(
            judulHasil: 'Kata Sandi Berhasil Diubah',
            pesan:
                'Kata sandi akun $namaKlinik Anda telah diperbarui. Gunakan kata sandi baru '
                'saat masuk berikutnya.',
            ikon: Icons.verified_user,
            labelTombol: 'Kembali',
          ),
        ),
      );
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mata = IconButton(
      icon: Icon(
        _sembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.muted,
      ),
      onPressed: () => setState(() => _sembunyi = !_sembunyi),
    );
    return Halaman(
      judul: 'Atur Ulang Kata Sandi',
      sub: 'Masukkan kata sandi saat ini lalu buat kata sandi baru',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IsianBerlabel(
                  'Kata Sandi Saat Ini',
                  child: TextFormField(
                    controller: _lama,
                    obscureText: _sembunyi,
                    decoration: InputDecoration(
                      hintText: 'Kata sandi lama',
                      suffixIcon: mata,
                    ),
                    validator: (v) => Validasi.wajib(v, 'Kata sandi saat ini'),
                  ),
                ),
                IsianBerlabel(
                  'Kata Sandi Baru',
                  child: TextFormField(
                    controller: _baru,
                    obscureText: _sembunyi,
                    decoration: const InputDecoration(
                      hintText: 'Minimal 8 karakter',
                    ),
                    validator: (v) {
                      final p = Validasi.password(v);
                      if (p != null) return p;
                      return v == _lama.text
                          ? 'Kata sandi baru harus berbeda'
                          : null;
                    },
                  ),
                ),
                IsianBerlabel(
                  'Konfirmasi Kata Sandi Baru',
                  child: TextFormField(
                    controller: _ulang,
                    obscureText: _sembunyi,
                    decoration: const InputDecoration(
                      hintText: 'Ulangi kata sandi baru',
                    ),
                    validator: (v) =>
                        v != _baru.text ? 'Kata sandi tidak sama' : null,
                  ),
                ),
                TombolUtama(
                  'Simpan Kata Sandi',
                  ikon: Icons.save_outlined,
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

/// 12 - Kata Sandi Diperbarui / tautan terkirim.
class HasilKataSandiScreen extends StatelessWidget {
  final String judulHasil;
  final String pesan;
  final IconData ikon;
  final String labelTombol;
  const HasilKataSandiScreen({
    super.key,
    required this.judulHasil,
    required this.pesan,
    required this.ikon,
    this.labelTombol = 'Kembali ke Halaman Masuk',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.soft,
                child: Icon(ikon, size: 38, color: AppColors.primary),
              ),
              const SizedBox(height: 18),
              Text(
                judulHasil,
                textAlign: TextAlign.center,
                style: judul(22, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const Spacer(),
              TombolUtama(
                labelTombol,
                ikon: Icons.login,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
