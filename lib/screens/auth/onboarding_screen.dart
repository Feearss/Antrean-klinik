import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/ui.dart';
import 'splash_screen.dart';

/// 02–04 - Onboarding (hanya tampil sekali).
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onSelesai;
  const OnboardingScreen({super.key, required this.onSelesai});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _hal = 0;

  static const _isi = [
    (
      Icons.health_and_safety_outlined,
      'Layanan Kesehatan Terpadu',
      'Akses informasi poli, profil dokter, dan layanan medis klinik langsung dari ponsel Anda kapan saja.',
    ),
    (
      Icons.event_available_outlined,
      'Reservasi Jadwal Mudah',
      'Pilih poli, dokter pilihan, dan tanggal kunjungan sesuai kuota yang tersedia tanpa perlu mengantre di loket.',
    ),
    (
      Icons.confirmation_number_outlined,
      'Pantau Antrean Real-Time',
      'Lihat nomor antrean yang sedang dipanggil dan dapatkan pengingat sebelum jadwal periksa Anda.',
    ),
  ];

  void _lanjut() {
    if (_hal == _isi.length - 1) {
      widget.onSelesai();
    } else {
      _pc.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  if (_hal == 0)
                    const MerekKlinik()
                  else
                    TombolKembali(
                      onTap: () => _pc.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      ),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onSelesai,
                    child: const Text(
                      'Lewati',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: _isi.length,
                  onPageChanged: (i) => setState(() => _hal = i),
                  itemBuilder: (context, i) {
                    final (ikon, jdl, teks) = _isi[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Kartu(
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            height: 220,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              ikon,
                              size: 110,
                              color: AppColors.splash,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          jdl,
                          textAlign: TextAlign.center,
                          style: judul(24, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          teks,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.muted,
                            height: 1.6,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _isi.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _hal ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _hal ? AppColors.primary : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              TombolUtama(
                _hal == _isi.length - 1 ? 'Mulai' : 'Selanjutnya',
                ikon: Icons.arrow_forward,
                onPressed: _lanjut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
