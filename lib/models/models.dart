import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

/// Peran pengguna aplikasi.
class Role {
  static const admin = 'admin';
  static const pasien = 'pasien';
  static const dokter = 'dokter';
}

/// Status antrean. Hanya boleh maju satu langkah:
/// terdaftar -> dipanggil -> selesai.
class StatusAntrean {
  static const terdaftar = 'terdaftar';
  static const dipanggil = 'dipanggil';
  static const selesai = 'selesai';

  /// Alur utama antrean. Status [dibatalkan] berada di luar alur ini.
  static const semua = [terdaftar, dipanggil, selesai];
  static const dibatalkan = 'dibatalkan';

  static String? berikutnya(String status) {
    final i = semua.indexOf(status);
    if (i < 0 || i >= semua.length - 1) return null;
    return semua[i + 1];
  }

  static String label(String status) => switch (status) {
    terdaftar => 'Terdaftar',
    dipanggil => 'Dipanggil',
    selesai => 'Selesai',
    dibatalkan => 'Dibatalkan',
    _ => status,
  };
}

const daftarHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const hariSingkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

final _tglPanjang = DateFormat('EEEE, d MMM yyyy', 'id_ID');
final _tglPendek = DateFormat('EEE, d MMM', 'id_ID');
String formatTanggalPanjang(String ymd) =>
    _tglPanjang.format(DateTime.parse(ymd));
String formatTanggalPendek(String ymd) =>
    _tglPendek.format(DateTime.parse(ymd));
String formatYmd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

class UserProfile {
  final String uid;
  final String nama;
  final String email;
  final String noHp;
  final String role;
  final String noRm;
  final String nik;
  final String jenisKelamin;
  final String tanggalLahir; // yyyy-MM-dd
  final String alamat;
  // Informasi kesehatan (16)
  final String golDarah;
  final String alergi;
  final String riwayatPenyakit;
  final String obatDikonsumsi;
  final String riwayatOperasi;
  // Kontak darurat (17)
  final String kontakNama;
  final String kontakHubungan;
  final String kontakHp;
  // Akun
  final bool aktif;
  final bool emailTerverifikasi;
  final bool punyaAkun;
  final String dokterId; // khusus role dokter
  final String username;
  final DateTime? createdAt;

  UserProfile({
    required this.uid,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.role,
    this.noRm = '',
    this.nik = '',
    this.jenisKelamin = '',
    this.tanggalLahir = '',
    this.alamat = '',
    this.golDarah = '',
    this.alergi = '',
    this.riwayatPenyakit = '',
    this.obatDikonsumsi = '',
    this.riwayatOperasi = '',
    this.kontakNama = '',
    this.kontakHubungan = '',
    this.kontakHp = '',
    this.aktif = true,
    this.emailTerverifikasi = true,
    this.punyaAkun = true,
    this.dokterId = '',
    this.username = '',
    this.createdAt,
  });

  bool get isAdmin => role == Role.admin;
  bool get isDokter => role == Role.dokter;
  bool get isPasien => role == Role.pasien;

