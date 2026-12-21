import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';

/// Notifikasi lokal pengingat jadwal periksa (fitur perangkat).
/// Pengingat dijadwalkan di perangkat, tanpa server.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _siap = false;

  static const _kunciAktif = 'pengingat_aktif';
  static const _kunciMenit = 'pengingat_menit';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'pengingat_jadwal',
      'Pengingat Jadwal',
      channelDescription: 'Pengingat jadwal periksa di klinik',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (kIsWeb || _siap) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _siap = true;
  }

  Future<void> mintaIzin() async {
    if (kIsWeb) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Izin notifikasi gagal diminta: $e');
    }
  }

  Future<bool> get aktif async =>
      (await SharedPreferences.getInstance()).getBool(_kunciAktif) ?? true;
  Future<int> get menitSebelum async =>
      (await SharedPreferences.getInstance()).getInt(_kunciMenit) ?? 60;

  Future<void> simpanPengaturan({
    required bool aktif,
    required int menit,
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kunciAktif, aktif);
    await p.setInt(_kunciMenit, menit);
  }

  int _id(String antreanId) => antreanId.hashCode & 0x7fffffff;

  /// Konfirmasi langsung + pengingat sebelum jam praktik.
  Future<void> jadwalkanPengingat(Antrean a) async {
    if (kIsWeb) return;
    await init();
    await _plugin.show(
      id: _id(a.id) ^ 1,
      title: 'Reservasi Dikonfirmasi',
      body:
          'Antrean ${a.kode} • ${a.poliNama} dengan ${a.dokterNama}, '
          '${formatTanggalPendek(a.tanggal)} pukul ${a.jamMulai} WIB.',
      notificationDetails: _details,
    );
    if (!await aktif) return;
    final menit = await menitSebelum;
    final waktu = a.waktuPraktik.subtract(Duration(minutes: menit));
    if (!waktu.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: _id(a.id),
      title: 'Pengingat Jadwal Periksa',
      body:
          '${a.poliNama} dengan ${a.dokterNama} pukul ${a.jamMulai} WIB. '
          'Nomor antrean Anda ${a.kode}.',
      scheduledDate: tz.TZDateTime.from(waktu, tz.local),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Notifikasi uji coba dari halaman pengaturan.
  Future<void> tesNotifikasi() async {
    if (kIsWeb) return;
    await init();
    await mintaIzin();
    await _plugin.show(
      id: 1,
      title: 'Notifikasi aktif',
      body: 'Pengingat jadwal periksa akan muncul seperti ini.',
      notificationDetails: _details,
    );
  }

  /// Notifikasi langsung, mis. dari kotak masuk (antrean dipanggil, hasil
  /// pemeriksaan tersedia) saat aplikasi sedang terbuka.
  Future<void> tampilkan(String judul, String isi, {int? id}) async {
    if (kIsWeb) return;
    await init();
    await _plugin.show(
      id: id ?? (judul.hashCode ^ isi.hashCode) & 0x7fffffff,
      title: judul,
      body: isi,
      notificationDetails: _details,
    );
  }

  /// Membatalkan pengingat satu reservasi (saat dibatalkan / diubah).
  Future<void> batalkanPengingat(String antreanId) async {
    if (kIsWeb) return;
    await _plugin.cancel(id: _id(antreanId));
  }

  Future<void> batalkanSemua() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }
}
