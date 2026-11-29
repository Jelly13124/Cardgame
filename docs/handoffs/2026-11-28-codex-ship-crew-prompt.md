# Ship crew redraw for Codex (2026-11-28)

Paste everything below the line into Codex. It is self-contained; section N of
`docs/handoffs/2026-11-14-codex-ui-art-handoff.md` records the same job.

---

You are redrawing the three crew characters of the company ship in this Godot card game.
Work through the list in order without stopping to ask. If an item still fails after three
tries, keep the best attempt, note it in the report and go on.

## Read first

1. `AGENTS.md` (visual direction, UI gate).
2. `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`, section "Art
   direction for the ship".
3. `docs/handoffs/2026-11-14-codex-ui-art-handoff.md`, "Style bible" and section K.

## Why

The base is now the company ship: clean, mass-produced corporate sci-fi. Its crew are still
drawn as wasteland scavengers with patched aprons, rusty limbs, leather and rags. Redraw
each one as a company employee.

**Keep the character, change the costume and props.** Keep the species, body shape, face,
pose and role so a player recognises them at a glance. Only what they wear and hold moves
from wasteland junk to company issue.

AGENTS.md asks for dents, seams and patches on planet art. These three are ship crew, not
planet art, so that rule does not apply to them: **no patches, stitches, tears, rust,
dents, tape, leather, rags or junk pouches.**

## Hard rules

- **Art only.** Write the three PNGs, the contact sheet and the report. Do not edit `.gd`,
  `.tscn`, `.tres`, `.json`, `.import` files or any other file or doc.
- **Git:** do not commit, push, switch branches, stash, reset or clean. Reading old files
  with `git show HEAD:<path>` is fine.
- Exact path, pixel size and format as listed. Files 1 and 2 overwrite in place; file 3 is
  new. Never delete or rename any other file.
- **No text** anywhere: no letters, numbers, logos or signs. ID badges are blank.
- **Original art.** Never copy a franchise character, costume or design.
- Do not touch Cowboy Bill, the planet-side shopkeeper
  `run_system/assets/images/shop/shopkeeper.png`, the room paintings or any other image.

## The look

The crew combine the **character treatment of the enemy roster** with the **materials of
the ship**.

**Character treatment.** Match the roster frames
`battle_scene/assets/images/enemies/rust_brute/attack/rust_brute_attack_0.png` and
`battle_scene/assets/images/enemies/trash_robot/attack/trash_robot_attack_0.png`:

- one confident, slightly irregular outline in warm near-black `#1a100a`, about 2% of the
  figure's height; inner lines half that weight, and few;
- rubbery cartoon anatomy and an expressive comedy face, in a Rick-and-Morty-style adult
  TV-cartoon language without copying any design;
- two flat tones per material (a base plus one hard-edged shadow), light from the top left;
- no gradients, gloss, texture, hatching or speckle, and at most about five details per
  figure.

**Materials (company issue).** Cheap and mass-produced like office furniture, never dirty or
broken:

- clean light-grey and off-white rounded plastic: `#dfe5e3`, `#c9d2cf`;
- company mint `#8fd9a8` for uniforms;
- yellow `#f2cf45` for one trim: a collar, cuff or brim;
- teal `#5fe3d6` only for small glows: a lens, a screen line, a status light.

**Shared details.**

- Every crew member wears the same small blank company ID badge on the chest: a plain
  light-grey rectangle with a mint stripe, no text.
- The joke is the company: forced customer-service cheer or deadpan overtime fatigue. Give
  each character one clear expression.
- Transparent background with clean edges, with no halo or fringe over black or white. No
  floor, no scenery, and no shadow except an optional flat oval under the feet.

## Work list

Attach to every generation:

- the file's current version, to keep the character on model;
- the two roster frames named above;
- the ship room the character stands in.

| # | File | Size | Room to attach |
|---|---|---|---|
| 1 | `run_system/assets/images/ui/clinic/npc_cyber_doctor.png` (overwrite) | 1024×1536 RGBA | `run_system/assets/images/ship/rooms/medical.png` |
| 2 | `run_system/assets/images/ui/forge/forge_blacksmith_workbench.png` (overwrite) | 1004×1566 RGBA | `run_system/assets/images/ship/rooms/workshop.png` |
| 3 | `run_system/assets/images/ui/market/npc_shop_clerk.png` (new) | 1024×1536 RGBA | `run_system/assets/images/ship/rooms/shop.png` |

