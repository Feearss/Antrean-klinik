import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';
import 'auth_service.dart';

/// Semua akses data Firestore.
///
/// Koleksi:
///  - users/{uid}                 profil + role (admin/dokter/pasien)
///  - users/{uid}/keluarga/{id}   anggota keluarga pasien
///  - usernames/{username}        username login staf → email
///  - poli/{id}                   data referensi poli
///  - dokter/{id}                 master dokter
///  - jadwal/{id}                 master jadwal praktik
///  - libur/{yyyy-MM-dd}          hari libur klinik
///  - antrean/{id}                transaksi antrean/reservasi
///  - sesi/{jadwalId_tanggal}     jumlah terdaftar + nomor yang dipanggil
///  - pemeriksaan/{id}            rekam medis kunjungan
///  - ulasan/{antreanId}          rating & ulasan
///  - keluhan/{id}                keluhan pasien
///  - notifikasi/{id}             kotak masuk notifikasi pengguna
///  - otp/{uid}                   kode OTP email (hash)
///  - counter/{id}                penghitung nomor RM & kode booking
class DbService {
  DbService._();
  static final instance = DbService._();

  /// Bisa diganti untuk pengujian.
  FirebaseFirestore? firestoreOverride;
  FirebaseFirestore get _db => firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _poli => _db.collection('poli');
  CollectionReference<Map<String, dynamic>> get _dokter =>
      _db.collection('dokter');
  CollectionReference<Map<String, dynamic>> get _jadwal =>
      _db.collection('jadwal');
  CollectionReference<Map<String, dynamic>> get _libur =>
      _db.collection('libur');
  CollectionReference<Map<String, dynamic>> get _antrean =>
      _db.collection('antrean');
  CollectionReference<Map<String, dynamic>> get _sesi => _db.collection('sesi');
  CollectionReference<Map<String, dynamic>> get _periksa =>
      _db.collection('pemeriksaan');
  CollectionReference<Map<String, dynamic>> get _ulasan =>
      _db.collection('ulasan');
  CollectionReference<Map<String, dynamic>> get _keluhan =>
      _db.collection('keluhan');
  CollectionReference<Map<String, dynamic>> get _notif =>
      _db.collection('notifikasi');
  CollectionReference<Map<String, dynamic>> get _usernames =>
      _db.collection('usernames');

