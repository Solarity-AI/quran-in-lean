/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Topics.Inheritance
import QuranLean.Topics.Naskh
import QuranLean.Topics.Women
import QuranLean.Topics.War
import QuranLean.Topics.Punishments
import QuranLean.Topics.Freedom
import QuranLean.Topics.Money
/-! Every topic, in the order the website shows them. -/
namespace QuranLean.Topics
open QuranLean.Kernel

structure Entry where
  topic  : Topic
  extra  : String
  proofs : List (String × String)

def all : List Entry := [
  ⟨Inheritance.topic, Inheritance.extraJson, Inheritance.proofs⟩,
  ⟨Naskh.topic, Naskh.extraJson, Naskh.proofs⟩,
  ⟨Women.topic, Women.extraJson, Women.proofs⟩,
  ⟨War.topic, War.extraJson, War.proofs⟩,
  ⟨Punishments.topic, Punishments.extraJson, Punishments.proofs⟩,
  ⟨Freedom.topic, Freedom.extraJson, Freedom.proofs⟩,
  ⟨Money.topic, Money.extraJson, Money.proofs⟩]

set_option maxRecDepth 100000 in
/-- Reading ids are unique across all topics. -/
theorem ids_unique : ((all.flatMap (·.topic.ids)).eraseDups.length ==
    (all.flatMap (·.topic.ids)).length) = true := by decide

end QuranLean.Topics
