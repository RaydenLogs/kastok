import 'package:flutter/material.dart';

import '../../core/theme/accent_options.dart';
import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';

/// Kisi pemilih warna aplikasi: warna siap pakai dan "Pilih warna" (kustom).
/// Ditampilkan di dalam sheet Tema.
class AccentGrid extends StatelessWidget {
  const AccentGrid({super.key});

  Future<void> _pickCustom(BuildContext context) async {
    final state = AppState.instance;
    final picked = await showDialog<Color>(
      context: context,
      builder: (_) => _ColorPickerDialog(initial: state.customAccent),
    );
    if (picked != null) {
      await state.setAccent(kCustomAccentId, custom: picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return LayoutBuilder(
          builder: (context, constraints) {
            const columns = 4;
            const gap = 8.0;
            final itemWidth =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: 18,
              children: [
                for (final option in kAccentOptions)
                  SizedBox(
                    width: itemWidth,
                    child: _Swatch(
                      label: option.label,
                      selected: state.accentId == option.id,
                      color: option.color,
                      mono: option.id == 'mono',
                      onTap: () => state.setAccent(option.id),
                    ),
                  ),
                SizedBox(
                  width: itemWidth,
                  child: _Swatch(
                    label: 'Pilih warna',
                    selected: state.accentId == kCustomAccentId,
                    color: state.accentId == kCustomAccentId
                        ? state.customAccent
                        : null,
                    custom: true,
                    onTap: () => _pickCustom(context),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Tombol warna bulat dengan label; cincin dan centang menandai pilihan aktif.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    this.mono = false,
    this.custom = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color; // null pada tombol kustom yang belum dipilih
  final bool mono; // Setengah hitam, setengah putih
  final bool custom;

  @override
  Widget build(BuildContext context) {
    final fill = color;
    final iconColor = (fill ?? Colors.white).computeLuminance() > 0.5
        ? const Color(0xFF2B1D12)
        : Colors.white;

    Widget circle = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: mono ? null : fill,
        gradient: mono
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.black, Colors.black, Colors.white, Colors.white],
                stops: [0, 0.5, 0.5, 1],
              )
            : (fill == null
                  ? const SweepGradient(
                      colors: [
                        Color(0xFFE53935),
                        Color(0xFFFFB800),
                        Color(0xFF2E9E5B),
                        Color(0xFF29B6F6),
                        Color(0xFF8E44AD),
                        Color(0xFFE53935),
                      ],
                    )
                  : null),
        border: Border.all(color: AppColors.outlineOn(context)),
      ),
      child: selected
          ? Icon(
              custom ? Icons.edit_rounded : Icons.check_rounded,
              color: mono ? Colors.grey : iconColor,
              size: 22,
            )
          : (custom
                ? const Icon(
                    Icons.colorize_rounded,
                    color: Colors.white,
                    size: 20,
                  )
                : null),
    );

    // Cincin luar untuk pilihan aktif
    circle = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.textOn(context) : Colors.transparent,
          width: 2,
        ),
      ),
      child: circle,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          circle,
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected
                  ? AppColors.textOn(context)
                  : AppColors.mutedOn(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog "Pilih warna": tiga slider (corak, kejenuhan, kecerahan) dengan pratinjau dan kode hex.
class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({required this.initial});

  final Color initial;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);

  String get _hex =>
      '#${(_hsv.toColor().toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  @override
  Widget build(BuildContext context) {
    final color = _hsv.toColor();
    return AlertDialog(
      title: const Text('Pilih warna'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outlineOn(context)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _hex,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: AppColors.textOn(context),
              ),
            ),
            const SizedBox(height: 16),
            _GradientSlider(
              label: 'Corak',
              value: _hsv.hue,
              max: 360,
              colors: [
                for (var h = 0; h <= 360; h += 60)
                  HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
              ],
              onChanged: (v) => setState(() => _hsv = _hsv.withHue(v)),
            ),
            _GradientSlider(
              label: 'Kejenuhan',
              value: _hsv.saturation,
              colors: [
                _hsv.withSaturation(0).toColor(),
                _hsv.withSaturation(1).toColor(),
              ],
              onChanged: (v) => setState(() => _hsv = _hsv.withSaturation(v)),
            ),
            _GradientSlider(
              label: 'Kecerahan',
              value: _hsv.value,
              colors: [
                _hsv.withValue(0).toColor(),
                _hsv.withValue(1).toColor(),
              ],
              onChanged: (v) => setState(() => _hsv = _hsv.withValue(v)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size(110, 48)),
          ),
          onPressed: () => Navigator.pop(context, color),
          child: const Text('Terapkan'),
        ),
      ],
    );
  }
}

/// Slider dengan latar gradien warna sebagai pengganti garis trek.
class _GradientSlider extends StatelessWidget {
  const _GradientSlider({
    required this.label,
    required this.value,
    required this.colors,
    required this.onChanged,
    this.max = 1,
  });

  final String label;
  final double value;
  final double max;
  final List<Color> colors;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedOn(context),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 28,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  gradient: LinearGradient(colors: colors),
                  border: Border.all(color: AppColors.outlineOn(context)),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 14,
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  thumbColor: Colors.white,
                  overlayColor: Colors.black12,
                ),
                child: Slider(
                  value: value.clamp(0.0, max),
                  max: max,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}
