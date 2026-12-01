# Codex card pilots, round 2 (2026-11-29)

Paste everything below the line into Codex. It follows
[the art fixes report](2026-11-29-codex-art-fixes-report.md). The owner reviewed that job:
the 128 px intents, the round 2 battle backgrounds and the `sustained_assault` poster pass, and
hero option 3 (dispatch half-cape) is the chosen design. The four card pilots are rejected, and
this job redoes them.

---

You are redrawing four pilot card illustrations for this Godot card game. Work without stopping
to ask. If an item still fails after three tries, keep the best attempt, note it in the report and
go on.

## Why round 1 was rejected

- **The cards lost their meaning.** `strike` ("Shoot") became a boxing glove, and
  `weak_strike` became a sad dummy in a boxing ring. A card picture must show what the card does.
- **The dummies were a mistake in our brief.** Drop the crash-test dummy and every other stand-in
  target.
- **The rendering drifted:** spotlights, soft gradients and glossy reflections. The roster style
  has none of them.

## The new direction, from Slay the Spire 2

The owner asked us to study Slay the Spire 2's card portraits. A local study board is at
`tmp/sts2_ref/sts2-card-portraits-study.png`. It is copyrighted reference material: look at it
to understand the principles below, but **never attach it to an image generation and never copy
a composition, weapon, character or effect from it.** Its robot character, the Defect, shows how
a robot hero's tech cards work. What we take from it:

1. **The subject is the hero's own weapon, hand or effect, in extreme close-up.** Strike is the
   weapon itself or the hero's fist. Defend is the hero's shield taking the hits. Tech cards show
   the robot's own hand holding or doing the thing.
2. **The background is an abstract colour field, not a place.** Two to four big flat diagonal
   swoosh or band shapes and a few radiating speed or energy streaks, in one colour family per
   card type.
3. **No target.** The action reads without a victim.
4. **Big diagonal composition.** The subject fills about 60–85% of the frame, is cropped by the
   frame edges, and moves along a diagonal.

## Rules for our version

- **Weapon:** Bill's gun is now a pure company laser pistol, not a revolver (owner,
  2026-11-29). Use the pistol from `docs/art/previews/codex-2026-11-29-laser-pistol.png` if it
  exists; otherwise draw it as described in `docs/handoffs/2026-11-29-codex-laser-charge-art-prompt.md`
  section A.

- **Hand:** when the action needs a hand, a forearm of Bill's chosen design (hero option 3 in
  `docs/art/previews/codex-2026-11-29-hero-options.png`) enters from a frame edge: off-white
  rounded plastic, round joints, the mint band. Only the forearm and hand, never his face, hat,
  eye or body.
- **Background colour by card type:** attack is a crimson-to-red field; skill is a teal-to-blue
  field; power is an indigo-to-purple field. Build each field from flat bands with hard edges,
  not soft gradients.
- **No location:** no lab, desert, sky, buttes, floor or furniture.
- **Line and colour:** the roster's warm near-black wobbly outline and two flat tones per
  material, plus at most one hard highlight band on plastic or metal. Effects such as a muzzle
  flash, sparks or a shield barrier are bold flat shapes in bright colours. No spotlights, glow
  blur, glossy reflections, texture or hatching.
- **Card gate:** 512×320 RGB, no text or UI, one primary action and one subject (`AGENTS.md`).
- Attach two roster frames (`rust_brute_attack_0`, `wasteland_killer_attack_0`) and the hero
  option 3 crop to every generation.

## The four pilots

| Card | What it does | Picture |
|---|---|---|
| `strike` (Shoot) | Deal 3 damage | The robot hand fires the laser pistol toward screen right; one teal muzzle flash and a laser bolt. Attack red field. |
| `defend` (Defend) | Gain 5 Block | The robot forearm raises a teal hexagon shield emitter; two bullets glance off the barrier. Skill teal field. |
| `hot_swap` (Hot Swap) | Draw 2 cards | The robot hand snaps a fresh power cell into the laser pistol's grip; the spent cell flies out. Skill teal field. |
| `weak_strike` (Weakening Shot) | Deal 4 damage, apply 1 Weak | The laser pistol fires one bolt that trails a sickly purple wisp (the Weak status). Attack red field, with the purple accent. |

Write each to `docs/art/previews/codex-2026-11-29-card-pilots-r2/<card>.png`. Do not overwrite
the files in `battle_scene/assets/images/cards/player/`.

## Checks

Regenerate, up to three tries, if any fails:

- It shows the card's own action at a glance, with no target.
- The background is an abstract field in the right type colour, with no location.
- The forearm matches hero option 3, and nothing else of Bill is visible.
- Outlines and flat tones as in `rust_brute_attack_0.png`; no soft gradients, spotlights or gloss.
- Shrunk to 180 px wide it still reads.

## Deliver

- `docs/art/previews/codex-2026-11-29-card-pilots-r2.png`: one row per card with the current
  card, the round 1 pilot and the round 2 pilot, then the four round 2 pilots at 180 px wide.
- Report `docs/handoffs/2026-11-29-codex-card-pilots-r2-report.md`: one line per file with done,
  retried or failed, and a short note on anything uncertain.
