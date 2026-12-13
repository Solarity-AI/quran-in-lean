/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.NaskhReadings
import QuranLean.Text.Order
import QuranLean.Kernel.Ref
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `NaskhReadings.lean`.

  This file encodes 3 lists of abrogated verses (al-Suyuti, Shah Wali Allah and
  the view that no verse is abrogated), and the staged ban on wine. Each list is
  data with a citation: Lean checks the encoding (every verse exists, the
  abrogating surah does not come earlier in the order of revelation, no verse
  abrogates itself through a chain), never which view is right.
-/
namespace QuranLean.Topics.Naskh
open QuranLean.Kernel QuranLean.Text

/-- 1 claimed abrogation: the ruling of `abrogated` was lifted by `abrogating`. -/
structure Abrogation where
  abrogated  : VerseRef
  abrogating : VerseRef
  note       : String
  deriving Repr

/-- 1 scholar's list of abrogations, with its citation. -/
structure NaskhList where
  id      : String
  scholar : String
  work    : String
  locator : String
  url     : String
  pairs   : List Abrogation
  deriving Repr

/-- The pair as 2 verse references, without the note. -/
def Abrogation.edge (a : Abrogation) : VerseRef × VerseRef := (a.abrogated, a.abrogating)

/-- Forward in time: the abrogating verse's surah is not earlier in the order of
    revelation than the abrogated verse's surah. The Tanzil order in
    `QuranLean/Text/Order.lean` dates whole surahs only, so 2 verses of 1 surah
    always pass, and a verse revealed later than the rest of its surah is not
    seen. -/
def Abrogation.forward (a : Abrogation) : Bool :=
  orderOf a.abrogating.surah ≥ orderOf a.abrogated.surah

/-- Both verses of the pair exist. -/
def Abrogation.cites (a : Abrogation) : Bool := a.abrogated.valid && a.abrogating.valid

/-- The longest chain of abrogations that starts at `v` (how many times its ruling
    was passed on), computed with `fuel` steps. Structural recursion on `fuel`, so
    `decide` can evaluate it. -/
def chainFrom (ps : List Abrogation) : Nat → VerseRef → Nat
  | 0, _ => 0
  | n + 1, v =>
    (ps.filter fun p => p.abrogated == v).foldl
      (fun m p => max m (chainFrom ps n p.abrogating + 1)) 0

/-- The rank of a verse in the list: its longest outgoing chain. -/
def NaskhList.rank (l : NaskhList) (v : VerseRef) : Nat := chainFrom l.pairs (l.pairs.length + 1) v

/-- Acyclic: along every pair the rank strictly falls from the abrogated verse to
    the abrogating one. A cycle would need the rank to fall all the way round and
    come back to where it started, which is impossible, so a list that passes has
    no cycle (in particular no verse abrogates itself). -/
def NaskhList.acyclic (l : NaskhList) : Bool :=
  l.pairs.all fun p => l.rank p.abrogating < l.rank p.abrogated

def NaskhList.cites (l : NaskhList) : Bool := l.pairs.all Abrogation.cites

/-! ## 1. al-Suyuti, al-Itqan, type 47

  His final list: 21 verses he calls abrogated (with disagreement on some), of
  which he judges 4:8 and 24:58 to stand, plus 2:115, to reach 20. Verse numbers
  of the abrogating verses are those the editors of the printed al-Itqan (and,
  where the Itqan copy gives none, the translator of al-Fawz al-Kabir) put in
  brackets. 3 entries name no Quranic abrogating verse and are kept out of
  `pairs`: see `suyutiNoVerse`. -/

