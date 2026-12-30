module

public import Mathlib
public import HeptahedraLadder.QSymm

@[expose] public section

/-!
# Exact arithmetic in ℚ(√5) for certificates, and the DICTO Heptahedron of a tetrahedron

Tools for the third Lean pass of *From Cube to C60* (DICTO, draft of 30 December 2026): the corner route of
Proposition 5 and Theorem 3.

* `Q5`: numbers `a + b√5` with `a, b ∈ ℚ`, computable, so that finite facts about exact coordinates are checked by
  `decide +kernel` (kernel reduction, no new axioms); `Q5.toR` sends them to ℝ (`toR_add`, `toR_mul`), `toR_pos`
  reads a sign, `toR_inj` uses the irrationality of √5. Vectors `V5 = Fin 3 → Q5`, matrices `M5`.
* `piece A B C`: **the tetrahedron `(O, A, B, C)` with its three outer corners cut at 1/3, each cut parallel to the
  opposite face** (the paper's DICTO Heptahedron of a centre tetrahedron), as the set of `aA + bB + cC` with
  `a, b, c ≥ 0`, `a + b + c ≤ 1`, `a, b, c ≤ 2/3`. `piece_eq_image`: it is the image of the half-cube `Q` under
  `y ↦ (2/3) L y`, `L` the matrix with columns `A, B, C`.
* `memChk`, `chk7`: membership and non-membership certificates, with their soundness lemmas.
* The six permutations of three slots (`app6`, `Pm`), and the ten corners of `Q` (`qc`), all extreme.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Matrix Set

/-! ### ℚ(√5) -/

/-- The number `a + b√5`. -/
structure Q5 where
  a : ℚ
  b : ℚ
deriving DecidableEq

namespace Q5

def add (x y : Q5) : Q5 := ⟨x.a + y.a, x.b + y.b⟩
def neg (x : Q5) : Q5 := ⟨-x.a, -x.b⟩
def sub (x y : Q5) : Q5 := ⟨x.a - y.a, x.b - y.b⟩
def mul (x y : Q5) : Q5 := ⟨x.a * y.a + 5 * (x.b * y.b), x.a * y.b + x.b * y.a⟩
def ofQ (q : ℚ) : Q5 := ⟨q, 0⟩

instance : Add Q5 := ⟨add⟩
instance : Neg Q5 := ⟨neg⟩
instance : Sub Q5 := ⟨sub⟩
instance : Mul Q5 := ⟨mul⟩
instance : Zero Q5 := ⟨⟨0, 0⟩⟩
instance : One Q5 := ⟨⟨1, 0⟩⟩

/-- The real number `a + b√5`. -/
noncomputable def toR (x : Q5) : ℝ := (x.a : ℝ) + (x.b : ℝ) * √5

lemma s5 : (√5 : ℝ) * √5 = 5 := Real.mul_self_sqrt (by norm_num)

@[simp] lemma toR_add (x y : Q5) : (x + y).toR = x.toR + y.toR := by
  show (add x y).toR = _; simp only [add, toR]; push_cast; ring

@[simp] lemma toR_neg (x : Q5) : (-x).toR = -x.toR := by
  show (neg x).toR = _; simp only [neg, toR]; push_cast; ring

@[simp] lemma toR_sub (x y : Q5) : (x - y).toR = x.toR - y.toR := by
  show (sub x y).toR = _; simp only [sub, toR]; push_cast; ring

@[simp] lemma toR_mul (x y : Q5) : (x * y).toR = x.toR * y.toR := by
  show (mul x y).toR = _; simp only [mul, toR]; push_cast
  linear_combination (-((x.b : ℝ) * y.b)) * s5

@[simp] lemma toR_zero : (0 : Q5).toR = 0 := by show (⟨0, 0⟩ : Q5).toR = 0; simp [toR]

@[simp] lemma toR_one : (1 : Q5).toR = 1 := by show (⟨1, 0⟩ : Q5).toR = 1; simp [toR]

@[simp] lemma toR_ofQ (q : ℚ) : (ofQ q).toR = q := by simp [ofQ, toR]

/-- `x > 0`, read exactly. -/
def pos (x : Q5) : Bool :=
  decide (0 < x.a ∧ 0 ≤ x.b) || decide (0 ≤ x.a ∧ 0 < x.b) ||
    decide (0 < x.a ∧ x.b < 0 ∧ 5 * (x.b * x.b) < x.a * x.a) ||
    decide (x.a < 0 ∧ 0 < x.b ∧ x.a * x.a < 5 * (x.b * x.b))

lemma toR_pos {x : Q5} (h : x.pos = true) : 0 < x.toR := by
  have h0 : (0 : ℝ) ≤ √5 := Real.sqrt_nonneg 5
  have h1 : (0 : ℝ) < √5 := by positivity
  have hs := s5
  simp only [pos, Bool.or_eq_true, decide_eq_true_eq] at h
  unfold toR
  rcases h with ((⟨ha, hb⟩ | ⟨ha, hb⟩) | ⟨ha, hb, hq⟩) | ⟨ha, hb, hq⟩
  · have : (0 : ℝ) < x.a := by exact_mod_cast ha
    have : (0 : ℝ) ≤ x.b := by exact_mod_cast hb
    positivity
  · have : (0 : ℝ) ≤ x.a := by exact_mod_cast ha
    have : (0 : ℝ) < x.b := by exact_mod_cast hb
    positivity
  · have ha' : (0 : ℝ) < x.a := by exact_mod_cast ha
    have hb' : (x.b : ℝ) < 0 := by exact_mod_cast hb
    have hq' : 5 * ((x.b : ℝ) * x.b) < x.a * x.a := by exact_mod_cast hq
    by_contra hc; push Not at hc
    have e1 : (x.a : ℝ) ≤ -(x.b * √5) := by linarith
    have e2 : (x.a : ℝ) * x.a ≤ (-(x.b * √5)) * (-(x.b * √5)) := mul_self_le_mul_self ha'.le e1
    nlinarith
  · have ha' : (x.a : ℝ) < 0 := by exact_mod_cast ha
    have hb' : (0 : ℝ) < x.b := by exact_mod_cast hb
    have hq' : (x.a : ℝ) * x.a < 5 * ((x.b : ℝ) * x.b) := by exact_mod_cast hq
    by_contra hc; push Not at hc
    have e1 : (x.b : ℝ) * √5 ≤ -x.a := by linarith
    have e2 : ((x.b : ℝ) * √5) * (x.b * √5) ≤ (-x.a) * (-x.a) :=
      mul_self_le_mul_self (by positivity) e1
    nlinarith

lemma toR_neg_of_pos {x : Q5} (h : (-x).pos = true) : x.toR < 0 := by
  have := toR_pos h; rw [toR_neg] at this; linarith

/-- **`a + b√5` determines `a` and `b`** (√5 is irrational). -/
lemma toR_inj {x y : Q5} (h : x.toR = y.toR) : x = y := by
  have hirr : Irrational (√5) := by
    have := Nat.prime_five.irrational_sqrt; simpa using this
  unfold toR at h
  by_cases hb : x.b = y.b
  · have ha : (x.a : ℝ) = y.a := by rw [hb] at h; linarith
    have ha' : x.a = y.a := by exact_mod_cast ha
    cases x; cases y; simp_all
  · exfalso
    have hne : ((x.b : ℝ) - y.b) ≠ 0 := by
      intro h0; apply hb; exact_mod_cast sub_eq_zero.mp h0
    have : √5 = (((y.a - x.a) / (x.b - y.b) : ℚ) : ℝ) := by
      push_cast; field_simp; linarith
    exact hirr ⟨_, this.symm⟩

lemma toR_ne {x y : Q5} (h : x ≠ y) : x.toR ≠ y.toR := fun e => h (toR_inj e)

end Q5

/-! ### Vectors and matrices over ℚ(√5) -/

abbrev V5 := Fin 3 → Q5
abbrev M5 := Fin 3 → Fin 3 → Q5

def dot5 (u v : V5) : Q5 := u 0 * v 0 + u 1 * v 1 + u 2 * v 2
def add5 (u v : V5) : V5 := fun i => u i + v i
def neg5 (u : V5) : V5 := fun i => -u i
def smul5 (q : ℚ) (u : V5) : V5 := fun i => Q5.ofQ q * u i
def mulVec5 (m : M5) (v : V5) : V5 := fun i => dot5 (m i) v
def mul5 (m n : M5) : M5 := fun i j => m i 0 * n 0 j + m i 1 * n 1 j + m i 2 * n 2 j
def tr5 (m : M5) : M5 := fun i j => m j i
def one5 : M5 := fun i j => if i = j then 1 else 0

noncomputable def toV (v : V5) : R3 := fun i => (v i).toR
noncomputable def toM (m : M5) : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of fun i j => (m i j).toR

lemma dotR_toV (u v : V5) : dotR (toV u) (toV v) = (dot5 u v).toR := by
  simp [dotR, toV, dot5]

lemma toV_add5 (u v : V5) : toV (add5 u v) = toV u + toV v := by
  funext i; simp [toV, add5]

lemma toV_neg5 (u : V5) : toV (neg5 u) = -toV u := by
  funext i; simp [toV, neg5]

lemma toV_smul5 (q : ℚ) (u : V5) : toV (smul5 q u) = (q : ℝ) • toV u := by
  funext i; simp [toV, smul5]

lemma toV_mulVec5 (m : M5) (v : V5) : toV (mulVec5 m v) = toM m *ᵥ toV v := by
  funext i; simp [toV, mulVec5, dot5, toM, Matrix.mulVec, dotProduct, Fin.sum_univ_three]

lemma toM_mul5 (m n : M5) : toM (mul5 m n) = toM m * toM n := by
  ext i j; simp [toM, mul5, Matrix.mul_apply, Fin.sum_univ_three]

lemma toM_tr5 (m : M5) : toM (tr5 m) = (toM m).transpose := by
  ext i j; simp [toM, tr5]

lemma toM_one5 : toM one5 = 1 := by
  ext i j; by_cases h : i = j <;> simp [toM, one5, h, Matrix.one_apply]

lemma toV_inj {u v : V5} (h : toV u = toV v) : u = v := by
  funext i; exact Q5.toR_inj (congrFun h i)

/-! ### Matrices with given columns -/

/-- The matrix whose columns are `c 0, c 1, c 2`. -/
def colMat (c : Fin 3 → R3) : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of fun i s => c s i

lemma colMat_mulVec (c : Fin 3 → R3) (y : R3) : colMat c *ᵥ y = y 0 • c 0 + y 1 • c 1 + y 2 • c 2 := by
  funext i; simp [colMat, Matrix.mulVec, dotProduct, Fin.sum_univ_three]; ring

lemma mul_colMat (g : Matrix (Fin 3) (Fin 3) ℝ) (c : Fin 3 → R3) : g * colMat c = colMat (fun s => g *ᵥ c s) := by
  ext i s; simp [colMat, Matrix.mul_apply, Matrix.mulVec, dotProduct]

lemma colMat_gram (c : Fin 3 → R3) :
    (colMat c).transpose * colMat c = Matrix.of fun s t => dotR (c s) (c t) := by
  ext s t; simp [colMat, Matrix.mul_apply, Fin.sum_univ_three, dotR]

/-! ### The DICTO Heptahedron of a tetrahedron `(O, A, B, C)` -/

/-- **The piece of the tetrahedron `(O, A, B, C)`**: its three outer corners `A, B, C` cut at 1/3, each by the plane
parallel to the opposite face through the point two thirds of the way from `O`; the centre corner `O` is kept. -/
def piece (A B C : R3) : Set R3 :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 ∧ a ≤ 2 / 3 ∧ b ≤ 2 / 3 ∧ c ≤ 2 / 3 ∧
    x = a • A + b • B + c • C}

