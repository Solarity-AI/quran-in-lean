/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.WarReadings
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `WarReadings.lean`.
-/
namespace QuranLean.Topics.War
open QuranLean.Kernel

/-- Extra topic data for the website, as a JSON value (`null` when none). -/
def extraJson : String := "null"

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.War.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed")]

end QuranLean.Topics.War
