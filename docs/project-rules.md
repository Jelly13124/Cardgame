# Project Rules

**Project:** 银河殖民局 / Galactic Colonization Bureau
**Last Updated:** 2026-12-01

---

## 0. Documentation Source of Truth

All first-party project documentation lives in `docs/`. The root `AGENTS.md` is
the concise agent entry point requested by the project owner; it must point back
to these canonical documents rather than inventing a separate style contract.

- `docs/PRD.md` defines product scope, gameplay systems, roadmap, and known tech debt.
- `docs/PROJECT_STRUCTURE.md` maps the codebase, scenes, data files, and assets.
- `docs/project-rules.md` defines non-negotiable art, asset, naming, and architecture rules.
- `docs/art-style-reference.md` defines the approved style contract, in-game visual exemplars, and prompt anchor.

Do not reintroduce root-level local workflow docs such as `skills/`; shared project process belongs in this folder. `AGENTS.md` is the only root-level instruction exception.

---

## 1. Art Style — Flat 2D American-Comic Sci-Fi

The game uses the confident dark outlines, large readable shapes, sparse interior details and broad cel shading of the approved Rust Town enemy roster. Use the same drawing style on the company ship, its employees, their equipment and visiting planets. The ship and field HUD share a navy rail, a mint edge, warm white lettering and a yellow payroll chip.

**Setting.** The colony company prints its employees into new bodies and dispatches them from its ship for one planetary assignment per run. Its first playable employee, Cowboy Bill, once starred in the company's westerns. When audiences moved on, the company sent its robot actor to fight on the frontier. He still wears his old screen hat and scarf. Weathered western materials belong to Rust Town's inhabitants, terrain and salvage. Company-issued equipment and payroll chips use clean casings, large inked outlines and flat colors. See `docs/art-style-reference.md` and `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`.

Do not use old project reference images as global style references. `docs/art/cowboy-bill-character-sheet-reference.png` may be used only to preserve Cowboy Bill's identity markers. Designs must stay original and must not copy named show characters, logos, exact scene layouts, franchise-specific props, embedded text, labels, speech bubbles, or UI framing.

For non-boss enemies, `docs/enemy-art-direction.md` is the identity and
animation source of truth. Its approved external study set is
`docs/art/external-references/rick-morty-s3e2-wasteland/`. Use those screenshots
only to study grounded nuclear-wasteland population design, recognizable body
plans, line treatment, flat color separation, and sparse staging. Never copy a
visible character, costume, mask, prop, vehicle, location, crop, or composition.

**Owner decision (2026-11-14):** every image in the game, AI-generated or not, follows the look of the 20-enemy roster redrawn on 2026-11-10 (commit `e8aa358`). That roster is the primary yardstick: when a written rule and the roster disagree, match the roster. Generated assets must attach two or three roster frames as image references, not rely on text alone. The full style bible and the redraw list are in `docs/handoffs/2026-11-14-codex-ui-art-handoff.md`.

The approved production exemplars are:

- `battle_scene/assets/images/enemies/*/attack/*_attack_0.png` (the 20-enemy roster redrawn on 2026-11-10) — the primary yardstick

- `battle_scene/assets/images/heroes/cowboy_bill/idle/` and `attack/` (the round-head redraw approved 2026-11-22; `cowboy_bill_identity_offbeat_v2.png` is the retired square-head sheet, kept only as an identity record)
- `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png` shows Rust Town's terrain. `run_system/assets/images/ship/rooms/` contains the five finished ship room paintings.
- `battle_scene/assets/images/cards/player/` supplies the collective card-art reference for line weight and composition. The 2026-11-29 direction places company weapons, a robot hand or an effect on abstract bands of color by card type. See `docs/art-style-reference.md`.
- `ui/common/theme/bureau_hud.gd` holds the shared ship and field HUD palette, spacing and icons. `ui/base/facility_console.gd` defines the ship's cream panels and mint or gold controls.

### Visual Rules

