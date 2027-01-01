class ExerciseRecord {
  final String id;
  final String nameEn;
  final String descriptionEn;
  final String category;
  final String forceType;
  final String mechanic;
  final String difficulty;
  final String equipment;
  final String bodyPart;
  final bool isBodyweight;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> tags;
  final double met;
  final List<String> instructionsEn;
  final List<String> tipsEn;
  final String? startImage;
  final String? peakImage;
  final String? mainImage;

  const ExerciseRecord({
    required this.id,
    required this.nameEn,
    required this.descriptionEn,
    required this.category,
    required this.forceType,
    required this.mechanic,
    required this.difficulty,
    required this.equipment,
    required this.bodyPart,
    required this.isBodyweight,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.tags,
    required this.met,
    required this.instructionsEn,
    required this.tipsEn,
    this.startImage,
    this.peakImage,
    this.mainImage,
  });

  bool get hasTwoFrames =>
      startImage != null && startImage!.isNotEmpty && peakImage != null && peakImage!.isNotEmpty;

  String? imageAsset({bool start = false}) {
    final rel = start
        ? (startImage ?? mainImage ?? peakImage)
        : (peakImage ?? mainImage ?? startImage);
    if (rel == null || rel.isEmpty) return null;
    return 'assets/repdb/$rel';
  }

  static String _cleanText(String raw) => raw.replaceAll(' \u2014 ', ', ').replaceAll('\u2014', ', ').trim();

  factory ExerciseRecord.fromJson(Map<String, dynamic> j) {
    final flat = ((j['images'] as Map<String, dynamic>?)?['flat'] as Map<String, dynamic>?) ?? {};
    List<String> strList(dynamic v) =>
        v is List ? v.map((e) => _cleanText(e.toString())).toList() : const [];

    final bw = j['is_bodyweight'] == true;
    final eqRaw = (j['equipment'] ?? '').toString();
    return ExerciseRecord(
      id: (j['id'] ?? '').toString(),
      nameEn: _cleanText((j['name_en'] ?? '').toString()),
      descriptionEn: _cleanText((j['description_en'] ?? '').toString()),
      category: (j['category'] ?? 'strength').toString(),
      forceType: (j['force_type'] ?? '').toString(),
      mechanic: (j['mechanic'] ?? '').toString(),
      difficulty: (j['difficulty'] ?? 'beginner').toString(),
      equipment: eqRaw.isNotEmpty ? eqRaw : (bw ? 'bodyweight' : 'other'),
      bodyPart: (j['body_part'] ?? 'full_body').toString(),
      isBodyweight: bw,
      primaryMuscles: strList(j['primary_muscles']),
      secondaryMuscles: strList(j['secondary_muscles']),
      tags: strList(j['tags']),
      met: (j['met'] is num) ? (j['met'] as num).toDouble() : 4.5,
      instructionsEn: strList(j['instructions_en']),
      tipsEn: strList(j['tips_en']),
      startImage: flat['start']?.toString(),
      peakImage: flat['peak']?.toString(),
      mainImage: flat['main']?.toString(),
    );
  }
}

class FoodItem {
  final String id;
  final List<String> keys;
  final String name;
  final String unit;
  final double baseQty;
  final double cal;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  const FoodItem({
    required this.id,
    required this.keys,
    required this.name,
    required this.unit,
    required this.baseQty,
    required this.cal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });
}

class FoodLogEntry {
  final int id;
  final String name;
  final String unit;
  double qty;
  double cal;
  double protein;
  double carbs;
  double fat;
  double fiber;
  final String time;

