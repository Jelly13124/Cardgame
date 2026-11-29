# Codex handoff: one art style for the whole game (2026-11-14)

The game currently mixes several art styles:

- the enemy roster redrawn on 2026-11-10 (commit `e8aa358`);
- painterly AI scenes with rendered light: events, rest site, forge, and the act 2 and
  act 3 battle backgrounds;
- glossy, bevelled "mobile game" item icons: relics, equipment, status icons;
- dense, gritty comic illustration: shop, shopkeeper, main menu, home buildings;
- generic dark-teal UI panels.

**The user's decision is that every image in the game moves to the style of the
2026-11-10 enemy roster.** This applies whether the image was AI-generated or not. This
brief defines that style precisely. It then lists the new UI and map art, and every
existing image that must be redrawn to match.

The audit behind this brief (deleted 2026-11-26 once its findings were fixed; see git
history) kept its screenshots in `.superpowers/ui-audit-2026-11-14/`, which is git-ignored
and exists only locally.

This brief replaced the earlier node-map brief and the 2026-11-10 art handoff. Both were
deleted on 2026-11-24 once their remaining items were covered here.

The hit-effect brief (`2026-11-14-codex-hit-vfx-handoff.md`) stays separate and still
applies. Its flipbooks follow the style rules below as well.

## Rules for this work

- **Art only.** Create PNG files. Do not edit `.gd`, `.tscn`, `.json`, `.import` or
  translation files. Claude wires every file in.
- **Original art.** STS2 and DICEOMANCER are references for screen structure only. Do not
  trace, copy, recolour or closely imitate any asset from either game.
- **Work in two steps.** First deliver only the style tile (Step 1) and stop. Start the
  full set only after the user approves the tile.
- **No text in images.** The game draws all words, numbers and prices, so leave every
  label area plain. The only exception is the existing title logo, which you must not
  touch.
- **Exact size and format.** Each file must have the exact pixel size and format listed.
  An RGBA file must have a fully transparent background, with no matte, halo or magenta
  fringe.
- **Replacing files.** A *drop-in* or *redraw* file overwrites the file at the same path.
  Git keeps the old version, so nothing is lost. Never delete or rename any other file.

## Style bible: the 2026-11-10 enemy style

### The anchor

Open these files and match them. Where this text and the files disagree, follow the files.

- **Primary anchor:** the 20 enemies at
  `battle_scene/assets/images/enemies/*/attack/*_attack_0.png`. The best references are
  `rust_brute`, `trash_robot`, `wasteland_killer`, `scrap_rat` and `mortar_cart`.
- **Hero:** `battle_scene/assets/images/heroes/cowboy_bill/cowboy_bill_portrait.png`.
- **Backgrounds:**
  - the act 1 battle background
    `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png`;
  - the home base background `run_system/assets/images/home/home_base_empty_bg.png`.
- **Cards:** `hot_streak`, `lucky_streak`, `reload`, `strike`, `defend` and `brace` in
  `battle_scene/assets/images/cards/player/`.

### What makes it that style

1. **One confident cartoon outline.**
   - Every shape has a confident, slightly irregular outline in warm near-black `#1a100a`.
     It reads as hand-drawn but steady, with no sketchy doubled strokes, no brush texture
     and no hatching.
   - The outline is about 2% of the subject's height: 5 px on a 256 px character, 3 px
     on a 128 px icon and 2 px on a 64 px icon.
   - Inner lines (folds, seams, panel edges) are about half the outline weight. Keep them
     few.
2. **Two flat tones per material.**
   - Each material is a flat base colour plus one hard-edged shadow shape, as in cel
     shading. The light comes from the top left, so shadows fall to the lower right.
   - Highlights are rare. When used, a highlight is a small flat shape, never a gradient
     or a shine.
   - No gradients, airbrush, glow or bloom. The only exceptions are deliberate effects:
     fire, sparks, plasma and screen glows.
3. **Big, chunky, simple shapes.**
   - Silhouettes must read at half size.
   - Proportions are stocky and slightly cartoon-like, with big hands, boots and heads.
   - Each object has at most about five details. Patches, stitches, seams, a few dents and
     a crooked joint or cable are the house motifs; use them sparingly. Never draw a rivet
     field.
4. **No surface texture.** That means no grain, noise, scratches, dirt speckle, rust-streak
   texture, wood-grain hatching or photographic material. Show wear with one or two flat
   patches or chips, never with texture.
5. **Muted, earthy colour with small bright accents.** Large areas are desaturated rust,
   khaki, ochre, olive, brown and gunmetal. Saturated colour is only for small accents:
   glowing eyes, energy, toxic slime, the caps orange.
6. **Backgrounds follow the same rules, only quieter.**
   - The outline is thinner, about 3 px at 1920×1080. It is drawn in a dark tone of the
     local colour rather than near-black.
   - Fills are two-tone as everywhere else, with lower contrast and fewer details than the
     characters.
   - A sky may use two or three flat colour bands, or one very soft gradient as in the
     act 1 background.

### What counts as off-style

Do not draw in any of these looks.

| Off-style look | Where it appears now |
|---|---|
| Painterly rendering: volumetric light beams, soft shading, atmospheric haze, blurry depth | Event illustrations, act 2 and act 3 battle backgrounds, forge background |
| Glossy icons: bevels, metallic gradients, specular shines, baked-in drop shadows | Relics, equipment, status icons |
| Dense gritty comic: heavy texture, scratch marks, dozens of small props | Shop background, shopkeeper, main menu background, home buildings, rest-site campfire, some cards |
| Saturated "magic" backgrounds: purple, magenta or teal skies behind the subject | Several cards |

### Palette

These colours are sampled from the enemy roster. Nearby tints and shades are fine.

| Role | Hex |
|---|---|
| Outline | `#1a100a` |
| Rust dark (coats, shadows) | `#602020` |
| Rust | `#a8432c` |
| Brown (leather, wood) | `#604030` |
| Brown shade | `#403020` |
| Khaki (cloth, paper) | `#b09070` |
| Khaki light / parchment | `#e8d6b0` |
| Ochre (caps orange, brass, hazard paint) | `#d09a2a` |
| Olive (army metal, canvas) | `#707050` |
| Gunmetal | `#505458` |
| Skin, warm | `#f0a060` |
| Accent: toxic green | `#9ccc3c` |
| Accent: energy cyan | `#4fd8e0` |
| Accent: danger red | `#c8382c` |
| Accent: block blue | `#5a8fb0` |

Card art backgrounds use the desert-dusk palette of the in-style cards: an ochre sky and
rust buttes. Use a dark night variant only when the card's subject needs it. Do not use
purple, magenta or teal skies.

### Three UI materials, drawn in that style

Every UI surface is a real object from the world, made of one of three materials. Draw
each with the same outline and two-tone fills as the enemies. Do not use generic
dark-teal slabs.

