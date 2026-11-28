# Overnight art run for Codex (2026-11-27)

Paste everything below the line into Codex. It is self-contained; the handoff
`docs/handoffs/2026-11-14-codex-ui-art-handoff.md` (sections K, L, M) holds the same spec.

---

You are running an unattended overnight art job on this Godot card game. Nobody can answer
questions until morning, so do not stop to ask for approval: work through the whole list in
order. If one item fails, record why in the report and move on to the next.

## Read first

1. `AGENTS.md` (visual direction, card-art gate, UI gate).
2. `docs/art-style-reference.md`.
3. `docs/handoffs/2026-11-14-codex-ui-art-handoff.md`, sections "Rules for this work",
   "Style bible", K, L and M. This prompt repeats what you need from them. Ignore the
   "work in two steps / stop after the style tile" rule tonight.

## Hard rules

- **Art only.** Write PNG files, the contact sheets and the report listed at the end.
  Do not edit `.gd`, `.tscn`, `.tres`, `.json`, `.csv`, `.import` files or any other doc.
- **Git:** do not commit, push, switch branches, stash, reset or clean. The working tree
  holds the owner's uncommitted work. Reading old files with `git show HEAD:<path>` is fine.
- **Overwrite in place** at the exact path, pixel size and format given. Never delete or
  rename any other file.
- **No text** in any image: no letters, numbers, labels, logos or signs.
- **Original art.** Never copy a franchise character, prop, location, logo or layout.
- **Image references:** for every generation attach two or three frames from the enemy
  roster, `battle_scene/assets/images/enemies/<id>/attack/<id>_attack_0.png`, best
  `rust_brute`, `trash_robot`, `wasteland_killer`, `scrap_rat`, `mortar_cart`. Add the
  group references named below.

## The style (match the enemy roster; where text and roster disagree, follow the roster)

- One confident, slightly irregular cartoon outline in warm near-black `#1a100a`, about 2%
  of the subject's height. Inner lines half that weight, and few. No sketchy doubled
  strokes, no hatching.
- Two flat tones per material: a base colour plus one hard-edged shadow, light from the top
  left. No gradients, airbrush, gloss or bloom, except deliberate fire, sparks, plasma and
  screen glows.
- Big chunky simple shapes, stocky cartoon proportions, at most about five details per
  object. No surface texture: no grain, scratches, dirt speckle, rust streaks, rivet fields.
- Rick-and-Morty-style adult TV-cartoon language (wobbly confident outlines, rubbery
  anatomy, comedy faces) without copying any design.
- Planet palette: rust `#a8432c`, rust dark `#602020`, brown `#604030`, khaki `#b09070`,
  parchment `#e8d6b0`, ochre `#d09a2a`, olive `#707050`, gunmetal `#505458`. Small bright
  accents only: toxic green `#9ccc3c`, energy cyan `#4fd8e0`, danger red `#c8382c`.
- Reject and regenerate anything painterly, realistic, gritty, glossy or cluttered.

## Work list, in this order

### 1. Cards without Cowboy Bill (17 files)

Owner decision 2026-11-27: **Cowboy Bill does not appear in card art.** Show the object,
gadget, effect or a roster enemy instead. At most a robot hand or forearm may enter from
the frame edge; never Bill's face, hat, eye or body. When a weapon or tool needs a wielder,
it enters from the frame edge and the wielder stays off-frame.

Every card: `battle_scene/assets/images/cards/player/<file>`, **512×320 RGB**, overwrite in
place. One subject, at most one target, subject inside the middle 70% (the card shell
covers the edges). Background of three to seven large flat shapes plus a few sparse alien
marks. **Desert-dusk sky:** ochre sky and rust buttes. A small paired accent such as one
muzzle flash plus one impact star is allowed. No debris clouds, no dense rocks, no frame,
no text. Card references to attach besides the roster: `strike.png`, `reload.png`,
`recoil_shot.png`, `charged_shot.png`, `adrenaline.png` from the same folder.

