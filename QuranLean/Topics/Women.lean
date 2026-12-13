/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.WomenReadings
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `WomenReadings.lean`.

  These check the encoding of the readings, never the Quran itself.
-/
namespace QuranLean.Topics.Women
open QuranLean.Kernel

/-- Extra topic data for the website, as a JSON value (`null` when none). -/
def extraJson : String := "null"

/-- The readings that cite verse `v`. -/
def readingsOn (v : VerseRef) : List Reading := topic.readings.filter (·.verses.contains v)

/-- Reading `r` gives act `a` the value `x` in at least 1 of its rules. -/
def rates (r : Reading) (a : String) (x : Value) : Bool :=
  r.rules.any fun n => n.act == a && n.value == x

/-- Every key verse of the topic is covered by at least 3 readings. -/
theorem key_verses_have_three_readings :
    topic.keyVerses.all (fun v => 3 ≤ (readingsOn v).length) = true := by decide

/-- Every reading on 4:3 forbids a man to marry more than 1 wife when he fears
    he will not be just. -/
theorem fears_injustice_limits_to_one :
    (readingsOn ⟨4, 3⟩).all (fun r => r.rules.any fun n =>
      n.act == "marry-more-than-one-wife" && n.value == .haram &&
      n.conds.contains ⟨"fears-injustice", true⟩) = true := by decide

/-- The readings on 4:129 that encode the husband's duty of practical equal
    treatment all make it required, and there are at least 3 of them. -/
theorem practical_equality_required :
    3 ≤ ((readingsOn ⟨4, 129⟩).filter (rates · "treat-wives-equally-in-practice" .wajib)).length ∧
    (readingsOn ⟨4, 129⟩).all (fun r => !rates r "treat-wives-equally-in-practice" .mubah) = true := by
  decide

/-- The 33:59 tension is in the data: Tabari encodes drawing the outer garment as
    required, Asad as recommended. -/
theorem outer_garment_values_differ :
    rates r_women_33_59_tabari "draw-outer-garment" .wajib = true ∧
    rates r_women_33_59_asad "draw-outer-garment" .mandub = true := by decide

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.Women.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed"),
   ("QuranLean.Topics.Women.key_verses_have_three_readings",
    "Each key verse (4:3, 4:129, 4:34, 2:228, 2:282, 24:31, 33:59) has at least 3 readings"),
   ("QuranLean.Topics.Women.fears_injustice_limits_to_one",
    "Every reading on 4:3 forbids marrying more than 1 wife to a man who fears he will not be just"),
   ("QuranLean.Topics.Women.practical_equality_required",
    "At least 3 readings on 4:129 make equal treatment of wives in practice required, and none makes it merely allowed"),
   ("QuranLean.Topics.Women.outer_garment_values_differ",
    "On 33:59 Tabari's reading makes drawing the outer garment required and Asad's makes it recommended")]

end QuranLean.Topics.Women
