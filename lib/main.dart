import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'models/models.dart';
import 'screens/admin/admin_home.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/otp_screen.dart';
import 'screens/dokter/dokter_home.dart';
import 'screens/auth/portal_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/pasien/pasien_home.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'theme.dart';
import 'widgets/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID');
  await NotificationService.instance.init();
  runApp(const KlinikApp());
}

class KlinikApp extends StatelessWidget {
  const KlinikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: namaKlinik,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: [...GlobalMaterialLocalizations.delegates],
      home: const AuthGate(),
    );
  }
}

/// Menentukan layar awal: splash → onboarding (sekali) → portal/login,
/// atau langsung ke beranda sesuai role bila sesi login masih tersimpan.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  static const _kunciOnboarding = 'onboarding_selesai';
  bool? _sudahOnboarding;
  bool _splashSelesai = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _sudahOnboarding = p.getBool(_kunciOnboarding) ?? false);
      }
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _splashSelesai = true);
    });
  }

  Future<void> _selesaiOnboarding() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kunciOnboarding, true);
    setState(() => _sudahOnboarding = true);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authChanges,
      builder: (context, snap) {
        final siap =
            _splashSelesai &&
            _sudahOnboarding != null &&
            snap.connectionState != ConnectionState.waiting;
        if (!siap) return const SplashScreen();
        final user = snap.data;
        if (user == null) {
          if (_sudahOnboarding == false) {
            return OnboardingScreen(onSelesai: _selesaiOnboarding);
          }
          return const PortalScreen();
        }
        return StreamBuilder<UserProfile?>(
          key: ValueKey(user.uid),
          stream: AuthService.instance.profileStream(user.uid),
          builder: (context, ps) {
            if (ps.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }
            if (ps.hasError) return const _ProfilTidakAda();
            final profil = ps.data;
            if (profil == null) return const LengkapiProfilScreen();
            if (!profil.aktif) return const _ProfilTidakAda();
            if (profil.isAdmin) return AdminHome(profil: profil);
            if (profil.isDokter) return DokterHome(profil: profil);
            if (!profil.emailTerverifikasi) {
              return VerifikasiOtpScreen(profil: profil);
            }
            return PasienHome(profil: profil);
          },
        );
      },
    );
  }
}

class _ProfilTidakAda extends StatelessWidget {
  const _ProfilTidakAda();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const StatusKosong(
                ikon: Icons.gpp_bad_outlined,
                judul: 'Akses Ditolak / Sesi Berakhir',
                pesan:
                    'Akun tidak aktif atau profil tidak dapat dibaca. Silakan masuk kembali '
                    'dengan akun yang berwenang atau hubungi admin klinik.',
              ),
              TombolLembut(
                'Keluar',
                bahaya: true,
                onPressed: AuthService.instance.logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
