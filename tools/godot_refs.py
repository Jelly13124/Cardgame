"""Rewrite GDScript references to scripts and scenes from res:// paths to uid://.

A uid:// reference survives moving the file (as long as its .uid sidecar or
scene header moves with it), so later directory reorganisations do not break
preloads. The original path is kept as a trailing comment for readability.

Usage (from the project root):
    python tools/godot_refs.py convert [--dry-run]
    python tools/godot_refs.py check

What is converted:
  * preload("res://...gd|tscn") / load(...) literals, including a preload( whose
    argument sits on the next line;
  * a literal passed directly to change_to(), change_scene_to_file(),
    load_threaded_request() or ResourceLoader.exists();
  * `const NAME := "res://....gd|tscn"` when NAME is only used by those calls
    or by load()/preload().
Never converted: `extends "res://..."` (Godot 4.6 has no uid support there),
comments, comparisons (`scene_file_path == "res://..."`), concatenated,
formatted or array-held paths, constants that are also read as text, and lines
marked `# path-ok: <why>` (e.g. tests that read a script's source text).

`sync-comments` rewrites the trailing `# res://...` comment after each
"uid://..." literal to the file's current path, so comments stay truthful
after files move.

`convert` is all-or-nothing: if any reference has no uid it reports them and
writes nothing (exit 1). `check` lists remaining path references (exit 1).
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

DEFAULT_DIRS = ["autoload", "battle_scene", "core", "run_system", "tests"]
PATH_TEXT = re.compile(r'res://[^"%+]+\.(?:gd|tscn)')
SCENE_UID = re.compile(r'^\[gd_scene[^\]]*\buid="(uid://[a-z0-9]+)"')
LOAD_CALL = re.compile(r'(?:pre)?load\(\s*$')
# Calls that accept a uid:// scene/script reference as their argument.
RESOURCE_CALLS = (
    r'(?:(?:pre)?load|ResourceLoader\.exists|change_to|change_scene_to_file'
    r'|load_threaded_request|load_threaded_get_status|load_threaded_get)'
)
RESOURCE_CALL_ARG = re.compile(RESOURCE_CALLS + r'\(\s*$')
CONST_DECL = re.compile(r'^\s*const\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?::\s*\w+)?\s*:?=\s*"res://')


def build_uid_map(root: Path) -> dict[str, str]:
    """Map res:// paths of scripts (via .uid sidecars) and scenes (via header) to uids."""
    uids: dict[str, str] = {}
    for path in root.rglob("*"):
        rel_parts = path.relative_to(root).parts
        # Godot ignores hidden folders (.godot, .git, .claude/worktrees with a
        # copy of the project inside); a copy's uids would otherwise win here.
        if any(part.startswith(".") for part in rel_parts[:-1]):
            continue
        if path.name.endswith(".gd.uid"):
            target = path.with_name(path.name[: -len(".uid")])
            uid = path.read_text(encoding="utf-8").strip()
            if uid.startswith("uid://"):
                uids["res://" + target.relative_to(root).as_posix()] = uid
        elif path.suffix == ".tscn":
            with path.open(encoding="utf-8") as f:
                m = SCENE_UID.match(f.readline())
            if m:
                uids["res://" + path.relative_to(root).as_posix()] = m.group(1)
    return uids


def split_comment(line: str) -> tuple[str, str]:
    """Split a GDScript line into (code, comment) at the first # outside a string."""
    quote = None
    i = 0
    while i < len(line):
        ch = line[i]
        if quote:
            if ch == "\\":
                i += 2
                continue
            if ch == quote:
                quote = None
        elif ch in "\"'":
            quote = ch
        elif ch == "#":
            return line[:i], line[i:]
        i += 1
    return line, ""


class PathLiteral:
    """A top-level double-quoted string whose whole content is a script/scene path."""

    def __init__(self, start: int, path: str):
        self._start = start
        self.path = path

    def start(self) -> int:
        return self._start

    def group(self, _index: int) -> str:
        return self.path


def path_literals(code: str) -> list[PathLiteral]:
    """String tokens of `code` that are exactly a res:// script or scene path.

    Strings nested inside another string (e.g. a single-quoted source snippet
    that contains "res://...") are part of the outer token and never match.
    """
    found = []
    i = 0
    while i < len(code):
        ch = code[i]
        if ch in "\"'":
            j = i + 1
            while j < len(code) and code[j] != ch:
                j += 2 if code[j] == "\\" else 1
            content = code[i + 1 : j]
            if ch == '"' and PATH_TEXT.fullmatch(content):
                found.append(PathLiteral(i, content))
            i = j + 1
            continue
        i += 1
    return found


def _is_skipped(code: str, comment: str) -> bool:
    stripped = code.strip()
    return stripped == "" or stripped.startswith("extends") or "path-ok" in comment


def _const_only_loaded(name: str, lines: list[str], decl_index: int) -> bool:
    use = re.compile(r'\b' + re.escape(name) + r'\b')
    allowed = re.compile(RESOURCE_CALLS + r'\(\s*' + re.escape(name) + r'\s*[,)]')
    used = False
    for i, line in enumerate(lines):
        if i == decl_index:
            continue
        code, _ = split_comment(line)
        for m in use.finditer(code):
            used = True
            if not allowed.search(code[max(0, m.start() - 40): m.end() + 2]):
                return False
    return used


