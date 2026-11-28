# Ship Base UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the desert home base into the company ship: a top bar with five room tabs, a first-person bridge with job board and depart lever, rooms that host the existing building screens, a shared repair panel, and a planet-select screen that owns contract level, seed and launch.

**Architecture:** `home_base_scene.gd` keeps being the boot/return scene but loses the desert, buildings, bounty panel and depart cluster. New focused files take those jobs: `ship_top_bar.gd` (tabs + currencies + settings), `bridge_room.gd` (bridge painting + job board + depart hotspot + side screens), `room_repair_panel.gd` (locked rooms), `planet_select.gd` (contract level, seed, launch). Rooms reuse today's screens: Medical bay = clinic screen, Company shop = market screen (both as `BuildingOverlay` in a new `ship_mode`), Workshop = forge windows, Storage = stash window. Room changes slide the outgoing and incoming views horizontally.

**Tech Stack:** Godot 4.7.2 GDScript, Control nodes built in code (project pattern), SVG pipeline in `tools/svg_icons/` for icons and placeholder room paintings.

**Spec:** `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`; layout reference is Codex bridge concept v3 (owner-approved 2026-11-26).

## Global Constraints

- Room tab order: `Medical bay · Company shop · [Bridge] · Workshop · Storage`; ids `medical, shop, bridge, workshop, storage`.
- Room → building: medical→clinic, shop→market, workshop→forge, storage→none (never locked), job board→outpost.
- A locked room's tab shows a padlock and stays clickable; the room shows dark, with only the repair panel (cost = `MetaProgress.next_building_cost(id)` Scrap, action = `MetaProgress.unlock_building(id)`).
- Bridge has no hero on screen. Lever + depart plate are ONE hotspot that opens planet select.
- Character and Gallery stay as two square buttons bottom-right on the bridge.
- Difficulty and seed leave the base; planet select reads contract level 0–5 (`RunManager.pending_ascension`, capped by `MetaProgress.max_ascension`) and the seed.
- Ship art: clean corporate sci-fi, light-grey/off-white panels, teal glow, company mint `#8fd9a8` and yellow `#f2cf45`; no patches/rust/tape.
- In-run wording unchanged; names (瓶盖猎人, Caps) unchanged.
- Layers: rules in `core/`, UI in `ui/`; preload with `preload("uid://…")  # res://path`; icons from `tools/svg_icons/gen.py` only.
- Godot runs: headless tests; captures at `--position -4000,-4000`; isolated `APPDATA`.

## Review Focus

- Pressing Esc on a room (not the bridge) returns to the bridge, never opens pause; on the bridge Esc opens pause.
- Clicking a tab while a slide is running: the last click wins and no room is left half-open (no orphan `BuildingOverlay`, `ForgeWindow`, `StashWindow`).
- Repairing a room with too little Scrap leaves the room locked and shows the shortfall; with enough Scrap the room opens at once and the tab loses its padlock.
- An invalid seed in planet select blocks launch and marks the field; a contract level above `max_ascension` cannot be picked.
- Re-entering the base after a run lands on the bridge with live currencies and bounty notes.

---

### Task 1: Ship theme tokens and tab icons

**Files:**
- Create: `ui/common/theme/ship_theme.gd`
- Modify: `tools/svg_icons/gen.py` (5 icons + manifest), `tools/svg_icons/manifest.json` (generated)
- Create (generated): `run_system/assets/images/ship/ui/tab_{medical,shop,bridge,workshop,storage}.png` (96×96, trim)
- Test: `tests/ship_theme_contract_test.gd` + `.tscn`

**Interfaces:**
- Produces `ship_theme.gd` (class-less script, used as `const S = preload(...)`):
  `const BAR_HEIGHT := 104.0`, `const MINT := Color("#8fd9a8")`, `const YELLOW := Color("#f2cf45")`, `const PANEL := Color("#e8ebe6")`, `const PANEL_SHADE := Color("#c9d0cc")`, `const BAR := Color("#a9b8b2")`, `const GLOW := Color("#5fe3d6")`, `const INK := Color("#1d1611")`, `const TAB_ICON_DIR := "res://run_system/assets/images/ship/ui/"`;
  `static func bar_box() -> StyleBoxFlat`, `static func pill_box() -> StyleBoxFlat`, `static func tab_box(state: String) -> StyleBoxFlat` (state in `normal|hover|active|locked`), `static func plaque_box(color: Color) -> StyleBoxFlat`, `static func screen_box() -> StyleBoxFlat`, `static func tab_icon(room_id: String) -> Texture2D`.

