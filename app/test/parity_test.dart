import 'package:flutter_test/flutter_test.dart';
import 'package:selara/data/catalog.dart';
import 'package:selara/engine.dart';
import 'package:selara/models.dart';
import 'package:selara/parity.dart';
import 'package:selara/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => registerCustomDishes(const []));

  group('equipment filtering', () {
    test('dish equipment derives from method', () {
      expect(dishById['pepes-ikan']!.equipment, contains('kukusan'));
      expect(
          dishById['ayam-rica']!.equipment, containsAll(['kompor', 'wajan']));
    });
    test('plan only uses owned cookware', () {
      final s = Setup(equipment: {'kompor'});
      final r = generatePlan(s, seed: 2);
      for (final slot in r.slots) {
        expect(dishById[slot.dishId]!.equipment.every(s.equipment.contains),
            isTrue,
            reason: slot.dishId);
      }
    });
    test('empty equipment means no filter (skipped step)', () {
      final s = Setup(equipment: {});
      expect(
          candidatesFor(MealType.dinner, s).length,
          greaterThan(
              candidatesFor(MealType.dinner, Setup(equipment: {'kompor'}))
                  .length));
    });
  });

  group('calorie scoring', () {
    test('low target pulls average kcal down vs high target', () {
      final low = Setup(calorieTarget: 900, budget: 900000);
      final high = Setup(calorieTarget: 1300, budget: 900000);
      final lowAvg = avgKcalPerDay(generatePlan(low, seed: 3).slots, low);
      final highAvg = avgKcalPerDay(generatePlan(high, seed: 3).slots, high);
      expect(lowAvg, lessThan(highAvg));
    });
    test('avgKcalPerDay math', () {
      final s = Setup(cookingDays: {0, 1});
      final plan = [
        PlanSlot(0, MealType.lunch, 'soto-ayam'),
        PlanSlot(1, MealType.lunch, 'soto-ayam'),
      ];
      expect(avgKcalPerDay(plan, s), dishById['soto-ayam']!.kcal.toDouble());
    });
  });

  group('favorites and collections persistence logic', () {
    test('state round-trips through shared_preferences JSON', () async {
      SharedPreferences.setMockInitialValues({});
      final st = AppState();
      st.toggleFavorite('rendang');
      st.collections.add(Collection('Favorit anak', {'soto-ayam'}));
      st.dishNotes['rendang'] = DishNote(rating: 5, note: 'mantap');
      st.addCustomDish(const ImportedRecipe(
              'Ayam uji', ['ayam 1 ekor'], ['Masak sampai matang.'])
          .toDish(id: 'custom-ayam-uji'));
      await st.save();
      final st2 = AppState();
      await st2.load();
      expect(st2.favorites, contains('rendang'));
      expect(st2.collections.single.dishIds, contains('soto-ayam'));
      expect(st2.dishNotes['rendang']!.rating, 5);
      expect(st2.customDishes.single.name, 'Ayam uji');
      expect(dishById['custom-ayam-uji'], isNotNull);
    });
  });

  group('import parsing', () {
    test('JSON-LD recipe extraction', () {
      const html = '''
<html><head><title>Resep Uji | Blog</title>
<script type="application/ld+json">
{"@context":"https://schema.org","@type":"Recipe","name":"Ayam Uji",
 "totalTime":"PT45M",
 "recipeIngredient":["1 ekor ayam","2 siung bawang"],
 "recipeInstructions":[{"@type":"HowToStep","text":"Tumis bumbu."},
                       {"@type":"HowToStep","text":"Masukkan ayam, masak."}]}
</script></head><body>hi</body></html>''';
      final r = parseRecipeHtml(html, sourceUrl: 'https://example.com/r');
      expect(r, isNotNull);
      expect(r!.name, 'Ayam Uji');
      expect(r.ingredientLines.length, 2);
      expect(r.steps.length, 2);
      expect(r.minutes, 45);
    });
    test('pasted text with headings', () {
      final r = parseRecipeText('''
Tempe Uji
Bahan:
- tempe 1 papan
- kecap 3 sdm
Langkah:
1. Potong tempe kotak kecil.
2. Goreng lalu beri kecap.
''');
      expect(r!.name, 'Tempe Uji');
      expect(r.ingredientLines.length, 2);
      expect(r.steps.length, 2);
    });
    test('non-recipe page fails honestly', () {
      expect(
          parseRecipeHtml(
              '<html><title>Berita</title><body>halo</body></html>'),
          isNull);
      expect(parseRecipeText('halo dunia'), isNull);
    });
    test('imported dish joins plan candidates', () {
      registerCustomDishes([
        const ImportedRecipe('Lauk Uji', ['bahan uji'], ['Masak.'])
            .toDish(id: 'custom-lauk-uji')
      ]);
      expect(
          candidatesFor(MealType.dinner, Setup(equipment: {}))
              .any((d) => d.id == 'custom-lauk-uji'),
          isTrue);
    });
  });

  group('grocery custom items', () {
    test('custom, override, removed, have affect list and total', () {
      final s = Setup();
      final plan = [PlanSlot(0, MealType.dinner, 'soto-ayam')];
      final base = groceryList(plan, s);
      final withCustom = groceryList(plan, s, custom: [
        CustomGrocery(id: 'g1', name: 'Kopi', qty: 2, estPrice: 30000),
      ]);
      expect(withCustom.length, base.length + 1);
      final removed = groceryList(plan, s, removed: {base.first.ingredient.id});
      expect(removed.length, base.length - 1);
      final have = groceryList(plan, s, have: {base.first.ingredient.id});
      expect(
          have
              .firstWhere((i) => i.ingredient.id == base.first.ingredient.id)
              .have,
          isTrue);
      final overridden =
          groceryList(plan, s, qtyOverrides: {base.first.ingredient.id: 999});
      expect(
          overridden
              .firstWhere((i) => i.ingredient.id == base.first.ingredient.id)
              .qty,
          999);
    });
  });

  group('share export/import round-trip', () {
    test('setup, plan, custom dishes survive', () {
      final setup =
          Setup(store: 'Indomaret', budget: 650000, calorieTarget: 1900);
      final plan = [PlanSlot(2, MealType.dinner, 'rendang', cooked: true)];
      final custom = [
        const ImportedRecipe('Lauk Rumah', ['bahan'], ['Masak.'])
            .toDish(id: 'custom-lauk-rumah')
      ];
      final code =
          exportShareCode(setup: setup, plan: plan, customDishes: custom);
      expect(code, startsWith('SELARA1:'));
      final back = importShareCode(code);
      expect(back, isNotNull);
      expect(back!.setup.store, 'Indomaret');
      expect(back.setup.calorieTarget, 1900);
      expect(back.plan.single.dishId, 'rendang');
      expect(back.plan.single.cooked, isTrue);
      expect(back.customDishes.single.name, 'Lauk Rumah');
    });
    test('bad code rejected', () {
      expect(importShareCode('hello'), isNull);
      expect(importShareCode('SELARA1:not-base64!!'), isNull);
    });
  });

  group('recipe filters', () {
    test('cookware, time, favorites filters', () {
      final steamed = filterDishes(allDishes, cookware: 'kukusan');
      expect(steamed.every((d) => d.equipment.contains('kukusan')), isTrue);
      expect(steamed, isNotEmpty);
      final fast = filterDishes(allDishes, maxMinutes: 15);
      expect(fast.every((d) => d.minutes <= 15), isTrue);
      final favs =
          filterDishes(allDishes, favoritesOnly: true, favorites: {'rendang'});
      expect(favs.map((d) => d.id), ['rendang']);
    });
  });
}
