import 'package:intl/intl.dart';
import '../models/models.dart';

class WeekPhase {
  final String title;
  final String sub;
  final String cardio;
  final String sets;
  final String reps;
  final String rest;
  final String mode;

  const WeekPhase({
    required this.title,
    required this.sub,
    required this.cardio,
    required this.sets,
    required this.reps,
    required this.rest,
    required this.mode,
  });
}

class MonthSegment {
  final String label;
  final int count;
  const MonthSegment(this.label, this.count);
}

class PlanSummary {
  final int calories;
  final int calLow;
  final int calHigh;
  final int bmrFloor;
  final int tdee;
  final double weeklyChangeKg;
  final bool aggressiveTimeline;
  final String goal;
  final String diet;
  final int proteinG;
  final int proteinMin;
  final int proteinMax;
  final int carbsG;
  final int fatG;
  final int waterMl;
  final int morningWaterMl;
  final int stepsTarget;
  final double bmi;
  final int mornP;
  final int aftP;
  final int eveP;
  final String mornMeal;
  final String aftMeal;
  final String eveMeal;
  final String startIso;
  final String endIso;
  final int totalDays;
  final int totalWeeks;
  final List<MonthSegment> months;

  const PlanSummary({
    required this.calories,
    required this.calLow,
    required this.calHigh,
    required this.bmrFloor,
    required this.tdee,
    required this.weeklyChangeKg,
    required this.aggressiveTimeline,
    required this.goal,
    required this.diet,
    required this.proteinG,
    required this.proteinMin,
    required this.proteinMax,
    required this.carbsG,
    required this.fatG,
    required this.waterMl,
    required this.morningWaterMl,
    required this.stepsTarget,
    required this.bmi,
    required this.mornP,
    required this.aftP,
    required this.eveP,
    required this.mornMeal,
    required this.aftMeal,
    required this.eveMeal,
    required this.startIso,
    required this.endIso,
    required this.totalDays,
    required this.totalWeeks,
    required this.months,
  });
}

String normalizeGoal(String g) {
  switch (g) {
    case 'Lean Strength':
      return 'Lean Body';
    case 'Muscle Gain':
      return 'Body Gaining';
    case 'General Fitness':
      return 'General Workout';
    default:
      return g.isEmpty ? 'Fat Loss' : g;
  }
}

({String morn, String aft, String eve}) buildAccurateMeals({
  required String diet,
  required int mornP,
  required int aftP,
  required int eveP,
}) {
  int r5(double n) => ((n / 5).round() * 5).clamp(20, 300);

  if (diet == 'Vegetarian') {
    final mPaneer = r5((mornP - 12) / 0.18).clamp(30, 180);
    final mActual = (12 + mPaneer * 0.18).round();
    final aSoya = r5((aftP - 14) / 0.52).clamp(20, 80);
    final aActual = (14 + aSoya * 0.52).round();
    final eTofu = r5((eveP - 10) / 0.12).clamp(50, 250);
    final eActual = (10 + eTofu * 0.12).round();
    return (
      morn: '${mPaneer}g paneer + 50g oats + 1 bowl curd (~${mActual}g P)',
      aft: '${aSoya}g soya chunks + 1 bowl dal + rice (~${aActual}g P)',
      eve: '${eTofu}g tofu + 2 chapati + 1 bowl curd (~${eActual}g P)',
    );
  }
  if (diet == 'Eggetarian') {
    final mWhites = ((mornP - 29) / 3.6).round().clamp(0, 6);
    final mActual = (29 + mWhites * 3.6).round();
    final mStr = mWhites > 0
        ? '2 whole eggs + $mWhites whites + oats + curd (~${mActual}g P)'
        : '2 whole eggs + 50g oats + curd (~29g P)';
    final aSoya = r5((aftP - 14) / 0.52).clamp(20, 85);
    final aActual = (14 + aSoya * 0.52).round();
    final ePaneer = r5((eveP - 18) / 0.18).clamp(25, 160);
    final eActual = (18 + ePaneer * 0.18).round();
    return (
      morn: mStr,
      aft: '${aSoya}g soya chunks + 1 bowl dal + rice (~${aActual}g P)',
      eve: '2 eggs + ${ePaneer}g paneer + 2 chapati (~${eActual}g P)',
    );
  }
  final mWhites = ((mornP - 25) / 3.6).round().clamp(0, 6);
  final mActual = (25 + mWhites * 3.6).round();
  final aChk = ((((aftP - 14) / 0.31) / 10).round() * 10).clamp(60, 240);
  final aActual = (14 + aChk * 0.31).round();
  final eFish = ((((eveP - 10) / 0.22) / 10).round() * 10).clamp(60, 220);
  final eActual = (10 + eFish * 0.22).round();
  return (
    morn: mWhites > 0
        ? '2 eggs + $mWhites whites + oats + curd (~${mActual}g P)'
        : '2 eggs + 50g oats + curd (~25g P)',
    aft: '${aChk}g chicken + 1 bowl dal + rice (~${aActual}g P)',
    eve: '${eFish}g fish/chicken + 2 chapati + veg (~${eActual}g P)',
  );
}

