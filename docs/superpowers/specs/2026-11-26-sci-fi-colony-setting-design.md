# Sci-fi colony setting and ship base — design

Date: 2026-11-26. Owner decisions from the brainstorming session of 2026-11-25/26.
Status: approved direction. The ship base UI of "Demo scope" is built (2026-11-26, plan
`docs/superpowers/plans/2026-11-26-ship-base-ui.md`) with placeholder paintings; the title
screen and the company wording are next. Everything under "Full game (later)" is recorded
here and not built yet.

## Why

The western-wasteland frame made the game feel too close to Slay the Spire. The owner
moves the whole game into an absurd corporate sci-fi setting. Act 1 keeps its western
wasteland look, but only as the first planet. The demo's first goal is that players find
the **gameplay** memorable; the story unfolds slowly and only has to feel coherent and
funny in the demo.

## The setting

- **The player** is a disposable worker of a colonial corporation. When a job fails (the
  hero dies), the company copies the worker's memory into a new body and sends them out
  again. This is the in-world reason for the roguelite death loop; meta progression is
  the worker's company file and account.
- **Cowboy Bill** was the robot star of the company's westerns. When his films stopped
  drawing audiences, the company sent him to fight on the frontier. Rust Town is his
  first assignment in the demo. The hat and red scarf are clothes he wore on camera.
  His years playing a laconic gunslinger still show in the way he holds a pose.
  Future playable employees have their own histories.
- **Tone:** adult absurd sci-fi in the spirit of an adult animated sci-fi comedy. The jokes
  land on the company (cold memos, absurd staff rules, cheap mass-produced gear). Never
  copy any franchise's characters, places, logos or designs.

### One run = one planet

The player picks a planet and lands. A run is that planet's map up to its boss. Planets
are the difficulty ladder and unlock in order.

| # | Planet | Look | Story role |
|---|---|---|---|
| 1 | Rust Town (锈土镇) | Western wasteland — the current Act 1 | First job |
| 2 | Deep-Sea Cannery (深海罐头厂) | Underwater automated factory | Second job |
| 3 | Script Planet (剧本星球) | A mad AI left by a former company makes every robot act out film scripts on repeat; you free them | The worker learns the truth about the company |
| 4 | TBD | TBD | Open defiance |
| 5 | TBD | TBD | Open defiance |
| — | Earth HQ | Company headquarters | True ending |

Planet 3 enemies can be "actors" (villain actors, stunt doubles, extras, prop
robots) with the director AI as boss; intents could read like a shot list.

### Company tax and defection (full game, later)

- Planets 1–3: every extraction and every purchase pays company tax (a cut of banked caps
  and a tax share inside ship prices).
- After clearing planet 3 the worker learns the truth and may **defect**. The offer comes
  back after every later planet clear, so a player who declined once is not locked out.
- **Defecting:** no more tax, but a difficulty jump on planets 4–5: pursuit fights
  (company "asset recovery" squads added to some fights), new events, and some ship
  systems offline until repaired (re-printing bodies was a company service; after
  defecting the ship needs its own bootleg body printer).
- **Staying loyal:** planets 4–5 are still playable with tax, ending in a normal ending
  (for example, promoted to the middle manager who re-prints the next worker). Planets 4–5
  are built once; defection is an extra layer on top of them, not a second version.
- **True ending:** defected and cleared planet 5 → attack Earth HQ.

## Demo scope (approach A: new look and wording, no new rules)

Approaches considered:

- **A (picked):** change look and wording only. Battle, rewards and economy rules stay;
  tax, defection, pursuit and new planets are not built.
- B: A plus company tax. Rejected for the demo: without defection, tax is a pure penalty
  and works against "the gameplay is fun".
- C: build the full planet-difficulty structure now with placeholder planets. Rejected:
  empty shells the demo player never sees.

What the demo changes:

1. **Names stay for now.** The game keeps the title "瓶盖猎人" and the Caps currency until
   the owner picks a new name; currency and title change together.
2. **Title screen:** the layout stays (2026-11-28: the menu entries became ship console
   keys, see `docs/conventions/ui-code.md`); the background becomes the ship's
   bridge (a distant or idle view of the same bridge as the base).
