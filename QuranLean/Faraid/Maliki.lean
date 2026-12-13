/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Faraid.Theorems
/-!
  The Maliki reading of the inheritance verses (step 3 of PLAN-NEXT-10.md).

  Within the 8 heir classes of `Case`, the Maliki school agrees with the Hanafi
  encoding in `Sunni.lean` (fixed shares, 'awl, the 2 Umariyya cases, blocking)
  except in 2 places:

  1. The Musharraka (also called Himariyya): husband, mother, 2+ uterine siblings and
     full brother(s). The fixed shares use up the estate, so the full brothers
     would get nothing; Malik has them share the uterine third, per head,
     male and female alike, because they too are children of the mother.
     Source: Ibn Abi Zayd, al-Risala, bab fi al-fara'id (the full siblings share the
     uterine third equally); al-Qurtubi and Ibn Kathir on 4:12 name Malik among those
     who share.
  2. No radd: what is left after the fixed shares, with no residuary heir, goes to
     the treasury (bayt al-mal), shown as a `treasury` share.
     Source: Ibn Qudama, al-Mughni, kitab al-fara'id, on the radd, names Malik
     (with Zayd ibn Thabit and al-Shafi'i) for giving the surplus to the treasury.

  Limit of the encoding: `Count.many` means "2 or more", so the head count inside the
  shared third is not known. The split below counts `many` as 2 heads
  (`Count.n`), which is exact only for 2 uterine siblings and at most 2 full
  siblings of each sex group. The total for the siblings together (1/3) is exact.
-/
namespace QuranLean.Faraid.Maliki
open QuranLean.Faraid QuranLean.Faraid.Sunni

/-- The Musharraka: husband, mother, 2+ uterine, at least 1 full brother,
    no child and no father. -/
def musharraka (c : Case) : Bool :=
  c.spouse == .husband && !hasChild c && !c.father && c.mother &&
  c.uterine == .many && c.brothers.present

/-- Heads sharing the uterine third in the Musharraka (`many` counted as 2). -/
def fullHeads (c : Case) : Nat := c.brothers.n + c.sisters.n

def sharedHeads (c : Case) : Nat := c.uterine.n + fullHeads c

/-- Musharraka: husband 1/2, mother 1/6, and the third shared per head by the uterine
    and full siblings. Written over a base of `24 * heads`. -/
def musharrakaResult (c : Case) : Result :=
  let h := sharedHeads c
  let full : Heir := if c.sisters.present then .brothersAndSisters else .brothers
  { denom := base * h,
    shares := [(.husband, 12 * h), (.mother, 4 * h), (.uterine, 8 * c.uterine.n),
               (full, 8 * fullHeads c)],
    awl := false, radd := false }

/-- No radd: the fixed shares stay as they are and the rest goes to the treasury. -/
def treasuryResult (c : Case) : Result :=
  let fixed := spouseFixed c ++ bloodFixed c
  { denom := base, shares := fixed ++ [(.treasury, base - total fixed)],
    awl := false, radd := false }

def distribute (c : Case) : Result :=
  if musharraka c then musharrakaResult c
  else
    let r := Sunni.distribute c
    if r.radd then treasuryResult c else r

/-- Maliki: in every case the shares add up to exactly the whole estate. -/
theorem distribute_sound (c : Case) : (distribute c).sound = true := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-- Maliki: 'awl only happens when the fixed shares really exceed the estate. -/
theorem awl_only_when_over (c : Case) :
    ((distribute c).awl && !decide (total (spouseFixed c ++ bloodFixed c) > base)) = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-- Maliki: radd never happens; a surplus goes to the treasury instead. -/
theorem no_radd (c : Case) : (distribute c).radd = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-! Textbook cases, checked by evaluation. Sources as in the header. -/

/-- The Musharraka with 2 uterine and 1 full brother (al-Risala): husband 1/2, mother 1/6,
    and the third shared by 3 heads, so uterine 2/9 and the full brother 1/9. -/
example : distribute (mk .husband false .zero false true .one .zero .many) =
    { denom := 72, awl := false, radd := false,
      shares := [(.husband, 36), (.mother, 12), (.uterine, 16), (.brothers, 8)] } := by decide

/-- The Musharraka with a full brother and a full sister: male and female take alike. -/
example : (distribute (mk .husband false .zero false true .one .one .many)).shares =
    [(.husband, 48), (.mother, 16), (.uterine, 16), (.brothersAndSisters, 16)] := by decide

/-- Same heirs but with a wife instead of a husband: no Musharraka, the brother takes 1/4. -/
example : distribute (mk .wives false .zero false true .one .zero .many) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.mother, 4), (.uterine, 8), (.brothers, 6)] } := by decide

/-- 1 daughter alone: 1/2, and the other 1/2 goes to the treasury (no radd). -/
example : distribute (mk .none false .one false false .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.daughters, 12), (.treasury, 12)] } := by decide

/-- Mother and 1 daughter: 1/6 and 1/2, the treasury takes 1/3. -/
example : distribute (mk .none false .one false true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.mother, 4), (.daughters, 12), (.treasury, 8)] } := by decide

/-- 1 full sister alone: 1/2, and the treasury 1/2. -/
example : distribute (mk .none false .zero false false .zero .one .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.sisters, 12), (.treasury, 12)] } := by decide

/-- The Minbariyya: wife, 2 daughters, both parents; 'awl to 27, as in every Sunni school. -/
example : distribute (mk .wives false .many true true .zero .zero .zero) =
    { denom := 27, awl := true, radd := false,
      shares := [(.wives, 3), (.mother, 4), (.daughters, 16), (.father, 4)] } := by decide

/-- Umariyya with a husband (al-Qurtubi on 4:11, following Zayd): husband 1/2,
    mother 1/3 of the rest (1/6), father the rest. -/
example : distribute (mk .husband false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.father, 8)] } := by decide

/-- Umariyya with a wife: wife 1/4, mother 1/4, father 1/2. -/
example : distribute (mk .wives false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.mother, 6), (.father, 12)] } := by decide

/-- Daughter and full sister (Ibn Kathir on 4:176): daughter 1/2,
    the sister takes the rest as residuary. -/
example : distribute (mk .none false .one false false .zero .one .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.daughters, 12), (.sisters, 12)] } := by decide

/-- Husband, mother and 2 uterine siblings: 1/2 + 1/6 + 1/3, nothing left over. -/
example : distribute (mk .husband false .zero false true .zero .zero .many) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.uterine, 8)] } := by decide

end QuranLean.Faraid.Maliki
