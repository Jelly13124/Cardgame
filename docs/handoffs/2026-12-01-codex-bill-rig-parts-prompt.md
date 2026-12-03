# Codex job: Cowboy Bill as rig parts (2026-12-01)

Paste everything below the line into Codex.

The owner compared a skeletal (cutout) prototype with the 8-frame sprite attack and chose skeletal
animation for Bill, like Slay the Spire 2 (its characters are Spine rigs). The prototype is on
branch `proto/bill-cutout` (`proto_bill_cutout/compare.mp4`). It was cut out of one finished
drawing, so it showed smudges where an arm had covered the body. This job paints Bill as clean,
separate parts so Claude can rig him in Godot (Skeleton2D / AnimationPlayer).

---

You are painting Cowboy Bill as a set of separate parts for a 2D skeletal rig in this Godot card
game. Work without stopping to ask. If a part still fails after three tries, keep the best attempt,
note it in the report and go on.

## Read first

1. `AGENTS.md`: visual direction and the high-tech player side (Bill is a company robot dressed as
   a cowboy, with a laser pistol).
2. The chosen design: hero option 3 (dispatch half-cape) in
   `docs/art/previews/codex-2026-11-29-hero-options.png`, the laser pistol in
   `docs/art/previews/codex-2026-11-29-laser-pistol.png`, and Bill's current frames in
   `battle_scene/assets/images/heroes/cowboy_bill/idle/` and `attack/`. Match them exactly:
   proportions, colours, line weight and detail.

## Hard rules

- **Art plus one manifest.** Write only the part PNGs, `rig_parts.json`, the contact sheets and
  the report, all listed below. Do not edit any other `.gd`, `.tscn`, `.json`, `.csv` or
  `.import` file, and do not touch the current `idle/` and `attack/` frames.
- **Git:** do not commit, push, switch branches, stash, reset or clean.
- **No text**, no logos. Original design only.
- Line and colour as the roster: attach `rust_brute_attack_0.png` and
  `wasteland_killer_attack_0.png` plus Bill's `idle_0`. Warm near-black `#1a100a` outline, two flat
  tones per material, at most one hard highlight; no gradients, glow blur, texture or cast shadow.
- Every PNG is RGBA with clean, fringe-free edges over both black and white.

## The rest pose

Draw all parts from one rest pose: Bill standing three-quarter facing screen right, like
`idle_0`, but with the arms held a little away from the body and the legs slightly apart, so no
part covers another more than it must. Paint at **2x the game size**: the assembled character is
about **680 px** from boot soles to hat top (the game shows about 300 px).

## How the parts must be painted

- **Paint every part complete, including what is normally hidden.** The torso is fully painted
  under the arms, the head under the hat brim, the thigh tops under the belt, the cape behind the
  body. When a part rotates, nothing behind it may be missing.
- **Joints overlap.** A child part extends past its joint into its parent with a rounded end, so it
  can rotate about 40° either way without a gap. Bill's grey ball joints help: shoulders, elbows,
  hips and knees each get a separate round **joint cap** drawn on top of the seam.
- **Outline only the real silhouette.** The rounded overlap end that tucks under the parent or the
  joint cap needs no heavy outline across the cut.
- Each part is its own PNG, trimmed to its content with 8 px of transparent padding.

## Parts

Write to `battle_scene/assets/images/heroes/cowboy_bill/rig/<name>.png`:

| Name | Part |
|---|---|
| `hat` | cowboy hat with the star badge, complete brim and crown |
| `head` | robot head with the side ear disc; no eye |
| `eye_open`, `eye_narrow`, `eye_wide` | the orange camera eye: rest, squint (aim) and startled (hit) |
| `scarf_knot` | the red scarf knot at the neck |
| `scarf_tail` | the loose red scarf end behind the neck (sways) |
| `cape` | the teal half-cape with its mint edge, complete, as one piece |
| `torso` | chest, belt with buckle and holster, pelvis |
| `holster_empty` | the holster without the pistol (for a draw animation) |
| `upper_arm_front`, `forearm_front` | gun arm, upper arm and forearm |
| `hand_front_gun` | front hand gripping the laser pistol, barrel pointing straight right |
| `hand_front_open` | front hand, open, empty |
| `upper_arm_back`, `forearm_back` | the other arm |
| `hand_back_fist`, `hand_back_open` | back hand, closed and open |
| `thigh_front`, `shin_front`, `thigh_back`, `shin_back` | legs; each shin includes its boot |
| `joint_shoulder`, `joint_elbow`, `joint_hip`, `joint_knee` | grey ball caps for the seams (one of each; the rig reuses them) |
| `pistol` | the laser pistol alone, barrel pointing right |

## Manifest

Write `battle_scene/assets/images/heroes/cowboy_bill/rig/rig_parts.json`: one entry per part
with

- `file`;
- `size` `[w, h]`;
- `pivot` `[x, y]`: the joint centre in the part's own pixels. Use the shoulder for upper arms, the
  elbow for forearms, the wrist for hands, the hip for thighs, the knee for shins, the neck for
  the head, the head-top centre for the hat, the cape's shoulder attachment, the knot centre for
  the scarf, and the pelvis centre for the torso;
- `rest` `[x, y]`: where that pivot sits in the assembled rest pose, measured from the point
  between the boot soles (x right, y up is negative);
- `z`: draw order, back to front (back leg, back arm, cape, torso, front leg, head, hat, front
  arm).

The manifest is the only data file you write. Check that the parts, placed by `rest` and `pivot`
in `z` order, rebuild the rest pose exactly.

## Checks

Regenerate a part, up to three tries, if any fails:

- The rebuilt rest pose matches the chosen design and the current `idle_0` at a glance.
- Rotating each limb ±40° about its pivot, and the head ±15°, shows no gap, no missing paint and no
  doubled outline at the joint.
- Every hidden area is painted (check each part alone on white).
- Same line weight and flatness on every part; at 300 px tall the rebuilt Bill reads like the
  current frames.

## Deliver

- `docs/art/previews/codex-2026-12-01-bill-rig-parts.png`:
  - every part laid out on a grid, each over white with its pivot marked;
  - the rebuilt rest pose beside the current `idle_0`;
  - a joint test with each limb rotated -40° / 0 / +40°.
- Report `docs/handoffs/2026-12-01-codex-bill-rig-parts-report.md`: one line per file with done,
  retried or failed, and a short note on anything uncertain.
