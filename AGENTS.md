# Agent Instructions

Before changing art or UI, read `docs/project-rules.md` and
`docs/art-style-reference.md`. Those files are the source of truth; this file is
the short operational gate for agents.

## Code structure

- Follow `docs/conventions/architecture-layers.md`: `core/` holds rules only (no
  UI paths, no scene tree), `content/` holds data only, UI goes in `ui/`.
- Reference scripts and scenes with `preload("uid://…")  # res://path`; after
  moving files run `python tools/godot_refs.py sync-comments`.
- Every save goes through `core/save/save_io.gd`; tests that save use
  `tests/support/test_save_root.gd`.
- During development, use focused checks as needed. Run the full suite just
  before committing with `tools/run_tests.ps1` (or `tools/run_tests.sh`) and
  `GODOT_BIN` set. It must exit 0. Known bugs live in
  `tests/expected_failures.txt` — remove a line when its bug is fixed.
- Git (2026-12-03): `main` is the trunk. Do feature work on a short-lived branch
  off `main` and merge it back. Commit in small Conventional Commits
  (`feat(battle): …`, `art(enemies): …`, `docs: …`), one concern per commit;
  never a "checkpoint" commit that bundles unrelated UI, combat, content and art.
  Delete a branch and its worktree once merged. Preview videos and SpriteCast
  exports stay out of git (see `.gitignore`).

## Non-negotiable visual direction

- **Owner decision (2026-11-14):** every image in the game, AI-generated or not, follows
  the look of the 20-enemy roster redrawn on 2026-11-10 (commit `e8aa358`,
  `battle_scene/assets/images/enemies/*/attack/*_attack_0.png`). When a written rule
  and the roster disagree, match the roster. Attach two or three roster frames as image
  references when generating. The style bible and redraw list are in
  `docs/handoffs/2026-11-14-codex-ui-art-handoff.md`.

- **Setting (owner, 2026-11-26):** the game is absurd corporate sci-fi. The player is a
  disposable colony-company worker re-printed into new bodies; the base is the company
  ship and each run is one planet. For the new enemy designs (2026-12-02), a
  star exposes the planet to intense radiation. Act 1 is wild country populated
  mainly by mutated alien wildlife and a few people with strange habits. Act 2
  reaches a small wasteland village inhabited by humanoid aliens.
  **Owner, 2026-12-03:** the planet is a western nuclear wasteland. Its people wear
  western wasteland gear built from salvage (cowboy hats, dusters, bandanas, ponchos,
  goggles), mostly masked. Enemies are menacing first and funny second, in the manner of
  Slay the Spire 2's creatures, Griftlands' people and Borderlands' raider psychos:
  invented species and masked raiders, never Earth animals or grubby Earth people.
  The palette is muted and dusty. Animals stay plain; people carry the detail of the
  earlier humanoid roster. See `docs/enemy-art-direction.md`.
  Ship and base art is clean, mass-produced corporate sci-fi:
  rounded light panels, glow strips, screens, few objects; **no patches, rust, tape or
  junk on the ship.** See `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`.
- Use original, simple flat 2D American-comic sci-fi-western TV-cartoon art.
- Use a Rick-and-Morty-style adult sci-fi TV-cartoon visual language: confident
  wobbly outlines, rubbery but recognizable anatomy, off-kilter proportions,
  expressive comedy faces, flat cel colors, and controlled medium-low detail.
- Never copy franchise characters, props, locations, logos, or exact designs.
- **High-tech player side (owner, 2026-11-29):** cards and the hero belong to the company and
  are clean company tech, like the ship. Cowboy Bill is a company robot that still dresses
  as a cowboy: one orange eye, hat with star, red scarf and a company laser pistol, with no
  patches or rust (redrawn 2026-11-30; see `docs/art-style-reference.md`).
- On planet art, use expressive eye marks and sparse alien background lines.
  On worn clothes or salvage, add a few purposeful dents, seams, patches,
  crooked joints or cables. Do not simplify into clean
  corporate vector art, preschool illustration, or generic children's-book art.
- Reject painterly concept art, realistic lighting, dense metal panels, rivets,
  scratches, hatching, grunge, tiny debris, material texture, and over-rendering.
- The current illustrations under `battle_scene/assets/images/cards/player/`
  are the approved collective card-art reference set for line weight, composition
  variety and detail level (not for their desert backgrounds, retired 2026-11-29).
  Compare several cards; do not turn one card into a template for every
  illustration. Follow the recurring majority look, not an isolated outlier.

## Enemy-art gate

- Read `docs/enemy-art-direction.md` before changing the enemy roster or its art.
- Use `docs/art/external-references/rick-morty-s3e2-wasteland/reference-board.png`
  only as a study board for grounded nuclear-wasteland population design of planet 1
  enemies,
  silhouette variety, line treatment, and color separation. Never copy a
  character, costume, mask, prop, vehicle, location, or composition from it.
- Start from a recognizable humanoid, complete animal, or functional salvage
  machine. Reject random blobs, object-with-legs bodies, abstract capsules,
  half-human/half-animal designs, and arbitrary extra anatomy.
