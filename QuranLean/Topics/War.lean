/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.WarReadings
import QuranLean.Topics.Naskh
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `WarReadings.lean`.

  The readings name several claimed abrogations of the key verses, some held by
  the scholar, most only reported (and often rejected). This file lists them and
  proves, against the 3 lists of `Naskh.lean` (al-Suyuti, Shah Wali Allah, no
  abrogation), which lists count each pair. Lean checks the lookup, never which
  view is right.
-/
namespace QuranLean.Topics.War
open QuranLean.Kernel

/-- 1 abrogation claim named in this topic's readings. -/
structure NaskhClaim where
  abrogated  : VerseRef
  abrogating : VerseRef
  note       : String
  deriving Repr

/-- The claims, with who holds or reports them (see the readings for each). -/
def naskhClaims : List NaskhClaim := [
  ⟨⟨2, 190⟩, ⟨9, 5⟩, "Reported by Ibn Kathir from Ibn Zayd, which he rejects, and by al-Qurtubi; al-Tabari also keeps 2:190 in force."⟩,
  ⟨⟨2, 190⟩, ⟨9, 36⟩, "Reported by al-Tabari and al-Qurtubi from Ibn Zayd and al-Rabi'; al-Tabari rejects it."⟩,
  ⟨⟨2, 191⟩, ⟨9, 5⟩, "Held by al-Tabari; reported by al-Qurtubi from Qatada, while al-Qurtubi keeps 2:191 in force."⟩,
  ⟨⟨2, 191⟩, ⟨2, 193⟩, "Held by al-Tabari; al-Qurtubi finds more apparent the reading of 2:193 as unconditional."⟩,
  ⟨⟨2, 193⟩, ⟨9, 29⟩, "Reported and rejected by Tabatabai: the 2 verses address different groups."⟩,
  ⟨⟨8, 61⟩, ⟨9, 5⟩, "Reported by al-Tabari (from Qatada, rejected), al-Qurtubi and Tabatabai."⟩,
  ⟨⟨8, 61⟩, ⟨9, 36⟩, "Reported by al-Qurtubi from Qatada and Ikrima."⟩,
  ⟨⟨8, 61⟩, ⟨9, 29⟩, "Reported by Tabatabai from Ibn Abbas."⟩,
  ⟨⟨8, 61⟩, ⟨47, 35⟩, "Reported by al-Qurtubi from Ibn Abbas."⟩,
  ⟨⟨9, 5⟩, ⟨47, 4⟩, "On captives, reported by al-Qurtubi from al-Dahhak, al-Suddi and Ata; he holds both verses stand."⟩,
  ⟨⟨47, 4⟩, ⟨9, 5⟩, "On captives, reported by al-Qurtubi from Mujahid and Qatada; he holds both verses stand."⟩,
  ⟨⟨60, 8⟩, ⟨9, 5⟩, "Reported by al-Tabari and al-Qurtubi from Qatada; rejected by al-Tabari and Tabatabai."⟩
]

/-- The list counts the claim when it has exactly this pair. -/
def counts (l : Naskh.NaskhList) (a b : VerseRef) : Bool :=
  l.pairs.any fun p => p.abrogated == a && p.abrogating == b

/-- The ids of the lists that count the pair. -/
def countedBy (a b : VerseRef) : List String :=
  (Naskh.lists.filter fun l => counts l a b).map (·.id)

/-- The 2 abrogations a reading here holds itself (al-Tabari on 2:191) are in
    none of the 3 lists. -/
theorem tabari_2_191_pairs_in_no_list :
    countedBy ⟨2, 191⟩ ⟨9, 5⟩ = [] ∧ countedBy ⟨2, 191⟩ ⟨2, 193⟩ = [] := by decide

/-- The sword-verse claims on 2:190, 8:61 and 60:8 (lifted by 9:5) are in none
    of the 3 lists. -/
theorem sword_verse_pairs_in_no_list :
    countedBy ⟨2, 190⟩ ⟨9, 5⟩ = [] ∧ countedBy ⟨8, 61⟩ ⟨9, 5⟩ = [] ∧
    countedBy ⟨60, 8⟩ ⟨9, 5⟩ = [] := by decide

/-- No claim named in this topic is counted by any of the 3 lists. -/
theorem claims_in_no_list : naskhClaims.all (fun c => countedBy c.abrogated c.abrogating = []) = true := by
  decide

/-- No list names any key verse of this topic as abrogated, by any verse. -/
theorem key_verses_in_no_list :
    Naskh.lists.all (fun l => l.pairs.all fun p => !topic.keyVerses.contains p.abrogated) = true := by
  decide

/-- Every verse named in the claims exists. -/
theorem claims_cite : naskhClaims.all (fun c => c.abrogated.valid && c.abrogating.valid) = true := by
  decide

/-! ## Website data -/

def claimJson (c : NaskhClaim) : String :=
  Naskh.jobj [("abrogated", Naskh.jstr c.abrogated.key), ("abrogating", Naskh.jstr c.abrogating.key),
    ("note", Naskh.jstr c.note),
    ("countedBy", Naskh.jarr ((countedBy c.abrogated c.abrogating).map Naskh.jstr))]

/-- Extra topic data for the website, as a JSON value (`null` when none). -/
def extraJson : String :=
  Naskh.jobj [("naskhClaims", Naskh.jarr (naskhClaims.map claimJson)),
    ("lists", Naskh.jarr (Naskh.lists.map fun l => Naskh.jobj [("id", Naskh.jstr l.id), ("scholar", Naskh.jstr l.scholar)]))]

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.War.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed"),
   ("QuranLean.Topics.War.tabari_2_191_pairs_in_no_list",
    "al-Tabari's view that 2:193 and 9:5 lifted the Sacred Mosque limit in 2:191 is in none of the 3 abrogation lists"),
   ("QuranLean.Topics.War.sword_verse_pairs_in_no_list",
    "The claims that 9:5 lifted 2:190, 8:61 or 60:8 are in none of the 3 abrogation lists"),
   ("QuranLean.Topics.War.claims_in_no_list",
    "None of the 12 abrogation claims named in these readings is counted by al-Suyuti, Shah Wali Allah or the no-abrogation view"),
   ("QuranLean.Topics.War.key_verses_in_no_list",
    "None of the 3 lists names any key verse of this topic as abrogated"),
   ("QuranLean.Topics.War.claims_cite", "Every verse named in the abrogation claims exists")]

end QuranLean.Topics.War
