import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../services/dokumen_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../umum/hasil_pemeriksaan_screen.dart';

/// Memanggil pasien (bila masih menunggu) lalu membuka Form Pemeriksaan.
Future<void> mulaiPemeriksaan(BuildContext context, Antrean a, Dokter d) async {
  if (a.status == StatusAntrean.terdaftar) {
    final ok = await konfirmasi(
      context,
      'Mulai Pemeriksaan',
      'Panggil ${a.kode} (${a.pasienNama}) dan mulai pemeriksaan? Pasien akan menerima notifikasi panggilan.',
      ya: 'Panggil & Mulai',
    );
    if (!ok || !context.mounted) return;
    final berhasil = await jalankan(
      context,
      () => DbService.instance.majukanStatus(a),
    );
    if (!berhasil || !context.mounted) return;
  }
  final p = Pemeriksaan(
    antreanId: a.id,
    pasienId: a.pasienId,
    pasienNama: a.pasienNama,
    noRm: a.noRm,
    dokterId: d.id,
    dokterNama: d.nama,
    poliNama: a.poliNama,
    tanggal: formatYmd(DateTime.now()),
    keluhanUtama: a.keluhan,
  );
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FormPemeriksaanScreen(p: p, antrean: a),
    ),
  );
}

String _sub(Pemeriksaan p) => '${p.pasienNama} • ${p.noRm}';

Widget _isian(
  String label,
  TextEditingController c, {
  String? hint,
  int baris = 1,
  bool wajib = false,
  TextInputType? tipe,
}) => IsianBerlabel(
  label,
  child: TextFormField(
    controller: c,
    maxLines: baris,
    keyboardType: tipe,
    decoration: InputDecoration(hintText: hint),
    validator: wajib ? (v) => Validasi.wajib(v, label) : null,
  ),
);

/// 61 - Form Pemeriksaan (1/4)
class FormPemeriksaanScreen extends StatefulWidget {
  final Pemeriksaan p;
  final Antrean antrean;
  const FormPemeriksaanScreen({
    super.key,
    required this.p,
    required this.antrean,
  });

  @override
  State<FormPemeriksaanScreen> createState() => _FormPemeriksaanScreenState();
}

class _FormPemeriksaanScreenState extends State<FormPemeriksaanScreen> {
  final _form = GlobalKey<FormState>();
  late final _keluhan = TextEditingController(text: widget.p.keluhanUtama);
  late final _riwayat = TextEditingController(text: widget.p.riwayatSekarang);
  late final _td = TextEditingController(text: widget.p.tekananDarah);
  late final _suhu = TextEditingController(text: widget.p.suhu);
  late final _bb = TextEditingController(text: widget.p.beratBadan);
  late final _tb = TextEditingController(text: widget.p.tinggiBadan);
  late final _fisik = TextEditingController(text: widget.p.catatanFisik);

  @override
  void dispose() {
    for (final c in [_keluhan, _riwayat, _td, _suhu, _bb, _tb, _fisik]) {
      c.dispose();
    }
    super.dispose();
  }