- Use Scrap Rat, Cinder Gullet and the original white, spotted Riot Hound to judge
  new nuclear-wasteland sprites at battle scale. Ash Warden is the retained
  orange-masked Boss with the red crystal staff. The current wildlife roster
  and the selected orange-banded beetle are in `docs/enemy-art-direction.md`.
  Bald Buzzard, Sinkhole Mole and Glowtail Scorpion play in Act 1 with 24-frame
  SpriteCast attacks; the scorpion keeps its poisonous sting while its redraw is
  in review. The other round-1 designs were dropped on 2026-12-03, and the Scorched
  raiders are still concepts. Use the registered frame zero at rest and the contact
  index in each attack's `timing.json`. Keep the base planted through a single contact. Block retains
  its existing feedback. The earlier roster uses four-frame attacks and four rigs.

## Card-art gate

- Output is a `512x320` landscape PNG with no text or UI baked in.
- Use one primary action, one clear subject and at most one target.
- Build the background from three-to-seven large flat shapes plus sparse alien marks.
- Small paired action accents such as one muzzle flash plus one impact star are allowed.
- Keep Cowboy Bill out of card art (owner, 2026-11-27): show the object, effect or a
  roster enemy. At most a robot hand or forearm may enter from the frame edge; never
  his face, hat, eye or body.
- Card art follows Slay the Spire 2's card portraits (owner, 2026-11-29): the subject is the
  hero's own weapon, robot hand or effect in a diagonal close-up, on an abstract colour field
  of flat bands and swooshes (attack red, skill teal-blue, power indigo-purple). No location
  (no desert, lab or sky) and no stand-in target. The whole deck was redrawn this way on
  2026-11-30 (`docs/handoffs/2026-11-29-codex-full-deck-bill-report.md`).
- If the image contains dense rocks, debris clouds, scratches, texture, hatching,
  realistic mechanical panel lines, or cinematic rendering, reject and regenerate.

## UI gate

- **Approved 2026-11-30:** the bureau HUDs, five ship rooms, warehouse and employee
  file use the approved concept layouts. Codex may implement these interfaces with
  native controls and original SVG. Room paintings remain separate from input and
  localized content. The shared HUD materials live in `ui/common/theme/bureau_hud.gd`.
- **Art split (owner, 2026-11-27):** Claude designs and draws all UI: buttons, keys,
  panels, plaques, screens, bars, frames and their press/hover feedback, in code and SVG
  (`tools/svg_icons/`). Codex paints the pictures: room and scene backgrounds, window and
  planet views, characters, enemies, and card and item illustrations. A Codex painting
  leaves every UI zone as calm wall or console surface; never bake a button, screen,
  plaque or label into it. Anything clickable is its own layer so it can react.

- Use light borders, flat fills, sparse lines, and clear hierarchy. Panels are paper,
  painted scrap plate, or canvas, drawn in the enemy-roster style (see the 2026-11-14
  handoff). No generic dark slab panels, rivet fields, or heavy bevels.
- The shared `ui/common/run_top_bar.gd` is persistent on every in-run screen.
  Map, battle, event, rest, card-upgrade, deck, reward, and shop content begins
  below its full `BAR_HEIGHT`. Scene art may continue behind the transparent relic
  shelf from `PAGE_ART_TOP`; never hide, duplicate, or paint over the run top bar.
- In battle, hand cards that can be played show a constant outline that hugs the
  card shape: it is a state cue (STS2 style) and disappears as soon as the card
  cannot be played. Every other card preview shows only the card normally; its
  close outline appears only for hover/focus/selection feedback. Never ship a
  decorative glow frame or a large empty holder around a card.
- Layout rhythm may reference another game, but do not copy its rendered materials,
  assets, fonts, or ornamental chrome.
- Text on cream paper panels and on secondary buttons uses the ink tokens
  (`T.PANEL_INK`, `PANEL_INK_SOFT`, `PANEL_HEADER`), never the gold or cream text that
  is meant for dark surfaces.
- The main menu uses ship console keys (owner, 2026-12-02). The four primary keys
  rest navy with mint lettering. New Game's whole keycap turns yellow on hover or
  visible keyboard focus. Contact Us and How to Play share the bottom-right corner.
  The bridge and menu use `ui/common/ship_console_key.gd`. Save management opens from New Game,
  and language selection lives in the shared two-column Settings overlay. See
  `docs/conventions/ui-code.md`.
- Small UI icons (top bar, currency, glyphs) are SVG source in
  `tools/svg_icons/gen.py`. Change the script and re-render them; never hand-edit
  those PNGs or queue them for Codex. Map node icons are not part of this: they keep
  their hand-drawn art (owner, 2026-11-25). Exception (owner, 2026-11-27): the scrap
  currency icon and the five ship room tab icons looked crooked as SVG and are Codex art
  (handoff section L); the script no longer writes them. Enemy intents are Codex art again
  (owner, 2026-11-29): Codex's icon set from commit `30085e8`, with a plain Slay-the-Spire-style
  blue shield for block; the script no longer writes them either. See
  `docs/conventions/ui-code.md`.
