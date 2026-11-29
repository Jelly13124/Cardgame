# Project Structure - Roguelite Card Game (Original 2D American-Comic Sci-Fi Western)

This guide provides a precise map of the codebase for adjusting the UI, logic, and assets.

**Last audited:** 2026-11-24. Runtime code and JSON remain authoritative when
this map falls behind implementation.

## Documentation

All first-party project documentation lives in `docs/`.

*   **Product Requirements**: `docs/PRD.md`
    *   *Product scope, gameplay systems, roadmap, and known tech debt.*
*   **Project Structure**: `docs/PROJECT_STRUCTURE.md`
    *   *This file. Use it as the quick map for code, scenes, data, and assets.*
*   **Project Rules**: `docs/project-rules.md`
    *   *Non-negotiable art direction, asset pipeline, naming, and architecture rules.*
*   **Art Style Reference**: `docs/art-style-reference.md`
    *   *Approved original 2D American-comic / lightweight UI07 style contract for all future assets.*
*   **Enemy Art Direction**: `docs/enemy-art-direction.md`
    *   *Current non-boss enemy silhouettes, palette separation, and restrained attack-motion rules.*
*   **External Wasteland Study Board**: `docs/art/external-references/rick-morty-s3e2-wasteland/`
    *   *Documentation-only visual study material and its non-copying usage rules.*

Project conventions belong here, in `docs/project-rules.md`, or under
`docs/conventions/`.
Code layering, the target directory structure and the uid reference rule are in
`docs/conventions/architecture-layers.md` (checked by `tools/check_layers.py`).

---

## 🃏 Card System (UI & Data)

### 🎨 Visuals & UI Adjustment
*   **Main Card Scene**: `ui/battle/play_card.tscn`
    *   *Where to adjust nodes, banners, font sizes, and container positions.*
*   **Card Logic & Colors**: `ui/battle/play_card.gd`
    *   *Where the live math is calculated and Rarity Colors (Silver/Blue/Golds) are defined in `RARITY_COLORS`.*
*   **Highlight**: `ui/battle/card_highlight.gdshader`
    *   *The shape-hugging outline: always on for a playable hand card, hover/focus only elsewhere.*

### 📄 Card Data (JSON)
*   **Player Cards**: `content/cards/`
    *   *Where individual cards (Strike, Defend, etc.) are defined with their stats, rarity, and effects.*
*   **Enemy Cards**: `content/monsters/`
    *   *Definitions for enemy moves, behavior patterns, and required encounter identity `tier` (`minion|normal|heavy|elite|boss`).*

---

## ⚔️ Battle Scene (Combat & Layout)

### 🏗️ Battlefield UI
*   **Main Scene**: `ui/battle/battle_screen.tscn`
    *   *The root scene where nodes for the Player, Enemies, and Deck are positioned.*
*   **Battle Screen (room)**: `ui/battle/battle_screen.gd` — views, input, targeting, HUD and post-combat routing; animations through `ui/battle/battle_presenter.gd`, card nodes mirrored from the piles by `ui/battle/hand_view.gd`, creature views `ui/battle/{player_view,enemy_view}.gd`
    *   *`player_view.gd` owns the hero's motion:*
        *   *the timed attack frames (`ATTACK_FRAME_SECONDS`; the attack plays frames 1–7);*
        *   *the idle breathing stretch, pivoted on the feet;*
        *   *the recoil shove that `gunshot_fx.gd` triggers on the firing frame;*
        *   *the muzzle position, which follows the barrel tip of each frame.*
    *   *`battle_presenter.gd` applies an enemy attack's damage on its hit frame (`enemy_view.attack_contact`), not when the animation ends.*
    *   *Handles high-level battle transitions and UI refreshes when stats change.*
