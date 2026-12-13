import 'package:flutter/material.dart';

import '../logo.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// First-run intro: splash + 3 how-it-works steps, before the quiz.
/// Returning users never see it (AppState.introSeen / onboarded);
/// Profile can replay it for demo. No paywall, no account wall.
class IntroScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onDone;

  /// Test/demo entry point: 0 = splash, 1..3 = how-it-works steps.
  final int initialPage;
  const IntroScreen({
    super.key,
    required this.state,
    required this.onDone,
    this.initialPage = 0,
  });

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pages =
      PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  AppState get st => widget.state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _reveal.value = 1;
      } else {
        _reveal.forward();
      }
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    _reveal.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (MediaQuery.of(context).disableAnimations) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(page,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final str = st.str;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                  child: Row(
                    children: [
                      _LangToggle(state: st),
                      const Spacer(),
                      if (_page > 0)
                        TextButton(
                          onPressed: widget.onDone,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(64, 48),
                            foregroundColor:
                                Theme.of(context).colorScheme.onSurface,
                          ),
                          child: Text(str.t('skip'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      _SplashPage(
                        state: st,
                        reveal: _reveal,
                        onStart: widget.onDone,
                        onHow: () => _go(1),
                      ),
                      _StepPage(
                        state: st,
                        step: 0,
                        photo: 'assets/food/nasi-campur-ayam.jpg',
                        title: str.t('intro_step1_title'),
                        body: str.t('intro_step1_body'),
                        overlay: _BudgetOverlay(state: st),
                        onNext: () => _go(2),
                      ),
                      _StepPage(
                        state: st,
                        step: 1,
                        photo: 'assets/food/soto-ayam.jpg',
                        title: str.t('intro_step2_title'),
                        body: str.t('intro_step2_body'),
                        overlay: _ListOverlay(state: st),
                        onNext: () => _go(3),
                      ),
                      _StepPage(
                        state: st,
                        step: 2,
                        photo: 'assets/food/rendang.jpg',
                        title: str.t('intro_step3_title'),
                        body: str.t('intro_step3_body'),
                        overlay: _ActualOverlay(state: st),
                        onNext: widget.onDone,
                        last: true,
                      ),
                    ],
                  ),
                ),
                if (_page > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: _GrainDots(active: _page - 1),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LangToggle extends StatelessWidget {
  final AppState state;
  const _LangToggle({required this.state});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget seg(String lang, String label) {
      final selected = state.lang == lang;
      return Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: () => state.update(() => state.lang = lang),
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 40, minWidth: 52),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected
                  ? (dark ? SelaraColors.pandanDark : SelaraColors.pandan)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: selected
                      ? Colors.white
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.65),
                )),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: dark ? SelaraColors.malamSurface : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
            color: dark ? const Color(0xFF2C3830) : SelaraColors.kabut),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        seg('id', 'ID'),
        seg('en', 'EN'),
      ]),
    );
  }
}

