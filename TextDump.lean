/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Text.Counts
/-! Prints every verse from the Lean values, so `tools/check_text.py` can compare
    them byte for byte with the pinned Tanzil file and the Pickthall extract.
    `lake exe textdump ar` prints `surah|verse|arabic`;
    `lake exe textdump en` prints `surah<TAB>verse<TAB>english` (verses with no English are skipped). -/
open QuranLean.Text

def main (args : List String) : IO Unit := do
  let out ← IO.getStdout
  let en := args.head? == some "en"
  for (s, i) in (if en then [] else arabicText).zipIdx do
    for (t, j) in s.zipIdx do
      out.putStrLn s!"{i+1}|{j+1}|{t}"
  if en then
    for (s, i) in englishText.zipIdx do
      for (t, j) in s.zipIdx do
        if let some e := t then out.putStrLn s!"{i+1}\t{j+1}\t{e}"
