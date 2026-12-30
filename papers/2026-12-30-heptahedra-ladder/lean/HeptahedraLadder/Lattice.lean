module

public import Mathlib

@[expose] public section

/-!
# The lattice ladder ℤ³ ⊃ B ⊃ F (Theorem 2 and Proposition 4(a) of "From Cube to C60")

DICTO, *From Cube to C60: Heptahedra That Fill the Truncated Octahedron and the Truncated Icosahedron*
(draft of 30 December 2026), Section 3. Exact counterpart of the script `fcc_bcc_one_piece.py`.

* `B` (bcc) = 2ℤ³ ∪ (2ℤ³ + (1,1,1)) = the integer span of the four body diagonals `d₁, …, d₄`;
  `F` (fcc) = {x ∈ 2ℤ³ : x₁ + x₂ + x₃ ≡ 0 mod 4}. Both are additive subgroups of ℤ³, `F ≤ B`.
* Index 4 at each step: explicit coset representatives with uniqueness, and `AddSubgroup.index`.
* The duality `B = 4F*` and `F = 4B*`, stated in ℝ³ with `L* = {y : y·ℓ ∈ ℤ for all ℓ ∈ L}`.
* `ℤ³/B ≃+ (ℤ/2)²` and `B/F ≃+ ℤ/4`; these are not isomorphic, and no additive (in particular no linear) map
  of ℝ³ carries the pair (ℤ³, B) onto (B, F) (`no_ladder_map`).
* The Bain map `M = [[1,1,0],[1,−1,0],[0,0,2]]` carries B onto F exactly, but not ℤ³ onto B.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

abbrev Z3 := Fin 3 → ℤ

/-! ### The two lattices -/

/-- The bcc lattice B: all three coordinates of one parity. -/
def B : AddSubgroup Z3 where
  carrier := {x | x 0 % 2 = x 1 % 2 ∧ x 1 % 2 = x 2 % 2}
  zero_mem' := by simp
  add_mem' := by
    intro a b ha hb
    simp only [Set.mem_ofPred_eq, Pi.add_apply] at *
    omega
  neg_mem' := by
    intro a ha
    simp only [Set.mem_ofPred_eq, Pi.neg_apply] at *
    omega

/-- The fcc lattice F: even coordinates with sum divisible by 4. -/
def F : AddSubgroup Z3 where
  carrier := {x | x 0 % 2 = 0 ∧ x 1 % 2 = 0 ∧ x 2 % 2 = 0 ∧ (x 0 + x 1 + x 2) % 4 = 0}
  zero_mem' := by simp
  add_mem' := by
    intro a b ha hb
    simp only [Set.mem_ofPred_eq, Pi.add_apply] at *
    omega
  neg_mem' := by
    intro a ha
    simp only [Set.mem_ofPred_eq, Pi.neg_apply] at *
    omega

lemma mem_B {x : Z3} : x ∈ B ↔ x 0 % 2 = x 1 % 2 ∧ x 1 % 2 = x 2 % 2 := Iff.rfl

lemma mem_F {x : Z3} :
    x ∈ F ↔ x 0 % 2 = 0 ∧ x 1 % 2 = 0 ∧ x 2 % 2 = 0 ∧ (x 0 + x 1 + x 2) % 4 = 0 := Iff.rfl

/-- **B is the paper's 2ℤ³ ∪ (2ℤ³ + (1,1,1)).** -/
theorem mem_B_iff_even_or_odd (x : Z3) :
    x ∈ B ↔ (∃ m : Z3, x = 2 • m) ∨ (∃ m : Z3, x = 2 • m + ![1, 1, 1]) := by
  rw [mem_B]
  constructor
  · intro h
    by_cases h0 : x 0 % 2 = 0
    · left
      refine ⟨fun i => x i / 2, ?_⟩
      funext i; fin_cases i <;> simp <;> omega
    · right
      refine ⟨fun i => x i / 2, ?_⟩
      funext i; fin_cases i <;> simp <;> omega
  · rintro (⟨m, rfl⟩ | ⟨m, rfl⟩) <;> simp

/-- The four body diagonals of the cube. -/
def d : Fin 4 → Z3 := ![![1, 1, 1], ![1, -1, -1], ![-1, 1, -1], ![-1, -1, 1]]

