/-
The Dehn table, Table B in Lean (DICTO, decision 1a of 21 Dec 2026): the Dehn invariants of the bridge pieces of
paper #47 (Euclid's roof, `Y`, `X`, the Dogstar `S`, the Admiral Cap) in the Dehn Canon basis, from the exact solids of
the library module `DictoNesting.Vol.Mix057` (the kit of #47 in `ℤ[φ]`, every piece the hull of its corners with a
kernel-checked fan certificate) and the canon's invariants of the dodecahedron, icosahedron and octahedron.

No dihedral angle is computed here: every invariant comes from a dissection (`dehnSet_dissection`) and the canon's
values (`dehnSet_dod`, `dehnSet_ico_ab`, `dehnSet_oct`, `dehnSet_cube`).

* Frames: `pdod_frame` (the kit's dodecahedron `PDod`, twice size, is the canon's `dodSet` scaled by `φ/2`, turned by the
  coordinate swap `x ↔ y`), `pico_frame` (`2 • PIco = icoSet`), `pocta_frame` (`POcta = φ² • octSet`), `pcube_frame`
  (`PCube = cubeSet φ`). Each by an exact matching of face planes (`samePlane`, kernel-checked).
* `euclid_dissection`: **Euclid XIII.17**: the dodecahedron (twice size) is the cube and six roofs (each the translate
  of a roof of the kit by `2φ` along an axis), with pairwise disjoint interiors.
* `dehn_dodeca` (`−30 ⊗ α`), `dehn_icosa` (`−30 ⊗ α − 60 ⊗ β`), `dehn_octaL` (`−√2 φ² · 6 ⊗ T`), and
  **`dehn_roof`: Euclid's roof has Dehn invariant `−5 ⊗ α`**.
* **`dehn_Y`: `Y` (cube of edge `φ` and one roof, convex) has `−5 ⊗ α`** (`Y` is the union of the cube and a roof).
* **`dehn_X`, `dehn_dogstar`**: `X` (the cube less a roof pointing in) and the Dogstar `S` (the cube less six roofs) are not
  convex; for every dissection of them into convex polytopes (pieces that together with the roofs fill the cube, with
  pairwise disjoint interiors) the invariants of the pieces add up to `5 ⊗ α` and `30 ⊗ α`.
* **`dehn_admiralCap`: the Admiral Cap (two tetrahedra, the halves of `Mix057.cap`) has
  `−√2 φ² ⊗ T + 5 ⊗ α + 10 ⊗ β`** (`√2 φ² = (3√2 + √10)/2`, `sqrt2_gold_sq`), from Table 2 of #44: the octahedron of edge
  `φ²/√2` is the icosahedron and six Admiral Caps (`octa_union`; the caps are images of one cap, `capIso`).
* The units of #47 (`octetSlab_balance`, `dodSlab_balance`, `icoSlab_balance`) and the budget link: `DehnTable/Kit47Units.lean`.

Credits: the Dehn Canon (DICTO, PALOMAR-2026-11-20-000003); the kit of #47 and Table 2 of #44 (DICTO; module
`DictoNesting.Vol.Mix057`; `image_piece`, `capIso`, `octa_union` follow `FacePyr/AdmiralCaps.lean` of the
aristotles-pyramid entry, the null-set lemmas `FacePyr/NullFill.lean`, copied here under this namespace); Euclid XIII.17
for the roofs; Hart for the Dogstar. With Claude (Anthropic). No `sorry`.
-/
module

public import DictoNesting.Vol.Mix057
public import DehnTable.Bridges

@[expose] public section

open Set MeasureTheory TensorProduct
open scoped RealInnerProductSpace Pointwise

namespace DehnTable.Kit47

open DehnCanon.Library DictoHeptahedraProof DictoNesting DictoNesting.Mix057

set_option maxRecDepth 200000

/-! ### Null sets (copied from `FacePyr/NullFill.lean`) -/

section NullFill

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [MeasurableSpace E]

/-- A convex body inside a closed set up to a null set lies in it. -/
lemma subset_of_measure_diff (μ : Measure E) [μ.IsOpenPosMeasure] {K U : Set E} (hK : Convex ℝ K)
    (hint : (interior K).Nonempty) (hU : IsClosed U) (h0 : μ (K \ U) = 0) : K ⊆ U := by
  intro x hx
  by_contra hxU
  obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.1 hU.isOpen_compl x hxU
  obtain ⟨c, hc⟩ := hint
  have hn := norm_nonneg (c - x)
  have hd : 0 < ‖c - x‖ + r := by positivity
  set t : ℝ := r / (2 * (‖c - x‖ + r)) with ht
  have ht0 : 0 < t := by positivity
  have ht1 : t ≤ 1 := by
    rw [ht, div_le_one (by positivity)]; nlinarith
  have hy := hK.add_smul_sub_mem_interior' (subset_closure hx) hc ⟨ht0, ht1⟩
  have hdist : dist (x + t • (c - x)) x < r := by
    rw [dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_of_nonneg ht0.le, ht, div_mul_eq_mul_div,
      div_lt_iff₀ (by positivity)]
    nlinarith
  have hpos := (isOpen_interior.inter Metric.isOpen_ball).measure_pos μ ⟨_, hy, hdist⟩
  have hsub : interior K ∩ Metric.ball x r ⊆ K \ U := fun z hz => ⟨interior_subset hz.1, hball hz.2⟩
  exact hpos.ne' (le_antisymm ((measure_mono hsub).trans h0.le) bot_le)

omit [NormedSpace ℝ E] in
/-- Sets meeting in a null set have disjoint interiors. -/
lemma disjoint_interior_of_null (μ : Measure E) [μ.IsOpenPosMeasure] {A B : Set E} (h : μ (A ∩ B) = 0) :
    Disjoint (interior A) (interior B) := by
  rw [Set.disjoint_iff_inter_eq_empty]
  by_contra hne
  have hpos := (isOpen_interior.inter isOpen_interior).measure_pos μ (Set.nonempty_iff_ne_empty.2 hne)
  exact hpos.ne' (le_antisymm ((measure_mono (inter_subset_inter interior_subset interior_subset)).trans h.le) bot_le)

end NullFill

/-! ### Exact matching of face planes -/

/-- Exact test (in `ℤ[φ]`) that the half-space `d · x ≤ L` is the half-space `a · x ≤ b`: `d` is a positive multiple of
`a` and `L` the same multiple of `b`. -/
def samePlane (a : ZV) (b : ZP) (d : ZV) (L : ZP) : Bool :=
  zpPos (zvDot a a) && zpPos (zvDot a d) && decide (zvSmul (zvDot a a) d = zvSmul (zvDot a d) a) &&
    decide (zpMul (zvDot a a) L = zpMul (zvDot a d) b)