  int? get umur {
    if (tanggalLahir.isEmpty) return null;
    final l = DateTime.tryParse(tanggalLahir);
    if (l == null) return null;
    final n = DateTime.now();
    var u = n.year - l.year;
    if (n.month < l.month || (n.month == l.month && n.day < l.day)) u--;
    return u;
  }

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return UserProfile(
      uid: d.id,
      nama: m['nama'] ?? '',
      email: m['email'] ?? '',
      noHp: m['noHp'] ?? '',
      role: m['role'] ?? Role.pasien,
      noRm: m['noRm'] ?? '',
      nik: m['nik'] ?? '',
      jenisKelamin: m['jenisKelamin'] ?? '',
      tanggalLahir: m['tanggalLahir'] ?? '',
      alamat: m['alamat'] ?? '',
      golDarah: m['golDarah'] ?? '',
      alergi: m['alergi'] ?? '',
      riwayatPenyakit: m['riwayatPenyakit'] ?? '',
      obatDikonsumsi: m['obatDikonsumsi'] ?? '',
      riwayatOperasi: m['riwayatOperasi'] ?? '',
      kontakNama: m['kontakNama'] ?? '',
      kontakHubungan: m['kontakHubungan'] ?? '',
      kontakHp: m['kontakHp'] ?? '',
      aktif: m['aktif'] ?? true,
      emailTerverifikasi: m['emailTerverifikasi'] ?? true,
      punyaAkun: m['punyaAkun'] ?? true,
      dokterId: m['dokterId'] ?? '',
      username: m['username'] ?? '',
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Anggota keluarga yang didaftarkan oleh akun pasien (35c).
class AnggotaKeluarga {
  final String id;
  final String nama;
  final String hubungan;
  final String jenisKelamin;
  final String tanggalLahir;
  final String noRm;

  AnggotaKeluarga({
    required this.id,
    required this.nama,
    required this.hubungan,
    required this.jenisKelamin,
    required this.tanggalLahir,
    required this.noRm,
  });

  int? get umur {
    final l = DateTime.tryParse(tanggalLahir);
    if (l == null) return null;
    final n = DateTime.now();
    var u = n.year - l.year;
    if (n.month < l.month || (n.month == l.month && n.day < l.day)) u--;
    return u;
  }

  factory AnggotaKeluarga.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return AnggotaKeluarga(
      id: d.id,
      nama: m['nama'] ?? '',
      hubungan: m['hubungan'] ?? '',
      jenisKelamin: m['jenisKelamin'] ?? '',
      tanggalLahir: m['tanggalLahir'] ?? '',
      noRm: m['noRm'] ?? '',
    );
  }
}

class Poli {
  final String id;
  final String nama;
  final String deskripsi;
  final String jamOperasional;
  final int urutan;
  final bool aktif;

  Poli({
    required this.id,
    required this.nama,
    this.deskripsi = '',
    this.jamOperasional = '',
    this.urutan = 99,
    this.aktif = true,
  });

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'deskripsi': deskripsi,
    'jamOperasional': jamOperasional,
    'urutan': urutan,
    'aktif': aktif,
  };

  factory Poli.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Poli(
      id: d.id,
      nama: m['nama'] ?? '',
      deskripsi: m['deskripsi'] ?? '',
      jamOperasional: m['jamOperasional'] ?? '',
      urutan: (m['urutan'] ?? 99) as int,
      aktif: m['aktif'] ?? true,
    );
  }
}

class Dokter {
  final String id;
  final String nama;
  final String spesialisasi;
  final String poliId;
  final String poliNama;
  final String noHp;
  final String tentang;
  final String sip;
  final bool aktif;
  final String uid; // akun login dokter (bila ada)
  final String email;
  final String username;

  Dokter({
    required this.id,
    required this.nama,
    required this.spesialisasi,
    required this.poliId,
    required this.poliNama,
    this.noHp = '',
    this.tentang = '',
    this.sip = '',
    this.aktif = true,
    this.uid = '',
    this.email = '',
    this.username = '',
  });

  String get inisial {
    final bersih = nama.replaceAll(
      RegExp(r'^(dr|drg)\.?\s*', caseSensitive: false),
      '',
    );
    return bersih.isEmpty ? '?' : bersih[0].toUpperCase();
  }

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'namaLower': nama.toLowerCase(),
    'spesialisasi': spesialisasi,
    'poliId': poliId,
    'poliNama': poliNama,
    'noHp': noHp,
    'tentang': tentang,
    'sip': sip,
    'aktif': aktif,
    'uid': uid,
    'email': email,
    'username': username,
  };

  factory Dokter.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Dokter(
      id: d.id,
      nama: m['nama'] ?? '',
      spesialisasi: m['spesialisasi'] ?? '',
      poliId: m['poliId'] ?? '',
      poliNama: m['poliNama'] ?? '',
      noHp: m['noHp'] ?? '',
      tentang: m['tentang'] ?? '',
      sip: m['sip'] ?? '',
      aktif: m['aktif'] ?? true,
      uid: m['uid'] ?? '',
      email: m['email'] ?? '',
      username: m['username'] ?? '',
    );
  }
}

