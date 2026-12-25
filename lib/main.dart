import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/app_state.dart';
import 'l10n/app_localizations.dart';
import 'l10n/l10n_helpers.dart';
import 'screens/calendar_screen.dart';
import 'screens/charts_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tests_screen.dart';
import 'widgets/lock_screen.dart';
import 'widgets/luna_motion.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const LunaApp());
}

class LunaApp extends StatefulWidget {
  const LunaApp({super.key, this.injectedState});
  final AppState? injectedState;

  @override
  State<LunaApp> createState() => _LunaAppState();
}

class _LunaAppState extends State<LunaApp> with WidgetsBindingObserver {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state = widget.injectedState ?? AppState();
    if (!_state.loaded) {
      _state.initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _state.lockIfEnabled();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final palette = _state.palette;
        final locale = Locale(_state.profile.languageCode);
        return MaterialApp(
          title: 'Luna',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          scrollBehavior: const LunaScrollBehavior(),
          theme: palette.toThemeData(),
          themeAnimationDuration: const Duration(milliseconds: 360),
          themeAnimationCurve: Curves.easeOutCubic,
          home: Builder(
            builder: (localizedCtx) {
              final l10n = AppLocalizations.of(localizedCtx);
              _state.setReminderStrings(
                reminderStringsFromL10n(
                  l10n,
                  _state.profile.reminderPeriodDaysBefore,
                ),
              );
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: !_state.loaded
                    ? Scaffold(
                        key: const ValueKey('loading'),
                        backgroundColor: palette.background,
                        body: Center(
                          child: CircularProgressIndicator(color: palette.primary),
                        ),
                      )
                    : _state.locked
                        ? LunaLockScreen(
                            key: const ValueKey('lock'),
                            state: _state,
                          )
                        : !_state.profile.onboardingDone
                            ? OnboardingScreen(
                                key: const ValueKey('onboarding'),
                                state: _state,
                              )
                            : _LunaShell(
                                key: const ValueKey('shell'),
                                state: _state,
                              ),
              );
            },
          ),
        );
      },
    );
  }
}

class _LunaShell extends StatefulWidget {
  const _LunaShell({super.key, required this.state});
  final AppState state;

  @override
  State<_LunaShell> createState() => _LunaShellState();
}

class _LunaShellState extends State<_LunaShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    final activeScreen = switch (_tab) {
      0 => HomeScreen(
          key: const ValueKey('tab-home'),
          state: widget.state,
          onOpenTab: (i) => setState(() => _tab = i),
        ),
      1 => CalendarScreen(key: const ValueKey('tab-cal'), state: widget.state),
      2 => ChartsScreen(key: const ValueKey('tab-charts'), state: widget.state),
      3 => TestsScreen(key: const ValueKey('tab-tests'), state: widget.state),
      _ => SettingsScreen(key: const ValueKey('tab-settings'), state: widget.state),
    };

    return Scaffold(
      extendBody: true,
      backgroundColor: palette.background,
      body: LunaAmbientBackground(
        palette: palette,
        child: LunaFadeSlideSwitcher(
          duration: const Duration(milliseconds: 340),
          child: activeScreen,
        ),
      ),
      bottomNavigationBar: FrostedBottomNav(
        palette: palette,
        currentIndex: _tab,
        onTap: (i) {
          if (i == _tab) return;
          setState(() => _tab = i);
        },
      ),
    );
  }
}
