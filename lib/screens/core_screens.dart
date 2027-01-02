import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/food_catalog.dart';
import '../data/plan_engine.dart';
import '../data/stryde_store.dart';
import '../models/models.dart';
import '../theme/stryde_theme.dart';

Widget buildHeroBackdrop(String? customPath, String fallbackAsset) {
  if (customPath != null && File(customPath).existsSync()) {
    return Image.file(
      File(customPath),
      fit: BoxFit.cover,
      alignment: const Alignment(0, -0.4),
      width: double.infinity,
      height: double.infinity,
    );
  }
  return Image.asset(
    fallbackAsset,
    fit: BoxFit.cover,
    alignment: const Alignment(0, -0.4),
    width: double.infinity,
    height: double.infinity,
  );
}

Widget exerciseThumbWidget(ExerciseRecord? ex, {double size = 54, bool start = false}) {
  final asset = ex?.imageAsset(start: start);
  return ClipRRect(
    borderRadius: BorderRadius.circular(13),
    child: Container(
      width: size,
      height: size,
      color: const Color(0xFFD8EFFE),
      child: asset != null
          ? Image.asset(
              asset,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              cacheWidth: (size * 3).round(),
              errorBuilder: (c, e, s) => const Icon(Icons.fitness_center, color: StrydeColors.bg),
            )
          : const Icon(Icons.fitness_center, color: StrydeColors.bg),
    ),
  );
}

