#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Fetch and verify the source texts.

  python3 tools/fetch_text.py           # download, verify SHA-256, extract Pickthall
  python3 tools/fetch_text.py --check   # offline: verify the stored files only (CI)

The Tanzil files are stored byte-identical to the download. The Pickthall 1930
English is extracted from Project Gutenberg ebook 16955 ("P:" lines only).
Every hash is pinned here and in data/SOURCES.md.
"""
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"

TANZIL_TEXT_URL = ("https://tanzil.net/pub/download/index.php"
                   "?quranType=uthmani&outType=txt-2&agree=true")
TANZIL_META_URL = "https://tanzil.net/res/text/metadata/quran-data.xml"
GUTENBERG_URL = "https://www.gutenberg.org/cache/epub/16955/pg16955.txt"

PINS = {
    "tanzil/quran-uthmani.txt": "bf4f57b968d03f4131c070b1e285da9be0e0a108a21c910e872801ca273312c8",
    "tanzil/quran-data.xml": "8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a",
    "pickthall/pickthall-1930.tsv": "1bc69a865d08cb8fb74b96abd57a4dfdc553488beeaefb527d34912d35a43394",
}
GUTENBERG_SHA = "3b96fa3ad318ab9d91db53b25100d5169fafe3a1ecb993e7c36ffff55bf9d8bc"
PICKTHALL_FILE = "pickthall/pickthall-1930.tsv"


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def fetch(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "quran-in-lean-fetch/1.0"})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()


def ayah_counts() -> list[int]:
    xml = (DATA / "tanzil/quran-data.xml").read_text(encoding="utf-8")
    suras = re.search(r"<suras.*?</suras>", xml, re.S).group(0)
    return [int(a) for a in re.findall(r'<sura index="\d+" ayas="(\d+)"', suras)]


def parse_gutenberg(text: str) -> dict[tuple[int, int], str]:
    """Return {(surah, verse): Pickthall text} from the side-by-side file."""
    text = text.replace("\r\n", "\n")
    body = text[text.find("Chapter 1:"):text.find("*** END OF")]
    verses: dict[tuple[int, int], str] = {}
    cur, field, buf = None, None, []

    def flush():
        if cur and field == "P":
            verses[cur] = " ".join(x.strip() for x in buf).strip()
        buf.clear()

    for line in body.split("\n"):
        m = re.match(r"^(\d{3})\.(\d{3})\s*$", line)
        if m:
            flush(); cur, field = (int(m[1]), int(m[2])), None
            continue
        m = re.match(r"^([YPS]): ?(.*)$", line)
        if m:
            flush(); field = m[1]; buf.append(m[2])
            continue
        if not line.strip() or line.startswith(" Chapter") or line.startswith("---"):
            flush(); field = None
            continue
        if field:
            buf.append(line)
    flush()
    return verses


# In the Gutenberg file these verse numbers are missing, and the verse before each
# carries the missing verse's text (checked against the printed numbering). Both
# verses of each pair are left out and shown as a quran.com link instead of a guess.
GUTENBERG_GAPS = [(17, 33), (39, 46), (45, 32), (56, 26)]


def extract_pickthall(raw: bytes) -> str:
    verses = parse_gutenberg(raw.decode("utf-8-sig"))
    skip = set(GUTENBERG_GAPS) | {(s, v - 1) for s, v in GUTENBERG_GAPS}
    lines = [
        "# Pickthall, The Meaning of the Glorious Koran (1930). Public domain in the US.",
        "# Extracted from Project Gutenberg ebook 16955 (P: lines). See data/SOURCES.md.",
        "# surah<TAB>verse<TAB>text; a missing verse is shown as a quran.com link.",
    ]
    for s, n in enumerate(ayah_counts(), 1):
        for v in range(1, n + 1):
            if (s, v) in verses and (s, v) not in skip:
                lines.append(f"{s}\t{v}\t{verses[(s, v)]}")
    return "\n".join(lines) + "\n"


def check() -> int:
    bad = 0
    for name, want in PINS.items():
        got = sha((DATA / name).read_bytes())
        ok = got == want
        bad += not ok
        print(("✅" if ok else "❌"), name, got)
    return bad


def main() -> int:
    if "--check" in sys.argv:
        return 1 if check() else 0
    (DATA / "tanzil").mkdir(parents=True, exist_ok=True)
    (DATA / "pickthall").mkdir(parents=True, exist_ok=True)
    for name, url in [("tanzil/quran-uthmani.txt", TANZIL_TEXT_URL),
                      ("tanzil/quran-data.xml", TANZIL_META_URL)]:
        b = fetch(url)
        if sha(b) != PINS[name]:
            print("❌", name, "hash changed:", sha(b), "(Tanzil published an update; review it)")
            return 1
        (DATA / name).write_bytes(b)
    g = fetch(GUTENBERG_URL)
    if sha(g) != GUTENBERG_SHA:
        print("⚠ Gutenberg 16955 changed:", sha(g), "- review the extraction before pinning it")
        return 1
    (DATA / PICKTHALL_FILE).write_text(extract_pickthall(g), encoding="utf-8")
    return 1 if check() else 0


if __name__ == "__main__":
    sys.exit(main())
