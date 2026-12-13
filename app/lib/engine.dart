/// Selara plan engine. Deterministic and testable: same setup + same seed
/// gives the same week. No fake AI claims; it is a budget-fitting picker
/// with variety rules, and it says so.
library;

import 'dart:math';

import 'data/catalog.dart';
import 'models.dart';

/// Estimated cost of one serving, IDR, pantry items excluded.
double dishCostPerServing(Dish d, Setup s) {
  var total = 0.0;
  d.ingredients.forEach((id, qty) {
    if (s.pantry.contains(id)) return;
    final ing = ingredients[id];
    if (ing != null) total += qty * ing.pricePerUnit;
  });
  for (final c in d.customIngredients) {
    total += c.qty * c.estPrice;
  }
  return total * storeFactor(s.store);
}

double slotCost(Dish d, Setup s) => dishCostPerServing(d, s) * s.portions;

bool dishAllowed(Dish d, Setup s) {
  if (d.tags.intersection(s.avoid).isNotEmpty) return false;
  // Cookware: dish must be cookable with owned equipment. Empty set means
  // the user skipped the step, so no filtering. Rice cooker also covers
  // steaming/boiling basics via kompor fallback dishes only.
  if (s.equipment.isNotEmpty && !d.equipment.every(s.equipment.contains)) {
    return false;
  }
  switch (s.diet) {
    case 'vegetarian':
      if (!d.tags.contains('vegetarian')) return false;
    case 'vegan':
      if (!d.tags.contains('vegan')) return false;
    case 'highProtein':
      if (d.proteinG < 25) return false;
  }
  return true;
}

List<Dish> candidatesFor(MealType meal, Setup s) {
  final list = allDishes
      .where((d) => d.meals.contains(meal) && dishAllowed(d, s))
      .toList();
  // Never leave a slot empty: if filters kill everything, fall back to the
  // full meal list so the user still gets a plan they can adjust.
  if (list.isEmpty) {
    return allDishes.where((d) => d.meals.contains(meal)).toList();
  }
  return list;
}

class PlanResult {
  final List<PlanSlot> slots;
  final double totalEstimate;
  final bool overBudget;
  PlanResult(this.slots, this.totalEstimate, this.overBudget);
  double saved(double budget) => budget - totalEstimate;
}

/// Build a week that fits the budget when that is possible.
PlanResult generatePlan(Setup s, {int seed = 1}) {
  final rng = Random(seed);
  final days = s.cookingDays.toList()..sort();
  final meals = MealType.values.where(s.meals.contains).toList();
  final slotCount = days.length * meals.length;
  if (slotCount == 0) return PlanResult([], 0, false);
  final targetPerSlot = s.budget / slotCount;

  final slots = <PlanSlot>[];
  final usedCount = <String, int>{};
  final lastDayUsed = <String, int>{};

  for (final day in days) {
    for (final meal in meals) {
      final cands = candidatesFor(meal, s);
      Dish pick;
      if (s.mealPrep && slots.isNotEmpty) {
        // Meal prep: repeat the same dish for the same meal across days.
        final prevList = slots.where((x) => x.meal == meal).toList();
        final prev = prevList.isEmpty ? null : prevList.first;
        pick = prev != null
            ? dishById[prev.dishId]!
            : _pick(cands, s, targetPerSlot, usedCount, lastDayUsed, day, rng);
      } else {
        pick = _pick(cands, s, targetPerSlot, usedCount, lastDayUsed, day, rng);
      }
      slots.add(PlanSlot(day, meal, pick.id));
      usedCount[pick.id] = (usedCount[pick.id] ?? 0) + 1;
      lastDayUsed[pick.id] = day;
    }
  }

  var total = slots.fold(0.0, (a, x) => a + slotCost(dishById[x.dishId]!, s));

  // Over budget: downgrade the most expensive slots to cheaper allowed
  // alternatives until it fits or nothing cheaper exists.
  var guard = 0;
  while (total > s.budget && guard++ < 200) {
    var bestGain = 0.0;
    PlanSlot? bestSlot;
    Dish? bestDish;
    for (final slot in slots) {
      final cur = slotCost(dishById[slot.dishId]!, s);
      for (final alt in candidatesFor(slot.meal, s)) {
        if (alt.id == slot.dishId) continue;
        final gain = cur - slotCost(alt, s);
        if (gain > bestGain) {
          bestGain = gain;
          bestSlot = slot;
          bestDish = alt;
        }
      }
    }
    if (bestSlot == null || bestDish == null) break;
    total -= bestGain;
    bestSlot.dishId = bestDish.id;
  }

  // Well under budget: upgrade a few slots toward the target so the week
  // feels generous, not austere. Never cross the budget.
  guard = 0;
  while (total < s.budget * 0.82 && guard++ < 60) {
    var bestFit = double.infinity;
    PlanSlot? bestSlot;
    Dish? bestDish;
    var bestDelta = 0.0;
    for (final slot in slots) {
      final cur = slotCost(dishById[slot.dishId]!, s);
      for (final alt in candidatesFor(slot.meal, s)) {
        if (alt.id == slot.dishId) continue;
        final delta = slotCost(alt, s) - cur;
        if (delta <= 0 || total + delta > s.budget) continue;
        var fit = (s.budget - (total + delta)).abs();
        if (s.calorieTarget > 0 && s.meals.isNotEmpty) {
          final kcalTarget = s.calorieTarget / s.meals.length;
          fit += ((alt.kcal - kcalTarget).abs() -
                  (dishById[slot.dishId]!.kcal - kcalTarget).abs()) /
              kcalTarget *
              targetPerSlot *
              1.4;
        }
        if (fit < bestFit) {
          bestFit = fit;
          bestSlot = slot;
          bestDish = alt;
          bestDelta = delta;
        }
      }
    }
    if (bestSlot == null || bestDish == null) break;
    total += bestDelta;
    bestSlot.dishId = bestDish.id;
  }

  return PlanResult(slots, total, total > s.budget);
}

