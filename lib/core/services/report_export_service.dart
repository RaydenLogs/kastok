import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../models/expense.dart';
import '../../models/shop_profile.dart';
import '../../models/transaction.dart';
import '../../state/app_state.dart';
import '../utils/formatters.dart';

/// Layanan ekspor laporan penjualan dan pengeluaran ke berkas CSV dan PDF (offline).
class ReportExportService {
  ReportExportService._();
  static final ReportExportService instance = ReportExportService._();

  /// Membuat konten CSV dari daftar transaksi dan pengeluaran.
  static String buildCsv({
    required ShopProfile profile,
    required List<Trx> transactions,
    required List<Expense> expenses,
  }) {
    final sb = StringBuffer();
    sb.writeln(_csvRow(['Laporan Toko', profile.shop]));
    sb.writeln(_csvRow(['Alamat', profile.address]));
    sb.writeln(_csvRow(['Diekspor', fullDateTime(DateTime.now())]));
    sb.writeln();

    sb.writeln('TRANSAKSI PENJUALAN');
    sb.writeln(
      _csvRow([
        'Kode',
        'Waktu',
        'Status',
        'Metode',
        'Subtotal',
        'Diskon',
        'PPN',
        'Total Bersih',
        'Bayar',
        'Kembalian',
        'Item',
        'Catatan',
      ]),
    );
    for (final trx in transactions) {
      final itemDesc = trx.items
          .map((i) => '${i.name} x${i.qty} (retur ${i.returnedQty})')
          .join('; ');
      sb.writeln(
        _csvRow([
          trx.shortCode,
          fullDateTime(trx.time),
          trx.voided ? 'Dibatalkan' : (trx.hasReturn ? 'Retur Sebagian' : 'Selesai'),
          trx.method.label,
          trx.subtotal,
          trx.discount,
          trx.tax,
          trx.netTotal,
          trx.paid,
          trx.change,
          itemDesc,
          trx.note,
        ]),
      );
    }

    sb.writeln();
    sb.writeln('CATATAN PENGELUARAN');
    sb.writeln(_csvRow(['Waktu', 'Keperluan', 'Kategori', 'Nominal', 'Catatan']));
    for (final e in expenses) {
      sb.writeln(
        _csvRow([
          fullDateTime(e.time),
          e.title,
          e.category,
          e.amount,
          e.note,
        ]),
      );
    }
    return sb.toString();
  }

  /// Membuat dokumen PDF laporan ringkasan penjualan dan pengeluaran.
  static Future<Uint8List> buildPdf({
    required ShopProfile profile,
    required List<Trx> transactions,
    required List<Expense> expenses,
    required int todayOmset,
    required int todayExpense,
    required int todayItems,
  }) async {
    final doc = pw.Document();
    final activeTrx = transactions.where((t) => !t.voided).toList();
    final totalOmset = activeTrx.fold(0, (s, t) => s + t.netTotal);
    final totalExpense = expenses.fold(0, (s, e) => s + e.amount);
    final currency = profile.currencySymbol;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text(
            profile.shop,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          if (profile.address.trim().isNotEmpty)
            pw.Text(profile.address, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 6),
          pw.Text(
            'Laporan Penjualan & Pengeluaran',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            'Dicetak: ${fullDateTime(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.Divider(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _pdfStatBox('Omset Hari Ini', '$currency ${_num(todayOmset)}'),
              _pdfStatBox('Pengeluaran Hari Ini', '$currency ${_num(todayExpense)}'),
              _pdfStatBox('Item Terjual Hari Ini', '$todayItems'),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _pdfStatBox('Total Omset (Semua)', '$currency ${_num(totalOmset)}'),
              _pdfStatBox('Total Pengeluaran', '$currency ${_num(totalExpense)}'),
              _pdfStatBox(
                'Selisih Bersih',
                '$currency ${_num(totalOmset - totalExpense)}',
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Riwayat Transaksi (${transactions.length})',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (transactions.isEmpty)
            pw.Text('Belum ada transaksi.', style: const pw.TextStyle(fontSize: 10))
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              headers: ['Kode', 'Waktu', 'Metode', 'Status', 'Total Bersih'],
              data: transactions.take(100).map((t) => [
                t.shortCode,
                fullDateTime(t.time),
                t.method.label,
                t.voided ? 'Batal' : (t.hasReturn ? 'Retur' : 'Selesai'),
                '$currency ${_num(t.netTotal)}',
              ]).toList(),
            ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Catatan Pengeluaran (${expenses.length})',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (expenses.isEmpty)
            pw.Text('Belum ada pengeluaran.', style: const pw.TextStyle(fontSize: 10))
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              headers: ['Waktu', 'Keperluan', 'Kategori', 'Nominal'],
              data: expenses.take(100).map((e) => [
                fullDateTime(e.time),
                e.title,
                e.category,
                '$currency ${_num(e.amount)}',
              ]).toList(),
            ),
        ],
      ),
    );
    return doc.save();
  }

  /// Mengekspor laporan ke CSV lalu membagikannya lewat menu Bagikan.
  Future<void> shareCsv() async {
    final state = AppState.instance;
    final csv = buildCsv(
      profile: state.profile,
      transactions: state.transactions,
      expenses: state.expenses,
    );
    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, 'laporan_kastok_${_stamp()}.csv'));
    // Tambahkan UTF-8 BOM agar Excel langsung mengenali karakter dengan rapi.
    await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)], flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Laporan CSV ${state.profile.shop}',
      ),
    );
  }

  /// Mengekspor laporan ke PDF lalu membagikannya lewat menu Bagikan.
  Future<void> sharePdf() async {
    final state = AppState.instance;
    final bytes = await buildPdf(
      profile: state.profile,
      transactions: state.transactions,
      expenses: state.expenses,
      todayOmset: state.todayOmset,
      todayExpense: state.todayExpense,
      todayItems: state.todayItems,
    );
    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, 'laporan_kastok_${_stamp()}.pdf'));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Laporan PDF ${state.profile.shop}',
      ),
    );
  }

  static pw.Widget _pdfStatBox(String label, String value) {
    return pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.only(right: 6),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              value,
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  static String _csvRow(List<Object?> cells) {
    return cells.map((cell) {
      final text = '${cell ?? ''}';
      if (text.contains(',') ||
          text.contains('"') ||
          text.contains('\n') ||
          text.contains('\r')) {
        return '"${text.replaceAll('"', '""')}"';
      }
      return text;
    }).join(',');
  }

  static String _num(int value) => formatNumber(value);

  static String _stamp() {
    final dt = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}${two(dt.month)}${two(dt.day)}_${two(dt.hour)}${two(dt.minute)}';
  }
}
