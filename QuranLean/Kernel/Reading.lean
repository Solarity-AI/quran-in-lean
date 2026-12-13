/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Kernel.Ref
/-!
  A reading: 1 scholar's position on 1 or more verses, paraphrased in 1–3
  sentences and cited, never copied. Its rules are typed norms, so Lean can
  check that the rules of 1 reading can all be followed together.

  A reading is data with a citation, never an `axiom`: Lean checks the
  encoding of a reading, never the Quran itself.
-/
namespace QuranLean.Kernel

/-- Who holds the reading. `school s` is a school of law. -/
inductive Tradition | classicalSunni | shia | modern | reformist | school (s : School)
  deriving DecidableEq, Repr, Inhabited

def Tradition.name : Tradition → String
  | .classicalSunni => "classical-sunni" | .shia => "shia" | .modern => "modern"
  | .reformist => "reformist" | .school s => "school:" ++ s.name

/-- The 5 legal values, from required to forbidden. -/
inductive Value | wajib | mandub | mubah | makruh | haram
  deriving DecidableEq, Repr, Inhabited

def Value.name : Value → String
  | .wajib => "wajib" | .mandub => "mandub" | .mubah => "mubah"
  | .makruh => "makruh" | .haram => "haram"

/-- A condition: the named fact holds (`true`) or does not (`false`). -/
structure Lit where
  atom  : String
  holds : Bool
  deriving DecidableEq, Repr, Inhabited

/-- A typed rule: for `who`, doing `act` has `value` when every condition holds. -/
structure Norm where
  who   : String
  act   : String
  value : Value
  conds : List Lit
  deriving DecidableEq, Repr, Inhabited

/-- The 2-reading check: `agreed` when an independent second reader of the cited
    source agreed with the paraphrase, `open` when it did not. -/
inductive CheckState | agreed | «open»
  deriving DecidableEq, Repr, Inhabited

def CheckState.name : CheckState → String
  | .agreed => "agreed" | .open => "open"

structure Reading where
  id        : String
  topic     : String
  verses    : List VerseRef
  tradition : Tradition
  scholar   : String
  work      : String
  locator   : String
  url       : Option String
  claim     : String
  rules     : List Norm
  check     : CheckState
  deriving Repr, Inhabited

/-- Two condition lists can both hold: no fact is required both true and false. -/
def compatible (a b : List Lit) : Bool :=
  a.all fun l => b.all fun m => !(l.atom == m.atom && l.holds != m.holds)

/-- Two norms clash when they address the same person and act, one makes it
    required and the other forbidden, and both can apply at once. -/
def Norm.clash (a b : Norm) : Bool :=
  a.who == b.who && a.act == b.act &&
  ((a.value == .wajib && b.value == .haram) || (a.value == .haram && b.value == .wajib)) &&
  compatible a.conds b.conds

/-- Followable: no 2 rules of the reading demand opposite things in the same case. -/
def Reading.followable (r : Reading) : Bool :=
  r.rules.all fun a => r.rules.all fun b => !a.clash b

/-- Every verse the reading cites exists. -/
def Reading.citesValid (r : Reading) : Bool := !r.verses.isEmpty && r.verses.all VerseRef.valid

/-- The 2 norms below clash: the same act, required and forbidden, both possible at once. -/
example : Norm.clash ⟨"x", "a", .wajib, [⟨"p", true⟩]⟩ ⟨"x", "a", .haram, [⟨"q", true⟩]⟩ = true := by
  decide
/-- Opposite conditions keep them apart. -/
example : Norm.clash ⟨"x", "a", .wajib, [⟨"p", true⟩]⟩ ⟨"x", "a", .haram, [⟨"p", false⟩]⟩ = false := by
  decide

end QuranLean.Kernel