/// Progress dots as grains: the seven-grain motif, three grains here.
class _GrainDots extends StatelessWidget {
  final int active;
  const _GrainDots({required this.active});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Transform.rotate(
              angle: -0.5,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: i == active ? 11 : 8,
                height: i == active ? 20 : 15,
                decoration: BoxDecoration(
                  color: i == active
                      ? (i == 2
                          ? SelaraColors.kunyit
                          : (dark
                              ? SelaraColors.pandanDark
                              : SelaraColors.pandan))
                      : (dark
                          ? const Color(0xFF2C3830)
                          : SelaraColors.kabut),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SplashPage extends StatelessWidget {
  final AppState state;
  final Animation<double> reveal;
  final VoidCallback onStart;
  final VoidCallback onHow;
  const _SplashPage({
    required this.state,
    required this.reveal,
    required this.onStart,
    required this.onHow,
  });

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.62);
    Animation<double> part(double begin, double end) => CurvedAnimation(
          parent: reveal,
          curve: Interval(begin, end, curve: Curves.easeOutCubic),
        );
    Widget rise(Animation<double> a, Widget child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
                .animate(a),
            child: child,
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        children: [
          const Spacer(flex: 2),
          rise(
            part(0, 0.55),
            Column(
              children: [
                const SelaraMark(size: 82),
                const SizedBox(height: 6),
                const Text('selara',
                    style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.2,
                        height: 1)),
                const SizedBox(height: 8),
                Text(str.t('tagline'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: muted)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          rise(part(0.15, 0.7), const _PhotoCollage()),
          const SizedBox(height: 20),
          rise(
            part(0.3, 0.9),
            Column(
              children: [
                Text(
                  str.t('intro_splash_headline'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  str.t('intro_splash_sub'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, height: 1.45),
                ),
              ],
            ),
          ),
          const Spacer(flex: 3),
          FilledButton(
            onPressed: onStart,
            child: Text(str.t('intro_start')),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: onHow,
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: Theme.of(context).colorScheme.onSurface,
            ),
            child: Text(str.t('intro_how'),
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

/// Three dish photos in an arch: center rendang floats highest in
/// front, sides tuck behind it with a slight tilt, so the trio reads
/// as placed with depth instead of pasted flat. Soft green-tinted
/// shadows and an inner edge vignette melt each crop into the
/// background. The seven-grain arc sits over the top.
class _PhotoCollage extends StatelessWidget {
  const _PhotoCollage();

  @override
  Widget build(BuildContext context) {
    Widget photo(String asset, double w, double h, double radius,
            double lift) =>
        PhotoFrame(
          radius: radius,
          shadows: (b) => SelaraShadows.collage(b, lift),
          vignette: 1.0,
          child: Image.asset(asset,
              width: w, height: h, fit: BoxFit.cover, cacheWidth: 480),
        );
    return SizedBox(
      height: 204,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            child: Opacity(opacity: 0.9, child: GrainArc(filled: 7, size: 210)),
          ),
          // Sides first (behind), tilted a touch, tucked under center.
          Positioned(
            left: 14,
            bottom: 8,
            child: Transform.rotate(
              angle: -0.035,
              child: photo('assets/food/gado-gado.jpg', 98, 130, 49, 0),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 8,
            child: Transform.rotate(
              angle: 0.035,
              child: photo('assets/food/soto-ayam.jpg', 98, 130, 49, 0),
            ),
          ),
          // Center last (front), strongest lift and shadow.
          Positioned(
            bottom: 0,
            child: photo('assets/food/rendang.jpg', 140, 168, 70, 1),
          ),
        ],
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  final AppState state;
  final int step;
  final String photo;
  final String title;
  final String body;
  final Widget overlay;
  final VoidCallback onNext;
  final bool last;
  const _StepPage({
    required this.state,
    required this.step,
    required this.photo,
    required this.title,
    required this.body,
    required this.overlay,
    required this.onNext,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.62);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              PhotoFrame(
                radius: 28,
                shadows: SelaraShadows.photoHero,
                vignette: 0.9,
                child: Image.asset(photo,
                    width: double.infinity,
                    height: 316,
                    fit: BoxFit.cover,
                    cacheWidth: 780),
              ),
              Positioned(left: 16, right: 16, bottom: -26, child: overlay),
            ],
          ),
          const SizedBox(height: 46),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 10),
          Text(body, style: TextStyle(color: muted, height: 1.5, fontSize: 15)),
          const Spacer(),
          FilledButton(
            onPressed: onNext,
            child: Text(last ? str.t('intro_start') : str.t('continue')),
          ),
        ],
      ),
    );
  }
}

class _OverlayCard extends StatelessWidget {
  final Widget child;
  const _OverlayCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: dark ? SelaraColors.malamSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: SelaraColors.pandan.withValues(alpha: dark ? 0.25 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _BudgetOverlay extends StatelessWidget {
  final AppState state;
  const _BudgetOverlay({required this.state});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return _OverlayCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(str.t('budget'),
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: muted)),
                const Text('Rp500.000',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(str.t('cost_per_serving'),
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: muted)),
              const Text('Rp10.417',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: SelaraColors.daunMuda)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ListOverlay extends StatelessWidget {
  final AppState state;
  const _ListOverlay({required this.state});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    Widget row(String name, String price) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              const Icon(Icons.check_circle,
                  size: 17, color: SelaraColors.daunMuda),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w700))),
              Text(price, style: TextStyle(color: muted, fontSize: 13)),
            ],
          ),
        );
    return _OverlayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(str.t('groceries_title'),
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          row(state.lang == 'en' ? 'Chicken 1.5 kg' : 'Ayam 1,5 kg', 'Rp96rb'),
          row(state.lang == 'en' ? 'Tempeh, 2 blocks' : 'Tempe 2 papan',
              'Rp12rb'),
          row(state.lang == 'en' ? 'Bean sprouts' : 'Tauge 300 gram', 'Rp6rb'),
        ],
      ),
    );
  }
}

class _ActualOverlay extends StatelessWidget {
  final AppState state;
  const _ActualOverlay({required this.state});

  @override
  Widget build(BuildContext context) {
    final str = state.str;
    final muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    Widget col(String label, String value, {Color? color}) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: muted)),
              Text(value,
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
        );
    return _OverlayCard(
      child: Row(
        children: [
          col(str.t('estimate'), 'Rp412.000'),
          col(str.t('actual_total'), 'Rp398.500',
              color: SelaraColors.daunMuda),
        ],
      ),
    );
  }
}