/-- **B is the integer span of the four body diagonals** (and `d₁, d₂, d₃` already span it). -/
theorem mem_B_iff_span (x : Z3) : x ∈ B ↔ ∃ c : Fin 4 → ℤ, x = ∑ k, c k • d k := by
  rw [mem_B]
  constructor
  · intro h
    refine ⟨![(x 0 + x 1) / 2, (x 0 - x 2) / 2, (x 1 - x 2) / 2, 0], ?_⟩
    funext i; fin_cases i <;> simp [Fin.sum_univ_four, d] <;> omega
  · rintro ⟨c, rfl⟩
    simp [Fin.sum_univ_four, d]
    omega

/-- **F ⊆ B.** -/
theorem F_le_B : F ≤ B := by
  intro x hx
  rw [mem_F] at hx
  rw [mem_B]
  omega

/-- B is a proper subgroup of ℤ³ and F of B. -/
theorem B_ne_top : (![1, 0, 0] : Z3) ∉ B := by simp [mem_B]

theorem d0_mem_B_not_F : d 0 ∈ B ∧ d 0 ∉ F := by
  simp [mem_B, mem_F, d]

/-! ### Index 4 at each step -/

/-- Coset representatives of B in ℤ³: 0, e₁, e₂, e₃. -/
def repB : Fin 4 → Z3 := ![0, ![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]

/-- Coset representatives of F in B: 0, d₁, 2d₁, 3d₁. -/
def repF : Fin 4 → Z3 := fun k => (k : ℤ) • d 0

theorem cosets_B (x : Z3) : ∃! k : Fin 4, x - repB k ∈ B := by
  simp only [mem_B]
  by_cases h01 : x 0 % 2 = x 1 % 2 <;> by_cases h12 : x 1 % 2 = x 2 % 2
  · refine ⟨0, by simp [repB]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repB] at hk ⊢ <;> omega
  · refine ⟨3, by simp [repB]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repB] at hk ⊢ <;> omega
  · refine ⟨1, by simp [repB]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repB] at hk ⊢ <;> omega
  · refine ⟨2, by simp [repB]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repB] at hk ⊢ <;> omega

theorem cosets_F (x : Z3) (hx : x ∈ B) : ∃! k : Fin 4, x - repF k ∈ F := by
  rw [mem_B] at hx
  simp only [mem_F]
  have h4 : (x 0 + x 1 + x 2) % 4 = 0 ∨ (x 0 + x 1 + x 2) % 4 = 1 ∨
      (x 0 + x 1 + x 2) % 4 = 2 ∨ (x 0 + x 1 + x 2) % 4 = 3 := by omega
  rcases h4 with h | h | h | h
  · refine ⟨0, by simp [repF, d]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repF, d] at hk ⊢ <;> omega
  · refine ⟨3, by simp [repF, d]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repF, d] at hk ⊢ <;> omega
  · refine ⟨2, by simp [repF, d]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repF, d] at hk ⊢ <;> omega
  · refine ⟨1, by simp [repF, d]; omega, ?_⟩
    intro k hk; fin_cases k <;> simp [repF, d] at hk ⊢ <;> omega

/-- Representatives of F in ℤ³: `repB i + repF j`. -/
theorem cosets_F_Z3 (x : Z3) : ∃! p : Fin 4 × Fin 4, x - (repB p.1 + repF p.2) ∈ F := by
  obtain ⟨i, hi, hiu⟩ := cosets_B x
  obtain ⟨j, hj, hju⟩ := cosets_F (x - repB i) hi
  refine ⟨(i, j), by simpa [sub_sub] using hj, ?_⟩
  rintro ⟨i', j'⟩ h
  have hB : x - repB i' ∈ B := by
    have := F_le_B h
    have h2 : repF j' ∈ B := B.zsmul_mem d0_mem_B_not_F.1 _
    simpa [sub_add_eq_sub_sub, sub_add_cancel] using B.add_mem this h2
  have := hiu i' hB
  subst this
  have := hju j' (by simpa [sub_sub] using h)
  subst this
  rfl