def suyuti : NaskhList where
  id := "suyuti"
  scholar := "al-Suyuti"
  work := "al-Itqan fi 'Ulum al-Qur'an"
  locator := "type 47 (on the abrogating and the abrogated)"
  url := "https://archive.org/details/20250816_20250816_1144"
  pairs := [
    ⟨⟨2, 180⟩, ⟨4, 11⟩, "Bequest to parents and kin, by the verse of inheritance; others say by the hadith on no bequest to an heir, or by consensus."⟩,
    ⟨⟨2, 184⟩, ⟨2, 185⟩, "Ransom for those able to fast, by the command that whoever witnesses the month fasts it."⟩,
    ⟨⟨2, 183⟩, ⟨2, 187⟩, "The likeness to earlier fasting (no eating or relations at night after sleep), by the permission of the night of the fast."⟩,
    ⟨⟨2, 217⟩, ⟨9, 36⟩, "Fighting in the sacred month called grave, by the command to fight the idolaters all together."⟩,
    ⟨⟨2, 240⟩, ⟨2, 234⟩, "A year's provision for widows, by the waiting period of 4 months and 10 days; the bequest also by inheritance."⟩,
    ⟨⟨2, 284⟩, ⟨2, 286⟩, "Being called to account for what is in the self, by God not burdening a soul beyond its capacity."⟩,
    ⟨⟨3, 102⟩, ⟨64, 16⟩, "Fear of God as is His due, by fear of God as far as you can; others say it stands."⟩,
    ⟨⟨4, 33⟩, ⟨8, 75⟩, "Shares for those bound by oath, by the priority of blood relatives."⟩,
    ⟨⟨4, 15⟩, ⟨24, 2⟩, "Confinement for indecency, by the verse of al-Nur on flogging."⟩,
    ⟨⟨5, 42⟩, ⟨5, 49⟩, "The choice to judge between them or turn away, by the command to judge by what God revealed."⟩,
    ⟨⟨5, 106⟩, ⟨65, 2⟩, "Witnesses from outside your community, by witnesses of justice from among you."⟩,
    ⟨⟨8, 65⟩, ⟨8, 66⟩, "20 standing against 200, by the lightened ratio in the next verse."⟩,
    ⟨⟨9, 41⟩, ⟨24, 61⟩, "Going out light or heavy, by the verses of excuse: no blame on the blind (the Itqan editors cite al-Nur; the Fawz translator cites 48:17)."⟩,
    ⟨⟨9, 41⟩, ⟨9, 91⟩, "Going out light or heavy, by the verses of excuse: no blame on the weak (9:91-92)."⟩,
    ⟨⟨9, 41⟩, ⟨9, 122⟩, "Going out light or heavy, by the believers not all going out at once."⟩,
    ⟨⟨24, 3⟩, ⟨24, 32⟩, "The fornicator marrying only a fornicator, by the command to marry the unmarried among you."⟩,
    ⟨⟨33, 52⟩, ⟨33, 50⟩, "No more women lawful to the Prophet, by the verse listing the wives made lawful to him."⟩,
    ⟨⟨58, 12⟩, ⟨58, 13⟩, "Charity before a private talk with the Prophet, by the next verse."⟩,
    ⟨⟨60, 11⟩, ⟨8, 41⟩, "Paying back those whose wives left, by the verse of booty; others say by the sword verse (not encoded), or that it stands."⟩,
    ⟨⟨73, 2⟩, ⟨73, 20⟩, "Night prayer, by the end of the surah, itself said to be lifted by the 5 daily prayers."⟩,
    ⟨⟨2, 115⟩, ⟨2, 144⟩, "Facing any direction, by facing the Sacred Mosque; the 1 verse he adds to reach 20."⟩
  ]

/-- al-Suyuti's entries with no Quranic abrogating verse, kept out of `suyuti.pairs`:
    4:8 and 24:58 (said abrogated, which he rejects), and 5:2 (abrogated by the
    permission to fight in the sacred months, with no verse named). -/
def suyutiNoVerse : List (VerseRef × String) :=
  [(⟨4, 8⟩, "Giving to relatives present at the division: said abrogated, said not; he judges it stands."),
   (⟨5, 2⟩, "The sacred month: by the permission to fight in it, no verse named."),
   (⟨24, 58⟩, "Asking leave to enter: said abrogated, said not; he judges it stands.")]

/-- The pairs of al-Suyuti's list whose abrogating surah comes before the abrogated
    one in the Tanzil order of revelation (which dates whole surahs only). -/
def suyuti_out_of_order : List (VerseRef × VerseRef) :=
  [(⟨4, 33⟩, ⟨8, 75⟩), (⟨5, 106⟩, ⟨65, 2⟩), (⟨9, 41⟩, ⟨24, 61⟩), (⟨60, 11⟩, ⟨8, 41⟩)]

/-! ## 2. Shah Wali Allah, al-Fawz al-Kabir

  Going through al-Suyuti's list he keeps abrogation in only 5 verses and reads
  the rest so that both verses stand. -/