| Material | What it looks like | Used for |
|---|---|---|
| **Paper** | Light khaki parchment with a slightly torn edge, one flat shadow band, and a nail or tape at the top. | Map, legend, tooltips, event text, reward list, bounty posters, result screen, tutorial tips |
| **Scrap metal** | A plate painted rust, ochre or olive, with a flat chipped patch at one corner and at most two to four bolts drawn as simple outlined dots. No rivet fields, bulky corner plates or bevels. | Buttons, battle HUD (energy, piles, end turn), top bar, relic price tags, slots |
| **Canvas** | Olive or khaki canvas with a stitched seam, or a saddle blanket with a simple flat geometric border. | Shop rug, deck and pile viewer backdrop, rest-site choice cards |

### Icons

All icons belong to one family:

- Each icon is a single object in the enemy style, with an outline, two tones and at
  most one accent colour.
- The background is transparent. Do not put a badge behind the icon unless the table
  asks for one.
- The canvas is 128×128 RGBA. The subject fills the central 104×104, with a transparent
  margin around it.
- Every icon must stay readable at 40 px.
- **Exception:** map node icons are flat cream (`#e8d6b0`) silhouettes with an outline,
  because they sit on a dark octagon.
- Small UI and intent icons follow the project rule in `docs/art-style-reference.md`: one
  clear silhouette and one main colour, no faces, no skulls (except the elite and boss map
  icons, where the skull is the meaning) and no tiny salvage decoration.

### UI chrome is minimal (owner decision, 2026-11-15)

The user wants the UI chrome simpler than the approved style tile. This rule wins over
any row in sections A–H, over the material table above, and over the first tile. The
reference is `docs/art/previews/ui-v2-style-tile-v2.png`.

- Panels and buttons are plain rounded rectangles: one outline, one flat colour, and at
  most one hard shadow band along the bottom edge. On a nine-slice file, the band stays
  inside the bottom margin.
- No bolt dots, chipped patches, tape, nails, torn or curled paper edges, rope wraps,
  texture, highlights, gradients or glow.
- Hover and pressed states differ only by a lighter or darker fill, which the code tints.
  Every `*_outline.png` is a plain warm-white rim line of the same shape, transparent
  elsewhere, with no glow. The code shows it only for focus or a selected state.
- The end-turn button stands out by size and colour only. `end_turn_glow.png` is dropped.
- The energy orb is one flat circle with no highlight (`energy_orb_back.png` only).
  `energy_orb_gear`, `energy_orb_glow` and `energy_orb_glass` are dropped.
- UI icons are one silhouette with one flat fill (plus at most one accent area) and an
  outline, with no inner detail. This includes map node icons, intent, status, attribute
  and currency icons, and pile icons.
- The map parchment has simple edges and no fold creases. A node is an octagon holding
  one icon. The boss octagon is larger with a heavier rim, with no spikes or bolts.
- UI palette: parchment cream `#e8d6b0`, rust red `#a8432c`, charcoal (about `#3a3a3c`),
  warm dark-brown outline `#1a100a`, plus state accents (danger red, block blue, toxic
  green, energy cyan, caps ochre) and the intents' own meaning colours.
- Characters, enemies, card art, relics, equipment, scene backgrounds and the
  illustrations inside rest-site choices keep the full enemy-roster detail. This rule is
  for UI chrome only.
- The earlier review note asking for bolt dots on the end-turn button is withdrawn.

### UI icons and buttons after the SVG pass (owner decisions, 2026-11-24)

These decisions are newer than the rule above and win over it where they differ.

- **Claude now draws the small UI icons as SVG** in `tools/svg_icons/gen.py`. A script
  renders each one into the PNG path the game already loads. **Codex must not draw or
  overwrite these files.** The next render would replace them anyway.
  - `battle_scene/assets/images/ui/combat/intents/*.png` (section C intents; `multi.png`
    is unused and was left alone)
  - `run_system/assets/images/home/currency/{caps,scrap,core}.png` (the currency row of section J)
  - `run_system/assets/images/ui_kit_lightline/` icons:
    - `icon_heart`
    - `icon_gear`
    - `iconb_deck_stack`
    - `iconb_clock`
    - `iconb_cards_fan`
    - `icon_lock`
    - `glyph_close`
    - `slider_knob` (the bottle-cap grabber on the settings sliders)
  - `run_system/assets/images/ui_v2/icons/lock.png`
  - `run_system/assets/images/ui/start_screen/icon_button_{settings,language}.png`
- **The look the owner approved for those icons** (sample sheet, 2026-11-24):
  - a wobbly ink outline that is heavier on the lower right;
  - a flat fill plus one shadow tone, and at most one accent colour;
  - at most one small dent, seam or patch per icon.

  For these icons this replaces the "no inner detail" bullet above. Intents still use no
  skulls and no faces.
- **Map node icons keep their current hand-drawn art** (owner, 2026-11-25). An SVG
  redraw was tried and rejected; do not redraw `map/nodes/*.png` unless the owner asks.
- **The secondary button is cream, not charcoal.** `button_secondary_base.png` is a cream
  plate (`#f4e8cb`) with a 4 px ink rim, drawn in the same shape as the primary button.
  The game writes ink text on it. This replaces the row B description ("gunmetal plate")
  and the B bullet below.
- **Still Codex's work:**
  - status and attribute icons;
  - relics, equipment and the other item art;
  - everything else in sections B–J that is not listed above.

Row changes that follow from it:

- **A:** `legend_card` is a plain parchment rounded rectangle.
- **B:**
  - the secondary button is charcoal with no brass rim (replaced 2026-11-24: a cream plate, see above);
  - `panel_soft` is charcoal with no stitching;
  - the tooltip has no curl, but keeps its margins;
  - the banners are plain plates;
  - `divider` is a solid ink line;
  - `corner.png` is fully transparent.
- **C:**
  - `hp_fill` has no highlight;
  - intents have no sparks, drips or dust;
  - piles are single silhouettes;
  - badges and the nameplate are plain rounded shapes.
- **D:**
  - drop the extras: the heart's patch, the star's arrow, the gear's wrench, the globe's
    stamp style, the back arrow's tin scrap, the poster's pin;
  - `card_reward` is three fanned cards;
  - `remove_card` is a card with one cut line.
- **E:**
  - panels and rows are plain rounded rectangles, and the row has no left pocket;
  - `proceed_base` is a rust rounded rectangle;
  - victory and defeat banners are plain rust and charcoal plates.
- **F:**
  - `shop_rug` is a plain flat mat;
  - price tags are small cream rounded rectangles: red fill for sale, grey for
    unaffordable;
  - `relic_stand` is a flat oval plate.
- **G:** the choice-card frames are parchment rounded rectangles; their illustrations
  keep full detail.
- **H:**
  - options are cream rounded rectangles;
  - `option_locked` is grey with no padlock (the code adds `icons/lock.png`);
  - `art_frame` is a plain cream frame.

