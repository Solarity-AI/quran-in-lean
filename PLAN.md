# Quran in Lean: plan

Status: approved 2026-12-12. Name quran-in-lean; framing "apparent tension, and how scholars resolve it"; pilot inheritance shares; schools: 4 Sunni plus Ja'fari; public under Solarity AI at quran-in-lean.solarityai.com.

Model: [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (US federal law in Lean 4, CC0, toolchain `leanprover/lean4:v4.35.0`) and its post [Logical errors in US law](https://lexifina.com/blog/logical-errors-in-us-law).

---

## 1. One-minute summary

```mermaid
flowchart LR
  T["Quran text<br/>(Tanzil, verbatim)"] --> S["Layer 1: Structure<br/>114 surahs, 6,236 verses<br/>PROVED by Lean"]
  S --> R["Layer 2: Rulings<br/>each tied to verses<br/>+ named scholar source"]
  R --> C["Layer 3: Checks<br/>do the rulings of<br/>1 school fit together?"]
  C --> E["Output: explanations<br/>apparent tension →<br/>how scholars resolve it"]
```

We copy Lexifina's architecture, not its headline.

| Lexifina (US law) | This project (Quran) |
|---|---|
| Finds "errors in the law" | Finds where a *reading* is incomplete, and shows how scholars reconcile it |
| Rules read by the team | Rules cited to a named tafsir or fiqh book, signed by a reviewer |
| 1 legal system | 4 Sunni schools side by side (Hanafi first) |

Why this framing is required, not just polite: Lean only checks an *encoding*. Any conflict Lean finds is between two encoded readings, never in the text. Saying "error in the Quran" would be false as well as offensive.

Pilot: inheritance shares (Surah 4:11, 4:12, 4:176). It is numeric, the classical answers are known, and a Lean proof that "every estate is always fully and exactly divided" is a real, checkable result.

---

## 2. Five-minute summary

### How it works

```mermaid
flowchart TB
  subgraph Proved["Proved by Lean's kernel (no opinions)"]
    A1[Verbatim Arabic text, SHA-256 pinned] --> A2[Surah and verse counts]
    A1 --> A3[Verse references resolve]
  end
  subgraph Read["Interpretation (cited, reviewed)"]
    B1[Ruling record:<br/>verses, kind, school, book+page, reviewer]
    B2[Resolution record:<br/>naskh, takhsis, taqyid, jam', tarjih]
  end
  subgraph Check["Checks"]
    C1[Proved: inheritance always sums to 1]
    C2[Mechanical: same act, 2 values, same school]
    C3[Reading: 2nd reviewer agrees]
  end
  A3 --> B1 --> C2
  B1 --> C1
  C2 --> D{Resolution recorded?}
  D -- yes --> E1[Explanation page]
  D -- no --> E2[Open question for scholars]
```

### The 3 layers

| Layer | What it holds | How it is known |
|---|---|---|
| 1 Structure | Every verse as a Lean value, exact text | Proved (kernel) |
| 2 Rulings | The 5 legal values (wajib, mandub, mubah, makruh, haram), per school | Cited + reviewed |
| 3 Findings | Tensions between readings + their classical resolution | Proved, mechanical or reading, always labelled |

Terms: *naskh* = a later verse lifts an earlier ruling; *takhsis* = a specific verse narrows a general one; *taqyid* = a condition limits an unconditioned rule; *jam'* = both read so they fit; *tarjih* = one reading preferred, with reason; *'awl* = shares add up to more than 1, so all shrink in proportion; *radd* = shares add up to less than 1, so the rest goes back to the heirs.

### The pilot, concretely

| Case | Shares from the verses | Result to prove |
|---|---|---|
| Wife, 2 daughters, father, mother (the "Minbariyya") | 1/8 + 2/3 + 1/6 + 1/6 = 27/24 | 'awl: wife gets 3/27 = 1/9 |
| Husband, 2 full sisters | 1/2 + 2/3 = 7/6 | 'awl to 7 |
| Mother, 1 daughter, no residuary | 1/6 + 1/2 = 4/6 | Hanafi: radd to 1/4 and 3/4; classical Shafi'i: rest to the treasury |
| Husband, mother, father (the "Umariyyatan") | Mother 1/3 of whole or of the rest? | Majority vs Ibn Abbas, both encoded, both proved to sum to 1 |

The last 2 rows show the core idea: a school difference becomes 2 records, each proved sound, instead of a "contradiction".

### Approach options (best 3 of 9 explored)

| Option | Gains | Costs and risks |
|---|---|---|
| ⭐ Inheritance pilot on top of the structure layer (reasoned) | Real proofs, known answers, useful calculator | ~2–3 days; needs 1 fiqh reviewer |
| Structure layer only (reasoned) | No interpretation, zero dispute risk | ~1 day; proves little people care about |
| Comparative school map: same verse, 4 school rulings side by side (reasoned; rarely suggested) | Explains *why* Muslims differ, high teaching value | ~2–4 weeks; heavy sourcing work |

Rejected: copying the "logical errors" headline; all ~200–500 legal verses at once; LLM explainer with no Lean; adding hadith in phase 1; an abrogation graph first; prayer and zakat calculators (already common).

### Phases

| Phase | Output | Size |
|---|---|---|
| 0 | Repo, Lean project, text pinned, license notices | ~2 h |
| 1 | Structure layer, count theorems | ~1 day |
| 2 | Inheritance pilot, 1 school, proofs + 10 textbook cases | ~2 days |
| 3 | Same pilot for the other 3 schools; difference report | ~2 days |
| 4 | Scholar review; public release | depends on reviewers |
| 5 | Next domain (marriage and divorce, or fasting) | later |

---

## 3. Spec for agentic implementation

### 3.1 Hard rules (every agent, every phase)

1. The Arabic text is never edited, reflowed or normalized in stored data. Store it byte-identical to the downloaded file; record its SHA-256 in `data/SOURCES.md`; a check fails the build if the hash differs.

2. Every generated file that contains verse text starts with this notice: `Tanzil Quran Text (Uthmani), Copyright (C) 2007-2021 Tanzil Project, License: Creative Commons Attribution 3.0. Source: https://tanzil.net`. (Tanzil's page requires the source be "clearly indicated" and forbids changing the text.)

3. No interpretation is ever a Lean `axiom`. Each ruling is a data record (`Ruling`) carrying its citation. One false axiom would let Lean prove anything.

4. No `sorry`, no `native_decide`, no `axiom` declarations. `tools/audit.sh` enforces this, as in lean-us-law.

5. Every finding is labelled `proved`, `mechanical` or `reading`. A `reading` finding needs 2 independent readings that agree.

6. Banned wording in any output, doc or commit (a lint script fails on these, case-insensitive): `error in the quran`, `errors in the quran`, `contradiction in the quran`, `quran is inconsistent`, `quran proved consistent`, `proved the quran`. Allowed: "apparent tension", "tension between readings", "open question", "consistent under the <school> encoding".

7. The Quranic Arabic Corpus (GPL, download needs an email) is not used in phases 0–3. If added later it lives in a separate repo or folder with its own license file; the main repo is not relicensed.

8. No translation, tafsir or fiqh book is used until its license or public-domain status is checked and written in `data/SOURCES.md` with a link. Citing a book by name, volume and page is always allowed; copying its text is not, unless the license allows it.

### 3.2 Repo layout

```
quran-in-lean/
  lean-toolchain            leanprover/lean4:v4.35.0
  lakefile.toml             package QuranLean; require mathlib (for ℚ and field_simp)
  QuranLean/
    Kernel/Ref.lean         VerseRef, Surah, School, Citation (hand-written)
    Kernel/Ruling.lean      Ruling, Resolution, Finding (hand-written)
    Text/Surah001.lean ...  generated: verse values with verbatim text
    Text/Counts.lean        theorems: 114 surahs, 6,236 verses
    Faraid/Heirs.lean       heir classes, configuration type
    Faraid/Shares.lean      fixed shares, cited to 4:11, 4:12, 4:176
    Faraid/Hanafi.lean      residuary, 'awl, radd rules (Hanafi)
    Faraid/Shafii.lean      Maliki.lean, Hanbali.lean (phase 3)
    Faraid/Theorems.lean    sums-to-one, nonnegativity, textbook cases
  tools/
    fetch_text.py           download Tanzil Uthmani XML, verify SHA-256
    gen_text.py             XML -> QuranLean/Text/*.lean
    lint_wording.py         rule 3.1.6
    audit.sh                rule 3.1.4
  data/SOURCES.md           every source, edition, license, hash, link
  data/rulings/*.jsonl      ruling records with reviewer sign-off
  results/                  findings as CSV and JSONL, each labelled
  README.md                 framing per 3.1.6, sources, how to reproduce
```

### 3.3 Core types (Lean 4)

```lean
structure VerseRef where
  surah : Fin 114        -- 0-based internally; display 1-based
  verse : Nat
deriving DecidableEq, Repr

inductive School | hanafi | maliki | shafii | hanbali
deriving DecidableEq, Repr

inductive Value | wajib | mandub | mubah | makruh | haram   -- the 5 legal values
deriving DecidableEq, Repr

structure Citation where
  book : String          -- e.g. "al-Sirajiyya"
  volume : Option Nat
  page : String
deriving Repr

structure Ruling where
  id : String
  verses : List VerseRef
  act : String           -- controlled vocabulary in data/acts.md
  value : Value
  school : School
  source : Citation
  reviewer : Option String   -- who checked it, if anyone
deriving Repr

inductive ResolutionKind | naskh | takhsis | taqyid | jam | tarjih
structure Resolution where
  a b : String            -- Ruling ids
  kind : ResolutionKind
  source : Citation
```

Well-formedness theorem per generated ruling list: every `VerseRef` names an existing verse (pattern from lean-us-law's reference layer).

### 3.4 Inheritance pilot spec

- `Heirs` = counts per class: husband, wife (0–4), son, daughter, son's son, son's daughter, father, mother, paternal grandfather, grandmother, full brother, full sister, consanguine brother and sister, uterine brother and sister. Start with these; add others only with a citation.

- `fixedShares : School → Heirs → List (Heir × ℚ)` with each share's verse as a comment and a `Citation` value.

- `distribute : School → Heirs → List (Heir × ℚ)` applies blocking (hajb), fixed shares, residuary (ta'sib), then 'awl or radd.

- Theorems (phase 2, Hanafi; phase 3, others):

  1. `distribute_nonneg`: every share ≥ 0.

  2. `distribute_sum_one`: if at least 1 heir exists, shares sum to exactly 1 (for Shafi'i/Maliki classical radd, state the treasury share explicitly as its own entry).

  3. `awl_proportional`: under 'awl, every fixed share is scaled by the same factor.

  4. Textbook cases as `example … := by decide` or `norm_num`, at least the 4 cases in section 2 plus 6 more taken from a cited textbook, each with its citation.

- School differences go in `results/differences.csv`: configuration, school A result, school B result, citation for each.

### 3.5 Checks and definition of finished, per phase

| Phase | Finished when |
|---|---|
| 0 | `lake build` passes on an empty project; `data/SOURCES.md` has Tanzil edition, license link, SHA-256 |
| 1 | `Text/Counts.lean` proves 114 and 6,236 with no `sorry`; hash check passes; audit passes |
| 2 | Theorems 1–4 proved for Hanafi; 10 textbook cases pass; wording lint passes |
| 3 | Same for 3 more schools; `differences.csv` produced, every row cited |
| 4 | Every released ruling has `reviewer` set; README framing approved by a reviewer |

Only the smallest check runs locally (`lake build QuranLean.Faraid.Theorems`, `python tools/lint_wording.py`); the full build runs in CI on a self-hosted runner, never paid GitHub Actions minutes.

### 3.6 Open items for the owner

The 5 review points in the chat answer: framing, pilot scope, schools, reviewer, and repo visibility and license.
