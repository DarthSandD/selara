import 'package:flutter/material.dart';

import '../engine.dart';
import '../format.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Dish detail: serving scaling, priced ingredients, estimated macros,
/// step-by-step cook mode. Steps are method-templated starter guidance.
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

  List<String> steps() {
    if (widget.dish.customSteps.isNotEmpty) return widget.dish.customSteps;
    final id = widget.state.lang == 'id';
    final name = widget.dish.name;
    return switch (widget.dish.method) {
      'goreng' => id
          ? [
              'Siapkan semua bahan $name. Cuci, potong, dan tiriskan sampai kering supaya tidak meletup.',
              'Bumbui bahan utama, diamkan 10 menit biar meresap.',
              'Panaskan minyak dengan api sedang. Goreng sampai matang dan berwarna keemasan, jangan terlalu sering dibalik.',
              'Angkat dan tiriskan. Sajikan hangat dengan nasi dan sambal bila suka.',
            ]
          : [
              'Prep everything for $name. Wash, cut, and drain well.',
              'Season the main ingredient and rest 10 minutes.',
              'Heat oil over medium heat. Fry until cooked and golden.',
              'Drain and serve warm with rice.',
            ],
      'santan' => id
          ? [
              'Haluskan bumbu $name, tumis sampai harum dan minyaknya keluar.',
              'Masukkan bahan utama, aduk sampai berubah warna.',
              'Tuang santan, masak api kecil sambil diaduk perlahan supaya tidak pecah.',
              'Masak sampai empuk dan kuah mengental. Koreksi garam, sajikan.',
            ]
          : [
              'Blend and saute the spice paste until fragrant.',
              'Add the main ingredient and stir until it changes color.',
              'Pour in coconut milk; simmer gently, stirring so it does not split.',
              'Cook until tender and thick. Season and serve.',
            ],
      'sup' || 'rebus' => id
          ? [
              'Didihkan air, masukkan bumbu aromatik untuk $name.',
              'Masukkan bahan yang paling lama matang lebih dulu.',
              'Masak sampai empuk, masukkan sayuran terakhir supaya tetap segar.',
              'Koreksi garam dan asam. Sajikan panas.',
            ]
          : [
              'Boil water with the aromatics for $name.',
              'Add the slowest-cooking ingredients first.',
              'Simmer until tender; add vegetables last.',
              'Season to taste and serve hot.',
            ],
      'kukus' => id
          ? [
              'Campur bahan $name dengan bumbu sampai rata.',
              'Bungkus atau masukkan ke wadah tahan panas.',
              'Kukus 25-35 menit sampai matang dan harum.',
              'Sajikan hangat dengan nasi.',
            ]
          : [
              'Mix everything for $name with the seasoning.',
              'Wrap or place in a heatproof dish.',
              'Steam 25-35 minutes until cooked and fragrant.',
              'Serve warm with rice.',
            ],
      'bakar' => id
          ? [
              'Bumbui bahan $name, diamkan minimal 20 menit.',
              'Bakar di atas api sedang, olesi bumbu/kecap berkala.',
              'Balik sekali sampai matang merata dan ada aroma bakaran.',
              'Sajikan dengan sambal dan lalapan.',
            ]
          : [
              'Marinate $name for at least 20 minutes.',
              'Grill over medium heat, basting as it cooks.',
              'Turn once, until cooked through with charred edges.',
              'Serve with sambal and fresh vegetables.',
            ],
      _ => id
          ? [
              'Siapkan bahan $name, iris bumbu aromatik.',
              'Tumis bumbu sampai harum, masukkan bahan utama.',
              'Masak dengan api sedang-besar sampai matang, aduk cepat.',
              'Koreksi rasa, sajikan hangat dengan nasi.',
            ]
          : [
              'Prep $name and slice the aromatics.',
              'Saute aromatics until fragrant, add the main ingredient.',
              'Stir-fry over medium-high heat until cooked.',
              'Season and serve warm with rice.',
            ],
    };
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

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    final d = widget.dish;
    final lines = scaledIngredients(d, st.setup, servings);
    final total =
        lines.where((l) => !l.inPantry).fold(0.0, (a, l) => a + l.estPrice);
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
              '${d.minutes} ${str.t('minutes')} · ${moneyShort(total, st.currency)} ${st.lang == 'id' ? 'perkiraan' : 'estimated'}',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 20),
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
            const SizedBox(height: 20),
            Row(
              children: [
                for (final m in [
                  ('${d.kcal}', 'kcal'),
                  ('${d.proteinG}g', 'protein'),
                  ('${d.carbsG}g', st.lang == 'id' ? 'karbo' : 'carbs'),
                  ('${d.fatG}g', st.lang == 'id' ? 'lemak' : 'fat'),
                ])
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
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
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                          Text(m.$2,
                              style: TextStyle(
                                  fontSize: 11.5,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.55))),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(str.t('macros_note'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5))),
            SectionLabel(str.t('ingredients').toUpperCase()),
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l.ing.name(st.lang)} · ${qtyLabel(l.qty, l.ing.unit)}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: l.inPantry
                              ? Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.45)
                              : null,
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
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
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
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CookScreen(state: st, dish: d, steps: steps()),
        )),
      ),
    );
  }
}

/// One step at a time, large type, kitchen-proof.
class CookScreen extends StatefulWidget {
  final AppState state;
  final Dish dish;
  final List<String> steps;
  const CookScreen(
      {super.key,
      required this.state,
      required this.dish,
      required this.steps});

  @override
  State<CookScreen> createState() => _CookScreenState();
}

class _CookScreenState extends State<CookScreen> {
  int i = 0;

  @override
  Widget build(BuildContext context) {
    final str = widget.state.str;
    final last = i == widget.steps.length - 1;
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
                  Text('${i + 1}/${widget.steps.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (i + 1) / widget.steps.length,
                  minHeight: 6,
                  backgroundColor: SelaraColors.kabut,
                  color: SelaraColors.daunMuda,
                ),
              ),
              const Spacer(),
              Text('${str.t('step')} ${i + 1}',
                  style: const TextStyle(
                      color: SelaraColors.pandan,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6)),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: Text(
                  widget.steps[i],
                  key: ValueKey(i),
                  style: const TextStyle(
                      fontSize: 27,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4),
                ),
              ),
              const Spacer(),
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
                        child: Text(str.t('back')),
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
