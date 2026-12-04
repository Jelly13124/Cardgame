# Agent Instructions

The short operational gate for agents. Visual rules live in `docs/art-direction.md`;
asset folders, naming and code rules in `docs/project-rules.md`; the documentation map in
`docs/README.md`.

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

## Art and UI gate

Read `docs/art-direction.md` before you draw, generate, wire or review any image,
sprite, card, icon or UI surface, or write a Codex art prompt. UI code also follows
`docs/conventions/ui-code.md`. The owner rulings that bind every such change:

- **The roster is the yardstick (2026-11-14).** Every image matches the 20-enemy roster
  redrawn on 2026-11-10 (commit `e8aa358`); when a written rule and the roster disagree,
  match the roster. Attach two or three roster frames to every generation job.
- **Setting.** Absurd corporate sci-fi: the company ship, its cards and Cowboy Bill are
  clean company tech with no patches, rust, tape or junk. Each run is one planet; planet 1
  is a western nuclear wasteland of invented wildlife and masked raiders, in a muted dusty
  palette, menacing first and funny second (2026-12-03).
- **Style.** Original flat 2D American-comic sci-fi-western TV-cartoon art: confident
  wobbly outlines, rubbery recognizable anatomy, flat cel colour, controlled medium-low
  detail. Never copy a franchise character, prop, location, logo or exact design.
- **Who draws what (2026-11-27).** Claude designs and draws all UI in code and SVG
  (`tools/svg_icons/`). Codex paints pictures: backgrounds, characters, enemies, cards and
  items, leaving every UI zone as calm surface with nothing clickable baked in.
- **Ask before re-scoping.** Change only the asset or screen the owner named; confirm
  before restyling approved UI or a whole category.
