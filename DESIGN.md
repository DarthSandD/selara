# Selara design plan

Stack applied: pstack-principles (Experience First, Exhaust the Design Space,
Prove It Works), frontend-design, design-loop. Note: pstack reference files are
absent from the local library copy (only SKILL.md index present), so principles
were applied from the index definitions.

## Subject
Indonesian home cooking on a weekly budget. Pasar in the morning, steam over
rice, pandan and turmeric, banana leaf, woven bakul basket, seven days, a
budget that fits. Audience: whoever cooks and shops for the household, phone
in one hand, often in a kitchen or a market aisle.

## Tokens (named, with jobs)
- Beras #F8F8F5 - app background. Warm-green white, never grey. Darren
  approved NeatEat-clean white; this keeps it but biases it toward leaf.
- Putih Daun #FFFFFF - surface for hero moments only (payoff, budget).
  Lists sit on Beras with hairline dividers, not card stacks.
- Pandan #0E5B3F - primary. Deep pandan leaf. Buttons, selected states,
  logo. Never as a wash behind everything.
- Daun Muda #1E9E57 - live accent. Progress, savings, check-off. The
  approved NeatEat green, tuned slightly deeper so it is ownable.
- Kunyit #E8A33D - turmeric amber. Sparingly: the grain dot in the logo,
  budget warnings, one highlight per screen at most.
- Tinta Daun #14201A - ink. Green-black, never #111.
- Kabut #E4EDE5 - mist divider/chip fill, green-biased.
- Dark: Malam Dapur #101613 bg, #1B231E surface, Pandan lifts to #2FA36B,
  Kunyit stays. Designed, not inverted.

## Type
Plus Jakarta Sans (an Indonesian typeface, fitting and already licensed in
the Darren Labs kit). Display: tight tracking -0.5, weight 800. Body 400/600.
Wordmark: lowercase "selara" weight 800, tracking -1, with the steam-S mark,
never a dot. Numbers tabular where money lives.

## Layout principles
- One primary action per screen, pinned bottom, thumb reach.
- Lists are rows with Kabut hairlines; cards reserved for payoff and budget
  hero so elevation means something. Radii vary by hierarchy: 24 hero,
  16 controls, 999 chips. No identical-card kit, no grey shadows: shadow is
  Pandan at 8% or none.
- Spacing rhythm 4/8/12/16/24/32. Headings tight, metadata quiet.
- Bottom nav labels always visible. Tap targets 48dp minimum.

## Signature element
The steam-S: a curl of steam rising from a bowl arc forms the letter S, with
one turmeric grain as its dot. It recurs as the seven-grain arc (seven days)
in onboarding progress and the payoff reveal. One motif, executed with
conviction, everything else quiet.

## Logo concepts (Exhaust the Design Space)
A. Steam-S over bowl arc. S = Selara, steam = hot home cooking, bowl = the
   meal. Works monochrome, at 24dp, in dark mode. Risk: bowl icons are
   common; the S-curl is the differentiator.
B. Seven grains arcing into a circle. Seven days, rice staple. Beautiful
   but reads as a loading spinner at small size and says nothing about
   cooking.
C. Bakul weave forming S. Distinctly Indonesian, but weave detail dies at
   app-icon size and reads busy in monochrome.
Winner: A, borrowing B's single grain as the turmeric dot. Clearest at icon
size, warmest, ownable, and the grain ties the seven-day story in.

## Dish tiles
Banana-leaf vein pattern (diagonal ribs) painted per protein category with a
fixed palette: ayam turmeric, ikan teal-pandan, daging terracotta, telur
amber, tahu-tempe kraft, sayur leaf green, sup clay. Category icon centered.
No emoji, no random gradients: same dish, same tile, every time.

## Self-audit against generic defaults
- Cream + serif + terracotta: rejected earlier by Darren; not used.
- SaaS-card kit: avoided via rows/hairlines, varied radii, green shadows.
- Gradient washes: only inside dish tiles as category color, patterned.
- ALL-CAPS eyebrows everywhere: day labels only, where sequence is real.
- Default sans wordmark with dot: replaced by steam-S mark + Jakarta Sans.
