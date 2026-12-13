#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Round trip: the verses Lean holds must equal the pinned files, byte for byte.

  lake exe textdump ar > /tmp/ar.txt; lake exe textdump en > /tmp/en.txt
  python3 tools/check_text.py /tmp/ar.txt /tmp/en.txt
"""
import sys
from pathlib import Path

DATA = Path(__file__).resolve().parent.parent / "data"


def body(p: Path) -> list[str]:
    return [l for l in p.read_text(encoding="utf-8").split("\n") if l and not l.startswith("#")]


def main() -> int:
    ar, en = Path(sys.argv[1]), Path(sys.argv[2])
    bad = 0
    for name, got, want in [("Arabic", body(ar), body(DATA / "tanzil/quran-uthmani.txt")),
                            ("English", body(en), body(DATA / "pickthall/pickthall-1930.tsv"))]:
        ok = got == want
        bad += not ok
        print(("✅" if ok else "❌"), f"{name}: {len(got)} verses in Lean, {len(want)} in the pinned file")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
