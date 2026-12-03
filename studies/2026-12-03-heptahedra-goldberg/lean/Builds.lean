module

public import Mathlib
public import DictoHeptahedra.Glue
public import DictoHeptahedra.ZPhi
public import DictoHeptahedra.BuildData

@[expose] public section

/-!
# The icosahedron and dodecahedron builds: the cone-adjacency hypothesis from coordinates

A build is given by exact data (`BData`): corner directions in `ℤ[φ]³`, the triangles of the surface (the cones from the
centre), the partner across each wall with its matching permutations, a wall certificate `(A, B, G, Δ)` with
`Δ D_z' = A D_u + B D_w - G D_z`, `Δ > 0`, `G > 0` for each wall, and for each other ordered pair of cones a separating plane
through the centre. `checkBuild` checks all of it exactly in `ℤ[φ]`; `closedFan_of_check` proves that a passing build, with
its corners placed at any positive multiples `λ_v` of the directions, is a closed fan. The two builds pass by kernel
evaluation (`ico_check`, `dod_check`), and their surfaces are the icosahedron and the pentakis dodecahedron
(`ico_surface`, `dod_surface`).

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-- Exact data of a build. -/
structure BData where
  dirs : List ZV
  tri : List (ℕ × ℕ × ℕ)
  part : List (ℕ × ℕ × ℕ)
  sg : List (ℕ × ℕ × ℕ)
  sg' : List (ℕ × ℕ × ℕ)
  w : List (WCert × WCert × WCert)
  sep : List (List (ℕ × ℕ × Bool × ℕ))

/-- Entry `i` of a triple. -/
def g3 {α : Type*} (x : α × α × α) (i : ℕ) : α := if i = 0 then x.1 else if i = 1 then x.2.1 else x.2.2

def zv0 : ZV := ((0, 0), (0, 0), (0, 0))
def wc0 : WCert := ((0, 0), (0, 0), (0, 0), (0, 0))

namespace BData