*   **Hand and creature layout (STS2 values)**: `ui/battle/sts2_hand.gd` (hand slot positions, angles and scale, hover lift and neighbour push; cards drawn at STS2's 300 px width) and `ui/battle/sts2_creature_layout.gd` (hero and enemy positions, crowded-field shrink), applied by `battle_screen.gd` `layout_creatures()`
*   **Targeting**: `ui/battle/targeting_arrow.gd`
    *   *Logic for the "Zap" arrow when playing Attack cards.*

### ⚙️ Combat Logic
*   **Core Engine** (`core/combat/`, no scene tree): `combat_manager.gd` (STS2 CombatManager: setup, turns, card play queue, outcome), `combat_state.gd`, `creature.gd`, `monster_moves.gd`, `intents.gd`, `card_instance.gd`, `piles.gd`, `enemy_turn.gd`, `combat_commands.gd`, `combat_effects.gd`, `combat_presenter.gd` (null presenter: a whole fight runs headless, see `tests/combat_simulation_test.gd`), plus the value pipeline, hooks and rule listeners; `core/effects/` (effect registry and catalog, run-context effects)
    *   *The brain of the game. It resolves all card effects (damage, block, buffs) triggered by JSON data.*
*   **Run layer** (`core/run/`, data in `content/acts`, `content/encounters`, `content/runs`, `content/economy`): `acts.gd` (the active run configuration — demo or full — and each act's floors, boss, encounter bands, elites, multipliers, map rules, extract rewards), `map_generator.gd` (the whole act map: 12 floors of 1–4 nodes and their links), `map_travel.gd`, `encounters.gd`, `combat_rewards.gd` (a battle reports its result; this grants rewards and picks the route), `rewards.gd` (loot, card draft, attribute choices), `card_pools.gd` (reward/shop/discover pools; hero `exclusive_cards`, run `reward_pools`), `rooms.gd` (start-relic offers from the hero JSON, the "?" fallback table, treasure). Base market rules: `core/meta/market.gd`. Debug keys: `autoload/debug.gd`. A new act is a data file plus an entry in the run configuration's `acts`.
*   **State and saves**: `core/run/run_state.gd` and `core/meta/profile_state.gd` hold the persisted run and profile data (plain data); the `RunManager` / `MetaProgress` autoloads (`autoload/`) forward their fields to them. `core/save/run_save.gd` (schema v9) and `profile_save.gd` (v3) serialize them and migrate older saves once on load through `core/save/migration_chain.gd`; samples of older versions (`run_v1`, `run_v3`, `meta_v1`, `meta_v2`) live in `tests/fixtures/saves/` and are migrated by `tests/save_migration_test.gd`. UI changes base gear through `core/meta/base_inventory.gd` and map position through `core/run/map_travel.gd`. `run_system/` now holds art assets only.
*   **Status Effects**: `core/combat/status_effects.gd` (badges: `ui/battle/status_badges_view.gd`)
    *   *System for managing Short Circuit, Burn, Weak, Vulnerable, Stun, and persistent player powers.*
*   **Discover**: `ui/battle/discover_modal.gd` (full-screen 3-choose-1 popup) + `core/run/card_pools.gd` (rolls candidates by card type / theme tag). Driven by the `discover` effect (`core/combat/combat_effects.gd`); the picked card enters the hand for this combat only (optional `free` = 0-cost via the card instance's `cost_override`). Triggered by the 3 discover **tools** (`blood_kit`, displayed as Circuit Kit; `munitions_crate`; `field_kit`) — the demo discover *cards* were removed 2026-07-01, so discover is tool-only. Candidates suppress the "playable" glow and drive their keyword tooltip from the overlay button.

---

## 🗺️ Progression & Meta-Progression

### 💰 Loot & Rewards
*   **Reward Screen**: `ui/rewards/loot_reward.gd`
    *   *Loot by node type: normal = gold + 3-choose-1 card draft + Luck-scaled tool + Luck-scaled common equipment; elite = card draft + Luck-scaled uncommon equipment; boss reward handled in `battle_screen._victory` (guaranteed rare equipment). After PROCEED it spends queued level-up attribute picks (`pending_attr_points`, pick 1 of 3 attributes).*
*   **Card Factory**: `ui/battle/card_framework_adapters/cached_card_factory.gd` (extends the addon's `addons/card-framework/json_card_factory.gd`; wired through `my_card_factory.tscn`)
    *   *Loads `content/cards/{card_id}.json` and returns Card nodes.*

### 🛒 Shop & Rest
*   **Merchant Room**: `ui/shop/merchant_room.tscn` + `.gd` (slots in `merchant_slot.gd`, card removal in `merchant_card_removal.gd`; stock in `core/run/merchant/`)
    *   *A merchant node on the map opens this. `core/run/merchant/merchant_inventory.gd` builds 6 cards + 3 tools + 3 relics + the card-removal service as entries; each entry owns its stock, its price (base, variance and sale, then Charm, ascension and relic hooks) and its purchase. Equipment is not sold here.*
*   **Rest Choice Modal**: built inline in `map_scene.gd` (`_open_rest_choice`)
    *   *HEAL 25% HP or UPGRADE A CARD (opens `card_upgrade_modal.gd`).*

### ⬆️ Card Upgrade System
*   **Upgrade logic**: `core/run/card_upgrade.gd` (upgrade resolver) — `resolve(card_info)` returns the upgraded `card_info` (bumped cost/description/effects). **Hybrid**: a bespoke top-level `upgrade` block overrides cost/title/description/effects (effects = full replacement), else `formula()` bumps beneficial numeric fields (damage +2 / block +3 / attr+energy +1 / status stacks +1 / draw +1); `is_upgradeable()` returns false for curses. In-run card upgrades are the growth axis.
*   **Upgrade picker**: `ui/rest/card_upgrade_modal.gd` — opened from the rest campfire; the player flips ONE deck entry's `upgraded` flag to true (locked for the run). Already-upgraded / non-upgradeable cards are dimmed.
*   **Mechanic**: `player_deck` entries carry an `upgraded: bool`; `core/combat/combat_manager.gd` re-applies `CARD_UPGRADE.resolve(card_info)` at battle start when set. `run_deck_viewer_modal.gd` renders the deck (upgraded cards show their upgraded stats).

### 🎒 Equipment System
*   **Data**: `content/equipment/{item_id}.json` (**15 generic shells** `gear_{slot}_{tier}` sharing art by slot×rarity + **15 set pieces**, 3 sets × 5) + `content/equipment_sets/{set_id}.json` (3 sets). Rarity is **5-tier** (`core/meta/affixes.gd`): common/uncommon/rare/set/cursed roll 1/2/3/3/3 affixes, **each guaranteeing 1 attribute affix** — `set` = a piece carrying a `set_id` (green, grants set bonuses), `cursed` = 3 positives + 1 curse affix (red). Drops route through `RunManager.roll_shell_drop(tier)` (~15% a set piece, else a shell; cursed at Ascension ≥ 3 or via the forge). Instances roll affixes at drop time (`make_equip_instance`).
*   **Set Effect System**: `core/listeners/equipment_set.gd` (a combat listener) — snapshots active tier effects at battle start and emits compact local trigger callouts. The demo reward track in `RunManager` offers three claim-gated pieces from one featured set at floors 3/6/9.
*   **Equipment Icon Component**: `ui/common/equipment_icon.gd`. Each tile is coloured by **rarity** (`RARITY_COLORS`: common/uncommon/rare/set/cursed → graphite / steel-blue / gold / green / red) and shows a slot PNG icon, with a slot-letter fallback when the PNG is missing. Rarity text on cream paper uses the darker `PAPER_RARITY_COLORS` through `paper_rarity_color()`.
*   **Character Window**: `ui/windows/character_window.gd` — draggable window (press **i** anywhere, or the right-edge Character image button at base), **Diablo-4 layout**: paper-doll center, equip slots flanking (head/chest/hands left; weapon/accessory + tools right), backpack grid below + sets/relics/stats. Modes: `base` (backpack = next-run carry list `pending_loadout`; slots = `pending_equipped`), `map` (editable), `battle` (read-only). **Stash Window**: `ui/windows/stash_window.gd` — separate 25-slot storage window (D4 model): drag stash→backpack to carry, backpack/slot→stash to store; equip slots reject direct stash drags. Window infra: `ui/windows/draggable_window.gd` + `ui/windows/window_layer.gd` (z-order, ESC closes topmost).
*   **Inventory Full Modal**: `ui/common/inventory_full_modal.gd` — discard-or-skip flow when bag overflows.

### ❓ Random Events
*   **Event Room**: `ui/events/event_room.gd` (+ `event_option_button.gd`)
    *   *Opened by a "?" map node: the act's event deck deals an `EventModel` (`core/run/events/`); the room shows its art on the left and its pages and options on the right, and a save made inside it reopens the event.*

### 🏃 Run Management
*   **Run Shape**: the current public demo is **one 12-floor act** with a fixed `rust_titan` boss (the active run configuration is `content/runs/demo.json`, chosen by `ACTIVE_RUN` in `core/run/acts.gd` and read via `RunManager.is_demo()`); defeating it is a final victory with no extract-vs-push screen. The same manager retains the planned 3-act architecture in `content/runs/full.json`. Loot lives in a **20-cell backpack** where Gold / Scrap / equipment compete for space. On success only currencies bank automatically; gear returns to the independently persisted base backpack/slots (`pending_loadout` / `pending_equipped`). On death only safe-cell gear survives. `MetaProgress.stash` is permanent storage changed only by explicit player transfers.
*   **Global State**: `autoload/run_manager.gd` (autoload)
    *   *Gold, deck, equipped items, inventory, base_attributes, player_attributes (computed), relics, tools (**equipped** in `tool_inventory`, **held** in backpack `{"kind":"tool"}` cells), XP/level, map state. Public API: `add_card_to_deck`, `remove_card_from_deck_by_uid`, `gain_xp` / `xp_to_next`, `equip_to_slot`, `unequip_slot`, `add_to_inventory`, `discard_from_inventory`, `add_tool_to_backpack` / `equip_tool_from_backpack` / `unequip_tool` / `unequip_tool_to_backpack` / `tool_slots` (1 base + Outpost + relic), `recompute_attributes`, `get_active_set_tiers`. Normal encounters come from each act's `encounters` bands in `content/acts/<act>.json`. Act 1 has four: `opening` (floors 0–1), `early` (to 3), `mid` and `late`. `DataValidator` checks every band against role and base-HP budgets (`ENCOUNTER_BUDGETS`) at startup. `start_new_run` applies Ascension, Clinic HP perks, Command Center Caps, reroll tokens, and backpack capacity from MetaProgress.*

### 🏠 Base Building (Meta-Progression)
*   **Save files**: `core/save/save_io.gd` — every save (profile, in-run, settings) is written atomically through `SaveIO` with two rotating backups (`.bak1`/`.bak2`); an unreadable file is kept as `.corrupt-<time>` and the newest readable backup is used.
*   **UI-independent autoloads**: `autoload/` — `Settings`, `AudioManager`, `Tooltip`, `SceneTransition`. `Settings` also sets frame pacing at startup: mailbox vsync, with `max_fps` capped at the screen refresh rate. Plain vsync stuttered on a 165 Hz panel.
*   **Persistent State**: `autoload/meta_progress.gd` (autoload, owns `user://slot_<n>/meta.json` — 3 save slots; imports the pre-slot global `user://meta.json` into slot 1 once) — **two currencies** (**Caps / Scrap**) + `buildings{}` + `BUILDING_DEFS` + pure-storage `stash` + `purchase_upgrade` (Outpost permanent upgrades, spends Caps) + the owned base backpack/slots serialized as `base_loadout` / `base_equipped`. Storage transfers use `move_stash_to_base_backpack`, `move_base_backpack_to_stash`, and `move_base_slot_to_stash` atomically. Building unlocks/tier-ups spend Scrap.
*   **Bounty State (in MetaProgress)**: save fields `active_bounties` (held contracts `[{id, progress}]`, max 3) / `bounty_shelf` + `bounty_shelf_date` (today's shelf on the bridge job board) / `cards_seen`. `bounty_progress_add` settles instantly: Caps/Scrap pay directly, while equipment rolls into the active run backpack (owned base backpack fallback when out of run), never the stash. Signals: `bounties_changed`, `bounty_completed`.
*   **In-run bounty hooks**: typed run events (`RunManager.enemy_killed`, `combat_won`, `card_played`, `gold_earned`, `card_upgraded`, `run_extracted`) heard by the bounty tracker run listener (`core/listeners/bounty_tracker.gd`) — no-op unless a run is active; emit sites: every card play + elite/boss kill (`ui/battle/battle_screen.gd`; the tracker counts only attacks), any kill (`battle_screen._on_enemy_died`), gold entering the backpack (`run_manager.add_gold` — starting gold / save-restores don't route through it), extraction (`run_manager._teardown_run`), card upgrade (`RunManager.upgrade_card`). Objective kinds live in the tracker's `OBJECTIVES`, which the validator uses.
*   **Boot Scene (company ship, 2026-11-26)**: `ui/base/home_base_scene.{gd,tscn}` hosts the ship. `ui/base/ship_top_bar.gd` (CanvasLayer 135) shows Caps/Scrap capsules, five room tabs (`medical · shop · bridge · workshop · storage`, padlock on a locked room) and the settings gear; `select_room(id)` switches rooms with a 0.28 s horizontal slide. `ui/base/bridge_room.gd` is the home room: the bridge painting, the job board (a task-terminal screen: held bounties as glowing rows with live progress; always open, click → the bounty shelf `ui/base/job_board_screen.gd`), the console (one big depart button → `ui/base/planet_select.gd`, plus two small keys: staff file → CharacterWindow, database → card gallery), and two wall screens (the upper one types the next stop and job count; the lower one is the command terminal selling the starting-Caps upgrade; scanlines, a rare flicker that `Settings.reduce_flash` turns off; twinkling window stars and a breathing glow on the depart button). Rooms reuse the base screens: medical = clinic and shop = market (`BuildingOverlay`, `ship_mode`, room painting, close button hidden), workshop = ForgeWindow + CharacterWindow, storage = StashWindow + CharacterWindow (WindowLayer over a room backdrop). A locked room shows only `ui/base/room_repair_panel.gd` (repair = `MetaProgress.unlock_building`). Esc in a room returns to the bridge; Esc on the bridge opens pause. Planet select (CanvasLayer 140) draws the planet portraits from `run_system/assets/images/ship/planets/planet_<n>.png` (locked ones dimmed, a plain disc where no art exists yet; the open planet has a breathing glow ring and lifts on hover) and owns contract level A0–A5, the seed field and the launch. Ship tokens and bridge UI zones live in `ui/common/theme/ship_theme.gd`; the pressable console key (socket and moving cap) is `ui/common/ship_console_key.gd`, shared with the title menu (`ui/menus/main_menu.gd`, ship keys and the ship kit skin since 2026-11-28); the room paintings in `run_system/assets/images/ship/rooms/` are Codex art (2026-11-28; `tools/svg_icons/ship_rooms.py` drew the old placeholders). The **card gallery** (`_open_card_gallery`) shows every player card with a collected counter. Press **i** on the bridge for the CharacterWindow.
*   **Building Screens**: `ui/base/{clinic,market}_screen.gd` are fullscreen **lightline** service pages; `ui/base/job_board_screen.gd` is the bridge job board's free daily bounty shelf (no building, always open). Per-building: **market** = tool shelf + refresh (T1) / equipment shelf into the owned base backpack (T2) / **Caps↔Scrap** conversion (T3), plus the reward-reroll upgrade under the clerk. The Outpost building was retired on 2026-11-28 (profile schema v4 refunds its Scrap); its Caps upgrades are `ui/common/ship_upgrade_row.gd` rows in the rooms: safe cells + backpack in storage (StashWindow footer), tool rack in the ForgeWindow, reward rerolls in the shop, starting Caps on the bridge's command terminal. **Forge is a draggable window** (`ui/windows/forge_window.gd`) opened beside CharacterWindow: its workbench accepts only `src=carry` base-backpack drags, bulk dismantle is a vertical all/common/uncommon/rare list, and craft/dismantle/reforge/curse never read or mutate the stash.
*   **Battle hook**: `ui/battle/battle_screen.gd` `_victory()` drops Scrap into the backpack + awards Caps by node type and opens the demo result; `_game_over()` opens defeat settlement, whose action returns to base.
*   **Effect consumers**: Caps permanent upgrades in the ship rooms (starting Caps / backpack / rerolls / tool slots / safe cells, no building gate); Clinic/Market spend Caps;
 Forge spends Scrap; building unlocks/tiers spend Scrap. Retired hidden effects are migrated out rather than remaining passive.

---

## 🖼️ Asset Locations

*   **Card Illustrations (PNG)**: `battle_scene/assets/images/cards/player/` (`512x320` landscape art-only PNGs)
*   **Equipment Icons (PNG)**: `battle_scene/assets/images/equipment/` (falls back to placeholder if missing)
*   **Shop Scene Art (PNG, optional)**: `run_system/assets/images/shop/` (background + shopkeeper)
*   **Hero Sprites (PNG/Animated)**: `battle_scene/assets/images/heroes/{sprite_id}/` (e.g. `cowboy_bill/`; the active hero's `sprite_id` comes from its `content/characters/` JSON)
*   **Enemy Sprites (PNG/Animated)**: `battle_scene/assets/images/enemies/`
*   **Battle Backgrounds**: `battle_scene/assets/images/backgrounds/` (active Act 1: `wasteland_battlefield_act1_v1.png`; later acts remain separate)
*   **Map Art and Node Icons**: `run_system/assets/images/map/`
    *   *`node_map_view.gd` draws `route_parchment.png`.*
    *   *`wasteland_route_map_pixel_bg.png` is only the fallback when the parchment is missing.*
    *   *The node icons in `nodes/` are hand-drawn PNGs and stay out of the SVG icon pipeline (owner, 2026-11-25).*
*   **Relic Icons**: `run_system/assets/images/relics/`
*   **UI icons (SVG source)**: `tools/svg_icons/gen.py` draws the following icons, and `tools/svg_icons/rasterize.gd` renders them into their existing PNG paths. The target list is `MANIFEST` in `gen.py`, and the workflow is in `docs/conventions/ui-code.md` rule 6.
    *   *top bar: heart, deck, gear, clock;*
    *   *main menu: the globe and settings buttons;*
    *   *battle: the enemy intents and the pile icons;*
    *   *the caps, scrap and core currency;*
    *   *the card-reward fan;*
    *   *the lock and close glyphs;*
    *   *the bottle-cap knob on the settings sliders.*
*   **Shared UI kit (PNG)**: `run_system/assets/images/ui/kit/`. Holds the nine-slice panels and the two button families:
    *   *`button_primary_*` is the rust plate;*
    *   *`button_secondary_*` is the cream plate with an ink rim.*
*   **Ship UI kit (PNG, from SVG)**: `run_system/assets/images/ui/kit_ship/`, drawn by `tools/svg_icons/ship_kit.py`. Same names, sizes and patch margins as `ui/kit/`; used while the ship base is on screen (`T.kit_skin`).
*   **Lightline UI Kit (PNG)**: `run_system/assets/images/ui_kit_lightline/` — the base-building UI component library sliced from source sheets: **the named pieces** (`icon_*` / `panel_*` / `btn_*` / `bar_*` / `card_*` / `slot_*` / `row_*` …) + `manifest.json` (per-piece 9-slice margins). Consumed through `wasteland_theme.gd`'s `ll_*` StyleBox hooks (`ll_panel` / `ll_titlebar` / `ll_section` / `ll_inset` / `ll_button` / `ll_button_olive` / `ll_slot`) — every lookup falls back to a programmatic StyleBox so a missing piece never crashes. Raw uncut sheets: `run_system/assets/images/ui_kit_imagegen_v2_lightline/`.

---

## Data Files
All gameplay content is data-driven. Add GDScript only when introducing a new shared effect, trigger, or UI surface.

*   **Player Cards**: `content/cards/{card_id}.json` (one JSON per card; in-run upgrades are resolved by `card_upgrade.gd`, not stored as `_plus` variants)
*   **Enemies**: `content/monsters/{enemy_id}.json` — every file requires `tier` (`minion|normal|heavy|elite|boss`); the generated enemy catalog groups by this field and `DataValidator` cross-checks every normal/elite/boss roster.
*   **Relics**: `content/relics/{relic_id}.json`
*   **Equipment**: `content/equipment/{item_id}.json` — **15 generic shells** (`gear_{slot}_{tier}`, empty `bonuses`/`sprite`; art shared by slot×rarity) + **15 set pieces** (bespoke `set_id`/`sprite`). Real stats are **rolled affixes** at drop time (5-tier = 1/2/3/3/3+curse, **each guaranteeing 1 attribute affix**) via `core/meta/affixes.gd`; `bonuses` is a dead back-compat baseline (ignored on new drops).
*   **Equipment Sets**: `content/equipment_sets/{set_id}.json` (each set has 2 tiers: 3-piece + 5-piece)
*   **Tools**: `content/tools/{tool_id}.json` — StS2-style one-time battle consumables; `effects[]` reuse the card effect vocabulary (`validate_tool`).
*   **Base Upgrades**: `content/base_upgrades/{upgrade_id}.json` (5 active definitions: command_center, blacksmith, backpack, reroll_tokens, tool_slots). `ALLOWED_BASE_UPGRADE_EFFECT_KEYS` in `data_validator.gd` is the authoritative schema.
*   **Heroes**: `content/characters/{hero_id}.json` (`cowboy_bill.json`) — `ui/battle/player_view.gd` reads `sprite_id` / `tint` / starting stats dynamically from the selected hero's JSON (`RunManager.current_hero_data`), falling back to `cowboy_bill` when none is loaded.
*   **Random Events**: `content/events/{event_id}.json` (12 events; each names its acts and its script in `core/run/events/scripts/`, an `EventModel` with pages and options) — dealt from the per-act event deck for the "?" map node and shown by `ui/events/event_room.gd` (picture left, text and options right). Three are "greed-trap" curse-injection events (`torn_coin_pouch` / `deserter_charm` / `adrenaline_shot`): a boon + an `add_curse` effect. Events are dir-scanned into the pool; localized via `EVENT_<ID>_*` keys in `assets/translations/ui_events.csv`.

All schemas validated at startup by `core/content/data_validator.gd`.

---

## Agent and Repository Surfaces

*   **Agent entry point**: `AGENTS.md`
*   **Documentation**: `docs/`
*   **Maintenance and generation scripts**: `tools/`
*   **Automated checks**: `tests/` — run everything with `tools/run_tests.ps1` (or `tools/run_tests.sh`); known bugs are listed in `tests/expected_failures.txt`

Ignored `.godot/`, `tmp/`, `.planning/`, `.mcp/`, and `.superpowers/` content is
local cache or intermediate workflow state, not a source of truth.
