/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Text.Meta
/-!
  Verse references. A reference is valid when its surah is 1–114 and its verse
  is 1..(verses in that surah). The verse counts come from `Text/Meta.lean`,
  which `Text/Counts.lean` proves equal to the text itself.
-/
namespace QuranLean.Kernel
open QuranLean.Text

/-- A verse, 1-based: `⟨4, 34⟩` is 4:34. -/
structure VerseRef where
  surah : Nat
  verse : Nat
  deriving DecidableEq, Repr, Inhabited

/-- The reference names a verse that exists. -/
def VerseRef.valid (r : VerseRef) : Bool :=
  1 ≤ r.surah && r.surah ≤ 114 && 1 ≤ r.verse && r.verse ≤ ayahCount r.surah

def VerseRef.key (r : VerseRef) : String := s!"{r.surah}:{r.verse}"

/-- The verse on quran.com. -/
def VerseRef.url (r : VerseRef) : String := s!"https://quran.com/{r.surah}/{r.verse}"

/-- The 4 Sunni schools of law and the Ja'fari (Twelver Shia) school. -/
inductive School | hanafi | maliki | shafii | hanbali | jafari
  deriving DecidableEq, Repr, Inhabited

def School.name : School → String
  | .hanafi => "hanafi" | .maliki => "maliki" | .shafii => "shafii"
  | .hanbali => "hanbali" | .jafari => "jafari"

example : (VerseRef.mk 4 34).valid = true := by decide
example : (VerseRef.mk 4 177).valid = false := by decide
example : (VerseRef.mk 115 1).valid = false := by decide

end QuranLean.Kernel
