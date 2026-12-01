# Laser Gun and Charge Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn Bill's ammo kit into a charge kit: Loaded becomes Charge (bonus damage plus Short Circuit on the targets), Reload becomes Quick Charge, Double-Fire Clip retires, and a new starting relic family (Capacitor Coil) keeps half the Short Circuit through an Overload.

**Architecture:** Rules stay in `core/` and data in `content/` (`docs/conventions/architecture-layers.md`). Internal ids stay (`loaded`, `reload`, `load_up`, `covering_reload`, `crit_clip*`, `ricochet_loader`, `after_reload`); only behaviour, names and text change. New behaviour hooks into the existing combat hook system (`core/combat/combat_hooks.gd` `compute`) and the data relic listener (`core/listeners/data_relic.gd`).

**Tech Stack:** Godot 4.7.2, GDScript, JSON content, CSV translations; tests are headless scenes run by `tools/run_tests.ps1`.

**Spec:** `docs/superpowers/specs/2026-11-29-laser-charge-design.md`

## Global Constraints

- Charge: "the next attack that deals damage deals extra damage equal to Charge and applies that much Short Circuit to each enemy it damaged, then all Charge is removed."
- Quick Charge: "Gain 2 Charge. Draw 1 card. Exhaust." (upgrade keeps +1 Charge as today).
- Capacitor Coil: "when you Overload, each enemy keeps half of its Short Circuit (rounded down)".
- Surge Coil: Capacitor Coil plus "your first Overload each turn deals ×1.5". Static Coil: Capacitor Coil plus "at the start of each combat apply 4 Short Circuit to ALL enemies".
- Start pair: Crit Lens (`crit_clip`) and Capacitor Coil (`capacitor_coil`). Double-Fire Clip and Burst leave the start pair and the relic pool; their JSON files stay so old saves still load.
- Names (zh / en) exactly as the spec's table: 充能 Charge, 快充 Quick Charge, 备用电池 Spare Cells, 充能掩护 Covering Charge, 短路光束 Short-Circuit Beam, 暴击透镜 Crit Lens, 过热暴击透镜 Overheated Crit Lens, 神射暴击透镜 Deadeye Crit Lens, 折射透镜 Refraction Lens, 电容线圈 Capacitor Coil, 浪涌线圈 Surge Coil, 静电线圈 Static Coil, 拾荒者激光枪 / 游骑兵激光枪 / 军官蓄能激光枪 (Scavenger / Ranger / Officer's Charged Laser).
- Every test run headless: `$env:GODOT_BIN='C:\Users\Jerry\Tools\Godot_v4.7.2\Godot_v4.7.2-stable_win64_console.exe'; powershell -NoProfile -ExecutionPolicy Bypass -File tools/run_tests.ps1 -Only <test>`. Never open a Godot window (memory: rendered runs only via `tmp/night/run_offdesk.ps1`).
- No commits without the owner's OK; commit steps below wait for it.

## Review Focus

- An all-enemy attack spends Charge once and puts Short Circuit on every enemy it damaged (test in Task 1).
- A hit fully absorbed by Block still counts as dealing damage for Short Circuit; a killed target gets none (Task 1).
- Hovering a charged card (preview) changes nothing: no Charge spent, no Short Circuit applied (Task 1).
- Capacitor Coil on 1 stack keeps 0; Surge's ×1.5 applies to the first Overload of a turn only and comes back next turn (Task 3).
- A save from before this change that holds Double-Fire Clip still loads and the relic still works (Task 3).

---

### Task 1: Charge puts Short Circuit on what it hits

**Files:**
- Modify: `core/combat/combat_effects.gd` (the damage effect around `_loaded_bonus`, ~line 338)
- Test: `tests/gunslinger_contract_test.gd` (new `_test_charge_applies_short_circuit`, called from `_run`)

**Interfaces:**
- Consumes: `ctx.play.take_loaded(actor) -> int` (unchanged), `services.combat_commands.damage(...) -> Array` of damage results (`target`, `amount`, `hp_lost`, `killed`), `services.combat_commands.apply_status(source, target, status, stacks, tag) -> int`.
- Produces: `static func _charge_short_circuit(ctx, results: Array, charge: int) -> void` in `combat_effects.gd`.

