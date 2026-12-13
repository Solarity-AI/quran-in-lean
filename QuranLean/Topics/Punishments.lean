/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.PunishmentsReadings
import QuranLean.Topics.Naskh
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `PunishmentsReadings.lean`.
-/
namespace QuranLean.Topics.Punishments
open QuranLean.Kernel

/-- Extra topic data for the website, as a JSON value (`null` when none). -/
def extraJson : String := "null"

/-- Whether a list names `(abrogated, abrogating)` as one of its pairs. -/
def inList (l : Naskh.NaskhList) (abrogated abrogating : VerseRef) : Bool :=
  (l.pairs.map Naskh.Abrogation.edge).contains (abrogated, abrogating)

/-- Ibn Kathir and al-Qurtubi say 24:2 lifted the confinement of 4:15. Of the 3
    encoded lists only al-Suyuti's has the pair. -/
theorem naskh_4_15_by_24_2_lists :
    inList Naskh.suyuti ⟨4, 15⟩ ⟨24, 2⟩ = true ∧
    inList Naskh.shahWaliAllah ⟨4, 15⟩ ⟨24, 2⟩ = false ∧
    inList Naskh.noNaskh ⟨4, 15⟩ ⟨24, 2⟩ = false := by decide

/-- Al-Tabari, Ibn Kathir and Tabatabai say 24:2 lifted the harm of 4:16. None of
    the 3 encoded lists has the pair. -/
theorem naskh_4_16_by_24_2_lists :
    inList Naskh.suyuti ⟨4, 16⟩ ⟨24, 2⟩ = false ∧
    inList Naskh.shahWaliAllah ⟨4, 16⟩ ⟨24, 2⟩ = false ∧
    inList Naskh.noNaskh ⟨4, 16⟩ ⟨24, 2⟩ = false := by decide

/-- Ibn Kathir says 5:45 abrogated "the free for the free" in 2:178. None of the
    3 encoded lists has the pair. -/
theorem naskh_2_178_by_5_45_lists :
    inList Naskh.suyuti ⟨2, 178⟩ ⟨5, 45⟩ = false ∧
    inList Naskh.shahWaliAllah ⟨2, 178⟩ ⟨5, 45⟩ = false ∧
    inList Naskh.noNaskh ⟨2, 178⟩ ⟨5, 45⟩ = false := by decide

/-- In every classical and Shia reading, each rule that requires cutting a
    thief's hand also requires that the theft reached the minimum value. -/
theorem cut_needs_nisab :
    (topic.readings.filter (fun r => r.tradition != .modern)).all (fun r =>
      r.rules.all (fun n => !(n.act == "cut-thief-hand" && n.value == .wajib) ||
        n.conds.contains ⟨"reached-nisab", true⟩)) = true := by decide

/-- In all 5 readings of 24:4 the 80 lashes do not depend on repentance: no rule
    that requires them mentions it. -/
theorem accuser_flogged_despite_repentance :
    (topic.readings.filter (fun r => r.verses.contains ⟨24, 4⟩)).length = 5 ∧
    (topic.readings.filter (fun r => r.verses.contains ⟨24, 4⟩)).all (fun r =>
      r.rules.any (fun n => n.act == "flog-80-accuser" && n.value == .wajib) &&
      r.rules.all (fun n => !(n.act == "flog-80-accuser" && n.value == .wajib) ||
        n.conds.all (fun l => l.atom != "repented"))) = true := by decide

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.Punishments.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed"),
   ("QuranLean.Topics.Punishments.naskh_4_15_by_24_2_lists",
    "The pair 4:15 lifted by 24:2 is in al-Suyuti's list, not in Shah Wali Allah's nor the no-abrogation list"),
   ("QuranLean.Topics.Punishments.naskh_4_16_by_24_2_lists",
    "The pair 4:16 lifted by 24:2 is in none of the 3 encoded abrogation lists"),
   ("QuranLean.Topics.Punishments.naskh_2_178_by_5_45_lists",
    "The pair 2:178 lifted by 5:45 is in none of the 3 encoded abrogation lists"),
   ("QuranLean.Topics.Punishments.cut_needs_nisab",
    "In every classical and Shia reading, cutting a thief's hand requires the minimum value"),
   ("QuranLean.Topics.Punishments.accuser_flogged_despite_repentance",
    "All 5 readings of 24:4 require the 80 lashes, and in none of them does that rule depend on repentance")]

end QuranLean.Topics.Punishments
