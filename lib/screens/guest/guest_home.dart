import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import '../auth/login_pasien_screen.dart';
import '../auth/registrasi_screen.dart';
import '../pasien/beranda_pasien.dart';
import '../pasien/poli_screen.dart';

/// Overlay • Guest memerlukan akun
Future<void> mintaLogin(BuildContext context) {
  return showDialog(
    context: context,
    builder: (c) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Masuk untuk melanjutkan', style: judul(18)),
            const SizedBox(height: 8),
            const Text(
              'Silakan login atau daftar sebagai pasien terlebih dahulu untuk menggunakan fitur reservasi dan antrean.',
              style: TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPasienScreen()),
                );
              },
              child: const Text('Login Pasien'),
            ),
            const SizedBox(height: 8),
            TombolLembut(
              'Daftar Akun',
              onPressed: () {
                Navigator.pop(c);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegistrasiScreen()),
                );
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Kembali menjelajah'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Guest • Beranda Klinik (tanpa akun): jelajahi poli, dokter, dan jadwal.
class GuestHome extends StatefulWidget {
  const GuestHome({super.key});

  @override
  State<GuestHome> createState() => _GuestHomeState();
}

class _GuestHomeState extends State<GuestHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final halaman = [
      _BerandaGuest(keTab: (i) => setState(() => _tab = i)),
      const DaftarPoliScreen(profil: null, kembali: false),
      const PilihDokterScreen(profil: null, kembali: false),
      const _AkunGuest(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: halaman),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_hospital_outlined),
              selectedIcon: Icon(Icons.local_hospital),
              label: 'Poli',
            ),
            NavigationDestination(
              icon: Icon(Icons.medical_services_outlined),
              selectedIcon: Icon(Icons.medical_services),
              label: 'Dokter & Jadwal',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Guest',
            ),
          ],
        ),
      ),
    );
  }
}

class _BerandaGuest extends StatelessWidget {
  final ValueChanged<int> keTab;
  const _BerandaGuest({required this.keTab});

  Widget _tautan(String jdl, String teks, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Kartu(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$jdl ›',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            teks,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Icon(Icons.add, color: AppColors.primary, weight: 900),
              const SizedBox(width: 4),
              Text(namaKlinik, style: judul(17, color: AppColors.primary)),
              const Spacer(),
              const Lencana('Guest'),
            ],
          ),
          const SizedBox(height: 16),
          Kartu(
            warna: AppColors.soft,
            garis: AppColors.softBorder,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang di $namaKlinik',
                  style: judul(20, weight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Jelajahi layanan, daftar poli, dokter, dan jadwal praktik tanpa masuk ke akun.',
                  style: TextStyle(color: AppColors.muted, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Jelajahi klinik', style: judul(16)),
          const SizedBox(height: 10),
          _tautan(
            'Daftar poli',
            'Poli umum, gigi, fisioterapi, dan anak.',
            () => keTab(1),
          ),
          _tautan(
            'Dokter & jadwal praktik',
            'Lihat profil dokter dan jam praktik.',
            () => keTab(2),
          ),
          _tautan(
            'Informasi layanan',
            'Kenali layanan pemeriksaan untuk tiap poli.',
            () => _infoLayanan(context),
          ),
          FilledButton(
            onPressed: () => mintaLogin(context),
            child: const Text('Reservasi'),
          ),
          const SizedBox(height: 10),
          TombolLembut('Antrean', onPressed: () => mintaLogin(context)),
          const SizedBox(height: 10),
          TombolLembut(
            'Login sebagai Pasien',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginPasienScreen()),
            ),
          ),
        ],
      ),
    );
  }

  void _infoLayanan(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: DataKlinik(
          builder: (context, k) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Text('Informasi Layanan', style: judul(18)),
              const SizedBox(height: 10),
              for (final p in k.poli)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: KotakIkon(ikonPoli(p.nama), ukuran: 40),
                  title: Text(
                    p.nama,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${p.deskripsi}\n${p.jamOperasional}'),
                  isThreeLine: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AkunGuest extends StatelessWidget {
  const _AkunGuest();

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Akun Guest',
      kembali: false,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StatusKosong(
            ikon: Icons.person_outline,
            judul: 'Anda menjelajah sebagai Guest',
            pesan:
                'Masuk atau daftar sebagai pasien untuk membuat reservasi, memantau antrean, '
                'dan melihat hasil pemeriksaan.',
          ),
          FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginPasienScreen()),
            ),
            child: const Text('Login Pasien'),
          ),
          const SizedBox(height: 10),
          TombolLembut(
            'Daftar Akun Pasien',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegistrasiScreen()),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali ke Portal'),
          ),
        ],
      ),
    );
  }
}
