module

public import Mathlib
public import HeptahedraLadder.FaceToFace
public import HeptahedraLadder.QSymm

@[expose] public section

/-!
# Uncountably many free-diagonal tilings, also up to congruence (Proposition 2 of "From Cube to C60")

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 2, Proposition 2: "Cutting each cube of the cube
tiling along any one of its four body diagonals, independently, gives a tiling by directly congruent copies of Q:
4 choices per cube, uncountably many tilings, and uncountably many up to congruence."

The free-diagonal tilings are those of `FaceToFace` (`F2F.tile σ`, `σ : ℤ³ → Diag`). A tiling is its set of tiles
`tiles σ`; two tilings are **congruent** when an isometry `x ↦ A x + t` (`A` orthogonal) maps the tiles of the first
onto the tiles of the second (`Congruent`).

* `piece_true_eq_halfZ`, `piece_false_eq_halfZ`, `piece_directly_congruent`: every tile is a half of its cube,
  directly congruent to `Q`;
* `four_choices`: the four diagonals give four different cuts of each cube;
* `tiles_injective`, `tilings_uncountable`: different choices give different tilings, and there are uncountably
  many;
* `congruent_class_countable`: each tiling is congruent to only countably many others. The proof: an isometry
  that maps one tile of a free-diagonal tiling onto a tile of another is one of finitely many for each target tile
  (the target and the source are both copies of `Q`, and `Q` has only its six symmetries, `symm_Q_eq_perm`); there
  are countably many target tiles; and the isometry determines the image tiling;
* `uncountable_up_to_congruence`: **no countable set of free-diagonal tilings contains a congruent copy of every
  free-diagonal tiling**.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder
namespace F2F

open Set Matrix

/-! ### Each tile is a half of its cube -/

lemma coord_u {l c : ℤ} (hc : c = 0 ∨ c = 1) {a : ℝ} (ha : (l : ℝ) ≤ a ∧ a ≤ l + 1) :
    (1 - 2 * (c : ℝ)) * (a - (l + 1 / 2)) = |a - ((l : ℝ) + c)| - 1 / 2 := by
  rcases hc with rfl | rfl
  · push_cast; rw [abs_of_nonneg (by linarith)]; ring
  · push_cast; rw [abs_of_nonpos (by linarith)]; ring

lemma corner_isCorner (k : Z3) (d : Diag) : IsCorner k (k + corner d) := by
  intro i; rcases corner_01 d i with h | h <;> simp [h]

lemma corner_opp (k : Z3) (d : Diag) (i : Fin 3) :
    (k + corner d) i + (k + (one3 - corner d)) i = 2 * k i + 1 := by
  simp only [Pi.add_apply, Pi.sub_apply, one3_apply]; ring

lemma phi_eq_l1 {k : Z3} {d : Diag} {x : R3} (hx : x ∈ cube k) :
    phi k d x = (|x 0 - (k + corner d) 0| + |x 1 - (k + corner d) 1| + |x 2 - (k + corner d) 2|) - 3 / 2 := by
  have e := fun j => coord_u (corner_01 d j) (hx j)
  simp only [phi, u, Fin.sum_univ_three, Pi.add_apply, Int.cast_add]
  rw [e 0, e 1, e 2]; ring

