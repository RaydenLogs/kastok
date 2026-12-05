import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../state/security_state.dart';

/// Warna tulisan pada tombol putih: warna aksen, digelapkan seperlunya agar tetap terbaca di atas putih.
Color securityInk() {
  var color = AppColors.orange;
  if (color.computeLuminance() > 0.30) color = AppColors.orangeDeep;
  if (color.computeLuminance() > 0.30) color = AppColors.text;
  return color;
}

/// Halaman dengan latar warna aksen untuk semua layar sandi.
class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key, required this.child, this.showBack = false});

  final Widget child;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.orange,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.orange, AppColors.orangeDeep],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: child),
              if (showBack)
                Positioned(
                  top: 4,
                  left: 4,
                  child: IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikon gembok putih, judul, dan keterangan di bagian atas layar sandi.
class SecurityHeader extends StatelessWidget {
  const SecurityHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.lock_rounded,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 34, color: securityInk()),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.onAccent,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              color: AppColors.onAccent.withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tombol putih bertulisan warna aksen (dipakai di semua layar sandi).
class WhiteButton extends StatelessWidget {
  const WhiteButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ink = securityInk();
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? Colors.white.withValues(alpha: 0.6)
                : Colors.white,
          ),
          foregroundColor: WidgetStatePropertyAll(ink),
          overlayColor: WidgetStatePropertyAll(ink.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(label),
          ],
        ),
      ),
    );
  }
}

/// Isian sandi sesuai mode (PIN, pola, atau password) di atas latar aksen.
/// [onSubmit] mengembalikan pesan galat, atau `null` jika sandi diterima.
class CredentialEntry extends StatefulWidget {
  const CredentialEntry({
    super.key,
    required this.mode,
    required this.onSubmit,
    this.message,
    this.disabled = false,
    this.submitLabel = 'Buka',
  });

  final SecurityMode mode;
  final Future<String?> Function(String value) onSubmit;
  final String? message; // Pesan tetap dari induk (mis. info hitung mundur)
  final bool disabled;
  final String submitLabel;

  @override
  State<CredentialEntry> createState() => _CredentialEntryState();
}

class _CredentialEntryState extends State<CredentialEntry> {
  String _pin = '';
  List<int> _nodes = [];
  Offset? _pointer;
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(String value) async {
    if (_busy || widget.disabled) return;
    setState(() => _busy = true);
    final error = await widget.onSubmit(value);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      if (error != null) {
        _pin = '';
        _nodes = [];
        _pointer = null;
        _passwordCtrl.clear();
      }
    });
    if (error != null) HapticFeedback.vibrate();
  }

  // ---- PIN ----
  void _onDigit(String digit) {
    if (_busy || widget.disabled || _pin.length >= kPinLength) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length == kPinLength) _submit(_pin);
  }

  void _onBackspace() {
    if (_busy || widget.disabled || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  // ---- Pola ----
  void _trackPattern(Offset position, double size) {
    final cell = size / 3;
    for (var i = 0; i < 9; i++) {
      final center = Offset((i % 3 + 0.5) * cell, (i ~/ 3 + 0.5) * cell);
      if ((position - center).distance <= cell * 0.32 && !_nodes.contains(i)) {
        _nodes = [..._nodes, i];
        HapticFeedback.selectionClick();
        break;
      }
    }
    _pointer = position;
  }

  void _endPattern() {
    final nodes = _nodes;
    setState(() => _pointer = null);
    if (nodes.isEmpty) return;
    _submit(nodes.join('-'));
  }

  Widget _messageLine() {
    final text = widget.message ?? _error;
    return SizedBox(
      height: 44,
      child: Center(
        child: text == null
            ? null
            : Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onAccent,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.mode) {
      SecurityMode.pin => _buildPin(),
      SecurityMode.pattern => _buildPattern(),
      SecurityMode.password => _buildPassword(),
    };
  }

  Widget _buildPin() {
    final ink = securityInk();
    Widget key(String label) => _RoundKey(
      onTap: () => _onDigit(label),
      child: Text(
        label,
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: ink),
      ),
    );
    Widget row(List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 18),
            children[i],
          ],
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < kPinLength; i++)
              Container(
                width: 16,
                height: 16,
                margin: const EdgeInsets.symmetric(horizontal: 7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length ? Colors.white : Colors.transparent,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
          ],
        ),
        _messageLine(),
        row([key('1'), key('2'), key('3')]),
        row([key('4'), key('5'), key('6')]),
        row([key('7'), key('8'), key('9')]),
        row([
          const SizedBox(width: 72, height: 72),
          key('0'),
          _RoundKey(
            onTap: _onBackspace,
            child: Icon(Icons.backspace_outlined, color: ink, size: 26),
          ),
        ]),
      ],
    );
  }

  Widget _buildPattern() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _messageLine(),
        LayoutBuilder(
          builder: (context, constraints) {
            final size = (constraints.maxWidth.isFinite &&
                    constraints.maxWidth < 300)
                ? constraints.maxWidth
                : 300.0;
            return SizedBox(
              width: size,
              height: size,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  if (_busy || widget.disabled) return;
                  setState(() {
                    _nodes = [];
                    _error = null;
                    _trackPattern(details.localPosition, size);
                  });
                },
                onPanUpdate: (details) {
                  if (_busy || widget.disabled) return;
                  setState(() => _trackPattern(details.localPosition, size));
                },
                onPanEnd: (_) => _endPattern(),
                onPanCancel: () => setState(() {
                  _nodes = [];
                  _pointer = null;
                }),
                child: CustomPaint(
                  painter: _PatternPainter(
                    nodes: _nodes,
                    pointer: _pointer,
                    ink: securityInk(),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPassword() {
    final ink = securityInk();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscure,
            enabled: !widget.disabled,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: _submit,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Password',
              hintStyle: TextStyle(color: ink.withValues(alpha: 0.5)),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: ink,
                ),
              ),
            ),
          ),
          _messageLine(),
          WhiteButton(
            label: widget.submitLabel,
            onPressed: (_busy || widget.disabled)
                ? null
                : () => _submit(_passwordCtrl.text),
          ),
        ],
      ),
    );
  }
}

/// Tombol keypad bulat putih.
class _RoundKey extends StatelessWidget {
  const _RoundKey({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 72, height: 72, child: Center(child: child)),
      ),
    );
  }
}

/// Menggambar kisi 3×3, titik terpilih, dan garis pola berwarna putih.
class _PatternPainter extends CustomPainter {
  _PatternPainter({
    required this.nodes,
    required this.pointer,
    required this.ink,
  });

  final List<int> nodes;
  final Offset? pointer;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 3;
    Offset center(int i) => Offset((i % 3 + 0.5) * cell, (i ~/ 3 + 0.5) * cell);

    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    if (nodes.isNotEmpty) {
      final path = Path()..moveTo(center(nodes.first).dx, center(nodes.first).dy);
      for (final n in nodes.skip(1)) {
        path.lineTo(center(n).dx, center(n).dy);
      }
      if (pointer != null) path.lineTo(pointer!.dx, pointer!.dy);
      canvas.drawPath(path, line);
    }

    final white = Paint()..color = Colors.white;
    final halo = Paint()..color = Colors.white.withValues(alpha: 0.28);
    final core = Paint()..color = ink;
    for (var i = 0; i < 9; i++) {
      final c = center(i);
      if (nodes.contains(i)) {
        canvas.drawCircle(c, 28, halo);
        canvas.drawCircle(c, 17, white);
        canvas.drawCircle(c, 6, core);
      } else {
        canvas.drawCircle(c, 10, white);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) => true;
}
