/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Kernel.Reading
/-!
  An apparent tension between 2 readings, and how scholars resolve it.
  A tension is between encoded readings, never in the text itself.
-/
namespace QuranLean.Kernel

/-- How a tension is resolved:
    context (each verse has its own setting), takhsis (a specific verse narrows a general one),
    taqyid (a condition limits a rule), naskh (a later verse lifts an earlier ruling),
    jam' (both read so they fit), tarjih (1 reading preferred, with a reason). -/
inductive ResolutionKind | context | takhsis | taqyid | naskh | jam | tarjih
  deriving DecidableEq, Repr, Inhabited

def ResolutionKind.name : ResolutionKind → String
  | .context => "context" | .takhsis => "takhsis" | .taqyid => "taqyid"
  | .naskh => "naskh" | .jam => "jam" | .tarjih => "tarjih"

/-- 1 way to resolve a tension, as held by the reading `by_`. -/
structure Resolution where
  kind : ResolutionKind
  by_  : String
  note : String
  deriving Repr, Inhabited

inductive TensionState | resolved | «open»
  deriving DecidableEq, Repr, Inhabited

structure Tension where
  id          : String
  topic       : String
  a           : String
  b           : String
  summary     : String
  resolutions : List Resolution
  state       : TensionState
  deriving Repr, Inhabited

/-- Both sides and every resolver are known readings, and a `resolved`
    tension has at least 1 resolution. -/
def Tension.wellFormed (ids : List String) (t : Tension) : Bool :=
  ids.contains t.a && ids.contains t.b && t.a != t.b &&
  t.resolutions.all (fun r => ids.contains r.by_) &&
  (t.state == .open || !t.resolutions.isEmpty)

/-- A topic: its key verses, its readings and the tensions between them. -/
structure Topic where
  id        : String
  title     : String
  summary   : String
  keyVerses : List VerseRef
  readings  : List Reading
  tensions  : List Tension
  deriving Repr, Inhabited

def Topic.ids (t : Topic) : List String := t.readings.map (·.id)

def Topic.has (t : Topic) (tr : Tradition) : Bool := t.readings.any (·.tradition == tr)

/-- Classical Sunni, Shia and modern are all present (a school of law counts
    for its side: the 4 Sunni schools as classical Sunni, Ja'fari as Shia). -/
def Topic.covered (t : Topic) : Bool :=
  t.readings.any (fun r => match r.tradition with
    | .classicalSunni | .school .hanafi | .school .maliki | .school .shafii | .school .hanbali => true
    | _ => false) &&
  t.readings.any (fun r => r.tradition == .shia || r.tradition == .school .jafari) &&
  t.readings.any (fun r => r.tradition == .modern || r.tradition == .reformist)

/-- Everything Lean checks about a topic's data. -/
def Topic.ok (t : Topic) : Bool :=
  t.keyVerses.all VerseRef.valid &&
  t.readings.all Reading.citesValid &&
  t.readings.all Reading.followable &&
  t.readings.all (·.topic == t.id) &&
  t.tensions.all (Tension.wellFormed t.ids) &&
  (t.readings.isEmpty || t.covered)

end QuranLean.Kernel
