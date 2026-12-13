/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.MoneyReadings
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `MoneyReadings.lean`. These check the encoding of the
  readings, never the Quran itself.
-/
namespace QuranLean.Topics.Money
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

/-- Every reading on 3:130 forbids taking riba, and no rule in the topic makes the
    ban depend on the increase being a multiple of the loan. -/
theorem riba_ban_not_tied_to_doubling :
    (readingsOn ⟨3, 130⟩).all (rates · "take-riba" .haram) = true ∧
    topic.readings.all (fun r => r.rules.all fun n =>
      !n.conds.any (·.atom == "increase-is-multiple")) = true := by decide

/-- Every reading on 24:33 forbids forcing a slave girl into prostitution. -/
theorem forced_prostitution_forbidden :
    (readingsOn ⟨24, 33⟩).all (rates · "force-slave-girl-into-prostitution" .haram) = true := by
  decide

/-- The 24:33 tension is in the data: Tabari encodes granting the freedom contract
    as required, Qurtubi as recommended. -/
theorem mukataba_values_differ :
    rates r_money_24_33_tabari "grant-mukataba" .wajib = true ∧
    rates r_money_24_33_qurtubi "grant-mukataba" .mandub = true := by decide

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.Money.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed"),
   ("QuranLean.Topics.Money.key_verses_have_three_readings",
    "Each key verse (2:275 to 2:279, 3:130, 9:60, 4:92, 24:33, 90:13) has at least 3 readings"),
   ("QuranLean.Topics.Money.riba_ban_not_tied_to_doubling",
    "Every reading on 3:130 forbids riba, and no encoded rule makes the ban depend on the increase being doubled"),
   ("QuranLean.Topics.Money.forced_prostitution_forbidden",
    "Every reading on 24:33 forbids forcing a slave girl into prostitution"),
   ("QuranLean.Topics.Money.mukataba_values_differ",
    "On 24:33 Tabari's reading makes granting a freedom contract required and Qurtubi's makes it recommended")]

end QuranLean.Topics.Money
