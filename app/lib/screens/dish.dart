import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/recipes.dart';
import '../engine.dart';
import '../format.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'parity_screens.dart' show cookwareLabel;

/// Dish detail, NeatEat-grade depth with Selara content: hero, time /
/// difficulty / servings / kcal summary, equipment, scaled priced
/// ingredients with check-off, bumbu, nutrition, numbered dish-specific
/// steps, tips, substitutions, storage, ratings. Cook mode is one step
/// at a time with per-step ingredient quantities and honest local timers.
class DishScreen extends StatefulWidget {
  final AppState state;
  final Dish dish;
  final PlanSlot? slot;
  const DishScreen(
      {super.key, required this.state, required this.dish, this.slot});

  @override
  State<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends State<DishScreen> {
  late int servings = widget.state.setup.portions;
  final Set<String> _ready = {};

  List<CookStep> _steps(RecipeInfo? r) {
    if (r != null) return r.steps;
    return [
      for (var i = 0; i < widget.dish.customSteps.length; i++)
        CookStep(Bi('Langkah ${i + 1}', 'Step ${i + 1}'),
            Bi(widget.dish.customSteps[i], widget.dish.customSteps[i])),
    ];
  }

  void _addToCollection(BuildContext context) {
    final st = widget.state;
    final d = widget.dish;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            Text(st.str.t('add_to_collection'),
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (st.collections.isEmpty)
              Text(st.lang == 'id'
                  ? 'Belum ada koleksi. Buat di tab Resep > Buku resep.'
                  : 'No cookbooks yet. Create one in Recipes > Cookbooks.'),
            for (final c in st.collections)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(c.name,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                value: c.dishIds.contains(d.id),
                onChanged: (v) {
                  st.update(() {
                    v == true ? c.dishIds.add(d.id) : c.dishIds.remove(d.id);
                  });
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _stat(
      BuildContext context, IconData icon, String value, String label) {
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: SelaraColors.pandan),
          const SizedBox(height: 5),
          Text(value,
              style:
                  const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center),
          Text(label,
              style: TextStyle(fontSize: 11.5, color: muted),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _bulletCard(BuildContext context, List<Bi> items, String lang,
      {IconData icon = Icons.lightbulb_outline}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: SelaraColors.kunyit),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(item.t(lang),
                          style: const TextStyle(fontSize: 14.5, height: 1.4))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    final d = widget.dish;
    final r = recipeFor(d);
    final steps = _steps(r);
    final lines = scaledIngredients(d, st.setup, servings);
    final total =
        lines.where((l) => !l.inPantry).fold(0.0, (a, l) => a + l.estPrice);
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    final totalMin = r?.totalMin ?? d.minutes;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: str.t('back'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                IconButton(
                  tooltip: st.str.t('favorites'),
                  icon: Icon(
                    st.favorites.contains(d.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: st.favorites.contains(d.id)
                        ? SelaraColors.kunyit
                        : null,
                  ),
                  onPressed: () => st.toggleFavorite(d.id),
                ),
                IconButton(
                  tooltip: st.str.t('add_to_collection'),
                  icon: const Icon(Icons.library_add_outlined),
                  onPressed: () => _addToCollection(context),
                ),
                if (widget.slot != null)
                  TextButton.icon(
                    onPressed: () => st.update(
                        () => widget.slot!.cooked = !widget.slot!.cooked),
                    icon: Icon(widget.slot!.cooked
                        ? Icons.check_circle
                        : Icons.check_circle_outline),
                    label: Text(str.t('cooked')),
                  ),
              ],
            ),
            DishHero(dish: d),
            const SizedBox(height: 18),
            Text(d.name, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              '${moneyShort(total, st.currency)} ${str.t('est_cost')} · $servings ${str.t('servings')}',
              style: TextStyle(fontWeight: FontWeight.w700, color: muted),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  _stat(context, Icons.schedule,
                      '$totalMin ${str.t('minutes')}', str.t('total_time')),
                  _stat(
                      context,
                      Icons.signal_cellular_alt,
                      r == null ? '-' : str.t('diff_${r.difficulty}'),
                      str.t('difficulty')),
                  _stat(context, Icons.restaurant, '$servings',
                      str.t('servings')),
                  _stat(context, Icons.local_fire_department, '${d.kcal}',
                      'kcal/${str.t('servings')}'),
                ],
              ),
            ),
            if (r != null) ...[
              const SizedBox(height: 10),
              Text(
                '${str.t('prep')} ${r.prepMin} ${str.t('minutes')} · ${str.t('cook_time')} ${r.cookMin} ${str.t('minutes')}',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: muted),
              ),
            ],
            SectionLabel(str.t('equipment').toUpperCase()),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in d.equipment)
                  Chip(
                    avatar: const Icon(Icons.kitchen_outlined, size: 16),
                    label: Text(cookwareLabel(e, st.lang)),
                    visualDensity: VisualDensity.compact,
                  ),
                if (r != null)
                  for (final t in r.tools)
                    Chip(
                      avatar: const Icon(Icons.soup_kitchen_outlined, size: 16),
                      label: Text(t.t(st.lang)),
                      visualDensity: VisualDensity.compact,
                    ),
              ],
            ),
            SectionLabel(str.t('ingredients').toUpperCase()),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in [1, 2, 4, 6])
                  SelaraChip(
                    label: '$n ${str.t('servings')}',
                    selected: servings == n,
                    onTap: () => setState(() => servings = n),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(str.t('tap_check'),
                style: TextStyle(fontSize: 12.5, color: muted)),
            for (final l in lines)
              InkWell(
                onTap: () => setState(() {
                  _ready.contains(l.ing.id)
                      ? _ready.remove(l.ing.id)
                      : _ready.add(l.ing.id);
                }),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Icon(
                        _ready.contains(l.ing.id)
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        size: 21,
                        color: _ready.contains(l.ing.id)
                            ? SelaraColors.daunMuda
                            : muted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${l.ing.name(st.lang)} · ${humanQty(l.ing.id, l.qty, l.ing.unit, st.lang)}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            decoration: _ready.contains(l.ing.id)
                                ? TextDecoration.lineThrough
                                : null,
                            color: l.inPantry ? muted : null,
                          ),
                        ),
                      ),
                      if (l.inPantry)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: SelaraColors.kabut,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(str.t('in_pantry'),
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: SelaraColors.pandan)),
                        )
                      else
                        Text(moneyShort(l.estPrice, st.currency),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            if (r != null && r.bumbu.isNotEmpty) ...[
              SectionLabel(str.t('bumbu').toUpperCase()),
              _bulletCard(context, r.bumbu, st.lang,
                  icon: Icons.blender_outlined),
              const SizedBox(height: 8),
              Text(str.t('per_serving_note'),
                  style: TextStyle(fontSize: 12.5, color: muted)),
            ],
            SectionLabel(str.t('nutrition').toUpperCase()),
            Row(
              children: [
                for (final m in [
                  ('${d.kcal}', 'kcal'),
                  ('${d.proteinG}g', 'protein'),
                  ('${d.carbsG}g', st.lang == 'id' ? 'karbo' : 'carbs'),
                  ('${d.fatG}g', st.lang == 'id' ? 'lemak' : 'fat'),
                  if (r != null) ('${r.fiberG}g', str.t('fiber')),
                ])
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color:
                                Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Text(m.$1,
                              style: const TextStyle(
                                  fontSize: 15.5, fontWeight: FontWeight.w800)),
                          Text(m.$2,
                              style: TextStyle(fontSize: 11.5, color: muted)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(str.t('macros_note'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: muted)),
            if (steps.isNotEmpty) ...[
              SectionLabel(str.t('how_to_cook').toUpperCase()),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: SelaraColors.pandan,
                          shape: BoxShape.circle,
                        ),
                        child: Text('${i + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(steps[i].title.t(st.lang),
                                      style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800)),
                                ),
                                if (steps[i].timerMin != null)
                                  Chip(
                                    avatar: const Icon(Icons.timer_outlined,
                                        size: 15),
                                    label: Text(
                                        '${steps[i].timerMin} ${str.t('minutes')}'),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(steps[i].body.t(st.lang),
                                style: const TextStyle(
                                    fontSize: 14.5, height: 1.45)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            if (r != null) ...[
              SectionLabel(str.t('tips').toUpperCase()),
              _bulletCard(context, r.tips, st.lang),
              SectionLabel(str.t('subs').toUpperCase()),
              _bulletCard(context, r.subs, st.lang,
                  icon: Icons.swap_horiz_outlined),
              SectionLabel(str.t('storage').toUpperCase()),
              _bulletCard(context, [r.storage], st.lang,
                  icon: Icons.kitchen_outlined),
            ],
            SectionLabel(str.t('rating_note').toUpperCase()),
            Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    icon: Icon(
                      (st.dishNotes[d.id]?.rating ?? 0) >= star
                          ? Icons.star
                          : Icons.star_border,
                      color: SelaraColors.kunyit,
                    ),
                    onPressed: () => st.update(() {
                      final n = st.dishNotes.putIfAbsent(d.id, DishNote.new);
                      n.rating = n.rating == star ? 0 : star;
                    }),
                  ),
              ],
            ),
            TextFormField(
              key: ValueKey('note-${d.id}'),
              initialValue: st.dishNotes[d.id]?.note ?? '',
              maxLines: 2,
              decoration: InputDecoration(
                hintText: str.t('note_hint'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onChanged: (v) => st.update(() {
                st.dishNotes.putIfAbsent(d.id, DishNote.new).note = v;
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: PrimaryAction(
        label: str.t('start_cooking'),
        onPressed: steps.isEmpty
            ? null
            : () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      CookScreen(state: st, dish: d, servings: servings),
                )),
      ),
    );
  }
}

/// One step at a time, large type, kitchen-proof. Shows scaled quantities
/// used in the current step and a real local countdown for timed steps.
class CookScreen extends StatefulWidget {
  final AppState state;
  final Dish dish;
  final int servings;
  final int initialStep;
  const CookScreen(
      {super.key,
      required this.state,
      required this.dish,
      required this.servings,
      this.initialStep = 0});

  @override
  State<CookScreen> createState() => _CookScreenState();
}

class _CookScreenState extends State<CookScreen> {
  late int i = widget.initialStep;
  final Map<int, StepTimer> _timers = {};
  Timer? _ticker;

  List<CookStep> get steps {
    final r = recipeFor(widget.dish);
    if (r != null) return r.steps;
    return [
      for (var k = 0; k < widget.dish.customSteps.length; k++)
        CookStep(Bi('Langkah ${k + 1}', 'Step ${k + 1}'),
            Bi(widget.dish.customSteps[k], widget.dish.customSteps[k])),
    ];
  }

  StepTimer? _timerFor(int idx) {
    final t = steps[idx].timerMin;
    if (t == null) return null;
    return _timers.putIfAbsent(idx, () => StepTimer(t));
  }

  void _ensureTicker() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      var rang = false;
      for (final t in _timers.values) {
        if (t.tick()) rang = true;
      }
      if (rang) HapticFeedback.heavyImpact();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    final step = steps[i];
    final last = i == steps.length - 1;
    final timer = _timerFor(i);
    final lines = scaledIngredients(widget.dish, st.setup, widget.servings)
        .where((l) => step.uses.contains(l.ing.id))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: str.t('back'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(widget.dish.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                  Text('${i + 1}/${steps.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 16),
              SmoothProgress(value: (i + 1) / steps.length),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${str.t('step')} ${i + 1}',
                          style: const TextStyle(
                              color: SelaraColors.pandan,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6)),
                      const SizedBox(height: 8),
                      Text(step.title.t(st.lang),
                          style: const TextStyle(
                              fontSize: 28,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4)),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween(
                                    begin: const Offset(0.03, 0),
                                    end: Offset.zero)
                                .animate(anim),
                            child: child,
                          ),
                        ),
                        child: Text(
                          step.body.t(st.lang),
                          key: ValueKey(i),
                          style: const TextStyle(
                              fontSize: 19,
                              height: 1.42,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (lines.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(str.t('uses_now').toUpperCase(),
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.55))),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in lines)
                              Chip(
                                label: Text(
                                    '${l.ing.name(st.lang)} · ${humanQty(l.ing.id, l.qty, l.ing.unit, st.lang)}'),
                              ),
                          ],
                        ),
                      ],
                      if (timer != null) ...[
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: timer.done
                                ? SelaraColors.kunyit.withValues(alpha: 0.18)
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant),
                          ),
                          child: Column(
                            children: [
                              Text(
                                timer.done ? str.t('timer_done') : timer.label,
                                style: const TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5),
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: timer.progress,
                                  minHeight: 6,
                                  backgroundColor: SelaraColors.kabut,
                                  color: SelaraColors.kunyit,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                        minimumSize: const Size(0, 48)),
                                    onPressed: () => setState(() {
                                      if (timer.running) {
                                        timer.pause();
                                      } else {
                                        if (timer.done) timer.reset();
                                        timer.start();
                                        _ensureTicker();
                                      }
                                    }),
                                    icon: Icon(timer.running
                                        ? Icons.pause
                                        : Icons.play_arrow),
                                    label: Text(timer.running
                                        ? str.t('timer_pause')
                                        : (timer.remainingSeconds <
                                                timer.totalSeconds
                                            ? str.t('timer_resume')
                                            : str.t('timer_start'))),
                                  ),
                                  const SizedBox(width: 10),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 48)),
                                    onPressed: () =>
                                        setState(() => timer.reset()),
                                    child: Text(str.t('timer_reset')),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  if (i > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => i--),
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16))),
                        child: Text(str.t('prev')),
                      ),
                    ),
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () {
                        if (last) {
                          Navigator.of(context).pop();
                        } else {
                          setState(() => i++);
                        }
                      },
                      child: Text(last ? str.t('done_cooking') : str.t('next')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
