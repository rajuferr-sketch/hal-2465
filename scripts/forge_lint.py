#!/usr/bin/env python3
"""ECC-Forge structural linter.

Parses every YAML and JSON file in the repository so malformed
frontmatter or broken config never lands on main.

Usage:
    python3 scripts/forge_lint.py             # lint both YAML and JSON
    python3 scripts/forge_lint.py --yaml       # YAML only
    python3 scripts/forge_lint.py --json       # JSON only

Skips: node_modules, .git, catalog (generated), files > 10 MB.
Exit code 1 when any file fails to parse; failures are listed on stdout.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
SKIP_DIRS = {"node_modules", ".git", "catalog"}
MAX_SIZE = 10_000_000  # corpus fixtures and lockfiles can be huge


def candidates(suffixes: list[str]):
    for path in ROOT.rglob(f"*{suffixes[0]}"):
        if path.suffix.lstrip(".") not in [s.lstrip(".") for s in suffixes]:
            continue
        if any(part in SKIP_DIRS for part in path.parts):
            continue
        if path.stat().st_size > MAX_SIZE:
            continue
        yield path


def parse_mixed_frontmatter(text: str) -> list[dict]:
    """Parse multi-document files that alternate YAML frontmatter blocks with
    markdown prose bodies (the ECC "instincts" convention used by
    /instinct-import: prelude / --- / yaml / --- / prose / --- / yaml / ...).

    Returns the list of frontmatter mappings, or raises ValueError when the
    document is not a well-formed mixed file.
    """
    parts = re.split(r"^---\s*$", text, flags=re.MULTILINE)
    if len(parts) < 3:
        raise ValueError("not a mixed frontmatter document")
    blocks = parts[1::2]  # odd positions hold frontmatter between separators
    docs = []
    for block in blocks:
        if not block.strip():
            continue
        data = yaml.safe_load(block)
        if not isinstance(data, dict):
            raise ValueError("frontmatter block is not a mapping")
        docs.append(data)
    if not docs:
        raise ValueError("no frontmatter blocks found")
    return docs


def lint_yaml() -> list[str]:
    failures = []
    for path in candidates([".yaml", ".yml"]):
        try:
            list(yaml.safe_load_all(path.read_text(encoding="utf-8", errors="replace")))
        except yaml.YAMLError:
            # Fall back to the mixed frontmatter convention before failing.
            try:
                parse_mixed_frontmatter(
                    path.read_text(encoding="utf-8", errors="replace")
                )
            except (ValueError, yaml.YAMLError) as exc:
                failures.append(f"YAML {path}: {exc}")
    return failures


def lint_json() -> list[str]:
    failures = []
    for path in candidates([".json"]):
        try:
            json.loads(path.read_text(encoding="utf-8", errors="replace"))
        except json.JSONDecodeError as exc:
            failures.append(f"JSON {path}: {exc}")
    return failures


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--yaml", action="store_true", help="YAML only")
    parser.add_argument("--json", action="store_true", help="JSON only")
    args = parser.parse_args()

    both = not args.yaml and not args.json
    failures: list[str] = []
    if args.yaml or both:
        failures += lint_yaml()
    if args.json or both:
        failures += lint_json()

    if failures:
        print("\n".join(failures))
        print(f"{len(failures)} file(s) failed structural lint.", file=sys.stderr)
        return 1
    print("Structural lint OK: all YAML/JSON files parse.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
