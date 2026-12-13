/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Faraid.Theorems
/-!
  The Ja'fari (Twelver Shia) reading of the inheritance verses (step 3 of PLAN-NEXT-10.md).

  Source for every rule below: al-Muhaqqiq al-Hilli, Shara'i al-Islam, kitab al-mawarith
  (the Ja'fari name of kitab al-fara'id). The fixed shares of 4:11, 4:12 and 4:176 are the
  same as in the Sunni schools; what differs is how they combine:

  1. Classes (tabaqat): children and parents form the 1st class, siblings the 2nd. Anyone
     of the 1st class excludes every sibling, full or uterine. A spouse inherits with
     every class.
  2. The mother: 1/3 with no child, 1/6 with a child or with the hajib (2 full brothers,
     or 1 full brother and 2 full sisters, while the father lives). Uterine siblings never
     reduce her. With a spouse and both parents she still takes 1/3 of the whole: there is
     no Umariyya ruling (the view of Ibn Abbas).
  3. No 'awl: when the fixed shares exceed the estate, the spouse, the parents and the
     uterine siblings keep their full shares and the shortfall falls on the daughters
     (1st class) or the full sisters (2nd class).
  4. No ta'sib: heirs with no fixed share (sons, the father with no child, full brothers)
     take the rest by kinship; a surplus with no such heir returns (radd) to the blood
     heirs with fixed shares, in proportion. The mother takes no part of the surplus while
     the hajib exists, and uterine siblings none while full sisters inherit.
  5. A spouse takes no radd, except a husband who is the only heir: he takes the rest.
     A wife who is the only heir takes 1/4 and the rest goes to the imam, shown here as
     `treasury`. With nobody at all, the estate goes to the imam too.

  Tabatabai (al-Mizan on 4:11) describes the surplus as going back only to the heirs who
  would bear a shortfall (his example: father and daughter, the daughter gets 5/6).
  Shara'i al-Islam instead returns it to the parents and the daughter in proportion
  (akhmasan, in fifths; arba'an, in quarters with the hajib). This file follows Shara'i.

  Limit of the encoding: `Count.many` means "2 or more", so the hajib of 4 full sisters
  without a brother cannot be told apart from 2 sisters; sisters alone never count as
  hajib here.
-/
namespace QuranLean.Faraid.Jafari
open QuranLean.Faraid QuranLean.Faraid.Sunni

/-- The 1st class: a child or a parent. -/
def firstClass (c : Case) : Bool := hasChild c || c.father || c.mother

/-- The hajib that reduces the mother: 2 full brothers, or 1 full brother and
    2 full sisters, while the father lives. -/
def hajib (c : Case) : Bool :=
  c.father && (c.brothers == .many || (c.brothers == .one && c.sisters == .many))

def motherShare (c : Case) : Nat :=
  if !c.mother then 0 else if hasChild c || hajib c then 4 else 8

/-- Full sisters take a fixed share only in the 2nd class and with no full brother. -/
def sistersShare (c : Case) : Nat :=
  if firstClass c || c.brothers.present then 0 else
  match c.sisters with
  | .zero => 0
  | .one  => 12
  | .many => 16

/-- Uterine siblings: 1/6 for one, 1/3 for 2+, only in the 2nd class. -/
def uterineShare (c : Case) : Nat :=
  if firstClass c then 0 else
  match c.uterine with
  | .zero => 0
  | .one  => 4
  | .many => 8

def bloodFixed (c : Case) : List (Heir × Nat) :=
  [(.mother, motherShare c), (.daughters, daughtersShare c), (.father, fatherShare c),
   (.sisters, sistersShare c), (.uterine, uterineShare c)].filter (·.2 > 0)

/-- The heir who takes the rest by kinship, if any. -/
def kin (c : Case) : Option Heir :=
  if c.sons then some (if c.daughters.present then .sonsAndDaughters else .sons)
  else if c.father && !hasChild c then some .father
  else if !firstClass c && c.brothers.present then
    some (if c.sisters.present then .brothersAndSisters else .brothers)
  else none

/-- The heir who bears a shortfall: the daughters, else the full sisters. -/
def bearsShortfall (c : Case) : Heir := if c.daughters.present then .daughters else .sisters

/-- Who shares in a radd surplus. -/
def raddOk (c : Case) : Heir → Bool
  | .mother  => !hajib c
  | .uterine => !c.sisters.present
  | _        => true

def distribute (c : Case) : Result :=
  let blood := bloodFixed c
  let fixed := spouseFixed c ++ blood
  let f := total fixed
  match kin c with
  | some h =>
    { denom := base, shares := if f < base then addTo h (base - f) fixed else fixed,
      awl := false, radd := false }
  | none =>
    if f > base then
      -- no 'awl: the shortfall falls on the daughters or the full sisters
      let r := bearsShortfall c
      { denom := base,
        shares := fixed.map (fun (h, n) => if h == r then (h, n - (f - base)) else (h, n)),
        awl := false, radd := false }
    else if f == base then { denom := base, shares := fixed, awl := false, radd := false }
    else if blood.isEmpty then
      match c.spouse with
      | .husband => { denom := base, shares := [(.husband, base)], awl := false, radd := true }
      | _ => { denom := base, shares := spouseFixed c ++ [(.treasury, base - f)],
               awl := false, radd := false }
    else
      -- radd to the blood heirs allowed to share it, in proportion to their shares
      let e := total (blood.filter (fun p => raddOk c p.1))
      let rest := base - f
      { denom := base * e,
        shares := (spouseFixed c).map (fun (h, n) => (h, n * e)) ++
                  blood.map (fun (h, n) => (h, if raddOk c h then n * e + n * rest else n * e)),
        awl := false, radd := true }

/-- Ja'fari: in every case the shares add up to exactly the whole estate. -/
theorem distribute_sound (c : Case) : (distribute c).sound = true := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-- Ja'fari: 'awl never happens. -/
theorem no_awl (c : Case) : (distribute c).awl = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

def isSibling : Heir → Bool
  | .brothers | .sisters | .brothersAndSisters | .uterine => true
  | _ => false

/-- Ja'fari: a child or a parent excludes every sibling. -/
theorem first_class_excludes_siblings (c : Case) :
    (firstClass c && (distribute c).shares.any (fun p => isSibling p.1)) = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-! Textbook cases, checked by evaluation. Source: Shara'i al-Islam, kitab al-mawarith. -/

/-- The Minbariyya heirs (wife, 2 daughters, both parents): no 'awl; the wife keeps 1/8,
    the parents 1/6 each, the daughters bear the shortfall and get 13/24. -/
example : distribute (mk .wives false .many true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 3), (.mother, 4), (.daughters, 13), (.father, 4)] } := by decide

