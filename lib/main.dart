import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/audio_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge, premium translucent system chrome.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final storage = StorageService();
  await storage.init();

  final audio = AudioService();
  try {
    await audio.init();
  } catch (_) {
    // Audio is best-effort; never block startup on it.
  }

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
        audioServiceProvider.overrideWithValue(audio),
      ],
      child: const SudokuPenguApp(),
    ),
  );
}

class SudokuPenguApp extends ConsumerStatefulWidget {
  const SudokuPenguApp({super.key});

  @override
  ConsumerState<SudokuPenguApp> createState() => _SudokuPenguAppState();
}

class _SudokuPenguAppState extends ConsumerState<SudokuPenguApp> {
  @override
  void initState() {
    super.initState();
    // Push persisted audio/haptics preferences into the services once bound.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(settingsProvider.notifier).applyAudioSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(settingsProvider.select((s) => s.isDarkMode));
    final hasOnboarded =
        ref.watch(settingsProvider.select((s) => s.hasCompletedOnboarding));

    return MaterialApp(
      title: 'Sudoku Pengu Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      scrollBehavior: const AppScrollBehavior(),
      builder: (context, child) {
        // Keep status-bar icon brightness in sync with the active theme.
        final brightness = Theme.of(context).brightness;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: brightness == Brightness.dark
              ? SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                )
              : SystemUiOverlayStyle.dark.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: hasOnboarded ? const HomeScreen() : const OnboardingScreen(),
    );
  }
}

/// One scroll feel on every platform: an iOS-style bounce with no Android glow,
/// plus mouse + touch drag so the app behaves identically on mobile, web and
/// desktop.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  Widget buildOverscrollIndicator(
          BuildContext context, Widget child, ScrollableDetails details) =>
      child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}