| File | Card (effect) | New subject |
|---|---|---|
| `all_in.png` | All In (crits deal double) | Poker table close-up: a tall stack of bottle-cap chips shoved to the middle, a revolver lying beside it, two face-down cards. |
| `brace.png` | Brace (block, retain) | A dented scrap-metal shield plate planted in the sand, held up by a wooden prop, one bullet dent glowing. |
| `cowardice.png` | Cowardice (curse) | A small white rag tied to a bent revolver barrel, poking out from behind a rock. |
| `defend.png` | Defend (block) | A cyan energy barrier projected from a small salvaged emitter on the ground, stopping one bullet with an impact star. |
| `dissect.png` | Circuit Diagnosis (short circuit) | The `trash_robot` enemy with its chest hatch open, cyan sparks inside, a probe tool reaching in from the frame edge. |
| `focus.png` | Focus (+Intelligence, draw) | A brass spyglass lens filling the frame, an orange crosshair reflected in the glass. |
| `hot_streak.png` | Hot Streak (on crit, gain Loaded) | A revolver cylinder spinning mid-air, its rounds glowing hot orange, a thin curl of smoke. |
| `limit_break.png` | Overload (double damage) | A salvaged gun barrel overheating: glowing red-orange coils, two puffs of steam, one crack of energy. |
| `load_up.png` | Load Up (two Reloads to hand) | Two brass speed-loaders dropping onto a wooden crate, bullets gleaming. |
| `lucky_streak.png` | Deadeye (+Luck, Deadeye) | A rifle-scope reticle centred on a tin can on a fence post in the dusk desert. |
| `panic.png` | Panic (curse) | A red-orange alarm beacon on a bent pole, spinning, with comic shake marks. |
| `purge.png` | Purge (Vulnerable, Weak) | An aerosol can, entering from the frame edge, spraying a sickly green cloud on a coughing `scrap_rat` enemy. |
| `radiation_dust.png` | Radiation Dust (curse) | A lime-green radioactive dust devil crossing the desert past a half-buried hazard sign; the sky stays dusk. |
| `smoke_step.png` | Smoke Step (Intangible) | A grey smoke puff where someone just stood; boot prints lead into it and stop. |
| `stun_baton.png` | Stun Baton (stun) | A cyan-tipped stun baton, entering from the frame edge, tapping a `riot_hound` enemy, which goes cross-eyed with small stars. |
| `sweep_arc.png` | Sweep Arc (damage to all) | A wide cyan crescent energy wave sweeping low across the desert floor, with a curved wake of sand. |
| `weak_strike.png` | Weakening Shot (damage, Weak) | A bullet trail from the frame edge hitting the `wasteland_killer` enemy's club arm, which droops. |

Roster enemies named above live in `battle_scene/assets/images/enemies/<id>/attack/`;
attach that enemy's frame 0 so it stays on model.

### 2. Cards moved to the desert-dusk sky (14 files)

Same folder, size and rules as step 1. Keep each card's current subject and composition
(open the current file first). Change only the sky and background field to the dusk
palette: ochre sky, rust buttes. Indoor scenes move outdoors or to a warm brown interior.
A dark warm night (deep brown-violet, never saturated purple, blue or teal) only where the
subject is night. Cyan, toxic green and orange stay as small accents on the subject, never
as the sky or a large field. `chain_link.png` also loses Bill's arm and duster: show the
revolver spinning out of a leather holster with a speed arc.

`arc_flash.png`, `brace_protocol.png`, `chain_link.png`, `charged_shot.png`, `corrode.png`,
`covering_reload.png`, `deflector.png`, `hemorrhage.png`, `kinetic_baffle.png`,
`leaking_wealth.png`, `rebar_wave.png`, `siphon.png`, `spiked_guard.png`, `venom_coat.png`.

**Do not touch** any other card, including `piston_jab`, `reload`, `rust`, `strike`,
`tape_patch`, `recoil_shot` (robot hand only, already in style) and the unused files
`cowboy_bill_gunshot`, `curse_placeholder`, `double_tap`, `incinerate`,
`preemptive_strike`, `strike_shooting_closeup`.

### 3. The company ship (9 files)

The game's base is the company ship. **Ship art is clean, mass-produced corporate sci-fi**,
not wasteland: smooth rounded light-grey walls (around `#dfe5e3` / `#c9d2cf`) with two or
three large panel seams, soft teal glow strips (`#5fe3d6`), a few small status lights,
mint `#8fd9a8` and yellow `#f2cf45` only on trims, few objects and lots of empty wall. No
patches, rust, tape, exposed pipes, junk, rivets or clutter. Line weight, two-tone fills
and detail level still follow the enemy roster. First-person view, no characters, no
doors, no text.

**The game draws all UI** (owner, 2026-11-27): buttons, keys, screens, plaques, panels and
their glow are separate layers drawn in code. Paint only the room. Never paint a button,
key, socket, screen, plaque or label; leave those zones as calm plain wall or console
surface. The top 104 px of every room is covered by the ship top bar.

Reference to attach and match exactly (walls, light, outline, glow strips): the approved
bridge `run_system/assets/images/ship/rooms/bridge.png`. **Do not modify `bridge.png`.**

