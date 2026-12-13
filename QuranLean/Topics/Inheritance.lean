/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.InheritanceReadings
/-!
  Hand-written theorems for this topic. The readings themselves are generated
  from data/readings into `InheritanceReadings.lean`.
-/
namespace QuranLean.Topics.Inheritance
open QuranLean.Kernel

/-- Extra topic data for the website, as a JSON value (`null` when none). -/
def extraJson : String := "null"

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.Inheritance.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed")]

end QuranLean.Topics.Inheritance
