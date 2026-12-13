# Selara vs NeatEat parity audit

Date: 13 Dec 2026. Darren asked for 1:1 NeatEat features. This table is the
honest version of 1:1: every NeatEat feature is either present, built in
this pass, or deliberately different/deferred with a stated reason. Selara
does not fake AI, cloud sync, ordering, or prices.

Status key: Have (already in Phase 1), Built 1.5 (this pass),
Different (deliberate product choice), Deferred (needs backend/account/
payment/legal work, not faked).

| NeatEat feature | Status | Evidence / notes |
|---|---|---|
| Store picker | Have | Onboarding step 1: Superindo, Indomaret, Alfamart, Pasar tradisional, Hypermart, Warung; store price factor in catalog.dart |
| Household adults/kids/portions | Have | Onboarding household counters |
| Meals selection | Have | Sarapan/siang/malam/camilan chips |
| Cooking days | Have | Day chips Senin-Minggu |
| Meal Prep Mode | Have | Toggle; engine repeats same dish per meal |
| Appliances/cookware selector | Built 1.5 | Onboarding step: kompor, wajan, kukusan, rice cooker, oven, air fryer, microwave, slow cooker; dishes declare equipment, engine filters |
| Diet preferences | Have | none/vegetarian/vegan/highProtein/halal |
| Vibe (quick/comfort/etc.) | Have | Vibe chips wired into scoring |
| Calorie/macro target | Built 1.5 | Onboarding calorie step (none/1600/1900/2200/2500 kcal per person/day), plan scoring + week/payoff display; macros labelled estimates |
| Allergies | Have | Avoid tags (seafood, nuts, dairy, egg, soy...) exclude dishes |
| Dislikes | Have | Same avoid mechanism (spicy, fried, coconut, beef...) |
| Pantry staples | Have | Pantry step; excluded from grocery list |
| Budget slider, live cost-per-serving | Have | Budget step with verdict in plain words |
| Generated weekly plan | Have | Deterministic budget-fitting engine, 64 Indonesian dishes |
| Payoff spent/saved | Have | "Minggu ini siap" estimate vs budget, leftover |
| Week view | Have | Day-by-day grid, large food photos |
| Dish swap | Have | One-tap swap, total recalculates; swap sheet |
| Recipe detail: ingredients | Have | Priced, scaled by servings, pantry marked |
| Recipe detail: macros | Have | Estimated kcal/protein/carbs/fat, labelled |
| Serving adjustment | Have | 1/2/4/6 porsi scaling |
| Step-by-step cook mode | Built 0.3.0 | One step at a time, progress, prev/next, per-step scaled quantities, local countdown timers; all 64 dishes have dish-specific steps (371 total), bumbu, tips, substitutions, storage; custom/imported dishes use their own steps |
| Grocery list grouped by aisle, per-item prices | Have | Aisle groups, estimated unit prices |
| Grocery add/edit/remove/already-have | Built 1.5 | Custom items, qty edit, remove, sudah-ada; totals recalc |
| Fridge scan (AI photo detection) | Different | Guided pantry check: attach fridge photo + checklist to mark staples. No on-device detection model is bundled, UI says so plainly. No fake AI. |
| Recipe import from URL | Built 1.5 | Fetch + HTML/JSON-LD extraction of title/ingredients/steps, honest failure message; imported dish usable in plan/swap |
| Recipe import from pasted text | Built 1.5 | Paste-text parser (title, bahan, langkah sections) |
| Add own recipe manually | Built 1.5 | Name, time, servings, ingredients, steps; persisted |
| Cookbooks/collections | Built 1.5 | Named collections, add/remove dishes, persisted |
| Favorites | Built 1.5 | Heart any dish, favorites filter, persisted |
| Recipe search | Have | Text search in Resep tab |
| Recipe filters incl. cookware | Built 1.5 | Meal, max time, tag, cookware, favorites-only filters |
| Nutrition goals | Built 1.5 | Calorie target above; daily average shown vs target |
| Cooked ratings/notes | Built 1.5 | Star rating + note per dish in detail, persisted |
| Household sharing | Different | Export plan+list as shareable text/code, import on another device via paste; grocery list share as text. No fake cloud sync. |
| Online grocery ordering | Different | Hand-off buttons to verified official routes (GrabMart for Indomaret/Alfamart/Hypermart/Superindo, Klik Indomaret, Alfagift). Selara does not place orders or take payment. Pasar/warung: none, stated. |
| Reminders | Different | Shopping/cooking reminder settings with in-app banner. OS notifications not claimed: plugin not wired/tested on device in this pass. |
| Photo credits | Built 1.5 | In-app credits screen from IMAGE_CREDITS.md (CC attribution) |
| Account / cloud sync | Deferred | Needs backend, auth, privacy/legal. Local-first stays; export/import covers device move honestly. |
| Premium subscription | Deferred | No hard paywall is a deliberate Selara difference. A paid tier needs store billing + a real offer; not faked. |
| Hard paywall after quiz | Different | Deliberately never. Plan is shown and usable free. |
| Price precision claims | Different | Estimates labelled, corrected by real QRIS/receipt total (estimate vs actual). NeatEat's weak point is Selara's edge. |
| US stores/recipes | Different | Indonesia first: pasar/warung, QRIS, Indonesian dishes, Bahasa. Global-ready architecture underneath. |

## Remaining gaps after Phase 1.5

- Real AI fridge detection: needs an on-device model + accuracy testing.
- Account/sync, household live sharing, premium: backend + billing work.
- OS push/local notifications: plugin + device permission testing.
- Live store prices and in-app ordering: partner/API access required.
- Camera QRIS scan: paste-payload recording exists; camera scan deferred.

| Food imagery | Built 0.4.0 | 62/64 dish images generated for Selara in consistent editorial style; bubur kacang hijau + buah potong still Wikimedia (generation rate limit), queued |