- [ ] **Step 1: Write the failing test** `ship_theme_contract_test.gd`: asserts `tab_box("active").bg_color == S.YELLOW.lerp(Color.WHITE, 0.35)`-style distinct colours for the 4 states, every box has `border_width_bottom >= 3` and `border_color == S.INK`, and `S.tab_icon(id) != null` for all five ids.
- [ ] **Step 2: Run** `tools/run_tests.ps1 -Only "ship_theme*"` → FAIL (script missing).
- [ ] **Step 3: Implement** `ship_theme.gd` and the five icons in `gen.py` (clean shapes, ink outline, no seams: medical = flask with cross, shop = shopping bag, bridge = cockpit dome, workshop = wrench over gear, storage = two stacked crates). Run `python tools/svg_icons/gen.py`, the rasteriser, then `--import`.
- [ ] **Step 4: Run** the test → PASS.

### Task 2: Placeholder room paintings

**Files:**
- Create: `tools/svg_icons/ship_rooms.py` (writes `svg/room_*.svg`, 1920×1080 viewBox, intrinsic size 113.78×64 so the rasteriser's `side/64` scale gives 1920×1080)
- Modify: `tools/svg_icons/gen.py` MANIFEST (imports the room list from `ship_rooms.py`)
- Create (generated): `run_system/assets/images/ship/rooms/{bridge,medical,shop,workshop,storage,planet_select}.png`

**Interfaces:**
- Produces `S.ROOM_ART_DIR := "res://run_system/assets/images/ship/rooms/"` and the overlay zones the bridge UI uses (all in 1920×1080, also copied into the Codex brief): `BOARD_RECT = Rect2(48, 236, 360, 520)`, `BOARD_PLAQUE_RECT = Rect2(40, 140, 380, 84)`, `WINDOW_RECT = Rect2(450, 150, 1020, 540)`, `DEPART_HOTSPOT = Rect2(700, 560, 600, 330)`, `DEPART_PLAQUE_RECT = Rect2(640, 920, 640, 120)`, `SCREEN_A_RECT = Rect2(1520, 270, 190, 160)`, `SCREEN_B_RECT = Rect2(1520, 460, 190, 150)`.
- Bridge placeholder paints: walls, window with orange planet, console with lever housing and rocket button, empty corkboard, blank plaques, blank screens. No text, no notes.

- [ ] **Step 1:** Write `ship_rooms.py`; run gen + rasteriser + import.
- [ ] **Step 2:** `python tools/check_missing_art.py` → 0 missing.

### Task 3: Ship top bar

**Files:**
- Create: `ui/base/ship_top_bar.gd`
- Modify: `assets/translations/ui_home.csv` (keys below)
- Test: `tests/ship_top_bar_test.gd` + `.tscn`

**Interfaces:**
- Consumes Task 1.
- Produces `extends Control`: `const ROOM_ORDER := ["medical", "shop", "bridge", "workshop", "storage"]`, `const ROOM_BUILDING := {"medical": "clinic", "shop": "market", "workshop": "forge"}`, `signal room_selected(room_id: String)`, `signal settings_pressed`, `func set_active_room(room_id: String) -> void`, `func refresh() -> void` (currencies + locks), `static func is_room_locked(room_id: String) -> bool`.
- Node names tests rely on: `ShipTopBar`, `RoomTab_<id>` (Button), `RoomTabLock_<id>`, `CapsPill`, `ScrapPill`, `ShipSettingsButton`.
- Keys: `UI_SHIP_ROOM_MEDICAL 医疗舱/Medical Bay`, `UI_SHIP_ROOM_SHOP 小卖部/Company Shop`, `UI_SHIP_ROOM_BRIDGE 舰桥/Bridge`, `UI_SHIP_ROOM_WORKSHOP 改装台/Workshop`, `UI_SHIP_ROOM_STORAGE 仓库/Storage`.

- [ ] **Step 1: Failing test** `ship_top_bar_test.gd`: with `MetaProgress.buildings = {}` the tabs exist in `ROOM_ORDER` order left→right, `RoomTabLock_medical` visible, `RoomTabLock_storage` absent, clicking a locked tab still emits `room_selected("medical")`, `set_active_room("shop")` gives `RoomTab_shop` the active style, `CapsPill` label shows `MetaProgress.caps`, and the bar height equals `S.BAR_HEIGHT`. (Save state through `tests/support/test_save_root.gd`.)
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement: bar band full width; left pills (icon + number), centre tab row (icon 44 + label 20, 196×76 each, separators), right yellow square gear. Hover/press feedback via scale on an inner visual, hit area fixed.
- [ ] **Step 4:** Run → PASS.

### Task 4: Bridge room, room switching, repair panel

**Files:**
- Create: `ui/base/bridge_room.gd`, `ui/base/room_repair_panel.gd`
- Modify: `ui/base/home_base_scene.gd` (remove desert/buildings/bounty panel/depart cluster/difficulty popup/seed; add room stage), `ui/base/building_screen_base.gd` (`ship_mode`), `ui/windows/stash_window.gd` only if it needs a position hook
- Test: `tests/ship_base_rooms_test.gd` + `.tscn`; update `tests/stage_d_home_base_contract_test.gd`, `tests/building_upgrade_runtime_test.gd`

**Interfaces:**
- Consumes Tasks 1–3.
- `bridge_room.gd` `extends Control`: `signal depart_pressed`, `signal board_pressed`, `func refresh() -> void`. Nodes: `BridgeBackground`, `JobBoard` (Button over BOARD_RECT), `BountyNote` ×≤3 (paper cards with title, `x/y`, progress bar), `JobBoardBoarded` (shown while outpost locked), `DepartHotspot` (Button over DEPART_HOTSPOT), `DepartPlaqueLabel` ("出发"), `ScreenPlanetLabel` ("锈土镇 · 合同 A{n}"), `ScreenStatsLabel` (runs played / best floor from `MetaProgress.run_history`).
- `room_repair_panel.gd` `extends PanelContainer`: `var building_id: String`, `signal repaired`, nodes `RepairCostLabel`, `RepairButton`, `RepairShortfallLabel`.
- `building_screen_base.gd`: `var ship_mode := false`, `var room_background_path := ""`. In ship mode: top margin `S.BAR_HEIGHT + 12`, close button hidden, background from `room_background_path`.
- `home_base_scene.gd`: `func select_room(room_id: String) -> void` (public, tests call it), `var current_room := "bridge"`. Ship bar on CanvasLayer `ShipBarLayer` layer 135 (above WindowLayer 130 and BuildingOverlay 100, below popups 140+). Slide: 0.28 s, cubic out, direction from `ROOM_ORDER` index; outgoing CanvasLayer `offset.x` / bridge `position.x` to ∓1920 then freed/hidden; a click during a slide finishes the old tween instantly first. Esc on a non-bridge room → `select_room("bridge")`. Locked room → dark room painting (modulate 0.35) + centred `RoomRepairPanel`; `repaired` → re-enter the room. Board click → outpost screen overlay (ship mode) or repair panel modal when locked. Workshop keeps `ForgeWindow`/`CharacterWindow`/`ForgeBackdrop` names with the workshop painting as backdrop. Storage opens `STASH_WINDOW` over the storage painting.
- Translation keys: `UI_SHIP_REPAIR_TITLE 维修{room}/Repair {room}`, `UI_SHIP_REPAIR_BODY 这个舱室坏了。花废料修好它。/This room is broken. Spend Scrap to fix it.`, `UI_SHIP_REPAIR_BUTTON 维修（{cost} 废料）/Repair ({cost} Scrap)`, `UI_SHIP_REPAIR_SHORT 还差 {n} 废料/{n} Scrap short`, `UI_SHIP_BOARD_TITLE 悬赏任务/Bounties`, `UI_SHIP_BOARD_EMPTY 暂无悬赏，点任务板承接/No bounties — click the board`, `UI_SHIP_BOARD_BOARDED 任务板已封存/Board sealed`, `UI_SHIP_SCREEN_RUNS 出勤 {n} 次/{n} jobs`.

- [ ] **Step 1: Failing test** `ship_base_rooms_test.gd`: boot home; `current_room == "bridge"`, `DepartHotspot` and `JobBoard` exist, no `StartRunButton`/`SeedField` in home; with clinic locked `select_room("medical")` shows `RoomRepairPanel` and no `BuildingOverlay`; give Scrap ≥ cost, press `RepairButton` → `MetaProgress.get_building_tier("clinic") == 1` and a `BuildingOverlay` with `ship_mode == true` exists and its `BuildingCloseButton` is hidden; Esc (`ui_cancel` event) returns to bridge and frees the overlay; `select_room("workshop")` then immediately `select_room("storage")` leaves no `ForgeWindow`; one held bounty shows one `BountyNote` with text `0/<count>`.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement the four files.
- [ ] **Step 4:** Update `stage_d_home_base_contract_test.gd` (base source contains `ShipTopBar`, `select_room`; planet select source contains `SeedField`, `StartRunButton`) and the home parts of `building_upgrade_runtime_test.gd` (open rooms through `select_room` instead of building sprites; depart cluster checks move to Task 5).
- [ ] **Step 5:** Run `-Only "ship_*"`, `-Only "building_upgrade*"`, `-Only "stage_d*"` → PASS.

### Task 5: Planet select

**Files:**
- Create: `ui/base/planet_select.gd`
- Modify: `ui/base/home_base_scene.gd` (`depart_pressed` → open), `assets/translations/ui_home.csv`
- Test: `tests/planet_select_test.gd` + `.tscn`; update `tests/seed_ui_contract_test.gd`

**Interfaces:**
- `planet_select.gd` `extends Control`, opened by `static func open(host: Node) -> Control` on CanvasLayer `PlanetSelectLayer` layer 140. Nodes: `PlanetNode_0..4` (0 = Rust Town, enabled; 1–4 disabled with lock and "???"), `ContractButton_0..5` (toggle; disabled above `max_ascension`), `ContractRules` (one line per active rule from ModelDb kind `ascension` with `level <= n`, text via `UI_PLANET_RULE_<ID>_DESC`), `SeedField` (LineEdit, same validation as today via `RUN_RNG_SET`), `StartRunButton` (primary, text `UI_PLANET_LAUNCH`), `PlanetBackButton`.
- Launch = today's `_on_start_pressed` body (hero from `RunManager.pending_hero_id` or `base:cowboy_bill`, contract level, canonical seed) then `SceneTransition.change_to_packed(MAP_PACKED)`.
- Keys: `UI_PLANET_TITLE 选择星球/Choose a Planet`, `UI_PLANET_RUST_TOWN 锈土镇/Rust Town`, `UI_PLANET_RUST_TOWN_DESC 第一份工作：西部废土殖民地。/First job: a western wasteland colony.`, `UI_PLANET_LOCKED 未开放/Not open yet`, `UI_PLANET_CONTRACT 合同等级/Contract level`, `UI_PLANET_LAUNCH 登陆/LAND`, `UI_PLANET_BACK 返回舰桥/Back to bridge`, and `UI_PLANET_RULE_<ID>_DESC` for the six rules in `content/ascension/`.

- [ ] **Step 1: Failing test** `planet_select_test.gd`: `max_ascension = 2` → `ContractButton_3` disabled; pressing `ContractButton_2` sets `RunManager.pending_ascension == 2` and `ContractRules` has 2 lines; `PlanetNode_1.disabled`; seed `"bad seed!"` + `StartRunButton` → field meta `seed_invalid == true` and no run started; Esc frees the layer.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement; move seed/contract/launch helpers out of `home_base_scene.gd`.
- [ ] **Step 4:** Point `seed_ui_contract_test.gd` at planet select. Run `-Only "planet_select*"`, `-Only "seed_ui*"` → PASS.

### Task 6: Codex brief and docs

**Files:** `docs/handoffs/2026-11-14-codex-ui-art-handoff.md` (section K: the overlay zones from Task 2, "paint around these, leave them empty"), `docs/building-screens-functions.md`, `docs/PROJECT_STRUCTURE.md`, `docs/PRD.md` (Phase 16 progress).

- [ ] **Step 1:** Write the zones and per-room notes into section K.
- [ ] **Step 2:** `python tools/check_layers.py` → ok.

### Task 7: Verify

- [ ] **Step 1:** Full suite `tools/run_tests.ps1` → exit 0; `check_missing_art.py` → 0.
- [ ] **Step 2:** Offscreen capture of bridge, each room (locked and open), planet select; compare with concept v3.
- [ ] **Step 3:** Commit only after owner approval.
