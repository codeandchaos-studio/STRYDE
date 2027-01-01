import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/plan_engine.dart';
import '../data/stryde_store.dart';
import '../models/models.dart';
import '../theme/stryde_theme.dart';

class GuidedFlowScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onExitToTrain;
  final void Function(int finishedDay, int nextDay) onDayEnded;

  const GuidedFlowScreen({
    super.key,
    required this.store,
    required this.onExitToTrain,
    required this.onDayEnded,
  });

  @override
  State<GuidedFlowScreen> createState() => _GuidedFlowScreenState();
}

class _GuidedFlowScreenState extends State<GuidedFlowScreen> {
  static const _cooldownQuotes = [
    'Take a slow, deep breath in through your nose.',
    'Drop your shoulders and let your heart rate settle.',
    'Sip a little water while your body recovers.',
    'Steady progress beats rushing. You are doing great.',
    'Shake out your arms and legs before the next move.',
    'Relax your jaw and breathe out slowly.',
    'Focus on calm breathing. Next exercise is coming up.',
  ];

  int _idx = 0;
  bool _done = false;
  bool _exFinished = false;
  bool _showStartFrame = false;
  bool _motionLoop = true;

  Timer? _motionTimer;
  Timer? _coolTimer;
  int _coolSec = 0;
  int _coolTotal = 300;

  late DayPlan _dp;

  @override
  void initState() {
    super.initState();
    _dp = widget.store.buildCurrentDayPlan();
    final firstUn = _dp.steps.indexWhere((st) => !widget.store.isStepDone(_dp.dayNum, st.id));
    _idx = firstUn >= 0 ? firstUn : 0;
    _enterStep(_idx);
  }

  @override
  void dispose() {
    _stopMotion();
    _stopCool();
    super.dispose();
  }

  void _stopMotion() {
    _motionTimer?.cancel();
    _motionTimer = null;
  }

  void _stopCool() {
    _coolTimer?.cancel();
    _coolTimer = null;
  }

