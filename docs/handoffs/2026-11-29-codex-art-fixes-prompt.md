# Codex job: art fixes and high-tech pilots (2026-11-29)

Paste everything below the line into Codex. It follows the review of
[the overnight report](2026-11-29-codex-overnight-asset-report.md) and the owner's playtest the
same day. The battle background shader was fixed that day: it used to multiply the picture by
itself and then brighten it by 1.42. The game now shows a painting at 82% saturation and 88% value
with no other tint (see "How the game shows the picture"). Creatures in battle now show at 1.3x
their old size (the hero canvas at about 333 px), with their feet in the same place.

---

You are doing five pieces of art work for this Godot card game, in this order: A intent icons,
B hero design options, C pilot card art, D battle backgrounds, E one bounty poster. Work without
stopping to ask. If an item still fails after three tries, keep the best attempt, note it in the
report and go on.

B and C are **pilots for the owner to choose from**. Write them only to `docs/art/previews/`, and
do not overwrite any hero or card file the game loads.

## Owner decisions behind this job (2026-11-29)

- **The setting is high-tech.** The player belongs to the company (see
  `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`): cards are company tech,
  and the hero is a company-printed robot body. Only the planet itself (Rust Town: its enemies,
  battle backgrounds, map and events) keeps the western-wasteland look.
- **Card art no longer uses the desert.** Card backgrounds become a clean company setting.
- **The hero is redrawn as a company robot that still dresses as a cowboy.** Bill wore that
  costume as the star of the company's westerns. He keeps his one orange eye, the cowboy hat with its
  star badge, the red scarf and the revolver, and loses the patches, rags and rust.
- **Enemy intents go back to Codex's icon set from commit `30085e8`**, redrawn at 128 px. The
  block shield becomes a plain blue shield like Slay the Spire's.

## What passed: do not touch

The owner's review passed everything else from the overnight job and crew round 2: the six
barbarian enemies (24 frames), the rust_titan and chrome_warden fixes, the planet trader, nine of
the ten bounty posters, the `dissect` and `piston_jab` cards, the eleven tools, the gunshot
sprites, the three event backdrops, the 3D printer and the sales robot. Leave those files alone.

## Read first

1. `AGENTS.md`: visual direction and the art gates.
2. `docs/art-style-reference.md`, "Background Rules".
3. The setting spec above, including its section "Art direction for the ship".
4. Your overnight report and `docs/art/previews/codex-2026-11-29-backgrounds.png`.

## Hard rules

- **Art only.** Write only the files this job lists, the contact sheets and the report. Do not
  edit `.gd`, `.tscn`, `.tres`, `.json`, `.csv`, `.import` files or any doc.
- **Git:** do not commit, push, switch branches, stash, reset or clean. `git show <rev>:<path>`
  is fine for older versions.
- Exact path, pixel size and colour mode as listed. Runtime files overwrite in place.
- **No text** anywhere: no letters, numbers, logos, signs or symbols such as a radiation trefoil.
- **Original art.** Never copy a franchise design. Cowboy Bill appears only on the B design sheet
  and, as a hand or forearm at the frame edge, in C. No people in backgrounds.
- Attach two or three roster frames to every generation, as last night
  (`rust_brute_attack_0`, `wasteland_killer_attack_0`, `acid_spitter_attack_0`). For B and C also
  attach the approved company robots `run_system/assets/images/ui/clinic/npc_cyber_doctor.png`
  and `run_system/assets/images/ui/market/npc_shop_clerk.png`.

## A. Enemy intent icons at 128 px

`battle_scene/assets/images/ui/combat/intents/<name>.png`, 128×128 RGBA, for `attack_1`,
`attack_2`, `attack_3`, `block`, `buff`, `debuff`, `charge`, `card_debuff`, `death_blow`, `heal`,
`sleep`, `status`, `stun`, `summon`, `escape` and `unknown`. Skip `multi.png`: the game never
loads it.

The game now shows your 64 px set from commit `30085e8` (`git show 30085e8:<path>`) scaled up to
88 px, which blurs, and an interim shield. Redraw that set at 128 px:

