import 'package:flutter/material.dart';

import 'models.dart';
import 'theme.dart';

/// Dish photo thumb (assets/food/DISH_ID.jpg, credits in
/// IMAGE_CREDITS.md). Falls back to the banana-leaf category tile if the
/// photo is missing or fails to decode.
class DishTile extends StatelessWidget {
  final Dish dish;
  final double size;
  const DishTile({super.key, required this.dish, this.size = 96});

  static String assetFor(Dish d) => 'assets/food/${d.id}.jpg';

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // NeatEat-style: photo leads the card. size is width, 4:3 crop.
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: size,
        height: size * 0.75,
        child: Image.asset(
          assetFor(dish),
          fit: BoxFit.cover,
          cacheWidth: (size * dpr).round(),
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stack) =>
              _PatternTile(dish: dish, size: size),
          frameBuilder: (context, child, frame, wasSync) =>
              frame == null ? _PatternTile(dish: dish, size: size) : child,
        ),
      ),
    );
  }
}

/// Full-width dish hero for the detail screen, 16:10, same fallback.
class DishHero extends StatelessWidget {
  final Dish dish;
  const DishHero({super.key, required this.dish});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Image.asset(
          DishTile.assetFor(dish),
          fit: BoxFit.cover,
          cacheWidth: 720,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stack) =>
              _PatternTile(dish: dish, size: 320),
        ),
      ),
    );
  }
}

/// Banana-leaf vein pattern in a fixed category palette. Fallback only.
class _PatternTile extends StatelessWidget {
  final Dish dish;
  final double size;
  const _PatternTile({required this.dish, required this.size});

  static ({Color bg, Color vein, IconData icon}) styleFor(Dish d) {
    final ing = d.ingredients.keys.toSet();
    if (ing.contains('ayam')) {
      return (
        bg: const Color(0xFFF3D9A4),
        vein: const Color(0xFFE0B45C),
        icon: Icons.dinner_dining_outlined
      );
    }
    if (ing.contains('daging') || ing.contains('bakso')) {
      return (
        bg: const Color(0xFFF0C9B8),
        vein: const Color(0xFFD98E6A),
        icon: Icons.restaurant_outlined
      );
    }
    if (ing
        .intersection({'ikan', 'lele', 'udang', 'cumi', 'teri'}).isNotEmpty) {
      return (
        bg: const Color(0xFFBFE0D8),
        vein: const Color(0xFF5FA893),
        icon: Icons.set_meal_outlined
      );
    }
    if (d.tags.contains('vegetarian')) {
      return (
        bg: const Color(0xFFCBE3C8),
        vein: const Color(0xFF6FA96B),
        icon: Icons.eco_outlined
      );
    }
    if (ing.intersection({'tempe', 'tahu'}).isNotEmpty) {
      return (
        bg: const Color(0xFFEAD9B8),
        vein: const Color(0xFFC4A15E),
        icon: Icons.grid_view_outlined
      );
    }
    if (ing.contains('telur') && d.meals.contains(MealType.breakfast)) {
      return (
        bg: const Color(0xFFF6E3B4),
        vein: const Color(0xFFE8A33D),
        icon: Icons.wb_sunny_outlined
      );
    }
    return (
      bg: const Color(0xFFF0D9C4),
      vein: const Color(0xFFC98A5A),
      icon: Icons.soup_kitchen_outlined
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = styleFor(dish);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: size,
        height: size * 0.75,
        child: CustomPaint(
          painter: _LeafVeinPainter(st.bg, st.vein),
          child: Center(
            child: Icon(st.icon,
                size: size * 0.44,
                color: SelaraColors.tintaDaun.withValues(alpha: 0.75)),
          ),
        ),
      ),
    );
  }
}

class _LeafVeinPainter extends CustomPainter {
  final Color bg;
  final Color vein;
  _LeafVeinPainter(this.bg, this.vein);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final p = Paint()
      ..color = vein.withValues(alpha: 0.55)
      ..strokeWidth = 1.6;
    // Banana-leaf ribs: diagonal parallel lines with a center spine.
    for (var i = -2; i < 8; i++) {
      final x = i * size.width / 5;
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.width * 0.45, 0), p);
    }
    final spine = Paint()
      ..color = vein.withValues(alpha: 0.8)
      ..strokeWidth = 2.4;
    canvas.drawLine(Offset(0, size.height), Offset(size.width, 0), spine);
  }

  @override
  bool shouldRepaint(_LeafVeinPainter old) => old.bg != bg;
}

/// Animated selectable chip. 48dp tall, clear selected state.
class SelaraChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const SelaraChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? SelaraColors.pandan
                : (dark ? SelaraColors.malamSurface : Colors.white),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? SelaraColors.pandan
                  : (dark ? const Color(0xFF2C3830) : SelaraColors.kabut),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check, size: 16, color: Colors.white),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Counter row with big steppers.
class CounterRow extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  const CounterRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 12,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget btn(IconData icon, VoidCallback? fn) => IconButton.filledTonal(
          onPressed: fn,
          icon: Icon(icon, size: 20),
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            backgroundColor:
                dark ? SelaraColors.malamSurface : SelaraColors.kabut,
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          btn(Icons.remove, value > min ? () => onChanged(value - 1) : null),
          SizedBox(
            width: 44,
            child: Text('$value',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          btn(Icons.add, value < max ? () => onChanged(value + 1) : null),
        ],
      ),
    );
  }
}

/// Bottom-pinned primary action. One per screen, always reachable.
class PrimaryAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  const PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(onPressed: onPressed, child: Text(label)),
            if (secondaryLabel != null)
              TextButton(
                onPressed: onSecondary,
                style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                child: Text(secondaryLabel!),
              ),
          ],
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
