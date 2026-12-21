import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'login_pasien_screen.dart';

/// Admin / Dokter • Autentikasi Internal (login dengan username atau email).
class LoginInternalScreen extends StatelessWidget {
  final String role;
  const LoginInternalScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final admin = role == Role.admin;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  TombolKembali(),
                  SizedBox(width: 12),
                  Lencana('Portal Internal'),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                admin ? 'Masuk Admin' : 'Masuk Dokter',
                style: judul(26, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                admin
                    ? 'Gunakan akun admin yang sudah disediakan.'
                    : 'Gunakan akun dokter yang dibuat oleh admin.',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 60),
              FormMasuk(
                labelTombol: 'Masuk',
                pakaiUsername: true,
                onMasuk: (u, p) =>
                    AuthService.instance.loginInternal(u, p, role),
                setelahMasuk: (c) => Navigator.of(c).popUntil((r) => r.isFirst),
                tambahan: const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 18,
                        color: AppColors.splash,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Ingat saya',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                admin
                    ? 'Akun admin tidak dapat didaftarkan dari aplikasi. Hubungi pengelola klinik bila belum memiliki akun.'
                    : 'Username dan kata sandi dokter dibuat oleh admin klinik. Bisa juga masuk memakai email akun dokter.',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