class DayStep {
  final String id;
  final String kind; // steps | mwater | meal | ex | cooldown | water
  final String? exId;
  final String title;
  final String detail;
  final int defaultSets;
  final int defaultReps;
  final String unitLabel;
  final int coolMin;
  final int targetSteps;
  final int targetMl;
  final bool isExtra;

  const DayStep({
    required this.id,
    required this.kind,
    this.exId,
    required this.title,
    required this.detail,
    this.defaultSets = 2,
    this.defaultReps = 10,
    this.unitLabel = 'Reps',
    this.coolMin = 5,
    this.targetSteps = 0,
    this.targetMl = 0,
    this.isExtra = false,
  });
}

(int, int) calcExercisePrescription({
  required int baseSets,
  required int baseReps,
  required String unitLabel,
  required double weightKg,
  required double heightCm,
  required int age,
  required String gender,
  required String experience,
  required String goal,
  required int weekNum,
}) {
  final w = weightKg < 30 ? 70.0 : weightKg;
  final h = heightCm < 120 ? 170.0 : heightCm;
  final bmi = w / ((h / 100) * (h / 100));
  var sets = baseSets;
  var reps = baseReps;

  if (experience == 'Advanced') {
    sets = (sets + 1).clamp(1, 5);
  } else if (experience == 'Beginner' && bmi >= 30 && weekNum <= 2) {
    sets = sets.clamp(1, 2);
  }
  if (age >= 50 && unitLabel == 'Reps') {
    reps = (reps - 2).clamp(6, 20);
  }
  if (goal == 'Fat Loss' && unitLabel == 'Reps' && experience != 'Beginner') {
    reps = (reps + 2).clamp(6, 20);
  }
  final wkBoost = ((weekNum - 1) ~/ 4).clamp(0, 3);
  if (unitLabel == 'Reps') {
    reps += wkBoost * 2;
  } else if (unitLabel == 'Sec') {
    reps += wkBoost * 5;
  } else if (unitLabel == 'Min') {
    reps += wkBoost * 2;
  }
  if (gender == 'Female' && unitLabel == 'Reps' && baseReps >= 10) {
    reps = (reps + 1).clamp(6, 20);
  }
  return (sets, reps);
}

class DayPlan {
  final int dayNum;
  final int weekNum;
  final String dateIso;
  final bool isRestDay;
  final bool isFlexDay;
  final String dayTitle;
  final String dayFocus;
  final String dayNote;
  final WeekPhase phase;
  final PlanSummary summary;
  final List<String> awareness;
  final List<DayStep> steps;
  final int exCount;
  final int extraCount;
  final int moreRemaining;

  const DayPlan({
    required this.dayNum,
    required this.weekNum,
    required this.dateIso,
    required this.isRestDay,
    required this.isFlexDay,
    required this.dayTitle,
    required this.dayFocus,
    required this.dayNote,
    required this.phase,
    required this.summary,
    required this.awareness,
    required this.steps,
    required this.exCount,
    required this.extraCount,
    required this.moreRemaining,
  });
}

class _ExTuple {
  final String id;
  final int sets;
  final int reps;
  final String unitLabel;
  final String prefix;
  final bool isExtra;

  const _ExTuple(this.id, this.sets, this.reps, this.unitLabel, this.prefix, {this.isExtra = false});
}

