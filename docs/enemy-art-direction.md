# Enemy Art Direction

**Status:** Active brief for the enemy roster redesign and its attack art
**Reference board:** `docs/art/external-references/rick-morty-s3e2-wasteland/reference-board.png`
**Frame guide:** `docs/art/external-references/rick-morty-s3e2-wasteland/README.md`

## Direction

The new enemy designs belong to a planet exposed to intense radiation from
its star. The physical details of that radiation are still open. The external
study frames establish the intended adult TV-cartoon linework, flat color
separation, body variety, costume economy, and comedic face acting. They are
reference-only: every production enemy must be an original design and may not
copy a visible character, costume, mask, vehicle, prop, location, or exact
composition.

The rejected July 24 batch is not a visual reference. Do not preserve its
randomized anatomy, object-with-legs bodies, floating abstract shapes, or
name-literal designs when rebuilding enemies.

## Population Mix

**Owner direction, 2026-12-03.** Western wasteland is the visual reference for
enemies. Act 1 features wildlife and a few people with strange habits. Act 2
reaches a small wasteland village. Its green-skinned mutant inhabitants have
ordinary human proportions and facial features. Distinguish the people the
player talks to by their age, expression and western frontier clothing.

Animals need a coherent body from head to feet and tail where appropriate.
Let the distinctive body part help explain the attack, as the lizard's throat
does. Use salvage details where a character uses or wears them.

### Roster for the static design pass

| Subject | Design decision |
| --- | --- |
| Scrap Rat, Cinder Gullet and Riot Hound | The three approved animal designs. Use the [original white Riot Hound](../battle_scene/assets/images/enemies/riot_hound/attack/riot_hound_attack_0.png) with rust-colored patches, a red muzzle strap and one shoulder pad. |
| Ash Warden (灰烬守望者) | The owner confirmed the orange mask and red crystal staff as the Boss design to retain. Use the existing art for this reference. |
| Blast Beetle | Restore the [exact R4 painting](../battle_scene/assets/images/enemies/blast_beetle/attack/blast_beetle_attack_0.png) for the three-turn self-destructing beetle. Its raised orange abdomen carries dark transverse bands. |

Review the transparent game frames on the act-one battlefield at combat scale. The [enemy editor](catalog_html/enemy-editor.html)
documents the playable roster, encounter pools and current actions.

## Identity Rules

Review new enemies beside the rat, lizard and white Riot Hound at battle size.
Scrap Rat's hunched back, jutting teeth and glaring green eye sell
its temper in the rest pose. Cinder Gullet stays low and heavy-lidded while
its orange throat swells when it attacks. The full historical roster supplies the project's
shared linework and cel-colour reference.

The [2026-12-02 roster review](art/2026-12-02-rust-town-enemy-roster-review.md)
records the act-one lobber consolidation and the earlier assessment of the
playable roster.

- Design from combat role and survival occupation, not from the current enemy
  name. The name is an asset-routing label, not an image prompt.
- Start from a stable, recognizable body category. Add at most one strong
  mutation, malfunction, prosthetic, or salvage-tech idea.
- Give each wilds human a recognizable odd habit that reads in a still pose.
  Where a mask is useful, keep the posture and
  proportions distinctive enough to identify its wearer.
- Give each identity one readable silhouette, one dominant color family, and
  one small high-contrast accent.
- For village residents and other equipment users, choose a few large
  wasteland cues such as a broad torn garment, crude mask or
  bucket helmet, tire rubber, car-body scrap, cloth wraps, respirator,
  improvised tool or weapon, radiation burn, faded hazard color, damaged
  utility pack, or shelter salvage. These cues must read as large silhouette or
  color-block decisions rather than a collection of small accessories.
- Comedy comes from expression, posture, proportions, social role, or a
  malfunction. It does not come from arbitrary extra limbs or grotesque body
  horror.
- Keep detail at medium-low density: broad flat fills, sparse seams, one broad
  shadow, and only the lines needed to explain the form. Do not simulate
  wasteland wear with rust speckles, scratch fields, rivet rows, layered
  straps, pouch clusters, or surface grime; the world identity must survive
  after all of that noise is removed.
- Enemies face left in combat and remain readable over the active battle
  background at gameplay scale.

## Reject

- Random floating blobs, abstract capsules, appliance bodies with legs, or
  unrelated objects combined only to appear strange.
- Half-human/half-animal bodies, grotesque mutations, excessive limbs, gore, or
  horror-first silhouettes.
- Handsome generic soldiers, polished fantasy armor, realistic military gear,
  dense hard-surface mechs, or high-detail rendered metal.
- Literal illustrations of an enemy's English name.
- Copies of any franchise character, costume, mask, prop, vehicle, location,
  or scene composition from the study frames.

## Attack Animation

**New designs.** The current pass delivers static poses for silhouette and
scale review. After a design is approved, use SpriteCast for an eight-frame
attack. Give the attack one readable contact. A surviving attacker recoils
and returns to its approved rest pose. Defer dedicated defense animation. Enemies
that gain Block retain the action and its existing shield feedback.

**Current game.** Sixteen enemies use four-frame attacks. Rust Titan and the
three first-act elites use Godot skeletal meshes. Armored Patrol leads with
its shield and hammer, Chrome Warden raises its reflective armor, and Siege
Breaker braces its cannon. Each local `rig.json` binds its frame-zero painting
to its joints. The static design pass leaves these presentations in place.
[Production battle tests](../tests/enemy_rig_battle_test.gd)

Keep the body translation small. Feet, wheels, treads, or the main base remain
stable. Do not add a full-frame charge, repeated strike, exaggerated jump,
large slash trail, dust cloud, or separate impact burst. Runtime flash, shake,
numbers, audio, and combat-feedback FX provide the weight.

Do not generate a separate enemy idle loop by default. Frame 0 is the production
rest pose unless a dedicated idle is explicitly requested and wired.

## Review Gate

Review the static design first:

1. `reference-board.png` for grounded world fit and character readability;
2. Scrap Rat, Cinder Gullet, the white Riot Hound and neighboring enemies for silhouette, body size
   and dominant-color separation;
3. the active battle background at gameplay scale.

Once the static pose is approved, review the eight-frame attack at game
speed for one readable contact. Check the return to the same ground line
for attacks the enemy survives.

The pose should communicate how this creature moves or how this person
behaves before the player sees an intent icon.