lemma index_of_reps (H : AddSubgroup Z3) {n : ℕ} (r : Fin n → Z3)
    (h : ∀ x, ∃! k : Fin n, x - r k ∈ H) : H.index = n := by
  rw [AddSubgroup.index_eq_card]
  let f : Fin n → Z3 ⧸ H := fun k => (r k : Z3 ⧸ H)
  have hinj : Function.Injective f := by
    intro a b hab
    simp only [f, QuotientAddGroup.eq] at hab
    obtain ⟨k, -, hk⟩ := h (r b)
    have ha : r b - r a ∈ H := by rw [sub_eq_neg_add]; exact hab
    have hb : r b - r b ∈ H := by simp
    exact (hk a ha).trans (hk b hb).symm
  have hsurj : Function.Surjective f := by
    intro q
    induction q using QuotientAddGroup.induction_on with
    | H x =>
      obtain ⟨k, hk, -⟩ := h x
      refine ⟨k, ?_⟩
      simp only [f, QuotientAddGroup.eq]
      rw [neg_add_eq_sub]; exact hk
  rw [← Nat.card_congr (Equiv.ofBijective f ⟨hinj, hsurj⟩), Nat.card_eq_fintype_card, Fintype.card_fin]

/-- **[ℤ³ : B] = 4.** -/
theorem index_B : B.index = 4 := index_of_reps B repB cosets_B

/-- [ℤ³ : F] = 16. -/
theorem index_F : F.index = 16 := by
  let r : Fin 16 → Z3 := fun k => repB ((finProdFinEquiv (m := 4) (n := 4)).symm k).1 + repF ((finProdFinEquiv (m := 4) (n := 4)).symm k).2
  apply index_of_reps F r
  intro x
  obtain ⟨p, hp, hpu⟩ := cosets_F_Z3 x
  refine ⟨finProdFinEquiv p, ?_, ?_⟩
  · show x - r (finProdFinEquiv p) ∈ F
    simp only [r, Equiv.symm_apply_apply]; exact hp
  · intro k hk
    have := hpu ((finProdFinEquiv (m := 4) (n := 4)).symm k) hk
    rw [← this, Equiv.apply_symm_apply]

/-- **[B : F] = 4.** -/
theorem relIndex_F_B : F.relIndex B = 4 := by
  have h := AddSubgroup.relIndex_mul_index F_le_B
  rw [index_B, index_F] at h
  omega

/-! ### The duality B = 4F* and F = 4B* -/

/-- Dot product on ℤ³. -/
def dotZ (x y : Z3) : ℤ := x 0 * y 0 + x 1 * y 1 + x 2 * y 2

/-- Dot product on ℝ³. -/
noncomputable def dotR (x y : Fin 3 → ℝ) : ℝ := x 0 * y 0 + x 1 * y 1 + x 2 * y 2

/-- The integer points of ℝ³. -/
def castZ (x : Z3) : Fin 3 → ℝ := fun i => (x i : ℝ)

lemma four_dvd_dot {x f : Z3} (hx : x ∈ B) (hf : f ∈ F) : (4 : ℤ) ∣ dotZ x f := by
  rw [mem_B] at hx
  rw [mem_F] at hf
  obtain ⟨g0, hg0⟩ : ∃ g, f 0 = 2 * g := ⟨f 0 / 2, by omega⟩
  obtain ⟨g1, hg1⟩ : ∃ g, f 1 = 2 * g := ⟨f 1 / 2, by omega⟩
  obtain ⟨g2, hg2⟩ : ∃ g, f 2 = 2 * g := ⟨f 2 / 2, by omega⟩
  obtain ⟨h, hh⟩ : ∃ h, g0 + g1 + g2 = 2 * h := ⟨(g0 + g1 + g2) / 2, by omega⟩
  unfold dotZ
  rw [hg0, hg1, hg2]
  by_cases h0 : x 0 % 2 = 0
  · obtain ⟨m0, hm0⟩ : ∃ m, x 0 = 2 * m := ⟨x 0 / 2, by omega⟩
    obtain ⟨m1, hm1⟩ : ∃ m, x 1 = 2 * m := ⟨x 1 / 2, by omega⟩
    obtain ⟨m2, hm2⟩ : ∃ m, x 2 = 2 * m := ⟨x 2 / 2, by omega⟩
    exact ⟨m0 * g0 + m1 * g1 + m2 * g2, by rw [hm0, hm1, hm2]; ring⟩
  · obtain ⟨m0, hm0⟩ : ∃ m, x 0 = 2 * m + 1 := ⟨x 0 / 2, by omega⟩
    obtain ⟨m1, hm1⟩ : ∃ m, x 1 = 2 * m + 1 := ⟨x 1 / 2, by omega⟩
    obtain ⟨m2, hm2⟩ : ∃ m, x 2 = 2 * m + 1 := ⟨x 2 / 2, by omega⟩
    exact ⟨m0 * g0 + m1 * g1 + m2 * g2 + h, by rw [hm0, hm1, hm2]; linear_combination 2 * hh⟩

