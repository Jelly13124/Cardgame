# Codex job: wasteland roster round 2 (2026-12-03)

Paste everything below the line into Codex. Round 1 is
[2026-12-03-codex-wasteland-roster-report.md](2026-12-03-codex-wasteland-roster-report.md).

Owner review of round 1:

- **Keep:** Glowtail Scorpion, Bald Buzzard, Sinkhole Mole.
- **Drop:** Hubcap Tortoise, Dust Moth, Fiddler Crab, Ear Hare, Rad Boar. They read as
  ordinary Earth animals and are ugly rather than menacing.
- **Redesign all four drifters** as members of the Scorched, an alien wasteland gang. Round 1's
  people looked like ordinary Earth people with no western-wasteland character, and their
  gross-out faces were ugly.
- **Add three Scorched raiders** in the spirit of Borderlands' psychos: a melee grunt, a
  self-destructing bomber and a runt.
- **References:** Slay the Spire 2's monsters for creatures; Griftlands' cast and Borderlands'
  psychos for people.

---

You are drawing round 2 of the act-one wasteland enemies for this Godot card game: one new
creature and seven members of the Scorched gang. Work without stopping to ask. If an enemy still
fails the checks after three tries, keep the best attempt, note it in the report and go on.

## What went wrong in round 1, and the fix

Round 1 matched the line style but chose the wrong subjects. A tortoise, a crab and a hare are
animals from Earth, and the people were sad, grubby Earth people: an old man sniffing a fuel can,
a sleepwalker in pyjamas, a granny with a shopping cart, a ranting man with a megaphone. Drool,
saggy bodies and bulging eyes made them ugly in a way that is not fun to fight.

The fix comes from three games. Study what they do; never copy any of their designs.

- **Slay the Spire 2's creatures** are invented species. Each has one simple, strong body shape,
  one oversized dangerous part, a face that is menacing with a little charm, and a clean,
  saturated colour scheme. Nothing on it looks like a zoo animal.
- **Griftlands' people** are frontier sci-fi characters: lean, long-limbed, angular, with big
  hands and feet. They hold confident, cocky or threatening poses, and their clothes read as a few
  bold shapes. Each faction shares a look.
- **Borderlands' psychos** are wiry, twitchy wasteland maniacs: hunched springy poses, a wild
  grin, a crude weapon held like a toy, one bandit flavour per type (the grunt, the bomber, the
  runt). Take only that energy. Do not use their masks, buzz axes, outfits, logos or colours.

The target is **cool and threatening first, funny second.** The joke is in the attitude and the
pose, never in an ugly body.

## Attach as image references (these five only)

- `battle_scene/assets/images/enemies/scrap_rat/attack/scrap_rat_attack_0.png`
- `battle_scene/assets/images/enemies/ember_wisp/attack/ember_wisp_attack_0.png`
- `battle_scene/assets/images/enemies/riot_hound/attack/riot_hound_attack_0.png`
- `battle_scene/assets/images/enemies/glowtail_scorpion/attack/glowtail_scorpion_attack_0.png`
- `battle_scene/assets/images/enemies/sinkhole_mole/attack/sinkhole_mole_attack_0.png`

They fix the line and colour treatment. Never attach images from Slay the Spire 2, Griftlands,
Borderlands or any other game.

## Style (unchanged from round 1)

- One confident near-black outline, slightly wobbly, thicker outside than inside.
- Flat cel fills, one broad shadow tone per material. No gradients, glow halos, rim light,
  texture, hatching, speckles, scratches or grime.
- Medium-low detail, matched to the scrap rat at the same size.
- Keep it simple: one silhouette idea, one dominant colour family, one small accent.

## The world

A western nuclear wasteland on an alien planet under a harsh star. The people are wasteland
outlaws in western gear made from salvage: cowboy hats, dusters, bandanas, ponchos, goggles,
homemade guns and blades. Do not copy any film, game or comic character, costume, mask,
vehicle or prop.

## 1 new creature

| id | Name | Body | Signature part = the move | Face / pose | Colour + accent | Height |
| --- | --- | --- | --- | --- | --- | --- |
| `crystal_grazer` | 晶角兽 Crystal Grazer | An invented four-legged grazer: a big hunched shoulder hump, a short heavy head, thin strong legs, a stubby tail. Not a boar, rhino or bull. | One large flat crystal horn rising from the brow, cut into three or four flat facets with no sparkle. Hook: lowers its head for a turn, then a big charge the player can stun. | Small hard eyes under a heavy brow, head low, calmly dangerous | Rust-ochre hide; mint crystal horn | ~150 px, the heavy of the act |

## 7 members of the Scorched (焦民)

The Scorched are one gang of humanoid aliens. Their shared look is ashen blue-grey skin, long
faces with long chins, narrow yellow eyes, and lean, long-limbed bodies with big hands and feet.
They have no animal parts and no extra limbs. The player should recognise any of them as
Scorched before noticing the outfit.

Each one wears one outfit made of one or two large colour blocks, at most one head item and one
prop, nothing more. Colours differ so that no two members share a dominant colour.

### Drifters (4)

