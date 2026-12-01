# Laser gun and Charge: Bill's ammo kit becomes a charge kit (2026-11-29)

## Why

The owner made the player side high-tech (cards and hero are company tech). Bill's revolver
becomes a pure laser pistol, and a laser does not reload: it charges. The owner chose to rework
the mechanic, not only rename it, and to merge it with the existing Short Circuit / Overload
system, plus a starting relic for the Short Circuit route.

## Goals

- One electric flow: charge the gun, fire the charge into an enemy, Overload to detonate it.
- Two clear starting routes for Bill: crit (Crit Lens) or Short Circuit (Capacitor Coil).
- Existing crit cards keep working with a one-word change (Loaded becomes Charge).

Non-goals: rebalancing other cards; new card art in this step (it follows the card pilots).
Anti-goal: two separate "charge" ideas that read alike (gun charge vs. Short Circuit "stored
charge") without a link between them.

## Approaches

- **A. Charge is Short Circuit, only on enemies.** One status, simplest. Loses the feel of
  charging the gun, and the crit route loses its Loaded payoff, so both routes collapse into one.
- **B. Charge the gun, fire the charge into an enemy (chosen by the owner).** Loaded becomes
  Charge on Bill; the next damaging attack spends it as bonus damage and as Short Circuit on the
  target; Overload detonates. Two statuses, one flow; crit and Short Circuit routes both use it.

## The design (B)

**Charge** (replaces Loaded; buff, no decay): the next attack that deals damage deals extra
damage equal to Charge and applies that much Short Circuit to each enemy it damaged, then all
Charge is removed.

| Old | New | Rule |
|---|---|---|
| Loaded 上膛 | Charge 充能 | as above |
| Reload 装弹 | Quick Charge 快充 | Gain 2 Charge. Draw 1 card. Exhaust. (The attack-count refresh goes with the attack limit.) |
| Load Up 备弹 | Spare Cells 备用电池 | Put 2 Quick Charge into your hand. |
| Covering Reload 换弹掩护 | Covering Charge 充能掩护 | Whenever you play Quick Charge, gain 3 Block. |
| Short-Circuit Round 短路弹 | Short-Circuit Beam 短路光束 | unchanged rule |
| Hot Streak 火力连胜, All In 孤注一掷 | same names | "gain Loaded" becomes "gain Charge" |
| Crit Clip 暴击弹夹 (+ Volatile, Deadeye) | Crit Lens 暴击透镜 (+ Overheated 过热, Deadeye 神射) | unchanged rules |
| Ricochet Loader 跳弹供弹器 | Refraction Lens 折射透镜 | Whenever you Crit, add a Quick Charge to your hand. |
| Double-Fire Clip 双发弹夹 (+ Burst) | retired | removed from the start pair and the pool |
| Scavenger / Ranger / Officer's Charged Revolver | 拾荒者 / 游骑兵 / 军官蓄能激光枪 | unchanged stats |

**Capacitor Coil 电容线圈** (new starting relic, replaces Double-Fire Clip in the start pair):
when you Overload, each enemy keeps half of its Short Circuit (rounded down) instead of losing it
all, so stacks build across turns.

Later-act upgrades, offered like the Crit Lens ones:

- **Surge Coil 浪涌线圈:** as Capacitor Coil, and your first Overload each turn deals ×1.5.
- **Static Coil 静电线圈:** as Capacitor Coil, and at the start of each combat apply 4 Short
  Circuit to ALL enemies.

Act-start offers: holding Crit Lens offers Overheated, Deadeye or Capacitor Coil; holding
Capacitor Coil offers Surge, Static or Crit Lens.

## Calls left to the builder (marked as Claude's calls)

- Keep internal ids (`loaded`, `reload`, `load_up`, `crit_clip`, …) and change names, text and
  behaviour, so saves and tests keep their references; new ids only for the three coils.
- The per-turn attack-limit code may stay unused once Double-Fire Clip leaves.
- Numbers (2 Charge, half kept, ×1.5, 4 stacks) are first guesses for playtesting.
- Art (laser pistol, laser bolt, new relic and status icons, gun gear) is a Codex job:
  `docs/handoffs/2026-11-29-codex-laser-charge-art-prompt.md`.
