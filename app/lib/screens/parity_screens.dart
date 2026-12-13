import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/catalog.dart';
import '../data/credits.dart';
import '../engine.dart';
import '../format.dart';
import '../models.dart';
import '../parity.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'dish.dart';

const cookwareLabels = {
  'kompor': ('Kompor', 'Stove'),
  'wajan': ('Wajan / panci', 'Wok / pan'),
  'kukusan': ('Kukusan', 'Steamer'),
  'riceCooker': ('Rice cooker', 'Rice cooker'),
  'oven': ('Oven', 'Oven'),
  'airFryer': ('Air fryer', 'Air fryer'),
  'microwave': ('Microwave', 'Microwave'),
  'slowCooker': ('Slow cooker', 'Slow cooker'),
};

String cookwareLabel(String id, String lang) => lang == 'en'
    ? (cookwareLabels[id]?.$2 ?? id)
    : (cookwareLabels[id]?.$1 ?? id);

void _toast(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

InputDecoration _field(String label) => InputDecoration(
      labelText: label,
      alignLabelWithHint: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );

/// Import from URL or pasted text, review, then save as a usable dish.
class ImportRecipeScreen extends StatefulWidget {
  final AppState state;
  const ImportRecipeScreen({super.key, required this.state});
  @override
  State<ImportRecipeScreen> createState() => _ImportRecipeScreenState();
}

class _ImportRecipeScreenState extends State<ImportRecipeScreen> {
  final urlCtrl = TextEditingController();
  final textCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final ingCtrl = TextEditingController();
  final stepCtrl = TextEditingController();
  bool busy = false;
  String? error;
  ImportedRecipe? found;

  Future<void> _fetch() async {
    final st = widget.state;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      ImportedRecipe? recipe;
      final url = urlCtrl.text.trim();
      if (url.isNotEmpty) {
        final uri = Uri.tryParse(url);
        if (uri == null || !uri.hasScheme) throw const FormatException('url');
        final res = await http.get(uri, headers: {
          'User-Agent': 'Selara/0.2 recipe import'
        }).timeout(const Duration(seconds: 20));
        if (res.statusCode != 200) {
          throw FormatException('http ${res.statusCode}');
        }
        recipe = parseRecipeHtml(res.body, sourceUrl: url);
      } else if (textCtrl.text.trim().isNotEmpty) {
        recipe = parseRecipeText(textCtrl.text);
      }
      if (recipe == null) {
        setState(() => error = st.str.t('import_fail'));
      } else {
        setState(() {
          found = recipe;
          nameCtrl.text = recipe!.name;
          ingCtrl.text = recipe.ingredientLines.join('\n');
          stepCtrl.text = recipe.steps.join('\n');
        });
      }
    } catch (_) {
      setState(() => error = st.str.t('import_fail'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _save() {
    final st = widget.state;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;
    final recipe = ImportedRecipe(
      name,
      ingCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      stepCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      minutes: found?.minutes ?? 30,
      sourceUrl: found?.sourceUrl,
    );
    final id =
        'custom-${slugify(name)}-${DateTime.now().millisecondsSinceEpoch % 100000}';
    st.addCustomDish(recipe.toDish(id: id));
    Navigator.of(context).pop();
    _toast(
        context,
        st.lang == 'id'
            ? 'Resep tersimpan, siap masuk menu.'
            : 'Recipe saved, ready for the plan.');
  }

  @override
  Widget build(BuildContext context) {
    final str = widget.state.str;
    return Scaffold(
      appBar: AppBar(title: Text(str.t('import_recipe'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          TextField(
              controller: urlCtrl,
              keyboardType: TextInputType.url,
              decoration: _field(str.t('import_url'))),
          const SizedBox(height: 12),
          TextField(
              controller: textCtrl,
              maxLines: 5,
              decoration: _field(str.t('import_text'))),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!,
                style: const TextStyle(
                    color: Colors.red, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : _fetch,
            child: Text(busy ? '...' : str.t('import_go')),
          ),
          if (found != null) ...[
            const SizedBox(height: 24),
            TextField(
                controller: nameCtrl, decoration: _field(str.t('recipe_name'))),
            const SizedBox(height: 12),
            TextField(
                controller: ingCtrl,
                maxLines: 6,
                decoration: _field(str.t('ingredients_hint'))),
            const SizedBox(height: 12),
            TextField(
                controller: stepCtrl,
                maxLines: 6,
                decoration: _field(str.t('steps_hint'))),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(str.t('save_recipe'))),
          ],
        ],
      ),
    );
  }
}

/// Manual own recipe.
class AddRecipeScreen extends StatefulWidget {
  final AppState state;
  const AddRecipeScreen({super.key, required this.state});
  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final nameCtrl = TextEditingController();
  final ingCtrl = TextEditingController();
  final stepCtrl = TextEditingController();
  int minutes = 30;
  MealType meal = MealType.dinner;

  void _save() {
    final st = widget.state;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;
    final id =
        'custom-${slugify(name)}-${DateTime.now().millisecondsSinceEpoch % 100000}';
    st.addCustomDish(Dish(
      id: id,
      name: name,
      meals: {meal},
      minutes: minutes,
      kcal: 500,
      proteinG: 20,
      carbsG: 50,
      fatG: 18,
      tags: {'custom'},
      method: 'tumis',
      ingredients: const {},
      hueSeed: id.hashCode.abs() % 7,
      customIngredients: ingCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .map((l) => CustomIngredient(l, 1, 'porsi bahan', 0))
          .toList(),
      customSteps: stepCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      isCustom: true,
    ));
    Navigator.of(context).pop();
    _toast(context, st.lang == 'id' ? 'Resep tersimpan.' : 'Recipe saved.');
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    return Scaffold(
      appBar: AppBar(title: Text(str.t('add_recipe'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          TextField(
              controller: nameCtrl, decoration: _field(str.t('recipe_name'))),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in MealType.values)
              SelaraChip(
                  label: str.mealName(m.name),
                  selected: meal == m,
                  onTap: () => setState(() => meal = m)),
          ]),
          const SizedBox(height: 8),
          CounterRow(
              label: str.t('minutes_label'),
              value: minutes,
              min: 5,
              max: 240,
              onChanged: (v) => setState(() => minutes = v)),
          const SizedBox(height: 12),
          TextField(
              controller: ingCtrl,
              maxLines: 6,
              decoration: _field(str.t('ingredients_hint'))),
          const SizedBox(height: 12),
          TextField(
              controller: stepCtrl,
              maxLines: 6,
              decoration: _field(str.t('steps_hint'))),
          const SizedBox(height: 18),
          FilledButton(onPressed: _save, child: Text(str.t('save_recipe'))),
        ],
      ),
    );
  }
}

/// Guided fridge/pantry check. Honest: photo is a reference for the user,
/// detection is manual. No fake AI.
class FridgeCheckScreen extends StatefulWidget {
  final AppState state;
  const FridgeCheckScreen({super.key, required this.state});
  @override
  State<FridgeCheckScreen> createState() => _FridgeCheckScreenState();
}

class _FridgeCheckScreenState extends State<FridgeCheckScreen> {
  Future<void> _pick() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    widget.state.update(() => widget.state.fridgePhotoPath = file.path);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    final path = st.fridgePhotoPath;
    return Scaffold(
      appBar: AppBar(title: Text(str.t('fridge_check'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(str.t('fridge_note'),
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.65),
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          if (path != null && File(path).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(File(path), height: 240, fit: BoxFit.cover),
            ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(str.t('fridge_photo')),
          ),
          SectionLabel(str.t('pantry_q')),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final id in pantryStaples)
              SelaraChip(
                label: ingredients[id]!.name(st.lang),
                selected: st.setup.pantry.contains(id),
                onTap: () => st.update(() {
                  st.setup.pantry.contains(id)
                      ? st.setup.pantry.remove(id)
                      : st.setup.pantry.add(id);
                }),
              ),
          ]),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(str.t('done')),
          ),
        ],
      ),
    );
  }
}