## Step 1: Style tile (deliver this first, then stop)

**File:** `docs/art/previews/ui-v2-style-tile.png`, 1920×1080 RGB.

Draw one composed sheet that shows:

- **Map:** a corner of the parchment map with three nodes (available, visited and
  unreachable), one boss node and the player token.
- **Buttons:** a primary and a secondary button, each in its normal and hover states.
- **Panel:** a paper panel holding an empty reward row.
- **Battle HUD:** the energy orb, a draw-pile icon and the end-turn button.
- **Icons:** six from the icon list: heart, caps, deck, map, settings and close.
- **Shop:** a paper price tag and one corner of the shop rug.
- **Redraws:** one sample each from the redraw list, placed beside the file it replaces:
  a relic (`repair_kit`), an equipment piece (`warden_helm`) and a card (`double_tap`).
- **Style check:** a copy of one roster enemy (`rust_brute`), so the match can be judged
  at a glance.

Leave label areas blank, as they will be in the game. Then hand the tile back for review.

## Step 2: Full set (only after the tile is approved)

There are two kinds of files below:

- **Drop-in** files replace a file at the same path and size. The game picks them up with
  no code change, so they must keep the exact size and the nine-slice margins given.
- **New** files go under `run_system/assets/images/ui_v2/`. Claude wires them in.

Nine-slice margins are written as left/top/right/bottom, in pixels. Inside a margin,
keep corners and edge details. The centre area between the margins gets stretched, so
keep it plain.

### A. Map (drop-in; the code already looks for these paths)

Folder: `run_system/assets/images/map/`.

The reference is the user's own map: warm parchment, dark octagonal nodes with cream
icons, thin dashed paths, a player token, and an orange walked path. The code draws the
paths; you draw only the files below.

| File | Size | What it is |
|---|---|---|
| `route_parchment.png` | 3730×1000 RGB | The whole act on one sheet of field-map parchment. It shows under the top bar and scrolls sideways. Add small vignettes in the enemy style (thin outline, flat two-tone fills, pale and low contrast) only in the top and bottom 130 px and the left and right 200 px: dry scrub, rock buttes, a leaning telegraph pole, a half-buried pipe, a broken windmill, a skull. The band y 130–870 stays plain paper: one flat colour with a few soft fold-crease bands. **No paths, nodes, roads or text.** Keep it pale. |
| `node_octagon_available.png` | 96×96 RGBA | Octagon base for a node you can pick now. Dark brown fill (around `#3a2f27`), a thick cream rim, a clean outline. Leave the centre flat, because the code draws the icon on top. |
| `node_octagon_visited.png` | 96×96 RGBA | The same octagon with a darker fill (around `#211a15`) and a thin dull rim. |
| `node_octagon_unreachable.png` | 96×96 RGBA | The same octagon as a light warm-grey wash with a thin rim (the code also fades it to 45%). |
| `node_octagon_boss.png` | 144×144 RGBA | A larger octagon with a heavier rim and rust spikes or bolts around the rim. |
| `nodes/*.png` (8 files below) | — | **Keep the current art (owner, 2026-11-25); skip these rows.** |
| `nodes/enemy.png` | 128×128 RGBA | Replaces the existing file at the same size. Revolver silhouette. Cream silhouette in the icon family. |
| `nodes/elite.png` | 128×128 RGBA | Replaces the existing file. Horned skull. |
| `nodes/rest.png` | 128×128 RGBA | Replaces the existing file. Campfire. |
| `nodes/merchant.png` | 128×128 RGBA | Replaces the existing file. Sack with a bottle cap on it. |
| `nodes/treasure.png` | 128×128 RGBA | Replaces the existing file. Strongbox. |
| `nodes/unknown.png` | 128×128 RGBA | Replaces the existing file. Question mark. |
| `nodes/relic.png` | 128×128 RGBA | Replaces the existing file. Crystal shard. |
| `nodes/boss.png` | 128×128 RGBA | Replaces the existing file. Crowned skull. |
| `start_flag.png` | 64×64 RGBA | Small orange cloth flag on a thin pole. The pole's foot sits at the bottom centre. |
| `legend_card.png` | 360×420 RGBA | Torn parchment card with an outline border and a nail at the top. Leave the inside plain. |

Map, new file (`run_system/assets/images/ui_v2/map/`):

| File | Size | What it is |
|---|---|---|
| `player_token.png` | 128×128 RGBA | A game-piece token of Cowboy Bill: his hat and poncho silhouette on a round wooden base, like a board-game pawn. The base's centre sits at the canvas centre plus 40 px down. |

### B. Shared UI kit (drop-in; restyles every panel and button at once)

Folder: `run_system/assets/images/ui/kit/`. Keep each file's exact size and nine-slice
margins, because the theme code applies those margins.

| File | Size | Nine-slice L/T/R/B | What it is |
|---|---|---|---|
| `button_primary_base.png` | 320×96 RGBA | 20/16/20/16 | Main action button (Depart, Proceed, End turn style). Rust-red painted scrap plate, a bolt dot in two corners, one flat chipped patch, a dark ink rim. Plain centre. |
| `button_primary_outline.png` | 320×96 RGBA | 20/16/20/16 | Only the rim of the same shape as a soft warm-white glow line, transparent elsewhere. The code shows it on hover. |
| `button_secondary_base.png` | 320×96 RGBA | 20/16/20/16 | Secondary button. **Done by Claude (2026-11-24):** a cream plate with an ink rim in the primary button's shape. Skip this row. |
| `button_secondary_outline.png` | 320×96 RGBA | 20/16/20/16 | **Done by Claude (2026-11-24):** a copy of the primary outline. Skip this row. |
| `panel_hard_9slice.png` | 96×96 RGBA | 24/24/24/24 | Paper panel: parchment with a torn edge and an outline border. This is the default for dialogs, reward lists and tutorials. |
| `panel_soft_9slice.png` | 96×96 RGBA | 24/24/24/24 | Quieter panel: darker, worn canvas with a stitched border, for backgrounds behind lists. |
| `tooltip_panel_9slice.png` | 320×96 RGBA | 55/43/91/32 | Small torn field-note paper. The right edge is slightly curled, which is why the right margin is wider. |
| `tooltip_shadow_9slice.png` | 320×96 RGBA | 55/43/91/32 | The same silhouette filled flat black at full alpha (the code fades it). |
| `banner_long.png` | 652×162 RGBA | — | Title banner: a nailed wooden plank or a painted tin sign with ragged ends. Plain centre for the title. Used on the reward, shop, rest, result and map screens. |
| `banner_short.png` | 360×96 RGBA | — | A short version of the same banner. |
| `divider.png` | 256×8 RGBA | 8/0/8/0 | An ink line drawn as rope or barbed wire, transparent background. |
| `corner.png` | 32×32 RGBA | — | A single nail head for panel corners. |
| `input_9slice.png` | 192×64 RGBA | 20/16/20/16 | Text field: a recessed paper strip with an outline border. |
| `dropdown_9slice.png` | 192×64 RGBA | 20/16/20/16 | Dropdown: the same strip with a raised tin edge. |
| `dropdown_arrow.png` | 32×32 RGBA | — | Small ink chevron. |
| `checkbox_unchecked.png` | 32×32 RGBA | — | Small tin square. |
| `checkbox_checked.png` | 32×32 RGBA | — | The tin square with an ink check mark. |
| `checkbox_unchecked_disabled.png` | 32×32 RGBA | — | Greyed version of the unchecked box. |
| `checkbox_checked_disabled.png` | 32×32 RGBA | — | Greyed version of the checked box. |

