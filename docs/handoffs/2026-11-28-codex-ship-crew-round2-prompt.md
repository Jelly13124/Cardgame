# Ship crew round 2 for Codex (2026-11-28)

Paste everything below the line into Codex. It is self-contained; section N of
`docs/handoffs/2026-11-14-codex-ui-art-handoff.md` records the same job. Round 1 was
[2026-11-28-codex-ship-crew-prompt.md](2026-11-28-codex-ship-crew-prompt.md).

---

You are doing a second pass on the company-ship crew art in this Godot card game. Work
through the list in order without stopping to ask. If an item still fails after three
tries, keep the best attempt, note it in the report and go on.

## Read first

1. `AGENTS.md` (visual direction, UI gate).
2. `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`, section "Art
   direction for the ship".
3. Your round 1 report `docs/handoffs/2026-11-28-codex-crew-report.md` and contact sheet
   `docs/art/previews/ui-v2-N-crew.png`.

## Owner feedback on round 1

- **The medical bot is approved.** It reads as clean company sci-fi. Do not touch
  `run_system/assets/images/ui/clinic/npc_cyber_doctor.png`; it is the target look for this
  round.
- **The smith and the clerk still read as wasteland.** Green warty skin, tusks, goggles, a
  hammer and an anvil belong to the frontier, and a new uniform does not hide that.

So this round replaces both of them:

1. The workshop gets **no character at all**. A company 3D printer replaces the smith and
   the anvil.
2. The shop clerk becomes a **sales robot**, a different model from the medical bot.

Nothing of the goblin or the mutant stays: no green skin, warts, tusks, goggles, hammer or
anvil.

The round 1 files are not committed, so `git show HEAD:<path>` returns the older wasteland
art. Whenever this prompt says "round 1 version", it means the file on disk now. Copy both
files into `tmp/crew_round1/` (gitignored) before you overwrite them.

## Hard rules

- **Art only.** Write the two PNGs, the contact sheet and the report. Do not edit `.gd`,
  `.tscn`, `.tres`, `.json`, `.import` files or any other file or doc.
- **Git:** do not commit, push, switch branches, stash, reset or clean.
- Exact path, pixel size and format as listed. Both files overwrite in place. Never delete
  or rename any other file.
- **No text** anywhere: no letters, numbers, logos or signs. The ID badge is blank, and the
  two screens show only the simple shapes described below.
- **Original art.** Never copy a franchise character, robot, machine or design.
- Do not touch the medical bot, Cowboy Bill, the planet-side shopkeeper
  `run_system/assets/images/shop/shopkeeper.png`, the room paintings or any other image.

## The look

Both pieces must sit beside the approved medical bot as one product line from the same
company: the same off-white plastic, the same round joints, the same line weight and the
same amount of detail.

**Line and colour.** Match the roster frames
`battle_scene/assets/images/enemies/rust_brute/attack/rust_brute_attack_0.png` and
`battle_scene/assets/images/enemies/trash_robot/attack/trash_robot_attack_0.png`:

- one confident, slightly irregular outline in warm near-black `#1a100a`, about 2% of the
  object's height; inner lines half that weight, and few;
- two flat tones per material (a base plus one hard-edged shadow), light from the top left;
- no gradients, gloss, texture, hatching or speckle.

**Materials (company issue).** Cheap and mass-produced like office appliances, never dirty
or broken:

- clean light-grey and off-white rounded plastic: `#dfe5e3`, `#c9d2cf`;
- company mint `#8fd9a8` for uniforms and the company band;
- yellow `#f2cf45` for one trim only;
- teal `#5fe3d6` only for small glows: a beam, a screen line, a status light.

**Sci-fi through shape, not detail.** Rounded shells, glass, a glow line and a small screen
carry the sci-fi. No cable bundles, vents, rivets, bolts, panel seams, warning stripes,
patches, rust, dents, tape or junk.

Transparent background with clean edges, with no halo or fringe over black or white. No
floor, no scenery, and no shadow except an optional flat oval under the base.

## Work list

Attach to every generation:

- the approved medical bot `run_system/assets/images/ui/clinic/npc_cyber_doctor.png`, the
  target look;
- the two roster frames named above;
- the ship room the piece stands in.

| # | File | Size | Room to attach |
|---|---|---|---|
| 1 | `run_system/assets/images/ui/forge/forge_blacksmith_workbench.png` (overwrite; keep the name, the game reads this path) | 1004×1566 RGBA | `run_system/assets/images/ship/rooms/workshop.png` |
| 2 | `run_system/assets/images/ui/market/npc_shop_clerk.png` (overwrite) | 1024×1536 RGBA | `run_system/assets/images/ship/rooms/shop.png` |

