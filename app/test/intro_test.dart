import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selara/screens/intro.dart';
import 'package:selara/state.dart';
import 'package:selara/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('intro seen flag', () {
    test('first run shows intro once loaded', () {
      final st = AppState();
      expect(st.showIntro, isFalse, reason: 'not loaded yet');
      st.loaded = true;
      expect(st.showIntro, isTrue);
    });

    test('markIntroSeen hides it and persists across reload', () async {
      final st = AppState()..loaded = true;
      st.markIntroSeen();
      expect(st.introSeen, isTrue);
      expect(st.showIntro, isFalse);
      // save() is fire-and-forget from update(); let it land.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final reloaded = AppState();
      await reloaded.load();
      expect(reloaded.introSeen, isTrue);
      expect(reloaded.showIntro, isFalse);
    });

    test('returning onboarded user skips intro even without the flag', () {
      final st = AppState()
        ..loaded = true
        ..onboarded = true;
      expect(st.introSeen, isFalse);
      expect(st.showIntro, isFalse);
    });
  });

  testWidgets('intro splash CTA and how-it-works flow', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final st = AppState()..loaded = true;
    var done = false;
    await tester.pumpWidget(MaterialApp(
      theme: selaraTheme(Brightness.light),
      home: IntroScreen(state: st, onDone: () => done = true),
    ));
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('selara'), findsOneWidget);
    expect(find.text('Selera jalan, budget selaras.'), findsOneWidget);
    expect(find.text('Buat menu semingguku'), findsOneWidget);

    // Language toggle flips copy to English and back.
    await tester.tap(find.text('EN'));
    await tester.pump();
    expect(find.text('Build my week of meals'), findsOneWidget);
    await tester.tap(find.text('ID'));
    await tester.pump();
    expect(find.text('Buat menu semingguku'), findsOneWidget);

    // How it works: step 1, skip is available, then skip finishes.
    await tester.tap(find.text('Lihat cara kerja'));
    await tester.pumpAndSettle();
    expect(find.text('Atur budget seminggumu'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pump();
    expect(done, isTrue);
  });
}
