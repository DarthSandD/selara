import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../engine.dart';
import '../format.dart';
import '../logo.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'parity_screens.dart';

/// Six-step setup, defaults pre-selected so Continue always works.
/// Back navigation, skip where safe, one primary action per screen.
class OnboardingScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onDone;
  const OnboardingScreen(
      {super.key, required this.state, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  static const steps = 6;

  AppState get st => widget.state;
  Setup get s => st.setup;

  void next() {
    if (step < steps - 1) {
      setState(() => step++);
    } else {
      st.buildWeek();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PayoffScreen(state: st, onDone: widget.onDone),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final str = st.str;
    final titles = [
      str.t('store_q'),
      str.t('household_q'),
      str.t('cookware_q'),
      str.t('taste_q'),
      str.t('calorie_q'),
      str.t('pantry_q'),
      str.t('budget_q'),
    ];
    final pages = <Widget>[
      _storePage(),
      _householdPage(),
      _cookwarePage(),
      _tastePage(),
      _caloriePage(),
      _pantryPage(),
      _budgetPage(),
    ];
    final page = step.clamp(0, pages.length - 1);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
              child: Row(
                children: [
                  if (page > 0)
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      tooltip: str.t('back'),
                      onPressed: () => setState(() => step = page - 1),
                    )
                  else
                    const SizedBox(width: 12),
                  const SelaraWordmark(size: 20),
                  const Spacer(),
                  Text('${page + 1}/${pages.length}',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: (page + 1) / pages.length),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                builder: (context, v, child) => ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    backgroundColor: SelaraColors.kabut,
                    color: SelaraColors.daunMuda,
                  ),
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOut,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position:
                        Tween(begin: const Offset(0.04, 0), end: Offset.zero)
                            .animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(page),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    children: [
                      Text(titles[page],
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 8),
                      pages[page],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: PrimaryAction(
        label:
            page == pages.length - 1 ? str.t('build_week') : str.t('continue'),
        onPressed: () {
          if (page == pages.length - 1) {
            st.buildWeek();
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PayoffScreen(state: st, onDone: widget.onDone),
            ));
          } else {
            setState(() => step = page + 1);
          }
        },
        secondaryLabel: (page == 2 || page == 3 || page == 4 || page == 5)
            ? str.t('skip')
            : null,
        onSecondary: () => setState(() => step = page + 1),
      ),
    );
  }

  Widget _sub(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(text,
            style: TextStyle(
                fontSize: 15,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6))),
      );

  Widget _storePage() {
    final str = st.str;
    const marks = {
      'Superindo': Color(0xFFE30613),
      'Indomaret': Color(0xFF0057A8),
      'Alfamart': Color(0xFFE31837),
      'Pasar tradisional': SelaraColors.pandan,
      'Hypermart': Color(0xFF6A1B9A),
      'Warung': SelaraColors.kunyit,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sub(str.t('store_sub')),
        for (final store in stores)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => st.update(() => s.store = store),
              borderRadius: BorderRadius.circular(16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: s.store == store
                        ? SelaraColors.daunMuda
                        : Theme.of(context).colorScheme.outlineVariant,
                    width: s.store == store ? 2 : 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: marks[store],
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      child: Text(store[0],
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 16)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(store,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    Icon(
                      s.store == store
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: s.store == store
                          ? SelaraColors.daunMuda
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _householdPage() {
    final str = st.str;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sub(str.t('household_sub')),
        CounterRow(
            label: str.t('adults'),
            value: s.adults,
            min: 1,
            onChanged: (v) => st.update(() {
                  s.adults = v;
                  s.portions = s.people.clamp(1, 12);
                })),
        CounterRow(
            label: str.t('kids'),
            value: s.kids,
            onChanged: (v) => st.update(() {
                  s.kids = v;
                  s.portions = s.people.clamp(1, 12);
                })),
        CounterRow(
            label: str.t('portions'),
            value: s.portions,
            min: 1,
            onChanged: (v) => st.update(() => s.portions = v)),
        SectionLabel(str.t('meals')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in MealType.values)
              SelaraChip(
                label: str.mealName(m.name),
                selected: s.meals.contains(m),
                onTap: () => st.update(() {
                  if (s.meals.contains(m)) {
                    if (s.meals.length > 1) s.meals.remove(m);
                  } else {
                    s.meals.add(m);
                  }
                }),
              ),
          ],
        ),
        SectionLabel(str.t('cooking_days')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var d = 0; d < 7; d++)
              SelaraChip(
                label: str.dayShort(d),
                selected: s.cookingDays.contains(d),
                onTap: () => st.update(() {
                  if (s.cookingDays.contains(d)) {
                    if (s.cookingDays.length > 1) s.cookingDays.remove(d);
                  } else {
                    s.cookingDays.add(d);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(str.t('meal_prep'),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          value: s.mealPrep,
          activeThumbColor: SelaraColors.pandan,
          onChanged: (v) => st.update(() => s.mealPrep = v),
        ),
      ],
    );
  }

  Widget _tastePage() {
    final str = st.str;
    final id = st.lang == 'id';
    final diets = {
      'none': id ? 'Tanpa batasan' : 'No restrictions',
      'vegetarian': 'Vegetarian',
      'vegan': 'Vegan',
      'highProtein': 'High protein',
      'halal': 'Halal',
    };
    final vibes = {
      'quick': id ? 'Cepat & gampang' : 'Quick & easy',
      'comfort': id ? 'Masakan rumahan' : 'Comfort classics',
      'mealprep': 'Meal prep',
      'budget': id ? 'Budget ketat' : 'Tight budget',
    };
    final avoids = {
      'spicy': id ? 'Terlalu pedas' : 'Too spicy',
      'seafood': 'Seafood',
      'beef': id ? 'Daging sapi' : 'Beef',
      'coconut': id ? 'Santan' : 'Coconut milk',
      'fried': id ? 'Gorengan' : 'Fried food',
      'dairy': id ? 'Susu & keju' : 'Dairy',
      'nuts': id ? 'Kacang' : 'Nuts',
      'egg': id ? 'Telur' : 'Egg',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sub(str.t('taste_sub')),
        SectionLabel(str.t('diet')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in diets.entries)
              SelaraChip(
                label: e.value,
                selected: s.diet == e.key,
                onTap: () => st.update(() => s.diet = e.key),
              ),
          ],
        ),
        SectionLabel(str.t('vibe')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in vibes.entries)
              SelaraChip(
                label: e.value,
                selected: s.vibes.contains(e.key),
                onTap: () => st.update(() {
                  s.vibes.contains(e.key)
                      ? s.vibes.remove(e.key)
                      : s.vibes.add(e.key);
                }),
              ),
          ],
        ),
        SectionLabel(str.t('avoid')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in avoids.entries)
              SelaraChip(
                label: e.value,
                selected: s.avoid.contains(e.key),
                onTap: () => st.update(() {
                  s.avoid.contains(e.key)
                      ? s.avoid.remove(e.key)
                      : s.avoid.add(e.key);
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _cookwarePage() {
    final str = st.str;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sub(str.t('cookware_sub')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final id in cookwareIds)
              SelaraChip(
                label: cookwareLabel(id, st.lang),
                selected: s.equipment.contains(id),
                onTap: () => st.update(() {
                  s.equipment.contains(id)
                      ? s.equipment.remove(id)
                      : s.equipment.add(id);
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _caloriePage() {
    final str = st.str;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sub(str.t('calorie_sub')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SelaraChip(
              label: str.t('calorie_none'),
              selected: s.calorieTarget == 0,
              onTap: () => st.update(() => s.calorieTarget = 0),
            ),
            for (final kcal in [1600, 1900, 2200, 2500])
              SelaraChip(
                label: '$kcal kcal',
                selected: s.calorieTarget == kcal,
                onTap: () => st.update(() => s.calorieTarget = kcal),
              ),
          ],
        ),
      ],
    );
  }

  Widget _pantryPage() {
    final str = st.str;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sub(str.t('pantry_sub')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final id in pantryStaples)
              SelaraChip(
                label: ingredients[id]!.name(st.lang),
                selected: s.pantry.contains(id),
                onTap: () => st.update(() {
                  s.pantry.contains(id)
                      ? s.pantry.remove(id)
                      : s.pantry.add(id);
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _budgetPage() {
    final str = st.str;
    final perServing =
        s.servingsPerWeek == 0 ? 0 : s.budget / s.servingsPerWeek;
    final verdict = switch (verdictFor(s)) {
      BudgetVerdict.tight => str.t('verdict_tight'),
      BudgetVerdict.comfortable => str.t('verdict_comfortable'),
      BudgetVerdict.generous => str.t('verdict_generous'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sub(str.t('budget_sub')),
        Center(
          child: Column(
            children: [
              Text(
                money(s.budget, st.currency),
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 4),
              Text(
                '${str.t('per_week')} · ${s.people} ${st.lang == 'id' ? 'orang' : 'people'} · ${s.cookingDays.length} ${st.lang == 'id' ? 'hari masak' : 'cooking days'}',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Slider(
          value: s.budget.clamp(150000, 2000000),
          min: 150000,
          max: 2000000,
          divisions: 74,
          label: moneyShort(s.budget, st.currency),
          onChanged: (v) => st.update(() => s.budget = v),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(moneyShort(150000, st.currency),
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text(moneyShort(2000000, st.currency),
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              _mathRow(str.t('cost_per_serving'),
                  money(perServing.toDouble(), st.currency)),
              const Divider(height: 24),
              _mathRow(str.t('servings_week'), '${s.servingsPerWeek}'),
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.eco_outlined,
                      color: SelaraColors.daunMuda, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(verdict,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mathRow(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.65),
                  fontWeight: FontWeight.w600)),
          Text(value,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ],
      );
}

/// Payoff: the week in one glance, grain arc reveal, honest estimate note.
class PayoffScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onDone;
  const PayoffScreen({super.key, required this.state, required this.onDone});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final total = state.totalEstimate;
    final left = state.setup.budget - total;
    final items = groceryList(state.plan, state.setup,
            custom: state.customGroceries,
            qtyOverrides: state.groceryQtyOverrides,
            removed: state.groceryRemoved,
            have: state.groceryHave)
        .where((i) => !i.have)
        .length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Center(child: GrainArc(filled: 7, size: 170)),
            const SizedBox(height: 12),
            Text(str.t('week_ready'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(str.t('week_ready_sub'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6))),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: SelaraColors.pandan.withValues(alpha: 0.10),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: total),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, child) => Text(
                      money(v, state.currency),
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${str.t('estimate')} · ${str.t('budget')} ${money(state.setup.budget, state.currency)}',
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: left >= 0
                          ? (Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF1E3325)
                              : SelaraColors.kabut)
                          : const Color(0xFFF7E3C2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                            left >= 0
                                ? Icons.savings_outlined
                                : Icons.info_outline,
                            color: SelaraColors.pandan),
                        const SizedBox(width: 8),
                        Text(
                          left >= 0
                              ? '${str.t('leftover')} ${money(left, state.currency)}'
                              : '${str.t('over')} ${money(-left, state.currency)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('$items ${str.t('items')} · ${state.setup.store}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (state.setup.calorieTarget > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${str.t('avg_kcal')}: ${avgKcalPerDay(state.plan, state.setup).round()} kcal · ${str.t('target')} ${state.setup.calorieTarget} kcal',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.65)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            for (final slot in state.plan.take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    DishTile(dish: dishById[slot.dishId]!, size: 84),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(dishById[slot.dishId]!.name,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800)),
                    ),
                    Text(
                      '${str.dayShort(slot.day)} · ${str.mealName(slot.meal.name)}',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.55)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.fact_check_outlined,
                    size: 19, color: SelaraColors.daunMuda),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(str.t('estimate_note'),
                      style: TextStyle(
                          fontSize: 13.5,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.65))),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: PrimaryAction(
        label: str.t('see_week'),
        onPressed: () {
          Navigator.of(context).popUntil((r) => r.isFirst);
          onDone();
        },
      ),
    );
  }
}
