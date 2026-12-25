import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/stryde_store.dart';
import 'screens/app_shell.dart';
import 'screens/splash_and_onboarding.dart';
import 'theme/stryde_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: StrydeColors.bg,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const StrydeRootApp());
}

class StrydeRootApp extends StatefulWidget {
  const StrydeRootApp({super.key});

  @override
  State<StrydeRootApp> createState() => _StrydeRootAppState();
}

class _StrydeRootAppState extends State<StrydeRootApp> {
  final StrydeStore _store = StrydeStore();
  bool _splashFinished = false;

  @override
  void initState() {
    super.initState();
    _store.init();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STRYDE',
      debugShowCheckedModeBanner: false,
      theme: buildStrydeTheme(),
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (!_splashFinished || !_store.initialized) {
            return StrydeSplashScreen(
              onDone: () {
                if (mounted) setState(() => _splashFinished = true);
              },
            );
          }
          if (!_store.onboardingComplete) {
            return OnboardingFlow(
              store: _store,
              onComplete: () => setState(() {}),
            );
          }
          return StrydeAppShell(store: _store);
        },
      ),
    );
  }
}
