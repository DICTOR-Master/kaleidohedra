module

public import GoldbergRevisited.ChiralPrism
public import GoldbergRevisited.ChiralPentaEnds

@[expose] public section

/-!
# Controls for the chirality of 5-I and of the range ends

* each hypothesis of `goldberg5I_chiral` is needed: a member of each of the four sets, with the other three
  conditions false, is achiral;
* the paper's representative of 5-I is chiral (the theorem is not vacuous);
* the lattice relations alone do not give the twelve maps (injectivity is needed), and a corner map that is not
  affine breaks them;
* the end `k = 0` of 5-XIII-1 fails the search on the box on which the end `k = h` passes.
-/

namespace GoldbergRevisited

namespace Multi

/-- the paper's representative of 5-I is chiral -/
theorem control_5I_rep : ¬ Achiral (goldberg5I 4 1 3 1 1 3) :=
  goldberg5I_chiral _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- a right prism over a scalene triangle is achiral: the first condition cannot be dropped -/
theorem control_5I_right : Achiral (goldberg5I 4 1 3 0 0 3) :=
  (goldberg5I_achiral_iff _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)).mpr (Or.inl ⟨rfl, rfl⟩)

/-- an oblique prism, apex `0`: `|c| = |b| = 5`, `d · (b − c) = 0` -/
theorem control_5I_apex0 : Achiral (goldberg5I 5 3 4 1 (1 / 2) 1) :=
  (goldberg5I_achiral_iff _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)).mpr
    (Or.inr (Or.inl ⟨by norm_num, by norm_num⟩))

/-- an oblique prism, apex `b`: `|c − b| = |b| = 5`, `d · c = 0` -/
theorem control_5I_apexB : Achiral (goldberg5I 5 8 4 1 (-2) 1) :=
  (goldberg5I_achiral_iff _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)).mpr
    (Or.inr (Or.inr (Or.inl ⟨by norm_num, by norm_num⟩)))

/-- an oblique prism, apex `c`: `b₁ = 2 c₁`, `d · b = 0` -/
theorem control_5I_apexC : Achiral (goldberg5I 2 1 3 0 1 1) :=
  (goldberg5I_achiral_iff _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)).mpr
    (Or.inr (Or.inr (Or.inr ⟨by norm_num, rfl⟩)))

/-- the constant map keeps the lattice relations and is not one of the twelve: injectivity is needed -/
theorem control_prism_const : (∀ k, uz 0 k + uz 0 k = uz 0 k + uz 0 k) ∧
    ((0, 0, 0, 0, 0, 0) : Fin 6 × Fin 6 × Fin 6 × Fin 6 × Fin 6 × Fin 6) ∉ autos := by decide +kernel

/-- the exchange of two corners of one triangle only is not affine: the first relation fails -/
theorem control_prism_nonaffine : ¬ ∀ k, uz 5 k + uz 0 k = uz 1 k + uz 3 k := by decide +kernel

/-- the end `k = 0` of 5-XIII-1 (the piece 5-XIII-0) on the whole line `h = 3 a` fails the search that the end
`k = h` passes: it has an achiral member there -/
theorem control_5XIII1_k0_line :
    chkT5 gL cpM5XIII0L wM5XIII0L bxM5XIII1khL (.leaf []) = false ∧
    chkT5 gL cpM5XIII1khL wM5XIII1khL bxM5XIII1khL (.leaf []) = true := by decide +kernel

end Multi

end GoldbergRevisited
