import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selara/data/catalog.dart';
import 'package:selara/logo.dart';
import 'package:selara/screens/dish.dart';
import 'package:selara/screens/groceries.dart';
import 'package:selara/screens/intro.dart';
import 'package:selara/models.dart';
import 'package:selara/screens/onboarding.dart';
import 'package:selara/screens/parity_screens.dart';
import 'package:selara/screens/recipes_profile.dart';
import 'package:selara/screens/week.dart';
import 'package:selara/state.dart';
import 'package:selara/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Design-loop evidence: renders key screens at phone width (390x844)
/// as goldens. Run: flutter test --update-goldens test/screenshots_test.dart
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  setUpAll(() async {
    final jakarta = FontLoader('PlusJakartaSans')
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'));
    await jakarta.load();
    final iconFile = File(
        '${Platform.environment['HOME']}/workspace/.flutter-sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (iconFile.existsSync()) {
      final icons = FontLoader('MaterialIcons')
        ..addFont(
            Future.value(ByteData.view(iconFile.readAsBytesSync().buffer)));
      await icons.load();
    }
  });
  AppState seeded() {
    final st = AppState();
    st.loaded = true;
    st.setup.calorieTarget = 1100;
    st.favorites = {'rendang', 'soto-ayam'};
    st.collections = [
      Collection('Favorit anak', {'soto-ayam', 'ayam-kecap'})
    ];
    st.reminderShopping = true;
    st.buildWeek();
    return st;
  }

  Future<void> shoot(WidgetTester tester, String name, Widget child,
      {Brightness brightness = Brightness.light}) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: selaraTheme(brightness),
      home: child,
    ));
    await tester.pump(const Duration(milliseconds: 1400));
    // Let real asset IO (dish photos) finish, then settle the fade-in.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 3000)));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('logo sheet', (tester) async {
    await shoot(
      tester,
      '00-logo',
      const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelaraMark(size: 140),
              SizedBox(height: 20),
              SelaraWordmark(size: 44),
              SizedBox(height: 28),
              GrainArc(filled: 7, size: 220),
              SizedBox(height: 28),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SelaraMark(size: 48),
                  SizedBox(width: 16),
                  SelaraMark(size: 32),
                  SizedBox(width: 16),
                  SelaraMark(size: 24, grain: false),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  });

  testWidgets('onboarding store', (tester) async {
    final st = AppState()..loaded = true;
    await shoot(tester, '01-onboarding-store',
        OnboardingScreen(state: st, onDone: () {}));
  });

  testWidgets('payoff', (tester) async {
    await shoot(
        tester, '02-payoff', PayoffScreen(state: seeded(), onDone: () {}));
  });

  testWidgets('week', (tester) async {
    await shoot(tester, '03-week', WeekScreen(state: seeded()));
  });

  testWidgets('groceries', (tester) async {
    await shoot(tester, '04-groceries', GroceriesScreen(state: seeded()));
  });

  testWidgets('dish', (tester) async {
    final st = seeded();
    await shoot(
        tester, '05-dish', DishScreen(state: st, dish: dishById['soto-ayam']!));
  });

  testWidgets('week dark', (tester) async {
    await shoot(tester, '06-week-dark', WeekScreen(state: seeded()),
        brightness: Brightness.dark);
  });

  testWidgets('profile', (tester) async {
    await shoot(tester, '07-profile', ProfileScreen(state: seeded()));
  });

  testWidgets('recipes filters', (tester) async {
    await shoot(tester, '08-recipes', RecipesScreen(state: seeded()));
  });

  testWidgets('import recipe', (tester) async {
    await shoot(tester, '09-import', ImportRecipeScreen(state: seeded()));
  });

  testWidgets('collections', (tester) async {
    await shoot(tester, '10-collections', CollectionsScreen(state: seeded()));
  });

  testWidgets('fridge check', (tester) async {
    await shoot(tester, '11-fridge', FridgeCheckScreen(state: seeded()));
  });

  testWidgets('share household', (tester) async {
    await shoot(tester, '12-share', ShareScreen(state: seeded()));
  });

  testWidgets('photo credits', (tester) async {
    await shoot(tester, '13-credits', CreditsScreen(state: seeded()));
  });

  testWidgets('intro splash', (tester) async {
    final st = AppState()..loaded = true;
    await shoot(tester, 'selara-intro-splash-v5',
        IntroScreen(state: st, onDone: () {}));
  });

  testWidgets('intro step 1 budget', (tester) async {
    final st = AppState()..loaded = true;
    await shoot(tester, 'selara-intro-step1-budget-v4',
        IntroScreen(state: st, onDone: () {}, initialPage: 1));
  });

  testWidgets('intro step 2 menu list', (tester) async {
    final st = AppState()..loaded = true;
    await shoot(tester, 'selara-intro-step2-menu-v4',
        IntroScreen(state: st, onDone: () {}, initialPage: 2));
  });

  testWidgets('intro step 3 actual total', (tester) async {
    final st = AppState()..loaded = true;
    await shoot(tester, 'selara-intro-step3-actual-v5',
        IntroScreen(state: st, onDone: () {}, initialPage: 3));
  });

  testWidgets('intro splash dark', (tester) async {
    final st = AppState()..loaded = true;
    await shoot(tester, 'selara-intro-splash-dark-v5',
        IntroScreen(state: st, onDone: () {}),
        brightness: Brightness.dark);
  });

  testWidgets('dish detail v6', (tester) async {
    final st = seeded();
    await shoot(tester, 'selara-dish-v6',
        DishScreen(state: st, dish: dishById['rendang']!));
  });

  testWidgets('cook mode v6', (tester) async {
    final st = seeded();
    await shoot(
        tester,
        'selara-cookmode-v6',
        CookScreen(
            state: st,
            dish: dishById['rendang']!,
            servings: 4,
            initialStep: 2));
  });

  testWidgets('dish detail dark v6', (tester) async {
    final st = seeded();
    await shoot(tester, 'selara-dish-dark-v6',
        DishScreen(state: st, dish: dishById['soto-ayam']!),
        brightness: Brightness.dark);
  });

  testWidgets('bubur kacang hijau v9', (tester) async {
    final st = seeded();
    await shoot(tester, 'selara-bubur-v9',
        DishScreen(state: st, dish: dishById['bubur-kacang-hijau']!));
  });

  testWidgets('buah potong v9', (tester) async {
    final st = seeded();
    await shoot(tester, 'selara-buah-v9',
        DishScreen(state: st, dish: dishById['buah-potong']!));
  });
}
