# Documentation Map

Start here after cloning the repository.

## Current sources of truth

1. `AGENTS.md` — concise operational entry point.
2. `docs/project-rules.md` — non-negotiable architecture, asset, UI07, and art rules.
3. `docs/art-style-reference.md` — approved visual language and production exemplars.
4. `docs/enemy-art-direction.md` — current non-boss enemy silhouette, palette, and attack-motion direction.
5. `docs/art/external-references/rick-morty-s3e2-wasteland/README.md` — approved external study board and non-copying rules.
6. `docs/PRD.md` — current product scope, systems, roadmap, and known debt.
   The setting and the coming ship-base redesign are in
   `docs/superpowers/specs/2026-11-26-sci-fi-colony-setting-design.md`.
7. `docs/PROJECT_STRUCTURE.md` — scene, script, data, and asset map.
8. `docs/conventions/` — implementation contracts and coding conventions.

9. `docs/handoffs/` — prompts for Codex and its reports. Still in use:
   `2026-11-14-codex-ui-art-handoff.md` (the style bible), the Bill model-sheet prompt and
   the 2026-12-03 wasteland roster rounds. Finished hand-offs are removed; git history
   keeps them.
   Small UI icons are
   no longer Codex work: they are SVG source in `tools/svg_icons/` (see
   `docs/conventions/ui-code.md`).
10. `docs/superpowers/specs/` and `docs/superpowers/plans/` — designs still being
    built on: the colony setting, the laser charge kit and the ship base. Completed
    phase plans were removed on 2026-12-03 and remain in git history.
11. `docs/building-screens-functions.md` — what each base building screen does today (Chinese); current until the ship base lands.
12. `docs/steam-demo-build.md` — Windows demo export preset, Steam App ID placeholder and the demo scope.
13. `docs/asset-spec-status-icons.md`, `docs/asset-spec-tool-icons.md` and `docs/asset-spec-equipment-shells.md` — runtime contracts for the status icons, tool icons and generic equipment art.
14. `docs/reviews/sts2-ui-reference.md` — Slay the Spire 2 UI reference notes.

## Generated references

`docs/catalog_html/` is generated from game JSON and translations by
`tools/gen_catalog_html.py`. Never hand-edit its HTML. Regenerate it after card,
enemy, relic, equipment, tool, event, affix, or keyword changes.

Apart from the dated specs and plans above, the documentation tree contains
current contracts only. Delivery reports, superseded ADRs and tombstone documents
are not retained, and a hand-off is deleted once its work is done.
