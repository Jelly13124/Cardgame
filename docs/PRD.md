# Product Requirements Document
**Project:** Unnamed Sci-Fi Roguelite Card Game  
**Art Style:** Original 2D American-comic sci-fi western
**Engine:** Godot 4.7  
**Last Updated:** 2026-11-26

---

## Overview

A single-player roguelite deckbuilder in an absurd corporate sci-fi setting. The player is a disposable worker of a colony company: each death, the company copies their memory into a new body and sends them out again. The base is the company ship; each run lands on one planet. Planet 1, Rust Town, is a post-apocalyptic scrapyard wasteland (the current act 1, and the whole public demo). Setting, planet list, tax/defection arc and the demo scope: `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`. Players collect cards, relics, and equipment while fighting through escalating routes toward bosses. The visual language is locked to an original flat sci-fi cartoon direction: thick clean dark outlines, large simple shape blocks, grounded nuclear-wasteland silhouettes, broad cel shading, sparse texture, expressive comedy faces, and bright toxic accent colors.

Combat is **Slay the Spire style**: the player has a hand of cards, limited energy, and must choose each turn which cards to play to survive enemy attacks while defeating them.

Project documentation is centralized in `docs/`:
- `docs/PRD.md` is the product and systems source of truth.
- `docs/PROJECT_STRUCTURE.md` maps scenes, scripts, data, and assets.
- `docs/project-rules.md` defines art, asset, naming, and architecture rules.
- `docs/art-style-reference.md` defines the approved original 2D American-comic style contract and in-game visual exemplars.

---

## Core Gameplay Loop

**Current public-demo contract:** Cowboy Bill + loadout → one 12-floor Act 1 map
→ fixed `rust_titan` boss → victory/settlement → base. There is no push-on choice
or second act in the demo. The three-act extract-or-push structure remains a
full-game ruleset. The demo is a run configuration: `content/runs/demo.json` (one act, Bill only) versus `content/runs/full.json`, selected by `ACTIVE_RUN := "base:demo"` in `core/run/acts.gd` and read through `RunManager.is_demo()`.

1. **Hero Select + Loadout** - The demo uses Cowboy Bill (fixed starter deck + attribute spread); the player explicitly moves stored gear into the owned base backpack, which becomes the next-run carry
2. **Map** - The whole act is a branching node map (12 floors, 2–4 nodes per middle floor, floor 0 relic, floor 6 treasure, floor 10 rest, floor 11 boss); the player picks one of the current node's children. Nodes show only their room type. A won fight pays 8 Caps (elite 18 plus 8–16 Scrap, boss 45).
3. **Battle** - STS-style card combat
4. **Loot Reward** - Post-battle: claim gold/Scrap and optionally draft 1 new card
5. **Demo Boss Victory** - Defeat Rust Titan on floor 12; bank carried currencies while gear returns to the owned base backpack/equipment slots, show the result, and return to base
6. **Base Building** - Between runs, spend Scrap to unlock and tier-up buildings; Caps remain an inside-building service/permanent-upgrade currency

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
- Economy / curse: `gain_gold`, `lose_gold`, `heal`, `lose_hp`, `add_card_to_hand`, `add_curse_to_deck` — gold / HP swings and shuffling a card (or a permanent curse) into the deck.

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
| **Junk Magnet** | Enemies drop 1 extra gold on death |
| **Failsafe Module** | Once per run, survive a killing blow with 1 HP |

### Rules
- Relics are collected from elite encounters, shops, and boss rewards
- Relics are **not** equippable in slots — they auto-activate
- Stored in `RunManager.relics: Array[String]`
- Each relic is defined in a JSON file in `content/relics/{id}.json`

---

## Extraction Backpack Economy (撤离背包经济)

The planned full game is **3 self-contained acts**, each its own ~12-floor map ending in a single boss (bosses `rust_titan`, `ash_warden`, `junkyard_tyrant` in `content/acts/act1..3.json`; tracked by `RunManager.current_act` / `advance_act()`). The current public demo deliberately caps this architecture to **Act 1 only** (the demo run configuration lists only `act1`) and fixes its boss to `rust_titan`; defeating that boss is a final victory, so the extract-vs-push flow is not shown in the demo.

### The backpack (20 cells)
All loot lives in a single **20-cell backpack** where **Gold, Scrap, and equipment compete for space**:
- **Gold** — physical stacks (≤100/cell, auto-merge, used for shop change-making). Gold does **NOT** carry across runs.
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
| Extract after an act boss | Carried Scrap/Caps bank; gear returns to the owned base backpack/slots; stash is unchanged; run ends |
| Push on | More Scrap into the backpack (still at death risk); next act map generated |
| Clear the final-act boss | Full victory — currencies bank; gear returns to the owned base backpack/slots |
| Die on any floor | Lose the backpack + equipped gear, EXCEPT safe-cell contents; stash is unchanged |