lemma samePlane_iff {a d : ZV} {b L : ZP} (h : samePlane a b d L = true) (x : R3) :
    ⟪toR3 (evV a), x⟫ ≤ ev b ↔ ⟪toR3 (evV d), x⟫ ≤ ev L := by
  simp only [samePlane, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  have p1 := ev_pos h1
  have p2 := ev_pos h2
  have e3 : ev (zvDot a a) • evV d = ev (zvDot a d) • evV a := by rw [← evV_smul, ← evV_smul, h3]
  have e4 : ev (zvDot a a) * ev L = ev (zvDot a d) * ev b := by rw [← ev_mul, ← ev_mul, h4]
  set c := ev (zvDot a d) / ev (zvDot a a) with hc
  have hcpos : 0 < c := div_pos p2 p1
  have hd : toR3 (evV d) = c • toR3 (evV a) := by
    rw [← map_smul]; congr 1
    rw [hc, div_eq_inv_mul, ← smul_smul, ← e3, smul_smul, inv_mul_cancel₀ p1.ne', one_smul]
  have hL : ev L = c * ev b := by
    rw [hc, div_mul_eq_mul_div, eq_div_iff p1.ne']; linear_combination e4
  rw [hd, hL, real_inner_smul_left]
  constructor
  · intro h; exact mul_le_mul_of_nonneg_left h hcpos.le
  · intro h; exact le_of_mul_le_mul_left h hcpos

/-- **Two solids with matched face planes are equal** (any finite index types; the matching is kernel-checked). -/
theorem sol_eq_of_planes {ι κ : Type} (A : ι → ZV) (B : ι → ZP) (A' : κ → ZV) (B' : κ → ZP)
    (h1 : ∀ i, ∃ j, samePlane (A' j) (B' j) (A i) (B i) = true)
    (h2 : ∀ j, ∃ i, samePlane (A' j) (B' j) (A i) (B i) = true) :
    sol (fun i => toR3 (evV (A i))) (fun i => ev (B i)) = sol (fun j => toR3 (evV (A' j))) (fun j => ev (B' j)) := by
  ext x
  simp only [sol, Set.mem_ofPred_eq]
  constructor
  · intro h j; obtain ⟨i, hi⟩ := h2 j; exact (samePlane_iff hi x).2 (h i)
  · intro h i; obtain ⟨j, hj⟩ := h1 i; exact (samePlane_iff hj x).1 (h j)

/-- Scaling a solid scales its bounds. -/
lemma smul_sol {ι : Type} (a : ι → R3) (b : ι → ℝ) {c : ℝ} (hc : 0 < c) :
    c • sol a b = sol a (fun i => c * b i) := by
  ext x
  rw [Set.mem_smul_set_iff_inv_smul_mem₀ hc.ne']
  simp only [sol, Set.mem_ofPred_eq, real_inner_smul_right]
  constructor
  · intro h i; have := h i; rwa [inv_mul_le_iff₀ hc] at this
  · intro h i; rw [inv_mul_le_iff₀ hc]; exact h i

lemma smul_sol_ev {n : ℕ} (a : Fin n → R3) (B : Fin n → ZP) (c : ZP) (hc : zpPos c = true) :
    ev c • sol a (bR B) = sol a (bR fun i => zpMul c (B i)) := by
  rw [smul_sol a _ (ev_pos hc)]; congr 1; funext i; simp only [bR, ev_mul]

/-- `sol_eq_of_planes` for the kit's notation. -/
theorem sol_eq_of_planes' {m n : ℕ} (A : Fin m → ZV) (B : Fin m → ZP) (A' : Fin n → ZV) (B' : Fin n → ZP)
    (h1 : ∀ i, ∃ j, samePlane (A' j) (B' j) (A i) (B i) = true)
    (h2 : ∀ j, ∃ i, samePlane (A' j) (B' j) (A i) (B i) = true) :
    sol (nR A) (bR B) = sol (nR A') (bR B') := sol_eq_of_planes A B A' B' h1 h2

lemma isPoly_smul {P : Set R3} (hP : IsPoly P) {c : ℝ} (hc : 0 < c) : IsPoly (c • P) := by
  obtain ⟨hb, ι, inst, a, b, rfl⟩ := hP
  exact ⟨hb.smul₀ c, ι, inst, a, _, smul_sol a b hc⟩

lemma toR3_evV_zero : toR3 (evV ((0, 0), (0, 0), (0, 0))) = 0 := by
  ext i; fin_cases i <;> simp [evV, ev, toR3]

lemma piece_zero {n : ℕ} (A : Fin n → ZV) (B : Fin n → ZP) :
    piece ((0, 0), (0, 0), (0, 0)) A B = sol (nR A) (bR B) := by
  rw [piece, toR3_evV_zero, zero_vadd]

lemma vadd_piece {n : ℕ} (v t : ZV) (A : Fin n → ZV) (B : Fin n → ZP) :
    toR3 (evV v) +ᵥ piece t A B = piece (zvAdd v t) A B := by
  rw [piece, piece, vadd_vadd, evV_add, map_add]

lemma dehnSet_vadd (v : R3) (S : Set R3) : dehnSet (v +ᵥ S) = dehnSet S := by
  have h := dehnSet_image (AffineIsometryEquiv.constVAdd ℝ R3 v) S
  have e : (AffineIsometryEquiv.constVAdd ℝ R3 v) '' S = v +ᵥ S := by
    ext x; constructor <;> rintro ⟨y, hy, rfl⟩ <;> exact ⟨y, hy, rfl⟩
  rwa [e] at h

lemma dehnSet_limage (g : R3 ≃ₗᵢ[ℝ] R3) (S : Set R3) : dehnSet (g '' S) = dehnSet S := by
  have h := dehnSet_image g.toAffineIsometryEquiv S
  rwa [LinearIsometryEquiv.coe_toAffineIsometryEquiv] at h

/-! ### Boundedness and convexity of the pieces -/

/-- The origin of `ℤ[φ]³`. -/
abbrev z0 : ZV := ((0, 0), (0, 0), (0, 0))

/-- The cube `|x|, |y|, |z| ≤ 8` as exact planes. -/
def bxA : Fin 6 → ZV := ![((1, 0), (0, 0), (0, 0)), ((-1, 0), (0, 0), (0, 0)), ((0, 0), (1, 0), (0, 0)),
  ((0, 0), (-1, 0), (0, 0)), ((0, 0), (0, 0), (1, 0)), ((0, 0), (0, 0), (-1, 0))]
def bxB : Fin 6 → ZP := fun _ => (8, 0)

/-- The canon's cube normals as exact vectors. -/
def cz : Fin 3 × Bool → ZV := fun p =>
  match p with
  | (0, true) => ((1, 0), (0, 0), (0, 0)) | (0, false) => ((-1, 0), (0, 0), (0, 0))
  | (1, true) => ((0, 0), (1, 0), (0, 0)) | (1, false) => ((0, 0), (-1, 0), (0, 0))
  | (2, true) => ((0, 0), (0, 0), (1, 0)) | (2, false) => ((0, 0), (0, 0), (-1, 0))

lemma cubeN_eq : cubeN = fun p => toR3 (evV (cz p)) := by
  funext p; obtain ⟨i, b⟩ := p
  ext j
  fin_cases i <;> cases b <;> fin_cases j <;> simp [cubeN, cz, toR3, evV, ev, PiLp.single_apply]

lemma cubeSet_ev (s : ZP) : cubeSet (ev s) = sol (fun p => toR3 (evV (cz p))) (fun _ => ev s) := by
  rw [cubeSet, cubeN_eq]

lemma box_eq_cube : sol (nR bxA) (bR bxB) = cubeSet 8 := by
  have e : (8 : ℝ) = ev (8, 0) := by simp [ev]
  rw [e, cubeSet_ev]
  exact sol_eq_of_planes bxA bxB cz (fun _ => (8, 0)) (by decide +kernel) (by decide +kernel)

/-- A piece of the kit (with its fan certificate) inside the cube `[−8, 8]³` is a convex polytope. -/
theorem isPoly_piece {nF nP : ℕ} {A : Fin nF → ZV} {B : Fin nF → ZP} {P : Fin nP → ZV}
    {L : Fin nF → List (Fin nP)} {g : Fin nF → ℕ → Fin nF} {μn : Fin nF → ℕ → ZP} {μd : ℕ}
    (h : ZFan A B P L g μn μd) (t : ZV)
    (hb : ∀ i, zpPos (zpSub (bxB i) (zvDot (bxA i) (zvSub t z0))) = true)
    (hv : ∀ j, ∀ k < (L j).length, ∀ i,
      zpNonneg (zpSub (zpSub (bxB i) (zvDot (bxA i) (zvSub t z0))) (zvDot (bxA i) (zfc P L j k))) = true) :
    IsPoly (piece t A B) := by
  have hs := piece_subset h t (A' := bxA) (B' := bxB) z0 hb hv
  rw [piece_zero, box_eq_cube] at hs
  refine ⟨(isPoly_cube 8).1.subset hs, Fin nF, inferInstance, nR A,
    fun i => bR B i + ⟪nR A i, toR3 (evV t)⟫, ?_⟩
  ext x
  rw [mem_piece_iff]
  simp only [sol, Set.mem_ofPred_eq, inner_sub_right]
  constructor <;> intro hx i <;> have := hx i <;> linarith

lemma interior_sol_nonempty' {ι : Type} [Finite ι] (a : ι → R3) (b : ι → ℝ) (y : R3)
    (hy : ∀ i, ⟪a i, y⟫ < b i) : (interior (sol a b)).Nonempty := by
  refine ⟨y, mem_interior_iff_mem_nhds.2 ?_⟩
  have ho : IsOpen {x : R3 | ∀ i, ⟪a i, x⟫ < b i} := by
    simp only [Set.ofPred_forall]
    exact isOpen_iInter_of_finite fun i => isOpen_lt (by fun_prop) continuous_const
  exact Filter.mem_of_superset (ho.mem_nhds hy) fun x hx i => (hx i).le

lemma interior_piece0_nonempty {n : ℕ} (A : Fin n → ZV) (B : Fin n → ZP) (hB : ∀ i, zpPos (B i) = true) :
    (interior (piece ((0, 0), (0, 0), (0, 0)) A B)).Nonempty := by
  rw [piece_zero]
  refine interior_sol_nonempty' _ _ 0 fun i => ?_
  simp only [inner_zero_right, bR]; exact ev_pos (hB i)

/-! ### Isometries on exact vectors (following `FacePyr/AdmiralCaps.lean`) -/

/-- Sign changes of coordinates. -/
noncomputable def flipL (s : Fin 3 → Bool) : R3 ≃ₗᵢ[ℝ] R3 :=
  LinearIsometryEquiv.piLpCongrRight 2 fun i =>
    if s i then LinearIsometryEquiv.neg ℝ else LinearIsometryEquiv.refl ℝ ℝ

lemma flipL_apply (s : Fin 3 → Bool) (x : R3) (i : Fin 3) : flipL s x i = if s i then -x i else x i := by
  by_cases h : s i <;> simp [flipL, h]

/-- A permutation of coordinates. -/
noncomputable def permL (e : Equiv.Perm (Fin 3)) : R3 ≃ₗᵢ[ℝ] R3 := LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ e

lemma permL_apply (e : Equiv.Perm (Fin 3)) (x : R3) (i : Fin 3) : permL e x i = x (e.symm i) := by
  simp [permL]

/-- The cyclic permutation `(x, y, z) ↦ (z, x, y)`. -/
noncomputable def cycL : R3 ≃ₗᵢ[ℝ] R3 := permL (finRotate 3)

lemma cycL_apply (x : R3) : cycL x 0 = x 2 ∧ cycL x 1 = x 0 ∧ cycL x 2 = x 1 := by
  simp only [cycL, permL_apply]
  exact ⟨rfl, rfl, rfl⟩

/-- The swap `(x, y, z) ↦ (y, x, z)`. -/
noncomputable def swapL : R3 ≃ₗᵢ[ℝ] R3 := permL (Equiv.swap 0 1)

def swapZ (w : ZV) : ZV := (w.2.1, w.1, w.2.2)

lemma swapL_evV (w : ZV) : swapL (toR3 (evV w)) = toR3 (evV (swapZ w)) := by
  ext i; fin_cases i <;> simp [swapL, permL_apply, swapZ, toR3, evV, Equiv.swap_apply_def]

/-- The isometries taking the cap at `+z` to the caps at `−z, +x, −x, +y, −y` (as in `FacePyr/AdmiralCaps.lean`). -/
noncomputable def capIso : Fin 6 → R3 ≃ₗᵢ[ℝ] R3 :=
  ![LinearIsometryEquiv.refl ℝ R3, flipL ![false, false, true], cycL, cycL.trans (flipL ![true, false, false]),
    cycL.trans cycL, (cycL.trans cycL).trans (flipL ![false, true, false])]

def capZ : Fin 6 → ZV → ZV :=
  ![id, fun w => (w.1, w.2.1, zpNeg w.2.2), fun w => (w.2.2, w.1, w.2.1), fun w => (zpNeg w.2.2, w.1, w.2.1),
    fun w => (w.2.1, w.2.2, w.1), fun w => (w.2.1, zpNeg w.2.2, w.1)]

lemma capIso_evV (k : Fin 6) (w : ZV) : capIso k (toR3 (evV w)) = toR3 (evV (capZ k w)) := by
  ext i
  fin_cases k <;> fin_cases i <;>
    simp [capIso, capZ, flipL_apply, cycL_apply, toR3, evV]

/-- Images of pieces under isometries that act on exact vectors (copied from `FacePyr/AdmiralCaps.lean`). -/
lemma image_piece (g : R3 ≃ₗᵢ[ℝ] R3) (gz : ZV → ZV) (hg : ∀ w, g (toR3 (evV w)) = toR3 (evV (gz w)))
    {n m : ℕ} {t t' : ZV} {A : Fin n → ZV} {B : Fin n → ZP} {A' : Fin m → ZV} {B' : Fin m → ZP}
    (ht : gz t = t') (h1 : ∀ i, ∃ j, gz (A i) = A' j ∧ B i = B' j)
    (h2 : ∀ j, ∃ i, gz (A i) = A' j ∧ B i = B' j) : g '' piece t A B = piece t' A' B' := by
  have key : ∀ (a : ZV) (x : R3),
      ⟪toR3 (evV a), g.symm x - toR3 (evV t)⟫ = ⟪toR3 (evV (gz a)), x - toR3 (evV t')⟫ := by
    intro a x
    rw [← hg, ← ht, ← hg, ← g.inner_map_map, map_sub, g.apply_symm_apply]
  ext x
  have hx : x ∈ g '' piece t A B ↔ g.symm x ∈ piece t A B :=
    ⟨by rintro ⟨y, hy, rfl⟩; simpa using hy, fun h => ⟨g.symm x, h, by simp⟩⟩
  rw [hx, mem_piece_iff, mem_piece_iff]
  constructor
  · intro h j
    obtain ⟨i, hA, hB⟩ := h2 j
    have := h i
    simp only [nR, bR] at this ⊢
    rw [key, hA, hB] at this
    exact this
  · intro h i
    obtain ⟨j, hA, hB⟩ := h1 i
    have := h j
    simp only [nR, bR] at this ⊢
    rw [key, hA, hB]
    exact this

/-! ### The canon's solids in exact form, and the frames of the kit -/

def dZ : Fin 12 → ZV := ![((0, 0), (2, 0), (0, 2)), ((0, 0), (2, 0), (0, -2)), ((0, 0), (-2, 0), (0, 2)),
  ((0, 0), (-2, 0), (0, -2)), ((0, 2), (0, 0), (2, 0)), ((0, 2), (0, 0), (-2, 0)), ((0, -2), (0, 0), (2, 0)),
  ((0, -2), (0, 0), (-2, 0)), ((2, 0), (0, 2), (0, 0)), ((2, 0), (0, -2), (0, 0)), ((-2, 0), (0, 2), (0, 0)),
  ((-2, 0), (0, -2), (0, 0))]

def iZ : Fin 20 → ZV := ![((2, 0), (2, 0), (2, 0)), ((2, 0), (2, 0), (-2, 0)), ((2, 0), (-2, 0), (2, 0)),
  ((2, 0), (-2, 0), (-2, 0)), ((-2, 0), (2, 0), (2, 0)), ((-2, 0), (2, 0), (-2, 0)), ((-2, 0), (-2, 0), (2, 0)),
  ((-2, 0), (-2, 0), (-2, 0)), ((0, 0), (0, 2), (-2, 2)), ((0, 0), (0, 2), (2, -2)), ((0, 0), (0, -2), (-2, 2)),
  ((0, 0), (0, -2), (2, -2)), ((-2, 2), (0, 0), (0, 2)), ((-2, 2), (0, 0), (0, -2)), ((2, -2), (0, 0), (0, 2)),
  ((2, -2), (0, 0), (0, -2)), ((0, 2), (-2, 2), (0, 0)), ((0, 2), (2, -2), (0, 0)), ((0, -2), (-2, 2), (0, 0)),
  ((0, -2), (2, -2), (0, 0))]

def oZ : Fin 8 → ZV := ![((1, 0), (1, 0), (1, 0)), ((1, 0), (1, 0), (-1, 0)), ((1, 0), (-1, 0), (1, 0)),
  ((1, 0), (-1, 0), (-1, 0)), ((-1, 0), (1, 0), (1, 0)), ((-1, 0), (1, 0), (-1, 0)), ((-1, 0), (-1, 0), (1, 0)),
  ((-1, 0), (-1, 0), (-1, 0))]

lemma sqrt5_eq_gold : √5 = 2 * gold - 1 := by unfold gold; ring

lemma dodSet_eq : dodSet = sol (nR dZ) (bR fun _ => (4, 4)) := by
  rw [dodSet]; congr 1
  · funext i; fin_cases i <;> ext j <;> fin_cases j <;>
      simp [dodN, dZ, nR, toR3, evV, ev, sqrt5_eq_gold] <;> ring
  · funext i; fin_cases i <;> simp [dodB, bR, ev, sqrt5_eq_gold] <;> ring

lemma icoSet_eq : icoSet = sol (nR iZ) (bR fun _ => (4, 4)) := by
  rw [icoSet]; congr 1
  · funext i; fin_cases i <;> ext j <;> fin_cases j <;>
      simp [icoN, iZ, nR, toR3, evV, ev, sqrt5_eq_gold] <;> ring
  · funext i; fin_cases i <;> simp [icoB, bR, ev, sqrt5_eq_gold] <;> ring

lemma octSet_eq : octSet = sol (nR oZ) (bR fun _ => (1, 0)) := by
  rw [octSet]; congr 1
  · funext i; fin_cases i <;> ext j <;> fin_cases j <;> simp [octN, oZ, nR, toR3, evV, ev]
  · funext i; fin_cases i <;> simp [octB, bR, ev]

lemma two_eq : (2 : ℝ) = ev (2, 0) := by simp [ev]

/-- The kit's dodecahedron (twice size), turned by `x ↔ y`, doubled, is the canon's dodecahedron scaled by `φ`. -/
theorem pdod_frame : (2 : ℝ) • (swapL '' PDod.S) = gold • dodSet := by
  have him : swapL '' PDod.S = piece ((0, 0), (0, 0), (0, 0)) (fun i => swapZ (PDod.sA i)) PDod.sB :=
    image_piece swapL swapZ swapL_evV (by decide) (fun i => ⟨i, rfl, rfl⟩) (fun j => ⟨j, rfl, rfl⟩)
  have hg : gold = ev (0, 1) := by simp [ev]
  rw [him, piece_zero, dodSet_eq, two_eq, hg]
  rw [smul_sol_ev _ _ _ (by decide), smul_sol_ev _ _ _ (by decide)]
  exact sol_eq_of_planes' _ _ _ _ (by decide +kernel) (by decide +kernel)

/-- The kit's icosahedron (twice size), doubled, is the canon's icosahedron. -/
theorem pico_frame : (2 : ℝ) • PIco.S = icoSet := by
  rw [PIco.S, PIco.tr, piece_zero, icoSet_eq, two_eq]
  rw [smul_sol_ev _ _ _ (by decide)]
  exact sol_eq_of_planes' _ _ _ _ (by decide +kernel) (by decide +kernel)

/-- The kit's octahedron (twice size) is the canon's octahedron scaled by `φ²`. -/
theorem pocta_frame : POcta.S = gold ^ 2 • octSet := by
  have hg : gold ^ 2 = ev (1, 1) := by simp only [ev]; push_cast; nlinarith [gold_sq]
  rw [POcta.S, POcta.tr, piece_zero, octSet_eq, hg]
  rw [smul_sol_ev _ _ _ (by decide)]
  exact sol_eq_of_planes' _ _ _ _ (by decide +kernel) (by decide +kernel)

/-- The kit's cube (twice size) is the canon's cube of half-edge `φ`. -/
theorem pcube_frame : PCube.S = cubeSet gold := by
  have hg : gold = ev (0, 1) := by simp [ev]
  rw [PCube.S, PCube.tr, piece_zero, hg, cubeSet_ev]
  exact sol_eq_of_planes _ _ _ _ (by decide +kernel) (by decide +kernel)

/-! ### The canon's values in the kit's frames -/

lemma gold_pos' : 0 < gold := lt_trans one_pos one_lt_gold

lemma h5 : √5 * √5 = 5 := Real.mul_self_sqrt (by norm_num)

theorem dehn_PDod : dehnSet PDod.S = (gold / 2) • dehnSet dodSet := by
  have e : swapL '' PDod.S = (gold / 2) • dodSet := by
    have := congrArg (fun S => (1 / 2 : ℝ) • S) pdod_frame
    simp only [smul_smul] at this
    rw [show (1 / 2 : ℝ) * 2 = 1 by norm_num, one_smul] at this
    rw [this]; congr 1; ring
  rw [← dehnSet_limage swapL, e, dehnSet_smul_set (by have := gold_pos'; positivity)]

/-- **The dodecahedron of edge 1 of the kit: `−30 ⊗ α`.** -/
theorem dehn_dodeca : dehnSet dodeca = (-30 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) := by
  rw [dodeca, dehnSet_smul_set (by norm_num), dehn_PDod, dehnSet_dod, smul_edgeTerm, smul_edgeTerm, edgeTerm]
  congr 1
  simp only [gold]; linear_combination (-15 / 2 : ℝ) * h5

theorem dehn_PIco : dehnSet PIco.S = (1 / 2 : ℝ) • dehnSet icoSet := by
  rw [← pico_frame, dehnSet_smul_set (by norm_num), smul_smul]; norm_num

/-- **The icosahedron of edge 1 of the kit: `−30 ⊗ α − 60 ⊗ β`.** -/
theorem dehn_icosa : dehnSet icosa = (-30 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) +
    (-60 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle) := by
  rw [icosa, dehnSet_smul_set (by norm_num), dehn_PIco, dehnSet_ico_ab, smul_smul, smul_add,
    TensorProduct.smul_tmul', TensorProduct.smul_tmul']
  norm_num

theorem dehn_POcta : dehnSet POcta.S = edgeTerm (gold ^ 2 * (-12 * √2)) tetDihedral := by
  rw [pocta_frame, dehnSet_smul_set (by have := gold_pos'; positivity), dehnSet_oct, smul_edgeTerm]

/-- **The octahedron of edge `L = φ²/√2` of the kit: `−6√2 φ² ⊗ T`.** -/
theorem dehn_octaL : dehnSet octaL = edgeTerm (-6 * √2 * gold ^ 2) tetDihedral := by
  rw [octaL, dehnSet_smul_set (by norm_num), dehn_POcta, smul_edgeTerm]; congr 1; ring

theorem dehn_cube : dehnSet PCube.S = 0 := by rw [pcube_frame]; exact dehnSet_cube _ gold_pos'

/-! ### Euclid XIII.17: the dodecahedron is the cube and six roofs -/

lemma piece_closed {n : ℕ} (t : ZV) (A : Fin n → ZV) (B : Fin n → ZP) : IsClosed (piece t A B) := by
  rw [piece, ← Set.image_vadd]
  exact (Homeomorph.addLeft _).isClosedMap _ (sol_closed' _ _)

lemma disj_half {A B : Set R3} (h : Disjoint (interior A) (interior B)) :
    Disjoint (interior ((1 / 2 : ℝ) • A)) (interior ((1 / 2 : ℝ) • B)) := by
  rw [interior_smul₀ (by norm_num), interior_smul₀ (by norm_num), Set.disjoint_left]
  rintro _ ⟨a, ha, rfl⟩ ⟨b, hb, hab⟩
  have : b = a := smul_right_injective R3 (by norm_num : (1 / 2 : ℝ) ≠ 0) hab
  exact Set.disjoint_left.1 h ha (this ▸ hb)

/-- Outward unit normals of the six faces of the cube: `+x, −x, +y, −y, +z, −z`. -/
def uZ : Fin 6 → ZV := ![((1, 0), (0, 0), (0, 0)), ((-1, 0), (0, 0), (0, 0)), ((0, 0), (1, 0), (0, 0)),
  ((0, 0), (-1, 0), (0, 0)), ((0, 0), (0, 0), (1, 0)), ((0, 0), (0, 0), (-1, 0))]

/-- The shift `2φ` along each outward normal. -/
def sh : Fin 6 → ZV := ![((0, 2), (0, 0), (0, 0)), ((0, -2), (0, 0), (0, 0)), ((0, 0), (0, 2), (0, 0)),
  ((0, 0), (0, -2), (0, 0)), ((0, 0), (0, 0), (0, 2)), ((0, 0), (0, 0), (0, -2))]

/-- The data of the kit's roofs pointing in, on the faces opposite to `+x, −x, +y, −y, +z, −z`. -/
def iT : Fin 6 → ZV := ![PRoofxm.tr, PRoofxp.tr, PRoofym.tr, PRoofyp.tr, PRoofzm.tr, PRoofzp.tr]
def oA : Fin 6 → Fin 5 → ZV := ![PRoofxm.sA, PRoofxp.sA, PRoofym.sA, PRoofyp.sA, PRoofzm.sA, PRoofzp.sA]
def oB : Fin 6 → Fin 5 → ZP := ![PRoofxm.sB, PRoofxp.sB, PRoofym.sB, PRoofyp.sB, PRoofzm.sB, PRoofzp.sB]
def oP : Fin 6 → Fin 6 → ZV := ![PRoofxm.sP, PRoofxp.sP, PRoofym.sP, PRoofyp.sP, PRoofzm.sP, PRoofzp.sP]
def oL : Fin 6 → Fin 5 → List (Fin 6) := ![PRoofxm.fL, PRoofxp.fL, PRoofym.fL, PRoofyp.fL, PRoofzm.fL, PRoofzp.fL]
def oG : Fin 6 → Fin 5 → ℕ → Fin 5 := ![PRoofxm.fG, PRoofxp.fG, PRoofym.fG, PRoofyp.fG, PRoofzm.fG, PRoofzp.fG]
def oM : Fin 6 → Fin 5 → ℕ → ZP := ![PRoofxm.fM, PRoofxp.fM, PRoofym.fM, PRoofyp.fM, PRoofzm.fM, PRoofzp.fM]

theorem oFan (k : Fin 6) : ZFan (oA k) (oB k) (oP k) (oL k) (oG k) (oM k) 1 := by
  fin_cases k
  · exact PRoofxm.fan
  · exact PRoofxp.fan
  · exact PRoofym.fan
  · exact PRoofyp.fan
  · exact PRoofzm.fan
  · exact PRoofzp.fan

/-- The kit's roof pointing in, opposite to face `k`. -/
noncomputable def innerRoof (k : Fin 6) : Set R3 := piece (iT k) (oA k) (oB k)

/-- **Euclid's roof on face `k` of the cube of the dodecahedron** (twice size): the roof pointing in on the opposite
face, moved by `2φ` along the outward normal of face `k`. -/
noncomputable def outerRoof (k : Fin 6) : Set R3 := piece (zvAdd (sh k) (iT k)) (oA k) (oB k)

lemma outerRoof_eq (k : Fin 6) : outerRoof k = toR3 (evV (sh k)) +ᵥ innerRoof k := (vadd_piece _ _ _ _).symm

def roofIdx : Fin 6 → Fin 6 := ![3, 2, 5, 4, 1, 0]

/-- Every roof of the kit is the image of `PRoofzp` under a signed permutation of the coordinates. -/
lemma innerRoof_image (k : Fin 6) : capIso (roofIdx k) '' PRoofzp.S = innerRoof k := by
  fin_cases k <;> exact image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)

lemma dehn_innerRoof (k : Fin 6) : dehnSet (innerRoof k) = dehnSet PRoofzp.S := by
  rw [← innerRoof_image, dehnSet_limage]

lemma dehn_outerRoof (k : Fin 6) : dehnSet (outerRoof k) = dehnSet PRoofzp.S := by
  rw [outerRoof_eq, dehnSet_vadd, dehn_innerRoof]

lemma roofs_eq (i : Fin 6) : roofs i = innerRoof (![1, 0, 3, 2, 5, 4] i) := by
  fin_cases i <;> rfl

lemma dehn_roofs (i : Fin 6) : dehnSet (roofs i) = dehnSet PRoofzp.S := by
  rw [roofs_eq, dehn_innerRoof]

theorem isPoly_outerRoof (k : Fin 6) : IsPoly (outerRoof k) :=
  isPoly_piece (oFan k) _ (by revert k; decide +kernel) (by revert k; decide +kernel)

theorem isPoly_innerRoof (k : Fin 6) : IsPoly (innerRoof k) :=
  isPoly_piece (oFan k) _ (by revert k; decide +kernel) (by revert k; decide +kernel)

theorem isPoly_PCube : IsPoly PCube.S := isPoly_piece PCube.fan _ (by decide +kernel) (by decide +kernel)
theorem isPoly_PDod : IsPoly PDod.S := isPoly_piece PDod.fan _ (by decide +kernel) (by decide +kernel)
theorem isPoly_PY : IsPoly PY.S := isPoly_piece PY.fan _ (by decide +kernel) (by decide +kernel)
theorem isPoly_PRoofzp : IsPoly PRoofzp.S := isPoly_piece PRoofzp.fan _ (by decide +kernel) (by decide +kernel)

lemma outer_sub (k : Fin 6) : outerRoof k ⊆ PDod.S :=
  piece_subset (oFan k) _ PDod.tr (A' := PDod.sA) (B' := PDod.sB) (by revert k; decide +kernel)
    (by revert k; decide +kernel)

lemma cube_sub : PCube.S ⊆ PDod.S :=
  piece_subset PCube.fan PCube.tr PDod.tr (A' := PDod.sA) (B' := PDod.sB) (by decide +kernel) (by decide +kernel)

/-- The cube and a roof meet in the face plane. -/
lemma cube_outer_null (k : Fin 6) : volume (PCube.S ∩ outerRoof k) = 0 :=
  piece_inter_null PCube.fan (oFan k) PCube.tr _ (uZ k) (0, 1) (by revert k; decide +kernel)
    (by revert k; decide +kernel) (by revert k; decide +kernel) (by revert k; decide +kernel)
    (by revert k; decide +kernel)

/-- Two roofs meet in a plane through the centre (`(u_l − u_k) · x = 0`). -/
lemma outer_outer_null (k l : Fin 6) (h : k ≠ l) : volume (outerRoof k ∩ outerRoof l) = 0 := by
  have H1 : ∀ k l : Fin 6, k ≠ l → zvNZ (zvSub (uZ l) (uZ k)) = true := by decide +kernel
  have H2 : ∀ k l : Fin 6, k ≠ l → ∀ i, zpPos (zpSub (![((0 : ℤ), (0 : ℤ))] i)
      (zvDot (![zvSub (uZ l) (uZ k)] i) (zvSub (zvAdd (sh k) (iT k)) z0))) = true := by decide +kernel
  have H3 : ∀ k l : Fin 6, k ≠ l → ∀ j, ∀ m < (oL k j).length, ∀ i,
      zpNonneg (zpSub (zpSub (![((0 : ℤ), (0 : ℤ))] i) (zvDot (![zvSub (uZ l) (uZ k)] i)
        (zvSub (zvAdd (sh k) (iT k)) z0))) (zvDot (![zvSub (uZ l) (uZ k)] i) (zfc (oP k) (oL k) j m))) = true := by
    decide +kernel
  have H4 : ∀ k l : Fin 6, k ≠ l → ∀ i, zpPos (zpSub (![zpNeg ((0 : ℤ), (0 : ℤ))] i)
      (zvDot (![zvNeg (zvSub (uZ l) (uZ k))] i) (zvSub (zvAdd (sh l) (iT l)) z0))) = true := by decide +kernel
  have H5 : ∀ k l : Fin 6, k ≠ l → ∀ j, ∀ m < (oL l j).length, ∀ i,
      zpNonneg (zpSub (zpSub (![zpNeg ((0 : ℤ), (0 : ℤ))] i) (zvDot (![zvNeg (zvSub (uZ l) (uZ k))] i)
        (zvSub (zvAdd (sh l) (iT l)) z0))) (zvDot (![zvNeg (zvSub (uZ l) (uZ k))] i) (zfc (oP l) (oL l) j m))) =
        true := by
    decide +kernel
  exact piece_inter_null (oFan k) (oFan l) (zvAdd (sh k) (iT k)) (zvAdd (sh l) (iT l)) (zvSub (uZ l) (uZ k)) (0, 0)
    (H1 k l h) (H2 k l h) (H3 k l h) (H4 k l h) (H5 k l h)

/-- The seven pieces of Euclid's dodecahedron: the cube (`none`) and the six roofs. -/
noncomputable def eParts : Option (Fin 6) → Set R3
  | none => PCube.S
  | some k => outerRoof k

lemma eParts_null (o o' : Option (Fin 6)) (h : o ≠ o') : volume (eParts o ∩ eParts o') = 0 := by
  rcases o with _ | k <;> rcases o' with _ | l
  · exact absurd rfl h
  · exact cube_outer_null l
  · rw [Set.inter_comm]; exact cube_outer_null k
  · exact outer_outer_null k l (fun e => h (by rw [e]))

lemma vol_outer (k : Fin 6) : volume (outerRoof k) = ENNReal.ofReal (ev (8, 12) / 6) := by
  rw [outerRoof, volume_piece]
  fin_cases k
  · have := PRoofxm.volume_S; rwa [PRoofxm.S, volume_piece] at this
  · have := PRoofxp.volume_S; rwa [PRoofxp.S, volume_piece] at this
  · have := PRoofym.volume_S; rwa [PRoofym.S, volume_piece] at this
  · have := PRoofyp.volume_S; rwa [PRoofyp.S, volume_piece] at this
  · have := PRoofzm.volume_S; rwa [PRoofzm.S, volume_piece] at this
  · have := PRoofzp.volume_S; rwa [PRoofzp.S, volume_piece] at this

lemma eParts_meas (o : Option (Fin 6)) : NullMeasurableSet (eParts o) volume := by
  rcases o with _ | k
  · exact meas_S _ _ _
  · exact meas_S _ _ _

lemma eParts_closed (o : Option (Fin 6)) : IsClosed (eParts o) := by
  rcases o with _ | k
  · exact piece_closed _ _ _
  · exact piece_closed _ _ _

/-- **Euclid XIII.17, exactly**: the dodecahedron (twice size) is the union of the cube and the six roofs, with pairwise
disjoint interiors. -/
theorem euclid_dissection : PDod.S = ⋃ o, eParts o ∧
    Pairwise fun o o' => Disjoint (interior (eParts o)) (interior (eParts o')) := by
  have hpw : Pairwise (Function.onFun (AEDisjoint volume) eParts) := fun o o' h => eParts_null o o' h
  have hsub : (⋃ o, eParts o) ⊆ PDod.S := by
    refine Set.iUnion_subset fun o => ?_
    rcases o with _ | k
    · exact cube_sub
    · exact outer_sub k
  have hu : volume (⋃ o, eParts o) = ENNReal.ofReal (ev (96, 168) / 6) := by
    rw [measure_iUnion₀ hpw eParts_meas, tsum_fintype, Fintype.sum_option]
    simp only [eParts, vol_outer, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    rw [PCube.volume_S, show ((6 : ℕ) : ENNReal) = ENNReal.ofReal 6 by simp, ← ENNReal.ofReal_mul (by norm_num),
      ← ENNReal.ofReal_add (div_nonneg (ev_nonneg (by decide)) (by norm_num))
        (mul_nonneg (by norm_num) (div_nonneg (ev_nonneg (by decide)) (by norm_num)))]
    congr 1; rw [ev_eq, ev_eq, ev_eq]; push_cast; ring
  have hnull : volume (PDod.S \ ⋃ o, eParts o) = 0 := by
    rw [measure_sdiff hsub (NullMeasurableSet.iUnion eParts_meas) (by rw [hu]; exact ENNReal.ofReal_ne_top), hu,
      PDod.volume_S, tsub_self]
  refine ⟨subset_antisymm ?_ hsub, fun o o' h => disjoint_interior_of_null volume (eParts_null o o' h)⟩
  exact subset_of_measure_diff volume (piece_convex _ _ _)
    (interior_piece0_nonempty PDod.sA PDod.sB (by decide)) (isClosed_iUnion_of_finite eParts_closed) hnull

/-- The dodecahedron's invariant is six times the roof's (the cube's is zero). -/
theorem dehn_PDod_roofs : dehnSet PDod.S = (6 : ℝ) • dehnSet PRoofzp.S := by
  obtain ⟨hU, hd⟩ := euclid_dissection
  have hp : ∀ o, IsPoly (eParts o) := fun o => by
    rcases o with _ | k
    · exact isPoly_PCube
    · exact isPoly_outerRoof k
  rw [dehnSet_dissection isPoly_PDod hp hU.symm hd, Fintype.sum_option]
  simp only [eParts, dehn_cube, dehn_outerRoof, Finset.sum_const, Finset.card_univ, Fintype.card_fin, zero_add]
  rw [← Nat.cast_smul_eq_nsmul ℝ]; norm_num

/-- **Euclid's roof (on the cube of edge `φ`, dodecahedron of edge 1) has Dehn invariant `−5 ⊗ α`.** -/
theorem dehn_roof : dehnSet roof = (-5 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) := by
  have h := dehn_dodeca
  rw [dodeca, dehnSet_smul_set (by norm_num), dehn_PDod_roofs, smul_smul] at h
  rw [roof, dehnSet_smul_set (by norm_num)]
  calc (1 / 2 : ℝ) • dehnSet PRoofzp.S = (1 / 6 : ℝ) • ((1 / 2 * 6 : ℝ) • dehnSet PRoofzp.S) := by
        rw [smul_smul]; norm_num
    _ = (1 / 6 : ℝ) • ((-30 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle)) := by rw [h]
    _ = _ := by rw [TensorProduct.smul_tmul', smul_eq_mul]; norm_num

/-! ### `Y`: the cube and one roof -/

lemma cube_subY : PCube.S ⊆ PY.S :=
  piece_subset PCube.fan PCube.tr PY.tr (A' := PY.sA) (B' := PY.sB) (by decide +kernel) (by decide +kernel)

lemma outer_subY : outerRoof 4 ⊆ PY.S :=
  piece_subset (oFan 4) _ PY.tr (A' := PY.sA) (B' := PY.sB) (by decide +kernel) (by decide +kernel)

/-- **`Y` is the cube of edge `φ` and one of Euclid's roofs** (twice size), with disjoint interiors. -/
theorem Y_dissection : PY.S = PCube.S ∪ outerRoof 4 ∧ Disjoint (interior PCube.S) (interior (outerRoof 4)) := by
  have hsub : PCube.S ∪ outerRoof 4 ⊆ PY.S := Set.union_subset cube_subY outer_subY
  have hu : volume (PCube.S ∪ outerRoof 4) = ENNReal.ofReal (ev (56, 108) / 6) := by
    rw [measure_union₀ (show NullMeasurableSet (outerRoof 4) volume from meas_S _ _ _) (cube_outer_null 4),
      PCube.volume_S, vol_outer,
      ← ENNReal.ofReal_add (div_nonneg (ev_nonneg (by decide)) (by norm_num))
        (div_nonneg (ev_nonneg (by decide)) (by norm_num))]
    congr 1; rw [ev_eq, ev_eq, ev_eq]; push_cast; ring
  have hnull : volume (PY.S \ (PCube.S ∪ outerRoof 4)) = 0 := by
    rw [measure_sdiff hsub ((meas_S _ _ _).union (meas_S _ _ _)) (by rw [hu]; exact ENNReal.ofReal_ne_top), hu,
      PY.volume_S, tsub_self]
  refine ⟨subset_antisymm ?_ hsub, disjoint_interior_of_null volume (cube_outer_null 4)⟩
  exact subset_of_measure_diff volume (piece_convex _ _ _) (interior_piece0_nonempty PY.sA PY.sB (by decide))
    ((piece_closed _ _ _).union (piece_closed _ _ _)) hnull

/-- **`Y` (the cube of edge `φ` and one roof; convex) has Dehn invariant `−5 ⊗ α`.** -/
theorem dehn_Y : dehnSet pieceY = (-5 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) := by
  obtain ⟨hU, hd⟩ := Y_dissection
  have h2 : dehnSet PY.S = dehnSet PCube.S + dehnSet (outerRoof 4) := by
    have := dehnSet_dissection (p := ![PCube.S, outerRoof 4]) isPoly_PY
      (fun i => by fin_cases i; exacts [isPoly_PCube, isPoly_outerRoof 4])
      (by rw [hU]; ext x; simp [Fin.exists_fin_two])
      (fun i j hij => by
        fin_cases i <;> fin_cases j
        · exact absurd rfl hij
        · exact hd
        · exact hd.symm
        · exact absurd rfl hij)
    rw [this, Fin.sum_univ_two]; rfl
  rw [pieceY, dehnSet_smul_set (by norm_num), h2, dehn_cube, zero_add, dehn_outerRoof, ← dehnSet_smul_set
    (by norm_num : (0 : ℝ) < 1 / 2), ← roof, dehn_roof]

/-! ### `X` and the Dogstar `S`: the cube less roofs pointing in -/

theorem isPoly_cubeφ : IsPoly cubeφ := isPoly_smul isPoly_PCube (by norm_num)
theorem isPoly_roof : IsPoly roof := isPoly_smul isPoly_PRoofzp (by norm_num)

theorem dehn_cubeφ : dehnSet cubeφ = 0 := by
  rw [cubeφ, dehnSet_smul_set (by norm_num), dehn_cube, smul_zero]

/-- **`X` (the cube of edge `φ` less one roof pointing in; not convex): for every dissection of it into convex
polytopes, the pieces' invariants add up to `5 ⊗ α`.** A dissection of `X` here: convex polytopes that, with the roof
`roof` (which lies in the cube, `Mix057.roofzp_sub`), fill the cube `cubeφ`, all with pairwise disjoint interiors. -/
theorem dehn_X {κ : Type} [Fintype κ] (x : κ → Set R3) (hx : ∀ k, IsPoly (x k))
    (hU : (⋃ k, x k) ∪ roof = cubeφ) (hd : Pairwise fun k l => Disjoint (interior (x k)) (interior (x l)))
    (hr : ∀ k, Disjoint (interior (x k)) (interior roof)) :
    ∑ k, dehnSet (x k) = (5 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) := by
  let p : Option κ → Set R3 := fun o => o.elim roof x
  have hD := dehnSet_dissection (p := p) isPoly_cubeφ
    (fun o => by rcases o with _ | k; exacts [isPoly_roof, hx k])
    (by rw [Set.iUnion_option, ← hU, Set.union_comm]; rfl)
    (fun o o' h => by
      rcases o with _ | k <;> rcases o' with _ | l
      · exact absurd rfl h
      · exact (hr l).symm
      · exact hr k
      · exact hd (fun e => h (by rw [e])))
  rw [Fintype.sum_option, dehn_cubeφ] at hD
  have : ∑ k, dehnSet (x k) = -dehnSet roof := by
    have h' : dehnSet roof + ∑ k, dehnSet (x k) = 0 := hD.symm
    exact eq_neg_of_add_eq_zero_right h'
  rw [this, dehn_roof, ← TensorProduct.neg_tmul]; norm_num

/-- **The Dogstar `S` (the cube of edge `φ` less its six roofs pointing in; not convex): for every dissection of it into
convex polytopes, the pieces' invariants add up to `30 ⊗ α`.** A dissection: convex polytopes that, with the six roofs
(which lie in the cube and meet pairwise in null sets, `Mix057.roofs_sub`, `Mix057.roofs_pairwise`), fill the cube. -/
theorem dehn_dogstar {κ : Type} [Fintype κ] (s : κ → Set R3) (hs : ∀ k, IsPoly (s k))
    (hU : (⋃ k, s k) ∪ (⋃ i, (1 / 2 : ℝ) • roofs i) = cubeφ)
    (hd : Pairwise fun k l => Disjoint (interior (s k)) (interior (s l)))
    (hr : ∀ k i, Disjoint (interior (s k)) (interior ((1 / 2 : ℝ) • roofs i))) :
    ∑ k, dehnSet (s k) = (30 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) := by
  have hroof : ∀ i, dehnSet ((1 / 2 : ℝ) • roofs i) = dehnSet roof := fun i => by
    rw [dehnSet_smul_set (by norm_num), dehn_roofs, roof, dehnSet_smul_set (by norm_num)]
  have hpr : ∀ i, IsPoly ((1 / 2 : ℝ) • roofs i) := fun i => by
    rw [roofs_eq]; exact isPoly_smul (isPoly_innerRoof _) (by norm_num)
  have hrr : Pairwise fun i j => Disjoint (interior ((1 / 2 : ℝ) • roofs i)) (interior ((1 / 2 : ℝ) • roofs j)) :=
    fun i j h => disj_half (disjoint_interior_of_null volume (roofs_pairwise h))
  let p : κ ⊕ Fin 6 → Set R3 := fun o => Sum.elim s (fun i => (1 / 2 : ℝ) • roofs i) o
  have hD := dehnSet_dissection (p := p) isPoly_cubeφ
    (fun o => by rcases o with k | i; exacts [hs k, hpr i])
    (by rw [Set.iUnion_sum]; exact hU)
    (fun o o' h => by
      rcases o with k | i <;> rcases o' with l | j
      · exact hd (fun e => h (by rw [e]))
      · exact hr k j
      · exact (hr l i).symm
      · exact hrr (fun e => h (by rw [e])))
  rw [Fintype.sum_sum_type, dehn_cubeφ] at hD
  simp only [p, Sum.elim_inl, Sum.elim_inr, hroof, Finset.sum_const, Finset.card_univ, Fintype.card_fin] at hD
  have : ∑ k, dehnSet (s k) = -((6 : ℕ) • dehnSet roof) := eq_neg_of_add_eq_zero_left hD.symm
  rw [this, ← Nat.cast_smul_eq_nsmul ℝ, dehn_roof, TensorProduct.smul_tmul', ← TensorProduct.neg_tmul, smul_eq_mul]
  norm_num

/-! ### The Admiral Cap (Table 2 of #44: the octahedron of edge `L` is the icosahedron and six Admiral Caps) -/

lemma parts_closed (i : Fin 13) : IsClosed (parts i) := by
  fin_cases i <;> exact piece_closed _ _ _

lemma octa_union : POcta.S = ⋃ i, parts i := by
  obtain ⟨hsub, -, hnull⟩ := octa_decomp
  exact subset_antisymm (subset_of_measure_diff volume (piece_convex _ _ _)
    (interior_piece0_nonempty POcta.sA POcta.sB (by decide)) (isClosed_iUnion_of_finite parts_closed) hnull) hsub

theorem isPoly_POcta : IsPoly POcta.S := isPoly_piece POcta.fan _ (by decide +kernel) (by decide +kernel)

theorem isPoly_parts (i : Fin 13) : IsPoly (parts i) := by
  fin_cases i
  · exact isPoly_piece PIco.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT0.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT1.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT2.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT3.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT4.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT5.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT6.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT7.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT8.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT9.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT10.fan _ (by decide +kernel) (by decide +kernel)
  · exact isPoly_piece PCapT11.fan _ (by decide +kernel) (by decide +kernel)

lemma pair_of_images (g : R3 ≃ₗᵢ[ℝ] R3) {X0 X1 Y0 Y1 : Set R3}
    (h : (g '' X0 = Y0 ∧ g '' X1 = Y1) ∨ (g '' X0 = Y1 ∧ g '' X1 = Y0)) :
    dehnSet Y0 + dehnSet Y1 = dehnSet X0 + dehnSet X1 := by
  rcases h with ⟨h0, h1⟩ | ⟨h0, h1⟩
  · rw [← h0, ← h1, dehnSet_limage, dehnSet_limage]
  · rw [← h0, ← h1, dehnSet_limage, dehnSet_limage, add_comm]

/-- The two tetrahedra of each Admiral Cap are the images of those of the first under `capIso k`. -/
lemma capPair1 : dehnSet PCapT2.S + dehnSet PCapT3.S = dehnSet PCapT0.S + dehnSet PCapT1.S :=
  pair_of_images (capIso 1) (by
    first
    | exact Or.inl ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩
    | exact Or.inr ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩)
lemma capPair2 : dehnSet PCapT4.S + dehnSet PCapT5.S = dehnSet PCapT0.S + dehnSet PCapT1.S :=
  pair_of_images (capIso 2) (by
    first
    | exact Or.inl ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩
    | exact Or.inr ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩)
lemma capPair3 : dehnSet PCapT6.S + dehnSet PCapT7.S = dehnSet PCapT0.S + dehnSet PCapT1.S :=
  pair_of_images (capIso 3) (by
    first
    | exact Or.inl ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩
    | exact Or.inr ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩)
lemma capPair4 : dehnSet PCapT8.S + dehnSet PCapT9.S = dehnSet PCapT0.S + dehnSet PCapT1.S :=
  pair_of_images (capIso 4) (by
    first
    | exact Or.inl ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩
    | exact Or.inr ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩)
lemma capPair5 : dehnSet PCapT10.S + dehnSet PCapT11.S = dehnSet PCapT0.S + dehnSet PCapT1.S :=
  pair_of_images (capIso 5) (by
    first
    | exact Or.inl ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩
    | exact Or.inr ⟨image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel),
        image_piece _ _ (capIso_evV _) (by decide) (by decide +kernel) (by decide +kernel)⟩)

/-- **The octahedron of edge `L` (twice size): its invariant is the icosahedron's and six Admiral Caps'.** -/
theorem dehn_POcta_caps : dehnSet POcta.S = dehnSet PIco.S + (6 : ℝ) • (dehnSet PCapT0.S + dehnSet PCapT1.S) := by
  have hd : Pairwise fun i j => Disjoint (interior (parts i)) (interior (parts j)) :=
    fun i j h => disjoint_interior_of_null volume (parts_pairwise h)
  rw [dehnSet_dissection isPoly_POcta isPoly_parts octa_union.symm hd]
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero, parts, Matrix.cons_val_zero, Matrix.cons_val_succ]
  rw [show (6 : ℝ) • (dehnSet PCapT0.S + dehnSet PCapT1.S) = (dehnSet PCapT0.S + dehnSet PCapT1.S) +
      (dehnSet PCapT2.S + dehnSet PCapT3.S) + (dehnSet PCapT4.S + dehnSet PCapT5.S) +
      (dehnSet PCapT6.S + dehnSet PCapT7.S) + (dehnSet PCapT8.S + dehnSet PCapT9.S) +
      (dehnSet PCapT10.S + dehnSet PCapT11.S) by
    rw [capPair1, capPair2, capPair3, capPair4, capPair5, show (6 : ℝ) = ((6 : ℕ) : ℝ) by norm_num,
      Nat.cast_smul_eq_nsmul]
    abel]
  abel

/-- The two halves of `Mix057.cap` (the Admiral Cap at `#47` scale): tetrahedra. -/
noncomputable def capHalf (h : Fin 2) : Set R3 := (1 / 2 : ℝ) • ![PCapT0.S, PCapT1.S] h

/-- The Admiral Cap is the union of its two tetrahedra, with disjoint interiors (it is not convex,
`Mix057.cap_not_convex`). -/
theorem cap_halves : cap = capHalf 0 ∪ capHalf 1 ∧ Disjoint (interior (capHalf 0)) (interior (capHalf 1)) :=
  ⟨by rw [cap, Set.smul_set_union]; rfl, disj_half (disjoint_interior_of_null volume sep_CapT0_CapT1)⟩

lemma sqrt2_gold_sq : √2 * gold ^ 2 = (3 * √2 + √10) / 2 := by
  have e : √10 = √2 * √5 := by rw [← Real.sqrt_mul (by norm_num)]; norm_num
  rw [e]; simp only [gold]; linear_combination (√2 / 4) * h5

/-- **The Admiral Cap (#47 scale: the cap of the icosahedron of edge 1 in the octahedron of edge `φ²/√2`) has Dehn
invariant `−√2 φ² ⊗ T + 5 ⊗ α + 10 ⊗ β`** (`√2 φ² = (3√2 + √10)/2`), as the sum over its two tetrahedra. -/
theorem dehn_admiralCap : dehnSet (capHalf 0) + dehnSet (capHalf 1) =
    (-(√2 * gold ^ 2)) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle) +
      (5 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) +
      (10 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle) := by
  have hc : dehnSet (capHalf 0) + dehnSet (capHalf 1) = (1 / 12 : ℝ) • (dehnSet POcta.S - dehnSet PIco.S) := by
    rw [dehn_POcta_caps, add_sub_cancel_left, smul_smul, capHalf, capHalf, dehnSet_smul_set (by norm_num),
      dehnSet_smul_set (by norm_num), ← smul_add]
    norm_num
  rw [hc, dehn_POcta, dehn_PIco, dehnSet_ico_ab, edgeTerm]
  set uT : DehnSpace := (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle)
  set uA : DehnSpace := (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle)
  set uB : DehnSpace := (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle)
  have hT : ∀ L : ℝ, L ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle) = L • uT := fun L => by
    rw [TensorProduct.smul_tmul', smul_eq_mul, mul_one]
  have hA : ∀ L : ℝ, L ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) = L • uA := fun L => by
    rw [TensorProduct.smul_tmul', smul_eq_mul, mul_one]
  have hB : ∀ L : ℝ, L ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle) = L • uB := fun L => by
    rw [TensorProduct.smul_tmul', smul_eq_mul, mul_one]
  rw [hT, hT, hA, hA, hB, hB]
  module

end DehnTable.Kit47
