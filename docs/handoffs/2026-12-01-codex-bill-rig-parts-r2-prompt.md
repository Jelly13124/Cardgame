# Codex job: Bill's rig parts, round 2 (2026-12-01)

Paste everything below the line into Codex. Round 1 is
[2026-12-01-codex-bill-rig-parts-prompt.md](2026-12-01-codex-bill-rig-parts-prompt.md) and its
[report](2026-12-01-codex-bill-rig-parts-report.md).

---

You are repainting Cowboy Bill's rig parts for this Godot card game. Work without stopping to ask.
If a part still fails after three tries, keep the best attempt, note it in the report and go on.

## Why round 2

Round 1 was technically clean: the manifest rebuilt the rest pose exactly, and no joint showed a
gap. Claude rigged it (`ui/battle/hero_rig.gd`). Next to the owner's earlier prototype, which was
cut straight out of `idle_0`, the owner preferred the prototype's look. Round 1's Bill reads as a
different model:

- **Too front-on.** The head, torso and legs face the viewer, and the legs stand symmetric. The
  game's Bill (`battle_scene/assets/images/heroes/cowboy_bill/idle/cowboy_bill_idle_0.png`) is a
  three-quarter view turned to screen right, with a slight forward lean.
- **Limbs too thin.** Round 1 made thin, even tubes with ball joints. `idle_0` has chunkier
  arms and legs, rounded forearms, big mitten hands and heavy boots.
- **Hat and head too big.** The cape and the scarf tail came out too small.
- **The arm hung straight down.** Every shot then needs a huge swing up, and the owner found the
  attack too big.

## What to keep from round 1

Everything technical. Use the same part list and file names, the same `rig_parts.json` format
(`file`, `size`, `pivot`, `rest`, `z`, the `rest_pose` instances with `parent`, and
`socket_variants`), and the same location
`battle_scene/assets/images/heroes/cowboy_bill/rig/` (overwrite round 1). Keep the same rules:

- every hidden area painted;
- rounded overlapping joint ends with the grey ball caps;
- an outline only on the real silhouette;
- 8 px padding;
- 2x size, about 680 px from boot soles to hat top;
- the roster line and two flat tones per material.

## What changes

1. **Match `idle_0` exactly in view and proportion.** Same three-quarter turn to screen right,
   same slight lean, same head and hat size relative to the body, same chunky limbs, hands and
   boots, same cape and scarf size. Trace over an enlarged `idle_0` for the silhouette and
   proportions, then split it into parts. Put `idle_0` and your rebuilt rest pose side by side at
   the same height: they should be hard to tell apart.
2. **A ready stance instead of a hanging gun arm.** The rest pose holds the laser pistol ready:
   the front elbow bent, the forearm forward, the pistol level at about belt height and pointing
   screen right. A shot then only needs a small raise of about 20–30°. The back arm hangs relaxed,
   as in `idle_0`.
3. **Legs in `idle_0`'s stance:** the front leg slightly forward, the back leg slightly back, the
   boots planted on one ground line, not side by side.
4. **Cape and scarf at full size.** The half-cape and the loose scarf end are as large as in
   `idle_0`, so they can sway and swing.

## Checks

Regenerate a part, up to three tries, if any fails:

- The rebuilt rest pose and `idle_0` overlaid at the same height match in silhouette within a few
  pixels, apart from the gun arm's ready pose.
- Each limb rotated ±40° about its pivot (head ±15°) shows no gap, no missing paint and no doubled
  outline.
- The ready pistol stays level, and raising it 25° about the shoulder points it slightly up, not
  into the hat.
- Same line weight and flatness on every part as `idle_0` and `rust_brute_attack_0.png`.

## Deliver

- The part PNGs and `rig_parts.json` (overwriting round 1).
- `docs/art/previews/codex-2026-12-01-bill-rig-parts-r2.png`:
  - `idle_0`, the rebuilt rest pose, and the two overlaid at the same height;
  - every part on a grid with its pivot marked;
  - the joint test at -40° / 0 / +40°.
- Report `docs/handoffs/2026-12-01-codex-bill-rig-parts-r2-report.md`: one line per file with done,
  retried or failed, and a short note on anything uncertain.