/-- The tile on the side `true` of the cut is the half of the cube at the diagonal's end `k + corner d`. -/
theorem piece_true_eq_halfZ (k : Z3) (d : Diag) : piece k d true = halfZ k (k + corner d) := by
  ext x
  simp only [piece, halfZ, Set.mem_inter_iff, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨hx, h⟩
    refine ⟨hx, ?_⟩
    rw [phi_eq_l1 hx] at h; simp only [sg, if_true] at h; push_cast at h ⊢; linarith
  · rintro ⟨hx, h⟩
    refine ⟨hx, ?_⟩
    rw [phi_eq_l1 hx]; simp only [sg, if_true]; push_cast at h ⊢; linarith

/-- The tile on the side `false` is the half at the other end `k + (1 − corner d)`. -/
theorem piece_false_eq_halfZ (k : Z3) (d : Diag) : piece k d false = halfZ k (k + (one3 - corner d)) := by
  ext x
  simp only [piece, halfZ, Set.mem_inter_iff, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨hx, h⟩
    refine ⟨hx, ?_⟩
    have hs := l1_sum (corner_isCorner k d) (corner_opp k d) hx
    rw [phi_eq_l1 hx] at h; simp only [sg, Bool.false_eq_true, if_false, one_mul] at h; linarith
  · rintro ⟨hx, h⟩
    refine ⟨hx, ?_⟩
    have hs := l1_sum (corner_isCorner k d) (corner_opp k d) hx
    rw [phi_eq_l1 hx]; simp only [sg, Bool.false_eq_true, if_false, one_mul]; linarith

lemma opp_isCorner (k : Z3) (d : Diag) : IsCorner k (k + (one3 - corner d)) := by
  intro i; rcases corner_01 d i with h | h <;> simp [h]

/-- **Every tile of every free-diagonal tiling is directly congruent to `Q`.** -/
theorem piece_directly_congruent (k : Z3) (d : Diag) (b : Bool) :
    ∃ (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3), A.transpose * A = 1 ∧ A.det = 1 ∧
      (fun x => A *ᵥ x + t) '' Q = piece k d b := by
  cases b
  · obtain ⟨A, h1, h2, h3⟩ := half_directly_congruent (opp_isCorner k d)
    exact ⟨A, _, h1, h2, by rw [h3, piece_false_eq_halfZ]⟩
  · obtain ⟨A, h1, h2, h3⟩ := half_directly_congruent (corner_isCorner k d)
    exact ⟨A, _, h1, h2, by rw [h3, piece_true_eq_halfZ]⟩

/-! ### A tile determines its cube and its diagonal -/

/-- The corner `c ∈ {0,1}³` of a cube, from a Boolean vector. -/
def cZ (c : Fin 3 → Bool) : Z3 := fun j => if c j then 1 else 0

/-- Twice the value of the cut function at the corner `k + cZ c` (an integer). -/
def N (d : Diag) (c : Fin 3 → Bool) : ℤ := ∑ j, (1 - 2 * corner d j) * (2 * cZ c j - 1)

/-- The sign of a side, as an integer. -/
def sgZ (b : Bool) : ℤ := if b then -1 else 1

/-- **A finite check**: the corners of the cube on the side of a cut determine the diagonal. -/
theorem corners_determine : ∀ (d d' : Diag) (b b' : Bool),
    (∀ c : Fin 3 → Bool, (0 ≤ sgZ b * N d c ↔ 0 ≤ sgZ b' * N d' c)) → d = d' := by decide

lemma castZ_cZ_mem (k : Z3) (c : Fin 3 → Bool) : castZ (k + cZ c) ∈ cube k := by
  intro j; simp only [castZ, Pi.add_apply, cZ]; split_ifs <;> push_cast <;> constructor <;> linarith

lemma corner_mem_iff (k : Z3) (d : Diag) (b : Bool) (c : Fin 3 → Bool) :
    castZ (k + cZ c) ∈ piece k d b ↔ 0 ≤ sgZ b * N d c := by
  have hphi : phi k d (castZ (k + cZ c)) = (N d c : ℝ) / 2 := by
    simp only [phi, u, N, castZ, Pi.add_apply, Fin.sum_univ_three]
    push_cast; ring
  have hsg : sg b = (sgZ b : ℝ) := by cases b <;> simp [sg, sgZ]
  simp only [piece, Set.mem_ofPred_eq, castZ_cZ_mem k c, true_and, hphi, hsg]
  constructor
  · intro h; have : (0 : ℝ) ≤ ((sgZ b * N d c : ℤ) : ℝ) := by push_cast; linarith
    exact_mod_cast this
  · intro h; have : (0 : ℝ) ≤ ((sgZ b * N d c : ℤ) : ℝ) := by exact_mod_cast h
    push_cast at this; linarith

/-- The centre of the cube lies in both of its tiles. -/
lemma centre_mem (k : Z3) (d : Diag) (b : Bool) : (fun j => (k j : ℝ) + 1 / 2) ∈ piece k d b := by
  refine ⟨fun j => ⟨by linarith, by linarith⟩, ?_⟩
  simp [phi]

lemma cube_of_centre {k k' : Z3} (h : (fun j => (k j : ℝ) + 1 / 2) ∈ cube k') : k = k' := by
  funext j
  have h1 := (h j).1; have h2 := (h j).2
  have a : (k' j : ℝ) < k j + 1 := by linarith
  have b : (k j : ℝ) < k' j + 1 := by linarith
  have a' : k' j < k j + 1 := by exact_mod_cast a
  have b' : k j < k' j + 1 := by exact_mod_cast b
  omega

/-- **A tile determines its cube and its diagonal.** -/
theorem piece_det {k k' : Z3} {d d' : Diag} {b b' : Bool} (h : piece k d b = piece k' d' b') :
    k = k' ∧ d = d' := by
  have hk : k = k' := cube_of_centre ((h ▸ centre_mem k d b : _ ∈ piece k' d' b').1)
  subst hk
  refine ⟨rfl, corners_determine d d' b b' fun c => ?_⟩
  rw [← corner_mem_iff, ← corner_mem_iff, h]

/-- **Four choices per cube**: the four body diagonals cut each cube in four different ways. -/
theorem four_choices (k : Z3) : Function.Injective fun d : Diag => piece k d true :=
  fun _ _ h => (piece_det h).2

/-! ### Uncountably many tilings -/

/-- The tiling with diagonal choice `σ`, as its set of tiles. -/
def tiles (σ : Z3 → Diag) : Set (Set R3) := Set.range (tile σ)

/-- **Different choices give different tilings.** -/
theorem tiles_injective : Function.Injective tiles := by
  intro σ σ' h
  funext k
  have hm : tile σ (k, true) ∈ tiles σ' := h ▸ Set.mem_range_self (k, true)
  obtain ⟨⟨k', b'⟩, hk'⟩ := hm
  obtain ⟨e1, e2⟩ := piece_det hk'
  simp only at e1 e2
  subst e1; exact e2.symm

lemma not_countable_choices : ¬ (Set.univ : Set (Z3 → Diag)).Countable := by
  intro hc
  classical
  haveI : Countable (Z3 → Diag) := Set.countable_univ_iff.mp hc
  obtain ⟨f, hf⟩ := exists_surjective_nat (Z3 → Diag)
  let g : (Z3 → Diag) → Set ℕ := fun σ => {n | σ (fun j => if j = 0 then (n : ℤ) else 0) = 0}
  have hg : Function.Surjective g := by
    intro S
    refine ⟨fun z => if (z 0).toNat ∈ S then 0 else 1, ?_⟩
    ext n
    by_cases h : n ∈ S <;> simp [g, h]
  exact Function.cantor_surjective (g ∘ f) (hg.comp hf)

/-- **There are uncountably many free-diagonal tilings.** -/
theorem tilings_uncountable : ¬ (Set.range tiles).Countable := by
  intro hc
  apply not_countable_choices
  exact Set.MapsTo.countable_of_injOn (fun σ _ => Set.mem_range_self σ) tiles_injective.injOn hc

/-! ### Uncountably many up to congruence -/

/-- **Congruent tilings**: an isometry `x ↦ A x + t` (`A` orthogonal) maps the tiles of `σ` onto the tiles of
`σ'`. -/
def Congruent (σ σ' : Z3 → Diag) : Prop :=
  ∃ (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3), A.transpose * A = 1 ∧
    (fun T => (fun x => A *ᵥ x + t) '' T) '' tiles σ = tiles σ'

lemma orth_comm {A : Matrix (Fin 3) (Fin 3) ℝ} (hA : A.transpose * A = 1) : A * A.transpose = 1 :=
  mul_eq_one_comm.mp hA

/-- The isometries mapping one copy of `Q` onto another are finitely many. -/
theorem finite_isos (A₀ A₁ : Matrix (Fin 3) (Fin 3) ℝ) (t₀ t₁ : R3) (h₀ : A₀.transpose * A₀ = 1)
    (h₁ : A₁.transpose * A₁ = 1) :
    {g : R3 → R3 | ∃ (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3), A.transpose * A = 1 ∧ g = (fun x => A *ᵥ x + t) ∧
      g '' ((fun x => A₀ *ᵥ x + t₀) '' Q) = (fun x => A₁ *ᵥ x + t₁) '' Q}.Finite := by
  let F : Equiv.Perm (Fin 3) → R3 → R3 := fun π y => A₁ *ᵥ ((A₀.transpose *ᵥ (y - t₀)) ∘ π) + t₁
  refine (Set.finite_range F).subset ?_
  rintro g ⟨A, t, hA, rfl, hg⟩
  -- the composite `h₁⁻¹ ∘ g ∘ h₀` is a symmetry of `Q`
  set B := A₁.transpose * A * A₀ with hB
  set c := A₁.transpose *ᵥ (A *ᵥ t₀ + t - t₁) with hc
  have hBo : B.transpose * B = 1 := by
    simp only [hB, Matrix.transpose_mul, Matrix.transpose_transpose]
    rw [show A₀ᵀ * (Aᵀ * A₁) * (A₁ᵀ * A * A₀) = A₀ᵀ * (Aᵀ * (A₁ * A₁ᵀ) * A) * A₀ by
      simp only [Matrix.mul_assoc]]
    rw [orth_comm h₁, Matrix.mul_one, hA, Matrix.mul_one, h₀]
  have hcomp : ∀ x, B *ᵥ x + c = A₁.transpose *ᵥ ((A *ᵥ (A₀ *ᵥ x + t₀) + t) - t₁) := by
    intro x
    simp only [hB, hc, Matrix.mulVec_add, Matrix.mulVec_sub, Matrix.mulVec_mulVec, Matrix.mul_assoc]
    abel
  have hsym : (fun x => B *ᵥ x + c) '' Q = Q := by
    have : (fun x => B *ᵥ x + c) = (fun y => A₁.transpose *ᵥ (y - t₁)) ∘ (fun x => A *ᵥ x + t) ∘
        (fun x => A₀ *ᵥ x + t₀) := by
      funext x; simp only [Function.comp_apply, hcomp]
    rw [this, Set.image_comp, Set.image_comp, hg, ← Set.image_comp]
    convert Set.image_id Q using 2
    funext x
    simp only [Function.comp_apply, add_sub_cancel_right, Matrix.mulVec_mulVec, h₁, Matrix.one_mulVec, id]
  obtain ⟨π, hπ⟩ := symm_Q_eq_perm B c hBo hsym
  refine ⟨π, funext fun y => ?_⟩
  -- `g y = h₁ ((h₀⁻¹ y) ∘ π)`
  have hy : A₀ *ᵥ (A₀.transpose *ᵥ (y - t₀)) + t₀ = y := by
    rw [Matrix.mulVec_mulVec, orth_comm h₀, Matrix.one_mulVec, sub_add_cancel]
  have := hπ (A₀.transpose *ᵥ (y - t₀))
  rw [hcomp, hy] at this
  simp only [F, ← this, Matrix.mulVec_mulVec, orth_comm h₁, Matrix.one_mulVec, sub_add_cancel]

/-- **Each free-diagonal tiling is congruent to only countably many free-diagonal tilings.** -/
theorem congruent_class_countable (σ' : Z3 → Diag) : {σ | Congruent σ' σ}.Countable := by
  obtain ⟨A₀, t₀, h₀, -, e₀⟩ := piece_directly_congruent 0 (σ' 0) true
  -- the isometries mapping the tile `(0, true)` of `σ'` onto some tile
  let G : Z3 × Diag × Bool → Set (R3 → R3) := fun τ =>
    {g | ∃ (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3), A.transpose * A = 1 ∧ g = (fun x => A *ᵥ x + t) ∧
      g '' piece 0 (σ' 0) true = piece τ.1 τ.2.1 τ.2.2}
  have hG : ∀ τ, (G τ).Finite := by
    intro τ
    obtain ⟨A₁, t₁, h₁, -, e₁⟩ := piece_directly_congruent τ.1 τ.2.1 τ.2.2
    have := finite_isos A₀ A₁ t₀ t₁ h₀ h₁
    simp only [e₀, e₁] at this
    exact this
  have hsub : {σ | Congruent σ' σ} ⊆
      ⋃ τ, ⋃ g ∈ G τ, {σ | tiles σ = (fun T => g '' T) '' tiles σ'} := by
    rintro σ ⟨A, t, hA, hT⟩
    have hm : (fun x => A *ᵥ x + t) '' tile σ' (0, true) ∈ tiles σ :=
      hT ▸ Set.mem_image_of_mem _ (Set.mem_range_self (0, true))
    obtain ⟨⟨k, b⟩, hk⟩ := hm
    simp only [Set.mem_iUnion]
    exact ⟨(k, σ k, b), _, ⟨A, t, hA, rfl, hk.symm⟩, hT.symm⟩
  refine Set.Countable.mono hsub (Set.countable_iUnion fun τ => ?_)
  refine (hG τ).countable.biUnion fun g _ => ?_
  refine Set.Subsingleton.countable ?_
  intro σ₁ h₁ σ₂ h₂
  exact tiles_injective (h₁.trans h₂.symm)

/-- **Proposition 2: uncountably many free-diagonal tilings up to congruence**: for every countable set `S` of
free-diagonal tilings there is a free-diagonal tiling congruent to none of them. -/
theorem uncountable_up_to_congruence (S : Set (Z3 → Diag)) (hS : S.Countable) :
    ∃ σ, ∀ σ' ∈ S, ¬ Congruent σ' σ := by
  have hc : (⋃ σ' ∈ S, {σ | Congruent σ' σ}).Countable :=
    hS.biUnion fun σ' _ => congruent_class_countable σ'
  by_contra hne
  push Not at hne
  apply not_countable_choices
  refine hc.mono fun σ _ => ?_
  obtain ⟨σ', h1, h2⟩ := hne σ
  exact Set.mem_biUnion h1 h2

end F2F
end HeptahedraLadder