### C. Battle HUD

Drop-in files in `battle_scene/assets/images/ui/combat/`:

| File | Size | What it is |
|---|---|---|
| `hp_frame.png` | 250×16 RGBA | HP bar frame: a thin tin channel with an ink rim. Transparent inside. |
| `hp_track.png` | 250×16 RGBA | The empty track: dark recessed fill. |
| `hp_fill.png` | 250×16 RGBA | The current-HP fill: flat danger red with a one-tone highlight along the top. The code crops it horizontally. |
| `hp_loss.png` | 250×16 RGBA | The recent-loss fill: pale bone-white with the same shape. |
| `intents/*.png` (rows below) | — | **Done in SVG by Claude (2026-11-24); skip these rows.** |
| `intents/attack_1.png` | 64×64 RGBA | Small attack (under 5 damage): a short simple red sword. The project rule is that attack intents are red swords; the three sizes differ in blade length and width only. |
| `intents/attack_2.png` | 64×64 RGBA | Medium attack (5–19): a longer, broader red sword. |
| `intents/attack_3.png` | 64×64 RGBA | Big attack (20 or more): a big heavy red sword with one small flat spark. |
| `intents/block.png` | 64×64 RGBA | A simple blue shield silhouette. |
| `intents/buff.png` | 64×64 RGBA | A simple green upward arrow. |
| `intents/debuff.png` | 64×64 RGBA | A purple downward arrow with one drip. |
| `intents/card_debuff.png` | 64×64 RGBA | A card with a crack through it. |
| `intents/charge.png` | 64×64 RGBA | A simple orange warning mark (exclamation in a triangle, drawn as a shape). |
| `intents/death_blow.png` | 64×64 RGBA | A red crosshair over a cracked heart. |
| `intents/escape.png` | 64×64 RGBA | A running boot with dust. |
| `intents/heal.png` | 64×64 RGBA | A syringe with a plus sign. |
| `intents/multi.png` | 64×64 RGBA | Three small bullets in a row. |
| `intents/sleep.png` | 64×64 RGBA | A "Zz" drawn as a shape, not as font text. |
| `intents/status.png` | 64×64 RGBA | A junk card with a bent corner. |
| `intents/stun.png` | 64×64 RGBA | Circling stars. |
| `intents/summon.png` | 64×64 RGBA | A radio antenna sending waves. |
| `intents/unknown.png` | 64×64 RGBA | Question mark. |

New files in `run_system/assets/images/ui_v2/hud/`. Each one is drawn at twice its display
size.

| File | Size | What it is |
|---|---|---|
| `energy_orb_back.png` | 256×256 RGBA | Back plate: a round brass housing with a dark recessed centre and four bolt dots. |
| `energy_orb_gear.png` | 256×256 RGBA | A thin toothed gear ring that sits over the housing rim. The code rotates it, so it must be radially even and centred. |
| `energy_orb_glow.png` | 256×256 RGBA | An inner ring of warm ochre light: soft and additive-friendly, bright near the ring and transparent elsewhere. It rotates the opposite way to the gear. |
| `energy_orb_glass.png` | 256×256 RGBA | Front cap: a slightly domed glass lens over a bottle cap, with one highlight at the top left. Keep the middle 110 px fairly clear, because the energy number sits there. |
| `end_turn_base.png` | 440×180 RGBA | Big round-cornered rust tin plate with two bolt dots and a hand-painted look, larger and heavier than `button_primary_base.png`. Plain centre for the label. |
| `end_turn_outline.png` | 440×180 RGBA | Rim-only glow line for the same shape. |
| `end_turn_glow.png` | 440×180 RGBA | A soft additive warm glow around the plate (one of the allowed glow effects). The code pulses it when the player has no plays left. |
| `pile_draw.png` | 160×160 RGBA | Draw pile: a small stack of face-down cards tied with twine, seen at a slight angle. |
| `pile_discard.png` | 160×160 RGBA | Discard pile: a messy fanned stack of face-up cards, with blank faces. |
| `pile_exhaust.png` | 160×160 RGBA | Exhaust pile: a small smoking ash heap with a burnt card corner. |
| `pile_count_badge.png` | 72×72 RGBA | A round tin badge with an ink rim for the pile count. Plain centre. |
| `enemy_nameplate.png` | 320×56 RGBA | A small painted tin nameplate for an enemy name. Nine-slice 24/12/24/12. Plain centre. |
| `intent_number_badge.png` | 64×40 RGBA | An optional little paper tag behind the intent damage number. Plain centre. |

### D. Icon set

New files in `run_system/assets/images/ui_v2/icons/`. All are 128×128 RGBA in the icon
family.

| File | Subject |
|---|---|
| `heart.png` | HP heart: a cream heart with a red accent fill and a stitched patch. |
| `caps.png` | Bottle cap (the currency): flat side view with crimped edge, caps-orange accent. |
| `xp.png` | A sheriff star with a small arrow. |
| `floor.png` | A boot print or milestone marker. |
| `deck.png` | A stack of cards seen from the side. |
| `map.png` | A folded field map. |
| `settings.png` | A gear with a wrench. |
| `timer.png` | A pocket watch. |
| `language.png` | A globe drawn like a wanted-poster stamp. |
| `close.png` | An ink X, thick and slightly rough. |
| `back.png` | A left arrow painted on a tin scrap. |
| `sort.png` | Two stacked arrows (up and down). |
| `card_reward.png` | A fan of three blank cards with a star on the front one. |
| `relic_slot_empty.png` | An empty dashed circle, for an empty relic shelf slot. |
| `tool_slot_empty.png` | An empty dashed square with a small wrench, for an empty tool slot. |
| `block.png` | A simple shield, block-blue accent. |
| `bounty.png` | A pinned wanted poster. |
| `lock.png` | A rusty padlock. |
| `remove_card.png` | A card being cut by scissors. |

### E. Rewards, card choice and result

New files in `run_system/assets/images/ui_v2/rewards/`.

