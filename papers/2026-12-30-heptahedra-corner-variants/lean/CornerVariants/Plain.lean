import CornerVariants.Kinds15
import CornerVariants.Check4
import CornerVariants.Body
import CornerVariants.ScreenCount

/-!
# The statements of the Palomar entry in plain form

The entry's `Challenge.lean` indexes a piece by a plain triple `(cone, moved, lattice vector)` (`PPiece`) where the
library uses the structure `Piece`, writes the regular cone of Section 5 in coordinates (`regConeP`), and states the
one shared shape of Section 5 without the list of class representatives. This module proves those forms from the
library, so that `Solution.lean` transfers each statement unchanged (`toP`, `ofP`: the two indexings, inverse to each
other; every definition below is the Challenge's, word for word apart from its name).

With Claude (Anthropic).
-/

open Finset DictoHeptahedra

namespace CornerVariants.Plain

open CornerVariants

section growth

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {φ : Type*} {ι : Type*}

/-- A piece: cone, moved (`true`) or turned (`false`), lattice vector. -/
abbrev PPiece (ι : Type*) := ι × Bool × (ℕ × ℕ × ℕ)

def pshell (p : PPiece ι) : ℕ := p.2.2.1 + p.2.2.2.1 + p.2.2.2.2 + (bif p.2.1 then 0 else 1)

noncomputable def plat (A : V) (X : ι → Fin 3 → V) (p : PPiece ι) : V :=
  latv (stp A (X p.1) 0) (stp A (X p.1) 1) (stp A (X p.1) 2) p.2.2.1 p.2.2.2.1 p.2.2.2.2

def pSet (A : V) (X : ι → Fin 3 → V) (p : PPiece ι) : Set V :=
  {x | x - plat A X p ∈ (bif p.2.1 then half1 else half2) A (stp A (X p.1) 0) (stp A (X p.1) 1) (stp A (X p.1) 2)}

def pOpen (A : V) (X : ι → Fin 3 → V) (p : PPiece ι) : Set V :=
  {x | x - plat A X p ∈ (bif p.2.1 then open1 else open2) A (stp A (X p.1) 0) (stp A (X p.1) 1) (stp A (X p.1) 2)}

def PCor2 (P : Set V) (A : V) {ι : Type*} (X : ι → Fin 3 → V) : Prop :=
  (P = ⋃ k, tet A (X k)) ∧
  (∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k') ∧
  (∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0) ∧
  (∀ (p p' : PPiece ι) (x : V), x ∈ pOpen A X p → x ∈ pOpen A X p' → p = p') ∧
  (∀ (d : ℕ) (y : V), y ∈ P → ∀ μ : ℝ, 0 ≤ μ → μ ≤ 2 * (d + 1) / 3 →
    ∃ q : PPiece ι, pshell q ≤ d ∧ A + μ • (y - A) ∈ pSet A X q)

/-- The two indexings of a piece. -/
def toP (p : PPiece ι) : Piece ι := ⟨p.1, p.2.1, p.2.2⟩

def ofP (q : Piece ι) : PPiece ι := (q.cone, q.moved, q.n)

lemma ofP_toP (p : PPiece ι) : ofP (toP p) = p := rfl

lemma toP_inj : Function.Injective (toP : PPiece ι → Piece ι) := fun p q h => by
  rw [← ofP_toP p, h, ofP_toP]

theorem pcor2_of {P : Set V} {A : V} {X : ι → Fin 3 → V} (h : Cor2 P A X) : PCor2 P A X := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  refine ⟨h1, h2, h3, fun p p' x hp hp' => toP_inj (h4 (toP p) (toP p') x hp hp'), fun d y hy μ h0 hμ => ?_⟩
  obtain ⟨q, hq, hq'⟩ := h5 d y hy μ h0 hμ
  exact ⟨ofP q, hq, hq'⟩

theorem cor2_of {P : Set V} {A : V} {X : ι → Fin 3 → V} (h : PCor2 P A X) : Cor2 P A X := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  refine ⟨h1, h2, h3, fun p p' x hp hp' => ?_, fun d y hy μ h0 hμ => ?_⟩
  · exact congrArg toP (h4 (ofP p) (ofP p') x hp hp')
  · obtain ⟨q, hq, hq'⟩ := h5 d y hy μ h0 hμ
    exact ⟨toP q, hq, hq'⟩

theorem piece_open_sconeP (A : V) (X : ι → Fin 3 → V) (p : PPiece ι) {x : V} (hx : x ∈ pOpen A X p) :
    x ∈ scone A (X p.1) := piece_open_scone A X (toP p) hx

theorem growth_disjointP (A : V) (X : ι → Fin 3 → V)
    (hind : ∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (hdisj : ∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k')
    {p p' : PPiece ι} {x : V} (h1 : x ∈ pOpen A X p) (h2 : x ∈ pOpen A X p') : p = p' :=
  toP_inj (growth_disjoint A X hind hdisj (p := toP p) (p' := toP p') h1 h2)

theorem pOpen_nonempty (A : V) (X : ι → Fin 3 → V) (p : PPiece ι) : (pOpen A X p).Nonempty :=
  pieceOpen_nonempty A X (toP p)

theorem growth_coverP (A : V) (X : ι → Fin 3 → V) (d : ℕ) {k : ι} {p : V} (hp : p ∈ tet A (X k)) {μ : ℝ}
    (hμ0 : 0 ≤ μ) (hμ : μ ≤ 2 * (d + 1) / 3) :
    ∃ q : PPiece ι, q.1 = k ∧ pshell q ≤ d ∧ A + μ • (p - A) ∈ pSet A X q := by
  obtain ⟨q, h1, h2, h3⟩ := growth_cover A X d hp hμ0 hμ
  exact ⟨ofP q, h1, h2, h3⟩

theorem corollary2P [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    (A : V) (hA : A ∈ poly ℓ h)
    [Nonempty ι] (X : ι → Fin 3 → V) (fc : ι → φ)
    (hfar : ∀ k, ℓ (fc k) A < h (fc k))
    (hon : ∀ k i, ℓ (fc k) (X k i) = h (fc k)) (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, fc k = f ∧ y ∈ simplex (X k))
    (hrel : ∀ k k', fc k = fc k' → ∀ y, y ∈ relint (X k) → y ∈ relint (X k') → k = k')
    (haff : ∀ k, ∀ w : Fin 3 → ℝ, ∑ i, w i = 0 → ∑ i, w i • X k i = 0 → ∀ i, w i = 0)
    (hspan : ∀ k, ∀ v : V, ∃ s : Fin 3 → ℝ, v = ∑ i, s i • (X k i - A))
    (hfacet : ∀ f g, ℓ f A < h f → ℓ g A < h g → f ≠ g → ∃ z ∈ poly ℓ h, ℓ f z = h f ∧ ℓ g z < h g) :
    PCor2 (poly ℓ h) A X :=
  pcor2_of (corollary2 ℓ h hbdd A hA X fc hfar hon hX hcov hrel haff hspan hfacet)

end growth

/-! ### Counts -/

def pshellSet (N d : ℕ) : Finset (PPiece (Fin N)) :=
  ((univ : Finset (Fin N)) ×ˢ layer d).image (fun x => (x.1, true, x.2)) ∪
    ((univ : Finset (Fin N)) ×ˢ tlayer d).image (fun x => (x.1, false, x.2))

def pbuildSet (N d : ℕ) : Finset (PPiece (Fin N)) := (range (d + 1)).biUnion (pshellSet N)

lemma pshellSet_image {N d : ℕ} : (pshellSet N d).image toP = shellSet N d := by
  rw [pshellSet, shellSet, image_union, image_image, image_image]; rfl

lemma pbuildSet_image {N d : ℕ} : (pbuildSet N d).image toP = buildSet N d := by
  rw [pbuildSet, buildSet, biUnion_image]
  exact biUnion_congr rfl fun e _ => pshellSet_image

lemma card_ps (N d : ℕ) : (pshellSet N d).card = (shellSet N d).card := by
  rw [← card_image_of_injective _ toP_inj, pshellSet_image]

lemma card_pb (N d : ℕ) : (pbuildSet N d).card = (buildSet N d).card := by
  rw [← card_image_of_injective _ toP_inj, pbuildSet_image]

theorem mem_pshellSet {N d : ℕ} {p : PPiece (Fin N)} : p ∈ pshellSet N d ↔ pshell p = d := by
  rw [← toP_inj.mem_finset_image, pshellSet_image, mem_shellSet]; rfl

theorem mem_pbuildSet {N d : ℕ} {p : PPiece (Fin N)} : p ∈ pbuildSet N d ↔ pshell p ≤ d := by
  rw [← toP_inj.mem_finset_image, pbuildSet_image, mem_buildSet]; rfl

theorem card_pshellSet (N d : ℕ) : (pshellSet N d).card = (d + 1) ^ 2 * N := by
  rw [card_ps]; exact card_shellSet N d

theorem card_pbuildSet (N d : ℕ) : 6 * (pbuildSet N d).card = N * ((d + 1) * (d + 2) * (2 * d + 3)) := by
  rw [card_pb]; exact card_buildSet N d

theorem card_pbuild3 (N : ℕ) : (pbuildSet N 3).card = 30 * N := by rw [card_pb]; exact card_build3 N

theorem card_pbuild1 (N : ℕ) : (pbuildSet N 1).card = 5 * N := by rw [card_pb]; exact card_build1 N

theorem card_pbody (N : ℕ) : (pshellSet N 0).card = N := by rw [card_ps]; exact card_body N

theorem pshell_table :
    ((pshellSet 45 0).card, (pshellSet 45 1).card, (pshellSet 45 2).card, (pshellSet 45 3).card) = (45, 180, 405, 720) ∧
    ((pshellSet 15 0).card, (pshellSet 15 1).card, (pshellSet 15 2).card, (pshellSet 15 3).card) = (15, 60, 135, 240) ∧
    ((pshellSet 12 0).card, (pshellSet 12 1).card, (pshellSet 12 2).card, (pshellSet 12 3).card) = (12, 48, 108, 192) ∧
    ((pshellSet 1 0).card, (pshellSet 1 1).card, (pshellSet 1 2).card, (pshellSet 1 3).card) = (1, 4, 9, 16) ∧
    ((pshellSet 4 0).card, (pshellSet 4 1).card, (pshellSet 4 2).card, (pshellSet 4 3).card) = (4, 16, 36, 64) := by
  simp only [card_ps]; exact shell_table

theorem pbuild3_table :
    ((pbuildSet 45 3).card, (pbuildSet 15 3).card, (pbuildSet 12 3).card, (pbuildSet 1 3).card, (pbuildSet 4 3).card) =
      (1350, 450, 360, 30, 120) ∧
    ((pbuildSet 50 3).card, (pbuildSet 18 3).card, (pbuildSet 16 3).card, (pbuildSet 2 3).card, (pbuildSet 6 3).card) =
      (1500, 540, 480, 60, 180) ∧
    ((pbuildSet 55 3).card, (pbuildSet 19 3).card, (pbuildSet 20 3).card, (pbuildSet 3 3).card, (pbuildSet 7 3).card) =
      (1650, 570, 600, 90, 210) := by
  simp only [card_pb]; exact build3_table

/-! ### Check 4 and the body -/

def PCheck4 {ι : Type*} [Fintype ι] (P : Set R3) (A : R3) (X : ι → Fin 3 → R3) (n : ℕ) : Prop :=
  (∀ (p p' : PPiece ι) (x : R3), x ∈ pOpen A X p → x ∈ pOpen A X p' → p = p') ∧
  (∀ y ∈ P, ∃ q : PPiece ι, pshell q ≤ 3 ∧ A + (8 / 3 : ℝ) • (y - A) ∈ pSet A X q) ∧
  (pbuildSet (Fintype.card ι) 3).card = n

theorem pcheck4_of {ι : Type*} [Fintype ι] {P : Set R3} {A : R3} {X : ι → Fin 3 → R3} {n : ℕ}
    (h : Check4 P A X n) : PCheck4 P A X n := by
  obtain ⟨h1, h2, h3⟩ := h
  refine ⟨fun p p' x hp hp' => toP_inj (h1 (toP p) (toP p') x hp hp'), fun y hy => ?_, by rw [card_pb]; exact h3⟩
  obtain ⟨q, hq, hq'⟩ := h2 y hy
  exact ⟨ofP q, hq, hq'⟩

theorem body_volumeP {ι : Type*} [Fintype ι] {P : Set R3} {A : R3} {X : ι → Fin 3 → R3} (h : PCor2 P A X) :
    9 * MeasureTheory.volume (body A X) = 8 * MeasureTheory.volume P :=
  body_volume (cor2_of h)

/-! ### Section 5 -/

/-- The regular tetrahedron with apex at a corner, in coordinates. -/
def regConeP : Cn := (![1, 1, 1], ![![1, -1, -1], ![-1, -1, 1], ![-1, 1, -1]])

theorem regConeP_eq : regConeP = regCone := by
  refine Prod.ext ?_ ?_
  · funext j; fin_cases j <;> simp [regConeP, regCone, SolidT.scone, tcone, apx, SolidT.lrA, SolidT.ia, SolidT.Pt]
  · funext i j; fin_cases i <;> fin_cases j <;>
      simp [regConeP, regCone, SolidT.scone, tcone, SolidT.lrA, SolidT.fv, SolidT.Pt]

theorem regConeP_regular :
    ∀ i, sqn (regConeP.2 i - regConeP.1) = 8 ∧ sqn (regConeP.2 (i + 1) - regConeP.2 (i + 2)) = 8 := by
  rw [regConeP_eq]; exact regCone_regular

set_option maxRecDepth 100000 in
theorem shared_apartP :
    (∃ x y : GIdx, sol x ≠ sol y ∧ PSim (gcone x) regConeP ∧ PSim (gcone y) regConeP) ∧
    ∀ x y : GIdx, sol x ≠ sol y → PSim (gcone x) (gcone y) → PSim (gcone x) regConeP ∧ PSim (gcone y) regConeP := by
  rw [regConeP_eq]
  refine ⟨⟨rA 179, Sum.inr (Sum.inr (Sum.inl (SolidO.lrA 7))), by decide, PSim.refl _, reg_OT⟩, ?_⟩
  intro x y hxy h
  obtain ⟨jx, mx, hx⟩ := coverA x
  obtain ⟨jy, my, hy⟩ := coverA y
  have e : jx = jy :=
    kinj ((kinv_eq hx _ _ _ _ _).symm.trans ((kinv_eq h _ _ _ _ _).trans (kinv_eq hy _ _ _ _ _)))
  subst e
  have := memA_shared jx (sol x) (sol y) hxy mx my
  subst this
  exact ⟨hx, hy⟩

theorem no_other_sharedP (x y : GIdx) (hxy : sol x ≠ sol y) (h : SSim (gcone x) (gcone y)) :
    SSim (gcone x) regConeP ∧ SSim (gcone y) regConeP := by
  rw [regConeP_eq]; exact no_other_shared x y hxy h

set_option maxRecDepth 100000 in
theorem shared_togetherP :
    (∃ x y : GIdx, sol x ≠ sol y ∧ SSim (gcone x) regConeP ∧ SSim (gcone y) regConeP) ∧
    ∀ x y : GIdx, sol x ≠ sol y → SSim (gcone x) (gcone y) → SSim (gcone x) regConeP ∧ SSim (gcone y) regConeP := by
  refine ⟨?_, no_other_sharedP⟩
  rw [regConeP_eq]
  exact ⟨rT 110, Sum.inr (Sum.inr (Sum.inl (SolidO.lrA 7))), by decide, SSim.refl _, reg_OT.ssim⟩

theorem reg_OTP : PSim (SolidO.Pt 6, fun k => SolidO.Pt (SolidO.fv 7 k)) regConeP := by
  rw [regConeP_eq]; exact reg_OT

theorem screen_conesP : Fintype.card SolidT.SIx = 10 ∧ Fintype.card SolidC.SIx = 216 ∧ Fintype.card SolidO.SIx = 25 ∧
    Fintype.card SolidD.SIx = 840 ∧ Fintype.card SolidI.SIx = 72 ∧ Fintype.card GIdx = 1163 := by
  refine ⟨SolidT.card, SolidC.card, SolidO.card, SolidD.card, SolidI.card, ?_⟩
  simp only [GIdx, Fintype.card_sum, SolidT.card, SolidC.card, SolidO.card, SolidD.card, SolidI.card]

end CornerVariants.Plain
