module

public import Mathlib
public import DictoStacking.Stacking
public import DictoStacking.Bonds
public import DictoStacking.Hexagons
public import DictoStacking.Reduction

@[expose] public section

/-!
# The composition step: Theorem 2 (b), (c) for every word (paper #127)

`Stacking` builds the tiling `𝒯_w` of a word `w` (`true` = h) by moving the layer between the planes `s = 4(m - 1)` and
`s = 4m` by `gZ w M m`; at each h plane `s = 4n` (`n ≥ 1`) everything above is turned by 60° about the line through `M n`
along `(1, -1, -1)`. `Bonds` and `Hexagons` prove the local facts in the reference tiling `inTh` (coordinates ×6), which is
regular below the plane `s = 0` and turned at it.

Here, for every word whose axes are diamond bonds crossing their planes (`axesOK`):

* `composition`: around every plane `s = 4m` the two adjacent layers of `𝒯_w` are an exact rigid copy (`frame`, a motion
  keeping squared distances, applied to integer points scaled by 1/6) of a window of `inTh`: the window across the plane
  `s = 0` (where `inTh` is turned) when the letter of the plane is h, the window across the plane `s = -24` (where `inTh` is
  regular on both sides) when it is c.
* `four_bonds`: every core of `𝒯_w` has exactly four cores at the bond distance `√3`.
* `hexagons`: across every bond the six vertices of each core facing the other core are the same six points.
* `corners`: every corner of every small tetrahedron is a corner of exactly one other small tetrahedron.
* `letters_across`: at a bond across a plane, the squared distances between the other neighbours of its two ends are
  `25/3` or `49/3` when the plane's letter is h (eclipsed: each neighbour has its mirror image at `25/3`) and `11` or `19`
  when it is c (staggered).
* `letters_inside`: at a bond inside a layer, those squared distances are `11` or `19` (staggered), in every word.

Each core is described from the plane it is nearest to (`nearP`), where all its bonds and shared corners lie in that plane's
two layers. With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv isH isHI reg inTh inThM back3M ex3 div3 Bh A1 A2 T9 T15 OH OHI OTH OTHI SH SHI STH STHI SAll
  Off Sm Pairs dot facing bonds_h hexagons_h corners_h any_axis)

/-! ## Integer points scaled by 6, and the turn on them -/

/-- The point of space with coordinates `e / 6`. -/
noncomputable def unscale (e : Z3) : P := ((e.1 : ℝ) / 6, (e.2.1 : ℝ) / 6, (e.2.2 : ℝ) / 6)

/-- Squared length of an integer vector. -/
def sqZ (v : Z3) : ℤ := v.1 * v.1 + v.2.1 * v.2.1 + v.2.2 * v.2.2

theorem unscale_add (a b : Z3) : unscale (a + b) = unscale a + unscale b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b
  simp only [unscale, Prod.mk_add_mk, Prod.mk.injEq, Int.cast_add]; refine ⟨by ring, by ring, by ring⟩

theorem unscale_sub (a b : Z3) : unscale (a - b) = unscale a - unscale b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b
  simp only [unscale, Prod.mk_sub_mk, Prod.mk.injEq, Int.cast_sub]; refine ⟨by ring, by ring, by ring⟩

theorem unscale_inj {x y : Z3} (h : unscale x = unscale y) : x = y := by
  obtain ⟨a, b, c⟩ := x; obtain ⟨a', b', c'⟩ := y
  simp only [unscale, Prod.mk.injEq] at h
  obtain ⟨h1, h2, h3⟩ := h
  have e1 : (a : ℝ) = a' := by linarith
  have e2 : (b : ℝ) = b' := by linarith
  have e3 : (c : ℝ) = c' := by linarith
  simp only [Prod.mk.injEq]; exact ⟨by exact_mod_cast e1, by exact_mod_cast e2, by exact_mod_cast e3⟩

theorem sv_add (a b : Z3) : sv (a + b) = sv a + sv b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; simp only [sv, Prod.mk_add_mk]; ring

theorem sv_sub (a b : Z3) : sv (a - b) = sv a - sv b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; simp only [sv, Prod.mk_sub_mk]; ring

theorem sv_zero : sv (0 : Z3) = 0 := by decide

theorem sv_c12 (L : ℤ) : sv ((0, 12 * L, 12 * L) : Z3) = -24 * L := by simp only [sv]; ring

theorem dvd_sv_zero : (3 : ℤ) ∣ sv (0 : Z3) := by rw [sv_zero]; exact dvd_zero 3

/-- The 60° turn `rot` on integer points (exact when `3 ∣ s`). -/
def rotZ (o : Z3) : Z3 :=
  ((2 * o.1 + o.2.1 - 2 * o.2.2) / 3, (-2 * o.1 + 2 * o.2.1 - o.2.2) / 3, (o.1 + 2 * o.2.1 + 2 * o.2.2) / 3)

theorem cast_div3 {n : ℤ} (h : (3 : ℤ) ∣ n) : ((n / 3 : ℤ) : ℝ) = (n : ℝ) / 3 := by
  obtain ⟨k, rfl⟩ := h
  rw [Int.mul_ediv_cancel_left _ (by norm_num)]; push_cast; ring

theorem rotZ_spec (o : Z3) (h : (3 : ℤ) ∣ sv o) : unscale (rotZ o) = rot (unscale o) := by
  obtain ⟨a, b, c⟩ := o
  simp only [sv] at h
  have h1 : (3 : ℤ) ∣ 2 * a + b - 2 * c := by omega
  have h2 : (3 : ℤ) ∣ -2 * a + 2 * b - c := by omega
  have h3 : (3 : ℤ) ∣ a + 2 * b + 2 * c := by omega
  simp only [unscale, rotZ, rot]
  rw [cast_div3 h1, cast_div3 h2, cast_div3 h3]
  simp only [Prod.mk.injEq]; push_cast
  refine ⟨by ring, by ring, by ring⟩

theorem sv_rotZ (o : Z3) (h : (3 : ℤ) ∣ sv o) : sv (rotZ o) = sv o := by
  obtain ⟨a, b, c⟩ := o; simp only [sv, rotZ] at h ⊢; omega

theorem rotZ_add {a b : Z3} (ha : (3 : ℤ) ∣ sv a) (hb : (3 : ℤ) ∣ sv b) : rotZ (a + b) = rotZ a + rotZ b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b
  simp only [sv] at ha hb
  simp only [rotZ, Prod.mk_add_mk, Prod.mk.injEq]; refine ⟨by omega, by omega, by omega⟩

theorem rotZ_zero : rotZ 0 = 0 := by decide

/-- The turn on the remainder lists: turned offsets are the turned H and HI offsets. -/
theorem map_OH : OH.map rotZ = OTH := by decide
theorem map_OHI : OHI.map rotZ = OTHI := by decide
theorem map_SH : SH.map rotZ = STH := by decide
theorem map_SHI : SHI.map rotZ = STHI := by decide

theorem back3M_rotZ (Ms d : Z3) (h : (3 : ℤ) ∣ sv d) :
    back3M Ms (Ms + rotZ d) = (3 * d.1, 3 * d.2.1, 3 * d.2.2) := by
  obtain ⟨m1, m2, m3⟩ := Ms; obtain ⟨a, b, c⟩ := d
  simp only [sv] at h
  simp only [back3M, rotZ, Prod.mk_add_mk, Prod.mk.injEq]
  refine ⟨by omega, by omega, by omega⟩

theorem ex3_three (d : Z3) : ex3 (3 * d.1, 3 * d.2.1, 3 * d.2.2) := by
  simp only [ex3]; refine ⟨by omega, by omega, by omega⟩

theorem div3_three (Ms d : Z3) : div3 Ms (3 * d.1, 3 * d.2.1, 3 * d.2.2) = Ms + d := by
  obtain ⟨m1, m2, m3⟩ := Ms; obtain ⟨a, b, c⟩ := d
  simp only [div3, Prod.mk_add_mk, Prod.mk.injEq]; refine ⟨by omega, by omega, by omega⟩

theorem rotZ_back (Ms e : Z3) (h : ex3 (back3M Ms e)) :
    rotZ (div3 Ms (back3M Ms e) - Ms) = e - Ms ∧ (3 : ℤ) ∣ sv (div3 Ms (back3M Ms e) - Ms) := by
  obtain ⟨m1, m2, m3⟩ := Ms; obtain ⟨a, b, c⟩ := e
  simp only [ex3, back3M] at h
  simp only [back3M, div3, rotZ, sv, Prod.mk_sub_mk, Prod.mk.injEq]
  refine ⟨⟨by omega, by omega, by omega⟩, by omega⟩

/-! ## The offset tables are the piece's geometry

