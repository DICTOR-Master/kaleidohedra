/-
# The gluing of the cones, proved: the cells of whole shell n and of the filled build as point sets in space

Heptahedra counts paper, Theorems 4(a), (c), (d), the last clause of 4(b), and Theorem 5, for the tetrahedron, cube,
octahedron, icosahedron and dodecahedron builds and every n. 1 January 2027. With Claude (Anthropic).

`Cells` counts the cells in the frame of one cone and combines the cone, wall and ray numbers by `glue`, under the
hypothesis (shown by hand in the paper) that the cells in space are those of the cones, two cones sharing exactly the
cells of their common wall. Here that hypothesis is a theorem and is no longer used.

A cell in space is a subset of ℝ³: the convex hull of its corners t₁T₁ + t₂T₂ + t₃T₃ (`poly`; three times the size of the
paper's, 3X = t₁T₁ + t₂T₂ + t₃T₃), T one of the centre tetrahedra of the solid, with its exact corners over ℤ[φ] (the lists
`tetrahedron.body`, ..., of the angle entry). `spaceCells B C` is the finite set of all these hulls: a cell shared by
pieces of one cone or of several cones counts once.

* `spaceCells_card`: number of distinct cells in space = `glue` of the counts in one cone, on one wall, on one ray, less the
  cells at O alone. Proof: `ConeFan` shows that a point of two cones has the same coordinates on the common rays and zero
  on the others; cells have their corners in convex position (`cvx`), so equal hulls have equal corners; the cells are
  then counted by the set of rays they use, over the complex of rays, walls and cones.
* `build_*`: the exact certificates for the five solids.
* `space_shell_*`, `space_filled_*`: Theorems 4 and 5 in space, N = 2k.
-/
import HeptaCounts.ConeFan
open Finset HeptaAngles

namespace HeptaCells

/-! ### The cells in space -/

open Classical in
/-- the distinct cells in space: the convex hulls of the cells C of one cone, in the cones of all body pieces -/
noncomputable def spaceCells (B : List Tet) (C : Finset (Finset P3)) : Finset (Set R3) :=
  (B.toFinset ×ˢ C).image (fun x => poly x.1 x.2)

/-- the formal point: for each ray its coordinate -/
def Phi (T : Tet) (p : P3) : ZV → ℕ := fun V => ∑ i, if g3 T i = V then g3 p i else 0

theorem g3_toR (p : P3) (i : Fin 3) : g3 (toR p) i = ((g3 p i : ℕ) : ℝ) := by fin_cases i <;> simp [toR, g3]
theorem toR_nonneg (p : P3) (i : Fin 3) : 0 ≤ g3 (toR p) i := by rw [g3_toR]; positivity

theorem Phi_self {T : Tet} (hT : ∀ i j, g3 T i = g3 T j → i = j) (p : P3) (i : Fin 3) : Phi T p (g3 T i) = g3 p i := by
  unfold Phi
  rw [Finset.sum_eq_single i]
  · simp
  · intro j _ hj; rw [ite_eq_right (fun h => hj (hT _ _ h))]
  · simp

theorem L_Phi (T : Tet) (p : P3) (U : Finset ZV) (hU : vset T ⊆ U) :
    L T (toR p) = ∑ V ∈ U, (Phi T p V : ℝ) • evV V := by
  rw [L_apply]
  simp only [Phi, Nat.cast_sum, Finset.sum_smul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Finset.sum_eq_single (g3 T i)]
  · simp [g3_toR]
  · intro V _ hV; rw [ite_eq_right (fun h => hV h.symm)]; simp
  · intro h; exact absurd (hU (mem_image_of_mem _ (mem_univ i))) h

theorem Phi_eq_of_act {T T' : Tet} {π : Equiv.Perm (Fin 3)} {p : P3} (h : ∀ j, g3 p j ≠ 0 → g3 T (π j) = g3 T' j) :
    Phi T (act π p) = Phi T' p := by
  funext V
  unfold Phi
  rw [← Equiv.sum_comp π]
  refine Finset.sum_congr rfl (fun j _ => ?_)
  rw [g3_act, Equiv.symm_apply_apply]
  by_cases hj : g3 p j = 0
  · simp [hj]
  · rw [h j hj]

theorem toR_act (π : Equiv.Perm (Fin 3)) (p : P3) : toR (act π p) = act π (toR p) :=
  g3_ext (fun i => by rw [g3_toR, g3_act, g3_act, g3_toR])