class TodayScreen extends StatelessWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  final ValueChanged<String> onNavigate;
  final VoidCallback onOpenShield;

  const TodayScreen({
    super.key,
    required this.store,
    required this.onOpenDrawer,
    required this.onNavigate,
    required this.onOpenShield,
  });

  @override
  Widget build(BuildContext context) {
    final dp = store.buildCurrentDayPlan();
    final sum = dp.summary;
    final st = store.dayProgressStats(dp);
    final planPct = sum.totalDays > 0 ? ((store.archivedDays.length / sum.totalDays) * 100).round().clamp(0, 100) : 0;

    return ListView(
      padding: const EdgeInsets.only(bottom: 102),
      physics: const BouncingScrollPhysics(),
      children: [
        SizedBox(
          height: 300,
          child: Stack(
            children: [
              Positioned.fill(
                child: buildHeroBackdrop(store.customHeroPath, 'assets/images/stryde-hero.jpg'),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        StrydeColors.bg.withValues(alpha: 0.28),
                        Colors.transparent,
                        StrydeColors.bg.withValues(alpha: 0.72),
                        StrydeColors.bg,
                      ],
                      stops: const [0.0, 0.35, 0.78, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GlassIconButton(icon: Icons.menu_rounded, onTap: onOpenDrawer),
                    Row(
                      children: [
                        GlassIconButton(icon: Icons.shield_outlined, onTap: onOpenShield),
                        const SizedBox(width: 8),
                        GlassIconButton(icon: Icons.person_outline_rounded, onTap: () => onNavigate('profile')),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/images/stryde-horizontal-on-dark.png', height: 40, fit: BoxFit.contain),
                    const SizedBox(height: 5),
                    Text(
                      fmtShortDate(dp.dateIso),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        CascadeEntry(
          index: 0,
          child: GlassSurface(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            highlighted: true,
            radius: 22,
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DAY ${dp.dayNum} OF ${sum.totalDays} | WEEK ${dp.weekNum}',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7),
                          ),
                          const SizedBox(height: 3),
                          Text(dp.dayTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(
                            '${store.workoutSlot} | ${store.toDisplayWeight(store.weightKg)} ${store.unit} | ${store.goal}',
                            style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey),
                          ),
                        ],
                      ),
                    ),
                    StrydeTag('${st.$1}/${st.$2}', solid: true),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: st.$2 > 0 ? st.$1 / st.$2 : 0,
                    minHeight: 7,
                    backgroundColor: StrydeColors.lightGrey.withValues(alpha: 0.14),
                    valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StrydePrimaryButton(
                        label: store.dayStarted ? 'Continue Day ${dp.dayNum}' : 'Open Day ${dp.dayNum} Plan',
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        onTap: () => onNavigate('train'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StrydeGhostButton(
                      label: 'Skip Today',
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                      onTap: () async {
                        await store.skipToday();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: StrydeColors.surface,
                              content: Text('Skipped today. Your remaining schedule moved forward by 1 day.', style: TextStyle(color: StrydeColors.accent)),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                if (sum.aggressiveTimeline) ...[
                  const SizedBox(height: 9),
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
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: StrydeColors.warn, height: 1.3),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        CascadeEntry(
          index: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _statTile(
                    icon: Icons.local_fire_department_outlined,
                    value: '${store.totalCalories.round()}',
                    label: 'kcal\n${sum.calLow}-${sum.calHigh}',
                    onTap: () => onNavigate('nutrition'),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _statTile(
                    icon: Icons.restaurant_menu_rounded,
                    value: '${store.totalProtein.round()}g',
                    label: 'protein\n${sum.proteinMin}-${sum.proteinMax}g',
                    onTap: () => onNavigate('nutrition'),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _statTile(
                    icon: Icons.water_drop_outlined,
                    value: '${(store.waterMl / 1000).toStringAsFixed(1)}L',
                    label: 'water\n/ ${(sum.waterMl / 1000).toStringAsFixed(1)}L',
                    onTap: () => onNavigate('nutrition'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        CascadeEntry(
          index: 1,
          child: _TodayQuickAddBar(store: store, waterTargetMl: sum.waterMl),
        ),
        const SizedBox(height: 12),
        CascadeEntry(
          index: 2,
          child: GlassSurface(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            radius: 20,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY MEAL GUIDE (${sum.diet.toUpperCase()} | ${sum.proteinMin}-${sum.proteinMax}G)',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _todayMealSlot('Morning (30%)', '${sum.mornP}g', sum.mornMeal)),
                    const SizedBox(width: 6),
                    Expanded(child: _todayMealSlot('Afternoon (40%)', '${sum.aftP}g', sum.aftMeal)),
                    const SizedBox(width: 6),
                    Expanded(child: _todayMealSlot('Evening (30%)', '${sum.eveP}g', sum.eveMeal)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        CascadeEntry(
          index: 3,
          child: SpringTap(
            onTap: () => onNavigate('progress'),
            child: GlassSurface(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${store.planMonths == 12 ? '1-Year' : '${store.planMonths}-Month'} Progress',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${store.archivedDays.length} / ${sum.totalDays} days ($planPct%)${store.shiftedDaysCount > 0 ? ' | skipped ${store.shiftedDaysCount}d' : ''}',
                          style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey),
                        ),
                      ],
                    ),
                  ),
                  StrydeTag('${store.streakDays} streak', accented: true),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _todayMealSlot(String time, String pro, String desc) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: StrydeColors.bg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: StrydeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(time.toUpperCase(), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: StrydeColors.accent)),
          const SizedBox(height: 2),
          Text(pro, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, color: StrydeColors.lightGrey, height: 1.2)),
        ],
      ),
    );
  }

  Widget _statTile({
    required IconData icon,
    required String value,
    required String label,
    required VoidCallback onTap,
  }) {
    return SpringTap(
      onTap: onTap,
      child: GlassSurface(
        radius: 20,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: StrydeColors.accentDim,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: StrydeColors.accentBorder),
              ),
              child: Icon(icon, size: 19, color: StrydeColors.accent),
            ),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final StrydeStore store;
  final ValueChanged<String> onNavigate;

  const ProfileScreen({super.key, required this.store, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final fav = store.exerciseById(store.favoriteLiftId);
    final pool = ['bench-press', 'squat', 'deadlift', 'barbell-row', 'dumbbell-shoulder-press'];

    return ListView(
      padding: const EdgeInsets.only(bottom: 102),
      physics: const BouncingScrollPhysics(),
      children: [
        SizedBox(
          height: 360,
          child: Stack(
            children: [
              Positioned.fill(
                child: buildHeroBackdrop(store.customProfilePath, 'assets/images/stryde-profile-hero.jpg'),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        StrydeColors.bg.withValues(alpha: 0.25),
                        Colors.transparent,
                        StrydeColors.bg.withValues(alpha: 0.72),
                        StrydeColors.bg,
                      ],
                      stops: const [0.0, 0.35, 0.78, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GlassIconButton(icon: Icons.edit_outlined, onTap: () => onNavigate('edit_profile')),
                    GlassIconButton(icon: Icons.close_rounded, onTap: () => onNavigate('today')),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: LaurelLockup(
                  title: store.name.isEmpty ? 'You' : store.name,
                  subtitle: '${store.tagline} | Age ${store.age}',
                ),
              ),
            ],
          ),
        ),
        Center(
          child: GlassSurface(
            radius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_outlined, size: 18, color: StrydeColors.accent),
                const SizedBox(width: 9),
                Text(
                  '${store.archivedDays.length + store.streakDays} milestones',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(child: _pTile(Icons.fitness_center_rounded, '${store.lifetimeWorkouts}', 'sessions\nfinished')),
              const SizedBox(width: 9),
              Expanded(child: _pTile(Icons.local_fire_department_outlined, '${store.streakDays}', 'day\nstreak')),
              const SizedBox(width: 9),
              Expanded(child: _pTile(Icons.monitor_weight_outlined, '${store.toDisplayWeight(store.weightKg)}', 'weight\n(${store.unit})')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          radius: 22,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              exerciseThumbWidget(fav, size: 70),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('FAVORITE LIFT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.accent)),
                    const SizedBox(height: 3),
                    Text(fav?.nameEn ?? 'Barbell Bench Press', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    Text('${store.goal} | ${store.experience}', style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey)),
                  ],
                ),
              ),
              GlassIconButton(
                icon: Icons.shuffle_rounded,
                onTap: () {
                  final nextIdx = (pool.indexOf(store.favoriteLiftId) + 1) % pool.length;
                  store.favoriteLiftId = pool[nextIdx];
                  store.save();
                  onNavigate('profile');
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          radius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Height ${store.heightCm.round()} cm | Target ${store.toDisplayWeight(store.targetWeightKg)} ${store.unit}',
                style: const TextStyle(fontSize: 12, color: StrydeColors.lightGrey),
              ),
              StrydeGhostButton(label: 'Edit All', onTap: () => onNavigate('edit_profile')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pTile(IconData icon, String val, String lbl) {
    return GlassSurface(
      radius: 20,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: StrydeColors.accentDim,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: StrydeColors.accentBorder),
            ),
            child: Icon(icon, size: 19, color: StrydeColors.accent),
          ),
          const SizedBox(height: 10),
          Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(lbl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey, height: 1.2)),
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onDone;
  const EditProfileScreen({super.key, required this.store, required this.onDone});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _tagline;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _target;
  late final TextEditingController _goal;
  late final TextEditingController _cal;
  late final TextEditingController _pro;
  late String _dob;
  late String _gender;
  late String _exp;
  late String _slot;

  @override
  void initState() {
    super.initState();
    final s = widget.store;
    _name = TextEditingController(text: s.name);
    _tagline = TextEditingController(text: s.tagline);
    _height = TextEditingController(text: s.heightCm.round().toString());
    _weight = TextEditingController(text: s.toDisplayWeight(s.weightKg).toString());
    _target = TextEditingController(text: s.toDisplayWeight(s.targetWeightKg).toString());
    _goal = TextEditingController(text: s.goal);
    _cal = TextEditingController(text: s.dailyCalorieTarget.toString());
    _pro = TextEditingController(text: s.dailyProteinTargetG.toString());
    _dob = s.dob;
    _gender = s.gender;
    _exp = s.experience;
    _slot = s.workoutSlot;
  }

  @override
  void dispose() {
    for (final c in [_name, _tagline, _height, _weight, _target, _goal, _cal, _pro]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto({required bool isHero}) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
    if (file != null) {
      await widget.store.setCustomImage(file.path, isHero: isHero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            GlassIconButton(icon: Icons.chevron_left_rounded, onTap: widget.onDone),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                Text('Update your details and photos', style: TextStyle(fontSize: 12, color: StrydeColors.lightGrey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('COVER & PROFILE PHOTOS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: StrydeColors.accent)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: StrydeGhostButton(label: 'Today Cover', onTap: () => _pickPhoto(isHero: true), padding: const EdgeInsets.symmetric(vertical: 11))),
                  const SizedBox(width: 8),
                  Expanded(child: StrydeGhostButton(label: 'Profile Photo', onTap: () => _pickPhoto(isHero: false), padding: const EdgeInsets.symmetric(vertical: 11))),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: StrydeGhostButton(label: 'Reset Default Photos', onTap: () => s.resetImages()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              InputFieldBox(label: 'Display Name', controller: _name),
              const SizedBox(height: 12),
              InputFieldBox(label: 'Tagline / Focus', controller: _tagline),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: InputFieldBox(label: 'Height (cm)', controller: _height, keyboardType: TextInputType.number)),
                  const SizedBox(width: 8),
                  Expanded(child: InputFieldBox(label: 'Now (${s.unit})', controller: _weight, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                  const SizedBox(width: 8),
                  Expanded(child: InputFieldBox(label: 'Goal (${s.unit})', controller: _target, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: InputFieldBox(label: 'Daily Calories', controller: _cal, keyboardType: TextInputType.number)),
                  const SizedBox(width: 8),
                  Expanded(child: InputFieldBox(label: 'Protein (g)', controller: _pro, keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 12),
              InputFieldBox(label: 'Training Goal', controller: _goal),
              const SizedBox(height: 12),
              Row(
                children: ['Flexible', 'Morning', 'Afternoon', 'Evening'].map((sl) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: sl == 'Evening' ? 0 : 5),
                      child: StrydeGhostButton(
                        label: sl,
                        active: _slot == sl,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        onTap: () => setState(() => _slot = sl),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        StrydePrimaryButton(
          label: 'Save Changes',
          onTap: () async {
            await s.saveProfileChanges(
              newName: _name.text,
              newTagline: _tagline.text,
              newDob: _dob,
              newGender: _gender,
              newWorkoutSlot: _slot,
              newHeightCm: double.tryParse(_height.text) ?? s.heightCm,
              newWeightKg: s.fromDisplayWeight(double.tryParse(_weight.text) ?? s.toDisplayWeight(s.weightKg)),
              newTargetWeightKg: s.fromDisplayWeight(double.tryParse(_target.text) ?? s.toDisplayWeight(s.targetWeightKg)),
              newGoal: _goal.text,
              newExperience: _exp,
            );
            widget.onDone();
          },
        ),
      ],
    );
  }
}

class NutritionScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onOpenDrawer;
  const NutritionScreen({super.key, required this.store, required this.onOpenDrawer});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final _noteCtrl = TextEditingController();
  String _feedback = '';
  bool _feedbackOk = true;
  bool _showCustomForm = false;
  final _cmName = TextEditingController();
  final _cmServing = TextEditingController(text: '1 bowl');
  final _cmCal = TextEditingController(text: '320');
  final _cmP = TextEditingController(text: '24');
  final _cmC = TextEditingController(text: '34');
  final _cmF = TextEditingController(text: '9');

  @override
  void dispose() {
    for (final c in [_noteCtrl, _cmName, _cmServing, _cmCal, _cmP, _cmC, _cmF]) {
      c.dispose();
    }
    super.dispose();
  }

  void _openFoodPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141614),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const Text('Browse Foods', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...kFoodCatalog.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: GlassSurface(
                  radius: 13,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(f.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          Text('${f.unit} | ${f.cal.round()} kcal | ${f.protein}g P', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                        ],
                      ),
                      StrydeGhostButton(
                        label: '+ Add',
                        active: true,
                        onTap: () {
                          widget.store.addCatalogFood(f);
                          setState(() {
                            _feedback = 'Added 1 ${f.name} (${f.cal.round()} kcal, ${f.protein}g protein).';
                            _feedbackOk = true;
                          });
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final sum = s.computePlanSummary();
    final calPct = sum.calHigh > 0 ? (s.totalCalories / sum.calHigh).clamp(0.0, 1.0) : 0.0;
    final calZLeft = (sum.calLow / (sum.calHigh * 1.15)).clamp(0.0, 0.85);
    final calZWidth = ((sum.calHigh - sum.calLow) / (sum.calHigh * 1.15)).clamp(0.08, 0.9);
    final pPct = sum.proteinMax > 0 ? (s.totalProtein / sum.proteinMax).clamp(0.0, 1.0) : 0.0;
    final pZLeft = (sum.proteinMin / (sum.proteinMax * 1.1)).clamp(0.0, 0.85);
    final pZWidth = ((sum.proteinMax - sum.proteinMin) / (sum.proteinMax * 1.1)).clamp(0.08, 0.9);
    final wPct = sum.waterMl > 0 ? (s.waterMl / sum.waterMl).clamp(0.0, 1.0) : 0.0;
    final amMark = sum.waterMl > 0 ? (sum.morningWaterMl / sum.waterMl).clamp(0.1, 0.85) : 0.15;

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
                    Text('Nutrition & Food', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    Text('Water gauge, macro ranges & meals', style: TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                  ],
                ),
              ],
            ),
            StrydeGhostButton(label: 'Browse Foods', onTap: _openFoodPicker),
          ],
        ),
        const SizedBox(height: 14),
        GlassSurface(
          highlighted: true,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('DAILY CALORIES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: StrydeColors.accent)),
                        const SizedBox(height: 2),
                        Text('${s.totalCalories.round()} kcal', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                        Text('Range: ${sum.calLow}-${sum.calHigh} kcal', style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                        const SizedBox(height: 5),
                        _rangeBar(calPct, calZLeft, calZWidth),
                        const SizedBox(height: 12),
                        Text('PROTEIN (${sum.proteinMin}-${sum.proteinMax}G)', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: StrydeColors.accent)),
                        const SizedBox(height: 2),
                        Text(
                          '${s.totalProtein.round()}g  |  M ${sum.mornP}g  A ${sum.aftP}g  E ${sum.eveP}g',
                          style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey),
                        ),
                        const SizedBox(height: 5),
                        _rangeBar(pPct, pZLeft, pZWidth),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Liquid Water Gauge Tank
                  Container(
                    width: 92,
                    height: 124,
                    decoration: BoxDecoration(
                      color: const Color(0xEB0A0B0A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x487FFA88)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: 1,
                            heightFactor: wPct,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0x7A7FFA88), Color(0x942DAF5C)],
                                ),
                                border: Border(top: BorderSide(color: StrydeColors.accent, width: 2)),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 124 * amMark,
                          child: Container(height: 1, color: const Color(0x73FFFFFF)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('WATER', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: StrydeColors.lightGrey)),
                              Column(
                                children: [
                                  Text('${(s.waterMl / 1000).toStringAsFixed(1)}L', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: StrydeColors.white)),
                                  Text('/ ${(sum.waterMl / 1000).toStringAsFixed(1)}L', style: const TextStyle(fontSize: 9, color: StrydeColors.lightGrey)),
                                ],
                              ),
                              Text('${sum.morningWaterMl}ml AM', style: const TextStyle(fontSize: 8.5, color: StrydeColors.lightGrey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(child: _miniMacroTile('CARBS', '${s.totalCarbs.round()}g', 'target ${sum.carbsG}g')),
                  const SizedBox(width: 7),
                  Expanded(child: _miniMacroTile('FAT', '${s.totalFat.round()}g', 'target ${sum.fatG}g')),
                  const SizedBox(width: 7),
                  Expanded(child: _miniMacroTile('STEPS', '${(s.stepsToday / 1000).toStringAsFixed(1)}k', '/ ${(sum.stepsTarget / 1000).toStringAsFixed(1)}k', accent: true)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: StrydeGhostButton(label: '-250 ml', onTap: () => s.adjustWater(-250), padding: const EdgeInsets.symmetric(vertical: 9))),
                  const SizedBox(width: 7),
                  Expanded(child: StrydeGhostButton(label: '+250 ml', onTap: () => s.adjustWater(250), padding: const EdgeInsets.symmetric(vertical: 9))),
                  const SizedBox(width: 7),
                  Expanded(child: StrydeGhostButton(label: '+500 ml', active: true, onTap: () => s.adjustWater(500), padding: const EdgeInsets.symmetric(vertical: 9))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InputFieldBox(
                label: 'Log a Meal Note',
                controller: _noteCtrl,
                maxLines: 2,
                hint: 'e.g. 2 dosa, 1 bowl sambar, 150g chicken',
              ),
              const SizedBox(height: 10),
              StrydePrimaryButton(
                label: 'Add Meal',
                padding: const EdgeInsets.symmetric(vertical: 11),
                onTap: () {
                  final res = s.addFoodFromNote(_noteCtrl.text);
                  setState(() {
                    if (res.matched.isNotEmpty) {
                      final kcal = res.matched.fold<double>(0, (sum, e) => sum + e.cal).round();
                      final pro = res.matched.fold<double>(0, (sum, e) => sum + e.protein).round();
                      _noteCtrl.clear();
                      _feedback = 'Added ${res.matched.length} item${res.matched.length > 1 ? 's' : ''}: +$kcal kcal, +${pro}g protein.'
                          '${res.unmatched.isNotEmpty ? ' Skipped: ${res.unmatched.join(', ')}.' : ''}';
                      _feedbackOk = true;
                    } else {
                      _feedback = 'Could not match that food. Tap Browse Foods or add a custom meal.';
                      _feedbackOk = false;
                    }
                  });
                },
              ),
              if (_feedback.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _feedback,
                  style: TextStyle(fontSize: 11.5, color: _feedbackOk ? StrydeColors.accent : StrydeColors.warn),
                ),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Favorite Meals', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  StrydeGhostButton(
                    label: _showCustomForm ? 'Cancel' : '+ Custom',
                    active: _showCustomForm,
                    onTap: () => setState(() => _showCustomForm = !_showCustomForm),
                  ),
                ],
              ),
              if (_showCustomForm) ...[
                const SizedBox(height: 10),
                InputFieldBox(label: 'Meal Name', controller: _cmName, hint: 'e.g. Oats & Paneer Bowl'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: InputFieldBox(label: 'Serving', controller: _cmServing)),
                    const SizedBox(width: 8),
                    Expanded(child: InputFieldBox(label: 'Calories', controller: _cmCal, keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: InputFieldBox(label: 'Prot (g)', controller: _cmP, keyboardType: TextInputType.number)),
                    const SizedBox(width: 6),
                    Expanded(child: InputFieldBox(label: 'Carb (g)', controller: _cmC, keyboardType: TextInputType.number)),
                    const SizedBox(width: 6),
                    Expanded(child: InputFieldBox(label: 'Fat (g)', controller: _cmF, keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 10),
                StrydePrimaryButton(
                  label: 'Save Meal',
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  onTap: () {
                    final n = _cmName.text.trim().isEmpty ? 'Homemade Meal' : _cmName.text.trim();
                    s.saveCustomMeal(CustomMeal(
                      id: DateTime.now().millisecondsSinceEpoch,
                      name: n,
                      serving: _cmServing.text.trim().isEmpty ? '1 serving' : _cmServing.text.trim(),
                      cal: double.tryParse(_cmCal.text) ?? 300,
                      protein: double.tryParse(_cmP.text) ?? 20,
                      carbs: double.tryParse(_cmC.text) ?? 30,
                      fat: double.tryParse(_cmF.text) ?? 8,
                    ));
                    setState(() {
                      _cmName.clear();
                      _showCustomForm = false;
                      _feedback = 'Saved "$n" to Favorite Meals.';
                      _feedbackOk = true;
                    });
                  },
                ),
              ],
              const SizedBox(height: 10),
              ...s.customMeals.map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                      decoration: BoxDecoration(
                        color: StrydeColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: StrydeColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                Text('${m.serving} | ${m.cal.round()} kcal | ${m.protein.round()}g P', style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                              ],
                            ),
                          ),
                          StrydeGhostButton(
                            label: '+ Add',
                            active: true,
                            onTap: () {
                              s.logCustomMeal(m);
                              setState(() {
                                _feedback = 'Added ${m.name}.';
                                _feedbackOk = true;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Water', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      Text('${(s.waterMl / 1000).toStringAsFixed(2)}L / ${(s.dailyWaterTargetMl / 1000).toStringAsFixed(1)}L', style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
                    ],
                  ),
                  Row(
                    children: [
                      StrydeGhostButton(label: '-250', onTap: () => s.adjustWater(-250), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7)),
                      const SizedBox(width: 5),
                      StrydeGhostButton(label: '+250', onTap: () => s.adjustWater(250), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7)),
                      const SizedBox(width: 5),
                      StrydeGhostButton(label: '+500', active: true, onTap: () => s.adjustWater(500), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: wPct,
                  minHeight: 7,
                  backgroundColor: StrydeColors.lightGrey.withValues(alpha: 0.14),
                  valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'LOGGED TODAY (${s.foodLogs.length})',
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: StrydeColors.lightGrey),
        ),
        const SizedBox(height: 8),
        if (s.foodLogs.isEmpty)
          const GlassSurface(
            padding: EdgeInsets.all(16),
            child: Center(
              child: Text('No meals logged yet today.', style: TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey)),
            ),
          ),
        ...s.foodLogs.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: GlassSurface(
                radius: 15,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          Text('P ${e.protein.round()}g | C ${e.carbs.round()}g | F ${e.fat.round()}g | ${e.cal.round()} kcal', style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: StrydeColors.bg,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: StrydeColors.border),
                          ),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () => s.adjustFoodQty(e.id, -0.5),
                                child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3), child: Text('-', style: TextStyle(fontWeight: FontWeight.w700))),
                              ),
                              Text('${e.qty}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                              InkWell(
                                onTap: () => s.adjustFoodQty(e.id, 0.5),
                                child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3), child: Text('+', style: TextStyle(fontWeight: FontWeight.w700))),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => s.removeFood(e.id),
                          child: const Icon(Icons.close_rounded, size: 17, color: StrydeColors.darkGrey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

class TodayResultScreen extends StatefulWidget {
  final StrydeStore store;
  final VoidCallback onClose;
  final VoidCallback onEnded;
  const TodayResultScreen({super.key, required this.store, required this.onClose, required this.onEnded});

  @override
  State<TodayResultScreen> createState() => _TodayResultScreenState();
}

class _TodayResultScreenState extends State<TodayResultScreen> {
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(text: widget.store.dailyNote);
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.formatHumanDate(s.todayDate),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: StrydeColors.accent),
                  ),
                  const SizedBox(height: 2),
                  const Text("Today's Result", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            GlassIconButton(icon: Icons.close_rounded, onTap: widget.onClose),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _resTile('${s.workoutsToday}', 'workout\ndone', highlight: true)),
            const SizedBox(width: 9),
            Expanded(child: _resTile('${s.totalProtein.round()}g', 'protein\ntaken')),
            const SizedBox(width: 9),
            Expanded(child: _resTile('${(s.waterMl / 1000).toStringAsFixed(1)}L', 'water\ndrunk')),
          ],
        ),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
          child: Column(
            children: [
              _kv('Workout', s.completedSetCount > 0 ? s.activeWorkoutTitle : 'Rest Day'),
              _kv('Sets Completed', '${s.completedSetCount} sets'),
              _kv('Total Lifted', '${s.toDisplayWeight(s.completedVolumeKg)} ${s.unit}'),
              _kv('Calories', '${s.totalCalories.round()} / ${s.dailyCalorieTarget} kcal'),
              _kv('Carbs / Fat / Fiber', '${s.totalCarbs.round()}g / ${s.totalFat.round()}g / ${s.totalFiber.round()}g'),
              _kv('Streak Shield', s.shieldActive ? s.shieldReason : 'Not used'),
              _kv('Streak', '${s.streakDays} days', last: true, accent: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.all(14),
          child: InputFieldBox(
            label: 'Note for Today',
            controller: _noteCtrl,
            maxLines: 2,
            hint: 'How did today feel?',
          ),
        ),
        const SizedBox(height: 16),
        StrydePrimaryButton(
          label: 'End Day',
          onTap: () async {
            s.dailyNote = _noteCtrl.text.trim();
            await s.endDay();
            widget.onEnded();
          },
        ),
      ],
    );
  }

  Widget _resTile(String val, String lbl, {bool highlight = false}) {
    return GlassSurface(
      highlighted: highlight,
      radius: 18,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        children: [
          Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: highlight ? StrydeColors.accent : StrydeColors.white)),
          const SizedBox(height: 4),
          Text(lbl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: StrydeColors.lightGrey)),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {bool last = false, bool accent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: StrydeColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey)),
          Text(v, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: accent ? StrydeColors.accent : StrydeColors.white)),
        ],
      ),
    );
  }
}

class _TodayQuickAddBar extends StatefulWidget {
  final StrydeStore store;
  final int waterTargetMl;
  const _TodayQuickAddBar({required this.store, required this.waterTargetMl});

  @override
  State<_TodayQuickAddBar> createState() => _TodayQuickAddBarState();
}

class _TodayQuickAddBarState extends State<_TodayQuickAddBar> {
  final _calCtrl = TextEditingController();
  final _proCtrl = TextEditingController();

  @override
  void dispose() {
    _calCtrl.dispose();
    _proCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _qaBox(
                  'QUICK CALORIES',
                  _calCtrl,
                  'e.g. 420',
                  () async {
                    final v = int.tryParse(_calCtrl.text.trim()) ?? 0;
                    if (v > 0) {
                      await s.quickAddCalories(v);
                      _calCtrl.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _qaBox(
                  'QUICK PROTEIN (G)',
                  _proCtrl,
                  'e.g. 30',
                  () async {
                    final v = int.tryParse(_proCtrl.text.trim()) ?? 0;
                    if (v > 0) {
                      await s.quickAddProtein(v);
                      _proCtrl.clear();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: StrydeColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: StrydeColors.borderStrong),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('QUICK WATER', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.6)),
                    Text('${s.waterMl} / ${widget.waterTargetMl} ml', style: const TextStyle(fontSize: 10.5, color: StrydeColors.lightGrey)),
                  ],
                ),
                Row(
                  children: [
                    StrydeGhostButton(
                      label: '+250ml',
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      onTap: () => s.adjustWater(250),
                    ),
                    const SizedBox(width: 6),
                    StrydeGhostButton(
                      label: '+500ml',
                      active: true,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      onTap: () => s.adjustWater(500),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qaBox(String label, TextEditingController ctrl, String hint, VoidCallback onAdd) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 8, 8),
      decoration: BoxDecoration(
        color: StrydeColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: StrydeColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: StrydeColors.lightGrey, letterSpacing: 0.5)),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 32,
                  child: TextField(
                    controller: ctrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(fontSize: 11.5, color: StrydeColors.darkGrey),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      filled: true,
                      fillColor: StrydeColors.bg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: StrydeColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: StrydeColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: StrydeColors.accent)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: StrydeColors.accent, borderRadius: BorderRadius.circular(9)),
                  child: const Icon(Icons.add_rounded, size: 18, color: StrydeColors.accentInk),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _rangeBar(double fillFrac, double zoneLeft, double zoneWidth) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(5),
    child: SizedBox(
      height: 7,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return Stack(
            children: [
              Container(color: const Color(0x24B3BCB5)),
              Positioned(
                left: w * zoneLeft,
                width: (w * zoneWidth).clamp(6.0, w),
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0x337FFA88),
                    border: Border.symmetric(vertical: BorderSide(color: StrydeColors.accent.withValues(alpha: 0.65), width: 1)),
                  ),
                ),
              ),
              FractionallySizedBox(
                widthFactor: fillFrac,
                child: Container(color: StrydeColors.accent),
              ),
            ],
          );
        },
      ),
    ),
  );
}

Widget _miniMacroTile(String label, String val, String sub, {bool accent = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xB80A0B0A),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: StrydeColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: StrydeColors.lightGrey)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: accent ? StrydeColors.accent : StrydeColors.white)),
        Text(sub, style: const TextStyle(fontSize: 9, color: StrydeColors.darkGrey)),
      ],
    ),
  );
}
