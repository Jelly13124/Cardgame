# Art Direction

The single art contract for 银河殖民局 / Galactic Colonization Bureau: every image,
sprite, card, icon and UI surface. `AGENTS.md` holds the short gate; asset folders,
naming and code rules are in `project-rules.md`.

## 1. The yardstick

**Owner decision (2026-11-14).** Every image in the game, AI-generated or not, follows
the look of the 20-enemy roster redrawn on 2026-11-10 (commit `e8aa358`,
`battle_scene/assets/images/enemies/*/attack/*_attack_0.png`). When a written rule and
the roster disagree, match the roster. A generation job attaches two or three roster
frames as image references instead of relying on text. The clearest frames are
`rust_brute`, `trash_robot`, `wasteland_killer`, `scrap_rat` and `mortar_cart`. The
style bible and redraw list are in `handoffs/2026-11-14-codex-ui-art-handoff.md`.

Old project reference images are never global style sources. Never copy a franchise
character, costume, mask, prop, vehicle, location, logo, crop or exact layout; study
other games for principles only and never attach their art.

## 2. World

- **Company (owner, 2026-11-26).** Absurd corporate sci-fi. The player is a disposable
  colony-company worker re-printed into new bodies. The base is the company ship and each
  run is one planet. Company, planets and ship:
  [colony setting](superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md).
- **Planet 1, Rust Town (owner, 2026-12-02 and 2026-12-03).** A western nuclear wasteland
  under a star that floods it with radiation; the physics of that radiation is still open.
  Act 1 is wild country with invented mutated wildlife and the Scorched raider gang.
  Act 2 reaches a small wasteland village of humanoid aliens. Its people wear western
  wasteland gear built from salvage (cowboy hats, dusters, bandanas, ponchos, goggles),
  mostly masked. Planet materials: dusty leather, patched cloth, brass, dented
  grey-green metal, rubber hoses, glass lenses, toxic sludge and glowing canisters. Worn
  materials, patches and salvage belong to the planet only.
- **Ship and company tech.** Clean, mass-produced corporate sci-fi: rounded off-white and
  light-grey casings, soft teal glow strips, glowing screens, mint controls, yellow action
  keys, few objects and broad open wall or window. **No patches, rust, tape, exposed pipes
  or junk on the ship.** Company tools, payroll chips, cards and the hero share this clean
  language (owner, 2026-11-29).

## 3. Drawing style

Original flat 2D American-comic sci-fi-western TV-cartoon art in a Rick-and-Morty-style
adult sci-fi language, without copied designs.

- **Line.** Confident, slightly wobbly near-black outlines, heavier outside than inside.
  Every interior line explains a major form; remove the rest.
- **Form.** Rubbery but recognizable anatomy, off-kilter proportions, expressive comedy
  faces, readable one-glance poses on a stable body plan.
- **Fill.** Flat cel colour plus one broad shadow (two or three values at most).
- **Detail.** Controlled medium-low. On planet art, a few purposeful dents, seams,
  patches, crooked joints or cables on worn clothes and salvage, plus expressive eye marks
  and sparse alien background lines. Ship and company art keeps the same line and detail
  level but stays clean.
- **Reject:** painterly or concept-art rendering, realistic lighting, gradients as
  material, texture, hatching, scratches, grunge, dithering, rivet fields, dense panel
  lines, tiny debris, glossy hard-surface mechs, pixel art, clean corporate vector art,
  preschool or children's-book minimalism.
- **Resolution.** Sizes such as 128, 256, 512×320 or 1920×1080 are file contracts, never
  a style.

### Colour

- **Planet palette (owner, 2026-12-03).** Muted, dusty and darker than before:
  low-saturation tan, warm brown, maroon, muted red cloth, grey-green metal, olive, slate
  and bone, with one muted accent per subject (toxic green, cyan plasma or warm orange).
- **Ship palette.** Light grey and off-white (`ship_theme.gd` `PANEL #e8ebe6`), grey-green
  shade and bar tones (`#c9d0cc`, `#a9b8b2`), teal glow, mint and company yellow
  (`#5fe3d6`, `#8fd9a8`, `#f2cf45`).
- **Proportion (owner, 2026-12-02).** By area, about 60% base, 30% mid tone, 10% accent.
  A prompt names the three groups and the ratio instead of asking for "high quality".
  Cards: the type's colour field is the base, the subject the mid tone, the emitter or
  flash the accent.
