/// Selara core models. Pure Dart, no Flutter imports, so the plan engine
/// and its tests stay fast and deterministic.
library;

enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeX on MealType {
  String get id => name;
  static MealType fromId(String s) => MealType.values
      .firstWhere((m) => m.name == s, orElse: () => MealType.dinner);
}

enum Aisle { produce, protein, dairyEgg, dryGoods, spices, frozen, other }

class Ingredient {
  final String id;
  final String nameId;
  final String nameEn;
  final String unit; // g, pcs, ml, ikat, papan...
  final double pricePerUnit; // IDR estimate per unit
  final Aisle aisle;
  const Ingredient(this.id, this.nameId, this.nameEn, this.unit,
      this.pricePerUnit, this.aisle);
  String name(String lang) => lang == 'en' ? nameEn : nameId;
}

/// Cookware ids used across onboarding, filtering, and dish declarations.
const List<String> cookwareIds = [
  'kompor',
  'wajan',
  'kukusan',
  'riceCooker',
  'oven',
  'airFryer',
  'microwave',
  'slowCooker',
];

/// Equipment a cooking method needs. Catalog dishes derive equipment from
/// method; custom/imported dishes may declare their own set.
Set<String> equipmentForMethod(String method) => switch (method) {
      'goreng' || 'tumis' => {'kompor', 'wajan'},
      'kukus' => {'kompor', 'kukusan'},
      'bakar' => {'kompor', 'wajan'},
      'oven' => {'oven'},
      'airfryer' => {'airFryer'},
      'microwave' => {'microwave'},
      'slowcook' => {'slowCooker'},
      _ => {'kompor'}, // rebus, sup, santan
    };

class CustomIngredient {
  final String name;
  final double qty; // per serving
  final String unit;
  final double estPrice; // IDR per unit, estimate
  const CustomIngredient(this.name, this.qty, this.unit, this.estPrice);
  Map<String, dynamic> toJson() =>
      {'name': name, 'qty': qty, 'unit': unit, 'price': estPrice};
  factory CustomIngredient.fromJson(Map<String, dynamic> j) => CustomIngredient(
      j['name'] as String? ?? '',
      (j['qty'] as num?)?.toDouble() ?? 1,
      j['unit'] as String? ?? 'pcs',
      (j['price'] as num?)?.toDouble() ?? 0);
}

class Dish {
  final String id;
  final String name;
  final Set<MealType> meals;
  final int minutes;
  final int kcal;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final Set<String> tags; // spicy, seafood, beef, coconut, fried, dairy,
  // nuts, egg, soy, vegetarian, vegan, quick, comfort, mealprep
  final String method; // goreng, tumis, rebus, kukus, bakar, santan, sup
  final Map<String, double> ingredients; // ingredientId -> qty per serving
  final int hueSeed;
  final Set<String> equipmentOverride;
  final List<CustomIngredient> customIngredients;
  final List<String> customSteps;
  final bool isCustom;
  final String? sourceUrl;
  Set<String> get equipment => equipmentOverride.isNotEmpty
      ? equipmentOverride
      : equipmentForMethod(method);
  const Dish({
    required this.id,
    required this.name,
    required this.meals,
    required this.minutes,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.tags,
    required this.method,
    required this.ingredients,
    required this.hueSeed,
    this.equipmentOverride = const {},
    this.customIngredients = const [],
    this.customSteps = const [],
    this.isCustom = false,
    this.sourceUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'meals': meals.map((m) => m.name).toList(),
        'minutes': minutes,
        'kcal': kcal,
        'proteinG': proteinG,
        'carbsG': carbsG,
        'fatG': fatG,
        'tags': tags.toList(),
        'method': method,
        'ingredients': ingredients,
        'equipment': equipmentOverride.toList(),
        'customIngredients': customIngredients.map((c) => c.toJson()).toList(),
        'customSteps': customSteps,
        'sourceUrl': sourceUrl,
      };

  factory Dish.fromJson(Map<String, dynamic> j) => Dish(
        id: j['id'] as String,
        name: j['name'] as String? ?? 'Resep',
        meals: ((j['meals'] as List?) ?? ['dinner'])
            .map((e) => MealTypeX.fromId(e as String))
            .toSet(),
        minutes: j['minutes'] as int? ?? 30,
        kcal: j['kcal'] as int? ?? 500,
        proteinG: j['proteinG'] as int? ?? 20,
        carbsG: j['carbsG'] as int? ?? 50,
        fatG: j['fatG'] as int? ?? 18,
        tags: ((j['tags'] as List?) ?? []).map((e) => e as String).toSet(),
        method: j['method'] as String? ?? 'tumis',
        ingredients: ((j['ingredients'] as Map?) ?? {})
            .map((k, v) => MapEntry(k as String, (v as num).toDouble())),
        hueSeed: (j['id'] as String).hashCode.abs() % 7,
        equipmentOverride:
            ((j['equipment'] as List?) ?? []).map((e) => e as String).toSet(),
        customIngredients: ((j['customIngredients'] as List?) ?? [])
            .map((e) => CustomIngredient.fromJson(e as Map<String, dynamic>))
            .toList(),
        customSteps: ((j['customSteps'] as List?) ?? [])
            .map((e) => e as String)
            .toList(),
        isCustom: true,
        sourceUrl: j['sourceUrl'] as String?,
      );
}

/// Named cookbook/collection of dish ids.
class Collection {
  String name;
  Set<String> dishIds;
  Collection(this.name, [Set<String>? dishIds]) : dishIds = dishIds ?? {};
  Map<String, dynamic> toJson() => {'name': name, 'dishIds': dishIds.toList()};
  factory Collection.fromJson(Map<String, dynamic> j) => Collection(
      j['name'] as String? ?? '',
      ((j['dishIds'] as List?) ?? []).map((e) => e as String).toSet());
}

/// Cooked rating + note for a dish.
class DishNote {
  int rating; // 0 = unrated, 1..5
  String note;
  DishNote({this.rating = 0, this.note = ''});
  Map<String, dynamic> toJson() => {'rating': rating, 'note': note};
  factory DishNote.fromJson(Map<String, dynamic> j) => DishNote(
      rating: j['rating'] as int? ?? 0, note: j['note'] as String? ?? '');
}

/// User-added grocery item (not from the plan).
class CustomGrocery {
  String id;
  String name;
  double qty;
  String unit;
  double estPrice; // total estimate IDR
  bool have;
  CustomGrocery({
    required this.id,
    required this.name,
    this.qty = 1,
    this.unit = 'pcs',
    this.estPrice = 0,
    this.have = false,
  });
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'qty': qty,
        'unit': unit,
        'price': estPrice,
        'have': have,
      };
  factory CustomGrocery.fromJson(Map<String, dynamic> j) => CustomGrocery(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        qty: (j['qty'] as num?)?.toDouble() ?? 1,
        unit: j['unit'] as String? ?? 'pcs',
        estPrice: (j['price'] as num?)?.toDouble() ?? 0,
        have: j['have'] as bool? ?? false,
      );
}