/-- Integer form of `B = 4F*`: an integer vector is in B iff its dot product with every point of F is ≡ 0 mod 4. -/
theorem mem_B_iff_dual (x : Z3) : x ∈ B ↔ ∀ f ∈ F, (4 : ℤ) ∣ dotZ x f := by
  constructor
  · intro hx f hf; exact four_dvd_dot hx hf
  · intro h
    have h1 := h ![2, 2, 0] (by simp [mem_F])
    have h2 := h ![2, 0, 2] (by simp [mem_F])
    simp [dotZ] at h1 h2
    rw [mem_B]
    omega

/-- Integer form of `F = 4B*`. -/
theorem mem_F_iff_dual (f : Z3) : f ∈ F ↔ ∀ x ∈ B, (4 : ℤ) ∣ dotZ x f := by
  constructor
  · intro hf x hx; exact four_dvd_dot hx hf
  · intro h
    have h0 := h ![2, 0, 0] (by simp [mem_B])
    have h1 := h ![0, 2, 0] (by simp [mem_B])
    have h2 := h ![0, 0, 2] (by simp [mem_B])
    have h3 := h ![1, 1, 1] (by simp [mem_B])
    simp [dotZ] at h0 h1 h2 h3
    rw [mem_F]
    omega

lemma dotR_castZ (x y : Z3) : dotR (castZ x) (castZ y) = (dotZ x y : ℝ) := by
  simp [dotR, castZ, dotZ]

/-- **B = 4F\*** (Theorem 2), in ℝ³: `y ∈ 4F*` means `y/4 · f ∈ ℤ`, i.e. `y · f ∈ 4ℤ`, for every `f ∈ F`.
Such a `y` is an integer vector, and it lies in B. -/
theorem B_eq_four_dual_F (y : Fin 3 → ℝ) :
    (∀ f ∈ F, ∃ k : ℤ, dotR y (castZ f) = 4 * k) ↔ ∃ x ∈ B, y = castZ x := by
  constructor
  · intro h
    have hi : ∀ i : Fin 3, ∃ m : ℤ, y i = m := by
      intro i
      fin_cases i
      · obtain ⟨k, hk⟩ := h ![4, 0, 0] (by simp [mem_F])
        exact ⟨k, by simp [dotR, castZ] at hk ⊢; linarith⟩
      · obtain ⟨k, hk⟩ := h ![0, 4, 0] (by simp [mem_F])
        exact ⟨k, by simp [dotR, castZ] at hk ⊢; linarith⟩
      · obtain ⟨k, hk⟩ := h ![0, 0, 4] (by simp [mem_F])
        exact ⟨k, by simp [dotR, castZ] at hk ⊢; linarith⟩
    choose m hm using hi
    have hy : y = castZ m := by funext i; exact hm i
    refine ⟨m, ?_, hy⟩
    rw [mem_B_iff_dual]
    intro f hf
    obtain ⟨k, hk⟩ := h f hf
    rw [hy, dotR_castZ] at hk
    exact ⟨k, by exact_mod_cast hk⟩
  · rintro ⟨x, hx, rfl⟩ f hf
    obtain ⟨k, hk⟩ := four_dvd_dot hx hf
    exact ⟨k, by rw [dotR_castZ]; exact_mod_cast hk⟩

