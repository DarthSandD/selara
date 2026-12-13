import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../engine.dart';
import '../format.dart';
import '../logo.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'dish.dart';
import 'intro.dart';
import '../parity.dart';
import 'onboarding.dart';
import 'parity_screens.dart';

class RecipesScreen extends StatefulWidget {
  final AppState state;
  const RecipesScreen({super.key, required this.state});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  String query = '';
  MealType? meal;
  int? maxMinutes;
  String? tag;
  String? cookware;
  bool favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    final list = filterDishes(allDishes,
        query: query,
        meal: meal,
        maxMinutes: maxMinutes,
        tag: tag,
        cookware: cookware,
        favoritesOnly: favoritesOnly,
        favorites: st.favorites);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(children: [
              Expanded(
                child: Text(str.t('recipes_title'),
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
              IconButton(
                tooltip: str.t('collections'),
                icon: const Icon(Icons.library_books_outlined),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CollectionsScreen(state: st))),
              ),
              IconButton(
                tooltip: str.t('import_recipe'),
                icon: const Icon(Icons.link),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ImportRecipeScreen(state: st))),
              ),
              IconButton(
                tooltip: str.t('add_recipe'),
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AddRecipeScreen(state: st))),
              ),
            ]),
            const SizedBox(height: 14),
            TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: str.t('search_recipes'),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SelaraChip(
                  label: str.t('all'),
                  selected: meal == null,
                  onTap: () => setState(() => meal = null),
                ),
                for (final m in MealType.values)
                  SelaraChip(
                    label: str.mealName(m.name),
                    selected: meal == m,
                    onTap: () => setState(() => meal = m),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                  children: [
                SelaraChip(
                  label: str.t('favorites'),
                  selected: favoritesOnly,
                  onTap: () => setState(() => favoritesOnly = !favoritesOnly),
                ),
                for (final t in [15, 30, 45])
                  SelaraChip(
                    label: '≤$t ${str.t('minutes')}',
                    selected: maxMinutes == t,
                    onTap: () =>
                        setState(() => maxMinutes = maxMinutes == t ? null : t),
                  ),
                for (final tg in [
                  'quick',
                  'comfort',
                  'spicy',
                  'vegetarian',
                  'mealprep'
                ])
                  SelaraChip(
                    label: st.lang == 'id'
                        ? const {
                            'quick': 'Cepat',
                            'comfort': 'Rumahan',
                            'spicy': 'Pedas',
                            'vegetarian': 'Vegetarian',
                            'mealprep': 'Meal prep',
                          }[tg]!
                        : tg,
                    selected: tag == tg,
                    onTap: () => setState(() => tag = tag == tg ? null : tg),
                  ),
                for (final cw in cookwareIds)
                  SelaraChip(
                    label: cookwareLabel(cw, st.lang),
                    selected: cookware == cw,
                    onTap: () =>
                        setState(() => cookware = cookware == cw ? null : cw),
                  ),
              ]
                      .map((w) => Padding(
                          padding: const EdgeInsets.only(right: 8), child: w))
                      .toList()),
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(
                  st.lang == 'id'
                      ? 'Tidak ketemu. Coba kata lain, misalnya "ayam" atau "tempe".'
                      : 'Nothing found. Try "ayam" or "tempe".',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            for (final d in list)
              InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DishScreen(state: st, dish: d),
                )),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      DishTile(dish: d, size: 96),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.name,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            Text(
                              '${d.minutes} ${str.t('minutes')} · ${d.kcal} kcal · ${d.proteinG}g protein',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.55)),
                            ),
                          ],
                        ),
                      ),
                      Column(children: [
                        Text(
                          moneyShort(
                              dishCostPerServing(d, st.setup), st.currency),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          icon: Icon(
                            st.favorites.contains(d.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: st.favorites.contains(d.id)
                                ? SelaraColors.kunyit
                                : null,
                            size: 20,
                          ),
                          onPressed: () => st.toggleFavorite(d.id),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final AppState state;
  const ProfileScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const SelaraWordmark(size: 26),
            const SizedBox(height: 6),
            Text(str.t('tagline'),
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600)),
            SectionLabel(str.t('language').toUpperCase()),
            Wrap(
              spacing: 8,
              children: [
                SelaraChip(
                  label: 'Bahasa Indonesia',
                  selected: state.lang == 'id',
                  onTap: () => state.update(() => state.lang = 'id'),
                ),
                SelaraChip(
                  label: 'English',
                  selected: state.lang == 'en',
                  onTap: () => state.update(() => state.lang = 'en'),
                ),
              ],
            ),
            SectionLabel(str.t('currency').toUpperCase()),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in currencies.keys)
                  SelaraChip(
                    label: c,
                    selected: state.currency == c,
                    onTap: () => state.update(() => state.currency = c),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(str.t('currency_note'),
                style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55))),
            SectionLabel(str.t('theme').toUpperCase()),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SelaraChip(
                  label: str.t('theme_system'),
                  selected: state.themeMode == ThemeMode.system,
                  onTap: () =>
                      state.update(() => state.themeMode = ThemeMode.system),
                ),
                SelaraChip(
                  label: str.t('theme_light'),
                  selected: state.themeMode == ThemeMode.light,
                  onTap: () =>
                      state.update(() => state.themeMode = ThemeMode.light),
                ),
                SelaraChip(
                  label: str.t('theme_dark'),
                  selected: state.themeMode == ThemeMode.dark,
                  onTap: () =>
                      state.update(() => state.themeMode = ThemeMode.dark),
                ),
              ],
            ),
            SectionLabel(str.t('history').toUpperCase()),
            if (state.history.isEmpty)
              Text(str.t('history_empty'),
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6)))
            else
              for (final h in state.history)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long_outlined, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.merchant ?? h.store,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            Text(
                              '${h.at.day}/${h.at.month}/${h.at.year} · ${str.t('estimate')} ${moneyShort(h.estimate, state.currency)}',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.55)),
                            ),
                          ],
                        ),
                      ),
                      Text(money(h.actual, state.currency),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
            SectionLabel(str.t('reminders').toUpperCase()),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(str.t('reminder_shopping'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              value: state.reminderShopping,
              activeThumbColor: SelaraColors.pandan,
              onChanged: (v) => state.update(() => state.reminderShopping = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(str.t('reminder_cooking'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              value: state.reminderCooking,
              activeThumbColor: SelaraColors.pandan,
              onChanged: (v) => state.update(() => state.reminderCooking = v),
            ),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in ['07:00', '12:00', '17:00', '19:00'])
                SelaraChip(
                  label: t,
                  selected: state.reminderTime == t,
                  onTap: () => state.update(() => state.reminderTime = t),
                ),
            ]),
            const SizedBox(height: 8),
            Text(str.t('reminder_note'),
                style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55))),
            const SizedBox(height: 20),
            for (final entry in [
              (
                Icons.play_circle_outline,
                str.t('intro_replay'),
                () => IntroScreen(
                    state: state,
                    onDone: () => Navigator.of(context).pop())
              ),
              (
                Icons.kitchen_outlined,
                str.t('fridge_check'),
                () => FridgeCheckScreen(state: state)
              ),
              (
                Icons.ios_share,
                str.t('share_household'),
                () => ShareScreen(state: state)
              ),
              (
                Icons.library_books_outlined,
                str.t('collections'),
                () => CollectionsScreen(state: state)
              ),
              (
                Icons.photo_library_outlined,
                str.t('photo_credits'),
                () => CreditsScreen(state: state)
              ),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(entry.$1),
                title: Text(entry.$2,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => entry.$3())),
              ),
            const SizedBox(height: 28),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => OnboardingScreen(state: state, onDone: () {}),
              )),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(str.t('redo_setup')),
            ),
            const SizedBox(height: 18),
            Text(
              state.lang == 'id'
                  ? 'Selara tidak memindahkan uang dan tidak meminta login bank. Harga adalah perkiraan yang dikoreksi total asli belanjamu.'
                  : 'Selara never moves money and never asks for a bank login. Prices are estimates corrected by your real checkout total.',
              style: TextStyle(
                  fontSize: 12.5,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55)),
            ),
          ],
        ),
      ),
    );
  }
}