- **Banned treatments (owner, 2026-12-02):** neon blue-to-purple or cyan-to-magenta
  gradients; glowing outer strokes or glow halos around panels, buttons, cards or icons;
  rainbow, holographic or chrome fills; any multi-stop gradient. Glow strips, power-card
  indigo and plasma are flat bands with at most one lighter edge tone. `#FF00FF` is a
  cleanup background only.
- **Grounding and focus (owner, 2026-12-02).** A creature in battle stands on a runtime
  contact shadow ([contact_shadow.gd](../ui/battle/contact_shadow.gd)): one flat dark
  ellipse about as wide as its stance and a quarter as tall, measured from the rest
  frame's lowest opaque rows. A dying enemy's shadow fades with the body. Sprite frames
  never carry a baked shadow. Backgrounds stay lower in saturation and contrast than the
  characters and controls; the screen's most saturated warm colour belongs to its focus.

## 4. Approved exemplars

New art matches the flatness, line weight, colour handling and low noise of:

- **Enemy roster:** the yardstick in section 1, plus the approved animals Scrap Rat,
  Cinder Gullet and the original white, spotted Riot Hound.
- **Cowboy Bill:** `battle_scene/assets/images/heroes/cowboy_bill/idle/` and `attack/`
  (round-head redraw of 2026-11-22, company redraw of 2026-11-30).
- **Backgrounds:** `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png`
  for Rust Town; the five room paintings in `run_system/assets/images/ship/rooms/` for the
  ship.
- **Cards:** the PNGs under `battle_scene/assets/images/cards/player/`, as a collective
  set for line weight, composition variety and detail level. Compare several and follow
  the recurring majority look; never turn one card into a template.
- **Route map:** the parchment `run_system/assets/images/map/route_parchment.png`
  (handoff section A); `wasteland_route_map_pixel_bg.png` is only its fallback.
- **UI:** `ui/common/theme/bureau_hud.gd`, `ui/base/bridge_room.gd`,
  `ui/base/facility_console.gd` and `ui/common/run_top_bar.gd`.

**Never use as references:** the home buildings, the forge background and the main-menu
saloon background (superseded by ship art, handoff section K). `home_base_empty_bg.png`
is a planet exemplar only, never a ship reference.
`docs/art/cowboy-bill-character-sheet-reference.png` and
`cowboy_bill_identity_offbeat_v2.png` are identity records only.

**External study board.** `art/external-references/rick-morty-s3e2-wasteland/reference-board.png`
and its README support grounded nuclear-wasteland population design, silhouette variety,
line treatment and colour separation for planet 1 enemies. It is copyrighted reference,
never a production exemplar; runtime code and exported assets never depend on it.

## 5. Cowboy Bill

- **Role.** A company robot who once starred in the company's westerns; when his films
  stopped selling, the company reassigned him to frontier combat. He still wears his
  screen costume on a clean company-printed body. Act with the unhurried presence of a
  spaghetti-western lead. See the
  [laser charge spec](superpowers/specs/2026-11-29-laser-charge-design.md).
- **Identity (redrawn 2026-11-30).** Exactly one large orange camera eye; rounded ivory
  shell with dark circular joints; tan hat with a star, red scarf, short teal cape with
  mint trim, gun belt with a gold buckle, brown boots; a clean company laser pistol with a
  forked ivory muzzle and a mint emitter. No patches or rust. Faces right in combat.
- **Model sheet first (owner, 2026-12-02).** Bill's identity is locked by
  `docs/art/cowboy-bill-model-sheet.png` (brief:
  `handoffs/2026-12-02-codex-bill-model-sheet-prompt.md`). Every new Bill asset attaches
  it next to `idle_0`. Until the owner approves the sheet, `idle_0` alone is the reference.
- **Shot.** 24 SpriteCast cels: the pistol rises from his thigh, flashes between the prongs
  on cel 14, recoils at the wrist and returns along the same arc. The upper sleeve cups
  the grey elbow bearing and the cuff overlaps its front edge. Charged shots may hold the
  sighted pose until combat fires. Boots stay planted.
  [Layered atlas](art/cowboy-bill-shot-24.ora) ·
  [SpriteFrames](../battle_scene/assets/images/heroes/cowboy_bill/spritecast/bill.tres)
- **Block and hits.** Gaining Block sweeps a diagonal reflection from brim to boots,
  briefly revealing a translucent blue shield in his current pose. An absorbed hit shows a
  contact spark; HP loss plays the drawn flinch.
  On both sides the HP fill and rail turn blue while Block remains, and the badge at the
  rail's left shows the current Block.

