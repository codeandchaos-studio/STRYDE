import 'package:flutter_test/flutter_test.dart';
import 'package:stryde/data/food_catalog.dart';
import 'package:stryde/data/plan_engine.dart';
import 'package:stryde/data/stryde_store.dart';

void main() {
  test('parses everyday Indian and gym meal notes accurately', () {
    final res1 = parseFoodNote('today i have ate my dosa');
    expect(res1.matched.length, 1);
    expect(res1.matched.first.name, 'Dosa');

    final res2 = parseFoodNote('2 dosas with 1 bowl sambar and 150g chicken breast');
    expect(res2.matched.length, 3);
    expect(res2.matched[0].qty, 2.0);
    expect(res2.matched[1].name, 'Sambar');
    expect(res2.matched[2].qty, 1.5);

    final res3 = parseFoodNote('2 masala dosa');
    expect(res3.matched.first.name, 'Masala Dosa');
  });

  test('computes dynamic targets and all-day protein split', () {
    final s = StrydeStore();
    s.gender = 'Female';
    s.weightKg = 55;
    s.heightCm = 162;
    s.dob = '1999-03-10';
    s.weeklyWorkoutsTarget = 3;
    s.goal = 'Fat Loss';
    final p1 = s.computePlanSummary();

    s.gender = 'Male';
    s.weightKg = 92;
    s.heightCm = 186;
    s.dob = '1995-08-22';
    s.weeklyWorkoutsTarget = 6;
    s.goal = 'Muscle Gain';
    final p2 = s.computePlanSummary();

    expect(p2.calories > p1.calories, isTrue);
    expect(p2.proteinG > p1.proteinG, isTrue);
    expect(p2.waterMl > p1.waterMl, isTrue);
    expect(p2.mornP + p2.aftP + p2.eveP, p2.proteinG);
  });

  test('generates progressive warm-up sets without duplicates', () {
    final s = StrydeStore();
    s.generateWarmUpSets(100);
    expect(s.activeSets.where((x) => x.kind == 'WU').length, 3);
    s.generateWarmUpSets(120);
    expect(s.activeSets.where((x) => x.kind == 'WU').length, 3);
  });

  test('builds Beginner 3-week foundation and Week 4+ split with 7 exercises', () {
    final s = StrydeStore();
    s.experience = 'Beginner';
    s.goal = 'Fat Loss';
    s.weeklyWorkoutsTarget = 6;
    s.cooldownMin = 5;

    final d1 = s.buildDayPlan(1);
    final d8 = s.buildDayPlan(8);
    final d22 = s.buildDayPlan(22);
    final d28 = s.buildDayPlan(28);

    expect(d1.dayTitle, 'Cardio & Mobility Base');
    expect(d1.exCount, 7);
    expect(d8.dayTitle, 'Cardio + Basic Movements');
    expect(d8.exCount, 7);
    expect(d22.dayTitle, 'Chest & Triceps');
    expect(d22.exCount, 7);
    expect(d28.dayTitle, 'Rest & Flexible Meal');
    expect(d28.isFlexDay, isTrue);
  });

  test('calendar duration math respects real month lengths', () {
    final sum = buildMonthBreakdown('2026-12-25', addMonthsRealIso('2026-12-25', 3));
    final total = sum.fold<int>(0, (acc, m) => acc + m.count);
    expect(total, diffDaysReal('2026-12-25', '2027-03-25'));
  });

  test('computes personalized ranges and morning-first guided step order', () {
    final s = StrydeStore();
    s.weightKg = 100;
    s.heightCm = 175;
    s.gender = 'Male';
    s.dob = '1998-04-10';
    s.goal = 'Fat Loss';
    s.experience = 'Beginner';
    final sum = s.computePlanSummary();

    expect(sum.calLow < sum.calHigh, isTrue);
    expect(sum.proteinMin < sum.proteinMax, isTrue);
    expect(sum.stepsTarget, greaterThanOrEqualTo(5000));
    expect(sum.stepsTarget, lessThanOrEqualTo(10000));
    expect(sum.morningWaterMl, greaterThanOrEqualTo(400));

    final d1 = s.buildDayPlan(1);
    expect(d1.steps[0].kind, 'steps');
    expect(d1.steps[1].kind, 'mwater');
    expect(d1.steps[2].kind, 'meal');
    expect(d1.steps[3].kind, 'ex');
  });
}