/-- **F = 4B\*** (Theorem 2), in ℝ³. -/
theorem F_eq_four_dual_B (y : Fin 3 → ℝ) :
    (∀ b ∈ B, ∃ k : ℤ, dotR (castZ b) y = 4 * k) ↔ ∃ f ∈ F, y = castZ f := by
  constructor
  · intro h
    have hi : ∀ i : Fin 3, ∃ m : ℤ, y i = m := by
      intro i
      fin_cases i
      · obtain ⟨k, hk⟩ := h ![2, 0, 0] (by simp [mem_B])
        exact ⟨2 * k, by push_cast; simp [dotR, castZ] at hk ⊢; linarith⟩
      · obtain ⟨k, hk⟩ := h ![0, 2, 0] (by simp [mem_B])
        exact ⟨2 * k, by push_cast; simp [dotR, castZ] at hk ⊢; linarith⟩
      · obtain ⟨k, hk⟩ := h ![0, 0, 2] (by simp [mem_B])
        exact ⟨2 * k, by push_cast; simp [dotR, castZ] at hk ⊢; linarith⟩
    choose m hm using hi
    have hy : y = castZ m := by funext i; exact hm i
    refine ⟨m, ?_, hy⟩
    rw [mem_F_iff_dual]
    intro x hx
    obtain ⟨k, hk⟩ := h x hx
    rw [hy, dotR_castZ] at hk
    exact ⟨k, by exact_mod_cast hk⟩
  · rintro ⟨f, hf, rfl⟩ b hb
    obtain ⟨k, hk⟩ := four_dvd_dot hb hf
    exact ⟨k, by rw [dotR_castZ]; exact_mod_cast hk⟩

/-! ### The two quotients: ℤ³/B ≃ (ℤ/2)², B/F ≃ ℤ/4 -/

/-- The parity map ℤ³ → (ℤ/2)², kernel B. -/
def parB : Z3 →+ ZMod 2 × ZMod 2 where
  toFun x := (((x 0 + x 1 : ℤ) : ZMod 2), ((x 1 + x 2 : ℤ) : ZMod 2))
  map_zero' := by simp
  map_add' x y := by
    simp only [Pi.add_apply, Int.cast_add, Prod.mk_add_mk]
    ext <;> simp only [] <;> ring

lemma parB_surj : Function.Surjective parB := by
  rintro ⟨a, b⟩
  refine ⟨![0, (a.val : ℤ), (b.val : ℤ) - (a.val : ℤ)], ?_⟩
  simp [parB]
  ring

lemma ker_parB : parB.ker = B := by
  ext x
  rw [AddMonoidHom.mem_ker, mem_B]
  simp only [parB, AddMonoidHom.coe_mk, ZeroHom.coe_mk, Prod.mk_eq_zero,
    ZMod.intCast_zmod_eq_zero_iff_dvd]
  push_cast
  omega

/-- **ℤ³/B ≃+ (ℤ/2)².** -/
noncomputable def quotB : (Z3 ⧸ B) ≃+ ZMod 2 × ZMod 2 :=
  (QuotientAddGroup.quotientAddEquivOfEq ker_parB.symm).trans
    (QuotientAddGroup.quotientKerEquivOfSurjective parB parB_surj)

/-- The coordinate-sum map B → ℤ/4, kernel F. -/
def sumF : B →+ ZMod 4 where
  toFun x := (((x : Z3) 0 + (x : Z3) 1 + (x : Z3) 2 : ℤ) : ZMod 4)
  map_zero' := by simp
  map_add' x y := by
    simp only [AddSubgroup.coe_add, Pi.add_apply, Int.cast_add]
    ring

lemma sumF_surj : Function.Surjective sumF := by
  intro a
  refine ⟨⟨(3 * a.val : ℤ) • d 0, B.zsmul_mem d0_mem_B_not_F.1 _⟩, ?_⟩
  simp only [sumF, AddMonoidHom.coe_mk, ZeroHom.coe_mk, d]
  simp
  have : ((3 * (a.val : ℤ) + 3 * a.val + 3 * a.val : ℤ) : ZMod 4) = a := by
    have h9 : (9 : ZMod 4) = 1 := by decide
    push_cast
    rw [ZMod.natCast_zmod_val]
    linear_combination a * h9
  simpa using this

lemma ker_sumF : sumF.ker = F.addSubgroupOf B := by
  ext ⟨x, hx⟩
  rw [AddMonoidHom.mem_ker, AddSubgroup.mem_addSubgroupOf, mem_F]
  rw [mem_B] at hx
  simp only [sumF, AddMonoidHom.coe_mk, ZeroHom.coe_mk, ZMod.intCast_zmod_eq_zero_iff_dvd]
  push_cast
  omega

