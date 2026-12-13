/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Faraid.Sunni
/-
  What Lean proves about the Sunni encoding.
  Every theorem is checked by Lean's kernel, with no unproved steps and no extra axioms.
-/
namespace QuranLean.Faraid.Sunni
open QuranLean.Faraid

def counts : List Count := [.zero, .one, .many]
def bools : List Bool := [false, true]
def spouses : List Spouse := [.none, .husband, .wives]

/-- A case, written positionally: spouse, sons, daughters, father, mother,
    full brothers, full sisters, uterine siblings. -/
def mk (s : Spouse) (so : Bool) (d : Count) (f m : Bool) (b si u : Count) : Case :=
  ⟨s, so, d, f, m, b, si, u⟩

/-- Every combination of the 8 heir classes: 3·2·3·2·2·3·3·3 = 1,944 cases. -/
def allCases : List Case :=
  spouses.flatMap fun s => bools.flatMap fun so => counts.flatMap fun d =>
  bools.flatMap fun f => bools.flatMap fun m => counts.flatMap fun b =>
  counts.flatMap fun si => counts.map fun u => mk s so d f m b si u

/-- Theorem 1: in every case, the shares add up to exactly the whole estate.
    Nothing is lost and nothing is given twice, with 'awl and radd included. -/
theorem distribute_sound (c : Case) : (distribute c).sound = true := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-- Theorem 2: 'awl only happens when the fixed shares really exceed the estate. -/
theorem awl_only_when_over (c : Case) :
    ((distribute c).awl && !decide (total (spouseFixed c ++ bloodFixed c) > base)) = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-! Textbook cases, checked by evaluation. -/

/-- The "Minbariyya" (Ali, from the pulpit): wife, 2 daughters, father, mother.
    1/8 + 2/3 + 1/6 + 1/6 = 27/24, so the base rises to 27 and the wife's 1/8 becomes 3/27 = 1/9. -/
example : distribute (mk .wives false .many true true .zero .zero .zero) =
    { denom := 27, awl := true, radd := false,
      shares := [(.wives, 3), (.mother, 4), (.daughters, 16), (.father, 4)] } := by decide

/-- Husband and 2 full sisters: 1/2 + 2/3 = 7/6, so the base rises to 7 (here 28/24). -/
example : (distribute (mk .husband false .zero false false .zero .many .zero)).denom = 28 := by decide

/-- Mother and 1 daughter: 1/6 + 1/2 = 2/3; the rest returns (radd) so they get 1/4 and 3/4. -/
example : distribute (mk .none false .one false true .zero .zero .zero) =
    { denom := 384, awl := false, radd := true,
      shares := [(.mother, 96), (.daughters, 288)] } := by decide

/-- Umariyya with a husband: husband 1/2, mother 1/6 (1/3 of the rest), father 1/3. -/
example : distribute (mk .husband false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.father, 8)] } := by decide

/-- Umariyya with a wife: wife 1/4, mother 1/4 (1/3 of the rest), father 1/2. -/
example : distribute (mk .wives false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.mother, 6), (.father, 12)] } := by decide

/-- Wife and a son: wife 1/8, the son takes the remaining 7/8. -/
example : distribute (mk .wives true .zero false false .zero .zero .zero) =
    { denom := 24, awl := false, radd := false, shares := [(.wives, 3), (.sons, 21)] } := by decide

/-- The Musharraka (Himariyya) in the Hanafi school (Ibn Kathir on 4:12 names Abu Yusuf,
    Muhammad ibn al-Hasan and Zufar for it):
    husband 1/2, mother 1/6, 2 uterine 1/3; the full brother, a residuary, gets nothing. -/
example : distribute (mk .husband false .zero false true .one .zero .many) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.uterine, 8)] } := by decide

/-- Umm al-Furukh, an 'awl case: husband, mother, 2 full sisters, 2 uterine;
    3 + 1 + 4 + 2 out of 6, so the base rises from 6 to 10. -/
example : distribute (mk .husband false .zero false true .zero .many .many) =
    { denom := 40, awl := true, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.sisters, 16), (.uterine, 8)] } := by decide

/-- Husband, mother, 1 full sister, an 'awl case: 1/2 + 1/3 + 1/2,
    'awl from 6 to 8. -/
example : distribute (mk .husband false .zero false true .zero .one .zero) =
    { denom := 32, awl := true, radd := false,
      shares := [(.husband, 12), (.mother, 8), (.sisters, 12)] } := by decide

/-- Daughter and full sister (Ibn Kathir on 4:176): sisters are residuaries
    with daughters, so 1/2 each. -/
example : distribute (mk .none false .one false false .zero .one .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.daughters, 12), (.sisters, 12)] } := by decide

/-- Both parents and 2 full brothers (Ibn Kathir on 4:11): the father blocks the
    brothers, yet they reduce the mother to 1/6; the father takes 5/6. -/
example : distribute (mk .none false .zero true true .many .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.mother, 4), (.father, 20)] } := by decide

/-- Wife alone (al-Mughni, kitab al-fara'id, names Abu Hanifa for radd, never to a spouse): 1/4, and no radd to a spouse, so the rest
    goes to the treasury. -/
example : distribute (mk .wives false .zero false false .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.treasury, 18)] } := by decide

end QuranLean.Faraid.Sunni
