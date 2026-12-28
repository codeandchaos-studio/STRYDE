import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/plan_engine.dart';
import '../data/stryde_store.dart';
import '../theme/stryde_theme.dart';

class RoutinesScreen extends StatelessWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  final VoidCallback onStartSession;

  const RoutinesScreen({super.key, required this.store, required this.onOpenDrawer, required this.onStartSession});

  @override
  Widget build(BuildContext context) {
    const plans = [
      ('Chest / Back / Legs / Shoulders / Glutes', 'Full 6-day split + Rest & Flexible Meal', 'Split', true),
      ('Upper / Lower 4-Day', 'Mon, Tue, Thu, Fri rotation', '4-Day', false),
      ('Push / Pull / Legs', 'Intermediate 6-day cycle', 'Rotation', false),
      ('Deload Week', 'Lighter load for recovery', 'Recovery', false),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            GlassIconButton(icon: Icons.menu_rounded, onTap: onOpenDrawer),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Routines', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                Text('Weekly plans & splits', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...plans.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassSurface(
                highlighted: p.$4,
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(p.$1, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600))),
                        StrydeTag(p.$3, solid: p.$4),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(p.$2, style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey)),
                    const SizedBox(height: 11),
                    StrydeGhostButton(
                      label: 'Open Session',
                      active: p.$4,
                      onTap: () {
                        store.activeWorkoutTitle = p.$1;
                        onStartSession();
                      },
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

class ProgressScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  final ValueChanged<String> onNavigate;

  const ProgressScreen({super.key, required this.store, required this.onOpenDrawer, required this.onNavigate});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _view = 'day';

  void _openMonthlySheet() {
    final s = widget.store;
    final avgP = s.archivedDays.isEmpty
        ? 0
        : (s.archivedDays.fold<double>(0, (acc, d) => acc + d.proteinG) / s.archivedDays.length).round();
    final totW = (s.archivedDays.fold<int>(0, (acc, d) => acc + d.waterMl) / 1000.0).toStringAsFixed(1);
    final delta = s.toDisplayWeight(s.weightKg - s.startWeightKg);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141614),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Month 1 Milestone', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('Day 1 vs End of Month', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                  ],
                ),
                StrydeGhostButton(label: 'Close', onTap: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _kpi('${s.archivedDays.length}', 'Days Done', accent: true)),
                const SizedBox(width: 8),
                Expanded(child: _kpi('${avgP}g', 'Avg Protein')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _kpi('${totW}L', 'Total Water')),
                const SizedBox(width: 8),
                Expanded(child: _kpi('${delta >= 0 ? '+' : ''}$delta', 'Weight (${s.unit})')),
              ],
            ),
            const SizedBox(height: 12),
            GlassSurface(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NEXT PHASE PREVIEW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
                  const SizedBox(height: 3),
                  Text(getWeekPhase(5, s.experience, s.goal).title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final sum = s.computePlanSummary();
    final doneCount = s.archivedDays.length;
    final pct = sum.totalDays > 0 ? ((doneCount / sum.totalDays) * 100).round().clamp(0, 100) : 0;
    final doneDays = s.archivedDays.map((d) => d.dayNum).toSet();
    final curWeek = ((s.currentDayIndex - 1) ~/ 7) + 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
      physics: const BouncingScrollPhysics(),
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
                    const Text('Progress', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                    Text('${s.planMonths == 12 ? '1-Year' : '${s.planMonths}-Month'} ${s.experience}', style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                StrydeGhostButton(label: 'Day', active: _view == 'day', onTap: () => setState(() => _view = 'day'), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6)),
                const SizedBox(width: 5),
                StrydeGhostButton(label: 'Week', active: _view == 'week', onTap: () => setState(() => _view = 'week'), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _kpi('${s.currentDayIndex}/${sum.totalDays}', 'day', accent: true)),
            const SizedBox(width: 8),
            Expanded(child: _kpi('$curWeek/${sum.totalWeeks}', 'week')),
            const SizedBox(width: 8),
            Expanded(child: _kpi('$pct%', 'done')),
          ],
        ),
        const SizedBox(height: 10),
        GlassSurface(
          highlighted: true,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('${fmtMonthDay(sum.startIso)} to ${fmtShortDate(sum.endIso)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                  StrydeTag('$doneCount done', solid: true),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct / 100.0,
                  minHeight: 7,
                  backgroundColor: StrydeColors.lightGrey.withValues(alpha: 0.14),
                  valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                sum.months.map((m) => '${m.label} (${m.count}d)').join(' | '),
                style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_view == 'day')
          GlassSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Day Tracker (First 30)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    StrydeTag('$doneCount done'),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 10, mainAxisSpacing: 5, crossAxisSpacing: 5),
                  itemCount: math.min(30, sum.totalDays),
                  itemBuilder: (context, idx) {
                    final dn = idx + 1;
                    final done = doneDays.contains(dn);
                    final isToday = dn == s.currentDayIndex;
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done ? StrydeColors.accent : StrydeColors.lightGrey.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: done || isToday ? StrydeColors.accent : StrydeColors.border),
                      ),
                      child: Text(
                        '$dn',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: done || isToday ? FontWeight.w700 : FontWeight.w400,
                          color: done ? StrydeColors.accentInk : (isToday ? StrydeColors.white : StrydeColors.darkGrey),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          )
        else ...[
          const Text('WEEKLY ROADMAP', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
          const SizedBox(height: 8),
          ...List.generate(math.min(8, sum.totalWeeks), (i) {
            final wk = i + 1;
            final ph = getWeekPhase(wk, s.experience, s.goal);
            final wd = s.archivedDays.where((d) => (((d.dayNum - 1) ~/ 7) + 1) == wk).length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: GlassSurface(
                padding: const EdgeInsets.all(13),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Week $wk: ${ph.title}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                              Text(ph.sub, style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                            ],
                          ),
                        ),
                        StrydeTag('$wd/7', solid: wk == curWeek),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (wd / 7.0).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: StrydeColors.lightGrey.withValues(alpha: 0.14),
                        valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 10),
        SpringTap(
          onTap: _openMonthlySheet,
          child: const GlassSurface(
            padding: EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Month 1 Milestone Summary', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    Text('Compare Day 1 vs Month End', style: TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                  ],
                ),
                StrydeTag('View', accented: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Personal Lifts', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                s.personalBests.isEmpty
                    ? 'No lifts recorded yet. Log sets in Live Session to track real progress.'
                    : s.personalBests.join(' | '),
                style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpi(String val, String lbl, {bool accent = false}) {
    return GlassSurface(
      radius: 17,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
      child: Column(
        children: [
          Text(val, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: accent ? StrydeColors.accent : StrydeColors.white)),
          const SizedBox(height: 3),
          Text(lbl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  const HistoryScreen({super.key, required this.store, required this.onOpenDrawer});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            GlassIconButton(icon: Icons.menu_rounded, onTap: onOpenDrawer),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('History', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                Text('Completed days', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (store.archivedDays.isEmpty)
          const GlassSurface(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text('No completed days yet.', style: TextStyle(color: StrydeColors.lightGrey, fontSize: 13)),
            ),
          ),
        ...store.archivedDays.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: GlassSurface(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Day ${d.dayNum} | ${store.formatHumanDate(d.date)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: StrydeColors.accent)),
                          const SizedBox(height: 2),
                          Text(d.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 3),
                          Text('${d.calories.round()} kcal | ${d.proteinG.round()}g P | ${(d.waterMl / 1000).toStringAsFixed(1)}L${d.feel.isNotEmpty ? ' | Felt: ${d.feel}' : ''}', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                        ],
                      ),
                    ),
                    StrydeTag(d.shieldUsed ? 'Shield' : 'Done', solid: !d.shieldUsed, accented: d.shieldUsed),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

class BodyScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  const BodyScreen({super.key, required this.store, required this.onOpenDrawer});

  @override
  State<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends State<BodyScreen> {
  late final TextEditingController _ciCtrl;

  @override
  void initState() {
    super.initState();
    _ciCtrl = TextEditingController(text: widget.store.toDisplayWeight(widget.store.weightKg).toString());
  }

  @override
  void dispose() {
    _ciCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final entries = s.bodyMeasures.entries.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            GlassIconButton(icon: Icons.menu_rounded, onTap: widget.onOpenDrawer),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Body & Check-In', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                Text('Weight & measurements', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        GlassSurface(
          highlighted: true,
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current Weight', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                  Text('${s.toDisplayWeight(s.weightKg)} ${s.unit}', style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700)),
                ],
              ),
              StrydeTag('Target ${s.toDisplayWeight(s.targetWeightKg)} ${s.unit}', accented: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('WEEKLY WEIGHT CHECK-IN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: InputFieldBox(label: 'Weight (${s.unit})', controller: _ciCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: StrydePrimaryButton(
                      label: 'Save',
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      onTap: () async {
                        final raw = double.tryParse(_ciCtrl.text);
                        if (raw != null && raw > 20) {
                          await s.logWeightCheckIn(s.fromDisplayWeight(raw));
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.calorieAdjust == 0
                    ? 'Calories on baseline schedule.'
                    : 'Auto-adjusted: ${s.calorieAdjust > 0 ? '+' : ''}${s.calorieAdjust} kcal/day',
                style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('CHECK-IN LOG (${s.weightCheckIns.length})', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 6),
        if (s.weightCheckIns.isEmpty)
          const GlassSurface(
            padding: EdgeInsets.all(14),
            child: Text('No check-ins logged yet.', style: TextStyle(fontSize: 12, color: StrydeColors.lightGrey)),
          ),
        ...s.weightCheckIns.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: GlassSurface(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(s.formatHumanDate(c.date), style: const TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey)),
                    Text('${s.toDisplayWeight(c.weightKg)} ${s.unit}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 14),
        const Text('MEASUREMENTS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 6),
        GlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
          child: Column(
            children: List.generate(entries.length, (i) {
              final e = entries[i];
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(border: i < entries.length - 1 ? const Border(bottom: BorderSide(color: StrydeColors.border)) : null),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: const TextStyle(color: StrydeColors.lightGrey, fontSize: 13)),
                    Text(e.value == 0 ? 'Not set' : '${e.value} cm', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class ToolsScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  const ToolsScreen({super.key, required this.store, required this.onOpenDrawer});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  double _target = 60;
  double _rmWeight = 40;
  int _rmReps = 10;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final isLb = s.unit == 'lb';
    final bar = isLb ? 45.0 : 20.0;
    final plates = isLb
        ? [(45.0, 62.0, StrydeColors.accent), (25.0, 50.0, StrydeColors.white), (10.0, 38.0, StrydeColors.lightGrey), (5.0, 30.0, StrydeColors.darkGrey)]
        : [(20.0, 58.0, StrydeColors.accent), (15.0, 50.0, StrydeColors.white), (10.0, 42.0, StrydeColors.lightGrey), (5.0, 34.0, StrydeColors.darkGrey), (2.5, 26.0, const Color(0xFF3E423F))];

    var rem = ((_target - bar) / 2).clamp(0.0, 400.0);
    final loaded = <(double, double, Color)>[];
    for (final pl in plates) {
      while (rem >= pl.$1 - 0.01 && loaded.length < 6) {
        loaded.add(pl);
        rem -= pl.$1;
      }
    }
    final rmEst = (_rmWeight * (1 + _rmReps / 30)).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GlassIconButton(icon: Icons.menu_rounded, onTap: widget.onOpenDrawer),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tools', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                    Text('Plate loader & 1RM', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                  ],
                ),
              ],
            ),
            StrydeTag(s.unit.toUpperCase(), accented: true),
          ],
        ),
        const SizedBox(height: 14),
        GlassSurface(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Barbell Plates', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  Row(
                    children: [
                      StrydeGhostButton(label: '-5', onTap: () => setState(() => _target = (_target - 5).clamp(bar, 400))),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${_target.round()} ${s.unit}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                      StrydeGhostButton(label: '+5', onTap: () => setState(() => _target += 5)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 86,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: StrydeColors.bg, borderRadius: BorderRadius.circular(13), border: Border.all(color: StrydeColors.border)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ...loaded.reversed.map((p) => Container(width: 12, height: p.$2, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: p.$3, borderRadius: BorderRadius.circular(3)))),
                    Container(width: 7, height: 24, decoration: BoxDecoration(color: StrydeColors.lightGrey, borderRadius: BorderRadius.circular(2))),
                    Expanded(child: Container(height: 8, color: StrydeColors.darkGrey)),
                    Container(width: 7, height: 24, decoration: BoxDecoration(color: StrydeColors.lightGrey, borderRadius: BorderRadius.circular(2))),
                    ...loaded.map((p) => Container(width: 12, height: p.$2, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: p.$3, borderRadius: BorderRadius.circular(3)))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('One-Rep Max', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  StrydeTag('$rmEst ${s.unit}', solid: true),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(color: StrydeColors.bg, borderRadius: BorderRadius.circular(11), border: Border.all(color: StrydeColors.borderStrong)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(onTap: () => setState(() => _rmWeight = (_rmWeight - 5).clamp(5, 400)), child: const Text('-', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                          Text('${_rmWeight.round()} ${s.unit}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          InkWell(onTap: () => setState(() => _rmWeight += 5), child: const Text('+', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(color: StrydeColors.bg, borderRadius: BorderRadius.circular(11), border: Border.all(color: StrydeColors.borderStrong)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(onTap: () => setState(() => _rmReps = (_rmReps - 1).clamp(1, 20)), child: const Text('-', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                          Text('$_rmReps reps', style: const TextStyle(fontWeight: FontWeight.w600)),
                          InkWell(onTap: () => setState(() => _rmReps = (_rmReps + 1).clamp(1, 20)), child: const Text('+', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  final ValueChanged<String> onNavigate;
  final VoidCallback onCheckUpdates;

  const SettingsScreen({
    super.key,
    required this.store,
    required this.onOpenDrawer,
    required this.onNavigate,
    required this.onCheckUpdates,
  });

  Future<void> _pickReminderTime(BuildContext context) async {
    final parts = store.eodTime.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 22,
        minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
      ),
    );
    if (picked != null) {
      await store.setEodTime('${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = store;
    const cooldownChoices = [1, 2, 3, 5, 7, 10];
    const slots = ['Flexible', 'Morning', 'Afternoon', 'Evening'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            GlassIconButton(icon: Icons.menu_rounded, onTap: onOpenDrawer),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Settings', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                Text('Preferences & reminders', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        const GlassSurface(
          highlighted: true,
          padding: EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.shield_outlined, color: StrydeColors.accent),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Private on Your Phone', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Text('No account needed. Your workout and meal data stay on this device.', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('DAILY SUMMARY', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 8),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reminder Time', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      Text('Daily recap alert', style: TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                    ],
                  ),
                  StrydeGhostButton(label: s.formatTime12(s.eodTime), active: true, onTap: () => _pickReminderTime(context)),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: StrydeGhostButton(label: "Open Today's Result", onTap: () => onNavigate('eod'))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('WORKOUT & REMINDERS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 8),
        GlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              _row('Weight Unit', Row(children: [
                StrydeGhostButton(label: 'kg', active: s.unit == 'kg', onTap: () => s.setUnit('kg'), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                const SizedBox(width: 6),
                StrydeGhostButton(label: 'lb', active: s.unit == 'lb', onTap: () => s.setUnit('lb'), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
              ])),
              _row('Preferred Time', Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(color: StrydeColors.bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: StrydeColors.borderStrong)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: s.workoutSlot,
                    isDense: true,
                    dropdownColor: StrydeColors.surface,
                    style: const TextStyle(fontSize: 12, color: StrydeColors.white),
                    items: slots.map((sl) => DropdownMenuItem(value: sl, child: Text(sl))).toList(),
                    onChanged: (v) { if (v != null) s.setWorkoutSlot(v); },
                  ),
                ),
              )),
              _row('Default Rest', Row(children: [
                StrydeGhostButton(label: '-15', onTap: () { s.defaultRestSec = (s.defaultRestSec - 15).clamp(30, 300); s.save(); onNavigate('settings'); }, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text('${s.defaultRestSec}s', style: const TextStyle(fontWeight: FontWeight.w700))),
                StrydeGhostButton(label: '+15', onTap: () { s.defaultRestSec = (s.defaultRestSec + 15).clamp(30, 300); s.save(); onNavigate('settings'); }, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: StrydeColors.border))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Cool-Down Time', style: TextStyle(fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      children: cooldownChoices.map((m) {
                        final active = s.cooldownMin == m;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: m == 10 ? 0 : 4),
                            child: SpringTap(
                              onTap: () => s.setCooldownMinutes(m),
                              child: Container(
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? StrydeColors.accent : StrydeColors.bg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: active ? StrydeColors.accent : StrydeColors.borderStrong),
                                ),
                                child: Text('${m}m', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: active ? StrydeColors.accentInk : StrydeColors.lightGrey)),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              _row('Keep Screen Awake', StrydeGhostButton(label: s.keepScreenAwake ? 'On' : 'Off', active: s.keepScreenAwake, onTap: () { s.keepScreenAwake = !s.keepScreenAwake; s.save(); onNavigate('settings'); })),
              _row('Vibrate on Rest End', StrydeGhostButton(label: s.vibrateOnRestEnd ? 'On' : 'Off', active: s.vibrateOnRestEnd, onTap: () { s.vibrateOnRestEnd = !s.vibrateOnRestEnd; s.save(); onNavigate('settings'); })),
              _row('Water Reminders', StrydeGhostButton(label: s.waterReminderEnabled ? 'On' : 'Off', active: s.waterReminderEnabled, onTap: () { s.waterReminderEnabled = !s.waterReminderEnabled; s.save(); onNavigate('settings'); }), last: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('PROFILE & UPDATES', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 8),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              SizedBox(width: double.infinity, child: StrydeGhostButton(label: 'Edit Profile & Photos', onTap: () => onNavigate('edit_profile'), padding: const EdgeInsets.symmetric(vertical: 11))),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: StrydeGhostButton(label: 'Check for Updates', active: true, onTap: onCheckUpdates, padding: const EdgeInsets.symmetric(vertical: 11))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('ABOUT', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 8),
        GlassSurface(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('STRYDE ${s.appVersion}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              const Text('Built by CODE & CHAOS', style: TextStyle(fontSize: 12, color: StrydeColors.lightGrey)),
              const Divider(height: 22, color: StrydeColors.border),
              const Text('Exercise data by RepDB (repdb.co)', style: TextStyle(fontSize: 12, color: StrydeColors.accent, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, Widget trailing, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: StrydeColors.border))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: const TextStyle(fontSize: 13)), trailing],
      ),
    );
  }
}