/-- **B/F ≃+ ℤ/4.** -/
noncomputable def quotF : (B ⧸ F.addSubgroupOf B) ≃+ ZMod 4 :=
  (QuotientAddGroup.quotientAddEquivOfEq ker_sumF.symm).trans
    (QuotientAddGroup.quotientKerEquivOfSurjective sumF sumF_surj)

/-- (ℤ/2)² and ℤ/4 are not isomorphic: every element of the first has order ≤ 2. -/
theorem not_equiv_Z2sq_Z4 : IsEmpty (ZMod 2 × ZMod 2 ≃+ ZMod 4) := by
  refine ⟨fun e => ?_⟩
  have h : ∀ p : ZMod 2 × ZMod 2, p + p = 0 := by decide
  have h1 := e.map_add (e.symm 1) (e.symm 1)
  rw [h, map_zero, AddEquiv.apply_symm_apply] at h1
  exact absurd h1 (by decide)

/-- **Hence ℤ³/B and B/F are not isomorphic** (Proposition 4(a)). -/
theorem quotients_not_iso : IsEmpty ((Z3 ⧸ B) ≃+ (B ⧸ F.addSubgroupOf B)) :=
  ⟨fun e => not_equiv_Z2sq_Z4.false ((quotB.symm.trans e).trans quotF)⟩

/-- **No additive map of ℝ³ (in particular no linear map) carries the pair (ℤ³, B) onto (B, F)**
(Proposition 4(a)). Only two consequences of "onto" are used: `d₁` is the image of an integer point, and B is
mapped into F. Proof: if `L y = d₁` with `y ∈ ℤ³` then `2y ∈ B`, so `2d₁ = (2,2,2)` would lie in F; its coordinate
sum is 6. -/
theorem no_ladder_map (L : (Fin 3 → ℝ) →+ (Fin 3 → ℝ))
    (hZ : ∃ y : Z3, L (castZ y) = castZ (d 0))
    (hB : ∀ x ∈ B, ∃ f ∈ F, L (castZ x) = castZ f) : False := by
  obtain ⟨y, hy⟩ := hZ
  have h2y : (2 • y) ∈ B := by simp [mem_B]
  obtain ⟨f, hf, hLf⟩ := hB _ h2y
  have hc : castZ (2 • y) = castZ y + castZ y := by
    funext i; simp [castZ]; ring
  rw [hc, map_add, hy] at hLf
  have hf2 : f = 2 • d 0 := by
    funext i
    have := congrFun hLf i
    simp only [castZ, Pi.add_apply] at this
    have : (f i : ℝ) = ((2 • d 0) i : ℤ) := by simp; linarith
    exact_mod_cast this
  rw [hf2] at hf
  simp [mem_F, d] at hf

/-- The integer-map version of the same statement. -/
theorem no_ladder_map_int (L : Z3 →+ Z3) (hZ : ∃ y, L y = d 0) (hB : ∀ x ∈ B, L x ∈ F) : False := by
  obtain ⟨y, hy⟩ := hZ
  have h2y : (2 • y) ∈ B := by simp [mem_B]
  have := hB _ h2y
  rw [map_nsmul, hy] at this
  simp [mem_F, d] at this

/-! ### The Bain map -/

/-- The Bain map `M = [[1,1,0],[1,−1,0],[0,0,2]]`. -/
def bain (x : Z3) : Z3 := ![x 0 + x 1, x 0 - x 1, 2 * x 2]

/-- **The Bain map carries B onto F exactly** (Proposition 4(a)). -/
theorem bain_B_onto_F : (∀ x ∈ B, bain x ∈ F) ∧ (∀ f ∈ F, ∃ x ∈ B, bain x = f) := by
  constructor
  · intro x hx
    rw [mem_B] at hx
    simp [mem_F, bain]
    omega
  · intro f hf
    rw [mem_F] at hf
    refine ⟨![(f 0 + f 1) / 2, (f 0 - f 1) / 2, f 2 / 2], ?_, ?_⟩
    · simp [mem_B]; omega
    · funext i; fin_cases i <;> simp [bain] <;> omega

/-- …but not ℤ³ onto B: `M e₁ = (1,1,0) ∉ B`. -/
theorem bain_Z3_not_B : bain ![1, 0, 0] ∉ B := by simp [bain, mem_B]

end HeptahedraLadder