/-- The piece of the tetrahedron `(O, c 0, c 1, c 2)`. -/
def pieceT (c : Fin 3 → R3) : Set R3 := piece (c 0) (c 1) (c 2)

/-- The affine frame of a piece: `y ↦ (2/3) L y`. -/
noncomputable def frameMap (L : Matrix (Fin 3) (Fin 3) ℝ) (y : R3) : R3 := (2 / 3 : ℝ) • (L *ᵥ y)

/-- **A piece is the image of the half-cube `Q` under `y ↦ (2/3) L y`** (`L` with columns `A, B, C`). -/
theorem piece_eq_image (c : Fin 3 → R3) : pieceT c = frameMap (colMat c) '' Q := by
  ext x
  simp only [pieceT, piece, frameMap, colMat_mulVec, Set.mem_image, Q, Set.mem_setOf_eq]
  constructor
  · rintro ⟨a, b, d, ha, hb, hd, hs, ha2, hb2, hd2, rfl⟩
    refine ⟨![3 / 2 * a, 3 / 2 * b, 3 / 2 * d], ⟨fun i => ?_, ?_⟩, ?_⟩
    · fin_cases i <;> simp <;> constructor <;> linarith
    · simp; linarith
    · funext i; simp [smul_eq_mul]; ring
  · rintro ⟨y, ⟨hb, hs⟩, rfl⟩
    refine ⟨2 / 3 * y 0, 2 / 3 * y 1, 2 / 3 * y 2, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    all_goals first
      | (have := hb 0; have := hb 1; have := hb 2; linarith)
      | (funext i; simp [smul_eq_mul]; ring)

