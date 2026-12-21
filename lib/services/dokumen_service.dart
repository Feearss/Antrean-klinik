import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/models.dart';
import '../theme.dart';

/// Membuat dokumen PDF (resume medis, surat keterangan, rujukan, laporan)
/// dan berkas Excel laporan.
class DokumenService {
  DokumenService._();
  static final instance = DokumenService._();

  pw.ThemeData? _tema;
  static const _hijau = PdfColor.fromInt(0xFF15803D);
  static const _abu = PdfColor.fromInt(0xFF64748B);

  Future<pw.ThemeData> _theme() async {
    if (_tema != null) return _tema!;
    Future<pw.Font> f(String n) async =>
        pw.Font.ttf(await rootBundle.load('assets/google_fonts/$n.ttf'));
    _tema = pw.ThemeData.withFont(
      base: await f('Inter-Regular'),
      bold: await f('Inter-Bold'),
    );
    return _tema!;
  }

  pw.Widget _kop(String jenis) => pw.Column(
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  namaKlinik.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: _hijau,
                  ),
                ),
                pw.Text(
                  'Medical Management Clinic',
                  style: const pw.TextStyle(fontSize: 9, color: _abu),
                ),
              ],
            ),
          ),
          pw.Text(
            jenis.toUpperCase(),
            style: const pw.TextStyle(fontSize: 9, color: _abu),
          ),
        ],
      ),
      pw.SizedBox(height: 6),
      pw.Divider(color: _hijau, thickness: 1.5),
      pw.SizedBox(height: 10),
    ],
  );

  pw.Widget _baris(String l, String v) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 120,
          child: pw.Text(l, style: const pw.TextStyle(color: _abu)),
        ),
        pw.Expanded(
          child: pw.Text(
            v.isEmpty ? '-' : v,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  pw.Widget _ttd(String dokter, String tanggal) => pw.Align(
    alignment: pw.Alignment.centerRight,
    child: pw.Column(
      children: [
        pw.Text(formatTanggalPanjang(tanggal)),
        pw.SizedBox(height: 50),
        pw.Text(dokter, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      ],
    ),
  );

  Future<Uint8List> _dok(String jenis, List<pw.Widget> isi) async {
    final doc = pw.Document(theme: await _theme());
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (_) => [_kop(jenis), ...isi],
      ),
    );
    return doc.save();
  }

  /// 35 - Resume medis (hasil pemeriksaan).
  Future<Uint8List> resumeMedis(Pemeriksaan p) => _dok('Resume Medis', [
    _baris('Pasien', p.pasienNama),
    _baris('No. RM', p.noRm),
    _baris('Tanggal', formatTanggalPanjang(p.tanggal)),
    _baris('Dokter', '${p.dokterNama} (${p.poliNama})'),
    pw.SizedBox(height: 10),
    pw.Divider(color: PdfColors.grey300),
    _baris('Keluhan Utama', p.keluhanUtama),
    _baris(
      'Pemeriksaan',
      [
        p.catatanPemeriksaan,
        p.catatanFisik,
      ].where((e) => e.isNotEmpty).join('. '),
    ),
    _baris('Diagnosis', p.diagnosis),
    _baris('Tindakan', p.tindakanText),
    _baris('Catatan Dokter', p.catatanDiagnosis),
    pw.SizedBox(height: 12),
    pw.Text(
      'Resep Digital',
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: _hijau),
    ),
    pw.SizedBox(height: 6),
    if (p.resep.isEmpty)
      pw.Text('Tidak ada resep.')
    else
      pw.TableHelper.fromTextArray(
        headers: ['Obat', 'Dosis', 'Jumlah', 'Aturan Pakai'],
        data: [
          for (final r in p.resep) [r.nama, r.dosis, r.jumlah, r.aturan],
        ],
        headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
        headerDecoration: const pw.BoxDecoration(color: _hijau),
        cellStyle: const pw.TextStyle(fontSize: 10),
      ),
    pw.SizedBox(height: 30),
    _ttd(p.dokterNama, p.tanggal),
  ]);

  /// 65 - Surat keterangan sakit.
  Future<Uint8List> suratKeterangan(Pemeriksaan p) {
    final mulai = DateTime.parse(p.tanggal);
    final akhir = mulai.add(Duration(days: p.lamaIstirahat - 1));
    final f = DateFormat('d MMMM yyyy', 'id_ID');
    return _dok('Surat Keterangan Sakit', [
      pw.Center(
        child: pw.Text(
          'SURAT KETERANGAN SAKIT',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
      ),
      pw.SizedBox(height: 16),
      pw.Text('Yang bertanda tangan di bawah ini menerangkan bahwa:'),
      pw.SizedBox(height: 8),
      _baris('Nama', p.pasienNama),
      _baris('No. RM', p.noRm),
      pw.SizedBox(height: 8),
      pw.Text(
        'perlu beristirahat selama ${p.lamaIstirahat} hari, '
        'terhitung ${f.format(mulai)} sampai ${f.format(akhir)}.',
      ),
      pw.SizedBox(height: 8),
      if (p.keteranganSurat.isNotEmpty) pw.Text(p.keteranganSurat),
      pw.SizedBox(height: 8),
      pw.Text(
        'Demikian surat keterangan ini dibuat untuk dipergunakan sebagaimana mestinya.',
      ),
      pw.SizedBox(height: 30),
      _ttd(p.dokterNama, p.tanggal),
    ]);
  }

  /// 66 - Surat rujukan.
  Future<Uint8List> suratRujukan(Pemeriksaan p) => _dok('Surat Rujukan', [
    pw.Center(
      child: pw.Text(
        'SURAT RUJUKAN',
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
      ),
    ),
    pw.SizedBox(height: 16),
    _baris('Kepada Yth.', p.tujuanRujukan),
    pw.SizedBox(height: 8),
    pw.Text('Mohon pemeriksaan dan penanganan lebih lanjut untuk pasien:'),
    pw.SizedBox(height: 8),
    _baris('Nama', p.pasienNama),
    _baris('No. RM', p.noRm),
    _baris('Diagnosis', p.diagnosis),
    _baris('Tindakan', p.tindakanText),
    _baris('Alasan Rujukan', p.alasanRujukan),
    pw.SizedBox(height: 30),
    _ttd(p.dokterNama, p.tanggal),
  ]);

  /// 55 - Laporan bulanan.
  Future<Uint8List> laporan(String periode, List<Antrean> data) {
    final selesai = data.where((a) => a.selesai).length;
    final batal = data.where((a) => a.batal).length;
    final perPoli = <String, int>{};
    for (final a in data) {
      perPoli[a.poliNama] = (perPoli[a.poliNama] ?? 0) + 1;
    }
    return _dok('Laporan Bulanan', [
      _baris('Periode', periode),
      _baris('Total Reservasi', '${data.length}'),
      _baris('Pemeriksaan Selesai', '$selesai'),
      _baris('Dibatalkan', '$batal'),
      pw.SizedBox(height: 12),
      pw.Text(
        'Ringkasan per Poli',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: _hijau),
      ),
      pw.SizedBox(height: 6),
      for (final e in perPoli.entries) _baris(e.key, '${e.value} kunjungan'),
      pw.SizedBox(height: 12),
      pw.Text(
        'Rincian Reservasi',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: _hijau),
      ),
      pw.SizedBox(height: 6),
      pw.TableHelper.fromTextArray(
        headers: ['Kode', 'Tanggal', 'Pasien', 'Poli', 'Dokter', 'Status'],
        data: [
          for (final a in data)
            [
              a.kodeBooking,
              a.tanggal,
              a.pasienNama,
              a.poliNama,
              a.dokterNama,
              StatusAntrean.label(a.status),
            ],
        ],
        headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
          fontSize: 9,
        ),
        headerDecoration: const pw.BoxDecoration(color: _hijau),
        cellStyle: const pw.TextStyle(fontSize: 8),
      ),
    ]);
  }

  /// 55 - Ekspor Excel laporan.
  Uint8List laporanExcel(String periode, List<Antrean> data) {
    final x = Excel.createExcel();
    final namaSheet = x.getDefaultSheet() ?? 'Sheet1';
    x.rename(namaSheet, 'Laporan');
    final s = x['Laporan'];
    s.appendRow([TextCellValue('Laporan $namaKlinik'), TextCellValue(periode)]);
    s.appendRow([TextCellValue('')]);
    s.appendRow([
      for (final h in [
        'Kode Booking',
        'Tanggal',
        'Jam',
        'No. Antrean',
        'Pasien',
        'No. RM',
        'Poli',
        'Dokter',
        'Status',
        'Keluhan',
      ])
        TextCellValue(h),
    ]);
    for (final a in data) {
      s.appendRow([
        TextCellValue(a.kodeBooking),
        TextCellValue(a.tanggal),
        TextCellValue(a.jamMulai),
        TextCellValue(a.kode),
        TextCellValue(a.pasienNama),
        TextCellValue(a.noRm),
        TextCellValue(a.poliNama),
        TextCellValue(a.dokterNama),
        TextCellValue(StatusAntrean.label(a.status)),
        TextCellValue(a.keluhan),
      ]);
    }
    return Uint8List.fromList(x.encode()!);
  }

  Future<void> bagikanPdf(Uint8List bytes, String nama) =>
      Printing.sharePdf(bytes: bytes, filename: nama);

  Future<void> cetakPdf(Uint8List bytes, String nama) =>
      Printing.layoutPdf(onLayout: (_) async => bytes, name: nama);

  Future<void> bagikanBerkas(Uint8List bytes, String nama, String mime) =>
      SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, name: nama, mimeType: mime)],
          fileNameOverrides: [nama],
        ),
      );
}
