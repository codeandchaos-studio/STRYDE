import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';
import 'food_catalog.dart';
import 'plan_engine.dart';

class UpdateCheckResult {
  final bool available;
  final bool ok;
  final String downloadUrl;

  const UpdateCheckResult({
    required this.available,
    required this.ok,
    this.downloadUrl = '',
  });
}

class StrydeStore extends ChangeNotifier {
  static const MethodChannel _deviceChannel =
      MethodChannel('org.codeandchaos.stryde/device');
  static const String githubRepo = 'codeandchaos-studio/STRYDE';

  bool initialized = false;
  bool onboardingComplete = false;
  bool welcomeShown = false;

  // Profile fields (clean starting defaults; zero fake activity)
  String name = '';
  String tagline = 'Your Strength, Your Story.';
  String dob = '2001-05-14';
  String gender = 'Male';
  double heightCm = 175;
  double weightKg = 74;
  double startWeightKg = 74;
  double targetWeightKg = 70;
  String experience = 'Beginner';
  String goal = 'Fat Loss';
  String diet = 'Non-Veg';
  int weeklyWorkoutsTarget = 5;
  int planMonths = 6;
  String workoutSlot = 'Flexible';
  String startDate = '';
  String? customHeroPath;
  String? customProfilePath;
  String favoriteLiftId = 'push-up';

  // Preferences
  String unit = 'kg';
  int defaultRestSec = 90;
  int cooldownMin = 5;
  int calorieAdjust = 0;
  bool keepScreenAwake = true;
  bool vibrateOnRestEnd = true;
  bool waterReminderEnabled = true;
  bool eodEnabled = true;
  String eodTime = '22:00';
  int dailyCalorieTarget = 2200;
  int dailyProteinTargetG = 148;
  int dailyCarbsTargetG = 230;
  int dailyFatTargetG = 61;
  int dailyWaterTargetMl = 2900;

  // Day plan & today state (zero dummy data)
  String todayDate = '';
  int currentDayIndex = 1;
  bool dayStarted = false;
  int shiftedDaysCount = 0;
  int workoutsToday = 0;
  String activeWorkoutTitle = 'Cardio & Mobility Base';
  String activeExerciseId = 'push-up';
  int waterMl = 0;
  int stepsToday = 0;
  String dailyNote = '';
  bool shieldActive = false;
  String shieldReason = 'None';
  List<String> soreJoints = [];
  List<FoodLogEntry> foodLogs = [];
  Map<String, bool> checkedSteps = {};
  Map<String, Map<String, int>> stepCounts = {};
  Map<int, List<String>> extraDayEx = {};
  List<WeeklyCheckIn> weeklyCheckIns = [];
  bool monthlyReportReady = false;
  bool monthlyReportSeen = true;
  List<WorkoutSet> activeSets = [
    WorkoutSet(kind: 'S', weightKg: 40, reps: 10, rpe: '7'),
    WorkoutSet(kind: 'S', weightKg: 40, reps: 10, rpe: '7.5'),
    WorkoutSet(kind: 'S', weightKg: 40, reps: 12, rpe: '8'),
  ];
  int consecutiveTopHits = 0;
  String sessionFeel = 'Good';

  // History & favorites (starts cleanly empty!)
  int streakDays = 0;
  int lifetimeWorkouts = 0;
  List<String> personalBests = [];
  List<WeightCheckIn> weightCheckIns = [];
  List<CustomMeal> customMeals = [
    const CustomMeal(id: 101, name: 'Eggs & Oats Bowl', serving: '1 bowl', cal: 410, protein: 28, carbs: 42, fat: 14, fiber: 5),
    const CustomMeal(id: 102, name: 'Chicken & Rice', serving: '1 plate', cal: 490, protein: 42, carbs: 52, fat: 9, fiber: 3),
  ];
  List<ArchivedDay> archivedDays = [];
  List<ExerciseRecord> exercises = [];
  Map<String, double> bodyMeasures = {
    'Chest': 0,
    'Waist': 0,
    'Arms': 0,
    'Thigh': 0,
    'Shoulders': 0,
  };

  // Live timers
  int restSeconds = 0;
  int restTotal = 90;
  Timer? _restTimer;

  String? activeCoolStepId;
  int coolSeconds = 0;
  Timer? _coolTimer;

  // In-app update state
  String appVersion = '1.0.0';
  int updateProgress = 0;
  bool updateDownloading = false;
  bool updatePermissionNeeded = false;
  String? updateError;
  String? pendingUpdateUrl;

  File? _dataFile;
  String _docsDirPath = '';

  String get currentIsoDate => DateFormat('yyyy-MM-dd').format(DateTime.now());

  String formatHumanDate(String iso) {
    try {
      return DateFormat('EEE, MMM d, y').format(DateTime.parse(iso));
    } catch (_) {
      return DateFormat('EEE, MMM d, y').format(DateTime.now());
    }
  }

  int get age {
    try {
      final d = DateTime.parse(dob);
      final now = DateTime.now();
      var a = now.year - d.year;
      if (now.month < d.month || (now.month == d.month && now.day < d.day)) a--;
      return a < 0 ? 0 : a;
    } catch (_) {
      return 24;
    }
  }

  double get totalCalories => foodLogs.fold(0, (s, e) => s + e.cal);
  double get totalProtein => foodLogs.fold(0, (s, e) => s + e.protein);
  double get totalCarbs => foodLogs.fold(0, (s, e) => s + e.carbs);
  double get totalFat => foodLogs.fold(0, (s, e) => s + e.fat);
  double get totalFiber => foodLogs.fold(0, (s, e) => s + e.fiber);

  int get completedSetCount => activeSets.where((s) => s.done).length;
  double get completedVolumeKg =>
      activeSets.where((s) => s.done).fold(0, (s, e) => s + (e.weightKg * e.reps));

  double toDisplayWeight(double kg) {
    final val = unit == 'lb' ? kg * 2.20462 : kg;
    return (val * 10).round() / 10;
  }

  double fromDisplayWeight(double val) {
    final kg = unit == 'lb' ? val / 2.20462 : val;
    return (kg * 10).round() / 10;
  }