theorem L_eq_iff_Phi {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {T T' : Tet} (hT : T ∈ B)
    (hT' : T' ∈ B) (p p' : P3) : L T (toR p) = L T' (toR p') ↔ Phi T p = Phi T' p' := by
  constructor
  · intro h
    obtain ⟨π, hπ⟩ := match_perm (T := T) (T' := T') (hB.2 T' hT').2.1
    have h1 := fan_match hB hT hT' hπ (toR_nonneg p) (toR_nonneg p') h
    rw [← toR_act] at h1
    rw [toR_inj h1]
    exact Phi_eq_of_act (fun j hj => hπ j (fan_supp hB hT hT' (toR_nonneg p) (toR_nonneg p') h j (by
      rw [g3_toR]; exact_mod_cast hj)))
  · intro h
    rw [L_Phi T p (vset T ∪ vset T') subset_union_left, L_Phi T' p' (vset T ∪ vset T') subset_union_right, h]

/-! ### Corners in convex position: a cell is determined by its hull -/

def Hs : List (ℤ × ℤ × ℤ) :=
  [-2, -1, 0, 1, 2].flatMap (fun a => [-2, -1, 0, 1, 2].flatMap (fun b => [-2, -1, 0, 1, 2].map (fun c => (a, b, c))))
/-- every corner of the set is the only point of the set on some plane that has the rest on one side -/
def cvx (c : Finset P3) : Prop := ∀ p ∈ c, ∃ h ∈ Hs, ∀ q ∈ c, q ≠ p → dz h q < dz h p
instance (c : Finset P3) : Decidable (cvx c) := by unfold cvx; infer_instance

theorem dz_add (h : ℤ × ℤ × ℤ) (a b : P3) : dz h (add3 a b) = dz h a + dz h b := by
  simp only [dz, add3]; push_cast; ring

theorem cvx_tr (b : P3) {c : Finset P3} (hc : cvx c) : cvx (tr b c) := by
  intro p hp
  obtain ⟨p0, hp0, rfl⟩ := mem_image.mp hp
  obtain ⟨h, hh, H⟩ := hc p0 hp0
  refine ⟨h, hh, fun q hq hne => ?_⟩
  obtain ⟨q0, hq0, rfl⟩ := mem_image.mp hq
  have := H q0 hq0 (fun e => hne (by rw [e]))
  rw [dz_add, dz_add]; omega

theorem subset_of_hull {s s' : Set R3}
    (hs : ∀ p ∈ s, ∃ h : R3 →ₗ[ℝ] ℝ, ∀ q ∈ s, q ≠ p → h q < h p) (e : convexHull ℝ s = convexHull ℝ s') : s ⊆ s' := by
  intro p hp
  obtain ⟨h, H⟩ := hs p hp
  by_contra hp'
  have hle : ∀ q ∈ s, h q ≤ h p := fun q hq => by
    by_cases hqp : q = p
    · rw [hqp]
    · exact (H q hq hqp).le
  have h1 : ∀ y ∈ convexHull ℝ s, y ≠ p → h y < h p := by
    intro y hy hne
    have hl : h y ≤ h p := convexHull_min (t := {y | h y ≤ h p}) hle (convex_halfSpace_le h.isLinear _) hy
    refine lt_of_le_of_ne hl (fun he => hne ?_)
    have h2 := face_lemma h hle hy he
    have h3 : {q ∈ s | h q = h p} ⊆ {p} := by
      rintro q ⟨hq, hq'⟩
      by_contra hqp
      exact (H q hq hqp).ne hq'
    have := convexHull_mono h3 h2
    simpa using this
  have h2 : s' ⊆ {y | h y < h p} := fun y hy => h1 y (e ▸ subset_convexHull ℝ _ hy) (fun he => hp' (he ▸ hy))
  have h3 := convexHull_min h2 (convex_halfSpace_lt h.isLinear _) (e ▸ subset_convexHull ℝ _ hp)
  exact absurd (show h p < h p from h3) (lt_irrefl _)

theorem cvx_space {T : Tet} (hT : det T ≠ (0, 0)) {c : Finset P3} (hc : cvx c) :
    ∀ p ∈ (fun p : P3 => L T (toR p)) '' (c : Set P3), ∃ h : R3 →ₗ[ℝ] ℝ,
      ∀ q ∈ (fun p : P3 => L T (toR p)) '' (c : Set P3), q ≠ p → h q < h p := by
  rintro _ ⟨p, hp, rfl⟩
  obtain ⟨h, -, H⟩ := hc p hp
  let e := LinearEquiv.ofInjectiveEndo (L T) (L_inj hT)
  have he : ∀ x, e.symm (L T x) = x := fun x => e.symm_apply_apply x
  refine ⟨(dr h).comp e.symm.toLinearMap, ?_⟩
  rintro _ ⟨q, hq, rfl⟩ hne
  simp only [LinearMap.comp_apply, LinearEquiv.coe_coe, he, dr_toR]
  exact_mod_cast H q hq (fun h' => hne (by rw [h']))

open scoped Classical in
/-- the formal cell: the set of its formal points -/
noncomputable def PhiS (T : Tet) (c : Finset P3) : Finset (ZV → ℕ) := c.image (Phi T)

theorem poly_L (T : Tet) (c : Finset P3) : poly T c = convexHull ℝ ((fun p : P3 => L T (toR p)) '' (c : Set P3)) := by
  simp only [poly, evV_lin]

theorem poly_eq_iff {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {T T' : Tet} (hT : T ∈ B)
    (hT' : T' ∈ B) {c c' : Finset P3} (hc : cvx c) (hc' : cvx c') : poly T c = poly T' c' ↔ PhiS T c = PhiS T' c' := by
  classical
  constructor
  · intro h
    rw [poly_L, poly_L] at h
    have h1 := subset_of_hull (cvx_space (hB.2 T hT).1 hc) h
    have h2 := subset_of_hull (cvx_space (hB.2 T' hT').1 hc') h.symm
    ext x
    simp only [PhiS, mem_image]
    constructor
    · rintro ⟨p, hp, rfl⟩
      obtain ⟨p', hp', he⟩ := h1 ⟨p, hp, rfl⟩
      exact ⟨p', hp', ((L_eq_iff_Phi hB hT' hT p' p).mp he)⟩
    · rintro ⟨p, hp, rfl⟩
      obtain ⟨p', hp', he⟩ := h2 ⟨p, hp, rfl⟩
      exact ⟨p', hp', ((L_eq_iff_Phi hB hT hT' p' p).mp he)⟩
  · intro h
    rw [poly_L, poly_L]
    congr 1
    ext x
    simp only [Set.mem_image, mem_coe]
    constructor
    · rintro ⟨p, hp, rfl⟩
      have : Phi T p ∈ PhiS T' c' := h ▸ mem_image_of_mem _ hp
      obtain ⟨p', hp', he⟩ := mem_image.mp this
      exact ⟨p', hp', (L_eq_iff_Phi hB hT' hT p' p).mpr he⟩
    · rintro ⟨p, hp, rfl⟩
      have : Phi T' p ∈ PhiS T c := h ▸ mem_image_of_mem _ hp
      obtain ⟨p', hp', he⟩ := mem_image.mp this
      exact ⟨p', hp', (L_eq_iff_Phi hB hT hT' p' p).mpr he⟩

/-! ### The count -/

theorem card_image_eq {α β γ : Type*} [DecidableEq β] [DecidableEq γ] (s : Finset α) (f : α → β) (g : α → γ)
    (h : ∀ x ∈ s, ∀ y ∈ s, f x = f y ↔ g x = g y) : (s.image f).card = (s.image g).card := by
  classical
  refine Finset.card_bij' (i := fun b hb => g (mem_image.mp hb).choose) (j := fun c hc => f (mem_image.mp hc).choose)
    ?_ ?_ ?_ ?_
  · intro b hb; exact mem_image_of_mem _ (mem_image.mp hb).choose_spec.1
  · intro b hb; exact mem_image_of_mem _ (mem_image.mp hb).choose_spec.1
  · intro b hb
    have h1 := (mem_image.mp hb).choose_spec
    have h2 := (mem_image.mp (mem_image_of_mem g h1.1)).choose_spec
    exact ((h _ h2.1 _ h1.1).mpr h2.2).trans h1.2
  · intro b hb
    have h1 := (mem_image.mp hb).choose_spec
    have h2 := (mem_image.mp (mem_image_of_mem f h1.1)).choose_spec
    exact ((h _ h2.1 _ h1.1).mp h2.2).trans h1.2

/-- the coordinates that occur in a cell -/
def sI (c : Finset P3) : Finset (Fin 3) := univ.filter (fun i => ∃ p ∈ c, g3 p i ≠ 0)
/-- the rays that occur in a formal cell -/
noncomputable def carr (U : Finset ZV) (x : Finset (ZV → ℕ)) : Finset ZV := by
  classical exact U.filter (fun V => ∃ φ ∈ x, φ V ≠ 0)

theorem carr_PhiS {T : Tet} (hT : ∀ i j, g3 T i = g3 T j → i = j) {U : Finset ZV} (hU : vset T ⊆ U) (c : Finset P3) :
    carr U (PhiS T c) = (sI c).image (g3 T) := by
  classical
  ext V
  simp only [carr, PhiS, mem_filter, mem_image, exists_exists_and_eq_and, sI, mem_univ, true_and]
  constructor
  · rintro ⟨-, p, hp, hne⟩
    obtain ⟨i, -, hi⟩ := Finset.exists_ne_zero_of_sum_ne_zero hne
    have hV : g3 T i = V := by by_contra h; exact hi (by simp [h])
    rw [ite_eq_left hV] at hi
    exact ⟨i, ⟨p, hp, hi⟩, hV⟩
  · rintro ⟨i, ⟨p, hp, hi⟩, rfl⟩
    exact ⟨hU (mem_image_of_mem _ (mem_univ i)), p, hp, by rwa [Phi_self hT]⟩

theorem PhiS_inj {T : Tet} (hT : ∀ i j, g3 T i = g3 T j → i = j) : Function.Injective (PhiS T) := by
  classical
  have : Function.Injective (Phi T) := fun p q h => g3_ext (fun i => by rw [← Phi_self hT p, h, Phi_self hT])
  exact Finset.image_injective this

/-- a family of cells of one cone that is carried to itself by every permutation of the three rays -/
def symC (C : Finset (Finset P3)) : Prop := ∀ (π : Equiv.Perm (Fin 3)), ∀ c ∈ C, c.image (act π) ∈ C

/-- the number of cells of C with exactly the coordinates A -/
def cnt (C : Finset (Finset P3)) (A : Finset (Fin 3)) : ℕ := (C.filter (fun c => sI c = A)).card

theorem sI_act (π : Equiv.Perm (Fin 3)) (c : Finset P3) : sI (c.image (act π)) = (sI c).map π.toEmbedding := by
  ext i
  simp only [sI, mem_filter, mem_univ, true_and, mem_image, exists_exists_and_eq_and, mem_map, Equiv.coe_toEmbedding,
    g3_act]
  constructor
  · intro h; exact ⟨π.symm i, h, by simp⟩
  · rintro ⟨j, h, rfl⟩; simpa using h

theorem perm_card : ∀ A A' : Finset (Fin 3), A.card = A'.card → ∃ π : Equiv.Perm (Fin 3), A.map π.toEmbedding = A' := by
  decide +kernel

theorem cnt_le {C : Finset (Finset P3)} (hC : symC C) {A A' : Finset (Fin 3)} (h : A.card = A'.card) :
    cnt C A ≤ cnt C A' := by
  obtain ⟨π, hπ⟩ := perm_card A A' h
  refine Finset.card_le_card_of_injOn (fun c => c.image (act π)) ?_ (Finset.image_injective (act_inj π)).injOn
  intro c hc
  simp only [coe_filter, Set.mem_ofPred_eq] at hc ⊢
  exact ⟨hC π c hc.1, by rw [sI_act, hc.2, hπ]⟩

/-- the number of cells of C with exactly the first j coordinates -/
def cJ (C : Finset (Finset P3)) (j : ℕ) : ℕ := cnt C (univ.filter (fun i : Fin 3 => (i : ℕ) < j))

theorem cnt_eq {C : Finset (Finset P3)} (hC : symC C) (A : Finset (Fin 3)) : cnt C A = cJ C A.card := by
  have h : A.card = (univ.filter (fun i : Fin 3 => (i : ℕ) < A.card)).card := by revert A; decide +kernel
  exact le_antisymm (cnt_le hC h) (cnt_le hC h.symm)

theorem fiber_card {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} (hB : fanOK B w Ry) {C : Finset (Finset P3)}
    (hC : symC C) {σ : Finset ZV} (hσ : σ ∈ cplx B) [DecidableEq (Finset (ZV → ℕ))] :
    (((B.toFinset ×ˢ C).image (fun x => PhiS x.1 x.2)).filter (fun x => carr (B.toFinset.biUnion vset) x = σ)).card
      = cJ C σ.card := by
  classical
  obtain ⟨T, hT, hσT⟩ := mem_biUnion.mp hσ
  rw [mem_powerset] at hσT
  have hTB := List.mem_toFinset.mp hT
  have hinj := (hB.2 T hTB).2.1
  have hU : ∀ T' ∈ B, vset T' ⊆ B.toFinset.biUnion vset := fun T' h =>
    subset_biUnion_of_mem vset (List.mem_toFinset.mpr h)
  set A : Finset (Fin 3) := univ.filter (fun i => g3 T i ∈ σ) with hA
  have hAσ : A.image (g3 T) = σ := by
    ext V; simp only [hA, mem_image, mem_filter, mem_univ, true_and]
    constructor
    · rintro ⟨i, h, rfl⟩; exact h
    · intro h; obtain ⟨i, -, rfl⟩ := mem_image.mp (hσT h); exact ⟨i, h, rfl⟩
  have hgi : Function.Injective (g3 T) := fun i j h => hinj i j h
  have hAc : A.card = σ.card := by rw [← hAσ, card_image_of_injective _ hgi]
  rw [← hAc, ← cnt_eq hC, cnt]
  rw [← Finset.card_image_of_injective _ (PhiS_inj hinj)]
  congr 1
  ext x
  constructor
  · intro hx
    rw [mem_filter] at hx
    obtain ⟨hx0, hx⟩ := hx
    obtain ⟨⟨T', c⟩, h0, rfl⟩ := mem_image.mp hx0
    rw [mem_product, List.mem_toFinset] at h0
    obtain ⟨hT', hc⟩ := h0
    simp only at hT' hc hx ⊢
    rw [carr_PhiS (hB.2 T' hT').2.1 (hU T' hT')] at hx
    obtain ⟨π, hπ⟩ := match_perm (T := T) (T' := T') (hB.2 T' hT').2.1
    have hm : ∀ p ∈ c, ∀ j, g3 p j ≠ 0 → g3 T (π j) = g3 T' j := by
      intro p hp j hj
      apply hπ
      have : g3 T' j ∈ σ := by
        rw [← hx]; exact mem_image_of_mem _ (by simp only [sI, mem_filter, mem_univ, true_and]; exact ⟨p, hp, hj⟩)
      obtain ⟨i, -, hi⟩ := mem_image.mp (hσT this)
      exact ⟨i, hi.symm⟩
    have he : PhiS T (c.image (act π)) = PhiS T' c := by
      rw [PhiS, PhiS, image_image]
      exact image_congr (fun p hp => Phi_eq_of_act (hm p hp))
    refine mem_image.mpr ⟨c.image (act π), mem_filter.mpr ⟨hC π c hc, ?_⟩, he⟩
    have h1 := carr_PhiS hinj (hU T hTB) (c.image (act π))
    rw [he, carr_PhiS (hB.2 T' hT').2.1 (hU T' hT'), hx, ← hAσ] at h1
    exact (Finset.image_injective hgi h1).symm
  · intro hx
    obtain ⟨c, h0, rfl⟩ := mem_image.mp hx
    obtain ⟨hc, hs⟩ := mem_filter.mp h0
    exact mem_filter.mpr ⟨mem_image.mpr ⟨(T, c), mem_product.mpr ⟨hT, hc⟩, rfl⟩, by rw [carr_PhiS hinj (hU T hTB), hs, hAσ]⟩

theorem inW_iff (w : ℕ) (hw : w ≤ 2) (c : Finset P3) : inW w c ↔ sI c ⊆ univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - w) := by
  constructor
  · intro h i hi
    obtain ⟨p, hp, hne⟩ := (mem_filter.mp hi).2
    have := h p hp
    simp only [mem_filter, mem_univ, true_and]
    unfold wok at this
    fin_cases i <;> simp only [g3_0, g3_1, g3_2, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] at hne ⊢ <;>
      interval_cases w <;> simp_all
  · intro h p hp
    have hz : ∀ i : Fin 3, 3 - w ≤ (i : ℕ) → g3 p i = 0 := by
      intro i hi; by_contra hne
      have := h (mem_filter.mpr ⟨mem_univ i, p, hp, hne⟩)
      simp only [mem_filter, mem_univ, true_and] at this; omega
    refine ⟨fun h1 => hz 2 (by simp; omega), fun h2 => hz 1 (by simp; omega)⟩

theorem inW_count {C : Finset (Finset P3)} (hC : symC C) (w : ℕ) (hw : w ≤ 2) :
    (C.filter (inW w)).card = ∑ A ∈ (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - w)).powerset, cJ C A.card := by
  rw [Finset.card_eq_sum_card_fiberwise (f := sI) (t := (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - w)).powerset)]
  · refine Finset.sum_congr rfl (fun A hA => ?_)
    rw [← cnt_eq hC, cnt, filter_filter]
    congr 1
    ext c; simp only [mem_filter]
    constructor
    · rintro ⟨h1, -, h3⟩; exact ⟨h1, h3⟩
    · rintro ⟨h1, h3⟩; exact ⟨h1, (inW_iff w hw c).mpr (h3 ▸ mem_powerset.mp hA), h3⟩
  · intro c hc
    rw [mem_coe, mem_filter] at hc
    exact mem_powerset.mpr ((inW_iff w hw c).mp hc.2)

theorem sum_pow3 (f : ℕ → ℕ) : (∑ A ∈ (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - 0)).powerset, f A.card = f 3 + 3 * f 2 + 3 * f 1 + f 0)
    ∧ (∑ A ∈ (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - 1)).powerset, f A.card = f 2 + 2 * f 1 + f 0)
    ∧ (∑ A ∈ (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - 2)).powerset, f A.card = f 1 + f 0) := by
  refine ⟨?_, ?_, ?_⟩ <;> rw [Finset.sum_powerset_apply_card]
  · rw [show (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - 0)).card = 3 from by decide]
    simp [Finset.sum_range_succ]; ring
  · rw [show (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - 1)).card = 2 from by decide]
    simp [Finset.sum_range_succ]; ring
  · rw [show (univ.filter (fun i : Fin 3 => (i : ℕ) < 3 - 2)).card = 1 from by decide]
    simp [Finset.sum_range_succ]; ring

