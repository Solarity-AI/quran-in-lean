/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import QuranLean.Faraid.Theorems
/-!
  The Hanbali reading of the inheritance verses (step 3 of PLAN-NEXT-10.md).

  Within the 8 heir classes of `Case`, the Hanbali rulings match the Hanafi ones encoded
  in `Sunni.lean`. Source: Ibn Qudama, al-Mughni, kitab al-fara'id:

  1. The Musharraka (Himariyya): the full brothers, as residuary heirs, get nothing when
     the fixed shares use up the estate (Ahmad's view, after Ali; al-Qurtubi and Ibn Kathir
     on 4:12 report the same).
  2. Radd: a surplus with no residuary heir returns to the blood heirs with fixed shares,
     in proportion to their shares, never to a spouse (the masala on radd).

  So `distribute` is the Hanafi function; it is restated here so the theorems name the
  Hanbali school and are checked again on their own.
-/
namespace QuranLean.Faraid.Hanbali
open QuranLean.Faraid QuranLean.Faraid.Sunni

/-- Hanbali distribution: the same as the Hanafi one in these 8 classes. -/
def distribute (c : Case) : Result := Sunni.distribute c

/-- Hanbali: in every case the shares add up to exactly the whole estate. -/
theorem distribute_sound (c : Case) : (distribute c).sound = true := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-- Hanbali: 'awl only happens when the fixed shares really exceed the estate. -/
theorem awl_only_when_over (c : Case) :
    ((distribute c).awl && !decide (total (spouseFixed c ++ bloodFixed c) > base)) = false := by
  rcases c with ⟨s, so, d, f, m, b, si, u⟩
  cases s <;> cases so <;> cases d <;> cases f <;> cases m <;> cases b <;> cases si <;>
    cases u <;> decide

/-! Textbook cases, checked by evaluation. Source: al-Mughni, kitab al-fara'id. -/

/-- The Musharraka: husband 1/2, mother 1/6, 2 uterine 1/3; the full brother gets nothing. -/
example : distribute (mk .husband false .zero false true .one .zero .many) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.uterine, 8)] } := by decide

/-- The Minbariyya: wife, 2 daughters, both parents; 'awl from 24 to 27. -/
example : distribute (mk .wives false .many true true .zero .zero .zero) =
    { denom := 27, awl := true, radd := false,
      shares := [(.wives, 3), (.mother, 4), (.daughters, 16), (.father, 4)] } := by decide

/-- Umm al-Furukh: husband, mother, 2 full sisters, 2 uterine; 'awl from 6 to 10. -/
example : distribute (mk .husband false .zero false true .zero .many .many) =
    { denom := 40, awl := true, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.sisters, 16), (.uterine, 8)] } := by decide

/-- Husband, mother, 1 full sister: 1/2 + 1/3 + 1/2, 'awl from 6 to 8. -/
example : distribute (mk .husband false .zero false true .zero .one .zero) =
    { denom := 32, awl := true, radd := false,
      shares := [(.husband, 12), (.mother, 8), (.sisters, 12)] } := by decide

/-- Umariyya with a husband: husband 1/2, mother 1/3 of the rest, father the rest. -/
example : distribute (mk .husband false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.husband, 12), (.mother, 4), (.father, 8)] } := by decide

/-- Umariyya with a wife: wife 1/4, mother 1/4, father 1/2. -/
example : distribute (mk .wives false .zero true true .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.mother, 6), (.father, 12)] } := by decide

/-- Radd: 1 daughter alone takes 1/2 and then the rest, so the whole estate. -/
example : distribute (mk .none false .one false false .zero .zero .zero) =
    { denom := 288, awl := false, radd := true, shares := [(.daughters, 288)] } := by decide

/-- Radd: mother and 1 daughter, 1/6 and 1/2, become 1/4 and 3/4. -/
example : distribute (mk .none false .one false true .zero .zero .zero) =
    { denom := 384, awl := false, radd := true,
      shares := [(.mother, 96), (.daughters, 288)] } := by decide

/-- Radd with a wife: the wife keeps 1/8; the daughter gets the other 7/8. -/
example : distribute (mk .wives false .one false false .zero .zero .zero) =
    { denom := 288, awl := false, radd := true,
      shares := [(.wives, 36), (.daughters, 252)] } := by decide

/-- Wife alone: 1/4, the rest to the treasury (no radd to a spouse). -/
example : distribute (mk .wives false .zero false false .zero .zero .zero) =
    { denom := 24, awl := false, radd := false,
      shares := [(.wives, 6), (.treasury, 18)] } := by decide

end QuranLean.Faraid.Hanbali
