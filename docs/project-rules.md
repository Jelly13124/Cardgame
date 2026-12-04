# Project Rules

**Project:** 银河殖民局 / Galactic Colonization Bureau
**Last Updated:** 2026-12-03

Asset pipeline, folders, naming and code rules. Every visual rule (style, palette,
Bill, enemies, cards, icons, UI art and prompts) lives in [art-direction.md](art-direction.md);
the documentation map is [README.md](README.md).

---

## 1. Asset Production

All final in-project visual assets are PNG art that follows [art-direction.md](art-direction.md). Source generation can use the available image-generation pipeline, but generated sheets must be post-processed into transparent or scene-ready PNGs before being referenced by Godot.

### Required Outputs

| Asset Type | Output |
|---|---|
| Character / enemy animation | Transparent PNG frames or a rig bound to approved character art in the entity subfolder |
| Card illustration | PNG card art referenced by card JSON |
| Battle / map background | PNG background art with no UI or characters baked in |
| UI icon / FX | Transparent PNG icon or sprite frame |

---

## 2. Sprite Pipeline

Follow this pipeline for every new character or enemy:

1. Generate a contained sheet - same character, same scale, solid `#FF00FF` background.
2. Post-process frames - chroma-key cleanup, split frames, align to a shared baseline.
3. Verify PNG output - confirm transparent PNG frames, consistent dimensions, and correct facing direction.
4. Save to project - place in the correct per-entity subfolder (see section 3 below).
5. Isolate intermediates - raw sheets may stay in a `generated_sheet/` folder only if they match the current animation contract; gameplay must reference only final PNGs.
6. Wire in Godot - use data-driven IDs where available; character systems load frames at runtime.

---

## 3. Asset Folder Structure (Expandable - Must Follow Exactly)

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
- **Combat poses** follow [art-direction.md](art-direction.md) sections 5 and 6.
- **One-off images stay at the entity root** - portraits and single static images do not need animation subfolders.
- **No loose animation PNGs at the parent `/enemies/` folder or entity root** - always use a named animation subfolder.
- **Generation script lives inside the entity subfolder** it generates art for when the script is entity-specific; shared scripts may live at the asset category root.
- **Delete disposable resize intermediates** before committing, such as `_ref.png` and `_ref_64.png`.
- **Godot `.import` files stay** - they are auto-generated and must not be manually edited.

---

## 4. Naming Conventions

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

## 5. Code Architecture Rules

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

## 6. Prohibited

- Do not commit API keys to version control (`.env`, `.mcp.json`, `.mcp/`, `.gemini_key` and `.gemini_art_tmp/` are gitignored).
- Do not use ColorRect or procedural geometry as final art; temporary debug placeholders only.
- Do not use non-PNG formats in Godot (convert WebP/JPEG to PNG before importing).
- Do not hardcode sprite paths in `.tscn` files; always load programmatically.
- Do not put multiple enemies' assets in the same folder.
- Do not leave unused files in the project; delete disposable generation intermediates before committing.
- Do not add card-specific or enemy-specific logic to shared systems; all variance goes in JSON where possible.
- Do not add root-level local `skills/` workflow docs; keep project documentation centralized in `docs/`.
