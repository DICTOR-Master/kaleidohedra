module

public import GoldbergRevisited.Chiral

@[expose] public section

/-!
# Chirality of families with two or three parameters: a sign certificate on boxes

`Chiral` decides chirality when the corners are polynomials in one parameter, with a sign test on an interval. Here
the corners are polynomials in up to three parameters with rational coefficients, and the sign test is on a box.

* **Polynomials.** `Coef R` is a coefficient domain with an evaluation into `ℝ`; `List R` is again one (a polynomial
  in one more variable, constant term first). `P3 = List (List (List ℚ))` are the polynomials in `x, y, z`.
* **Sign certificate** (`posB`, `posB_sound`). On a box whose sides are `lo < t < hi`, `lo < t` or `t = c`, substitute
  `t = (lo + hi s)/(1 + s)`, `t = lo + s`, `t = c` in each variable and clear denominators; if every coefficient of
  the result is nonnegative and one is positive, the polynomial is positive on the box (`s > 0`). This is the
  coefficient test of Bernstein and Pólya; the kernel computes the substitution and reads the signs.
* **Search** (`chk6M`). As `chk6`: no injective map of the six corners keeps all squared distances and reverses the
  orientation. A branch is closed by a distance that differs on the whole box, by the orientation, or, at a full
  map, by a combination `Σ q · (d(π i, π j) − d(i, j))` with polynomial multipliers `q` that has no zero on the box
  (a Positivstellensatz-type certificate: were all the distances kept, the combination would vanish).
* **Five corners** (`chk5M`, `chiral5M`): the same for pieces with five corners.
* **Cover** (`Tr`, `chkT`). A tree of cuts of the box: `splitO` cuts with an overlap (`t < c'` or `c < t`, `c < c'`),
  `splitE` cuts exactly (`t < c`, `t = c`, `c < t`); each leaf is one search.
-/

namespace GoldbergRevisited

open Set

namespace Multi

/-! ## Coefficient domains -/

/-- a coefficient domain: a type of exact coefficients with an evaluation into `ℝ` -/
class Coef (R : Type) where
  /-- the values of the variables -/
  E : Type
  ev : E → R → ℝ
  zero : R
  add : R → R → R
  smul : ℚ → R → R
  mul : R → R → R
  /-- every rational coefficient is nonnegative -/
  nn : R → Bool
  /-- some rational coefficient is positive -/
  sp : R → Bool
  /-- every variable is positive -/
  Pos : E → Prop
  ev_zero : ∀ e, ev e zero = 0
  ev_add : ∀ e a b, ev e (add a b) = ev e a + ev e b
  ev_smul : ∀ e (c : ℚ) a, ev e (smul c a) = c * ev e a
  ev_mul : ∀ e a b, ev e (mul a b) = ev e a * ev e b
  ev_nn : ∀ e a, nn a = true → Pos e → 0 ≤ ev e a
  ev_sp : ∀ e a, nn a = true → sp a = true → Pos e → 0 < ev e a

noncomputable instance instCoefRat : Coef ℚ where
  E := Unit
  ev := fun _ q => (q : ℝ)
  zero := 0
  add := fun a b => a + b
  smul := fun c a => c * a
  mul := fun a b => a * b
  nn := fun q => decide (0 ≤ q)
  sp := fun q => decide (0 < q)
  Pos := fun _ => True
  ev_zero := fun _ => by simp
  ev_add := fun _ a b => by push_cast; ring
  ev_smul := fun _ c a => by push_cast; ring
  ev_mul := fun _ a b => by push_cast; ring
  ev_nn := fun _ a h _ => by have := of_decide_eq_true h; exact_mod_cast this
  ev_sp := fun _ a _ h _ => by have := of_decide_eq_true h; exact_mod_cast this

@[simp] theorem ev_rat (e : Unit) (q : ℚ) : Coef.ev e q = (q : ℝ) := rfl

section lists

variable {R : Type} [Coef R]

/-- evaluation of a polynomial with coefficients in `R` at `x` -/
noncomputable def lev (x : ℝ) (e : Coef.E R) : List R → ℝ
  | [] => 0
  | c :: p => Coef.ev e c + x * lev x e p

@[simp] theorem lev_nil (x : ℝ) (e : Coef.E R) : lev x e ([] : List R) = 0 := rfl

@[simp] theorem lev_cons (x : ℝ) (e : Coef.E R) (c : R) (p : List R) :
    lev x e (c :: p) = Coef.ev e c + x * lev x e p := rfl

noncomputable def ladd : List R → List R → List R
  | [], q => q
  | a :: p, [] => a :: p
  | a :: p, b :: q => Coef.add a b :: ladd p q

noncomputable def lsmul (c : ℚ) (p : List R) : List R := p.map (Coef.smul c)

noncomputable def lmul : List R → List R → List R
  | [], _ => []
  | c :: p, q => ladd (q.map (Coef.mul c)) (Coef.zero :: lmul p q)

theorem lev_ladd (x : ℝ) (e : Coef.E R) : ∀ p q : List R, lev x e (ladd p q) = lev x e p + lev x e q
  | [], q => by simp [ladd]
  | a :: p, [] => by simp [ladd]
  | a :: p, b :: q => by simp only [ladd, lev_cons, Coef.ev_add, lev_ladd x e p q]; ring

theorem lev_lsmul (x : ℝ) (e : Coef.E R) (c : ℚ) (p : List R) : lev x e (lsmul c p) = c * lev x e p := by
  induction p with
  | nil => simp [lsmul]
  | cons a p ih =>
    simp only [lsmul, List.map_cons, lev_cons, Coef.ev_smul] at ih ⊢
    rw [ih]; ring

theorem lev_map_mul (x : ℝ) (e : Coef.E R) (c : R) (q : List R) :
    lev x e (q.map (Coef.mul c)) = Coef.ev e c * lev x e q := by
  induction q with
  | nil => simp
  | cons a q ih => simp only [List.map_cons, lev_cons, Coef.ev_mul, ih]; ring

theorem lev_lmul (x : ℝ) (e : Coef.E R) (p q : List R) : lev x e (lmul p q) = lev x e p * lev x e q := by
  induction p with
  | nil => simp [lmul]
  | cons c p ih => simp only [lmul, lev_ladd, lev_map_mul, lev_cons, Coef.ev_zero, ih]; ring

theorem lev_nn (x : ℝ) (e : Coef.E R) (hx : 0 < x) (he : Coef.Pos e) (p : List R) (h : p.all Coef.nn = true) :
    0 ≤ lev x e p := by
  induction p with
  | nil => simp
  | cons c p ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    have := Coef.ev_nn e c h.1 he
    have := ih h.2
    simp only [lev_cons]; positivity

