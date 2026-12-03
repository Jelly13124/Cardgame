# Codex job: wasteland roster round 3 (2026-12-03)

Paste everything below the line into Codex. Round 2 is
[2026-12-03-codex-wasteland-roster-r2-report.md](2026-12-03-codex-wasteland-roster-r2-report.md).

Owner review of round 2:

- **Good:** Scrap Rat, Riot Hound, Cinder Gullet. **Fine:** Bald Buzzard, Sinkhole Mole.
- **Redesign the scorpion** as a new scorpion.
- **Drop:** Napping Gunslinger, Crystal Grazer (no clear purpose).
- **No satellite-dish shield.**
- **Redraw all the Scorched** and add two new ones. They should look crazy, like Borderlands'
  psychos. Round 2 was ugly (bare blue-grey faces), too plain, not western enough and not crazy.
- **The Boomer's bomb must be visibly lit.** The burning fuse is what makes him worth killing.
- **Whole roster:** darker and more muted, following Slay the Spire 2's monsters.

---

You are drawing round 3 of the act-one wasteland enemies for this Godot card game: one scorpion
and seven members of the Scorched raider gang. Work without stopping to ask. If an enemy still
fails the checks after three tries, keep the best attempt, note it in the report and go on.

## What to change from round 2

1. **Crazy.** The Scorched are wasteland lunatics. Every one must look unhinged at a glance:
   crouched, twitchy, lopsided poses, wild staring eyes, a cackle or a scream, hair sticking out
   from under the mask, crude war paint, gear worn wrong. Round 2 looked calm and posed.
2. **More detail on people.** Match the earlier humanoid enemies: layered western wasteland gear,
   a few patches, cloth wraps, a strap or pouch, one scrap armour piece, boots with folds.
   Animals stay as plain as the rat.
3. **Masks, not bare faces.** Round 2's bare blue-grey faces were ugly. Faces sit behind gas
   masks, goggles, bandanas, sack hoods or welded visors. Madness shows through wide eyes behind
   the lenses, a crude grin painted on the mask, a mouth open in a cackle or the pose.
4. **Western wasteland.** Every person has at least two western cues built from salvage: a
   battered cowboy or preacher hat, a duster, a poncho, a bandana, a gun belt, chaps or spurs.
5. **Muted palette.** Low-saturation dusty browns, maroons, olive, slate and bone, like the
   earlier roster and Slay the Spire 2's monsters. One muted accent per enemy. No bright primary
   colours and no candy colours.

## Attach as image references

Attach three, chosen by subject. Never attach images from Slay the Spire 2, Borderlands or any
other game.

- **For the scorpion:**
  - `battle_scene/assets/images/enemies/scrap_rat/attack/scrap_rat_attack_0.png`
  - `battle_scene/assets/images/enemies/ember_wisp/attack/ember_wisp_attack_0.png`
  - `battle_scene/assets/images/enemies/riot_hound/attack/riot_hound_attack_0.png`
- **For the seven Scorched:**
  - `battle_scene/assets/images/enemies/wasteland_killer/attack/wasteland_killer_attack_0.png`
  - `battle_scene/assets/images/enemies/rust_brute/attack/rust_brute_attack_0.png`
  - `battle_scene/assets/images/enemies/mortar_cart/attack/mortar_cart_attack_0.png`

The people references fix the detail level, the masks, the patches and the muted colour. The
animal references fix the plain creature treatment. Copy neither their designs nor their props.

## What the reference games teach (principles only, never copy)

- **Borderlands' psychos and bandits:** the main reference for the Scorched. They are wiry,
  hunched, springy maniacs who hold a crude weapon like a toy and seem to enjoy the fight far too
  much. They wear mismatched junk, crude spikes welded onto shoulder plates, hand-painted symbols,
  and body paint. The melee grunt screams, the bomber giggles and the chain raider cackles mid-hop.
  Take that energy and attitude only. No psycho masks, buzz axes, outfits,
  logos, symbols or colours from that game.
- **Slay the Spire 2's Ruby Raiders:** a bandit gang shares one material and colour, and each
  member is told apart by weapon and silhouette. The Scorched work the same way: all wear a
  **faded brick-red rag** somewhere as the gang mark.
- **Slay the Spire 2's creatures:** one strong body shape, one oversized dangerous part, and a
  muted, slightly dark palette with a single accent.