- **Resolution policy:** Frame sizes are technical output requirements only. A 128x128, 192x192, 256x256, 512x320, or 1920x1080 target is a file-size contract, not a style constraint.
- **Silhouettes:** Exaggerated and immediately readable, but built on a stable recognizable body plan. Oversized hats, chunky boots, patched capes, crooked antennas, bulky salvaged tools, hoses, and improvised gadgets are encouraged. Random blobs, object-with-legs bodies, abstract capsules, half-human/half-animal bodies, and arbitrary extra anatomy are not.
- **Materials (planet 1):** Simplified dusty leather, red cloth scarf, brass cuffs, dented grey-green metal, patched fabric, rubber hoses, glass lenses, exposed springs, toxic sludge, glowing canisters, and flat alien terrain. Ship art: smooth light-grey and off-white plastic panels, teal glow strips, glowing screens.
- **Color palette (planet 1):** Muted and dusty, darker than before (owner, 2026-12-03): low-saturation tan and warm brown bases, muted red cloth, grey-green metal, olive, slate and bone, with one muted accent per subject such as sickly toxic green, cyan plasma or an orange glow. Ship art: light grey and off-white with teal glow and mint-green and yellow company trims.
- **Accent color:** Use one or two small high-contrast glowing accents per character, item, or UI icon. Toxic green, cyan, and warm orange are the main glow colors.
- **Detail target:** Use the visual language of a Rick-and-Morty-style adult sci-fi TV cartoon: confident wobbly 2D linework, rubbery but recognizable anatomy, off-kilter proportions, expressive comedy faces, flat cel colors, and controlled medium-low detail. On planet 1 art, include a few purposeful dents, seams, patches, crooked joints, cables, or nuclear-wasteland survival cues so the world feels lived-in; ship art keeps the same line and detail level but is clean, with no patches, rust, tape or junk. Do not flatten the work into clean corporate vector art, preschool illustration, or generic children's-book minimalism. Never copy franchise characters, props, locations, or exact designs.
- **Outlines:** Thick black or very dark hand-drawn cartoon outlines. Keep interior contour lines to the minimum required to explain the form. Do not use thin realistic hairlines, sketchy concept-art hatching, dense panel seams, or interior scratches.
- **Shading:** Simple two-to-three value cel shading with broad shadow shapes. Flat fill plus one broad shadow is preferred. Avoid painterly rendering, photorealism, gritty texture, noisy grunge, gradients as material rendering, dithering, and dense material detail.
- **Background:** Character sprites, standalone props, UI icons, and FX use transparent backgrounds. Card illustrations and full-scene map/battle backgrounds are scene-ready rectangular PNGs with no baked UI, text, or labels. Background centers must stay low-detail and readable behind gameplay.
- **Card illustrations:** Player card art must be `512x320` landscape PNGs. Use one primary action, one clear subject and at most one target; build the scene from three-to-seven large flat background shapes plus sparse ground/alien marks. Small paired action accents such as one muzzle flash and one impact star are allowed. Add only purposeful character detail (planet 1 cards)—several dents, seams, patches, crooked joints, cables, or odd facial/eye marks—not texture noise. No dense rocks, debris clouds, scratch fields, rivet fields, material texture, hatching, cinematic concept-art lighting, or realistic mechanical panel detail. They are illustrations only and must not bake in card borders, cost badges, titles, rarity labels, type labels, description boxes, speech bubbles, UI, or text.
- **UI icons:** Small UI components and combat intent icons must prioritize simple readability over themed detail. Attack is a simple red sword, block is a simple blue shield, buff is a simple green arrow/glow, and charge is a simple orange warning mark. Avoid skulls, character faces, clutter, and tiny salvage decoration in these icons. The small UI icons (top bar, main menu buttons, intents, currency, card reward, piles, lock and close) are drawn by Claude as SVG in `tools/svg_icons/gen.py`. They are rendered into their PNG paths and are not redrawn by hand or by Codex, except the scrap currency icon and the five ship room tab icons, which the owner handed to Codex on 2026-11-27 because they looked crooked up close (handoff section L). The owner approved their look on 2026-11-24: a wobbly ink outline that is heavier on the lower right, a flat fill plus one shadow tone, and at most one small dent, seam or patch. Map node icons are not SVG: they keep their hand-drawn art (owner, 2026-11-25).
- **UI screens:** Base, shop, forge, clinic, market, job board, inventory, and modal screens use the simple line-art 2D American comic / TV-animation UI direction anchored by the approved `docs/art/previews/ui-v2-style-tile.png` and the three UI materials in `docs/handoffs/2026-11-14-codex-ui-art-handoff.md`: lightweight borders, flat color blocks, sparse panel lines, clear button hierarchy, and minimal material rendering. The shared `ui/common/run_top_bar.gd` remains visible and unchanged on every in-run screen (map, battle, event, rest, card upgrade, deck, reward, and shop). Interactive page content starts below the component's full `BAR_HEIGHT`; scene art may continue behind the transparent relic shelf from `PAGE_ART_TOP`. Pages must never hide, duplicate, or paint over the run top bar. In battle, hand cards that can be played show a constant shape-hugging outline as a playability cue (STS2 style) that disappears as soon as the card cannot be played. Every other card preview shows only the card in its normal state; its surrounding outline is an interaction highlight that appears on hover/focus and disappears immediately afterward. No card outline may be a decorative frame or large empty container. Avoid thick metal frames, bulky corner plates, rivet fields, dense scratches, heavy bevels, dark fantasy ornament, and Diablo-like rendered-metal UI.

