/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.FreedomReadings
import QuranLean.Topics.Naskh
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `FreedomReadings.lean`.

  Where a reading says a key verse was abrogated, the theorems below state
  whether that pair is in each abrogation list of `Naskh.lean` (al-Suyuti, Shah
  Wali Allah, no abrogation), so the site can show which scholars count it.
  They check the encoding of the lists, never which view is right.
-/
namespace QuranLean.Topics.Freedom
open QuranLean.Kernel
open QuranLean.Topics.Naskh (NaskhList Abrogation suyuti shahWaliAllah noNaskh lists jobj jstr jarr)

/-- The list has the pair: `abrogated` lifted by `abrogating`. -/
def inList (l : NaskhList) (abrogated abrogating : VerseRef) : Bool :=
  l.pairs.any fun p => p.edge == (abrogated, abrogating)

/-- The list has any pair in which `v` is the abrogated verse. -/
def abrogatedIn (l : NaskhList) (v : VerseRef) : Bool :=
  l.pairs.any fun p => p.abrogated == v

/-- 1 claimed abrogation raised by a reading of this topic, with its tension. -/
structure Claimed where
  tension    : String
  abrogated  : VerseRef
  abrogating : VerseRef
  note       : String

/-- The abrogations the readings of this topic name, with the verse each names.
    al-Qurtubi on 2:256 quotes the command to strive against the unbelievers
    (9:73); on 109:6 he names the verse of the sword (9:5). -/
def claimed : List Claimed := [
  ⟨"freedom-2-217-naskh", ⟨2, 217⟩, ⟨9, 36⟩, "Fighting in the sacred month, by fighting the idolaters all together (al-Tabari)."⟩,
  ⟨"freedom-2-217-naskh", ⟨2, 217⟩, ⟨9, 5⟩, "Fighting in the sacred month, by the verse of the sword (named and rejected by Tabatabai)."⟩,
  ⟨"freedom-2-256-naskh", ⟨2, 256⟩, ⟨9, 73⟩, "No compulsion, by the command to strive against the unbelievers (a view al-Qurtubi records)."⟩,
  ⟨"freedom-marriage-book", ⟨2, 221⟩, ⟨5, 5⟩, "The ban on marrying idolatresses, lifted for women of the Book (a view al-Qurtubi records)."⟩,
  ⟨"freedom-marriage-book", ⟨5, 5⟩, ⟨2, 221⟩, "The reverse, rejected by al-Qurtubi and Tabatabai."⟩,
  ⟨"freedom-109-6-naskh", ⟨109, 6⟩, ⟨9, 5⟩, "To you your religion, by the verse of the sword (a view al-Qurtubi records)."⟩
]

/-! ### Abrogation lists -/

/-- 2:217 by 9:36 (the sacred-month clause) is in al-Suyuti's list only. -/
theorem naskh_2_217_by_9_36 :
    inList suyuti ⟨2, 217⟩ ⟨9, 36⟩ = true ∧ inList shahWaliAllah ⟨2, 217⟩ ⟨9, 36⟩ = false ∧
    inList noNaskh ⟨2, 217⟩ ⟨9, 36⟩ = false := by decide

/-- 2:217 by 9:5 is in none of the 3 lists. -/
theorem naskh_2_217_by_9_5_unlisted : lists.all (fun l => !inList l ⟨2, 217⟩ ⟨9, 5⟩) = true := by decide

/-- No list counts 2:256 as abrogated, by any verse. -/
theorem naskh_2_256_unlisted : lists.all (fun l => !abrogatedIn l ⟨2, 256⟩) = true := by decide

/-- No list counts 109:6 as abrogated, by any verse. -/
theorem naskh_109_6_unlisted : lists.all (fun l => !abrogatedIn l ⟨109, 6⟩) = true := by decide

