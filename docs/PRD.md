# Product Requirements Document
**Project:** 银河殖民局 / Galactic Colonization Bureau\
**Engine:** Godot 4.7  
**Last Updated:** 2026-12-03

---

## Overview

A single-player roguelite deckbuilder in an absurd corporate sci-fi setting. The player is a disposable worker of a colony company: each death, the company copies their memory into a new body and sends them out again. The base is the company ship; each run lands on one planet. Planet 1, Rust Town, is a western nuclear wasteland (the current act 1, and the whole public demo). Setting, planet list, tax/defection arc and the demo scope: `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`. Players collect cards, relics, and equipment while fighting through escalating routes toward bosses.

Cowboy Bill, the first playable employee, was once the robot star of the company's westerns. When his films stopped drawing audiences, the company sent him to fight on the frontier. His first posting is Rust Town.

Combat is **Slay the Spire style**: the player has a hand of cards, limited energy, and must choose each turn which cards to play to survive enemy attacks while defeating them.

The documentation map is `docs/README.md`; every art rule is in `docs/art-direction.md`.

---

## Title Screen

The approved A layout, **星球调度台**, places the 银河殖民局 wordmark and four ship
keys to the left of the dispatch hall's planet projection. New Game opens the
three-slot picker and its Manage Saves option. The manager can resume or delete
an individual slot. Continue resumes the most recent save and is disabled when
all slots are empty. Settings contains the language controls. Quit exits the game.

## Core Gameplay Loop

**Current public-demo contract:** Cowboy Bill + loadout → one 12-floor Act 1 map
→ fixed `rust_titan` boss → victory/settlement → base. There is no push-on choice
or second act in the demo. The three-act extract-or-push structure remains a
full-game ruleset. The demo is a run configuration: `content/runs/demo.json` (one act, Bill only) versus `content/runs/full.json`, selected by `ACTIVE_RUN := "base:demo"` in `core/run/acts.gd` and read through `RunManager.is_demo()`.

1. **Hero Select + Loadout** - The demo uses Cowboy Bill (fixed starter deck + attribute spread); the player explicitly moves stored gear into the owned base backpack, which becomes the next-run carry
2. **Map** - The whole act is a branching node map (12 floors, 2–4 nodes per middle floor, floor 0 relic, floor 6 treasure, floor 10 rest, floor 11 boss); the player picks one of the current node's children. Nodes show only their room type. A won fight pays 8 Scrip (elite 18 plus 8–16 Scrap, boss 45).
3. **Battle** - STS-style card combat
4. **Loot Reward** - Post-battle: claim Scrip/Scrap and optionally draft 1 new card
5. **Demo Boss Victory** - Defeat Rust Titan on floor 12; bank carried currencies while gear returns to the owned base backpack/equipment slots, show the result, and return to base
6. **Company Ship** - Between runs, spend Scrap to unlock and tier-up buildings; employees use Scrip to buy services and permanent upgrades

---

## Battle System

