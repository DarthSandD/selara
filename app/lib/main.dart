import 'package:flutter/material.dart';

import 'data/catalog.dart';
import 'logo.dart';
import 'widgets.dart';
import 'screens/groceries.dart';
import 'screens/intro.dart';
import 'screens/onboarding.dart';
import 'screens/recipes_profile.dart';
import 'screens/week.dart';
import 'state.dart';
import 'theme.dart';

void main() => runApp(const SelaraApp());

class SelaraApp extends StatefulWidget {
  const SelaraApp({super.key});

  @override
  State<SelaraApp> createState() => _SelaraAppState();
}

class _SelaraAppState extends State<SelaraApp> {
  final state = AppState();

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'Selara',
        debugShowCheckedModeBanner: false,
        theme: selaraTheme(Brightness.light),
        darkTheme: selaraTheme(Brightness.dark),
        themeMode: state.themeMode,
        home: !state.loaded
            ? const Scaffold(body: Center(child: SelaraMark(size: 72)))
            : state.showIntro
                ? IntroScreen(state: state, onDone: state.markIntroSeen)
                : state.onboarded
                    ? HomeShell(state: state)
                    : OnboardingScreen(state: state, onDone: () {}),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final AppState state;
  const HomeShell({super.key, required this.state});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    // Warm the thumb cache for this week's dishes so the grid never pops.
    for (final slot in widget.state.plan) {
      final dish = dishById[slot.dishId];
      if (dish == null) continue;
      precacheImage(
        ResizeImage(AssetImage(DishTile.assetFor(dish)), width: 312),
        context,
        onError: (error, stack) {},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final str = widget.state.str;
    final pages = [
      WeekScreen(state: widget.state),
      GroceriesScreen(state: widget.state),
      RecipesScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.calendar_view_week_outlined),
            selectedIcon: const Icon(Icons.calendar_view_week),
            label: str.t('tab_week'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_basket_outlined),
            selectedIcon: const Icon(Icons.shopping_basket),
            label: str.t('tab_groceries'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: str.t('tab_recipes'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: str.t('tab_profile'),
          ),
        ],
      ),
    );
  }
}