  FoodLogEntry({
    required this.id,
    required this.name,
    required this.unit,
    required this.qty,
    required this.cal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unit': unit,
        'qty': qty,
        'cal': cal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'time': time,
      };

  factory FoodLogEntry.fromJson(Map<String, dynamic> j) => FoodLogEntry(
        id: (j['id'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
        name: (j['name'] ?? '').toString(),
        unit: (j['unit'] ?? 'serving').toString(),
        qty: (j['qty'] as num?)?.toDouble() ?? 1,
        cal: (j['cal'] as num?)?.toDouble() ?? 0,
        protein: (j['protein'] as num?)?.toDouble() ?? 0,
        carbs: (j['carbs'] as num?)?.toDouble() ?? 0,
        fat: (j['fat'] as num?)?.toDouble() ?? 0,
        fiber: (j['fiber'] as num?)?.toDouble() ?? 0,
        time: (j['time'] ?? '').toString(),
      );
}

class CustomMeal {
  final int id;
  final String name;
  final String serving;
  final double cal;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  const CustomMeal({
    required this.id,
    required this.name,
    required this.serving,
    required this.cal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'serving': serving,
        'cal': cal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
      };

  factory CustomMeal.fromJson(Map<String, dynamic> j) => CustomMeal(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: (j['name'] ?? '').toString(),
        serving: (j['serving'] ?? '1 serving').toString(),
        cal: (j['cal'] as num?)?.toDouble() ?? 0,
        protein: (j['protein'] as num?)?.toDouble() ?? 0,
        carbs: (j['carbs'] as num?)?.toDouble() ?? 0,
        fat: (j['fat'] as num?)?.toDouble() ?? 0,
        fiber: (j['fiber'] as num?)?.toDouble() ?? 0,
      );
}

class WorkoutSet {
  String kind;
  double weightKg;
  int reps;
  String rpe;
  bool done;

  WorkoutSet({
    required this.kind,
    required this.weightKg,
    required this.reps,
    this.rpe = '7.5',
    this.done = false,
  });

  Map<String, dynamic> toJson() => {
        'kind': kind,
        'weightKg': weightKg,
        'reps': reps,
        'rpe': rpe,
        'done': done,
      };

  factory WorkoutSet.fromJson(Map<String, dynamic> j) => WorkoutSet(
        kind: (j['kind'] ?? 'S').toString(),
        weightKg: (j['weightKg'] as num?)?.toDouble() ?? 40,
        reps: (j['reps'] as num?)?.toInt() ?? 10,
        rpe: (j['rpe'] ?? '7.5').toString(),
        done: j['done'] == true,
      );
}

class WeightCheckIn {
  final String date;
  final double weightKg;

  const WeightCheckIn({required this.date, required this.weightKg});

  Map<String, dynamic> toJson() => {'date': date, 'weightKg': weightKg};

  factory WeightCheckIn.fromJson(Map<String, dynamic> j) => WeightCheckIn(
        date: (j['date'] ?? '').toString(),
        weightKg: (j['weightKg'] as num?)?.toDouble() ?? 70,
      );
}

class WeeklyCheckIn {
  final int weekNum;
  final String dateIso;
  final double kg;
  final double chest;
  final double waist;
  final double shoulders;
  final String frontPhotoPath;
  final String backPhotoPath;
  final String sidePhotoPath;

  const WeeklyCheckIn({
    required this.weekNum,
    required this.dateIso,
    required this.kg,
    this.chest = 0,
    this.waist = 0,
    this.shoulders = 0,
    this.frontPhotoPath = '',
    this.backPhotoPath = '',
    this.sidePhotoPath = '',
  });

  Map<String, dynamic> toJson() => {
        'weekNum': weekNum,
        'dateIso': dateIso,
        'kg': kg,
        'chest': chest,
        'waist': waist,
        'shoulders': shoulders,
        'frontPhotoPath': frontPhotoPath,
        'backPhotoPath': backPhotoPath,
        'sidePhotoPath': sidePhotoPath,
      };

  factory WeeklyCheckIn.fromJson(Map<String, dynamic> j) => WeeklyCheckIn(
        weekNum: (j['weekNum'] as num?)?.toInt() ?? 1,
        dateIso: (j['dateIso'] ?? '').toString(),
        kg: (j['kg'] as num?)?.toDouble() ?? 70,
        chest: (j['chest'] as num?)?.toDouble() ?? 0,
        waist: (j['waist'] as num?)?.toDouble() ?? 0,
        shoulders: (j['shoulders'] as num?)?.toDouble() ?? 0,
        frontPhotoPath: (j['frontPhotoPath'] ?? '').toString(),
        backPhotoPath: (j['backPhotoPath'] ?? '').toString(),
        sidePhotoPath: (j['sidePhotoPath'] ?? '').toString(),
      );
}

class ArchivedDay {
  final int dayNum;
  final String date;
  final String title;
  final double volumeKg;
  final double calories;
  final double proteinG;
  final int waterMl;
  final int setsCompleted;
  final String note;
  final bool shieldUsed;
  final String feel;

  const ArchivedDay({
    this.dayNum = 1,
    required this.date,
    required this.title,
    required this.volumeKg,
    required this.calories,
    required this.proteinG,
    required this.waterMl,
    required this.setsCompleted,
    this.note = '',
    this.shieldUsed = false,
    this.feel = '',
  });

  Map<String, dynamic> toJson() => {
        'dayNum': dayNum,
        'date': date,
        'title': title,
        'volumeKg': volumeKg,
        'calories': calories,
        'proteinG': proteinG,
        'waterMl': waterMl,
        'setsCompleted': setsCompleted,
        'note': note,
        'shieldUsed': shieldUsed,
        'feel': feel,
      };

  factory ArchivedDay.fromJson(Map<String, dynamic> j) => ArchivedDay(
        dayNum: (j['dayNum'] as num?)?.toInt() ?? 1,
        date: (j['date'] ?? '').toString(),
        title: (j['title'] ?? 'Workout').toString(),
        volumeKg: (j['volumeKg'] as num?)?.toDouble() ?? 0,
        calories: (j['calories'] as num?)?.toDouble() ?? 0,
        proteinG: (j['proteinG'] as num?)?.toDouble() ?? 0,
        waterMl: (j['waterMl'] as num?)?.toInt() ?? 0,
        setsCompleted: (j['setsCompleted'] as num?)?.toInt() ?? 0,
        note: (j['note'] ?? '').toString(),
        shieldUsed: j['shieldUsed'] == true,
        feel: (j['feel'] ?? '').toString(),
      );
}

class DailyTargets {
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int waterMl;

  const DailyTargets({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.waterMl,
  });
}

String prettyLabel(String s) {
  return s
      .replaceAll('_', ' ')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
