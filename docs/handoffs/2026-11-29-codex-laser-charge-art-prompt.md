# Codex job: laser gun and charge art (2026-11-29)

Paste everything below the line into Codex. The design is
`docs/superpowers/specs/2026-11-29-laser-charge-design.md`.

---

You are drawing the art for a mechanic change in this Godot card game. Work without stopping to
ask. If an item still fails after three tries, keep the best attempt, note it in the report and
go on.

## What changed (owner, 2026-11-29)

- Cowboy Bill's revolver becomes a **pure laser pistol**: a company-issue energy pistol, not a
  revolver silhouette. He still wears the cowboy hat, star, red scarf and the chosen hero option
  3 half-cape (`docs/art/previews/codex-2026-11-29-hero-options.png`).
- The ammo kit becomes a **charge** kit: Loaded becomes Charge, clips become lenses and coils, and
  a new starting relic, Capacitor Coil, powers the Short Circuit route (electric stacks stored on
  enemies, detonated by Overload).

## Read first

1. `AGENTS.md`: visual direction, the UI gate (who draws what) and the card gate.
2. `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`, "Art direction for the
   ship": the company look (off-white rounded plastic, mint band, teal glow, yellow trim).
3. The design doc above, for what each item means in play.

## Hard rules

- **Art only.** Write only the files listed here, the contact sheets and the report. Do not edit
  `.gd`, `.tscn`, `.tres`, `.json`, `.csv`, `.import` files or any doc.
- **Git:** do not commit, push, switch branches, stash, reset or clean.
- Exact path, pixel size and RGBA as listed. Runtime files overwrite in place; new files are new.
- **No text** anywhere: no letters, numbers, logos or symbols.
- **Original art.** Never copy a franchise design (no famous sci-fi blaster).
- Line and colour as the roster: attach `rust_brute_attack_0.png` and
  `wasteland_killer_attack_0.png`; warm near-black `#1a100a` outline, two flat tones per
  material, at most one hard highlight band; no gradients, glow blur, gloss or texture.
- Company tech uses the ship palette: off-white `#dfe5e3` / `#c9d2cf` plastic, mint `#8fd9a8`
  band, teal `#5fe3d6` for glows and beams, yellow `#f2cf45` for one trim. Attach
  `run_system/assets/images/ui/clinic/npc_cyber_doctor.png` for the plastic.

## A. The laser pistol (design, previews only)

Design Bill's company laser pistol: a compact, chunky off-white plastic body with rounded edges,
a short emitter barrel with one teal glow ring at the muzzle, a small teal charge window on the
side (it shows how charged the gun is) and a mint grip band. It must read as a pistol at 40 px,
and nothing about it should look like a revolver (no cylinder, no hammer).

Deliver `docs/art/previews/codex-2026-11-29-laser-pistol.png`:

- the pistol alone, large, side view facing right;
- hero option 3 holding it in the idle pose, beside the old option 3 with the revolver.

Do not write any file under `battle_scene/assets/images/heroes/`; the animation frames come in a
later job.

## B. Gunshot effects (runtime)

Overwrite, 128×128 RGBA, both pointing right and centred:

- `battle_scene/assets/images/fx/gunshot/muzzle_flash.png`: a flat teal-and-white emitter flash,
  a short star-burst with an ink outline (no orange fire);
- `battle_scene/assets/images/fx/gunshot/bullet.png`: a short teal laser bolt, a rounded capsule
  with a white core and two short flat speed strokes behind it (no brass bullet).

## C. Status icons (runtime, 64×64 RGBA)

Match the other icons in `battle_scene/assets/images/ui/status/` (one clear silhouette, one main
colour, readable at 32 px):

- `loaded.png` becomes **Charge**: a small battery or capacitor cell with a teal charge level and
  one small spark (it now means "the gun is charged");
- `covering_reload.png` becomes **Covering Charge**: a small shield with a teal charge bolt on it.

## D. Relic icons (128×128 RGBA, `run_system/assets/images/relics/`)

Match `war_horn.png` and `tool_belt.png` in that folder for outline and flatness. The four lenses
are company optics, the three coils are company electronics:

| File | New / overwrite | Picture |
|---|---|---|
| `crit_clip.png` | overwrite | **Crit Lens**: a round targeting lens in an off-white housing, a small crosshair notch (no text) |
| `crit_clip_volatile.png` | overwrite | **Overheated Crit Lens**: the same lens, orange-hot rim, one small heat wisp |
| `crit_clip_deadeye.png` | overwrite | **Deadeye Crit Lens**: the same lens with a narrow teal sight ring |
| `ricochet_loader.png` | overwrite | **Refraction Lens**: a faceted prism splitting one teal beam into two |
| `capacitor_coil.png` | new | **Capacitor Coil**: a squat copper coil on an off-white base, with a little teal charge arcing between two posts |
| `capacitor_coil_surge.png` | new | **Surge Coil**: the same coil, taller arc and a yellow trim band |
| `capacitor_coil_static.png` | new | **Static Coil**: the same coil, with small static sparks around the whole coil |

The three coils must read as one family, and different from the lenses.

## E. Laser gun gear (runtime, 256×256 RGBA)

Overwrite `battle_scene/assets/images/ui/equipment/weapon_common.png`, `weapon_uncommon.png` and
`weapon_rare.png` (they were revolvers): three laser pistols in the style of section A, clearly
ranked. Common is plain, scuffed company issue. Uncommon is a ranger model with a longer barrel.
Rare is an officer's model with a yellow trim and a larger charge window. Keep each old file's
size and framing. Do not change `battle_scene/assets/images/equipment/weak_hunter_gun.png`.

## Not in this job

Card art for Quick Charge, Spare Cells, Covering Charge and Short-Circuit Beam comes with the full
card round, after the card pilots (`docs/handoffs/2026-11-29-codex-card-pilots-r2-prompt.md`).

## Deliver

- `docs/art/previews/codex-2026-11-29-laser-pistol.png` (section A).
- `docs/art/previews/codex-2026-11-29-laser-charge.png`: old next to new for every runtime file
  in B–E; the status icons also at 32 px, the relics also at 48 px.
- Report `docs/handoffs/2026-11-29-codex-laser-charge-art-report.md`: one line per file with done,
  retried or failed, and a short note on anything uncertain.