theorem lev_sp (x : ℝ) (e : Coef.E R) (hx : 0 < x) (he : Coef.Pos e) (p : List R) (h : p.all Coef.nn = true)
    (h' : p.any Coef.sp = true) : 0 < lev x e p := by
  induction p with
  | nil => simp at h'
  | cons c p ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    simp only [List.any_cons, Bool.or_eq_true] at h'
    simp only [lev_cons]
    rcases h' with h' | h'
    · have := Coef.ev_sp e c h.1 h' he
      have := lev_nn x e hx he p h.2
      positivity
    · have := Coef.ev_nn e c h.1 he
      have := ih h.2 h'
      positivity

noncomputable instance instCoefList : Coef (List R) where
  E := ℝ × Coef.E R
  ev := fun e p => lev e.1 e.2 p
  zero := []
  add := ladd
  smul := lsmul
  mul := lmul
  nn := fun p => p.all Coef.nn
  sp := fun p => p.any Coef.sp
  Pos := fun e => 0 < e.1 ∧ Coef.Pos e.2
  ev_zero := fun _ => rfl
  ev_add := fun e p q => lev_ladd e.1 e.2 p q
  ev_smul := fun e c p => lev_lsmul e.1 e.2 c p
  ev_mul := fun e p q => lev_lmul e.1 e.2 p q
  ev_nn := fun e p h he => lev_nn e.1 e.2 he.1 he.2 p h
  ev_sp := fun e p h h' he => lev_sp e.1 e.2 he.1 he.2 p h h'

@[simp] theorem ev_list (e : ℝ × Coef.E R) (p : List R) : Coef.ev e p = lev e.1 e.2 p := rfl

/-! ## The substitutions of the sign test -/

/-- the coefficients of `(1 + s)^m` -/
def onePow : ℕ → List ℚ
  | 0 => [1]
  | m + 1 => padd (onePow m) (0 :: onePow m)

theorem ev_onePow (m : ℕ) (s : ℝ) : ev (onePow m) s = (1 + s) ^ m := by
  induction m with
  | zero => simp [onePow]
  | succ m ih => simp only [onePow, ev_padd, ev_cons, ih]; push_cast; ring

/-- a polynomial with rational coefficients times a coefficient -/
noncomputable def scl (r : List ℚ) (c : R) : List R := r.map fun q => Coef.smul q c

theorem lev_scl (s : ℝ) (e : Coef.E R) (r : List ℚ) (c : R) : lev s e (scl r c) = ev r s * Coef.ev e c := by
  induction r with
  | nil => simp [scl]
  | cons a r ih =>
    simp only [scl, List.map_cons, lev_cons, Coef.ev_smul, ev_cons] at ih ⊢
    rw [ih]; ring

/-- times `lo + hi s` -/
noncomputable def mulLin (lo hi : ℚ) (p : List R) : List R := ladd (lsmul lo p) (Coef.zero :: lsmul hi p)

theorem lev_mulLin (s : ℝ) (e : Coef.E R) (lo hi : ℚ) (p : List R) :
    lev s e (mulLin lo hi p) = (lo + hi * s) * lev s e p := by
  simp only [mulLin, lev_ladd, lev_lsmul, lev_cons, Coef.ev_zero]; ring

/-- `(1 + s)^m p((lo + hi s)/(1 + s))` for `p` of degree at most `m` -/
noncomputable def trD (lo hi : ℚ) : ℕ → List R → List R
  | _, [] => []
  | m, c :: p => ladd (scl (onePow m) c) (mulLin lo hi (trD lo hi (m - 1) p))

theorem lev_trD (lo hi : ℚ) {s t : ℝ} (e : Coef.E R) (h : (lo : ℝ) + hi * s = t * (1 + s)) :
    ∀ (p : List R) (m : ℕ), p.length ≤ m + 1 → lev s e (trD lo hi m p) = (1 + s) ^ m * lev t e p := by
  intro p
  induction p with
  | nil => intro m _; simp [trD]
  | cons c p ih =>
    intro m hl
    simp only [trD, lev_ladd, lev_scl, ev_onePow, lev_mulLin, lev_cons]
    cases p with
    | nil => simp [trD]
    | cons c' p' =>
      obtain ⟨k, rfl⟩ : ∃ k, m = k + 1 := ⟨m - 1, by simp only [List.length_cons] at hl; omega⟩
      rw [Nat.add_sub_cancel, ih k (by simp only [List.length_cons] at hl ⊢; omega)]
      linear_combination ((1 + s) ^ k * lev t e (c' :: p')) * h

/-- `p(lo + s)` -/
noncomputable def trS (lo : ℚ) : List R → List R
  | [] => []
  | c :: p => ladd [c] (mulLin lo 1 (trS lo p))

theorem lev_trS (lo : ℚ) (s : ℝ) (e : Coef.E R) (p : List R) : lev s e (trS lo p) = lev (lo + s) e p := by
  induction p with
  | nil => simp [trS]
  | cons c p ih => simp only [trS, lev_ladd, lev_mulLin, lev_cons, lev_nil, ih]; push_cast; ring

/-- `p(c)`, a coefficient -/
noncomputable def hor (c : ℚ) : List R → R
  | [] => Coef.zero
  | a :: p => Coef.add a (Coef.smul c (hor c p))

theorem ev_hor (c : ℚ) (e : Coef.E R) (p : List R) : Coef.ev e (hor c p) = lev c e p := by
  induction p with
  | nil => simp [hor, Coef.ev_zero]
  | cons a p ih => simp only [hor, Coef.ev_add, Coef.ev_smul, ih, lev_cons]

end lists

/-- a side of a box: `lo < t < hi`, `lo < t`, or `t = c` -/
inductive Ivl
  | bnd (lo hi : ℚ)
  | gt (lo : ℚ)
  | pt (c : ℚ)

namespace Ivl

def mem : Ivl → ℝ → Prop
  | bnd lo hi, t => (lo : ℝ) < t ∧ t < hi
  | gt lo, t => (lo : ℝ) < t
  | pt c, t => t = c

/-- the positive variable of the substitution -/
noncomputable def s : Ivl → ℝ → ℝ
  | bnd lo hi, t => (t - lo) / (hi - t)
  | gt lo, t => t - lo
  | pt _, _ => 1

/-- the positive factor of the substitution -/
noncomputable def lam : Ivl → ℕ → ℝ → ℝ
  | bnd lo hi, m, t => (1 + (t - lo) / (hi - t)) ^ m
  | gt _, _, _ => 1
  | pt _, _, _ => 1

theorem s_pos {I : Ivl} {t : ℝ} (h : I.mem t) : 0 < I.s t := by
  cases I with
  | bnd lo hi => exact div_pos (by linarith [h.1]) (by linarith [h.2])
  | gt lo => simp only [s]; simp only [mem] at h; linarith
  | pt c => exact one_pos

theorem lam_pos {I : Ivl} (m : ℕ) {t : ℝ} (h : I.mem t) : 0 < I.lam m t := by
  cases I with
  | bnd lo hi =>
    have : 0 < (t - lo) / (hi - t) := div_pos (by linarith [h.1]) (by linarith [h.2])
    simp only [lam]; positivity
  | gt lo => exact one_pos
  | pt c => exact one_pos

/-- the side below `c'` -/
def setHi : Ivl → ℚ → Ivl
  | bnd lo _, c' => bnd lo c'
  | gt lo, c' => bnd lo c'
  | pt c, _ => pt c

/-- the side above `c` -/
def setLo : Ivl → ℚ → Ivl
  | bnd _ hi, c => bnd c hi
  | gt _, c => gt c
  | pt c₀, _ => pt c₀

theorem setHi_mem {I : Ivl} {t : ℝ} (h : I.mem t) {c' : ℚ} (hc : t < c') : (I.setHi c').mem t := by
  cases I with
  | bnd lo hi => exact ⟨h.1, hc⟩
  | gt lo => exact ⟨h, hc⟩
  | pt c => exact h

theorem setLo_mem {I : Ivl} {t : ℝ} (h : I.mem t) {c : ℚ} (hc : (c : ℝ) < t) : (I.setLo c).mem t := by
  cases I with
  | bnd lo hi => exact ⟨hc, h.2⟩
  | gt lo => exact hc
  | pt c => exact h

end Ivl

section lists2

variable {R : Type} [Coef R]

/-- the substitution of one variable -/
noncomputable def trI : Ivl → ℕ → List R → List R
  | .bnd lo hi, m, p => trD lo hi m p
  | .gt lo, _, p => trS lo p
  | .pt c, _, p => [hor c p]

theorem lev_trI {I : Ivl} {t : ℝ} (h : I.mem t) (e : Coef.E R) (m : ℕ) (p : List R) (hl : p.length ≤ m + 1) :
    lev (I.s t) e (trI I m p) = I.lam m t * lev t e p := by
  cases I with
  | bnd lo hi =>
    have hd : (0 : ℝ) < hi - t := by linarith [h.2]
    refine lev_trD lo hi e ?_ p m hl
    simp only [Ivl.s]; field_simp; ring
  | gt lo => simp only [trI, Ivl.s, Ivl.lam, lev_trS, one_mul]; congr 1; ring
  | pt c =>
    simp only [Ivl.mem] at h
    simp only [trI, Ivl.lam, lev_cons, lev_nil, ev_hor, one_mul, mul_zero, add_zero, h]

theorem lev_map_factor {R' : Type} [Coef R'] (f : R → R') (μ : ℝ) (x : ℝ) (e : Coef.E R) (e' : Coef.E R')
    (p : List R) (h : ∀ c ∈ p, Coef.ev e' (f c) = μ * Coef.ev e c) : lev x e' (p.map f) = μ * lev x e p := by
  induction p with
  | nil => simp
  | cons c p ih =>
    simp only [List.map_cons, lev_cons]
    rw [h c (by simp), ih fun c hc => h c (by simp [hc])]; ring

end lists2

/-! ## Polynomials in three variables -/

abbrev P1 := List ℚ
abbrev P2 := List P1
abbrev P3 := List P2

/-- the value at `(t 0, t 1, t 2)` -/
noncomputable def ev3 (p : P3) (t : Fin 3 → ℝ) : ℝ := lev (t 0) ((t 1, (t 2, ())) : ℝ × (ℝ × Unit)) p

noncomputable def a3 (p q : P3) : P3 := ladd p q
noncomputable def m3 (p q : P3) : P3 := lmul p q
noncomputable def s3 (c : ℚ) (p : P3) : P3 := lsmul c p
noncomputable def sub3 (p q : P3) : P3 := ladd p (lsmul (-1) q)

theorem ev3_a3 (p q : P3) (t : Fin 3 → ℝ) : ev3 (a3 p q) t = ev3 p t + ev3 q t := lev_ladd _ _ p q
theorem ev3_m3 (p q : P3) (t : Fin 3 → ℝ) : ev3 (m3 p q) t = ev3 p t * ev3 q t := lev_lmul _ _ p q
theorem ev3_s3 (c : ℚ) (p : P3) (t : Fin 3 → ℝ) : ev3 (s3 c p) t = c * ev3 p t := lev_lsmul _ _ c p
theorem ev3_sub3 (p q : P3) (t : Fin 3 → ℝ) : ev3 (sub3 p q) t = ev3 p t - ev3 q t := by
  simp only [sub3, ev3, lev_ladd, lev_lsmul]; push_cast; ring

/-- the substitution in the three variables -/
noncomputable def tr3 (B : Fin 3 → Ivl) (d : Fin 3 → ℕ) (p : P3) : P3 :=
  trI (B 0) (d 0) (p.map fun c => trI (B 1) (d 1) (c.map fun c' => trI (B 2) (d 2) c'))

/-- the degrees are at most `d` -/
def shp3 (d : Fin 3 → ℕ) (p : P3) : Bool :=
  decide (p.length ≤ d 0 + 1) && p.all fun c =>
    decide (c.length ≤ d 1 + 1) && c.all fun c' => decide (c'.length ≤ d 2 + 1)

/-- the degrees of `p` -/
def degs (p : P3) : Fin 3 → ℕ :=
  ![p.length - 1, (p.map List.length).foldr max 0 - 1,
    (p.map fun c => (c.map List.length).foldr max 0).foldr max 0 - 1]

/-- **the sign certificate**: `p > 0` on the box -/
noncomputable def posB (B : Fin 3 → Ivl) (p : P3) : Bool :=
  shp3 (degs p) p && (Coef.nn (tr3 B (degs p) p) && Coef.sp (tr3 B (degs p) p))

/-- `p ≠ 0` on the box -/
noncomputable def nzB (B : Fin 3 → Ivl) (p : P3) : Bool := posB B p || posB B (s3 (-1) p)

theorem tr3_ev (B : Fin 3 → Ivl) (d : Fin 3 → ℕ) (p : P3) (hs : shp3 d p = true) {t : Fin 3 → ℝ}
    (ht : ∀ v, (B v).mem (t v)) :
    lev ((B 0).s (t 0)) ((((B 1).s (t 1), ((B 2).s (t 2), ())) : ℝ × (ℝ × Unit))) (tr3 B d p) =
      (B 0).lam (d 0) (t 0) * ((B 1).lam (d 1) (t 1) * ((B 2).lam (d 2) (t 2) * ev3 p t)) := by
  simp only [shp3, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hs
  obtain ⟨h0, h12⟩ := hs
  rw [tr3, lev_trI (ht 0) _ _ _ (by simpa using h0)]
  congr 1
  rw [ev3, ← mul_assoc]
  refine lev_map_factor (R := P2) (R' := P2) _ _ _ ((t 1, (t 2, ())) : ℝ × (ℝ × Unit)) _ p fun c hc => ?_
  obtain ⟨h1, h2⟩ := h12 c hc
  rw [ev_list (R := P1), ev_list (R := P1), lev_trI (ht 1) _ _ _ (by simpa using h1), mul_assoc]
  congr 1
  refine lev_map_factor (R := P1) (R' := P1) _ _ _ ((t 2, ()) : ℝ × Unit) _ c fun c' hc' => ?_
  rw [ev_list (R := ℚ), ev_list (R := ℚ)]
  exact lev_trI (ht 2) _ _ _ (h2 c' hc')

theorem posB_sound {B : Fin 3 → Ivl} {p : P3} (h : posB B p = true) {t : Fin 3 → ℝ}
    (ht : ∀ v, (B v).mem (t v)) : 0 < ev3 p t := by
  simp only [posB, Bool.and_eq_true] at h
  obtain ⟨hs, hn, hp⟩ := h
  have e := tr3_ev B (degs p) p hs ht
  have pos : 0 < lev ((B 0).s (t 0)) ((((B 1).s (t 1), ((B 2).s (t 2), ())) : ℝ × (ℝ × Unit)))
      (tr3 B (degs p) p) :=
    Coef.ev_sp (R := P3) (((B 0).s (t 0), ((B 1).s (t 1), ((B 2).s (t 2), ()))) : ℝ × (ℝ × (ℝ × Unit))) _ hn hp
      ⟨Ivl.s_pos (ht 0), Ivl.s_pos (ht 1), Ivl.s_pos (ht 2), trivial⟩
  rw [e] at pos
  have l0 := Ivl.lam_pos (degs p 0) (ht 0)
  have l1 := Ivl.lam_pos (degs p 1) (ht 1)
  have l2 := Ivl.lam_pos (degs p 2) (ht 2)
  exact pos_of_mul_pos_right (pos_of_mul_pos_right (pos_of_mul_pos_right pos l0.le) l1.le) l2.le

theorem nzB_sound {B : Fin 3 → Ivl} {p : P3} (h : nzB B p = true) {t : Fin 3 → ℝ}
    (ht : ∀ v, (B v).mem (t v)) : ev3 p t ≠ 0 := by
  rcases Bool.or_eq_true_iff.1 h with h | h
  · exact (posB_sound h ht).ne'
  · have := posB_sound h ht
    rw [ev3_s3] at this
    push_cast at this
    linarith

/-! ## Corners depending on three parameters -/

/-- a vector whose coordinates are polynomials -/
abbrev PV3 := Fin 3 → P3

/-- its value -/
noncomputable def pv3 (v : PV3) (t : Fin 3 → ℝ) : Space := WithLp.toLp 2 fun k => ev3 (v k) t

@[simp] theorem pv3_apply (v : PV3) (t : Fin 3 → ℝ) (k : Fin 3) : pv3 v t k = ev3 (v k) t := rfl

noncomputable def vsub3 (u v : PV3) : PV3 := fun k => sub3 (u k) (v k)

theorem pv3_vsub3 (u v : PV3) (t : Fin 3 → ℝ) : pv3 (vsub3 u v) t = pv3 u t - pv3 v t := by
  ext k; simp [vsub3, ev3_sub3]

/-- the quadratic form with Gram matrix `G` -/
noncomputable def qG3 (G : Fin 3 → Fin 3 → ℚ) (v : PV3) : P3 :=
  a3 (a3 (a3 (s3 (G 0 0) (m3 (v 0) (v 0))) (s3 (G 0 1) (m3 (v 0) (v 1))))
      (a3 (s3 (G 0 2) (m3 (v 0) (v 2))) (s3 (G 1 0) (m3 (v 1) (v 0)))))
    (a3 (a3 (s3 (G 1 1) (m3 (v 1) (v 1))) (s3 (G 1 2) (m3 (v 1) (v 2))))
      (a3 (s3 (G 2 0) (m3 (v 2) (v 0))) (a3 (s3 (G 2 1) (m3 (v 2) (v 1)))
        (s3 (G 2 2) (m3 (v 2) (v 2))))))

theorem ev3_qG3 (G : Fin 3 → Fin 3 → ℚ) (v : PV3) (t : Fin 3 → ℝ) : ev3 (qG3 G v) t = gform G (pv3 v t) := by
  simp only [qG3, ev3_a3, ev3_s3, ev3_m3, gform, Fin.sum_univ_three, pv3_apply]; ring

/-- the determinant of three vectors -/
noncomputable def dP3 (u v w : PV3) : P3 :=
  sub3 (a3 (m3 (u 0) (sub3 (m3 (v 1) (w 2)) (m3 (v 2) (w 1))))
    (m3 (u 2) (sub3 (m3 (v 0) (w 1)) (m3 (v 1) (w 0)))))
    (m3 (u 1) (sub3 (m3 (v 0) (w 2)) (m3 (v 2) (w 0))))

theorem ev3_dP3 (u v w : PV3) (t : Fin 3 → ℝ) : ev3 (dP3 u v w) t = rdet (pv3 u t) (pv3 v t) (pv3 w t) := by
  simp only [dP3, ev3_sub3, ev3_a3, ev3_m3, rdet, pv3_apply]; ring

/-- the linear functional `z ↦ w(t) · z` -/
noncomputable def linP3 (w : PV3) (t : Fin 3 → ℝ) (z : Space) : ℝ :=
  ev3 (w 0) t * z 0 + ev3 (w 1) t * z 1 + ev3 (w 2) t * z 2

theorem linP3_isLinear (w : PV3) (t : Fin 3 → ℝ) : IsLinearMap ℝ (linP3 w t) where
  map_add x y := by simp only [linP3, PiLp.add_apply]; ring
  map_smul a x := by simp only [linP3, PiLp.smul_apply, smul_eq_mul]; ring

noncomputable def lw3 (w v : PV3) : P3 := a3 (m3 (w 0) (v 0)) (a3 (m3 (w 1) (v 1)) (m3 (w 2) (v 2)))

theorem ev3_lw3 (w v : PV3) (t : Fin 3 → ℝ) : ev3 (lw3 w v) t = linP3 w t (pv3 v t) := by
  simp only [lw3, ev3_a3, ev3_m3, linP3, pv3_apply]; ring

/-- squared distances between corners -/
noncomputable def dT3 {n : ℕ} (G : Fin 3 → Fin 3 → ℚ) (cp : Fin n → PV3) (i j : Fin n) : P3 :=
  qG3 G (vsub3 (cp i) (cp j))

/-- orientation of four corners -/
noncomputable def oT3 {n : ℕ} (cp : Fin n → PV3) (a b c d : Fin n) : P3 :=
  dP3 (vsub3 (cp b) (cp a)) (vsub3 (cp c) (cp a)) (vsub3 (cp d) (cp a))

/-- every corner is the only maximum of a linear functional `w i` on the corners, on the whole box -/
noncomputable def extB {n : ℕ} (B : Fin 3 → Ivl) (cp : Fin n → PV3) (w : Fin n → PV3) : Bool :=
  (List.finRange n).all fun i => (List.finRange n).all fun j =>
    j == i || posB B (sub3 (lw3 (w i) (cp i)) (lw3 (w i) (cp j)))

/-! ## The core, for corners given as points -/

/-- an isometry of determinant `-1` mapping the piece onto itself permutes the corners (injectively), keeping the
squared distances and reversing the orientation -/
theorem chiral_core_pts {n : ℕ} [NeZero n] (A : Space ≃L[ℝ] Space)
    (hA : 0 < LinearMap.det (A.toLinearEquiv : Space →ₗ[ℝ] Space)) (G : Fin 3 → Fin 3 → ℚ) {κ : ℝ} (hκ : 0 < κ)
    (hG : ∀ x : Space, ‖A x‖ ^ 2 = κ * gform G x) (c : Fin n → Space)
    (hext : ∀ i, ∃ f : Space → ℝ, IsLinearMap ℝ f ∧ ∀ j, j ≠ i → f (c j) < f (c i))
    (σ : Space ≃ᵃⁱ[ℝ] Space) (hσ : σ '' (A '' convexHull ℝ (range c)) = A '' convexHull ℝ (range c))
    (hdet : idet σ = -1) :
    ∃ π : Fin n → Fin n, Function.Injective π ∧ (∀ i j, gform G (c (π i) - c (π j)) = gform G (c i - c j)) ∧
      rdet (c (π 1) - c (π 0)) (c (π 2) - c (π 0)) (c (π 3) - c (π 0)) =
        -rdet (c 1 - c 0) (c 2 - c 0) (c 3 - c 0) := by
  set S := range c with hS
  set P := A '' convexHull ℝ S with hP
  have hEP : P.extremePoints ℝ = A '' (convexHull ℝ S).extremePoints ℝ := (image_extremePoints A _).symm
  have hcorner : ∀ i, A (c i) ∈ P.extremePoints ℝ := by
    intro i
    rw [hEP]
    obtain ⟨f, hf, hfi⟩ := hext i
    refine mem_image_of_mem _ (extreme_of_lin (finite_range _) ⟨i, rfl⟩ f hf ?_)
    rintro y ⟨j, rfl⟩ hji
    exact hfi j fun e => hji (by rw [e])
  have hmap : ∀ i, ∃ j, σ (A (c i)) = A (c j) := by
    intro i
    have h1 := extreme_map σ hσ (hcorner i)
    rw [hEP] at h1
    obtain ⟨y, hy, hyx⟩ := h1
    obtain ⟨j, rfl⟩ := extremePoints_convexHull_subset hy
    exact ⟨j, hyx.symm⟩
  choose π hπ using hmap
  have hcinj : Function.Injective c := by
    intro i j hij
    by_contra hne
    obtain ⟨f, -, hfi⟩ := hext i
    have := hfi j (Ne.symm hne)
    rw [hij] at this
    exact lt_irrefl _ this
  refine ⟨π, fun i j hij => ?_, fun i j => ?_, ?_⟩
  · have : σ (A (c i)) = σ (A (c j)) := by rw [hπ, hπ, hij]
    exact hcinj (A.injective (σ.injective this))
  · have e1 : ‖A (c (π i)) - A (c (π j))‖ = ‖A (c i) - A (c j)‖ := by
      rw [← hπ i, ← hπ j, ← dist_eq_norm, ← dist_eq_norm, σ.dist_map]
    rw [← map_sub, ← map_sub] at e1
    have e2 := congrArg (· ^ 2) e1
    simp only [hG] at e2
    exact mul_left_cancel₀ hκ.ne' e2
  · set L := (σ.linearIsometryEquiv.toLinearEquiv : Space →ₗ[ℝ] Space)
    have hL : ∀ x y : Space, σ x - σ y = L (x - y) := by
      intro x y
      have := σ.map_vsub x y
      simpa [L, vsub_eq_sub] using this.symm
    have hdA : ∀ u v w : Space, rdet (A u) (A v) (A w) =
        LinearMap.det (A.toLinearEquiv : Space →ₗ[ℝ] Space) * rdet u v w := fun u v w =>
      rdet_map (A.toLinearEquiv : Space →ₗ[ℝ] Space) u v w
    have hv : ∀ k, A (c (π k) - c (π 0)) = L (A (c k - c 0)) := by
      intro k; rw [map_sub, map_sub, ← hπ, ← hπ, hL]
    have e1 := hdA (c (π 1) - c (π 0)) (c (π 2) - c (π 0)) (c (π 3) - c (π 0))
    rw [hv 1, hv 2, hv 3, rdet_map, hdA] at e1
    have hdL : LinearMap.det L = -1 := hdet
    rw [hdL] at e1
    have key : rdet (c (π 1) - c (π 0)) (c (π 2) - c (π 0)) (c (π 3) - c (π 0)) *
        LinearMap.det (A.toLinearEquiv : Space →ₗ[ℝ] Space) =
        -rdet (c 1 - c 0) (c 2 - c 0) (c 3 - c 0) * LinearMap.det (A.toLinearEquiv : Space →ₗ[ℝ] Space) := by
      linarith
    exact mul_right_cancel₀ hA.ne' key

/-! ## The search over corner maps -/

/-- a combination `Σ q · (d(π i, π j) − d(i, j))` with polynomial multipliers -/
abbrev Cmb (n : ℕ) := List (P3 × Fin n × Fin n)

noncomputable def cmbP {n : ℕ} (d : Fin n → Fin n → P3) (π : Fin n → Fin n) : Cmb n → P3
  | [] => []
  | q :: cm => a3 (m3 q.1 (sub3 (d (π q.2.1) (π q.2.2)) (d q.2.1 q.2.2))) (cmbP d π cm)

theorem ev3_cmbP {n : ℕ} {d : Fin n → Fin n → P3} {π : Fin n → Fin n} {t : Fin 3 → ℝ}
    (hd : ∀ i j, ev3 (d (π i) (π j)) t = ev3 (d i j) t) (cm : Cmb n) : ev3 (cmbP d π cm) t = 0 := by
  induction cm with
  | nil => rfl
  | cons q cm ih => simp only [cmbP, ev3_a3, ev3_m3, ev3_sub3, hd, ih]; ring

/-- the distance of corners `x, y` differs from that of `i, j` on the whole box -/
noncomputable def neB {n : ℕ} (B : Fin 3 → Ivl) (d : Fin n → Fin n → P3) (i j x y : Fin n) : Bool :=
  nzB B (sub3 (d x y) (d i j))

section search

variable {n : ℕ} [NeZero n] (B : Fin 3 → Ivl) (d : Fin n → Fin n → P3) (o : Fin n → Fin n → Fin n → Fin n → P3)

noncomputable def k1 (a b : Fin n) : Bool := b == a || neB B d 0 1 a b
noncomputable def k2 (a b c : Fin n) : Bool := c == a || c == b || neB B d 0 2 a c || neB B d 1 2 b c
noncomputable def k3 (a b c e : Fin n) : Bool :=
  e == a || e == b || e == c || neB B d 0 3 a e || neB B d 1 3 b e || neB B d 2 3 c e ||
    nzB B (a3 (o a b c e) (o 0 1 2 3))
noncomputable def k4 (a b c e g : Fin n) : Bool :=
  g == a || g == b || g == c || g == e || neB B d 0 4 a g || neB B d 1 4 b g || neB B d 2 4 c g ||
    neB B d 3 4 e g

end search

section search6

variable (B : Fin 3 → Ivl) (d : Fin 6 → Fin 6 → P3) (o : Fin 6 → Fin 6 → Fin 6 → Fin 6 → P3)

noncomputable def k5 (ex : List (Cmb 6)) (a b c e g k : Fin 6) : Bool :=
  k == a || k == b || k == c || k == e || k == g || neB B d 0 5 a k || neB B d 1 5 b k || neB B d 2 5 c k ||
    neB B d 3 5 e k || neB B d 4 5 g k || ex.any fun cm => nzB B (cmbP d ![a, b, c, e, g, k] cm)

/-- no injective map of the six corners keeping the distances reverses the orientation -/
noncomputable def chk6M (ex : List (Cmb 6)) : Bool :=
  nzB B (o 0 1 2 3) && (List.finRange 6).all fun a => (List.finRange 6).all fun b =>
    k1 B d a b || (List.finRange 6).all fun c =>
      k2 B d a b c || (List.finRange 6).all fun e =>
        k3 B d o a b c e || (List.finRange 6).all fun g =>
          k4 B d a b c e g || (List.finRange 6).all fun k => k5 B d ex a b c e g k

variable {B d o}

theorem chk6M_sound {ex : List (Cmb 6)} (h : chk6M B d o ex = true) {t : Fin 3 → ℝ}
    (ht : ∀ v, (B v).mem (t v)) (π : Fin 6 → Fin 6) (hinj : Function.Injective π)
    (hd : ∀ i j, ev3 (d (π i) (π j)) t = ev3 (d i j) t)
    (ho : ev3 (o (π 0) (π 1) (π 2) (π 3)) t = -ev3 (o 0 1 2 3) t) : False := by
  simp only [chk6M, Bool.and_eq_true, Bool.or_eq_true, List.all_eq_true, List.mem_finRange, forall_const] at h
  obtain ⟨h0, h⟩ := h
  have N : ∀ {i j : Fin 6}, neB B d i j (π i) (π j) = true → False := by
    intro i j hn
    have := nzB_sound hn ht
    rw [ev3_sub3, hd] at this
    exact this (sub_self _)
  have J : ∀ {i j : Fin 6}, π i = π j → i ≠ j → False := fun e hne => hne (hinj e)
  rcases h (π 0) (π 1) with h1 | h1
  · simp only [k1, Bool.or_eq_true, beq_iff_eq] at h1
    rcases h1 with h1 | h1
    · exact J h1 (by decide)
    · exact N h1
  rcases h1 (π 2) with h2 | h2
  · simp only [k2, Bool.or_eq_true, beq_iff_eq] at h2
    rcases h2 with ((h2 | h2) | h2) | h2
    · exact J h2 (by decide)
    · exact J h2 (by decide)
    · exact N h2
    · exact N h2
  rcases h2 (π 3) with h3 | h3
  · simp only [k3, Bool.or_eq_true, beq_iff_eq] at h3
    rcases h3 with (((((h3 | h3) | h3) | h3) | h3) | h3) | h3
    · exact J h3 (by decide)
    · exact J h3 (by decide)
    · exact J h3 (by decide)
    · exact N h3
    · exact N h3
    · exact N h3
    · have := nzB_sound h3 ht
      rw [ev3_a3, ho] at this
      exact this (by ring)
  rcases h3 (π 4) with h4 | h4
  · simp only [k4, Bool.or_eq_true, beq_iff_eq] at h4
    rcases h4 with ((((((h4 | h4) | h4) | h4) | h4) | h4) | h4) | h4
    · exact J h4 (by decide)
    · exact J h4 (by decide)
    · exact J h4 (by decide)
    · exact J h4 (by decide)
    · exact N h4
    · exact N h4
    · exact N h4
    · exact N h4
  have h5 := h4 (π 5)
  simp only [k5, Bool.or_eq_true, beq_iff_eq, List.any_eq_true] at h5
  rcases h5 with (((((((((h5 | h5) | h5) | h5) | h5) | h5) | h5) | h5) | h5) | h5) | h5
  · exact J h5 (by decide)
  · exact J h5 (by decide)
  · exact J h5 (by decide)
  · exact J h5 (by decide)
  · exact J h5 (by decide)
  · exact N h5
  · exact N h5
  · exact N h5
  · exact N h5
  · exact N h5
  · obtain ⟨cm, -, hcm⟩ := h5
    have hπ : (![π 0, π 1, π 2, π 3, π 4, π 5] : Fin 6 → Fin 6) = π := by
      funext i; fin_cases i <;> rfl
    rw [hπ] at hcm
    exact nzB_sound hcm ht (ev3_cmbP hd cm)

end search6

section search5

variable (B : Fin 3 → Ivl) (d : Fin 5 → Fin 5 → P3) (o : Fin 5 → Fin 5 → Fin 5 → Fin 5 → P3)

/-- no injective map of the five corners keeping the distances reverses the orientation -/
noncomputable def chk5M (ex : List (Cmb 5)) : Bool :=
  nzB B (o 0 1 2 3) && (List.finRange 5).all fun a => (List.finRange 5).all fun b =>
    k1 B d a b || (List.finRange 5).all fun c =>
      k2 B d a b c || (List.finRange 5).all fun e =>
        k3 B d o a b c e || (List.finRange 5).all fun g =>
          k4 B d a b c e g || ex.any fun cm => nzB B (cmbP d ![a, b, c, e, g] cm)

variable {B d o}

theorem chk5M_sound {ex : List (Cmb 5)} (h : chk5M B d o ex = true) {t : Fin 3 → ℝ}
    (ht : ∀ v, (B v).mem (t v)) (π : Fin 5 → Fin 5) (hinj : Function.Injective π)
    (hd : ∀ i j, ev3 (d (π i) (π j)) t = ev3 (d i j) t)
    (ho : ev3 (o (π 0) (π 1) (π 2) (π 3)) t = -ev3 (o 0 1 2 3) t) : False := by
  simp only [chk5M, Bool.and_eq_true, Bool.or_eq_true, List.all_eq_true, List.mem_finRange, forall_const,
    List.any_eq_true] at h
  obtain ⟨h0, h⟩ := h
  have N : ∀ {i j : Fin 5}, neB B d i j (π i) (π j) = true → False := by
    intro i j hn
    have := nzB_sound hn ht
    rw [ev3_sub3, hd] at this
    exact this (sub_self _)
  have J : ∀ {i j : Fin 5}, π i = π j → i ≠ j → False := fun e hne => hne (hinj e)
  rcases h (π 0) (π 1) with h1 | h1
  · simp only [k1, Bool.or_eq_true, beq_iff_eq] at h1
    rcases h1 with h1 | h1
    · exact J h1 (by decide)
    · exact N h1
  rcases h1 (π 2) with h2 | h2
  · simp only [k2, Bool.or_eq_true, beq_iff_eq] at h2
    rcases h2 with ((h2 | h2) | h2) | h2
    · exact J h2 (by decide)
    · exact J h2 (by decide)
    · exact N h2
    · exact N h2
  rcases h2 (π 3) with h3 | h3
  · simp only [k3, Bool.or_eq_true, beq_iff_eq] at h3
    rcases h3 with (((((h3 | h3) | h3) | h3) | h3) | h3) | h3
    · exact J h3 (by decide)
    · exact J h3 (by decide)
    · exact J h3 (by decide)
    · exact N h3
    · exact N h3
    · exact N h3
    · have := nzB_sound h3 ht
      rw [ev3_a3, ho] at this
      exact this (by ring)
  rcases h3 (π 4) with h4 | h4
  · simp only [k4, Bool.or_eq_true, beq_iff_eq] at h4
    rcases h4 with ((((((h4 | h4) | h4) | h4) | h4) | h4) | h4) | h4
    · exact J h4 (by decide)
    · exact J h4 (by decide)
    · exact J h4 (by decide)
    · exact J h4 (by decide)
    · exact N h4
    · exact N h4
    · exact N h4
    · exact N h4
  · obtain ⟨cm, -, hcm⟩ := h4
    have hπ : (![π 0, π 1, π 2, π 3, π 4] : Fin 5 → Fin 5) = π := by
      funext i; fin_cases i <;> rfl
    rw [hπ] at hcm
    exact nzB_sound hcm ht (ev3_cmbP hd cm)

end search5

/-! ## Covers of a box -/

/-- a tree of cuts; each leaf carries the combinations used by its search -/
inductive Tr (α : Type)
  | leaf (ex : List α)
  | splitO (v : Fin 3) (c c' : ℚ) (L R : Tr α)
  | splitE (v : Fin 3) (c : ℚ) (L M R : Tr α)

/-- the check `ok` passes on every leaf of the cover -/
def chkTg {α : Type} (ok : (Fin 3 → Ivl) → List α → Bool) : (Fin 3 → Ivl) → Tr α → Bool
  | B, .leaf ex => ok B ex
  | B, .splitO v c c' L R => decide (c < c') && (chkTg ok (Function.update B v ((B v).setHi c')) L &&
      chkTg ok (Function.update B v ((B v).setLo c)) R)
  | B, .splitE v c L M R => chkTg ok (Function.update B v ((B v).setHi c)) L &&
      (chkTg ok (Function.update B v (.pt c)) M && chkTg ok (Function.update B v ((B v).setLo c)) R)

theorem mem_update {B : Fin 3 → Ivl} {t : Fin 3 → ℝ} (ht : ∀ v, (B v).mem (t v)) (v : Fin 3) {I : Ivl}
    (hI : I.mem (t v)) : ∀ u, (Function.update B v I u).mem (t u) := by
  intro u
  by_cases hu : u = v
  · subst hu; rw [Function.update_self]; exact hI
  · rw [Function.update_of_ne hu]; exact ht u

/-- every point of the box lies in a box on which the check passed -/
theorem chkTg_sound {α : Type} {ok : (Fin 3 → Ivl) → List α → Bool} {t : Fin 3 → ℝ} :
    ∀ (T : Tr α) (B : Fin 3 → Ivl), chkTg ok B T = true → (∀ v, (B v).mem (t v)) →
      ∃ (B' : Fin 3 → Ivl) (ex : List α), (∀ v, (B' v).mem (t v)) ∧ ok B' ex = true := by
  intro T
  induction T with
  | leaf ex =>
    intro B h ht
    exact ⟨B, ex, ht, h⟩
  | splitO v c c' L R ihL ihR =>
    intro B h ht
    simp only [chkTg, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨hc, hL, hR⟩ := h
    have hc' : (c : ℝ) < c' := by exact_mod_cast hc
    by_cases hv : t v < c'
    · exact ihL _ hL (mem_update ht v (Ivl.setHi_mem (ht v) hv))
    · exact ihR _ hR (mem_update ht v (Ivl.setLo_mem (ht v) (by linarith)))
  | splitE v c L M R ihL ihM ihR =>
    intro B h ht
    simp only [chkTg, Bool.and_eq_true] at h
    obtain ⟨hL, hM, hR⟩ := h
    rcases lt_trichotomy (t v) c with hv | hv | hv
    · exact ihL _ hL (mem_update ht v (Ivl.setHi_mem (ht v) hv))
    · exact ihM _ hM (mem_update ht v (by simp only [Ivl.mem]; exact hv))
    · exact ihR _ hR (mem_update ht v (Ivl.setLo_mem (ht v) hv))

/-- the search of six corners passes on every leaf of the cover -/
noncomputable def chkT (G : Fin 3 → Fin 3 → ℚ) (cp w : Fin 6 → PV3) : (Fin 3 → Ivl) → Tr (Cmb 6) → Bool :=
  chkTg fun B ex => extB B cp w && chk6M B (dT3 G cp) (oT3 cp) ex

/-- the search of five corners passes on every leaf of the cover -/
noncomputable def chkT5 (G : Fin 3 → Fin 3 → ℚ) (cp w : Fin 5 → PV3) : (Fin 3 → Ivl) → Tr (Cmb 5) → Bool :=
  chkTg fun B ex => extB B cp w && chk5M B (dT3 G cp) (oT3 cp) ex

theorem hull_frame' {n : ℕ} (A : Space ≃L[ℝ] Space) (c c' : Fin n → Space) (hc : ∀ i, c i = A (c' i)) :
    convexHull ℝ (range c) = A '' convexHull ℝ (range c') := by
  rw [← ContinuousLinearEquiv.coe_toLinearEquiv, ← LinearEquiv.coe_toLinearMap, LinearMap.image_convexHull,
    ← range_comp]
  congr 2
  funext i
  exact hc i

theorem ext_pts {n : ℕ} {B : Fin 3 → Ivl} {cp w : Fin n → PV3} (hext : extB B cp w = true) {t : Fin 3 → ℝ}
    (ht : ∀ v, (B v).mem (t v)) :
    ∀ i, ∃ f : Space → ℝ, IsLinearMap ℝ f ∧ ∀ j, j ≠ i → f (pv3 (cp j) t) < f (pv3 (cp i) t) := by
  intro i
  refine ⟨linP3 (w i) t, linP3_isLinear _ _, fun j hji => ?_⟩
  have h := hext
  simp only [extB, List.all_eq_true, List.mem_finRange, forall_const, Bool.or_eq_true, beq_iff_eq] at h
  rcases h i j with e | e
  · exact absurd e hji
  · have := posB_sound e ht
    rw [ev3_sub3, ev3_lw3, ev3_lw3] at this
    linarith

/-- **chirality from a checked cover of the box of parameters, six corners**: the corners are `A` applied to
polynomial points in up to three parameters `t`, and the parameters lie in the box -/
theorem chiral6M (B : Fin 3 → Ivl) (T : Tr (Cmb 6)) {t : Fin 3 → ℝ} (ht : ∀ v, (B v).mem (t v))
    (A : Space ≃L[ℝ] Space) (hA : 0 < LinearMap.det (A.toLinearEquiv : Space →ₗ[ℝ] Space))
    (G : Fin 3 → Fin 3 → ℚ) {κ : ℝ} (hκ : 0 < κ) (hG : ∀ x : Space, ‖A x‖ ^ 2 = κ * gform G x)
    (cp w : Fin 6 → PV3) (hchk : chkT G cp w B T = true) (c : Fin 6 → Space)
    (hc : ∀ i, c i = A (pv3 (cp i) t)) {P : Set Space} (hP : P = convexHull ℝ (range c)) :
    ¬ ∃ σ : Space ≃ᵃⁱ[ℝ] Space, idet σ = -1 ∧ σ '' P = P := by
  rintro ⟨σ, hdet, hσ⟩
  rw [hull_frame' A c (fun i => pv3 (cp i) t) hc] at hP
  subst hP
  obtain ⟨B', ex, ht', hok⟩ := chkTg_sound T B hchk ht
  simp only [Bool.and_eq_true] at hok
  obtain ⟨π, hinj, hd, ho⟩ :=
    chiral_core_pts A hA G hκ hG (fun i => pv3 (cp i) t) (ext_pts hok.1 ht') σ hσ hdet
  refine chk6M_sound hok.2 ht' π hinj (fun i j => ?_) ?_
  · simp only [dT3, ev3_qG3, pv3_vsub3]; exact hd i j
  · simp only [oT3, ev3_dP3, pv3_vsub3]; exact ho

/-- **chirality from a checked cover of the box of parameters, five corners** -/
theorem chiral5M (B : Fin 3 → Ivl) (T : Tr (Cmb 5)) {t : Fin 3 → ℝ} (ht : ∀ v, (B v).mem (t v))
    (A : Space ≃L[ℝ] Space) (hA : 0 < LinearMap.det (A.toLinearEquiv : Space →ₗ[ℝ] Space))
    (G : Fin 3 → Fin 3 → ℚ) {κ : ℝ} (hκ : 0 < κ) (hG : ∀ x : Space, ‖A x‖ ^ 2 = κ * gform G x)
    (cp w : Fin 5 → PV3) (hchk : chkT5 G cp w B T = true) (c : Fin 5 → Space)
    (hc : ∀ i, c i = A (pv3 (cp i) t)) {P : Set Space} (hP : P = convexHull ℝ (range c)) :
    ¬ ∃ σ : Space ≃ᵃⁱ[ℝ] Space, idet σ = -1 ∧ σ '' P = P := by
  rintro ⟨σ, hdet, hσ⟩
  rw [hull_frame' A c (fun i => pv3 (cp i) t) hc] at hP
  subst hP
  obtain ⟨B', ex, ht', hok⟩ := chkTg_sound T B hchk ht
  simp only [Bool.and_eq_true] at hok
  obtain ⟨π, hinj, hd, ho⟩ :=
    chiral_core_pts A hA G hκ hG (fun i => pv3 (cp i) t) (ext_pts hok.1 ht') σ hσ hdet
  refine chk5M_sound hok.2 ht' π hinj (fun i j => ?_) ?_
  · simp only [dT3, ev3_qG3, pv3_vsub3]; exact hd i j
  · simp only [oT3, ev3_dP3, pv3_vsub3]; exact ho

end Multi

end GoldbergRevisited