- [ ] **Step 1: Write the failing test** `_test_charge_applies_short_circuit` with a fake battle (see `_test_loaded_resource` and `tests/combat_pipeline_contract_test.gd` for the harness): player with 3 `loaded`, a single-target attack on an enemy → enemy has 3 `short_circuit`, player has 0 `loaded`; the same with `deal_damage_all` on two enemies → both have 3; an enemy with enough Block to absorb the hit → still 3; a target killed by the hit → no status applied (no error); a preview play (`play.preview = true`) → player keeps 3 `loaded`, enemy 0 `short_circuit`.
- [ ] **Step 2: Run** `-Only gunslinger_contract_test` → FAIL on the new checks.
- [ ] **Step 3: Implement** `_charge_short_circuit`: keep the damage results of the call that passes `_loaded_bonus(ctx)`; when charge > 0 and not `ctx.play.preview`, apply `charge` `short_circuit` to each result's target that is alive and has `amount > 0`, through `apply_status` (so Surge Servo's bonus still applies). Tag: `"charge"`.
- [ ] **Step 4: Run** `gunslinger_contract_test`, `combat_preview_parity_test`, `combat_pipeline_contract_test` → PASS.

### Task 2: Quick Charge, Spare Cells, Covering Charge

**Files:**
- Modify: `content/cards/reload.json` (replace the `restore_attack_allowance` effect), `core/combat/combat_effects.gd` (register the new effect), `core/combat/combat_manager.gd` (new method next to `restore_attack_allowance`, ~line 596)
- Test: `tests/gunslinger_contract_test.gd` `_test_reload_package`, `tests/relic_listener_test.gd` (Covering Reload check ~line 78 stays green)

**Interfaces:**
- Produces: effect type `"quick_charge_signal"` (target `self`, no glossary, describe returns `[]`), calling `services.signal_quick_charge() -> void` in `combat_manager.gd`, which plays the `reload` sfx and runs `combat_hooks.react("after_reload", null)` without touching the attack allowance.

- [ ] **Step 1: Update the test**: `_test_reload_package` expects 2 `loaded`, `draw_cards`, `exhaust_self`, `_has_effect(reload, "quick_charge_signal")` and `not _has_effect(reload, "restore_attack_allowance")`; add a check that playing Quick Charge with Covering Reload active gains 3 Block (reuse the `relic_listener_test` pattern).
- [ ] **Step 2: Run** `-Only gunslinger_contract_test` → FAIL.
- [ ] **Step 3: Implement** the effect and `signal_quick_charge`; swap the effect in `reload.json`.
- [ ] **Step 4: Run** `gunslinger_contract_test`, `relic_listener_test`, `effect_registry_contract_test`, `effect_definitions_test` → PASS.

### Task 3: Capacitor Coil family and the new start pair

**Files:**
- Modify: `core/combat/combat_effects.gd` `_overload` (~line 598), `core/listeners/data_relic.gd` (new value hooks; new `after_turn_start` arm), `core/content/data_validator.gd` (allow the new effect types), `content/characters/cowboy_bill.json` (`start_relics`, `act_start_upgrades`), `content/relic_pools/cowboy.json`
- Create: `content/relics/capacitor_coil.json`, `capacitor_coil_surge.json`, `capacitor_coil_static.json`; placeholder icons `run_system/assets/images/relics/capacitor_coil.png`, `capacitor_coil_surge.png`, `capacitor_coil_static.png` (copies of `brutal_servo.png` until Codex delivers)
- Test: `tests/relic_listener_test.gd` (new `_test_capacitor_coils`), `tests/demo_content_contract_test.gd` or `tests/content_integrity_test.gd` (start pair / pool checks)

**Interfaces:**
- Produces, in `_overload`: per enemy, `consumed` stacks still deal damage; then `kept := combat_hooks.compute("modify_overload_retained", HOOK_VALUE.make(0, {"stacks": consumed}))` stacks go back on the enemy with `add_status` (not `apply_status`, so no Surge Servo bonus); damage multiplier `combat_hooks.compute("modify_overload_multiplier", HOOK_VALUE.make(1.0, {"round": state.current_round}))` times `charge_multiplier`, result floored.
- Relic JSON effects (all three coils carry the first one):
  - `{ "trigger": "on_overload", "type": "retain_short_circuit", "percent": 50 }`
  - Surge: `{ "trigger": "on_overload", "type": "first_overload_mult", "amount": 150 }` (once per round, tracked in `counters`)
  - Static: `{ "trigger": "player_turn_start", "round": 1, "type": "apply_status_all", "status": "short_circuit", "amount": 4 }` (runs the registered `apply_status_all` effect)