3. **Base = the ship, five rooms.** A room-tab navigation in the base top bar, in this
   order: `Medical bay · Company shop · [Bridge] · Workshop · Storage`.
   - Switching rooms slides the view left or right according to that order (claude's call).
   - No doors are drawn and rooms are not walked through; the tabs are the only way to move.
   - Building mapping: Clinic → Medical bay, Market → Company shop, Forge → Workshop,
     the stash window → Storage room, Outpost → the job board on the bridge. The Outpost
     building was retired on 2026-11-28; see "Outpost retired" below.
   - A locked room's tab shows a padlock. It can still be clicked: the room is dark and
     broken, and the only panel is "repair this room (costs Scrap)". Repairing is the old
     building unlock.
4. **Bridge (the base's home room):** first-person view, no hero on screen. A big window
   with the planet in the center; under it a console with one big "depart" button and
   two small keys (staff file = character, database = card gallery; owner, 2026-11-27:
   no lever); the job board (bounties) on a side wall.
5. **Base UI:** top bar = currencies left, room tabs center, settings right. Character and
   card gallery are the two console keys (2026-11-27; they were square buttons bottom-right). Difficulty and seed leave the
   base.
6. **Depart → planet select.** A star map with five planets: Rust Town open, the other
   four locked silhouettes. Rust Town carries a **contract level 0–5** that keeps today's
   five ascension rules, and the seed field. When real planets 2–5 exist, these rules
   move onto them.
7. **Not in the demo:** tax, defection, pursuit, planets 2–5, Earth HQ, the new name.

## Art direction for the ship

- The ship is a **clean, mass-produced company standard model**: smooth rounded
  light-grey and off-white panels, soft teal glow strips, glowing screens and status
  lights, a small hologram. Cheap like plastic office furniture, never dirty or broken.
- No patches, tape, rust, dents, exposed pipes or junk props on the ship. The wasteland
  treatment (dents, seams, patches) stays on planet 1 only.
- Few objects with clear empty wall space; one company logo plaque per room at most.
- Company colors mint green and yellow, used on logo plaques, trims and UI only; the
  planet outside is the strongest color on the bridge.
- Line, color and detail level still follow the 20-enemy roster (AGENTS.md owner decision
  of 2026-11-14).
- Concept reference: Codex bridge concept v3 (clean sci-fi, owner-approved 2026-11-26) sets
  the bridge layout; the UI zones are in `ui/common/theme/ship_theme.gd` and handoff section K.

## Settled after the builder check (claude's calls, owner to confirm)

- **A room is its building screen.** Each room's painting is the background of the
  existing building screen; the screen's panels sit over the middle of the room as today.
  The workshop keeps the forge workbench and its drag-from-character-window flow; the
  storage room hosts the stash grid. The old per-building backdrops (`forge_bg.png` etc.)
  are replaced by the room paintings.
- **Repair = unlock, upgrades unchanged.** One shared "repair this room" panel replaces the
  per-screen unlock rows; tier upgrades stay where they are inside each room. Storage is
  never locked.
- **Outpost retired (owner, 2026-11-28).** It had no room of its own, so it is gone as a
  building. The bridge job board is always open and shows only the daily bounty shelf.
  Its upgrades moved into the rooms they belong to, bought with Caps and gated by no
  building tier: Storage sells reinforced safe cells and the expanded backpack, the
  bridge's lower wall screen is the command terminal for starting Caps, the company shop
  sells reward reroll tokens and the workshop sells the tool rack. Saves at schema v3 or
  older get the Scrap spent on the Outpost back (70 / 170 / 350 by tier,
  `core/save/profile_save.gd` v3→v4); upgrades already bought are kept.

- **Bounty progress lives on the bridge only:** held bounties appear as notes pinned on the
  job board, each with its live progress; the old bottom-left bounty panel goes away.
- **Depart:** the big console button (no lever since 2026-11-27). It opens planet select;
  planet select has its own launch button, Esc returns to the bridge, and the pending hero
  from the character window carries through. Contract level and seed are read there
  instead of from the base.
- **Art and slide:** five separate 1920x1080 room paintings (Codex). The slide is a short
  horizontal pan between two adjacent paintings. Code is built against the final layout
  with placeholder art and swaps in Codex art when it lands; nothing waits on art.
- **Wording scope:** the title screen, base and room names, the rules panel, and the
  death/victory result text move to the company framing. The run itself (map, events,
  shop, cards, enemies) keeps its wording: it happens on planet 1, which is still the
  wasteland.

## Left to the builder

- Exact slide timing and easing between rooms.
- Room-tab icons (SVG pipeline, `tools/svg_icons/gen.py`).
- Whether the title screen reuses the bridge art with a camera crop or gets its own paint.
- Data shape for planets (a planet list with unlock state and contract level) as long as
  demo rules stay unchanged.