/-- **The gluing of the cones, proved.** For a list B of centre tetrahedra with the exact certificates (`fanOK`,
`sphereOK`), and a family C of cells of one cone, closed under the permutations of the three rays, each cell with its
corners in convex position: the number of distinct convex hulls in space is the count `glue` of the cone, wall and ray
numbers, less the cells at O alone (which `glue` counts twice). -/
theorem spaceCells_card {B : List Tet} {w : ℤ × ℤ × ℤ} {Ry : List (ZV × ℤ)} {k : ℕ} (hB : fanOK B w Ry)
    (hk : sphereOK B k) {C : Finset (Finset P3)} (hC : symC C) (hv : ∀ c ∈ C, cvx c) :
    ((spaceCells B C).card : ℤ) = glue k (fun w => ((C.filter (inW w)).card : ℤ)) - cnt C ∅ := by
  classical
  have h1 : (spaceCells B C).card = ((B.toFinset ×ˢ C).image (fun x => PhiS x.1 x.2)).card := by
    unfold spaceCells
    refine card_image_eq _ _ _ ?_
    rintro ⟨T, c⟩ hx ⟨T', c'⟩ hy
    rw [mem_product, List.mem_toFinset] at hx hy
    exact poly_eq_iff hB hx.1 hy.1 (hv c hx.2) (hv c' hy.2)
  have h2 : ((B.toFinset ×ˢ C).image (fun x => PhiS x.1 x.2)).card = ∑ σ ∈ cplx B, cJ C σ.card := by
    rw [Finset.card_eq_sum_card_fiberwise (f := carr (B.toFinset.biUnion vset)) (t := cplx B)]
    · exact Finset.sum_congr rfl (fun σ hσ => fiber_card hB hC hσ)
    · intro x hx
      obtain ⟨⟨T, c⟩, hx0, rfl⟩ := mem_image.mp (mem_coe.mp hx)
      have hx := mem_product.mp hx0
      have hT := List.mem_toFinset.mp hx.1
      simp only
      rw [mem_coe, carr_PhiS (hB.2 T hT).2.1 (subset_biUnion_of_mem vset hx.1)]
      exact mem_biUnion.mpr ⟨T, hx.1, mem_powerset.mpr (image_subset_image (subset_univ _))⟩
  have h3 : ∑ σ ∈ cplx B, cJ C σ.card = ∑ j ∈ range 4, ((cplx B).filter (fun σ => σ.card = j)).card * cJ C j := by
    rw [← Finset.sum_fiberwise_of_maps_to (t := range 4) (g := fun σ : Finset ZV => σ.card)]
    · refine Finset.sum_congr rfl (fun j _ => ?_)
      rw [Finset.sum_congr rfl (fun σ hσ => by rw [(mem_filter.mp hσ).2] : ∀ σ ∈ (cplx B).filter (fun σ => σ.card = j), cJ C σ.card = cJ C j)]
      simp
    · intro σ hσ
      obtain ⟨T, -, h⟩ := mem_biUnion.mp hσ
      have := card_le_card (mem_powerset.mp h)
      have h' : (vset T).card ≤ 3 := card_image_le.trans (by simp)
      exact mem_range.mpr (by omega)
  have f0 := hk.2 0; have f1 := hk.2 1; have f2 := hk.2 2; have f3 := hk.2 3
  simp only [Fin.isValue, Fin.val_zero, Fin.val_one, Fin.val_two, Matrix.cons_val,
    show ((3 : Fin 4) : ℕ) = 3 from rfl] at f0 f1 f2 f3
  have e0 := inW_count hC 0 (by norm_num); have e1 := inW_count hC 1 (by norm_num); have e2 := inW_count hC 2 (by norm_num)
  rw [(sum_pow3 _).1] at e0; rw [(sum_pow3 _).2.1] at e1; rw [(sum_pow3 _).2.2] at e2
  have ec : cnt C ∅ = cJ C 0 := cnt_eq hC ∅
  rw [h1, h2, h3, glue, e0, e1, e2, ec]
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, f0, f1, f2, f3]
  push_cast; ring

