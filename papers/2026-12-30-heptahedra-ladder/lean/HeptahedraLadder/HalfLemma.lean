module

public import Mathlib
public import HeptahedraLadder.Q5Core

@[expose] public section

/-!
# Lemma (i) of Theorem 3: a convex partner making a parallelepiped is the point reflection

DICTO, *From Cube to C60* (draft of 30 December 2026), proof of Theorem 3, (i): "Lemma (exact, all four pieces): if
P ∪ P′ is a parallelepiped R, with P, P′ convex and interiors disjoint, then P = R ∩ (a half-space). A seven-faced
P keeps all six faces of R, three parallel pairs; each piece has exactly three parallel pairs (pentagon i with
triangle i) and its hexagon is parallel to no face (checked). So the cut is the hexagon, R is the parallelepiped of
#126, and the partner is the point reflection".

General facet theory is replaced by the explicit faces of the half-cube `Q`, to which every piece is affinely
equivalent (`piece_eq_image`): its seven face planes `nQ k · y ≤ cQ k` (`Q_eq_facets`), with a point `zQ k` inside
each face. The proof:
1. if `P′` has empty interior, `R ⊆ Q` and `R = Q`, which is impossible (a parallelepiped is centrally symmetric,
   `Q` is not);
2. otherwise the interiors are separated by a plane `f = u` (Hahn–Banach), and the part of `R` with `f < u` lies
   in `Q`;
3. at the point `zQ k` of each face of `Q` one of the seven constraints of `R ∩ {f ≤ u}` is tight, and it is a
   positive multiple of the face's constraint (`facet_grad`: test points round `zQ k`); the seven faces of `Q` and
   the seven constraints match one to one;
4. the constraints of `R` come in opposite pairs, and only the six square-cube faces of `Q` do; so `f = u` is the
   hexagon plane and `R` is the unit cube;
5. hence `P′` is the closure of the cube minus `Q`: `P′ = Qbar`, the point reflection `y ↦ 𝟙 − y` of `Q`.

`half_lemma_affine` transports this to every affine image of `Q`, so to every piece and every placed copy of a
piece (the tiles of Theorem 3). Tiles are closed sets; the lemma needs `P′` closed (for a convex set that is not
closed the conclusion holds for its closure).

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set Matrix Filter Topology

/-- The unit cube. -/
def unitCube : Set R3 := {u | ∀ i, 0 ≤ u i ∧ u i ≤ 1}

/-- A parallelepiped: the image of the unit cube under an invertible affine map. -/
def IsParallelepiped (R : Set R3) : Prop :=
  ∃ M : Matrix (Fin 3) (Fin 3) ℝ, M.det ≠ 0 ∧ ∃ r : R3, R = (fun u => M *ᵥ u + r) '' unitCube

/-- The other half of the unit cube: `Qbar = {y ∈ [0,1]³ : y₀ + y₁ + y₂ ≥ 3/2} = 𝟙 − Q`. -/
def Qbar : Set R3 := {y | (∀ i, 0 ≤ y i ∧ y i ≤ 1) ∧ 3 / 2 ≤ y 0 + y 1 + y 2}

lemma Qbar_eq : Qbar = (fun y => (fun _ => (1 : ℝ)) - y) '' Q := by
  ext y; constructor
  · rintro ⟨hb, hs⟩
    refine ⟨(fun _ => 1) - y, ⟨fun i => ⟨by simp; linarith [(hb i).2], by simp; linarith [(hb i).1]⟩, ?_⟩, by simp⟩
    simp; linarith
  · rintro ⟨x, ⟨hb, hs⟩, rfl⟩
    refine ⟨fun i => ⟨by simp; linarith [(hb i).2], by simp; linarith [(hb i).1]⟩, ?_⟩
    simp; linarith

/-! ### Faces of `Q` -/

def e3 (i : Fin 3) : R3 := Pi.single i 1
def one3 : R3 := fun _ => 1

/-- Outward normals of the seven faces of `Q`: `y_i ≥ 0` (`k = i`), `y_i ≤ 1` (`k = 3 + i`), the hexagon. -/
def nQ : Fin 7 → R3 := ![-e3 0, -e3 1, -e3 2, e3 0, e3 1, e3 2, one3]
noncomputable def cQ : Fin 7 → ℝ := ![0, 0, 0, 1, 1, 1, 3 / 2]

/-- A point inside each face. -/
noncomputable def zQ : Fin 7 → R3 :=
  ![![0, 1 / 4, 1 / 4], ![1 / 4, 0, 1 / 4], ![1 / 4, 1 / 4, 0], ![1, 1 / 8, 1 / 8], ![1 / 8, 1, 1 / 8],
    ![1 / 8, 1 / 8, 1], ![1 / 2, 1 / 2, 1 / 2]]

