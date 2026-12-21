import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 07 - Registrasi Pasien
class RegistrasiScreen extends StatefulWidget {
  const RegistrasiScreen({super.key});

  @override
  State<RegistrasiScreen> createState() => _RegistrasiScreenState();
}

class _RegistrasiScreenState extends State<RegistrasiScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nik = TextEditingController();
  final _hp = TextEditingController();
  final _email = TextEditingController();
  final _alamat = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  String? _jk;
  DateTime? _lahir;
  bool _setuju = false;
  bool _sembunyi = true;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nama, _nik, _hp, _email, _alamat, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _daftar() async {
    final valid = _form.currentState!.validate();
    if (!valid) return;
    if (!_setuju) {
      tampilPesan(
        context,
        'Setujui kebijakan privasi dan ketentuan layanan terlebih dahulu.',
        error: true,
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.instance.registerPasien(
        nama: _nama.text,
        nik: _nik.text,
        jenisKelamin: _jk!,
        tanggalLahir: DateFormat('yyyy-MM-dd').format(_lahir!),
        noHp: _hp.text,
        email: _email.text,
        alamat: _alamat.text,
        password: _pass.text,
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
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
      judul: 'Registrasi Pasien',
      sub: 'Lengkapi data diri sesuai KTP untuk pembuatan No. RM',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Siti Rahmawati',
                    ),
                    validator: (v) {
                      final w = Validasi.wajib(v, 'Nama lengkap');
                      if (w != null) return w;
                      return v!.trim().length < 3
                          ? 'Nama minimal 3 karakter'
                          : null;
                    },
                  ),
                ),
                IsianBerlabel(
                  'NIK (16 Digit)',
                  child: TextFormField(
                    controller: _nik,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    decoration: const InputDecoration(
                      hintText: '16 digit NIK',
                      counterText: '',
                    ),
                    validator: Validasi.nik,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                          validator: (v) =>
                              v == null ? 'Pilih jenis kelamin' : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: IsianBerlabel(
                        'Tanggal Lahir',
                        child: FormField<DateTime>(
                          validator: (_) =>
                              _lahir == null ? 'Pilih tanggal lahir' : null,
                          builder: (f) => InkWell(
                            onTap: () async {
                              final now = DateTime.now();
                              final t = await showDatePicker(
                                context: context,
                                initialDate: _lahir ?? DateTime(now.year - 25),
                                firstDate: DateTime(1900),
                                lastDate: now,
                              );
                              if (t != null) {
                                setState(() => _lahir = t);
                                f.didChange(t);
                              }
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                errorText: f.errorText,
                              ),
                              child: Text(
                                _lahir == null
                                    ? 'dd/mm/yyyy'
                                    : DateFormat('dd/MM/yyyy').format(_lahir!),
                                style: TextStyle(
                                  color: _lahir == null
                                      ? const Color(0xFF94A3B8)
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                IsianBerlabel(
                  'Nomor Telepon / WhatsApp',
                  child: TextFormField(
                    controller: _hp,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(hintText: '081234567890'),
                    validator: Validasi.noHp,
                  ),
                ),
                IsianBerlabel(
                  'Email',
                  child: TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'nama@email.com',
                    ),
                    validator: Validasi.email,
                  ),
                ),
                IsianBerlabel(
                  'Alamat Lengkap',
                  child: TextFormField(
                    controller: _alamat,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Jl. Kesehatan No. 45, Kel. ...',
                    ),
                    validator: (v) => Validasi.wajib(v, 'Alamat'),
                  ),
                ),
                IsianBerlabel(
                  'Kata Sandi',
                  child: TextFormField(
                    controller: _pass,
                    obscureText: _sembunyi,
                    decoration: InputDecoration(
                      hintText: 'Minimal 8 karakter',
                      suffixIcon: mata,
                    ),
                    validator: Validasi.password,
                  ),
                ),
                IsianBerlabel(
                  'Konfirmasi Kata Sandi',
                  child: TextFormField(
                    controller: _pass2,
                    obscureText: _sembunyi,
                    decoration: InputDecoration(
                      hintText: 'Ulangi kata sandi',
                      suffixIcon: mata,
                    ),
                    validator: (v) =>
                        v != _pass.text ? 'Kata sandi tidak sama' : null,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _setuju,
                      activeColor: AppColors.splash,
                      shape: const CircleBorder(),
                      onChanged: (v) => setState(() => _setuju = v ?? false),
                    ),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                            children: [
                              TextSpan(text: 'Saya menyetujui '),
                              TextSpan(
                                text: 'Kebijakan Privasi',
                                style: TextStyle(color: AppColors.info),
                              ),
                              TextSpan(text: ' dan '),
                              TextSpan(
                                text: 'Ketentuan Layanan Medis',
                                style: TextStyle(color: AppColors.info),
                              ),
                              TextSpan(text: ' $namaKlinik.'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TombolUtama(
                  'Daftar Akun',
                  ikon: Icons.arrow_forward,
                  loading: _loading,
                  onPressed: _daftar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
