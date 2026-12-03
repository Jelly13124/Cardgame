# Art Style Reference

**Drawing style** — Original flat 2D American-comic sci-fi. The 20 existing Rust Town enemy paintings supply the shared linework and cel-color references. Scrap Rat, Cinder Gullet and the original white, spotted Riot Hound are the three approved animal designs.

**Setting.** The company sends employees from its ship for one planetary assignment per run. Cowboy Bill is its first playable employee and wears his own western costume. The planet receives intense radiation from its star. The cause of that intensity is still open. Western wasteland governs the enemy art, from the wild country of act 1 to the small village in act 2. Salvage and patched workwear fit the people who use them. On the company ship, use rounded off-white or light-grey casings, soft teal lighting, mint controls, yellow action keys and broad stretches of open wall or window. Company tools, payroll chips and player card illustrations share that clean manufacturing language. See `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md` for the company and ship.

**Owner decision (2026-11-14):** every image in the game, AI-generated or not, follows the look of the 20-enemy roster redrawn on 2026-11-10 (commit `e8aa358`). That roster is the primary yardstick: when a written rule and the roster disagree, match the roster. Generated assets must attach two or three roster frames as image references, not rely on text alone. The full style bible and the redraw list are in `docs/handoffs/2026-11-14-codex-ui-art-handoff.md`.

**Active style source:** this written style contract, measured against the enemy roster. Do not use old project reference images as global style references.

**Character identity note:** `docs/art/cowboy-bill-character-sheet-reference.png` may be used only to preserve Cowboy Bill's identity markers, not as the global art style.
**External nuclear-wasteland TV-cartoon study board:** `docs/art/external-references/rick-morty-s3e2-wasteland/reference-board.png` and its `README.md` are the approved external study set for grounded wasteland population design, silhouette variety, flat line treatment, color separation, and sparse staging. They are copyrighted reference material rather than production exemplars; never copy their characters, costumes, masks, props, crops, vehicles, locations, or scene layouts. Runtime code and exported game assets must not depend on them.
**Enemy identity source:** `docs/enemy-art-direction.md` is the active non-boss enemy design and attack-animation contract.
**Approved in-game exemplars:** `battle_scene/assets/images/enemies/*/attack/*_attack_0.png` (the 20-enemy roster redrawn on 2026-11-10), `battle_scene/assets/images/heroes/cowboy_bill/idle/` and `attack/` (the round-head redraw of 2026-11-22), `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png`, `run_system/assets/images/home/home_base_empty_bg.png` (a planet 1 exemplar only until ship art replaces it; never a reference for the ship), and the card illustrations under `battle_scene/assets/images/cards/player/`. Superseded by the company ship art (`docs/handoffs/2026-11-14-codex-ui-art-handoff.md` section K), so **never** use them as references: the home buildings, the forge background and the main-menu saloon background. Everything else that was once queued for rework (act 2 and act 3 battle backgrounds, the route map parchment, event illustrations and backdrops, the shop background and shopkeeper, rest-site art, relics, equipment, status and attribute icons, and the section J cards) was redrawn in commits `14b459c` and `d581600` and counts as in-style.

This file defines the locked art direction. The game uses the adult sci-fi TV-cartoon drawing language of the approved Rust Town roster, with confident wobbly 2D outlines, rubbery but recognizable anatomy, off-kilter proportions, expressive comedy faces, flat cel colors, controlled medium-low detail, and bright toxic accent colors. On planet 1 art, use a few purposeful dents, seams, patches, crooked joints, cables, and nuclear-wasteland survival cues so the world feels lived-in rather than sterile. Ship art keeps the same outline, flat-fill and detail level but is clean and mass-produced (see the setting note at the top). Never copy franchise characters, props, locations, or exact designs. The project is not pixel art, clean corporate vector art, preschool illustration, or gritty rendered concept art.

