import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../services/notification_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 31 - Notifikasi (kotak masuk). Dibuka = semua ditandai sudah dibaca.
class NotifikasiScreen extends StatefulWidget {
  final String uid;
  const NotifikasiScreen({super.key, required this.uid});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  bool _sudahDitandai = false;

  IconData _ikon(String j) => switch (j) {
    Notifikasi.antrean => Icons.campaign_outlined,
    Notifikasi.reservasi => Icons.event_available_outlined,
    Notifikasi.hasil => Icons.description_outlined,
    _ => Icons.notifications_none,
  };

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Notifikasi',
      body: StreamBuilder<List<Notifikasi>>(
        stream: DbService.instance.notifikasiSaya(widget.uid),
        builder: (context, s) {
          if (s.hasError) return GagalMemuat(s.error!);
          if (!s.hasData) return const Memuat();
          final list = s.data!;
          if (!_sudahDitandai && list.isNotEmpty) {
            _sudahDitandai = true;
            Future.delayed(
              const Duration(seconds: 2),
              () =>
                  DbService.instance.tandaiSemuaDibaca(list).catchError((_) {}),
            );
          }
          if (list.isEmpty) {
            return const StatusKosong(
              ikon: Icons.notifications_off_outlined,
              judul: 'Belum Ada Notifikasi',
              pesan: 'Info reservasi, panggilan antrean, dan hasil pemeriksaan akan muncul di sini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final n = list[i];
              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: n.dibaca ? Colors.transparent : AppColors.splash,
                      width: 3,
                    ),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Kartu(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KotakIkon(_ikon(n.jenis), ukuran: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.judul, style: judul(15)),
                            const SizedBox(height: 2),
                            Text(
                              n.isi,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              waktuRelatif(n.createdAt),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: n.dibaca
                                    ? AppColors.muted
                                    : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Ikon lonceng dengan titik merah jumlah notifikasi belum dibaca.
class LoncengNotifikasi extends StatelessWidget {
  final String uid;
  final Color warna;
  const LoncengNotifikasi({
    super.key,
    required this.uid,
    this.warna = AppColors.text,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Notifikasi>>(
      stream: DbService.instance.notifikasiSaya(uid),
      builder: (context, s) {
        final belum = (s.data ?? const []).where((n) => !n.dibaca).length;
        return IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NotifikasiScreen(uid: uid)),
          ),
          icon: Badge(
            isLabelVisible: belum > 0,
            label: Text('$belum'),
            backgroundColor: const Color(0xFFEF4444),
            child: Icon(Icons.notifications_none, color: warna),
          ),
        );
      },
    );
  }
}

/// Menampilkan notifikasi lokal untuk pesan kotak masuk baru selama
/// aplikasi terbuka (mis. "Antrean Segera Dipanggil").
class PendengarNotifikasi extends StatefulWidget {
  final String uid;
  final Widget child;
  const PendengarNotifikasi({
    super.key,
    required this.uid,
    required this.child,
  });

  @override
  State<PendengarNotifikasi> createState() => _PendengarNotifikasiState();
}

class _PendengarNotifikasiState extends State<PendengarNotifikasi> {
  StreamSubscription<List<Notifikasi>>? _sub;
  Set<String>? _dikenal;

  @override
  void initState() {
    super.initState();
    _sub = DbService.instance.notifikasiSaya(widget.uid).listen((l) {
      final ids = {for (final n in l) n.id};
      if (_dikenal != null) {
        for (final n in l) {
          if (!_dikenal!.contains(n.id) && !n.dibaca) {
            NotificationService.instance.tampilkan(n.judul, n.isi);
          }
        }
      }
      _dikenal = ids;
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
