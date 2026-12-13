# Quran in Lean: the next 10 steps

Status: approved by the owner 2026-12-12. Run all 10 steps without stopping or asking.

Approved decisions: all 6 debated topics; sources al-Tabari, Ibn Kathir, al-Qurtubi (classical Sunni), Tabatabai (Shia), Muhammad Asad (modern); 2-reading Claude agent check, disagreements shown as "open"; readings side by side with no verdict; Pickthall 1930 English (verify public domain first, else quran.com links).

Goal: go beyond inheritance to the Quran's most important and most debated topics, so that every reading is shown side by side, cited, and checked by Lean.

---

## 1. One-minute summary

```mermaid
flowchart LR
  S1[1 Full text<br/>6,236 verses] --> S2[2 Readings kernel<br/>citations checked]
  S2 --> S3[3 Inheritance:<br/>5 schools]
  S2 --> S4[4 Abrogation map]
  S2 --> S5[5 Women and family]
  S4 --> S6[6 War and peace]
  S4 --> S7[7 Criminal punishments]
  S4 --> S8[8 Religious freedom]
  S2 --> S9[9 Money and slavery]
  S3 & S5 & S6 & S7 & S8 & S9 --> S10[10 Website topic hub]
```

| Step | What users get |
| --- | --- |
| 1 | Every verse in Arabic, exactly as published, with an English translation |
| 2 | Each reading cited to a named book, and checked by 2 independent readings |
| 3 | Ja'fari and the 4 Sunni schools compared on inheritance |
| 4 | Which verses each scholar says were lifted, checked against the order of revelation |
| 5–9 | 5 debated topics: each verse, every reading, the tension and how it is resolved |
| 10 | A searchable topic hub on quran-in-lean.solarityai.com |

The rule for every debated topic is to show the readings side by side, give no verdict, and never use the word "error".

---

## 2. Five-minute summary

### How a debated verse is shown

```mermaid
flowchart TB
  V[Verse, e.g. 4:34<br/>Arabic + English] --> R1[Reading A<br/>al-Tabari, classical]
  V --> R2[Reading B<br/>Tabatabai, Shia]
  V --> R3[Reading C<br/>Muhammad Asad, modern]
  R1 & R2 & R3 --> T{Do the readings<br/>conflict?}
  T -- yes --> RES[Tension + how each side resolves it:<br/>context, specification, abrogation, reconciliation]
  T -- no --> OK[Consistent: proved by Lean]
  RES --> L[Lean proves: every citation is a real verse,<br/>abrogation runs forward in time,<br/>each reading's rules can all be followed together]
```

### What Lean proves (new in these steps)

| Proof | Meaning in plain words |
| --- | --- |
| Text counts | 114 surahs and 6,236 verses, with the text unchanged (hash checked) |
| Citations resolve | Every verse a reading cites exists |
| Abrogation runs forward | In each scholar's list, the lifting verse came no earlier than the verse it lifts |
| No cycles | No verse lifts a verse that lifts it back |
| Rule sets are followable | Within 1 reading, no 2 rules demand opposite things for the same case |

### Topics and their key verses

| Step | Topic | Key verses |
| --- | --- | --- |
| 4 | Abrogation, and the gradual alcohol ban | 2:106, 16:101; 2:219 → 4:43 → 5:90 |
| 5 | Women and family | 4:3 with 4:129, 4:34, 2:228, 2:282, 24:31, 33:59 |
| 6 | War and peace | 2:190–193, 8:61, 9:5, 9:29, 60:8–9 |
| 7 | Criminal punishments | 5:38, 24:2, 24:4, 4:15–16, 5:33, 2:178, 5:45 |
| 8 | Religious freedom | 2:256, 2:217, 4:137, 5:5, 5:51, 2:221, 109:6 |
| 9 | Money and slavery | 2:275–279, 3:130, 9:60, 4:92, 24:33, 90:13 |

### How it runs

| Wave | Steps | Run as |
| --- | --- | --- |
| A | 1, then 2 | Main chat, in order (later steps need both) |
| B | 3, 4, 5 | 3 Claude agents in parallel, each in its own worktree |
| C | 6, 7, 8 | 3 Claude agents in parallel (they use the abrogation map from step 4) |
| D | 9, then 10 | Main chat |

Each step is 1 issue and 1 PR, merged when CI is green, and the site is redeployed after each merge.

Estimated time: 5–8 h of work in total. It continues after any usage limit resets.

---

## 3. Spec for agentic implementation

### 3.1 Rules for every step