### Character Anchors

- **Style standard:** `docs/art-style-reference.md` is the active global style contract. The approved in-game exemplars listed above are the practical visual yardstick. Old reference images are not global style anchors.
- **Cowboy Bill.** The first playable employee faces right and has one large orange camera eye, a hat with a star, a red scarf and chunky boots. The 2026-11-29 direction gives his company-printed body a clean casing and a company laser pistol.
- **Enemies.** Western wasteland governs enemy art in the wilds and village. The three approved animal designs are Scrap Rat, Cinder Gullet and the original white, spotted Riot Hound. Enemies face left. Use their anatomy, posture or equipment to explain how they fight. Follow the [enemy design and animation rules](enemy-art-direction.md).

### Canonical Prompt Source

Use the single prompt anchor and asset-specific additions in
`docs/art-style-reference.md`. Do not copy a second prompt into this file or an
asset spec; linking to the canonical section prevents future wording drift.

### Prohibited

- No old visual reference image as a global style source.
- No direct copies of copyrighted characters, named show characters, logos, exact show-specific designs, franchise-specific props, or scene layouts.
- On planet 1 art: no clean, shiny, futuristic-clean, realistic military, or glossy hard-surface concept-art aesthetics. Ship art is clean by design (see the setting note in section 1) but still never shiny, realistic or glossy concept art.
- No realistic shading, photorealistic lighting, dense hatching, noisy grunge, or painterly over-rendering.
- No previous art-reference family, pixel-art anchor, painterly rendered anchor, or generic cartoon reference.
- No prompt language that treats file dimensions as the art style. Use the active original 2D American-comic anchor instead of earlier anchors unless the owner explicitly asks for a one-off different style.
- No dense noise, tiny repeated debris, cluttered map centers, or over-rendering that hides the cartoon silhouette.
- No assets that do not visually fit the same original 2D American-comic world (planet 1 sci-fi western, or the clean company ship in the same line and flat-fill style).

---

## 2. Asset Generation - Production Pipeline

All final in-project visual assets must be PNG art that follows the original 2D American-comic rules above. Source generation can use the available image-generation pipeline, but generated sheets must be post-processed into transparent or scene-ready PNGs before being referenced by Godot.

### Required Outputs

| Asset Type | Output |
|---|---|
| Character / enemy animation | Transparent PNG frames or a rig bound to approved character art in the entity subfolder |
| Card illustration | PNG card art referenced by card JSON |
| Battle / map background | PNG background art with no UI or characters baked in |
| UI icon / FX | Transparent PNG icon or sprite frame |

### Prompt Requirements

- Preserve the exact original 2D American-comic language from section 1 and `docs/art-style-reference.md`.
- Match the approved in-game exemplars before matching any written description.
- Prefer side-view full-body sprites for combat units.
- Final enemy frames must face left toward the player. Do not rely on a global runtime flip to correct mixed source orientations.
- Hero frames must face right toward enemies.
- Keep animation sheets on a solid `#FF00FF` background for chroma-key cleanup.
- Keep card and background art free of text, logos, UI labels, and baked-in characters unless the asset is specifically a character illustration.
- Keep player card illustrations at `512x320` unless the card scene layout is intentionally changed at the same time.
- Name the colour groups and their 60/30/10 area ratio, and list the banned colour treatments. Generate icon families on one 3×2 grid sheet, and check every icon at its smallest in-game size. Attach Bill's model sheet to every Bill asset. The rules are in `docs/art-style-reference.md` (owner, 2026-12-02).

