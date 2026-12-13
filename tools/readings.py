# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Shared loader for data/readings/*.jsonl (schema in data/readings/README.md)."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
READINGS = ROOT / "data" / "readings"

# topic id -> Lean module name (QuranLean/Topics/<Name>.lean and <Name>Readings.lean)
TOPICS = {
    "inheritance": "Inheritance",
    "naskh": "Naskh",
    "women": "Women",
    "war": "War",
    "punishments": "Punishments",
    "freedom": "Freedom",
    "money": "Money",
}
TRADITIONS = {"classical-sunni", "shia", "modern", "reformist",
              "school:hanafi", "school:maliki", "school:shafii", "school:hanbali", "school:jafari"}
VALUES = {"wajib", "mandub", "mubah", "makruh", "haram"}
CHECKS = {"agreed", "open"}
RESOLUTIONS = {"context", "takhsis", "taqyid", "naskh", "jam", "tarjih"}
STATES = {"resolved", "open"}


def ayah_counts() -> list[int]:
    xml = (ROOT / "data/tanzil/quran-data.xml").read_text(encoding="utf-8")
    suras = re.search(r"<suras.*?</suras>", xml, re.S).group(0)
    return [int(a) for a in re.findall(r'<sura index="\d+" ayas="(\d+)"', suras)]


def parse_ref(s: str) -> tuple[int, int]:
    m = re.fullmatch(r"(\d+):(\d+)", s)
    if not m:
        raise ValueError(f"bad verse reference {s!r} (want surah:verse)")
    return int(m[1]), int(m[2])


def load(topic: str) -> list[dict]:
    p = READINGS / f"{topic}.jsonl"
    if not p.exists():
        return []
    rows = []
    for i, line in enumerate(p.read_text(encoding="utf-8").split("\n"), 1):
        if line.strip():
            try:
                rows.append(json.loads(line))
            except json.JSONDecodeError as e:
                raise SystemExit(f"❌ {p.name}:{i}: {e}")
    return rows