def dir (B : BData) (v : ℕ) : ZV := B.dirs.getD v zv0
def triN (B : BData) (t i : ℕ) : ℕ := g3 (B.tri.getD t (0, 0, 0)) i
def partN (B : BData) (t k : ℕ) : ℕ := g3 (B.part.getD t (0, 0, 0)) k
def sgN (B : BData) (t k : ℕ) : ℕ := g3 (B.sg.getD t (0, 0, 0)) k
def sg'N (B : BData) (t k : ℕ) : ℕ := g3 (B.sg'.getD t (0, 0, 0)) k
def wN (B : BData) (t k : ℕ) : WCert := g3 (B.w.getD t (wc0, wc0, wc0)) k
def sepN (B : BData) (t t' : ℕ) : ℕ × ℕ × Bool × ℕ := (B.sep.getD t []).getD t' (0, 0, false, 0)

end BData

/-- The six permutations of three positions. -/
def perm6N (n : ℕ) : Equiv.Perm (Fin 3) :=
  if n = 1 then Equiv.swap 0 1 else if n = 2 then Equiv.swap 0 2 else if n = 3 then Equiv.swap 1 2
  else if n = 4 then Equiv.swap 0 1 * Equiv.swap 1 2 else if n = 5 then Equiv.swap 1 2 * Equiv.swap 0 1 else 1

def chkInd (B : BData) (t : ℕ) : Bool :=
  zpPos (zvDet (B.dir (B.triN t 0)) (B.dir (B.triN t 1)) (B.dir (B.triN t 2))) ||
  zpPos (zpNeg (zvDet (B.dir (B.triN t 0)) (B.dir (B.triN t 1)) (B.dir (B.triN t 2))))

def chkInj (B : BData) (t : ℕ) : Bool :=
  decide (B.partN t 0 ≠ B.partN t 1) && decide (B.partN t 0 ≠ B.partN t 2) && decide (B.partN t 1 ≠ B.partN t 2)

def chkWall (B : BData) (N t k : ℕ) : Bool :=
  decide (B.partN t k < N) && decide (B.partN t k ≠ t) && decide ((perm6N (B.sgN t k) 2).val = k) &&
  decide (B.triN (B.partN t k) (perm6N (B.sg'N t k) 0).val = B.triN t (perm6N (B.sgN t k) 0).val) &&
  decide (B.triN (B.partN t k) (perm6N (B.sg'N t k) 1).val = B.triN t (perm6N (B.sgN t k) 1).val) &&
  zpPos (B.wN t k).2.2.2 && zpPos (B.wN t k).2.2.1 &&
  decide (zvSmul (B.wN t k).2.2.2 (B.dir (B.triN (B.partN t k) (perm6N (B.sg'N t k) 2).val)) =
    zvSub (zvAdd (zvSmul (B.wN t k).1 (B.dir (B.triN t (perm6N (B.sgN t k) 0).val)))
      (zvSmul (B.wN t k).2.1 (B.dir (B.triN t (perm6N (B.sgN t k) 1).val))))
      (zvSmul (B.wN t k).2.2.1 (B.dir (B.triN t (perm6N (B.sgN t k) 2).val))))

/-- The separating form of a certificate `(v, w, flip, k)`: the cross product of two corner directions (`v < w`), one direction
(`v = w`) or the sum of two (`v > w`); negated on the flag. -/
def sepF0 (B : BData) (v w : ℕ) : ZV :=
  if v < w then zvCross (B.dir v) (B.dir w) else if v = w then B.dir v else zvAdd (B.dir v) (B.dir w)

def sepF (B : BData) (c : ℕ × ℕ × Bool × ℕ) : ZV :=
  if c.2.2.1 then zvNeg (sepF0 B c.1 c.2.1) else sepF0 B c.1 c.2.1

def chkSep (B : BData) (t t' : ℕ) : Bool :=
  if t = t' ∨ B.partN t 0 = t' ∨ B.partN t 1 = t' ∨ B.partN t 2 = t' then true
  else
    (List.range 3).all (fun i => zpNonneg (zvDot (sepF B (B.sepN t t')) (B.dir (B.triN t i))) &&
      (decide (i = (B.sepN t t').2.2.2) || zpPos (zvDot (sepF B (B.sepN t t')) (B.dir (B.triN t i))))) &&
    (List.range 3).all (fun j => zpNonneg (zpNeg (zvDot (sepF B (B.sepN t t')) (B.dir (B.triN t' j)))))

/-- All certificates of a build with `N` cones. -/
def checkBuild (B : BData) (N : ℕ) : Bool :=
  (List.range N).all fun t => chkInd B t && chkInj B t && (List.range 3).all (chkWall B N t) &&
    (List.range N).all (chkSep B t)

/-- The steps of the build with corner `v` at `λ_v` times its direction (centre `0`). -/
noncomputable def bSteps (B : BData) (N : ℕ) (lam : ℕ → ℝ) (t : Fin N) (i : Fin 3) : Fin 3 → ℝ :=
  (2 / 3 : ℝ) • (lam (B.triN t i) • evV (B.dir (B.triN t i)))

def bPart (B : BData) (N : ℕ) (t : Fin N) (k : Fin 3) : Fin N :=
  ⟨B.partN t k % N, Nat.mod_lt _ (Nat.pos_of_ne_zero fun h => by subst h; exact t.elim0)⟩

def bSg (B : BData) (N : ℕ) (t : Fin N) (k : Fin 3) : Equiv.Perm (Fin 3) := perm6N (B.sgN t k)

def bSg' (B : BData) (N : ℕ) (t : Fin N) (k : Fin 3) : Equiv.Perm (Fin 3) := perm6N (B.sg'N t k)

lemma fin3_val_cases (i : Fin 3) : (i : ℕ) = 0 ∨ (i : ℕ) = 1 ∨ (i : ℕ) = 2 := by omega

lemma ev_ne_of_chkInd {B : BData} {t : ℕ} (h : chkInd B t = true) :
    ev (zvDet (B.dir (B.triN t 0)) (B.dir (B.triN t 1)) (B.dir (B.triN t 2))) ≠ 0 := by
  simp only [chkInd, Bool.or_eq_true] at h
  rcases h with h | h
  · exact (ev_pos h).ne'
  · have := ev_pos h; rw [ev_neg] at this; linarith

/-- **A passing build is a closed fan**, for any positive placement `λ` of the corners along their directions. -/
theorem closedFan_of_check (B : BData) (N : ℕ) (hc : checkBuild B N = true) (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps B N lam) (bPart B N) (bSg B N) (bSg' B N) := by
  simp only [checkBuild, List.all_eq_true, List.mem_range, Bool.and_eq_true] at hc
  have hI : ∀ t : Fin N, chkInd B t = true := fun t => (hc t t.2).1.1.1
  have hJ : ∀ t : Fin N, chkInj B t = true := fun t => (hc t t.2).1.1.2
  have hW : ∀ (t : Fin N) (k : Fin 3), chkWall B N t k = true := fun t k => (hc t t.2).1.2 k k.2
  have hS : ∀ t t' : Fin N, chkSep B t t' = true := fun t t' => (hc t t.2).2 t' t'.2
  have wall_facts : ∀ (t : Fin N) (k : Fin 3), B.partN t k < N ∧ B.partN t k ≠ t ∧
      (perm6N (B.sgN t k) 2).val = k ∧
      B.triN (B.partN t k) (perm6N (B.sg'N t k) 0).val = B.triN t (perm6N (B.sgN t k) 0).val ∧
      B.triN (B.partN t k) (perm6N (B.sg'N t k) 1).val = B.triN t (perm6N (B.sgN t k) 1).val ∧
      zpPos (B.wN t k).2.2.2 = true ∧ zpPos (B.wN t k).2.2.1 = true ∧
      zvSmul (B.wN t k).2.2.2 (B.dir (B.triN (B.partN t k) (perm6N (B.sg'N t k) 2).val)) =
        zvSub (zvAdd (zvSmul (B.wN t k).1 (B.dir (B.triN t (perm6N (B.sgN t k) 0).val)))
          (zvSmul (B.wN t k).2.1 (B.dir (B.triN t (perm6N (B.sgN t k) 1).val))))
          (zvSmul (B.wN t k).2.2.1 (B.dir (B.triN t (perm6N (B.sgN t k) 2).val))) := fun t k => by
    have h := hW t k
    simp only [chkWall, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩ := h
    exact ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩
  have hPv : ∀ (t : Fin N) (k : Fin 3), (bPart B N t k : ℕ) = B.partN t k := fun t k =>
    Nat.mod_eq_of_lt (wall_facts t k).1
  refine ⟨fun t => ?_, fun t k => ?_, fun t k => ?_, fun t => ?_, fun t k => ?_, fun t t' htt hk => ?_⟩
  · -- independence
    intro x hx
    rw [cmap_eq_sum, Fin.sum_univ_three] at hx
    simp only [bSteps, smul_smul] at hx
    have hd := ev_ne_of_chkInd (hI t)
    obtain ⟨c0, c1, c2⟩ := indep_of_det hd (c0 := x 0 * (2 / 3 * lam (B.triN t 0)))
      (c1 := x 1 * (2 / 3 * lam (B.triN t 1))) (c2 := x 2 * (2 / 3 * lam (B.triN t 2))) (by simpa using hx)
    have l0 := hlam (B.triN t 0)
    have l1 := hlam (B.triN t 1)
    have l2 := hlam (B.triN t 2)
    funext i
    rcases fin3_cases i with rfl | rfl | rfl
    · simp only [Pi.zero_apply]
      rcases mul_eq_zero.mp c0 with h | h
      · exact h
      · linarith
    · simp only [Pi.zero_apply]
      rcases mul_eq_zero.mp c1 with h | h
      · exact h
      · linarith
    · simp only [Pi.zero_apply]
      rcases mul_eq_zero.mp c2 with h | h
      · exact h
      · linarith
  · exact Fin.ext (wall_facts t k).2.2.1
  · intro h
    apply (wall_facts t k).2.1
    rw [← hPv, h]
  · intro k k' hkk
    have h := hJ t
    simp only [chkInj, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨h01, h02⟩, h12⟩ := h
    have hv := congrArg Fin.val hkk
    rw [hPv, hPv] at hv
    apply Fin.ext
    rcases fin3_val_cases k with a | a | a <;> rcases fin3_val_cases k' with b | b | b <;> rw [a, b] at hv ⊢ <;>
      first | rfl | (exfalso; omega)
  · obtain ⟨hp, -, -, hl0, hl1, hDn, hG, hid⟩ := wall_facts t k
    set A := (B.wN t k).1
    set Bc := (B.wN t k).2.1
    set G := (B.wN t k).2.2.1
    set Dn := (B.wN t k).2.2.2
    set u := B.triN t (perm6N (B.sgN t k) 0).val
    set w := B.triN t (perm6N (B.sgN t k) 1).val
    set z := B.triN t (perm6N (B.sgN t k) 2).val
    set z' := B.triN (B.partN t k) (perm6N (B.sg'N t k) 2).val
    have hid' := congrArg evV hid
    rw [evV_smul, evV_sub, evV_add, evV_smul, evV_smul, evV_smul] at hid'
    have hDn0 : ev Dn ≠ 0 := (ev_pos hDn).ne'
    have hGp : 0 < ev G := ev_pos hG
    have lu := hlam u
    have lw := hlam w
    have lz := hlam z
    have lz' := hlam z'
    refine ⟨lam z' * ev A / (ev Dn * lam u), lam z' * ev Bc / (ev Dn * lam w), lam z' * ev G / (ev Dn * lam z),
      div_pos (mul_pos lz' hGp) (mul_pos (ev_pos hDn) lz), ?_, ?_, ?_⟩
    · simp only [bSteps, bSg, bSg', hPv]; rw [hl0]
    · simp only [bSteps, bSg, bSg', hPv]; rw [hl1]
    · simp only [bSteps, bSg, bSg', hPv]
      funext i
      have hi := congrFun hid' i
      simp only [Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at hi ⊢
      have hZ : evV (B.dir z') i = (ev A * evV (B.dir u) i + ev Bc * evV (B.dir w) i - ev G * evV (B.dir z) i) / ev Dn := by
        rw [eq_div_iff hDn0]; linarith
      rw [hZ]
      field_simp
      ring
  · have hS' := hS t t'
    have hcond : ¬ ((t : ℕ) = t' ∨ B.partN t 0 = t' ∨ B.partN t 1 = t' ∨ B.partN t 2 = t') := by
      rintro (h | h | h | h)
      · exact htt (Fin.ext h)
      · exact hk 0 (Fin.ext (by rw [hPv]; exact h))
      · exact hk 1 (Fin.ext (by rw [hPv]; exact h))
      · exact hk 2 (Fin.ext (by rw [hPv]; exact h))
    simp only [chkSep, hcond, if_false, Bool.and_eq_true, List.all_eq_true, List.mem_range, Bool.or_eq_true,
      decide_eq_true_eq] at hS'
    obtain ⟨h1, h2⟩ := hS'
    set c := B.sepN t t'
    have ef : ∀ (s : Fin N) (i : Fin 3), fLin (sepF B c) (bSteps B N lam s i) =
        (2 / 3 : ℝ) * (lam (B.triN s i) * ev (zvDot (sepF B c) (B.dir (B.triN s i)))) := fun s i => by
      simp only [bSteps, map_smul, fLin_evV, smul_eq_mul]
    refine ⟨fLin (sepF B c), ⟨c.2.2.2 % 3, Nat.mod_lt _ (by norm_num)⟩, fun i => ?_, fun i hi => ?_, fun j => ?_⟩
    · rw [ef]
      have := ev_nonneg (h1 i i.2).1
      have := hlam (B.triN t i)
      positivity
    · rw [ef]
      have hne : (i : ℕ) ≠ c.2.2.2 := by
        intro h; apply hi; apply Fin.ext; simp only; omega
      have := (h1 i i.2).2
      rcases this with h | h
      · exact absurd h hne
      · have := ev_pos h
        have := hlam (B.triN t i)
        positivity
    · rw [ef]
      have := ev_nonneg (h2 j j.2)
      rw [ev_neg] at this
      have := hlam (B.triN t' j)
      nlinarith

/-! ## The two builds -/

/-- The icosahedron build: 20 cones over the faces of the icosahedron (vertices `(0, ±1, ±φ)` and cyclic). -/
def icoData : BData := ⟨icoDirs, icoTri, icoPart, icoSg, icoSg', icoW, icoS⟩

/-- The dodecahedron build: 60 cones over the triangles (face centre, edge) of the pentakis dodecahedron. -/
def dodData : BData := ⟨dodDirs, dodTri, dodPart, dodSg, dodSg', dodW, dodS⟩

theorem ico_check : checkBuild icoData 20 = true := by decide +kernel

theorem dod_check : checkBuild dodData 60 = true := by decide +kernel

/-- The squared distance of two directions. -/
def zvD2 (u v : ZV) : ZP := zvDot (zvSub u v) (zvSub u v)

/-- The icosahedron surface: 12 directions, the vertices `(0, ±1, ±φ)` (cyclic); 20 different triangles, each of three
vertices at mutual distance 2 (an edge of the icosahedron), so they are its 20 faces. -/
def icoSurfOk : Bool :=
  decide (icoData.dirs.length = 12) && decide (icoData.tri.length = 20) &&
  (List.range 20).all (fun t => (List.range 3).all fun i => (List.range 3).all fun j =>
    decide (icoData.triN t i < 12) && (decide (i = j) || decide (zvD2 (icoData.dir (icoData.triN t i))
      (icoData.dir (icoData.triN t j)) = (4, 0)))) &&
  (List.range 20).all (fun t => (List.range 20).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (icoData.triN t i = icoData.triN t' j)))

/-- The pentakis dodecahedron surface: labels 0 to 19 the dodecahedron's vertices, 20 to 31 its face-centre directions; 60
different triangles `(c, a, b)` with `a, b` vertices at the edge distance `2/φ` lying on the face of `c` (largest value of
`c · v` over all vertices `v`). -/
def dodSurfOk : Bool :=
  decide (dodData.dirs.length = 32) && decide (dodData.tri.length = 60) &&
  (List.range 60).all (fun t =>
    decide (20 ≤ dodData.triN t 0) && decide (dodData.triN t 0 < 32) && decide (dodData.triN t 1 < 20) &&
    decide (dodData.triN t 2 < 20) &&
    decide (zvD2 (dodData.dir (dodData.triN t 1)) (dodData.dir (dodData.triN t 2)) = (8, -4)) &&
    decide (zvDot (dodData.dir (dodData.triN t 0)) (dodData.dir (dodData.triN t 1)) =
      zvDot (dodData.dir (dodData.triN t 0)) (dodData.dir (dodData.triN t 2))) &&
    (List.range 20).all fun v => zpNonneg (zpSub (zvDot (dodData.dir (dodData.triN t 0)) (dodData.dir (dodData.triN t 1)))
      (zvDot (dodData.dir (dodData.triN t 0)) (dodData.dir v)))) &&
  (List.range 60).all (fun t => (List.range 60).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (dodData.triN t i = dodData.triN t' j)))

theorem ico_surface : icoSurfOk = true := by decide +kernel

theorem dod_surface : dodSurfOk = true := by decide +kernel

/-- **The icosahedron build is a closed fan** (cone-adjacency hypothesis, from exact coordinates), for any positive
placement of its corners along the vertex directions. -/
theorem ico_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps icoData 20 lam) (bPart icoData 20) (bSg icoData 20) (bSg' icoData 20) :=
  closedFan_of_check icoData 20 ico_check lam hlam

/-- **The dodecahedron build is a closed fan.** -/
theorem dod_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps dodData 60 lam) (bPart dodData 60) (bSg dodData 60) (bSg' dodData 60) :=
  closedFan_of_check dodData 60 dod_check lam hlam

/-- **Icosahedron build, skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided icosahedron.** -/
theorem ico_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 20 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps icoData 20 lam) P Q ↔
      lineContact (rSect (bSteps icoData 20 lam) P) (rSect (bSteps icoData 20 lam) Q) :=
  global_network (ico_closedFan lam hlam) d hP hQ hPQ

/-- **Dodecahedron build, skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided pentakis dodecahedron.** -/
theorem dod_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 60 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps dodData 60 lam) P Q ↔
      lineContact (rSect (bSteps dodData 60 lam) P) (rSect (bSteps dodData 60 lam) Q) :=
  global_network (dod_closedFan lam hlam) d hP hQ hPQ

/-- Skin `d` of the icosahedron build has `20 (d + 1)²` members (the atoms of GP(d+1, 0)). -/
theorem ico_pieces (d : ℕ) : (skinMembers (N := 20) d).card = 20 * (d + 1) ^ 2 := card_skinMembers d

/-- Skin `d` of the dodecahedron build has `60 (d + 1)²` members (the atoms of GP(d+1, d+1)). -/
theorem dod_pieces (d : ℕ) : (skinMembers (N := 60) d).card = 60 * (d + 1) ^ 2 := card_skinMembers d

open Classical in
/-- Icosahedron build: three bonds per member, `30 (d + 1)²` bonds. -/
theorem ico_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (∀ P, (bondGraph (bSteps icoData 20 lam) d).degree P = 3) ∧
      (bondGraph (bSteps icoData 20 lam) d).edgeFinset.card = 30 * (d + 1) ^ 2 := by
  refine ⟨bond_degree (ico_closedFan lam hlam) d, ?_⟩
  have := bond_count (ico_closedFan lam hlam) d
  omega

open Classical in
/-- Dodecahedron build: three bonds per member, `90 (d + 1)²` bonds. -/
theorem dod_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (∀ P, (bondGraph (bSteps dodData 60 lam) d).degree P = 3) ∧
      (bondGraph (bSteps dodData 60 lam) d).edgeFinset.card = 90 * (d + 1) ^ 2 := by
  refine ⟨bond_degree (dod_closedFan lam hlam) d, ?_⟩
  have := bond_count (dod_closedFan lam hlam) d
  omega

end DictoHeptahedraProof
