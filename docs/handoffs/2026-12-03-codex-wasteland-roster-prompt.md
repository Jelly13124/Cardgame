# Codex job: 12 new wasteland enemies, static design pass (2026-12-03)

Paste everything below the line into Codex. The owner approved Scrap Rat, Cinder Gullet and the
white Riot Hound on 2026-12-03 as the style anchor for this batch. Rules this brief serves:
[enemy-art-direction.md](../enemy-art-direction.md) and the visual direction in `AGENTS.md`.

---

You are drawing the first static design pass for 12 new enemies in this Godot card game. Work
without stopping to ask. If an enemy still fails the checks after three tries, keep the best
attempt, note it in the report and go on to the next one.

## The world

The planet is a nuclear wasteland. Its star bathes it in hard radiation, so everything living
here has adapted, mutated a little, or is scraping by on salvage. The tone is a post-apocalyptic
road-survival film: scarcity, sun-bleached colour, improvised gear, people who have gone
strange from living alone. It is **not a western**: no cowboy hats, spurs, saloons, cacti,
ponchos or sheriff stars. It is also an absurd adult TV cartoon, so the creatures are funny
first and threatening second.

Do not copy any film character, costume, mask, vehicle or prop. In particular: no chrome mouth
paint, no white body paint, no steering wheels as relics, no spiked muscle cars.

## Attach as image references (these three only)

- `battle_scene/assets/images/enemies/scrap_rat/attack/scrap_rat_attack_0.png`
- `battle_scene/assets/images/enemies/ember_wisp/attack/ember_wisp_attack_0.png` (Cinder Gullet)
- `battle_scene/assets/images/enemies/riot_hound/attack/riot_hound_attack_0.png`

Match them. They are the whole style guide. Never attach images from another game or from the
study board.

## What the three references teach

- **Line:** one confident near-black outline, slightly wobbly, thicker on the outer silhouette
  than on inner lines. Inner lines only where a form needs explaining (a leg overlapping the
  body, a jaw, an ear fold).
- **Colour:** flat cel fills. Each material gets its base colour and at most one broad shadow
  tone. No gradients, glow halos, rim light, texture, hatching, speckles, scratches or grime.
- **Faces carry the joke.** Each one has a single clear mood: the rat's furious green eye and
  buck teeth, the lizard's heavy-lidded sneer, the hound's sour squint above its muzzle strap.
  The eye is large and readable at battle size.
- **One salvage cue, worn big.** The rat's red neck rag and shoulder plate, the hound's muzzle
  strap and shoulder pad. Salvage is one or two large shapes, never a cluster of small gear.
- **One signature body part tells the attack.** The lizard's orange throat sac is where the fire
  comes from. The rat's teeth bite. Every new enemy needs that same link.
- **Complete, believable bodies.** Head to feet to tail, anatomy rubbery but recognizable.

## The design rule (from Slay the Spire 2's act-one bestiary)

Each enemy in a good roster can be named from its silhouette alone and tells the player what it
will do before any intent icon appears. Apply that here:

1. **One silhouette idea per enemy.** Huge ears, a hubcap shell, one giant claw, a shopping cart.
   If two enemies would read alike as a black shape, change one.
2. **One dominant colour family per enemy**, different from every neighbour in the table below,
   plus one small high-contrast accent.
3. **The signature part is the move.** The part that attacks or defends is oversized and
   placed where the eye lands first.
4. **A size range.** Some tiny pests, some mid-size threats, one heavy. The lineup must not look
   like twelve enemies of the same height.

## The 12 enemies

Gameplay hooks only explain the pose; the numbers come later. Heights are measured from the
ground line to the top of the figure (ears and tails included), in the 256 × 256 canvas. For scale:
the rat is about 115 px tall and the hound about 135 px.

### Wildlife (8)