/-- Husband, both parents, 1 daughter: husband 1/4, parents 1/6 each, daughter 5/12. -/
example : distribute (mk .husband false .one true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 6), (.mother, 4), (.daughters, 10), (.father, 4)] } := by decide

/-- Husband and both parents: the mother takes 1/3 of the whole (no Umariyya),
    the father the rest, 1/6. -/
example : distribute (mk .husband false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 8), (.father, 4)] } := by decide

/-- Wife and both parents: wife 1/4, mother 1/3, father 5/12. -/
example : distribute (mk .wives false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.mother, 8), (.father, 10)] } := by decide

/-- Both parents and 1 daughter: 1/6 + 1/6 + 1/2, the surplus 1/6 returns to all three
    in proportion 1:1:3, so 1/5, 1/5, 3/5. -/
example : distribute (mk .none false .one true true .zero .zero .zero) =
    { denom := 480, awl := false, radd := true,
      shares := [(.mother, 96), (.daughters, 288), (.father, 96)] } := by decide

/-- The same with the hajib (2 full brothers): the mother keeps 1/6 and the surplus
    returns to the father and the daughter only, 1:3 (Shara'i: arba'an, in quarters). -/
example : distribute (mk .none false .one true true .many .zero .zero) =
    { denom := 384, awl := false, radd := true,
      shares := [(.mother, 64), (.daughters, 240), (.father, 80)] } := by decide

/-- 1 daughter and a full sister: the daughter (1st class) excludes the sister and takes
    the whole by radd. -/
example : distribute (mk .none false .one false false .zero .one .zero) =
    { denom := 288, awl := false, radd := true, shares := [(.daughters, 288)] } := by decide

/-- Husband alone: 1/2, and the rest by radd, so the whole estate. -/
example : distribute (mk .husband false .zero false false .zero .zero .zero) =
    { denom := 24, awl := false, radd := true, shares := [(.husband, 24)] } := by decide

/-- Wife alone: 1/4, the rest to the imam (treasury). -/
example : distribute (mk .wives false .zero false false .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.treasury, 18)] } := by decide

/-- The Musharraka heirs (husband, mother, 2 uterine, full brother): the mother is in the
    1st class, so she excludes all siblings; husband 1/2, mother the other 1/2 (1/3 and radd). -/
example : distribute (mk .husband false .zero false true .one .zero .many) =
    { denom := 192, awl := false, radd := true,
      shares := [(.husband, 96), (.mother, 96)] } := by decide

/-- Husband, 2 full sisters, 2 uterine: no 'awl; husband 1/2, uterine 1/3, the sisters
    bear the shortfall and get 1/6. -/
example : distribute (mk .husband false .zero false false .zero .many .many) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.sisters, 4), (.uterine, 8)] } := by decide

/-- 1 full sister and 1 uterine sibling: 1/2 + 1/6; the surplus 1/3 returns to the full
    sister only, so 5/6 and 1/6. -/
example : distribute (mk .none false .zero false false .zero .one .one) =
    { denom := 288, awl := false, radd := true,
      shares := [(.sisters, 240), (.uterine, 48)] } := by decide

end QuranLean.Faraid.Jafari
