import 'package:flutter/material.dart';

import '../actions.dart';
import '../app_state.dart';
import '../theme/app_theme.dart';
import 'app_header.dart';
import 'app_sheet.dart';
import 'image_pick_box.dart';

// Menu profil (dibuka dari foto profil)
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
          final p = AppState.instance.profile;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: ProfileAvatar(radius: 40)),
              const SizedBox(height: 12),
              Text(
                p.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${p.role} • ${p.shop}',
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
                      p.address,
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
              const Divider(color: AppColors.outline),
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

// Ubah nama, toko, alamat, dan foto profil
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _key = GlobalKey<FormState>();
  late final _p = AppState.instance.profile;
  late final _name = TextEditingController(text: _p.name);
  late final _shop = TextEditingController(text: _p.shop);
  late final _address = TextEditingController(text: _p.address);
  late String? _photo = _p.photoPath;

  @override
  void dispose() {
    _name.dispose();
    _shop.dispose();
    _address.dispose();
    super.dispose();
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  void _submit() {
    if (!_key.currentState!.validate()) return;
    AppState.instance.saveProfile(
      _p.copyWith(
        name: _name.text.trim(),
        shop: _shop.text.trim(),
        address: _address.text.trim(),
        photoPath: _photo,
        clearPhoto: _photo == null,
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
        key: _key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePickBox(
              circle: true,
              path: _photo,
              label: 'Foto',
              onChanged: (v) => setState(() => _photo = v),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama'),
              validator: (v) => _required(v, 'Nama'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _shop,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama toko'),
              validator: (v) => _required(v, 'Nama toko'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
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
