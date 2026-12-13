/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Faraid.Maliki
/-!
  The Shafi'i reading of the inheritance verses (step 3 of PLAN-NEXT-10.md).

  Within the 8 heir classes of `Case`, the classical Shafi'i rulings match the Maliki
  ones encoded in `Maliki.lean`:

  1. The Musharraka (Himariyya): the full brothers share the uterine third with the
     uterine siblings. Source: al-Nawawi, Minhaj al-Talibin, kitab al-fara'id (the fasl on
     full and paternal siblings); Ibn Kathir on 4:12 names al-Shafi'i among those who share.
  2. No radd: a surplus with no residuary heir goes to the treasury (bayt al-mal).
     Source: Minhaj al-Talibin, kitab al-fara'id, calls this the base of the school, and
     adds that later Shafi'i jurists gave the surplus back to the blood heirs other than
     the spouses (radd) when the treasury is not properly run; this file encodes the base
     ruling. Ibn Qudama, al-Mughni, kitab al-fara'id, also names al-Shafi'i for it.

  So `distribute` is the Maliki function; it is restated here so the theorems name the
  Shafi'i school and are checked again on their own.
-/
namespace QuranLean.Faraid.Shafii
open QuranLean.Faraid QuranLean.Faraid.Sunni

/-- Classical Shafi'i distribution: the same as the Maliki one in these 8 classes. -/
def distribute (c : Case) : Result := Maliki.distribute c

/-- Shafi'i: in every case the shares add up to exactly the whole estate. -/
theorem distribute_sound (c : Case) : (distribute c).sound = true := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-- Shafi'i: 'awl only happens when the fixed shares really exceed the estate. -/
theorem awl_only_when_over (c : Case) :
    ((distribute c).awl && !decide (total (spouseFixed c ++ bloodFixed c) > base)) = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-- Shafi'i (classical): radd never happens; a surplus goes to the treasury. -/
theorem no_radd (c : Case) : (distribute c).radd = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-! Textbook cases, checked by evaluation. Source: Minhaj al-Talibin, kitab al-fara'id,
    for the 2 rules above; the shared Sunni cases as in `Theorems.lean`. -/

/-- The Musharraka (Minhaj al-Talibin): husband 1/2, mother 1/6, and 2 uterine with
    1 full brother share the third, 1/9 each head. -/
example : distribute (mk .husband false .zero false true .one .zero .many) =
    { denom := 72, awl := false, radd := false,
      shares := [(.husband, 36), (.mother, 12), (.uterine, 16), (.brothers, 8)] } := by decide

/-- The Musharraka with 2 full brothers: 4 heads share the third. -/
example : (distribute (mk .husband false .zero false true .many .zero .many)).shares =
    [(.husband, 48), (.mother, 16), (.uterine, 16), (.brothers, 16)] := by decide

/-- The Minbariyya: wife, 2 daughters, both parents; 'awl from 24 to 27. -/
example : distribute (mk .wives false .many true true .zero .zero .zero) =
    { denom := 27, awl := true, radd := false,
      shares := [(.wives, 3), (.mother, 4), (.daughters, 16), (.father, 4)] } := by decide

/-- Umm al-Furukh: husband, mother, 2 full sisters, 2 uterine; 'awl from 6 to 10. -/
example : distribute (mk .husband false .zero false true .zero .many .many) =
    { denom := 40, awl := true, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.sisters, 16), (.uterine, 8)] } := by decide

/-- Umariyya with a husband: husband 1/2, mother 1/3 of the rest, father the rest. -/
example : distribute (mk .husband false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.father, 8)] } := by decide

/-- Umariyya with a wife: wife 1/4, mother 1/4, father 1/2. -/
example : distribute (mk .wives false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.mother, 6), (.father, 12)] } := by decide

/-- 1 daughter alone: 1/2, the treasury 1/2 (no radd in the classical school). -/
example : distribute (mk .none false .one false false .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.daughters, 12), (.treasury, 12)] } := by decide

/-- Mother alone: 1/3, the treasury 2/3. -/
example : distribute (mk .none false .zero false true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.mother, 8), (.treasury, 16)] } := by decide

/-- Daughter and full sister: the sister takes the rest with the daughter. -/
example : distribute (mk .none false .one false false .zero .one .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.daughters, 12), (.sisters, 12)] } := by decide

/-- Father and 2 full brothers with the mother: the brothers are blocked but still
    reduce the mother to 1/6. -/
example : distribute (mk .none false .zero true true .many .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.mother, 4), (.father, 20)] } := by decide

end QuranLean.Faraid.Shafii