class Setup {
  String store;
  int adults;
  int kids;
  int portions;
  Set<MealType> meals;
  Set<int> cookingDays; // 0=Senin .. 6=Minggu
  bool mealPrep;
  String diet; // none, vegetarian, vegan, highProtein, halal
  Set<String> vibes; // quick, comfort, mealprep, budget
  Set<String> avoid; // tags to exclude
  Set<String> pantry; // ingredient ids already at home
  double budget; // IDR per week
  Set<String> equipment; // cookware owned; empty = no filter
  int calorieTarget; // kcal per person per day, 0 = none
  Setup({
    this.store = 'Superindo',
    this.adults = 2,
    this.kids = 2,
    this.portions = 4,
    Set<MealType>? meals,
    Set<int>? cookingDays,
    this.mealPrep = false,
    this.diet = 'none',
    Set<String>? vibes,
    Set<String>? avoid,
    Set<String>? pantry,
    this.budget = 500000,
    Set<String>? equipment,
    this.calorieTarget = 0,
  })  : meals = meals ?? {MealType.lunch, MealType.dinner},
        cookingDays = cookingDays ?? {0, 1, 2, 3, 4, 5},
        vibes = vibes ?? {'quick', 'comfort'},
        avoid = avoid ?? {},
        pantry = pantry ?? {'beras', 'minyak', 'garam', 'gula'},
        equipment = equipment ?? {'kompor', 'wajan', 'kukusan', 'riceCooker'};

  int get people => adults + kids;
  int get slots => cookingDays.length * meals.length;
  int get servingsPerWeek => slots * portions;

  Map<String, dynamic> toJson() => {
        'store': store,
        'adults': adults,
        'kids': kids,
        'portions': portions,
        'meals': meals.map((m) => m.name).toList(),
        'days': cookingDays.toList(),
        'mealPrep': mealPrep,
        'diet': diet,
        'vibes': vibes.toList(),
        'avoid': avoid.toList(),
        'pantry': pantry.toList(),
        'budget': budget,
        'equipment': equipment.toList(),
        'calorieTarget': calorieTarget,
      };

  factory Setup.fromJson(Map<String, dynamic> j) => Setup(
        store: j['store'] as String? ?? 'Superindo',
        adults: j['adults'] as int? ?? 2,
        kids: j['kids'] as int? ?? 0,
        portions: j['portions'] as int? ?? 4,
        meals: ((j['meals'] as List?) ?? ['lunch', 'dinner'])
            .map((e) => MealTypeX.fromId(e as String))
            .toSet(),
        cookingDays: ((j['days'] as List?) ?? [0, 1, 2, 3, 4, 5])
            .map((e) => e as int)
            .toSet(),
        mealPrep: j['mealPrep'] as bool? ?? false,
        diet: j['diet'] as String? ?? 'none',
        vibes: ((j['vibes'] as List?) ?? []).map((e) => e as String).toSet(),
        avoid: ((j['avoid'] as List?) ?? []).map((e) => e as String).toSet(),
        pantry: ((j['pantry'] as List?) ?? []).map((e) => e as String).toSet(),
        budget: (j['budget'] as num?)?.toDouble() ?? 500000,
        equipment:
            ((j['equipment'] as List?) ?? []).map((e) => e as String).toSet(),
        calorieTarget: j['calorieTarget'] as int? ?? 0,
      );
}