### 1. Company 3D printer (workshop)

The workshop dismantles, crafts and reforges gear. Its picture is now the machine that
prints the gear: a spotless company appliance with no face, no eyes and no arms.

**Shape.** One upright, rounded off-white cabinet about as tall as a person, like a fridge-sized
appliance, standing on a short plinth. Front view or a slight three-quarter view. Portrait
silhouette.

**Front.**

- A large rounded glass window shows the print chamber. Draw the glass as one flat tint
  with a single diagonal highlight band, like the glass cabinet in `shop.png`. The chamber
  behind it is flat dark grey `#3f4a47`, so what is inside reads.
- Inside the chamber:
  - a print head on a horizontal rail near the top, its nozzle pointing down;
  - one teal beam from the nozzle down to the work;
  - a round build plate at the bottom.
- The work on the plate is a half-printed helmet. Its lower half is finished in light grey,
  and the beam is drawing its top edge. Two or three flat teal layer lines may mark the
  unfinished edge.
- Above the window, one small dark status screen with a teal progress bar about two thirds
  full. No numbers.
- One yellow trim: a vertical door handle along the window's right edge.
- One mint band around the plinth, the company colour.

**Readable small.** The game shows this image at only about 210×330 px inside the forge
window. The cabinet outline, the window, the beam and the half-printed helmet must all
read at that size:

- use big chunky shapes;
- draw the beam at least 20 px wide at full size;
- leave out anything smaller than that.

**Placement.** Keep the whole machine inside x 70–950, y 120–1450, standing at about
y 1440. Fill most of that box: the cabinet is at least 700 px wide and 1200 px tall.

### 2. Sales robot (company shop)

This is a new character, not the old mutant. It keeps round 1's product canister and pose.

**Body.** It must differ from the medical bot at a glance. The medical bot is tall and
spindly on two thin legs, with a camera-eye head. The sales robot is short, round and
chunky:

- a rounded-rectangle head that is a screen: an off-white plastic frame around a dark
  screen face;
- a round barrel torso of off-white plastic;
- two short, bendy arms with round joints and simple three-finger hands;
- no legs: it rolls on one fat ball wheel under the torso.

**Face.** Draw the face in teal lines on the dark screen: two small eyes and one huge,
fixed customer-service grin. The joke is that the grin is rehearsed and a little too wide
for the screen, almost touching both edges. No other marks on the screen.

**Uniform.** The robot still wears the company uniform, which is the joke:

- a mint polo shirt pulled over the barrel torso, with a yellow collar;
- the same blank ID badge as the medical bot on the chest: a light-grey rectangle with a
  mint stripe;
- a small mint visor cap with a yellow brim perched on top of the screen head.

**Pose.** Three-quarter view facing right:

- The hand on screen left holds up the company product, the same small off-white rounded
  canister with one teal band as in round 1.
- The other hand opens palm-up toward screen right, where the shop shelves panel sits.
- Keep the elbows close to the body and the silhouette narrow.

**Placement.** Keep the whole figure inside x 170–850, y 120–1460, with the wheel touching
about y 1440. The game crops the image sides to fit a 456×760 px slot (a small upgrade
row sits under it), so put nothing important outside x 170–850. The robot is short and round in its proportions, but it
still fills the canvas height: the top of the visor sits no lower than y 300.

## Check every image before moving on

Regenerate, up to three tries, if any check fails:

- Exact path, size and RGBA, with clean transparent edges over both black and white.
- Nothing of the goblin or the mutant is left: no green skin, warts, tusks, goggles, hammer
  or anvil.
- No text, numbers or logos. No cables, vents, rivets, seams, patches, rust or dents.
- An outline and two flat tones per material, light from the top left, with no gradients,
  gloss or texture.
- Placed beside the approved medical bot, it looks like the same company made it: the same
  plastic, the same line weight and the same amount of detail.
- The printer, shrunk to 210×330 px, still shows its window, beam and helmet.
- The sales robot's silhouette is clearly different from the medical bot's.
- It sits naturally over its room painting: the palette matches the room, and the piece
  does not glow or outshine the UI.

## Deliver

- **Contact sheet** `docs/art/previews/ui-v2-N2-crew.png`. One row per piece, printer
  first, with three panels side by side:
  - the round 1 version, from `tmp/crew_round1/`;
  - the new version standing beside the approved medical bot, both at the same scale;
  - the new version composited over the left third of its room painting at in-game scale:
    about 300 px tall for the printer and about 620 px for the robot.
- **Report** `docs/handoffs/2026-11-28-codex-crew-round2-report.md`: one line per file with
  done, retried or failed, and a short note on anything uncertain.
