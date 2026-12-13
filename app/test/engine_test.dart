import 'package:flutter_test/flutter_test.dart';
import 'package:selara/data/catalog.dart';
import 'package:selara/engine.dart';
import 'package:selara/format.dart';
import 'package:selara/models.dart';

void main() {
  group('catalog', () {
    test('starter pack has at least 60 dishes, all ingredients known', () {
      expect(dishes.length, greaterThanOrEqualTo(60));
      for (final d in dishes) {
        for (final id in d.ingredients.keys) {
          expect(ingredients.containsKey(id), isTrue,
              reason: '${d.id} uses unknown ingredient $id');
        }
      }
    });
  });

  group('plan engine', () {
    test('default setup fits Rp500.000 budget', () {
      final s = Setup();
      final r = generatePlan(s, seed: 1);
      expect(r.slots.length, s.slots);
      expect(r.totalEstimate, lessThanOrEqualTo(s.budget));
      expect(r.overBudget, isFalse);
    });

    test('tight budget still fits when possible', () {
      final s = Setup(budget: 300000);
      final r = generatePlan(s, seed: 3);
      expect(r.totalEstimate, lessThanOrEqualTo(s.budget));
    });

    test('impossible budget reports overBudget honestly', () {
      final s = Setup(budget: 50000);
      final r = generatePlan(s, seed: 1);
      expect(r.overBudget, isTrue);
      expect(r.slots, isNotEmpty);
    });

    test('deterministic: same seed, same week', () {
      final s = Setup();
      final a = generatePlan(s, seed: 7).slots.map((x) => x.dishId).join(',');
      final b = generatePlan(s, seed: 7).slots.map((x) => x.dishId).join(',');
      expect(a, b);
    });

    test('reshuffle changes the week', () {
      final s = Setup();
      final a = generatePlan(s, seed: 1).slots.map((x) => x.dishId).join(',');
      final b = generatePlan(s, seed: 2).slots.map((x) => x.dishId).join(',');
      expect(a, isNot(b));
    });

    test('avoidances are respected', () {
      final s = Setup(avoid: {'spicy', 'seafood'});
      final r = generatePlan(s, seed: 5);
      for (final slot in r.slots) {
        final d = dishById[slot.dishId]!;
        expect(d.tags.intersection({'spicy', 'seafood'}), isEmpty,
            reason: d.name);
      }
    });

    test('vegetarian diet only picks vegetarian dishes', () {
      final s = Setup(diet: 'vegetarian', budget: 600000);
      final r = generatePlan(s, seed: 2);
      for (final slot in r.slots) {
        expect(dishById[slot.dishId]!.tags, contains('vegetarian'));
      }
    });

    test('meal prep repeats the same dish per meal', () {
      final s = Setup(mealPrep: true);
      final r = generatePlan(s, seed: 1);
      final lunches =
          r.slots.where((x) => x.meal == MealType.lunch).map((x) => x.dishId);
      expect(lunches.toSet().length, 1);
    });
  });

  group('swap', () {
    test('alternatives exclude current and recalculation is exact', () {
      final s = Setup();
      final r = generatePlan(s, seed: 1);
      final slot = r.slots.first;
      final alts = swapAlternatives(slot, s, r.slots);
      expect(alts, isNotEmpty);
      expect(alts.map((d) => d.id), isNot(contains(slot.dishId)));
      final before = planTotal(r.slots, s);
      final oldCost = slotCost(dishById[slot.dishId]!, s);
      slot.dishId = alts.first.id;
      final after = planTotal(r.slots, s);
      expect(after - before, closeTo(slotCost(alts.first, s) - oldCost, 0.001));
    });
  });

  group('grocery list', () {
    test('pantry excluded, duplicates merged, total matches plan', () {
      final s = Setup();
      final r = generatePlan(s, seed: 1);
      final items = groceryList(r.slots, s);
      final ids = items.map((i) => i.ingredient.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'no duplicates');
      for (final p in s.pantry) {
        expect(ids, isNot(contains(p)), reason: 'pantry $p excluded');
      }
      final groceryTotal = items.fold(0.0, (a, i) => a + i.estPrice);
      expect(groceryTotal, closeTo(r.totalEstimate, 1));
    });

    test('grouped by aisle order', () {
      final s = Setup();
      final items = groceryList(generatePlan(s, seed: 4).slots, s);
      final order = items.map((i) => i.ingredient.aisle.index).toList();
      final sorted = [...order]..sort();
      expect(order, sorted);
    });
  });

  group('serving scaling', () {
    test('quantities and price scale linearly', () {
      final s = Setup();
      final d = dishById['soto-ayam']!;
      final two = scaledIngredients(d, s, 2);
      final four = scaledIngredients(d, s, 4);
      for (var i = 0; i < two.length; i++) {
        expect(four[i].qty, closeTo(two[i].qty * 2, 0.001));
        expect(four[i].estPrice, closeTo(two[i].estPrice * 2, 0.001));
      }
    });
  });

  group('estimate vs actual + QRIS parse', () {
    test('diff sign: positive means paid less', () {
      final r = CheckoutRecord(
          at: DateTime(2026, 12, 13),
          estimate: 412000,
          actual: 398500,
          store: 'Superindo');
      expect(r.diff, 13500);
    });

    test('parses amount and merchant from EMV payload', () {
      // tag54 amount 398500.00, tag59 merchant SUPERINDO
      final payload = '0002010102125409398500.005909SUPERINDO6304ABCD';
      final parsed = parseQrisPayload(payload);
      expect(parsed.amount, 398500);
      expect(parsed.merchant, 'SUPERINDO');
    });

    test('garbage payload returns nulls, never throws', () {
      final parsed = parseQrisPayload('not a qris');
      expect(parsed.amount, isNull);
    });
  });

  group('format', () {
    test('IDR grouping Indonesian style', () {
      expect(money(412000, 'IDR'), 'Rp412.000');
      expect(moneyShort(1500000, 'IDR'), 'Rp1,5jt');
      expect(moneyShort(68000, 'IDR'), 'Rp68rb');
    });
  });
}
