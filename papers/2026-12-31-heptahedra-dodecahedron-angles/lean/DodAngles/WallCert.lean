module

public import DodAngles.WinCert

@[expose] public section

/-!
# Theorem 4(b) of the paper: the checks for the positions (middle cone, wall, middle cone)

The wall `w` of middle cone `j` (`w = 0, 1, 2`: corners `(1, 2)`, `(1, 3)`, `(2, 3)` of the cone) is written as a cone
with a zero first corner, `wallT j w = (0, U_a, U_b)`, so that `lin3n (wallT j w) (s, p, q) = p U_a + q U_b` for every
`s` (`lin_wallT`): the triples with all entries `≥ 1` give exactly the rays of the open wall. `wwin j w i`: a ray of the
open wall, in no mirror plane, lies in the class of a ray strictly inside middle cone `i`.

A position is decided by a witness, an emptiness certificate (module `WinCert`), certificates on the two halves of the
wall on either side of its mirror ray, or by the whole wall lying in a mirror plane (`wentOK`).

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

def wallIdx (w : ℕ) : ℕ × ℕ := if w = 0 then (0, 1) else if w = 1 then (0, 2) else (1, 2)

/-- Wall `w` of middle cone `j`, with a zero first corner. -/
def wallT (j w : ℕ) : Tet := (zvZero, corner (cone j) (wallIdx w).1, corner (cone j) (wallIdx w).2)

lemma lin_wallT (j w s p q : ℕ) :
    lin3n (wallT j w) (s, p, q) = zvAdd (zvZsmul p (corner (cone j) (wallIdx w).1))
      (zvZsmul q (corner (cone j) (wallIdx w).2)) := by
  simp only [wallT]
  generalize corner (cone j) (wallIdx w).1 = A
  generalize corner (cone j) (wallIdx w).2 = B
  obtain ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩ := A
  obtain ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩ := B
  simp only [lin3n, lin, zvAdd, zvZsmul, zpAdd, zpZsmul, zvZero, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

/-- A ray of the open wall `w` of cone `j`, in no mirror plane, shares its class with a ray strictly inside cone `i`. -/
def wwin (j w i : ℕ) : Prop :=
  ∃ t u : ℕ × ℕ × ℕ, pos3 t ∧ pos3 u ∧ ¬ inMirror (lin3n (wallT j w) t) ∧
    sameDir (lin3n (wallT j w) t) (lin3n (cone i) u)

lemma lin_zero3 (t : ℕ × ℕ × ℕ) : lin3n (zvZero, zvZero, zvZero) t = zvZero := by
  obtain ⟨a, b, c⟩ := t
  simp [lin3n, lin, zvAdd, zvZsmul, zpAdd, zpZsmul, zvZero]

lemma cross_zero_left (b : ZV) : zvCross zvZero b = zvZero := by
  simp [zvCross, zvZero, zpSub, zpMul]

/-- A wall whose two corners lie in one mirror plane lies in it. -/
lemma mirror_wall {j w : ℕ} (hm : mir2 (wallT j w).2.1 (wallT j w).2.2 = true) (t : ℕ × ℕ × ℕ) :
    inMirror (lin3n (wallT j w) t) := by
  obtain ⟨bv, hb, hb2⟩ := List.any_eq_true.mp hm
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hb2
  refine ⟨bv, hb, ?_⟩
  rw [cross_lin]
  have h0 : (wallT j w).1 = zvZero := rfl
  rw [h0, cross_zero_left, hb2.1, hb2.2, lin_zero3]

/-- The check of one position `(j, w, i, tag, L1, L2)`. -/
def wentOK (x : ℕ × ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)) : Bool :=
  if x.2.2.2.1 = 0 then
    witOK (wallT x.1 x.2.1) (cone x.2.2.1) (tr3 (x.2.2.2.2.1.getD 0 [])) (tr3 (x.2.2.2.2.1.getD 1 []))
  else if x.2.2.2.1 = 1 then certOK (wallT x.1 x.2.1) (cone x.2.2.1) (decC x.2.2.2.2.1)
  else if x.2.2.2.1 = 2 then halvesOK (wallT x.1 x.2.1) (cone x.2.2.1) (decC x.2.2.2.2.1) (decC x.2.2.2.2.2)
  else mir2 (wallT x.1 x.2.1).2.1 (wallT x.1 x.2.1).2.2

theorem wentOK_win {x : ℕ × ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)} (h : wentOK x = true)
    (h0 : x.2.2.2.1 = 0) : wwin x.1 x.2.1 x.2.2.1 := by
  rw [wentOK, if_pos h0] at h
  simp only [witOK, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, Bool.not_eq_true',
    decide_eq_false_iff_not] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, hm⟩, hc⟩, hp⟩ := h
  refine ⟨_, _, ⟨h1, h2, h3⟩, ⟨h4, h5, h6⟩, ?_, hc, hp⟩
  rintro ⟨b, hb, hb2⟩
  exact hm b hb hb2

theorem wentOK_not_win {x : ℕ × ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)} (h : wentOK x = true)
    (h0 : x.2.2.2.1 ≠ 0) : ¬ wwin x.1 x.2.1 x.2.2.1 := by
  rintro ⟨t, u, ht, hu, hm, hs⟩
  rw [wentOK, if_neg h0] at h
  split_ifs at h
  · exact cert_sound h ht hu hs
  · exact halves_sound h ht hu hm hs
  · exact hm (mirror_wall h t)

end DodAngles