Do not copy named characters, logos, exact scene layouts, or franchise-specific props. The goal is an original game world built around graphic American-comic clarity, offbeat sci-fi humor, western melancholy, and readable game silhouettes.

## Core Look

- **Medium:** flat 2D TV-animation-like game art with clean black or very dark outlines, large simple shape blocks, sparse interior contour lines, and smooth cel shading.
- **Resolution policy:** asset dimensions such as 128x128, 192x192, 256x256, 512x320, or 1920x1080 are technical output sizes only. They never imply pixel art.
- **Rust Town shape language:** exaggerated western silhouettes, rubbery props, odd alien desert forms, lumpy creatures, crooked antennas, bulbous eyes/lenses, patched cloth, simple boots, oversized hats, awkward gadgets, and readable one-glance poses.
- **Linework:** confident, slightly irregular dark cartoon outlines with minimal interior line clutter. Every interior line must explain a major form; otherwise remove it. Avoid sketchy concept-art hatching, comic-book crosshatching, tiny scratches, dense panel seams, and realistic hard-surface line density.
- **Shading:** two-to-three value cel shading with broad shadow shapes. Flat fill plus one broad shadow is preferred. Avoid painterly rendering, photoreal lighting, material gradients, gritty texture, noisy grunge, dithering, and dense detail.
- **Materials (planet 1):** simplified dusty leather, patched cloth, flat alien skin, brass accents, rubber hoses, glass lenses, toxic sludge, glowing sci-fi canisters, and occasional small scrap-metal props. Ship: smooth light-grey and off-white plastic panels, soft teal glow strips and glowing screens.
- **Palette (planet 1):** dusty tan and warm brown base colors, muted red cloth, grey-green metal, pale desert sand, sickly toxic green, cyan plasma, warm orange glows, and off-white UI/negative space where needed. Ship palette: light grey and off-white with teal glow and mint-green and yellow company trims.
- **Accent color:** use one or two bright high-contrast accents per asset. Toxic green, cyan, and orange are the primary glow accents.
- **Colour proportion (owner, 2026-12-02).** Measured by area of the finished image, about 60% base colour, 30% mid tone and 10% accent. A prompt names the three groups and the ratio instead of asking for "high quality" or "premium":
  - **Planet 1:** dusty tan, warm brown and sand base; grey-green metal and muted red cloth mid tones; toxic green, cyan plasma or warm orange accent.
  - **Ship and company tech:** light grey and off-white panel base (`ship_theme.gd` `PANEL #e8ebe6`); grey-green shade and bar mid tones (`#c9d0cc`, `#a9b8b2`); teal glow, mint or company yellow accent (`#5fe3d6`, `#8fd9a8`, `#f2cf45`).
  - **Cards:** the type's colour field is the base, the subject is the mid tone, and the emitter, flash or one highlight is the accent.
- **Banned colour treatments (owner, 2026-12-02).** These are the default look of generated game UI and make the game read as cheap:
  - neon blue-to-purple or cyan-to-magenta gradients;
  - glowing outer strokes or soft glow halos around panels, buttons, cards or icons;
  - rainbow, holographic or chrome gradient fills;
  - multi-stop gradients on any surface.
  Glow strips, power-card indigo and plasma stay flat bands with at most one lighter edge tone. `#FF00FF` is a cleanup background only and never appears in finished art.