- Rarity `"unique"`, like `crit_clip`.
- `act_start_upgrades`: holding `crit_clip` offers `crit_clip_volatile`, `crit_clip_deadeye`, `capacitor_coil` (replaces the two lens upgrades); holding `capacitor_coil` offers `capacitor_coil_surge`, `capacitor_coil_static`, `crit_clip` (replaces the two coil upgrades).

- [ ] **Step 1: Write the failing tests** `_test_capacitor_coils`: with Capacitor Coil, Overload on enemies holding 10 / 7 / 1 Short Circuit deals 10 / 7 / 1 and leaves 5 / 3 / 0; without it they keep 0; with Surge Coil the first Overload of round 1 deals 15 from 10 stacks and a second Overload the same round deals ×1 on what is left, and the first Overload of round 2 is ×1.5 again; Static Coil puts 4 Short Circuit on every enemy at the start of round 1 and not on round 2. Content checks: `start_relics == ["crit_clip", "capacitor_coil"]`; the cowboy pool has no `double_fire_clip*` and has the three coils; `MODEL_DB` still knows `double_fire_clip` (old saves).
- [ ] **Step 2: Run** `-Only relic_listener_test` → FAIL.
- [ ] **Step 3: Implement** the hooks (`modify_overload_retained`, `modify_overload_multiplier` in `data_relic.gd`, highest retain wins, multiplier spends once per `round`), the `apply_status_all` arm in `after_turn_start`, the validator entries, the three relic JSONs, placeholder icons, character and pool data.
- [ ] **Step 4: Run** `relic_listener_test`, `content_integrity_test`, `demo_content_contract_test`, `save_migration_test`, `state_roundtrip_test`, `model_db_test` → PASS.

### Task 4: Names and text

**Files:**
- Modify: `assets/translations/content_cards.csv` (`CARD_reload_*`, `CARD_load_up_*`, `CARD_covering_reload_*`, `CARD_recoil_shot_TITLE`, `CARD_hot_streak_DESC`, `CARD_all_in_DESC`), `assets/translations/content_relics.csv` (crit_clip family, `ricochet_loader`, three new coils), `assets/translations/content_equipment.csv` (`EQUIP_gear_weapon_*_NAME`), `assets/translations/ui_combat.csv` (`UI_COMBAT_STATUS_LOADED*`, `UI_COMBAT_STATUS_COVERING_RELOAD*`, Hot Streak / All In descs), `assets/translations/ui_battle.csv` (`UI_BATTLE_DESC_POWER_*`), the English `title` / `description` fields of the matching JSON files, `content/statuses/loaded.json` (description, `label` "C"), `content/statuses/covering_reload.json`
- Modify: `tests/fixtures/golden/cards.json` (re-captured)
- Test: `tests/card_text_golden_test.gd`, `tests/gunslinger_contract_test.gd` (title checks)

- [ ] **Step 1: Write the failing checks** in `gunslinger_contract_test`: `reload` title "Quick Charge", `load_up` "Spare Cells", `covering_reload` "Covering Charge"; `Settings.t("UI_COMBAT_STATUS_LOADED")` is "充能" in zh.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Update** every string listed above (zh and en) to the spec's names and rules; Charge's description is the Global Constraints sentence; Quick Charge drops "Refresh your attack this turn"; Spare Cells / Covering Charge / Refraction Lens / Hot Streak / All In say Quick Charge and Charge.
- [ ] **Step 4: Re-capture the golden**: `$env:CAPTURE_GOLDEN='1'` with `-Only card_text_golden_test`, then clear it and run `card_text_golden_test`, `card_text_pipeline_contract_test`, `gunslinger_contract_test`, `equipment_tool_shop_contract_test` → PASS. Read the golden diff: only the renamed cards may change.

### Task 5: Docs and the whole suite

**Files:**
- Modify: `AGENTS.md` ("High-tech player side" bullet: revolver → laser pistol), `docs/art-style-reference.md` (Cowboy Bill redesign note: laser pistol)

- [ ] **Step 1: Update** the two docs to the laser pistol.
- [ ] **Step 2: Run the full suite** (no `-Only`) → `passed=… failed=0`, `EXIT=0`.
- [ ] **Step 3: Commit when the owner agrees** (author `-c user.name=Jelly13124 -c user.email=ruizheyuan3487@gmail.com`), only the files this plan touched.