| # | id | Name | Body | Signature part = the move | Mood / pose | Colour family + accent | Height |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `hubcap_tortoise` | 罐壳龟 Hubcap Tortoise | Squat desert tortoise, stumpy legs | A car hubcap grown into its shell as a big round lid. Hook: pulls in and blocks big every other turn. | Smug and slow, half-lidded eyes, chewing | Dusty olive skin and shell; pale sky-blue hubcap disc | ~100 px, wide |
| 2 | `glowtail_scorpion` | 辉尾蝎 Glowtail Scorpion | Desert scorpion, eight legs, two pincers | A fat lime stinger bulb on the raised tail. Hook: its sting makes the player Vulnerable. | Twitchy, grinning, tail cocked over its back | Dusty plum body; lime stinger bulb | ~110 px |
| 3 | `bald_buzzard` | 秃顶秃鹫 Bald Buzzard | Scrawny vulture standing on the ground, wings half open | A long bare neck and hooked yellow beak. Hook: three quick pecks; it grows stronger when an ally dies. | Hunched, impatient, staring at the player like dinner | Dark umber feathers; pink bald head and neck, yellow beak | ~150 px |
| 4 | `rad_boar` | 辐射野猪 Rad Boar | Heavy warthog, short legs, big head | Two oversized yellow tusks, one chipped. Hook: lowers its head for a turn, then a big charge the player can stun. | Head low, nostrils flared, one front hoof scraping | Slate-blue hide; yellow tusks | ~150 px, the heavy of the batch |
| 5 | `sinkhole_mole` | 坑道鼹鼠 Sinkhole Mole | Plump mole, half out of a small mound of dirt | Two huge pink spade claws. Hook: burrows for a turn and becomes Intangible. | Squinting nearly-blind eyes, claws raised like a boxer | Warm taupe fur; hot-pink nose and claws | ~95 px |
| 6 | `dust_moth` | 尘翅蛾 Dust Moth | Fat round moth, wings spread, standing on its legs or just above the ground | Broad wings with two large eyespots, a little puff of dust under them. Hook: shakes radiation dust into the player's deck. | Dopey and sleepy, fluffy antennae | Mustard wings; teal eyespots | ~110 px |
| 7 | `fiddler_crab` | 独钳蟹 Fiddler Crab | Sideways crab on thin legs | One giant claw, half its body size, raised like a shield. Hook: while the claw is up, hitting it hurts the attacker (Thorns). | Proud, chin up, tiny claw on its hip | Brick-coral shell; bone-white giant claw | ~105 px |
| 8 | `ear_hare` | 大耳野兔 Ear Hare | Skinny jackrabbit, long hind legs | Enormous ears and a small bundle of stolen scrap under one arm. Hook: steals scrap and runs away after a few turns. | Shifty grin, one ear bent, ready to bolt | Ash-lilac fur; scarlet inner ears | ~120 px with ears |

### Wasteland drifters (4)

People of the act-one wilds who went strange living alone. Ordinary human proportions with a
cartoon tilt (big feet, odd heads, rubbery limbs), sun-burned or pale skin, each with one odd
habit that reads in a still pose.

**Keep the people simple. This matters most in the whole job.** Draw each person as plainly as
the rat is drawn: one outfit made of one or two large colour blocks, one prop, one face mood,
and nothing else. No belts, straps, pouches, buckles, patches on patches, jewellery, layered
clothing, tool racks or extra accessories. A person is more likely than an animal to come out
busier than the references; when that happens, delete things until it matches the rat. If you
have to choose, choose simpler.

