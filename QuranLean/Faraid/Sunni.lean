/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Faraid.Basic
/-
  The majority Sunni reading (Hanafi wording where the schools differ).
  DRAFT: not yet checked by scholars.

  Verses (Surah an-Nisa):
  * 4:11 children 2:1; 1 daughter 1/2, 2+ daughters 2/3;
         each parent 1/6 with a child; mother 1/3 with no child, 1/6 with siblings.
  * 4:12 husband 1/2, or 1/4 with a child; wives 1/4, or 1/8 with a child;
         uterine siblings 1/6 for one, 1/3 shared for 2+.
  * 4:176 full sisters: 1 gets 1/2, 2+ get 2/3; brothers and sisters 2:1.
-/
namespace QuranLean.Faraid.Sunni
open QuranLean.Faraid

def hasChild (c : Case) : Bool := c.sons || c.daughters.present

/-- Siblings of any kind, counted up to 2 (that is all the mother's share needs). -/
def siblings (c : Case) : Nat := c.brothers.n + c.sisters.n + c.uterine.n

/-- 4:12. -/
def spouseShare (c : Case) : Nat :=
  match c.spouse with
  | .none    => 0
  | .husband => if hasChild c then 6 else 12
  | .wives   => if hasChild c then 3 else 6

/-- The two "Umariyya" cases (ruling of Umar, the majority view):
    spouse, father and mother only, so the mother gets 1/3 of what is
    left after the spouse, not 1/3 of the whole. Ibn Abbas held 1/3 of the whole. -/
def umariyya (c : Case) : Bool :=
  c.spouse != .none && !hasChild c && c.father && c.mother && decide (siblings c < 2)

/-- 4:11. Siblings reduce the mother even when the father blocks them (majority view). -/
def motherShare (c : Case) : Nat :=
  if !c.mother then 0
  else if hasChild c || decide (siblings c ≥ 2) then 4
  else if umariyya c then (base - spouseShare c) / 3
  else 8

/-- 4:11. With a son, daughters take the residue with him instead. -/
def daughtersShare (c : Case) : Nat :=
  if c.sons then 0 else
  match c.daughters with
  | .zero => 0
  | .one  => 12
  | .many => 16

/-- 4:11. The father's fixed 1/6 when there is a child. -/
def fatherShare (c : Case) : Nat := if c.father && hasChild c then 4 else 0

/-- Full siblings are blocked by a son or the father. -/
def fullBlocked (c : Case) : Bool := c.sons || c.father

/-- 4:176. Full sisters take a fixed share only alone: with a brother they take
    the residue with him, and with daughters they take the residue. -/
def sistersShare (c : Case) : Nat :=
  if fullBlocked c || c.brothers.present || c.daughters.present then 0 else
  match c.sisters with
  | .zero => 0
  | .one  => 12
  | .many => 16

/-- 4:12. Uterine siblings are blocked by any child or the father. -/
def uterineShare (c : Case) : Nat :=
  if hasChild c || c.father then 0 else
  match c.uterine with
  | .zero => 0
  | .one  => 4
  | .many => 8

def spouseHeir (c : Case) : Heir :=
  match c.spouse with
  | .husband => .husband
  | _        => .wives

/-- The residuary heir ('asaba), nearest first. -/
def residuary (c : Case) : Option Heir :=
  if c.sons then some (if c.daughters.present then .sonsAndDaughters else .sons)
  else if c.father then some .father
  else if c.brothers.present then
    some (if c.sisters.present then .brothersAndSisters else .brothers)
  else if c.sisters.present && c.daughters.present then some .sisters
  else none

/-- Fixed shares of the blood relatives (everyone but the spouse). -/
def bloodFixed (c : Case) : List (Heir × Nat) :=
  [(.mother, motherShare c), (.daughters, daughtersShare c), (.father, fatherShare c),
   (.sisters, sistersShare c), (.uterine, uterineShare c)].filter (·.2 > 0)

def spouseFixed (c : Case) : List (Heir × Nat) :=
  if spouseShare c > 0 then [(spouseHeir c, spouseShare c)] else []

/-- Add `n` to heir `h`, or append it. -/
def addTo (h : Heir) (n : Nat) : List (Heir × Nat) → List (Heir × Nat)
  | [] => [(h, n)]
  | (h', m) :: t => if h' = h then (h', m + n) :: t else (h', m) :: addTo h n t

def distribute (c : Case) : Result :=
  let fixed := spouseFixed c ++ bloodFixed c
  let f := total fixed
  if f > base then
    -- 'awl: the base rises to the total, every share shrinks in proportion
    { denom := f, shares := fixed, awl := true, radd := false }
  else match residuary c with
  | some h =>
    { denom := base, shares := if f < base then addTo h (base - f) fixed else fixed,
      awl := false, radd := false }
  | none =>
    if f == base then { denom := base, shares := fixed, awl := false, radd := false }
    else
      let s := total (bloodFixed c)
      if s == 0 then
        -- only a spouse, or nobody: the classical rule sends the rest to the treasury
        { denom := base, shares := spouseFixed c ++ [(.treasury, base - f)],
          awl := false, radd := false }
      else
        -- radd: the spouse keeps its share; the rest returns to the blood
        -- relatives in proportion to their shares
        let sp := spouseShare c
        { denom := base * s,
          shares := spouseFixed c |>.map (fun (h, n) => (h, n * s))
                    |>.append ((bloodFixed c).map (fun (h, n) => (h, n * (base - sp)))),
          awl := false, radd := true }

end QuranLean.Faraid.Sunni
