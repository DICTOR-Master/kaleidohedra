/-
DICTO · close-packed (metal) stackings: with the key (equator / tuned lattice + pole dot), cells sharing an in-plane face keep their layer
letter; each layer is connected in-plane; between layers any letters may meet. Combinatorial core: layers are uniform and the letters are
free, i.e. keyed assemblies = words. Work with Claude (Anthropic). Geometric inputs (study 2026-12-07-metal-stacking-key) are hypotheses.
-/
import Mathlib.Logic.Relation
import Mathlib.Algebra.Group.Int.Defs

namespace DictoMetal

variable {P : Type*}

/-- In-plane keep plus in-plane connectedness: every layer carries one letter. -/
theorem layers_uniform (adj : ℤ → P → P → Prop) (τ : ℤ → P → Bool)
    (hk : ∀ i p q, adj i p q → τ i p = τ i q)
    (hconn : ∀ i p q, Relation.ReflTransGen (adj i) p q) (p0 : P) :
    ∃ x : ℤ → Bool, ∀ i p, τ i p = x i := by
  refine ⟨fun i => τ i p0, fun i p => ?_⟩
  induction hconn i p0 p with
  | refl => rfl
  | @tail b c _ h ih => exact (hk i b c h).symm.trans ih

/-- Conversely every word of letters is a keyed labelling (letters between layers are free). -/
theorem word_is_labelling (adj : ℤ → P → P → Prop) (x : ℤ → Bool) :
    ∀ i p q, adj i p q → (fun i (_ : P) => x i) i p = (fun i (_ : P) => x i) i q := fun _ _ _ _ => rfl

/-- Negative control: without the in-plane keep, a layer can mix letters. -/
theorem no_keep_mixed : ∃ τ : ℤ → Bool → Bool, ¬ ∃ x : ℤ → Bool, ∀ i p, τ i p = x i := by
  refine ⟨fun _ p => p, ?_⟩
  rintro ⟨x, hx⟩
  have h1 := hx (0 : ℤ) true
  have h2 := hx (0 : ℤ) false
  rw [← h1] at h2
  exact Bool.noConfusion h2

end DictoMetal