def shahWaliAllah : NaskhList where
  id := "shah-wali-allah"
  scholar := "Shah Wali Allah"
  work := "al-Fawz al-Kabir fi Usul al-Tafsir"
  locator := "part 2, chapter on the abrogating and the abrogated verses"
  url := "https://archive.org/details/usul-tafsir"
  pairs := [
    ⟨⟨2, 180⟩, ⟨4, 11⟩, "Bequest, by the verse of inheritance; the hadith on no bequest to an heir only explains it."⟩,
    ⟨⟨2, 240⟩, ⟨2, 234⟩, "A year's provision for widows, by the waiting period of 4 months and 10 days."⟩,
    ⟨⟨8, 65⟩, ⟨8, 66⟩, "20 standing against 200, by the next verse."⟩,
    ⟨⟨33, 52⟩, ⟨33, 50⟩, "No more women lawful to the Prophet; he holds the abrogating verse may come earlier in recitation."⟩,
    ⟨⟨58, 12⟩, ⟨58, 13⟩, "Charity before a private talk, by the next verse."⟩
  ]

/-! ## 3. No abrogation inside the Quran

  Muhammad Asad (note on 2:106) reads 2:106 as the Quran superseding earlier
  dispensations and rejects that any Quranic verse lifted another. The classical
  precedent usually named for this view is Abu Muslim al-Isfahani; no copy of
  his work was opened, so the list cites Asad only. -/

def noNaskh : NaskhList where
  id := "no-abrogation"
  scholar := "Muhammad Asad"
  work := "The Message of the Qur'an"
  locator := "on 2:106"
  url := "https://archive.org/download/quran_asad/quran_asad_djvu.txt"
  pairs := []

def lists : List NaskhList := [suyuti, shahWaliAllah, noNaskh]

/-- A 2-cycle fails the check. -/
example : (NaskhList.mk "t" "" "" "" "" [⟨⟨2, 1⟩, ⟨2, 2⟩, ""⟩, ⟨⟨2, 2⟩, ⟨2, 1⟩, ""⟩]).acyclic = false := by
  decide
/-- A verse abrogating itself fails the check. -/
example : (NaskhList.mk "t" "" "" "" "" [⟨⟨2, 1⟩, ⟨2, 1⟩, ""⟩]).acyclic = false := by decide

/-! ### Theorems on the lists -/

/-- Every verse in al-Suyuti's list exists. -/
theorem suyuti_cites : suyuti.cites = true := by decide

/-- Exactly 4 of al-Suyuti's pairs have their abrogating surah earlier in the
    Tanzil order: `suyuti_out_of_order`, in list order. -/
theorem suyuti_out_of_order_exact :
    (suyuti.pairs.filter fun p => !p.forward).map Abrogation.edge = suyuti_out_of_order := by decide

/-- Every other pair of al-Suyuti's list is forward in time (per surah). -/
theorem suyuti_forward :
    suyuti.pairs.all (fun p => p.forward || suyuti_out_of_order.contains p.edge) = true := by decide

/-- al-Suyuti's list has no cycle. -/
theorem suyuti_acyclic : suyuti.acyclic = true := by decide

/-- 21 pairs over 19 abrogated verses, plus 3 entries with no abrogating verse:
    the 21 he lists, plus 2:115. -/
theorem suyuti_counts :
    suyuti.pairs.length = 21 ∧ (suyuti.pairs.map (·.abrogated)).eraseDups.length = 19 ∧
    suyutiNoVerse.length = 3 := by decide

theorem shahWaliAllah_cites : shahWaliAllah.cites = true := by decide

/-- All 5 of Shah Wali Allah's pairs are forward in time (per surah). -/
theorem shahWaliAllah_forward : shahWaliAllah.pairs.all Abrogation.forward = true := by decide

theorem shahWaliAllah_acyclic : shahWaliAllah.acyclic = true := by decide

/-- Every pair Shah Wali Allah keeps is also in al-Suyuti's list. -/
theorem shahWaliAllah_within_suyuti :
    shahWaliAllah.pairs.all (fun p => (suyuti.pairs.map Abrogation.edge).contains p.edge) = true := by
  decide