| id | Name | Outfit + head item | The one prop = the move | Attitude / pose | Colour + accent | Height |
| --- | --- | --- | --- | --- | --- | --- |
| `fire_gargler` | 吞火客 Fire Gargler | A long split duster; a bandana pulled down under the chin | A fuel tank on his back with one hose to his mouth. Hook: spits a short jet of fire (Burn) and singes himself a little. | Cocky grin, cheeks puffed, ready to spit, one hand on the hose | Rust-red duster; red tank | ~195 px |
| `napping_gunslinger` | 打盹枪手 Napping Gunslinger | A long coat; a wide-brimmed cowboy hat tipped over his eyes | A long homemade rifle across his lap. Hook: asleep for two turns unless hit, then wakes and fires hard. | Sitting slumped on a low crate, legs stretched out, arms folded, one yellow eye peeking from under the brim | Ochre coat and hat; steel-grey rifle | ~150 px seated |
| `dish_scavenger` | 碟盾拾荒者 Dish Scavenger | A short jacket and wrapped forearms; flat welding goggles on the forehead | A cracked satellite dish worn on one arm as a round shield, held in front. Hook: hides behind the dish (Block) and throws scrap over it. Not a car door. | Crouched behind the shield, peering over its rim with a sly smirk | Olive jacket; pale dish | ~170 px |
| `star_preacher` | 星光传道者 Star Preacher | A long plain robe-coat to the ankles; a tall narrow hood | A caged lantern on a short chain holding a radioactive rock, raised high. Hook: preaches the Star; the player gets Weak, his allies get stronger. Not a staff. | Tall and upright, lantern lifted, eyes half-closed in smug devotion, free hand open toward the player | Bleached bone robe; cyan rock | ~205 px |

### Raiders (3), the Borderlands-psycho energy

These three are the gang's foot soldiers: wiry, shirtless or nearly so, hunched and springy,
grinning like they enjoy this far too much. Their faces stay visible because the grin is the
joke. Wild eyes are welcome here; gross bodies are not.

| id | Name | Outfit + head item | The one prop = the move | Attitude / pose | Colour + accent | Height |
| --- | --- | --- | --- | --- | --- | --- |
| `scorched_cutter` | 焦民砍手 Scorched Cutter | Bare wiry torso, baggy dark trousers; one hazard-yellow war-paint stripe across the eyes | A long crude machete cut from a car leaf spring. Hook: the basic grunt; plain melee hits. | Crouched low, knees bent, blade cocked behind his head, manic grin, tongue between the teeth | Charcoal trousers; yellow face stripe | ~175 px |
| `scorched_boomer` | 焦民爆破狂 Scorched Boomer | A sleeveless hazard-orange vest; welding goggles over the eyes | A dented fuel drum held over his head with a lit fuse on top. Hook: if not killed within a few turns, he blows himself up for big damage. | Up on his toes, arms high, giggling, the fuse sparking | Hazard-orange vest; red drum with a small yellow fuse spark | ~190 px with the drum |
| `scorched_runt` | 焦民小矮子 Scorched Runt | A short poncho; a cowboy hat far too big for him | A blunderbuss-style scattergun as long as he is tall. Hook: small and fast, fires twice. | Feet planted wide, the gun braced on his hip, the hat brim sitting on his nose, a fierce little snarl | Dusty indigo poncho; brass gun | ~95 px, the smallest Scorched |

## Appeal checks

Regenerate an enemy, up to three tries, if any of these fails:

- **Menacing first:** at a glance it looks like something you would fight, not something you
  pity.
- **No ugly-for-ugly's-sake:** no drool, no rotten or missing teeth, no sagging bellies or
  breasts, no warts, no comb-overs, no old-age jokes, no pyjamas or housecoats. Raiders may look
  crazed through the grin and pose, never through a gross body.
- **Not an Earth animal:** the grazer cannot be named as a real species.
- **Not an Earth person:** each Scorched reads as Scorched (skin, face, build) before the outfit.
- **Western wasteland:** each person has at least one western cue made from salvage: a hat, a
  duster, a bandana, a poncho or a homemade gun or blade.
- **Not Borderlands:** no psycho masks, buzz axes or that game's outfits, logos or colours.
- **Simple:** count what a Scorched wears and holds. More than the outfit, one head item and one
  prop means it is too busy, so remove the extra.
- **Style match:** beside the scrap rat at the same scale, the line weight, flatness and detail
  look like one artist drew both.
- **Silhouette:** filled solid black, each of the seven is told apart from the others.
- **Battle size:** shrunk to half size, the face mood and the prop still read.

## Format of each frame

- **File:** `docs/art/enemy-concepts/2026-12-03-r2/<id>.png`.
- **Canvas:** 256 × 256 PNG with a transparent background.
- **Facing:** left, toward the player.
- **Ground line:** feet, crate or hooves at y = 250 to 252, with at least 6 px margin at the
  left, right and top.
- **Pose:** the planted rest pose, frame 0 of a future attack.
- **No shadow, floor, scenery, text, UI or effects.** The boomer's small fuse spark is the only
  exception. Clean alpha with no white fringe.

## Lineup sheet

Deliver `docs/art/previews/2026-12-03-wasteland-roster-r2-lineup.png` on flat white, at the same
scale on one ground line: the three approved enemies (rat, lizard, hound), the three kept ones
(scorpion, buzzard, mole), then the eight new ones. Use two rows. No labels.

## Deliver

- The 8 PNGs in `docs/art/enemy-concepts/2026-12-03-r2/`.
- The lineup sheet.
- A short report at `docs/handoffs/2026-12-03-codex-wasteland-roster-r2-report.md`: one line per
  enemy and the number of tries.

Static frames only: no SpriteCast animation in this round. Do not touch
`battle_scene/assets/images/enemies/`, `content/` or any game data. The owner reviews the lineup
first.