/// Jadwal praktik satu dokter pada satu atau beberapa hari dalam seminggu.
class Jadwal {
  final String id;
  final String dokterId;
  final String dokterNama;
  final String poliId;
  final String poliNama;
  final List<String> hari; // mis. [Senin, Rabu, Kamis]
  final String jamMulai; // HH:mm
  final String jamSelesai; // HH:mm
  final int kuota; // per hari

  Jadwal({
    required this.id,
    required this.dokterId,
    required this.dokterNama,
    required this.poliId,
    required this.poliNama,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.kuota,
  });

  List<int> get weekdays =>
      [for (final h in hari) daftarHari.indexOf(h) + 1]
          .where((w) => w > 0)
          .toList()
        ..sort();
  String get hariSingkatText =>
      [for (final w in weekdays) hariSingkat[w - 1]].join(', ');
  String get jamText => '$jamMulai – $jamSelesai';

  DateTime _pada(DateTime tgl, String jam) {
    final p = jam.split(':');
    return DateTime(
      tgl.year,
      tgl.month,
      tgl.day,
      int.parse(p[0]),
      int.parse(p[1]),
    );
  }

  /// Tanggal praktik terdekat yang jam selesainya belum lewat.
  List<DateTime> tanggalBerikut({
    int jumlah = 4,
    Set<String> libur = const {},
  }) {
    final now = DateTime.now();
    final hasil = <DateTime>[];
    var d = DateTime(now.year, now.month, now.day);
    for (var i = 0; i < 28 && hasil.length < jumlah; i++) {
      if (weekdays.contains(d.weekday) &&
          !libur.contains(formatYmd(d)) &&
          _pada(d, jamSelesai).isAfter(now)) {
        hasil.add(d);
      }
      d = d.add(const Duration(days: 1));
    }
    return hasil;
  }

  Map<String, dynamic> toMap() => {
    'dokterId': dokterId,
    'dokterNama': dokterNama,
    'poliId': poliId,
    'poliNama': poliNama,
    'hari': hari,
    'jamMulai': jamMulai,
    'jamSelesai': jamSelesai,
    'kuota': kuota,
  };

  factory Jadwal.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final h = m['hari'];
    return Jadwal(
      id: d.id,
      dokterId: m['dokterId'] ?? '',
      dokterNama: m['dokterNama'] ?? '',
      poliId: m['poliId'] ?? '',
      poliNama: m['poliNama'] ?? '',
      hari: h is List ? h.cast<String>() : (h is String ? [h] : <String>[]),
      jamMulai: m['jamMulai'] ?? '08:00',
      jamSelesai: m['jamSelesai'] ?? '12:00',
      kuota: (m['kuota'] ?? 0) as int,
    );
  }
}

/// Transaksi antrean (reservasi) pasien.
class Antrean {
  final String id;
  final String kodeBooking;
  final String pasienId; // akun pemilik reservasi
  final String pasienNama; // nama pasien yang diperiksa (bisa anggota keluarga)
  final String noRm;
  final String keluargaId; // kosong bila untuk pemilik akun
  final String jadwalId;
  final String dokterId;
  final String dokterNama;
  final String poliNama;
  final String tanggal; // yyyy-MM-dd
  final String jamMulai;
  final String jamSelesai;
  final int nomor;
  final String keluhan;
  final String status;
  final bool dikonfirmasi; // divalidasi admin (48/49)
  final bool dilewati; // dilewati saat pemanggilan
  final String alasanBatal;
  final String dibatalkanOleh;
  final String pemeriksaanId;
  final bool diulas;
  final DateTime? createdAt;

  Antrean({
    required this.id,
    required this.kodeBooking,
    required this.pasienId,
    required this.pasienNama,
    required this.noRm,
    required this.jadwalId,
    required this.dokterId,
    required this.dokterNama,
    required this.poliNama,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.nomor,
    required this.keluhan,
    required this.status,
    this.keluargaId = '',
    this.dikonfirmasi = false,
    this.dilewati = false,
    this.alasanBatal = '',
    this.dibatalkanOleh = '',
    this.pemeriksaanId = '',
    this.diulas = false,
    this.createdAt,
  });

  String get kode => 'A-${nomor.toString().padLeft(2, '0')}';
  String get sesiId => '${jadwalId}_$tanggal';
  bool get aktif =>
      status == StatusAntrean.terdaftar || status == StatusAntrean.dipanggil;
  bool get batal => status == StatusAntrean.dibatalkan;
  bool get selesai => status == StatusAntrean.selesai;

