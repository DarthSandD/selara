/// Phase 1.5 parity logic: recipe import parsing, household share
/// export/import, recipe search filters, store hand-off links.
/// Pure Dart where possible so it is unit-testable. No fake success:
/// parsers return null/empty honestly when extraction fails.
library;

import 'dart:convert';

import 'models.dart';

String slugify(String name) {
  final s = name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return s.isEmpty ? 'resep' : s;
}

class ImportedRecipe {
  final String name;
  final List<String> ingredientLines;
  final List<String> steps;
  final int minutes;
  final String? sourceUrl;
  const ImportedRecipe(this.name, this.ingredientLines, this.steps,
      {this.minutes = 30, this.sourceUrl});

  Dish toDish({required String id}) => Dish(
        id: id,
        name: name,
        meals: {MealType.lunch, MealType.dinner},
        minutes: minutes,
        kcal: 500,
        proteinG: 20,
        carbsG: 50,
        fatG: 18,
        tags: {'custom'},
        method: 'tumis',
        ingredients: const {},
        hueSeed: id.hashCode.abs() % 7,
        customIngredients: ingredientLines
            .map((l) => CustomIngredient(l, 1, 'porsi bahan', 0))
            .toList(),
        customSteps: steps,
        isCustom: true,
        sourceUrl: sourceUrl,
      );
}

String _stripTags(String html) => html
    .replaceAll(RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), ' ')
    .replaceAll(RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), ' ')
    .replaceAll(RegExp(r'<[^>]+>'), '\n')
    .replaceAll('&amp;', '&')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&#39;', "'")
    .replaceAll('&quot;', '"');

List<String> _cleanLines(String text) => text
    .split('\n')
    .map((l) => l.trim().replaceAll(RegExp(r'\s+'), ' '))
    .where((l) => l.length > 2)
    .toList();

/// Extract a recipe from HTML. Tries schema.org JSON-LD first (what most
/// recipe sites publish), then falls back to title + Bahan/Langkah sections.
/// Returns null when nothing recipe-like is found. Never invents content.
ImportedRecipe? parseRecipeHtml(String html, {String? sourceUrl}) {
  // JSON-LD
  final ldBlocks = RegExp(
          r'<script[^>]*type="application/ld\+json"[^>]*>([\s\S]*?)</script>',
          caseSensitive: false)
      .allMatches(html);
  for (final m in ldBlocks) {
    try {
      final decoded = jsonDecode(m.group(1)!.trim());
      final recipe = _findRecipeJson(decoded);
      if (recipe != null) {
        final name = (recipe['name'] as String?)?.trim() ?? '';
        final ings = ((recipe['recipeIngredient'] as List?) ?? [])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final steps = _stepsFromJson(recipe['recipeInstructions']);
        if (name.isNotEmpty && (ings.isNotEmpty || steps.isNotEmpty)) {
          return ImportedRecipe(name, ings, steps,
              minutes: _minutesFromIso(recipe['totalTime']?.toString()) ?? 30,
              sourceUrl: sourceUrl);
        }
      }
    } catch (_) {
      // Malformed JSON-LD: keep trying other blocks / fallback.
    }
  }
  // Fallback: <title> + section heuristics on stripped text.
  final titleMatch =
      RegExp(r'<title[^>]*>([\s\S]*?)</title>', caseSensitive: false)
          .firstMatch(html);
  final title = titleMatch == null
      ? ''
      : _stripTags(titleMatch.group(1)!).trim().split('|').first.trim();
  final text = _stripTags(html);
  final parsed = parseRecipeText('$title\n$text', sourceUrl: sourceUrl);
  if (parsed != null &&
      (parsed.ingredientLines.length >= 2 || parsed.steps.length >= 2)) {
    return parsed;
  }
  return null;
}

Map<String, dynamic>? _findRecipeJson(Object? node) {
  if (node is Map<String, dynamic>) {
    final type = node['@type'];
    if (type == 'Recipe' || (type is List && type.contains('Recipe'))) {
      return node;
    }
    for (final v in node.values) {
      final found = _findRecipeJson(v);
      if (found != null) return found;
    }
  } else if (node is List) {
    for (final v in node) {
      final found = _findRecipeJson(v);
      if (found != null) return found;
    }
  }
  return null;
}

List<String> _stepsFromJson(Object? node) {
  final out = <String>[];
  void walk(Object? n) {
    if (n is String) {
      final t = _stripTags(n).trim();
      if (t.length > 2) out.add(t);
    } else if (n is Map) {
      if (n['text'] is String) walk(n['text']);
      if (n['itemListElement'] != null) walk(n['itemListElement']);
    } else if (n is List) {
      for (final e in n) {
        walk(e);
      }
    }
  }

  walk(node);
  return out;
}

int? _minutesFromIso(String? iso) {
  if (iso == null) return null;
  final m = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?').firstMatch(iso);
  if (m == null) return null;
  final total = (int.tryParse(m.group(1) ?? '') ?? 0) * 60 +
      (int.tryParse(m.group(2) ?? '') ?? 0);
  return total == 0 ? null : total;
}