## Style

- One confident near-black outline, slightly wobbly, thicker outside than inside.
- Flat cel fills, one broad shadow tone per material. No gradients, glow halos, rim light,
  texture, hatching, speckles, scratches, grime or rivet rows.
- Scorpion: medium-low detail, matched to the rat. People: matched to Wasteland Killer and
  Rust Brute.

## 1 creature

| id | Name | Body | Signature part = the move | Face / pose | Colour + accent | Height |
| --- | --- | --- | --- | --- | --- | --- |
| `glowtail_scorpion` | 辉尾蝎 Glowtail Scorpion (redesign) | Still a scorpion, but chunky and menacing instead of spindly: a broad armoured body, thick legs, two heavy pincers held up like a boxer's fists, a thick segmented tail arched high over the back. Round 2's version was thin, small and candy-purple. | A swollen radioactive stinger bulb at the tail tip, the largest single shape after the body. Hook: its sting makes the player Vulnerable. | Two mean little eyes under a heavy brow plate, a twisted grin, the tail cocked to strike | Dusty sand-umber carapace with darker bands; muted acid-yellow bulb | ~125 px |

## 7 Scorched (焦民)

Raiders of the act-one wilds, of ordinary human build with a cartoon tilt (big boots, big hands,
rubbery limbs), drawn like the earlier humanoid enemies. Faces are covered: show only the eyes
behind lenses, a brow, or a mouth opened in a cackle below a half mask. Each wears the faded
brick-red gang rag somewhere visible. Give each 4 to 7 purposeful salvage details (patches,
wraps, a strap, a pouch, a crude welded spike, painted marks, a buckle), placed as clear shapes,
not as clutter.

| id | Name | Outfit and gear | Weapon = the move | Madness / pose | Colours + accent | Height |
| --- | --- | --- | --- | --- | --- | --- |
| `fire_gargler` | 吞火客 Fire Gargler | Tall and lanky. A long scorched, patched duster to the shins, a battered wide-brim hat with a burnt hole, a gas mask with a short nozzle, a dented fuel tank on his back with one hose to the mask, the gang rag on one arm | The mask nozzle, already dribbling a small flame. Hook: breathes a short jet of fire (Burn) and singes himself a little. | Swaying, head tilted far to one side, hugging the hose like a pet, staring eyes behind the mask lenses | Dusty maroon duster, tan hat, dull brass tank; small muted-orange flame | ~200 px |
| `drum_brute` | 油桶铁汉 Drum Brute (replaces the dish scavenger) | Big and broad. A cut-open oil drum worn as body armour with arms and head poking out, crude spikes welded to its rim, a welder's mask with one cracked lens, the gang rag tied round the drum, patched trousers, huge boots | The drum itself. Hook: ducks down into it (Block), then slams the player with its spiked rim. | Hunched, bouncing on his heels, banging his fists on the drum like a gorilla | Rust-brown drum, olive trousers; gang-rag red | ~180 px |
| `star_preacher` | 星光传道者 Star Preacher | Tall and gaunt. A long dark frock coat, a wide flat-brimmed preacher hat, round dark goggles, a bone-white collar band, a string of bottle caps worn as a rosary, the gang rag at the wrist | A caged lantern on a chain holding a radioactive rock. Hook: preaches the Star; the player gets Weak, his allies get stronger. No staff, no cloak: he must not look like the Ash Warden boss. | Mid-sermon frenzy: mouth wide open shouting, swinging the lantern over his head, the other hand clawing at the sky | Charcoal-brown coat, bone collar; muted teal rock | ~205 px |
| `scorched_cutter` | 焦民砍手 Scorched Cutter | Wiry. Bare arms streaked with war paint, a sleeveless patched leather vest, a scrap pauldron with welded spikes strapped across the chest, goggles over a bandana with a crude grin painted on it, wild hair sticking up, leather chaps, knee wraps, boots | A long jagged machete cut from a car leaf spring, with a cloth-wrapped grip. Hook: the basic grunt; plain melee hits. | Crouched low and springy, blade cocked behind his head, free hand clawing toward the player, screaming | Dusty brown leather, dark trousers; red bandana | ~175 px |
| `scorched_boomer` | 焦民爆破狂 Scorched Boomer | Lean. A faded hazard vest over a long-sleeve shirt with rolled cuffs, a leather aviator cap with cracked goggles pushed down, a bandana around the neck, cargo trousers with patched knees, a coil of fuse wire on the belt | A big round cartoon bomb hugged to his chest with both arms, its **fuse lit and burning**: a bright spark at the tip and a short curl of smoke, the clearest accent on the whole figure. Hook: if not killed within a few turns, he blows himself up for big damage. Keep the bomb in his arms, never strapped to his body. | Giggling hysterically, up on his toes, cuddling the bomb, eyes huge behind the goggles | Faded mustard vest, dark iron bomb; bright orange fuse spark | ~185 px |
| `scope_lunatic` | 瞄镜疯子 Scope Lunatic (new) | Skinny and stooped. A long torn duster, a cowboy hat pushed back, a leather eyepatch on one eye and a huge brass monocle-lens strapped over the other, a bandana over the mouth, an ammo bandolier, patched boots | A very long homemade rifle with a cracked telescope tied on as a scope. Hook: spends a turn aiming, then a heavy shot the player can stun. | Crouched, cheek pressed to the rifle, the one magnified eye enormous and staring, shoulders shaking with silent laughter | Dusty slate-blue duster, tan hat; muted brass lens | ~180 px |
| `chain_hooker` | 钩链疯子 Chain Hooker (new) | Wiry and long-armed. A poncho cut into ragged strips, a sack hood with eye holes and stitched seams, a cowboy hat jammed on top of the hood, wrapped forearms, a belt of rattling bottle caps, leather chaps | A rusty meat hook on a long chain, swung in a loop over his head. Hook: lashes the player and makes them Frail. | Spinning the chain, one leg raised mid-hop, head thrown back cackling | Dusty olive poncho, bone sack hood; dull iron hook | ~185 px |