| File | Size | What it is |
|---|---|---|
| `reward_panel.png` | 560×700 RGBA | A tall sheet of worn parchment nailed at the top two corners, with a torn bottom edge and a faint dust stain. The rows sit on it, so keep the area from x 40–520 and y 120–640 plain. |
| `reward_row.png` | 804×172 RGBA | One reward row (shown at 402×86): a paper strip with an outline border and a slightly darker left pocket where the 56 px icon sits. Nine-slice 120/40/40/40. |
| `reward_row_outline.png` | 804×172 RGBA | Rim-only hover glow for the row. |
| `proceed_base.png` | 540×216 RGBA | Proceed button (shown at 270×108): a tin arrow sign pointing right, painted rust red, with two bolt dots. Plain centre for the label. |
| `proceed_outline.png` | 540×216 RGBA | Rim-only glow for the proceed sign. |
| `banner_victory.png` | 1300×320 RGBA | Victory banner: a wide plank sign with bottle caps nailed at both ends and a little warm sunburst behind it. Plain centre. |
| `banner_defeat.png` | 1300×320 RGBA | Defeat banner: the same plank, cracked and hanging at a slight tilt from one broken chain. Plain centre. |

### F. Shop

| File | Size | What it is |
|---|---|---|
| `run_system/assets/images/ui_v2/shop/shop_background.png` | 1920×1080 RGB | A **quiet** merchant tent interior: canvas walls, one hanging lamp, a few crates and the counter edge at the bottom. Keep x 1450–1920 and y 300–1080 open for the shopkeeper sprite. Keep x 80–1400 and y 200–1000 calm, because the goods rug lies there. Much less clutter and contrast than the current `shop_interior_bg.png`, in the enemy style. |
| `run_system/assets/images/ui_v2/shop/shop_rug.png` | 1400×820 RGBA | A saddle-blanket rug laid flat, with a woven geometric border in rust, ochre and teal and a plain centre. The goods sit on it in two rows. |
| `run_system/assets/images/ui_v2/shop/price_tag.png` | 160×64 RGBA | A paper price tag hanging on a string from the top left. Plain area for a cap icon and a number. |
| `run_system/assets/images/ui_v2/shop/price_tag_sale.png` | 160×64 RGBA | The same tag with a small red "slash" stamp shape. Do not write any word on it. |
| `run_system/assets/images/ui_v2/shop/price_tag_unaffordable.png` | 160×64 RGBA | The same tag, greyed and crumpled. |
| `run_system/assets/images/ui_v2/shop/relic_stand.png` | 160×160 RGBA | A small tin plate or wooden stand that a relic or tool sits on. |
| `run_system/assets/images/ui_v2/shop/remove_service.png` | 300×360 RGBA | The card-removal service as an object: an old paper shredder or a burn barrel with a card going in. The top 70% is the object; the bottom 30% stays plain for the price. |

### G. Rest site

| File | Size | What it is |
|---|---|---|
| `run_system/assets/images/ui_v2/rest/rest_background.png` | 1920×1080 RGB | Night camp in the wastes. Cowboy Bill (star hat, torn poncho, red bandana) sits on a crate at the left with a tin cup, beside a small campfire; the fire glow is one flat shape on the ground. Behind: dark buttes and a starry sky. The top-centre band (x 520–1400, y 200–900) stays dark and plain for the two choice cards. Approved 2026-11-17; the owner kept Bill after briefly asking for no character. |
| `run_system/assets/images/ui_v2/rest/choice_rest.png` | 512×340 RGBA | Choice card art: a bedroll and a steaming tin cup, drawn on a canvas card with an outline border. |
| `run_system/assets/images/ui_v2/rest/choice_forge.png` | 512×340 RGBA | Choice card art: an anvil with a glowing card on it, on the same canvas card. |
| `run_system/assets/images/ui_v2/rest/choice_outline.png` | 512×340 RGBA | Rim-only outline for a choice card, the same canvas and frame silhouette as the two choice cards. |

### H. Event screen

| File | Size | What it is |
|---|---|---|
| `run_system/assets/images/ui_v2/events/option_9slice.png` | 568×110 RGBA | Event option: a strip of paper with an outline border and a small nail at the left. Nine-slice 60/30/40/30. Plain centre. |
| `run_system/assets/images/ui_v2/events/option_outline.png` | 568×110 RGBA | Rim-only hover glow for the option, with the same margins. |
| `run_system/assets/images/ui_v2/events/option_locked.png` | 568×110 RGBA | The same strip, greyed, with a padlock at the left. |
| `run_system/assets/images/ui_v2/events/art_frame.png` | 1072×816 RGBA | A frame for the 1024×768 event illustration: a photograph pinned to a wooden board, with tape at the corners. Transparent in the 1024×768 middle. |

### I. Backgrounds and illustrations

These are larger pieces, so do them after A–H.