Dish _pick(List<Dish> cands, Setup s, double target, Map<String, int> usedCount,
    Map<String, int> lastDayUsed, int day, Random rng) {
  Dish? best;
  var bestScore = double.infinity;
  for (final d in cands) {
    final cost = slotCost(d, s);
    var score = (cost - target).abs();
    // Variety: penalise repeats, hard-penalise same dish yesterday.
    score += (usedCount[d.id] ?? 0) * target * 0.9;
    if (lastDayUsed[d.id] == day - 1) score += target * 2;
    // Vibe bonus.
    if (d.tags.intersection(s.vibes).isNotEmpty) score -= target * 0.12;
    // Calorie target: nudge toward target/meals-per-day per slot. Soft
    // scoring only; budget fit stays primary. Macros are estimates.
    if (s.calorieTarget > 0 && s.meals.isNotEmpty) {
      final kcalTarget = s.calorieTarget / s.meals.length;
      score += (d.kcal - kcalTarget).abs() / kcalTarget * target * 1.4;
    }
    // Deterministic jitter so reshuffle actually changes the week.
    score += rng.nextDouble() * target * 0.55;
    if (score < bestScore) {
      bestScore = score;
      best = d;
    }
  }
  return best!;
}

/// Alternatives for a swap, closest cost first, current dish excluded.
List<Dish> swapAlternatives(PlanSlot slot, Setup s, List<PlanSlot> plan) {
  final cur = slotCost(dishById[slot.dishId]!, s);
  final inPlan = plan.map((x) => x.dishId).toSet();
  final list =
      candidatesFor(slot.meal, s).where((d) => d.id != slot.dishId).toList()
        ..sort((a, b) {
          final da = (slotCost(a, s) - cur).abs() +
              (inPlan.contains(a.id) ? cur * 0.5 : 0);
          final db = (slotCost(b, s) - cur).abs() +
              (inPlan.contains(b.id) ? cur * 0.5 : 0);
          return da.compareTo(db);
        });
  return list;
}

double planTotal(List<PlanSlot> plan, Setup s) => plan.fold(
    0.0,
    (a, x) =>
        a +
        (dishById[x.dishId] == null ? 0 : slotCost(dishById[x.dishId]!, s)));

/// Average estimated kcal per person per cooking day in the plan.
double avgKcalPerDay(List<PlanSlot> plan, Setup s) {
  if (plan.isEmpty || s.cookingDays.isEmpty) return 0;
  final total = plan.fold(0.0, (a, x) => a + (dishById[x.dishId]?.kcal ?? 0));
  return total / s.cookingDays.length;
}

