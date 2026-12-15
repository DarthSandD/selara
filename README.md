# Selara: Menu & Belanja Seminggu

Selera jalan, budget selaras.

Weekly meal planner, Indonesia first, global-ready. Budget in, week of
meals out, one priced grocery list, honest estimate-versus-actual after
checkout. Separate app from Saku; Saku is untouched.

## Run

```bash
cd ~/workspace/selara-flutter/app
flutter pub get
flutter analyze
flutter test
flutter run            # on a connected phone
flutter build apk --debug
```

APK via CI: `.github/workflows/build-apk.yml` is prepared (analyze, test,
debug APK artifact, Flutter 3.47.7 / Java 17 pinned to match local). It runs
on the public GitHub repo DarthSandD/selara; first green APK build 13 Dec 2026 (run 49068849181). Local
APK builds in the Muse VM fail because the Gradle daemon dies on client
connect in this environment, verified 13 Dec 2026, so CI is the APK route.

Screenshots (design-loop evidence, phone width 390x844):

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

## Phase 1.5: NeatEat feature parity (13 Dec 2026)

Full audit in PARITY.md. Added: cookware onboarding step wired into dish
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

## First-run intro (13 Dec 2026)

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

## Repo, CI, and APK (13 Dec 2026)

Public repo: https://github.com/DarthSandD/selara (made public 13 Dec 2026 at Darren's approval for free Actions minutes)
CI (.github/workflows/build-apk.yml) runs flutter analyze, flutter test,
flutter build apk --debug, and flutter build apk --release --split-per-abi
on push to main and on manual dispatch, uploading the selara-debug-apk and
selara-release-arm64-apk artifacts.

Debug signing is pinned: one debug keystore is stored base64-encoded in
the repo secret DEBUG_KEYSTORE_B64 and decoded to ~/.android/debug.keystore
in CI before building, so every CI APK shares one signature and installs
over the previous one. The keystore itself is never committed; a local
backup lives in .signing/ (gitignored). If the secret is ever lost,
restore it from that backup before building, or phones will refuse
install-over and users must uninstall first. Since 0.4.2 (16 Dec 2026) the
release APK is signed with this same pinned debug key, configured in
app/android/app/build.gradle.kts from the CI-decoded keystore and env
passwords, so the smaller release build installs over the debug builds
already on Darren's phone. Honest limit: this is a sideload continuity
key, not a store key; a Play Store submission would need a real upload
key and a signing migration later. Release builds run R8 minify and
resource shrinking with the keep rules in proguard-rules.pro.

Status 13 Dec 2026: CI green, APK built. Run 49068849181 passed analyze,
54/54 tests, and assembleDebug, uploading the selara-debug-apk artifact.
Downloaded and verified: releases/Selara-0.2.0-debug.apk, 155 MB debug
fat APK, package com.darrenlabs.selara, versionName 0.2.0 (0.2.0+2),
sha256 087379977061a54a2c1dc16795d581d93b6b8935097dccbe433344085f9c2365.
Two CI fixes landed on the way: golden tests tolerate 1% pixel diff for
cross-machine font rendering (app/test/flutter_test_config.dart), and
Gradle heap raised to 4g after JetifyTransform ran out of Java heap.
Earlier private-repo runs were blocked by Actions billing/minutes
(2,000/2,000, reset 1 Jan 2027); making the repo public resolved it.

Signing verification 16 Dec 2026: cert fingerprints checked across all
releases. Builds 0.2.0-0.4.1 each carry a DIFFERENT certificate: the
restored keystore was not actually picked up by the default debug signing
config, so CI generated a fresh key per run and install-over between
those versions would be refused. 0.4.2 fixes this with an explicit
signing config; its debug and release APKs share the pinned keystore
certificate (SHA256 edfec89d...), verified against .signing/debug.keystore.
Consequence: installing 0.4.2 over 0.4.1 or earlier requires uninstalling
the old app first (local app data is lost). From 0.4.2 onward install-over
works. Release arm64 APK: releases/Selara-0.4.2-release-arm64.apk,
23,678,199 bytes (about 23 MB vs 161 MB debug fat APK), package
com.darrenlabs.selara, versionName 0.4.2, versionCode 2006 (split-ABI
offset), CI run 49626909817 green.

## Food imagery (0.4.0-0.4.2, 13-16 Dec 2026)

All 64 of 64 dish images generated for Selara in one consistent natural,
rich editorial style matching the approved rendang hero (ceramic
bowl/plate, banana leaf, window light), 720x540 JPEG, asset pack about
3.9 MB. The final two, bubur kacang hijau and buah potong, were generated
16 Dec 2026 after an earlier rate limit. See IMAGE_CREDITS.md.
