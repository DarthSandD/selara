import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/catalog.dart';
import 'engine.dart';
import 'l10n.dart';
import 'models.dart';

/// Local-first app state. Everything lives on the phone in
/// shared_preferences as JSON; no account, no server, Phase 1.
class AppState extends ChangeNotifier {
  Setup setup = Setup();
  List<PlanSlot> plan = [];
  Set<String> checkedItems = {};
  List<CheckoutRecord> history = [];
  String lang = 'id';
  String currency = 'IDR';
  ThemeMode themeMode = ThemeMode.system;
  bool onboarded = false;
  bool introSeen = false;
  int seed = 1;
  bool loaded = false;
  // Phase 1.5 parity state, all local-first.
  Set<String> favorites = {};
  List<Collection> collections = [];
  List<Dish> customDishes = [];
  Map<String, DishNote> dishNotes = {};
  List<CustomGrocery> customGroceries = [];
  Map<String, double> groceryQtyOverrides = {};
  Set<String> groceryRemoved = {};
  Set<String> groceryHave = {};
  bool reminderShopping = false;
  bool reminderCooking = false;
  String reminderTime = '17:00';
  String? fridgePhotoPath;

  Str get str => Str(lang);
  double get totalEstimate => plan.isEmpty ? 0 : planTotal(plan, setup);
  bool get overBudget => totalEstimate > setup.budget;

  /// First run only: returning (onboarded) users skip the intro even if
  /// the flag predates this feature.
  bool get showIntro => loaded && !introSeen && !onboarded;

  void markIntroSeen() => update(() => introSeen = true);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('selara_state_v1');
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        setup = Setup.fromJson(j['setup'] as Map<String, dynamic>);
        plan = ((j['plan'] as List?) ?? [])
            .map((e) => PlanSlot.fromJson(e as Map<String, dynamic>))
            .toList();
        checkedItems =
            ((j['checked'] as List?) ?? []).map((e) => e as String).toSet();
        history = ((j['history'] as List?) ?? [])
            .map((e) => CheckoutRecord.fromJson(e as Map<String, dynamic>))
            .toList();
        lang = j['lang'] as String? ?? 'id';
        currency = j['currency'] as String? ?? 'IDR';
        themeMode = ThemeMode.values.firstWhere(
            (t) => t.name == (j['theme'] as String? ?? 'system'),
            orElse: () => ThemeMode.system);
        onboarded = j['onboarded'] as bool? ?? false;
        introSeen = j['introSeen'] as bool? ?? false;
        seed = j['seed'] as int? ?? 1;
        favorites =
            ((j['favorites'] as List?) ?? []).map((e) => e as String).toSet();
        collections = ((j['collections'] as List?) ?? [])
            .map((e) => Collection.fromJson(e as Map<String, dynamic>))
            .toList();
        customDishes = ((j['customDishes'] as List?) ?? [])
            .map((e) => Dish.fromJson(e as Map<String, dynamic>))
            .toList();
        dishNotes = ((j['dishNotes'] as Map?) ?? {}).map((k, v) => MapEntry(
            k as String, DishNote.fromJson(v as Map<String, dynamic>)));
        customGroceries = ((j['customGroceries'] as List?) ?? [])
            .map((e) => CustomGrocery.fromJson(e as Map<String, dynamic>))
            .toList();
        groceryQtyOverrides = ((j['groceryQtyOverrides'] as Map?) ?? {})
            .map((k, v) => MapEntry(k as String, (v as num).toDouble()));
        groceryRemoved = ((j['groceryRemoved'] as List?) ?? [])
            .map((e) => e as String)
            .toSet();
        groceryHave =
            ((j['groceryHave'] as List?) ?? []).map((e) => e as String).toSet();
        reminderShopping = j['reminderShopping'] as bool? ?? false;
        reminderCooking = j['reminderCooking'] as bool? ?? false;
        reminderTime = j['reminderTime'] as String? ?? '17:00';
        fridgePhotoPath = j['fridgePhotoPath'] as String?;
      } catch (_) {
        // Corrupt state falls back to defaults; never crash on launch.
      }
    }
    registerCustomDishes(customDishes);
    loaded = true;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'selara_state_v1',
      jsonEncode({
        'setup': setup.toJson(),
        'plan': plan.map((s) => s.toJson()).toList(),
        'checked': checkedItems.toList(),
        'history': history.map((h) => h.toJson()).toList(),
        'lang': lang,
        'currency': currency,
        'theme': themeMode.name,
        'onboarded': onboarded,
        'introSeen': introSeen,
        'seed': seed,
        'favorites': favorites.toList(),
        'collections': collections.map((c) => c.toJson()).toList(),
        'customDishes': customDishes.map((d) => d.toJson()).toList(),
        'dishNotes': dishNotes.map((k, v) => MapEntry(k, v.toJson())),
        'customGroceries': customGroceries.map((c) => c.toJson()).toList(),
        'groceryQtyOverrides': groceryQtyOverrides,
        'groceryRemoved': groceryRemoved.toList(),
        'groceryHave': groceryHave.toList(),
        'reminderShopping': reminderShopping,
        'reminderCooking': reminderCooking,
        'reminderTime': reminderTime,
        'fridgePhotoPath': fridgePhotoPath,
      }),
    );
  }

  void update(VoidCallback fn) {
    fn();
    notifyListeners();
    save();
  }

  void buildWeek({bool reshuffle = false}) {
    if (reshuffle) seed++;
    groceryQtyOverrides = {};
    groceryRemoved = {};
    groceryHave = {};
    final result = generatePlan(setup, seed: seed);
    plan = result.slots;
    checkedItems = {};
    onboarded = true;
    notifyListeners();
    save();
  }

  void swapSlot(PlanSlot slot, String newDishId) {
    update(() => slot.dishId = newDishId);
  }

  void toggleFavorite(String dishId) => update(() {
        favorites.contains(dishId)
            ? favorites.remove(dishId)
            : favorites.add(dishId);
      });

  void addCustomDish(Dish dish) => update(() {
        customDishes.removeWhere((d) => d.id == dish.id);
        customDishes.add(dish);
        registerCustomDishes(customDishes);
      });

  void recordCheckout(double actual, {String? merchant}) {
    update(() {
      history.insert(
        0,
        CheckoutRecord(
          at: DateTime.now(),
          estimate: totalEstimate,
          actual: actual,
          store: setup.store,
          merchant: merchant,
        ),
      );
    });
  }
}
