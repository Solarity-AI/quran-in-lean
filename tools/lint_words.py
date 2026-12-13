#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Banned-words lint (PLAN-NEXT-10.md 3.1 rule 5, PLAN.md 3.1 rule 6).

Readings are shown side by side with no verdict, so these phrases fail the build
in every tracked text file (case-insensitive). The plans, which define the list,
and this file are exempt; a line in tools/lint_allow.txt is allowed verbatim.

  python3 tools/lint_words.py
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BANNED = [
    "error in the quran", "errors in the quran", "contradiction in the quran",
    "contradictions in the quran", "the quran is wrong", "quran is inconsistent",
    "quran proved consistent", "proved the quran", "barbaric",
]
EXEMPT = {"PLAN.md", "PLAN-NEXT-10.md", "tools/lint_words.py", "tools/lint_allow.txt"}
TEXT = {".md", ".lean", ".json", ".jsonl", ".html", ".css", ".js", ".py", ".sh", ".csv", ".txt", ".toml", ".yml"}


def main() -> int:
    allow = {l.strip() for l in (ROOT / "tools/lint_allow.txt").read_text(encoding="utf-8").split("\n") if l.strip()}
    files = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"], cwd=ROOT,
                           capture_output=True, text=True, check=True).stdout.split("\n")
    pat = re.compile("|".join(re.escape(b) for b in BANNED), re.I)
    hits = []
    n = 0
    for f in files:
        p = ROOT / f
        if not f or f in EXEMPT or p.suffix not in TEXT or f.startswith("data/tanzil/") or not p.exists():
            continue
        n += 1
        for i, line in enumerate(p.read_text(encoding="utf-8", errors="replace").split("\n"), 1):
            m = pat.search(line)
            if m and line.strip() not in allow:
                hits.append(f"{f}:{i}: {m.group(0)!r}")
    if hits:
        print("❌ banned wording (show readings side by side, with no verdict):")
        for h in hits:
            print("  ", h)
        return 1
    print(f"✅ wording lint: {n} files, no banned phrase")
    return 0


if __name__ == "__main__":
    sys.exit(main())
