import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";

import "screens/home_screen.dart";
import "screens/links_screen.dart";
import "screens/providers_screen.dart";
import "screens/settings_screen.dart";
import "screens/stats_screen.dart";
import "services/app_state.dart";
import "theme/app_theme.dart";
import "widgets/common.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WaslaApp());
}

class WaslaApp extends StatelessWidget {
  const WaslaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "وصلة",
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale("ar"),
      supportedLocales: const [Locale("ar"), Locale("en")],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  final AppState _state = AppState();
  int _index = 0;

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
        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const WaslaLogo(size: 34),
                const SizedBox(width: 10),
                const Text("وصلة",
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: "الرئيسية"),
              NavigationDestination(
                  icon: Icon(Icons.link_outlined),
                  selectedIcon: Icon(Icons.link),
                  label: "روابطي"),
              NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart),
                  label: "الإحصائيات"),
              NavigationDestination(
                  icon: Icon(Icons.hub_outlined),
                  selectedIcon: Icon(Icons.hub),
                  label: "المنصات"),
              NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: "الإعدادات"),
            ],
          ),
        );
      },
    );
  }
}
