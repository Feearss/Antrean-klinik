import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// 01 - Splash Screen
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.splash,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 3),
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.center,
              child: const LogoPlus(ukuran: 40),
            ),
            const SizedBox(height: 18),
            Text(
              namaKlinik,
              style: GoogleFonts.lexend(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Medical Management Clinic',
              style: GoogleFonts.lexend(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 18),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                'Layanan kesehatan terpadu, cepat, dan tepercaya dalam genggaman Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            const Spacer(flex: 4),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Memuat layanan klinik...',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'Versi 1.0.0',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Logo palang putih dalam kotak hijau.
class LogoPlus extends StatelessWidget {
  final double ukuran;
  const LogoPlus({super.key, this.ukuran = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: AppColors.splash,
        borderRadius: BorderRadius.circular(ukuran * 0.2),
      ),
      child: Icon(
        Icons.add,
        color: Colors.white,
        size: ukuran * 0.85,
        weight: 900,
      ),
    );
  }
}

/// Logo kecil + nama klinik untuk header halaman.
class MerekKlinik extends StatelessWidget {
  const MerekKlinik({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LogoPlus(ukuran: 26),
        const SizedBox(width: 8),
        Text(
          namaKlinik,
          style: GoogleFonts.lexend(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
