# Codex overnight asset rework (2026-11-29)

Paste everything below the line into Codex. It comes from the art audit
[docs/reviews/2026-11-29-art-audit.md](../reviews/2026-11-29-art-audit.md).

---

You are repainting game art for this Godot card game overnight. Work through the list in
priority order (A, then B, then C) without stopping to ask. If an item still fails after
three tries, keep the best attempt, note it in the report and go on.

If `docs/handoffs/2026-11-28-codex-ship-crew-round2-prompt.md` has no report yet
(`docs/handoffs/2026-11-28-codex-crew-round2-report.md` is missing), do that job first; it
is short.

## Read first

1. `AGENTS.md`: visual direction, enemy-art gate, card-art gate.
2. `docs/art-direction.md`, section 6.
3. `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`: the setting.

## Owner decisions behind this job (2026-11-29)

- **Rust Town (planet 1, the current act 1) has no robots and no high tech.** Its people
  are savage wasteland barbarians: scavengers, raiders, shamans and bomb-throwers with
  scrap, bone, rope, cloth and black powder. Every robot or self-driving machine among
  the enemies becomes a human. Animals stay animals.
- The player, Cowboy Bill, is a company robot: that is the point of the setting, and he
  is not part of this job.
- Battle backgrounds are too busy: the props and buttes crowd the fighters.

## Hard rules

- **Art only.** Write the listed PNGs, the contact sheets and the report. Do not edit
  `.gd`, `.tscn`, `.tres`, `.json`, `.csv`, `.import` files or any doc. The game keeps every
  path, so each file overwrites in place.
- **Git:** do not commit, push, switch branches, stash, reset or clean. `git show
  HEAD:<path>` to read old versions is fine.
- Exact path, pixel size and colour mode as listed. Never delete or rename a file.
- **No text** in any image: no letters, numbers, logos or signs.
- **Original art.** Never copy a franchise character, costume, prop, location or design.
  `docs/art/external-references/rick-morty-s3e2-wasteland/reference-board.png` is a study
  board for wasteland population design only.
- Keep Cowboy Bill out of every picture in this job.

## The look

Match the enemy roster redrawn on 2026-11-10. Attach two or three of these frames to
every generation:

- `battle_scene/assets/images/enemies/rust_brute/attack/rust_brute_attack_0.png`
- `battle_scene/assets/images/enemies/wasteland_killer/attack/wasteland_killer_attack_0.png`
- `battle_scene/assets/images/enemies/acid_spitter/attack/acid_spitter_attack_0.png`

Rules:

- one confident, slightly irregular outline in warm near-black `#1a100a`, about 2% of the
  figure's height; few inner lines at half weight;
- flat cel colour, two tones per material (base plus one hard-edged shadow), light from
  the top left;
- rubbery, off-kilter adult TV-cartoon anatomy and an expressive comedy face;
- a few purposeful patches, seams, rope wraps and dents are welcome on planet art;
- no gradients, gloss, texture, hatching, grunge, speckle, realistic lighting or
  painterly rendering;
- transparent sprites have clean edges over both black and white, with no halo.

## A. Highest priority

### A1. Six robot enemies become Rust Town barbarians (24 frames)

Each enemy keeps its file names, its 256×256 RGBA canvas and its moves; only the body
changes. Enemies face screen left (the player stands on the left). Feet rest on
y ≈ 251 in every frame, and the base stays planted.

Standard attack: four frames.

- `_attack_0` rest / wind-up;
- `_attack_1` prepare;
- `_attack_2` exactly one small local hit;
- `_attack_3` recoil / return.

The game adds the impact weight at runtime. Keep the silhouette readable at about
180 px tall.

Path pattern: `battle_scene/assets/images/enemies/<id>/attack/<id>_attack_<0..3>.png`.
Attach the old frame 0 too, only to keep the size, placement and colour accent.