---

## Base Building System (基地建造)

> **Planned (2026-11-26):** the base becomes the company ship: five rooms (medical bay, company shop, bridge, workshop, storage) switched by top-bar tabs, the job board and depart on the bridge, difficulty and seed moved to a planet-select screen. The current layout below stays until that lands. See `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`.

Between runs, players return to their **home base**: 4 illustrated buildings with
**icon-only circular entry markers** floating above them (no name/level plaques),
a **giant START button** bottom-centre with a **difficulty button** above it (opens an
A0-A5 picker popup), a **top-left currency HUD** (Caps + Scrap chips in
`home_base_scene.gd`), a compact **bounty board** panel bottom-left (held contracts + live
progress only — no reward seals or refresh countdown; see "Bounty System" below), and three
**nav image buttons bottom-right** — Warehouse
(stash), Character (hero headshot) and Gallery (card codex — see "Card Gallery" below).
**Two** meta-currencies fund the base:
**Scrap** (Forge services + **building unlocks/tier-ups**) and **Caps** (Clinic / Market services +
the permanent upgrades sold in the ship rooms). See `meta_progress.gd` `BUILDING_DEFS`
+ `building_cost_currency()`.

**Windowed UI (2026-07-02/03 refactor).** The base uses Diablo-style **draggable,
coexisting windows** (`ui/windows/`). Pressing **i** (home base / map / battle)
toggles the **CharacterWindow** — Diablo-4 layout: paper-doll CENTER, equip slots flanking
it (head/chest/hands left; weapon/accessory + tools right), **backpack grid BELOW**; modes:
`base` / `map` (editable) / `battle` (read-only). **Backpack ≠ stash (D4 model):** the
**StashWindow** (25-slot storage, own window via the right-edge Stash button) is pure
storage — gear must be dragged stash→backpack to be carried/equipped (equip slots reject
stash payloads), backpack→stash to store; at base the backpack grid IS the next-run carry
list (`pending_loadout`). Clicking the **Forge** opens the **ForgeWindow** (craft /
dismantle / reforge / curse as 4 tabs) beside the character window — cross-window drag.
ESC closes the topmost window. Clinic / Market and the job board still open fullscreen pages. The
former Warehouse building was **removed** (loadout → CharacterWindow+StashWindow; resource
conversion → Market T3; stash cap flat 25).

Every building opens even at tier 0. Its integrated top bar owns the upgrade icon,
Caps balance, centered building identity, and close control. Clicking the upgrade icon
opens the shared `building_upgrade_popover.gd`, which shows the current/next tier and
Scrap cost. Locked facilities keep their service content hidden until unlocked. The
Forge uses the same popover but keeps its distinct workbench header composition.

### The 4 buildings
| Building | Role |
|---|---|
| **Forge (锻造)** | Draggable 4-tab window (lightline icon-tabs): dismantle → Scrap incl. **bulk dismantle by rarity** (confirm dialog; set/cursed gear excluded); craft / reforge / curse (tier-gated, Scrap) |
| **Clinic (诊所)** | Caps-bought permanent attribute perks + a Max-HP perk (tier raises the cap) |
| **Market (小卖部)** | Caps tool shop + stock refresh (T1); Caps equipment shop (T2); resource conversion **Caps↔Scrap** bidirectional (T3). All non-curse, non-basic cards are draftable by default — no card-unlock system. _(The daily bounty shelf moved to the Outpost 2026-07-07.)_ |
| **Outpost (retired 2026-11-28)** | No longer a building. Bounties: the bridge **job board** (任务板) is always open, daily shelf, taking is **FREE**, max 3 held. Its Caps **permanent upgrades** moved into the ship rooms with no building gate: safe cells + backpack size in **storage**, starting Caps on the bridge **command terminal**, reward-reroll tokens in the **company shop**, tool slots in the **workshop**. Profile schema v4 refunds the Scrap spent on it (70 / 170 / 350 by tier). _(The starter-deck editor and in-run shop-discount upgrade were **removed** 2026-07-07; the difficulty selector lives on planet select.)_ |

### Rules
- **Building unlocks and tier-ups both cost Scrap** (`building_cost_currency()`).
- Caps/Scrap are earned by extracting or completing runs — NOT from dying. In a run, Caps are the backpack's gold (the only run currency); extraction or victory banks them 1:1.
- Building unlocks + tiers persist permanently across runs (true meta-progression).
- Hero selection + next-run loadout live in the CharacterWindow's base mode (press **i**).
- Retired hidden tracks (`med_bay`, `starter_boost`, `scrap_workshop`) are removed; old save levels are refunded once and erased.