- Keep each icon's idea, shape, colours and relative line weight from `30085e8`. Clean,
  anti-aliased edges with no fringe (the old `block.png` had a ragged edge).
- The three attack swords keep their relative sizes: `attack_1` small, `attack_3` big. The size
  tells the player how hard the hit is.
- **`block` is new:** a plain heater shield like the block intent in Slay the Spire. One solid
  medium-light blue fill, one hard shadow, a warm near-black outline. No emblem, centre seam,
  highlight streaks or scalloped edge.
- Keep about 8 px of empty margin. The game draws the number next to the icon.
- The icons sit over the battle stage at 88 px. Check each one over a dark `#3a3436` and a light
  `#b08a62` square at 88 px. Pale icons such as `card_debuff` and `status` need a strong enough
  outline to read on the light one.

## B. Hero design options (pilot, previews only)

Cowboy Bill is a company-built robot and a former western film star. When audiences lost interest,
the company reassigned him to frontier combat. His cowboy clothes come from his film career.

- **Body:** a mass-produced company robot from the same product line as the medical bot and the
  sales robot. Clean off-white and light-grey rounded plastic shell, round joints, one mint
  company band. Rounded head with **one large orange camera eye** (his identity). Simple
  three-finger or mitten hands.
- **What he wears:** a wide cowboy hat with a star badge, a red neck scarf, a gun belt with a
  revolver. The revolver may look like company tech (rounded, a small teal glow line) but must
  still read as a revolver.
- **Never:** patches, torn cloth, rust, dents, tape, exposed cables or junk.
- **Line and detail:** the roster outline and two flat tones per material, the same amount of
  detail as the medical bot.

Draw **three options**, all facing screen right in the rest pose of
`battle_scene/assets/images/heroes/cowboy_bill/idle/cowboy_bill_idle_0.png`, about the same
footprint:

1. no coat: the plastic body shows, with hat, scarf and gun belt;
2. a clean, short company-issue canvas duster over the body;
3. your own best idea within these rules.

Deliver `docs/art/previews/codex-2026-11-29-hero-options.png`:

- each option full body, beside the current Bill and the medical bot at the same scale;
- each option again at in-game size, about 330 px tall, over the act 1 battle background through
  `game_view` (section D).

Do not write any file under `battle_scene/assets/images/heroes/`. The owner picks one option;
the animation frames come in a later job.

## C. Pilot card art in the company look (previews only)

