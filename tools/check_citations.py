#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Check every record in data/readings/*.jsonl against the schema and the text.

Lean proves the same verse checks again (`Topic.ok`); this script gives readable
errors first and checks what Lean does not see (URLs, sentence counts, page numbers).

  python3 tools/check_citations.py
"""
import re
import sys

from readings import (CHECKS, READINGS, RESOLUTIONS, STATES, TOPICS, TRADITIONS, VALUES,
                      ayah_counts, load, parse_ref)

COUNTS = ayah_counts()
errors: list[str] = []


def err(where: str, msg: str):
    errors.append(f"{where}: {msg}")


def verse_ok(where: str, ref: str):
    try:
        s, v = parse_ref(ref)
    except ValueError as e:
        return err(where, str(e))
    if not (1 <= s <= 114 and 1 <= v <= COUNTS[s - 1]):
        err(where, f"{ref} is not a verse")


def sentences(text: str) -> int:
    return len([x for x in re.split(r"(?<=[.!?])\s+(?=[A-Z\"'(])", text.strip()) if x])


def check_reading(where: str, r: dict, topic: str):
    for k in ["id", "topic", "verses", "tradition", "scholar", "work", "locator", "url", "claim",
              "rules", "check", "check_note"]:
        if k not in r:
            err(where, f"missing field {k}")
    if r.get("topic") != topic:
        err(where, f"topic {r.get('topic')!r} is not {topic!r}")
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", r.get("id", "")):
        err(where, "id must be lowercase letters, digits and dashes")
    if not r.get("verses"):
        err(where, "cites no verse")
    for v in r.get("verses", []):
        verse_ok(where, v)
    if r.get("tradition") not in TRADITIONS:
        err(where, f"tradition {r.get('tradition')!r} not in {sorted(TRADITIONS)}")
    url = r.get("url")
    if not (isinstance(url, str) and url.startswith("https://")):
        err(where, "needs a public https URL")
    claim = r.get("claim", "")
    n = sentences(claim)
    if not 1 <= n <= 3 or len(claim) > 700:
        err(where, f"claim must be a 1–3 sentence paraphrase (found {n} sentences, {len(claim)} chars)")
    if '"' in claim or "“" in claim:
        err(where, "claim must paraphrase, not quote (no quotation marks)")
    loc = r.get("locator", "")
    if not loc.strip():
        err(where, "empty locator")
    if re.search(r"\bp\.?\s*\d|\bpage\b", loc, re.I) and not r.get("locator_source_opened"):
        err(where, "a page number needs locator_source_opened: the file or scan it was read from")
    if r.get("check") not in CHECKS:
        err(where, f"check must be one of {sorted(CHECKS)} (the 2-reading check is not done)")
    for j, n_ in enumerate(r.get("rules", [])):
        w = f"{where} rule {j + 1}"
        for k in ["who", "act", "value", "conds"]:
            if k not in n_:
                err(w, f"missing {k}")
        if n_.get("value") not in VALUES:
            err(w, f"value must be one of {sorted(VALUES)}")
        for c in n_.get("conds", []):
            if not re.fullmatch(r"!?[a-z0-9][a-z0-9-]*", c):
                err(w, f"condition {c!r} must be a lowercase atom, '!' in front to negate")


def check_tension(where: str, t: dict, ids: set[str], topic: str):
    for k in ["id", "topic", "a", "b", "summary", "resolutions", "state"]:
        if k not in t:
            err(where, f"missing field {k}")
    if t.get("topic") != topic:
        err(where, "wrong topic")
    for k in ["a", "b"]:
        if t.get(k) not in ids:
            err(where, f"{k} = {t.get(k)!r} is not a reading of this topic")
    if t.get("state") not in STATES:
        err(where, f"state must be one of {sorted(STATES)}")
    if t.get("state") == "resolved" and not t.get("resolutions"):
        err(where, "a resolved tension needs at least 1 resolution")
    for res in t.get("resolutions", []):
        if res.get("kind") not in RESOLUTIONS:
            err(where, f"resolution kind must be one of {sorted(RESOLUTIONS)}")
        if res.get("by") not in ids:
            err(where, f"resolution by {res.get('by')!r} is not a reading of this topic")


def main() -> int:
    known = set(TOPICS)
    for p in READINGS.glob("*.jsonl"):
        if p.stem not in known:
            err(p.name, f"unknown topic file (add it to tools/readings.py TOPICS)")
    total = 0
    all_ids: set[str] = set()
    for topic in TOPICS:
        rows = load(topic)
        heads = [r for r in rows if r.get("type") == "topic"]
        reads = [r for r in rows if r.get("type") == "reading"]
        tens = [r for r in rows if r.get("type") == "tension"]
        other = [r for r in rows if r.get("type") not in ("topic", "reading", "tension")]
        for r in other:
            err(f"{topic}.jsonl", f"unknown record type {r.get('type')!r}")
        if len(heads) != 1:
            err(f"{topic}.jsonl", "needs exactly 1 topic record")
            continue
        h = heads[0]
        for v in h.get("key_verses", []):
            verse_ok(f"{topic} key_verses", v)
        ids = set()
        for r in reads:
            w = f"{topic}.jsonl {r.get('id')}"
            if r.get("id") in all_ids:
                err(w, "duplicate id")
            ids.add(r.get("id")); all_ids.add(r.get("id"))
            check_reading(w, r, topic)
        for t in tens:
            check_tension(f"{topic}.jsonl {t.get('id')}", t, ids, topic)
        if reads:
            trads = {r.get("tradition") for r in reads}
            sunni = trads & {"classical-sunni", "school:hanafi", "school:maliki", "school:shafii", "school:hanbali"}
            shia = trads & {"shia", "school:jafari"}
            modern = trads & {"modern", "reformist"}
            if not (sunni and shia and modern):
                err(topic, "needs at least 1 classical Sunni, 1 Shia and 1 modern reading")
        total += len(reads)
    if errors:
        print("❌ citation check:")
        for e in errors:
            print("  ", e)
        return 1
    print(f"✅ citations: {total} readings, every cited verse exists, schema and coverage pass")
    return 0


if __name__ == "__main__":
    sys.exit(main())
