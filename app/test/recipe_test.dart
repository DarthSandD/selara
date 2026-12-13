import 'package:flutter_test/flutter_test.dart';
import 'package:selara/data/catalog.dart';
import 'package:selara/data/recipes.dart';
import 'package:selara/engine.dart';
import 'package:selara/format.dart';
import 'package:selara/models.dart';

void main() {
  group('recipe detail integrity', () {
    test('every catalog dish has full recipe detail', () {
      expect(dishes.length, 64);
      for (final d in dishes) {
        final r = recipeInfo[d.id];
        expect(r, isNotNull, reason: '${d.id} missing RecipeInfo');
        expect(r!.steps.length, greaterThanOrEqualTo(4),
            reason: '${d.id} steps');
        expect(r.prepMin + r.cookMin, greaterThan(0), reason: d.id);
        expect(r.difficulty, inInclusiveRange(1, 3), reason: d.id);
        expect(r.tips.length, greaterThanOrEqualTo(2), reason: d.id);
        expect(r.subs.length, greaterThanOrEqualTo(2), reason: d.id);
        expect(r.storage.id, isNotEmpty, reason: d.id);
        expect(d.equipment, isNotEmpty, reason: d.id);
        for (final s in r.steps) {
          expect(s.title.id, isNotEmpty, reason: d.id);
          expect(s.body.id.length, greaterThan(30), reason: d.id);
          expect(s.body.en.length, greaterThan(30), reason: d.id);
          for (final u in s.uses) {
            expect(d.ingredients.containsKey(u), isTrue,
                reason: '${d.id} step uses unknown $u');
          }
        }
      }
    });

    test('no leftover template steps', () {
      final bodies = <String>{};
      for (final r in recipeInfo.values) {
        for (final s in r.steps) {
          expect(bodies.add(s.body.id), isTrue,
              reason: 'duplicate step body: ${s.body.id}');
        }
      }
    });

    test('most dishes carry at least one timed step', () {
      final timed = recipeInfo.values
          .where((r) => r.steps.any((s) => s.timerMin != null))
          .length;
      expect(timed, greaterThanOrEqualTo(50));
    });
  });

  group('scaling', () {
    test('ingredient quantities scale with servings', () {
      final d = dishById['rendang']!;
      final s = Setup();
      final one = scaledIngredients(d, s, 1);
      final four = scaledIngredients(d, s, 4);
      for (final l in one) {
        final m = four.firstWhere((x) => x.ing.id == l.ing.id);
        expect(m.qty, closeTo(l.qty * 4, 0.001));
      }
    });

    test('humanQty gives spoon equivalents', () {
      expect(humanQty('minyak', 30, 'ml', 'id'), contains('2 sdm'));
      expect(humanQty('bawangMerah', 21, 'g', 'id'), contains('siung'));
      expect(humanQty('ayam', 130, 'g', 'id'), '130 g');
    });
  });

  group('step timer', () {
    test('counts down, pauses, rings once, resets', () {
      final t = StepTimer(1);
      expect(t.label, '1:00');
      t.tick();
      expect(t.remainingSeconds, 60, reason: 'not running yet');
      t.start();
      for (var k = 0; k < 30; k++) {
        expect(t.tick(), isFalse);
      }
      expect(t.label, '0:30');
      t.pause();
      t.tick();
      expect(t.remainingSeconds, 30);
      t.start();
      var rang = 0;
      for (var k = 0; k < 40; k++) {
        if (t.tick()) rang++;
      }
      expect(rang, 1);
      expect(t.done, isTrue);
      expect(t.running, isFalse);
      t.reset();
      expect(t.remainingSeconds, 60);
      expect(t.done, isFalse);
    });
  });
}
