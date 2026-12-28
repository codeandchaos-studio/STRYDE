import 'dart:ui';
import 'package:flutter/material.dart';

class StrydeColors {
  static const Color bg = Color(0xFF0A0B0A);
  static const Color surface = Color(0xFF171917);
  static const Color surfaceGlass = Color(0xB3171917);
  static const Color surfaceStrong = Color(0xD6171917);
  static const Color darkGrey = Color(0xFF5E625F);
  static const Color lightGrey = Color(0xFFB3BCB5);
  static const Color white = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFF7FFA88);
  static const Color accentInk = Color(0xFF0A0B0A);
  static const Color accentDim = Color(0x247FFA88);
  static const Color accentBorder = Color(0x6E7FFA88);
  static const Color border = Color(0x18FFFFFF);
  static const Color borderStrong = Color(0x2BFFFFFF);
  static const Color warn = Color(0xFFE0B965);
  static const Color danger = Color(0xFFD66558);
}

ThemeData buildStrydeTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: StrydeColors.bg,
    colorScheme: const ColorScheme.dark(
      surface: StrydeColors.surface,
      primary: StrydeColors.accent,
      onPrimary: StrydeColors.accentInk,
      secondary: StrydeColors.lightGrey,
      onSecondary: StrydeColors.accentInk,
      onSurface: StrydeColors.white,
    ),
    fontFamily: 'Roboto',
    splashFactory: InkSparkle.splashFactory,
  );
}

class AmbientGlowBackdrop extends StatefulWidget {
  final Widget child;
  const AmbientGlowBackdrop({super.key, required this.child});

  @override
  State<AmbientGlowBackdrop> createState() => _AmbientGlowBackdropState();
}

class _AmbientGlowBackdropState extends State<AmbientGlowBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: StrydeColors.bg)),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final t = _ctrl.value;
              return Stack(
                children: [
                  Positioned(
                    top: -40 + (t * 36),
                    left: -70 + (t * 44),
                    child: _glowOrb(240, StrydeColors.accent.withValues(alpha: 0.10)),
                  ),
                  Positioned(
                    bottom: 20 - (t * 40),
                    right: -80 + (t * 30),
                    child: _glowOrb(220, StrydeColors.lightGrey.withValues(alpha: 0.08)),
                  ),
                ],
              );
            },
          ),
        ),
        RepaintBoundary(child: widget.child),
      ],
    );
  }

  Widget _glowOrb(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class GlassSurface extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool highlighted;
  final double blur;
  final Color? color;

  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.margin,
    this.highlighted = false,
    this.blur = 14,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = color ??
        (highlighted
            ? const Color(0x227FFA88)
            : StrydeColors.surfaceGlass);
    final borderColor =
        highlighted ? StrydeColors.accentBorder : StrydeColors.border;

    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: borderColor, width: 1),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: highlighted
                    ? [
                        StrydeColors.accent.withValues(alpha: 0.16),
                        StrydeColors.surface.withValues(alpha: 0.80),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.06),
                        StrydeColors.surface.withValues(alpha: 0.78),
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: highlighted
                      ? StrydeColors.accent.withValues(alpha: 0.07)
                      : Colors.black.withValues(alpha: 0.30),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class SpringTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const SpringTap({super.key, required this.child, this.onTap, this.scale = 0.94});

  @override
  State<SpringTap> createState() => _SpringTapState();
}

class _SpringTapState extends State<SpringTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

class StrydePrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final EdgeInsetsGeometry padding;

  const StrydePrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
  });

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      scale: 0.95,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: StrydeColors.accent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: StrydeColors.accent.withValues(alpha: 0.25),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: StrydeColors.accentInk),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                color: StrydeColors.accentInk,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StrydeGhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool active;
  final EdgeInsetsGeometry padding;

  const StrydeGhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.active = false,
    this.padding = const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
  });

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      scale: 0.93,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: padding,
        decoration: BoxDecoration(
          color: active ? StrydeColors.accent : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? StrydeColors.accent : StrydeColors.borderStrong,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? StrydeColors.accentInk : StrydeColors.white,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class StrydeTag extends StatelessWidget {
  final String text;
  final bool solid;
  final bool accented;
  const StrydeTag(this.text, {super.key, this.solid = false, this.accented = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: solid
            ? StrydeColors.accent
            : (accented ? StrydeColors.accentDim : Colors.white.withValues(alpha: 0.07)),
        borderRadius: BorderRadius.circular(8),
        border: accented && !solid ? Border.all(color: StrydeColors.accentBorder) : null,
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: solid
              ? StrydeColors.accentInk
              : (accented ? StrydeColors.accent : StrydeColors.lightGrey),
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool accentFill;
  final double size;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.accentFill = false,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      scale: 0.90,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: size,
            height: size - 2,
            decoration: BoxDecoration(
              color: accentFill ? StrydeColors.accent : const Color(0x8A0A0B0A),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: accentFill ? StrydeColors.accent : StrydeColors.borderStrong,
              ),
            ),
            child: Icon(
              icon,
              size: 19,
              color: accentFill ? StrydeColors.accentInk : StrydeColors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class LaurelLockup extends StatelessWidget {
  final String title;
  final String subtitle;
  const LaurelLockup({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomPaint(
                size: Size(24, 48),
                painter: _LaurelPainter(left: true),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: StrydeColors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const CustomPaint(
                size: Size(24, 48),
                painter: _LaurelPainter(left: false),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, color: StrydeColors.lightGrey),
          ),
        ],
      ),
    );
  }
}

class _LaurelPainter extends CustomPainter {
  final bool left;
  const _LaurelPainter({required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final stem = Paint()
      ..color = StrydeColors.lightGrey.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final leafAccent = Paint()
      ..color = StrydeColors.accent.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final leafMuted = Paint()
      ..color = StrydeColors.lightGrey.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    if (!left) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final path = Path()
      ..moveTo(size.width * 0.85, size.height * 0.92)
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.70,
        size.width * 0.42,
        size.height * 0.30,
        size.width * 0.85,
        size.height * 0.08,
      );
    canvas.drawPath(path, stem);

    final centers = [
      (Offset(size.width * 0.50, size.height * 0.25), -0.35, true),
      (Offset(size.width * 0.36, size.height * 0.45), -0.15, false),
      (Offset(size.width * 0.42, size.height * 0.65), 0.15, false),
      (Offset(size.width * 0.64, size.height * 0.82), 0.40, true),
    ];

    for (final (center, angle, isAcc) in centers) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 7.5, height: 11.5),
        isAcc ? leafAccent : leafMuted,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LaurelPainter oldDelegate) => oldDelegate.left != left;
}

class CascadeEntry extends StatelessWidget {
  final Widget child;
  final int index;
  const CascadeEntry({super.key, required this.child, required this.index});

  @override
  Widget build(BuildContext context) {
    final delayMs = (index * 45).clamp(0, 320);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 340 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, v, ch) {
        final t = ((v - (delayMs / (340 + delayMs))) / (340 / (340 + delayMs))).clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: ch,
          ),
        );
      },
      child: child,
    );
  }
}

class CountUpNumber extends StatelessWidget {
  final double value;
  final String suffix;
  final int decimals;
  final TextStyle style;

  const CountUpNumber({
    super.key,
    required this.value,
    this.suffix = '',
    this.decimals = 0,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        final txt = decimals > 0 ? v.toStringAsFixed(decimals) : v.round().toString();
        return Text('$txt$suffix', style: style);
      },
    );
  }
}

class InputFieldBox extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;

  const InputFieldBox({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.7,
            color: StrydeColors.lightGrey,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: StrydeColors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: StrydeColors.darkGrey),
            filled: true,
            fillColor: StrydeColors.bg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: StrydeColors.borderStrong),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: StrydeColors.accent, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }
}