  void _lanjut() {
    if (!_form.currentState!.validate()) return;
    final p = widget.p
      ..keluhanUtama = _keluhan.text.trim()
      ..riwayatSekarang = _riwayat.text.trim()
      ..tekananDarah = _td.text.trim()
      ..suhu = _suhu.text.trim()
      ..beratBadan = _bb.text.trim()
      ..tinggiBadan = _tb.text.trim()
      ..catatanFisik = _fisik.text.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InputDiagnosisScreen(p: p, antrean: widget.antrean),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? angka(String? v) =>
        (v == null ||
            v.trim().isEmpty ||
            double.tryParse(v.replaceAll(',', '.')) != null)
        ? null
        : 'Harus angka';
    return Halaman(
      judul: 'Form Pemeriksaan (1/4)',
      sub: '${widget.p.pasienNama} • Antrean ${widget.antrean.kode}',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _isian('Keluhan Utama', _keluhan, wajib: true),
                _isian('Riwayat Penyakit Sekarang', _riwayat, baris: 2),
                Row(
                  children: [
                    Expanded(
                      child: _isian('Tekanan Darah', _td, hint: '120/80 mmHg'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: IsianBerlabel(
                        'Suhu Tubuh (°C)',
                        child: TextFormField(
                          controller: _suhu,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '36.5'),
                          validator: angka,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: IsianBerlabel(
                        'Berat Badan (kg)',
                        child: TextFormField(
                          controller: _bb,
                          keyboardType: TextInputType.number,
                          validator: angka,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: IsianBerlabel(
                        'Tinggi Badan (cm)',
                        child: TextFormField(
                          controller: _tb,
                          keyboardType: TextInputType.number,
                          validator: angka,
                        ),
                      ),
                    ),
                  ],
                ),
                _isian('Pemeriksaan Fisik & Catatan Dokter', _fisik, baris: 3),
                TombolUtama('Lanjut ke Diagnosis', onPressed: _lanjut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const kategoriDiagnosis = [
  'Penyakit Saluran Pernapasan Atas',
  'Penyakit Saluran Pernapasan Bawah',
  'Penyakit Infeksi',
  'Penyakit Gigi & Mulut',
  'Penyakit Pencernaan',
  'Penyakit Kulit',
  'Penyakit Otot & Sendi',
  'Penyakit Kardiovaskular',
  'Penyakit Metabolik & Endokrin',
  'Kesehatan Anak & Imunisasi',
  'Lainnya',
];

/// 62 - Input Diagnosis (2/4)
class InputDiagnosisScreen extends StatefulWidget {
  final Pemeriksaan p;
  final Antrean antrean;
  const InputDiagnosisScreen({
    super.key,
    required this.p,
    required this.antrean,
  });

  @override
  State<InputDiagnosisScreen> createState() => _InputDiagnosisScreenState();
}

class _InputDiagnosisScreenState extends State<InputDiagnosisScreen> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.p.diagnosis);
  late final _catatan = TextEditingController(text: widget.p.catatanDiagnosis);
  late String? _kategori =
      kategoriDiagnosis.contains(widget.p.kategoriDiagnosis)
      ? widget.p.kategoriDiagnosis
      : null;

  @override
  void dispose() {
    _nama.dispose();
    _catatan.dispose();
    super.dispose();
  }

  void _lanjut() {
    if (!_form.currentState!.validate()) return;
    widget.p
      ..diagnosis = _nama.text.trim()
      ..kategoriDiagnosis = _kategori!
      ..catatanDiagnosis = _catatan.text.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            InputTindakanScreen(p: widget.p, antrean: widget.antrean),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Input Diagnosis (2/4)',
      sub: _sub(widget.p),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _isian(
                  'Nama Diagnosis',
                  _nama,
                  hint: 'Contoh: Faringitis Akut (J02.9)',
                  wajib: true,
                ),
                IsianBerlabel(
                  'Kategori Diagnosis',
                  child: DropdownButtonFormField<String>(
                    initialValue: _kategori,
                    isExpanded: true,
                    hint: const Text('Pilih kategori'),
                    items: [
                      for (final k in kategoriDiagnosis)
                        DropdownMenuItem(value: k, child: Text(k)),
                    ],
                    onChanged: (v) => setState(() => _kategori = v),
                    validator: (v) =>
                        v == null ? 'Pilih kategori diagnosis' : null,
                  ),
                ),
                _isian(
                  'Catatan Tambahan',
                  _catatan,
                  baris: 3,
                  hint: 'Saran istirahat, pantangan, atau kontrol ulang',
                ),
                TombolUtama('Simpan & Lanjut Tindakan', onPressed: _lanjut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 63 - Input Tindakan (3/4)
class InputTindakanScreen extends StatefulWidget {
  final Pemeriksaan p;
  final Antrean antrean;
  const InputTindakanScreen({
    super.key,
    required this.p,
    required this.antrean,
  });

  @override
  State<InputTindakanScreen> createState() => _InputTindakanScreenState();
}

class _InputTindakanScreenState extends State<InputTindakanScreen> {
  final _baru = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.p.tindakan.isEmpty) {
      widget.p.tindakan.add('Konsultasi & Pemeriksaan Fisik');
    }
  }

  @override
  void dispose() {
    _baru.dispose();
    super.dispose();
  }

  void _tambah() {
    final t = _baru.text.trim();
    if (t.isEmpty) {
      tampilPesan(context, 'Tulis nama tindakan terlebih dahulu.', error: true);
      return;
    }
    setState(() => widget.p.tindakan.add(t));
    _baru.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return Halaman(
      judul: 'Input Tindakan (3/4)',
      sub: _sub(p),
      bawah: TombolUtama(
        'Simpan & Buat Resep Digital',
        onPressed: () {
          if (p.tindakan.isEmpty) {
            tampilPesan(
              context,
              'Tambahkan minimal satu tindakan.',
              error: true,
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ResepDokterScreen(p: p, antrean: widget.antrean),
            ),
          );
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (var i = 0; i < p.tindakan.length; i++) ...[
            Kartu(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      p.tindakan[i],
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final ok = await konfirmasi(
                        context,
                        'Hapus tindakan?',
                        '"${p.tindakan[i]}" akan dihapus dari daftar tindakan.',
                        ya: 'Hapus',
                        bahaya: true,
                      );
                      if (ok) setState(() => p.tindakan.removeAt(i));
                    },
                    child: const Text(
                      'Hapus',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Tambah Tindakan Baru',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _baru,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Terapi Nebulizer',
                  ),
                  onSubmitted: (_) => _tambah(),
                ),
                const SizedBox(height: 10),
                TombolLembut('+ Tambah Tindakan', onPressed: _tambah),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 64 - Resep Digital Dokter (4/4)
class ResepDokterScreen extends StatefulWidget {
  final Pemeriksaan p;
  final Antrean antrean;
  const ResepDokterScreen({super.key, required this.p, required this.antrean});

  @override
  State<ResepDokterScreen> createState() => _ResepDokterScreenState();
}

class _ResepDokterScreenState extends State<ResepDokterScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _dosis = TextEditingController();
  final _jumlah = TextEditingController();
  final _aturan = TextEditingController();

  @override
  void dispose() {
    for (final c in [_nama, _dosis, _jumlah, _aturan]) {
      c.dispose();
    }
    super.dispose();
  }

  void _tambahObat() {
    if (!_form.currentState!.validate()) return;
    setState(
      () => widget.p.resep.add(
        ItemResep(
          nama: _nama.text.trim(),
          dosis: _dosis.text.trim(),
          jumlah: _jumlah.text.trim(),
          aturan: _aturan.text.trim(),
        ),
      ),
    );
    for (final c in [_nama, _dosis, _jumlah, _aturan]) {
      c.clear();
    }
  }

  void _buka(Widget w) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return Halaman(
      judul: 'Resep Digital (4/4)',
      sub: _sub(p),
      bawah: TombolUtama(
        'Tinjau Ringkasan Pemeriksaan',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RingkasanPemeriksaanScreen(p: p, antrean: widget.antrean),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (var i = 0; i < p.resep.length; i++) ...[
            Kartu(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.resep[i].nama,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          [
                            p.resep[i].dosis,
                            p.resep[i].jumlah,
                            p.resep[i].aturan,
                          ].where((e) => e.isNotEmpty).join(' • '),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => p.resep.removeAt(i)),
                    icon: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          Kartu(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _isian(
                    'Nama Obat',
                    _nama,
                    hint: 'Paracetamol 500 mg',
                    wajib: true,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _isian(
                          'Dosis / Frekuensi',
                          _dosis,
                          hint: '3 × 1 Tablet',
                          wajib: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _isian(
                          'Jumlah',
                          _jumlah,
                          hint: '10 Tablet',
                          wajib: true,
                        ),
                      ),
                    ],
                  ),
                  _isian(
                    'Aturan Pakai',
                    _aturan,
                    hint: 'Diminum sesudah makan',
                  ),
                  TombolLembut(
                    '+ Tambah Obat ke Resep',
                    onPressed: _tambahObat,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TombolLembut(
                          p.adaSurat
                              ? '✓ Surat Ket. Sakit'
                              : '+ Surat Ket. Sakit',
                          tinggi: 42,
                          onPressed: () => _buka(SuratKeteranganScreen(p: p)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TombolLembut(
                          p.adaRujukan ? '✓ Surat Rujukan' : '+ Surat Rujukan',
                          tinggi: 42,
                          onPressed: () => _buka(FormRujukanScreen(p: p)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (p.resep.isEmpty)
            const KotakInfo(
              'Resep boleh dikosongkan bila pasien tidak memerlukan obat.',
            ),
        ],
      ),
    );
  }
}

/// 65 - Surat Keterangan Dokter
class SuratKeteranganScreen extends StatefulWidget {
  final Pemeriksaan p;
  const SuratKeteranganScreen({super.key, required this.p});

  @override
  State<SuratKeteranganScreen> createState() => _SuratKeteranganScreenState();
}

class _SuratKeteranganScreenState extends State<SuratKeteranganScreen> {
  final _form = GlobalKey<FormState>();
  late final _lama = TextEditingController(
    text: widget.p.lamaIstirahat == 0 ? '' : '${widget.p.lamaIstirahat}',
  );
  late final _ket = TextEditingController(text: widget.p.keteranganSurat);

  @override
  void dispose() {
    _lama.dispose();
    _ket.dispose();
    super.dispose();
  }

  Future<void> _terbitkan() async {
    if (!_form.currentState!.validate()) return;
    widget.p
      ..lamaIstirahat = int.parse(_lama.text.trim())
      ..keteranganSurat = _ket.text.trim();
    await bukaPdf(
      context,
      'Surat Keterangan Sakit',
      DokumenService.instance.suratKeterangan(widget.p),
      'surat-sakit-${widget.p.noRm}.pdf',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Surat Keterangan Dokter',
      bawah: Row(
        children: [
          if (widget.p.adaSurat) ...[
            Expanded(
              child: TombolLembut(
                'Hapus Surat',
                bahaya: true,
                onPressed: () {
                  widget.p.lamaIstirahat = 0;
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            flex: 2,
            child: TombolUtama('Terbitkan Surat PDF', onPressed: _terbitkan),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IsianBerlabel(
                  'Nama Pasien',
                  child: TextFormField(
                    initialValue: '${widget.p.pasienNama} (${widget.p.noRm})',
                    enabled: false,
                  ),
                ),
                IsianBerlabel(
                  'Lama Istirahat (Hari)',
                  child: TextFormField(
                    controller: _lama,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      return n == null || n < 1 || n > 30
                          ? 'Isi 1–30 hari'
                          : null;
                    },
                  ),
                ),
                _isian(
                  'Keterangan Dokter',
                  _ket,
                  baris: 4,
                  hint: 'Berdasarkan hasil pemeriksaan, pasien memerlukan istirahat...',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 66 - Form Rujukan Medis
class FormRujukanScreen extends StatefulWidget {
  final Pemeriksaan p;
  const FormRujukanScreen({super.key, required this.p});

  @override
  State<FormRujukanScreen> createState() => _FormRujukanScreenState();
}

class _FormRujukanScreenState extends State<FormRujukanScreen> {
  final _form = GlobalKey<FormState>();
  late final _tujuan = TextEditingController(text: widget.p.tujuanRujukan);
  late final _alasan = TextEditingController(text: widget.p.alasanRujukan);

  @override
  void dispose() {
    _tujuan.dispose();
    _alasan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Form Rujukan Medis',
      bawah: Row(
        children: [
          if (widget.p.adaRujukan) ...[
            Expanded(
              child: TombolLembut(
                'Hapus',
                bahaya: true,
                onPressed: () {
                  widget.p
                    ..tujuanRujukan = ''
                    ..alasanRujukan = '';
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            flex: 2,
            child: TombolUtama(
              'Simpan Surat Rujukan',
              onPressed: () {
                if (!_form.currentState!.validate()) return;
                widget.p
                  ..tujuanRujukan = _tujuan.text.trim()
                  ..alasanRujukan = _alasan.text.trim();
                tampilPesan(
                  context,
                  'Surat rujukan disimpan dan ikut terbit saat pemeriksaan selesai.',
                );
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IsianBerlabel(
                  'Pasien',
                  child: TextFormField(
                    initialValue: '${widget.p.pasienNama} (${widget.p.noRm})',
                    enabled: false,
                  ),
                ),
                _isian(
                  'Tujuan Rujukan',
                  _tujuan,
                  hint: 'Contoh: RSUD Hasan Sadikin — Poli THT',
                  wajib: true,
                ),
                _isian(
                  'Alasan & Catatan Klinis',
                  _alasan,
                  baris: 4,
                  hint: 'Jelaskan indikasi rujukan...',
                  wajib: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 67 - Ringkasan / Konfirmasi Pemeriksaan
class RingkasanPemeriksaanScreen extends StatefulWidget {
  final Pemeriksaan p;
  final Antrean antrean;
  const RingkasanPemeriksaanScreen({
    super.key,
    required this.p,
    required this.antrean,
  });

  @override
  State<RingkasanPemeriksaanScreen> createState() =>
      _RingkasanPemeriksaanScreenState();
}

class _RingkasanPemeriksaanScreenState
    extends State<RingkasanPemeriksaanScreen> {
  bool _loading = false;

  Future<void> _selesai() async {
    final ok = await dialogAksi(
      context,
      judulDialog: 'Selesaikan Pemeriksaan',
      isi:
          'Rekam medis akan disimpan permanen, antrean ditandai selesai, dan pasien '
          'menerima notifikasi hasil pemeriksaan.',
      tutup: 'Periksa Lagi',
      aksi: 'Selesaikan',
    );
    if (!ok || !mounted) return;
    setState(() => _loading = true);
    String? id;
    final berhasil = await jalankan(context, () async {
      id = await DbService.instance.simpanPemeriksaan(widget.p, widget.antrean);
    });
    if (!mounted) return;
    setState(() => _loading = false);
    if (berhasil) {
      widget.p.id = id!;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => PemeriksaanSelesaiScreen(p: widget.p),
        ),
        (r) => r.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final gaya = const TextStyle(fontSize: 13, fontWeight: FontWeight.w700);
    return Halaman(
      judul: 'Ringkasan Pemeriksaan',
      bawah: TombolUtama(
        'Konfirmasi & Selesaikan Pemeriksaan',
        ikon: Icons.check_circle_outline,
        loading: _loading,
        onPressed: _selesai,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Kartu(
            child: Column(
              children: [
                BarisInfo('Pasien', '${p.pasienNama} (${p.noRm})', gaya: gaya),
                const Divider(),
                BarisInfo('Keluhan', p.keluhanUtama, gaya: gaya),
                BarisInfo('Pemeriksaan', p.catatanPemeriksaan, gaya: gaya),
                const Divider(),
                BarisInfo(
                  'Diagnosis',
                  p.diagnosis,
                  gaya: gaya.copyWith(color: AppColors.info),
                ),
                BarisInfo('Tindakan', p.tindakanText, gaya: gaya),
                BarisInfo('Resep Digital', p.resepText, gaya: gaya),
                BarisInfo('Catatan', p.catatanDiagnosis, gaya: gaya),
                if (p.adaSurat)
                  BarisInfo(
                    'Surat Sakit',
                    '${p.lamaIstirahat} hari',
                    gaya: gaya,
                  ),
                if (p.adaRujukan)
                  BarisInfo('Rujukan', p.tujuanRujukan, gaya: gaya),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 68 - Pemeriksaan Selesai
class PemeriksaanSelesaiScreen extends StatelessWidget {
  final Pemeriksaan p;
  const PemeriksaanSelesaiScreen({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              const CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.soft,
                child: Icon(Icons.task_alt, size: 40, color: AppColors.primary),
              ),
              const SizedBox(height: 18),
              Text(
                'Pemeriksaan Selesai',
                style: judul(24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Rekam medis ${p.pasienNama} (${p.noRm}) telah diperbarui dan notifikasi hasil '
                'pemeriksaan telah dikirim ke pasien.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const Spacer(),
              if (p.adaSurat || p.adaRujukan) ...[
                Row(
                  children: [
                    if (p.adaSurat)
                      Expanded(
                        child: TombolLembut(
                          'Surat Sakit PDF',
                          onPressed: () => bukaPdf(
                            context,
                            'Surat Keterangan Sakit',
                            DokumenService.instance.suratKeterangan(p),
                            'surat-sakit-${p.noRm}.pdf',
                          ),
                        ),
                      ),
                    if (p.adaSurat && p.adaRujukan) const SizedBox(width: 10),
                    if (p.adaRujukan)
                      Expanded(
                        child: TombolLembut(
                          'Rujukan PDF',
                          onPressed: () => bukaPdf(
                            context,
                            'Surat Rujukan',
                            DokumenService.instance.suratRujukan(p),
                            'rujukan-${p.noRm}.pdf',
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              TombolUtama(
                'Kembali ke Antrean Pasien',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
