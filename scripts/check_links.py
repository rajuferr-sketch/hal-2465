#!/usr/bin/env python3
"""Link integrity checker for ECC-Forge docs.

Verifies that every relative Markdown link in the Forge-authored files
resolves to an existing file, and that CATALOG.md table links are intact.
Absolute URLs (http/https) and anchors are skipped.

Usage:
    python3 scripts/check_links.py
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

TARGET_FILES = [
    "README.md",
    "README.it-IT.md",
    "CATALOG.md",
    "CHANGELOG.md",
    "docs/UPSTREAM-FORK.md",
]

LINK_RE = re.compile(r"\[[^\]]*\]\(([^)]+)\)")


def check_file(rel: str) -> list[str]:
    path = ROOT / rel
    if not path.exists():
        return [f"{rel}: file itself missing"]
    failures = []
    text = path.read_text(encoding="utf-8", errors="replace")
    base = path.parent
    for target in LINK_RE.findall(text):
        if target.startswith(("http://", "https://", "#", "mailto:")):
            continue
        # Strip anchors from local targets.
        file_part = target.split("#", 1)[0]
        if not file_part:
            continue
        if not (base / file_part).exists():
            failures.append(f"{rel}: broken link -> {target}")
    return failures


def main() -> int:
    all_failures: list[str] = []
    for rel in TARGET_FILES:
        all_failures += check_file(rel)

    # Extra: every skills/<dir>/SKILL.md referenced in CATALOG.md exists.
    catalog = ROOT / "CATALOG.md"
    skill_links = set(re.findall(r"\(skills/([^/)]+)/SKILL\.md\)", catalog.read_text(encoding="utf-8")))
    missing_skills = [d for d in skill_links if not (ROOT / "skills" / d / "SKILL.md").exists()]
    all_failures += [f"CATALOG.md: missing skill dir {d}" for d in missing_skills]

    # Every agent link in CATALOG.md resolves.
    agent_links = set(re.findall(r"\(agents/([^)]+)\)", catalog.read_text(encoding="utf-8")))
    missing_agents = [a for a in agent_links if not (ROOT / "agents" / a).exists()]
    all_failures += [f"CATALOG.md: missing agent file {a}" for a in missing_agents]

    if all_failures:
        print("\n".join(all_failures))
        print(f"{len(all_failures)} broken link(s).", file=sys.stderr)
        return 1
    print("Link check OK: all markdown links resolve.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
