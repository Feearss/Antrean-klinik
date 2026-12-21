import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/notification_service.dart';
import '../umum/notifikasi_screen.dart';
import 'antrean_realtime_screen.dart';
import 'beranda_pasien.dart';
import 'daftar_reservasi_screen.dart';
import 'profil_pasien_screen.dart';
import 'riwayat_kunjungan_screen.dart';

/// Navigasi utama pasien: Beranda, Reservasi, Antrean, Riwayat, Profil.
class PasienHome extends StatefulWidget {
  final UserProfile profil;
  const PasienHome({super.key, required this.profil});

  @override
  State<PasienHome> createState() => _PasienHomeState();
}

class _PasienHomeState extends State<PasienHome> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.mintaIzin();
  }

  void _ke(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final p = widget.profil;
    final halaman = [
      BerandaPasien(profil: p, keTab: _ke),
      DaftarReservasiScreen(profil: p),
      AntreanRealtimeScreen(profil: p),
      RiwayatKunjunganScreen(profil: p),
      ProfilPasienScreen(profil: p),
    ];
    return PendengarNotifikasi(
      uid: p.uid,
      child: Scaffold(
        body: IndexedStack(index: _tab, children: halaman),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          child: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: _ke,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Reservasi',
              ),
              NavigationDestination(
                icon: Icon(Icons.confirmation_number_outlined),
                selectedIcon: Icon(Icons.confirmation_number),
                label: 'Antrean',
              ),
              NavigationDestination(
                icon: Icon(Icons.history),
                selectedIcon: Icon(Icons.history),
                label: 'Riwayat',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