(Rejected by the owner after delivery: superseded by
[the round 2 card pilots](2026-11-29-codex-card-pilots-r2-prompt.md), which follow Slay the Spire
2's card portraits instead of a lab with a dummy.)

Card art is now company tech in a company setting. Keep the card rules in `AGENTS.md`: 512×320,
no text or UI, one primary action, one subject, at most one target, small paired accents allowed.
Only the background and the target change:

- **Background:** a clean company test bay or product lab built from three to five large flat
  shapes: rounded light-grey wall panels, one teal glow strip, a floor line or counter edge, and
  at most one mint company band. Keep it **mid-value**: the red card frame and the subject must
  pop, so avoid large near-white areas. No desert, sky, buttes or planet scenery. No screens with
  symbols, no logos, no warning stripes.
- **Target:** when a card needs a target, use a company crash-test dummy: a plain rounded
  off-white mannequin with simple round joints and no face, not a Rust Town enemy.
- **Hand:** when the action needs a hand, at most a forearm of the company plastic robot enters
  from the frame edge, as in your hero option 1.

Pilot four cards. Read each old file for its action, then draw it new:

| Card | Old file (`battle_scene/assets/images/cards/player/`) | Action |
|---|---|---|
| `strike` | `strike.png` | a revolver fires; muzzle flash |
| `defend` | `defend.png` | a shield gadget throws up its barrier |
| `hot_swap` | `hot_swap.png` | a quick reload of the cylinder |
| `weak_strike` | `weak_strike.png` | a shot hits the crash-test dummy and weakens it |

Write each to `docs/art/previews/codex-2026-11-29-card-pilots/<card>.png` (512×320 RGB). Do not
overwrite the files in `cards/player/`.

## D. Battle backgrounds, round 2

| File | Size |
|---|---|
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png` | 1920×1080 RGB |
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act2_city.png` | 2016×1176 RGB |
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act3_radiation.png` | 2016×1176 RGB |

Copy the three current files (your round 1) into `tmp/bg_round1/` before you overwrite them.

### What went wrong in round 1

The stage is clear now, which was right. But the pictures went from too busy to almost empty:

- act 1 is one flat, bright orange sky over one flat floor, with two tiny buttes cut off at the
  edges; in the game the orange glares behind the fighters;
- act 2 and act 3 are near-empty fields with a speck of ruin or tower at each edge;
- the act's identity (dusk desert, ruined city, radiation flats) no longer reads, and the ink
  outlines and the few interior lines of the roster style are mostly gone.

Part of this came from our brief, which kept everything out of the band y 300–800, and the horizon
lies inside that band. This round replaces that rule with the zones below.

### How the game shows the picture

The picture is scaled to cover a 2016×1176 box that hangs 48 px past every screen edge, then
shown at **82% saturation and 88% value**. Preview every attempt through this before judging it:

```python
from PIL import Image
import numpy as np

def game_view(path):
    im = Image.open(path).convert("RGB")
    scale = max(2016 / im.width, 1176 / im.height)
    w, h = round(im.width * scale), round(im.height * scale)
    im = im.resize((w, h), Image.LANCZOS)
    left = (w - 2016) // 2 + 48
    top = (h - 1176) // 2 + 48
    c = np.asarray(im.crop((left, top, left + 1920, top + 1080)), float) / 255
    luma = (c @ [0.299, 0.587, 0.114])[..., None]
    c = (luma + (c - luma) * 0.82) * 0.88
    return Image.fromarray((c.clip(0, 1) * 255).astype("uint8"))
```

So the act 1 file shows only image x 78–1842 and y 44–1036. The act 2 and act 3 files show only
image x 48–1968 and y 48–1128. Paint nothing important outside those ranges.

### Zones (screen coordinates, 1920×1080, as `game_view` returns them)

| Zone | Where | Rule |
|---|---|---|
| Top bar | y 0–80 | Drawn over the art. Plain sky. |
| Hero | x 400–640, y 410–740 | Behind him only sky, horizon and low far shapes. |
| Enemies | x 960–1860, y 400–740; a boss reaches up to y 260 | Same as the hero. |
| Between them | x 640–960 | A signature far landmark may rise to y 330 here. |
| Horizon | y 540–560 | Keep it there in all three acts. |
| Outer edges | x 0–380 and 1850–1920 | One or two small props may stand here, from the horizon down. |
| Hand and piles | y 800–1080 | Calm floor and a darker foreground band; no props, no bright spots. |

Behind the hero and enemy boxes, far shapes stay low: their tops no higher than y 470, about
75 px above the horizon.

### Composition, all three acts

- **Sky:** two or three flat horizontal bands, darkest at the top and lightest just above the
  horizon. No gradient, no glow. One long, flat cloud shape high up is allowed.
- **Far landmarks:** a row of low silhouettes along the whole horizon, broken by gaps, at low
  contrast to the sky behind them, with one or two taller signature shapes in the "between" zone
  or at the outer edges.
- **Floor:** one broad ground plane with one or two big sweeping value shapes, and a darker
  foreground band under the hand. A few flat pebble shapes only at the outer edges.
- **Line:** warm near-black `#1a100a` outlines, about 3 px at 1080 px height, on the horizon and
  every landmark, plus one or two interior lines per landmark. One flat fill and one hard shadow
  per material. No gradients, texture, hatching, speckle or soft edges.
- **Value:** the fighters are the brightest, most colourful things on screen. In `game_view` the
  stage behind them (y 450–740) must read darker and duller than Cowboy Bill's brown duster and
  the enemies' main colours; check this with the real sprites (see the checks below).
- At most five large shapes in total, plus the small edge props.

### Each act

Colours are a starting point for the painting itself, before `game_view`.

- **Act 1, dusk desert.** Sky bands from dark dusty umber `#5b4038` at the top through rust
  `#8c5a3c` to ochre `#b9824f` at the horizon; no blue, purple or magenta. A row of flat-topped,
  stepped rust buttes (`#7a4632`, shadow `#5e3528`) along the horizon, one wider butte rising in
  the "between" zone. Clay floor `#8a5e4c` / `#6f4a3e`, foreground band `#4f3430`. Edge props: one
  cactus or one leaning fence post. No pipe, antenna, sun disc or green pool.
- **Act 2, ruined city.** Slate sky bands `#3f4552` to `#59606c`, with one thin flat dull-ochre
  band `#a0703f` at the horizon. A low skyline of broken building blocks with a few square window
  bites, and one snapped overpass stub in the "between" zone, in a dark warm grey `#4a4040`.
  A street floor `#5e534f` with one broad lane shape, foreground band `#3d3433`. Edge prop: one
  bent street lamp without a light. No barrels.
- **Act 3, radiation flats.** Sickly olive sky bands `#4d5236` to `#6f7046` to `#8a8752`. Two
  cooling towers, small and far, in the "between" zone or at the far left edge; low eroded ridges
  along the rest of the horizon. A salt-flat floor `#7a7552` / `#5d5a40`, foreground band
  `#3c3a2a`. Edge prop: one dead stump. No signs, symbols, puddles or glow.

### Checks

Regenerate, up to three tries, if any fails:

- Exact path, size and RGB.
- Through `game_view`, with the real sprites composited at game scale, it reads at a glance as its
  act. Cowboy Bill `battle_scene/assets/images/heroes/cowboy_bill/idle/` frame 0, about 300 px
  tall with his feet at y 730 and centred on x 515. Three enemy frame-0 PNGs at 1.3x native size,
  feet at y 730, centred on x 1080, 1425 and 1730, the middle one raised 60 px.
- Nothing taller than y 470 behind those sprites; nothing busy or bright in y 800–1080.
- Outlines and two flat tones, as in `rust_brute_attack_0.png`; no gradients or texture.

## E. Bounty poster `sustained_assault`

`run_system/assets/images/ui/bounty_posters/poster_art_sustained_assault.png`, 360×280 RGBA.

The round 1 picture is a dark charcoal silhouette. The job board shows posters at about 140×100 px
on a dark teal card `#1c2b28`, so it disappears. The other nine posters read because they use
mid and light values; match them.

- Redraw it from scratch in the same flat emblem style as `poster_art_open_fire.png` and
  `poster_art_field_smith.png`: a crude scrap gatling gun on a wooden tripod, barrels to screen
  left.
- Big, chunky shapes in clear mid-light values: a brass or ochre bundle of five barrels held by
  one ring, a rust-red drum housing, a crank handle, and a tan wooden tripod. Use a warm near-black
  outline and one hard shadow per material.
- Add one small muzzle flash at the barrel tip, like the flashes in `open_fire`.
- Nothing glows. No person, no ammunition belt, no loose parts.
- Placement: centred, height about 72% of the canvas (y ≈ 39–240), width 50–60%, like the other
  nine.
- Check: composite it over `#1c2b28` and shrink it to 140 px wide. It must read as a gun on a
  tripod at that size, with the same line weight as `open_fire`.

## Deliver

- `docs/art/previews/codex-2026-11-29-intents.png`: every icon from `30085e8` beside its 128 px
  redraw, then the redraws at 88 px over the dark and the light square.
- `docs/art/previews/codex-2026-11-29-hero-options.png` (section B).
- `docs/art/previews/codex-2026-11-29-card-pilots.png`: each pilot beside its old card, then all
  four at 180 px wide in a row, to judge them small.
- `docs/art/previews/codex-2026-11-29-backgrounds-r2.png`: one row per act and three columns,
  each made through `game_view` with the sprites composited:
  - the pre-overnight file (`git show HEAD:<path>`);
  - round 1 (`tmp/bg_round1/`);
  - round 2.

  Add a translucent dark band over y 800–1080 to stand in for the hand.
- `docs/art/previews/codex-2026-11-29-poster-r2.png`: the round 1 and round 2 `sustained_assault`
  over `#1c2b28` at 140 px wide, beside `open_fire` and `field_smith` at the same size.
- Report `docs/handoffs/2026-11-29-codex-art-fixes-report.md`: one line per file with done,
  retried or failed, and a short note on anything uncertain.