  DateTime get waktuPraktik {
    final t = DateTime.parse(tanggal);
    final p = jamMulai.split(':');
    return DateTime(t.year, t.month, t.day, int.parse(p[0]), int.parse(p[1]));
  }

  /// Ubah jadwal / batal hanya boleh lebih dari 2 jam sebelum jam praktik.
  bool get bisaDiubah =>
      status == StatusAntrean.terdaftar &&
      waktuPraktik.difference(DateTime.now()) > const Duration(hours: 2);

  factory Antrean.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Antrean(
      id: d.id,
      kodeBooking: m['kodeBooking'] ?? '',
      pasienId: m['pasienId'] ?? '',
      pasienNama: m['pasienNama'] ?? '',
      noRm: m['noRm'] ?? '',
      keluargaId: m['keluargaId'] ?? '',
      jadwalId: m['jadwalId'] ?? '',
      dokterId: m['dokterId'] ?? '',
      dokterNama: m['dokterNama'] ?? '',
      poliNama: m['poliNama'] ?? '',
      tanggal: m['tanggal'] ?? '',
      jamMulai: m['jamMulai'] ?? '08:00',
      jamSelesai: m['jamSelesai'] ?? '',
      nomor: (m['nomor'] ?? 0) as int,
      keluhan: m['keluhan'] ?? '',
      status: m['status'] ?? StatusAntrean.terdaftar,
      dikonfirmasi: m['dikonfirmasi'] ?? false,
      dilewati: m['dilewati'] ?? false,
      alasanBatal: m['alasanBatal'] ?? '',
      dibatalkanOleh: m['dibatalkanOleh'] ?? '',
      pemeriksaanId: m['pemeriksaanId'] ?? '',
      diulas: m['diulas'] ?? false,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Info publik satu sesi praktik (jadwal + tanggal): jumlah terdaftar dan
/// nomor yang sedang dipanggil. Dibaca pasien untuk antrean real-time.
class InfoSesi {
  final int jumlah;
  final int dipanggil;
  const InfoSesi({this.jumlah = 0, this.dipanggil = 0});

  factory InfoSesi.fromMap(Map<String, dynamic>? m) => InfoSesi(
    jumlah: (m?['jumlah'] ?? 0) as int,
    dipanggil: (m?['dipanggil'] ?? 0) as int,
  );
}

/// Satu obat pada resep digital.
class ItemResep {
  final String nama;
  final String dosis;
  final String jumlah;
  final String aturan;
  const ItemResep({
    required this.nama,
    this.dosis = '',
    this.jumlah = '',
    this.aturan = '',
  });

  String get ringkas => [
    nama,
    if (dosis.isNotEmpty || jumlah.isNotEmpty)
      '(${[dosis, jumlah].where((e) => e.isNotEmpty).join(', ')})',
  ].join(' ');

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'dosis': dosis,
    'jumlah': jumlah,
    'aturan': aturan,
  };

  factory ItemResep.fromMap(Map<String, dynamic> m) => ItemResep(
    nama: m['nama'] ?? '',
    dosis: m['dosis'] ?? '',
    jumlah: m['jumlah'] ?? '',
    aturan: m['aturan'] ?? '',
  );
}

/// Rekam medis satu kunjungan (hasil pemeriksaan dokter, 61–70).
class Pemeriksaan {
  String id;
  String antreanId;
  String pasienId;
  String pasienNama;
  String noRm;
  String dokterId;
  String dokterNama;
  String poliNama;
  String tanggal;
  // 61 - Form pemeriksaan
  String keluhanUtama;
  String riwayatSekarang;
  String tekananDarah;
  String suhu;
  String beratBadan;
  String tinggiBadan;
  String catatanFisik;
  // 62 - Diagnosis
  String diagnosis;
  String kategoriDiagnosis;
  String catatanDiagnosis;
  // 63 - Tindakan
  List<String> tindakan;
  // 64 - Resep
  List<ItemResep> resep;
  // 65 - Surat keterangan sakit
  int lamaIstirahat;
  String keteranganSurat;
  // 66 - Rujukan
  String tujuanRujukan;
  String alasanRujukan;
  DateTime? createdAt;

