import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../guest/guest_home.dart';
import 'login_admin_screen.dart';
import 'login_pasien_screen.dart';
import 'registrasi_screen.dart';

/// 05 - Portal Pasien & Guest. Staf klinik (admin / dokter) masuk lewat
/// tautan "Portal Internal" di bagian atas.
class PortalScreen extends StatefulWidget {
  const PortalScreen({super.key});

  @override
  State<PortalScreen> createState() => _PortalScreenState();
}

class _PortalScreenState extends State<PortalScreen> {
  bool _pasien = true;

  void _masuk() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _pasien ? const LoginPasienScreen() : const GuestHome(),
      ),
    );
  }

  void _portalInternal(BuildContext context) {
    void buka(String role) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LoginInternalScreen(role: role)),
      );
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Portal Internal', style: judul(18)),
            const Text(
              'Khusus staf $namaKlinik.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            _opsi(
              pilih: false,
              ikon: Icons.admin_panel_settings_outlined,
              jdl: 'Admin Klinik',
              teks: 'Kelola pasien, dokter, jadwal, reservasi, dan laporan.',
              onTap: () => buka(Role.admin),
            ),
            const SizedBox(height: 10),
            _opsi(
              pilih: false,
              ikon: Icons.medical_services_outlined,
              jdl: 'Dokter',
              teks: 'Lihat antrean pasien dan isi rekam medis pemeriksaan.',
              onTap: () => buka(Role.dokter),
            ),
          ],
        ),
      ),
    );
  }

  Widget _opsi({
    required bool pilih,
    required IconData ikon,
    required String jdl,
    required String teks,
    required VoidCallback onTap,
  }) {
    return Kartu(
      onTap: onTap,
      garis: pilih ? AppColors.splash : AppColors.border,
      child: Row(
        children: [
          KotakIkon(ikon, ukuran: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(jdl, style: judul(16)),
                const SizedBox(height: 2),
                Text(
                  teks,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Icon(
            pilih ? Icons.check_circle : Icons.radio_button_unchecked,
            color: pilih ? AppColors.splash : AppColors.border,
          ),
        ],
      ),
    );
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
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _portalInternal(context),
                    child: const Lencana(
                      'Portal Internal',
                      bg: Color(0xFFF1F5F9),
                      fg: AppColors.muted,
                    ),
                  ),
                  const Spacer(),
                  const Lencana('Portal Resmi'),
                ],
              ),
              const SizedBox(height: 20),
              Text('Selamat Datang', style: judul(26, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text(
                'Masuk sebagai pasien atau jelajahi layanan $namaKlinik sebagai Guest.',
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const Spacer(),
              _opsi(
                pilih: _pasien,
                ikon: Icons.accessible_forward,
                jdl: 'Pasien',
                teks: 'Buat reservasi, pantau antrean, dan lihat hasil pemeriksaan.',
                onTap: () => setState(() => _pasien = true),
              ),
              const SizedBox(height: 12),
              _opsi(
                pilih: !_pasien,
                ikon: Icons.travel_explore,
                jdl: 'Guest',
                teks: 'Lihat layanan, poli, dokter, dan jadwal praktik tanpa akun.',
                onTap: () => setState(() => _pasien = false),
              ),
              const Spacer(),
              TombolUtama(
                _pasien ? 'Masuk sebagai Pasien' : 'Jelajahi sebagai Guest',
                ikon: Icons.login,
                onPressed: _masuk,
              ),
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegistrasiScreen()),
                  ),
                  child: const Text.rich(
                    TextSpan(
                      text: 'Pasien baru? ',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                      children: [
                        TextSpan(
                          text: 'Daftar Akun Pasien',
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