lemma dotR_nQ (k : Fin 7) (y : R3) : dotR (nQ k) y =
    ![-y 0, -y 1, -y 2, y 0, y 1, y 2, y 0 + y 1 + y 2] k := by
  fin_cases k <;> simp [nQ, dotR, e3, one3]

theorem Q_eq_facets : Q = {y | ∀ k, dotR (nQ k) y ≤ cQ k} := by
  ext y; simp only [Q, mem_setOf_eq, dotR_nQ]
  constructor
  · rintro ⟨hb, hs⟩ k
    have := hb 0; have := hb 1; have := hb 2
    fin_cases k <;> simp [cQ] <;> linarith
  · intro h
    have h0 := h 0; have h1 := h 1; have h2 := h 2; have h3 := h 3; have h4 := h 4; have h5 := h 5
    have h6 := h 6
    simp [cQ] at h0 h1 h2 h3 h4 h5 h6
    refine ⟨fun i => ?_, h6⟩
    fin_cases i <;> simp <;> constructor <;> linarith

lemma zQ_mem (k : Fin 7) : zQ k ∈ Q := by
  refine ⟨fun i => ?_, ?_⟩ <;> fin_cases k <;> (try fin_cases i) <;> simp [zQ] <;> norm_num

lemma zQ_tight (k : Fin 7) : dotR (nQ k) (zQ k) = cQ k := by
  fin_cases k <;> simp [dotR_nQ, zQ, cQ] <;> norm_num

