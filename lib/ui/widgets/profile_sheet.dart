import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../navigation/app_navigator.dart';
import 'app_header.dart';
import 'app_sheet.dart';
import 'image_pick_box.dart';

/// Bottom sheet menu profil pengguna.
class ProfileSheet extends StatelessWidget {
  const ProfileSheet({super.key});

  void _soon(BuildContext context) {
    Navigator.pop(context);
    showSnack('Segera hadir');
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Profil',
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final profile = AppState.instance.profile;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: ProfileAvatar(radius: 40)),
              const SizedBox(height: 12),
              Text(
                profile.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOn(context),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${profile.role} • ${profile.shop}',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedOn(context)),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: AppColors.orange,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      profile.address,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedOn(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: AppColors.outlineOn(context)),
              _MenuRow(
                icon: Icons.edit_rounded,
                label: 'Edit Profil',
                onTap: () {
                  Navigator.pop(context);
                  openEditProfile();
                },
              ),
              _MenuRow(
                icon: Icons.storefront_rounded,
                label: 'Pengaturan Toko',
                onTap: () => _soon(context),
              ),
              _MenuRow(
                icon: Icons.lock_outline_rounded,
                label: 'Ganti PIN',
                onTap: () => _soon(context),
              ),
              _MenuRow(
                icon: Icons.help_outline_rounded,
                label: 'Bantuan',
                onTap: () => _soon(context),
              ),
              _MenuRow(
                icon: Icons.logout_rounded,
                label: 'Keluar',
                danger: true,
                onTap: () {
                  Navigator.pop(context);
                  confirmLogout();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.textOn(context);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: danger ? AppColors.dangerSoft : AppColors.orangeSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: danger ? AppColors.danger : AppColors.orange,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.w600, color: color),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.mutedOn(context),
      ),
    );
  }
}

/// Bottom sheet untuk mengubah nama kasir, nama toko, alamat, dan foto profil.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _profile = AppState.instance.profile;
  late final _nameCtrl = TextEditingController(text: _profile.name);
  late final _shopCtrl = TextEditingController(text: _profile.shop);
  late final _addressCtrl = TextEditingController(text: _profile.address);
  late String? _photoPath = _profile.photoPath;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shopCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) =>
      (value == null || value.trim().isEmpty) ? '$label wajib diisi' : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    AppState.instance.saveProfile(
      _profile.copyWith(
        name: _nameCtrl.text.trim(),
        shop: _shopCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        photoPath: _photoPath,
        clearPhoto: _photoPath == null,
      ),
    );
    Navigator.pop(context);
    showSnack('Profil diperbarui');
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Edit Profil',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePickBox(
              circle: true,
              path: _photoPath,
              label: 'Foto',
              onChanged: (value) => setState(() => _photoPath = value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama'),
              validator: (v) => _required(v, 'Nama'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _shopCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama toko'),
              validator: (v) => _required(v, 'Nama toko'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Alamat toko'),
              validator: (v) => _required(v, 'Alamat'),
            ),
            const SizedBox(height: 22),
            FilledButton(onPressed: _submit, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