Scaled by 6, the regular heptahedron (Conway and Torquato) `H0` is the tetrahedron `O = 0, X₁ = (3,3,0), X₂ = (3,0,3), X₃ = (0,3,3)` cut at three
corners; its core centre is `(9,9,9)` (the tetrahedron's centroid `(3/2,3/2,3/2)`). `Y i = 6 Xᵢ / 3`. -/

def Y1 : Z3 := (6, 6, 0)
def Y2 : Z3 := (6, 0, 6)
def Y3 : Z3 := (0, 6, 6)

/-- **The offset tables.** The 12 core vertices of `H0` are the points at one and two thirds along the six edges of the
tetrahedron (`Xᵢ/3`, `2Xᵢ/3`, `(2Xᵢ + Xⱼ)/3`); the small tetrahedron's corners are `O` and the `Xᵢ/3`; the point reflection
`HI0` (core centre `(15,15,15)`) has the negated offsets. Each of these points lies in `H0` (or `HI0`). -/
theorem piece_offsets :
    (OH.map ((9, 9, 9) + ·)).Perm [Y1, Y2, Y3, Y1 + Y1, Y2 + Y2, Y3 + Y3, Y1 + Y1 + Y2, Y1 + Y1 + Y3, Y2 + Y2 + Y1,
      Y2 + Y2 + Y3, Y3 + Y3 + Y1, Y3 + Y3 + Y2] ∧
    SH.map ((9, 9, 9) + ·) = [0, Y1, Y2, Y3] ∧ OHI = OH.map (- ·) ∧ SHI = SH.map (- ·) ∧
    (∀ o ∈ OH ++ SH, unscale ((9, 9, 9) + o) ∈ H0) ∧ (∀ o ∈ OHI ++ SHI, unscale ((15, 15, 15) + o) ∈ HI0) := by
  refine ⟨by decide, by decide, by decide, by decide, ?_, ?_⟩
  · intro o ho
    simp only [OH, SH, List.cons_append, List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at ho
    rcases ho with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [H0, unscale, f1, f2, f3, f4, Set.mem_setOf_eq, Prod.mk_add_mk] <;> norm_num
  · intro o ho
    simp only [OHI, SHI, List.cons_append, List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at ho
    rcases ho with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [HI0, unscale, f1, f2, f3, f4, Set.mem_setOf_eq, Prod.mk_add_mk] <;> norm_num

/-! ## The pieces of `𝒯_w` and the frames -/

/-- The letter of the plane `s = 4m` (planes `m ≤ 0` are c). -/
def letter (w : ℕ → Bool) (m : ℤ) : Bool := decide (1 ≤ m) && w m.toNat

/-- The plane of `inTh` used as the reference for the plane `s = 4m`, counted in layers: `s = 0` for h, `s = -24` for c. -/
def lift (w : ℕ → Bool) (m : ℤ) : ℤ := if letter w m = true then m else m + 1

/-- `9` for an H piece, `15` for an HI piece: the core centre `(b, b, b) / 6` of the piece at the origin. -/
def bk : Bool → ℤ
  | true => 15
  | false => 9

/-- The core centre of the piece at the lattice vector `t`, scaled by 6. -/
def bZ (t : ℤ × ℤ × ℤ) (κ : Bool) : Z3 := (6 * t.1 + bk κ, 6 * t.2.1 + bk κ, 6 * t.2.2 + bk κ)

/-- The point at offset `o / 6` from the core centre of the piece `(t, κ)` of `H0 + t` (`κ = false`) or `HI0 + t`
(`κ = true`), moved with its layer: a point of the tiling `𝒯_w`. -/
noncomputable def ptw (w : ℕ → Bool) (M : ℕ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) (o : Z3) : P :=
  gZ w M (idx t) (unscale (bZ t κ + o))

/-- The core centres of `𝒯_w`. -/
noncomputable def cores (w : ℕ → Bool) (M : ℕ → P) : Set P := {x | ∃ t ∈ fcc, ∃ κ : Bool, x = ptw w M t κ 0}

/-- The core vertices of a piece (12, a truncated tetrahedron). -/
def offV (κ : Bool) : List Z3 := if κ then OHI else OH
/-- The corners of its small tetrahedron. -/
def offS (κ : Bool) : List Z3 := if κ then SHI else SH
noncomputable def verts (w : ℕ → Bool) (M : ℕ → P) (t : ℤ × ℤ × ℤ) (κ : Bool) : List P := (offV κ).map (ptw w M t κ)

/-- The rigid copy of the reference `inTh` that gives the two layers at the plane `s = 4m`. -/
noncomputable def frame (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (e : Z3) : P :=
  gZ w M m (unscale (e + (0, -12 * lift w m, -12 * lift w m)))

/-- The reference window: two layers of `inTh`, across `s = 0` (h) or across `s = -24` (c). -/
def win (b : Bool) (e : Z3) : Prop := if b = true then -24 < sv e ∧ sv e < 24 else -48 < sv e ∧ sv e < 0

/-- Offsets of a reference core: turned above the h plane. -/
def Kf (b : Bool) (e o : Z3) : Z3 := if b = true ∧ 0 < sv e then rotZ o else o

/-- The axes are diamond bonds crossing their planes: `M n` is the middle of the bond from an H core at `s = 4n - 3/2` along
`(1, -1, -1)`. -/
def axesOK (w : ℕ → Bool) (M : ℕ → P) : Prop :=
  ∀ n : ℕ, 1 ≤ n → w n = true → ∃ p : Z3, isH p ∧ sv p = 24 * (n : ℤ) - 9 ∧ M n = unscale (p + (3, -3, -3))

theorem Kf_zero (b : Bool) (e : Z3) : Kf b e 0 = 0 := by
  unfold Kf; split_ifs
  · exact rotZ_zero
  · rfl

theorem gZ_succ (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) :
    gZ w M (m + 1) = if letter w m = true then (turnEquiv (M m.toNat)).trans (gZ w M m) else gZ w M m := by
  unfold gZ letter
  by_cases hm : 1 ≤ m
  · have e1 : (m + 1 - 1).toNat = (m - 1).toNat + 1 := by omega
    have e2 : m.toNat = (m - 1).toNat + 1 := by omega
    rw [e1, e2]; simp only [gw]; simp [hm]
  · have e1 : (m + 1 - 1).toNat = 0 := by omega
    have e2 : (m - 1).toNat = 0 := by omega
    rw [e1, e2]; simp [hm]

theorem sv_bZ (t : ℤ × ℤ × ℤ) (κ : Bool) (ht : t ∈ fcc) : sv (bZ t κ) = 24 * idx t - bk κ := by
  have h4 := fcc_f2 ht
  obtain ⟨t1, t2, t3⟩ := t
  simp only [sv, bZ, idx] at h4 ⊢
  omega

theorem bk_cases (κ : Bool) : bk κ = 9 ∨ bk κ = 15 := by cases κ <;> simp [bk]

theorem resid {e : Z3} {k : ℤ} {κ : Bool} (h : sv e = 24 * k - bk κ) : (sv e % 24 = 15 ↔ κ = false) := by
  cases κ <;> simp only [bk] at h <;> simp <;> omega

theorem reg_bZ (t : ℤ × ℤ × ℤ) (κ : Bool) (ht : t ∈ fcc) (L : ℤ) : reg (bZ t κ + (0, 12 * L, 12 * L)) := by
  obtain ⟨t1, t2, t3⟩ := t
  obtain ⟨⟨x, hx⟩, ⟨y, hy⟩, ⟨z, hz⟩, hk⟩ := ht
  simp only at hx hy hz hk
  cases κ
  · refine Or.inl ?_; simp only [isH, bZ, bk, Prod.mk_add_mk]; omega
  · refine Or.inr ?_; simp only [isHI, bZ, bk, Prod.mk_add_mk]; omega

theorem reg_to_t (q : Z3) (L : ℤ) (hq : reg q) : ∃ t ∈ fcc, ∃ κ : Bool, bZ t κ + (0, 12 * L, 12 * L) = q := by
  obtain ⟨a, b, c⟩ := q
  rcases hq with h | h <;> simp only [isH, isHI] at h
  · refine ⟨((a - 9) / 6, (b - 9 - 12 * L) / 6, (c - 9 - 12 * L) / 6), ?_, false, ?_⟩
    · simp only [fcc, Set.mem_setOf_eq]
      exact ⟨⟨(a - 9) / 12, by omega⟩, ⟨(b - 9 - 12 * L) / 12, by omega⟩, ⟨(c - 9 - 12 * L) / 12, by omega⟩, by omega⟩
    · simp only [bZ, bk, Prod.mk_add_mk, Prod.mk.injEq]; refine ⟨by omega, by omega, by omega⟩
  · refine ⟨((a - 15) / 6, (b - 15 - 12 * L) / 6, (c - 15 - 12 * L) / 6), ?_, true, ?_⟩
    · simp only [fcc, Set.mem_setOf_eq]
      exact ⟨⟨(a - 15) / 12, by omega⟩, ⟨(b - 15 - 12 * L) / 12, by omega⟩, ⟨(c - 15 - 12 * L) / 12, by omega⟩,
        by omega⟩
    · simp only [bZ, bk, Prod.mk_add_mk, Prod.mk.injEq]; refine ⟨by omega, by omega, by omega⟩

/-! ## The frames are rigid -/

theorem frame_sq (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (e e' : Z3) :
    sq (frame w M m e - frame w M m e') = (sqZ (e - e') : ℝ) / 36 := by
  unfold frame gZ; rw [sq_gw]
  obtain ⟨a, b, c⟩ := e; obtain ⟨a', b', c'⟩ := e'
  simp only [sq, sqZ, unscale, Prod.mk_add_mk, Prod.mk_sub_mk]; push_cast; ring

theorem frame_inj (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) {e e' : Z3} (h : frame w M m e = frame w M m e') : e = e' := by
  unfold frame at h
  exact add_right_cancel (unscale_inj ((gZ w M m).injective h))

theorem f2_frame (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (e : Z3) :
    f2 (frame w M m e) = (sv e : ℝ) / 6 + 4 * lift w m := by
  unfold frame gZ; rw [f2_gw]
  obtain ⟨a, b, c⟩ := e
  simp only [f2, unscale, sv, Prod.mk_add_mk]; push_cast; ring

theorem f2_ptw (w : ℕ → Bool) (M : ℕ → P) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) (o : Z3) :
    f2 (ptw w M t κ o) = ((24 * idx t - bk κ + sv o : ℤ) : ℝ) / 6 := by
  unfold ptw gZ; rw [f2_gw, ← sv_bZ t κ ht, ← sv_add]
  generalize bZ t κ + o = q
  obtain ⟨a, b, c⟩ := q
  simp only [f2, unscale, sv]; push_cast; ring

/-! ## Each layer pair is a rigid copy of a reference window -/

theorem ptw_lower (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (t : ℤ × ℤ × ℤ) (κ : Bool) (o : Z3)
    (hi : idx t = m ∨ (idx t = m + 1 ∧ letter w m = false)) :
    ptw w M t κ o = frame w M m (bZ t κ + (0, 12 * lift w m, 12 * lift w m) + o) := by
  have hg : gZ w M (idx t) = gZ w M m := by
    rcases hi with h | ⟨h, hl⟩
    · rw [h]
    · rw [h, gZ_succ]; simp [hl]
  have hX : bZ t κ + o = bZ t κ + (0, 12 * lift w m, 12 * lift w m) + o + (0, -12 * lift w m, -12 * lift w m) := by
    generalize bZ t κ = B; generalize lift w m = L
    obtain ⟨B1, B2, B3⟩ := B; obtain ⟨o1, o2, o3⟩ := o
    simp only [Prod.mk_add_mk, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩
  unfold ptw frame; rw [hg, hX]

theorem ptw_upper (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (t : ℤ × ℤ × ℤ) (κ : Bool) (o : Z3)
    (hl : letter w m = true) (hi : idx t = m + 1) (p : Z3) (hMp : M m.toNat = unscale (p + (3, -3, -3)))
    (hq : (3 : ℤ) ∣ sv (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))))
    (ho : (3 : ℤ) ∣ sv o) :
    ptw w M t κ o = frame w M m (p + (0, 12 * m, 12 * m) + (3, -3, -3) +
      rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))) + rotZ o) := by
  have hg : gZ w M (idx t) = (turnEquiv (M m.toNat)).trans (gZ w M m) := by
    rw [hi, gZ_succ]; simp [hl]
  have hL : lift w m = m := by simp [lift, hl]
  unfold ptw frame; rw [hg, hL, Equiv.trans_apply]
  congr 1
  show turn (M m.toNat) (unscale (bZ t κ + o)) = _
  rw [hMp]; unfold turn
  rw [← unscale_sub]
  generalize hd : bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)) = d at hq ⊢
  have h1 : bZ t κ + o - (p + (3, -3, -3)) = d + o := by
    rw [← hd]; generalize bZ t κ = B
    obtain ⟨B1, B2, B3⟩ := B; obtain ⟨o1, o2, o3⟩ := o; obtain ⟨p1, p2, p3⟩ := p
    simp only [Prod.mk_add_mk, Prod.mk_sub_mk, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩
  have h2 : (3 : ℤ) ∣ sv (d + o) := by rw [sv_add]; exact dvd_add hq ho
  rw [h1, ← rotZ_spec _ h2, rotZ_add hq ho, ← unscale_add]
  congr 1
  generalize rotZ d = R; generalize rotZ o = Ro
  obtain ⟨p1, p2, p3⟩ := p; obtain ⟨R1, R2, R3⟩ := R; obtain ⟨S1, S2, S3⟩ := Ro
  simp only [Prod.mk_add_mk, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩

/-- Every piece of the two layers at the plane `s = 4m` is, with all its points, the frame image of a reference core. -/
theorem piece_ref (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (t : ℤ × ℤ × ℤ) (ht : t ∈ fcc) (κ : Bool)
    (hi : idx t = m ∨ idx t = m + 1) :
    ∃ e, inTh e ∧ win (letter w m) e ∧ sv e = 24 * (idx t - lift w m) - bk κ ∧
      ∀ o, (3 : ℤ) ∣ sv o → ptw w M t κ o = frame w M m (e + Kf (letter w m) e o) := by
  have hsv := sv_bZ t κ ht
  have hbk := bk_cases κ
  by_cases hc : idx t = m ∨ letter w m = false
  · have hi' : idx t = m ∨ (idx t = m + 1 ∧ letter w m = false) := by
      rcases hc with h | h
      · exact Or.inl h
      · rcases hi with h' | h'
        · exact Or.inl h'
        · exact Or.inr ⟨h', h⟩
    have hle : idx t ≤ lift w m := by
      unfold lift; split_ifs with hl
      · rcases hi' with h | ⟨h, h'⟩
        · omega
        · rw [hl] at h'; simp at h'
      · omega
    have hs : sv (bZ t κ + (0, 12 * lift w m, 12 * lift w m)) = 24 * (idx t - lift w m) - bk κ := by
      rw [sv_add, hsv]; simp only [sv]; ring
    have hneg : ¬ (letter w m = true ∧ 0 < sv (bZ t κ + (0, 12 * lift w m, 12 * lift w m))) := by
      rintro ⟨_, h⟩; rw [hs] at h; omega
    refine ⟨bZ t κ + (0, 12 * lift w m, 12 * lift w m), Or.inl ⟨by rw [hs]; omega, reg_bZ t κ ht _⟩, ?_, hs, ?_⟩
    · unfold win; rw [hs]
      by_cases hl : letter w m = true
      · have hL : lift w m = m := by simp [lift, hl]
        have hidx : idx t = m := by
          rcases hi' with h | ⟨h, h'⟩
          · exact h
          · rw [hl] at h'; simp at h'
        rw [if_pos hl, hL, hidx]; omega
      · have hL : lift w m = m + 1 := by simp [lift, hl]
        rw [if_neg hl, hL]; omega
    · intro o _
      rw [ptw_lower w M m t κ o hi']
      simp only [Kf, if_neg hneg]
  · push Not at hc
    obtain ⟨hne, hl⟩ := hc
    have hl' : letter w m = true := by simpa using hl
    have hidx : idx t = m + 1 := by omega
    have hm1 : 1 ≤ m ∧ w m.toNat = true := by simpa [letter] using hl'
    obtain ⟨p, hpH, hpsv, hMp⟩ := hM m.toNat (by omega) hm1.2
    have hmn : (m.toNat : ℤ) = m := Int.toNat_of_nonneg (by omega)
    rw [hmn] at hpsv
    have hsvq : sv (bZ t κ + (0, 12 * m, 12 * m)) = 24 - bk κ := by
      rw [sv_add, hsv, hidx]; simp only [sv]; ring
    have hsvMs : sv (p + (0, 12 * m, 12 * m) + (3, -3, -3)) = 0 := by
      rw [sv_add, sv_add, hpsv]; simp only [sv]; ring
    have h3 : (3 : ℤ) ∣ sv (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))) := by
      rw [sv_sub, hsvq, hsvMs]; rcases hbk with h | h <;> rw [h] <;> norm_num
    have hsve : sv (p + (0, 12 * m, 12 * m) + (3, -3, -3) +
        rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)))) = 24 - bk κ := by
      rw [sv_add, sv_rotZ _ h3, sv_sub, hsvq, hsvMs]; ring
    have hpos : 0 < sv (p + (0, 12 * m, 12 * m) + (3, -3, -3) +
        rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3)))) := by
      rw [hsve]; omega
    have hp' : isH (p + (0, 12 * m, 12 * m)) ∧ sv (p + (0, 12 * m, 12 * m)) = -9 := by
      constructor
      · obtain ⟨p1, p2, p3⟩ := p; simp only [isH, Prod.mk_add_mk] at hpH ⊢; omega
      · rw [sv_add, hpsv]; simp only [sv]; ring
    refine ⟨p + (0, 12 * m, 12 * m) + (3, -3, -3) +
        rotZ (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))), ?_, ?_, ?_, ?_⟩
    · refine (any_axis _ _ hp').mp ?_
      unfold inThM; right
      rw [back3M_rotZ _ _ h3]
      refine ⟨hpos, ex3_three _, ?_⟩
      rw [div3_three, show ∀ a b : Z3, a + (b - a) = b from fun a b => by abel]
      exact reg_bZ t κ ht m
    · unfold win; rw [if_pos hl', hsve]; omega
    · rw [hsve, show lift w m = m by simp [lift, hl'], hidx]; ring
    · intro o ho
      rw [ptw_upper w M m t κ o hl' hidx p hMp h3 ho]
      simp only [Kf, if_pos (And.intro hl' hpos)]

/-- Every core of the reference window is a core of the two layers of `𝒯_w` at the plane `s = 4m`, through the frame. -/
theorem ref_piece (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) (e : Z3) (he : inTh e)
    (hw : win (letter w m) e) :
    ∃ t ∈ fcc, ∃ κ : Bool, (idx t = m ∨ idx t = m + 1) ∧ ptw w M t κ 0 = frame w M m e := by
  rcases he with ⟨hneg, hreg⟩ | ⟨hpos, hturn⟩
  · obtain ⟨t, ht, κ, hq⟩ := reg_to_t e (lift w m) hreg
    have hsv := sv_bZ t κ ht
    have hbk := bk_cases κ
    have hs : sv e = 24 * (idx t - lift w m) - bk κ := by rw [← hq, sv_add, hsv]; simp only [sv]; ring
    have hi' : idx t = m ∨ (idx t = m + 1 ∧ letter w m = false) := by
      unfold win at hw
      by_cases hl : letter w m = true
      · rw [if_pos hl] at hw
        have hL : lift w m = m := by simp [lift, hl]
        rw [hL] at hs; left; omega
      · rw [if_neg hl] at hw
        have hL : lift w m = m + 1 := by simp [lift, hl]
        rw [hL] at hs
        have : idx t = m ∨ idx t = m + 1 := by omega
        rcases this with h | h
        · exact Or.inl h
        · exact Or.inr ⟨h, by simpa using hl⟩
    refine ⟨t, ht, κ, by rcases hi' with h | ⟨h, _⟩ <;> omega, ?_⟩
    rw [ptw_lower w M m t κ 0 hi', add_zero, hq]
  · have hl : letter w m = true := by
      by_contra hl; unfold win at hw; rw [if_neg hl] at hw; omega
    have hm1 : 1 ≤ m ∧ w m.toNat = true := by simpa [letter] using hl
    obtain ⟨p, hpH, hpsv, hMp⟩ := hM m.toNat (by omega) hm1.2
    have hmn : (m.toNat : ℤ) = m := Int.toNat_of_nonneg (by omega)
    rw [hmn] at hpsv
    have hp' : isH (p + (0, 12 * m, 12 * m)) ∧ sv (p + (0, 12 * m, 12 * m)) = -9 := by
      constructor
      · obtain ⟨p1, p2, p3⟩ := p; simp only [isH, Prod.mk_add_mk] at hpH ⊢; omega
      · rw [sv_add, hpsv]; simp only [sv]; ring
    have hT := (any_axis _ e hp').mpr (Or.inr ⟨hpos, hturn⟩)
    unfold inThM at hT
    rcases hT with ⟨h1, _⟩ | ⟨_, hex, hreg⟩
    · omega
    · obtain ⟨hrot, h3⟩ := rotZ_back _ e hex
      obtain ⟨t, ht, κ, htq⟩ := reg_to_t _ m hreg
      have hsv := sv_bZ t κ ht
      have hbk := bk_cases κ
      have hsMs : sv (p + (0, 12 * m, 12 * m) + (3, -3, -3)) = 0 := by
        rw [sv_add, hp'.2]; simp only [sv]; ring
      have hsq : sv (div3 (p + (0, 12 * m, 12 * m) + (3, -3, -3)) (back3M (p + (0, 12 * m, 12 * m) + (3, -3, -3)) e)) =
          sv e := by
        have h4 := sv_rotZ _ h3
        rw [hrot, sv_sub, sv_sub] at h4; omega
      have hwin : -24 < sv e ∧ sv e < 24 := by unfold win at hw; rwa [if_pos hl] at hw
      have hidx : idx t = m + 1 := by
        rw [← htq, sv_add, hsv, sv_c12] at hsq; omega
      refine ⟨t, ht, κ, Or.inr hidx, ?_⟩
      have h3' : (3 : ℤ) ∣ sv (bZ t κ + (0, 12 * m, 12 * m) - (p + (0, 12 * m, 12 * m) + (3, -3, -3))) := by
        rw [htq]; exact h3
      rw [ptw_upper w M m t κ 0 hl hidx p hMp h3' dvd_sv_zero, htq, hrot, rotZ_zero, add_zero]
      congr 1; abel

/-- **The composition step.** Around every plane `s = 4m`, the cores of the two adjacent layers of `𝒯_w` are exactly the
frame images of the cores of the reference window (`inTh` across `s = 0` for h, across `s = -24` for c), and the frame is
rigid: it keeps squared distances (scaled by 1/36) and moves `s` by the fixed amount `4 · lift`. -/
theorem composition (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) :
    (∀ x : P, (x ∈ cores w M ∧ 4 * (m : ℝ) - 4 < f2 x ∧ f2 x < 4 * (m : ℝ) + 4) ↔
      ∃ e, inTh e ∧ win (letter w m) e ∧ x = frame w M m e) ∧
    (∀ e e' : Z3, sq (frame w M m e - frame w M m e') = (sqZ (e - e') : ℝ) / 36) ∧
    (∀ e : Z3, f2 (frame w M m e) = (sv e : ℝ) / 6 + 4 * lift w m) := by
  refine ⟨fun x => ⟨?_, ?_⟩, frame_sq w M m, f2_frame w M m⟩
  · rintro ⟨⟨t, ht, κ, rfl⟩, h1, h2⟩
    rw [f2_ptw w M ht, sv_zero] at h1 h2
    have i1 : 24 * m - 24 < 24 * idx t - bk κ + 0 := by
      have : ((24 * m - 24 : ℤ) : ℝ) < ((24 * idx t - bk κ + 0 : ℤ) : ℝ) := by push_cast at h1 ⊢; linarith
      exact_mod_cast this
    have i2 : 24 * idx t - bk κ + 0 < 24 * m + 24 := by
      have : ((24 * idx t - bk κ + 0 : ℤ) : ℝ) < ((24 * m + 24 : ℤ) : ℝ) := by push_cast at h2 ⊢; linarith
      exact_mod_cast this
    have hbk := bk_cases κ
    obtain ⟨e, he, hw, _, hpt⟩ := piece_ref w M hM m t ht κ (by omega)
    exact ⟨e, he, hw, by rw [hpt 0 dvd_sv_zero, Kf_zero, add_zero]⟩
  · rintro ⟨e, he, hw, rfl⟩
    obtain ⟨t, ht, κ, _, hpt⟩ := ref_piece w M hM m e he hw
    refine ⟨⟨t, ht, κ, hpt.symm⟩, ?_⟩
    rw [f2_frame]
    unfold win at hw
    by_cases hl : letter w m = true
    · rw [if_pos hl] at hw
      have hL : lift w m = m := by simp [lift, hl]
      have a1 : ((-24 : ℤ) : ℝ) < (sv e : ℝ) := by exact_mod_cast hw.1
      have a2 : (sv e : ℝ) < ((24 : ℤ) : ℝ) := by exact_mod_cast hw.2
      rw [hL]; push_cast at a1 a2; constructor <;> linarith
    · rw [if_neg hl] at hw
      have hL : lift w m = m + 1 := by simp [lift, hl]
      have a1 : ((-48 : ℤ) : ℝ) < (sv e : ℝ) := by exact_mod_cast hw.1
      have a2 : (sv e : ℝ) < ((0 : ℤ) : ℝ) := by exact_mod_cast hw.2
      rw [hL]; push_cast at a1 a2 ⊢; constructor <;> linarith

/-! ## The near plane of a core -/

/-- The plane a core is nearest to (at distance `3/2` in `s`): the top plane of its layer for an H core, the bottom plane
for an HI core. -/
def nearP (t : ℤ × ℤ × ℤ) : Bool → ℤ
  | true => idx t - 1
  | false => idx t

/-- The reference cores next to the plane of the window. -/
def nearOK (b : Bool) (e : Z3) : Prop := if b = true then sv e = -9 ∨ sv e = 9 else sv e = -33 ∨ sv e = -15

theorem near_idx (t t' : ℤ × ℤ × ℤ) (κ κ' : Bool) (h1 : (24 * idx t' - bk κ') - (24 * idx t - bk κ) ≤ 18)
    (h2 : -18 ≤ (24 * idx t' - bk κ') - (24 * idx t - bk κ)) : idx t' = nearP t κ ∨ idx t' = nearP t κ + 1 := by
  cases κ <;> cases κ' <;> simp only [nearP, bk] at * <;> omega

theorem sdist (x y : P) (h : sq (y - x) = 3) : -3 ≤ f2 y - f2 x ∧ f2 y - f2 x ≤ 3 := by
  obtain ⟨y1, y2, y3⟩ := y; obtain ⟨x1, x2, x3⟩ := x
  simp only [sq, f2, Prod.mk_sub_mk] at h ⊢
  have h9 : ((y1 - y2 - y3) - (x1 - x2 - x3)) ^ 2 ≤ 9 := by
    nlinarith [sq_nonneg ((y1 - x1) + (y2 - x2)), sq_nonneg ((y1 - x1) + (y3 - x3)), sq_nonneg ((y2 - x2) - (y3 - x3))]
  constructor <;> nlinarith [h9]

/-- Two cores at most 3 apart in `s`: the second is in the two layers at the near plane of the first. -/
theorem win_of_close (w : ℕ → Bool) (M : ℕ → P) {t t' : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (ht' : t' ∈ fcc) (κ κ' : Bool)
    (h : -3 ≤ f2 (ptw w M t' κ' 0) - f2 (ptw w M t κ 0) ∧ f2 (ptw w M t' κ' 0) - f2 (ptw w M t κ 0) ≤ 3) :
    idx t' = nearP t κ ∨ idx t' = nearP t κ + 1 := by
  rw [f2_ptw w M ht, f2_ptw w M ht', sv_zero] at h
  obtain ⟨h1, h2⟩ := h
  have i1 : (24 * idx t' - bk κ' + 0) - (24 * idx t - bk κ + 0) ≤ 18 := by
    have : (((24 * idx t' - bk κ' + 0) - (24 * idx t - bk κ + 0) : ℤ) : ℝ) ≤ 18 := by push_cast at h2 ⊢; linarith
    exact_mod_cast this
  have i2 : -18 ≤ (24 * idx t' - bk κ' + 0) - (24 * idx t - bk κ + 0) := by
    have : (-18 : ℝ) ≤ (((24 * idx t' - bk κ' + 0) - (24 * idx t - bk κ + 0) : ℤ) : ℝ) := by push_cast at h1 ⊢; linarith
    exact_mod_cast this
  exact near_idx t t' κ κ' (by omega) (by omega)

theorem Bh_len (e : Z3) : (Bh e).length = 4 := by unfold Bh; split_ifs <;> rfl
theorem Bh_nodup (e : Z3) : (Bh e).Nodup := by unfold Bh; split_ifs <;> decide
theorem Bh_sq (e : Z3) : ∀ v ∈ Bh e, sqZ v = 108 := by unfold Bh; split_ifs <;> decide
theorem Sm_SAll (e : Z3) : ∀ x ∈ Sm e, x ∈ SAll := by unfold Sm; split_ifs <;> decide
theorem pairs_cover (e : Z3) : ∀ q ∈ Sm e, q ∈ (Pairs e).map Prod.fst := by unfold Sm Pairs; split_ifs <;> decide
theorem offV_dvd (κ : Bool) : ∀ o ∈ offV κ, (3 : ℤ) ∣ sv o := by
  intro o ho; apply Int.dvd_of_emod_eq_zero; revert o; cases κ <;> decide
theorem offS_dvd (κ : Bool) : ∀ o ∈ offS κ, (3 : ℤ) ∣ sv o := by
  intro o ho; apply Int.dvd_of_emod_eq_zero; revert o; cases κ <;> decide
theorem offS_bound (κ : Bool) : ∀ o ∈ offS κ, -9 ≤ sv o ∧ sv o ≤ 9 := by cases κ <;> decide

theorem bond_win (b : Bool) (e v : Z3) (hn : nearOK b e) (hv : v ∈ Bh e) : win b (e + v) := by
  unfold nearOK at hn; unfold win; rw [sv_add]
  cases b
  · rw [if_neg (by decide)] at hn ⊢
    rcases hn with h | h
    · have key : ∀ v ∈ Bh e, -48 < sv e + sv v ∧ sv e + sv v < 0 := by simp only [Bh, h] <;> decide
      exact key v hv
    · have key : ∀ v ∈ Bh e, -48 < sv e + sv v ∧ sv e + sv v < 0 := by simp only [Bh, h] <;> decide
      exact key v hv
  · rw [if_pos rfl] at hn ⊢
    rcases hn with h | h
    · have key : ∀ v ∈ Bh e, -24 < sv e + sv v ∧ sv e + sv v < 24 := by simp only [Bh, h] <;> decide
      exact key v hv
    · have key : ∀ v ∈ Bh e, -24 < sv e + sv v ∧ sv e + sv v < 24 := by simp only [Bh, h] <;> decide
      exact key v hv

theorem pairs_win (b : Bool) (e q u : Z3) (hn : nearOK b e) (hp : (q, u) ∈ Pairs e) : win b (e + u) := by
  unfold nearOK at hn; unfold win; rw [sv_add]
  cases b
  · rw [if_neg (by decide)] at hn ⊢
    rcases hn with h | h
    · have key : ∀ x ∈ Pairs e, -48 < sv e + sv x.2 ∧ sv e + sv x.2 < 0 := by simp only [Pairs, h] <;> decide
      exact key _ hp
    · have key : ∀ x ∈ Pairs e, -48 < sv e + sv x.2 ∧ sv e + sv x.2 < 0 := by simp only [Pairs, h] <;> decide
      exact key _ hp
  · rw [if_pos rfl] at hn ⊢
    rcases hn with h | h
    · have key : ∀ x ∈ Pairs e, -24 < sv e + sv x.2 ∧ sv e + sv x.2 < 24 := by simp only [Pairs, h] <;> decide
      exact key _ hp
    · have key : ∀ x ∈ Pairs e, -24 < sv e + sv x.2 ∧ sv e + sv x.2 < 24 := by simp only [Pairs, h] <;> decide
      exact key _ hp

/-- The offsets of a reference core are those of its piece, turned above the h plane. -/
theorem off_kf (b : Bool) (e : Z3) (κ : Bool) (he : inTh e) (hw : win b e) (hk : sv e % 24 = 15 ↔ κ = false) :
    Off e = (offV κ).map (Kf b e) ∧ Sm e = (offS κ).map (Kf b e) := by
  have hne : sv e ≠ 0 := by rcases he with ⟨h, _⟩ | ⟨h, _⟩ <;> omega
  by_cases hs : sv e < 0
  · have hK : Kf b e = id := by
      funext o; simp only [Kf, id]; rw [if_neg (fun h => absurd h.2 (by omega))]
    rw [hK, List.map_id, List.map_id]
    cases κ
    · have h15 : sv e % 24 = 15 := hk.mpr rfl
      constructor <;> simp [Off, Sm, offV, offS, hs, h15]
    · have h15 : ¬ sv e % 24 = 15 := fun h => by simpa using hk.mp h
      constructor <;> simp [Off, Sm, offV, offS, hs, h15]
  · have hpos : 0 < sv e := by omega
    have hb : b = true := by
      cases b
      · unfold win at hw; rw [if_neg (by decide)] at hw; omega
      · rfl
    have hK : Kf b e = rotZ := by funext o; simp only [Kf]; rw [if_pos ⟨hb, hpos⟩]
    rw [hK]
    cases κ
    · have h15 : sv e % 24 = 15 := hk.mpr rfl
      constructor <;> simp [Off, Sm, offV, offS, hs, h15, map_OH, map_SH]
    · have h15 : ¬ sv e % 24 = 15 := fun h => by simpa using hk.mp h
      constructor <;> simp [Off, Sm, offV, offS, hs, h15, map_OHI, map_SHI]

/-- **A core and its neighbours, from its near plane.** The core of the piece `(t, κ)` is the frame image of a reference
core `e` next to the plane, and the cores of `𝒯_w` at the bond distance from it are exactly the frame images of `e + v`,
`v` one of the four bond vectors of `e`. -/
theorem nbrs (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (t : ℤ × ℤ × ℤ) (ht : t ∈ fcc) (κ : Bool) :
    ∃ e, inTh e ∧ nearOK (letter w (nearP t κ)) e ∧ win (letter w (nearP t κ)) e ∧
      ptw w M t κ 0 = frame w M (nearP t κ) e ∧
      (∀ o, (3 : ℤ) ∣ sv o → ptw w M t κ o = frame w M (nearP t κ) (e + Kf (letter w (nearP t κ)) e o)) ∧
      (sv e % 24 = 15 ↔ κ = false) ∧
      ∀ y, (y ∈ cores w M ∧ sq (y - ptw w M t κ 0) = 3) ↔ ∃ v ∈ Bh e, y = frame w M (nearP t κ) (e + v) := by
  have hi : idx t = nearP t κ ∨ idx t = nearP t κ + 1 := by cases κ <;> simp [nearP]
  obtain ⟨e, he, hw, hs, hpt⟩ := piece_ref w M hM (nearP t κ) t ht κ hi
  have hx : ptw w M t κ 0 = frame w M (nearP t κ) e := by rw [hpt 0 dvd_sv_zero, Kf_zero, add_zero]
  have hn : nearOK (letter w (nearP t κ)) e := by
    unfold nearOK
    by_cases hl : letter w (nearP t κ) = true
    · have hL : lift w (nearP t κ) = nearP t κ := by simp [lift, hl]
      rw [if_pos hl]; rw [hL] at hs; cases κ <;> simp only [nearP, bk] at hs <;> omega
    · have hL : lift w (nearP t κ) = nearP t κ + 1 := by simp [lift, hl]
      rw [if_neg hl]; rw [hL] at hs; cases κ <;> simp only [nearP, bk] at hs <;> omega
  refine ⟨e, he, hn, hw, hx, hpt, resid hs, fun y => ⟨?_, ?_⟩⟩
  · rintro ⟨⟨t', ht', κ', rfl⟩, hd⟩
    have hwin := win_of_close w M ht ht' κ κ' (sdist _ _ hd)
    obtain ⟨e', he', _, _, hpt'⟩ := piece_ref w M hM (nearP t κ) t' ht' κ' hwin
    rw [hpt' 0 dvd_sv_zero, Kf_zero, add_zero] at hd ⊢
    obtain ⟨v, rfl⟩ : ∃ v, e' = e + v := ⟨e' - e, by abel⟩
    rw [hx, frame_sq, show e + v - e = v by abel] at hd
    have h108 : sqZ v = 108 := by
      have : ((sqZ v : ℤ) : ℝ) = ((108 : ℤ) : ℝ) := by push_cast; linarith
      exact_mod_cast this
    have hv2 : v.1 ^ 2 + v.2.1 ^ 2 + v.2.2 ^ 2 = 108 := by rw [← h108]; simp only [sqZ]; ring
    exact ⟨v, (bonds_h e v he hv2).mp he', rfl⟩
  · rintro ⟨v, hv, rfl⟩
    have h108 := Bh_sq e v hv
    have hv2 : v.1 ^ 2 + v.2.1 ^ 2 + v.2.2 ^ 2 = 108 := by rw [← h108]; simp only [sqZ]; ring
    have hT := (bonds_h e v he hv2).mpr hv
    obtain ⟨t', ht', κ', _, hpt'⟩ := ref_piece w M hM _ (e + v) hT (bond_win _ e v hn hv)
    refine ⟨⟨t', ht', κ', hpt'.symm⟩, ?_⟩
    rw [hx, frame_sq, show e + v - e = v by abel, h108]; norm_num

/-! ## Theorem 2 (b), (c) for every word -/

/-- **Four bonds.** Every core of `𝒯_w` has exactly four cores at the bond distance `√3` (squared distance 3). -/
theorem four_bonds (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {x : P} (hx : x ∈ cores w M) :
    ∃ L : List P, L.length = 4 ∧ L.Nodup ∧ ∀ y, (y ∈ cores w M ∧ sq (y - x) = 3) ↔ y ∈ L := by
  obtain ⟨t, ht, κ, rfl⟩ := hx
  obtain ⟨e, -, -, -, -, -, -, hnb⟩ := nbrs w M hM t ht κ
  refine ⟨(Bh e).map (fun v => frame w M (nearP t κ) (e + v)), by rw [List.length_map, Bh_len], ?_, ?_⟩
  · exact (Bh_nodup e).map (fun a b h => add_left_cancel (frame_inj w M _ h))
  · intro y; rw [hnb y, List.mem_map]
    constructor
    · rintro ⟨v, hv, rfl⟩; exact ⟨v, hv, rfl⟩
    · rintro ⟨v, hv, rfl⟩; exact ⟨v, hv, rfl⟩

noncomputable def dotR (a b : P) : ℝ := a.1 * b.1 + a.2.1 * b.2.1 + a.2.2 * b.2.2

open Classical in
/-- The points of `L` furthest along the direction from `x` to `y`. -/
noncomputable def facingR (L : List P) (x y : P) : List P :=
  L.filter (fun p => decide (∀ p' ∈ L, dotR (p' - x) (y - x) ≤ dotR (p - x) (y - x)))

theorem dot_frame (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (c o v : Z3) :
    dotR (frame w M m (c + o) - frame w M m c) (frame w M m (c + v) - frame w M m c) = (dot o v : ℝ) / 36 := by
  have hp : ∀ a b z : P, dotR (a - z) (b - z) = (sq (a - z) + sq (b - z) - sq (a - b)) / 2 := by
    intro a b z; obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; obtain ⟨z1, z2, z3⟩ := z
    simp only [dotR, sq, Prod.mk_sub_mk]; ring
  rw [hp, frame_sq, frame_sq, frame_sq]
  obtain ⟨c1, c2, c3⟩ := c; obtain ⟨o1, o2, o3⟩ := o; obtain ⟨v1, v2, v3⟩ := v
  simp only [sqZ, dot, Prod.mk_add_mk, Prod.mk_sub_mk]; push_cast; ring

theorem facing_frame (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (c v : Z3) (L : List Z3) :
    facingR (L.map (fun o => frame w M m (c + o))) (frame w M m c) (frame w M m (c + v)) =
      (facing L v).map (fun o => frame w M m (c + o)) := by
  have hk : ∀ a b : ℤ, ((a : ℝ) / 36 ≤ (b : ℝ) / 36 ↔ a ≤ b) := by
    intro a b; constructor
    · intro h; exact_mod_cast (by linarith : (a : ℝ) ≤ b)
    · intro h; have : (a : ℝ) ≤ b := by exact_mod_cast h
      linarith
  unfold facingR facing
  rw [List.filter_map]
  congr 1
  apply List.filter_congr
  intro o _
  rw [Function.comp_apply, Bool.eq_iff_iff, decide_eq_true_iff, List.all_eq_true]
  simp only [List.forall_mem_map, dot_frame, hk, decide_eq_true_eq]

/-- **Whole shared hexagons.** Across every bond of `𝒯_w`, the six core vertices of each end facing the other end are the
same six points. -/
theorem hexagons (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t t' : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (ht' : t' ∈ fcc)
    (κ κ' : Bool) (hb : sq (ptw w M t' κ' 0 - ptw w M t κ 0) = 3) :
    (facingR (verts w M t κ) (ptw w M t κ 0) (ptw w M t' κ' 0)).length = 6 ∧
    (facingR (verts w M t κ) (ptw w M t κ 0) (ptw w M t' κ' 0)).Perm
      (facingR (verts w M t' κ') (ptw w M t' κ' 0) (ptw w M t κ 0)) := by
  obtain ⟨e, he, hn, hw, hx, hpt, hres, hnb⟩ := nbrs w M hM t ht κ
  obtain ⟨v, hv, hy⟩ := (hnb _).mp ⟨⟨t', ht', κ', rfl⟩, hb⟩
  have hwin := win_of_close w M ht ht' κ κ' (sdist _ _ hb)
  obtain ⟨e', he', hw', hs', hpt'⟩ := piece_ref w M hM (nearP t κ) t' ht' κ' hwin
  have hy' : ptw w M t' κ' 0 = frame w M (nearP t κ) e' := by rw [hpt' 0 dvd_sv_zero, Kf_zero, add_zero]
  have hee : e' = e + v := frame_inj w M _ (hy'.symm.trans hy)
  subst hee
  have hV : verts w M t κ = (Off e).map (fun o => frame w M (nearP t κ) (e + o)) := by
    unfold verts; rw [(off_kf _ e κ he hw hres).1, List.map_map]
    apply List.map_congr_left; intro o ho
    simp only [Function.comp_apply]; exact hpt o (offV_dvd κ o ho)
  have hV' : verts w M t' κ' = (Off (e + v)).map (fun o => frame w M (nearP t κ) (e + v + o)) := by
    unfold verts; rw [(off_kf _ (e + v) κ' he' hw' (resid hs')).1, List.map_map]
    apply List.map_congr_left; intro o ho
    simp only [Function.comp_apply]; exact hpt' o (offV_dvd κ' o ho)
  rw [hV, hV', hx, hy]
  have h1 := facing_frame w M (nearP t κ) e v (Off e)
  have h2 := facing_frame w M (nearP t κ) (e + v) (-v) (Off (e + v))
  rw [show e + v + -v = e by abel] at h2
  rw [h1, h2]
  obtain ⟨hlen, hperm⟩ := hexagons_h e v he hv
  refine ⟨by rw [List.length_map]; exact hlen, ?_⟩
  have hf : (fun o => frame w M (nearP t κ) (e + v + o)) = (fun o => frame w M (nearP t κ) (e + o)) ∘ (fun o => v + o) := by
    funext o; simp only [Function.comp_apply, add_assoc]
  rw [hf, ← List.map_map]
  exact hperm.map _

/-- Two pieces of `𝒯_w` with the same core are the same piece. -/
theorem core_inj (w : ℕ → Bool) (M : ℕ → P) {t t' : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (ht' : t' ∈ fcc) {κ κ' : Bool}
    (h : ptw w M t κ 0 = ptw w M t' κ' 0) : (t, κ) = (t', κ') := by
  have hf := congrArg f2 h
  rw [f2_ptw w M ht, f2_ptw w M ht'] at hf
  have hi : 24 * idx t - bk κ + sv 0 = 24 * idx t' - bk κ' + sv 0 := by
    have : ((24 * idx t - bk κ + sv 0 : ℤ) : ℝ) = ((24 * idx t' - bk κ' + sv 0 : ℤ) : ℝ) := by linarith
    exact_mod_cast this
  rw [sv_zero] at hi
  have hk : κ = κ' ∧ idx t = idx t' := by
    cases κ <;> cases κ' <;> simp only [bk] at hi <;> first | exact ⟨rfl, by omega⟩ | (exfalso; omega)
  obtain ⟨rfl, hidx⟩ := hk
  unfold ptw at h; rw [hidx] at h
  have h' := unscale_inj ((gZ w M (idx t')).injective h)
  simp only [add_zero] at h'
  obtain ⟨a, b, c⟩ := t; obtain ⟨a', b', c'⟩ := t'
  simp only [bZ, Prod.mk.injEq] at h'
  obtain ⟨h1, h2, h3⟩ := h'
  simp only [Prod.mk.injEq, and_true]; refine ⟨by omega, by omega, by omega⟩

/-- **Corners in pairs.** Every corner of the small tetrahedron of every piece of `𝒯_w` is a corner of the small tetrahedron
of exactly one other piece. -/
theorem corners (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (κ : Bool) {o : Z3}
    (ho : o ∈ offS κ) :
    ∃ t' ∈ fcc, ∃ κ' : Bool, (t', κ') ≠ (t, κ) ∧ (∃ o' ∈ offS κ', ptw w M t' κ' o' = ptw w M t κ o) ∧
      ∀ t'' ∈ fcc, ∀ κ'' : Bool, ∀ o'' ∈ offS κ'', ptw w M t'' κ'' o'' = ptw w M t κ o →
        (t'', κ'') = (t, κ) ∨ (t'', κ'') = (t', κ') := by
  obtain ⟨e, he, hn, hw, hx, hpt, hres, -⟩ := nbrs w M hM t ht κ
  have hSm := (off_kf _ e κ he hw hres).2
  obtain ⟨q, hq⟩ : ∃ q, Kf (letter w (nearP t κ)) e o = q := ⟨_, rfl⟩
  have hqS : q ∈ Sm e := by rw [hSm, ← hq]; exact List.mem_map.mpr ⟨o, ho, rfl⟩
  have hz : ptw w M t κ o = frame w M (nearP t κ) (e + q) := by rw [← hq]; exact hpt o (offS_dvd κ o ho)
  obtain ⟨⟨q0, u⟩, hpair, hq0⟩ := List.mem_map.mp (pairs_cover e q hqS)
  simp only at hq0; subst hq0
  obtain ⟨hu0, hTu, hSu, huniq⟩ := corners_h e he q0 u hpair
  obtain ⟨t', ht', κ', hi', hc'⟩ := ref_piece w M hM _ (e + u) hTu (pairs_win _ e q0 u hn hpair)
  obtain ⟨e', he', hw', hs', hpt'⟩ := piece_ref w M hM (nearP t κ) t' ht' κ' hi'
  have hee : e' = e + u := frame_inj w M (nearP t κ) (by rw [← hc', hpt' 0 dvd_sv_zero, Kf_zero, add_zero])
  subst hee
  have hSm' := (off_kf _ (e + u) κ' he' hw' (resid hs')).2
  -- every piece whose small tetrahedron has the corner is in the two layers of the near plane
  have close : ∀ t'' ∈ fcc, ∀ κ'' : Bool, ∀ o'' ∈ offS κ'', ptw w M t'' κ'' o'' = ptw w M t κ o →
      idx t'' = nearP t κ ∨ idx t'' = nearP t κ + 1 := by
    intro t'' ht'' κ'' o'' ho'' heq
    have hf := congrArg f2 heq
    rw [f2_ptw w M ht'', f2_ptw w M ht] at hf
    have hi : 24 * idx t'' - bk κ'' + sv o'' = 24 * idx t - bk κ + sv o := by
      have : ((24 * idx t'' - bk κ'' + sv o'' : ℤ) : ℝ) = ((24 * idx t - bk κ + sv o : ℤ) : ℝ) := by linarith
      exact_mod_cast this
    have b1 := offS_bound κ o ho
    have b2 := offS_bound κ'' o'' ho''
    exact near_idx t t'' κ κ'' (by omega) (by omega)
  refine ⟨t', ht', κ', ?_, ?_, ?_⟩
  · intro h
    simp only [Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    apply hu0
    have := frame_inj w M _ (hc'.symm.trans hx)
    have h2 : e + u - e = e - e := by rw [this]
    simpa using h2
  · rw [hSm'] at hSu
    obtain ⟨o', ho', ho'eq⟩ := List.mem_map.mp hSu
    refine ⟨o', ho', ?_⟩
    rw [hpt' o' (offS_dvd κ' o' ho'), ho'eq, hz]
    congr 1; abel
  · intro t'' ht'' κ'' o'' ho'' heq
    obtain ⟨e3, he3, hw3, hs3, hpt3⟩ := piece_ref w M hM (nearP t κ) t'' ht'' κ'' (close t'' ht'' κ'' o'' ho'' heq)
    have hSm3 := (off_kf _ e3 κ'' he3 hw3 (resid hs3)).2
    obtain ⟨w3, hw3d⟩ : ∃ w3, Kf (letter w (nearP t κ)) e3 o'' = w3 := ⟨_, rfl⟩
    have hw3S : w3 ∈ Sm e3 := by rw [hSm3, ← hw3d]; exact List.mem_map.mpr ⟨o'', ho'', rfl⟩
    have hE : e3 + w3 = e + q0 := by
      apply frame_inj w M (nearP t κ)
      rw [← hw3d, ← hpt3 o'' (offS_dvd κ'' o'' ho''), heq, hz]
    have he3eq : e3 = e + (q0 - w3) := by
      rw [show e + (q0 - w3) = e + q0 - w3 by abel, ← hE]; abel
    have hwAll := Sm_SAll e3 w3 hw3S
    rw [he3eq] at he3 hw3S
    rcases huniq w3 hwAll he3 hw3S with h0 | hu
    · left
      have : e3 = e := by rw [he3eq, h0, add_zero]
      exact core_inj w M ht'' ht (by rw [hpt3 0 dvd_sv_zero, Kf_zero, add_zero, this, ← hx])
    · right
      have : e3 = e + u := by rw [he3eq, hu]
      exact core_inj w M ht'' ht' (by rw [hpt3 0 dvd_sv_zero, Kf_zero, add_zero, this, ← hc'])

/-! ## The letters across a plane -/

theorem letters_ref_h (e : Z3) (h : sv e = -9) :
    ∀ v ∈ Bh e, 0 < sv (e + v) → ∀ va ∈ Bh e, va ≠ v → ∀ vb ∈ Bh (e + v), vb ≠ -v →
      sqZ (va - (v + vb)) = 300 ∨ sqZ (va - (v + vb)) = 588 := by
  have hB : Bh e = A1 := by simp [Bh, h]
  intro v hv hpos
  rw [hB] at hv
  rw [sv_add, h] at hpos
  have hv' : v = (6, -6, -6) := by
    simp only [A1, List.mem_cons, List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> simp [sv] at hpos ⊢
  subst hv'
  have hB' : Bh (e + (6, -6, -6)) = T9 := by
    have : sv (e + (6, -6, -6)) = 9 := by rw [sv_add, h]; decide
    simp [Bh, this]
  rw [hB, hB']; decide

theorem letters_ref_c (e : Z3) (h : sv e = -33) :
    ∀ v ∈ Bh e, -24 < sv (e + v) → ∀ va ∈ Bh e, va ≠ v → ∀ vb ∈ Bh (e + v), vb ≠ -v →
      sqZ (va - (v + vb)) = 396 ∨ sqZ (va - (v + vb)) = 684 := by
  have hB : Bh e = A1 := by simp [Bh, h]
  intro v hv hpos
  rw [hB] at hv
  rw [sv_add, h] at hpos
  have hv' : v = (6, -6, -6) := by
    simp only [A1, List.mem_cons, List.not_mem_nil, or_false] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> simp [sv] at hpos ⊢
  subst hv'
  have hB' : Bh (e + (6, -6, -6)) = A2 := by
    have : sv (e + (6, -6, -6)) = -15 := by rw [sv_add, h]; decide
    simp [Bh, this]
  rw [hB, hB']; decide

/-- **The letters.** Let `x`–`y` be a bond of `𝒯_w` across the plane `s = 4m`, `a` another neighbour of `x` and `b` another
neighbour of `y`. If the letter of the plane is h, `|a - b|²` is `25/3` or `49/3` (eclipsed: the three neighbours of `x`
face their mirror images at `25/3`); if it is c, `|a - b|²` is `11` or `19` (staggered). -/
theorem letters_across (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (m : ℤ) {x y a b : P}
    (hx : x ∈ cores w M) (hy : y ∈ cores w M) (hxy : sq (y - x) = 3) (hpl : f2 x < 4 * (m : ℝ) ∧ 4 * (m : ℝ) < f2 y)
    (ha : a ∈ cores w M) (hax : sq (a - x) = 3) (hay : a ≠ y)
    (hb : b ∈ cores w M) (hby : sq (b - y) = 3) (hbx : b ≠ x) :
    (letter w m = true → sq (a - b) = 25 / 3 ∨ sq (a - b) = 49 / 3) ∧
    (letter w m = false → sq (a - b) = 11 ∨ sq (a - b) = 19) := by
  obtain ⟨t, ht, κ, rfl⟩ := hx
  obtain ⟨t', ht', κ', rfl⟩ := hy
  have hd := sdist _ _ hxy
  have hpl0 := hpl
  rw [f2_ptw w M ht, f2_ptw w M ht', sv_zero] at hd hpl0
  have i1 : 24 * idx t - bk κ + 0 < 24 * m := by
    have : ((24 * idx t - bk κ + 0 : ℤ) : ℝ) < ((24 * m : ℤ) : ℝ) := by push_cast at hpl0 ⊢; linarith
    exact_mod_cast this
  have i2 : 24 * m < 24 * idx t' - bk κ' + 0 := by
    have : ((24 * m : ℤ) : ℝ) < ((24 * idx t' - bk κ' + 0 : ℤ) : ℝ) := by push_cast at hpl0 ⊢; linarith
    exact_mod_cast this
  have i3 : (24 * idx t' - bk κ' + 0) - (24 * idx t - bk κ + 0) ≤ 18 := by
    have : (((24 * idx t' - bk κ' + 0) - (24 * idx t - bk κ + 0) : ℤ) : ℝ) ≤ 18 := by push_cast at hd ⊢; linarith
    exact_mod_cast this
  have hk : κ = false ∧ κ' = true ∧ idx t = m ∧ idx t' = m + 1 := by
    cases κ <;> cases κ' <;> simp only [bk] at i1 i2 i3 <;> first | exact ⟨rfl, rfl, by omega, by omega⟩ | (exfalso; omega)
  obtain ⟨rfl, rfl, hi, hi'⟩ := hk
  have hm : nearP t false = m := by simp only [nearP]; omega
  have hm' : nearP t' true = m := by simp only [nearP]; omega
  obtain ⟨e, he, hn, hw, hxe, -, -, hnb⟩ := nbrs w M hM t ht false
  obtain ⟨ey, hey, hny, hwy, hye, -, -, hnby⟩ := nbrs w M hM t' ht' true
  rw [hm] at hn hw hxe hnb
  rw [hm'] at hny hwy hye hnby
  obtain ⟨v, hv, hyv⟩ := (hnb _).mp ⟨⟨t', ht', true, rfl⟩, hxy⟩
  have heq : ey = e + v := frame_inj w M m (hye.symm.trans hyv)
  subst heq
  obtain ⟨va, hva, rfl⟩ := (hnb a).mp ⟨ha, hax⟩
  obtain ⟨vb, hvb, rfl⟩ := (hnby b).mp ⟨hb, hby⟩
  have hva' : va ≠ v := fun h => hay (by rw [hyv, h])
  have hvb' : vb ≠ -v := fun h => hbx (by rw [hxe, h, show e + v + -v = e by abel])
  rw [frame_sq, show e + va - (e + v + vb) = va - (v + vb) by abel]
  -- the plane in reference coordinates
  rw [hxe, hyv, f2_frame, f2_frame] at hpl
  constructor
  · intro hl
    have hL : lift w m = m := by simp [lift, hl]
    rw [hL] at hpl
    have hs0 : sv e < 0 := by
      have : (sv e : ℝ) < 0 := by linarith [hpl.1]
      exact_mod_cast this
    have hs1 : 0 < sv (e + v) := by
      have : (0 : ℝ) < (sv (e + v) : ℝ) := by linarith [hpl.2]
      exact_mod_cast this
    have hse : sv e = -9 := by unfold nearOK at hn; rw [if_pos hl] at hn; omega
    rcases letters_ref_h e hse v hv hs1 va hva hva' vb hvb hvb' with h | h <;> rw [h] <;> norm_num
  · intro hl
    have hL : lift w m = m + 1 := by simp [lift, hl]
    rw [hL] at hpl
    have hs0 : sv e < -24 := by
      have : (sv e : ℝ) < -24 := by push_cast at hpl; linarith [hpl.1]
      exact_mod_cast this
    have hs1 : -24 < sv (e + v) := by
      have : (-24 : ℝ) < (sv (e + v) : ℝ) := by push_cast at hpl; linarith [hpl.2]
      exact_mod_cast this
    have hse : sv e = -33 := by unfold nearOK at hn; rw [if_neg (by simp [hl])] at hn; omega
    rcases letters_ref_c e hse v hv hs1 va hva hva' vb hvb hvb' with h | h <;> rw [h] <;> norm_num

/-! ## Bonds inside a layer

The other neighbour of the lower end lies across the layer's lower plane, outside the window of the upper plane. The motions are
affine (`gw_diff`) and a turn about a line along `(1, -1, -1)` does not change displacements along it (`dl_axis`), so that
neighbour is still the frame image of its reference position. -/

theorem rot_axis' (a : ℝ) : rot (a, -a, -a) = (a, -a, -a) := by
  simp only [rot, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩

theorem turn_add (M p d : P) : turn M (p + d) = turn M p + rot d := by
  obtain ⟨m1, m2, m3⟩ := M; obtain ⟨p1, p2, p3⟩ := p; obtain ⟨d1, d2, d3⟩ := d
  simp only [turn, rot, Prod.mk_add_mk, Prod.mk_sub_mk, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩

/-- The motions are affine: a displacement `d` moves to the same displacement from every point. -/
theorem gw_diff (w : ℕ → Bool) (M : ℕ → P) (n : ℕ) :
    ∀ p q d : P, gw w M n (p + d) - gw w M n p = gw w M n (q + d) - gw w M n q := by
  induction n with
  | zero => intro p q d; simp only [gw, Equiv.refl_apply]; abel
  | succ n ih =>
    intro p q d
    simp only [gw]; split
    · simp only [Equiv.trans_apply]
      show gw w M n (turn (M (n + 1)) (p + d)) - gw w M n (turn (M (n + 1)) p) =
        gw w M n (turn (M (n + 1)) (q + d)) - gw w M n (turn (M (n + 1)) q)
      rw [turn_add, turn_add]; exact ih _ _ _
    · exact ih p q d

/-- The displacement part of the motion of layer `m`. -/
noncomputable def dl (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (D : P) : P := gZ w M m D - gZ w M m 0

theorem gZ_add (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (p D : P) : gZ w M m (p + D) = gZ w M m p + dl w M m D := by
  have h := gw_diff w M (m - 1).toNat p 0 D
  rw [zero_add] at h
  unfold dl gZ; rw [← h]; abel

theorem frame_add (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (e d : Z3) :
    frame w M m (e + d) = frame w M m e + dl w M m (unscale d) := by
  unfold frame
  rw [show e + d + (0, -12 * lift w m, -12 * lift w m) = (e + (0, -12 * lift w m, -12 * lift w m)) + d by abel,
    unscale_add, gZ_add]

/-- Displacements along the axis direction `(1, -1, -1)` are the same in neighbouring layers. -/
theorem dl_axis (w : ℕ → Bool) (M : ℕ → P) (m : ℤ) (a : ℝ) : dl w M (m + 1) (a, -a, -a) = dl w M m (a, -a, -a) := by
  unfold dl; rw [gZ_succ]
  by_cases hl : letter w m = true
  · rw [if_pos hl]; simp only [Equiv.trans_apply]
    show gZ w M m (turn (M m.toNat) (a, -a, -a)) - gZ w M m (turn (M m.toNat) 0) = _
    have h1 : turn (M m.toNat) (a, -a, -a) = turn (M m.toNat) 0 + (a, -a, -a) := by
      have := turn_add (M m.toNat) 0 (a, -a, -a); rwa [zero_add, rot_axis'] at this
    have h2 := gw_diff w M (m - 1).toNat (turn (M m.toNat) 0) 0 (a, -a, -a)
    rw [zero_add] at h2
    rw [h1]; unfold gZ; exact h2
  · rw [if_neg hl]

theorem sq_sub_comm (a b : P) : sq (a - b) = sq (b - a) := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b; simp only [sq, Prod.mk_sub_mk]; ring

theorem Bh_sv_ne (e : Z3) : ∀ v ∈ Bh e, sv v ≠ 0 := by unfold Bh; split_ifs <;> decide

/-- From an upper core next to the plane of a window, the bond to the other side is along `(-6, 6, 6)`. -/
theorem down_bond (b : Bool) (e v : Z3) (hn : if b = true then sv e = 9 else sv e = -15) (hv : v ∈ Bh e)
    (hlow : if b = true then sv (e + v) < 0 else sv (e + v) < -24) : v = (-6, 6, 6) := by
  rw [sv_add] at hlow
  cases b
  · rw [if_neg (by decide)] at hn hlow
    have key : ∀ v ∈ Bh e, sv e + sv v < -24 → v = (-6, 6, 6) := by simp only [Bh, hn] <;> decide
    exact key v hv hlow
  · rw [if_pos rfl] at hn hlow
    have key : ∀ v ∈ Bh e, sv e + sv v < 0 → v = (-6, 6, 6) := by simp only [Bh, hn] <;> decide
    exact key v hv hlow

theorem letters_ref_in (e : Z3) (h : sv e = -9 ∨ sv e = -33) :
    ∀ v ∈ Bh e, sv (e + v) < sv e → ∀ va ∈ Bh e, va ≠ v → ∀ vb ∈ Bh (e + v), vb ≠ -v →
      sqZ (va - (v + vb)) = 396 ∨ sqZ (va - (v + vb)) = 684 := by
  have hA : Bh e = A1 := by rcases h with h | h <;> simp [Bh, h]
  intro v hv hlt
  rw [hA] at hv
  rw [sv_add] at hlt
  have h6 : sv v = -6 := (by decide : ∀ v ∈ A1, sv v < 0 → sv v = -6) v hv (by omega)
  have hB : Bh (e + v) = A2 := by
    have hs : sv (e + v) = sv e - 6 := by rw [sv_add, h6]; ring
    rcases h with h | h <;> rw [h] at hs <;> simp [Bh, hs]
  rw [hA, hB]
  exact (by decide : ∀ v ∈ A1, sv v < 0 → ∀ va ∈ A1, va ≠ v → ∀ vb ∈ A2, vb ≠ -v →
      sqZ (va - (v + vb)) = 396 ∨ sqZ (va - (v + vb)) = 684) v hv (by omega)

/-- A bond inside a layer, from its upper end. -/
theorem inside_upper (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t t' : ℤ × ℤ × ℤ} (ht : t ∈ fcc) (ht' : t' ∈ fcc)
    {κ κ' : Bool} {a b : P} (hxy : sq (ptw w M t' κ' 0 - ptw w M t κ 0) = 3)
    (hlt : f2 (ptw w M t' κ' 0) < f2 (ptw w M t κ 0))
    (hin : ∀ m : ℤ, ¬ (f2 (ptw w M t' κ' 0) < 4 * (m : ℝ) ∧ 4 * (m : ℝ) < f2 (ptw w M t κ 0)))
    (ha : a ∈ cores w M) (hax : sq (a - ptw w M t κ 0) = 3) (hay : a ≠ ptw w M t' κ' 0)
    (hb : b ∈ cores w M) (hby : sq (b - ptw w M t' κ' 0) = 3) (hbx : b ≠ ptw w M t κ 0) :
    sq (a - b) = 11 ∨ sq (a - b) = 19 := by
  have hd := sdist _ _ hxy
  have hlt0 := hlt
  have hin0 := hin (idx t - 1)
  rw [f2_ptw w M ht, f2_ptw w M ht', sv_zero] at hd hlt0 hin0
  have i1 : 24 * idx t' - bk κ' + 0 < 24 * idx t - bk κ + 0 := by
    have : ((24 * idx t' - bk κ' + 0 : ℤ) : ℝ) < ((24 * idx t - bk κ + 0 : ℤ) : ℝ) := by push_cast at hlt0 ⊢; linarith
    exact_mod_cast this
  have i2 : (24 * idx t - bk κ + 0) - (24 * idx t' - bk κ' + 0) ≤ 18 := by
    have : (((24 * idx t - bk κ + 0) - (24 * idx t' - bk κ' + 0) : ℤ) : ℝ) ≤ 18 := by push_cast at hd ⊢; linarith
    exact_mod_cast this
  have i3 : ¬ (24 * idx t' - bk κ' + 0 < 24 * (idx t - 1) ∧ 24 * (idx t - 1) < 24 * idx t - bk κ + 0) := by
    rintro ⟨c1, c2⟩; apply hin0
    have d1 : ((24 * idx t' - bk κ' + 0 : ℤ) : ℝ) < ((24 * (idx t - 1) : ℤ) : ℝ) := by exact_mod_cast c1
    have d2 : ((24 * (idx t - 1) : ℤ) : ℝ) < ((24 * idx t - bk κ + 0 : ℤ) : ℝ) := by exact_mod_cast c2
    push_cast at d1 d2 ⊢; constructor <;> linarith
  have hk : κ = false ∧ κ' = true ∧ idx t' = idx t := by
    cases κ <;> cases κ' <;> simp only [bk] at i1 i2 i3 <;> first | exact ⟨rfl, rfl, by omega⟩ | (exfalso; omega)
  obtain ⟨rfl, rfl, hidx⟩ := hk
  have hm : nearP t false = idx t := rfl
  have hm' : nearP t' true = idx t - 1 := by show idx t' - 1 = idx t - 1; rw [hidx]
  obtain ⟨e, he, hn, hw, hxe, -, -, hnb⟩ := nbrs w M hM t ht false
  obtain ⟨es, hes, hns, hws, hye, -, -, hnbs⟩ := nbrs w M hM t' ht' true
  rw [hm] at hn hw hxe hnb
  rw [hm'] at hns hws hye hnbs
  obtain ⟨vy, hvy, hyv⟩ := (hnb _).mp ⟨⟨t', ht', true, rfl⟩, hxy⟩
  obtain ⟨va, hva, rfl⟩ := (hnb a).mp ⟨ha, hax⟩
  have hfx : f2 (ptw w M t false 0) = ((24 * idx t - 9 : ℤ) : ℝ) / 6 := by rw [f2_ptw w M ht, sv_zero]; simp [bk]
  have hfy : f2 (ptw w M t' true 0) = ((24 * idx t - 15 : ℤ) : ℝ) / 6 := by
    rw [f2_ptw w M ht', sv_zero, hidx]; simp [bk]
  have hse : sv e = -9 ∨ sv e = -33 := by
    have h1 := hfx; rw [hxe, f2_frame] at h1
    have h2 : (sv e : ℝ) = ((24 * idx t - 9 - 24 * lift w (idx t) : ℤ) : ℝ) := by push_cast at h1 ⊢; linarith
    have h3 : sv e = 24 * idx t - 9 - 24 * lift w (idx t) := by exact_mod_cast h2
    unfold lift at h3; split_ifs at h3 <;> omega
  have hlt1 : sv (e + vy) < sv e := by
    have h1 := hlt; rw [hxe, hyv, f2_frame, f2_frame] at h1
    have : (sv (e + vy) : ℝ) < sv e := by linarith
    exact_mod_cast this
  have hv2 : vy.1 ^ 2 + vy.2.1 ^ 2 + vy.2.2 ^ 2 = 108 := by rw [← Bh_sq e vy hvy]; simp only [sqZ]; ring
  have heyT : inTh (e + vy) := (bonds_h e vy he hv2).mpr hvy
  have hB2 : Bh (e + vy) = A2 := by
    have hA : Bh e = A1 := by rcases hse with h | h <;> simp [Bh, h]
    have hvy1 : vy ∈ A1 := by rw [← hA]; exact hvy
    have h6 : sv vy = -6 := (by decide : ∀ v ∈ A1, sv v < 0 → sv v = -6) vy hvy1 (by rw [sv_add] at hlt1; omega)
    have hs : sv (e + vy) = sv e - 6 := by rw [sv_add, h6]; ring
    rcases hse with h | h <;> rw [h] at hs <;> simp [Bh, hs]
  have key : ∃ vb ∈ Bh (e + vy), b = frame w M (idx t) (e + vy + vb) := by
    obtain ⟨vbs, hvbs, hbs⟩ := (hnbs b).mp ⟨hb, hby⟩
    obtain ⟨tb, htb, κb, rfl⟩ := hb
    have hdb := sdist _ _ hby
    rw [f2_ptw w M htb, f2_ptw w M ht', sv_zero, hidx, show bk true = 15 from rfl] at hdb
    have hbk := bk_cases κb
    by_cases hup : 4 * ((idx t - 1 : ℤ) : ℝ) < f2 (ptw w M tb κb 0)
    · -- the other neighbour is in the same layer: in the window of the upper plane
      have hcore : ptw w M tb κb 0 ∈ cores w M ∧ 4 * ((idx t : ℤ) : ℝ) - 4 < f2 (ptw w M tb κb 0) ∧
          f2 (ptw w M tb κb 0) < 4 * ((idx t : ℤ) : ℝ) + 4 := by
        refine ⟨⟨tb, htb, κb, rfl⟩, ?_, ?_⟩
        · push_cast at hup ⊢; linarith
        · rw [f2_ptw w M htb, sv_zero]; push_cast at hdb ⊢; linarith [hdb.2]
      obtain ⟨eb, heb, -, hbe⟩ := ((composition w M hM (idx t)).1 _).mp hcore
      rw [hbe, hyv, frame_sq] at hby
      have h108 : sqZ (eb - (e + vy)) = 108 := by
        have : ((sqZ (eb - (e + vy)) : ℤ) : ℝ) = ((108 : ℤ) : ℝ) := by push_cast; linarith
        exact_mod_cast this
      have hv3 : (eb - (e + vy)).1 ^ 2 + (eb - (e + vy)).2.1 ^ 2 + (eb - (e + vy)).2.2 ^ 2 = 108 := by
        rw [← h108]; simp only [sqZ]; ring
      have hmem := (bonds_h (e + vy) (eb - (e + vy)) heyT hv3).mp
        (by rw [show e + vy + (eb - (e + vy)) = eb by abel]; exact heb)
      exact ⟨_, hmem, by rw [hbe]; congr 1; abel⟩
    · -- the other neighbour is below the plane `s = 4 (idx t - 1)`: the bond along `(-6, 6, 6)`
      have hup' := not_lt.mp hup
      have hlow : f2 (ptw w M tb κb 0) < 4 * ((idx t - 1 : ℤ) : ℝ) := by
        rw [f2_ptw w M htb, sv_zero] at hup' ⊢
        have c1 : 24 * idx tb - bk κb + 0 ≤ 24 * (idx t - 1) := by
          have : ((24 * idx tb - bk κb + 0 : ℤ) : ℝ) ≤ ((24 * (idx t - 1) : ℤ) : ℝ) := by
            push_cast at hup' ⊢; linarith
          exact_mod_cast this
        have c2 : 24 * idx tb - bk κb + 0 < 24 * (idx t - 1) := by omega
        have : ((24 * idx tb - bk κb + 0 : ℤ) : ℝ) < ((24 * (idx t - 1) : ℤ) : ℝ) := by exact_mod_cast c2
        push_cast at this ⊢; linarith
      rw [hbs, f2_frame] at hlow
      have hfy' := hfy; rw [hye, f2_frame] at hfy'
      have hdown : vbs = (-6, 6, 6) := by
        apply down_bond (letter w (idx t - 1)) es vbs _ hvbs _
        · by_cases hl : letter w (idx t - 1) = true
          · rw [if_pos hl]
            have hL : lift w (idx t - 1) = idx t - 1 := by simp [lift, hl]
            rw [hL] at hfy'
            have : (sv es : ℝ) = 9 := by push_cast at hfy'; linarith
            exact_mod_cast this
          · rw [if_neg hl]
            have hL : lift w (idx t - 1) = idx t := by simp [lift, hl]
            rw [hL] at hfy'
            have : (sv es : ℝ) = -15 := by push_cast at hfy'; linarith
            exact_mod_cast this
        · by_cases hl : letter w (idx t - 1) = true
          · rw [if_pos hl]
            have hL : lift w (idx t - 1) = idx t - 1 := by simp [lift, hl]
            rw [hL] at hlow
            have : (sv (es + vbs) : ℝ) < 0 := by push_cast at hlow; linarith
            exact_mod_cast this
          · rw [if_neg hl]
            have hL : lift w (idx t - 1) = idx t := by simp [lift, hl]
            rw [hL] at hlow
            have : (sv (es + vbs) : ℝ) < -24 := by push_cast at hlow; linarith
            exact_mod_cast this
      have hu : unscale ((-6, 6, 6) : Z3) = ((-1 : ℝ), -(-1 : ℝ), -(-1 : ℝ)) := by
        simp only [unscale, Prod.mk.injEq]; norm_num
      have hdl := dl_axis w M (idx t - 1) (-1)
      rw [show idx t - 1 + 1 = idx t by ring] at hdl
      refine ⟨(-6, 6, 6), by rw [hB2]; decide, ?_⟩
      rw [hbs, hdown, frame_add w M (idx t - 1) es (-6, 6, 6), frame_add w M (idx t) (e + vy) (-6, 6, 6), ← hye, ← hyv,
        hu, hdl]
  obtain ⟨vb, hvb, hbe⟩ := key
  have hva' : va ≠ vy := fun h => hay (by rw [hyv, h])
  have hvb' : vb ≠ -vy := fun h => hbx (by rw [hbe, hxe, h, show e + vy + -vy = e by abel])
  rw [hbe, frame_sq, show e + va - (e + vy + vb) = va - (vy + vb) by abel]
  rcases letters_ref_in e hse vy hvy hlt1 va hva hva' vb hvb hvb' with h | h <;> rw [h] <;> norm_num

/-- **Bonds inside a layer are staggered.** Let `x`–`y` be a bond of `𝒯_w` whose ends are not separated by a plane
`s = 4m`, `a` another neighbour of `x` and `b` another neighbour of `y`: `|a - b|²` is `11` or `19`, in every word. -/
theorem letters_inside (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {x y a b : P}
    (hx : x ∈ cores w M) (hy : y ∈ cores w M) (hxy : sq (y - x) = 3)
    (hin : ∀ m : ℤ, ¬ (f2 x < 4 * (m : ℝ) ∧ 4 * (m : ℝ) < f2 y) ∧ ¬ (f2 y < 4 * (m : ℝ) ∧ 4 * (m : ℝ) < f2 x))
    (ha : a ∈ cores w M) (hax : sq (a - x) = 3) (hay : a ≠ y)
    (hb : b ∈ cores w M) (hby : sq (b - y) = 3) (hbx : b ≠ x) :
    sq (a - b) = 11 ∨ sq (a - b) = 19 := by
  obtain ⟨t, ht, κ, rfl⟩ := hx
  obtain ⟨t', ht', κ', rfl⟩ := hy
  rcases lt_trichotomy (f2 (ptw w M t' κ' 0)) (f2 (ptw w M t κ 0)) with hlt | heq | hgt
  · exact inside_upper w M hM ht ht' hxy hlt (fun m => (hin m).2) ha hax hay hb hby hbx
  · exfalso
    obtain ⟨e, -, -, -, hxe, -, -, hnb⟩ := nbrs w M hM t ht κ
    obtain ⟨v, hv, hyv⟩ := (hnb _).mp ⟨⟨t', ht', κ', rfl⟩, hxy⟩
    rw [hyv, hxe, f2_frame, f2_frame, sv_add] at heq
    push_cast at heq
    have h0 : (sv v : ℝ) = 0 := by linarith
    exact Bh_sv_ne e v hv (by exact_mod_cast h0)
  · have h := inside_upper w M hM ht' ht (by rw [sq_sub_comm]; exact hxy) hgt (fun m => (hin m).1) hb hby hbx ha hax hay
    rwa [sq_sub_comm] at h

end DictoStacking
