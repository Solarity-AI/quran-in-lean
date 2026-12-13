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
def extraJson : String :=
  "{\"schools\":[" ++
  "{\"id\":\"hanafi\",\"source\":\"al-Mughni; Ibn Kathir on 4:12\",\"module\":\"QuranLean.Faraid.Sunni\"}," ++
  "{\"id\":\"maliki\",\"source\":\"al-Risala of Ibn Abi Zayd\",\"module\":\"QuranLean.Faraid.Maliki\"}," ++
  "{\"id\":\"shafii\",\"source\":\"Minhaj al-Talibin\",\"module\":\"QuranLean.Faraid.Shafii\"}," ++
  "{\"id\":\"hanbali\",\"source\":\"al-Mughni of Ibn Qudama\",\"module\":\"QuranLean.Faraid.Hanbali\"}," ++
  "{\"id\":\"jafari\",\"source\":\"Shara'i al-Islam of al-Muhaqqiq al-Hilli\",\"module\":\"QuranLean.Faraid.Jafari\"}]," ++
  "\"differences\":\"results/differences.csv\"}"

/-- The theorems shown on the website for this topic: Lean name, meaning. -/
def proofs : List (String × String) :=
  [("QuranLean.Topics.Inheritance.topic_ok",
    "Every cited verse exists, every reading's rules can be followed together, every tension is well formed"),
   ("QuranLean.Faraid.Sunni.distribute_sound",
    "Hanafi: in all 1,944 cases the shares add up to exactly the whole estate"),
   ("QuranLean.Faraid.Sunni.awl_only_when_over",
    "Hanafi: 'awl happens only when the fixed shares exceed the estate"),
   ("QuranLean.Faraid.Maliki.distribute_sound",
    "Maliki: in all 1,944 cases the shares add up to exactly the whole estate"),
   ("QuranLean.Faraid.Maliki.no_radd",
    "Maliki: a surplus never returns to the heirs; it goes to the treasury"),
   ("QuranLean.Faraid.Shafii.distribute_sound",
    "Shafi'i: in all 1,944 cases the shares add up to exactly the whole estate"),
   ("QuranLean.Faraid.Hanbali.distribute_sound",
    "Hanbali: in all 1,944 cases the shares add up to exactly the whole estate"),
   ("QuranLean.Faraid.Jafari.distribute_sound",
    "Ja'fari: in all 1,944 cases the shares add up to exactly the whole estate"),
   ("QuranLean.Faraid.Jafari.no_awl",
    "Ja'fari: 'awl never happens; a shortfall falls on the daughters or the full sisters"),
   ("QuranLean.Faraid.Jafari.first_class_excludes_siblings",
    "Ja'fari: a child or a parent excludes every sibling")]

end QuranLean.Topics.Inheritance