### Turn Structure
1. Player draws **5 cards** from the draw pile (the hero's `hand_draw`, changed by `modify_hand_draw` listeners; hand limit 10)
2. Player plays cards spending **energy** (resets to 3 each round)
3. Player clicks **END ROUND**
4. Enemy executes its **next action** from its action pattern
5. All remaining hand cards go to the **discard pile**
6. Player's **block resets to 0**; draw pile reshuffles from discard if empty
7. Loop back to step 1

### Card Types

| Type | Play Method | Requires Target |
|---|---|---|
| **Attack** | Click card → drag targeting arrow → release on enemy | Yes (enemy) |
| **Skill** | Drag card upward into the invisible play zone | No |
| **Ability** | Drag card upward into the invisible play zone | No |
| **Curse** | **Unplayable** — returns to hand if played; punishes you each turn it sits in hand (`end_turn_in_hand`) | — |

### Card Effects System (Data-Driven)
All effects are defined in card JSON via the `effects[]` array. One effect registry (`core/effects/effect_registry.gd`, combat handlers in `core/combat/combat_effects.gd`) runs them for cards, tools, relics, equipment sets, curses, enemy moves and event options alike. Supported effect types:

- `deal_damage` — Single-target damage (scales with `strength`)
- `deal_damage_all` — All-enemy damage
- `gain_block` — Player block this turn (scales with `constitution`)
- `gain_strength` / `gain_constitution` / `gain_intelligence` / `gain_luck` / `gain_charm` — Permanent stat buffs
- `gain_energy` — Extra energy this turn
- `draw_cards` — Additional card draw
- `apply_status` — Apply a status effect to a target enemy
- `apply_status_self` — Apply a status effect to the player
- `apply_status_all` — Apply a status effect to all enemies
- `apply_short_circuit_scaled` — Apply Intelligence-scaled Short Circuit stacks to one enemy
- `overload` — Consume all Short Circuit on all enemies and deal the stored delayed damage
- `discover` — 3-choose-1 popup filtered by `pool` (a card type or theme tag such as `short_circuit`); the picked card enters the **current hand for this combat only**. Optional `free` makes it cost 0 this combat.
- Economy / curse: `gain_gold`, `lose_gold`, `heal`, `lose_hp`, `add_card_to_hand`, `add_curse_to_deck` — Scrip / HP swings and shuffling a card (or a permanent curse) into the deck.

> The list above is a selection. The **authoritative** set is the effect definitions in `combat_effects.gd` (`DataValidator.allowed_card_effect_types()`) (32 card effect types) — see `docs/conventions/data-files.md` for the full categorized list.

Cards built from existing effects require only JSON. A genuinely new shared effect registers its handler and definition once in `core/combat/combat_effects.gd` (`register_into`); the validator, targeting, upgrade default and card text read that definition.

### Combat Value Pipeline

Every damage hit, Block gain and status application runs through one pipeline (`core/combat/combat_hooks.gd`); the targeting preview, the enemy intent badge, the card text numbers and the actual hit all call it, so they cannot disagree.

- **Order**: base value → additive (Strength, Loaded, equipment-set and relic flat bonuses) → multiplicative (crit, Weak, Vulnerable; Frail for Block) → round down once → flat reductions (damage-reduction relics) → cap (Intangible: at most 1) → Block → HP.
- **Powered vs fixed** (STS2 rule): card damage effects and enemy attacks are *powered* — they take Strength, Weak, Vulnerable, crits and trigger Thorns; card Block takes Constitution and Frail. Relic, equipment-set, tool, Thorns and Burn values are *fixed*: they resolve at their printed number (Intangible still caps them).
- **On-hit effects** (e.g. a set's "Attack cards apply Weak") trigger only on card-dealt damage, including Overload discharged by a card.
- **Crits** roll on powered player damage only (Overload under Overload Protocol); the preview shows guaranteed crits (Deadeye, Deadeye Crit Clip) but never a random one.
- **Attacks played** counts Attack cards played, once per card regardless of Replay or hits.
- **Action queue**: card plays, tool uses and End Turn resolve one at a time in input order (`core/combat/action_queue.gd`).

### Player Attributes (五维属性)

| Attribute | 属性 | Effect |
|---|---|---|
| **Strength** | 力量 | Added to every powered card damage hit (`core/combat/rules/attribute_rules.gd`, default +3) unless the effect opts out (`no_str`, or its base already uses Strength); per-card `scaling` is deprecated |
| **Constitution** | 体质 | Added to every card Block gain (default +3) unless `no_con`; relic/set/tool Block is fixed; replaces old "Defense" |
| **Intelligence** | 智力 | Adds +1 stack per point to statuses a card or tool applies to enemies (`apply_status` / `apply_status_all`, not Stun) + powers `apply_short_circuit_scaled` + boosts tool effects (+8%/pt); no longer affects XP |
| **Luck** | 幸运 | Crit chance (+2%/pt, +4% with Crit Clip, uncapped; 1.5× crit) + 1.5%/pt loot rarity + tool/equipment find chance |
| **Charm** | 魅力 | Lowers shop prices (−2%/pt, floor 0.6×) + lowers per-level XP wall (−4%/pt, floor 0.6×) + gates high-Charm event options (the old enemy-flee mechanic was deleted) |

> Equipment boosts these five stats. Attributes persist within a run via `RunManager.player_attributes`.

### Status Effects

| Status | Effect |
|---|---|
| **Short Circuit** | Stored delayed damage on an enemy; it neither ticks nor decays until an `overload` effect consumes all enemies' stacks |
| **Burn** | Deals damage when it ticks, then halves its stacks |
| **Weak** | Powered damage dealt is reduced by 50%; stacks decrement at end of affected character turn |
| **Vulnerable** | Powered damage taken is increased by 50% (rounded down); stacks decrement at end of affected character turn |
| **Stun** ⚡ | Enemy skips its next turn per stack; manual-consume, no decay; enemy-only; can interrupt a telegraphed attack |
| **Regen / Thorns / Frail** | heal-over-time / reflect a powered hit (loses 1 stack each time it triggers) / −25% card or enemy-move Block |
| **Intangible** | Each hit (and direct HP loss) deals at most 1; lasts until the end of the opponent's turn, losing 1 stack then (replaced Dodge) |
| **Metallicize / Feel No Pain** | persistent powers (StS2 port): +Block per turn / +Block on Exhaust |

### Enemy System
- Each enemy loads from `content/monsters/{id}.json` — includes a `sprite_id` for the art and a required encounter identity `tier` (`minion | normal | heavy | elite | boss`)
- Action types include `attack`, `attack_ramp`, `attack_status`, `attack_all`, `block`, `breakable_block`, `reflective_plating`, `heal`, `telegraph`, `summon`, `buff_self`, and `add_curse`; `DataValidator.ALLOWED_ENEMY_ACTION_TYPES` is authoritative.
- **Bosses have bespoke mechanics** via an optional `phases` field: at an HP threshold the boss runs one-time `on_enter` actions and swaps to a tougher `action_pattern`. The three act bosses: **rust_titan** (tougher phase-2 loop at 50%), **ash_warden** (debuff + summons `ember_wisp`), **junkyard_tyrant** (summons `scrap_shard` + AoE + self-heal). Killing the boss ends the fight even if summoned adds are still alive.
- **Per-act difficulty scaling**: non-boss enemy HP ×[1.0, 1.25, 1.5] and damage ×[1.0, 1.15, 1.3] by act; the enemy pool also shifts tougher each act. Bosses are exempt (tuned per-boss).
- **Intent badge** displayed above enemy HUD with emoji; multiple enemies per encounter supported

Normal nodes use four explicit base-HP bands keyed by `floor_idx + (current_act - 1) * 4`: opening 0–1 (12–18 HP), early 2–3 (20–30), mid 4–7 (25–34), and late 8+ (34–50). `heavy` enemies must be solo, post-opening `minion` enemies must be a two-minion encounter or support one `normal`, and `elite` / `boss` identities are restricted to their dedicated rosters. These budgets are checked by `DataValidator` before play.

---

## Equipment System (装备)

Equipment is gear the player equips to **boost their five attributes** via rolled **affixes**. It is NOT a passive relic — it carries direct numeric stat bonuses.

### Rules
- Player has **5 equipment slots**: head / chest / weapon / hands / accessory
- Equipment is held in the backpack and **equipped from the character panel**; it cannot be swapped during combat
- Equipment is looted from encounters (Luck-scaled), forged / reforged at the base, and sold by the Market's T2 equipment shelf
- Each piece shows its rolled affixes, a rarity color, and flavor text

### Rarity & Affixes (5-tier)
A dropped piece becomes an **instance** that rolls its affixes at grant time (`RunManager.make_equip_instance` → `core/meta/affixes.gd`). Rarity drives both the affix count and the tile color:

| Rarity | 中文 | Affixes | Color | Notes |
|---|---|---|---|---|
| `common` | 普通 | 1 | graphite | — |
| `uncommon` | 稀有 | 2 | steel-blue | — |
| `rare` | 罕见 | 3 | gold | — |
| `set` | 套装 | 3 | green | a piece carrying a `set_id` → grants tiered **set bonuses** (3-piece / 5-piece) |
| `cursed` | 诅咒 | 3 **+ 1 curse** | red | 3 positive affixes + 1 negative curse affix (the trade-off) |

`set` / `cursed` are **derived** at roll time (a piece with a `set_id` reads as `set`; a cursed roll as `cursed`). Affixes come from a fixed pool — positives (`attr_*` +1 to a stat, `crit_pct` +5%, `max_hp` +10) and curses (`curse_*`); `affix_pool.attribute_totals()` sums them and `recompute_attributes()` applies the totals on top of `base_attributes` for every equipped piece.

**Generic-shell model (2026-07-02 refactor).** Equipment is no longer bespoke per item. The pool is **15 generic shells** (`gear_{slot}_{tier}`, 5 slots × common/uncommon/rare) that share art by `slot × rarity`, plus **15 set pieces** (3 sets × 5) that keep bespoke identity/art. **Every rolled item guarantees its first affix is a random attribute (`attr_*`)**; the rest are random. All random drops route through `RunManager.roll_shell_drop(tier)` — ~15% (`SET_PIECE_DROP_CHANCE`) a set piece, else a generic shell. **Cursed has two sources:** Ascension ≥ 3 drops (`CURSE_DROP_CHANCE` on generic shells) and the Forge's base-backpack curse action. The 8 old bespoke misc items were removed.

**Demo exposure rule.** One set is featured per run. Combat rewards at the
floor-3, floor-6, and floor-9 milestones offer three distinct pieces from that
set; the milestone advances only when the player claims the item. Set activations
surface a small local combat callout, so equipment is a playable differentiator
rather than a codex-only feature.

### Equipment JSON Schema (base item)
```json
{
    "id": "tank_engineer_helm",
    "name": "Reinforced Hardhat",
    "slot": "head",
    "rarity": "common",
    "set_id": "tank_engineer",
    "bonuses": { "constitution": 1 },
    "description": "Steel-banded. Heavy. Reliable.",
    "sprite": "equipment/tank_engineer_helm.png"
}
```
- `set_id` — optional; present only on set pieces (one of the 3 sets).
- `bonuses` — a **back-compat baseline only**: freshly-dropped pieces roll affixes anew and ignore it; a legacy stash entry stored as a bare item-id string derives its affixes from `bonuses` (migrated once by `core/save/legacy_equipment.gd`). New stat design lives in the rolled affixes, not here.

### Forge (铁匠铺)
At the base, the Forge acts only on gear dragged from the owned base backpack: **dismantle** into Scrap, or **reforge** a single affix. The first reforge locks the item to that affix and each later reforge costs more (rarity-base × (count + 1)); curse affixes cannot be reforged.

---

## Relic System (遗物)

Relics are **passive effects that persist for the entire run**. Unlike equipment, they don't boost stats directly — they change rules, trigger on events, or provide recurring advantages.

### Examples
| Relic | Effect |
|---|---|
| **Cracked Reactor** | Start each battle with 1 extra energy |
| **Stolen Badge** | Reduce shop prices by 20% |
| **Junk Magnet** | Enemies drop 1 extra Scrip on death |
| **Failsafe Module** | Once per run, survive a killing blow with 1 HP |

### Rules
- Relics are collected from elite encounters, shops, and boss rewards
- Relics are **not** equippable in slots — they auto-activate
- Stored in `RunManager.relics: Array[String]`
- Each relic is defined in a JSON file in `content/relics/{id}.json`

---

## Extraction Backpack Economy (撤离背包经济)

The planned full game is **3 self-contained acts**, each its own ~12-floor map ending in a single boss (bosses `rust_titan`, `ash_warden`, `junkyard_tyrant` in `content/acts/act1..3.json`; tracked by `RunManager.current_act` / `advance_act()`). The current public demo deliberately caps this architecture to **Act 1 only** (the demo run configuration lists only `act1`) and fixes its boss to `rust_titan`; defeating that boss is a final victory, so the extract-vs-push flow is not shown in the demo.

### The backpack (10 usable cells at first, up to 20)
All loot lives in a single **20-cell backpack** where **Scrip, Scrap, and equipment compete for space**:
- **Scrip** — company payroll chips. They stack in backpack cells and pay for field purchases. Extraction and victory bank the carried balance at face value.
- **Scrap** — in-run salvage dropped by elites / bosses / treasure / events (≤30/cell). Not spendable in-run; banks to permanent `MetaProgress.scrap` **only on extract or final victory**.
- **Equipment** — one item per cell.

### Death, safe cells, the base backpack, and permanent storage
- **Death forfeits the entire run backpack AND equipped gear — EXCEPT "safe cells."** The first N cells are safe (base 2, +1 per reinforced-safe-cells upgrade level, bought in the ship's storage room); safe-cell equipment returns to the owned base backpack and safe-cell Scrap banks automatically.
- **Extract / final victory** banks currencies only. Carried equipment returns to the owned base backpack (`RunManager.pending_loadout`) and worn equipment returns to the owned base slots (`pending_equipped`).
- The permanent stash (`MetaProgress.stash`) is storage only. It changes only through an explicit player drag between StashWindow and the base backpack/slots; settlement, Market purchases, Forge crafting, and bounty equipment do not auto-store gear.

### Full-game extraction choice (not active in the one-act demo)
> **🚪 EXTRACT** — bank the Scrap in your backpack now and return to base (lower, but guaranteed).
>
> **⬆ PUSH ON** — take more Scrap (into the backpack, still at death risk) and continue to the next act (regenerates a fresh act map).

### End States

| Outcome | Result |
|---|---|
| Extract after an act boss | Carried Scrap/Scrip bank; gear returns to the owned base backpack/slots; stash is unchanged; run ends |
| Push on | More Scrap into the backpack (still at death risk); next act map generated |
| Clear the final-act boss | Full victory — currencies bank; gear returns to the owned base backpack/slots |
| Die on any floor | Lose the backpack + equipped gear, EXCEPT safe-cell contents; stash is unchanged |

---

## Company ship (公司飞船)

The company ship is the base between runs. Its navigation bar shows banked Scrip and Scrap, five room tabs and Settings. The mission monitor mounted beside the bridge window tracks up to three accepted contracts. The yellow centre key opens planet selection, including the contract level and optional seed. Staff File and Card Gallery open from the two right-hand keys. The command terminal compares the current starting pay to the next tier and debits the ship wallet upon purchase. Navigation shows the assigned employee and unlocked contract rules alongside the orbital chart.

Storage has three sections on one console. Equipment and tools belong to the selected employee, the carried backpack goes into the next run, and the permanent locker holds 25 items. Drag a stored item into the backpack before equipping it. The footer sells safe-cell and capacity upgrades. The standalone employee file uses the same equipment and backpack sections on the bridge and map. In battle it is read-only. The workshop docks a compact copy of the file beside its workbench.

Medical, shop and workshop start offline. Their maintenance order shows the first available service, required Scrap and current shortfall. Authorization spends the exact cost and opens the repaired room. Their tier controls open the shared upgrade dialog. The field HUD shares the ship rail's colors, font, currency glyph and far-right settings control. Its first row shows health, experience, carried Scrip, the quick tool, floor, deck and elapsed time. Relics sit on a separate transparent row.

### Ship facilities
| Building | Role |
|---|---|
| **Workshop (改装台)** | Three tabs provide dismantling, crafting and reforging. Tier 3 curse actions appear under reforging. Bulk dismantling requires confirmation and excludes set and cursed equipment. |
| **Medical Bay (医疗舱)** | Scrip-bought permanent attribute perks + a Max-HP perk (tier raises the cap) |
| **Market (小卖部)** | Scrip tool shop + stock refresh (T1); Scrip equipment shop (T2); resource conversion **Scrip↔Scrap** bidirectional (T3). All non-curse, non-basic cards are draftable by default — no card-unlock system. _(The daily bounty shelf moved to the Outpost 2026-07-07.)_ |
| **Outpost (retired 2026-11-28)** | No longer a building. Bounties: the bridge **job board** (任务板) is always open, daily shelf, taking is **FREE**, max 3 held. Its Scrip **permanent upgrades** moved into the ship rooms with no building gate: safe cells + backpack size in **storage**, starting Scrip on the bridge **command terminal**, reward-reroll tokens in the **company shop**, tool slots in the **workshop**. Profile schema v4 refunds the Scrap spent on it (70 / 170 / 350 by tier). _(The starter-deck editor and in-run shop-discount upgrade were **removed** 2026-07-07; the difficulty selector lives on planet select.)_ |

### Rules
- **Building unlocks and tier-ups both cost Scrap** (`building_cost_currency()`).
- The company issues Scrip Chips (工分芯片). Balances and price tags abbreviate the unit to Scrip / 工分. Field Scrip banks 1:1 on extraction or victory. On defeat only safe-cell Scrap and equipment survive. Saved profiles retain the existing `caps` balance and run saves retain `gold` cells.
- Building unlocks + tiers persist permanently across runs (true meta-progression).
- Hero selection + next-run loadout live in the CharacterWindow's base mode (press **i**).
- Retired hidden tracks (`med_bay`, `starter_boost`, `scrap_workshop`) are removed; old save levels are refunded once and erased.

---

## Bounty System (悬赏契约)

Contracts are taken for free at the bridge **job board**. Held contracts show on the
bridge's port-side mission monitor with live progress. Contract data:
`content/bounties/{bounty_id}.json` (validated by `validate_bounty` in
`data_validator.gd` — the schema is `id / title / objective{type,count} / reward /
tier [, price]`; `price` is a legacy optional field, **ignored at runtime**). Catalog
page: `docs/catalog_html/bounties.html`.

### Daily job-board shelf
- Every local-date change rerolls a **3-contract shelf** on the job board — **all free to
  take** (no Scrip price, no once-per-day free-claim cap). The roll is seeded with the
  date, so re-entering on the same day keeps the same shelf; already-held ids are excluded.
- The shelf refresh runs on base entry AND job-board entry (`refresh_bounty_shelf_if_stale`).

### Holding & settling
- **Max 3 held** contracts (board full ⇒ the job board's take buttons grey out). Held contracts **never
  expire** — they stay on the board until completed (the daily reroll never touches them).
- Progress ticks **only while a run is active** (RunManager's typed run events gate on
  `is_run_active`); base/menu activity never counts.
- **Instant settle**: the moment a contract's count is reached mid-run, the reward pays out
  immediately (a toast announces it at base) — no manual turn-in step.
- Rewards: any of **Scrip / Scrap** (ints) and/or an **equipment drop tier**
  (common/uncommon/rare — rolled via `roll_shell_drop` into the active run backpack,
  with the owned base backpack as the defensive out-of-run fallback).

### Objective types (7)
`play_attack_cards` · `earn_gold` · `kill_enemies` · `kill_elites` · `kill_boss` ·
`extract_alive` · `upgrade_cards` (campfire upgrades). Two-place rule: each type is
counted by the bounty tracker run listener (`core/listeners/bounty_tracker.gd`),
whose `OBJECTIVES` the validator uses.

> **`earn_gold` 口径**: counts all Scrip **entering the backpack** during an active run
> (kill drops, reward payouts, extraction bonus). Starting Scrip and save-resume restores
> do NOT count; spending Scrip never subtracts.

Launch set: **10 contracts** (7 standard, 3 hard) — see the bounties catalog page for the
objective/reward table.

### Card Gallery (卡牌图鉴)
The **Gallery** nav button (home base, bottom-right) opens the card codex: every player
card in the game, with a **collected counter**. Demo rule: **used = unlocked** — a card
unlocks the first time it is *played* in battle (`MetaProgress.mark_card_seen`, persisted
in `cards_seen`, write-throttled to new ids). Locked entries render as the battle
card-back. The archive lists recorded cards first, filters to them on demand, and opens the actual battle face at reading size. Its upgrade preview uses the rest-site calculation and leaves the deck untouched.

---

## Run System

### RunManager (Autoload Singleton)
Central source of truth for a run. Persists across scene changes.

| Data | Description |
|---|---|
| `current_health / max_health` | Player HP (carries over battle to battle) |
| `player_deck` | Array of card dictionaries (uid + card_id) |
| `player_attributes` | Five-dimension RPG stat dictionary (str/con/int/lck/chr) |
| `current_encounter` | Enemy IDs for the next battle |
| `gold` | Carried Scrip, available for field purchases and banked at extraction or victory |
| `current_floor` | Which floor of the run (1–3) |
| `equipped_items` | Up to 5 equipped item IDs (stat-boosting equipment) |
| `relics` | Array of relic IDs (passive run effects) |

### Deck Persistence
- `RunManager.player_deck` is read by `core/combat/combat_manager.gd` at battle start
- Cards drafted from loot rewards are added via `RunManager.add_card_to_deck()`
- Starter decks are fixed per hero/run setup; players do not build starter decks manually

### Map System
- `map_scene.gd` shows the act as a scrollable parchment node map (`node_map_view.gd`, `map_node_button.gd`)
- Player can manage equipment on this screen (swap items freely)
- Before loading `ui/battle/battle_screen.tscn`, the map sets `RunManager.current_encounter`
- Enemy encounters escalate in difficulty by floor

### Loot Reward
Rewards are node-typed:
- **Normal**: Scrip + a 3-choose-1 **Card Draft** + a Luck-scaled **Tool** + a Luck-scaled **common Equipment** (independent rolls).
- **Elite**: Card Draft + a Luck-scaled **uncommon Equipment** (no tool).
- **Boss**: a guaranteed **rare Equipment**.
- Scrip is a flat per-fight amount (Luck no longer scales Scrip). Tools and equipment claim into the **backpack**; tools are then equipped into a tool slot from the character panel.

---

## Technical Architecture

### Scene Structure

```
BattleScene (Node)                — ui/battle/battle_screen.gd: the room over a CombatManager
├── BattleBackground (TextureRect) — act background
├── CardManager (Control)          — card framework, manages drag/drop
│   ├── CardPlayZone               — invisible drop target for skill/ability cards
│   ├── Hand                       — ui/battle/sts2_hand.gd: STS2 hand slots, hover lift
│   ├── Deck                       — draw pile
│   └── DiscardPile                — discard pile
├── Player                         — ui/battle/player_view.gd (hero sprite, HUD)
├── EnemyContainer (Node2D)        — enemy views, placed by ui/battle/sts2_creature_layout.gd
├── EnergyLabel / EndRoundButton / NotificationLabel
├── TopBarLayer / TopBar           — the shared run top bar
├── InspectLayer, PileViewerLayer  — card inspect and pile viewer overlays
└── BattleUIManager                — pile viewer, card inspect, notifications

Combat rules (turns, energy, piles, effects, enemy turns) run headless in
core/combat/ (CombatManager); the scene only displays them.
```

### Key Scripts

| Script | Responsibility |
|---|---|
| `ui/battle/battle_screen.gd` | Battle scene: builds the views, the hand and the HUD over a `CombatManager` |
| `core/combat/combat_manager.gd` | Runs a fight without a scene: turns, draw (the hero's `hand_draw`, 5 for Cowboy Bill), energy, end turn, win/loss |
| `core/combat/card_play.gd` | Card-play orchestration (targeting, Replay passes, after-attack) through the action queue |
| `core/combat/combat_commands.gd` | The only way combat changes HP, Block and statuses: pipeline → apply → hooks |
| `core/combat/combat_effects.gd` | Effect handlers for cards, tools, relics, sets, curses and enemy moves; preview helpers |
| `core/combat/monster_moves.gd` / `enemy_turn.gd` | Enemy move patterns, ramps and HP phases; the enemy turn |
| `core/combat/piles.gd` | Draw / hand / discard / exhaust piles |
| `ui/battle/enemy_view.gd`, `player_view.gd`, `play_card.gd` | Battle views: sprites, intents, cards |
| `autoload/run_manager.gd` | Autoload: run state (route, backpack, deck, relics, equipment) over `core/run/run_state.gd` |

### Card JSON Schema

**Player card (`content/cards/{name}.json`):**
```json
{
    "name": "card_id",
    "title": "Display Title",
    "type": "attack | skill | ability",
    "cost": 1,
    "description": "BBCode description text.",
    "front_image": "player/filename.png",
    "side": "player",
    "effects": [
        { "type": "deal_damage", "amount": 6, "scaling": "strength" }
    ]
}
```

**Enemy JSON (`content/monsters/{id}.json`):**
```json
{
    "id": "enemy_id",
    "name": "Display Name",
    "sprite_id": "sprite_prefix",
	"tier": "minion | normal | heavy | elite | boss",
    "max_health": 30,
    "action_pattern": [
        { "type": "attack", "amount": 6, "label": "⚔ 6" },
        { "type": "block",  "amount": 8, "label": "🛡 8" }
    ]
}
```

---

## Roadmap

### Open
- ⬜ **Corporate re-theme.** Design `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`,
  plan `docs/superpowers/plans/2026-11-26-ship-base-ui.md`. The ship base UI (2026-11-26) and the
  dispatch-hall title screen (2026-11-30) shipped; company wording for the rules panel and result
  screens remains.
- ⬜ **Full game.** Planets 2–5, company tax, defection after planet 3, pursuit fights, the Earth HQ
  true ending and a new currency.
- ⬜ **Content.** More heroes, the Scorched raiders and other new enemies (art in review), deeper
  boss gimmicks.

### Shipped systems not described above
- **Content.** 45 card files (5 curses, 2 starter basics); Bill's 28-card demo reward pool
  (`content/card_pools/cowboy_demo_rewards.json`); 23 enemies (13 normal, 1 heavy, 3 minion,
  3 elite, 3 boss); 33 relics; 11 tools; 12 events; 10 bounties. Bill starts with 4 Shoot,
  1 Weakening Shot and 4 Defend; his kit adds Short Circuit, global Overload, Loaded, reload and
  critical-hit packages. The `catalog_html` pages are the content reference.
- **Card upgrades.** Deck entries carry an `upgraded` flag resolved by `card_upgrade.gd` at battle
  start. A card either has a bespoke `upgrade` block (overrides cost, title, description or the
  full effects list) or takes the generic formula: `deal_damage` +2, `gain_block` +3, attribute or
  energy gains +1, `apply_status` stacks +1, `draw_cards` +1. Curses never upgrade.
- **Curses.** Unplayable cards with an optional `end_turn_in_hand` penalty, kept out of every normal
  pool. Sources: an enemy `add_curse` move (temporary, into the draw pile), an event (permanent,
  removable at the shop for 75), and the `add_card_to_hand` / `add_curse_to_deck` card effects.
  The greed-trap events `torn_coin_pouch`, `deserter_charm` and `adrenaline_shot` each pay a reward
  for a curse.
- **Discover.** Tool-only: `blood_kit` (Circuit Kit, `short_circuit` pool), `munitions_crate`
  (attacks) and `field_kit` (skills) open `ui/battle/discover_modal.gd`; candidates come from
  `core/run/card_pools.gd`.
- **Tools.** One-time consumables on the top-bar shelf with a confirmation and explicit targeting;
  cancelling never consumes one. Values scale ×(1 + 0.08·INT). One base slot plus the workshop's
  Tool Rack and relics such as Tool Belt; tools sit in the backpack and are equipped from the
  character panel.
- **In-run levels.** Kills give XP; each level-up offers +1 to one of three random attributes.
  Attributes start at 0, and Charm lowers the XP wall.
- **Map rooms.** Rest: heal 25% or upgrade a card. Shop: 6 cards, 3 tools, 3 relics and card
  removal (75), no equipment. Treasure: pick 1 of 3 relics. Event ("?"): a full scene with 2–3
  attribute-gated options.
- **Contract level (ascension).** Up to 5, chosen on planet select; each level adds a negative rule
  (`core/listeners/ascension.gd`).
- **Feel and settings.** Screen Shake 0–100 %, Reduce Flashing, Battle Speed 1×/1.5×/2×; hit-stop
  55 ms heavy, 70 ms kill, 120 ms finishing blow; turn banner; refused-card feedback
  (`tests/battle_feel_test.gd`).
- **Audio.** Procedural looping BGM and Kenney CC0 SFX, licences in `assets/audio/{music,sfx}/README.md`.
  The title screen is silent.
- **Onboarding and store.** The rules panel teaches tools, relics, sets, crits, the base, Luck and
  Charm; the first-battle sequence is saved only after its last page. The wishlist button appears
  only when `application/config/store_url` is a real Steam `/app/…` URL.
- **Loading and saves.** Content loads once into ModelDb (`core/content/model_db.gd`);
  `cached_card_factory.gd` builds cards from it. A one-shot migration moves `user://meta.json` to
  slot 1.

---

## Known Issues & Tech Debt

| Priority | Issue |
|---|---|
| P3 | Historical generated-sheet intermediates remain for traceability but are excluded from Godot import with `.gdignore`; current runtime references only production assets. |
| ⚠️ | **The pre-2026-05-25 PixelLab key in `generate_enemy.ps1`** is in git history and should be rotated on the PixelLab side. The file now reads from `$env:PIXELLAB_API_KEY` but the old key remains exposed in historical commits. |
| P3 | Windowed visual verification is still needed at every supported aspect ratio; enemy idle-breathe/full death-fade and a resolution dropdown remain polish candidates. |
| P3 | **TODO: gamepad support (deferred, owner 2026-11-26).** The UI is mouse-first: buttons use `FOCUS_NONE`, screens grab no focus. Plan and checklist in `docs/conventions/ui-code.md` (Known violations, B). |
| P3 | Every import (4.6.3 and 4.7.2) warns `UID duplicate detected between ui_map.csv and ui_loot.csv`, although their `.import` UIDs differ. No visible effect yet; find the source before release. |
| ⚠️ | `steam_appid.txt` is still the test App ID `480`; set the real App ID and `application/config/store_url` before shipping the demo. |