1. The Arabic text is byte-identical to Tanzil Uthmani. Its SHA-256 is pinned in `data/SOURCES.md`, and every generated file carries the Tanzil notice (CC BY 3.0, "changing it is not allowed").

2. The English text is Pickthall's 1930 translation, which is public domain in the US since 2026-01-01 because the 1930 copyright expired. Verify this and record it in `data/SOURCES.md` before use. If it can't be verified, show only a link to `https://quran.com/<surah>/<verse>`.

3. No other translation or tafsir text is copied. A reading paraphrases the scholar's position in 1–3 sentences and cites the book, the volume or verse, and a public URL (quran.com tafsir pages or altafsir.com where available).

4. Two-reading rule: every reading is written by 1 Claude agent and checked by a second agent that sees only the cited source and the paraphrase. The 2nd agent must answer `agree`. On `disagree`, the reading is marked `open` and listed on the site as "readings disagree", never dropped silently.

5. Neutral wording: show readings side by side with no verdict. A banned-words lint fails the build on "error in the Quran", "contradiction in the Quran", "the Quran is wrong", "proved the Quran" and "barbaric" (all case-insensitive).

6. Every reading names its tradition: `classical-sunni`, `shia`, `modern`, `reformist` or `school:<name>`. Each topic must include at least 1 classical Sunni, 1 Shia and 1 modern reading.

7. No `sorry`, `native_decide` or `axiom`. CI runs `lake build`, the audit and the lint.

8. Each step gets 1 issue and 1 PR through `ai-ship.mjs`, then `merge-when-green.mjs`, then `npx wrangler@4 deploy`, then a live check that returns 200.

### 3.2 Step specs

| # | Files | Finished when |
| --- | --- | --- |
| 1 | `tools/fetch_text.py`, `tools/gen_text.py`, `QuranLean/Text/S001..S114.lean`, `Text/Counts.lean`, `Text/Order.lean` (revelation order from Tanzil metadata) | Counts theorem proved; hash check passes; every verse has Arabic and English or a link |
| 2 | `QuranLean/Kernel/{Ref,Reading,Tension}.lean`, `tools/check_citations.py`, `tools/lint_words.py`, `data/readings/*.jsonl` schema | `Reading`, `Tension` and `Resolution` types exist; every cited verse is proved to exist; the lint runs in CI |
| 3 | `Faraid/{Maliki,Shafii,Hanbali,Jafari}.lean`, `results/differences.csv` | Soundness proved for 5 schools; at least 10 textbook cases per school; differences table generated |
| 4 | `Topics/Naskh.lean`, `data/readings/naskh.jsonl` | Lists from al-Suyuti, Shah Wali Allah and a "no abrogation" view encoded; forward-in-time and acyclic theorems proved per list; alcohol stages modelled |
| 5–9 | `Topics/<Topic>.lean`, `data/readings/<topic>.jsonl` | Every key verse in the table has 3 or more readings that passed the 2-reading rule; every tension has a resolution or is marked open; a followability theorem per reading |
| 10 | `docs/topics/*.html` or a single page fed by `docs/topics.json`, made by `lake exe export` | 1 topic card per topic, with search, a filter by tradition and topic, a count ("12 of 340"), and collapsible readings; UI gate scores 8 or more at 360, 1536 and 2560 px |

### 3.3 Core types

```lean
inductive Tradition | classicalSunni | shia | modern | reformist | school (s : School)

structure Reading where
  id : String
  topic : String
  verses : List VerseRef
  tradition : Tradition
  scholar : String          -- e.g. "al-Tabari"
  work : String             -- e.g. "Jami' al-Bayan"
  locator : String          -- volume/page or verse section
  url : Option String
  claim : String            -- 1–3 sentence paraphrase, never a copied text
  rules : List Norm         -- typed: who, act, value (wajib..haram), conditions
  check : CheckState        -- agreed | open

inductive ResolutionKind | context | takhsis | taqyid | naskh | jam | tarjih
structure Tension where
  a b : String              -- Reading ids
  resolutions : List (ResolutionKind × String)   -- with the citing reading id
```

Followability theorem, per reading: no 2 `Norm`s with the same act and overlapping conditions carry `wajib` and `haram`. It is proved by `decide` over the finite condition space of that topic.

### 3.4 Order and stop rules

Run waves A to D in order. Inside a wave, run up to 3 writers at once, each in its own worktree from a fresh `origin/main`.

A failing step is fixed at its root cause. If it is still blocked after 3 attempts, record it in its issue and continue with the next step.
