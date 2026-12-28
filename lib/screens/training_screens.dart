import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/plan_engine.dart';
import '../data/stryde_store.dart';
import '../models/models.dart';
import '../theme/stryde_theme.dart';
import '../widgets/body_map.dart';
import 'core_screens.dart';

class DayTrainingScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  final ValueChanged<String> onNavigate;
  final VoidCallback onStartGuided;
  final ValueChanged<ExerciseRecord> onOpenExercise;
  final void Function(int finishedDay, int nextDay) onDayEnded;

  const DayTrainingScreen({
    super.key,
    required this.store,
    required this.onOpenDrawer,
    required this.onNavigate,
    required this.onStartGuided,
    required this.onOpenExercise,
    required this.onDayEnded,
  });

  @override
  State<DayTrainingScreen> createState() => _DayTrainingScreenState();
}

class _DayTrainingScreenState extends State<DayTrainingScreen> {
  bool _showAware = false;
  bool _showChecklist = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final dp = s.buildCurrentDayPlan();
    final sum = dp.summary;
    final stats = s.dayProgressStats(dp);
    final doneCount = stats.$1;
    final totalCount = stats.$2;
    final allDone = stats.$3;
    final remaining = totalCount - doneCount;
    final doneFrac = totalCount > 0 ? (doneCount / totalCount).clamp(0.0, 1.0) : 0.0;
    final ctaLabel = allDone
        ? 'Review Day ${dp.dayNum}'
        : (s.dayStarted ? 'Resume Day ${dp.dayNum}' : 'Start Day ${dp.dayNum}');
    final noteAction = s.dayStarted ? 'Resume Day ${dp.dayNum}' : 'Start Day ${dp.dayNum}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  GlassIconButton(icon: Icons.menu_rounded, onTap: widget.onOpenDrawer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Day ${dp.dayNum} Training', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                        Text(
                          '${fmtShortDate(dp.dateIso)} | Wk ${dp.weekNum}/${sum.totalWeeks}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            StrydeGhostButton(label: 'Body Map', onTap: () => widget.onNavigate('bodymap')),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 32,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: List.generate(math.min(6, sum.totalWeeks), (i) {
              final wk = i + 1;
              final ph = getWeekPhase(wk, s.experience, s.goal);
              final active = wk == dp.weekNum;
              return Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? StrydeColors.accentDim : StrydeColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: active ? StrydeColors.accent : StrydeColors.border),
                ),
                child: Text(
                  'Wk $wk: ${ph.title.split(' ').first}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? StrydeColors.accent : StrydeColors.lightGrey,
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),

        // Hero Start Card (primary action with clear short note)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: dp.isFlexDay ? const Color(0x6BE0B965) : StrydeColors.accentBorder,
            ),
            gradient: RadialGradient(
              center: const Alignment(0, -1.05),
              radius: 1.15,
              colors: [
                dp.isFlexDay ? const Color(0x28E0B965) : const Color(0x297FFA88),
                const Color(0xEC171917),
                const Color(0xF50A0B0A),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x60000000), blurRadius: 24, offset: Offset(0, 10)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dp.dayTitle,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: dp.isFlexDay ? StrydeColors.warn : StrydeColors.accent,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          dp.dayNote,
                          style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey, height: 1.38),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StrydeTag(s.workoutSlot),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                'Target: ${sum.calories} kcal  |  ${sum.proteinG}g protein  |  ${(sum.waterMl / 1000).toStringAsFixed(1)}L water',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: StrydeColors.white),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: doneFrac,
                        minHeight: 6,
                        backgroundColor: StrydeColors.lightGrey.withValues(alpha: 0.16),
                        valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    '$doneCount/$totalCount done',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: allDone ? StrydeColors.accent : StrydeColors.lightGrey,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(color: Color(0x367FFA88), blurRadius: 20, offset: Offset(0, 6)),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: StrydePrimaryButton(
                    label: ctaLabel,
                    icon: Icons.play_arrow_rounded,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    onTap: () {
                      s.dayStarted = true;
                      s.save();
                      widget.onStartGuided();
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0x127FFA88),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0x2E7FFA88)),
                ),
                child: Text(
                  allDone
                      ? 'Every step for Day ${dp.dayNum} is finished. Tap End Day ${dp.dayNum} below when you are ready.'
                      : (s.dayStarted
                          ? 'Tap Resume Day ${dp.dayNum} to continue your guided workout flow, sets & reps, cool-down dial, and meal checks.'
                          : 'Tap Start Day ${dp.dayNum} above to launch the guided workout flow with auto motion demos, sets & reps, cool-down dial, and meal checks.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, height: 1.42, color: StrydeColors.lightGrey),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Collapsible Read-Only Dropdown (collapsed by default, zero toggles)
        Container(
          decoration: BoxDecoration(
            color: StrydeColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: StrydeColors.borderStrong),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              InkWell(
                onTap: () => setState(() => _showChecklist = !_showChecklist),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0x1E7FFA88),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0x387FFA88)),
                        ),
                        child: const Icon(Icons.fitness_center_rounded, size: 17, color: StrydeColors.accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Today's Exercise List & Steps",
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${dp.exCount} exercises | ${s.cooldownMin}m cool-down | ${dp.steps.length} total steps',
                              style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey),
                            ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0x0DFFFFFF),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: _showChecklist ? StrydeColors.accentBorder : StrydeColors.border),
                        ),
                        child: AnimatedRotation(
                          turns: _showChecklist ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: _showChecklist ? StrydeColors.accent : StrydeColors.lightGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: !_showChecklist
                    ? const SizedBox(width: double.infinity)
                    : Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                        decoration: const BoxDecoration(
                          color: Color(0x6B0A0B0A),
                          border: Border(top: BorderSide(color: StrydeColors.border)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: const Color(0x09FFFFFF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: StrydeColors.border),
                              ),
                              child: Text(
                                'List view only. Complete every exercise, cool-down, and meal inside the guided flow using $noteAction above.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 10.5, height: 1.4, color: StrydeColors.lightGrey),
                              ),
                            ),
                            ...dp.steps.map((st) {
                              final done = s.isStepDone(dp.dayNum, st.id);
                              if (st.kind == 'cooldown') {
                                return Container(
                                  margin: const EdgeInsets.only(left: 16, bottom: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: done ? const Color(0x0F7FFA88) : const Color(0x0BB3BCB5),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: done ? StrydeColors.accentBorder : const Color(0x33B3BCB5)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${st.title} (${st.coolMin}m)',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            color: done ? StrydeColors.accent : StrydeColors.lightGrey,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _statusBadge(done ? 'Done' : 'Auto dial', done),
                                    ],
                                  ),
                                );
                              }
                              if (st.kind == 'ex') {
                                final ex = st.exId != null ? s.exerciseById(st.exId!) : null;
                                final cnt = s.getStepCount(dp.dayNum, st);
                                return InkWell(
                                  onTap: ex != null ? () => widget.onOpenExercise(ex) : null,
                                  borderRadius: BorderRadius.circular(13),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 7),
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: done ? const Color(0x107FFA88) : const Color(0xB8171917),
                                      borderRadius: BorderRadius.circular(13),
                                      border: Border.all(
                                        color: done
                                            ? StrydeColors.accentBorder
                                            : (st.isExtra ? const Color(0x577FFA88) : StrydeColors.border),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        exerciseThumbWidget(ex, size: 40),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                st.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  decoration: done ? TextDecoration.lineThrough : null,
                                                  color: done ? StrydeColors.lightGrey : StrydeColors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${cnt.$1} sets x ${cnt.$2} ${st.unitLabel.toLowerCase()} | Tap for demo',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontSize: 10, color: StrydeColors.lightGrey),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _statusBadge(done ? 'Done' : 'Next up', done),
                                      ],
                                    ),
                                  ),
                                );
                              }
                              return Container(
                                margin: const EdgeInsets.only(bottom: 7),
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                                decoration: BoxDecoration(
                                  color: done ? const Color(0x107FFA88) : const Color(0xB8171917),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(color: done ? StrydeColors.accentBorder : StrydeColors.border),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0x1E7FFA88),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: StrydeColors.accentBorder),
                                      ),
                                      child: Icon(
                                        st.kind == 'meal' ? Icons.restaurant_rounded : Icons.water_drop_outlined,
                                        size: 18,
                                        color: StrydeColors.accent,
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            st.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              decoration: done ? TextDecoration.lineThrough : null,
                                              color: done ? StrydeColors.lightGrey : StrydeColors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            st.detail,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 10, color: StrydeColors.lightGrey),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _statusBadge(done ? 'Done' : 'Check', done),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 4),
                            SpringTap(
                              onTap: dp.moreRemaining < 3
                                  ? () {}
                                  : () {
                                      final added = s.addMoreExercisesForDay(dp.dayNum);
                                      if (added > 0 && context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            backgroundColor: StrydeColors.surface,
                                            content: Text(
                                              'Added $added more related exercises with ${s.cooldownMin} min cool-downs.',
                                              style: const TextStyle(color: StrydeColors.accent),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                              child: Opacity(
                                opacity: dp.moreRemaining < 3 ? 0.45 : 1.0,
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: const Color(0x147FFA88),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: StrydeColors.accentBorder),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '+ More Exercises (+3 Related)${dp.extraCount > 0 ? ' | Added +${dp.extraCount}' : ''}',
                                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: StrydeColors.accent),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${dp.moreRemaining} more matching exercises available in the library',
                              style: const TextStyle(fontSize: 10, color: StrydeColors.darkGrey),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Collapsible Be Aware Today
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: StrydeColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: StrydeColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => setState(() => _showAware = !_showAware),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'BE AWARE TODAY',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.warn, letterSpacing: 0.7),
                    ),
                    Text(
                      _showAware ? 'Hide' : 'Show',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: StrydeColors.warn),
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: !_showAware
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: dp.awareness
                              .map((a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text('- $a', style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey, height: 1.35)),
                                  ))
                              .toList(),
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Single gated End Day button
        Opacity(
          opacity: allDone ? 1.0 : 0.45,
          child: SizedBox(
            width: double.infinity,
            child: StrydePrimaryButton(
              label: 'End Day ${dp.dayNum}',
              padding: const EdgeInsets.symmetric(vertical: 14),
              onTap: () async {
                if (!allDone) return;
                final finished = dp.dayNum;
                final ok = await s.completePlannedDay();
                if (ok && context.mounted) {
                  widget.onDayEnded(finished, s.currentDayIndex);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 7),
        Center(
          child: Text(
            allDone
                ? 'All done! Ending Day ${dp.dayNum} returns you home.'
                : 'Complete $remaining more item${remaining > 1 ? 's' : ''} in the guided flow to unlock End Day ${dp.dayNum}.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: allDone ? StrydeColors.accent : StrydeColors.lightGrey),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String label, bool done) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: done ? StrydeColors.accentDim : const Color(0x1AB3BCB5),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: done ? StrydeColors.accentBorder : StrydeColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) ...[
            const Icon(Icons.check_rounded, size: 11, color: StrydeColors.accent),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.25,
              color: done ? StrydeColors.accent : StrydeColors.lightGrey,
            ),
          ),
        ],
      ),
    );
  }
}

class BodyMapScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;
  final ValueChanged<ExerciseRecord> onOpenExercise;

  const BodyMapScreen({
    super.key,
    required this.store,
    required this.onBack,
    required this.onNavigate,
    required this.onOpenExercise,
  });

  @override
  State<BodyMapScreen> createState() => _BodyMapScreenState();
}

class _BodyMapScreenState extends State<BodyMapScreen> {
  bool _isFront = true;
  String _selectedMuscle = 'chest';

  List<ExerciseRecord> _matchedExercises() {
    return widget.store.exercises.where((e) {
      switch (_selectedMuscle) {
        case 'chest':
          return e.bodyPart == 'chest';
        case 'back':
          return e.bodyPart == 'back';
        case 'shoulders':
          return e.bodyPart == 'shoulders';
        case 'core':
          return e.bodyPart == 'core';
        case 'arms':
          return e.bodyPart == 'upper_arms';
        default:
          return e.bodyPart == 'upper_legs' || e.bodyPart == 'lower_legs';
      }
    }).take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final matched = _matchedExercises();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GlassIconButton(icon: Icons.chevron_left_rounded, onTap: widget.onBack),
                const SizedBox(width: 10),
                const Text('Body Map', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              ],
            ),
            StrydeGhostButton(label: 'Live Log', onTap: () => widget.onNavigate('session')),
          ],
        ),
        const SizedBox(height: 14),
        GlassSurface(
          radius: 22,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StrydeGhostButton(
                    label: 'Front',
                    active: _isFront,
                    onTap: () => setState(() {
                      _isFront = true;
                      if (_selectedMuscle == 'back') _selectedMuscle = 'chest';
                    }),
                  ),
                  const SizedBox(width: 8),
                  StrydeGhostButton(
                    label: 'Back',
                    active: !_isFront,
                    onTap: () => setState(() {
                      _isFront = false;
                      if (_selectedMuscle == 'chest' || _selectedMuscle == 'core') _selectedMuscle = 'back';
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BodyMapWidget(
                isFront: _isFront,
                selectedMuscle: _selectedMuscle,
                onSelectMuscle: (m) => setState(() => _selectedMuscle = m),
              ),
              const SizedBox(height: 8),
              StrydeTag(prettyLabel(_selectedMuscle), solid: true),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text('MATCHED EXERCISES', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 8),
        ...matched.map((ex) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SpringTap(
                onTap: () => widget.onOpenExercise(ex),
                child: GlassSurface(
                  radius: 16,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      exerciseThumbWidget(ex, size: 50),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ex.nameEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                            Text('${prettyLabel(ex.equipment)} | ${prettyLabel(ex.difficulty)}', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                          ],
                        ),
                      ),
                      StrydeTag('${ex.met.toStringAsFixed(1)} MET', accented: true),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }
}

class LiveSessionScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onBack;
  final VoidCallback onFinish;
  final VoidCallback onOpenShield;
  final VoidCallback onOpenTools;
  final ValueChanged<ExerciseRecord> onOpenExercise;

  const LiveSessionScreen({
    super.key,
    required this.store,
    required this.onBack,
    required this.onFinish,
    required this.onOpenShield,
    required this.onOpenTools,
    required this.onOpenExercise,
  });

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen> {
  double _warmupTargetKg = 60;
  bool _showStartFrame = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final ex = s.exerciseById(s.activeExerciseId);
    final pct = s.restTotal > 0 ? (s.restSeconds / s.restTotal).clamp(0.0, 1.0) : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  GlassIconButton(icon: Icons.chevron_left_rounded, onTap: widget.onBack),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.activeWorkoutTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        Text('${s.completedSetCount} done | ${s.toDisplayWeight(s.completedVolumeKg)} ${s.unit}', style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            StrydeGhostButton(label: 'Safe Swap', onTap: widget.onOpenShield),
          ],
        ),
        if (s.consecutiveTopHits >= 2) ...[
          const SizedBox(height: 10),
          GlassSurface(
            highlighted: true,
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('READY TO PROGRESS (2-TO-2 RULE)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.6)),
                      SizedBox(height: 2),
                      Text('You hit +2 extra reps twice. Try adding weight today.', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                    ],
                  ),
                ),
                StrydeGhostButton(label: '+2.5', active: true, onTap: () => s.applyTwoToTwoProgression()),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        if (s.restSeconds > 0)
          GlassSurface(
            highlighted: true,
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: CustomPaint(
                        painter: _RingPainter(progress: pct),
                        child: Center(child: Text('${s.restSeconds}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('Rest: ${s.restSeconds}s', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
                Row(
                  children: [
                    StrydeGhostButton(label: '+15s', onTap: () => s.addRestSeconds(15)),
                    const SizedBox(width: 6),
                    StrydeGhostButton(label: 'Skip', onTap: () => s.skipRestTimer()),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        GlassSurface(
          padding: const EdgeInsets.all(13),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AUTO WARM-UP BUILDER', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: StrydeColors.accent)),
                      Text('Adds 40%, 60%, 80% ramp-up sets', style: TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                    ],
                  ),
                  Row(
                    children: [
                      StrydeGhostButton(label: '-', onTap: () => setState(() => _warmupTargetKg = math.max(20, _warmupTargetKg - 5)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text('${s.toDisplayWeight(_warmupTargetKg)}', style: const TextStyle(fontWeight: FontWeight.w700))),
                      StrydeGhostButton(label: '+', onTap: () => setState(() => _warmupTargetKg += 5), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StrydePrimaryButton(label: 'Add Warm-Up Sets', padding: const EdgeInsets.symmetric(vertical: 10), onTap: () => s.generateWarmUpSets(_warmupTargetKg)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          padding: const EdgeInsets.all(13),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(onTap: ex != null ? () => widget.onOpenExercise(ex) : null, child: exerciseThumbWidget(ex, size: 50, start: _showStartFrame)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ex?.nameEn ?? 'Push-Up', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Text('Rest: ${s.defaultRestSec}s', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                      ],
                    ),
                  ),
                  if (ex?.hasTwoFrames == true)
                    StrydeGhostButton(label: _showStartFrame ? 'Start' : 'Peak', onTap: () => setState(() => _showStartFrame = !_showStartFrame), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const SizedBox(width: 36, child: Text('TYPE', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5, color: StrydeColors.lightGrey, fontWeight: FontWeight.w700))),
                  const SizedBox(width: 40, child: Text('RPE', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5, color: StrydeColors.lightGrey, fontWeight: FontWeight.w700))),
                  Expanded(child: Text(s.unit.toUpperCase(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5, color: StrydeColors.lightGrey, fontWeight: FontWeight.w700))),
                  const Expanded(child: Text('REPS', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5, color: StrydeColors.lightGrey, fontWeight: FontWeight.w700))),
                  const SizedBox(width: 38, child: Text('DONE', textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5, color: StrydeColors.lightGrey, fontWeight: FontWeight.w700))),
                ],
              ),
              const SizedBox(height: 6),
              ...List.generate(s.activeSets.length, (idx) {
                final row = s.activeSets[idx];
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: StrydeColors.border))),
                  child: Row(
                    children: [
                      SizedBox(width: 36, child: Center(child: StrydeTag(row.kind, solid: row.kind == 'F', accented: row.kind == 'WU'))),
                      SizedBox(width: 40, child: Text(row.rpe, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey))),
                      Expanded(
                        child: _miniStepper('${s.toDisplayWeight(row.weightKg)}', onDec: () {
                          setState(() => row.weightKg = math.max(0, row.weightKg - 2.5));
                          s.save();
                        }, onInc: () {
                          setState(() => row.weightKg += 2.5);
                          s.save();
                        }),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _miniStepper('${row.reps}', onDec: () {
                          setState(() => row.reps = math.max(1, row.reps - 1));
                          s.save();
                        }, onInc: () {
                          setState(() => row.reps += 1);
                          s.save();
                        }),
                      ),
                      const SizedBox(width: 6),
                      SpringTap(
                        onTap: () => s.toggleSetDone(idx),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: row.done ? StrydeColors.accent : StrydeColors.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: row.done ? StrydeColors.accent : StrydeColors.borderStrong),
                          ),
                          child: Icon(Icons.check_rounded, size: 17, color: row.done ? StrydeColors.accentInk : Colors.transparent),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: StrydeGhostButton(label: '+ Add Set', onTap: () {
                    final last = s.activeSets.last;
                    setState(() => s.activeSets.add(WorkoutSet(kind: 'S', weightKg: last.weightKg, reps: last.reps)));
                    s.save();
                  })),
                  const SizedBox(width: 8),
                  Expanded(child: StrydeGhostButton(label: 'Plate Calc', onTap: widget.onOpenTools)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniStepper(String val, {required VoidCallback onDec, required VoidCallback onInc}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(color: StrydeColors.bg, borderRadius: BorderRadius.circular(9), border: Border.all(color: StrydeColors.borderStrong)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(onTap: onDec, child: const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('-', style: TextStyle(fontWeight: FontWeight.w700)))),
          Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          InkWell(onTap: onInc, child: const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('+', style: TextStyle(fontWeight: FontWeight.w700)))),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  const _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 6) / 2;
    canvas.drawCircle(center, radius, Paint()..color = StrydeColors.lightGrey.withValues(alpha: 0.2)..style = PaintingStyle.stroke..strokeWidth = 4);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, math.pi * 2 * progress, false, Paint()..color = StrydeColors.accent..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.progress != progress;
}

class LibraryScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  final ValueChanged<ExerciseRecord> onOpenExercise;

  const LibraryScreen({super.key, required this.store, required this.onOpenDrawer, required this.onOpenExercise});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchCtrl = TextEditingController();
  String _bodyFilter = 'all';
  String _equipFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchCat(ExerciseRecord e) {
    switch (_bodyFilter) {
      case 'all':
        return true;
      case 'legs':
        return e.bodyPart == 'upper_legs' || e.bodyPart == 'lower_legs';
      case 'arms':
        return e.bodyPart == 'upper_arms' || e.bodyPart == 'lower_arms';
      case 'cardio':
        return e.category == 'cardio' || e.category == 'plyometrics';
      case 'stretching':
        return e.category == 'stretching';
      case 'bodyweight':
        return e.isBodyweight;
      case 'dumbbell':
        return e.equipment == 'dumbbell';
      case 'other':
        return e.bodyPart == 'full_body' || e.category == 'olympic';
      default:
        return e.bodyPart == _bodyFilter;
    }
  }

  bool _matchEquip(ExerciseRecord e) {
    switch (_equipFilter) {
      case 'all':
        return true;
      case 'bodyweight':
        return e.isBodyweight;
      case 'bands':
        return e.equipment.contains('band');
      case 'machines':
        return e.equipment.contains('machine') || e.equipment == 'leg_press' || e.equipment == 'pec_deck' || e.equipment == 'hack_squat';
      case 'cardio_gear':
        const cg = {'treadmill', 'air_bike', 'stationary_bike', 'elliptical', 'rower', 'stair_climber', 'ski_erg', 'jump_rope', 'battle_rope', 'bicycle', 'plyo_box', 'sled'};
        return cg.contains(e.equipment);
      default:
        return e.equipment == _equipFilter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = widget.store.exercises.where((e) {
      if (!_matchCat(e) || !_matchEquip(e)) return false;
      if (q.isNotEmpty) {
        final hay = '${e.nameEn} ${e.equipment} ${e.bodyPart} ${e.category} ${e.primaryMuscles.join(' ')} ${e.tags.join(' ')}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    final cats = [
      ('all', 'All (${widget.store.exercises.length})'),
      ('chest', 'Chest'),
      ('back', 'Back'),
      ('legs', 'Legs'),
      ('shoulders', 'Shoulders'),
      ('core', 'Core'),
      ('cardio', 'Cardio'),
      ('arms', 'Arms'),
      ('stretching', 'Stretch'),
      ('bodyweight', 'Home / No Gear'),
      ('dumbbell', 'Dumbbell'),
      ('other', 'Full Body & Other'),
    ];

    const equips = [
      ('all', 'All Equipment'),
      ('bodyweight', 'No Gear / Home'),
      ('dumbbell', 'Dumbbell'),
      ('barbell', 'Barbell'),
      ('kettlebell', 'Kettlebell'),
      ('cable', 'Cable'),
      ('bands', 'Bands'),
      ('machines', 'Machines'),
      ('cardio_gear', 'Cardio Gear'),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GlassIconButton(icon: Icons.menu_rounded, onTap: widget.onOpenDrawer),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Library', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                          Text('${filtered.length} of ${widget.store.exercises.length} exercises', style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                        ],
                      ),
                    ],
                  ),
                  StrydeTag('${widget.store.exercises.length}', accented: true),
                ],
              ),
              const SizedBox(height: 11),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: StrydeColors.white, fontSize: 13.5),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded, size: 19, color: StrydeColors.lightGrey),
                  hintText: 'Search cardio, dumbbell, squat, chest...',
                  hintStyle: const TextStyle(color: StrydeColors.darkGrey),
                  filled: true,
                  fillColor: StrydeColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: StrydeColors.borderStrong)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: StrydeColors.accent)),
                ),
              ),
              const SizedBox(height: 9),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: cats.map((c) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: StrydeGhostButton(
                          label: c.$2,
                          active: _bodyFilter == c.$1,
                          onTap: () => setState(() => _bodyFilter = c.$1),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        ),
                      )).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${filtered.length} matching', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: StrydeColors.surface, borderRadius: BorderRadius.circular(9), border: Border.all(color: StrydeColors.borderStrong)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _equipFilter,
                        isDense: true,
                        dropdownColor: StrydeColors.surface,
                        style: const TextStyle(fontSize: 11.5, color: StrydeColors.white),
                        items: equips.map((eq) => DropdownMenuItem(value: eq.$1, child: Text(eq.$2))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _equipFilter = v);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No matching exercises found.', style: TextStyle(color: StrydeColors.lightGrey)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 102),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final ex = filtered[idx];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SpringTap(
                        onTap: () => widget.onOpenExercise(ex),
                        child: GlassSurface(
                          radius: 16,
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              exerciseThumbWidget(ex, size: 52),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ex.nameEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text('${prettyLabel(ex.bodyPart)} | ${prettyLabel(ex.category)} | ${prettyLabel(ex.equipment)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                                  ],
                                ),
                              ),
                              StrydeTag('${ex.met.toStringAsFixed(1)} MET', accented: true),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class ExerciseDetailScreen extends StatefulWidget {
  final ExerciseRecord exercise;
  final VoidCallback onBack;
  final VoidCallback onAddToSession;

  const ExerciseDetailScreen({super.key, required this.exercise, required this.onBack, required this.onAddToSession});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  bool _showStart = false;

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final asset = ex.imageAsset(start: _showStart && ex.hasTwoFrames);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GlassIconButton(icon: Icons.chevron_left_rounded, onTap: widget.onBack),
            StrydeTag(prettyLabel(ex.category), accented: true),
          ],
        ),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  height: 220,
                  width: double.infinity,
                  color: const Color(0xFFD8EFFE),
                  child: Stack(
                    children: [
                      if (asset != null)
                        Center(
                          child: Image.asset(
                            asset,
                            fit: BoxFit.contain,
                            errorBuilder: (c, e, s) => const Icon(Icons.fitness_center, size: 64, color: StrydeColors.bg),
                          ),
                        ),
                      if (ex.hasTwoFrames)
                        Positioned(
                          bottom: 10,
                          right: 10,
                          child: Row(
                            children: [
                              StrydeGhostButton(label: 'Start', active: _showStart, onTap: () => setState(() => _showStart = true)),
                              const SizedBox(width: 6),
                              StrydeGhostButton(label: 'Peak', active: !_showStart, onTap: () => setState(() => _showStart = false)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(ex.nameEn, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  StrydeTag(prettyLabel(ex.difficulty), accented: true),
                  StrydeTag(prettyLabel(ex.equipment)),
                  StrydeTag('${ex.met.toStringAsFixed(1)} MET'),
                  if (ex.tags.contains('knee_safe')) const StrydeTag('Knee Safe', solid: true),
                  if (ex.tags.contains('lower_back_safe')) const StrydeTag('Lower Back Safe', solid: true),
                  if (ex.tags.contains('shoulder_safe')) const StrydeTag('Shoulder Safe', solid: true),
                ],
              ),
              if (ex.descriptionEn.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(ex.descriptionEn, style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey, height: 1.4)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('MUSCLES & LEVERAGE', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
              const SizedBox(height: 6),
              Text('Primary: ${ex.primaryMuscles.isNotEmpty ? ex.primaryMuscles.map(prettyLabel).join(', ') : 'Full Body'}', style: const TextStyle(fontSize: 12.5)),
              if (ex.secondaryMuscles.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text('Secondary: ${ex.secondaryMuscles.map(prettyLabel).join(', ')}', style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
              ],
              const SizedBox(height: 3),
              Text('Force: ${ex.forceType.isNotEmpty ? prettyLabel(ex.forceType) : 'General'} | Mechanic: ${prettyLabel(ex.mechanic)}', style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('HOW TO DO IT', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
              const SizedBox(height: 8),
              ...List.generate(ex.instructionsEn.length, (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${i + 1}. ', style: const TextStyle(color: StrydeColors.accent, fontWeight: FontWeight.w700, fontSize: 12.5)),
                        Expanded(child: Text(ex.instructionsEn[i], style: const TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey, height: 1.4))),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        if (ex.tipsEn.isNotEmpty) ...[
          const SizedBox(height: 10),
          GlassSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('FORM TIPS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.warn, letterSpacing: 0.7)),
                const SizedBox(height: 6),
                ...ex.tipsEn.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('- $t', style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey, height: 1.38)),
                    )),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        StrydePrimaryButton(label: '+ Log in Live Session', onTap: widget.onAddToSession),
      ],
    );
  }
}