## 6. Enemies

### Population

- **Appeal (owner, 2026-12-03).** Menacing first, funny second. Creatures follow Slay the
  Spire 2: invented species with one strong body shape and one oversized dangerous part,
  never a recognizable Earth animal. People follow Griftlands' outlaws and Borderlands'
  raider psychos: masked raiders, never grubby Earth people. Comedy comes from attitude,
  expression and pose; reject drool, rotten teeth, sagging bodies, old-age jokes, pyjamas
  and housecoats.
- **The Scorched (焦民).** Act 1's masked raider gang. Gas masks, goggles, bandanas and
  welded visors hide radiation-burned faces. Every member wears one faded brick-red rag as
  the gang mark, the way Slay the Spire 2's Ruby Raiders share one material; weapons and
  silhouettes tell them apart. Every Scorched looks crazy at a glance: crouched twitchy
  poses, wild eyes behind the lenses, cackling or screaming, crude war paint, welded
  spikes, gear worn wrong. A bomber's fuse is always visibly lit. Original designs only:
  no Borderlands masks, buzz axes, outfits, logos or colours.
- **Village (act 2).** Green-skinned mutants with ordinary human proportions and faces,
  told apart by age, expression and salvage frontier clothing.
- **Detail split (owner, 2026-12-03).** Animals stay as plain as Scrap Rat. People carry
  the detail of the earlier humanoid roster (Rust Brute, Wasteland Killer, Mortar Cart,
  Trash Robot, Junkyard Tyrant): layered western gear with a few patches, wraps, one strap
  or pouch and one scrap armour piece, still flat cel colour.

### Identity rules

- Design from combat role and survival occupation, never from the English name.
- Start from a recognizable humanoid, complete animal or functional salvage machine, and
  add at most one strong mutation, malfunction, prosthetic or salvage-tech idea.
- Animals have a coherent body from head to feet and tail; the distinctive part explains
  the attack, as Cinder Gullet's swelling orange throat does.
- One readable silhouette, one dominant colour family, one small high-contrast accent.
- The rest pose shows how the creature moves or the person behaves before any intent icon:
  Scrap Rat's hunched back, jutting teeth and glaring green eye sell its temper.
- Mechanical enemies stay toy-like salvage, never detailed mechs or realistic armour.
- **Reject:** random blobs, abstract capsules, appliance or object-with-legs bodies,
  half-human/half-animal designs, extra limbs, gore, horror-first silhouettes, handsome
  generic soldiers, polished fantasy armour, literal illustrations of a name.

### Roster

| Subject | Decision |
| --- | --- |
| Scrap Rat, Cinder Gullet, Riot Hound | The approved animals. Use the [original white Riot Hound](../battle_scene/assets/images/enemies/riot_hound/attack/riot_hound_attack_0.png) with rust patches, a red muzzle strap and one shoulder pad. |
| Ash Warden (灰烬守望者) | The retained Boss: orange mask and red crystal staff. |
| Blast Beetle | The [exact R4 painting](../battle_scene/assets/images/enemies/blast_beetle/attack/blast_beetle_attack_0.png): raised orange abdomen with dark bands, three-turn self-destruct. |
| Bald Buzzard, Sinkhole Mole, Glowtail Scorpion | Play in Act 1 with 24-frame SpriteCast attacks. The scorpion keeps its arcing sting and two Poison per hit while its round-3 redraw is in review. |
| Scorched raiders | Concepts in review ([round 3 report](handoffs/2026-12-03-codex-wasteland-roster-r3-report.md)). |

Dropped on 2026-12-03: the tortoise, moth, crab, hare, Rad Boar, the four round-1
drifters, Napping Gunslinger, Crystal Grazer, the dish-shield scavenger and Scorched
Runt. Old saves map removed ids through `RETIRED_ENEMIES` in `core/save/run_save.gd`.
The [enemy editor](catalog_html/enemy-editor.html) lists the playable roster, pools and
actions; the [2026-12-02 roster review](art/2026-12-02-rust-town-enemy-roster-review.md)
records the act-one lobber consolidation.

### Attack animation

- **New enemies.** 24 SpriteCast cels at 60 fps. The zero-based contact cel and playback
  rate live in the sprite's `attack/timing.json`. Frame 0 is the registered rest pose; the
  body recoils back to it.
- **Earlier enemies.** Sixteen use four-frame attacks. Rust Titan, Armored Patrol, Chrome
  Warden and Siege Breaker use Godot skeletal meshes bound to their frame-zero painting by
  a local `rig.json` ([battle tests](../tests/enemy_rig_battle_test.gd)).
