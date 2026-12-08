import 'dart:convert';
import 'dart:typed_data';

import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/shop_profile.dart';
import '../../models/transaction.dart';
import '../utils/formatters.dart';
import '../utils/formatters.dart' as fmt;
import 'app_logger.dart';

/// Informasi singkat printer Bluetooth yang tersimpan atau terdeteksi.
class SavedPrinter {
  const SavedPrinter({required this.name, required this.mac});

  final String name;
  final String mac;
}

/// Pembentuk perintah ESC/POS murni Dart untuk kertas thermal 58 mm (32 karakter/baris).
class EscPosBuilder {
  static const int lineWidth = 32;
  final List<int> _bytes = [];

  /// Mengatur ulang printer (ESC @).
  void init() => _bytes.addAll(const [0x1B, 0x40]);

  /// Perataan teks: 0 = kiri, 1 = tengah, 2 = kanan.
  void align(int mode) => _bytes.addAll([0x1B, 0x61, mode]);

  /// Mengaktifkan atau mematikan huruf tebal.
  void bold(bool on) => _bytes.addAll([0x1B, 0x45, on ? 1 : 0]);

  /// Menulis satu baris teks ASCII aman dengan pindah baris.
  void line([String text = '']) {
    final safe = text.replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
    _bytes.addAll(ascii.encode(safe));
    _bytes.add(0x0A);
  }

  /// Menulis teks rata tengah (otomatis dipotong bila melebihi 32 karakter).
  void centerLine(String text) {
    align(1);
    for (final part in _wrap(text, lineWidth)) {
      line(part);
    }
    align(0);
  }

  /// Menulis dua kolom kiri dan kanan dalam satu baris 32 karakter.
  void pair(String left, String right) {
    final r = right.length >= lineWidth ? right.substring(0, lineWidth) : right;
    final maxLeft = lineWidth - r.length - 1;
    final l = maxLeft <= 0
        ? ''
        : (left.length > maxLeft ? left.substring(0, maxLeft) : left);
    final spaces = lineWidth - l.length - r.length;
    line('$l${' ' * (spaces > 0 ? spaces : 1)}$r');
  }

  void divider([String ch = '-']) => line(ch * lineWidth);

  void feed([int lines = 3]) {
    for (var i = 0; i < lines; i++) {
      _bytes.add(0x0A);
    }
  }

  Uint8List build() => Uint8List.fromList(_bytes);