/-! ### The whole shells and the filled builds -/

theorem s3_act (π : Equiv.Perm (Fin 3)) (p : P3) : s3 (act π p) = s3 p := by
  have h : ∀ q : P3, s3 q = ∑ i, g3 q i := fun q => by simp [s3, Fin.sum_univ_three]
  rw [h, h]; simp only [g3_act]; exact Equiv.sum_comp π.symm (fun i => g3 p i)
theorem act_add3 (π : Equiv.Perm (Fin 3)) (a b : P3) : act π (add3 a b) = add3 (act π a) (act π b) := by
  have h : ∀ (u v : P3) i, g3 (add3 u v) i = g3 u i + g3 v i := fun u v i => by fin_cases i <;> rfl
  exact g3_ext (fun i => by rw [g3_act, h, h, g3_act, g3_act])
theorem act_dbl (π : Equiv.Perm (Fin 3)) (a : P3) : act π (dbl a) = dbl (act π a) := by
  have h : ∀ (u : P3) i, g3 (dbl u) i = 2 * g3 u i := fun u i => by fin_cases i <;> rfl
  exact g3_ext (fun i => by rw [g3_act, h, h, g3_act])
theorem act_refl2 (π : Equiv.Perm (Fin 3)) (a : P3) : act π (refl2 a) = refl2 (act π a) := by
  have h : ∀ (u : P3) i, g3 (refl2 u) i = 2 - g3 u i := fun u i => by fin_cases i <;> rfl
  exact g3_ext (fun i => by rw [g3_act, h, h, g3_act])