lemma frameMap_injective {L : Matrix (Fin 3) (Fin 3) ℝ} (hL : L.det ≠ 0) : Function.Injective (frameMap L) := by
  intro x y h
  have h1 : L *ᵥ x = L *ᵥ y := by
    have := congrArg (fun z => (3 / 2 : ℝ) • z) h
    simpa [frameMap, smul_smul] using this
  have := congrArg (fun z => L⁻¹ *ᵥ z) h1
  simpa [Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul L (isUnit_iff_ne_zero.mpr hL)] using this

/-! ### Membership and non-membership certificates -/

/-- The piece of an exact tetrahedron. -/
noncomputable def piece5 (c : Fin 3 → V5) : Set R3 := pieceT (fun s => toV (c s))

/-- Membership certificate: `p = Σ w s • c s` with `w ≥ 0`, `w ≤ 2/3`, `Σ w ≤ 1`. -/
def memChk (c : Fin 3 → V5) (p : V5) (w : Fin 3 → ℚ) : Bool :=
  decide ((∀ s, 0 ≤ w s ∧ w s ≤ 2 / 3) ∧ w 0 + w 1 + w 2 ≤ 1 ∧
    p = add5 (add5 (smul5 (w 0) (c 0)) (smul5 (w 1) (c 1))) (smul5 (w 2) (c 2)))