  static List<String> _wrap(String text, int width) {
    final clean = text.trim();
    if (clean.isEmpty) return const [];
    final words = clean.split(RegExp(r'\s+'));
    final lines = <String>[];
    var current = '';
    for (final word in words) {
      if (current.isEmpty) {
        current = word;
      } else if (current.length + 1 + word.length <= width) {
        current = '$current $word';
      } else {
        lines.add(current);
        current = word;
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines;
  }

  /// Menyusun byte ESC/POS untuk struk transaksi penjualan.
  static Uint8List buildTransactionReceipt(Trx trx, ShopProfile profile) {
    final b = EscPosBuilder()..init();
    final cur = profile.currencySymbol;
    String money(int val) => '$cur ${fmt.formatNumber(val)}';

    b.bold(true);
    b.centerLine(profile.shop);
    b.bold(false);
    if (profile.address.trim().isNotEmpty) {
      b.centerLine(profile.address);
    }
    if (profile.phone.trim().isNotEmpty) {
      b.centerLine('Telp: ${profile.phone}');
    }
    b.divider();
    b.pair('Kode', trx.shortCode);
    b.pair('Waktu', fullDateTime(trx.time));
    b.pair('Kasir', profile.name);
    b.pair('Bayar', trx.method.label);
    if (trx.note.trim().isNotEmpty) {
      b.line('Catatan: ${trx.note.trim()}');
    }
    b.divider();

    for (final item in trx.items) {
      b.line(item.name);
      b.pair(
        '  ${item.qty} x ${money(item.price)}',
        money(item.subtotal),
      );
      if (item.returnedQty > 0) {
        b.line('  (Retur: ${item.returnedQty})');
      }
    }

    b.divider();
    b.pair('Subtotal', money(trx.subtotal));
    if (trx.discount > 0) {
      final label = trx.discountPercent > 0
          ? 'Diskon (${trx.discountPercent}%)'
          : 'Diskon';
      b.pair(label, '-${money(trx.discount)}');
    }
    if (trx.tax > 0) {
      b.pair('PPN (${trx.taxPercent}%)', money(trx.tax));
    }
    b.bold(true);
    b.pair('TOTAL', money(trx.total));
    b.bold(false);
    if (trx.method.isCash) {
      b.pair('Tunai', money(trx.paid));
      b.pair('Kembali', money(trx.change));
    }
    if (trx.voided) {
      b.divider();
      b.bold(true);
      b.centerLine('STATUS: DIBATALKAN');
      b.bold(false);
    }

    b.divider();
    if (profile.receiptFooter.trim().isNotEmpty) {
      b.centerLine(profile.receiptFooter);
    }
    b.feed(3);
    return b.build();
  }

  /// Menyusun byte ESC/POS untuk cetak struk tes.
  static Uint8List buildTestReceipt(ShopProfile profile) {
    final b = EscPosBuilder()..init();
    b.bold(true);
    b.centerLine(profile.shop);
    b.bold(false);
    if (profile.address.trim().isNotEmpty) {
      b.centerLine(profile.address);
    }
    b.divider();
    b.centerLine('TES CETAK PRINTER 58 MM');
    b.pair('Tanggal', fullDateTime(DateTime.now()));
    b.pair('Status', 'Koneksi OK');
    b.divider();
    if (profile.receiptFooter.trim().isNotEmpty) {
      b.centerLine(profile.receiptFooter);
    }
    b.feed(3);
    return b.build();
  }
}

/// Pengelola koneksi dan pencetakan ke printer Bluetooth thermal 58 mm.
class ThermalPrinterService {
  ThermalPrinterService._();
  static final ThermalPrinterService instance = ThermalPrinterService._();

  static const _kPrinterMac = 'bt_printer_mac';
  static const _kPrinterName = 'bt_printer_name';

  Future<SavedPrinter?> getSavedPrinter() async {
    final prefs = await SharedPreferences.getInstance();
    final mac = prefs.getString(_kPrinterMac);
    final name = prefs.getString(_kPrinterName);
    if (mac == null || mac.isEmpty) return null;
    return SavedPrinter(name: name ?? 'Printer Bluetooth', mac: mac);
  }

  Future<void> savePrinter(SavedPrinter? printer) async {
    final prefs = await SharedPreferences.getInstance();
    if (printer == null) {
      await prefs.remove(_kPrinterMac);
      await prefs.remove(_kPrinterName);
    } else {
      await prefs.setString(_kPrinterMac, printer.mac);
      await prefs.setString(_kPrinterName, printer.name);
    }
  }

  /// Mengambil daftar perangkat Bluetooth yang sudah dipasangkan (paired).
  Future<List<SavedPrinter>> getPairedPrinters() async {
    try {
      final enabled = await PrintBluetoothThermal.bluetoothEnabled;
      if (!enabled) return const [];
      final devices = await PrintBluetoothThermal.pairedBluetooths;
      return [
        for (final d in devices)
          SavedPrinter(
            name: d.name.trim().isEmpty ? d.macAdress : d.name,
            mac: d.macAdress,
          ),
      ];
    } catch (e, st) {
      await AppLogger.instance.logError('ThermalPrinter.paired', e, st);
      return const [];
    }
  }

  /// Mencetak bytes ESC/POS ke printer yang tersimpan. Mengembalikan pesan error atau `null`.
  Future<String?> _printBytes(Uint8List bytes) async {
    try {
      final saved = await getSavedPrinter();
      if (saved == null) {
        return 'Printer belum dipilih. Atur di Pengaturan > Integrasi.';
      }
      final btOn = await PrintBluetoothThermal.bluetoothEnabled;
      if (!btOn) {
        return 'Bluetooth perangkat belum aktif.';
      }

      var connected = await PrintBluetoothThermal.connectionStatus;
      if (!connected) {
        connected = await PrintBluetoothThermal.connect(
          macPrinterAddress: saved.mac,
        );
      }
      if (!connected) {
        return 'Gagal terhubung ke ${saved.name}. Pastikan printer menyala.';
      }

      final ok = await PrintBluetoothThermal.writeBytes(bytes.toList());
      return ok ? null : 'Printer tidak merespons perintah cetak.';
    } catch (e, st) {
      await AppLogger.instance.logError('ThermalPrinter.print', e, st);
      return 'Gagal mencetak struk. Periksa koneksi Bluetooth.';
    }
  }

  Future<String?> printTestReceipt(ShopProfile profile) {
    return _printBytes(EscPosBuilder.buildTestReceipt(profile));
  }

  Future<String?> printTransactionReceipt(Trx trx, ShopProfile profile) {
    return _printBytes(EscPosBuilder.buildTransactionReceipt(trx, profile));
  }
}