- **Amplitude.** One contact per attack. Feet, wheels or base stay planted; the weapon,
  hand or effect carries the action. No full-frame charge, repeated strike, big jump,
  slash trail, dust cloud or baked impact burst; runtime flash, shake, numbers and audio
  supply the weight. No hurt frames.
- **Idle.** Frame 0 breathes in code; no idle loop is drawn unless one is requested.
- **Block.** Enemies show the same physical shield as the numbered badge beside HP; the
  overhead number is the Block the next action grants. No defence animation.
- **Layout.** At 1920 × 1080 both sides share a baseline at y = 644. A crowded formation
  may stagger enemies; the rightmost health bar and status row clear the End Turn key.

### Review gate

1. Review the static design first, beside Scrap Rat, Cinder Gullet and the white Riot Hound
   at battle scale, on the act-one battle background. Enemies face left.
2. Check silhouette, body size and dominant colour against neighbouring enemies and the
   study board. If it reads as random sci-fi weirdness before it reads as a wasteland
   person, animal or machine, reject it.
3. After approval, review the full SpriteCast attack at game speed: one readable contact
   and a return to the same ground line.

## 7. Card art

- **Format.** `512x320` landscape PNG, illustration only: no frame, cost, title, rarity,
  type, description box, speech bubble, text or UI.
- **Composition (owner, 2026-11-29), after Slay the Spire 2's card portraits.** The
  subject is the hero's own weapon, robot hand or effect in a big diagonal close-up,
  cropped by the frame. The background is an abstract colour field of three to seven flat
  bands and swooshes by type: attack red, skill teal-blue, power indigo-purple. No
  location (no desert, lab or sky) and no stand-in target. The whole deck was redrawn this
  way on 2026-11-30 (`handoffs/2026-11-29-codex-full-deck-bill-report.md`).
- One primary action and one clear subject; a small paired accent such as one muzzle flash
  plus one impact star is allowed.
- **Bill stays out (owner, 2026-11-27).** Show the object, effect or a roster enemy. At
  most a robot hand or forearm enters from the frame edge; never his face, hat, eye or body.
- Card subjects are clean company tech. Reject dense debris, scratches, texture, hatching,
  realistic panel lines and cinematic rendering, and regenerate.

## 8. Backgrounds

- Scene-ready rectangular PNGs with no UI, text or characters.
- A wide low-detail centre for combatants, card FX and UI; a few props at the edges and
  corners only.
- Broad flat path shapes. The act map's parchment carries no roads: code draws them.
- Planet props: crooked pipes, simple cactus silhouettes, slime puddles, odd antennas,
  small sci-fi shacks, simple alien mesas. Reject tiny stones, dense trash, cracks and
  realistic ruins.

## 9. Icons

- **Readability first.** One clear silhouette and one main colour. Before accepting any
  icon, shrink it to its smallest in-game size on its real background (24 px intents, the
  50 × 46 relic shelf, map nodes on the parchment, top-bar glyphs). If it blurs, enlarge
  the main shape and drop interior lines. Prompts state "the silhouette and main colour
  must read when shrunk to N px" (owner, 2026-12-02).
- **Who draws what.** Small UI icons (top bar, menu, currency, glyphs, piles, lock, close)
  are Claude's SVG in `tools/svg_icons/gen.py`: a wobbly ink outline heavier on the lower
  right, flat fill plus one shadow, at most one dent, seam or patch (owner, 2026-11-24).
  Codex paints map node icons (hand-drawn, owner 2026-11-25), the scrap currency icon and
  the five ship room tabs (owner 2026-11-27, handoff section L), and enemy intents
  (owner 2026-11-29: the set from commit `30085e8`). Details:
  `conventions/ui-code.md`.
- **Intents.** Attack is a simple red sword; block is the plain blue physical shield with
  two diagonal reflections (`battle_scene/assets/images/ui/combat/intents/block.png`),
  shared with the HP badge. Intents carry no skulls or faces; elite and boss map icons
  may show a skull.
- **Icon sheets (owner, 2026-12-02).** Generate a family (intents, a relic family, map
  nodes, room tabs, status icons) on one 3:2 canvas split into a 3×2 grid exactly at
  x = 1/3, 2/3 and y = 1/2, with no gutters, borders or text, a uniform `#FF00FF`
  background and about 12% margin per cell. Same view angle, light side and line weight in
  every cell. A script cuts the grid. A later single icon attaches its family sheet. SVG
  icons are exempt.