DateTime parseIsoDate(String iso) {
  final parts = iso.split('-');
  if (parts.length == 3) {
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y != null && m != null && d != null) return DateTime(y, m, d);
  }
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String toIsoDate(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

String addDaysIso(String iso, int days) => toIsoDate(parseIsoDate(iso).add(Duration(days: days)));

String addMonthsRealIso(String iso, int months) {
  final dt = parseIsoDate(iso);
  final targetMonth = dt.month + months;
  final year = dt.year + ((targetMonth - 1) ~/ 12);
  final month = ((targetMonth - 1) % 12) + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  final day = dt.day > lastDay ? lastDay : dt.day;
  return toIsoDate(DateTime(year, month, day));
}

int diffDaysReal(String startIso, String endIso) {
  final d = parseIsoDate(endIso).difference(parseIsoDate(startIso)).inDays;
  return d < 1 ? 1 : d;
}

String fmtMonthDay(String iso) => DateFormat('MMM d').format(parseIsoDate(iso));

String fmtShortDate(String iso) => DateFormat('EEE, MMM d, y').format(parseIsoDate(iso));

List<MonthSegment> buildMonthBreakdown(String startIso, String endIso) {
  final out = <MonthSegment>[];
  var cur = parseIsoDate(startIso);
  final end = parseIsoDate(endIso);
  while (cur.isBefore(end)) {
    final label = DateFormat('MMM yy').format(cur);
    final lastOfMonth = DateTime(cur.year, cur.month + 1, 0);
    final lastEnd = end.subtract(const Duration(days: 1));
    final segEnd = lastOfMonth.isBefore(end) ? lastOfMonth : lastEnd;
    final count = segEnd.difference(cur).inDays + 1;
    out.add(MonthSegment(label, count < 1 ? 1 : count));
    cur = DateTime(cur.year, cur.month + 1, 1);
  }
  return out;
}

WeekPhase getWeekPhase(int weekNum, String exp, String goal) {
  final mNum = ((weekNum - 1) ~/ 4) + 1;
  final wInM = ((weekNum - 1) % 4) + 1;
  if (exp == 'Beginner') {
    if (weekNum == 1) {
      return const WeekPhase(
        title: 'Cardio & Mobility Base',
        sub: 'Low-impact breathing, stamina and posture',
        cardio: '20 min brisk walk',
        sets: '2 sets',
        reps: '10-12 reps',
        rest: '60-90s',
        mode: 'wk1_cardio',
      );
    }
    if (weekNum == 2) {
      return const WeekPhase(
        title: 'Cardio + Basic Movements',
        sub: 'Simple full-body patterns with steady cardio',
        cardio: '20 min steady cardio',
        sets: '2 sets',
        reps: '10-12 reps',
        rest: '60-90s',
        mode: 'wk2_basics',
      );
    }
    if (weekNum == 3) {
      return const WeekPhase(
        title: 'Foundation Endurance',
        sub: 'Slightly higher sets before muscle splits',
        cardio: '20 min moderate cardio',
        sets: '2-3 sets',
        reps: '10-12 reps',
        rest: '75s',
        mode: 'wk3_basics',
      );
    }
    return WeekPhase(
      title: 'Month $mNum: Split + Cardio',
      sub: 'Dedicated muscle days with recovery spacing',
      cardio: goal == 'Fat Loss' ? '15 min cardio finish' : '10-15 min easy cardio',
      sets: '3 sets',
      reps: '8-12 reps',
      rest: '90s',
      mode: 'split',
    );
  }

  if (exp == 'Intermediate') {
    if (wInM == 4) {
      return const WeekPhase(
        title: 'Active Deload Week',
        sub: 'Lighter loads for joint recovery',
        cardio: '15 min easy walk',
        sets: '2 sets',
        reps: '8-10 reps',
        rest: '90-120s',
        mode: 'deload',
      );
    }
    return WeekPhase(
      title: 'Month $mNum Wk $wInM: $goal',
      sub: 'Push / Pull / Legs / Upper / Lower rotation',
      cardio: '15 min steady cardio',
      sets: '3-4 sets',
      reps: '6-12 reps',
      rest: '90-120s',
      mode: 'inter_split',
    );
  }

  if (wInM == 4) {
    return const WeekPhase(
      title: 'Taper & Recovery Week',
      sub: 'Lower volume 40% to recover strong',
      cardio: '15 min recovery flush',
      sets: '2-3 sets',
      reps: '5-8 crisp reps',
      rest: '150s',
      mode: 'deload',
    );
  }
  return WeekPhase(
    title: 'Block $mNum Wk $wInM: Heavy Split',
    sub: 'Compound lifts first, accessories after',
    cardio: '15 min conditioning',
    sets: '4 sets',
    reps: '6-10 reps',
    rest: '120-180s',
    mode: 'adv_split',
  );
}

List<_ExTuple> _splitExercisesForDay(int dayInWeek, String exp, int weeklyDays) {
  if (exp == 'Beginner' && weeklyDays == 4) {
    switch (dayInWeek) {
      case 1:
        return const [
          _ExTuple('incline-push-ups', 2, 10, 'Reps', 'Warm-Up'),
          _ExTuple('db-bench-press', 3, 10, 'Reps', 'Chest'),
          _ExTuple('single-arm-db-row', 3, 10, 'Reps', 'Back'),
          _ExTuple('dumbbell-shoulder-press', 2, 10, 'Reps', 'Shoulders'),
          _ExTuple('tricep-pushdown', 2, 12, 'Reps', 'Triceps'),
          _ExTuple('bicep-curl', 2, 12, 'Reps', 'Biceps'),
          _ExTuple('walking', 1, 15, 'Min', 'Cardio'),
        ];
      case 2:
        return const [
          _ExTuple('90-90-hold', 2, 30, 'Sec', 'Warm-Up'),
          _ExTuple('goblet-squat', 3, 10, 'Reps', 'Quads'),
          _ExTuple('romanian-deadlift', 3, 10, 'Reps', 'Hamstrings'),
          _ExTuple('glute-bridge', 3, 12, 'Reps', 'Glutes'),
          _ExTuple('standing-calf-raise', 3, 15, 'Reps', 'Calves'),
          _ExTuple('plank', 2, 30, 'Sec', 'Core'),
          _ExTuple('walking', 1, 15, 'Min', 'Cardio'),
        ];
      case 3:
        return const [
          _ExTuple('jumping-jacks', 2, 20, 'Reps', 'Warm-Up'),
          _ExTuple('lat-pulldown', 3, 10, 'Reps', 'Back'),
          _ExTuple('incline-db-press', 3, 10, 'Reps', 'Chest'),
          _ExTuple('lateral-raise', 2, 12, 'Reps', 'Shoulders'),
          _ExTuple('face-pull', 2, 15, 'Reps', 'Rear Delts'),
          _ExTuple('hammer-curl', 2, 12, 'Reps', 'Biceps'),
          _ExTuple('cycling', 1, 15, 'Min', 'Cardio'),
        ];
      default:
        return const [
          _ExTuple('high-knees', 2, 20, 'Reps', 'Warm-Up'),
          _ExTuple('leg-press', 3, 10, 'Reps', 'Quads'),
          _ExTuple('hip-thrust', 3, 12, 'Reps', 'Glutes'),
          _ExTuple('seated-leg-curl', 3, 12, 'Reps', 'Hamstrings'),
          _ExTuple('bodyweight-reverse-lunge', 2, 10, 'Reps', 'Legs'),
          _ExTuple('dead-bug', 2, 12, 'Reps', 'Core'),
          _ExTuple('air-bike', 1, 15, 'Min', 'Cardio'),
        ];
    }
  }

  if (exp == 'Intermediate') {
    switch (dayInWeek) {
      case 1:
        return const [
          _ExTuple('jumping-jacks', 2, 25, 'Reps', 'Warm-Up'),
          _ExTuple('bench-press', 3, 8, 'Reps', 'Chest'),
          _ExTuple('incline-db-press', 3, 10, 'Reps', 'Upper Chest'),
          _ExTuple('db-fly', 3, 12, 'Reps', 'Chest Fly'),
          _ExTuple('dumbbell-shoulder-press', 3, 10, 'Reps', 'Shoulders'),
          _ExTuple('lateral-raise', 3, 12, 'Reps', 'Side Delts'),
          _ExTuple('tricep-pushdown', 3, 12, 'Reps', 'Triceps'),
        ];
      case 2:
        return const [
          _ExTuple('high-knees', 2, 25, 'Reps', 'Warm-Up'),
          _ExTuple('barbell-row', 3, 8, 'Reps', 'Back'),
          _ExTuple('lat-pulldown', 3, 10, 'Reps', 'Lats'),
          _ExTuple('seated-cable-row', 3, 10, 'Reps', 'Mid Back'),
          _ExTuple('face-pull', 3, 15, 'Reps', 'Rear Delts'),
          _ExTuple('bicep-curl', 3, 12, 'Reps', 'Biceps'),
          _ExTuple('hammer-curl', 3, 12, 'Reps', 'Arms'),
        ];
      case 3:
        return const [
          _ExTuple('90-90-hold', 2, 30, 'Sec', 'Warm-Up'),
          _ExTuple('squat', 3, 8, 'Reps', 'Quads'),
          _ExTuple('romanian-deadlift', 3, 10, 'Reps', 'Hamstrings'),
          _ExTuple('leg-press', 3, 10, 'Reps', 'Quads'),
          _ExTuple('seated-leg-curl', 3, 12, 'Reps', 'Hamstrings'),
          _ExTuple('standing-calf-raise', 4, 15, 'Reps', 'Calves'),
          _ExTuple('plank', 3, 40, 'Sec', 'Core'),
        ];
      case 4:
        return const [
          _ExTuple('incline-push-ups', 2, 12, 'Reps', 'Warm-Up'),
          _ExTuple('db-bench-press', 3, 10, 'Reps', 'Chest'),
          _ExTuple('single-arm-db-row', 3, 10, 'Reps', 'Back'),
          _ExTuple('arnold-press', 3, 10, 'Reps', 'Shoulders'),
          _ExTuple('rear-delt-fly', 3, 15, 'Reps', 'Rear Delts'),
          _ExTuple('overhead-tricep-extension', 3, 12, 'Reps', 'Triceps'),
          _ExTuple('bicep-curl', 3, 12, 'Reps', 'Biceps'),
        ];
      case 5:
        return const [
          _ExTuple('glute-bridge', 2, 12, 'Reps', 'Warm-Up'),
          _ExTuple('hip-thrust', 3, 10, 'Reps', 'Glutes'),
          _ExTuple('bulgarian-split-squat', 3, 10, 'Reps', 'Legs'),
          _ExTuple('sumo-deadlift', 3, 8, 'Reps', 'Posterior'),
          _ExTuple('fire-hydrant', 2, 15, 'Reps', 'Glutes'),
          _ExTuple('hanging-leg-raise', 3, 12, 'Reps', 'Core'),
          _ExTuple('bicycle-crunch', 3, 16, 'Reps', 'Core'),
        ];
      default:
        return const [
          _ExTuple('jumping-jacks', 2, 30, 'Reps', 'Warm-Up'),
          _ExTuple('high-knees', 3, 25, 'Reps', 'Cardio'),
          _ExTuple('heel-flicks', 3, 25, 'Reps', 'Cardio'),
          _ExTuple('mountain-climbers', 3, 20, 'Reps', 'Cardio'),
          _ExTuple('burpees', 2, 12, 'Reps', 'Conditioning'),
          _ExTuple('jump-squat', 2, 12, 'Reps', 'Power'),
          _ExTuple('cycling', 1, 20, 'Min', 'Steady Cardio'),
        ];
    }
  }

  final isAdv = exp == 'Advanced';
  switch (dayInWeek) {
    case 1:
      return [
        _ExTuple(isAdv ? 'push-up' : 'incline-push-ups', 2, 12, 'Reps', 'Warm-Up'),
        _ExTuple(isAdv ? 'bench-press' : 'db-bench-press', isAdv ? 4 : 3, isAdv ? 6 : 10, 'Reps', 'Chest'),
        const _ExTuple('incline-db-press', 3, 10, 'Reps', 'Upper Chest'),
        _ExTuple(isAdv ? 'cable-fly' : 'db-fly', 3, 12, 'Reps', 'Chest Fly'),
        _ExTuple(isAdv ? 'dips' : 'bench-dips', 3, 10, 'Reps', 'Triceps'),
        const _ExTuple('tricep-pushdown', 3, 12, 'Reps', 'Triceps'),
        _ExTuple(isAdv ? 'running' : 'walking', 1, 15, 'Min', 'Cardio Finish'),
      ];
    case 2:
      return [
        const _ExTuple('inverted-row', 2, 10, 'Reps', 'Warm-Up'),
        _ExTuple(isAdv ? 'barbell-row' : 'single-arm-db-row', isAdv ? 4 : 3, isAdv ? 8 : 10, 'Reps', 'Back'),
        _ExTuple(isAdv ? 'pull-up' : 'lat-pulldown', 3, isAdv ? 8 : 10, 'Reps', 'Lats'),
        const _ExTuple('seated-cable-row', 3, 10, 'Reps', 'Mid Back'),
        const _ExTuple('face-pull', 3, 15, 'Reps', 'Rear Delts'),
        const _ExTuple('bicep-curl', 3, 12, 'Reps', 'Biceps'),
        _ExTuple(isAdv ? 'rowing-machine' : 'walking', 1, 15, 'Min', 'Cardio Finish'),
      ];
    case 3:
      return [
        const _ExTuple('90-90-hold', 2, 30, 'Sec', 'Warm-Up'),
        _ExTuple(isAdv ? 'squat' : 'goblet-squat', isAdv ? 4 : 3, isAdv ? 6 : 10, 'Reps', 'Quads'),
        const _ExTuple('leg-press', 3, 10, 'Reps', 'Quads'),
        _ExTuple(isAdv ? 'bulgarian-split-squat' : 'walking-lunge', 3, 10, 'Reps', 'Thighs'),
        const _ExTuple('leg-extension', 3, 12, 'Reps', 'Quads'),
        const _ExTuple('standing-calf-raise', 3, 15, 'Reps', 'Calves'),
        const _ExTuple('plank', 2, 35, 'Sec', 'Core Hold'),
      ];
    case 4:
      return [
        const _ExTuple('jumping-jacks', 2, 20, 'Reps', 'Warm-Up'),
        _ExTuple(isAdv ? 'arnold-press' : 'dumbbell-shoulder-press', 3, 10, 'Reps', 'Shoulders'),
        const _ExTuple('lateral-raise', 3, 12, 'Reps', 'Side Delts'),
        const _ExTuple('rear-delt-fly', 3, 15, 'Reps', 'Rear Delts'),
        const _ExTuple('face-pull', 3, 15, 'Reps', 'Posture'),
        _ExTuple(isAdv ? 'hanging-leg-raise' : 'bicycle-crunch', 3, 12, 'Reps', 'Core'),
        _ExTuple(isAdv ? 'cycling' : 'walking', 1, 15, 'Min', 'Cardio Finish'),
      ];
    case 5:
      return [
        const _ExTuple('glute-bridge', 2, 12, 'Reps', 'Warm-Up'),
        _ExTuple(isAdv ? 'sumo-deadlift' : 'romanian-deadlift', 3, isAdv ? 8 : 10, 'Reps', 'Posterior'),
        _ExTuple(isAdv ? 'dumbbell-hip-thrust' : 'hip-thrust', 3, 12, 'Reps', 'Glutes'),
        const _ExTuple('seated-leg-curl', 3, 12, 'Reps', 'Hamstrings'),
        const _ExTuple('bodyweight-reverse-lunge', 3, 10, 'Reps', 'Glutes'),
        const _ExTuple('fire-hydrant', 2, 15, 'Reps', 'Glutes'),
        const _ExTuple('air-bike', 1, 15, 'Min', 'Cardio Finish'),
      ];
    default:
      return [
        const _ExTuple('90-90-hold', 2, 30, 'Sec', 'Warm-Up'),
        const _ExTuple('jumping-jacks', 2, 25, 'Reps', 'Cardio'),
        const _ExTuple('high-knees', 2, 25, 'Reps', 'Cardio'),
        const _ExTuple('heel-flicks', 2, 25, 'Reps', 'Cardio'),
        const _ExTuple('mountain-climbers', 2, 20, 'Reps', 'Core Cardio'),
        _ExTuple(isAdv ? 'burpees' : 'running', isAdv ? 2 : 1, isAdv ? 12 : 15, isAdv ? 'Reps' : 'Min', 'Cardio'),
        const _ExTuple('dead-bug', 2, 12, 'Reps', 'Core'),
      ];
  }
}

(String, String) _splitMeta(int dayInWeek, String exp, int weeklyDays) {
  if (exp == 'Beginner' && weeklyDays == 4) {
    switch (dayInWeek) {
      case 1:
        return ('Upper Body A', 'chest');
      case 2:
        return ('Lower Body A', 'legs');
      case 3:
        return ('Upper Body B', 'back');
      default:
        return ('Lower Body B', 'glutes');
    }
  }
  if (exp == 'Intermediate') {
    switch (dayInWeek) {
      case 1:
        return ('Push: Chest, Shoulders & Tri', 'chest');
      case 2:
        return ('Pull: Back, Rear Delts & Bi', 'back');
      case 3:
        return ('Legs: Quads, Hams & Calves', 'legs');
      case 4:
        return ('Upper: Strength & Volume', 'chest');
      case 5:
        return ('Lower: Glutes, Hams & Core', 'glutes');
      default:
        return ('Cardio & Conditioning', 'cardio');
    }
  }
  final isAdv = exp == 'Advanced';
  switch (dayInWeek) {
    case 1:
      return (isAdv ? 'Chest & Triceps (Heavy)' : 'Chest & Triceps', 'chest');
    case 2:
      return (isAdv ? 'Back & Biceps (Heavy)' : 'Back & Biceps', 'back');
    case 3:
      return ('Legs: Quads & Calves', 'legs');
    case 4:
      return ('Shoulders & Core', 'shoulders');
    case 5:
      return ('Glutes & Hamstrings', 'glutes');
    default:
      return (isAdv ? 'Conditioning & Weak Points' : 'Cardio & Mobility', 'cardio');
  }
}

List<ExerciseRecord> extraPoolForDay({
  required List<ExerciseRecord> catalog,
  required Set<String> usedIds,
  required String mode,
  required String exp,
  required String focus,
}) {
  final cardioPool = catalog
      .where((e) => !usedIds.contains(e.id) && (e.category == 'cardio' || e.category == 'plyometrics'))
      .toList();
  final bwCardioFirst = [
    ...cardioPool.where((e) => e.equipment == 'bodyweight'),
    ...cardioPool.where((e) => e.equipment != 'bodyweight'),
  ];
  final coreMobPool = catalog
      .where((e) =>
          !usedIds.contains(e.id) &&
          (e.bodyPart == 'core' || e.category == 'stretching') &&
          (exp != 'Beginner' || e.difficulty != 'advanced'))
      .toList();

  if (mode == 'wk1_cardio' || focus == 'cardio') {
    final bwStr = catalog
        .where((e) =>
            !usedIds.contains(e.id) &&
            e.category == 'strength' &&
            e.equipment == 'bodyweight' &&
            (exp != 'Beginner' || e.difficulty != 'advanced'))
        .toList();
    return [...bwCardioFirst, ...coreMobPool, ...bwStr];
  }

  bool matchFocus(ExerciseRecord e) {
    switch (focus) {
      case 'chest':
        return e.bodyPart == 'chest' || e.bodyPart == 'upper_arms';
      case 'back':
        return e.bodyPart == 'back' || e.bodyPart == 'upper_arms';
      case 'legs':
        return e.bodyPart == 'upper_legs' || e.bodyPart == 'lower_legs';
      case 'glutes':
        return e.primaryMuscles.any((m) => m.contains('glute') || m.contains('hamstring')) ||
            e.bodyPart == 'upper_legs';
      case 'shoulders':
        return e.bodyPart == 'shoulders' || e.bodyPart == 'core';
      default:
        return e.category == 'strength' || e.category == 'cardio';
    }
  }

  final focusPool = catalog
      .where((e) => !usedIds.contains(e.id) && matchFocus(e) && (exp != 'Beginner' || e.difficulty != 'advanced'))
      .toList();

  final mixed = <ExerciseRecord>[];
  final maxLen = focusPool.length > bwCardioFirst.length ? focusPool.length : bwCardioFirst.length;
  for (var i = 0; i < maxLen; i++) {
    if (i * 2 < focusPool.length) mixed.add(focusPool[i * 2]);
    if (i * 2 + 1 < focusPool.length) mixed.add(focusPool[i * 2 + 1]);
    if (i < bwCardioFirst.length) mixed.add(bwCardioFirst[i]);
  }
  return mixed;
}

DayPlan buildPlannedDay({
  required int dayNum,
  required PlanSummary summary,
  required String startDateIso,
  required String experience,
  required String goal,
  required String workoutSlot,
  required int weeklyDays,
  required int cooldownMin,
  double weightKg = 74,
  double heightCm = 175,
  int age = 24,
  String gender = 'Male',
  required List<ExerciseRecord> catalog,
  required List<String> extraIds,
  required ExerciseRecord? Function(String id) lookup,
}) {
  final weekNum = ((dayNum - 1) ~/ 7) + 1;
  final phase = getWeekPhase(weekNum, experience, goal);
  final dateIso = addDaysIso(startDateIso, dayNum - 1);
  final dayInWeek = ((dayNum - 1) % 7) + 1;
  final isFlexDay = dayInWeek == 7;
  final isRestDay = dayInWeek > weeklyDays || isFlexDay;

  var dayTitle = phase.title;
  var dayFocus = 'cardio';
  var dayNote = phase.sub;
  final base = <_ExTuple>[];

  if (isRestDay) {
    dayTitle = isFlexDay ? 'Rest & Flexible Meal' : 'Active Recovery Day';
    dayFocus = 'recovery';
    dayNote = isFlexDay
        ? 'Enjoy one favorite meal or extra carbs today while keeping protein steady.'
        : 'Easy walking and gentle stretching help muscles repair stronger.';
    base.addAll(const [
      _ExTuple('walking', 1, 20, 'Min', 'Easy Walk'),
      _ExTuple('90-90-hold', 2, 30, 'Sec', 'Hip Mobility'),
      _ExTuple('dead-bug', 2, 10, 'Reps', 'Gentle Core'),
    ]);
  } else if (phase.mode == 'wk1_cardio') {
    dayTitle = 'Cardio & Mobility Base';
    dayFocus = 'cardio';
    if (dayInWeek % 2 == 1) {
      base.addAll(const [
        _ExTuple('90-90-hold', 2, 30, 'Sec', 'Warm-Up'),
        _ExTuple('jumping-jacks', 2, 20, 'Reps', 'Cardio'),
        _ExTuple('high-knees', 2, 20, 'Reps', 'Cardio'),
        _ExTuple('walking', 1, 20, 'Min', 'Cardio Base'),
        _ExTuple('plank', 2, 30, 'Sec', 'Core Hold'),
        _ExTuple('push-up', 2, 8, 'Reps', 'Form Practice'),
        _ExTuple('bodyweight-squat', 2, 10, 'Reps', 'Form Practice'),
      ]);
    } else {
      base.addAll(const [
        _ExTuple('90-90-hold', 2, 30, 'Sec', 'Warm-Up'),
        _ExTuple('heel-flicks', 2, 20, 'Reps', 'Cardio'),
        _ExTuple('mountain-climbers', 2, 16, 'Reps', 'Cardio'),
        _ExTuple('running', 1, 15, 'Min', 'Cardio Base'),
        _ExTuple('dead-bug', 2, 10, 'Reps', 'Core Hold'),
        _ExTuple('glute-bridge', 2, 12, 'Reps', 'Form Practice'),
        _ExTuple('bird-dog', 2, 10, 'Reps', 'Form Practice'),
      ]);
    }
  } else if (phase.mode == 'wk2_basics' || phase.mode == 'wk3_basics') {
    final wkSets = phase.mode == 'wk3_basics' ? 3 : 2;
    dayTitle = phase.mode == 'wk2_basics' ? 'Cardio + Basic Movements' : 'Foundation Endurance';
    dayFocus = 'cardio';
    if (dayInWeek % 2 == 1) {
      base.addAll([
        const _ExTuple('jumping-jacks', 2, 25, 'Reps', 'Warm-Up Cardio'),
        _ExTuple('push-up', wkSets, 10, 'Reps', 'Basics'),
        _ExTuple('single-arm-db-row', wkSets, 10, 'Reps', 'Basics'),
        _ExTuple('bodyweight-squat', wkSets, 12, 'Reps', 'Basics'),
        const _ExTuple('mountain-climbers', 2, 20, 'Reps', 'Cardio'),
        const _ExTuple('plank', 2, 35, 'Sec', 'Core Hold'),
        _ExTuple('glute-bridge', wkSets, 12, 'Reps', 'Basics'),
      ]);
    } else {
      base.addAll([
        const _ExTuple('high-knees', 2, 25, 'Reps', 'Warm-Up Cardio'),
        _ExTuple('db-bench-press', wkSets, 10, 'Reps', 'Basics'),
        _ExTuple('lat-pulldown', wkSets, 10, 'Reps', 'Basics'),
        _ExTuple('romanian-deadlift', wkSets, 10, 'Reps', 'Basics'),
        const _ExTuple('heel-flicks', 2, 25, 'Reps', 'Cardio'),
        const _ExTuple('dead-bug', 2, 12, 'Reps', 'Core Hold'),
        _ExTuple('standing-calf-raise', wkSets, 15, 'Reps', 'Basics'),
      ]);
    }
  } else {
    final meta = _splitMeta(dayInWeek, experience, weeklyDays);
    dayTitle = phase.mode == 'deload' ? '${meta.$1} (Deload)' : meta.$1;
    dayFocus = meta.$2;
    dayNote = phase.mode == 'deload'
        ? 'Lighter weights this week so joints and muscles recover.'
        : phase.sub;
    final list = _splitExercisesForDay(dayInWeek, experience, weeklyDays);
    for (final it in list) {
      base.add(_ExTuple(it.id, phase.mode == 'deload' ? 2 : it.sets, it.reps, it.unitLabel, it.prefix));
    }
  }

  for (final eid in extraIds) {
    final ex = lookup(eid);
    if (ex == null) continue;
    final isCardio = ex.category == 'cardio' || ex.category == 'plyometrics';
    final low = ex.nameEn.toLowerCase();
    final isHold = ex.category == 'stretching' || low.contains('hold') || low.contains('plank') || low.contains('pose');
    final isTimedCardio = isCardio &&
        (low.contains('walk') ||
            low.contains('run') ||
            low.contains('cycl') ||
            low.contains('bike') ||
            low.contains('ellip') ||
            low.contains('row') ||
            low.contains('stair') ||
            low.contains('ski'));
    base.add(_ExTuple(
      ex.id,
      2,
      isCardio ? 15 : (isHold ? 30 : 10),
      isHold ? 'Sec' : (isTimedCardio ? 'Min' : 'Reps'),
      'Added',
      isExtra: true,
    ));
  }

  final awareness = (experience == 'Beginner' && weekNum <= 3)
      ? [
          'Preferred slot: $workoutSlot. Stay consistent.',
          'Take your $cooldownMin min cool-down after each block.',
          'Stop immediately if you feel sharp joint pain.',
        ]
      : [
          'Adjust sets and reps with - / + before ticking each exercise.',
          'Use your $cooldownMin min cool-down setting between blocks.',
          'Aim for 7-8 hours of sleep and steady water.',
        ];

  final steps = <DayStep>[
    DayStep(
      id: 'm_steps',
      kind: 'steps',
      title: 'Morning Steps & Cardio',
      detail: 'Target ${NumberFormat('#,###').format(summary.stepsTarget)} steps in the morning for steady fat burn and stamina.',
      targetSteps: summary.stepsTarget,
    ),
    DayStep(
      id: 'm_water',
      kind: 'mwater',
      title: 'Morning Water (Before Food)',
      detail: 'Drink ${summary.morningWaterMl} ml (${(summary.morningWaterMl / 1000).toStringAsFixed(2)} L) after steps and before eating anything.',
      targetMl: summary.morningWaterMl,
    ),
    DayStep(
      id: 'm_morn',
      kind: 'meal',
      title: 'Morning Meal',
      detail: '${summary.mornP}g protein | ${summary.mornMeal}',
    ),
  ];

  final usedIds = <String>{};
  for (var i = 0; i < base.length; i++) {
    final b = base[i];
    final ex = lookup(b.id);
    final exName = ex?.nameEn ?? prettyLabel(b.id);
    final bp = ex != null ? prettyLabel(ex.bodyPart) : 'Full Body';
    final eq = ex != null ? prettyLabel(ex.equipment) : 'Bodyweight';
    final met = ex != null ? ex.met.toStringAsFixed(1) : '4.0';
    final autoRx = calcExercisePrescription(
      baseSets: b.sets,
      baseReps: b.reps,
      unitLabel: b.unitLabel,
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      gender: gender,
      experience: experience,
      goal: goal,
      weekNum: weekNum,
    );
    usedIds.add(b.id);
    steps.add(DayStep(
      id: 'ex_${i}_${b.id}',
      kind: 'ex',
      exId: b.id,
      title: '${b.prefix}: $exName',
      detail: '$bp | $eq | $met MET',
      defaultSets: autoRx.$1,
      defaultReps: autoRx.$2,
      unitLabel: b.unitLabel,
      isExtra: b.isExtra,
    ));
    if (!isRestDay || i < base.length - 1) {
      steps.add(DayStep(
        id: 'cool_${i}_${b.id}',
        kind: 'cooldown',
        title: '$cooldownMin min Cool-Down',
        detail: 'Recovery & easy breathing after $exName',
        coolMin: cooldownMin,
      ));
    }
  }

  steps.add(DayStep(
    id: 'm_aft',
    kind: 'meal',
    title: isFlexDay ? 'Afternoon & Flexible Meal' : 'Afternoon & Evening Meals',
    detail: isFlexDay
        ? 'Keep protein steady (~${summary.aftP + summary.eveP}g) & enjoy a favorite meal'
        : 'Aft ${summary.aftP}g (${summary.aftMeal}) | Eve ${summary.eveP}g (${summary.eveMeal})',
  ));
  steps.add(DayStep(
    id: 'water',
    kind: 'water',
    title: 'Remaining Daily Hydration',
    detail: 'Complete ${(summary.waterMl / 1000).toStringAsFixed(1)}L (${summary.waterMl} ml) total water across the day.',
  ));

  final pool = extraPoolForDay(
    catalog: catalog,
    usedIds: usedIds,
    mode: phase.mode,
    exp: experience,
    focus: dayFocus,
  );

  return DayPlan(
    dayNum: dayNum,
    weekNum: weekNum,
    dateIso: dateIso,
    isRestDay: isRestDay,
    isFlexDay: isFlexDay,
    dayTitle: dayTitle,
    dayFocus: dayFocus,
    dayNote: dayNote,
    phase: phase,
    summary: summary,
    awareness: awareness,
    steps: steps,
    exCount: base.length,
    extraCount: extraIds.length,
    moreRemaining: pool.length,
  );
}