theorem memChk_sound {c : Fin 3 → V5} {p : V5} {w : Fin 3 → ℚ} (h : memChk c p w = true) :
    toV p ∈ piece5 c := by
  simp only [memChk, decide_eq_true_eq] at h
  obtain ⟨hw, hs, hp⟩ := h
  refine ⟨w 0, w 1, w 2, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact_mod_cast (hw 0).1
  · exact_mod_cast (hw 1).1
  · exact_mod_cast (hw 2).1
  · exact_mod_cast hs
  · have h' : ((w 0 : ℚ) : ℝ) ≤ ((2 / 3 : ℚ) : ℝ) := by exact_mod_cast (hw 0).2
    push_cast at h'; exact h'
  · have h' : ((w 1 : ℚ) : ℝ) ≤ ((2 / 3 : ℚ) : ℝ) := by exact_mod_cast (hw 1).2
    push_cast at h'; exact h'
  · have h' : ((w 2 : ℚ) : ℝ) ≤ ((2 / 3 : ℚ) : ℝ) := by exact_mod_cast (hw 2).2
    push_cast at h'; exact h'
  · rw [hp, toV_add5, toV_add5, toV_smul5, toV_smul5, toV_smul5]

/-- Target values of the dual vector on the three slots: dual to slot `k mod 3` (`k < 6`), or all ones (`k = 6`). -/
def tgt (k : Fin 7) (s : Fin 3) : Q5 := if k.val = 6 then 1 else if s.val = k.val % 3 then 1 else 0

