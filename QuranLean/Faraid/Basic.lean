/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
/-
  Inheritance shares (fara'id) from Surah an-Nisa 4:11, 4:12 and 4:176.

  DRAFT: this encoding has not yet been checked by scholars.
  It is one reading (the majority Sunni / Hanafi reading) of the verses,
  written down so that Lean can check that it always works.
  Lean checks the encoding, never the Quran itself.

  Shares are whole numbers out of a base of 24 (the classical
  "asl al-mas'ala"), because every Quranic share (1/2, 1/4, 1/8, 2/3,
  1/3, 1/6) is a whole number of 24ths.
-/
namespace QuranLean.Faraid

/-- How many heirs of one class are alive, as far as the shares depend on it. -/
inductive Count | zero | one | many
  deriving DecidableEq, Repr, Inhabited

def Count.n : Count → Nat
  | .zero => 0
  | .one  => 1
  | .many => 2

def Count.present (c : Count) : Bool := c != .zero

/-- The surviving spouse: a husband (the deceased is a woman) or 1–4 wives. -/
inductive Spouse | none | husband | wives
  deriving DecidableEq, Repr, Inhabited

/-- Who survives the deceased. Version 0.1 covers these 8 classes. -/
structure Case where
  spouse    : Spouse
  sons      : Bool
  daughters : Count
  father    : Bool
  mother    : Bool
  brothers  : Count   -- full brothers
  sisters   : Count   -- full sisters
  uterine   : Count   -- half-siblings through the mother
  deriving DecidableEq, Repr, Inhabited

/-- Who receives a part of the estate. Residuary classes that share 2:1
    (a male gets twice a female) are one entry. -/
inductive Heir
  | husband | wives | sons | daughters | sonsAndDaughters
  | father | mother | brothers | sisters | brothersAndSisters
  | uterine | treasury
  deriving DecidableEq, Repr, Inhabited

def base : Nat := 24

/-- A distribution: each heir's share is `n / denom`. -/
structure Result where
  denom  : Nat
  shares : List (Heir × Nat)
  awl    : Bool   -- fixed shares exceeded the estate, so all shrank in proportion
  radd   : Bool   -- fixed shares fell short, so the rest went back to the heirs
  deriving Repr, DecidableEq

def total (l : List (Heir × Nat)) : Nat := (l.map Prod.snd).foldr (· + ·) 0

/-- Every share is a whole number of 24ths and the shares add up to the whole. -/
def Result.sound (r : Result) : Bool :=
  r.denom > 0 && total r.shares == r.denom

end QuranLean.Faraid