/// Household sharing via copyable code + readable list. No fake sync.
class ShareScreen extends StatefulWidget {
  final AppState state;
  const ShareScreen({super.key, required this.state});
  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final codeCtrl = TextEditingController();
  String? error;

  String _listText() {
    final st = widget.state;
    final items = groceryList(st.plan, st.setup,
        custom: st.customGroceries,
        qtyOverrides: st.groceryQtyOverrides,
        removed: st.groceryRemoved,
        have: st.groceryHave);
    final b = StringBuffer()
      ..writeln(st.lang == 'id'
          ? 'Daftar belanja Selara (${st.setup.store})'
          : 'Selara grocery list (${st.setup.store})');
    for (final i in items.where((i) => !i.have)) {
      b.writeln(
          '- ${i.ingredient.name(st.lang)} · ${qtyLabel(i.qty, i.ingredient.unit)} · ${moneyShort(i.estPrice, st.currency)}');
    }
    b.writeln(st.lang == 'id'
        ? 'Harga perkiraan. Selera jalan, budget selaras.'
        : 'Estimated prices. Good taste, budget in tune.');
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    return Scaffold(
      appBar: AppBar(title: Text(str.t('share_household'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(
                  text: exportShareCode(
                      setup: st.setup,
                      plan: st.plan,
                      customDishes: st.customDishes)));
              if (context.mounted) _toast(context, str.t('copied'));
            },
            icon: const Icon(Icons.copy),
            label: Text(str.t('share_code')),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _listText()));
              if (context.mounted) _toast(context, str.t('copied'));
            },
            icon: const Icon(Icons.shopping_basket_outlined),
            label: Text(str.t('share_list')),
          ),
          const SizedBox(height: 28),
          TextField(
              controller: codeCtrl,
              maxLines: 4,
              decoration: _field(str.t('import_code'))),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!,
                style: const TextStyle(
                    color: Colors.red, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              final imported = importShareCode(codeCtrl.text);
              if (imported == null) {
                setState(() => error = str.t('import_code_fail'));
                return;
              }
              st.update(() {
                st.setup = imported.setup;
                st.plan = imported.plan;
                for (final d in imported.customDishes) {
                  st.customDishes.removeWhere((x) => x.id == d.id);
                  st.customDishes.add(d);
                }
                registerCustomDishes(st.customDishes);
                st.onboarded = true;
              });
              Navigator.of(context).pop();
              _toast(
                  context,
                  st.lang == 'id'
                      ? 'Menu rumah terpasang.'
                      : 'Household plan applied.');
            },
            child: Text(str.t('import_code_go')),
          ),
        ],
      ),
    );
  }
}