| # | id | Name | Body and outfit (all of it) | The one prop = the move | Strange habit / pose | Colour family + accent | Height |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 9 | `fuel_sommelier` | 汽油品酒师 Fuel Sommelier | Tall, thin, bald, one long apron over a plain shirt | A red jerrycan held like a fine wine, pinkie out. Hook: swigs fuel and spits fire (Burn), hurting himself a little. | Sniffs the can with closed eyes, snobbish delight | Maroon apron; red jerrycan | ~200 px |
| 10 | `pot_sleepwalker` | 锅盔梦游者 Pot Sleepwalker | Round-bellied man in plain one-colour pyjamas, a cooking pot on his head | The pot itself; arms stretched forward, empty hands. Hook: asleep for two turns unless hit, then wakes angry and hits hard. | Sleepwalking: eyes shut, mouth open mid-snore | Faded sky-blue pyjamas; dull grey pot | ~180 px |
| 11 | `cart_granny` | 推车囤货婆 Cart Granny | Tiny hunched old woman in one plain housecoat, a simple round respirator | A shopping cart drawn as a simple box with a few bars, holding two or three big junk shapes, no small clutter. Hook: hides behind the cart (Block) and throws junk from it. | Clutching the cart possessively, glaring over the mask | Faded pink housecoat; green respirator | ~130 px (cart ~110 px) |
| 12 | `doom_crier` | 末日喇叭手 Doom Crier | Lanky, wild-haired, one plain tarp worn as a cape over a plain tunic | A red megaphone raised to his mouth. Hook: his shouting weakens the player and riles up his allies. | Mid-yell, eyes bulging, free hand pointing up | Hazard-yellow tarp; red megaphone | ~195 px |

Distinguish every enemy from the three references and from the existing Blast Beetle (orange
abdomen with dark bands) and Ash Warden (orange mask, red crystal staff): no other enemy here is
mostly orange, black, grey-pink or cream-with-rust.

## Format of each frame

- **File:** `docs/art/enemy-concepts/2026-12-03/<id>.png`, one per enemy.
- **Canvas:** 256 × 256 PNG with a transparent background, like the three references.
- **Facing:** the enemy faces **left**, toward the player.
- **Ground line:** the lowest feet, wheels or mound touch y = 250 to 252. Leave at least 6 px of
  transparent margin at the left, right and top.
- **Pose:** the rest pose, frame 0 of a future attack. Planted, readable, not mid-leap. The
  signature part is visible and not hidden behind the body.
- **No ground shadow, no floor, no scenery, no text, no UI, no effects** beyond the moth's small
  dust puff and the mole's dirt mound, which are part of the body.
- **Clean alpha:** no white fringe, no semi-transparent haze around the outline.

## Lineup sheet

Also deliver `docs/art/previews/2026-12-03-wasteland-roster-lineup.png`: the three references
first, then the 12 new enemies, all at the same scale on one shared ground line, on flat white,
in two rows if one is too wide. No labels. This is what the owner reviews.

## Checks

Regenerate an enemy, up to three tries, if any of these fails:

- **Silhouette:** filled solid black, it is still nameable and differs from every other enemy in
  the lineup.
- **Colour:** its dominant colour matches the table and differs from its neighbours; the accent
  is small.
- **Style match:** beside the rat at the same scale, the outline weight, flatness and detail
  level look like one artist drew both. If it looks more detailed, more rendered or cuter than
  the rat, simplify.
- **People count check:** count the separate things a person wears or holds. More than an
  outfit (one or two colour blocks), one head item where the table names one, and one prop
  means it is too busy: remove the extra and regenerate.
- **Anatomy:** a complete, believable animal or person. No extra limbs, no half-human animals,
  no body horror, no gore.
- **Western check:** no cowboy hat, spur, poncho, cactus or sheriff star.
- **Noise check:** no rivet rows, scratch fields, rust speckles, pouch clusters or tiny debris.
- **Battle size:** shrunk to half size, the face mood and the signature part still read.

## Deliver

- The 12 PNGs in `docs/art/enemy-concepts/2026-12-03/`.
- The lineup sheet in `docs/art/previews/`.
- A short report at `docs/handoffs/2026-12-03-codex-wasteland-roster-report.md`: one line per
  enemy (what you drew, how many tries, anything you were not happy with).

Do **not** touch `battle_scene/assets/images/enemies/`, `content/` or any game data. Wiring the
approved designs into the game is a later job.