| File | Size | Brief |
|---|---|---|
| `run_system/assets/images/ship/rooms/medical.png` | 1920×1080 RGB | Medical bay. Body-printer pods on the sides and back wall. Keep x 120–1800, y 120–1000 calm (UI panels sit there). |
| `run_system/assets/images/ship/rooms/shop.png` | 1920×1080 RGB | Company shop. Shelves and one vending machine on the sides. Same calm zone. |
| `run_system/assets/images/ship/rooms/workshop.png` | 1920×1080 RGB | Workshop. One robot arm and a workbench on the sides. Same calm zone. |
| `run_system/assets/images/ship/rooms/storage.png` | 1920×1080 RGB | Storage. Crates and lockers on the sides. Same calm zone. |
| `run_system/assets/images/ship/rooms/planet_select.png` | 1920×1080 RGB | Star map: dark space, faint orbit lines, sparse stars. No planets (the game draws them). Keep x 1250–1890 calm for the info panel. |
| `run_system/assets/images/ship/planets/planet_0.png` | 512×512 RGBA | Rust Town: an orange desert planet. Transparent background, planet centred. |
| `run_system/assets/images/ship/planets/planet_1.png` | 512×512 RGBA | Deep-sea cannery planet: blue ocean world. Same set look as planet 0. |
| `run_system/assets/images/ship/planets/planet_2.png` | 512×512 RGBA | Script planet: lilac world. Same set look. |
| `run_system/assets/images/ui/start_screen/bottlecap_hunter_start_background_1920.png` | 1920×1080 RGB | Title screen: the same bridge seen idle or from further back, the orange planet in the big window. Keep x 80–760, y 80–860 calm for the logo and the menu. Replaces the old saloon. |

The three planets are one set: same outline, same light from the top left, same visual
size, flat two-tone shading with at most two or three large surface shapes. Create the
`ship/planets/` folder if it does not exist. Skip planets 3 and 4 (not designed yet).

### 4. Scrap icon and ship room tabs (6 files)

Overwrite each placeholder in place: exact size, RGBA, fully transparent background, icon
centred with about 2 px margin, no text. Each must read at 40 px.

| File | Size | What |
|---|---|---|
| `run_system/assets/images/home/currency/scrap.png` | 128×128 | A small bundle of scrap: a bent metal plate with one bolt. Match the current `run_system/assets/images/home/currency/caps.png` (attach it): same line weight, flat fill plus one shadow tone. |
| `run_system/assets/images/ship/ui/tab_medical.png` | 96×96 | Flask with a medical cross. |
| `run_system/assets/images/ship/ui/tab_shop.png` | 96×96 | Shopping bag. |
| `run_system/assets/images/ship/ui/tab_bridge.png` | 96×96 | Cockpit dome. |
| `run_system/assets/images/ship/ui/tab_workshop.png` | 96×96 | Wrench over a gear. |
| `run_system/assets/images/ship/ui/tab_storage.png` | 96×96 | Two stacked crates. |

The five tabs use the ship look: steady confident ink lines (no shaky wobble), clean
rounded shapes, flat fill plus one shadow tone, mint `#8fd9a8`, yellow `#f2cf45`, teal
`#5fe3d6` and light grey, no dents, patches, rust or seams. They are one set: same line
weight, same visual size, same light source.

## Check every image before moving on

Regenerate, up to three tries, if any check fails:

- Exact path, size and format. RGBA files have clean transparent edges, with no halo or
  magenta fringe over black or white.
- No text, labels, logos or baked UI.
- Outline, two flat tones per material, no gradients, gloss, texture, hatching, scratches
  or debris clouds; it looks at home next to `rust_brute_attack_0.png`.
- Cards: one subject, at most one target, subject in the middle 70%, ochre dusk sky (warm
  dark night only where the subject is night), **no Bill** beyond a robot hand from the edge.
- Ship rooms: clean corporate sci-fi, no rust or junk, every UI zone plain, matches
  `bridge.png`.
- Icons: read clearly at 40 px.

If the third try still fails, keep the best attempt, mark it in the report, and continue.

## Deliver

- Contact sheets in `docs/art/previews/`:
  - `ui-v2-M1.png`: the 17 cards of step 1, each new card beside its old `HEAD` version.
  - `ui-v2-M2.png`: the 14 cards of step 2, new beside old.
  - `ui-v2-K-rooms.png`: the five rooms, the title bridge and the three planets.
  - `ui-v2-L.png`: the six icons on mid-grey at full size and again at 40 px, with the
    current `caps.png` beside them.
- A report `docs/handoffs/2026-11-28-codex-overnight-report.md`: one line per file with
  done, retried or failed, and a short note on anything uncertain.
