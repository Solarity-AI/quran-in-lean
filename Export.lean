/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean
/-! Writes every case and its proved distribution as JSON, for the website. -/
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

def main : IO Unit := do
  let rows := allCases.map (fun c => s!"\"{caseKey c}\":{resultJson (distribute c)}")
  IO.println ("{" ++ ",\n".intercalate rows ++ "}")