  /// Menambahkan notifikasi kotak masuk ke batch.
  void _kirimNotif(
    WriteBatch b,
    String userId,
    String judul,
    String isi, {
    String jenis = Notifikasi.umum,
    String refId = '',
  }) {
    if (userId.isEmpty) return;
    b.set(_notif.doc(), {
      'userId': userId,
      'judul': judul,
      'isi': isi,
      'jenis': jenis,
      'refId': refId,
      'dibaca': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------- Poli ----------------

  Stream<List<Poli>> poliStream() => _poli.snapshots().map(
    (s) => s.docs.map(Poli.fromDoc).toList()
      ..sort((a, b) {
        final c = a.urutan.compareTo(b.urutan);
        return c != 0
            ? c
            : a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
      }),
  );

  Future<void> simpanPoli(Poli p) =>
      p.id.isEmpty ? _poli.add(p.toMap()) : _poli.doc(p.id).update(p.toMap());

  Future<void> hapusPoli(String id) async {
    final d = await _dokter.where('poliId', isEqualTo: id).limit(1).get();
    if (d.docs.isNotEmpty) {
      throw Exception(
        'Poli masih dipakai oleh dokter. Pindahkan dokternya terlebih dahulu.',
      );
    }
    await _poli.doc(id).delete();
  }

  /// Mengisi data poli awal bila koleksi masih kosong.
  Future<void> seedPoliBilaKosong() async {
    final ada = await _poli.limit(1).get();
    if (ada.docs.isNotEmpty) return;
    final batch = _db.batch();
    const jam = 'Senin – Sabtu, 08:00 – 20:00 WIB';
    const data = {
      'umum': (
        'Poli Umum',
        'Pemeriksaan medis umum, demam, flu, dan konsultasi penyakit dalam.',
      ),
      'gigi': (
        'Poli Gigi & Mulut',
        'Perawatan gigi, tambal, scaling karang gigi, dan pencabutan.',
      ),
      'fisioterapi': (
        'Fisioterapi',
        'Terapi pemulihan cedera otot, nyeri sendi, dan rehabilitasi fisik.',
      ),
      'anak': (
        'Poli Anak',
        'Imunisasi, pemantauan tumbuh kembang, dan kesehatan anak.',
      ),
    };
    var urutan = 1;
    data.forEach((id, v) {
      batch.set(_poli.doc(id), {
        'nama': v.$1,
        'deskripsi': v.$2,
        'jamOperasional': jam,
        'urutan': urutan++,
        'aktif': true,
      });
    });
    await batch.commit();
  }

  // ---------------- Dokter ----------------

  Stream<List<Dokter>> dokterStream() => _dokter
      .orderBy('namaLower')
      .snapshots()
      .map((s) => s.docs.map(Dokter.fromDoc).toList());

  Stream<Dokter?> dokterById(String id) => _dokter
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Dokter.fromDoc(d) : null);

  /// Menyimpan dokter. Untuk dokter baru dengan [password], akun login
  /// dokter ikut dibuat (email + username) dan dihubungkan ke data dokter.
  Future<void> simpanDokter(Dokter d, {String? password}) async {
    final username = d.username.trim().toLowerCase();
    final lama = d.id.isEmpty
        ? null
        : Dokter.fromDoc(await _dokter.doc(d.id).get());
    if (username.isNotEmpty &&
        username != lama?.username &&
        !await AuthService.instance.usernameTersedia(username)) {
      throw Exception('Username "$username" sudah dipakai.');
    }

    var uid = lama?.uid ?? '';
    if (uid.isEmpty && password != null && password.isNotEmpty) {
      uid = await AuthService.instance.buatAkunLogin(d.email, password);
    }

    final ref = d.id.isEmpty ? _dokter.doc() : _dokter.doc(d.id);
    final data = Dokter(
      id: ref.id,
      nama: d.nama,
      spesialisasi: d.spesialisasi,
      poliId: d.poliId,
      poliNama: d.poliNama,
      noHp: d.noHp,
      tentang: d.tentang,
      sip: d.sip,
      aktif: d.aktif,
      uid: uid,
      email: d.email.trim(),
      username: username,
    ).toMap();

    final b = _db.batch();
    b.set(ref, data, SetOptions(merge: true));
    if (uid.isNotEmpty) {
      b.set(_users.doc(uid), {
        'nama': d.nama,
        'email': d.email.trim(),
        'noHp': d.noHp,
        'role': Role.dokter,
        'dokterId': ref.id,
        'username': username,
        'aktif': d.aktif,
        if (lama == null || lama.uid.isEmpty)
          'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (lama != null &&
          lama.username.isNotEmpty &&
          lama.username != username) {
        b.delete(_usernames.doc(lama.username));
      }
      if (username.isNotEmpty) {
        b.set(_usernames.doc(username), {'email': d.email.trim(), 'uid': uid});
      }
    }
    // Perbarui salinan nama dokter / poli pada jadwal terkait.
    if (lama != null) {
      final js = await _jadwal.where('dokterId', isEqualTo: d.id).get();
      for (final j in js.docs) {
        b.update(j.reference, {
          'dokterNama': d.nama,
          'poliId': d.poliId,
          'poliNama': d.poliNama,
        });
      }
    }
    await b.commit();
  }

  Future<void> hapusDokter(Dokter d) async {
    final js = await _jadwal.where('dokterId', isEqualTo: d.id).limit(1).get();
    if (js.docs.isNotEmpty) {
      throw Exception(
        'Dokter masih memiliki jadwal praktik. Hapus jadwalnya terlebih dahulu.',
      );
    }
    final b = _db.batch();
    b.delete(_dokter.doc(d.id));
    if (d.uid.isNotEmpty) b.update(_users.doc(d.uid), {'aktif': false});
    if (d.username.isNotEmpty) b.delete(_usernames.doc(d.username));
    await b.commit();
  }

  // ---------------- Jadwal & libur ----------------

  Stream<List<Jadwal>> jadwalStream() => _jadwal.snapshots().map((s) {
    final list = s.docs.map(Jadwal.fromDoc).toList();
    list.sort((a, b) {
      final c = a.dokterNama.toLowerCase().compareTo(
        b.dokterNama.toLowerCase(),
      );
      return c != 0 ? c : a.jamMulai.compareTo(b.jamMulai);
    });
    return list;
  });

  Future<void> simpanJadwal(Jadwal j) => j.id.isEmpty
      ? _jadwal.add(j.toMap())
      : _jadwal.doc(j.id).update(j.toMap());

  Future<void> hapusJadwal(String id) => _jadwal.doc(id).delete();

  Stream<List<Libur>> liburStream() => _libur.snapshots().map(
    (s) =>
        s.docs.map(Libur.fromDoc).toList()
          ..sort((a, b) => a.tanggal.compareTo(b.tanggal)),
  );

  Future<void> simpanLibur(DateTime t, String ket) =>
      _libur.doc(formatYmd(t)).set({'keterangan': ket.trim()});

  Future<void> hapusLibur(String tanggal) => _libur.doc(tanggal).delete();

  // ---------------- Sesi (jadwal + tanggal) ----------------

  Stream<InfoSesi> sesiStream(String sesiId) =>
      _sesi.doc(sesiId).snapshots().map((d) => InfoSesi.fromMap(d.data()));

  Future<InfoSesi> sesi(String jadwalId, DateTime tanggal) async {
    final d = await _sesi.doc('${jadwalId}_${formatYmd(tanggal)}').get();
    return InfoSesi.fromMap(d.data());
  }

  // ---------------- Antrean ----------------

  Stream<Antrean?> antreanStream(String id) => _antrean
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Antrean.fromDoc(d) : null);

  /// Antrean milik akun pasien (terbaru di atas).
  Stream<List<Antrean>> antreanPasien(String uid) => _antrean
      .where('pasienId', isEqualTo: uid)
      .snapshots()
      .map((s) => _urutkan(s.docs.map(Antrean.fromDoc).toList()));

  /// Antrean untuk seorang dokter.
  Stream<List<Antrean>> antreanDokter(String dokterId) => _antrean
      .where('dokterId', isEqualTo: dokterId)
      .snapshots()
      .map((s) => _urutkan(s.docs.map(Antrean.fromDoc).toList()));

  /// Semua antrean (khusus admin).
  Stream<List<Antrean>> semuaAntrean() => _antrean.snapshots().map(
    (s) => _urutkan(s.docs.map(Antrean.fromDoc).toList()),
  );

  List<Antrean> _urutkan(List<Antrean> l) => l
    ..sort((a, b) {
      final c = b.tanggal.compareTo(a.tanggal);
      if (c != 0) return c;
      final j = a.jamMulai.compareTo(b.jamMulai);
      return j != 0 ? j : a.nomor.compareTo(b.nomor);
    });

  Future<void> _cekDobel(
    String pasienId,
    String keluargaId,
    String jadwalId,
    String tgl, {
    String? kecualiId,
  }) async {
    final dobel = await _antrean
        .where('pasienId', isEqualTo: pasienId)
        .where('jadwalId', isEqualTo: jadwalId)
        .where('tanggal', isEqualTo: tgl)
        .get();
    if (dobel.docs.any(
      (d) =>
          d.id != kecualiId &&
          (d.data()['keluargaId'] ?? '') == keluargaId &&
          (d.data()['status'] == StatusAntrean.terdaftar ||
              d.data()['status'] == StatusAntrean.dipanggil),
    )) {
      throw Exception(
        'Sudah ada reservasi aktif di jadwal ini pada tanggal tersebut.',
      );
    }
  }

  /// Ambil nomor baru pada sesi (jadwal + tanggal) di dalam transaksi.
  Future<int> _ambilNomor(Transaction tx, Jadwal jadwal, String tgl) async {
    final sesiRef = _sesi.doc('${jadwal.id}_$tgl');
    final s = await tx.get(sesiRef);
    final jumlah = (s.data()?['jumlah'] ?? 0) as int;
    if (jadwal.kuota > 0 && jumlah >= jadwal.kuota) {
      throw Exception(
        'Kuota jadwal ini sudah penuh. Silakan pilih jadwal lain.',
      );
    }
    if (s.exists) {
      tx.update(sesiRef, {'jumlah': jumlah + 1});
    } else {
      tx.set(sesiRef, {'jumlah': 1, 'dipanggil': 0});
    }
    return jumlah + 1;
  }

  /// Membuat reservasi: nomor antrean urut per jadwal per tanggal, dan
  /// kode booking urut per bulan (MNC-yyMM-nnnn). Bisa untuk anggota keluarga.
  Future<Antrean> buatAntrean({
    required UserProfile pasien,
    required Jadwal jadwal,
    required DateTime tanggal,
    required String keluhan,
    AnggotaKeluarga? keluarga,
  }) async {
    final tgl = formatYmd(tanggal);
    final libur = await _libur.doc(tgl).get();
    if (libur.exists) throw Exception('Klinik libur pada tanggal tersebut.');
    await _cekDobel(pasien.uid, keluarga?.id ?? '', jadwal.id, tgl);

    final bulan = DateFormat('yyMM').format(tanggal);
    final bookingRef = _db.collection('counter').doc('booking_$bulan');
    final ref = _antrean.doc();

    late Map<String, dynamic> data;
    await _db.runTransaction((tx) async {
      final b = await tx.get(bookingRef);
      final nomor = await _ambilNomor(tx, jadwal, tgl);
      final urutBooking = ((b.data()?['nilai'] ?? 0) as int) + 1;
      tx.set(bookingRef, {'nilai': urutBooking});
      data = {
        'kodeBooking': 'MNC-$bulan-${urutBooking.toString().padLeft(4, '0')}',
        'pasienId': pasien.uid,
        'pasienNama': keluarga?.nama ?? pasien.nama,
        'noRm': keluarga?.noRm ?? pasien.noRm,
        'keluargaId': keluarga?.id ?? '',
        'jadwalId': jadwal.id,
        'dokterId': jadwal.dokterId,
        'dokterNama': jadwal.dokterNama,
        'poliNama': jadwal.poliNama,
        'tanggal': tgl,
        'jamMulai': jadwal.jamMulai,
        'jamSelesai': jadwal.jamSelesai,
        'nomor': nomor,
        'keluhan': keluhan.trim(),
        'status': StatusAntrean.terdaftar,
        'dikonfirmasi': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      tx.set(ref, data);
    });

    return Antrean(
      id: ref.id,
      kodeBooking: data['kodeBooking'],
      pasienId: pasien.uid,
      pasienNama: data['pasienNama'],
      noRm: data['noRm'],
      keluargaId: data['keluargaId'],
      jadwalId: jadwal.id,
      dokterId: jadwal.dokterId,
      dokterNama: jadwal.dokterNama,
      poliNama: jadwal.poliNama,
      tanggal: tgl,
      jamMulai: jadwal.jamMulai,
      jamSelesai: jadwal.jamSelesai,
      nomor: data['nomor'],
      keluhan: keluhan.trim(),
      status: StatusAntrean.terdaftar,
    );
  }

  /// 27 - Ubah jadwal (pasien): pindah ke jadwal/tanggal lain dokter yang sama.
  Future<Antrean> ubahJadwal(Antrean a, Jadwal jadwal, DateTime tanggal) async {
    if (!a.bisaDiubah) {
      throw Exception(
        'Jadwal tidak dapat diubah kurang dari 2 jam sebelum praktik.',
      );
    }
    final tgl = formatYmd(tanggal);
    if (jadwal.id == a.jadwalId && tgl == a.tanggal) {
      throw Exception('Pilih jadwal yang berbeda dari jadwal saat ini.');
    }
    final libur = await _libur.doc(tgl).get();
    if (libur.exists) throw Exception('Klinik libur pada tanggal tersebut.');
    await _cekDobel(a.pasienId, a.keluargaId, jadwal.id, tgl, kecualiId: a.id);
    late int nomor;
    await _db.runTransaction((tx) async {
      final snap = await tx.get(_antrean.doc(a.id));
      if (snap.data()?['status'] != StatusAntrean.terdaftar) {
        throw Exception('Reservasi ini sudah diproses dan tidak dapat diubah.');
      }
      nomor = await _ambilNomor(tx, jadwal, tgl);
      tx.update(_antrean.doc(a.id), {
        'jadwalId': jadwal.id,
        'tanggal': tgl,
        'jamMulai': jadwal.jamMulai,
        'jamSelesai': jadwal.jamSelesai,
        'nomor': nomor,
        'dikonfirmasi': false,
        'dilewati': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    return Antrean.fromDoc(await _antrean.doc(a.id).get());
  }

  /// 28 - Batalkan janji (pasien, minimal 2 jam sebelumnya) atau admin (manual).
  Future<void> batalkan(
    Antrean a,
    String alasan, {
    required bool olehAdmin,
  }) async {
    if (!olehAdmin && !a.bisaDiubah) {
      throw Exception(
        'Reservasi tidak dapat dibatalkan kurang dari 2 jam sebelum praktik.',
      );
    }
    if (a.status != StatusAntrean.terdaftar) {
      throw Exception(
        'Hanya reservasi yang belum dipanggil yang dapat dibatalkan.',
      );
    }
    final b = _db.batch();
    b.update(_antrean.doc(a.id), {
      'status': StatusAntrean.dibatalkan,
      'alasanBatal': alasan,
      'dibatalkanOleh': olehAdmin ? 'admin' : 'pasien',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (olehAdmin) {
      _kirimNotif(
        b,
        a.pasienId,
        'Reservasi Dibatalkan',
        'Reservasi ${a.kodeBooking} dengan ${a.dokterNama} dibatalkan oleh klinik. Alasan: $alasan',
        jenis: Notifikasi.reservasi,
        refId: a.id,
      );
    }
    await b.commit();
  }

  /// 49 - Admin memvalidasi reservasi dan menerbitkan antrean.
  Future<void> konfirmasiReservasi(Antrean a) async {
    final b = _db.batch();
    b.update(_antrean.doc(a.id), {
      'dikonfirmasi': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _kirimNotif(
      b,
      a.pasienId,
      'Reservasi Dikonfirmasi',
      'Jadwal dengan ${a.dokterNama} ${formatTanggalPendek(a.tanggal)} pukul ${a.jamMulai} WIB '
          'telah dikonfirmasi. Nomor antrean ${a.kode}.',
      jenis: Notifikasi.reservasi,
      refId: a.id,
    );
    await b.commit();
  }

  /// Memajukan status satu langkah (admin atau dokter pemilik antrean).
  /// Saat dipanggil, nomor yang dipanggil pada sesi ikut diperbarui.
  Future<void> majukanStatus(Antrean a) async {
    final next = StatusAntrean.berikutnya(a.status);
    if (next == null) throw Exception('Antrean sudah selesai.');
    final ref = _antrean.doc(a.id);
    final sesiRef = _sesi.doc(a.sesiId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final sesi = await tx.get(sesiRef);
      if (snap.data()?['status'] != a.status) {
        throw Exception('Status antrean sudah berubah. Muat ulang data.');
      }
      tx.update(ref, {
        'status': next,
        if (next == StatusAntrean.dipanggil) 'dilewati': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (next == StatusAntrean.dipanggil) {
        if (sesi.exists) {
          tx.update(sesiRef, {'dipanggil': a.nomor});
        } else {
          tx.set(sesiRef, {'jumlah': a.nomor, 'dipanggil': a.nomor});
        }
      }
    });
    if (next == StatusAntrean.dipanggil) await _notifDipanggil(a);
  }

  Future<void> _notifDipanggil(Antrean a) async {
    final b = _db.batch();
    _kirimNotif(
      b,
      a.pasienId,
      'Antrean Segera Dipanggil',
      'Nomor antrean ${a.kode} (${a.poliNama}) bersiap menuju ruang periksa.',
      jenis: Notifikasi.antrean,
      refId: a.id,
    );
    await b.commit();
  }

  /// 50 - Panggil ulang pasien yang sudah dipanggil.
  Future<void> panggilUlang(Antrean a) async {
    await _sesi.doc(a.sesiId).update({'dipanggil': a.nomor});
    await _notifDipanggil(a);
  }

  /// 50 - Lewati pasien yang belum hadir (tetap terdaftar, bisa dipanggil lagi).
  Future<void> lewati(Antrean a) => _antrean.doc(a.id).update({
    'dilewati': true,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  // ---------------- Pemeriksaan (rekam medis) ----------------

  /// 67 - Dokter menyelesaikan pemeriksaan: simpan rekam medis, antrean
  /// menjadi selesai, dan pasien mendapat notifikasi hasil.
  Future<String> simpanPemeriksaan(Pemeriksaan p, Antrean a) async {
    final ref = _periksa.doc();
    final b = _db.batch();
    b.set(ref, {...p.toMap(), 'createdAt': FieldValue.serverTimestamp()});
    b.update(_antrean.doc(a.id), {
      'status': StatusAntrean.selesai,
      'pemeriksaanId': ref.id,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _kirimNotif(
      b,
      a.pasienId,
      'Hasil Pemeriksaan Tersedia',
      'Rekam medis & resep digital kunjungan ${a.poliNama} ${formatTanggalPendek(a.tanggal)} siap diunduh.',
      jenis: Notifikasi.hasil,
      refId: ref.id,
    );
    await b.commit();
    return ref.id;
  }

  Stream<Pemeriksaan?> pemeriksaanById(String id) => _periksa
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Pemeriksaan.fromDoc(d) : null);

  Stream<List<Pemeriksaan>> _listPeriksa(Query<Map<String, dynamic>> q) =>
      q.snapshots().map(
        (s) =>
            s.docs.map(Pemeriksaan.fromDoc).toList()
              ..sort((a, b) => b.tanggal.compareTo(a.tanggal)),
      );

  Stream<List<Pemeriksaan>> pemeriksaanPasien(String uid) =>
      _listPeriksa(_periksa.where('pasienId', isEqualTo: uid));
  Stream<List<Pemeriksaan>> pemeriksaanNoRm(String noRm) =>
      _listPeriksa(_periksa.where('noRm', isEqualTo: noRm));
  Stream<List<Pemeriksaan>> pemeriksaanDokter(String dokterId) =>
      _listPeriksa(_periksa.where('dokterId', isEqualTo: dokterId));

  // ---------------- Ulasan ----------------

  Future<void> kirimUlasan(
    Antrean a,
    UserProfile p,
    int bintang,
    String komentar,
  ) async {
    final b = _db.batch();
    b.set(_ulasan.doc(a.id), {
      'pasienId': p.uid,
      'pasienNama': p.nama,
      'dokterId': a.dokterId,
      'dokterNama': a.dokterNama,
      'poliNama': a.poliNama,
      'tanggal': a.tanggal,
      'bintang': bintang,
      'komentar': komentar.trim(),
      'balasan': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
    b.update(_antrean.doc(a.id), {'diulas': true});
    await b.commit();
  }

  Stream<List<Ulasan>> _listUlasan(Query<Map<String, dynamic>> q) =>
      q.snapshots().map(
        (s) => s.docs.map(Ulasan.fromDoc).toList()
          ..sort(
            (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
              a.createdAt ?? DateTime.now(),
            ),
          ),
      );

  Stream<List<Ulasan>> semuaUlasan() => _listUlasan(_ulasan);
  Stream<List<Ulasan>> ulasanDokter(String dokterId) =>
      _listUlasan(_ulasan.where('dokterId', isEqualTo: dokterId));

  Future<void> balasUlasan(Ulasan u, String balasan) async {
    final b = _db.batch();
    b.update(_ulasan.doc(u.id), {'balasan': balasan.trim()});
    _kirimNotif(
      b,
      u.pasienId,
      'Ulasan Anda Dibalas',
      'Klinik membalas ulasan Anda untuk ${u.dokterNama}: "${balasan.trim()}"',
    );
    await b.commit();
  }

  // ---------------- Keluhan ----------------

  Future<void> kirimKeluhan(UserProfile p, String isi) => _keluhan.add({
    'pasienId': p.uid,
    'pasienNama': p.nama,
    'isi': isi.trim(),
    'status': Keluhan.diproses,
    'tanggapan': '',
    'createdAt': FieldValue.serverTimestamp(),
  });

  Stream<List<Keluhan>> _listKeluhan(Query<Map<String, dynamic>> q) =>
      q.snapshots().map(
        (s) => s.docs.map(Keluhan.fromDoc).toList()
          ..sort((a, b) {
            if (a.status != b.status) {
              return a.status == Keluhan.diproses ? -1 : 1;
            }
            return (b.createdAt ?? DateTime.now()).compareTo(
              a.createdAt ?? DateTime.now(),
            );
          }),
      );

  Stream<List<Keluhan>> keluhanSaya(String uid) =>
      _listKeluhan(_keluhan.where('pasienId', isEqualTo: uid));
  Stream<List<Keluhan>> semuaKeluhan() => _listKeluhan(_keluhan);

  Future<void> selesaikanKeluhan(Keluhan k, String tanggapan) async {
    final b = _db.batch();
    b.update(_keluhan.doc(k.id), {
      'status': Keluhan.selesai,
      'tanggapan': tanggapan.trim(),
    });
    _kirimNotif(
      b,
      k.pasienId,
      'Keluhan Selesai Ditangani',
      tanggapan.trim().isEmpty
          ? 'Keluhan Anda telah ditindaklanjuti oleh klinik.'
          : tanggapan.trim(),
    );
    await b.commit();
  }

  // ---------------- Notifikasi ----------------

  Stream<List<Notifikasi>> notifikasiSaya(String uid) => _notif
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map(
        (s) => s.docs.map(Notifikasi.fromDoc).toList()
          ..sort(
            (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
              a.createdAt ?? DateTime.now(),
            ),
          ),
      );

  Future<void> tandaiSemuaDibaca(List<Notifikasi> l) async {
    final belum = l.where((n) => !n.dibaca).toList();
    if (belum.isEmpty) return;
    final b = _db.batch();
    for (final n in belum) {
      b.update(_notif.doc(n.id), {'dibaca': true});
    }
    await b.commit();
  }

  // ---------------- Keluarga ----------------

  CollectionReference<Map<String, dynamic>> _keluarga(String uid) =>
      _users.doc(uid).collection('keluarga');

  Stream<List<AnggotaKeluarga>> keluargaStream(String uid) =>
      _keluarga(uid).snapshots().map(
        (s) =>
            s.docs.map(AnggotaKeluarga.fromDoc).toList()
              ..sort((a, b) => a.nama.compareTo(b.nama)),
      );

  Future<AnggotaKeluarga?> anggotaKeluarga(String uid, String id) async {
    final d = await _keluarga(uid).doc(id).get();
    return d.exists ? AnggotaKeluarga.fromDoc(d) : null;
  }

  Future<void> tambahKeluarga(
    String uid, {
    required String nama,
    required String hubungan,
    required String jenisKelamin,
    required String tanggalLahir,
  }) {
    final ref = _keluarga(uid).doc();
    return AuthService.instance.denganNomorRm(
      (tx, noRm) => tx.set(ref, {
        'nama': nama.trim(),
        'hubungan': hubungan,
        'jenisKelamin': jenisKelamin,
        'tanggalLahir': tanggalLahir,
        'noRm': noRm,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  Future<void> hapusKeluarga(String uid, String id) =>
      _keluarga(uid).doc(id).delete();

  // ---------------- Pasien (admin & dokter) ----------------

  Stream<List<UserProfile>> pasienStream() => _users
      .where('role', isEqualTo: Role.pasien)
      .snapshots()
      .map(
        (s) => s.docs.map(UserProfile.fromDoc).toList()
          ..sort(
            (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()),
          ),
      );

  Stream<UserProfile?> userById(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? UserProfile.fromDoc(d) : null);

  /// 39 - Admin menambah pasien tanpa akun (pasien datang langsung).
  Future<void> tambahPasien({
    required String nama,
    required String nik,
    required String noHp,
    required String alamat,
  }) {
    final ref = _users.doc();
    return AuthService.instance.denganNomorRm(
      (tx, noRm) => tx.set(ref, {
        'nama': nama.trim(),
        'nik': nik.trim(),
        'noHp': noHp.trim(),
        'alamat': alamat.trim(),
        'email': '',
        'role': Role.pasien,
        'noRm': noRm,
        'punyaAkun': false,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }
}