/-- Neither 2:221 by 5:5 nor 5:5 by 2:221 is in any list. -/
theorem naskh_2_221_5_5_unlisted :
    lists.all (fun l => !inList l ⟨2, 221⟩ ⟨5, 5⟩ && !inList l ⟨5, 5⟩ ⟨2, 221⟩) = true := by decide

/-- Every claimed pair cites real verses and names a tension of this topic. -/
theorem claimed_ok :
    claimed.all (fun c => c.abrogated.valid && c.abrogating.valid &&
      tensions.any (·.id == c.tension)) = true := by decide

/-! ### Topic theorems -/

/-- The readings on the given verse. -/
def onVerse (v : VerseRef) : List Reading := topic.readings.filter (·.verses.contains v)

/-- Every reading on 2:256 forbids a Muslim to compel someone into Islam in some case. -/
theorem compulsion_forbidden_by_all :
    (onVerse ⟨2, 256⟩).all (fun r => r.rules.any fun n =>
      n.who == "muslim" && n.act == "compel-to-islam" && n.value == .haram) = true := by decide

/-- No reading lets a Muslim woman marry a non-Muslim: every rule on that case forbids it. -/
theorem no_reading_permits_muslim_woman :
    topic.readings.all (fun r => r.rules.all fun n =>
      !(n.act == "marry-non-muslim" && n.conds.contains ⟨"spouse-muslim-woman", true⟩) ||
      n.value == .haram) = true := by decide

/-- No reading forbids a Muslim man to marry a woman of the Book: every rule with
    that condition makes it permitted. -/
theorem no_reading_forbids_book_wife :
    topic.readings.all (fun r => r.rules.all fun n =>
      !(n.act == "marry-non-muslim" && n.conds.contains ⟨"spouse-muslim-man", true⟩ &&
        n.conds.contains ⟨"person-of-the-book", true⟩) || n.value == .mubah) = true := by decide

/-! ## Website data -/

/-- For each claimed abrogation: which lists count it. -/
def claimedJson (c : Claimed) : String :=
  jobj [("tension", jstr c.tension), ("pair", jstr (c.abrogated.key ++ "→" ++ c.abrogating.key)),
        ("note", jstr c.note),
        ("lists", jobj (lists.map fun l => (l.id, if inList l c.abrogated c.abrogating then "true" else "false")))]

/-- Extra topic data for the website, as a JSON value (`null` when none). -/
def extraJson : String := jobj [("naskhClaims", jarr (claimed.map claimedJson))]

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.Freedom.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed"),
   ("QuranLean.Topics.Freedom.naskh_2_217_by_9_36",
    "2:217 (fighting in the sacred month) lifted by 9:36 is in al-Suyuti's list, not in Shah Wali Allah's or the no-abrogation list"),
   ("QuranLean.Topics.Freedom.naskh_2_217_by_9_5_unlisted", "2:217 lifted by 9:5 is in none of the 3 lists"),
   ("QuranLean.Topics.Freedom.naskh_2_256_unlisted", "None of the 3 lists counts 2:256 (no compulsion) as abrogated"),
   ("QuranLean.Topics.Freedom.naskh_109_6_unlisted", "None of the 3 lists counts 109:6 as abrogated"),
   ("QuranLean.Topics.Freedom.naskh_2_221_5_5_unlisted",
    "Neither 2:221 lifted by 5:5 nor the reverse is in any of the 3 lists"),
   ("QuranLean.Topics.Freedom.claimed_ok",
    "Every abrogation a reading names cites real verses and has a tension"),
   ("QuranLean.Topics.Freedom.compulsion_forbidden_by_all",
    "Every reading on 2:256 forbids compelling someone into Islam in some case"),
   ("QuranLean.Topics.Freedom.no_reading_permits_muslim_woman",
    "No reading lets a Muslim woman marry a non-Muslim"),
   ("QuranLean.Topics.Freedom.no_reading_forbids_book_wife",
    "Every rule on a Muslim man marrying a woman of the Book makes it permitted")]

end QuranLean.Topics.Freedom