  Pemeriksaan({
    this.id = '',
    required this.antreanId,
    required this.pasienId,
    required this.pasienNama,
    required this.noRm,
    required this.dokterId,
    required this.dokterNama,
    required this.poliNama,
    required this.tanggal,
    this.keluhanUtama = '',
    this.riwayatSekarang = '',
    this.tekananDarah = '',
    this.suhu = '',
    this.beratBadan = '',
    this.tinggiBadan = '',
    this.catatanFisik = '',
    this.diagnosis = '',
    this.kategoriDiagnosis = '',
    this.catatanDiagnosis = '',
    List<String>? tindakan,
    List<ItemResep>? resep,
    this.lamaIstirahat = 0,
    this.keteranganSurat = '',
    this.tujuanRujukan = '',
    this.alasanRujukan = '',
    this.createdAt,
  }) : tindakan = tindakan ?? [],
       resep = resep ?? [];

  bool get adaSurat => lamaIstirahat > 0;
  bool get adaRujukan => tujuanRujukan.isNotEmpty;
  String get tindakanText => tindakan.isEmpty ? '-' : tindakan.join(', ');
  String get resepText =>
      resep.isEmpty ? '-' : resep.map((r) => r.ringkas).join(', ');
  String get catatanPemeriksaan => [
    if (tekananDarah.isNotEmpty) 'TD: $tekananDarah',
    if (suhu.isNotEmpty) 'Suhu: $suhu°C',
    if (beratBadan.isNotEmpty) 'BB: $beratBadan kg',
    if (tinggiBadan.isNotEmpty) 'TB: $tinggiBadan cm',
  ].join(', ');

  Map<String, dynamic> toMap() => {
    'antreanId': antreanId,
    'pasienId': pasienId,
    'pasienNama': pasienNama,
    'noRm': noRm,
    'dokterId': dokterId,
    'dokterNama': dokterNama,
    'poliNama': poliNama,
    'tanggal': tanggal,
    'keluhanUtama': keluhanUtama,
    'riwayatSekarang': riwayatSekarang,
    'tekananDarah': tekananDarah,
    'suhu': suhu,
    'beratBadan': beratBadan,
    'tinggiBadan': tinggiBadan,
    'catatanFisik': catatanFisik,
    'diagnosis': diagnosis,
    'kategoriDiagnosis': kategoriDiagnosis,
    'catatanDiagnosis': catatanDiagnosis,
    'tindakan': tindakan,
    'resep': resep.map((r) => r.toMap()).toList(),
    'lamaIstirahat': lamaIstirahat,
    'keteranganSurat': keteranganSurat,
    'tujuanRujukan': tujuanRujukan,
    'alasanRujukan': alasanRujukan,
  };

