/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean
/-! Writes the website's data from the proved code.
    `lake exe export`        every inheritance case and its proved distribution (docs/cases.json)
    `lake exe export topics` every topic, reading, tension and key verse (docs/topics.json)
    `lake exe export differences` every case where 2 schools differ (results/differences.csv) -/
open QuranLean.Faraid QuranLean.Faraid.Sunni

def heirName : Heir → String
  | .husband => "husband" | .wives => "wives" | .sons => "sons"
  | .daughters => "daughters" | .sonsAndDaughters => "sonsAndDaughters"
  | .father => "father" | .mother => "mother" | .brothers => "brothers"
  | .sisters => "sisters" | .brothersAndSisters => "brothersAndSisters"
  | .uterine => "uterine" | .treasury => "treasury"

def countName : Count → String
  | .zero => "0" | .one => "1" | .many => "2+"

def spouseName : Spouse → String
  | .none => "none" | .husband => "husband" | .wives => "wives"

def caseKey (c : Case) : String :=
  s!"{spouseName c.spouse}|{c.sons}|{countName c.daughters}|{c.father}|{c.mother}|" ++
  s!"{countName c.brothers}|{countName c.sisters}|{countName c.uterine}"

def resultJson (r : Result) : String :=
  let sh := r.shares.map (fun (h, n) => s!"[\"{heirName h}\",{n}]")
  s!"\{\"d\":{r.denom},\"awl\":{r.awl},\"radd\":{r.radd},\"s\":[{",".intercalate sh}]}"

def casesJson : String :=
  let rows := allCases.map (fun c => s!"\"{caseKey c}\":{resultJson (distribute c)}")
  "{" ++ ",\n".intercalate rows ++ "}"

namespace TopicsExport
open QuranLean.Kernel QuranLean.Text

def esc (s : String) : String :=
  s.foldl (fun acc c =>
    acc ++ match c with
      | '"' => "\\\"" | '\\' => "\\\\" | '\n' => "\\n" | '\r' => "\\r" | '\t' => "\\t"
      | c => if c.toNat < 32 then "" else c.toString) ""

def str (s : String) : String := "\"" ++ esc s ++ "\""
def arr (l : List String) : String := "[" ++ ",".intercalate l ++ "]"
def obj (l : List (String × String)) : String :=
  "{" ++ ",".intercalate (l.map fun (k, v) => str k ++ ":" ++ v) ++ "}"
def bool (b : Bool) : String := if b then "true" else "false"

def verseJson (r : VerseRef) : String :=
  let ar := (arabicText.getD (r.surah - 1) []).getD (r.verse - 1) ""
  let en := (englishText.getD (r.surah - 1) []).getD (r.verse - 1) none
  obj [("ref", str r.key), ("url", str r.url), ("ar", str ar),
       ("en", match en with | some e => str e | none => "null"),
       ("surah", str (surahNames.getD (r.surah - 1) ""))]

def litStr (l : Lit) : String := (if l.holds then "" else "not ") ++ l.atom

def normJson (n : Norm) : String :=
  obj [("who", str n.who), ("act", str n.act), ("value", str n.value.name),
       ("conds", arr (n.conds.map (str ∘ litStr)))]

def readingJson (r : Reading) : String :=
  obj [("id", str r.id), ("topic", str r.topic), ("verses", arr (r.verses.map (str ∘ VerseRef.key))),
       ("tradition", str r.tradition.name), ("scholar", str r.scholar), ("work", str r.work),
       ("locator", str r.locator), ("url", match r.url with | some u => str u | none => "null"),
       ("claim", str r.claim), ("rules", arr (r.rules.map normJson)),
       ("check", str r.check.name), ("followable", bool r.followable), ("citesValid", bool r.citesValid)]

def tensionJson (t : Tension) : String :=
  obj [("id", str t.id), ("a", str t.a), ("b", str t.b), ("summary", str t.summary),
       ("state", str (match t.state with | .resolved => "resolved" | .open => "open")),
       ("resolutions", arr (t.resolutions.map fun r =>
          obj [("kind", str r.kind.name), ("by", str r.by_), ("note", str r.note)]))]

def entryJson (e : QuranLean.Topics.Entry) : String :=
  let t := e.topic
  let refs := (t.keyVerses ++ t.readings.flatMap (·.verses)).eraseDups
  obj [("id", str t.id), ("title", str t.title), ("summary", str t.summary),
       ("keyVerses", arr (t.keyVerses.map (str ∘ VerseRef.key))),
       ("verses", arr (refs.map verseJson)),
       ("readings", arr (t.readings.map readingJson)),
       ("tensions", arr (t.tensions.map tensionJson)),
       ("ok", bool t.ok),
       ("proofs", arr (e.proofs.map fun (n, m) => obj [("name", str n), ("meaning", str m)])),
       ("extra", e.extra)]

def json : String :=
  obj [("notice", str ("Arabic: Tanzil Quran Text (Uthmani), Copyright (C) 2007-2021 Tanzil Project, " ++
          "License: Creative Commons Attribution 3.0. Source: https://tanzil.net. " ++
          "English: Pickthall, The Meaning of the Glorious Koran (1930), public domain in the US.")),
       ("verseCount", toString (ayahCounts.foldl (· + ·) 0)),
       ("topics", arr (QuranLean.Topics.all.map entryJson))]

end TopicsExport

namespace DifferencesExport

/-- Fixed order of heirs in a cell, so equal distributions print equal cells. -/
def heirOrder : List Heir :=
  [.husband, .wives, .mother, .father, .sons, .daughters, .sonsAndDaughters,
   .brothers, .sisters, .brothersAndSisters, .uterine, .treasury]

def frac (n d : Nat) : String :=
  let g := Nat.gcd n d
  s!"{n / g}/{d / g}"

/-- A distribution as `husband 1/2; mother 1/6; father 1/3`, each share reduced. -/
def cell (r : Result) : String :=
  let parts := heirOrder.filterMap fun h =>
    let n := total (r.shares.filter (·.1 == h))
    if n == 0 then none else some s!"{heirName h} {frac n r.denom}"
  "; ".intercalate parts

def countPart (c : Count) (one many : String) : List String :=
  match c with
  | .zero => [] | .one => [s!"1 {one}"] | .many => [s!"2+ {many}"]

/-- A case in words, e.g. `husband + mother + 1 brother + 2+ uterine`. -/
def caseName (c : Case) : String :=
  let parts :=
    (match c.spouse with | .none => [] | .husband => ["husband"] | .wives => ["wives"]) ++
    (if c.sons then ["sons"] else []) ++ countPart c.daughters "daughter" "daughters" ++
    (if c.father then ["father"] else []) ++ (if c.mother then ["mother"] else []) ++
    countPart c.brothers "brother" "brothers" ++ countPart c.sisters "sister" "sisters" ++
    countPart c.uterine "uterine" "uterine"
  if parts.isEmpty then "nobody" else " + ".intercalate parts

def schools : List (Case → Result) :=
  [Sunni.distribute, Maliki.distribute, Shafii.distribute, Hanbali.distribute,
   Jafari.distribute]

def csv : String :=
  let rows := allCases.filterMap fun c =>
    let cells := schools.map fun f => cell (f c)
    if cells.eraseDups.length ≥ 2 then some (",".intercalate (caseName c :: cells)) else none
  "\n".intercalate ("case,hanafi,maliki,shafii,hanbali,jafari" :: rows)

end DifferencesExport

def main (args : List String) : IO Unit := do
  match args with
  | ["topics"] => IO.println TopicsExport.json
  | ["differences"] => IO.println DifferencesExport.csv
  | _ => IO.println casesJson