/// One planned meal: a day, a meal type, a dish.
class PlanSlot {
  final int day; // 0=Senin
  final MealType meal;
  String dishId;
  bool cooked;
  PlanSlot(this.day, this.meal, this.dishId, {this.cooked = false});
  String get key => '$day-${meal.name}';
  Map<String, dynamic> toJson() =>
      {'day': day, 'meal': meal.name, 'dish': dishId, 'cooked': cooked};
  factory PlanSlot.fromJson(Map<String, dynamic> j) => PlanSlot(
        j['day'] as int,
        MealTypeX.fromId(j['meal'] as String),
        j['dish'] as String,
        cooked: j['cooked'] as bool? ?? false,
      );
}

class GroceryItem {
  final Ingredient ingredient;
  double qty;
  double estPrice; // IDR
  bool checked;
  bool have; // already at home: shown, excluded from total
  final bool isCustom;
  GroceryItem(this.ingredient, this.qty, this.estPrice,
      {this.checked = false, this.have = false, this.isCustom = false});
}

class CheckoutRecord {
  final DateTime at;
  final double estimate;
  final double actual;
  final String store;
  final String? merchant;
  CheckoutRecord({
    required this.at,
    required this.estimate,
    required this.actual,
    required this.store,
    this.merchant,
  });
  double get diff => estimate - actual; // positive = spent less than estimate
  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'estimate': estimate,
        'actual': actual,
        'store': store,
        'merchant': merchant,
      };
  factory CheckoutRecord.fromJson(Map<String, dynamic> j) => CheckoutRecord(
        at: DateTime.parse(j['at'] as String),
        estimate: (j['estimate'] as num).toDouble(),
        actual: (j['actual'] as num).toDouble(),
        store: j['store'] as String? ?? '',
        merchant: j['merchant'] as String?,
      );
}

/// Bilingual text pair (Bahasa primary, English wired).
class Bi {
  final String id;
  final String en;
  const Bi(this.id, this.en);
  String t(String lang) => lang == 'en' ? en : id;
}

Bi b(String id, String en) => Bi(id, en);

/// One numbered cooking step. [timerMin] set when the step carries a
/// duration worth timing; [uses] lists catalog ingredient ids whose scaled
/// quantities cook mode shows alongside the step.
class CookStep {
  final Bi title;
  final Bi body;
  final int? timerMin;
  final List<String> uses;
  const CookStep(this.title, this.body, {this.timerMin, this.uses = const []});
}

CookStep cs(String titleId, String bodyId, String titleEn, String bodyEn,
        {int? t, List<String> uses = const []}) =>
    CookStep(Bi(titleId, titleEn), Bi(bodyId, bodyEn), timerMin: t, uses: uses);

/// Full recipe detail for a catalog dish: real times, difficulty, bumbu,
/// dish-specific steps, tips, substitutions, storage. Quantities in steps
/// are per serving and match the catalog ingredient amounts; the UI scales
/// ingredient quantities with the serving selector.
class RecipeInfo {
  final int prepMin;
  final int cookMin;
  final int difficulty; // 1 mudah, 2 sedang, 3 perlu sabar
  final int fiberG; // per serving estimate
  final List<CookStep> steps;
  final List<Bi> tips;
  final List<Bi> subs;
  final Bi storage;
  final List<Bi> bumbu; // bumbu halus / marinade components, per serving
  final List<Bi> tools; // extra equipment beyond method defaults
  const RecipeInfo(this.prepMin, this.cookMin, this.difficulty, this.fiberG,
      this.steps, this.tips, this.subs, this.storage,
      {this.bumbu = const [], this.tools = const []});
  int get totalMin => prepMin + cookMin;
}

/// Honest local countdown for a cooking step. Pure logic, unit-tested;
/// the UI drives it with a 1-second ticker.
class StepTimer {
  final int totalSeconds;
  int remainingSeconds;
  bool running = false;
  StepTimer(int minutes)
      : totalSeconds = minutes * 60,
        remainingSeconds = minutes * 60;
  bool get done => remainingSeconds <= 0;
  double get progress =>
      totalSeconds == 0 ? 1 : 1 - remainingSeconds / totalSeconds;
  void start() {
    if (!done) running = true;
  }

  void pause() => running = false;
  void reset() {
    remainingSeconds = totalSeconds;
    running = false;
  }

  /// Advance one second. Returns true when this tick reached zero.
  bool tick() {
    if (!running || done) return false;
    remainingSeconds--;
    if (done) {
      running = false;
      return true;
    }
    return false;
  }

  String get label {
    final m = remainingSeconds ~/ 60;
    final s = remainingSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
