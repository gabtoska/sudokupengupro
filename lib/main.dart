import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/settings_provider.dart';
import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/audio_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge, premium translucent system chrome.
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
      child: const SudokuPinguApp(),
    ),
  );
}

class SudokuPinguApp extends ConsumerStatefulWidget {
  const SudokuPinguApp({super.key});

  @override
  ConsumerState<SudokuPinguApp> createState() => _SudokuPinguAppState();
}

class _SudokuPinguAppState extends ConsumerState<SudokuPinguApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final audio = ref.read(audioServiceProvider);
    _lifecycle = AppLifecycleListener(
      onHide: audio.suspend,
      onShow: audio.unsuspend,
    );
    // Push persisted audio/haptics preferences into the services once bound.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(settingsProvider.notifier).applyAudioSettings();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final palette = ref.watch(settingsProvider.select((s) => s.palette));
    final still = ref.watch(settingsProvider.select((s) => s.reduceMotion));
    final hasOnboarded =
        ref.watch(settingsProvider.select((s) => s.hasCompletedOnboarding));

    return MaterialApp(
      title: 'Sudoku Pingu Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light, palette),
      darkTheme: AppTheme.build(Brightness.dark, palette),
      themeMode: themeMode,
      scrollBehavior: const AppScrollBehavior(),
      builder: (context, child) {
        // Keep status-bar icon brightness in sync with the active theme.
        final brightness = Theme.of(context).brightness;
        final media = MediaQuery.of(context);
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
          child: MediaQuery(
            data: media.copyWith(
              // The in-app switch adds to the system preference.
              disableAnimations: still || media.disableAnimations,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: hasOnboarded ? const AppShell() : const OnboardingScreen(),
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
