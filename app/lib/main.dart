import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";

import "firebase_options.dart";

import "l10n/app_strings.dart";
import "screens/home_screen.dart";
import "screens/links_screen.dart";
import "screens/providers_screen.dart";
import "screens/settings_screen.dart";
import "screens/stats_screen.dart";
import "services/app_state.dart";
import "theme/app_theme.dart";
import "widgets/common.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Account/sync is optional: with TODO config or any init failure the
  // app runs local-only instead of crashing.
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (_) {
      // Stay local-only; AppState detects Firebase.apps.isEmpty.
    }
  }
  runApp(const WaslaApp());
}

class WaslaApp extends StatefulWidget {
  const WaslaApp({super.key});

  @override
  State<WaslaApp> createState() => _WaslaAppState();
}

class _WaslaAppState extends State<WaslaApp> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    _state.start();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) => MaterialApp(
        title: AppStrings(_state.language).appName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: _state.language == "en"
            ? const Locale("en", "US")
            : const Locale("ar", "EG"),
        supportedLocales: const [Locale("ar", "EG"), Locale("en", "US")],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: RootShell(state: _state),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.state});
  final AppState state;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  AppState get _state => widget.state;
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        if (!_state.ready) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final pages = [
          HomeScreen(
            state: _state,
            onOpenProviders: () => setState(() => _index = 3),
          ),
          LinksScreen(
            state: _state,
            onCreate: () => setState(() => _index = 0),
          ),
          StatsScreen(state: _state),
          ProvidersScreen(state: _state),
          SettingsScreen(state: _state),
        ];
        final s = AppStrings(_state.language);
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const WaslaLogo(size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(s.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: s.account,
                icon: Icon(_state.signedIn
                    ? Icons.account_circle
                    : Icons.account_circle_outlined),
                onPressed: () => setState(() => _index = 4),
              ),
              IconButton(
                tooltip: s.switchLanguage,
                icon: const Icon(Icons.language_outlined),
                onPressed: () =>
                    _state.setLanguage(_state.language == "ar" ? "en" : "ar"),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: s.navHome),
              NavigationDestination(
                  icon: const Icon(Icons.link_outlined),
                  selectedIcon: const Icon(Icons.link),
                  label: s.navLinks),
              NavigationDestination(
                  icon: const Icon(Icons.bar_chart_outlined),
                  selectedIcon: const Icon(Icons.bar_chart),
                  label: s.navStats),
              NavigationDestination(
                  icon: const Icon(Icons.hub_outlined),
                  selectedIcon: const Icon(Icons.hub),
                  label: s.navProviders),
              NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: s.navSettings),
            ],
          ),
        );
      },
    );
  }
}