| id | New character (name the game will show) | Moves it must sell | Design |
|---|---|---|---|
| `trash_robot` | **Junk Picker** (拾荒蛮汉) | club hits, a weakening blow, a guard, one heavy swing | A hunched, wiry scavenger in rags. A dented trash-can lid is strapped on as a chest shield, and a bulging junk sack hangs on his back (the robot's sack, kept). He swings a bent pipe-wrench club. Keep the old yellow as his dented bucket helmet. Height about 175 px. |
| `hex_drone` | **Hex Shaman** (咒骨巫医) | throws a curse of glowing rad dust, a weak poke | A skinny tribal witch doctor with a bone-and-skull mask, a feathered rattle staff and a pouch of glowing green dust he flings. Keep the drone's purple as his robe patches. He stands on the ground now. Height about 185 px. |
| `chrome_hound` | **Dust Stalker** (沙尘刺客) | quick slashes; vanishes into a dust cloud (intangible); a weakening cut | A lean skirmisher crouched low in a sand-coloured hooded cloak and face wrap, with two short scrap blades. Frame 1 can show a swirl of dust at the cloak's hem. Keep the hound's pale grey for the cloak. Height about 160 px, crouched. |
| `mortar_cart` | **Bomb Lobber** (炸药投手) | guards, lights a long fuse (telegraph), lobs a big bomb at everyone | A stocky barbarian in olive rags with a bandolier of round black-powder bombs and a fuse hissing in his teeth. Frame 1 lights the fuse; frame 2 is the throw, with the bomb leaving his hand. No cart, no wheels, no antenna. Height about 180 px. |
| `mortar_cart_siege` | **Siege Lobber** (攻城炸药手) | marks the target (vulnerable), lights a fuse, a bigger bomb at everyone | A bigger, meaner bomb-thrower carrying a powder keg in a rope sling over his shoulder, in red rags. Frame 2 heaves the keg. Height about 200 px. |
| `scrap_shard` | **Scrap Brat** (拾荒小鬼) | one small stab | A small feral wasteland kid with goggles pushed up, a ragged scarf and a sharpened scrap shard. Keep the old yellow as his scarf. He is summoned by the act 3 boss, so he must read as a minion. Height about 120 px. |

Check each enemy:

- it reads as a human from Rust Town at a glance;
- nothing glows except the shaman's dust and lit fuses;
- no robot parts, screens, antennas or wheels;
- the four frames line up, with the feet on the same spot in every frame.

### A2. Battle backgrounds: a clean stage

| File | Size |
|---|---|
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png` | 1920×1080 RGB |
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act2_city.png` | 2016×1176 RGB |
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act3_radiation.png` | 2016×1176 RGB |

The game shows the act 1 picture zoomed in. The hero stands at about x 420–600 and the
enemies at about x 1250–1550, with their feet on y ≈ 720. The hand of cards covers the
bottom 25%.

- Keep each act's palette and idea: act 1 dusk desert with rust buttes, act 2 ruined
  city, act 3 radiation flats.
- **Empty stage:** the band y 300–800 between x 250 and x 1700 is calm ground and sky.
  Put no props, buttes or pipes behind the fighters.
- At most three or four large shapes, kept low and far: a horizon, two or three distant
  buttes or ruins. Props only at the outer 10% of the frame, small.
- Lower contrast and a darker, slightly cooler value than the fighters, so the colourful
  characters pop. No bright green puddles near the bottom right (the draw pile sits there).
- Act 1 drops the big pipe on the left, the antenna tower on the right and the green pool.

### A3. Rust Town merchant becomes human

`run_system/assets/images/shop/shopkeeper.png`, 768×1024 RGBA.

The planet merchant is now a robot, so he becomes a barbarian trader:

- a weathered old wasteland trader in a patched poncho and a wide hat;
- he keeps the raised lantern in the hand on screen left and the welcoming open hand;
- trinkets, a bone necklace and a pack of goods on his back;
- three-quarter view facing screen left (the goods table is to his left);
- keep the old figure's placement and height.

He is not the company ship's clerk.

### A4. Bounty posters in the roster style (10)

`run_system/assets/images/ui/bounty_posters/poster_art_<id>.png`, 360×280 RGBA, for `come_back_alive`, `cull_elites`, `elite_purge`, `field_smith`, `head_hunter`, `open_fire`, `pest_control`, `scavenger_haul`, `sustained_assault`, `war_profiteer`.

The current posters are gritty, scratched and painterly. Redraw each as one clear flat
object or scene in the roster style:

- keep each poster's idea (attach the old one);
- swap any robot for a Rust Town human or animal: `cull_elites` shows two barbarian elite
  helmets, `sustained_assault` a crude scrap gatling on a tripod with no glowing parts;
- transparent background, centred, about 70% of the canvas;
- skip `bounty_poster_art_sheet.png`.

## B. Next

### B1. Two cards that show the old robots

`battle_scene/assets/images/cards/player/<id>.png`, 512×320 RGB. Follow the card-art gate
in AGENTS.md: dusk palette, one action, at most a robot hand at the frame edge, no Bill.

- `dissect`: the same probing action on the new Junk Picker (comic, not gory) in place of
  the trash robot.
- `piston_jab`: the piston fist hits a Rust Town raider (attach `wasteland_killer`) in
  place of the robot.

### B2. Tools: two wrong pictures, and one flat style for all

`run_system/assets/images/ui/tools/<id>.png`, 256×256 RGBA, transparent.

- `toxin_vial` is the **Capacitor Spike** tool (it applies Short Circuit) but shows a
  bloody knife. Draw a crude electric stake: a metal spike with a taped capacitor
  cylinder and two small sparks.
- `blood_kit` is the **Circuit Kit** tool (it finds a Short Circuit card) but shows a blood
  bag. Draw a roll-up canvas pouch of wires, crocodile clips and a fuse.
- Then bring all eleven tools to the flatter relic look of
  `run_system/assets/images/relics/war_horn.png` and `tool_belt.png`: same outline, two
  tones, less shine. The tools are: `adrenaline_shot`, `blood_kit`, `combat_stim`,
  `energy_cell`, `field_kit`, `frag_grenade`, `med_kit`, `munitions_crate`,
  `shock_charge`, `smoke_bomb`, `toxin_vial`. Keep each object's identity.

### B3. Gunshot effect sprites out of pixel art

`battle_scene/assets/images/fx/gunshot/muzzle_flash.png` and `bullet.png`, 128×128 RGBA.
They are pixel art and clash with everything else. Redraw:

- `muzzle_flash.png`: a flat cartoon star-burst flash, yellow-orange with an ink outline;
- `bullet.png`: a short brass bullet with a two-stroke speed trail;
- both pointing right and centred.

### B4. Event backdrops

`run_system/assets/images/events/backdrops/act_1.png`, `act_2.png`, `act_3.png`, 1920×1080 RGB.

They are two-colour placeholders now. The event screen lays them under a 55% black scrim
and puts the event picture and text on top.

- Paint a quiet, low-detail landscape per act (desert dusk, ruined city, radiation flats)
  from three to five large flat shapes.
- No subject in the middle and no props.

## C. If time is left

### C1. De-tech two Rust Town enemies

Edit only the listed detail, keeping everything else as close to the current frames as
possible (attach all four old frames):

- `rust_titan` (act 1 boss, 512×512 RGBA ×4): the green glowing visor slit becomes a dark
  welding-mask slit with plain eyes behind it.
- `chrome_warden` (384×384 RGBA ×4): the cyan light on his belt becomes a plain brass
  buckle.

## Check every image before moving on

- Exact path, size and colour mode; clean transparent edges where the file is RGBA.
- At home next to `rust_brute_attack_0.png`: the same line, two flat tones, no gradients
  or texture.
- No robots or high tech in Rust Town art, no Bill, no text.

## Deliver

- **Contact sheets** in `docs/art/previews/`:
  - `codex-2026-11-29-enemies.png`: each of the six enemies as old frame 0, then the new
    frames 0–3, then the new frame 0 next to `rust_brute_attack_0` at the same scale;
  - `codex-2026-11-29-backgrounds.png`: each background old and new, with a fighter
    silhouette at x 500 and x 1400 on y 720 to show the clear stage;
  - `codex-2026-11-29-misc.png`: shopkeeper, posters, cards, tools, gunshot sprites and
    backdrops, old next to new.
- **Report** `docs/handoffs/2026-11-29-codex-overnight-asset-report.md`: one line per file,
  done, retried or failed, with a short note on anything uncertain.
