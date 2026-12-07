/-
DICTO · ice stackings: the keep/swap rule forces whole layers (combinatorial core of the main theorem of the ice paper).
Work with Claude (Anthropic).

Setting. Layers are indexed by `ℤ`; columns by a type `P`. In layer `i` each column has a lower and an upper atom, joined by a
vertical bond. `S i u l` says: the upper atom of layer `i` in column `u` is bonded sideways to the lower atom of layer `i+1` in
column `l`. A labelling gives every atom an ordered pair of letters (`Bool` = h/c): its own layer's letter and the letter of the next
layer on its bonded side. The KEEP rule (vertical bonds) and the SWAP rule (sideways bonds) are the contact rules enforced by the key.
Geometric inputs (checked numerically in the study, here hypotheses): each layer's upper atoms are connected through shared lower
atoms of the next layer, and every lower atom has a sideways bond down.
-/
import Mathlib.Logic.Relation
import Mathlib.Algebra.Group.Int.Defs
import Mathlib.Tactic.Ring

namespace DictoIce

variable {P : Type*}

/-- Every labelling obeying the keep and swap rules is a word of layer letters. -/
theorem labelling_is_word
    (S : ℤ → P → P → Prop) (τU τL : ℤ → P → Bool × Bool)
    (hv : ∀ i p, (τL i p).1 = (τU i p).1)
    (hs : ∀ i u l, S i u l → τL (i + 1) l = (τU i u).swap)
    (hconn : ∀ i u u', Relation.ReflTransGen (fun a b => ∃ l, S i a l ∧ S i b l) u u')
    (hcov : ∀ i l, ∃ u, S i u l) (p0 : P) :
    ∃ x : ℤ → Bool, ∀ i p, τU i p = (x i, x (i + 1)) ∧ τL i p = (x i, x (i - 1)) := by
  -- (A) within a layer all upper atoms carry the same pair
  have hA : ∀ i u u', τU i u = τU i u' := by
    intro i u u'
    induction hconn i u u' with
    | refl => rfl
    | @tail b c _ hbc ih =>
      obtain ⟨l, h1, h2⟩ := hbc
      have h := (hs i b l h1).symm.trans (hs i c l h2)
      rw [ih]; simpa using congrArg Prod.swap h
  refine ⟨fun i => (τU i p0).1, ?_⟩
  -- the upper pair of layer i
  have hU : ∀ i p, τU i p = ((τU i p0).1, (τU (i + 1) p0).1) := by
    intro i p
    obtain ⟨u, hu⟩ := hcov i p0
    have e := hs i u p0 hu
    have h2 : (τU i p0).2 = (τU (i + 1) p0).1 := by
      rw [← hv (i + 1) p0, e, hA i u p0]; rfl
    rw [hA i p p0]; ext <;> simp [h2]
  intro i p
  refine ⟨hU i p, ?_⟩
  obtain ⟨u, hu⟩ := hcov (i - 1) p
  have e := hs (i - 1) u p hu
  rw [sub_add_cancel] at e
  rw [e, hU (i - 1) u, sub_add_cancel]; rfl

/-- Conversely, every word of layer letters gives a labelling obeying the keep and swap rules. -/
theorem word_is_labelling (S : ℤ → P → P → Prop) (x : ℤ → Bool) :
    let τU : ℤ → P → Bool × Bool := fun i _ => (x i, x (i + 1))
    let τL : ℤ → P → Bool × Bool := fun i _ => (x i, x (i - 1))
    (∀ i p, (τL i p).1 = (τU i p).1) ∧ (∀ i u l, S i u l → τL (i + 1) l = (τU i u).swap) := by
  refine ⟨fun i p => rfl, fun i u l _ => ?_⟩
  simp [add_sub_cancel_right]

/-- Negative control: with the KEEP rule alone (no SWAP key), labellings that are not words exist: two columns of one layer can
carry different pairs. So the swap key is needed. -/
theorem keep_alone_not_enough :
    ∃ τU τL : ℤ → Bool → Bool × Bool, (∀ i p, (τL i p).1 = (τU i p).1) ∧
      ¬ ∃ x : ℤ → Bool, ∀ i p, τU i p = (x i, x (i + 1)) := by
  refine ⟨fun _ p => (p, p), fun _ p => (p, p), fun _ _ => rfl, ?_⟩
  rintro ⟨x, hx⟩
  have h1 := hx 0 true
  have h2 := hx 0 false
  simp only [Prod.mk.injEq] at h1 h2
  rw [← h1.1] at h2
  exact Bool.noConfusion h2.1

end DictoIce