theorem noNaskh_cites : noNaskh.cites = true := by decide
theorem noNaskh_forward : noNaskh.pairs.all Abrogation.forward = true := by decide
theorem noNaskh_acyclic : noNaskh.acyclic = true := by decide
/-- The no-abrogation view lists no pair. -/
theorem noNaskh_empty : noNaskh.pairs = [] := rfl

/-! ## The staged ban on wine

  The stages follow the classical staged account (as al-Qurtubi gives it on 5:90:
  2:219, then 4:43, then al-Ma'ida), with the Meccan 16:67 first. The order of
  2:219 and 4:43 is disputed (Tabatabai places 4:43 first; see the tension
  `naskh-wine-sequence`), and Asad reads 4:43 as still standing; this models 1
  account, not a verdict. Each stage holds the rules in force after it; the
  values (`mubah` until the last stage, as Ibn Kathir on 16:67 and al-Qurtubi on
  5:90 describe drinking before the ban) are this model's encoding. -/

/-- 1 stage: its verses and the rules in force after it. -/
structure Stage where
  verses : List VerseRef
  note   : String
  rules  : List Norm
  deriving Repr

/-- No 2 rules of the stage demand opposite things in the same case. -/
def Stage.followable (s : Stage) : Bool := s.rules.all fun a => s.rules.all fun b => !a.clash b

/-- The place of the stage's first verse in the order of revelation (per surah). -/
def Stage.order (s : Stage) : Nat := orderOf (s.verses.headD default).surah

/-- The act is forbidden to `who` under every condition: some rule forbids it with
    no condition, and no rule gives it any other value. -/
def Stage.forbidsAlways (s : Stage) (who act : String) : Bool :=
  s.rules.any (fun n => n.who == who && n.act == act && n.value == .haram && n.conds.isEmpty) &&
  s.rules.all (fun n => !(n.who == who && n.act == act) || n.value == .haram)

def wineStages : List Stage := [
  ⟨[⟨16, 67⟩], "Intoxicant and good provision from the fruits named side by side; Ibn Kathir reads it as still permitted then.",
    [⟨"believer", "drink-wine", .mubah, []⟩]⟩,
  ⟨[⟨2, 219⟩], "Great sin and some benefit, the sin greater: a first hint, not yet forbidden in plain words.",
    [⟨"believer", "drink-wine", .mubah, []⟩]⟩,
  ⟨[⟨4, 43⟩], "Do not approach prayer while intoxicated; drinking itself not yet forbidden.",
    [⟨"believer", "drink-wine", .mubah, []⟩,
     ⟨"believer", "pray-while-intoxicated", .haram, []⟩]⟩,
  ⟨[⟨5, 90⟩, ⟨5, 91⟩], "Wine and gambling are filth from Satan's work: shun them.",
    [⟨"believer", "drink-wine", .haram, []⟩,
     ⟨"believer", "pray-while-intoxicated", .haram, []⟩]⟩
]

/-- Every verse of every stage exists. -/
theorem wine_cites : wineStages.all (fun s => !s.verses.isEmpty && s.verses.all VerseRef.valid) = true := by
  decide

/-- The stages follow the order of revelation: each stage's surah is not earlier
    than the previous one's (16, 2, 4, 5 are places 70, 87, 92, 112). -/
theorem wine_in_order :
    (wineStages.zip wineStages.tail).all (fun (a, b) => a.order ≤ b.order) = true := by decide

/-- The final stage forbids drinking wine to the believer under every condition. -/
theorem wine_final_forbids : (wineStages.getLast?.map (·.forbidsAlways "believer" "drink-wine")) = some true := by
  decide

/-- No earlier stage forbids it yet: the ban comes only at the last stage. -/
theorem wine_earlier_allow :
    (wineStages.dropLast.all fun s => !s.forbidsAlways "believer" "drink-wine") = true := by decide

/-- Every stage's rules can be followed together. -/
theorem wine_followable : wineStages.all Stage.followable = true := by decide

/-! ## Website data -/

def jesc (s : String) : String :=
  s.foldl (fun acc c => acc ++ match c with
    | '"' => "\\\"" | '\\' => "\\\\" | '\n' => "\\n" | c => c.toString) ""
def jstr (s : String) : String := "\"" ++ jesc s ++ "\""
def jarr (l : List String) : String := "[" ++ ",".intercalate l ++ "]"
def jobj (l : List (String × String)) : String :=
  "{" ++ ",".intercalate (l.map fun (k, v) => jstr k ++ ":" ++ v) ++ "}"

def pairJson (p : Abrogation) : String :=
  jobj [("pair", jstr (p.abrogated.key ++ "→" ++ p.abrogating.key)),
        ("abrogated", jstr p.abrogated.key), ("abrogating", jstr p.abrogating.key),
        ("note", jstr p.note), ("forward", if p.forward then "true" else "false")]

def listJson (l : NaskhList) : String :=
  jobj [("id", jstr l.id), ("scholar", jstr l.scholar), ("work", jstr l.work),
        ("locator", jstr l.locator), ("url", jstr l.url), ("count", toString l.pairs.length),
        ("pairs", jarr (l.pairs.map pairJson))]

def stageJson (s : Stage) : String :=
  jobj [("verses", jarr (s.verses.map (jstr ∘ VerseRef.key))), ("order", toString s.order),
        ("note", jstr s.note),
        ("rules", jarr (s.rules.map fun n =>
          jobj [("who", jstr n.who), ("act", jstr n.act), ("value", jstr n.value.name)]))]

/-- Extra topic data for the website, as a JSON value (`null` when none). -/
def extraJson : String :=
  jobj [("lists", jarr (lists.map listJson)),
        ("suyutiNoVerse", jarr (suyutiNoVerse.map fun (v, n) =>
          jobj [("verse", jstr v.key), ("note", jstr n)])),
        ("wineStages", jarr (wineStages.map stageJson))]

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.Naskh.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed"),
   ("QuranLean.Topics.Naskh.suyuti_cites", "Every verse in al-Suyuti's list exists"),
   ("QuranLean.Topics.Naskh.suyuti_forward",
    "Each of al-Suyuti's pairs has the abrogating surah no earlier in the order of revelation, except the 4 named out of order"),
   ("QuranLean.Topics.Naskh.suyuti_out_of_order_exact",
    "Exactly 4 of al-Suyuti's pairs (4:33 by 8:75, 5:106 by 65:2, 9:41 by 24:61, 60:11 by 8:41) have the abrogating surah earlier in the per-surah order"),
   ("QuranLean.Topics.Naskh.suyuti_acyclic", "No chain of al-Suyuti's pairs leads back to where it started"),
   ("QuranLean.Topics.Naskh.suyuti_counts",
    "al-Suyuti's list has 21 pairs over 19 abrogated verses, plus 3 entries with no abrogating verse"),
   ("QuranLean.Topics.Naskh.shahWaliAllah_cites", "Every verse in Shah Wali Allah's list exists"),
   ("QuranLean.Topics.Naskh.shahWaliAllah_forward",
    "Each of Shah Wali Allah's 5 pairs has the abrogating surah no earlier in the order of revelation"),
   ("QuranLean.Topics.Naskh.shahWaliAllah_acyclic", "No chain of Shah Wali Allah's pairs leads back to where it started"),
   ("QuranLean.Topics.Naskh.shahWaliAllah_within_suyuti", "Every pair Shah Wali Allah keeps is also in al-Suyuti's list"),
   ("QuranLean.Topics.Naskh.noNaskh_cites", "The no-abrogation list cites no missing verse"),
   ("QuranLean.Topics.Naskh.noNaskh_forward", "The no-abrogation list has no pair out of order"),
   ("QuranLean.Topics.Naskh.noNaskh_acyclic", "The no-abrogation list has no cycle"),
   ("QuranLean.Topics.Naskh.noNaskh_empty", "The no-abrogation view lists no pair"),
   ("QuranLean.Topics.Naskh.wine_cites", "Every verse of the wine stages exists"),
   ("QuranLean.Topics.Naskh.wine_in_order",
    "In the classical staged account, the wine stages (16:67, 2:219, 4:43, 5:90-91) follow the order of revelation, per surah"),
   ("QuranLean.Topics.Naskh.wine_final_forbids",
    "The final stage forbids the believer to drink wine under every condition"),
   ("QuranLean.Topics.Naskh.wine_earlier_allow", "In the classical staged account, no stage before the last forbids drinking wine outright"),
   ("QuranLean.Topics.Naskh.wine_followable", "Every wine stage's rules can be followed together")]

end QuranLean.Topics.Naskh