---

## 3. Sprite Pipeline

Follow this pipeline for every new character or enemy:

1. Generate a contained sheet - same character, same scale, solid `#FF00FF` background.
2. Post-process frames - chroma-key cleanup, split frames, align to a shared baseline.
3. Verify PNG output - confirm transparent PNG frames, consistent dimensions, and correct facing direction.
4. Save to project - place in the correct per-entity subfolder (see section 4 below).
5. Isolate intermediates - raw sheets may stay in a `generated_sheet/` folder only if they match the current animation contract; gameplay must reference only final PNGs.
6. Wire in Godot - use data-driven IDs where available; character systems load frames at runtime.

---

## 4. Asset Folder Structure (Expandable - Must Follow Exactly)

Each entity has its own named subfolder. Individual frame sequences live in `idle/`, `attack/` or an optional `charge/` folder. Bill's playable actions use the SpriteCast strips and Godot SpriteFrames in `cowboy_bill/spritecast/`. Rust Titan, Armored Patrol, Chrome Warden and Siege Breaker each bind their approved `attack_0` painting with a local `rig.json`.

```text
battle_scene/assets/images/
|-- enemies/
|   |-- generate_enemy.ps1        <- shared generation script for ALL enemies
|   |-- trash_robot/              <- one subfolder per enemy sprite_id
|   |   |-- attack/
|   |   |   |-- trash_robot_attack_0.png
|   |   |   |-- trash_robot_attack_1.png
|   |   |   |-- trash_robot_attack_2.png
|   |   |   `-- trash_robot_attack_3.png
|   |-- junkyard_tyrant/
|   |   `-- attack/               (4 frames)
|   `-- wasteland_robber/         <- future enemy, same pattern
|       `-- ...
|-- heroes/
|   `-- {hero_id}/                <- one subfolder per hero
|       |-- spritecast/           (Bill's live shot and hit cels with per-cel sockets)
|       |-- rig/                  (Bill's archived skeletal performance for comparison)
|       |-- idle/                 (original standing sequence)
|       |-- attack/               (Bill's original eight-frame shot)
|       `-- {hero_id}_portrait.png
|-- cards/
|   `-- player/                   <- card art, referenced by front_image in JSON
`-- backgrounds/                  <- battle scene backgrounds
```

### Rules

- **One subfolder per entity** - never put two enemies' frames in the same folder.
- **Subfolder name = `sprite_id`** - must match exactly what is in the enemy JSON.
- **Animation frames go in per-animation subfolders** - `idle/` and `attack/`; add optional future animation folders only when runtime actually plays them.
- **Combat poses.** Bill's 24-cel SpriteCast shot keeps his boots planted. The grey elbow bearing stays visible between the ivory plates as his pistol rises and returns to his hip. The draw can hold its final cel until combat fires, including on charged shots. Gaining Block briefly projects a translucent shield from his hat brim to his boots while he keeps his current pose. On both sides the HP fill and full rail turn blue while Block remains. The badge at the left of the rail shows current Block. Enemies use the same physical shield illustration above their heads as the numbered badge beside HP. The overhead number shows how much Block the next action will grant. Ordinary enemies breathe over their first attack frame. [Enemy animation](enemy-art-direction.md#attack-animation)
- **One-off images stay at the entity root** - portraits and single static images do not need animation subfolders.
- **No loose animation PNGs at the parent `/enemies/` folder or entity root** - always use a named animation subfolder.
- **Generation script lives inside the entity subfolder** it generates art for when the script is entity-specific; shared scripts may live at the asset category root.
- **Delete disposable resize intermediates** before committing, such as `_ref.png` and `_ref_64.png`.
- **Godot `.import` files stay** - they are auto-generated and must not be manually edited.

---

## 5. Naming Conventions

| Asset | Pattern | Location | Example |
|---|---|---|---|
| Animation frame | `{sprite_id}_{anim}_{n}.png` | `enemies/{sprite_id}/{anim}/` | `enemies/trash_robot/attack/trash_robot_attack_0.png` |
| Generation script | `generate_enemy.ps1` | `enemies/` or entity folder | `enemies/generate_enemy.ps1` |
| Enemy JSON | `{enemy_id}.json` | `content/monsters/` | `acid_spitter.json` |
| Hero JSON | `{hero_id}.json` | `content/characters/` | `cowboy_bill.json` |
| Card JSON | `{card_id}.json` | `content/cards/` | `strike.json` |
| Equipment JSON | `{item_id}.json` | `content/equipment/` | `gear_accessory_common.json` |
| Relic JSON | `{relic_id}.json` | `content/relics/` | `cracked_battery.json` |

---

## 6. Code Architecture Rules

### General

- **Data-driven everything** - new enemies, cards, equipment, and relics require only JSON unless a new shared behavior is needed.
- **No art logic in `.tscn` files** - all sprite loading happens in GDScript at runtime.
- **Factory pattern** - use static `create(id)` functions where the codebase already exposes them.
- **Fallback gracefully** - if a texture or JSON is missing, `push_warning()` and continue; never crash.

### Enemy Sprites

- `EnemyEntity.ENEMIES_DIR` = `"res://battle_scene/assets/images/enemies/"`
- Frames resolve as: `{ENEMIES_DIR}{sprite_id}/{anim}/{sprite_id}_{anim}_{n}.png`
- Enemy PNGs are stored already facing left toward the player; `EnemyEntity` must not apply a blanket horizontal flip.
- To add a new enemy: create subfolder + JSON. Zero GDScript changes should be required unless introducing new shared behavior.

### Adding New Content - Checklist

| Content | Steps |
|---|---|
| **New enemy** | 1. Create `enemies/{sprite_id}/` with frames. 2. Add `content/monsters/{id}.json` with `sprite_id`. |
| **New card** | 1. Add `content/cards/{id}.json` with `effects[]`. 2. Add card art under `assets/images/cards/player/`. |
| **New equipment** | 1. Add `content/equipment/{id}.json`. The validator requires a `bonuses` key (`{}` for the generic pieces; set pieces may carry a small fixed baseline). Drops roll their stats as affixes from `core/meta/affixes.gd`, so design stats there, not in `bonuses`. |
| **New relic** | 1. Add `content/relics/{id}.json` and list it in a relic pool. 2. Use existing triggers; for new behaviour add a `script` extending `core/listeners/data_relic.gd`. |
| **New hero** | 1. Add hero JSON. 2. Add hero sprite under `heroes/{hero_id}/`. |

### Content Catalog — Design-First Workflow (Non-Negotiable)

The browsable tables under `docs/catalog_html/` (cards / relics / equipment / enemies /
tools / events / bounties / affixes / keywords) are the reference for *what content exists*.
They are **generated** from the JSON data + translation CSVs + `core/meta/affixes.gd` by
`tools/gen_catalog_html.py`. Treat the catalog as the design surface, and work in this
order for ANY content add / remove / retune:

1. **Design in the catalog first.** Before writing data, open the relevant catalog page
   and plan the change against the full existing set — naming, cost/rarity/tier numbers,
   power curve, and consistency with sibling content.
2. **Then implement in the game data** — the JSON (+ translation CSVs + any wiring per the
   checklist above).
3. **Regenerate and verify.** Run `python tools/gen_catalog_html.py` and confirm the new
   content appears as intended. **A content change is not "done" until the catalog matches
   the game data** and the smoke gate passes.

**Never hand-edit the HTML** — a regen overwrites it. If a content type has no catalog page
yet, add a `build_*()` for it in `gen_catalog_html.py` (plus a `nav()` link) rather than
leaving it untracked. `docs/catalog_html/index.html` is the **combined single-page view**
(left-side tabs over every category) — the handiest surface for balance/number passes; the
per-category pages are kept too.

---

## 7. Prohibited

- Do not commit API keys to version control (`.env`, `.mcp.json`, `.mcp/`, `.gemini_key` and `.gemini_art_tmp/` are gitignored).
- Do not use ColorRect or procedural geometry as final art; temporary debug placeholders only.
- Do not use non-PNG formats in Godot (convert WebP/JPEG to PNG before importing).
- Do not hardcode sprite paths in `.tscn` files; always load programmatically.
- Do not put multiple enemies' assets in the same folder.
- Do not leave unused files in the project; delete disposable generation intermediates before committing.
- Do not add card-specific or enemy-specific logic to shared systems; all variance goes in JSON where possible.
- Do not add root-level local `skills/` workflow docs; keep project documentation centralized in `docs/`.
