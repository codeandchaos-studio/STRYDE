import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/plan_engine.dart';
import '../data/stryde_store.dart';
import '../theme/stryde_theme.dart';

class StrydeSplashScreen extends StatefulWidget {
  final VoidCallback onDone;
  const StrydeSplashScreen({super.key, required this.onDone});

  @override
  State<StrydeSplashScreen> createState() => _StrydeSplashScreenState();
}

class _StrydeSplashScreenState extends State<StrydeSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        widget.onDone();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double _prog(double t, double startMs, double durMs) =>
      ((t - startMs) / durMs).clamp(0.0, 1.0);

  double _easeOutCubic(double x) => 1.0 - math.pow(1.0 - x, 3).toDouble();
  double _easeOutQuint(double x) => 1.0 - math.pow(1.0 - x, 5).toDouble();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StrydeColors.bg,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value * 3000.0;
          final haloIn = _easeOutCubic(_prog(t, 0, 1400));
          final haloPulse = math.sin(((t - 1000) / 2000).clamp(0.0, 1.0) * math.pi) * 0.08;
          final haloOp = (0.14 * haloIn + haloPulse).clamp(0.0, 0.35);

          final wmP = _easeOutQuint(_prog(t, 1720, 560));
          final tgP = _easeOutCubic(_prog(t, 1980, 480));

          return Stack(
            children: [
              // Subtle centered lemon-green halo (no image)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(0, -48),
                      child: Transform.scale(
                        scale: 0.58 + 0.52 * haloIn,
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                StrydeColors.accent.withValues(alpha: haloOp),
                                StrydeColors.accent.withValues(alpha: haloOp * 0.25),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.45, 0.78],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 210,
                        height: 210,
                        child: CustomPaint(
                          painter: _StrydeCrestPainter(timeMs: t),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Opacity(
                        opacity: wmP,
                        child: Transform.translate(
                          offset: Offset(0, (1 - wmP) * 14),
                          child: Text(
                            'STRYDE',
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 9.8 - (3.8 * wmP),
                              color: StrydeColors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: tgP,
                        child: Transform.translate(
                          offset: Offset(0, (1 - tgP) * 10),
                          child: const Text(
                            'Your Strength, Your Story.',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: StrydeColors.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StrydeCrestPainter extends CustomPainter {
  final double timeMs;
  const _StrydeCrestPainter({required this.timeMs});

  double _prog(double start, double dur) => ((timeMs - start) / dur).clamp(0.0, 1.0);
  double _easeOutCubic(double x) => 1.0 - math.pow(1.0 - x, 3).toDouble();
  double _easeOutQuint(double x) => 1.0 - math.pow(1.0 - x, 5).toDouble();
  double _easeOutBack(double x, [double s = 1.45]) {
    final c = s + 1.0;
    return 1.0 + c * math.pow(x - 1.0, 3).toDouble() + s * math.pow(x - 1.0, 2).toDouble();
  }

  void _drawLeaf(Canvas canvas, Path path, Offset pivot, double scale, double rotDeg, double opacity) {
    if (opacity <= 0.01) return;
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(rotDeg * math.pi / 180.0);
    canvas.scale(scale);
    canvas.translate(-pivot.dx, -pivot.dy);
    canvas.drawPath(
      path,
      Paint()..color = StrydeColors.white.withValues(alpha: opacity.clamp(0.0, 1.0)),
    );
    canvas.restore();
  }

  Path _qLeaf(double x0, double y0, double cx1, double cy1, double x1, double y1, double cx2, double cy2) {
    return Path()
      ..moveTo(x0, y0)
      ..quadraticBezierTo(cx1, cy1, x1, y1)
      ..quadraticBezierTo(cx2, cy2, x0, y0)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 256.0;
    canvas.save();
    canvas.scale(scale);

    final t = timeMs;

    // 1. Symmetrical sweeping guide arcs (0.98s -> 1.88s)
    final arcDraw = _easeOutQuint(_prog(980, 720));
    final arcFadeOut = 1.0 - _prog(1850, 480);
    final arcOp = ((arcDraw * 1.6).clamp(0.0, 1.0) * arcFadeOut) * 0.85;
    if (arcOp > 0.01) {
      final arcPaint = Paint()
        ..color = StrydeColors.accent.withValues(alpha: arcOp)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;

      final leftArc = Path()
        ..moveTo(116, 212)
        ..cubicTo(62, 204, 28, 168, 33, 116);
      final rightArc = Path()
        ..moveTo(140, 212)
        ..cubicTo(194, 204, 228, 168, 223, 116);

      for (final p in [leftArc, rightArc]) {
        for (final m in p.computeMetrics()) {
          canvas.drawPath(m.extractPath(0, m.length * arcDraw), arcPaint);
        }
      }
    }

    // 2. Chevron & Barbell lift motion
    const barStartY = 64.0;
    double chevY = 48.0;
    double chevOp = 1.0;
    double barY = barStartY;
    double barOp = 0.0;
    double plateTilt = 0.0;

    if (t < 360) {
      final en = _easeOutCubic(_prog(0, 360));
      barOp = en * 0.92;
      barY = barStartY + (1.0 - en) * 14.0;
      chevOp = _easeOutCubic(_prog(40, 260));
      chevY = 26.0 + _easeOutCubic(_prog(40, 320)) * 30.0;
    } else {
      barOp = 1.0;
      chevOp = 1.0;
      final pc = _prog(360, 760);
      final pb = _prog(400, 820);
      chevY = 56.0 * (1.0 - _easeOutBack(pc, 1.15));
      barY = barStartY * (1.0 - _easeOutBack(pb, 0.9));
      plateTilt = math.sin(pb * math.pi) * 3.2;
    }

    // 3. Tension beam connecting ^ apex to barbell shaft while lifting
    final beamOp = (_prog(320, 120) * (1.0 - _prog(960, 220))).clamp(0.0, 1.0) * 0.9;
    if (beamOp > 0.01) {
      canvas.drawLine(
        Offset(128, 56 + chevY),
        Offset(128, 100 + barY),
        Paint()
          ..color = StrydeColors.accent.withValues(alpha: beamOp * 0.35)
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(128, 56 + chevY),
        Offset(128, 100 + barY),
        Paint()
          ..color = StrydeColors.accent.withValues(alpha: beamOp)
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // 4. Barbell & weights (with subtle inertia flex)
    if (barOp > 0.01) {
      final barPaint = Paint()..color = StrydeColors.white.withValues(alpha: barOp);
      canvas.save();
      canvas.translate(0, barY);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(42, 94, 172, 16), const Radius.circular(8)), barPaint);

      canvas.save();
      canvas.translate(96, 102);
      canvas.rotate(-plateTilt * math.pi / 180.0);
      canvas.translate(-96, -102);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(72, 62, 24, 80), const Radius.circular(9)), barPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(48, 76, 18, 52), const Radius.circular(7)), barPaint);
      canvas.restore();

      canvas.save();
      canvas.translate(160, 102);
      canvas.rotate(plateTilt * math.pi / 180.0);
      canvas.translate(-160, -102);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(160, 62, 24, 80), const Radius.circular(9)), barPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(190, 76, 18, 52), const Radius.circular(7)), barPaint);
      canvas.restore();

      canvas.restore();
    }

    // 5. Symmetrical laurel leaves (4 pairs forming bottom -> top)
    final p1 = _prog(1020, 400);
    final p2 = _prog(1180, 400);
    final p3 = _prog(1340, 400);
    final p4 = _prog(1500, 400);

    final leafDefs = [
      (_qLeaf(111, 212, 98.2, 196.2, 76.1, 203.3, 92.3, 219.9), const Offset(111, 212), p1, 1.0),
      (_qLeaf(145, 212, 163.7, 219.9, 179.9, 203.3, 157.8, 196.2), const Offset(145, 212), p1, -1.0),
      (_qLeaf(75, 203, 68.7, 183.3, 45.1, 181.3, 54.4, 203.1), const Offset(75, 203), p2, 1.0),
      (_qLeaf(181, 203, 201.6, 203.1, 210.9, 181.3, 187.3, 183.3), const Offset(181, 203), p2, -1.0),
      (_qLeaf(48, 181, 50.6, 160.8, 30.6, 148.3, 29.8, 171.8), const Offset(48, 181), p3, 1.0),
      (_qLeaf(208, 181, 226.2, 171.8, 225.4, 148.3, 205.4, 160.8), const Offset(208, 181), p3, -1.0),
      (_qLeaf(35, 147, 45.7, 131.8, 33.8, 114.0, 23.3, 132.5), const Offset(35, 147), p4, 1.0),
      (_qLeaf(221, 147, 232.7, 132.5, 222.2, 114.0, 210.3, 131.8), const Offset(221, 147), p4, -1.0),
    ];

    for (final l in leafDefs) {
      final pv = l.$3;
      if (pv > 0) {
        final s = _easeOutBack(pv, 1.5);
        final rot = (1.0 - _easeOutCubic(pv)) * 28.0 * l.$4;
        _drawLeaf(canvas, l.$1, l.$2, s, rot, (pv * 2.4).clamp(0.0, 1.0));
      }
    }

    // 6. Green ^ Chevron pulling upward
    if (chevOp > 0.01) {
      canvas.save();
      canvas.translate(0, chevY);
      final chevPath = Path()
        ..moveTo(128, 32)
        ..lineTo(155, 59)
        ..lineTo(143, 71)
        ..lineTo(128, 56)
        ..lineTo(113, 71)
        ..lineTo(101, 59)
        ..close();
      canvas.drawPath(
        chevPath,
        Paint()
          ..color = StrydeColors.accent.withValues(alpha: chevOp * 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawPath(chevPath, Paint()..color = StrydeColors.accent.withValues(alpha: chevOp));
      canvas.restore();
    }

    // 7. Bottom green anchor dot
    final dotP = _prog(0, 420);
    if (dotP > 0) {
      final ds = _easeOutBack(dotP, 1.8);
      canvas.save();
      canvas.translate(128, 214);
      canvas.scale(ds);
      canvas.drawCircle(
        Offset.zero,
        10,
        Paint()..color = StrydeColors.accent.withValues(alpha: (dotP * 3).clamp(0.0, 1.0)),
      );
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StrydeCrestPainter oldDelegate) => oldDelegate.timeMs != timeMs;
}

class OnboardingFlow extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onComplete;
  const OnboardingFlow({super.key, required this.store, required this.onComplete});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0;
  bool _goingBack = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _targetWeightCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.store;
    if (s.startDate.isEmpty) s.startDate = s.currentIsoDate;
    _nameCtrl = TextEditingController(text: s.name);
    _heightCtrl = TextEditingController(text: s.heightCm.round().toString());
    _weightCtrl = TextEditingController(text: s.toDisplayWeight(s.weightKg).toString());
    _targetWeightCtrl = TextEditingController(text: s.toDisplayWeight(s.targetWeightKg).toString());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  void _syncStepDrafts() {
    final s = widget.store;
    s.name = _nameCtrl.text.trim();
    final h = double.tryParse(_heightCtrl.text);
    final w = double.tryParse(_weightCtrl.text);
    final tw = double.tryParse(_targetWeightCtrl.text);
    if (h != null && h > 100) s.heightCm = h;
    if (w != null && w > 20) s.weightKg = s.fromDisplayWeight(w);
    if (tw != null && tw > 20) s.targetWeightKg = s.fromDisplayWeight(tw);
  }

  void _next() {
    _syncStepDrafts();
    setState(() {
      _goingBack = false;
      _step = (_step + 1).clamp(0, 3);
    });
  }

  void _back() {
    _syncStepDrafts();
    setState(() {
      _goingBack = true;
      _step = (_step - 1).clamp(0, 3);
    });
  }

  Future<void> _pickDob() async {
    final initial = DateTime.tryParse(widget.store.dob) ?? DateTime(2001, 5, 14);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1935),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
    );
    if (picked != null) {
      setState(() {
        widget.store.dob = toIsoDate(picked);
      });
    }
  }

  Future<void> _pickStartDate() async {
    final initial = parseIsoDate(widget.store.startDate.isNotEmpty ? widget.store.startDate : widget.store.currentIsoDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        widget.store.startDate = toIsoDate(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final parts = widget.store.eodTime.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 22,
        minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
      ),
    );
    if (picked != null) {
      setState(() {
        widget.store.eodTime =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StrydeColors.bg,
      body: AmbientGlowBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: List.generate(4, (idx) {
                          final active = idx <= _step;
                          return Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(right: idx < 3 ? 6 : 0),
                              decoration: BoxDecoration(
                                color: StrydeColors.lightGrey.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: AnimatedFractionallySizedBox(
                                duration: const Duration(milliseconds: 360),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.centerLeft,
                                widthFactor: active ? 1 : 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: StrydeColors.accent,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_step + 1} of 4',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: StrydeColors.lightGrey),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 340),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) {
                      final dx = _goingBack ? -0.14 : 0.14;
                      return FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(begin: Offset(dx, 0), end: Offset.zero).animate(anim),
                          child: child,
                        ),
                      );
                    },
                    child: SingleChildScrollView(
                      key: ValueKey(_step),
                      physics: const BouncingScrollPhysics(),
                      child: _buildStepBody(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (_step > 0) ...[
                      StrydeGhostButton(
                        label: 'Back',
                        onTap: _back,
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: StrydePrimaryButton(
                        label: _step == 3 ? 'Get Started' : 'Next',
                        onTap: () async {
                          if (_step < 3) {
                            _next();
                          } else {
                            _syncStepDrafts();
                            await widget.store.finishOnboarding();
                            widget.onComplete();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody() {
    final s = widget.store;
    if (_step == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tell us about\nyourself', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.15)),
          const SizedBox(height: 7),
          const Text('Used to build your daily training and meal split.', style: TextStyle(fontSize: 13, color: StrydeColors.lightGrey)),
          const SizedBox(height: 22),
          InputFieldBox(label: 'Your Name', controller: _nameCtrl, hint: 'Enter your name'),
          const SizedBox(height: 16),
          const Text('DATE OF BIRTH', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.lightGrey)),
          const SizedBox(height: 6),
          SpringTap(
            onTap: _pickDob,
            child: GlassSurface(
              radius: 13,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.dob, style: const TextStyle(fontSize: 15, color: StrydeColors.white)),
                  StrydeTag('Age ${s.age}', accented: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('GENDER', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.lightGrey)),
          const SizedBox(height: 8),
          Row(
            children: ['Male', 'Female', 'Other'].map((g) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: g == 'Other' ? 0 : 8),
                  child: _selectCard(title: g, active: s.gender == g, centered: true, onTap: () => setState(() => s.gender = g)),
                ),
              );
            }).toList(),
          ),
        ],
      );
    }

    if (_step == 1) {
      final diffKg = s.targetWeightKg - s.weightKg;
      final diffText = diffKg.abs() < 0.2
          ? 'Maintain current weight'
          : 'Target: ${diffKg > 0 ? '+' : ''}${s.toDisplayWeight(diffKg)} ${s.unit}';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your body\nmeasurements', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.15)),
          const SizedBox(height: 7),
          const Text('Everything adjusts dynamically to your numbers.', style: TextStyle(fontSize: 13, color: StrydeColors.lightGrey)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _selectCard(
                  title: 'Metric (kg / cm)',
                  active: s.unit == 'kg',
                  centered: true,
                  onTap: () {
                    _syncStepDrafts();
                    setState(() {
                      s.unit = 'kg';
                      _weightCtrl.text = s.toDisplayWeight(s.weightKg).toString();
                      _targetWeightCtrl.text = s.toDisplayWeight(s.targetWeightKg).toString();
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _selectCard(
                  title: 'Imperial (lb)',
                  active: s.unit == 'lb',
                  centered: true,
                  onTap: () {
                    _syncStepDrafts();
                    setState(() {
                      s.unit = 'lb';
                      _weightCtrl.text = s.toDisplayWeight(s.weightKg).toString();
                      _targetWeightCtrl.text = s.toDisplayWeight(s.targetWeightKg).toString();
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          InputFieldBox(label: 'Height (cm)', controller: _heightCtrl, keyboardType: TextInputType.number),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: InputFieldBox(label: 'Current (${s.unit})', controller: _weightCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              const SizedBox(width: 10),
              Expanded(child: InputFieldBox(label: 'Target (${s.unit})', controller: _targetWeightCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
            ],
          ),
          const SizedBox(height: 14),
          GlassSurface(
            highlighted: true,
            radius: 15,
            padding: const EdgeInsets.all(14),
            child: Text(diffText, style: const TextStyle(color: StrydeColors.accent, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ],
      );
    }

    if (_step == 2) {
      const goals = ['Fat Loss', 'Lean Body', 'General Workout', 'Body Gaining'];
      const diets = ['Vegetarian', 'Eggetarian', 'Non-Veg'];
      const durations = [(1, '1 mo'), (3, '3 mo'), (6, '6 mo'), (9, '9 mo'), (12, '1 yr')];
      const slots = ['Flexible', 'Morning', 'Afternoon', 'Evening'];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Goal, diet\n& timeline', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.15)),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.9,
            children: goals.map((g) => _selectCard(title: g, active: normalizeGoal(s.goal) == g, centered: true, onTap: () => setState(() => s.goal = g))).toList(),
          ),
          const SizedBox(height: 14),
          const Text('DIET PREFERENCE', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.lightGrey)),
          const SizedBox(height: 7),
          Row(
            children: diets.map((dt) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: dt == 'Non-Veg' ? 0 : 7),
                  child: _selectCard(title: dt, active: s.diet == dt, centered: true, onTap: () => setState(() => s.diet = dt)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const Text('LEVEL', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.lightGrey)),
          const SizedBox(height: 7),
          Row(
            children: ['Beginner', 'Intermediate', 'Advanced'].map((lv) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: lv == 'Advanced' ? 0 : 7),
                  child: _selectCard(title: lv, active: s.experience == lv, centered: true, onTap: () => setState(() => s.experience = lv)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text('PROGRAM DURATION', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.lightGrey)),
          const SizedBox(height: 7),
          Row(
            children: durations.map((d) {
              final active = s.planMonths == d.$1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: d.$1 == 12 ? 0 : 5),
                  child: SpringTap(
                    onTap: () => setState(() => s.planMonths = d.$1),
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? StrydeColors.accent : StrydeColors.surface,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: active ? StrydeColors.accent : StrydeColors.borderStrong),
                      ),
                      child: Text(
                        d.$2,
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: active ? StrydeColors.accentInk : StrydeColors.lightGrey),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('START DATE', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.lightGrey)),
                    const SizedBox(height: 6),
                    SpringTap(
                      onTap: _pickStartDate,
                      child: GlassSurface(
                        radius: 12,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        child: Text(fmtMonthDay(s.startDate.isNotEmpty ? s.startDate : s.currentIsoDate), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('WORKOUT TIME', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.lightGrey)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: StrydeColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: StrydeColors.borderStrong),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: s.workoutSlot,
                          isExpanded: true,
                          dropdownColor: StrydeColors.surface,
                          style: const TextStyle(fontSize: 13.5, color: StrydeColors.white, fontWeight: FontWeight.w600),
                          items: slots.map((sl) => DropdownMenuItem(value: sl, child: Text(sl))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => s.workoutSlot = v);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('WORKOUTS / WEEK: ${s.weeklyWorkoutsTarget} DAYS', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.7, color: StrydeColors.accent)),
          const SizedBox(height: 8),
          Row(
            children: List.generate(7, (idx) {
              final day = idx + 1;
              final active = s.weeklyWorkoutsTarget == day;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: idx < 6 ? 5 : 0),
                  child: SpringTap(
                    onTap: () => setState(() => s.weeklyWorkoutsTarget = day),
                    child: Container(
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? StrydeColors.accent : StrydeColors.surface,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: active ? StrydeColors.accent : StrydeColors.borderStrong),
                      ),
                      child: Text('$day', style: TextStyle(fontWeight: FontWeight.w700, color: active ? StrydeColors.accentInk : StrydeColors.lightGrey)),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      );
    }

    // Step 4: Your plan is ready
    final sum = s.computePlanSummary();
    final wk1 = getWeekPhase(1, s.experience, s.goal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.name.trim().isEmpty ? 'Your plan is ready' : 'Your plan is ready,\n${s.name.trim()}',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.15),
        ),
        const SizedBox(height: 6),
        Text(
          '${s.age}y ${s.gender} | ${s.heightCm.round()} cm | ${s.toDisplayWeight(s.weightKg)} -> ${s.toDisplayWeight(s.targetWeightKg)} ${s.unit} | ${sum.goal} | ${sum.diet}.',
          style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey),
        ),
        if (sum.aggressiveTimeline) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0x24E0B965),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x73E0B965)),
            ),
            child: const Text(
              'Aggressive Timeline: Nutrition capped safely; rely on daily step targets to close the gap.',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: StrydeColors.warn, height: 1.35),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _sumTile('Morning Steps', '${sum.stepsTarget}', 'daily goal (before food)', highlight: true)),
            const SizedBox(width: 9),
            Expanded(child: _sumTile('Calorie Range', '${sum.calLow}-${sum.calHigh}', 'target ${sum.calories} kcal / day')),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(child: _sumTile('Protein Range', '${sum.proteinMin}-${sum.proteinMax}g', '30/40/30: ${sum.mornP}/${sum.aftP}/${sum.eveP}g')),
            const SizedBox(width: 9),
            Expanded(child: _sumTile('Water / Day', '${(sum.waterMl / 1000).toStringAsFixed(1)}L', '${sum.waterMl} ml (${sum.morningWaterMl} ml AM)')),
          ],
        ),
        const SizedBox(height: 10),
        GlassSurface(
          radius: 17,
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${sum.diet.toUpperCase()} MEAL GUIDE (30% / 40% / 30%)', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
              const SizedBox(height: 6),
              Text('M (${sum.mornP}g): ${sum.mornMeal}', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey, height: 1.4)),
              Text('A (${sum.aftP}g): ${sum.aftMeal}', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey, height: 1.4)),
              Text('E (${sum.eveP}g): ${sum.eveMeal}', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey, height: 1.4)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          radius: 16,
          padding: const EdgeInsets.all(13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('WEEK 1 FOCUS (${sum.totalDays} DAYS)', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
                    const SizedBox(height: 2),
                    Text(wk1.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              StrydeTag(fmtMonthDay(sum.startIso), accented: true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SpringTap(
          onTap: _pickTime,
          child: GlassSurface(
            radius: 16,
            padding: const EdgeInsets.all(13),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily Summary Time', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    Text('Daily recap notification', style: TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                  ],
                ),
                StrydeTag(s.formatTime12(s.eodTime), solid: true),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sumTile(String label, String val, String sub, {bool highlight = false}) {
    return GlassSurface(
      highlighted: highlight,
      radius: 16,
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: StrydeColors.lightGrey, letterSpacing: 0.6)),
          const SizedBox(height: 4),
          Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: highlight ? StrydeColors.accent : StrydeColors.white)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
        ],
      ),
    );
  }

  Widget _selectCard({
    required String title,
    required bool active,
    bool centered = false,
    required VoidCallback onTap,
  }) {
    return SpringTap(
      onTap: onTap,
      scale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: centered ? 8 : 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? StrydeColors.accentDim : StrydeColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: active ? StrydeColors.accent : StrydeColors.borderStrong, width: active ? 1.3 : 1),
        ),
        child: Center(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: active ? StrydeColors.accent : StrydeColors.white),
          ),
        ),
      ),
    );
  }
}
