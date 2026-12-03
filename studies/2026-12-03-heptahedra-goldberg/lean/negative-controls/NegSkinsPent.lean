-- NEGATIVE CONTROL (must FAIL to compile): the pentagon contact lemma with the window piece at n + e_k instead of n - e_k.
-- Expected: errors in both directions (the omega step and the contact witness).
import DictoHeptahedra.Skins

open DictoHeptahedraProof

theorem neg_pent_contact_iff (n m : Z3) :
    (∃ k l, areaContact (pentPiece n k) (pentWindow m l)) ↔ ∃ k, m = n + eIdx k := by
  constructor
  · rintro ⟨k, l, hc⟩
    obtain ⟨hkl, ho⟩ := face_contact (fun x hx => (pentPiece_sub n k hx).1) (fun x hx => (pentWindow_sub m l hx).1)
      (fun x hx => hx.2) (fun x hx => hx.2) hc
    subst hkl
    obtain ⟨p, hp, -⟩ := hc
    have h1 : (n k : ℝ) = m k + 1 := by rw [← hp.1.2, hp.2.2]
    have h2 : n k = m k + 1 := by exact_mod_cast h1
    exact ⟨k, by funext l; by_cases h : l = k <;> simp [eIdx, h] <;> omega⟩
  · rintro ⟨k, rfl⟩
    exact ⟨k, k, pent_contact_mk n k⟩