/-- Pushing out of a face leaves `Q`. -/
lemma zQ_out (k : Fin 7) {δ : ℝ} (hδ : 0 < δ) : zQ k + δ • nQ k ∉ Q := by
  intro h
  rw [Q_eq_facets] at h
  have := h k
  rw [show dotR (nQ k) (zQ k + δ • nQ k) = dotR (nQ k) (zQ k) + δ * dotR (nQ k) (nQ k) by
    simp only [dotR, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring, zQ_tight] at this
  have hp : 0 < dotR (nQ k) (nQ k) := by fin_cases k <;> simp [nQ, dotR, e3, one3] <;> norm_num
  nlinarith

lemma dotR_smul_left (c : ℝ) (x y : R3) : dotR (c • x) y = c * dotR x y := by
  simp only [dotR, Pi.smul_apply, smul_eq_mul]; ring

lemma dotR_add_smul (w x v : R3) (δ : ℝ) : dotR w (x + δ • v) = dotR w x + δ * dotR w v := by
  simp only [dotR, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring

/-- **A linear functional bounded on `Q` and tight at the point of face `k` is a non-negative multiple of the face
normal.** -/
theorem facet_grad (k : Fin 7) {w : R3} {b : ℝ} (hle : ∀ y ∈ Q, dotR w y ≤ b) (ht : dotR w (zQ k) = b) :
    ∃ μ : ℝ, 0 ≤ μ ∧ w = μ • nQ k := by
  have test : ∀ v : R3, zQ k + (1 / 16 : ℝ) • v ∈ Q → dotR w v ≤ 0 := by
    intro v hv
    have := hle _ hv
    rw [dotR_add_smul, ht] at this; linarith
  have t := fun v (h : zQ k + (1 / 16 : ℝ) • v ∈ Q) => test v h
  have mem : ∀ v : R3, (∀ i, 0 ≤ (zQ k + (1 / 16 : ℝ) • v) i ∧ (zQ k + (1 / 16 : ℝ) • v) i ≤ 1) →
      (zQ k + (1 / 16 : ℝ) • v) 0 + (zQ k + (1 / 16 : ℝ) • v) 1 + (zQ k + (1 / 16 : ℝ) • v) 2 ≤ 3 / 2 →
      dotR w v ≤ 0 := fun v h1 h2 => t v ⟨h1, h2⟩
  have c : ∀ a b c : ℝ, dotR w ![a, b, c] = w 0 * a + w 1 * b + w 2 * c := by
    intro a b c; simp [dotR]; try ring
  fin_cases k
  · -- y₀ ≥ 0: test ±e₁, ±e₂, +e₀
    have p1 := mem ![0, 1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p2 := mem ![0, -1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p3 := mem ![0, 0, 1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p4 := mem ![0, 0, -1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p5 := mem ![1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    rw [c] at p1 p2 p3 p4 p5
    refine ⟨-w 0, by linarith, ?_⟩
    funext i; fin_cases i <;> simp [nQ, e3] <;> linarith
  · have p1 := mem ![1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p2 := mem ![-1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p3 := mem ![0, 0, 1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p4 := mem ![0, 0, -1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p5 := mem ![0, 1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    rw [c] at p1 p2 p3 p4 p5
    refine ⟨-w 1, by linarith, ?_⟩
    funext i; fin_cases i <;> simp [nQ, e3] <;> linarith
  · have p1 := mem ![1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p2 := mem ![-1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p3 := mem ![0, 1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p4 := mem ![0, -1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p5 := mem ![0, 0, 1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    rw [c] at p1 p2 p3 p4 p5
    refine ⟨-w 2, by linarith, ?_⟩
    funext i; fin_cases i <;> simp [nQ, e3] <;> linarith
  · have p1 := mem ![0, 1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p2 := mem ![0, -1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p3 := mem ![0, 0, 1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p4 := mem ![0, 0, -1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p5 := mem ![-1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    rw [c] at p1 p2 p3 p4 p5
    refine ⟨w 0, by linarith, ?_⟩
    funext i; fin_cases i <;> simp [nQ, e3] <;> linarith
  · have p1 := mem ![1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p2 := mem ![-1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p3 := mem ![0, 0, 1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p4 := mem ![0, 0, -1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p5 := mem ![0, -1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    rw [c] at p1 p2 p3 p4 p5
    refine ⟨w 1, by linarith, ?_⟩
    funext i; fin_cases i <;> simp [nQ, e3] <;> linarith
  · have p1 := mem ![1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p2 := mem ![-1, 0, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p3 := mem ![0, 1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p4 := mem ![0, -1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p5 := mem ![0, 0, -1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    rw [c] at p1 p2 p3 p4 p5
    refine ⟨w 2, by linarith, ?_⟩
    funext i; fin_cases i <;> simp [nQ, e3] <;> linarith
  · have p1 := mem ![1, -1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p2 := mem ![-1, 1, 0] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p3 := mem ![0, 1, -1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p4 := mem ![0, -1, 1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    have p5 := mem ![-1, -1, -1] (fun i => by fin_cases i <;> simp [zQ] <;> norm_num) (by simp [zQ]; norm_num)
    rw [c] at p1 p2 p3 p4 p5
    refine ⟨w 0, by linarith, ?_⟩
    funext i; fin_cases i <;> simp [nQ, one3] <;> linarith

/-- Two different faces of `Q` have normals that are not positive multiples of each other. -/
lemma nQ_not_pos_parallel {k k' : Fin 7} (hk : k ≠ k') {μ μ' : ℝ} (hμ : 0 < μ) (hμ' : 0 < μ') :
    μ • nQ k ≠ μ' • nQ k' := by
  intro h
  have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
  fin_cases k <;> fin_cases k' <;> simp [nQ, e3, one3] at h0 h1 h2 hk <;> linarith

/-- No face normal of `Q` is a negative multiple of the hexagon's normal. -/
lemma nQ_not_neg_one {k : Fin 7} {μ μ' : ℝ} (hμ : 0 < μ) (hμ' : 0 < μ') : μ' • nQ k ≠ -(μ • one3) := by
  intro h
  have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
  fin_cases k <;> simp [nQ, e3, one3] at h0 h1 h2 <;> linarith

/-! ### Small facts about `Q` -/

lemma Q_convex : Convex ℝ Q := by
  intro x ⟨hx, sx⟩ y ⟨hy, sy⟩ a b ha hb hab
  refine ⟨fun i => ?_, ?_⟩
  · have := hx i; have := hy i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    constructor
    · nlinarith [mul_nonneg ha (hx i).1, mul_nonneg hb (hy i).1]
    · nlinarith [mul_nonneg ha (sub_nonneg.2 (hx i).2), mul_nonneg hb (sub_nonneg.2 (hy i).2)]
  · simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    nlinarith [mul_nonneg ha (sub_nonneg.2 sx), mul_nonneg hb (sub_nonneg.2 sy)]

lemma Q_closed : IsClosed Q := by
  rw [Q_eq_facets, setOf_forall]
  exact isClosed_iInter fun k => isClosed_le (by unfold dotR; fun_prop) continuous_const

/-- The open part of `Q`. -/
def Qo : Set R3 := {y | (∀ i, 0 < y i ∧ y i < 1) ∧ y 0 + y 1 + y 2 < 3 / 2}

lemma Qo_open : IsOpen Qo := by
  have : Qo = (⋂ i, {y : R3 | 0 < y i} ∩ {y | y i < 1}) ∩ {y | y 0 + y 1 + y 2 < 3 / 2} := by
    ext y; simp [Qo]
  rw [this]
  refine IsOpen.inter (isOpen_iInter_of_finite fun i => ?_) (isOpen_lt (by fun_prop) continuous_const)
  exact (isOpen_lt continuous_const (continuous_apply i)).inter (isOpen_lt (continuous_apply i) continuous_const)

lemma Qo_sub : Qo ⊆ Q := fun y ⟨h, s⟩ => ⟨fun i => ⟨(h i).1.le, (h i).2.le⟩, s.le⟩

noncomputable def q0 : R3 := fun _ => 1 / 4

lemma q0_Qo : q0 ∈ Qo := ⟨fun i => by simp [q0]; norm_num, by simp [q0]; norm_num⟩

/-- Pulling a point of `Q` toward `q0` enters the open part. -/
lemma pull_Qo {y : R3} (hy : y ∈ Q) {t : ℝ} (ht : 0 < t) (ht1 : t ≤ 1) : y + t • (q0 - y) ∈ Qo := by
  obtain ⟨hb, hs⟩ := hy
  refine ⟨fun i => ?_, ?_⟩
  · have := hb i; simp only [Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul, q0]
    constructor <;> nlinarith [mul_nonneg (sub_nonneg.2 ht1) (hb i).1, mul_nonneg (sub_nonneg.2 ht1) (sub_nonneg.2 (hb i).2)]
  · simp only [Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul, q0]
    nlinarith [mul_nonneg (sub_nonneg.2 ht1) (sub_nonneg.2 hs)]

/-- A closed set containing `x + t d` for all `t ∈ (0, 1]` contains `x`. -/
lemma mem_of_ray {S : Set R3} (hS : IsClosed S) {x d : R3} (h : ∀ t : ℝ, 0 < t → t ≤ 1 → x + t • d ∈ S) :
    x ∈ S := by
  have ht : Tendsto (fun t : ℝ => x + t • d) (𝓝[>] 0) (𝓝 x) := by
    have : Tendsto (fun t : ℝ => x + t • d) (𝓝 0) (𝓝 (x + (0 : ℝ) • d)) :=
      ((continuous_const.add (continuous_id.smul continuous_const)).tendsto 0)
    rw [zero_smul, add_zero] at this
    exact this.mono_left nhdsWithin_le_nhds
  apply hS.mem_of_tendsto ht
  filter_upwards [Ioo_mem_nhdsGT (show (0 : ℝ) < 1 by norm_num)] with t ⟨h0, h1⟩
  exact h t h0 h1.le

lemma Q_sub_closure_Qo {y : R3} (hy : y ∈ Q) {S : Set R3} (hS : IsClosed S) (h : Qo ⊆ S) : y ∈ S :=
  mem_of_ray hS fun t h0 h1 => h (pull_Qo hy h0 h1)

/-- A linear functional on ℝ³ is a dot product. -/
lemma clm_eq_dot (f : R3 →L[ℝ] ℝ) (y : R3) : f y = dotR (fun i => f (e3 i)) y := by
  have : y = y 0 • e3 0 + y 1 • e3 1 + y 2 • e3 2 := by
    funext i; fin_cases i <;> simp [e3]
  conv_lhs => rw [this]
  simp only [map_add, map_smul, smul_eq_mul, dotR]; ring

/-! ### The lemma for `Q` -/

/-- **Lemma (i) for the half-cube**: if `Q ∪ P′` is a parallelepiped, `P′` closed and convex, and the interiors of
`Q` and `P′` are disjoint, then `P′` is the other half `Qbar` of the unit cube. -/
theorem half_lemma_Q {P' : Set R3} (hcl : IsClosed P') (hcv : Convex ℝ P')
    (hdis : Disjoint (interior Q) (interior P')) (hpar : IsParallelepiped (Q ∪ P')) : P' = Qbar := by
  obtain ⟨M, hM, r, hR⟩ := hpar
  set R := Q ∪ P' with hRdef
  have hMu : IsUnit M.det := isUnit_iff_ne_zero.mpr hM
  set Mi := M⁻¹
  -- membership in R through the rows of M⁻¹
  set m : Fin 3 → R3 := fun i j => Mi i j
  set β : R3 := Mi *ᵥ r
  have row : ∀ i y, (Mi *ᵥ (y - r)) i = dotR (m i) y - β i := by
    intro i y; simp only [Matrix.mulVec_sub, Pi.sub_apply, β, m, dotR, Matrix.mulVec, dotProduct,
      Fin.sum_univ_three]
    ring
  have memR : ∀ y, y ∈ R ↔ ∀ i, 0 ≤ dotR (m i) y - β i ∧ dotR (m i) y - β i ≤ 1 := by
    intro y; rw [hR]
    constructor
    · rintro ⟨u, hu, rfl⟩ i
      rw [← row]
      simp only [add_sub_cancel_right, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul M hMu, Matrix.one_mulVec, Mi]
      exact hu i
    · intro h
      refine ⟨Mi *ᵥ (y - r), fun i => by rw [row]; exact h i, ?_⟩
      simp only [Mi, Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv M hMu, Matrix.one_mulVec, sub_add_cancel]
  have hm0 : ∀ i, m i ≠ 0 := by
    intro i h0
    have : (Mi * M) i i = 1 := by rw [Matrix.nonsing_inv_mul M hMu]; simp
    rw [Matrix.mul_apply] at this
    have hz : ∀ j, Mi i j = 0 := fun j => congrFun h0 j
    simp [hz] at this
  have QsubR : Q ⊆ R := subset_union_left
  -- (1) the interior of P' is not empty
  have hint : (interior P').Nonempty := by
    by_contra hne
    rw [not_nonempty_iff_eq_empty] at hne
    -- the open cube's image is open and inside R, so inside Q
    have hcont : ∀ i, Continuous fun y : R3 => dotR (m i) y - β i := fun i => by unfold dotR; fun_prop
    have hopen : IsOpen {y : R3 | ∀ i, 0 < dotR (m i) y - β i ∧ dotR (m i) y - β i < 1} := by
      rw [setOf_forall]
      exact isOpen_iInter_of_finite fun i =>
        (isOpen_lt continuous_const (hcont i)).inter (isOpen_lt (hcont i) continuous_const)
    have inQ : ∀ y, (∀ i, 0 < dotR (m i) y - β i ∧ dotR (m i) y - β i < 1) → y ∈ Q := by
      intro y hy
      by_contra hyQ
      have hsub : {y : R3 | ∀ i, 0 < dotR (m i) y - β i ∧ dotR (m i) y - β i < 1} ∩ Qᶜ ⊆ P' := by
        rintro x ⟨hx, hxQ⟩
        have : x ∈ R := (memR x).2 fun i => ⟨(hx i).1.le, (hx i).2.le⟩
        rcases this with h | h
        · exact absurd h hxQ
        · exact h
      have : y ∈ interior P' :=
        interior_maximal hsub (hopen.inter Q_closed.isOpen_compl) ⟨hy, hyQ⟩
      rw [hne] at this; exact this
    have RsubQ : R ⊆ Q := by
      intro y hy
      -- move toward the centre of R
      set c : R3 := M *ᵥ (fun _ => 1 / 2) + r
      have hc : ∀ i, dotR (m i) c - β i = 1 / 2 := by
        intro i; rw [← row]; simp [c, Mi, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul M hMu]
      have hyR := (memR y).1 hy
      apply mem_of_ray Q_closed (d := c - y)
      intro t ht ht1
      apply inQ
      intro i
      have e : dotR (m i) (y + t • (c - y)) - β i =
          (1 - t) * (dotR (m i) y - β i) + t * (dotR (m i) c - β i) := by
        simp only [dotR, Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul]; ring
      rw [e, hc]
      have := hyR i
      constructor <;> nlinarith [mul_nonneg (sub_nonneg.2 ht1) this.1, mul_nonneg (sub_nonneg.2 ht1) (sub_nonneg.2 this.2)]
    -- a parallelepiped is centrally symmetric, Q is not
    set c : R3 := M *ᵥ (fun _ => 1 / 2) + r
    have hc : ∀ i, dotR (m i) c - β i = 1 / 2 := by
      intro i; rw [← row]; simp [c, Mi, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul M hMu]
    have refl : ∀ y ∈ R, (2 : ℝ) • c - y ∈ R := by
      intro y hy
      rw [memR] at hy ⊢
      intro i
      have e : dotR (m i) ((2 : ℝ) • c - y) - β i = 2 * (dotR (m i) c - β i) - (dotR (m i) y - β i) := by
        simp only [dotR, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]; ring
      rw [e, hc]; have := hy i; constructor <;> linarith [this.1, this.2]
    have h0 : (0 : R3) ∈ Q := ⟨fun i => by simp, by norm_num⟩
    have hp : (2 : ℝ) • c ∈ Q := by
      have := RsubQ (refl 0 (QsubR h0)); simpa using this
    have hei : ∀ i, (2 : ℝ) • c - e3 i ∈ Q := by
      intro i
      have he : e3 i ∈ Q := by
        refine ⟨fun j => ?_, ?_⟩
        · by_cases h : j = i <;> simp [e3, h]
        · fin_cases i <;> simp [e3] <;> norm_num
      exact RsubQ (refl _ (QsubR he))
    have a0 := ((hei 0).1 0).1; have a1 := ((hei 1).1 1).1; have a2 := ((hei 2).1 2).1
    simp [e3] at a0 a1 a2
    have := hp.2
    simp only [Pi.smul_apply, smul_eq_mul] at this
    linarith
  -- (2) separation
  obtain ⟨f, u, hfQ, hfP⟩ := geometric_hahn_banach_open_open (Q_convex.interior) isOpen_interior
    (hcv.interior) isOpen_interior hdis
  set w : R3 := fun i => f (e3 i)
  have hf : ∀ y, f y = dotR w y := clm_eq_dot f
  have QoInt : Qo ⊆ interior Q := interior_maximal Qo_sub Qo_open
  have fQ : ∀ y ∈ Q, dotR w y ≤ u := by
    intro y hy
    rw [← hf]
    exact Q_sub_closure_Qo hy (isClosed_le f.continuous continuous_const)
      (fun x hx => (hfQ x (QoInt hx)).le)
  have fP : ∀ y ∈ P', u ≤ dotR w y := by
    intro y hy
    rw [← hf]
    have hy' : y ∈ closure (interior P') := by
      rw [hcv.closure_interior_eq_closure_of_nonempty_interior hint]; exact subset_closure hy
    exact closure_minimal (fun x hx => (hfP x hx).le) (isClosed_le continuous_const f.continuous) hy'
  have lowR : ∀ y ∈ R, dotR w y < u → y ∈ Q := by
    intro y hy hlt
    rcases hy with h | h
    · exact h
    · exact absurd (fP y h) (not_le.mpr hlt)
  -- (3) the seven constraints of R ∩ {f ≤ u}
  set g : Fin 7 → R3 := ![-m 0, -m 1, -m 2, m 0, m 1, m 2, w]
  set b : Fin 7 → ℝ := ![-β 0, -β 1, -β 2, 1 + β 0, 1 + β 1, 1 + β 2, u]
  have dneg : ∀ x y : R3, dotR (-x) y = -dotR x y := by intro x y; simp [dotR]; ring
  have memR' : ∀ y, y ∈ R ↔ ∀ j : Fin 7, j.val < 6 → dotR (g j) y ≤ b j := by
    intro y; rw [memR]
    constructor
    · intro h j hj
      have := h 0; have := h 1; have := h 2
      fin_cases j <;> simp [g, b, dneg] at hj ⊢ <;> linarith
    · intro h i
      have h0 := h 0 (by decide); have h1 := h 1 (by decide); have h2 := h 2 (by decide)
      have h3 := h 3 (by decide); have h4 := h 4 (by decide); have h5 := h 5 (by decide)
      simp [g, b, dneg] at h0 h1 h2 h3 h4 h5
      fin_cases i <;> simp <;> constructor <;> linarith
  have gQ : ∀ j, ∀ y ∈ Q, dotR (g j) y ≤ b j := by
    intro j y hy
    by_cases hj : j.val < 6
    · exact (memR' y).1 (QsubR hy) j hj
    · have : j = 6 := by ext; simp at hj ⊢; omega
      subst this; simpa [g, b] using fQ y hy
  have gne : ∀ j, g j ≠ 0 := by
    intro j
    fin_cases j <;> simp [g] <;> first | exact hm0 _ | skip
    -- w ≠ 0
    intro hw
    obtain ⟨y, hy⟩ := hint
    have h1 := hfQ q0 (QoInt q0_Qo)
    have h2 := hfP y hy
    rw [hf, hw] at h1 h2
    simp [dotR] at h1 h2
    linarith
  -- at each face point, some constraint is tight
  have tight : ∀ k : Fin 7, ∃ j, dotR (g j) (zQ k) = b j := by
    intro k
    by_contra hcon
    push Not at hcon
    have strict : ∀ j, dotR (g j) (zQ k) < b j := fun j => lt_of_le_of_ne (gQ j _ (zQ_mem k)) (hcon j)
    have ev : ∀ᶠ δ in 𝓝 (0 : ℝ), ∀ j, dotR (g j) (zQ k + δ • nQ k) < b j := by
      rw [eventually_all]
      intro j
      have hc : Continuous fun δ : ℝ => dotR (g j) (zQ k + δ • nQ k) := by
        simp only [dotR_add_smul]; fun_prop
      have := hc.continuousAt (x := 0)
      simp only [ContinuousAt, zero_smul, add_zero] at this
      exact this.eventually (gt_mem_nhds (strict j))
    obtain ⟨δ, hδ, hδ0⟩ := ((ev.filter_mono nhdsWithin_le_nhds).and self_mem_nhdsWithin).exists
      (f := 𝓝[>] (0 : ℝ))
    apply zQ_out k hδ0
    apply lowR
    · exact (memR' _).2 fun j _ => (hδ j).le
    · have hg6 : g 6 = w := rfl
      have hb6 : b 6 = u := rfl
      have := hδ 6; rw [hg6, hb6] at this; exact this
  choose μ hμ using tight
  have grad : ∀ k, ∃ c : ℝ, 0 < c ∧ g (μ k) = c • nQ k := by
    intro k
    obtain ⟨c, hc0, hc⟩ := facet_grad k (gQ (μ k)) (hμ k)
    refine ⟨c, lt_of_le_of_ne hc0 ?_, hc⟩
    rintro rfl; exact gne (μ k) (by rw [hc, zero_smul])
  choose cg hcg0 hcg using grad
  have μinj : Function.Injective μ := by
    intro k k' h
    by_contra hne
    exact nQ_not_pos_parallel hne (hcg0 k) (hcg0 k') (by rw [← hcg, ← hcg, h])
  have μsurj : Function.Surjective μ := Finite.surjective_of_injective μinj
  -- (4) the hexagon goes to f
  have partner : ∀ j : Fin 7, j.val < 6 → ∃ j' : Fin 7, j'.val < 6 ∧ g j' = -g j := by
    intro j hj
    fin_cases j <;> simp at hj
    · exact ⟨3, by decide, by simp [g]⟩
    · exact ⟨4, by decide, by simp [g]⟩
    · exact ⟨5, by decide, by simp [g]⟩
    · exact ⟨0, by decide, by simp [g]⟩
    · exact ⟨1, by decide, by simp [g]⟩
    · exact ⟨2, by decide, by simp [g]⟩
  have hex : μ 6 = 6 := by
    by_contra hne
    have hlt : (μ 6).val < 6 := by have := (μ 6).isLt; omega
    obtain ⟨j', _, hj'⟩ := partner (μ 6) hlt
    obtain ⟨k', hk'⟩ := μsurj j'
    have e : cg k' • nQ k' = -(cg 6 • one3) := by
      rw [← hcg, hk', hj', hcg]; rfl
    exact nQ_not_neg_one (hcg0 6) (hcg0 k') e
  have hw : w = cg 6 • one3 := by have := hcg 6; rw [hex] at this; exact this
  have hu : u = cg 6 * (3 / 2) := by
    have := hμ 6; rw [hex] at this
    change dotR w (zQ 6) = u at this
    rw [← this, hw]; change dotR (cg 6 • nQ 6) (zQ 6) = _
    rw [dotR_smul_left, zQ_tight]; simp [cQ]
  -- the square faces go to R's constraints: R is the unit cube
  have Rcube : ∀ y, y ∈ R ↔ y ∈ unitCube := by
    intro y
    rw [memR']
    have hk6 : ∀ k : Fin 7, k.val < 6 ↔ (μ k).val < 6 := by
      intro k
      constructor
      · intro hk; by_contra h
        have : μ k = 6 := by ext; have := (μ k).isLt; simp; omega
        have := μinj (this.trans hex.symm); subst this; simp at hk
      · intro hk; by_contra h
        have : k = 6 := by ext; have := k.isLt; simp; omega
        subst this; rw [hex] at hk; simp at hk
    have half : ∀ k, dotR (g (μ k)) y ≤ b (μ k) ↔ dotR (nQ k) y ≤ cQ k := by
      intro k
      have hb : b (μ k) = cg k * cQ k := by
        rw [← hμ k, hcg, dotR_smul_left, zQ_tight]
      rw [hcg, dotR_smul_left, hb]
      exact mul_le_mul_iff_of_pos_left (hcg0 k)
    constructor
    · intro h
      have hQ6 : ∀ k : Fin 7, k.val < 6 → dotR (nQ k) y ≤ cQ k := fun k hk => (half k).1 (h _ ((hk6 k).1 hk))
      have h0 := hQ6 0 (by decide); have h1 := hQ6 1 (by decide); have h2 := hQ6 2 (by decide)
      have h3 := hQ6 3 (by decide); have h4 := hQ6 4 (by decide); have h5 := hQ6 5 (by decide)
      simp [dotR_nQ, cQ] at h0 h1 h2 h3 h4 h5
      intro i; fin_cases i <;> simp <;> constructor <;> linarith
    · intro h j hj
      obtain ⟨k, rfl⟩ := μsurj j
      apply (half k).2
      have hk := (hk6 k).2 hj
      have := h 0; have := h 1; have := h 2
      fin_cases k <;> simp [dotR_nQ, cQ] at hk ⊢ <;> linarith
  -- (5) P' = Qbar
  have fsum : ∀ y, dotR w y = cg 6 * (y 0 + y 1 + y 2) := by
    intro y; rw [hw]; simp [dotR, one3]; ring
  ext y
  constructor
  · intro hy
    have hyR : y ∈ R := subset_union_right hy
    have := fP y hy
    rw [fsum, hu] at this
    exact ⟨(Rcube y).1 hyR, le_of_mul_le_mul_left this (hcg0 6)⟩
  · rintro ⟨hb, hs⟩
    apply mem_of_ray hcl (d := one3 - y)
    intro t ht ht1
    have hyt : y + t • (one3 - y) ∈ R := by
      rw [Rcube]
      intro i; have := hb i
      simp only [Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul, one3]
      constructor <;> nlinarith
    rcases hyt with h | h
    · exfalso
      have := h.2
      simp only [Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul, one3] at this
      nlinarith
    · exact h


/-! ### Every affine image of `Q` -/

/-- An invertible affine map of ℝ³ as a homeomorphism. -/
noncomputable def affHomeo (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.det ≠ 0) (c : R3) : R3 ≃ₜ R3 where
  toFun y := A *ᵥ y + c
  invFun x := A⁻¹ *ᵥ (x - c)
  left_inv y := by
    simp only [add_sub_cancel_right, Matrix.mulVec_mulVec,
      Matrix.nonsing_inv_mul A (isUnit_iff_ne_zero.mpr hA), Matrix.one_mulVec]
  right_inv x := by
    simp only [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv A (isUnit_iff_ne_zero.mpr hA),
      Matrix.one_mulVec, sub_add_cancel]
  continuous_toFun := by fun_prop
  continuous_invFun := by fun_prop

lemma affHomeo_apply (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.det ≠ 0) (c y : R3) :
    affHomeo A hA c y = A *ᵥ y + c := rfl

/-- **Lemma (i) for every affine image of the half-cube** (so for every piece and every placed piece): if
`Ψ(Q) ∪ P′` is a parallelepiped, with `P′` closed and convex and the interiors of `Ψ(Q)` and `P′` disjoint, then
`P′ = Ψ(Qbar)`: the parallelepiped is `Ψ([0,1]³)` and `P′` is the point reflection of `Ψ(Q)` through its centre. -/
theorem half_lemma_affine (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.det ≠ 0) (c : R3) {P' : Set R3}
    (hcl : IsClosed P') (hcv : Convex ℝ P')
    (hdis : Disjoint (interior ((fun y => A *ᵥ y + c) '' Q)) (interior P'))
    (hpar : IsParallelepiped ((fun y => A *ᵥ y + c) '' Q ∪ P')) :
    P' = (fun y => A *ᵥ y + c) '' Qbar := by
  set h := affHomeo A hA c
  have hfun : (fun y => A *ᵥ y + c) = (h : R3 → R3) := rfl
  rw [hfun] at hdis hpar ⊢
  set P'' := h ⁻¹' P'
  have hQ : h ⁻¹' (h '' Q) = Q := h.preimage_image Q
  have key : P'' = Qbar := by
    apply half_lemma_Q
    · exact hcl.preimage h.continuous
    · intro x hx y hy a b ha hb hab
      show h (a • x + b • y) ∈ P'
      have : h (a • x + b • y) = a • h x + b • h y := by
        simp only [h, affHomeo_apply, Matrix.mulVec_add, Matrix.mulVec_smul]
        have ec : c = a • c + b • c := by rw [← add_smul, hab, one_smul]
        rw [smul_add, smul_add]; nth_rewrite 1 [ec]; abel
      rw [this]; exact hcv hx hy ha hb hab
    · have := hdis.preimage h
      rwa [h.preimage_interior, h.preimage_interior, hQ] at this
    · obtain ⟨M, hM, r, hR⟩ := hpar
      refine ⟨A⁻¹ * M, ?_, A⁻¹ *ᵥ (r - c), ?_⟩
      · rw [Matrix.det_mul]
        refine mul_ne_zero ?_ hM
        intro h0; have := congrArg Matrix.det (Matrix.nonsing_inv_mul A (isUnit_iff_ne_zero.mpr hA))
        rw [Matrix.det_mul, h0, zero_mul, Matrix.det_one] at this; norm_num at this
      · have : Q ∪ P'' = h ⁻¹' (h '' Q ∪ P') := by rw [Set.preimage_union, hQ]
        rw [this, hR, ← h.image_symm, Set.image_image]
        congr 1; funext u
        show A⁻¹ *ᵥ (M *ᵥ u + r - c) = (A⁻¹ * M) *ᵥ u + A⁻¹ *ᵥ (r - c)
        rw [add_sub_assoc, Matrix.mulVec_add, Matrix.mulVec_mulVec]
  rw [← key, h.image_preimage]

end HeptahedraLadder