/// Combined grocery list: duplicates merged, pantry excluded, grouped later
/// by aisle in the UI. Quantities scaled to portions.
List<GroceryItem> groceryList(List<PlanSlot> plan, Setup s,
    {List<CustomGrocery> custom = const [],
    Map<String, double> qtyOverrides = const {},
    Set<String> removed = const {},
    Set<String> have = const {}}) {
  final qty = <String, double>{};
  final customQty = <String, CustomIngredient>{};
  final customTotals = <String, double>{};
  for (final slot in plan) {
    final d = dishById[slot.dishId];
    if (d == null) continue;
    d.ingredients.forEach((id, perServing) {
      if (s.pantry.contains(id)) return;
      qty[id] = (qty[id] ?? 0) + perServing * s.portions;
    });
    for (final c in d.customIngredients) {
      final key = 'custom:${c.name.toLowerCase()}';
      customQty[key] = c;
      customTotals[key] = (customTotals[key] ?? 0) + c.qty * s.portions;
    }
  }
  final items = qty.entries.where((e) => !removed.contains(e.key)).map((e) {
    final ing = ingredients[e.key]!;
    final q = qtyOverrides[e.key] ?? e.value;
    return GroceryItem(ing, q, q * ing.pricePerUnit * storeFactor(s.store),
        have: have.contains(e.key));
  }).toList();
  for (final e in customTotals.entries) {
    if (removed.contains(e.key)) continue;
    final c = customQty[e.key]!;
    final q = qtyOverrides[e.key] ?? e.value;
    items.add(GroceryItem(
        Ingredient(e.key, c.name, c.name, c.unit, c.estPrice, Aisle.other),
        q,
        q * c.estPrice * storeFactor(s.store),
        have: have.contains(e.key),
        isCustom: true));
  }
  for (final c in custom) {
    if (removed.contains(c.id)) continue;
    items.add(GroceryItem(
        Ingredient(c.id, c.name, c.name, c.unit,
            c.qty == 0 ? 0 : c.estPrice / c.qty, Aisle.other),
        qtyOverrides[c.id] ?? c.qty,
        (qtyOverrides[c.id] ?? c.qty) * (c.qty == 0 ? 0 : c.estPrice / c.qty),
        have: c.have || have.contains(c.id),
        isCustom: true));
  }
  items.sort((a, b) {
    final byAisle =
        a.ingredient.aisle.index.compareTo(b.ingredient.aisle.index);
    return byAisle != 0
        ? byAisle
        : a.ingredient.nameId.compareTo(b.ingredient.nameId);
  });
  return items;
}

/// Scaled ingredient lines for a dish detail at [servings].
List<({Ingredient ing, double qty, double estPrice, bool inPantry})>
    scaledIngredients(Dish d, Setup s, int servings) {
  final lines = d.ingredients.entries.map((e) {
    final ing = ingredients[e.key];
    if (ing == null) {
      return (
        ing: Ingredient(e.key, e.key, e.key, 'pcs', 0, Aisle.other),
        qty: e.value * servings,
        estPrice: 0.0,
        inPantry: false
      );
    }
    final q = e.value * servings;
    return (
      ing: ing,
      qty: q,
      estPrice: q * ing.pricePerUnit * storeFactor(s.store),
      inPantry: s.pantry.contains(e.key),
    );
  }).toList();
  for (final c in d.customIngredients) {
    final q = c.qty * servings;
    lines.add((
      ing: Ingredient(
          'custom:${c.name}', c.name, c.name, c.unit, c.estPrice, Aisle.other),
      qty: q,
      estPrice: q * c.estPrice * storeFactor(s.store),
      inPantry: false,
    ));
  }
  lines.sort((a, b) => b.estPrice.compareTo(a.estPrice));
  return lines;
}

/// Budget verdict in plain words, from cost per serving.
enum BudgetVerdict { tight, comfortable, generous }

BudgetVerdict verdictFor(Setup s) {
  if (s.servingsPerWeek == 0) return BudgetVerdict.comfortable;
  final perServing = s.budget / s.servingsPerWeek;
  if (perServing < 9000) return BudgetVerdict.tight;
  if (perServing > 22000) return BudgetVerdict.generous;
  return BudgetVerdict.comfortable;
}

/// Parse a QRIS / EMVCo payload pasted by the user. Returns amount (tag 54)
/// and merchant name (tag 59) when present. Phase 1 has no camera scan;
/// this is paste-to-record, labelled honestly in the UI.
({double? amount, String? merchant}) parseQrisPayload(String payload) {
  final tags = <String, String>{};
  var i = 0;
  final s = payload.trim();
  while (i + 4 <= s.length) {
    final tag = s.substring(i, i + 2);
    final len = int.tryParse(s.substring(i + 2, i + 4));
    if (len == null || i + 4 + len > s.length) break;
    tags[tag] = s.substring(i + 4, i + 4 + len);
    i += 4 + len;
  }
  return (
    amount: tags['54'] != null ? double.tryParse(tags['54']!) : null,
    merchant: tags['59'],
  );
}