  void _startMotionIfNeeded(ExerciseRecord? ex) {
    _stopMotion();
    if (!_motionLoop || ex == null || !ex.hasTwoFrames) return;
    _motionTimer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (!mounted || !_motionLoop) {
        _stopMotion();
        return;
      }
      setState(() => _showStartFrame = !_showStartFrame);
    });
  }

  void _enterStep(int nextIdx) {
    _stopMotion();
    _stopCool();
    _dp = widget.store.buildCurrentDayPlan();

    if (nextIdx >= _dp.steps.length) {
      setState(() {
        _done = true;
        _exFinished = false;
      });
      return;
    }

    final st = _dp.steps[nextIdx];
    final isAlreadyDone = widget.store.isStepDone(_dp.dayNum, st.id);

    setState(() {
      _idx = nextIdx;
      _done = false;
      _exFinished = st.kind == 'ex' && isAlreadyDone;
      _motionLoop = true;
      _showStartFrame = false;
    });

    if (st.kind == 'cooldown') {
      _coolTotal = math.max(1, widget.store.cooldownMin * 60);
      _coolSec = _coolTotal;
      _coolTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        if (_coolSec <= 1) {
          t.cancel();
          _coolTimer = null;
          _coolSec = 0;
          if (!widget.store.isStepDone(_dp.dayNum, st.id)) {
            widget.store.toggleStepDone(_dp.dayNum, st.id);
          }
          _advance();
        } else {
          setState(() => _coolSec -= 1);
        }
      });
    } else if (st.kind == 'ex' && st.exId != null) {
      _startMotionIfNeeded(widget.store.exerciseById(st.exId!));
    }
  }

  void _advance() {
    if (_idx + 1 >= _dp.steps.length) {
      _stopMotion();
      _stopCool();
      setState(() => _done = true);
    } else {
      _enterStep(_idx + 1);
    }
  }

  void _goBack() {
    _stopMotion();
    _stopCool();
    if (_done) {
      setState(() => _done = false);
      return;
    }
    if (_idx > 0) _enterStep(_idx - 1);
  }

  void _markCurrentAndAdvance() {
    final st = _dp.steps[_idx];
    if (!widget.store.isStepDone(_dp.dayNum, st.id)) {
      widget.store.toggleStepDone(_dp.dayNum, st.id);
    }
    _advance();
  }

  void _showHonestyWarning(String stepLabel) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xD9050605),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xADD66558), width: 1.4),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFA201210), Color(0xFC0A0B0A)],
            ),
            boxShadow: const [BoxShadow(color: Color(0xB8000000), blurRadius: 42)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0x28D66558),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x80D66558)),
                ),
                child: const Icon(Icons.warning_amber_rounded, size: 30, color: StrydeColors.danger),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x20D66558),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0x73D66558)),
                ),
                child: const Text(
                  'NO SHORTCUTS',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: StrydeColors.danger),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Stay honest. Do not cheat.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 9),
              Text(
                'You cannot skip $stepLabel. Be conscientious and finish the target you committed to. Every completed set builds the real result.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey, height: 1.5),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: StrydePrimaryButton(
                  label: 'Go Back & Finish',
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  onTap: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmtTimer(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final totalSteps = _dp.steps.length;
    final st = _dp.steps[_idx.clamp(0, totalSteps - 1)];

    // PURE MINIMAL FULLSCREEN CIRCULAR COOL-DOWN DIAL (no free skip inside screen)
    if (!_done && st.kind == 'cooldown') {
      final frac = _coolTotal > 0 ? (_coolSec / _coolTotal).clamp(0.0, 1.0) : 0.0;
      final quote = _cooldownQuotes[_idx % _cooldownQuotes.length];
      final nextStep = (_idx + 1 < totalSteps) ? _dp.steps[_idx + 1] : null;
      var upNextText = '';
      if (nextStep != null) {
        if (nextStep.kind == 'ex') {
          final cnt = s.getStepCount(_dp.dayNum, nextStep);
          final name = nextStep.title.replaceFirst(RegExp(r'^[^:]+:\s*'), '');
          upNextText = 'Up next: $name (${cnt.$1} x ${cnt.$2} ${nextStep.unitLabel.toLowerCase()})';
        } else {
          upNextText = 'Up next: ${nextStep.title}';
        }
      }
      final showUpNext = _coolSec <= 10 && upNextText.isNotEmpty;

      return Scaffold(
        backgroundColor: StrydeColors.bg,
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.08),
              radius: 0.72,
              colors: [Color(0x187FFA88), StrydeColors.bg],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 14,
                  right: 16,
                  child: InkWell(
                    onTap: () {
                      _stopCool();
                      widget.onExitToTrain();
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0x0FFFFFFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: StrydeColors.darkGrey),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 244,
                          height: 244,
                          child: CustomPaint(
                            painter: _CoolDialPainter(progress: frac),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _fmtTimer(_coolSec),
                                    style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -1,
                                      color: StrydeColors.white,
                                      fontFeatures: [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'COOL-DOWN',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 2.2,
                                      color: StrydeColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 34),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 265),
                          child: Text(
                            quote,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                              color: StrydeColors.lightGrey,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        AnimatedOpacity(
                          opacity: showUpNext ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 420),
                          child: Text(
                            upNextText,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: StrydeColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final pct = ((_idx + 1) / totalSteps).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: StrydeColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Opacity(
                    opacity: (!_done && _idx == 0) ? 0.35 : 1.0,
                    child: GlassIconButton(
                      icon: Icons.chevron_left_rounded,
                      onTap: (!_done && _idx == 0) ? () {} : _goBack,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _done ? 1.0 : pct,
                        minHeight: 5,
                        backgroundColor: StrydeColors.lightGrey.withValues(alpha: 0.18),
                        valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                      ),
                    ),
                  ),
                  if (!_done) ...[
                    const SizedBox(width: 10),
                    Text(
                      '${_idx + 1}/$totalSteps',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: StrydeColors.lightGrey),
                    ),
                  ],
                  const SizedBox(width: 8),
                  GlassIconButton(
                    icon: Icons.close_rounded,
                    onTap: () {
                      _stopMotion();
                      _stopCool();
                      widget.onExitToTrain();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _done
                    ? _buildFinishSlide(s)
                    : st.kind == 'steps'
                        ? _buildStepsSlide(s, st)
                        : st.kind == 'mwater'
                            ? _buildMorningWaterSlide(s, st)
                            : (st.kind == 'meal' || st.kind == 'water')
                                ? _buildCheckSlide(st)
                                : _buildExerciseSlide(s, st),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SLIDE 1: MANDATORY MORNING STEPS & CARDIO
  Widget _buildStepsSlide(StrydeStore s, DayStep st) {
    final target = st.targetSteps > 0 ? st.targetSteps : _dp.summary.stepsTarget;
    final cur = s.stepsToday;
    final frac = (cur / target).clamp(0.0, 1.0);
    final reached = cur >= target;
    final fmt = NumberFormat('#,###');

    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: StrydeColors.accentDim,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: StrydeColors.accentBorder),
                    ),
                    child: const Icon(Icons.directions_walk_rounded, size: 36, color: StrydeColors.accent),
                  ),
                  const SizedBox(height: 16),
                  const StrydeTag('Mandatory Morning Step 1', solid: true),
                  const SizedBox(height: 10),
                  const Text(
                    'Morning Steps & Cardio',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Always done in the morning first, regardless of your workout slot. Best for steady fat burn and focus.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey, height: 1.45),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: StrydeColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: StrydeColors.accentBorder),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'TARGET: ${fmt.format(target)} STEPS',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fmt.format(cur),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: StrydeColors.accent,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: frac,
                            minHeight: 7,
                            backgroundColor: StrydeColors.lightGrey.withValues(alpha: 0.16),
                            valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: StrydeGhostButton(
                                label: '-500',
                                onTap: () {
                                  s.adjustSteps(-500);
                                  setState(() {});
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: StrydeGhostButton(
                                label: '+1,000',
                                onTap: () {
                                  s.adjustSteps(1000);
                                  setState(() {});
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              flex: 2,
                              child: StrydeGhostButton(
                                label: 'Done All',
                                active: true,
                                onTap: () {
                                  s.setSteps(target);
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _skipBtn('Not Done', () => _showHonestyWarning('${fmt.format(target)} morning steps')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StrydePrimaryButton(
                label: reached ? 'Complete & Next' : 'Finish Steps',
                padding: const EdgeInsets.symmetric(vertical: 14),
                onTap: () {
                  if (s.stepsToday < target) {
                    _showHonestyWarning('${fmt.format(target)} morning steps');
                    return;
                  }
                  _markCurrentAndAdvance();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // SLIDE 2: MANDATORY PRE-MEAL MORNING WATER
  Widget _buildMorningWaterSlide(StrydeStore s, DayStep st) {
    final ml = st.targetMl > 0 ? st.targetMl : _dp.summary.morningWaterMl;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: StrydeColors.accentDim,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: StrydeColors.accentBorder),
                  ),
                  child: const Icon(Icons.water_drop_outlined, size: 36, color: StrydeColors.accent),
                ),
                const SizedBox(height: 16),
                const StrydeTag('Mandatory Step 2 | Before Food', accented: true),
                const SizedBox(height: 12),
                Text(
                  'Drink $ml ml (${(ml / 1000).toStringAsFixed(2)} L) before eating anything',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Calculated from your weight, age, sex, and training load. Take this right after your morning steps before your first meal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey, height: 1.45),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: _skipBtn('Skip', () => _showHonestyWarning('morning water'))),
            const SizedBox(width: 10),
            Expanded(
              child: StrydePrimaryButton(
                label: 'Yes, Drank $ml ml',
                padding: const EdgeInsets.symmetric(vertical: 14),
                onTap: () {
                  if (s.waterMl < ml) s.adjustWater(ml - s.waterMl);
                  _markCurrentAndAdvance();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFinishSlide(StrydeStore s) {
    final stats = s.dayProgressStats(_dp);
    final allDone = stats.$3;
    final rem = _dp.steps.where((x) => !s.isStepDone(_dp.dayNum, x.id)).toList();

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: StrydeColors.accentDim,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: StrydeColors.accentBorder),
                  ),
                  child: const Icon(Icons.check_rounded, size: 42, color: StrydeColors.accent),
                ),
                const SizedBox(height: 16),
                StrydeTag('Day ${_dp.dayNum} Flow Done', solid: true),
                const SizedBox(height: 10),
                Text(
                  allDone ? 'Ready to Finish!' : 'Almost Done',
                  style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    allDone
                        ? 'Every step, water check, meal, exercise, and cool-down is completed.'
                        : 'Completed ${stats.$1} of ${stats.$2} steps. Finish the remaining ${rem.length} item${rem.length > 1 ? 's' : ''} to unlock End Day ${_dp.dayNum}.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: StrydeColors.lightGrey, height: 1.45),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'HOW DID TODAY FEEL?',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.9, color: StrydeColors.lightGrey),
                ),
                const SizedBox(height: 10),
                Row(
                  children: ['Easy', 'Good', 'Hard'].map((f) {
                    final active = s.sessionFeel == f;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: f == 'Hard' ? 0 : 8),
                        child: SpringTap(
                          onTap: () => setState(() => s.sessionFeel = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? StrydeColors.accentDim : StrydeColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active ? StrydeColors.accent : StrydeColors.borderStrong,
                                width: active ? 1.3 : 1,
                              ),
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                                color: active ? StrydeColors.accent : StrydeColors.lightGrey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: allDone
              ? StrydePrimaryButton(
                  label: 'End Day ${_dp.dayNum}',
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onTap: () async {
                    final finished = _dp.dayNum;
                    final ok = await s.completePlannedDay();
                    if (ok && mounted) widget.onDayEnded(finished, s.currentDayIndex);
                  },
                )
              : StrydePrimaryButton(
                  label: 'Back to Plan',
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onTap: widget.onExitToTrain,
                ),
        ),
      ],
    );
  }

  Widget _buildCheckSlide(DayStep st) {
    final isWater = st.kind == 'water';
    final qTitle = isWater
        ? 'Have you completed your ${(_dp.summary.waterMl / 1000).toStringAsFixed(1)}L daily water?'
        : 'Have you completed your ${st.title}?';
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: StrydeColors.accentDim,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: StrydeColors.accentBorder),
                  ),
                  child: Icon(
                    isWater ? Icons.water_drop_outlined : Icons.restaurant_rounded,
                    size: 34,
                    color: StrydeColors.accent,
                  ),
                ),
                const SizedBox(height: 18),
                StrydeTag(isWater ? 'Daily Hydration Check' : 'Meal Check', accented: true),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Text(
                    qTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25),
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    st.detail,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: StrydeColors.lightGrey, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: _skipBtn('Skip', () => _showHonestyWarning(st.title.toLowerCase()))),
            const SizedBox(width: 10),
            Expanded(
              child: StrydePrimaryButton(
                label: 'Yes, Completed',
                padding: const EdgeInsets.symmetric(vertical: 14),
                onTap: _markCurrentAndAdvance,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // EXERCISE SLIDE: Auto Start/Peak Loop + LOCKED Auto-Calculated Targets + Finish -> Next
  Widget _buildExerciseSlide(StrydeStore s, DayStep st) {
    final ex = st.exId != null ? s.exerciseById(st.exId!) : null;
    final cnt = s.getStepCount(_dp.dayNum, st);
    final hasTwo = ex?.hasTwoFrames == true;
    final startAsset = ex?.imageAsset(start: true);
    final peakAsset = ex?.imageAsset(start: false);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: hasTwo
                      ? () {
                          setState(() => _motionLoop = !_motionLoop);
                          if (_motionLoop) {
                            _startMotionIfNeeded(ex);
                          } else {
                            _stopMotion();
                          }
                        }
                      : null,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      height: 264,
                      width: double.infinity,
                      color: const Color(0xFFD8EFFE),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (hasTwo && startAsset != null && peakAsset != null) ...[
                            AnimatedOpacity(
                              opacity: _showStartFrame ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 360),
                              child: Image.asset(startAsset, fit: BoxFit.contain, gaplessPlayback: true),
                            ),
                            AnimatedOpacity(
                              opacity: _showStartFrame ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 360),
                              child: Image.asset(peakAsset, fit: BoxFit.contain, gaplessPlayback: true),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xC80A0B0A),
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(color: const Color(0x33FFFFFF)),
                                ),
                                child: Text(
                                  _motionLoop ? 'AUTO LOOP' : 'PAUSED',
                                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: StrydeColors.white),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: Row(
                                children: [
                                  _frameBtn('Start', _showStartFrame, () {
                                    _stopMotion();
                                    setState(() {
                                      _motionLoop = false;
                                      _showStartFrame = true;
                                    });
                                  }),
                                  const SizedBox(width: 5),
                                  _frameBtn('Peak', !_showStartFrame, () {
                                    _stopMotion();
                                    setState(() {
                                      _motionLoop = false;
                                      _showStartFrame = false;
                                    });
                                  }),
                                ],
                              ),
                            ),
                          ] else if (peakAsset != null)
                            Image.asset(peakAsset, fit: BoxFit.contain, gaplessPlayback: true)
                          else
                            const Icon(Icons.fitness_center, size: 64, color: StrydeColors.bg),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(st.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (ex != null) StrydeTag(prettyLabel(ex.bodyPart), accented: true),
                    if (ex != null) StrydeTag(prettyLabel(ex.equipment)),
                    if (ex != null) StrydeTag('${ex.met.toStringAsFixed(1)} MET'),
                    if (_exFinished) const StrydeTag('Done', solid: true),
                  ],
                ),
                if (ex != null && ex.instructionsEn.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  Text(
                    ex.instructionsEn.first,
                    style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey, height: 1.42),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _lockedCard('SETS (FIXED)', '${cnt.$1}', 'Auto-calculated for you'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _lockedCard('${st.unitLabel.toUpperCase()} (FIXED)', '${cnt.$2}', 'Complete all ${st.unitLabel.toLowerCase()}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _skipBtn('Skip', () => _showHonestyWarning('this exercise'))),
            const SizedBox(width: 10),
            Expanded(
              child: StrydePrimaryButton(
                label: _exFinished ? 'Next' : 'Finish',
                icon: _exFinished ? Icons.arrow_forward_rounded : null,
                padding: const EdgeInsets.symmetric(vertical: 14),
                onTap: () {
                  if (!_exFinished) {
                    if (!s.isStepDone(_dp.dayNum, st.id)) {
                      s.toggleStepDone(_dp.dayNum, st.id);
                    }
                    setState(() => _exFinished = true);
                  } else {
                    _stopMotion();
                    _advance();
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _skipBtn(String label, VoidCallback onTap) {
    return SpringTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0x10FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: StrydeColors.borderStrong),
        ),
        child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: StrydeColors.lightGrey)),
      ),
    );
  }

  Widget _lockedCard(String label, String val, String sub) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
      decoration: BoxDecoration(
        color: StrydeColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: StrydeColors.borderStrong),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
          const SizedBox(height: 5),
          Text(val, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: StrydeColors.white, fontFeatures: [FontFeature.tabularFigures()])),
          const SizedBox(height: 3),
          Text(sub, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: StrydeColors.accent)),
        ],
      ),
    );
  }

  Widget _frameBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active ? StrydeColors.accent : const Color(0xDC0A0B0A),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: active ? StrydeColors.accent : const Color(0x47FFFFFF)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            color: active ? StrydeColors.accentInk : StrydeColors.white,
          ),
        ),
      ),
    );
  }
}

class _CoolDialPainter extends CustomPainter {
  final double progress;
  const _CoolDialPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 104.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = StrydeColors.lightGrey.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    if (progress > 0.001) {
      final sweep = math.pi * 2 * progress;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..color = StrydeColors.accent.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..color = StrydeColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CoolDialPainter oldDelegate) => oldDelegate.progress != progress;
}