## Checks

Regenerate an enemy, up to three tries, if any of these fails:

- **Crazy:** at a glance each Scorched looks unhinged and dangerous. A calm, posed or tidy figure
  fails.
- **Detail level:** beside Wasteland Killer at the same scale, each Scorched carries a similar
  amount of gear and fold lines. If it looks plainer, add the listed gear; if it shows rivet rows,
  scratches or texture, remove them.
- **Faces covered:** no bare Scorched face. No drool, rotten teeth or gross bodies anywhere.
- **Lit fuse:** the Boomer's fuse spark is the first thing you see on him.
- **No satellite dish** anywhere.
- **Western wasteland:** each person shows at least two western cues.
- **Gang mark:** the brick-red rag is visible on every Scorched.
- **Muted palette:** beside the earlier roster no colour looks brighter or more saturated, except
  the Boomer's fuse spark. One muted accent per enemy.
- **Not Borderlands:** no psycho masks, buzz axes or that game's outfits or symbols.
- **Not Ash Warden:** the preacher reads as a frontier preacher, not a hooded staff mage.
- **Silhouette:** filled solid black, each of the eight differs from every other enemy in the
  lineup.
- **Battle size:** shrunk to half size, the weapon and the madness still read.

## Format of each frame

- **File:** `docs/art/enemy-concepts/2026-12-03-r3/<id>.png`.
- **Canvas:** 256 × 256 PNG with a transparent background.
- **Facing:** left, toward the player.
- **Ground line:** feet at y = 250 to 252, with at least 6 px margin at the left, right and top.
- **Pose:** the planted rest pose, frame 0 of a future attack.
- **No shadow, floor, scenery, text, UI or effects** other than the gargler's small flame and the
  boomer's fuse spark and smoke curl. Clean alpha with no white fringe.

## Lineup sheet

Deliver `docs/art/previews/2026-12-03-wasteland-roster-r3-lineup.png` on flat white, at the same
scale on one ground line, in two rows with no labels:

- Row 1: rat, lizard, hound, buzzard, mole, the new scorpion, then Wasteland Killer and Rust
  Brute for comparison.
- Row 2: the seven Scorched.

## Deliver

- The 8 PNGs in `docs/art/enemy-concepts/2026-12-03-r3/`.
- The lineup sheet.
- A short report at `docs/handoffs/2026-12-03-codex-wasteland-roster-r3-report.md`: one line per
  enemy and the number of tries.

Static frames only, no animation. Do not touch `battle_scene/assets/images/enemies/`, `content/`
or any game data. The owner reviews the lineup first.