---

## Bounty System (悬赏契约)

Contracts are taken for free at the bridge **job board**. Held contracts show on the
home-base **bounty board** (bottom-left) with live progress. Contract data:
`content/bounties/{bounty_id}.json` (validated by `validate_bounty` in
`data_validator.gd` — the schema is `id / title / objective{type,count} / reward /
tier [, price]`; `price` is a legacy optional field, **ignored at runtime**). Catalog
page: `docs/catalog_html/bounties.html`.

### Daily job-board shelf
- Every local-date change rerolls a **3-contract shelf** on the job board — **all free to
  take** (no Caps price, no once-per-day free-claim cap). The roll is seeded with the
  date, so re-entering on the same day keeps the same shelf; already-held ids are excluded.
- The shelf refresh runs on base entry AND job-board entry (`refresh_bounty_shelf_if_stale`).

### Holding & settling
- **Max 3 held** contracts (board full ⇒ the job board's take buttons grey out). Held contracts **never
  expire** — they stay on the board until completed (the daily reroll never touches them).
- Progress ticks **only while a run is active** (RunManager's typed run events gate on
  `is_run_active`); base/menu activity never counts.
- **Instant settle**: the moment a contract's count is reached mid-run, the reward pays out
  immediately (a toast announces it at base) — no manual turn-in step.
- Rewards: any of **Caps / Scrap** (ints) and/or an **equipment drop tier**
  (common/uncommon/rare — rolled via `roll_shell_drop` into the active run backpack,
  with the owned base backpack as the defensive out-of-run fallback).

### Objective types (7)
`play_attack_cards` · `earn_gold` · `kill_enemies` · `kill_elites` · `kill_boss` ·
`extract_alive` · `upgrade_cards` (campfire upgrades). Two-place rule: each type is
counted by the bounty tracker run listener (`core/listeners/bounty_tracker.gd`),
whose `OBJECTIVES` the validator uses.

> **`earn_gold` 口径**: counts all gold **entering the backpack** during an active run
> (kill drops, reward payouts, extraction bonus). Starting gold and save-resume restores
> do NOT count; spending gold never subtracts.

Launch set: **10 contracts** (7 standard, 3 hard) — see the bounties catalog page for the
objective/reward table.

### Card Gallery (卡牌图鉴)
The **Gallery** nav button (home base, bottom-right) opens the card codex: every player
card in the game, with a **collected counter**. Demo rule: **used = unlocked** — a card
unlocks the first time it is *played* in battle (`MetaProgress.mark_card_seen`, persisted
in `cards_seen`, write-throttled to new ids). Locked entries render as the battle
card-back. There is no other unlock path (drafting alone doesn't count).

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
| `gold` | In-run currency for shops (not banked across runs) |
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
Rewards are node-typed (see "Rewards by node type" in Phase 7):
- **Normal**: Gold + a 3-choose-1 **Card Draft** + a Luck-scaled **Tool** + a Luck-scaled **common Equipment** (independent rolls).
- **Elite**: Card Draft + a Luck-scaled **uncommon Equipment** (no tool).
- **Boss**: a guaranteed **rare Equipment**.
- Gold is a flat per-fight amount (Luck no longer scales gold). Tools and equipment claim into the **backpack**; tools are then equipped into a tool slot from the character panel.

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

## Art Style - Original 2D American-Comic Sci-Fi Western

The definitive direction is an **original flat 2D American-comic sci-fi western**:
clean dark outlines, large readable shape blocks, sparse interior linework, broad
two-to-three-value cel shading, unusual desert forms, salvage-tech silhouettes,
dusty leather and brass, dented grey-green robot metal, patched red cloth, hoses,
antennas, odd gadgets, and restrained cyan/orange/toxic accents. UI follows the
lightweight UI07 language: cream paper panels with ink outlines, rust primary and
cream secondary buttons, dark ink text on paper, simple silhouettes, and minimal
material noise.

Do not use old project reference images as global style anchors. `docs/art/cowboy-bill-character-sheet-reference.png` may be used only to preserve Cowboy Bill's identity markers. Do not copy named show characters, logos, exact show-specific designs, franchise-specific props, or exact scene layouts.

The approved production exemplars are listed in `docs/project-rules.md`. The primary yardstick is the 20-enemy roster redrawn on 2026-11-10. The others are:

- `battle_scene/assets/images/heroes/cowboy_bill/idle/` and `attack/` (the round-head Bill of 2026-11-22)
- `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png`
- `run_system/assets/images/home/home_base_empty_bg.png` (to be replaced by ship art, handoff section K)
- `battle_scene/assets/images/cards/player/*.png` considered collectively as a varied reference set; the recurring majority look is authoritative, while isolated outliers are not

The project is no longer a 128-pixel or pixel-art style. Any frame sizes in asset specs are engine output contracts only.

All current playable player cards use `512x320` landscape PNG illustrations under `battle_scene/assets/images/cards/player/`. These are pure illustrations for the card art slot; UI framing, cost, title, rarity, type, and description are rendered by the card scene, never baked into the illustration.

### Visual Rules
| Element | Rule |
|---|---|
| **Style target** | Original flat 2D American-comic sci-fi western matching the approved in-game exemplars: clean outlines, broad shapes, sparse texture, lightweight UI07 panels, and original designs only; no copied characters, logos, scene layouts, or franchise-specific props. |
| **Output sizes** | Use the dimensions required by each asset spec; size does not define the art style. |
| **Silhouette** | Exaggerated and immediately readable while preserving a recognizable humanoid, complete animal, or functional machine body plan: oversized hats, chunky boots, lanky limbs, patched capes, crooked antennas, bulky salvaged tools, hoses, and improvised gadgets. |
| **Materials** | Simplified dusty leather, red cloth scarf, brass cuffs, dented grey-green metal, patched fabric, rubber hoses, glass lenses, exposed springs, toxic sludge, glowing canisters, and flat alien terrain. |
| **Color palette** | Dusty tan and warm brown base colors, muted red cloth, grey-green metal, pale desert sand, sickly toxic green, cyan plasma, and warm orange glows. |
| **Outlines** | Thick black or very dark cartoon outlines with sparse interior contour lines. |
| **Shading** | Simple two-to-three value cel shading; use broad shadow shapes instead of detailed painterly texture, hatching, dithering, or noisy grunge. |
| **Background** | Character sprites, standalone props, UI icons, and FX use transparent backgrounds. Card illustrations and full-scene map/battle backgrounds are scene-ready rectangular PNGs with no baked UI, text, or labels. |
| **Card illustration** | `512x320` landscape PNG, no UI frame, no title, no cost, no rarity/type text, no description box, no speech bubble, no baked labels. |

### Character Anchors
- Cowboy Bill: robot cowboy hero with exactly one large orange camera eye, oversized battered hat with star badge, red scarf, patched duster or poncho, chunky boots, salvaged revolver, facing right. Preserve identity from the Bill sheet but render him in the active flatter cartoon style.
- Enemies: original grounded nuclear-wasteland humanoids, recognizable complete mutated animals, and simple functional salvage machines, facing left, with one dominant color family and one or two small glowing accents. Follow `docs/enemy-art-direction.md` and its S3E2 wasteland study board.

### Canonical Prompt Source

All generated art uses the single prompt anchor and asset-specific additions in
`docs/art-style-reference.md`. The PRD does not duplicate prompt wording.

### Generation Pipeline
Final Godot assets are PNG files. Character and FX sheets can use a solid `#FF00FF` background for cleanup, then be split into transparent frames. Card illustrations and battle backgrounds are scene-ready PNGs with no text, logos, or UI baked in.

### Sprite Pipeline
1. Generate a contained sheet with consistent character scale and a shared baseline.
2. Post-process into transparent PNG frames and verify frame dimensions.
3. Save to `heroes/{hero_id}/`, `enemies/{sprite_id}/`, or `fx/{effect_id}/` as appropriate.
4. Reference final PNGs from JSON or runtime loaders; gameplay must not reference raw sheets.

- **Folder:** `enemies/{sprite_id}/{anim}/{sprite_id}_{anim}_{n}.png` or `heroes/{hero_id}/{anim}/{hero_id}_{anim}_{n}.png`.
- **Frame counts:** Cowboy Bill holds `idle_0` as a static rest pose because hero data sets `animate_idle: false`; code adds a breathing stretch. His attack has 8 frames, and the game plays frames 1–7 with the holds set in `player_view.gd` `ATTACK_FRAME_SECONDS`. Standard enemy attacks use 4 frames by default with `attack_0` as the static rest/wind-up pose. Enemy attacks must hit exactly once; repeated hit poses or multi-swing loops are rejected.
- **Scale:** frames render at the size set by gameplay/UI code; scale does not change the art direction.
- **Source sheets:** keep raw/generated sheets in `generated_sheet/` folders only.
---

## Development Roadmap

> The feature clusters below summarize the current shipped implementation. Removed
> systems and superseded intermediate designs are intentionally omitted.

### ✅ Battle feel pass (2026-11-26, game-feel skill)
- ✅ Settings: **Screen Shake** 0–100 % and **Reduce Flashing** (`Settings.screen_shake`, `reduce_flash`).
- ✅ Battlefield punch pushes away from the attacker (±14° jitter) instead of a random direction.
- ✅ Hit-stop: heavy 55 ms, kill 70 ms; the finishing blow (boss or last enemy) holds 120 ms with the strongest punch.
- ✅ Enemies breathe on their feet in the rest pose (code only, own period and phase each).
- ✅ Not enough energy: the energy orb shakes and blinks red, the refused card blinks red, error sound.
- ✅ Turn banner: "你的回合" (cream) / "敌方回合" (rust) sweeps across the battlefield, never blocks input.
- Test: `tests/battle_feel_test.gd`.

### ⬜ Phase 16 — Corporate sci-fi re-theme (designed 2026-11-26)
Design: `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`.
- 🟡 Demo (look and wording only), plan `docs/superpowers/plans/2026-11-26-ship-base-ui.md`:
  - ✅ Ship base UI (2026-11-26): ship top bar with five room tabs (`ui/base/ship_top_bar.gd`),
    first-person bridge with job board, bounty notes, depart hotspot and console screens
    (`ui/base/bridge_room.gd`), rooms hosting the clinic / market / forge / stash screens with a
    horizontal slide, shared repair panel for locked rooms (`ui/base/room_repair_panel.gd`), planet
    select with Rust Town, contract level 0–5 and the seed (`ui/base/planet_select.gd`).
    Placeholder room paintings come from `tools/svg_icons/ship_rooms.py`.
  - ⬜ Codex room paintings and planets (handoff section K).
  - ⬜ Title screen on the bridge background; company wording for the rules panel and result screens.
- ⬜ Full game: planets 2–5, company tax, defection after planet 3, pursuit fights, Earth HQ true ending, new game name and currency.

### ✅ Phase 15 — Building UI rebuild (shipped 2026-07-07)
Function reference: `docs/building-screens-functions.md`.
- ✅ **Lightline component library**: source sheets sliced into a named PNG kit —
  `run_system/assets/images/ui_kit_lightline/` (89 pieces + `manifest.json` with 9-slice
  margins) — consumed via `wasteland_theme.gd` `ll_*` StyleBox hooks (`ll_panel` /
  `ll_titlebar` / `ll_section` / `ll_inset` / `ll_button(_olive)` / `ll_slot`).
- ✅ **Forge window rebuilt to concept**: 4 icon-tabs + vertical **bulk dismantle by rarity**
  (all/common/uncommon/rare with confirm dialog; **set + cursed gear excluded**).
  Every Forge action consumes or mutates the owned base backpack; the Forge never reads the stash.
- ✅ **Job board** (the retired Outpost, 2026-11-28): daily bounty shelf,
  taking is **FREE** (`price` now optional/ignored in `validate_bounty`). The Caps
  permanent upgrades (starting Caps / backpack / reward-reroll tokens / tool slots / safe
  cells) are sold in the ship rooms with no building gate.
- ✅ **Market**: tools T1 / equipment T2 / Caps↔Scrap conversion T3.
- ✅ **Clinic**: reskinned to concept (lightline cards/rows; logic unchanged).

### ✅ Phase 14 — Two-currency economy (shipped 2026-07-07)
- ✅ **Meta currencies**: `MetaProgress` persists only Caps and Scrap.
- ✅ **Two-currency mapping**: building **unlocks and tier-ups cost Scrap**
  (`unlock_building`/`upgrade_building`; `building_cost_currency(id)` always returns
  `"scrap"` for building actions), while the permanent upgrades in the ship rooms cost Caps.
- ✅ **In-run Scrap**: battle drops + `total_run_scrap()` +
  `add_scrap_to_backpack()` bank to `MetaProgress.scrap` on extract/victory (same risk/reward,
  backpack cell kind `"scrap"`).
- ✅ **Market convert** is **Caps↔Scrap bidirectional**.
- ✅ **Contract rewards** use Caps, Scrap, or equipment.
- ✅ **UI**: currency HUD shows only Caps + Scrap; building unlock and upgrade badges both use Scrap.

### ✅ Phase 1 — Core Combat (Complete)
- STS card play loop (draw 5 / play / discard / enemy turn)
- Attack card drag-to-target with arrow
- Skill/ability cards via play zone
- Data-driven effect system (effects[] in JSON)
- Enemy intent system with action patterns
- Player HP / block / energy UI (CharacterHUD)
- Draw pile / discard pile viewer (Q/E shortcuts)
- Status effect system (Short Circuit, Burn, Weak, Vulnerable, Stun, Regen, Thorns, Frail, Intangible, and persistent Bill powers)
- Combat sprites with static rest poses and attack animations

### ✅ Phase 2 — Run System & Demo Content
- The public build uses the authored 12-floor Act 1 demo map.
- Public demo ends at the fixed Rust Titan boss; the three-act/extraction architecture is retained
  only for the later full-game build.
- Bill uses a fixed 9-card starter deck (4 Shoot, 1 Weakening Shot, 4 Defend) and a curated 28-card demo reward pool.
- Normal/elite/boss rewards now include the current card, tool, relic and equipment economy;
  three planned set pieces are surfaced before the boss so the equipment differentiator is playable.

### ✅ Phase 3 — Equipment & Relics (Complete)
- ✅ Equipment system: 5 body-part slots, **rolled affixes** (5-tier common/uncommon/rare/set/cursed = 1/2/3/3/3+curse; `core/meta/affixes.gd`; **each item guarantees 1 attribute affix**), 3 sets with tiered bonuses (3-piece / 5-piece). Gear = **15 generic shells** (`gear_{slot}_{tier}`, art shared by slot×rarity) + **15 set pieces**; set/cursed derived at roll time; cursed drops at Ascension ≥ 3 or via the forge. _(2026-07-02: replaced the 8 bespoke misc items.)_
- ✅ The 20-cell Extraction Backpack stores Gold, Scrap, equipment, and tools; safe cells govern what survives a failed run.
- ✅ Equipment drops are Luck-scaled (normal = common, elite = uncommon, boss = guaranteed rare); the treasure node is a 3-choose-1 relic pick.
- ✅ Relic system: passive run effects, JSON-driven (RelicEffectSystem)
- ✅ Shop scene (merchant node): 6 cards + 3 tools + 3 relics + remove-card service (75g) — equipment is no longer sold
- ✅ Rest site: choice between Heal 25% HP and Upgrade a Card (opens `card_upgrade_modal.gd`)
- ✅ Card upgrade system: in-run per-card upgrades resolved by `card_upgrade.gd` (deck entries carry an `upgraded` flag, applied at battle start). **Hybrid model**: a card either carries a bespoke `upgrade` block (overrides any of cost/title/description/effects; effects = full replacement) or falls back to a generic numeric formula (`deal_damage` +2, `gain_block` +3, attribute/energy gains +1, `apply_status` stacks +1, `draw_cards` +1); **curses are never upgradeable**. Growth axes: rest campfire = heal-or-upgrade-a-card; elites give a card + Luck-scaled equipment; bosses give guaranteed rare rewards.
- ✅ Character info panel (map screen): HP / Gold / Floor + equipment slots + inventory + active sets + relics + stats — one consolidated view

### ✅ Phase 4 — Base Building & Meta-Progression
- ✅ Caps and Scrap persist through `MetaProgress` in the active save slot.
- ✅ Three tiered buildings provide Forge, Clinic and Market services; the job board and the room upgrades need no building.
- ✅ Building unlocks and tier-ups spend Scrap; Clinic and Market services and the room permanent upgrades spend Caps.
- ✅ Death routes to home base and preserves only safe-cell contents from the run backpack.
- ✅ Hero JSON schema + dynamic loader: content/characters/*.json (cowboy_bill); `ui/battle/player_view.gd` reads sprite/tint/stats from RunManager.current_hero_data
- ✅ Hero selection and loadout management live in the CharacterWindow.
- ✅ Run history panel: home base shows the latest run outcomes.
- ✅ Ascension difficulty: 5 levels, each adds a negative modifier (enemy HP+10%, player -5 max HP, -1 first-turn energy, +10% shop prices, elite-heavy maps)

### 🟡 Phase 5 — Content Expansion (in progress)
- ✅ Cowboy Bill kit: Shoot/Defend basics plus Short Circuit, global Overload, Loaded, reload, and critical-hit packages. The demo ships Bill only.
- ✅ 45 player card JSON files (including 5 curses and 2 starter basics); Bill's demo rewards use the focused 28-card pool in `content/card_pools/cowboy_demo_rewards.json` (the demo run configuration's `reward_pools`).
- ✅ 20 enemy JSON definitions, including 3 bosses and 3 summon-only minions; art follows `docs/enemy-art-direction.md`.
- ✅ 3 boss encounters (one per act) with multi-phase patterns + bespoke mechanics (enrage / summon / AoE)
- ⬜ More heroes, more enemies, deeper boss gimmicks

### ✅ Phase 6 — Three-Act Maps · Extraction Economy · Active Attributes (shipped 2026-05–06)
- ✅ **3-act map**: each act is its own ~12-floor map ending in a boss (`current_act` / `advance_act()`), with per-act enemy stat + pool scaling
- ✅ **Extraction Backpack Economy**: 20-cell backpack (Gold/Scrap/equipment/tools share cells), safe cells survive death, permanent base stash + next-run loadout, extract-vs-push choice after each non-final act boss
- ✅ **Active attributes**: Luck → crit (`crit_clip`) + post-battle gold + loot rarity; Charm → shop discount + event gating
- ✅ **Boss bespoke mechanics**: HP-threshold `phases` + `summon` / `buff_self` enemy actions
- ✅ **Random events**: the "?" map node opens a full event scene with 2–3 attribute-gated options; 12 event JSON definitions.
- ✅ Act-aware UI (map top bar / vitals / run history show the act) + i18n (zh) for events

### ✅ Phase 7 — In-Run Leveling · Reward Restructure
- ✅ **In-run XP / level**: kill enemies → XP; each level-up grants a **pick-1-of-3 random attribute (+1)**. (Intelligence no longer scales XP — **Charm** lowers the per-level XP wall instead, −4%/pt.) `RunManager.xp / level / gain_xp / xp_to_next / pending_attr_points`.
- ✅ **Starting attributes = 0** (heroes grow via level-ups / gear).
- ✅ **Rewards by node type**: normal = gold + 3-choose-1 card draft + Luck-scaled tool + Luck-scaled common equipment; elite = card + Luck-scaled uncommon equipment; boss = guaranteed rare equipment.
- ✅ Current cards use original Cowboy Bill mechanics and visuals; the generated catalog is the content reference.

### ✅ Phase 8 — Tools · Equipment Economy · A0 Balance
- ✅ **Tool system** (StS2-style one-time consumables): `content/tools/*.json` (11: 8 original + 3 discover tools added 2026-06-30), a top-bar **tool shelf** (`run_top_bar.gd`), confirmation before use, and explicit arrow/click target selection for enemy tools. Cancellation never consumes the item; effects run through the shared effect registry as fixed tool values, scaled ×(1+0.08·INT). _Tool slots reworked in Phase 9 → **1 base slot**, tools held in the backpack + equipped from the character panel; see below._
- ✅ **Attribute rework**: the Charm enemy-**flee** mechanic was **deleted**; INT off XP → boosts tools and player-applied statuses, especially Short Circuit; Charm lowers the per-level XP wall.
- ✅ **Drop / shop restructure**: shop sells tools (not equipment); Luck-scaled tool + equipment drops (see Rewards by node type).
- ✅ **Loading**: content loads once into ModelDb (`core/content/model_db.gd`); `cached_card_factory.gd` builds cards from it instead of re-parsing JSON per battle.
- ✅ **Building detail pages** redesigned for four buildings. The current UI integrates identity/actions into the top bar and opens a shared compact `building_upgrade_popover.gd`; Forge retains its distinct workbench header.
- ✅ **A0 balance pass**: deflated the over-statted 1-cost cards, raised enemy aggression (block→attack), retuned the Act-1 boss `rust_titan` into a 2-3-try skill gate (geared+leveled clears comfortably).

### ✅ Phase 9 — Base/shop/forge UI + tool system
- ✅ **Building overview**: icon-only entries open each building; the top-bar upgrade icon opens
  the shared upgrade popover, and locked services remain hidden.
- ✅ **Building detail pages are fullscreen** (the shared shell fills the viewport minus a frame
  margin), so big grids fit. The stash window shows the full **25-slot** storage grid.
- ✅ **Market (黑市)**: tools and equipment use rarity-framed shelf tiles; T3 provides
  Caps↔Scrap conversion.
- ✅ **Forge (铁匠铺) bench**: the backpack-only workbench includes a vertical
  bulk-dismantle list. Drag gear from CharacterWindow,
  then Dismantle/Reforge/Curse it in place; Craft adds the result to the base backpack.
- ✅ **Tools**: `tool_slots()` has **1 base slot** plus the workshop's Tool Rack and relic bonuses. Tools are
  **held in the backpack** (`{"kind":"tool"}` cells) and **equipped** into a slot from the
  character panel (`ui/windows/character_window.gd`: 工具槽 row + click-to-equip). New relic **Tool Belt**
  (`tool_belt`, +1 tool slot — `tool_slots` passive relic effect).

### ✅ Phase 10 — Curse cards
- ✅ New **`curse`** card type (+ rarity): **unplayable** (returns to hand on play) with an
  optional `end_turn_in_hand` penalty. 5 curses: 辐射尘 (pure), 漏财 (−5 gold), 铁锈 (−2 HP),
  怯懦 (Weak), 恐慌 (Frail). They are excluded from every normal card pool and use a dedicated
  no-cost dark-purple shell plus production illustrations.
- ✅ **3 sources** (source = permanence): **enemy** `add_curse` action → shuffles a curse into
  the combat **draw pile** (temporary); **event** `add_curse` → permanent run-deck curse
  (clearable at the shop's 75g removal); **card** `add_card_to_hand` (temp) / `add_curse_to_deck`
  (perm). New effects `lose_gold` + `add_curse_to_deck`. New enemy **`hex_drone` 咒术机蛭** +
  the **`cursed_safe` 嗡鸣保险箱** event. All MCP-verified.
- ✅ **Curse-injection events**: the 怯懦/恐慌/漏财 curses
  each have a themed "greed-trap" event — `torn_coin_pouch` (+100 gold + 漏财), `deserter_charm`
  (heal to full + 怯懦), `adrenaline_shot` (+1 Strength permanent + 恐慌). All three curse cards
  are now obtainable in a run; curses are clearable at the shop's card-removal service.

### ✅ Phase 11 — Discover mechanic
- ✅ New **`discover` effect** + `DiscoverModal` (`ui/battle/discover_modal.gd`, a brand-new
  full-screen 3-choose-1 popup) + `core/run/card_pools.gd` (filters candidates by card type or by a
  theme tag like `short_circuit`). The picked card enters the **current hand for this combat only**;
  optional `free` makes it cost 0 this combat (a `cost_override` card meta).
- ✅ **3 discover tools** (`blood_kit`, displayed as Circuit Kit, uses the `short_circuit` pool / `munitions_crate` attack / `field_kit` skill)
  trigger discover; they route through the same effect registry as any card.
  Discover is tool-only.

### ✅ Phase 12 — Market tiers + card draft pool
- ✅ Every non-curse,
  non-basic (`strike`/`defend`) card is now draftable by default — `get_unlocked_card_pool()`
  reads the current character's card pool (`content/card_pools/`) instead of an unlock list in
  the full-game path. The public Bill demo uses a curated 28-card reward pool so its combat
  identity is not diluted (hero-exclusive cards still gate through the hero's `exclusive_cards`).
- ✅ **Market (黑市)**: T1 **tool shop**, T2 **equipment shop**, T3
  **Caps↔Scrap conversion**. `BUILDING_DEFS["market"].functions` is
  `{tool_shop:1, equip_shop:2, resource_convert:3}`.

### ✅ Phase 13 — Bounty system + card gallery
- ✅ **Bounty contracts** (see "Bounty System" section): 10 JSON contracts in
  `content/bounties/` + `validate_bounty` schema; daily date-seeded free job-board

  shelf; max-3 bounty board on the home base; 6 in-run bounty events (attack plays, gold
  into backpack, kills, elites/boss, extraction, campfire upgrades); instant settle with
  Caps, Scrap, or equipment rewards.
- ✅ **Card gallery**: Gallery nav button at base opens the codex — all player cards,
  used = unlocked (`MetaProgress.cards_seen`, marked on first play), locked cards show the
  card back, collected counter.

### ✅ Demo polish
- ✅ **Audio overhaul**: procedural BGM regenerated ~50–60s with seamless loop points + new `shop`/`event` slots; all SFX replaced with **Kenney CC0** samples. Licensing in `assets/audio/{music,sfx}/README.md`. _(The licensed menu track was later removed — the title screen is now silent; see `main_menu._ready()`.)_
- ✅ **Economy**: 99-gold start + per-kill gold drops (toughness-scaled, elites ×2) + shop price retune — the merchant is usable within the one-act demo.
- ✅ **Wishlist CTA**: result screens expose an `OS.shell_open` button only when `application/config/store_url` is a real Steam `/app/…` URL. Development builds no longer send players to the generic Steam homepage.
- ✅ **Onboarding**: rules teach Tools / Relics / Equipment sets / Crit / Base and fully define Luck & Charm; the first-battle sequence is persisted only after its final page is completed.
- ✅ **Combat juice**: damage-scaled screen shake + per-hit sprite feedback (removed the ≥10 gate) + enemy-death thud + energy-orb pop.
- ✅ **Content**: 3 elites (was 1; now picks one at random per node) — `chrome_warden` + `siege_breaker` reuse existing sprites with distinct movesets; Bill-pool card `lucky_streak` (crit-rate source); event-node frequency bumped. `wildfire` was removed, but Burn remains an enemy/status mechanic.
- ✅ **Settings/QoL**: Battle Speed toggle (1×/1.5×/2×); one-shot legacy-save migration (`user://meta.json` → slot 1).
- ✅ **Hit feel and pacing (2026-11-22)**:
  - Bill's timed 7-frame attack with a recoil shove and a muzzle flash that follows the barrel;
  - idle breathing;
  - enemy damage on the hit frame;
  - mailbox vsync with the frame rate capped at the screen refresh (this fixed the stutter);
  - discarded cards no longer jump between piles during a reshuffle.
- ✅ **UI readability pass (2026-11-24)**:
  - ink text tokens on every cream panel;
  - one cream secondary-button family beside the rust primary one;
  - the small UI icons (top bar, menu, intents, currency, glyphs; map nodes keep their hand-drawn art) redrawn as SVG source in `tools/svg_icons/` (see `docs/conventions/ui-code.md`).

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