def _convertible(lines: list[str], index: int, code: str, match: PathLiteral) -> bool:
    path = match.group(1)
    before = code[: match.start()]
    if LOAD_CALL.search(before):
        return True
    if before.strip() == "":
        for j in range(index - 1, -1, -1):
            prev_code, _ = split_comment(lines[j])
            if prev_code.strip():
                return bool(LOAD_CALL.search(prev_code.rstrip()))
    after = code[match.start() + len(path) + 2:].lstrip()
    if RESOURCE_CALL_ARG.search(before) and after.startswith((")", ",")):
        return True
    decl = CONST_DECL.match(code)
    if decl and decl.end() - len('"res://') == match.start():
        return _const_only_loaded(decl.group(1), lines, index)
    return False


def _rewrite_line(line: str, replacements: list[tuple[str, str]]) -> str:
    ending = ""
    body = line
    for nl in ("\r\n", "\n"):
        if body.endswith(nl):
            body, ending = body[: -len(nl)], nl
            break
    code, comment = split_comment(body)
    paths = []
    for path, uid in replacements:
        code = code.replace(f'"{path}"', f'"{uid}"', 1)
        paths.append(path)
    note = ", ".join(paths)
    if comment:
        comment = comment.rstrip() + f" ({note})"
        return code + comment + ending
    return code.rstrip() + f"  # {note}" + ending


def iter_scripts(root: Path, dirs: list[str]):
    for d in dirs:
        base = root / d
        if base.is_dir():
            yield from sorted(base.rglob("*.gd"))


def convert(root: Path, dirs: list[str], dry_run: bool) -> int:
    uids = build_uid_map(root)
    pending: dict[Path, str] = {}
    missing: list[str] = []
    count = 0
    for script in iter_scripts(root, dirs):
        text = script.read_text(encoding="utf-8")
        lines = text.splitlines(keepends=True)
        changed = False
        for i, line in enumerate(lines):
            code, comment = split_comment(line)
            if _is_skipped(code, comment):
                continue
            reps = []
            for m in path_literals(code):
                if not _convertible(lines, i, code, m):
                    continue
                path = m.group(1)
                uid = uids.get(path)
                if uid is None:
                    missing.append(f"{script.relative_to(root).as_posix()}:{i + 1} {path}")
                    continue
                reps.append((path, uid))
            if reps:
                lines[i] = _rewrite_line(line, reps)
                count += len(reps)
                changed = True
        if changed:
            pending[script] = "".join(lines)
    if missing:
        print("No uid found for these references (nothing written):")
        for item in missing:
            print("  " + item)
        return 1
    if not dry_run:
        for script, text in pending.items():
            script.write_text(text, encoding="utf-8", newline="")
    print(f"rewritten {count} references in {len(pending)} files" + (" (dry run)" if dry_run else ""))
    return 0


def check(root: Path, dirs: list[str]) -> int:
    leftovers = []
    for script in iter_scripts(root, dirs):
        for i, line in enumerate(script.read_text(encoding="utf-8").splitlines()):
            code, comment = split_comment(line)
            if _is_skipped(code, comment):
                continue
            for m in path_literals(code):
                leftovers.append(f"{script.relative_to(root).as_posix()}:{i + 1} {m.group(1)}")
    if leftovers:
        print("Script/scene path references left (use uid:// or mark `# path-ok: <why>`):")
        for item in leftovers:
            print("  " + item)
        return 1
    print("refs: ok")
    return 0

UID_WITH_COMMENT = re.compile(r'"(uid://[a-z0-9]+)"(.*?)#\s*(res://\S+?\.(?:gd|tscn))(?![\w/.])')


def sync_comments(root: Path, dirs: list[str]) -> int:
    paths_by_uid = {uid: path for path, uid in build_uid_map(root).items()}
    updated = 0
    for script in iter_scripts(root, dirs):
        text = script.read_text(encoding="utf-8")
        lines = text.splitlines(keepends=True)
        changed = False
        for i, line in enumerate(lines):
            def fix(m: re.Match) -> str:
                nonlocal updated, changed
                current = paths_by_uid.get(m.group(1))
                if current is None or current == m.group(3):
                    return m.group(0)
                updated += 1
                changed = True
                return m.group(0).replace(m.group(3), current)
            lines[i] = UID_WITH_COMMENT.sub(fix, line)
        if changed:
            script.write_text("".join(lines), encoding="utf-8", newline="")
    print(f"updated {updated} comments")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("command", choices=["convert", "check", "sync-comments"])
    parser.add_argument("--root", default=".", help="project root (default: current directory)")
    parser.add_argument("--dry-run", action="store_true", help="convert: report without writing")
    parser.add_argument("--dirs", default=",".join(DEFAULT_DIRS), help="comma-separated directories to scan")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve()
    dirs = [d for d in args.dirs.split(",") if d]
    if args.command == "convert":
        return convert(root, dirs, args.dry_run)
    if args.command == "sync-comments":
        return sync_comments(root, dirs)
    return check(root, dirs)


if __name__ == "__main__":
    sys.exit(main())
