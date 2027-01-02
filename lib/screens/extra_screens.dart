import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
    final reportDot = s.monthlyReportReady && !s.monthlyReportSeen;
    final wtDelta = s.weeklyCheckIns.length >= 2
        ? (s.weeklyCheckIns.last.kg - s.weeklyCheckIns.first.kg)
        : (s.weightKg - s.startWeightKg);
    final wtStr = '${wtDelta > 0 ? '+' : ''}${wtDelta.toStringAsFixed(1)}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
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
                        const Text('Progress', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                        Text('${s.planMonths == 12 ? '1-Year' : '${s.planMonths}-Month'} ${s.experience} ${s.goal}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                StrydeGhostButton(label: 'Day', active: _view == 'day', onTap: () => setState(() => _view = 'day'), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6)),
                const SizedBox(width: 4),
                StrydeGhostButton(label: 'Week', active: _view == 'week', onTap: () => setState(() => _view = 'week'), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6)),
                const SizedBox(width: 4),
                StrydeGhostButton(label: 'Month', active: _view == 'month', onTap: () => setState(() => _view = 'month'), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _kpi('${s.currentDayIndex}/${sum.totalDays}', 'day', accent: true)),
            const SizedBox(width: 8),
            Expanded(child: _kpi('${s.streakDays}', 'streak')),
            const SizedBox(width: 8),
            Expanded(child: _kpi(wtStr, 'kg change')),
          ],
        ),
        const SizedBox(height: 10),
        GlassSurface(
          highlighted: true,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('YOUR DAILY TARGETS (${s.experience.toUpperCase()} | ${s.goal.toUpperCase()})', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.6)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text('Steps: ${sum.stepsTarget}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                  Expanded(child: Text('Water: ${(sum.waterMl / 1000).toStringAsFixed(1)}L (${sum.waterMl} ml)', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(child: Text('Calories: ${sum.calLow}-${sum.calHigh}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                  Expanded(child: Text('Protein: ${sum.proteinMin}-${sum.proteinMax}g', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                ],
              ),
              const SizedBox(height: 9),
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
                '${fmtMonthDay(sum.startIso)} to ${fmtShortDate(sum.endIso)} | $doneCount completed ($pct%)',
                style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey),
              ),
              if (sum.aggressiveTimeline) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0x24E0B965),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x73E0B965)),
                  ),
                  child: const Text(
                    'Aggressive Timeline: Nutrition capped safely; rely on daily step targets to close the gap.',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: StrydeColors.warn),
                  ),
                ),
              ],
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
        else if (_view == 'week') ...[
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
        ] else ...[
          const Text('MONTHLY JOURNEY BREAKDOWN', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
          const SizedBox(height: 8),
          ...List.generate(sum.months.length, (i) {
            final m = sum.months[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: GlassSurface(
                padding: const EdgeInsets.all(13),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                        Text('${m.count} scheduled days', style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                      ],
                    ),
                    StrydeTag('Month ${i + 1}', accented: i == 0),
                  ],
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 10),
        SpringTap(
          onTap: () => widget.onNavigate('body'),
          child: GlassSurface(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('Body & Sunday Check-In', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          if (reportDot) ...[
                            const SizedBox(width: 7),
                            Container(width: 9, height: 9, decoration: const BoxDecoration(color: StrydeColors.danger, shape: BoxShape.circle)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.weeklyCheckIns.length} weekly check-ins logged | Front, Back & Side photos',
                        style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey),
                      ),
                    ],
                  ),
                ),
                const StrydeTag('Open', accented: true),
              ],
            ),
          ),
        ),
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
  late final TextEditingController _chestCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _shoulderCtrl;
  String _frontPath = '';
  String _backPath = '';
  String _sidePath = '';

  @override
  void initState() {
    super.initState();
    final s = widget.store;
    _ciCtrl = TextEditingController(text: s.toDisplayWeight(s.weightKg).toString());
    final ch = s.bodyMeasures['Chest'] ?? 0;
    final wa = s.bodyMeasures['Waist'] ?? 0;
    final sh = s.bodyMeasures['Shoulders'] ?? 0;
    _chestCtrl = TextEditingController(text: ch > 0 ? ch.toString() : '');
    _waistCtrl = TextEditingController(text: wa > 0 ? wa.toString() : '');
    _shoulderCtrl = TextEditingController(text: sh > 0 ? sh.toString() : '');
  }

  @override
  void dispose() {
    _ciCtrl.dispose();
    _chestCtrl.dispose();
    _waistCtrl.dispose();
    _shoulderCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(String slot) async {
    final picker = ImagePicker();
    final f = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
    if (f == null || !mounted) return;
    setState(() {
      if (slot == 'front') _frontPath = f.path;
      if (slot == 'back') _backPath = f.path;
      if (slot == 'side') _sidePath = f.path;
    });
  }

  void _openMonthlyReport() {
    final s = widget.store;
    s.markMonthlyReportSeen();
    final list = s.weeklyCheckIns;
    final first = list.isNotEmpty ? list.first : null;
    final last = list.isNotEmpty ? list.last : null;
    final wDiff = (first != null && last != null) ? (first.kg - last.kg) : 0.0;
    final waistDiff = (first != null && last != null && first.waist > 0 && last.waist > 0) ? (first.waist - last.waist) : 0.0;
    final chestDiff = (first != null && last != null && first.chest > 0 && last.chest > 0) ? (last.chest - first.chest) : 0.0;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141614),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MONTHLY JOURNEY REPORT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
                    Text('4 Weeks Completed', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  ],
                ),
                StrydeGhostButton(label: 'Close', onTap: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 14),
            GlassSurface(
              highlighted: true,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(child: _repStat('${wDiff >= 0 ? '-' : '+'}${wDiff.abs().toStringAsFixed(1)} kg', 'weight change', accent: true)),
                  Expanded(child: _repStat('${waistDiff >= 0 ? '-' : '+'}${waistDiff.abs().toStringAsFixed(1)} cm', 'waist')),
                  Expanded(child: _repStat('${chestDiff >= 0 ? '+' : '-'}${chestDiff.abs().toStringAsFixed(1)} cm', 'chest')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: list.reversed.take(4).toList().reversed.map((w) {
                final hasImg = w.frontPhotoPath.isNotEmpty && File(w.frontPhotoPath).existsSync();
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: StrydeColors.bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: StrydeColors.border),
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: AspectRatio(
                            aspectRatio: 3 / 4,
                            child: hasImg
                                ? Image.file(File(w.frontPhotoPath), fit: BoxFit.cover)
                                : Container(
                                    color: const Color(0x14B3BCB5),
                                    alignment: Alignment.center,
                                    child: Text('W${w.weekNum}', style: const TextStyle(fontSize: 10, color: StrydeColors.darkGrey)),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('${w.kg} kg', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            const Text(
              'Strong consistency across 4 Sunday check-ins. Keep moving forward into the next month.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: StrydeColors.lightGrey, height: 1.4),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: StrydePrimaryButton(label: 'Keep Going', onTap: () => Navigator.pop(ctx)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _repStat(String val, String lbl, {bool accent = false}) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: accent ? StrydeColors.accent : StrydeColors.white)),
        const SizedBox(height: 2),
        Text(lbl, style: const TextStyle(fontSize: 9.5, color: StrydeColors.lightGrey)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final sum = s.computePlanSummary();
    final isSunday = DateTime.now().weekday == DateTime.sunday;
    final isBuild = s.goal == 'Muscle Gain' || s.goal == 'Lean Strength' || s.experience == 'Advanced';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GlassIconButton(icon: Icons.chevron_left_rounded, onTap: widget.onOpenDrawer),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Body & Check-In', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    Text('Sunday weekly tracking (${s.goal})', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                  ],
                ),
              ],
            ),
            StrydeTag(isSunday ? 'Sunday Due' : 'Weekly: Sun', accented: !isSunday, solid: isSunday),
          ],
        ),
        const SizedBox(height: 12),
        if (s.monthlyReportReady) ...[
          SpringTap(
            onTap: _openMonthlyReport,
            child: GlassSurface(
              highlighted: true,
              padding: const EdgeInsets.all(14),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MONTHLY JOURNEY REPORT READY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: StrydeColors.accent, letterSpacing: 0.6)),
                        SizedBox(height: 2),
                        Text('Tap to view your 4-week transformation', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  StrydeTag('Open', solid: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        GlassSurface(
          highlighted: true,
          padding: const EdgeInsets.all(15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current Weight', style: TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                  Text('${s.toDisplayWeight(s.weightKg)} ${s.unit}', style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StrydeTag('Target ${s.toDisplayWeight(s.targetWeightKg)} ${s.unit}', accented: true),
                  const SizedBox(height: 4),
                  Text('BMI ${sum.bmi} | ${s.experience}', style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SUNDAY CHECK-IN (${s.goal == 'Fat Loss' ? 'FAT LOSS' : 'SIZE & MEASURE'})', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.6)),
                  StrydeTag('${s.weeklyCheckIns.length} wks'),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: InputFieldBox(label: 'Weight (${s.unit})', controller: _ciCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                  const SizedBox(width: 7),
                  Expanded(child: InputFieldBox(label: 'Chest (cm)', controller: _chestCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), hint: '0')),
                  const SizedBox(width: 7),
                  Expanded(child: InputFieldBox(label: 'Waist (cm)', controller: _waistCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), hint: '0')),
                ],
              ),
              if (isBuild) ...[
                const SizedBox(height: 9),
                InputFieldBox(label: 'Shoulders (cm)', controller: _shoulderCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), hint: '0'),
              ],
              const SizedBox(height: 12),
              const Text('WEEKLY PROGRESS PHOTOS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.6)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _photoSlot('Front', _frontPath, () => _pickPhoto('front'))),
                  const SizedBox(width: 7),
                  Expanded(child: _photoSlot('Back', _backPath, () => _pickPhoto('back'))),
                  const SizedBox(width: 7),
                  Expanded(child: _photoSlot('Side', _sidePath, () => _pickPhoto('side'))),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: StrydePrimaryButton(
                  label: 'Save Sunday Check-In',
                  onTap: () async {
                    final rawW = double.tryParse(_ciCtrl.text) ?? s.toDisplayWeight(s.weightKg);
                    final unlocked = await s.saveSundayCheckIn(
                      kg: s.fromDisplayWeight(rawW),
                      chest: double.tryParse(_chestCtrl.text) ?? 0,
                      waist: double.tryParse(_waistCtrl.text) ?? 0,
                      shoulders: double.tryParse(_shoulderCtrl.text) ?? 0,
                      frontSrc: _frontPath,
                      backSrc: _backPath,
                      sideSrc: _sidePath,
                    );
                    if (!mounted) return;
                    setState(() {
                      _frontPath = '';
                      _backPath = '';
                      _sidePath = '';
                    });
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: StrydeColors.surface,
                          content: Text(
                            unlocked
                                ? 'Monthly Journey Report is ready! Tap the banner above to view.'
                                : 'Sunday check-in saved (${(4 - s.weeklyCheckIns.length).clamp(0, 4)} more until Monthly Report).',
                            style: const TextStyle(color: StrydeColors.accent),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Missed Sunday check-ins send a reminder alert even when the app is closed.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: StrydeColors.lightGrey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('WEEKLY LOG (${s.weeklyCheckIns.length})', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey)),
        const SizedBox(height: 6),
        if (s.weeklyCheckIns.isEmpty)
          const GlassSurface(
            padding: EdgeInsets.all(14),
            child: Text('No Sunday check-ins saved yet. Save 4 weeks to unlock your Monthly Journey Report.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
          ),
        ...s.weeklyCheckIns.reversed.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: GlassSurface(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Week ${c.weekNum} | ${s.formatHumanDate(c.dateIso)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.accent)),
                        Text(
                          'Chest ${c.chest > 0 ? c.chest : '-'} cm | Waist ${c.waist > 0 ? c.waist : '-'} cm${c.shoulders > 0 ? ' | Sh ${c.shoulders}' : ''}',
                          style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey),
                        ),
                      ],
                    ),
                    Text('${s.toDisplayWeight(c.kg)} ${s.unit}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _photoSlot(String label, String path, VoidCallback onTap) {
    final filled = path.isNotEmpty && File(path).existsSync();
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Container(
          decoration: BoxDecoration(
            color: StrydeColors.bg,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: filled ? StrydeColors.accentBorder : const Color(0x4DB3BCB5),
              width: filled ? 1.4 : 1.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (filled)
                Image.file(File(path), fit: BoxFit.cover)
              else
                const Center(child: Icon(Icons.add_a_photo_outlined, size: 22, color: StrydeColors.lightGrey)),
              Positioned(
                bottom: 5,
                left: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xB80A0B0A), borderRadius: BorderRadius.circular(6)),
                  child: Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: filled ? StrydeColors.accent : StrydeColors.lightGrey)),
                ),
              ),
            ],
          ),
        ),
      ),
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
              _row('Diet Preference', Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(color: StrydeColors.bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: StrydeColors.borderStrong)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: const ['Vegetarian', 'Eggetarian', 'Non-Veg'].contains(s.diet) ? s.diet : 'Non-Veg',
                    isDense: true,
                    dropdownColor: StrydeColors.surface,
                    style: const TextStyle(fontSize: 12, color: StrydeColors.white),
                    items: const ['Vegetarian', 'Eggetarian', 'Non-Veg']
                        .map((dt) => DropdownMenuItem(value: dt, child: Text(dt)))
                        .toList(),
                    onChanged: (v) { if (v != null) s.setDiet(v); },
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