/-- The quantity that must be positive: `−n·m` (`k < 3`), `n·m − 2/3` (`3 ≤ k < 6`), `n·m − 1` (`k = 6`). -/
def viol (k : Fin 7) (v : Q5) : Q5 := if k.val < 3 then -v else if k.val < 6 then v - Q5.ofQ (2 / 3) else v - 1

/-- Non-membership certificate for the point `m`: a dual vector `n` of one of the seven constraints, violated at
`m`. `k = s < 3`: `a_s ≥ 0` fails; `k = 3 + s`: `a_s ≤ 2/3` fails; `k = 6`: `a + b + c ≤ 1` fails. -/
def chk7 (c : Fin 3 → V5) (m n : V5) (k : Fin 7) : Bool :=
  decide (∀ s : Fin 3, dot5 n (c s) = tgt k s) && (viol k (dot5 n m)).pos

lemma dot_comb (n A B C : R3) (a b c : ℝ) :
    dotR n (a • A + b • B + c • C) = a * dotR n A + b * dotR n B + c * dotR n C := by
  simp only [dotR, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring

theorem chk7_sound {c : Fin 3 → V5} {m n : V5} {k : Fin 7} (h : chk7 c m n k = true) :
    toV m ∉ piece5 c := by
  rintro ⟨a, b, d, ha, hb, hd, hs, ha2, hb2, hd2, hm⟩
  have key := congrArg (dotR (toV n)) hm
  rw [dot_comb, dotR_toV, dotR_toV, dotR_toV, dotR_toV] at key
  simp only [chk7, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨hd5, hp⟩ := h
  have hp' := Q5.toR_pos hp
  have e0 := congrArg Q5.toR (hd5 0)
  have e1 := congrArg Q5.toR (hd5 1)
  have e2 := congrArg Q5.toR (hd5 2)
  rw [e0, e1, e2] at key
  fin_cases k <;> simp [tgt, viol] at key hp' <;> linarith

/-! ### The six permutations of three slots -/

/-- The six permutations, as tables (`itertools.permutations` order). -/
def app6 : Fin 6 → Fin 3 → Fin 3 := ![![0, 1, 2], ![0, 2, 1], ![1, 0, 2], ![1, 2, 0], ![2, 0, 1], ![2, 1, 0]]

def inv6 : Fin 6 → Fin 6 := ![0, 1, 2, 4, 3, 5]

/-- `app6 (comp6 a b) = app6 a ∘ app6 b`. -/
def comp6 (a b : Fin 6) : Fin 6 :=
  (List.finRange 6).find? (fun c => decide (∀ s, app6 c s = app6 a (app6 b s))) |>.getD 0

lemma app6_inv6 : ∀ a s, app6 a (app6 (inv6 a) s) = s ∧ app6 (inv6 a) (app6 a s) = s := by decide

lemma app6_comp6 : ∀ a b s, app6 (comp6 a b) s = app6 a (app6 b s) := by decide

/-- The permutation `app6 a`. -/
def perm6 (a : Fin 6) : Equiv.Perm (Fin 3) :=
  ⟨app6 a, app6 (inv6 a), fun s => (app6_inv6 a s).2, fun s => (app6_inv6 a s).1⟩

/-- Its matrix: `(L * Pm a)` has column `s` equal to column `app6 a s` of `L`. -/
def Pm (a : Fin 6) : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of fun i j => if app6 a j = i then 1 else 0

lemma mul_Pm (L : Matrix (Fin 3) (Fin 3) ℝ) (a : Fin 6) (i j : Fin 3) : (L * Pm a) i j = L i (app6 a j) := by
  simp [Pm, Matrix.mul_apply]

lemma colMat_mul_Pm (c : Fin 3 → R3) (a : Fin 6) : colMat c * Pm a = colMat (fun s => c (app6 a s)) := by
  ext i j; rw [mul_Pm]; rfl

lemma Pm_mul_Pm (a b : Fin 6) : Pm a * Pm b = Pm (comp6 a b) := by
  ext i j; rw [mul_Pm]; simp [Pm, app6_comp6]

lemma Pm_inv (a : Fin 6) : Pm (inv6 a) * Pm a = 1 := by
  ext i j
  rw [mul_Pm]
  simp only [Pm, Matrix.of_apply, Matrix.one_apply]
  by_cases h : i = j
  · subst h; simp [(app6_inv6 a i).2]
  · simp only [h, if_false]
    rw [if_neg]; intro h2; apply h; rw [← h2, (app6_inv6 a j).2]

lemma Pm_mulVec (a : Fin 6) (y : R3) : Pm a *ᵥ y = fun i => y (app6 (inv6 a) i) := by
  funext i
  simp only [Matrix.mulVec, dotProduct, Pm, Matrix.of_apply, ite_mul, one_mul, zero_mul]
  rw [Finset.sum_eq_single (app6 (inv6 a) i)]
  · simp [(app6_inv6 a i).1]
  · intro j _ hj
    rw [if_neg]; intro h; apply hj; rw [← h, (app6_inv6 a j).2]
  · simp

lemma Pm_det (a : Fin 6) : (Pm a).det ≠ 0 := by
  intro h
  have := congrArg Matrix.det (Pm_inv a)
  rw [Matrix.det_mul, h, mul_zero, Matrix.det_one] at this
  norm_num at this

/-- **`Pm a` maps `Q` onto `Q`** (`perm_Q`). -/
lemma Pm_image_Q (a : Fin 6) : (fun y => Pm a *ᵥ y) '' Q = Q := by
  have h := perm_Q (perm6 (inv6 a))
  convert h using 2
  funext y; rw [Pm_mulVec]; rfl

/-! ### The corners of `Q` -/

/-- The ten corners of `Q` (as in `qCorners`). -/
def qcQ : Fin 10 → Fin 3 → ℚ :=
  ![![0, 0, 0], ![1, 0, 0], ![0, 1, 0], ![0, 0, 1], ![1, 1 / 2, 0], ![1, 0, 1 / 2], ![1 / 2, 1, 0],
    ![0, 1, 1 / 2], ![1 / 2, 0, 1], ![0, 1 / 2, 1]]

def qc (i : Fin 10) : R3 := fun k => (qcQ i k : ℝ)

lemma qc_zero : qc 0 = 0 := by funext k; fin_cases k <;> simp [qc, qcQ]

/-- The indices of the unit points among the corners. -/
def eIdx : Fin 3 → Fin 10 := ![1, 2, 3]

lemma qc_eIdx (i : Fin 3) : qc (eIdx i) = Pi.single i 1 := by
  funext k; fin_cases i <;> fin_cases k <;> simp [qc, qcQ, eIdx]

/-- **Every extreme point of `Q` is one of the ten corners** (`extreme_mem_qCorners`). -/
lemma extreme_eq_qc {x : R3} (hx : x ∈ Q.extremePoints ℝ) : ∃ i, x = qc i := by
  have h := extreme_mem_qCorners hx
  simp only [qCorners, trip, Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq] at h
  rcases h with h | h | h | h | h | h | h | h | h | h
  · exact ⟨0, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨1, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨2, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨3, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨4, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨5, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨6, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨7, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨8, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩
  · exact ⟨9, vec_ext (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ]) (by simp [h, qc, qcQ])⟩

/-- **An injective affine map `y ↦ M y + z` with image `Q` maps extreme points of `Q` to extreme points.** -/
theorem extreme_image_inj {M : Matrix (Fin 3) (Fin 3) ℝ} {z : R3} (hM : M.det ≠ 0)
    (h : (fun y => M *ᵥ y + z) '' Q = Q) {x : R3} (hx : x ∈ Q.extremePoints ℝ) :
    M *ᵥ x + z ∈ Q.extremePoints ℝ := by
  have inj : ∀ {u v : R3}, M *ᵥ u = M *ᵥ v → u = v := by
    intro u v huv
    have := congrArg (fun w => M⁻¹ *ᵥ w) huv
    simpa [Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul M (isUnit_iff_ne_zero.mpr hM)] using this
  rw [mem_extremePoints] at hx ⊢
  refine ⟨h ▸ ⟨x, hx.1, rfl⟩, ?_⟩
  intro y₁ hy₁ y₂ hy₂ hseg
  rw [← h] at hy₁ hy₂
  obtain ⟨x₁, hx₁, rfl⟩ := hy₁
  obtain ⟨x₂, hx₂, rfl⟩ := hy₂
  obtain ⟨a, b, ha, hb, hab, hz⟩ := hseg
  have key : M *ᵥ (a • x₁ + b • x₂) + z = a • (M *ᵥ x₁ + z) + b • (M *ᵥ x₂ + z) := by
    rw [Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul]
    funext i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    linear_combination (-(z i)) * hab
  have hx' : x ∈ openSegment ℝ x₁ x₂ := ⟨a, b, ha, hb, hab, inj (add_right_cancel (key.trans hz))⟩
  obtain ⟨e1, e2⟩ := hx.2 x₁ hx₁ x₂ hx₂ hx'
  exact ⟨by rw [e1], by rw [e2]⟩


/-- **All ten corners of `Q` are extreme points.** -/
theorem qc_extreme (i : Fin 10) : qc i ∈ Q.extremePoints ℝ := by
  rw [mem_extremePoints]
  have hQ : qc i ∈ Q := by
    refine ⟨fun k => ?_, ?_⟩
    · fin_cases i <;> fin_cases k <;> simp [qc, qcQ] <;> norm_num
    · fin_cases i <;> simp [qc, qcQ] <;> norm_num
  refine ⟨hQ, ?_⟩
  rintro x₁ ⟨h1, s1⟩ x₂ ⟨h2, s2⟩ ⟨a, b, ha, hb, hab, hz⟩
  have hc : ∀ k, a * x₁ k + b * x₂ k = qc i k := fun k => by
    have := congrFun hz k; simpa using this
  have z0 : ∀ k, qc i k = 0 → x₁ k = 0 ∧ x₂ k = 0 := by
    intro k hk; have e := hc k; rw [hk] at e
    have := (h1 k).1; have := (h2 k).1
    constructor <;> nlinarith [mul_nonneg ha.le (h1 k).1, mul_nonneg hb.le (h2 k).1]
  have o1 : ∀ k, qc i k = 1 → x₁ k = 1 ∧ x₂ k = 1 := by
    intro k hk; have e := hc k; rw [hk] at e
    have := (h1 k).2; have := (h2 k).2
    constructor <;> nlinarith [mul_nonneg ha.le (sub_nonneg.2 (h1 k).2), mul_nonneg hb.le (sub_nonneg.2 (h2 k).2)]
  have sm : qc i 0 + qc i 1 + qc i 2 = 3 / 2 →
      x₁ 0 + x₁ 1 + x₁ 2 = 3 / 2 ∧ x₂ 0 + x₂ 1 + x₂ 2 = 3 / 2 := by
    intro hk
    have e : a * (x₁ 0 + x₁ 1 + x₁ 2) + b * (x₂ 0 + x₂ 1 + x₂ 2) = 3 / 2 := by
      rw [← hk, ← hc 0, ← hc 1, ← hc 2]; ring
    constructor <;> nlinarith [mul_nonneg ha.le (sub_nonneg.2 s1), mul_nonneg hb.le (sub_nonneg.2 s2)]
  have z00 := z0 0; have z01 := z0 1; have z02 := z0 2
  have o10 := o1 0; have o11 := o1 1; have o12 := o1 2
  clear hc z0 o1 hz
  fin_cases i <;> norm_num [qc, qcQ] at z00 z01 z02 o10 o11 o12 sm <;> (casesm* _ ∧ _) <;>
    refine ⟨vec_ext ?_ ?_ ?_, vec_ext ?_ ?_ ?_⟩ <;> norm_num [qc, qcQ] <;> linarith

end HeptahedraLadder