  String formatTime12(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts[0]) ?? 22;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final ampm = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $ampm';
  }

  PlanSummary computePlanSummary() {
    final w = weightKg < 30 ? 70.0 : weightKg;
    final gwRaw = targetWeightKg < 30 ? w : targetWeightKg;
    final h = heightCm < 120 ? 170.0 : heightCm;
    final bmi = w / ((h / 100) * (h / 100));
    final a = age < 13 ? 24 : age;
    final months = planMonths < 1 ? 6 : planMonths;
    final normGoal = normalizeGoal(goal);
    final activeDiet = diet.isEmpty ? 'Non-Veg' : diet;
    final baseStart = startDate.isNotEmpty ? startDate : currentIsoDate;
    final endIso = addMonthsRealIso(baseStart, months);
    final totalDays = diffDaysReal(baseStart, endIso);
    final totalWeeks = ((totalDays - 1) ~/ 7) + 1;

    // 1. Base TDEE (Mifflin-St Jeor BMR x Experience Multiplier)
    var bmr = (10 * w) + (6.25 * h) - (5 * a);
    if (gender == 'Male') {
      bmr += 5;
    } else if (gender == 'Female') {
      bmr -= 161;
    } else {
      bmr -= 78;
    }
    final mult = experience == 'Advanced' ? 1.6 : (experience == 'Intermediate' ? 1.45 : 1.3);
    final tdee = bmr * mult;

    // 2. Timeline-Aware Calorie Deficit / Surplus Engine + Safety Caps
    final weeklyChangeKg = (w - gwRaw).abs() / (months * 4.33);
    final dailyOffset = (weeklyChangeKg * 7700) / 7;
    final calFloor = gender == 'Female' ? 1200 : 1500;
    var cal = (tdee / 10).round() * 10;
    var calLow = cal;
    var calHigh = cal;
    var aggressiveTimeline = false;

    if (normGoal == 'Fat Loss') {
      final cap = experience == 'Advanced' ? 1000.0 : (experience == 'Intermediate' ? 950.0 : 900.0);
      if (dailyOffset > cap) aggressiveTimeline = true;
      final used = dailyOffset > cap ? cap : dailyOffset;
      cal = (((tdee - used) / 10).round() * 10).clamp(calFloor, 5400);
      calLow = cal;
      calHigh = ((((cal + 150) / 10).round() * 10)).clamp(calLow + 100, 5600);
    } else if (normGoal == 'Lean Body') {
      final used = (dailyOffset * 0.5).clamp(250.0, 400.0);
      cal = (((tdee - used) / 10).round() * 10).clamp(calFloor, 5400);
      calLow = (cal - 75).clamp(calFloor, 5400);
      calHigh = cal + 75;
    } else if (normGoal == 'Body Gaining') {
      final cap = experience == 'Advanced' ? 500.0 : (experience == 'Intermediate' ? 400.0 : 300.0);
      if (dailyOffset > cap) aggressiveTimeline = true;
      final used = dailyOffset > cap ? cap : dailyOffset;
      cal = ((tdee + used) / 10).round() * 10;
      calLow = (cal - 75).clamp(calFloor, 5400);
      calHigh = cal + 75;
    } else {
      cal = ((tdee / 10).round() * 10).clamp(calFloor, 5400);
      calLow = (cal - 50).clamp(calFloor, 5400);
      calHigh = cal + 50;
    }

    cal = (cal + calorieAdjust).clamp(calFloor, 5400);
    calLow = (calLow + calorieAdjust).clamp(calFloor, 5400);
    calHigh = (calHigh + calorieAdjust).clamp(calLow + 60, 5600);

    // 3. Smart Protein Formula (Anchored to Goal Weight with BMI 18.5 Guard)
    final healthyMinKg = 18.5 * (h / 100) * (h / 100);
    var anchorKg = gwRaw < healthyMinKg ? healthyMinKg : gwRaw;
    double pMinF;
    double pMaxF;
    if (normGoal == 'Fat Loss' || normGoal == 'Lean Body') {
      pMinF = 1.6;
      pMaxF = 1.8;
    } else if (normGoal == 'General Workout') {
      pMinF = 1.2;
      pMaxF = 1.5;
    } else {
      anchorKg = bmi < 25 ? (w < healthyMinKg ? healthyMinKg : w) : (gwRaw < healthyMinKg ? healthyMinKg : gwRaw);
      pMinF = 1.8;
      pMaxF = 2.0;
    }
    final proteinMin = (anchorKg * pMinF).round();
    final proteinMax = (anchorKg * pMaxF).round();
    final p = ((proteinMin + proteinMax) / 2).round();

    final f = ((cal * 0.25) / 9).round();
    final c = ((cal - (p * 4) - (f * 9)) / 4).round().clamp(50, 800);

    // 4. Safe Water Formula (30 ml x weightKg, 2.0L min, 4.0L max / 4.5L Advanced)
    final wMax = experience == 'Advanced' ? 4500 : 4000;
    final water = (((w * 30) / 100).round() * 100).clamp(2000, wMax);
    final morningWaterMl = (((water * 0.15) / 50).round() * 50).clamp(400, 600);

    // Personalized daily Steps target
    var stepsBase = w * 100;
    if (normGoal == 'General Workout') {
      stepsBase *= 0.88;
    } else if (normGoal == 'Lean Body') {
      stepsBase *= 0.85;
    } else if (normGoal == 'Body Gaining') {
      stepsBase *= 0.72;
    }
    if (gender == 'Female') stepsBase *= 0.95;
    if (a >= 50) {
      stepsBase *= 0.82;
    } else if (a >= 38) {
      stepsBase *= 0.92;
    }
    if (bmi >= 30 && experience == 'Beginner') stepsBase *= 0.84;
    if (experience == 'Beginner') {
      stepsBase *= 0.90;
    } else if (experience == 'Advanced') {
      stepsBase *= 1.08;
    }
    if (aggressiveTimeline && normGoal == 'Fat Loss') stepsBase += 1000;
    final maxSafeSteps = experience == 'Beginner'
        ? 10000
        : (experience == 'Intermediate' ? 12000 : 14000);
    final stepsTarget = ((stepsBase / 500).round() * 500).clamp(5000, maxSafeSteps);

    // 5. Realistic 30% / 40% / 30% Protein Split + Diet-Matched Meal Math
    final mornP = (p * 0.30).round();
    final aftP = (p * 0.40).round();
    final eveP = (p - mornP - aftP).clamp(10, p);
    final meals = buildAccurateMeals(
      diet: activeDiet,
      mornP: mornP,
      aftP: aftP,
      eveP: eveP,
    );

    return PlanSummary(
      calories: cal,
      calLow: calLow,
      calHigh: calHigh,
      bmrFloor: calFloor,
      tdee: tdee.round(),
      weeklyChangeKg: double.parse(weeklyChangeKg.toStringAsFixed(2)),
      aggressiveTimeline: aggressiveTimeline,
      goal: normGoal,
      diet: activeDiet,
      proteinG: p,
      proteinMin: proteinMin,
      proteinMax: proteinMax,
      carbsG: c,
      fatG: f,
      waterMl: water,
      morningWaterMl: morningWaterMl,
      stepsTarget: stepsTarget,
      bmi: double.parse(bmi.toStringAsFixed(1)),
      mornP: mornP,
      aftP: aftP,
      eveP: eveP,
      mornMeal: meals.morn,
      aftMeal: meals.aft,
      eveMeal: meals.eve,
      startIso: baseStart,
      endIso: endIso,
      totalDays: totalDays,
      totalWeeks: totalWeeks,
      months: buildMonthBreakdown(baseStart, endIso),
    );
  }

  DailyTargets computeTargets() {
    final s = computePlanSummary();
    return DailyTargets(
      calories: s.calories,
      proteinG: s.proteinG,
      carbsG: s.carbsG,
      fatG: s.fatG,
      waterMl: s.waterMl,
    );
  }

  ExerciseRecord? exerciseById(String id) {
    for (final e in exercises) {
      if (e.id == id) return e;
    }
    return exercises.isNotEmpty ? exercises.first : null;
  }

  DayPlan buildDayPlan(int dayNum) {
    final sum = computePlanSummary();
    return buildPlannedDay(
      dayNum: dayNum,
      summary: sum,
      startDateIso: sum.startIso,
      experience: experience,
      goal: goal,
      workoutSlot: workoutSlot,
      weeklyDays: weeklyWorkoutsTarget,
      cooldownMin: cooldownMin,
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      gender: gender,
      catalog: exercises,
      extraIds: extraDayEx[dayNum] ?? const [],
      lookup: exerciseById,
    );
  }

  DayPlan buildCurrentDayPlan() => buildDayPlan(currentDayIndex);

  String _stepKey(int dayNum, String stepId) => '$dayNum:$stepId';

  bool isStepDone(int dayNum, String stepId) => checkedSteps[_stepKey(dayNum, stepId)] == true;

  (int done, int total, bool allDone) dayProgressStats(DayPlan dp) {
    var done = 0;
    for (final st in dp.steps) {
      if (isStepDone(dp.dayNum, st.id)) done++;
    }
    final total = dp.steps.length;
    return (done, total, total > 0 && done == total);
  }

  void toggleStepDone(int dayNum, String stepId) {
    final k = _stepKey(dayNum, stepId);
    checkedSteps[k] = !(checkedSteps[k] == true);
    save();
    notifyListeners();
  }

  (int sets, int reps) getStepCount(int dayNum, DayStep step) {
    final k = _stepKey(dayNum, step.id);
    final saved = stepCounts[k];
    if (saved != null) {
      return (saved['sets'] ?? step.defaultSets, saved['reps'] ?? step.defaultReps);
    }
    return (step.defaultSets, step.defaultReps);
  }

  void adjustStepCount(int dayNum, DayStep step, {int deltaSets = 0, int deltaReps = 0}) {
    final k = _stepKey(dayNum, step.id);
    final cur = getStepCount(dayNum, step);
    final repStep = step.unitLabel == 'Sec' ? 5 : (step.unitLabel == 'Min' ? 5 : 1);
    final nextSets = (cur.$1 + deltaSets).clamp(1, 20);
    final nextReps = (cur.$2 + deltaReps * repStep).clamp(repStep, 300);
    stepCounts[k] = {'sets': nextSets, 'reps': nextReps};
    save();
    notifyListeners();
  }

  int addMoreExercisesForDay(int dayNum) {
    final dp = buildDayPlan(dayNum);
    final used = dp.steps.where((s) => s.kind == 'ex' && s.exId != null).map((s) => s.exId!).toSet();
    final pool = extraPoolForDay(
      catalog: exercises,
      usedIds: used,
      mode: dp.phase.mode,
      exp: experience,
      focus: dp.dayFocus,
    );
    final pick = pool.take(3).map((e) => e.id).toList();
    if (pick.isEmpty) return 0;
    extraDayEx.putIfAbsent(dayNum, () => []).addAll(pick);
    save();
    notifyListeners();
    return pick.length;
  }

  void startCooldownTimer(int dayNum, DayStep step) {
    if (activeCoolStepId == step.id && _coolTimer != null) {
      stopCooldownTimer();
      return;
    }
    _coolTimer?.cancel();
    activeCoolStepId = step.id;
    coolSeconds = cooldownMin * 60;
    _coolTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (coolSeconds <= 1) {
        t.cancel();
        _coolTimer = null;
        coolSeconds = 0;
        activeCoolStepId = null;
        checkedSteps[_stepKey(dayNum, step.id)] = true;
        _vibrate(180);
        save();
      } else {
        coolSeconds -= 1;
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void stopCooldownTimer() {
    _coolTimer?.cancel();
    _coolTimer = null;
    activeCoolStepId = null;
    coolSeconds = 0;
    notifyListeners();
  }

  Future<void> setCooldownMinutes(int mins) async {
    cooldownMin = mins.clamp(1, 10);
    stopCooldownTimer();
    await save();
    notifyListeners();
  }

  Future<void> skipToday() async {
    final base = startDate.isNotEmpty ? startDate : currentIsoDate;
    startDate = addDaysIso(base, 1);
    shiftedDaysCount += 1;
    await save();
    notifyListeners();
  }

  Future<void> init() async {
    todayDate = currentIsoDate;
    startDate = currentIsoDate;
    _deviceChannel.setMethodCallHandler(_handleNativeCall);

    try {
      final v = await _deviceChannel.invokeMethod<String>('getAppVersion');
      if (v != null && v.isNotEmpty) appVersion = v;
    } catch (_) {}

    try {
      final dir = await getApplicationDocumentsDirectory();
      _docsDirPath = dir.path;
      _dataFile = File('${dir.path}/stryde_data.json');
      if (await _dataFile!.exists()) {
        final raw = await _dataFile!.readAsString();
        if (raw.trim().isNotEmpty) {
          _loadFromMap(jsonDecode(raw) as Map<String, dynamic>);
        }
      }
    } catch (_) {}

    if (onboardingComplete && todayDate != currentIsoDate) {
      _archiveCurrentAndReset(currentIsoDate, advanceDayIndex: false);
    }

    await _loadRepDb();
    initialized = true;
    await _syncDailyReminder();
    notifyListeners();
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onUpdateProgress') {
      final args = call.arguments as Map?;
      final pct = (args?['percent'] as num?)?.toInt() ?? 0;
      updateProgress = pct.clamp(0, 100);
      notifyListeners();
    }
  }

  Future<UpdateCheckResult> checkForUpdate() async {
    try {
      final res = await _deviceChannel.invokeMethod<Map>('checkForUpdate', {
        'repo': githubRepo,
      });
      final avail = res?['available'] == true;
      final ok = res?['ok'] == true;
      final url = (res?['downloadUrl'] ?? '').toString();
      if (avail && url.isNotEmpty) {
        pendingUpdateUrl = url;
      }
      return UpdateCheckResult(available: avail, ok: ok, downloadUrl: url);
    } catch (_) {
      return const UpdateCheckResult(available: false, ok: false);
    }
  }

  Future<String> downloadAndInstallUpdate() async {
    final url = pendingUpdateUrl;
    if (url == null || url.isEmpty) return 'error';
    updateDownloading = true;
    updatePermissionNeeded = false;
    updateError = null;
    updateProgress = 0;
    notifyListeners();

    try {
      final res = await _deviceChannel.invokeMethod<Map>('downloadAndInstallUpdate', {
        'url': url,
      });
      final status = (res?['status'] ?? 'error').toString();
      updateDownloading = false;
      if (status == 'permission_needed') {
        updatePermissionNeeded = true;
      } else if (status == 'error') {
        updateError = (res?['message'] ?? 'Could not start update.').toString();
      } else {
        updateProgress = 100;
      }
      notifyListeners();
      return status;
    } catch (_) {
      updateDownloading = false;
      updateError = 'Download failed. Please try again.';
      notifyListeners();
      return 'error';
    }
  }

  Future<String> installPendingUpdate() async {
    try {
      final status = await _deviceChannel.invokeMethod<String>('installPendingUpdate') ?? 'error';
      if (status == 'installing') {
        updatePermissionNeeded = false;
      }
      notifyListeners();
      return status;
    } catch (_) {
      return 'error';
    }
  }

  Future<void> _loadRepDb() async {
    try {
      final raw = await rootBundle.loadString('assets/repdb/exercises.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = decoded['exercises'] as List<dynamic>? ?? [];
      exercises = list
          .map((e) => ExerciseRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      if (exercises.isNotEmpty && exerciseById(activeExerciseId) == null) {
        activeExerciseId = exercises.first.id;
      }
    } catch (_) {
      exercises = [];
    }
  }

  Future<String?> consumeLaunchAction() async {
    try {
      return await _deviceChannel.invokeMethod<String>('consumeLaunchAction');
    } catch (_) {
      return null;
    }
  }

  Future<void> _syncDailyReminder() async {
    try {
      final parts = eodTime.split(':');
      final hour = int.tryParse(parts[0]) ?? 22;
      final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      await _deviceChannel.invokeMethod('scheduleDailySummary', {
        'hour': hour,
        'minute': minute,
        'enabled': onboardingComplete && eodEnabled,
      });
    } catch (_) {}
  }

  Future<void> _vibrate(int ms) async {
    if (!vibrateOnRestEnd) return;
    try {
      await _deviceChannel.invokeMethod('vibrate', {'ms': ms});
    } catch (_) {}
  }

  Future<void> save() async {
    if (_dataFile == null) return;
    try {
      final payload = {
        'schemaVersion': 2,
        'onboardingComplete': onboardingComplete,
        'welcomeShown': welcomeShown,
        'profile': {
          'name': name,
          'tagline': tagline,
          'dob': dob,
          'gender': gender,
          'heightCm': heightCm,
          'weightKg': weightKg,
          'startWeightKg': startWeightKg,
          'targetWeightKg': targetWeightKg,
          'experience': experience,
          'goal': goal,
          'diet': diet,
          'weeklyWorkoutsTarget': weeklyWorkoutsTarget,
          'planMonths': planMonths,
          'workoutSlot': workoutSlot,
          'startDate': startDate,
          'customHeroPath': customHeroPath,
          'customProfilePath': customProfilePath,
          'favoriteLiftId': favoriteLiftId,
        },
        'preferences': {
          'unit': unit,
          'defaultRestSec': defaultRestSec,
          'cooldownMin': cooldownMin,
          'calorieAdjust': calorieAdjust,
          'keepScreenAwake': keepScreenAwake,
          'vibrateOnRestEnd': vibrateOnRestEnd,
          'waterReminderEnabled': waterReminderEnabled,
          'eodEnabled': eodEnabled,
          'eodTime': eodTime,
          'dailyCalorieTarget': dailyCalorieTarget,
          'dailyProteinTargetG': dailyProteinTargetG,
          'dailyCarbsTargetG': dailyCarbsTargetG,
          'dailyFatTargetG': dailyFatTargetG,
          'dailyWaterTargetMl': dailyWaterTargetMl,
        },
        'today': {
          'date': todayDate,
          'currentDayIndex': currentDayIndex,
          'dayStarted': dayStarted,
          'shiftedDaysCount': shiftedDaysCount,
          'workoutsToday': workoutsToday,
          'activeWorkoutTitle': activeWorkoutTitle,
          'activeExerciseId': activeExerciseId,
          'waterMl': waterMl,
          'stepsToday': stepsToday,
          'dailyNote': dailyNote,
          'shieldActive': shieldActive,
          'shieldReason': shieldReason,
          'soreJoints': soreJoints,
          'foodLogs': foodLogs.map((e) => e.toJson()).toList(),
          'activeSets': activeSets.map((s) => s.toJson()).toList(),
          'consecutiveTopHits': consecutiveTopHits,
        },
        'checkedSteps': checkedSteps,
        'stepCounts': stepCounts,
        'extraDayEx': extraDayEx.map((k, v) => MapEntry(k.toString(), v)),
        'weeklyCheckIns': weeklyCheckIns.map((w) => w.toJson()).toList(),
        'monthlyReportReady': monthlyReportReady,
        'monthlyReportSeen': monthlyReportSeen,
        'streakDays': streakDays,
        'lifetimeWorkouts': lifetimeWorkouts,
        'personalBests': personalBests,
        'weightCheckIns': weightCheckIns.map((e) => e.toJson()).toList(),
        'customMeals': customMeals.map((m) => m.toJson()).toList(),
        'archivedDays': archivedDays.map((d) => d.toJson()).toList(),
        'bodyMeasures': bodyMeasures,
      };
      await _dataFile!.writeAsString(jsonEncode(payload));
      await syncWidget();
    } catch (_) {}
  }

  void _loadFromMap(Map<String, dynamic> m) {
    onboardingComplete = m['onboardingComplete'] == true;
    welcomeShown = m['welcomeShown'] == true;
    final p = (m['profile'] as Map<String, dynamic>?) ?? {};
    name = (p['name'] ?? '').toString();
    tagline = (p['tagline'] ?? 'Your Strength, Your Story.').toString();
    dob = (p['dob'] ?? '2001-05-14').toString();
    gender = (p['gender'] ?? 'Male').toString();
    heightCm = (p['heightCm'] as num?)?.toDouble() ?? 175;
    weightKg = (p['weightKg'] as num?)?.toDouble() ?? 74;
    startWeightKg = (p['startWeightKg'] as num?)?.toDouble() ?? weightKg;
    targetWeightKg = (p['targetWeightKg'] as num?)?.toDouble() ?? 70;
    experience = (p['experience'] ?? 'Beginner').toString();
    goal = normalizeGoal((p['goal'] ?? 'Fat Loss').toString());
    diet = (p['diet'] ?? 'Non-Veg').toString();
    weeklyWorkoutsTarget = (p['weeklyWorkoutsTarget'] as num?)?.toInt() ?? 5;
    planMonths = (p['planMonths'] as num?)?.toInt() ?? 3;
    workoutSlot = (p['workoutSlot'] ?? 'Flexible').toString();
    startDate = (p['startDate'] ?? currentIsoDate).toString();
    customHeroPath = p['customHeroPath']?.toString();
    customProfilePath = p['customProfilePath']?.toString();
    favoriteLiftId = (p['favoriteLiftId'] ?? 'push-up').toString();

    final pr = (m['preferences'] as Map<String, dynamic>?) ?? {};
    unit = (pr['unit'] ?? 'kg').toString();
    defaultRestSec = (pr['defaultRestSec'] as num?)?.toInt() ?? 90;
    cooldownMin = (pr['cooldownMin'] as num?)?.toInt() ?? 5;
    calorieAdjust = (pr['calorieAdjust'] as num?)?.toInt() ?? 0;
    keepScreenAwake = pr['keepScreenAwake'] != false;
    vibrateOnRestEnd = pr['vibrateOnRestEnd'] != false;
    waterReminderEnabled = pr['waterReminderEnabled'] != false;
    eodEnabled = pr['eodEnabled'] != false;
    eodTime = (pr['eodTime'] ?? '22:00').toString();
    dailyCalorieTarget = (pr['dailyCalorieTarget'] as num?)?.toInt() ?? 2200;
    dailyProteinTargetG = (pr['dailyProteinTargetG'] as num?)?.toInt() ?? 148;
    dailyCarbsTargetG = (pr['dailyCarbsTargetG'] as num?)?.toInt() ?? 230;
    dailyFatTargetG = (pr['dailyFatTargetG'] as num?)?.toInt() ?? 61;
    dailyWaterTargetMl = (pr['dailyWaterTargetMl'] as num?)?.toInt() ?? 2900;

    final t = (m['today'] as Map<String, dynamic>?) ?? {};
    todayDate = (t['date'] ?? currentIsoDate).toString();
    currentDayIndex = (t['currentDayIndex'] as num?)?.toInt() ?? 1;
    dayStarted = t['dayStarted'] == true;
    shiftedDaysCount = (t['shiftedDaysCount'] as num?)?.toInt() ?? 0;
    workoutsToday = (t['workoutsToday'] as num?)?.toInt() ?? 0;
    activeWorkoutTitle = (t['activeWorkoutTitle'] ?? 'Cardio & Mobility Base').toString();
    activeExerciseId = (t['activeExerciseId'] ?? 'push-up').toString();
    waterMl = (t['waterMl'] as num?)?.toInt() ?? 0;
    stepsToday = (t['stepsToday'] as num?)?.toInt() ?? 0;
    dailyNote = (t['dailyNote'] ?? '').toString();
    shieldActive = t['shieldActive'] == true;
    shieldReason = (t['shieldReason'] ?? 'None').toString();
    soreJoints = (t['soreJoints'] as List?)?.map((e) => e.toString()).toList() ?? [];
    consecutiveTopHits = (t['consecutiveTopHits'] as num?)?.toInt() ?? 0;
    foodLogs = (t['foodLogs'] as List?)
            ?.map((e) => FoodLogEntry.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final loadedSets = (t['activeSets'] as List?)
        ?.map((e) => WorkoutSet.fromJson(e as Map<String, dynamic>))
        .toList();
    if (loadedSets != null && loadedSets.isNotEmpty) activeSets = loadedSets;

    final cs = m['checkedSteps'] as Map<String, dynamic>?;
    if (cs != null) {
      checkedSteps = cs.map((k, v) => MapEntry(k, v == true));
    }
    final sc = m['stepCounts'] as Map<String, dynamic>?;
    if (sc != null) {
      stepCounts = sc.map((k, v) {
        final inner = (v as Map<String, dynamic>?) ?? {};
        return MapEntry(k, inner.map((ik, iv) => MapEntry(ik, (iv as num).toInt())));
      });
    }
    final exMap = m['extraDayEx'] as Map<String, dynamic>?;
    if (exMap != null) {
      extraDayEx = exMap.map((k, v) => MapEntry(
            int.tryParse(k) ?? 1,
            (v as List?)?.map((e) => e.toString()).toList() ?? [],
          ));
    }

    streakDays = (m['streakDays'] as num?)?.toInt() ?? 0;
    lifetimeWorkouts = (m['lifetimeWorkouts'] as num?)?.toInt() ?? 0;
    personalBests = (m['personalBests'] as List?)?.map((e) => e.toString()).toList() ?? [];
    weightCheckIns = (m['weightCheckIns'] as List?)
            ?.map((e) => WeightCheckIn.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final loadedMeals = (m['customMeals'] as List?)
        ?.map((e) => CustomMeal.fromJson(e as Map<String, dynamic>))
        .toList();
    if (loadedMeals != null) customMeals = loadedMeals;
    weeklyCheckIns = (m['weeklyCheckIns'] as List?)
            ?.map((e) => WeeklyCheckIn.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    monthlyReportReady = m['monthlyReportReady'] == true;
    monthlyReportSeen = m['monthlyReportSeen'] != false;
    archivedDays = (m['archivedDays'] as List?)
            ?.map((e) => ArchivedDay.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final bm = m['bodyMeasures'] as Map<String, dynamic>?;
    if (bm != null) {
      bodyMeasures = bm.map((k, v) => MapEntry(k, (v as num).toDouble()));
    }
  }

  Future<void> finishOnboarding() async {
    startWeightKg = weightKg;
    if (startDate.isEmpty) startDate = currentIsoDate;
    final t = computeTargets();
    dailyCalorieTarget = t.calories;
    dailyProteinTargetG = t.proteinG;
    dailyCarbsTargetG = t.carbsG;
    dailyFatTargetG = t.fatG;
    dailyWaterTargetMl = t.waterMl;
    todayDate = currentIsoDate;
    currentDayIndex = 1;
    dayStarted = false;
    archivedDays = [];
    checkedSteps = {};
    stepCounts = {};
    extraDayEx = {};
    streakDays = 0;
    lifetimeWorkouts = 0;
    personalBests = [];
    weightCheckIns = [];
    foodLogs = [];
    waterMl = 0;
    welcomeShown = false;
    onboardingComplete = true;
    await save();
    await _syncDailyReminder();
    notifyListeners();
  }

  Future<void> markWelcomeShown() async {
    welcomeShown = true;
    await save();
    notifyListeners();
  }

  Future<void> saveProfileChanges({
    required String newName,
    required String newTagline,
    required String newDob,
    required String newGender,
    required String newWorkoutSlot,
    required double newHeightCm,
    required double newWeightKg,
    required double newTargetWeightKg,
    required String newGoal,
    required String newExperience,
  }) async {
    name = newName.trim();
    tagline = newTagline.trim().isEmpty ? 'Your Strength, Your Story.' : newTagline.trim();
    dob = newDob;
    gender = newGender;
    workoutSlot = newWorkoutSlot;
    heightCm = newHeightCm;
    weightKg = newWeightKg;
    targetWeightKg = newTargetWeightKg;
    goal = newGoal.trim().isEmpty ? goal : newGoal.trim();
    experience = newExperience;
    final t = computeTargets();
    dailyCalorieTarget = t.calories;
    dailyProteinTargetG = t.proteinG;
    dailyCarbsTargetG = t.carbsG;
    dailyFatTargetG = t.fatG;
    dailyWaterTargetMl = t.waterMl;
    await save();
    notifyListeners();
  }

  Future<void> logWeightCheckIn(double newWeightKg) async {
    weightKg = newWeightKg;
    weightCheckIns.insert(0, WeightCheckIn(date: currentIsoDate, weightKg: newWeightKg));
    if (goal == 'Fat Loss' && newWeightKg >= startWeightKg) {
      calorieAdjust -= 100;
    } else if (goal == 'Muscle Gain' && newWeightKg <= startWeightKg) {
      calorieAdjust += 100;
    }
    final t = computeTargets();
    dailyCalorieTarget = t.calories;
    dailyProteinTargetG = t.proteinG;
    dailyCarbsTargetG = t.carbsG;
    dailyFatTargetG = t.fatG;
    await save();
    notifyListeners();
  }

  void applyTwoToTwoProgression() {
    for (final s in activeSets) {
      if (s.kind != 'WU') s.weightKg += 2.5;
    }
    consecutiveTopHits = 0;
    save();
    notifyListeners();
  }

  Future<void> setCustomImage(String sourcePath, {required bool isHero}) async {
    try {
      if (_docsDirPath.isEmpty) return;
      final src = File(sourcePath);
      if (!await src.exists()) return;
      final destPath = '$_docsDirPath/${isHero ? 'today_cover' : 'profile_cover'}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await src.copy(destPath);
      if (isHero) {
        customHeroPath = destPath;
      } else {
        customProfilePath = destPath;
      }
      await save();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> resetImages() async {
    customHeroPath = null;
    customProfilePath = null;
    await save();
    notifyListeners();
  }

  Future<void> setUnit(String next) async {
    unit = next;
    await save();
    notifyListeners();
  }

  Future<void> setWorkoutSlot(String slot) async {
    workoutSlot = slot;
    await save();
    notifyListeners();
  }

  Future<void> setEodTime(String hhmm) async {
    eodTime = hhmm;
    await save();
    await _syncDailyReminder();
    notifyListeners();
  }

  Future<void> adjustWater(int deltaMl) async {
    waterMl = (waterMl + deltaMl).clamp(0, 12000);
    await save();
    notifyListeners();
  }

  Future<void> adjustSteps(int delta) async {
    stepsToday = (stepsToday + delta).clamp(0, 100000);
    await save();
    notifyListeners();
  }

  Future<void> setSteps(int value) async {
    stepsToday = value.clamp(0, 100000);
    await save();
    notifyListeners();
  }

  Future<void> quickAddCalories(int kcal) async {
    if (kcal <= 0) return;
    final now = DateTime.now();
    final tStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    foodLogs.insert(
      0,
      FoodLogEntry(
        id: now.millisecondsSinceEpoch,
        name: 'Quick Calories',
        unit: 'entry',
        qty: 1,
        cal: kcal.toDouble(),
        protein: 0,
        carbs: 0,
        fat: 0,
        fiber: 0,
        time: tStr,
      ),
    );
    await save();
    notifyListeners();
  }

  Future<void> quickAddProtein(int grams) async {
    if (grams <= 0) return;
    final now = DateTime.now();
    final tStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    foodLogs.insert(
      0,
      FoodLogEntry(
        id: now.millisecondsSinceEpoch,
        name: 'Quick Protein',
        unit: 'entry',
        qty: 1,
        cal: (grams * 4).toDouble(),
        protein: grams.toDouble(),
        carbs: 0,
        fat: 0,
        fiber: 0,
        time: tStr,
      ),
    );
    await save();
    notifyListeners();
  }

  Future<String> _persistCheckInPhoto(String srcPath, String slot) async {
    if (srcPath.isEmpty) return '';
    try {
      final src = File(srcPath);
      if (!src.existsSync()) return '';
      final dir = await getApplicationDocumentsDirectory();
      final outDir = Directory('${dir.path}/checkins');
      if (!outDir.existsSync()) outDir.createSync(recursive: true);
      final dest = '${outDir.path}/w${weeklyCheckIns.length + 1}_${slot}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await src.copy(dest);
      return dest;
    } catch (_) {
      return '';
    }
  }

  Future<void> setDiet(String value) async {
    diet = value;
    final t = computeTargets();
    dailyCalorieTarget = t.calories;
    dailyProteinTargetG = t.proteinG;
    dailyCarbsTargetG = t.carbsG;
    dailyFatTargetG = t.fatG;
    dailyWaterTargetMl = t.waterMl;
    await save();
    notifyListeners();
  }

  Future<bool> saveSundayCheckIn({
    required double kg,
    required double chest,
    required double waist,
    double shoulders = 0,
    String frontSrc = '',
    String backSrc = '',
    String sideSrc = '',
  }) async {
    weightKg = kg.clamp(25, 300);
    bodyMeasures['Chest'] = chest;
    bodyMeasures['Waist'] = waist;
    if (shoulders > 0) bodyMeasures['Shoulders'] = shoulders;

    final fPath = await _persistCheckInPhoto(frontSrc, 'front');
    final bPath = await _persistCheckInPhoto(backSrc, 'back');
    final sPath = await _persistCheckInPhoto(sideSrc, 'side');

    weeklyCheckIns.add(WeeklyCheckIn(
      weekNum: weeklyCheckIns.length + 1,
      dateIso: currentIsoDate,
      kg: double.parse(weightKg.toStringAsFixed(1)),
      chest: chest,
      waist: waist,
      shoulders: shoulders,
      frontPhotoPath: fPath,
      backPhotoPath: bPath,
      sidePhotoPath: sPath,
    ));
    weightCheckIns.insert(0, WeightCheckIn(date: currentIsoDate, weightKg: weightKg));

    final unlockedReport = weeklyCheckIns.length >= 4;
    if (unlockedReport) {
      monthlyReportReady = true;
      monthlyReportSeen = false;
    }
    final t = computeTargets();
    dailyCalorieTarget = t.calories;
    dailyProteinTargetG = t.proteinG;
    dailyCarbsTargetG = t.carbsG;
    dailyFatTargetG = t.fatG;
    dailyWaterTargetMl = t.waterMl;
    await save();
    await scheduleSundayCheckInReminder();
    notifyListeners();
    return unlockedReport;
  }

  Future<void> markMonthlyReportSeen() async {
    if (!monthlyReportSeen) {
      monthlyReportSeen = true;
      await save();
      notifyListeners();
    }
  }

  Future<void> syncWidget() async {
    try {
      final dp = buildCurrentDayPlan();
      final sum = dp.summary;
      final cs = dayProgressStats(dp);
      await _deviceChannel.invokeMethod('updateWidget', {
        'dayNum': dp.dayNum,
        'done': cs.$1,
        'total': cs.$2,
        'dayStarted': dayStarted,
        'steps': stepsToday,
        'stepsTarget': sum.stepsTarget,
        'cal': totalCalories.round(),
        'calTarget': sum.calories,
        'protein': totalProtein.round(),
        'proteinTarget': sum.proteinG,
        'waterMl': waterMl,
        'waterTargetMl': sum.waterMl,
      });
    } catch (_) {}
  }

  Future<void> scheduleSundayCheckInReminder() async {
    try {
      await _deviceChannel.invokeMethod('scheduleSundayCheckIn', {
        'enabled': true,
      });
    } catch (_) {}
  }

  ParseResult addFoodFromNote(String note) {
    final res = parseFoodNote(note);
    if (res.matched.isNotEmpty) {
      foodLogs.insertAll(0, res.matched);
      save();
      notifyListeners();
    }
    return res;
  }

  void addCatalogFood(FoodItem item) {
    final now = DateTime.now();
    final tStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    foodLogs.insert(
      0,
      FoodLogEntry(
        id: now.millisecondsSinceEpoch,
        name: item.name,
        unit: item.unit,
        qty: 1,
        cal: item.cal,
        protein: item.protein,
        carbs: item.carbs,
        fat: item.fat,
        fiber: item.fiber,
        time: tStr,
      ),
    );
    save();
    notifyListeners();
  }

  void logCustomMeal(CustomMeal meal) {
    final now = DateTime.now();
    final tStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    foodLogs.insert(
      0,
      FoodLogEntry(
        id: now.millisecondsSinceEpoch,
        name: meal.name,
        unit: meal.serving,
        qty: 1,
        cal: meal.cal,
        protein: meal.protein,
        carbs: meal.carbs,
        fat: meal.fat,
        fiber: meal.fiber,
        time: tStr,
      ),
    );
    save();
    notifyListeners();
  }

  void saveCustomMeal(CustomMeal meal) {
    customMeals.insert(0, meal);
    save();
    notifyListeners();
  }

  void adjustFoodQty(int id, double delta) {
    final idx = foodLogs.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final item = foodLogs[idx];
    final nextQty = ((item.qty + delta) * 10).round() / 10;
    if (nextQty <= 0) {
      foodLogs.removeAt(idx);
    } else {
      final ratio = nextQty / item.qty;
      item.qty = nextQty;
      item.cal = (item.cal * ratio).roundToDouble();
      item.protein = ((item.protein * ratio) * 10).round() / 10;
      item.carbs = ((item.carbs * ratio) * 10).round() / 10;
      item.fat = ((item.fat * ratio) * 10).round() / 10;
      item.fiber = ((item.fiber * ratio) * 10).round() / 10;
    }
    save();
    notifyListeners();
  }

  void removeFood(int id) {
    foodLogs.removeWhere((e) => e.id == id);
    save();
    notifyListeners();
  }

  void generateWarmUpSets(double workingWeightKg) {
    double round25(double v) {
      final r = (v / 2.5).round() * 2.5;
      return r < 20 ? 20 : r;
    }

    final working = activeSets.where((s) => s.kind != 'WU').toList();
    activeSets = [
      WorkoutSet(kind: 'WU', weightKg: round25(workingWeightKg * 0.4), reps: 8, rpe: '3'),
      WorkoutSet(kind: 'WU', weightKg: round25(workingWeightKg * 0.6), reps: 5, rpe: '4'),
      WorkoutSet(kind: 'WU', weightKg: round25(workingWeightKg * 0.8), reps: 3, rpe: '5.5'),
      ...working,
    ];
    save();
    notifyListeners();
  }

  void toggleSetDone(int idx) {
    if (idx < 0 || idx >= activeSets.length) return;
    final s = activeSets[idx];
    s.done = !s.done;
    if (s.done) {
      final ex = exerciseById(activeExerciseId);
      final label = '${ex?.nameEn ?? 'Lift'}: ${toDisplayWeight(s.weightKg)} $unit x ${s.reps}';
      personalBests.removeWhere((b) => b.startsWith('${ex?.nameEn ?? 'Lift'}:'));
      personalBests.insert(0, label);
      if (s.reps >= 12) consecutiveTopHits += 1;
      startRestTimer(defaultRestSec);
      workoutsToday = 1;
    }
    save();
    notifyListeners();
  }

  void startRestTimer(int seconds) {
    _restTimer?.cancel();
    restSeconds = seconds;
    restTotal = seconds;
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (restSeconds <= 1) {
        t.cancel();
        restSeconds = 0;
        _vibrate(180);
      } else {
        restSeconds -= 1;
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void addRestSeconds(int extra) {
    restSeconds += extra;
    if (restSeconds > restTotal) restTotal = restSeconds;
    notifyListeners();
  }

  void skipRestTimer() {
    _restTimer?.cancel();
    restSeconds = 0;
    notifyListeners();
  }

  List<ExerciseRecord> safeSwapsForSoreJoints() {
    const tagMap = {
      'Knee': 'knee_safe',
      'Lower Back': 'lower_back_safe',
      'Shoulder': 'shoulder_safe',
    };
    final req = soreJoints.map((j) => tagMap[j]).whereType<String>().toList();
    final filtered = exercises.where((e) {
      if (req.isEmpty) return e.tags.contains('shoulder_safe');
      return req.every((t) => e.tags.contains(t));
    }).toList();
    return filtered.take(6).toList();
  }

  void setShieldReason(String reason) {
    shieldActive = true;
    shieldReason = reason;
    save();
    notifyListeners();
  }

  void toggleSoreJoint(String joint) {
    if (soreJoints.contains(joint)) {
      soreJoints.remove(joint);
    } else {
      soreJoints.add(joint);
      shieldActive = true;
      shieldReason = 'Sore Joint';
    }
    save();
    notifyListeners();
  }

  void clearShield() {
    shieldActive = false;
    shieldReason = 'None';
    soreJoints.clear();
    save();
    notifyListeners();
  }

  Future<bool> completePlannedDay() async {
    final dp = buildCurrentDayPlan();
    if (!dayProgressStats(dp).$3) return false;
    stopCooldownTimer();

    archivedDays.insert(
      0,
      ArchivedDay(
        dayNum: dp.dayNum,
        date: dp.dateIso,
        title: dp.dayTitle,
        volumeKg: completedVolumeKg,
        calories: totalCalories,
        proteinG: totalProtein,
        waterMl: waterMl,
        setsCompleted: dp.exCount,
        note: dailyNote,
        shieldUsed: shieldActive,
        feel: sessionFeel,
      ),
    );
    streakDays += 1;
    lifetimeWorkouts += dp.isRestDay ? 0 : 1;
    currentDayIndex = (currentDayIndex + 1).clamp(1, dp.summary.totalDays);
    dayStarted = false;
    sessionFeel = 'Good';
    workoutsToday = 0;
    waterMl = 0;
    stepsToday = 0;
    dailyNote = '';
    shieldActive = false;
    shieldReason = 'None';
    soreJoints.clear();
    foodLogs.clear();
    for (final s in activeSets) {
      s.done = false;
    }
    await save();
    notifyListeners();
    return true;
  }

  void _archiveCurrentAndReset(String nextDate, {bool advanceDayIndex = true}) {
    final hasActivity = completedSetCount > 0 || totalCalories > 0 || waterMl > 0 || shieldActive;
    if (hasActivity) {
      final dp = buildCurrentDayPlan();
      archivedDays.insert(
        0,
        ArchivedDay(
          dayNum: currentDayIndex,
          date: todayDate,
          title: completedSetCount > 0 ? dp.dayTitle : (shieldActive ? shieldReason : dp.dayTitle),
          volumeKg: completedVolumeKg,
          calories: totalCalories,
          proteinG: totalProtein,
          waterMl: waterMl,
          setsCompleted: completedSetCount,
          note: dailyNote,
          shieldUsed: shieldActive,
        ),
      );
      if (completedSetCount > 0) lifetimeWorkouts += 1;
      if (completedSetCount > 0 || shieldActive) streakDays += 1;
      if (advanceDayIndex) {
        currentDayIndex = (currentDayIndex + 1).clamp(1, dp.summary.totalDays);
      }
    }

    todayDate = nextDate;
    dayStarted = false;
    workoutsToday = 0;
    waterMl = 0;
    stepsToday = 0;
    dailyNote = '';
    shieldActive = false;
    shieldReason = 'None';
    soreJoints.clear();
    foodLogs.clear();
    for (final s in activeSets) {
      s.done = false;
    }
  }

  Future<void> endDay() async {
    stopCooldownTimer();
    final dt = DateTime.tryParse(todayDate) ?? DateTime.now();
    final nextIso = DateFormat('yyyy-MM-dd').format(dt.add(const Duration(days: 1)));
    _archiveCurrentAndReset(nextIso, advanceDayIndex: true);
    await save();
    notifyListeners();
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _coolTimer?.cancel();
    super.dispose();
  }
}