- **Relics.** Use the 2026-12-01 critical lenses (`crit_clip*.png`) and capacitor coils
  (`capacitor_coil*.png`) in `run_system/assets/images/relics/` as scale references. A
  family shares one body; an upgrade changes a feature visible in silhouette. Check the
  128 × 128 image in the 50 × 46 combat shelf and the reward selector.

## 10. UI

- **Split (owner, 2026-11-27).** Claude designs and draws all UI (buttons, keys, panels,
  plaques, screens, bars, frames and their hover and press states) in code and SVG. Codex
  paints the pictures: room and scene backgrounds, window and planet views, characters,
  enemies, cards and items. A painting leaves every UI zone as calm wall or console
  surface and never bakes in a button, screen, plaque or label; anything clickable is its
  own layer.
- **Ship and field HUD (approved 2026-11-30).** Bureau HUDs, the five ship rooms, the
  warehouse and the employee file follow the approved concept layouts with native
  controls and original SVG; shared materials live in `ui/common/theme/bureau_hud.gd`.
  Both rails share a navy rail, mint edge, warm white type and a settings key at the far
  right. Credits (信用点) always use the yellow payroll chip with the clipped corner, two
  contacts and mint reader slot (`SCRIP_CHIP` in `tools/svg_icons/bureau_hud.py`).
  Ship terminals: gold primary actions, mint controls, dark ink on cream panels.
- **Field panels.** Paper, painted scrap plate or canvas (the three materials of the
  2026-11-14 handoff and `art/previews/ui-v2-style-tile.png`), drawn in the roster style
  with light borders, flat fills, sparse lines and a clear button hierarchy. Reject dark
  slab panels, thick metal frames, armoured corners, rivets, bevels, scratches and dark
  fantasy ornament.
- **Main menu (owner, 2026-12-02).** Ship console keys from
  `ui/common/ship_console_key.gd`: four primary keys rest navy with mint lettering; New
  Game's whole keycap turns yellow on hover or visible focus. Contact Us and How to Play
  share the bottom-right corner. Save management opens from New Game; language lives in
  the shared two-column Settings overlay.
- Layout rhythm may follow another game; its materials, assets, fonts and ornament never.
- Code-side UI rules (top bar, card outlines, ink tokens, focus): `conventions/ui-code.md`.

## 11. Prompts

Every generation prompt:

- attaches two or three roster frames, plus Bill's model sheet or `idle_0` for any Bill
  asset;
- names the colour groups, their 60/30/10 ratio and the banned treatments;
- states the output size and, for icons, the smallest display size;
- for animation sheets, uses a solid `#FF00FF` background, a shared baseline, consistent
  scale and safe margins; heroes face right, enemies left.

### Anchor (planet art)

```text
original simple flat 2D American-comic sci-fi western TV-cartoon game art,
matching the attached reference frames from the 2026-11-10 enemy roster,
Rick-and-Morty-style adult sci-fi TV-animation visual language without copied designs, confident wobbly dark cartoon outlines, rubbery anatomy, off-kilter proportions, large flat shape blocks, controlled purposeful interior lines, broad two-to-three-value cel shading,
western nuclear wasteland, one subject with a recognizable silhouette; salvage western gear only where the subject wears or uses it,
muted dusty palette of tan, warm brown, maroon, olive, slate and bone with one muted accent of toxic green, cyan plasma or warm orange,
about 60% base colour, 30% mid tone and 10% accent by area, no neon blue-purple gradients, no glowing outer strokes, no holographic or chrome gradients,
clean game-ready edges, stable readable body plan, comedy through expression and posture, controlled medium-low detail with a few purposeful dents, seams, patches or cables, no texture noise, no hatching, no scratch fields, no dense mechanical panel lines,
no text, no labels, no UI frame, no logo, no copied franchise characters or props
```

- **Ship art:** keep the line, colour proportion and detail level, but replace the
  wasteland lines with: clean mass-produced corporate sci-fi, smooth rounded light-grey and
  off-white panels, soft teal glow strips, glowing screens, few objects with open wall
  space, no patches, rust, tape, exposed pipes or junk.
- **Combat sheets:** side view, full body; one contact; restrained motion. For a new enemy,
  deliver one static full-body rest pose first, then 24 SpriteCast cels after approval.
- **Backgrounds:** 16:9, no characters, wide low-detail centre, sparse edge props, flat
  fills, no pixel art, no painterly rendering, no clutter.
- **Cards:** section 7, not side view.
