import 'package:material_ui/material_ui.dart';

import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'lupa_sandi_screen.dart';
import 'registrasi_screen.dart';
import 'splash_screen.dart';

/// 06 - Login Pasien
class LoginPasienScreen extends StatelessWidget {
  const LoginPasienScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MerekKlinik(),
              const SizedBox(height: 16),
              const Row(
                children: [TombolKembali(), Spacer(), Lencana('Portal Pasien')],
              ),
              const SizedBox(height: 20),
              Text('Selamat Datang', style: judul(26, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text(
                'Masuk untuk membuat reservasi dan memantau antrean di klinik.',
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const SizedBox(height: 40),
              FormMasuk(
                labelTombol: 'Login Pasien',
                onMasuk: AuthService.instance.login,
                setelahMasuk: (c) => Navigator.of(c).popUntil((r) => r.isFirst),
              ),
              const SizedBox(height: 32),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const RegistrasiScreen()),
                  ),
                  child: const Text.rich(
                    TextSpan(
                      text: 'Belum punya akun pasien? ',
                      style: TextStyle(color: AppColors.muted),
                      children: [
                        TextSpan(
                          text: 'Daftar Akun',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu form login (email + kata sandi) dipakai pasien dan admin.
class FormMasuk extends StatefulWidget {
  final String labelTombol;
  final Future<void> Function(String email, String pass) onMasuk;
  final void Function(BuildContext) setelahMasuk;
  final Widget? tambahan;
  final bool pakaiUsername;
  const FormMasuk({
    super.key,
    required this.labelTombol,
    required this.onMasuk,
    required this.setelahMasuk,
    this.tambahan,
    this.pakaiUsername = false,
  });

  @override
  State<FormMasuk> createState() => _FormMasukState();
}

class _FormMasukState extends State<FormMasuk> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _sembunyi = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.onMasuk(_email.text, _pass.text);
      if (mounted) widget.setelahMasuk(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _lupa() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => LupaKataSandiScreen(emailAwal: _email.text.trim()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IsianBerlabel(
              widget.pakaiUsername ? 'Username' : 'Email',
              child: TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: widget.pakaiUsername
                      ? 'Masukkan username'
                      : 'Masukkan email',
                  prefixIcon: const Icon(
                    Icons.mail_outline,
                    color: AppColors.muted,
                  ),
                ),
                validator: widget.pakaiUsername
                    ? (v) => Validasi.wajib(v, 'Username')
                    : Validasi.email,
              ),
            ),
            IsianBerlabel(
              'Kata Sandi',
              child: TextFormField(
                controller: _pass,
                obscureText: _sembunyi,
                decoration: InputDecoration(
                  hintText: 'Masukkan kata sandi',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: AppColors.muted,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _sembunyi
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                    ),
                    onPressed: () => setState(() => _sembunyi = !_sembunyi),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
                onFieldSubmitted: (_) => _masuk(),
              ),
            ),
            if (!widget.pakaiUsername)
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _lupa,
                  child: const Text(
                    'Lupa Kata Sandi?',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            if (widget.tambahan != null) widget.tambahan!,
            const SizedBox(height: 18),
            TombolUtama(
              widget.labelTombol,
              ikon: Icons.arrow_forward,
              loading: _loading,
              onPressed: _masuk,
            ),
          ],
        ),
      ),
    );
  }
}
