import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/db_service.dart';
import 'ui.dart';

/// Data master klinik yang sering dipakai bersama.
class Katalog {
  final List<Poli> poli;
  final List<Dokter> dokter;
  final List<Jadwal> jadwal;
  final List<Libur> libur;
  const Katalog(this.poli, this.dokter, this.jadwal, [this.libur = const []]);

  Set<String> get tanggalLibur => {for (final l in libur) l.tanggal};

  List<Dokter> dokterDiPoli(String poliId) =>
      dokter.where((d) => d.poliId == poliId).toList();
  List<Jadwal> jadwalDokter(String dokterId) =>
      jadwal.where((j) => j.dokterId == dokterId).toList();
  Dokter? dokterById(String id) => dokter.where((d) => d.id == id).firstOrNull;
  Poli? poliById(String id) => poli.where((p) => p.id == id).firstOrNull;
}

/// Mendengarkan poli, dokter, dan jadwal sekaligus lalu membangun UI.
///
/// Secara bawaan hanya poli & dokter yang aktif (untuk pasien/tamu).
/// Admin memakai [semua] = true.
class DataKlinik extends StatefulWidget {
  final Widget Function(BuildContext context, Katalog k) builder;
  final bool semua;
  const DataKlinik({super.key, required this.builder, this.semua = false});

  @override
  State<DataKlinik> createState() => _DataKlinikState();
}

class _DataKlinikState extends State<DataKlinik> {
  List<Poli>? _poli;
  List<Dokter>? _dokter;
  List<Jadwal>? _jadwal;
  List<Libur> _libur = const [];
  Object? _error;
  final _subs = <StreamSubscription>[];

  @override
  void initState() {
    super.initState();
    final db = DbService.instance;
    void err(Object e) => setState(() => _error = e);
    _subs
      ..add(
        db.poliStream().listen((v) => setState(() => _poli = v), onError: err),
      )
      ..add(
        db.dokterStream().listen(
          (v) => setState(() => _dokter = v),
          onError: err,
        ),
      )
      ..add(
        db.jadwalStream().listen(
          (v) => setState(() => _jadwal = v),
          onError: err,
        ),
      )
      ..add(
        db.liburStream().listen(
          (v) => setState(() => _libur = v),
          onError: (_) {},
        ),
      );
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return GagalMemuat(_error!);
    if (_poli == null || _dokter == null || _jadwal == null) {
      return const Memuat();
    }
    if (widget.semua) {
      return widget.builder(
        context,
        Katalog(_poli!, _dokter!, _jadwal!, _libur),
      );
    }
    final poli = _poli!.where((p) => p.aktif).toList();
    final idPoli = {for (final p in poli) p.id};
    final dokter = _dokter!
        .where((d) => d.aktif && idPoli.contains(d.poliId))
        .toList();
    final idDokter = {for (final d in dokter) d.id};
    final jadwal = _jadwal!
        .where((j) => idDokter.contains(j.dokterId))
        .toList();
    return widget.builder(context, Katalog(poli, dokter, jadwal, _libur));
  }
}