/// Cookbooks/collections list + create.
class CollectionsScreen extends StatefulWidget {
  final AppState state;
  const CollectionsScreen({super.key, required this.state});
  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  Future<void> _create() async {
    final st = widget.state;
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(st.str.t('new_collection')),
        content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: _field(st.str.t('collection_name'))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(st.str.t('back'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: Text(st.str.t('save_recipe'))),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      st.update(() => st.collections.add(Collection(name)));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    return Scaffold(
      appBar: AppBar(title: Text(str.t('collections'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: Text(str.t('new_collection')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
        children: [
          if (st.collections.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text(
                st.lang == 'id'
                    ? 'Belum ada koleksi. Buat satu, misalnya "Favorit anak" atau "Meal prep".'
                    : 'No cookbooks yet. Create one, e.g. "Kids favorites" or "Meal prep".',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          for (final c in st.collections) ...[
            SectionLabel('${c.name} · ${c.dishIds.length}'),
            if (c.dishIds.isEmpty)
              Text(
                  st.lang == 'id'
                      ? 'Kosong. Buka resep lalu ketuk ikon buku untuk memasukkan.'
                      : 'Empty. Open a recipe and tap the book icon to add it.',
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6))),
            for (final id in c.dishIds)
              if (dishById[id] != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: DishTile(dish: dishById[id]!, size: 72),
                  title: Text(dishById[id]!.name,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: str.t('remove'),
                    onPressed: () => st.update(() => c.dishIds.remove(id)),
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          DishScreen(state: st, dish: dishById[id]!))),
                ),
          ],
        ],
      ),
    );
  }
}

/// CC photo attribution.
class CreditsScreen extends StatelessWidget {
  final AppState state;
  const CreditsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    return Scaffold(
      appBar: AppBar(title: Text(str.t('photo_credits'))),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        itemCount: photoCredits.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                state.lang == 'id'
                    ? '62 dari 64 foto masakan dibuat khusus untuk Selara (13 Des 2026) dengan gaya editorial alami. Dua foto lain dari Wikimedia Commons sesuai lisensinya, menunggu diganti.'
                    : '62 of 64 dish photos were generated for Selara (13 Dec 2026) in a natural editorial style. Two remaining photos are from Wikimedia Commons under their licenses, queued for replacement.',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.65),
                    fontWeight: FontWeight.w600),
              ),
            );
          }
          final c = photoCredits[i - 1];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(c.dish,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text('${c.author} · ${c.license}'),
            trailing: c.url.isEmpty
                ? null
                : const Icon(Icons.open_in_new, size: 18),
            onTap: c.url.isEmpty
                ? null
                : () => launchUrl(Uri.parse(c.url),
                    mode: LaunchMode.externalApplication),
          );
        },
      ),
    );
  }
}

/// Store online hand-off buttons (verified official routes only).
class OrderOnlineCard extends StatelessWidget {
  final AppState state;
  const OrderOnlineCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final st = state;
    final str = st.str;
    final links = storeOrderLinks[st.setup.store] ?? const [];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.storefront_outlined, color: SelaraColors.pandan),
            const SizedBox(width: 8),
            Expanded(
              child: Text(str.t('order_online'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(links.isEmpty ? str.t('order_none') : str.t('order_note'),
              style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.65))),
          if (links.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final l in links)
                OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(l.url),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(l.label),
                ),
            ]),
          ],
        ],
      ),
    );
  }
}
