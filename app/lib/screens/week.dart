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
import 'onboarding.dart';

class WeekScreen extends StatelessWidget {
  final AppState state;
  const WeekScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    if (state.plan.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GrainArc(filled: 0, size: 150),
                  const SizedBox(height: 16),
                  Text(str.t('empty_week'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => state.buildWeek(),
                    child: Text(str.t('build_week')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final total = state.totalEstimate;
    final left = state.setup.budget - total;
    final days = state.plan.map((s) => s.day).toSet().toList()..sort();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                const SelaraWordmark(size: 22),
                const Spacer(),
                IconButton(
                  tooltip: str.t('reshuffle'),
                  icon: const Icon(Icons.shuffle),
                  onPressed: () => state.buildWeek(reshuffle: true),
                ),
                IconButton(
                  tooltip: str.t('edit_setup'),
                  icon: const Icon(Icons.tune),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          OnboardingScreen(state: state, onDone: () {}),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              state.lang == 'id' ? 'Menu minggu ini' : 'This week\'s menu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: left >= 0
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF1E3325)
                        : SelaraColors.kabut)
                    : const Color(0xFFF7E3C2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.savings_outlined, color: SelaraColors.pandan),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${moneyShort(total, state.currency)} ${state.lang == 'id' ? 'dari' : 'of'} ${moneyShort(state.setup.budget, state.currency)}'
                      ' · ${left >= 0 ? '${str.t('leftover')} ${moneyShort(left, state.currency)}' : '${str.t('over')} ${moneyShort(-left, state.currency)}'}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
            if (state.reminderShopping || state.reminderCooking) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: SelaraColors.kunyit.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  const Icon(Icons.notifications_outlined,
                      color: SelaraColors.pandan),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${[
                        if (state.reminderShopping) str.t('reminder_shopping'),
                        if (state.reminderCooking) str.t('reminder_cooking'),
                      ].join(' · ')} · ${state.reminderTime}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ]),
              ),
            ],
            if (state.setup.calorieTarget > 0) ...[
              const SizedBox(height: 10),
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
            for (final day in days) ...[
              SectionLabel(str.dayName(day).toUpperCase()),
              for (final slot in state.plan.where((s) => s.day == day))
                _MealRow(state: state, slot: slot),
            ],
          ],
        ),
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  final AppState state;
  final PlanSlot slot;
  const _MealRow({required this.state, required this.slot});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final dish = dishById[slot.dishId]!;
    final cost = slotCost(dish, state.setup);
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => DishScreen(state: state, dish: dish, slot: slot),
      )),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            DishTile(dish: dish, size: 100),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      decoration:
                          slot.cooked ? TextDecoration.lineThrough : null,
                      color: slot.cooked
                          ? Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.45)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${str.mealName(slot.meal.name)} · ${dish.minutes} ${str.t('minutes')}',
                    maxLines: 2,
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(moneyShort(cost, state.currency),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => _showSwap(context),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      border: Border.all(color: SelaraColors.daunMuda),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.swap_horiz,
                            size: 15, color: SelaraColors.pandan),
                        const SizedBox(width: 4),
                        Text(str.t('swap'),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: SelaraColors.pandan)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSwap(BuildContext context) {
    final str = state.str;
    final alts = swapAlternatives(slot, state.setup, state.plan).take(8);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            Text(str.t('swap_title'),
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              state.lang == 'id'
                  ? 'Total minggu langsung dihitung ulang.'
                  : 'The week total recalculates instantly.',
              style: TextStyle(
                  color: Theme.of(ctx)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 12),
            for (final alt in alts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 80,
                leading: DishTile(dish: alt, size: 88),
                title: Text(alt.name,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                    '${alt.minutes} ${str.t('minutes')} · ${alt.kcal} kcal'),
                trailing: Text(
                    moneyShort(slotCost(alt, state.setup), state.currency),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                onTap: () {
                  state.swapSlot(slot, alt.id);
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
