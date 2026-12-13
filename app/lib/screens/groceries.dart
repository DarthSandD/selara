import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine.dart';
import '../format.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'parity_screens.dart';

class GroceriesScreen extends StatelessWidget {
  final AppState state;
  const GroceriesScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final items = groceryList(state.plan, state.setup,
        custom: state.customGroceries,
        qtyOverrides: state.groceryQtyOverrides,
        removed: state.groceryRemoved,
        have: state.groceryHave);
    if (items.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(str.t('empty_groceries'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      );
    }
    final checked =
        items.where((i) => state.checkedItems.contains(i.ingredient.id)).length;
    final total =
        items.where((i) => !i.have).fold(0.0, (a, i) => a + i.estPrice);
    final aisles = Aisle.values
        .where((a) => items.any((i) => i.ingredient.aisle == a))
        .toList();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(str.t('groceries_title'),
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              '${items.length} ${str.t('items')} · ${state.setup.store} · ${str.t('groceries_sub')}',
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(str.t('estimate'),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(money(total, state.currency),
                          style: const TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SmoothProgress(
                    value: items.isEmpty ? 0 : checked / items.length,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text('$checked/${items.length} ${str.t('checked_progress')}',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6))),
                ],
              ),
            ),
            for (final aisle in aisles) ...[
              SectionLabel(str.aisleName(aisle.name).toUpperCase()),
              for (final item
                  in items.where((i) => i.ingredient.aisle == aisle))
                _ItemRow(state: state, item: item),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _addItem(context),
              icon: const Icon(Icons.add),
              label: Text(str.t('add_item')),
            ),
            const SizedBox(height: 16),
            OrderOnlineCard(state: state),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ShareScreen(state: state))),
              icon: const Icon(Icons.ios_share),
              label: Text(str.t('share_household')),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _checkoutSheet(context, total),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(str.t('checkout')),
            ),
            const SizedBox(height: 10),
            Text(str.t('estimate_note'),
                style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }

  void _addItem(BuildContext context) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.str.t('add_item')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: InputDecoration(labelText: state.str.t('item_name'))),
          TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Qty')),
          TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: state.lang == 'id'
                      ? 'Perkiraan harga total (Rp)'
                      : 'Estimated total price (Rp)')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(state.str.t('back'))),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              state.update(() => state.customGroceries.add(CustomGrocery(
                    id: 'grocery-${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    qty: double.tryParse(qtyCtrl.text) ?? 1,
                    estPrice: double.tryParse(
                            priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
                        0,
                  )));
              Navigator.pop(ctx);
            },
            child: Text(state.str.t('add_item')),
          ),
        ],
      ),
    );
  }

  void _checkoutSheet(BuildContext context, double estimate) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CheckoutSheet(state: state, estimate: estimate),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final AppState state;
  final GroceryItem item;
  const _ItemRow({required this.state, required this.item});

  @override
  Widget build(BuildContext context) {
    final done = state.checkedItems.contains(item.ingredient.id);
    return InkWell(
      onLongPress: () => _itemMenu(context),
      onTap: () => state.update(() {
        done
            ? state.checkedItems.remove(item.ingredient.id)
            : state.checkedItems.add(item.ingredient.id);
      }),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: done ? SelaraColors.daunMuda : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: done
                      ? SelaraColors.daunMuda
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: 2,
                ),
                boxShadow: done
                    ? [
                        BoxShadow(
                          color:
                              SelaraColors.daunMuda.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                          spreadRadius: -2,
                        ),
                      ]
                    : const [],
              ),
              child: AnimatedScale(
                scale: done ? 1 : 0.4,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: AnimatedOpacity(
                  opacity: done ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  child:
                      const Icon(Icons.check, size: 18, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done
                      ? Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.45)
                      : null,
                ),
                child: Text(
                    '${item.ingredient.name(state.lang)} · ${qtyLabel(item.qty, item.ingredient.unit)}${item.have ? ' · ${state.str.t('already_have')}' : ''}'),
              ),
            ),
            if (item.have)
              Text(state.str.t('already_have'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: SelaraColors.pandan))
            else
              Text(moneyShort(item.estPrice, state.currency),
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: done ? 0.45 : 0.8))),
          ],
        ),
      ),
    );
  }

  void _itemMenu(BuildContext context) {
    final str = state.str;
    final id = item.ingredient.id;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.exposure),
            title: Text(state.lang == 'id' ? 'Ubah jumlah' : 'Edit quantity'),
            onTap: () {
              Navigator.of(ctx).pop();
              _editQty(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text(str.t('already_have')),
            onTap: () {
              state.update(() {
                state.groceryHave.contains(id)
                    ? state.groceryHave.remove(id)
                    : state.groceryHave.add(id);
                for (final c in state.customGroceries) {
                  if (c.id == id) c.have = state.groceryHave.contains(id);
                }
              });
              Navigator.of(ctx).pop();
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(str.t('remove')),
            onTap: () {
              state.update(() {
                state.groceryRemoved.add(id);
                state.customGroceries.removeWhere((c) => c.id == id);
              });
              Navigator.of(ctx).pop();
            },
          ),
        ]),
      ),
    );
  }

  void _editQty(BuildContext context) {
    final ctrl = TextEditingController(text: item.qty.toString());
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.ingredient.name(state.lang)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration:
              InputDecoration(labelText: 'Qty (${item.ingredient.unit})'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(state.str.t('back'))),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
              if (v != null && v >= 0) {
                state.update(
                    () => state.groceryQtyOverrides[item.ingredient.id] = v);
              }
              Navigator.pop(ctx);
            },
            child: Text(state.str.t('save_recipe')),
          ),
        ],
      ),
    );
  }
}

class _CheckoutSheet extends StatefulWidget {
  final AppState state;
  final double estimate;
  const _CheckoutSheet({required this.state, required this.estimate});

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  final amountCtrl = TextEditingController();
  final qrisCtrl = TextEditingController();
  CheckoutRecord? result;

  double? get actual {
    final digits = amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? null : double.parse(digits);
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final str = st.str;
    final r = result;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            20, 4, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(str.t('checkout'),
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(str.t('checkout_sub'),
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6))),
            const SizedBox(height: 18),
            if (r == null) ...[
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                  labelText: str.t('actual_total'),
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qrisCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: str.t('paste_qris'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onChanged: (v) {
                  final parsed = parseQrisPayload(v);
                  if (parsed.amount != null) {
                    amountCtrl.text = parsed.amount!.round().toString();
                    setState(() {});
                  }
                },
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: actual == null
                    ? null
                    : () {
                        final merchant =
                            parseQrisPayload(qrisCtrl.text).merchant;
                        st.recordCheckout(actual!, merchant: merchant);
                        setState(() => result = st.history.first);
                      },
                child: Text(str.t('save_checkout')),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF1E3325)
                      : SelaraColors.kabut,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(str.t('est_vs_actual'),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Text(
                      '${money(r.estimate, st.currency)} → ${money(r.actual, st.currency)}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      r.diff > 0
                          ? '${str.t('you_saved')} ${money(r.diff, st.currency)}'
                          : r.diff < 0
                              ? '${str.t('you_paid_more')} ${money(-r.diff, st.currency)}'
                              : str.t('spot_on'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: SelaraColors.pandan),
                    ),
                    if (r.merchant != null) ...[
                      const SizedBox(height: 6),
                      Text(r.merchant!,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(str.t('done_cooking')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