- **Grounding and focus (owner, 2026-12-02).** A creature in battle stands on a contact shadow: one flat dark ellipse under its feet, about as wide as its stance and a quarter as tall, with at most one soft edge. The runtime draws it, so sprite frames stay transparent and never carry a baked shadow ([contact_shadow.gd](../ui/battle/contact_shadow.gd); it measures the stance from the rest frame's lowest opaque rows). A dying enemy's shadow stays behind and fades with the dissolving body. In every screen the background stays lower in saturation and contrast than the characters and controls in front of it. The screen's most saturated warm colour belongs to its focus: the acting creature, the card being played or the primary key.
- **Background policy:** scene backgrounds and card illustrations are scene-ready rectangular PNGs with no baked UI, text, or labels. Character sprites, standalone props, UI icons, and FX use transparent PNGs or solid `#FF00FF` cleanup backgrounds.
- **Card art (owner, 2026-11-29), after Slay the Spire 2's card portraits:** the subject is the hero's own weapon, company-robot hand or effect in a big diagonal close-up, cropped by the frame. The background is an abstract colour field of flat bands and swooshes by card type (attack red, skill teal-blue, power indigo-purple), not a place: no desert, lab or sky, and no stand-in target. This overrides the desert and "alien marks" wording below; pilots are in `docs/handoffs/2026-11-29-codex-card-pilots-r2-prompt.md`.
- **Card illustration policy:** player card art is a `512x320` landscape illustration PNG. Each card uses one primary action, one clear subject and at most one target, with three-to-seven large flat background shapes, sparse ground/alien marks, and at most a small paired action cue such as muzzle flash plus impact star. Add a few purposeful dents, seams, patches, crooked joints, cables, or expressive eye marks; do not add texture noise. No dense rocks, dust/debris clouds, scratch fields, rivet fields, hatching, material texture, cinematic concept-art lighting, or realistic mechanical panel detail. The image is art only: no cost badge, no title label, no rarity text, no type label, no description box, no speech bubble, and no card frame baked into the illustration. **Cowboy Bill stays out of card art (owner, 2026-11-27):** a card shows the object, effect, gadget or roster enemy instead. At most a robot hand or forearm may enter from the frame edge when the action needs a hand (drawing, reloading, patching); never Bill's face, hat, eye or body.
- **UI icon policy:** UI components and combat intent icons must be as simple as possible. Prefer one clear silhouette and one main color: red sword for attack, blue shield for block, green arrow/glow for buff, orange warning mark for charge. Do not add character faces, skulls, props, texture, or extra salvage detail unless the icon's gameplay meaning requires it.
- **Icon sets in one sheet (owner, 2026-12-02).** Generate a family of painted icons together, never one file at a time. A family is an intent set, a relic family, map node icons, room tabs or status icons.
  - **Canvas:** a 3:2 canvas with a 3×2 grid split exactly at x = 1/3, 2/3 and y = 1/2. Leave no gutters, borders, text or numbers. Use one uniform `#FF00FF` background and about 12% margin inside each cell.
  - **Consistency:** every cell uses the same view angle, light side and line weight.
  - **Cutting:** a script cuts the grid; nobody crops it by hand.
  - **Single replacements:** a later single icon attaches the sheet of its family as its reference.
  - **Exemption:** the SVG icons from `tools/svg_icons/gen.py` are already one source and need no grid.
- **Readable at display size (owner, 2026-12-02).** Before accepting any icon, scale it down to its smallest in-game size and check it on the real background behind it. Examples: 24 px intents, the 50 × 46 relic shelf, map node icons on the parchment, top-bar glyphs. If its silhouette or main colour turns into a blob, enlarge the main shape and drop interior lines before adding anything else. The prompt states the size: "the silhouette and main colour must read when shrunk to N px."
- **UI screen policy:** persistent UI screens follow the approved `docs/art/previews/ui-v2-style-tile.png` and the three UI materials (paper, painted scrap plate, canvas) in `docs/handoffs/2026-11-14-codex-ui-art-handoff.md`: simple line-art 2D American comic / TV-animation UI, lightweight borders, flat panel fills, sparse icon silhouettes, clear button hierarchy, and minimal texture. Avoid thick rendered metal frames, bulky armored corners, rivet fields, heavy bevels, dense scratches, dark fantasy ornament, and Diablo-like material rendering.

## Approved Exemplars

These files are the current production look. New art should match their flatness, line weight, color handling, and low-noise finish:

- **Primary yardstick, the enemy roster:** `battle_scene/assets/images/enemies/*/attack/*_attack_0.png` (the 20-enemy roster redrawn on 2026-11-10). The clearest references are `rust_brute`, `trash_robot`, `wasteland_killer`, `scrap_rat`, and `mortar_cart`.
- **Cowboy Bill runtime style:** `battle_scene/assets/images/heroes/cowboy_bill/idle/` and `attack/` (the round-head redraw approved 2026-11-22; `cowboy_bill_identity_offbeat_v2.png` is the retired square-head sheet, kept only as an identity record)
- **Background style.** Use `battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png` for Rust Town. The five room paintings in `run_system/assets/images/ship/rooms/` show how the same outlines and flat colors read on the company ship.
- **Route map style:** the act map is a node map on pale parchment. The parchment is `run_system/assets/images/map/route_parchment.png` (drawn by `ui/map/node_map_view.gd`); `docs/handoffs/2026-11-14-codex-ui-art-handoff.md` section A describes what it holds.
- **Playable card illustration style:** the current PNGs under `battle_scene/assets/images/cards/player/` form the collective reference set (the section J rework cards were redrawn in commit `d581600`). Compare several cards for line weight, flatness, color range, close-up versus wide composition, and subject variety. Follow the recurring majority look, and do not reproduce one card's framing across the deck.
- **Persistent UI screen style.** Use the shared navy rail in `ui/common/theme/bureau_hud.gd`, the bridge in `ui/base/bridge_room.gd` and the combat rail in `ui/common/run_top_bar.gd` as the live examples.

Superseded by ship art, so **never** use them as references: the home buildings, the forge background and the main-menu saloon background (handoff section K). `run_system/assets/images/map/wasteland_route_map_pixel_bg.png` is only the map's fallback background.

The old Cowboy Bill character sheet is identity documentation only. It is useful for checking Bill's one orange eye, hat/star, red scarf, patched duster, boots, revolver, and gadget motifs. It must not pull new assets back toward rendered concept-sheet detail.

## Background Rules

Map and battle backgrounds must be simple, graphic, and readable behind UI.

- **No pixel art:** no chunky pixels, retro tile seams, dithered pixel shading, pixelated rock clusters, or 16-bit map language.
- **No clutter:** keep the playable/readable center low-detail. Put props at edges and corners only.
- **No gritty rendering:** avoid detailed cracks, tiny repeated stones, dense trash piles, heavy texture overlays, and realistic ruined-building detail.
- **Roads and paths:** battle and scene backgrounds use broad, smooth, flat-color path shapes. The act map is a node map: its parchment carries no roads or paths, because the code draws them.
- **Battle arena:** leave a wide empty center ground plane for combat silhouettes, card FX, and UI readability.
- **Props (planet 1):** use a few weird cartoon props only: crooked pipes, simple cactus silhouettes, slime puddles, odd antennas, small sci-fi shacks, portal-green glow, and simple alien mesas.

## Character Rules

### Cowboy Bill

- **Company role and performance.** Bill used to star in the company's westerns. When his films stopped selling tickets, the company reassigned him to frontier combat. He still wears his screen costume on his clean company-printed body. Take the unhurried presence of a spaghetti-western lead as the acting reference. A tilt of the hat and a pause before his orange eye lifts can carry a close-up. The star on his hat, red scarf and company laser pistol are Bill's own design. See `docs/superpowers/specs/2026-11-29-laser-charge-design.md`.
- Robot cowboy hero, exactly one large orange camera eye. No second eye, no paired human eyes.
- His printed shell is rounded and ivory, with dark circular joints. His film costume consists of a tan star hat, red scarf, short teal cape with mint trim, gun belt with a gold buckle, and brown boots. The clean company laser pistol has a forked ivory muzzle and a mint emitter.
- **Model sheet first (owner, 2026-12-02).** Bill's identity is locked by one model sheet, `docs/art/cowboy-bill-model-sheet.png`. It shows three full views on flat neutral grey with no background, plus head, hand, pistol and colour-chip details (brief: `docs/handoffs/2026-12-02-codex-bill-model-sheet-prompt.md`). Every new Bill asset attaches that sheet next to `idle_0`, so these never invent a new body: rig parts, animation frames, portrait, headshot and map token. Until the owner approves the sheet, `idle_0` alone is the reference.
- The original character sheet in `docs/art/cowboy-bill-character-sheet-reference.png` records the hat, eye, scarf and western silhouette. The live combat sprites carry his current costume and company equipment.
- Reinterpret Bill into the active original 2D American-comic style: flatter shapes, cleaner outlines, less rendered metal, fewer tiny scratches, and stronger animation-read poses.
- Bill's live shot uses 24 SpriteCast cels. His pistol rises from his thigh, flashes between the prongs on cel 14, recoils at the wrist and returns along the same arc. The upper sleeve cups the grey elbow bearing and the forearm cuff overlaps its front edge. Extension exposes a narrow band, while flexion reveals the rounded outer surface. Charged shots can hold the preceding sighted pose until combat fires. His boots stay planted over a separate contact shadow. On Block gain a diagonal reflection sweeps across his body from brim to boot tops, briefly revealing a translucent blue shield surface before the leading edge fades. The effect can play during idle or a shot. An absorbed hit uses a separate contact spark, and HP loss plays the drawn flinch. [Layered shot atlas](cowboy-bill-shot-24.ora) · [Live SpriteFrames](../battle_scene/assets/images/heroes/cowboy_bill/spritecast/bill.tres)
- Combat hero frames face right.

### Enemies And Other Characters

- Enemies, NPCs, equipment, relics, cards, and UI icons must share the active flat sci-fi cartoon language.
- `docs/enemy-art-direction.md` is the detailed enemy identity contract. Its external study board is `docs/art/external-references/rick-morty-s3e2-wasteland/reference-board.png`.
- For act-one wildlife, use a recognizable animal silhouette and show how its distinctive feature serves its attack. Use the original R4 painting of the orange, dark-banded Blast Beetle. Ash Warden, with the orange mask and red crystal staff, remains the confirmed Boss reference. See the [static roster brief](enemy-art-direction.md#roster-for-the-static-design-pass).
- Enemies face left in combat.
- Prioritize stable archetypes, normal readable body plans, distinct dominant colors, one clear survival occupation or combat role, and one controlled mutation, malfunction, or salvage-tech idea at most.
- An act-one human's odd habit should read from their stance or gesture.
- Where an enemy uses gear, express the wasteland through large shapes such as a torn garment, tire rubber, a mask or one improvised weapon. Keep wildlife readable through its body proportions, markings and pose.
- Reject half-human/half-animal bodies, random floating blobs, object-with-legs silhouettes, abstract capsules, excessive limbs, and designs that are strange without communicating nuclear-wasteland function.
- Avoid turning enemies into detailed mechs: no heavy rivet fields, chrome armor stacks, dense panel seams, realistic military shields, or high-detail rendered metal. If an enemy is mechanical, keep it closer to Cowboy Bill's simple toy-like salvage robot styling than realistic hard-surface armor.
- **Review gate:** compare every frame-zero identity with the S3E2 wasteland study board, neighboring enemies, and the active battle background before replacing runtime assets. If it reads as random sci-fi weirdness before it reads as a wasteland person, animal, or functional machine, reject it.
- **Animation amplitude:** combat attacks should be restrained by default. Keep feet planted and body movement small.
- **New enemy art.** Review a static full-body design beside Scrap Rat, Cinder Gullet and the original white Riot Hound at the same battle scale. Check the head, limbs and distinct mutation against the warm battlefield ground. After approval, the next animation pass uses an eight-frame SpriteCast attack with anticipation, one contact and recovery. Dedicated defense animation is deferred. Enemies still gain Block and display the shield feedback.
- **Current game.** Sixteen enemies use four-frame attacks and four use skeletal meshes. See the [enemy animation notes](enemy-art-direction.md#attack-animation) for the live actors and the new design workflow.

## Relic icons

Use the 2026-12-01 critical lenses (`crit_clip*.png`) and capacitor coils (`capacitor_coil*.png`) in `run_system/assets/images/relics/` as in-game scale references. Each family shares a recognizable body. An upgrade changes a feature visible in silhouette, such as the split upper casing of the volatile lens or the wire loop of the static coil. Draw one dominant shape with flat cel colors and a dark outline. Check the 128 × 128 transparent image in the 50 × 46 combat shelf and in the larger reward selector.

## UI Rules

The ship and field HUD approved on 2026-11-30 share a navy rail, mint edge,
warm white type and a settings key on the far right. For Credits (信用点) on either rail or a price tag, use the same yellow payroll chip with the clipped corner, two contacts and mint reader slot. Its source drawing is `SCRIP_CHIP` in `tools/svg_icons/bureau_hud.py`.
The port-side mission monitor overlaps the bridge window. The central display
and console keys are independent controls above the painting. The warehouse
and employee file have navy equipment and inventory panels, cream outlines
and yellow safe cells. Medical, retail and workshop services use cream faces
with dark ink and the same mint accents.

UI icons are readability tools first and illustrations second.

- Combat intent icons must stay extremely minimal and readable at 24x24 to 34x34.
- Attack intent uses a simple red sword silhouette.
- Block intent and the HP badge share the blue physical shield with two diagonal reflections in `battle_scene/assets/images/ui/combat/intents/block.png`. Bill’s body-sized energy shield is a separate six-cel effect.
- Avoid ornate frames, skull motifs, tiny bolts, dense linework, or themed props in small UI icons.
- If a UI asset becomes less readable when styled, simplify it before adding project-world detail.
- Small UI icons are SVG source in `tools/svg_icons/gen.py` (see `docs/conventions/ui-code.md` rule 6). They use a wobbly ink outline that is heavier on the lower right, a flat fill plus one shadow tone, and at most one small dent, seam or patch (owner approval, 2026-11-24). Elite and boss map icons may show a skull because that is their meaning; intents may not.
- Ship terminals use gold for primary actions, mint for controls, and dark ink on cream panels. Rust Town paper panels and painted metal buttons retain the field palette.
- Full UI screens and concept screens should prioritize simple line drawings, flat color blocks, light frame lines, and readable button/list rhythm. Build panels from the three UI materials in the 2026-11-14 handoff (paper, painted scrap plate, canvas), drawn in the roster style with light frame lines.
- Every in-run screen uses the same persistent `run_top_bar.gd`. Scene art, panels,
  titles, cards, and interaction targets begin below its complete 132 px height.
  Scene art may continue behind the transparent relic shelf from 80 px; never
  replace the top bar with a page-specific imitation or hide/cover it for a full-screen page.
- Card previews render with no surrounding frame in their normal state. A close-fitting outline may appear only as a hover/focus/selection interaction highlight and must disappear when that state ends. Permanent decorative glows and large empty holders are prohibited.
- Do not turn UI screens into heavy rendered metal props. Keep salvage-tech flavor in small accents, silhouettes, and color choices instead of thick borders, rivet fields, bevel stacks, scratches, or dark fantasy ornament.

## Prompt Anchor

Use the following prompt for field art, selecting the subject and materials for its act. For the ship and company-issued items use the company material guidance below. Player cards also follow the card illustration policy above.

```text
original simple flat 2D American-comic sci-fi western TV-cartoon game art,
matching the attached reference frames from the 2026-11-10 enemy roster (battle_scene/assets/images/enemies/*/attack/*_attack_0.png), Cowboy Bill (cowboy_bill_identity_offbeat_v2.png) and the act 1 battle background (wasteland_battlefield_act1_v1.png),
Rick-and-Morty-style adult sci-fi TV-animation visual language without copied designs, confident wobbly dark cartoon outlines, rubbery anatomy, off-kilter proportions, large flat shape blocks, controlled purposeful interior lines, broad two-to-three-value cel shading,
western wasteland wilds for act one, small wasteland village for act two, one subject with a recognizable silhouette; use patched workwear and improvised gear where the subject wears or uses them,
bright toxic green, cyan, and warm orange glow accents used sparingly,
about 60% base colour, 30% mid tone and 10% accent by area, no neon blue-purple gradients, no glowing outer strokes, no holographic or chrome gradients,
clean game-ready edges, immediately readable stable body plans, comedy through expression and posture, controlled medium-low detail with a few purposeful dents, seams, patches, crooked joints or cables, no random extra anatomy, no object-with-legs bodies, no corporate vector smoothness, no preschool minimalism, no texture noise, no hatching, no scratch fields, no dense mechanical panel lines,
no text, no labels, no UI frame, no logo, no copied franchise characters or props, no exact scene copies
```

For company-ship art (title screen, base rooms), keep the reference frames, line, color and detail level of the anchor but replace its wasteland lines with: clean mass-produced corporate sci-fi, smooth rounded light-grey and off-white panels, soft teal glow strips, glowing screens and status lights, few objects with empty wall space, no patches, rust, tape, exposed pipes or junk props. Details: `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`.

For combat unit sheets, add:

```text
side view full body, shared baseline, consistent scale, hero faces right or enemy faces left,
for Cowboy Bill match idle_0 at rest and use 24 cels for his shot, with planted boots, grey elbow bearings and a separate body-sized translucent shield reflection for gaining Block. Only animate idle when the hero data opts in,
for the current enemy design review deliver one static full-body image; after design approval use that image as the identity reference for eight SpriteCast attack frames, with one preparation, contact and recovery on a common ground line,
the attack must hit exactly once; no repeated strikes, no repeated hit poses, no multi-swing loops,
enemy hit feedback is runtime flash/shake only; do not generate separate hurt-frame animations,
enemy attacks must stay small-amplitude unless the design explicitly calls for a boss-scale move,
feet planted and body motion restrained; weapon/hand/FX movement carries the action,
contained inside each frame with safe margins
```

For scene backgrounds, add:

```text
16:9 scene-ready game background, no characters, no UI, no text,
wide low-detail center area for gameplay readability, sparse props only at the edges,
flat smooth color fills, simple cel shadows, clean black outlines,
no pixel art, no retro tiles, no dithering, no painterly rendering, no gritty texture, no dense tiny rocks, no clutter
```

For card illustrations, keep the same style but do not force side-view/full-body if the card art is an object, weapon, or action scene. Use one primary action, one subject and at most one target; use three-to-seven broad background shapes, sparse alien marks, and only small action FX. Add a few purposeful dents, seams, patches, crooked joints, cables, or expressive eye details. Card art must be `512x320`, landscape, production-cropped for the current Godot card art slot, and must not include dense debris, hatching, scratch fields, realistic panel detail, card frames, cost badges, titles, labels, speech bubbles, rarity text, type text, description boxes, or UI elements.

## Avoid

- Any old visual reference image as a global style source.
- Direct copies of named characters, logos, exact show-specific designs, or franchise-specific props.
- Randomized alien anatomy, object-with-legs bodies, abstract floating shapes, half-human/half-animal bodies, or weirdness without a clear role (on planet 1, a wasteland role).
- Pixel art, retro tiles, chunky pixels, dithering, and pixelated texture clusters.
- Realistic military hard-surface rendering, photorealistic lighting, glossy concept-art mechs, dense robot armor, and high-detail painterly surfaces.
- Dense scratches, noisy grunge, comic-book hatching, tiny repeated debris, or over-rendering that hides the clear cartoon silhouette.
- UI text baked into art, card frames baked into card art, or characters baked into battle/map backgrounds.