  factory Pemeriksaan.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Pemeriksaan(
      id: d.id,
      antreanId: m['antreanId'] ?? '',
      pasienId: m['pasienId'] ?? '',
      pasienNama: m['pasienNama'] ?? '',
      noRm: m['noRm'] ?? '',
      dokterId: m['dokterId'] ?? '',
      dokterNama: m['dokterNama'] ?? '',
      poliNama: m['poliNama'] ?? '',
      tanggal: m['tanggal'] ?? '',
      keluhanUtama: m['keluhanUtama'] ?? '',
      riwayatSekarang: m['riwayatSekarang'] ?? '',
      tekananDarah: m['tekananDarah'] ?? '',
      suhu: m['suhu'] ?? '',
      beratBadan: m['beratBadan'] ?? '',
      tinggiBadan: m['tinggiBadan'] ?? '',
      catatanFisik: m['catatanFisik'] ?? '',
      diagnosis: m['diagnosis'] ?? '',
      kategoriDiagnosis: m['kategoriDiagnosis'] ?? '',
      catatanDiagnosis: m['catatanDiagnosis'] ?? '',
      tindakan: ((m['tindakan'] as List?) ?? []).cast<String>(),
      resep: ((m['resep'] as List?) ?? [])
          .map((e) => ItemResep.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      lamaIstirahat: (m['lamaIstirahat'] ?? 0) as int,
      keteranganSurat: m['keteranganSurat'] ?? '',
      tujuanRujukan: m['tujuanRujukan'] ?? '',
      alasanRujukan: m['alasanRujukan'] ?? '',
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Ulasan & rating pasien untuk satu kunjungan (35b, 52). Id = id antrean.
class Ulasan {
  final String id;
  final String pasienId;
  final String pasienNama;
  final String dokterId;
  final String dokterNama;
  final String poliNama;
  final String tanggal;
  final int bintang;
  final String komentar;
  final String balasan;
  final DateTime? createdAt;

  Ulasan({
    required this.id,
    required this.pasienId,
    required this.pasienNama,
    required this.dokterId,
    required this.dokterNama,
    required this.poliNama,
    required this.tanggal,
    required this.bintang,
    required this.komentar,
    this.balasan = '',
    this.createdAt,
  });

  factory Ulasan.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Ulasan(
      id: d.id,
      pasienId: m['pasienId'] ?? '',
      pasienNama: m['pasienNama'] ?? '',
      dokterId: m['dokterId'] ?? '',
      dokterNama: m['dokterNama'] ?? '',
      poliNama: m['poliNama'] ?? '',
      tanggal: m['tanggal'] ?? '',
      bintang: (m['bintang'] ?? 0) as int,
      komentar: m['komentar'] ?? '',
      balasan: m['balasan'] ?? '',
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Rata-rata rating dari daftar ulasan.
(double, int) ringkasRating(Iterable<Ulasan> l) {
  if (l.isEmpty) return (0, 0);
  final total = l.fold<int>(0, (a, u) => a + u.bintang);
  return (total / l.length, l.length);
}

/// Keluhan / masukan pasien untuk klinik (53).
class Keluhan {
  static const diproses = 'diproses';
  static const selesai = 'selesai';

  final String id;
  final String pasienId;
  final String pasienNama;
  final String isi;
  final String status;
  final String tanggapan;
  final DateTime? createdAt;

  Keluhan({
    required this.id,
    required this.pasienId,
    required this.pasienNama,
    required this.isi,
    required this.status,
    this.tanggapan = '',
    this.createdAt,
  });

  factory Keluhan.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Keluhan(
      id: d.id,
      pasienId: m['pasienId'] ?? '',
      pasienNama: m['pasienNama'] ?? '',
      isi: m['isi'] ?? '',
      status: m['status'] ?? diproses,
      tanggapan: m['tanggapan'] ?? '',
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Kotak masuk notifikasi pengguna (31).
class Notifikasi {
  static const antrean = 'antrean';
  static const reservasi = 'reservasi';
  static const hasil = 'hasil';
  static const umum = 'umum';

  final String id;
  final String userId;
  final String judul;
  final String isi;
  final String jenis;
  final String refId;
  final bool dibaca;
  final DateTime? createdAt;

  Notifikasi({
    required this.id,
    required this.userId,
    required this.judul,
    required this.isi,
    required this.jenis,
    this.refId = '',
    this.dibaca = false,
    this.createdAt,
  });

  factory Notifikasi.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Notifikasi(
      id: d.id,
      userId: m['userId'] ?? '',
      judul: m['judul'] ?? '',
      isi: m['isi'] ?? '',
      jenis: m['jenis'] ?? umum,
      refId: m['refId'] ?? '',
      dibaca: m['dibaca'] ?? false,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Hari libur klinik (tidak bisa direservasi). Id = yyyy-MM-dd.
class Libur {
  final String tanggal;
  final String keterangan;
  Libur(this.tanggal, this.keterangan);

  factory Libur.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) =>
      Libur(d.id, d.data()?['keterangan'] ?? 'Klinik Tutup');
}

/// Teks "x menit lalu" untuk notifikasi.
String waktuRelatif(DateTime? t) {
  if (t == null) return 'Baru saja';
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Baru saja';
  if (d.inMinutes < 60) return '${d.inMinutes} menit lalu';
  if (d.inHours < 24) return '${d.inHours} jam lalu';
  if (d.inDays < 7) return '${d.inDays} hari lalu';
  return DateFormat('d MMM yyyy', 'id_ID').format(t);
}
