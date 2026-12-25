import 'package:flutter/material.dart';
import '../theme/stryde_theme.dart';

class BodyMapWidget extends StatelessWidget {
  final bool isFront;
  final String selectedMuscle;
  final ValueChanged<String> onSelectMuscle;

  const BodyMapWidget({
    super.key,
    required this.isFront,
    required this.selectedMuscle,
    required this.onSelectMuscle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(190, 260),
            painter: _BodyPainter(isFront: isFront, selected: selectedMuscle),
          ),
          // Interactive hit zones
          if (isFront) ...[
            _zone(top: 50, left: 68, w: 54, h: 32, id: 'chest'),
            _zone(top: 46, left: 36, w: 30, h: 34, id: 'shoulders'),
            _zone(top: 46, left: 124, w: 30, h: 34, id: 'shoulders'),
            _zone(top: 82, left: 30, w: 26, h: 52, id: 'arms'),
            _zone(top: 82, left: 134, w: 26, h: 52, id: 'arms'),
            _zone(top: 86, left: 72, w: 46, h: 58, id: 'core'),
            _zone(top: 150, left: 64, w: 62, h: 98, id: 'legs'),
          ] else ...[
            _zone(top: 50, left: 62, w: 66, h: 86, id: 'back'),
            _zone(top: 46, left: 34, w: 30, h: 34, id: 'shoulders'),
            _zone(top: 46, left: 126, w: 30, h: 34, id: 'shoulders'),
            _zone(top: 82, left: 30, w: 26, h: 52, id: 'arms'),
            _zone(top: 82, left: 134, w: 26, h: 52, id: 'arms'),
            _zone(top: 142, left: 62, w: 66, h: 104, id: 'legs'),
          ],
        ],
      ),
    );
  }

  Widget _zone({
    required double top,
    required double left,
    required double w,
    required double h,
    required String id,
  }) {
    return Positioned(
      top: top,
      left: left,
      width: w,
      height: h,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => onSelectMuscle(id),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  final bool isFront;
  final String selected;
  const _BodyPainter({required this.isFront, required this.selected});

  Paint _fill(String id) => Paint()
    ..color = selected == id
        ? StrydeColors.accent
        : StrydeColors.lightGrey.withValues(alpha: 0.16)
    ..style = PaintingStyle.fill;

  Paint _stroke(String id) => Paint()
    ..color = selected == id
        ? StrydeColors.white
        : StrydeColors.lightGrey.withValues(alpha: 0.34)
    ..style = PaintingStyle.stroke
    ..strokeWidth = selected == id ? 1.5 : 1.0;

  void _drawRRect(Canvas c, Rect rect, double r, String id) {
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(r));
    c.drawRRect(rr, _fill(id));
    c.drawRRect(rr, _stroke(id));
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Head
    final headPaint = Paint()..color = StrydeColors.lightGrey.withValues(alpha: 0.14);
    final headStroke = Paint()
      ..color = StrydeColors.lightGrey.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(const Offset(95, 24), 16, headPaint);
    canvas.drawCircle(const Offset(95, 24), 16, headStroke);

    if (isFront) {
      _drawRRect(canvas, const Rect.fromLTWH(68, 50, 54, 32), 10, 'chest');
      _drawRRect(canvas, const Rect.fromLTWH(38, 48, 26, 30), 12, 'shoulders');
      _drawRRect(canvas, const Rect.fromLTWH(126, 48, 26, 30), 12, 'shoulders');
      _drawRRect(canvas, const Rect.fromLTWH(34, 82, 18, 50), 8, 'arms');
      _drawRRect(canvas, const Rect.fromLTWH(138, 82, 18, 50), 8, 'arms');
      _drawRRect(canvas, const Rect.fromLTWH(72, 86, 46, 58), 10, 'core');
      _drawRRect(canvas, const Rect.fromLTWH(65, 150, 26, 62), 10, 'legs');
      _drawRRect(canvas, const Rect.fromLTWH(99, 150, 26, 62), 10, 'legs');
      _drawRRect(canvas, const Rect.fromLTWH(69, 216, 18, 34), 7, 'legs');
      _drawRRect(canvas, const Rect.fromLTWH(103, 216, 18, 34), 7, 'legs');
    } else {
      final path = Path()
        ..moveTo(62, 50)
        ..lineTo(128, 50)
        ..lineTo(118, 98)
        ..lineTo(72, 98)
        ..close();
      canvas.drawPath(path, _fill('back'));
      canvas.drawPath(path, _stroke('back'));
      _drawRRect(canvas, const Rect.fromLTWH(71, 101, 48, 35), 9, 'back');
      _drawRRect(canvas, const Rect.fromLTWH(36, 48, 26, 30), 12, 'shoulders');
      _drawRRect(canvas, const Rect.fromLTWH(128, 48, 26, 30), 12, 'shoulders');
      _drawRRect(canvas, const Rect.fromLTWH(34, 82, 18, 50), 8, 'arms');
      _drawRRect(canvas, const Rect.fromLTWH(138, 82, 18, 50), 8, 'arms');
      _drawRRect(canvas, const Rect.fromLTWH(65, 142, 60, 28), 12, 'legs');
      _drawRRect(canvas, const Rect.fromLTWH(67, 174, 24, 42), 9, 'legs');
      _drawRRect(canvas, const Rect.fromLTWH(99, 174, 24, 42), 9, 'legs');
      _drawRRect(canvas, const Rect.fromLTWH(69, 220, 18, 30), 7, 'legs');
      _drawRRect(canvas, const Rect.fromLTWH(103, 220, 18, 30), 7, 'legs');
    }
  }

  @override
  bool shouldRepaint(covariant _BodyPainter oldDelegate) =>
      oldDelegate.isFront != isFront || oldDelegate.selected != selected;
}