/// Parse pasted recipe text. First non-empty line is the title unless a
/// Bahan/Ingredients or Langkah/Instructions heading structure is present.
ImportedRecipe? parseRecipeText(String text, {String? sourceUrl}) {
  final lines = _cleanLines(text);
  if (lines.isEmpty) return null;
  var name = lines.first;
  final ings = <String>[];
  final steps = <String>[];
  var section = '';
  for (final line in lines.skip(1)) {
    final low = line.toLowerCase();
    if (RegExp(r'^(bahan|ingredients?|bumbu)\b').hasMatch(low)) {
      section = 'ing';
      continue;
    }
    if (RegExp(r'^(langkah|cara|instruksi|instructions?|steps?|method)\b')
        .hasMatch(low)) {
      section = 'step';
      continue;
    }
    final cleaned = line.replaceAll(RegExp(r'^[-•*\d.)\s]+'), '').trim();
    if (cleaned.length < 3) continue;
    if (section == 'ing') {
      ings.add(cleaned);
    } else if (section == 'step') {
      steps.add(cleaned);
    }
  }
  // No headings: treat lines with quantities as ingredients, long lines as
  // steps. Honest heuristic; user reviews before saving in the UI.
  if (ings.isEmpty && steps.isEmpty) {
    for (final line in lines.skip(1)) {
      final cleaned = line.replaceAll(RegExp(r'^[-•*\d.)\s]+'), '').trim();
      if (cleaned.length < 3) continue;
      if (RegExp(r'\d').hasMatch(cleaned) && cleaned.length < 60) {
        ings.add(cleaned);
      } else if (cleaned.length >= 25) {
        steps.add(cleaned);
      }
    }
  }
  if (name.length > 80) name = name.substring(0, 80);
  if (ings.isEmpty && steps.isEmpty) return null;
  return ImportedRecipe(name, ings, steps, sourceUrl: sourceUrl);
}

/// Recipe search + filters (Resep tab).
List<Dish> filterDishes(
  List<Dish> all, {
  String query = '',
  MealType? meal,
  int? maxMinutes,
  String? tag,
  String? cookware,
  bool favoritesOnly = false,
  Set<String> favorites = const {},
}) {
  final q = query.trim().toLowerCase();
  return all.where((d) {
    if (meal != null && !d.meals.contains(meal)) return false;
    if (maxMinutes != null && d.minutes > maxMinutes) return false;
    if (tag != null && !d.tags.contains(tag)) return false;
    if (cookware != null && !d.equipment.contains(cookware)) return false;
    if (favoritesOnly && !favorites.contains(d.id)) return false;
    if (q.isNotEmpty &&
        !d.name.toLowerCase().contains(q) &&
        !d.tags.any((t) => t.contains(q))) {
      return false;
    }
    return true;
  }).toList();
}

/// Household sharing without fake cloud sync: a compact code the user can
/// paste into Selara on another phone, plus a human-readable text version.
const String sharePrefix = 'SELARA1:';

String exportShareCode({
  required Setup setup,
  required List<PlanSlot> plan,
  required List<Dish> customDishes,
}) {
  final payload = {
    'v': 1,
    'setup': setup.toJson(),
    'plan': plan.map((s) => s.toJson()).toList(),
    'customDishes': customDishes.map((d) => d.toJson()).toList(),
  };
  return sharePrefix + base64UrlEncode(utf8.encode(jsonEncode(payload)));
}

({Setup setup, List<PlanSlot> plan, List<Dish> customDishes})? importShareCode(
    String code) {
  final trimmed = code.trim();
  if (!trimmed.startsWith(sharePrefix)) return null;
  try {
    final payload = jsonDecode(utf8
            .decode(base64Url.decode(trimmed.substring(sharePrefix.length))))
        as Map<String, dynamic>;
    if (payload['v'] != 1) return null;
    return (
      setup: Setup.fromJson(payload['setup'] as Map<String, dynamic>),
      plan: ((payload['plan'] as List?) ?? [])
          .map((e) => PlanSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
      customDishes: ((payload['customDishes'] as List?) ?? [])
          .map((e) => Dish.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  } catch (_) {
    return null;
  }
}

/// Verified official online-grocery hand-off routes (checked 13 Dec 2026).
/// Selara opens the store's own service; it never places the order.
/// Pasar tradisional / Warung have no verified online route: null.
const Map<String, List<({String label, String url})>> storeOrderLinks = {
  'Indomaret': [
    (label: 'Klik Indomaret', url: 'https://klikindomaret.com'),
    (
      label: 'GrabMart',
      url:
          'https://www.grab.com/id/mart-blog/belanja-sembako-dari-indomaret-hypermart-lewat-grabmart/'
    ),
  ],
  'Alfamart': [
    (
      label: 'Alfagift',
      url: 'https://play.google.com/store/apps/details?id=com.alfamart.alfagift'
    ),
    (
      label: 'GrabMart',
      url:
          'https://www.grab.com/id/mart-blog/belanja-sembako-dari-indomaret-hypermart-lewat-grabmart/'
    ),
  ],
  'Superindo': [
    (
      label: 'GrabMart (Super Indo)',
      url:
          'https://www.grab.com/id/mart-blog/belanja-sembako-dari-indomaret-hypermart-lewat-grabmart/'
    ),
  ],
  'Hypermart': [
    (
      label: 'GrabMart (Hypermart)',
      url:
          'https://www.grab.com/id/mart-blog/belanja-sembako-dari-indomaret-hypermart-lewat-grabmart/'
    ),
  ],
};
