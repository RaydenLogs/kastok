import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/thermal_printer_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/shop_profile.dart';
import '../../models/transaction.dart';
import '../../state/app_state.dart';

/// Struk digital: tampil di layar dan dapat dibagikan sebagai gambar (PNG).
class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required this.trxId, this.justPaid = false});

  final int trxId;

  /// True jika dibuka langsung setelah pembayaran (menampilkan banner berhasil).
  final bool justPaid;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final _paperKey = GlobalKey();
  bool _sharing = false;
  bool _printing = false;

  Future<void> _printThermal(Trx trx) async {
    if (_printing) return;
    setState(() => _printing = true);
    final messenger = ScaffoldMessenger.of(context);
    final error = await ThermalPrinterService.instance.printTransactionReceipt(
      trx,
      AppState.instance.profile,
    );
    if (!mounted) return;
    setState(() => _printing = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(error ?? 'Struk dikirim ke printer thermal'),
          backgroundColor: error != null ? AppColors.danger : null,
        ),
      );
  }

  Future<void> _share(Trx trx) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final boundary =
          _paperKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Tampilan struk belum siap');
      }
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('Gambar struk kosong');

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png'),
          ],
          fileNameOverrides: ['struk-${trx.shortCode}.png'],
        ),
      );
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Struk gagal dibagikan. Coba lagi.')),
        );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final trx = AppState.instance.findTrx(widget.trxId);
        if (trx == null) {
          return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Struk',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    child: Column(
                      children: [
                        if (widget.justPaid) _PaidBanner(trx: trx),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380),
                            child: RepaintBoundary(
                              key: _paperKey,
                              child: ReceiptCard(
                                trx: trx,
                                profile: AppState.instance.profile,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Row(
                    children: [
                      if (widget.justPaid) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Selesai'),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _printing ? null : () => _printThermal(trx),
                          icon: const Icon(Icons.print_rounded, size: 18),
                          label: Text(_printing ? 'Mencetak...' : 'Cetak'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _sharing ? null : () => _share(trx),
                          icon: const Icon(Icons.ios_share_rounded, size: 18),
                          label: Text(_sharing ? 'Menyiapkan...' : 'Bagikan'),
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
  }
}

/// Banner "Pembayaran berhasil" beserta kembalian.
class _PaidBanner extends StatelessWidget {
  const _PaidBanner({required this.trx});

  final Trx trx;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: AppColors.orange, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pembayaran berhasil',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  trx.method.isCash
                      ? 'Kembalian ${rupiah(trx.change)}'
                      : 'Dibayar lewat ${trx.method.label}',
                  style: TextStyle(color: AppColors.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kertas struk. Warna dibuat tetap (putih) agar hasil bagikan selalu terbaca.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.trx, required this.profile});

  final Trx trx;
  final ShopProfile profile;

  static const _ink = Color(0xFF222222);
  static const _muted = Color(0xFF777777);
  static const _red = Color(0xFFD93025);

  Widget _line(String label, String value, {bool bold = false, Color? color}) {
    final style = TextStyle(
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: color ?? _ink,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 8),
          Text(value, style: style),
        ],
      ),
    );
  }

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Text(
      '- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -',
      maxLines: 1,
      overflow: TextOverflow.clip,
      style: TextStyle(color: _muted, fontSize: 12),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shop = profile.shop.trim().isEmpty ? 'Kastok' : profile.shop.trim();
    final address = profile.address.trim();
    final phone = profile.phone.trim();
    final footer = profile.receiptFooter.trim().isEmpty
        ? 'Terima kasih'
        : profile.receiptFooter.trim();
    final logoPath = profile.showReceiptLogo
        ? (profile.receiptLogoPath ?? profile.photoPath)
        : null;
    final logoFile = logoPath != null ? File(logoPath) : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Color(0x1F000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: _ink, fontSize: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (logoFile != null && logoFile.existsSync()) ...[
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    logoFile,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              shop,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            if (address.isNotEmpty)
              Text(
                address,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: _muted),
              ),
            if (phone.isNotEmpty)
              Text(
                'Telp: $phone',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: _muted),
              ),
            if (trx.voided) ...[
              const SizedBox(height: 10),
              Text(
                'DIBATALKAN',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: _red,
                  letterSpacing: 2,
                ),
              ),
              if (trx.voidReason.isNotEmpty)
                Text(
                  trx.voidReason,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: _red),
                ),
            ],
            _divider(),
            _line('Kode', trx.code.split(' || ').first),
            _line('Tanggal', fullDateTime(trx.time)),
            _line('Kasir', profile.name),
            _line('Pembayaran', trx.method.label),
            _divider(),
            for (final item in trx.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${item.qty} x ${rupiah(item.price)}',
                          style: const TextStyle(fontSize: 12, color: _muted),
                        ),
                        Text(rupiah(item.subtotal)),
                      ],
                    ),
                    if (item.returnedQty > 0)
                      Text(
                        'Retur ${item.returnedQty}',
                        style: const TextStyle(fontSize: 12, color: _red),
                      ),
                  ],
                ),
              ),
            _divider(),
            _line('Subtotal', rupiah(trx.subtotal)),
            if (trx.discount > 0)
              _line(
                trx.discountPercent > 0
                    ? 'Diskon (${trx.discountPercent}%)'
                    : 'Diskon',
                '-${rupiah(trx.discount)}',
                color: _red,
              ),
            if (trx.tax > 0) _line('PPN (${trx.taxPercent}%)', rupiah(trx.tax)),
            _line('Total', rupiah(trx.total), bold: true),
            if (trx.method.isCash) ...[
              _line('Bayar', rupiah(trx.paid)),
              _line('Kembali', rupiah(trx.change)),
            ] else
              _line('Dibayar pas', trx.method.label),
            if (trx.hasReturn && !trx.voided) ...[
              _divider(),
              _line('Retur (dikembalikan)', '-${rupiah(trx.refund)}', color: _red),
              _line('Total bersih', rupiah(trx.netTotal), bold: true),
            ],
            if (trx.note.isNotEmpty) ...[
              _divider(),
              Text(
                'Catatan: ${trx.note}',
                style: const TextStyle(fontSize: 12, color: _muted),
              ),
            ],
            _divider(),
            Text(
              footer,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