### 1. Medical bot (medical bay)

**Keep:**

- the tall thin robot;
- the single big round camera-eye head with a cyan lens and a small antenna;
- the raised claw arm;
- the tablet with a heartbeat line in one hand;
- the free hand open toward screen right, where it presents the upgrade panel;
- the three-quarter view facing right.

**Change:**

- Head and limbs become smooth off-white plastic shells with clean round joints. No olive
  metal, scratches or the scratch mark on the head.
- The patched teal apron becomes a mint scrub tunic with a yellow collar and a plain white
  cross on the chest.
- Drop the tool pouch, the pencils and every patch.
- The tablet screen is dark with one teal heartbeat line.
- Expression: an over-eager service smile, shown by a curved lid over the lens.

**Placement:** keep the whole figure inside x 120–900, y 100–1460, with the feet near
y 1440. The game shows this image about 470×710 px at the left of the room.

### 2. Workshop smith (workshop)

**Keep:**

- the stocky green goblin with round teal-lens goggles and two small tusks, in front view;
- the hammer raised in the hand on screen left;
- the other hand steadying the work on the anvil in front of him;
- one orange-yellow spark star where the work glows.

**Change:**

- The leather apron and black shirt become a mint company coverall with a yellow collar.
- The iron bracer goes.
- The cast-iron anvil becomes a company fabricator anvil: the same anvil silhouette, built
  from smooth light-grey plastic panels, with one thin teal glow strip along its top face.
- The hammer gets a light-grey head and a mint grip.
- The goggles keep their round teal lenses on a clean grey strap.
- At most two or three skin spots.
- Expression: deadpan, half-lidded overtime fatigue.

**Placement:** keep the whole figure and the anvil inside x 70–950, y 120–1450. The game
shows this image only about 210×330 px, so the goggles, hammer and anvil must read at that
size. Use big chunky shapes and nothing thin.

### 3. Shop clerk (company shop, new)

This is the old wasteland vendor `run_system/assets/images/ui/market/npc_mutant_vendor.png`
(attach it), reborn as the company shop clerk.

**Keep:**

- the lanky green mutant with one huge round yellow eye, the long droopy nose and one
  snaggle tooth;
- the thin arms;
- the three-quarter view facing right;
- one hand holding a product up, the other open toward screen right, where the shop
  shelves panel sits.

**Change:**

- Rags, red bandana, patches and the belt pouch become a mint company polo with a yellow
  collar over light-grey trousers.
- Add a small mint visor cap with a yellow brim.
- The cork potion becomes a company product: a small off-white rounded canister with one
  teal glow band.
- Expression: a wide, forced customer-service grin with a tired eye.

**Placement:** keep the whole figure inside x 170–850, y 120–1460, with the feet near
y 1440. The game crops the image sides to fit a 456×869 px slot, so put nothing important
outside x 170–850.

## Check every image before moving on

Regenerate, up to three tries, if any check fails:

- Exact path, size and RGBA, with clean transparent edges over both black and white.
- Recognisably the same character as the old file, at a glance.
- No patches, stitches, rust, dents, leather, rags or junk, and no text or logo.
- An outline and two flat tones per material, light from the top left, no gradients,
  gloss or texture. It looks at home next to `rust_brute_attack_0.png`.
- It sits naturally over its room painting: the palette matches the room, and the figure
  does not glow or outshine the UI.

## Deliver

- **Contact sheet** `docs/art/previews/ui-v2-N-crew.png`. One row per character with three
  panels side by side:
  - the old version, from `git show HEAD:<path>` (for the clerk, `npc_mutant_vendor.png`);
  - the new version;
  - the new version composited over the left third of its room painting at in-game scale:
    a figure about 620 px tall for the doctor and the clerk, about 300 px for the smith
    with the anvil.
- **Report** `docs/handoffs/2026-11-28-codex-crew-report.md`: one line per file with done,
  retried or failed, and a short note on anything uncertain.
