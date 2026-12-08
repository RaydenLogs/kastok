import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import '../widgets/image_pick_box.dart';

/// Halaman Pengaturan Toko: nama, alamat, telepon, logo struk, catatan kaki, dan mata uang.
class StoreSettingsScreen extends StatefulWidget {
  const StoreSettingsScreen({super.key});

  @override
  State<StoreSettingsScreen> createState() => _StoreSettingsScreenState();
}

class _StoreSettingsScreenState extends State<StoreSettingsScreen> {
  late final TextEditingController _shopController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _footerController;
  late final TextEditingController _currencyController;

  String? _logoPath;
  bool _showLogo = false;

  @override
  void initState() {
    super.initState();
    final p = AppState.instance.profile;
    _shopController = TextEditingController(text: p.shop);
    _addressController = TextEditingController(text: p.address);
    _phoneController = TextEditingController(text: p.phone);
    _footerController = TextEditingController(text: p.receiptFooter);
    _currencyController = TextEditingController(text: p.currencySymbol);
    _logoPath = p.receiptLogoPath;
    _showLogo = p.showReceiptLogo;
  }

  @override
  void dispose() {
    _shopController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _footerController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  void _save() {
    final shop = _shopController.text.trim();
    if (shop.isEmpty) {
      showSnack('Nama toko wajib diisi', error: true);
      return;
    }
    final currency = _currencyController.text.trim();
    final current = AppState.instance.profile;
    AppState.instance.saveProfile(
      current.copyWith(
        shop: shop,
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        receiptFooter: _footerController.text.trim(),
        receiptLogoPath: _logoPath,
        clearReceiptLogo: _logoPath == null,
        showReceiptLogo: _showLogo,
        currencySymbol: currency.isEmpty ? 'Rp' : currency,
      ),
    );
    Navigator.pop(context);
    showSnack('Pengaturan toko disimpan');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan Toko',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _SectionCard(
              title: 'Identitas Toko di Struk',
              children: [
                TextField(
                  controller: _shopController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Toko',
                    prefixIcon: Icon(Icons.storefront_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _addressController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Alamat Toko',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Telepon (opsional)',
                    hintText: 'Contoh: 0812-3456-7890',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Tampilan & Catatan Struk',
              children: [
                ImagePickBox(
                  path: _logoPath,
                  label: 'Logo Struk (opsional)',
                  onChanged: (path) => setState(() => _logoPath = path),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Tampilkan logo di struk digital',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Menggunakan logo di atas (atau foto profil jika kosong)',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedOn(context),
                    ),
                  ),
                  value: _showLogo,
                  onChanged: (v) => setState(() => _showLogo = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _footerController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Kaki Struk',
                    hintText: 'Contoh: Terima kasih telah berbelanja!',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _currencyController,
                  decoration: const InputDecoration(
                    labelText: 'Simbol Mata Uang',
                    hintText: 'Default: Rp',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Simpan Pengaturan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineOn(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
