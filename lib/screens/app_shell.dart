import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/plan_engine.dart';
import '../data/stryde_store.dart';
import '../models/models.dart';
import '../theme/stryde_theme.dart';
import '../widgets/split_glass_nav.dart';
import 'core_screens.dart';
import 'extra_screens.dart';
import 'guided_flow_screen.dart';
import 'training_screens.dart';

class StrydeAppShell extends StatefulWidget {
  final StrydeStore store;
  const StrydeAppShell({super.key, required this.store});

  @override
  State<StrydeAppShell> createState() => _StrydeAppShellState();
}

class _StrydeAppShellState extends State<StrydeAppShell> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _screen = 'today';
  ExerciseRecord? _detailExercise;
  String _returnScreen = 'library';
  bool _slideForward = true;
  bool _welcomeDialogOpen = false;
  bool _updateDialogOpen = false;

  static const _navItems = [
    SplitGlassNavItem(id: 'today', label: 'Today', icon: Icons.home_rounded),
    SplitGlassNavItem(id: 'train', label: 'Train', icon: Icons.fitness_center_rounded),
    SplitGlassNavItem(id: 'library', label: 'Library', icon: Icons.menu_book_rounded),
    SplitGlassNavItem(id: 'progress', label: 'Progress', icon: Icons.bar_chart_rounded),
    SplitGlassNavItem(id: 'settings', label: 'Settings', icon: Icons.settings_rounded),
  ];

  static const _navHideScreens = {'guided', 'session', 'detail', 'edit_profile', 'eod', 'bodymap', 'body'};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkLaunchAction();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!widget.store.welcomeShown) {
        _showWelcomePopup();
      } else {
        _checkForAppUpdate(silent: true);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If the user just granted "Install unknown apps" permission, let them finish seamlessly
    if (state == AppLifecycleState.resumed) {
      _syncPendingWidgetWater();
      if (widget.store.updatePermissionNeeded && !_updateDialogOpen) {
        _showUpdatePopup();
      }
    }
  }

  Future<void> _syncPendingWidgetWater() async {
    try {
      const ch = MethodChannel('org.codeandchaos.stryde/device');
      final pending = await ch.invokeMethod<int>('consumeWidgetWater') ?? 0;
      if (pending > 0) {
        await widget.store.adjustWater(pending);
      }
    } catch (_) {}
  }

  Future<void> _checkLaunchAction() async {
    await _syncPendingWidgetWater();
    final action = await widget.store.consumeLaunchAction();
    if (!mounted) return;
    if (action == 'open_eod') {
      _go('eod');
    } else if (action == 'end_day') {
      await widget.store.endDay();
      if (mounted) _go('today');
    } else if (action == 'open_body') {
      _go('body');
    } else if (action == 'start_guided') {
      widget.store.dayStarted = true;
      widget.store.save();
      _go('guided');
    }
  }

  Future<void> _checkForAppUpdate({required bool silent}) async {
    final res = await widget.store.checkForUpdate();
    if (!mounted) return;
    if (res.available && !_updateDialogOpen) {
      _showUpdatePopup();
    } else if (!silent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: StrydeColors.surface,
          content: Text(
            res.ok ? 'You are up to date.' : 'Could not reach updates right now.',
            style: const TextStyle(color: StrydeColors.accent),
          ),
        ),
      );
    }
  }

  void _showWelcomePopup() {
    if (_welcomeDialogOpen) return;
    _welcomeDialogOpen = true;
    final s = widget.store;
    final sum = s.computePlanSummary();
    final wk1 = getWeekPhase(1, s.experience, s.goal);
    final greeting = s.name.trim().isNotEmpty ? 'Welcome to STRYDE, ${s.name.trim()}' : 'Welcome to STRYDE';

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xCC050605),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        child: GlassSurface(
          highlighted: true,
          radius: 26,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/stryde-mark.png', width: 64, height: 64, fit: BoxFit.contain),
              const SizedBox(height: 12),
              StrydeTag('Day 1 Starts ${fmtMonthDay(sum.startIso)}', solid: true),
              const SizedBox(height: 12),
              Text(greeting, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              const Text(
                'Your Strength, Your Story.',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.4),
              ),
              const SizedBox(height: 12),
              Text(
                'Wishing you good health, calm progress, and lasting strength. Your ${s.planMonths == 12 ? '1-year' : '${s.planMonths}-month'} ${s.experience} plan begins with ${wk1.title}.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey, height: 1.45),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _wTile('${sum.calories}', 'kcal / day', accent: true)),
                  const SizedBox(width: 7),
                  Expanded(child: _wTile('${sum.proteinG}g', 'protein')),
                  const SizedBox(width: 7),
                  Expanded(child: _wTile('${(sum.waterMl / 1000).toStringAsFixed(1)}L', 'water')),
                ],
              ),
              const SizedBox(height: 18),
              StrydePrimaryButton(
                label: 'Open Day 1',
                onTap: () async {
                  Navigator.pop(ctx);
                  _welcomeDialogOpen = false;
                  await widget.store.markWelcomeShown();
                  if (mounted) {
                    _go('today');
                    _checkForAppUpdate(silent: true);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wTile(String val, String lbl, {bool accent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: StrydeColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: StrydeColors.border),
      ),
      child: Column(
        children: [
          Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: accent ? StrydeColors.accent : StrydeColors.white)),
          const SizedBox(height: 2),
          Text(lbl, style: const TextStyle(fontSize: 10, color: StrydeColors.lightGrey)),
        ],
      ),
    );
  }

  void _showUpdatePopup() {
    if (_updateDialogOpen) return;
    _updateDialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xCC050605),
      builder: (ctx) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final s = widget.store;
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: GlassSurface(
              highlighted: true,
              radius: 24,
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: StrydeColors.accentDim,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: StrydeColors.accentBorder),
                    ),
                    child: const Icon(Icons.system_update_rounded, color: StrydeColors.accent, size: 26),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'New Feature Available',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.updateDownloading
                        ? 'Downloading update (${s.updateProgress}%)...'
                        : (s.updatePermissionNeeded
                            ? 'Allow installs from STRYDE, then tap Install Now.'
                            : (s.updateError ?? 'A new update is ready to install.')),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12.5, color: StrydeColors.lightGrey, height: 1.4),
                  ),
                  if (s.updateDownloading) ...[
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: s.updateProgress > 0 ? s.updateProgress / 100.0 : null,
                        minHeight: 6,
                        backgroundColor: StrydeColors.bg,
                        valueColor: const AlwaysStoppedAnimation(StrydeColors.accent),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  if (!s.updateDownloading) ...[
                    SizedBox(
                      width: double.infinity,
                      child: StrydePrimaryButton(
                        label: s.updatePermissionNeeded ? 'Install Now' : 'Update Now',
                        onTap: () async {
                          if (s.updatePermissionNeeded) {
                            await s.installPendingUpdate();
                          } else {
                            await s.downloadAndInstallUpdate();
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: StrydeGhostButton(
                        label: 'Do It Later',
                        onTap: () {
                          _updateDialogOpen = false;
                          Navigator.pop(ctx);
                        },
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    ).then((_) {
      _updateDialogOpen = false;
    });
  }

  String _activeNavId() {
    switch (_screen) {
      case 'train':
      case 'bodymap':
      case 'session':
      case 'routines':
        return 'train';
      case 'library':
      case 'detail':
        return 'library';
      case 'progress':
      case 'history':
      case 'body':
        return 'progress';
      case 'settings':
      case 'tools':
        return 'settings';
      default:
        return 'today';
    }
  }

  void _go(String next) {
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.of(context).pop();
    }
    if (next == _screen) {
      setState(() {});
      return;
    }
    const order = ['today', 'train', 'library', 'progress', 'settings'];
    final curNavIdx = order.indexOf(_activeNavId());
    final nextIdx = order.indexOf(next);
    setState(() {
      _slideForward = nextIdx < 0 || nextIdx >= curNavIdx;
      _screen = next;
    });
  }

  void _openExercise(ExerciseRecord ex) {
    setState(() {
      _returnScreen = _screen;
      _detailExercise = ex;
      _slideForward = true;
      _screen = 'detail';
    });
  }

  void _openShieldSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final s = widget.store;
          final swaps = s.safeSwapsForSoreJoints();
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                decoration: BoxDecoration(
                  color: const Color(0xDC141614),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                  border: Border.all(color: StrydeColors.borderStrong),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: StrydeColors.lightGrey.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Streak Shield', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                              Text('Keep your ${s.streakDays}-day streak safe', style: const TextStyle(fontSize: 11.5, color: StrydeColors.lightGrey)),
                            ],
                          ),
                          StrydeGhostButton(label: 'Close', onTap: () => Navigator.pop(ctx)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text('REASON', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
                      const SizedBox(height: 7),
                      Row(
                        children: ['Rest Day', 'Travel Day', 'Sore Joint'].map((r) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: r == 'Sore Joint' ? 0 : 6),
                              child: StrydeGhostButton(
                                label: r,
                                active: s.shieldActive && s.shieldReason == r,
                                onTap: () => s.setShieldReason(r),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text('PROTECT SORE JOINT', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.accent, letterSpacing: 0.7)),
                      const SizedBox(height: 7),
                      Row(
                        children: ['Knee', 'Lower Back', 'Shoulder'].map((j) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: j == 'Shoulder' ? 0 : 6),
                              child: StrydeGhostButton(
                                label: j,
                                active: s.soreJoints.contains(j),
                                onTap: () => s.toggleSoreJoint(j),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text('SAFER SWAPS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: StrydeColors.lightGrey, letterSpacing: 0.7)),
                      const SizedBox(height: 7),
                      ...swaps.take(5).map((ex) => Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: GlassSurface(
                              radius: 13,
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                children: [
                                  exerciseThumbWidget(ex, size: 42),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(ex.nameEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                                  ),
                                  StrydeGhostButton(
                                    label: 'View',
                                    active: true,
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      _openExercise(ex);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          )),
                      if (s.shieldActive) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: StrydeGhostButton(label: 'Turn Off Shield', onTap: () => s.clearShield()),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showNav = !_navHideScreens.contains(_screen);
    void openDrawer() => _scaffoldKey.currentState?.openDrawer();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: StrydeColors.bg,
      drawer: _buildSidebarDrawer(),
      body: AmbientGlowBackdrop(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) {
                    final dx = _slideForward ? 0.08 : -0.08;
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(begin: Offset(dx, 0), end: Offset.zero).animate(anim),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey('$_screen-${_detailExercise?.id ?? ''}'),
                    child: _buildActiveScreen(openDrawer),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  offset: showNav ? Offset.zero : const Offset(0, 1.4),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: showNav ? 1 : 0,
                    child: IgnorePointer(
                      ignoring: !showNav,
                      child: SafeArea(
                        top: false,
                        child: SplitGlassBottomNav(
                          items: _navItems,
                          activeId: _activeNavId(),
                          onSelect: _go,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveScreen(VoidCallback openDrawer) {
    final s = widget.store;
    switch (_screen) {
      case 'profile':
        return ProfileScreen(store: s, onNavigate: _go);
      case 'edit_profile':
        return EditProfileScreen(store: s, onDone: () => _go('profile'));
      case 'nutrition':
        return NutritionScreen(store: s, onOpenDrawer: openDrawer);
      case 'eod':
        return TodayResultScreen(
          store: s,
          onClose: () => _go('today'),
          onEnded: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: StrydeColors.surface,
                content: Text('${s.formatHumanDate(s.todayDate)}: A fresh day has started.', style: const TextStyle(color: StrydeColors.accent)),
              ),
            );
            _go('today');
          },
        );
      case 'train':
        return DayTrainingScreen(
          store: s,
          onOpenDrawer: openDrawer,
          onNavigate: _go,
          onStartGuided: () => _go('guided'),
          onOpenExercise: _openExercise,
          onDayEnded: (dayNum, nextDay) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: StrydeColors.surface,
                content: Text('Day $dayNum completed! Next up: Day $nextDay', style: const TextStyle(color: StrydeColors.accent)),
              ),
            );
            _go('today');
          },
        );
      case 'guided':
        return GuidedFlowScreen(
          store: s,
          onExitToTrain: () => _go('train'),
          onDayEnded: (dayNum, nextDay) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: StrydeColors.surface,
                content: Text('Day $dayNum completed! Next up: Day $nextDay', style: const TextStyle(color: StrydeColors.accent)),
              ),
            );
            _go('today');
          },
        );
      case 'bodymap':
        return BodyMapScreen(
          store: s,
          onBack: () => _go('train'),
          onNavigate: _go,
          onOpenExercise: _openExercise,
        );
      case 'session':
        return LiveSessionScreen(
          store: s,
          onBack: () => _go('train'),
          onFinish: () => _go('eod'),
          onOpenShield: _openShieldSheet,
          onOpenTools: () => _go('tools'),
          onOpenExercise: _openExercise,
        );
      case 'library':
        return LibraryScreen(store: s, onOpenDrawer: openDrawer, onOpenExercise: _openExercise);
      case 'detail':
        final ex = _detailExercise ?? s.exerciseById(s.activeExerciseId);
        if (ex == null) return LibraryScreen(store: s, onOpenDrawer: openDrawer, onOpenExercise: _openExercise);
        return ExerciseDetailScreen(
          exercise: ex,
          onBack: () => _go(_returnScreen),
          onAddToSession: () {
            s.activeExerciseId = ex.id;
            s.save();
            _go('session');
          },
        );
      case 'routines':
        return RoutinesScreen(store: s, onOpenDrawer: openDrawer, onStartSession: () => _go('session'));
      case 'progress':
        return ProgressScreen(store: s, onOpenDrawer: openDrawer, onNavigate: _go);
      case 'history':
        return HistoryScreen(store: s, onOpenDrawer: openDrawer);
      case 'body':
        return BodyScreen(store: s, onOpenDrawer: () => _go('today'));
      case 'tools':
        return ToolsScreen(store: s, onOpenDrawer: openDrawer);
      case 'settings':
        return SettingsScreen(
          store: s,
          onOpenDrawer: openDrawer,
          onNavigate: _go,
          onCheckUpdates: () => _checkForAppUpdate(silent: false),
        );
      default:
        return TodayScreen(store: s, onOpenDrawer: openDrawer, onNavigate: _go, onOpenShield: _openShieldSheet);
    }
  }

  Widget _buildSidebarDrawer() {
    final s = widget.store;
    final items = [
      ('nutrition', 'Nutrition & Food', Icons.restaurant_rounded, ''),
      ('bodymap', 'Body Map', Icons.accessibility_new_rounded, ''),
      ('session', 'Live Session', Icons.fitness_center_rounded, ''),
      ('shield', 'Streak Shield & Swap', Icons.shield_outlined, s.shieldActive ? 'On' : ''),
      ('eod', "Today's Result", Icons.nights_stay_outlined, s.formatTime12(s.eodTime)),
      ('routines', 'Routines', Icons.calendar_today_outlined, ''),
      ('profile', 'Profile & Milestones', Icons.person_outline_rounded, s.name),
      ('edit_profile', 'Edit Profile & Photos', Icons.edit_outlined, ''),
      ('history', 'History', Icons.history_rounded, ''),
      ('body', 'Body & Check-In', Icons.monitor_weight_outlined, ''),
      ('tools', 'Tools', Icons.build_outlined, ''),
    ];

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            color: const Color(0xD8101210),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset('assets/images/stryde-horizontal-on-dark.png', height: 34, fit: BoxFit.contain),
                        const SizedBox(height: 6),
                        const Text('Your Strength, Your Story.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: StrydeColors.accent)),
                      ],
                    ),
                  ),
                  const Divider(height: 24, color: StrydeColors.border),
                  ...items.map((it) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                          leading: Icon(it.$3, size: 20, color: StrydeColors.accent),
                          title: Text(it.$2, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                          trailing: it.$1 == 'body' && (s.monthlyReportReady && !s.monthlyReportSeen)
                              ? Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: StrydeColors.danger,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : (it.$4.isNotEmpty ? StrydeTag(it.$4) : null),
                          onTap: () {
                            if (it.$1 == 'shield') {
                              Navigator.pop(context);
                              _openShieldSheet();
                            } else {
                              _go(it.$1);
                            }
                          },
                        ),
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
