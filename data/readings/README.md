<!--
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-->
# Readings data

1 file per topic, `data/readings/<topic>.jsonl`, 1 JSON object per line.

`tools/gen_readings.py` turns each file into `QuranLean/Topics/<Name>Readings.lean`, where Lean proves the checks below.

`tools/check_citations.py` checks the same files with readable errors. CI runs both.

```mermaid
flowchart LR
  J[data/readings/topic.jsonl] --> C[check_citations.py]
  J --> G[gen_readings.py] --> L[Topics/NameReadings.lean] --> P[Lean: topic_ok, per-reading theorems]
  L --> E[lake exe export topics] --> W[docs/topics.json, the website]
```

## Record types

### `topic` (exactly 1 per file)

```json
{"type":"topic","id":"women","title":"Women and family","summary":"1–2 sentences.","key_verses":["4:34","2:228"]}
```

### `reading`

```json
{"type":"reading","id":"women-4-34-tabari","topic":"women","verses":["4:34"],
 "tradition":"classical-sunni","scholar":"al-Tabari","work":"Jami' al-Bayan",
 "locator":"on 4:34","url":"https://quran.com/4:34/tafsirs/ar-tafsir-al-tabari",
 "claim":"A 1–3 sentence paraphrase in plain words, never a quotation.",
 "rules":[{"who":"husband","act":"strike-wife","value":"mubah","conds":["nushuz","!causes-harm"]}],
 "check":"agreed","check_note":"What the second reader said, in 1 sentence."}
```

| Field | Meaning |
| --- | --- |
| `id` | Unique across all topics: lowercase letters, digits and dashes |
| `verses` | Every verse the reading is about, `surah:verse`; each must exist |
| `tradition` | `classical-sunni`, `shia`, `modern`, `reformist` or `school:<hanafi, maliki, shafii, hanbali, jafari>` |
| `scholar`, `work` | The scholar and the book, e.g. `Tabatabai`, `al-Mizan` |
| `locator` | Where in the book: `on 4:34`, or a volume and page only from a source actually opened (then also `locator_source_opened`) |
| `url` | A public page with the cited text or its translation |
| `claim` | 1–3 sentences in our own words; no quotation marks, no copied text |
| `rules` | Typed norms: `who`, `act`, `value` (`wajib`, `mandub`, `mubah`, `makruh`, `haram`), `conds` (atoms; `!` negates) |
| `check` | `agreed` when the second reader agreed; `open` when it did not (still shown, as "readings disagree") |
| `check_note` | The second reader's 1-sentence reason |

### `tension`

```json
{"type":"tension","id":"women-4-34-strike","topic":"women","a":"women-4-34-tabari","b":"women-4-34-asad",
 "summary":"1 sentence on what the 2 readings differ on.",
 "resolutions":[{"kind":"context","by":"women-4-34-asad","note":"1 sentence."}],"state":"resolved"}
```

`kind` is `context`, `takhsis`, `taqyid`, `naskh`, `jam` or `tarjih`; `by` is the reading that holds that resolution; `state` is `resolved` or `open`.

## What Lean proves per topic

| Theorem | Meaning |
| --- | --- |
| `r_<id>_cites` | Every verse the reading cites exists |
| `r_<id>_followable` | No 2 of its rules make the same act required and forbidden for the same person in a case where both apply |
| `topic_ok` | All of the above, every tension well formed, and classical Sunni, Shia and modern readings all present |

## The 2-reading check

1. A first Claude agent opens the cited source and writes the paraphrase.

2. A second Claude agent sees only the cited source (the URL) and the paraphrase, and answers `agree` or `disagree` with 1 sentence.

3. `agree` sets `check` to `agreed`; anything else sets it to `open`. An open reading is kept and shown as "readings disagree", never dropped.

The second reader's answers are kept in `data/checks/<topic>.jsonl`.

## Wording

Readings are shown side by side, with no verdict. `tools/lint_words.py` fails the build on the banned phrases listed in it.
