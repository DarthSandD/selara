# Selara: Menu & Belanja Seminggu

Selera jalan, budget selaras.

Weekly meal planner, Indonesia first, global-ready. Budget in, week of
meals out, one priced grocery list, honest estimate-versus-actual after
checkout. Separate app from Saku; Saku is untouched.

## Run

```bash
cd app
flutter pub get
flutter analyze
flutter test
flutter run            # on a connected phone
flutter build apk --debug
```


Screenshot tests:

```bash
flutter test --update-goldens test/screenshots_test.dart
# PNGs land in app/test/goldens/
```

## What Phase 1 includes

- 5-step setup with progress bar and pre-selected defaults: store
  (Superindo, Indomaret, Alfamart, Pasar tradisional, Hypermart, Warung),
  household/portions/meals/cooking days/meal prep, diet/vibe/avoidances,
  pantry staples, budget slider with live cost-per-serving math and a
  plain-words verdict.
- Deterministic plan engine (seeded, testable, no fake AI claims) over a
  64-dish Indonesian starter pack. Fits budget when possible, says so
  honestly when not.
- Payoff screen: estimate, budget, leftover, item count, estimate note.
- Week grid with one-tap swap (recalculates total), reshuffle, cooked marks.
- Dish detail (0.3.0): hero, total/prep/cook time, difficulty, servings,
  kcal summary, equipment chips, scaled priced ingredients with check-off
  and kitchen quantities (sdm/sdt/siung equivalents), bumbu components,
  nutrition incl. fiber, numbered dish-specific steps, tips, substitutions,
  storage/reheat. All 64 dishes carry real recipes (371 steps, avg 5.8 per
  dish, Bahasa + English), quantities per serving matching the catalog.
- Cook mode: one step at a time, progress, prev/next, scaled quantities
  used in the current step, built-in countdown timers with haptic ring
  for timed steps.
- Grocery list: combined, grouped by aisle, per-item estimated price,
  pantry excluded, check-off with progress.
- Checkout: manual total entry or paste a QRIS payload (amount + merchant
  parsed). Estimate vs actual shown and stored in local history.
  No camera scanning in Phase 1, and the UI does not pretend otherwise.
- Local-first persistence (shared_preferences JSON). No account, no server.
- Bahasa Indonesia first, English wired. Currency IDR default, MYR/SGD/USD
  indicative conversion. Dark mode designed (Malam Dapur), not inverted.

## Identity

Steam-S logo (steam curl over a bowl arc, turmeric grain dot), seven-grain
arc motif, Plus Jakarta Sans, Pandan/Kunyit/Beras tokens. See DESIGN.md.

## Honest limits

- Prices and macros are estimates, labelled as such, corrected by the real
  checkout total. No maintained live price table yet.
- Recipes are written home-cook guidance with per-serving quantities;
  they have not been kitchen-tested dish by dish yet.
- No camera QRIS scan, no sync, no sharing, no paywall in Phase 1.
- Name collision checks (trademark, stores, handles) still required before
  public commitment. selara.app is held by an unrelated AI assistant.

## More features

Added: cookware onboarding step wired into dish
filtering, calorie target step wired into plan scoring with week/payoff
average, favorites, cookbooks/collections, recipe search filters (meal,
max time, tag, cookware, favorites), recipe import from URL (JSON-LD +
section fallback, honest failure) and pasted text, manual own recipe,
guided fridge check (photo attach + checklist, no fake AI detection),
household sharing via copyable SELARA1 code + grocery list text export,
grocery custom items / qty edit / remove / already-have with recalculated
totals, cooked ratings and notes, in-app reminder settings with banner
(OS notifications not claimed), verified official store hand-off links
(GrabMart, Klik Indomaret, Alfagift; pasar/warung stated as none), and an
in-app photo credits screen. Imported/custom dishes join plan, swap,
groceries, and search. Still deliberately different: no hard paywall,
honest price estimates corrected by real total, Indonesia-first content.
Deferred, not faked: account/cloud sync, premium billing, real AI fridge
detection, live prices/in-app ordering, camera QRIS scan.

## First-run intro

Before the setup quiz, first run opens with a splash (steam-S reveal,
wordmark, tagline "Selera jalan, budget selaras.", arched collage of dish photos under the seven-grain arc, ID/EN toggle, primary CTA
"Buat menu semingguku", secondary "Lihat cara kerja") and three
swipeable how-it-works steps with product overlay cards: set the weekly
budget (live cost-per-serving), menu + priced grocery list build
themselves, shop once and record the real total (estimate vs actual).
Lewati (skip) is always available on the steps; grain-shaped progress
dots; last step goes straight into the quiz. Returning users skip the
intro automatically (persisted `introSeen` flag; onboarded users skip
even without it). Profile has "Lihat intro lagi" to replay it for demo.
Dark mode designed (Malam Dapur), reveal motion respects reduced-motion,
no paywall and no account wall. Screenshots:
screenshots/selara-intro-*-v4.png.


## Install note

Selara is currently distributed as an Android APK by Darren Labs. If you are moving from a build older than 0.4.2, uninstall the old app first; local app data will be lost. Builds from 0.4.2 onward install over each other.

## Food imagery

All 64 of 64 dish images generated for Selara in one consistent natural,
rich editorial style matching the approved rendang hero (ceramic
bowl/plate, banana leaf, window light), 720x540 JPEG, asset pack about
3.9 MB. See IMAGE_CREDITS.md.

## Support

Selara is maintained by Darren Labs. Use [GitHub Issues](https://github.com/DarthSandD/selara/issues) for bugs and feature requests. For Darren Labs projects and contact routes, see [darrenlabs.pages.dev](https://darrenlabs.pages.dev/).
