# Codex job: Cowboy Bill's model sheet (2026-12-02)

Paste everything below the line into Codex. The rule it serves is "Model sheet first" in
[art-style-reference.md](../art-style-reference.md).

---

You are drawing one model sheet of Cowboy Bill for this Godot card game. Work without stopping to
ask. If a view still fails after three tries, keep the best attempt, note it in the report and go on.

## Why

Bill now exists in several drawings made at different times: the battle frames, the round-2 rig
parts, the portrait, the headshot and the map token. Round 1 of the rig parts came out as a
different model: front-on, with thin limbs and a big head. One sheet will lock his body,
proportions and colours, so every later Bill asset copies the sheet instead of guessing.

## Attach as image references

- `battle_scene/assets/images/heroes/cowboy_bill/idle/cowboy_bill_idle_0.png` (the master: match it)
- `battle_scene/assets/images/heroes/cowboy_bill/attack/cowboy_bill_attack_2.png`
- `docs/art/previews/codex-2026-12-01-bill-rig-parts-r2.png`
- `battle_scene/assets/images/enemies/rust_brute/attack/rust_brute_attack_0.png` and
  `battle_scene/assets/images/enemies/wasteland_killer/attack/wasteland_killer_attack_0.png` (line and flatness)

Never attach images from another game.

## The sheet

- **File:** `docs/art/cowboy-bill-model-sheet.png`, 2400 × 1600 PNG.
- **Background:** flat neutral grey `#8E9296`, with no floor, scenery, gradient or vignette.
- **Text:** none. No labels, arrows or numbers.
- **Ground line:** the three full-body views share one ground line and one scale. Bill stands about
  1000 px tall from boot sole to hat top.

Left two-thirds, three full-body views:

1. **Battle stance, three-quarter view turned to screen right.** This is `idle_0` redrawn at the larger
   size. Match its view, lean, head and hat size, chunky limbs, mitten hands, boots, cape and scarf.
   Use the round-2 ready pistol at belt height.
2. **Neutral stance, the same three-quarter view.** The pistol is holstered and the hands are open.
   Both arms hang a hand's width away from the body, and the boots stand a little apart. The torso,
   belt, buckle, holster and both hands must show with nothing overlapping them. This is the view
   the article's "A-pose" stands for: no limb merges into another.
3. **Strict side profile facing right,** in the neutral stance. It must show the hat brim and the
   depth of the cape.

Right third, details at about twice the scale of the full views:

- the head in three-quarter view with the three eye states (open, narrow, wide), sharing one lens centre;
- the hat from above and from the side, with the star;
- the company laser pistol in side view, with the forked ivory muzzle and the mint emitter;
- the open hand and the gun-grip hand;
- one boot from the side;
- a row of 8 to 10 flat colour chips for his main colours: shell ivory, joint dark, eye orange, hat tan,
  scarf red, cape teal, cape mint trim, belt brown, buckle gold and boot brown. The chips carry no labels.

## Style

- **Line and fill:** the roster line, flat fills with one broad shadow tone per material, and
  medium-low detail.
- **Clean company tech:** no patches, rust, tape or scratches on Bill or the pistol. He is clean
  company equipment wearing a western film costume.
- **Colour ratio:** about 60% ivory shell and tan costume as the base, 30% mid tones and 10% accent
  (the orange eye, the mint emitter and the gold buckle).
- **Banned treatments:** no gradients, glow halos or chrome sheen.
- **Identity:** exactly one large orange eye, no second eye and no mouth beyond what `idle_0` shows.

## Checks

Regenerate a view, up to three tries, if any of these fails:

- View 1 scaled to `idle_0`'s height and overlaid on it matches in silhouette within a few pixels.
- View 1, view 2 and view 3 share head size, hat size, limb thickness and boot size. Measure the hat
  width and the boot length in each view.
- All the colours on the chips are the colours actually used in the figures.
- Line weight and flatness match `rust_brute_attack_0.png` at the same character height.

## Deliver

- `docs/art/cowboy-bill-model-sheet.png`.
- `docs/art/previews/codex-2026-12-02-bill-model-sheet-check.png`: view 1 over `idle_0` at the same
  height, and the hat-width and boot-length measurements for the three views.
- Report `docs/handoffs/2026-12-02-codex-bill-model-sheet-report.md`:
  - the hex value of every colour chip;
  - the silhouette match of view 1 with `idle_0`;
  - one line per view saying done, retried or failed;
  - a short note on anything uncertain.
- Do not touch the runtime frames, the rig parts or `rig_parts.json`.