| File(s) | Size | What it is |
|---|---|---|
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act2_city_1920.png` | 2016×1176 RGB | Act 2 battle background, a ruined city in rust and grey. It has 48 px of extra bleed on every side, because the screen shake moves it. Compose it like `wasteland_battlefield_act1_v1.png`: a calm sky, a clear floor plane at y 650–760 (bleed included) where the characters stand, and no strong detail behind the hand area at the bottom. |
| `battle_scene/assets/images/backgrounds/wasteland_battlefield_act3_radiation_1920.png` | 2016×1176 RGB | Act 3 battle background, an irradiated zone with sickly green glow. Same rules as act 2. |
| `run_system/assets/images/events/backdrops/act_{1,2,3}.png` | 1920×1080 RGB | Replace the current files. These are very quiet flat backdrops in the enemy style: one horizon line, two or three soft shapes, and nothing in x 1100–1860 where the text column sits. |
| `run_system/assets/images/events/<event>_1024x768.png` | 1024×768 RGB | Redraw all event illustrations in the enemy style, keeping each scene's subject. The events are: `adrenaline_shot`, `buried_cache`, `caravan_checkpoint`, `collapsed_overpass`, `cursed_safe`, `deserter_charm`, `fortune_shrine`, `hooded_stranger`, `mutant_bazaar`, `rad_storm`, `stranded_trader` and `torn_coin_pouch`. Add the two second-page images, `cursed_safe_open` and `rad_storm_bunker`. That makes 14 images. Each scene is described in `assets/translations/ui_events.csv`, under `EVENT_<ID>_TITLE` and `EVENT_<ID>_PAGE_INITIAL`. |

### J. Redraw existing art in the enemy style (overwrite in place)

Each file below is in the game now but drawn in an off-style look. Redraw it in the
enemy style. Keep the same subject, the same silhouette idea and the same path, size and
format, so the game picks it up with no code change. Keep each item recognisable: a
player who knows the old icon should still recognise the new one.

| Files | Count | Size | Notes |
|---|---|---|---|
| `run_system/assets/images/relics/*.png` | 30 | 128×128 RGBA | Remove the glossy bevels, metallic gradients and shines. Draw each relic as one chunky object, like a prop held by an enemy. |
| `battle_scene/assets/images/equipment/*.png` | 15 | 256×256 RGBA | Remove the heavy metal rendering. Each piece should look as if it came off one of the roster enemies. |
| `battle_scene/assets/images/ui/equipment/*.png` | 15 | 256×256 RGBA | **Real item art**, not slot ghosts (corrected 2026-11-17): the generic equipment pieces, one per slot and rarity (`<slot>_<common|uncommon|rare>`), e.g. `head_common` is the Scavenger Cowboy Hat. Shown in rewards, the shop and the backpack. Redraw each as a full-colour item exactly like the set equipment above, keeping the old file's subject. |
| `battle_scene/assets/images/ui/status/*.png` | 19 | 64×64 RGBA | Status icons. Flat, with a 2 px outline and one accent colour each. Each must read at 32 px. |
| `battle_scene/assets/images/ui/attributes/*.png` | 5 | 64×64 RGBA | The five attribute icons, drawn in the same family as the status icons. |
| `run_system/assets/images/home/currency/*.png` | 3 | 128×128 RGBA | **Done in SVG by Claude (2026-11-24); skip.** |
| `run_system/assets/images/home/buildings_runtime/*.png` | 18 | Keep each file's current size | **Superseded 2026-11-26: the base becomes ship rooms (section K); skip.** Six buildings, each with three files: normal, `_hover` and `_pressed`. Redraw the normal file. The hover and pressed files are the same drawing, with the hover a little brighter and the pressed a little darker and shifted down 2 px. These are much simpler than the current gritty versions, each with about five details. |
| `run_system/assets/images/home/buildings/*.png` | 5 | 128×128 RGBA | **Superseded 2026-11-26 (section K); skip.** Small building icons matching the redrawn buildings. Leave `buildings_preview.png` alone. |
| `run_system/assets/images/shop/shopkeeper.png` | 1 | 768×1024 RGBA | The robot merchant, redrawn as a roster-style character: stocky, a big hat and poncho, one lantern, a few trinkets. It currently carries dozens of props; cut that to about five. |
| `run_system/assets/images/buildings/forge_bg.png` | 1 | 1920×1080 RGB | **Superseded 2026-11-26: the forge becomes the workshop room (section K); skip.** The forge interior, redrawn as a flat, quiet background in the act 1 style. |
| `run_system/assets/images/ui/start_screen/bottlecap_hunter_start_background_1920.png` | 1 | 1920×1080 RGBA | **Superseded 2026-11-26: the title screen becomes the ship bridge (section K); skip.** The main-menu saloon. Keep the composition (the robot cowboy at a poker table, a bar behind him), but use the enemy style with far fewer props. Keep x 80–760 and y 80–860 calm, because the logo and menu sit there. |

**Cards.** Most of the 51 card illustrations are already close to the anchor. Redraw only
the off-style ones below. Each is a 512×320 RGB file in
`battle_scene/assets/images/cards/player/`.

| Card file | Problem |
|---|---|
| `all_in.png` | Dark and rendered; the subject is hard to read. |
| `bone_breaker.png` | Gritty texture and too much detail. |
| `cowardice.png` | Nearly empty: a hat on the ground against a purple field. Give it a clear subject. |
| `curse_placeholder.png` | Dark painterly placeholder. Draw a proper curse card: a cracked, smoking bottle cap on a dark ground. |
| `dissect.png` | Gritty texture and too much detail. |
| `double_tap.png` | Gritty texture and too much detail. |
| `incinerate.png` | Gritty texture and too much detail. |
| `limit_break.png` | Gritty texture and too much detail. |
| `load_up.png` | Gritty texture and too much detail. |
| `preemptive_strike.png` | Gritty texture and too much detail. |
| `recoil_shot.png` | Gritty texture and too much detail. |
| `adrenaline.png` | The subject is a tiny speck in a big sky. Make the injector fill the frame. |
| `purge.png` | Shows a green alien who is not in the game, on a teal sky. Use Cowboy Bill or a roster enemy instead. |
| `weak_strike.png` | The same alien on a purple sky. Use Cowboy Bill or a roster enemy instead. |

**Skip (2026-11-18):** `curse_placeholder`, `double_tap`, `incinerate` and `preemptive_strike` are not used by any card in `content/cards/`, so leave those four files alone. That leaves 10 cards to redraw.

For every card, keep the subject in the middle 70% of the frame. The card shell covers
the edges.

**Keep as they are:** all 20 enemies, all hero art, the act 1 battle background, the title logo, and every card not named above (section M, added 2026-11-27, adds more cards).

### K. Company ship (added 2026-11-26)

The game moved to an absurd corporate sci-fi setting
(`docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`). The base is now the
company ship: five rooms switched by tabs in the top bar, and the title screen shows the
same ship. **Ship art is clean, mass-produced corporate sci-fi**, not wasteland: smooth
rounded light-grey and off-white panels, soft teal glow strips, glowing screens and status
lights, few objects with empty wall space, mint-green and yellow company colors on one logo
plaque and trims only, and no patches, rust, tape, exposed pipes or junk. Line, color and
detail level still follow the enemy roster. No readable text. First-person views; no hero
on screen; no doors.

**Art split (owner, 2026-11-27): the game draws all UI.** Buttons, keys, plaques, screens,
the job-board terminal and their glow and press feedback are drawn by Claude in code and
SVG, as separate layers that can move. Codex paints only the room itself (walls, ceiling,
floor, window, the view outside, the console body and calm props). Do not paint any
button, key, socket, plaque, screen or label; leave their zones as plain wall or console
surface.

The UI is already built against placeholder paintings
(`run_system/assets/images/ship/rooms/*.png`, drawn from `tools/svg_icons/ship_rooms.py`).
Each delivered painting **replaces the placeholder at the same path**; nothing else changes.
The owner-approved layout is Codex bridge concept v3 (2026-11-26). The top 104 px of every
room is covered by the ship top bar.

| Asset | Path | Size | Notes |
|---|---|---|---|
| Bridge | `ship/rooms/bridge.png` | 1920×1080 RGB | **Done: approved by the owner on 2026-11-27** (room only, every UI zone left plain). Optional touch-ups for a later pass: two or three wall panel seams; move or drop the two stray status dots at the top right. The brief it was drawn from: the room only (owner, 2026-11-27): big window with the orange planet low in it and a starfield in two or three depths; cool light-grey walls (around `#dfe5e3`/`#c9d2cf`, not warm off-white) with two or three large panel seams; a console body across the bottom whose front face is **plain** in the button zones. **The game draws** the job-board plaque and terminal, both wall screens and all three console keys with their sockets, so **do not paint them**: leave those zones as calm wall or console surface. Tech feel: one glow strip on the window frame, one thin teal strip along the console's top edge, one vertical light strip on the empty right wall and a few small status lights; soft teal halos where light falls on the panels. No lever, grip, rocket, hologram globe, rows of glow bars, rivets or clutter. |
| Medical bay, company shop, workshop, storage | `ship/rooms/{medical,shop,workshop,storage}.png` | 1920×1080 RGB each | **Done 2026-11-28** ([overnight report](2026-11-28-codex-overnight-report.md)), in the game. Same ship look. Keep x 120–1800, y 120–1000 calm: the room's UI panels sit there. Props on the sides and back wall: body-printer pods (medical), shelves and a vending machine (shop), robot arm and workbench (workshop), crates and lockers (storage). |
| Planet select | `ship/rooms/planet_select.png` | 1920×1080 RGB | **Done 2026-11-28**, in the game. Star map: dark space, faint orbit lines, sparse stars. No planets painted (the game draws them); keep x 1250–1890 calm for the info panel. |
| Planets | `ship/planets/planet_{0..4}.png` | 512×512 RGBA | **Planets 0–2 done 2026-11-28** and drawn on the star map (locked ones dimmed); planets 3 and 4 wait for their designs. Planet 0 = Rust Town (orange desert). Planets 1–4 = deep-sea cannery (blue), script planet (lilac), two to be decided; drawn once and shown dark when locked. |
| Title-screen bridge | `ui/start_screen/bottlecap_hunter_start_background_1920.png` (overwrite) | 1920×1080 RGB | **Done 2026-11-28**, in the game (the old dark saloon shade behind the menu is gone). The bridge seen idle or from further back; keep x 80–760 and y 80–860 calm for the logo and the plate menu. |

Bridge UI zones (1920×1080, from `ui/common/theme/ship_theme.gd`). The game draws every
object in this table on top of the painting (2026-11-27), so paint **plain surface** there,
a little larger than the rect (the game adds bezels and sockets of up to 22 px):

| Zone | Rect (x, y, w, h) | Paint there | The game draws |
|---|---|---|---|
| Board plaque | 40, 140, 380, 84 | Plain wall | Mint plaque with "悬赏任务" |
| Job board | 48, 236, 360, 520 | Plain wall | Terminal screen in a bezel, task rows, scanlines |
| Window | 450, 150, 1020, 540 | Window, starfield and planet | A few twinkling stars |
| Depart button | 690, 800, 540, 210 | Plain console face | Socket, yellow key cap, "出发", breathing glow |
| Staff-file key | 430, 830, 220, 170 | Plain console face | Socket, mint key cap, icon and "员工档案" |
| Database key | 1270, 830, 220, 170 | Plain console face | Socket, mint key cap, icon and "数据库" |
| Screen A | 1520, 270, 190, 160 | Plain wall | Screen in a bezel: next planet and contract level |
| Screen B | 1520, 460, 190, 150 | Plain wall | Screen in a bezel: job count and best act |

Locked rooms reuse the normal painting darkened in code; no separate dark versions are
needed.

### L. Scrap icon and ship room tabs (added 2026-11-27)

**Done 2026-11-28** ([overnight report](2026-11-28-codex-overnight-report.md)); all six files are in the game.

These six icons were Claude's SVG drawings; up close their lines looked crooked, so the
owner handed them to Codex. **This overrides the 2026-11-24 rule for these six files
only**; every other SVG icon stays Claude's. Overwrite each placeholder in place: exact
size, RGBA, fully transparent background, the icon centred with about 2 px of margin,
no text. Each must read at 40 px.

| File | Size | What | Look |
|---|---|---|---|
| `run_system/assets/images/home/currency/scrap.png` | 128×128 | a small bundle of scrap: a bent metal plate with one bolt | match the current `caps.png` (the owner likes it): same line weight, flat fill plus one shadow tone |
| `run_system/assets/images/ship/ui/tab_medical.png` | 96×96 | flask with a medical cross | ship look |
| `run_system/assets/images/ship/ui/tab_shop.png` | 96×96 | shopping bag | ship look |
| `run_system/assets/images/ship/ui/tab_bridge.png` | 96×96 | cockpit dome | ship look |
| `run_system/assets/images/ship/ui/tab_workshop.png` | 96×96 | wrench over a gear | ship look |
| `run_system/assets/images/ship/ui/tab_storage.png` | 96×96 | two stacked crates | ship look |

**Ship look:** steady, confident ink lines (no shaky wobble), clean rounded shapes, flat
fill plus one shadow tone, mint `#8fd9a8`, yellow `#f2cf45`, teal `#5fe3d6` and light grey;
no dents, patches, rust or seams. The five tabs are one set: same line weight, same
visual size and the same light source.

Deliver a contact sheet `docs/art/previews/ui-v2-L.png`: the six icons on a mid-grey
background at full size and again at 40 px, with the current `caps.png` beside them.

### M. Card art: Bill out, desert-dusk skies (added 2026-11-27)

**Done 2026-11-28** ([overnight report](2026-11-28-codex-overnight-report.md)); all 31 cards are in the game. One touch-up left:
`venom_coat.png` still has a pink-mauve floor; make it the same warm brown as
`brace_protocol.png` and keep everything else.

Two owner decisions (2026-11-27) override "keep every card not named above" in section J:

- **Cowboy Bill stays out of card art.** Show the object, gadget, effect or a roster enemy
  instead. At most a robot hand or forearm may enter from the frame edge; never Bill's
  face, hat, eye or body. If a weapon or tool needs a wielder, it enters from the frame
  edge and the wielder stays off-frame.
- **Desert-dusk skies only.** Ochre sky and rust buttes, as in `strike.png`, `reload.png`
  and `recoil_shot.png`. A dark warm night variant (deep brown-violet, never saturated
  purple, blue or teal) only where the subject is night. Cyan, toxic green and orange stay
  as small accents on the subject, never as the sky or a large field.

Every file is `battle_scene/assets/images/cards/player/<file>`, 512×320 RGB, overwritten
in place. Keep the subject in the middle 70% of the frame. Same card-art rules as
everywhere: one subject, at most one target, three to seven flat background shapes, no
text, no frame, no debris clouds or texture. Use `strike`, `reload`, `recoil_shot`,
`charged_shot` and `adrenaline` as card references, plus two roster frames.

**M1. Remove Bill (17 cards).** New subject for each:

| File | Card (effect) | New subject |
|---|---|---|
| `all_in.png` | All In (crits deal double) | Poker table close-up: a tall stack of bottle-cap chips shoved to the middle, a revolver lying beside it, two face-down cards. |
| `brace.png` | Brace (block, retain) | A dented scrap-metal shield plate planted in the sand, held up by a wooden prop, one bullet dent glowing. |
| `cowardice.png` | Cowardice (curse) | A small white rag tied to a bent revolver barrel, poking out from behind a rock. |
| `defend.png` | Defend (block) | A cyan energy barrier projected from a small salvaged emitter on the ground, stopping one bullet with an impact star. |
| `dissect.png` | Circuit Diagnosis (short circuit) | The `trash_robot` with its chest hatch open, cyan sparks inside, a probe tool reaching in from the frame edge. |
| `focus.png` | Focus (+Intelligence, draw) | A brass spyglass lens filling the frame, an orange crosshair reflected in the glass. |
| `hot_streak.png` | Hot Streak (crit, gain Loaded) | A revolver cylinder spinning mid-air, its rounds glowing hot orange, a thin curl of smoke. |
| `limit_break.png` | Overload (double damage) | A salvaged gun barrel overheating: glowing red-orange coils, two puffs of steam, one crack of energy. |
| `load_up.png` | Load Up (2 Reloads to hand) | Two brass speed-loaders dropping onto a wooden crate, bullets gleaming. |
| `lucky_streak.png` | Deadeye (+Luck, Deadeye) | A rifle-scope reticle centred on a tin can on a fence post in the dusk desert. |
| `panic.png` | Panic (curse) | A red-orange alarm beacon on a bent pole, spinning, with comic shake marks. |
| `purge.png` | Purge (Vulnerable, Weak) | An aerosol can, entering from the frame edge, spraying a sickly green cloud on a coughing `scrap_rat`. |
| `radiation_dust.png` | Radiation Dust (curse) | A lime-green radioactive dust devil crossing the desert past a half-buried hazard sign; the sky stays dusk. |
| `smoke_step.png` | Smoke Step (Intangible) | A grey smoke puff where someone just stood; boot prints lead into it and stop. |
| `stun_baton.png` | Stun Baton (stun) | A cyan-tipped stun baton, entering from the frame edge, tapping a `riot_hound`, which goes cross-eyed with small stars. |
| `sweep_arc.png` | Sweep Arc (damage to all) | A wide cyan crescent energy wave sweeping low across the desert floor, with a curved wake of sand. |
| `weak_strike.png` | Weakening Shot (damage, Weak) | A bullet trail from the frame edge hitting the `wasteland_killer`'s club arm, which droops. |

**M2. Desert-dusk sky (14 cards).** Keep each card's subject and composition. Change
only the sky and background field to the dusk palette (indoor scenes move outdoors or to a
warm brown interior). `chain_link.png` also loses Bill's arm and duster: show the revolver
spinning out of a leather holster with a speed arc.

`arc_flash`, `brace_protocol`, `chain_link`, `charged_shot`, `corrode`, `covering_reload`,
`deflector`, `hemorrhage`, `kinetic_baffle`, `leaking_wealth`, `rebar_wave`, `siphon`,
`spiked_guard`, `venom_coat`.

**Leave alone:** `piston_jab`, `reload`, `rust`, `strike`, `tape_patch` and `recoil_shot`
(only a robot hand, already in style), every other card not listed, and the six unused
files `cowboy_bill_gunshot`, `curse_placeholder`, `double_tap`, `incinerate`,
`preemptive_strike` and `strike_shooting_closeup`.

Deliver contact sheets `docs/art/previews/ui-v2-M1.png` and `ui-v2-M2.png`: each card at
full size, with its old version beside it (take the old file from git `HEAD`).

### N. Ship crew in company style (added 2026-11-28)

Owner, 2026-11-28: the crew in the ship rooms are redrawn in the ship style. Round 1 kept
each character and changed only the costume and props
([prompt](2026-11-28-codex-ship-crew-prompt.md),
[report](2026-11-28-codex-crew-report.md)).

Round 2, same day: the medical bot is approved and is now the target look. The goblin smith
and the mutant clerk still read as wasteland, so both characters go. The workshop shows a
company 3D printer with no character, and the shop clerk becomes a sales robot, a different
model from the medical bot. The full brief is the paste-ready prompt
[2026-11-28-codex-ship-crew-round2-prompt.md](2026-11-28-codex-ship-crew-round2-prompt.md).

Every piece looks like one company product line:

- off-white rounded plastic, round joints, a mint uniform or band and one yellow trim;
- small teal glows only;
- the same blank ID badge on every crew member.

These are ship art, so the planet rule of dents, seams and patches does not apply: no
patches, rust, leather, rags or junk. Line and two-tone fills still follow the enemy roster.

| File | Size | State | Piece |
|---|---|---|---|
| `run_system/assets/images/ui/clinic/npc_cyber_doctor.png` | 1024×1536 RGBA | Approved (round 1) | Medical bot: off-white plastic shell, mint scrub tunic, tablet with a heartbeat line, over-eager smile |
| `run_system/assets/images/ui/forge/forge_blacksmith_workbench.png` (overwrite) | 1004×1566 RGBA | Round 2 | Company 3D printer, no character: a rounded off-white cabinet whose glass chamber shows a teal beam printing a helmet. It must read at about 210×330 px. The file keeps its name because the game reads this path |
| `run_system/assets/images/ui/market/npc_shop_clerk.png` (overwrite) | 1024×1536 RGBA | Round 2 | Sales robot: short and round on a ball wheel, a screen face with a too-wide teal grin, mint polo and visor, holding a company canister. The game wires it into the shop once it lands |

Round 2 delivers the contact sheet `docs/art/previews/ui-v2-N2-crew.png` (round 1, new
beside the medical bot, and new over its room at in-game scale) and the report
`docs/handoffs/2026-11-28-codex-crew-round2-report.md`.

### Order of work

After the style tile is approved, deliver in this order and hand back after each group:

1. A (map) and B (shared UI kit). Their files are drop-ins, so they show up in the game at once.
2. C (battle HUD) and D (icons).
3. The relics, equipment, status, attribute and currency icons from J.
4. E (rewards), F (shop) and G (rest site), with the shopkeeper from J.
5. The cards from J.
6. H (events) and I (backgrounds).
7. K (company ship): the bridge first, then the four rooms, the title bridge and planet select.
   Done 2026-11-28 except planets 3 and 4.
8. L (scrap icon and the five room tabs). Done 2026-11-28.
9. M (card art without Bill, desert-dusk skies). Done 2026-11-28 except the `venom_coat` floor.
10. N (ship crew in company style). Round 1 done 2026-11-28 (medical bot approved); round 2
    is the 3D printer and the sales robot.

## Check before handing back

- Each file exists at the exact path, size and format listed.
- On every RGBA file, the transparent edges show no halo or matte when laid over both a
  black and a white background.
- On every nine-slice file, the corners stay intact when stretched to three times its
  size.
- Every icon stays readable when scaled down to 40 px.
- None of the images contains text.
- Every new or redrawn image looks at home next to `rust_brute_attack_0.png`. Check the outline
  weight, the two-tone fills, the absence of texture and gloss, and the palette.
- `python tools/check_missing_art.py` still reports 0 missing.
- For each section (A–L), add a contact sheet showing all of that section's files on a
  mid-grey background. Save it as `docs/art/previews/ui-v2-<section letter>.png`. Do not
  put contact sheets in the game's asset folders, because Godot would import them.