theorem mem_simplex' {k : ℕ} {p : P3} : p ∈ simplex k ↔ s3 p ≤ k := by
  simp only [simplex, mem_filter, mem_product, mem_range, s3]; omega
theorem mem_layer' {k : ℕ} {p : P3} : p ∈ layer k ↔ s3 p = k := by
  simp only [layer, mem_filter, mem_simplex', s3]; omega
theorem mem_lower' {k : ℕ} {p : P3} : p ∈ lower k ↔ s3 p + 1 ≤ k := by
  simp only [lower, mem_filter, mem_simplex', s3]; omega
theorem mem_layerD' {k : ℕ} {p : P3} : p ∈ layerD k ↔ s3 p + 1 = k := by
  simp only [layerD, mem_filter, mem_simplex', s3]; omega

theorem image_act_tr (π : Equiv.Perm (Fin 3)) (m : P3) (c : Finset P3) :
    (tr (dbl m) c).image (act π) = tr (dbl (act π m)) (c.image (act π)) := by
  simp only [tr, image_image]
  refine image_congr (fun p _ => ?_)
  simp only [Function.comp, act_add3, act_dbl]
theorem image_act_refl (π : Equiv.Perm (Fin 3)) (c : Finset P3) :
    (c.image refl2).image (act π) = (c.image (act π)).image refl2 := by
  simp only [image_image]; exact image_congr (fun p _ => act_refl2 π p)

/-- the exact properties of a list of cells of the moved piece at the origin that the gluing needs: closed under the
permutations of the rays, no cell empty, corners in convex position (also after the reflection) -/
def listOK (cU : List (Finset P3)) : Prop :=
  (∀ π : Equiv.Perm (Fin 3), ∀ c ∈ cU, c.image (act π) ∈ cU) ∧ ∀ c ∈ cU, c.Nonempty ∧ cvx c ∧ cvx (c.image refl2)
instance (cU : List (Finset P3)) : Decidable (listOK cU) := by unfold listOK; infer_instance

theorem corners_ok : listOK corners0 := by decide +kernel
theorem edges_ok : listOK edges0 := by decide +kernel
theorem faces_ok : listOK faces0 := by decide +kernel
theorem rcorners_ok : listOK rcorners0 := by decide +kernel
theorem redges_ok : listOK redges0 := by decide +kernel
theorem rfaces_ok : listOK rfaces0 := by decide +kernel
theorem piece_ok : listOK piece0 := by decide +kernel

/-- the cells of the moved pieces at the positions S and of the turned pieces at the positions S' -/
def cellsOf (cU : List (Finset P3)) (S S' : Finset P3) : Finset (Finset P3) := S.biUnion (pieceU cU) ∪ S'.biUnion (pieceD cU)
theorem shellCells_eq (cU : List (Finset P3)) (n : ℕ) : shellCells cU n = cellsOf cU (layer n) (layerD n) := rfl
theorem filledCells_eq (cU : List (Finset P3)) (n : ℕ) : filledCells cU n = cellsOf cU (simplex n) (lower n) := rfl

theorem mem_cellsOf {cU : List (Finset P3)} {S S' : Finset P3} {c : Finset P3} : c ∈ cellsOf cU S S' ↔
    (∃ m ∈ S, ∃ a ∈ cU, c = tr (dbl m) a) ∨ (∃ m ∈ S', ∃ a ∈ cU, c = tr (dbl m) (a.image refl2)) := by
  simp only [cellsOf, mem_union, mem_biUnion, pieceU, pieceD, mem_image, List.mem_toFinset, List.mem_map,
    exists_exists_and_eq_and, eq_comm (a := c)]

theorem cellsOf_sym {cU : List (Finset P3)} (h : listOK cU) {S S' : Finset P3}
    (hS : ∀ π : Equiv.Perm (Fin 3), ∀ m ∈ S, act π m ∈ S) (hS' : ∀ π : Equiv.Perm (Fin 3), ∀ m ∈ S', act π m ∈ S') :
    symC (cellsOf cU S S') := by
  intro π c hc
  rw [mem_cellsOf] at hc ⊢
  rcases hc with ⟨m, hm, a, ha, rfl⟩ | ⟨m, hm, a, ha, rfl⟩
  · exact Or.inl ⟨_, hS π m hm, _, h.1 π a ha, image_act_tr π m a⟩
  · exact Or.inr ⟨_, hS' π m hm, _, h.1 π a ha, by rw [image_act_tr, image_act_refl]⟩

theorem cellsOf_cvx {cU : List (Finset P3)} (h : listOK cU) {S S' : Finset P3} : ∀ c ∈ cellsOf cU S S', cvx c := by
  intro c hc
  rcases mem_cellsOf.mp hc with ⟨m, _, a, ha, rfl⟩ | ⟨m, _, a, ha, rfl⟩
  · exact cvx_tr _ (h.2 a ha).2.1
  · exact cvx_tr _ (h.2 a ha).2.2

theorem shell_sym {cU : List (Finset P3)} (h : listOK cU) (n : ℕ) : symC (shellCells cU n) :=
  cellsOf_sym h (fun π m hm => by rw [mem_layer'] at *; rw [s3_act, hm])
    (fun π m hm => by rw [mem_layerD'] at *; rw [s3_act, hm])
theorem filled_sym {cU : List (Finset P3)} (h : listOK cU) (n : ℕ) : symC (filledCells cU n) :=
  cellsOf_sym h (fun π m hm => by rw [mem_simplex'] at *; rw [s3_act]; exact hm)
    (fun π m hm => by rw [mem_lower'] at *; rw [s3_act]; exact hm)

theorem sI_empty {c : Finset P3} (hc : c.Nonempty) : sI c = ∅ ↔ c = {(0, 0, 0)} := by
  constructor
  · intro h
    refine eq_singleton_iff_nonempty_unique_mem.mpr ⟨hc, fun p hp => g3_ext (fun i => ?_)⟩
    by_contra hne
    have : i ∈ sI c := mem_filter.mpr ⟨mem_univ i, p, hp, by intro h'; apply hne; rw [h']; fin_cases i <;> rfl⟩
    rw [h] at this; simp at this
  · rintro rfl; decide

/-- the number of cells at O alone: 1 if the point O is a cell, else 0 -/
theorem cnt_empty {cU : List (Finset P3)} (h : listOK cU) (S S' : Finset P3) :
    cnt (cellsOf cU S S') ∅ = if {(0, 0, 0)} ∈ cellsOf cU S S' then 1 else 0 := by
  have hne : ∀ c ∈ cellsOf cU S S', c.Nonempty := by
    intro c hc
    rcases mem_cellsOf.mp hc with ⟨m, _, a, ha, rfl⟩ | ⟨m, _, a, ha, rfl⟩
    · exact (h.2 a ha).1.image _
    · exact ((h.2 a ha).1.image _).image _
  rw [cnt, Finset.filter_congr (q := fun c => c = {(0, 0, 0)}) (fun c hc => sI_empty (hne c hc)), Finset.filter_eq']
  split_ifs <;> simp

theorem O_mem {cU : List (Finset P3)} {S S' : Finset P3} (h1 : ∀ a ∈ cU, a.image refl2 ≠ {(0, 0, 0)}) :
    {(0, 0, 0)} ∈ cellsOf cU S S' ↔ {(0, 0, 0)} ∈ cU ∧ (0, 0, 0) ∈ S := by
  have key : ∀ m a, ({(0, 0, 0)} : Finset P3) = tr (dbl m) a → m = (0, 0, 0) ∧ a = {(0, 0, 0)} := by
    intro m a e
    have hne : a.Nonempty := by
      rw [nonempty_iff_ne_empty]; rintro rfl; simp [tr] at e
    have hz : ∀ p ∈ a, add3 (dbl m) p = (0, 0, 0) := fun p hp => by
      have := mem_image_of_mem (add3 (dbl m)) hp
      change _ ∈ tr (dbl m) a at this; rw [← e] at this; exact mem_singleton.mp this
    have hz' : ∀ p ∈ a, m = (0, 0, 0) ∧ p = (0, 0, 0) := by
      rintro ⟨p1, p2, p3⟩ hp
      obtain ⟨m1, m2, m3⟩ := m
      have := hz _ hp
      simp only [add3, dbl, Prod.mk.injEq] at this ⊢; omega
    exact ⟨(hz' _ hne.choose_spec).1, eq_singleton_iff_nonempty_unique_mem.mpr ⟨hne, fun p hp => (hz' p hp).2⟩⟩
  rw [mem_cellsOf]
  constructor
  · rintro (⟨m, hm, a, ha, e⟩ | ⟨m, hm, a, ha, e⟩)
    · obtain ⟨rfl, rfl⟩ := key m a e; exact ⟨ha, hm⟩
    · exact absurd (key m _ e).2 (h1 a ha)
  · rintro ⟨ha, hm⟩; exact Or.inl ⟨_, hm, _, ha, by decide⟩

/-- A build: the list B of its centre tetrahedra (N = 2k of them), with the exact certificates that the cones fit
together round O as a triangulated sphere with 3k walls and k + 2 rays, each wall in two cones. -/
def IsBuild (B : List Tet) (k : ℕ) : Prop := (∃ w Ry, fanOK B w Ry) ∧ sphereOK B k ∧ closedOK B

theorem build_tetrahedron : IsBuild tetrahedron.body 2 := ⟨⟨_, _, fan_tet⟩, sphere_tet, closed_tet⟩
theorem build_octahedron : IsBuild octahedron.body 4 := ⟨⟨_, _, fan_oct⟩, sphere_oct, closed_oct⟩
theorem build_cube : IsBuild cube.body 12 := ⟨⟨_, _, fan_cube⟩, sphere_cube, closed_cube⟩
theorem build_icosahedron : IsBuild icosahedron.body 10 := ⟨⟨_, _, fan_ico⟩, sphere_ico, closed_ico⟩
theorem build_dodecahedron : IsBuild dodecahedron.body 30 := ⟨⟨_, _, fan_dod⟩, sphere_dod, closed_dod⟩

variable {B : List Tet} {k : ℕ}

theorem shell_glue (hB : IsBuild B k) {cU : List (Finset P3)} (h : listOK cU)
    (h1 : ∀ a ∈ cU, a.image refl2 ≠ {(0, 0, 0)}) (n : ℕ) :
    ((spaceCells B (shellCells cU n)).card : ℤ) =
      glue k (shellCount cU n) - if {(0, 0, 0)} ∈ cU ∧ n = 0 then 1 else 0 := by
  obtain ⟨⟨w, Ry, hf⟩, hs, -⟩ := hB
  rw [spaceCells_card hf hs (shell_sym h n) (cellsOf_cvx h), shellCells_eq, cnt_empty h]
  have e : ((0, 0, 0) : P3) ∈ layer n ↔ n = 0 := by rw [mem_layer']; simp [s3, eq_comm]
  simp only [O_mem h1, e]; push_cast; rfl

theorem filled_glue (hB : IsBuild B k) {cU : List (Finset P3)} (h : listOK cU)
    (h1 : ∀ a ∈ cU, a.image refl2 ≠ {(0, 0, 0)}) (n : ℕ) :
    ((spaceCells B (filledCells cU n)).card : ℤ) =
      glue k (filledCount cU n) - if {(0, 0, 0)} ∈ cU then 1 else 0 := by
  obtain ⟨⟨w, Ry, hf⟩, hs, -⟩ := hB
  rw [spaceCells_card hf hs (filled_sym h n) (cellsOf_cvx h), filledCells_eq, cnt_empty h]
  have e : ((0, 0, 0) : P3) ∈ simplex n := by rw [mem_simplex']; simp [s3]
  simp only [O_mem h1, e, and_true]; push_cast; rfl

/-! ### Theorems 4 and 5 for the actual point sets in space (N = 2k) -/

/-- **Theorem 4(a)**: the distinct corners of whole shell n in space. -/
theorem space_shell_corners (hB : IsBuild B k) (n : ℕ) : ((spaceCells B (shellCells corners0 n)).card : ℤ) =
    if n = 0 then 7 * (k : ℤ) + 3 else (k : ℤ) * (9 * n ^ 2 + 15 * n + 7) + 4 := by
  rw [shell_glue hB corners_ok (by decide), ← shell_corners k n]
  have : ({(0, 0, 0)} : Finset P3) ∈ corners0 := by decide
  simp only [this, true_and]; rfl

/-- **Theorem 4(b)**, last clause: the distinct faces of whole shell n in space number N(14n² + 22n + 11)/2. -/
theorem space_shell_faces (hB : IsBuild B k) (n : ℕ) :
    (spaceCells B (shellCells faces0 n)).card = k * (14 * n ^ 2 + 22 * n + 11) := by
  have h := shell_glue hB faces_ok (by decide) n
  rw [show shellCount faces0 n = shellCount dF.cU n from rfl, shell_faces,
    ite_eq_right (fun h => absurd h.1 (by decide)), sub_zero] at h
  exact_mod_cast h

/-- **Theorem 4(c)**: the distinct edges of whole shell n in space number 2N(6n² + 9n + 4) + 2. -/
theorem space_shell_edges (hB : IsBuild B k) (n : ℕ) :
    (spaceCells B (shellCells edges0 n)).card = 4 * k * (6 * n ^ 2 + 9 * n + 4) + 2 := by
  have h := shell_glue hB edges_ok (by decide) n
  rw [show shellCount edges0 n = shellCount dE.cU n from rfl, shell_edges,
    ite_eq_right (fun h => absurd h.1 (by decide)), sub_zero] at h
  exact_mod_cast h

/-- whole shell n has N(n + 1)² pieces in space, all different -/
theorem space_shell_pieces (hB : IsBuild B k) (n : ℕ) :
    (spaceCells B (shellCells piece0 n)).card = 2 * k * (n + 1) ^ 2 := by
  have h := shell_glue hB piece_ok (by decide) n
  rw [show shellCount piece0 n = shellCount dP.cU n from rfl, shell_pieces,
    ite_eq_right (fun h => absurd h.1 (by decide)), sub_zero] at h
  exact_mod_cast h

/-- **Theorem 4(d)**: V − E + F − (pieces) over the cells of the refined complex in space is 2 for whole shell n ≥ 1 and
1 for the body. -/
theorem space_shell_euler (hB : IsBuild B k) (n : ℕ) :
    ((spaceCells B (shellCells rcorners0 n)).card : ℤ) - (spaceCells B (shellCells redges0 n)).card
      + (spaceCells B (shellCells rfaces0 n)).card - (spaceCells B (shellCells piece0 n)).card
      = if n = 0 then 1 else 2 := by
  rw [shell_glue hB rcorners_ok (by decide), shell_glue hB redges_ok (by decide), shell_glue hB rfaces_ok (by decide),
    shell_glue hB piece_ok (by decide), ← shell_euler k n]
  have h0 : ({(0, 0, 0)} : Finset P3) ∈ rcorners0 := by decide
  have h1 : ({(0, 0, 0)} : Finset P3) ∉ redges0 := by decide
  have h2 : ({(0, 0, 0)} : Finset P3) ∉ rfaces0 := by decide
  have h3 : ({(0, 0, 0)} : Finset P3) ∉ piece0 := by decide
  simp only [h0, h1, h2, h3, true_and, false_and, ite_false, sub_zero]; rfl

/-- **Theorem 5**, pieces: N(n+1)(n+2)(2n+3)/6. -/
theorem space_filled_pieces (hB : IsBuild B k) (n : ℕ) :
    6 * (spaceCells B (filledCells piece0 n)).card = 2 * k * ((n + 1) * (n + 2) * (2 * n + 3)) := by
  have h := filled_glue hB piece_ok (by decide) n
  rw [ite_eq_right (by decide), sub_zero] at h
  have h2 := filled_pieces k n
  rw [show filledCount dP.cU n = filledCount piece0 n from rfl, ← h] at h2
  exact_mod_cast h2

/-- **Theorem 5**, corners: N(8n³ + 51n² + 85n + 42)/12 + 2n + 3. -/
theorem space_filled_corners (hB : IsBuild B k) (n : ℕ) :
    6 * (spaceCells B (filledCells corners0 n)).card = k * (8 * n ^ 3 + 51 * n ^ 2 + 85 * n + 42) + 6 * (2 * n + 3) := by
  have h := filled_glue hB corners_ok (by decide) n
  rw [ite_eq_left (by decide)] at h
  have h2 := filled_corners k n
  rw [show filledCount dV.cU n = filledCount corners0 n from rfl, ← h] at h2
  exact_mod_cast h2

/-- **Theorem 5**, edges: N(10n³ + 51n² + 73n + 32)/4 + 2n + 2. -/
theorem space_filled_edges (hB : IsBuild B k) (n : ℕ) :
    2 * (spaceCells B (filledCells edges0 n)).card = k * (10 * n ^ 3 + 51 * n ^ 2 + 73 * n + 32) + 2 * (2 * n + 2) := by
  have h := filled_glue hB edges_ok (by decide) n
  rw [ite_eq_right (by decide), sub_zero] at h
  have h2 := filled_edges k n
  rw [show filledCount dE.cU n = filledCount edges0 n from rfl, ← h] at h2
  exact_mod_cast h2

/-- **Theorem 5**, faces: N(13n³ + 51n² + 71n + 33)/6. -/
theorem space_filled_faces (hB : IsBuild B k) (n : ℕ) :
    3 * (spaceCells B (filledCells faces0 n)).card = k * (13 * n ^ 3 + 51 * n ^ 2 + 71 * n + 33) := by
  have h := filled_glue hB faces_ok (by decide) n
  rw [ite_eq_right (by decide), sub_zero] at h
  have h2 := filled_faces k n
  rw [show filledCount dF.cU n = filledCount faces0 n from rfl, ← h] at h2
  exact_mod_cast h2

/-- **Theorem 5**, Euler characteristic 1, over the cells of the refined complex in space. -/
theorem space_filled_euler (hB : IsBuild B k) (n : ℕ) :
    ((spaceCells B (filledCells rcorners0 n)).card : ℤ) - (spaceCells B (filledCells redges0 n)).card
      + (spaceCells B (filledCells rfaces0 n)).card - (spaceCells B (filledCells piece0 n)).card = 1 := by
  rw [filled_glue hB rcorners_ok (by decide), filled_glue hB redges_ok (by decide), filled_glue hB rfaces_ok (by decide),
    filled_glue hB piece_ok (by decide), ite_eq_left (by decide), ite_eq_right (by decide), ite_eq_right (by decide),
    ite_eq_right (by decide)]
  have := filled_euler k n
  simp only [sub_zero]; exact this

/-! ### The paper's Table 2, from the theorems in space; and a wrong count refuted -/

example : (spaceCells tetrahedron.body (shellCells corners0 1)).card = 66 ∧
    (spaceCells tetrahedron.body (shellCells edges0 1)).card = 154 ∧
    (spaceCells tetrahedron.body (shellCells faces0 1)).card = 94 := by
  have gen : ∀ B, IsBuild B 2 → (spaceCells B (shellCells corners0 1)).card = 66 := by
    intro B hB
    have h := space_shell_corners hB 1
    norm_num at h
    exact_mod_cast h
  exact ⟨gen _ build_tetrahedron, space_shell_edges build_tetrahedron 1, space_shell_faces build_tetrahedron 1⟩
example : (spaceCells dodecahedron.body (shellCells edges0 5)).card = 23882 ∧
    (spaceCells dodecahedron.body (shellCells faces0 5)).card = 14130 :=
  ⟨space_shell_edges build_dodecahedron 5, space_shell_faces build_dodecahedron 5⟩
/-- control: without the gluing, the 8 cones of the octahedron counted one by one would give 8 · 28 = 224 faces -/
example : (spaceCells octahedron.body (shellCells faces0 1)).card ≠ 224 :=
  (space_shell_faces build_octahedron 1).trans_ne (by decide)

end HeptaCells

#print axioms HeptaCells.spaceCells_card
#print axioms HeptaCells.build_dodecahedron
#print axioms HeptaCells.space_shell_corners
#print axioms HeptaCells.space_shell_faces
#print axioms HeptaCells.space_shell_edges
#print axioms HeptaCells.space_shell_euler
#print axioms HeptaCells.space_filled_corners
#print axioms HeptaCells.space_filled_edges
#print axioms HeptaCells.space_filled_faces
#print axioms HeptaCells.space_filled_euler
