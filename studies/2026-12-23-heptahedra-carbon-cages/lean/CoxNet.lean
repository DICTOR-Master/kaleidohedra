module

public import Mathlib
public import DictoHeptahedra.AllSkins
public import DictoHeptahedra.GPNet

@[expose] public section

/-!
# Coxeter's net: GC(m, 0) of C20 is GP(m, 0), GC(m, 0) of C60 is GP(m, m), for every `m`

GP(h, k) built structurally from Coxeter's class-`(h, k)` net on the icosahedron (Coxeter 1971; Goldberg 1937; Caspar and
Klug 1962): a point `a + b τ` of the triangular lattice in a face, scaled by `T = h² + hk + k²`, is written as an integer
combination of the 12 corner labels (`coxPt`, the label form of `netPt`, unfolded across an edge into the neighbouring
face when it lies outside); the geodesic triangles are the lattice unit triangles whose centre lies in the face
(`IsCoxTri`, `inFace3`), joined when they share a side (`coxGraph`).

`gc_GP_ico`: for class `(m, 0)` the lattice triangles of a face are exactly the small triangles of its `m`-fold
subdivision, so `gcGraph icoL m ≃g coxGraph m 0`. `gc_GP_dod`: for class `(m, m)` a corner of the icosahedron and the two
neighbouring face centres span a lattice triangle of side `m`; these 120 half-triangles (60 triangles of the pentakis
dodecahedron, each split by its corner order) carry the `m`-fold subdivision of the dodecahedron build's surface onto the
net. The point map `Ψm` sends a combination of the 32 pentakis labels to one of the 12 icosahedron labels (linear, with a
correction by minima over label pairs); its left inverse `Θ1` gives injectivity. The tables (`sk`, `skF`) of which half
lies over which face in which corner order are checked by `decide +kernel`. `ico_skin_GP`, `dod_skin_GP` compose these
with `ico_skin_GC`, `dod_skin_GC`: skin `d` of the two builds is GP(d + 1, 0), resp. GP(d + 1, d + 1), for every `d`.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

open Finset Function

/-! ## Coxeter's net of class `(h, k)` on the icosahedron, points as combinations of the 12 corner labels -/

/-- Corners of face `f` of the icosahedron in the order of `icoFace` (outward). -/
def icoO (f : Fin 20) : Fin 3 → Fin 12 :=
  if zpPos (zvDet (icoData.dir (icoData.triN f 0)) (icoData.dir (icoData.triN f 1)) (icoData.dir (icoData.triN f 2)))
  then icoL f else ![icoL f 0, icoL f 2, icoL f 1]

/-- The third corner of the face through `x` and `z` that does not contain `y` (`icoOther` on labels). -/
def oth (x z y : Fin 12) : Fin 12 :=
  ((List.finRange 20).filterMap fun f =>
    if x ∈ List.ofFn (icoL f) ∧ z ∈ List.ofFn (icoL f) ∧ y ∉ List.ofFn (icoL f) then
      ((List.ofFn (icoL f)).filter fun w => decide (w ≠ x) && decide (w ≠ z)).head?
    else none).headD 0

/-- Lattice point `a + b τ` of a face with corners `A`, scaled by `T = h² + hk + k²`, unfolded across one edge if needed
(`netPt` with labels: `U A + S B + R C` is the function `A ↦ U, B ↦ S, C ↦ R`). -/
def coxPt (h k : ℤ) (A : Fin 3 → Fin 12) (a b : ℤ) : Option (Fin 12 → ℤ) :=
  if 0 ≤ a * (h + k) + b * k ∧ 0 ≤ b * h - a * k ∧
      0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k) then
    some (lpt A ![h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k), a * (h + k) + b * k, b * h - a * k])
  else if a * (h + k) + b * k < 0 ∧ 0 ≤ (b * h - a * k) + (a * (h + k) + b * k) ∧
      0 ≤ h * h + h * k + k * k - (b * h - a * k) then
    some (lpt ![A 0, A 2, oth (A 0) (A 2) (A 1)]
      ![h * h + h * k + k * k - (b * h - a * k), (b * h - a * k) + (a * (h + k) + b * k), -(a * (h + k) + b * k)])
  else if b * h - a * k < 0 ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) ∧
      0 ≤ (a * (h + k) + b * k) + (b * h - a * k) then
    some (lpt ![A 0, A 1, oth (A 0) (A 1) (A 2)]
      ![h * h + h * k + k * k - (a * (h + k) + b * k), (a * (h + k) + b * k) + (b * h - a * k), -(b * h - a * k)])
  else if h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k) < 0 ∧
      0 ≤ h * h + h * k + k * k - (b * h - a * k) ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) then
    some (lpt ![A 1, A 2, oth (A 1) (A 2) (A 0)]
      ![h * h + h * k + k * k - (b * h - a * k), h * h + h * k + k * k - (a * (h + k) + b * k),
        -(h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k))])
  else none

/-- The triangle with lattice corners `p, q, r` (when all three points exist). -/
def coxTri (h k : ℤ) (A : Fin 3 → Fin 12) (p q r : ℤ × ℤ) : Option (Finset (Fin 12 → ℤ)) :=
  match coxPt h k A p.1 p.2, coxPt h k A q.1 q.2, coxPt h k A r.1 r.2 with
  | some x, some y, some z => some {x, y, z}
  | _, _, _ => none

/-- **The geodesic triangles of class `(h, k)`**: lattice unit triangles of a face whose centre lies in the face. -/
def IsCoxTri (h k : ℤ) (S : Finset (Fin 12 → ℤ)) : Prop :=
  ∃ f : Fin 20, ∃ a b : ℤ,
    (inFace3 h k (3 * a + 1) (3 * b + 1) = true ∧ coxTri h k (icoO f) (a, b) (a + 1, b) (a, b + 1) = some S) ∨
    (inFace3 h k (3 * a + 2) (3 * b + 2) = true ∧ coxTri h k (icoO f) (a + 1, b) (a, b + 1) (a + 1, b + 1) = some S)

/-- **GP(h, k)**, structurally: the geodesic triangles, joined when they share a side. -/
def coxGraph (h k : ℤ) : SimpleGraph {S // IsCoxTri h k S} where
  Adj S T := S ≠ T ∧ ShareSide S.1 T.1
  symm := ⟨fun S T ⟨h1, p, hp, q, hq, hpq, hpT, hqT⟩ => ⟨Ne.symm h1, p, hpT, q, hqT, hpq, hp, hq⟩⟩
  loopless := ⟨fun S h => h.1 rfl⟩

/-! ## Data for the class-(m, m) proof -/

def pm : Fin 6 → Fin 3 → Fin 3 := ![![0, 1, 2], ![1, 2, 0], ![2, 0, 1], ![0, 2, 1], ![2, 1, 0], ![1, 0, 2]]
def pinv : Fin 6 → Fin 3 → Fin 3 := ![![0, 1, 2], ![2, 0, 1], ![1, 2, 0], ![0, 2, 1], ![2, 1, 0], ![1, 0, 2]]
def psg : Fin 6 → ℤ := ![1, 1, 1, -1, -1, -1]
def Wv : Fin 3 → Z3 := ![![1, -1, 0], ![0, 1, -1], ![-1, 0, 1]]
def tu : Fin 3 → Fin 3 := ![0, 2, 1]

/-- Face-centre labels (20 to 31) ↦ icosahedron corner; dodecahedron-corner labels (0 to 19) ↦ icosahedron face. -/
def vxT : List ℕ := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 7, 8, 6, 4, 5, 3, 9, 10, 11]
def fcT : List ℕ := [0, 6, 9, 11, 3, 17, 13, 19, 2, 1, 5, 10, 14, 16, 8, 4, 7, 12, 15, 18]
def vx (l : Fin 32) : Fin 12 := ⟨vxT.getD l 0 % 12, Nat.mod_lt _ (by norm_num)⟩
def fc (l : Fin 32) : Fin 20 := ⟨fcT.getD l 0 % 20, Nat.mod_lt _ (by norm_num)⟩

def sw (σ : Fin 2) : Fin 3 → Fin 3 := if σ = 0 then ![0, 1, 2] else ![0, 2, 1]
/-- The corner labels of triangle `s` of the dodecahedron build, the last two swapped when `σ = 1`. -/
def pA (s : Fin 60) (σ : Fin 2) (i : Fin 3) : Fin 32 := dodL s (sw σ i)
def inL (z : Fin 12) (f : Fin 20) : Bool := decide (z ∈ List.ofFn (icoL f))
def pX (s : Fin 60) (σ : Fin 2) : Fin 12 := vx (pA s σ 0)
def pY (s : Fin 60) (σ : Fin 2) : Fin 12 :=
  ((List.finRange 12).filter fun z => inL z (fc (pA s σ 1)) && inL z (fc (pA s σ 2)) && decide (z ≠ pX s σ)).headD 0
def pZ (s : Fin 60) (σ : Fin 2) : Fin 12 :=
  ((List.finRange 12).filter fun z => inL z (fc (pA s σ 1)) && !inL z (fc (pA s σ 2))).headD 0
/-- Corners `(X, Y, Z)` of the icosahedron face of the half of triangle `s`: `X` its corner, `XY` the edge it straddles. -/
def pB (s : Fin 60) (σ : Fin 2) : Fin 3 → Fin 12 := ![pX s σ, pY s σ, pZ s σ]
def sf (s : Fin 60) (σ : Fin 2) : Fin 20 := fc (pA s σ 1)



/-- Permutation code of the half `(s, σ)`, and the half of `(face, code)` (computed; every use is re-checked). -/
def skT : List ℕ :=  [0, 3, 3, 0, 3, 0, 0, 3, 3, 0, 2, 5, 4, 0, 3, 1, 0, 3, 3, 0, 5, 2, 1, 5, 3, 1, 0, 3, 4, 0, 2, 4, 4, 2, 1, 4, 5, 1, 2, 5, 2, 4, 4, 2, 1, 4, 5, 1, 2, 5, 2, 5, 4, 2, 1, 4, 5, 1, 1, 5, 1, 3, 5, 2, 0, 4, 3, 0, 0, 3, 1, 3, 5, 2, 0, 4, 3, 0, 0, 3, 1, 3, 5, 2, 0, 4, 3, 0, 0, 3, 4, 1, 2, 5, 3, 1, 0, 4, 5, 2, 4, 1, 2, 5, 5, 1, 1, 4, 5, 2, 4, 1, 2, 5, 2, 4, 4, 1, 5, 2]
def skFT : List ℕ := [0, 22, 10, 2, 12, 20, 3, 15, 38, 8, 31, 11, 5, 58, 21, 1, 28, 51, 6, 70, 50, 4, 52, 72, 9, 37, 73, 7, 75, 39, 13, 25, 48, 18, 41, 23, 16, 80, 30, 14, 32, 82, 19, 47, 83, 17, 85, 49, 29, 57, 63, 27, 65, 59, 26, 60, 40, 24, 42, 62, 88, 111, 33, 81, 35, 118, 84, 44, 92, 86, 90, 46, 87, 95, 119, 89, 115, 93, 64, 54, 102, 66, 100, 56, 68, 91, 43, 61, 45, 98, 67, 105, 99, 69, 97, 103, 78, 101, 53, 71, 55, 108, 74, 34, 112, 76, 110, 36, 77, 117, 109, 79, 107, 113, 96, 106, 114, 94, 116, 104]
def sk (s : Fin 60) (σ : Fin 2) : Fin 6 := ⟨skT.getD (2 * s.val + σ.val) 0 % 6, Nat.mod_lt _ (by norm_num)⟩
def skF (f : Fin 20) (k : Fin 6) : Fin 60 × Fin 2 :=
  (⟨skFT.getD (6 * f.val + k.val) 0 / 2 % 60, Nat.mod_lt _ (by norm_num)⟩,
   ⟨skFT.getD (6 * f.val + k.val) 0 % 2, Nat.mod_lt _ (by norm_num)⟩)

/-! ## Generic lemmas -/

lemma image_fin3 {α : Type*} [DecidableEq α] (g : Fin 3 → α) :
    (univ : Finset (Fin 3)).image g = {g 0, g 1, g 2} := by
  ext x
  simp only [mem_image, mem_univ, true_and, mem_insert, mem_singleton]
  constructor
  · rintro ⟨i, rfl⟩
    fin_cases i <;> simp
  · rintro (rfl | rfl | rfl) <;> exact ⟨_, rfl⟩

lemma lpt_val {nV : ℕ} {B : Fin 3 → Fin nV} (hB : Injective B) (x : Z3) (w : Fin nV) :
    lpt B x w = if B 0 = w then x 0 else if B 1 = w then x 1 else if B 2 = w then x 2 else 0 := by
  have h01 : B 0 ≠ B 1 := fun h => absurd (hB h) (by decide)
  have h02 : B 0 ≠ B 2 := fun h => absurd (hB h) (by decide)
  have h12 : B 1 ≠ B 2 := fun h => absurd (hB h) (by decide)
  simp only [lpt, Fin.sum_univ_three]
  split_ifs <;> simp_all

lemma lpt_smul {nV : ℕ} (B : Fin 3 → Fin nV) (m : ℤ) (y : Z3) : lpt B (m • y) = m • lpt B y := by
  funext w; simp [lpt, Finset.mul_sum, mul_ite]

lemma lpt_perm {nV : ℕ} (O : Fin 3 → Fin nV) (π ρ : Fin 3 → Fin 3) (h1 : ∀ i, π (ρ i) = i) (h2 : ∀ i, ρ (π i) = i)
    (y : Z3) : lpt (fun i => O (π i)) y = lpt O (fun i => y (ρ i)) := by
  funext v
  simp only [lpt]
  exact Fintype.sum_equiv ⟨π, ρ, h2, h1⟩ _ _ (fun i => by simp [h2])

lemma sum_lpt {nV : ℕ} {A : Fin 3 → Fin nV} (hA : Injective A) (c : Z3) (G : ℤ → Fin nV → ℤ)
    (hG : ∀ v, G 0 v = 0) : ∑ v, G (lpt A c v) v = ∑ i, G (c i) (A i) := by
  rw [← Finset.sum_subset (subset_univ (univ.image A)) (fun v _ hv => by
    rw [lpt_out (fun i h => hv (mem_image.2 ⟨i, mem_univ _, h⟩)), hG]),
    Finset.sum_image (fun i _ j _ h => hA h)]
  exact Finset.sum_congr rfl fun i _ => by rw [lpt_self hA]

/-- Two graphs on corner sets are isomorphic when a point map, injective on the points, carries one vertex set onto
the other. -/
theorem iso_of_map {nV N : ℕ} (L : Fin N → Fin 3 → Fin nV) (m : ℕ) {P : Finset (Fin 12 → ℤ) → Prop}
    (G : SimpleGraph {S // P S}) (hG : ∀ S T, G.Adj S T ↔ S ≠ T ∧ ShareSide S.1 T.1)
    (Ψ : (Fin nV → ℤ) → (Fin 12 → ℤ))
    (hinj : ∀ S ∈ gcVerts L m, ∀ T ∈ gcVerts L m, ∀ x ∈ S, ∀ y ∈ T, Ψ x = Ψ y → x = y)
    (h1 : ∀ S ∈ gcVerts L m, P (S.image Ψ)) (h2 : ∀ S', P S' → ∃ S ∈ gcVerts L m, S.image Ψ = S') :
    Nonempty (gcGraph L m ≃g G) := by
  classical
  have key : ∀ S ∈ gcVerts L m, ∀ T ∈ gcVerts L m, ∀ x ∈ S, Ψ x ∈ T.image Ψ → x ∈ T := by
    intro S hS T hT x hx h
    obtain ⟨y, hy, e⟩ := mem_image.1 h
    rwa [hinj S hS T hT x hx y hy e.symm]
  let f : gcVerts L m → {S // P S} := fun S => ⟨S.1.image Ψ, h1 S.1 S.2⟩
  have finj : Injective f := by
    intro S T h
    have h' : S.1.image Ψ = T.1.image Ψ := congrArg Subtype.val h
    apply Subtype.ext
    ext x
    exact ⟨fun hx => key _ S.2 _ T.2 x hx (by rw [← h']; exact mem_image_of_mem Ψ hx),
      fun hx => key _ T.2 _ S.2 x hx (by rw [h']; exact mem_image_of_mem Ψ hx)⟩
  have fsurj : Surjective f := fun S' => by
    obtain ⟨S, hS, e⟩ := h2 S'.1 S'.2
    exact ⟨⟨S, hS⟩, Subtype.ext e⟩
  refine ⟨⟨Equiv.ofBijective f ⟨finj, fsurj⟩, ?_⟩⟩
  intro S T
  rw [hG]
  show (f S ≠ f T ∧ ShareSide (S.1.image Ψ) (T.1.image Ψ)) ↔ (S ≠ T ∧ ShareSide S.1 T.1)
  refine and_congr finj.ne_iff ⟨?_, ?_⟩
  · rintro ⟨p, hp, q, hq, hpq, hpT, hqT⟩
    obtain ⟨p0, hp0, rfl⟩ := mem_image.1 hp
    obtain ⟨q0, hq0, rfl⟩ := mem_image.1 hq
    exact ⟨p0, hp0, q0, hq0, fun e => hpq (e ▸ rfl), key _ S.2 _ T.2 _ hp0 hpT, key _ S.2 _ T.2 _ hq0 hqT⟩
  · rintro ⟨p, hp, q, hq, hpq, hpT, hqT⟩
    exact ⟨Ψ p, mem_image_of_mem Ψ hp, Ψ q, mem_image_of_mem Ψ hq, fun e => hpq (hinj _ S.2 _ S.2 p hp q hq e),
      mem_image_of_mem Ψ hpT, mem_image_of_mem Ψ hqT⟩

lemma pos_mul_iff {m : ℤ} (hm : 0 < m) (u : ℤ) : 0 ≤ m * u ↔ 0 ≤ u :=
  ⟨fun h => by by_contra hu; push_neg at hu; linarith [mul_neg_of_pos_of_neg hm hu], fun h => mul_nonneg hm.le h⟩

lemma neg_mul_iff {m : ℤ} (hm : 0 < m) (u : ℤ) : m * u < 0 ↔ u < 0 := by
  rw [← not_le, pos_mul_iff hm, not_le]

lemma le_mul_iff' {m : ℤ} (hm : 0 < m) (u v : ℤ) : m * u ≤ m * v ↔ u ≤ v :=
  ⟨fun h => le_of_mul_le_mul_left h hm, fun h => mul_le_mul_of_nonneg_left h hm.le⟩

/-! ## Class (m, 0): GC(m, 0) of C20 -/

lemma ones3_apply (i : Fin 3) : ones3 i = 1 := rfl


lemma inFace3_m0 {m : ℤ} (hm : 0 < m) (x y : ℤ) :
    inFace3 m 0 x y = true ↔ 0 ≤ x ∧ 0 ≤ y ∧ x + y ≤ 3 * m := by
  have e1 : x * (m + 0) + y * 0 = m * x := by ring
  have e2 : y * m - x * 0 = m * y := by ring
  have e3 : m * x + m * y = m * (x + y) := by ring
  have e4 : 3 * (m * m + m * 0 + 0 * 0) = m * (3 * m) := by ring
  simp only [inFace3, e1, e2, e3, e4, Bool.and_eq_true, decide_eq_true_eq, pos_mul_iff hm, le_mul_iff' hm, and_assoc]

lemma coxPt_m0 {m : ℤ} (hm : 0 < m) (O : Fin 3 → Fin 12) {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b ≤ m) :
    coxPt m 0 O a b = some (m • lpt O ![m - a - b, a, b]) := by
  have e1 : a * (m + 0) + b * 0 = m * a := by ring
  have e2 : b * m - a * 0 = m * b := by ring
  have e3 : m * m + m * 0 + 0 * 0 - m * a - m * b = m * (m - a - b) := by ring
  simp only [coxPt, e1, e2, e3]
  rw [if_pos ⟨mul_nonneg hm.le ha, mul_nonneg hm.le hb, mul_nonneg hm.le (by linarith)⟩, ← lpt_smul]
  congr 2
  funext i; fin_cases i <;> simp

/-- Barycentric coordinates in the order of `icoL` from those in the order of `icoO`. -/
def oflip (t : Fin 20) (v : Z3) : Z3 := if icoO t = icoL t then v else ![v 0, v 2, v 1]

lemma icoO_lpt (t : Fin 20) (v : Z3) : lpt (icoO t) v = lpt (icoL t) (oflip t v) := by
  unfold oflip
  split_ifs with h
  · rw [h]
  · have hO : icoO t = ![icoL t 0, icoL t 2, icoL t 1] := by
      unfold icoO at h ⊢; split_ifs at h ⊢; exact absurd rfl h; rfl
    rw [hO]; funext w; simp only [lpt, Fin.sum_univ_three]; simp; ac_rfl

lemma oflip_val (t : Fin 20) (v : Z3) :
    oflip t v 0 = v 0 ∧ ((oflip t v 1 = v 1 ∧ oflip t v 2 = v 2) ∨ (oflip t v 1 = v 2 ∧ oflip t v 2 = v 1)) := by
  unfold oflip; split_ifs <;> simp

lemma oflip_oflip (t : Fin 20) (v : Z3) : oflip t (oflip t v) = v := by
  unfold oflip; split_ifs
  · rfl
  · funext i; fin_cases i <;> simp

lemma tri0_up {m : ℤ} (hm : 0 < m) (t : Fin 20) {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b + 1 ≤ m) :
    coxTri m 0 (icoO t) (a, b) (a + 1, b) (a, b + 1) =
      some ((smallTri (icoL t) (Sum.inl (oflip t ![m - 1 - a - b, a, b]))).image (m • ·)) := by
  simp only [coxTri, coxPt_m0 hm _ ha hb (by omega), coxPt_m0 hm _ (by omega : (0 : ℤ) ≤ a + 1) hb (by omega), coxPt_m0 hm _ ha (by omega : (0 : ℤ) ≤ b + 1) (by omega),
    icoO_lpt, smallTri, image_image, image_fin3, image_insert, image_singleton, comp_apply]
  unfold oflip
  split_ifs
  · have q0 : lpt (icoL t) ![m - a - b, a, b] = lpt (icoL t) (tcorner (Sum.inl ![m - 1 - a - b, a, b]) 0) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q1 : lpt (icoL t) ![m - (a + 1) - b, (a + 1), b] = lpt (icoL t) (tcorner (Sum.inl ![m - 1 - a - b, a, b]) 1) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q2 : lpt (icoL t) ![m - a - (b + 1), a, (b + 1)] = lpt (icoL t) (tcorner (Sum.inl ![m - 1 - a - b, a, b]) 2) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    rw [q0, q1, q2]
    all_goals (congr 1; ext x; simp only [mem_insert, mem_singleton]; tauto)
  · have q0 : lpt (icoL t) ![![m - a - b, a, b] 0, ![m - a - b, a, b] 2, ![m - a - b, a, b] 1] = lpt (icoL t) (tcorner (Sum.inl ![![m - 1 - a - b, a, b] 0, ![m - 1 - a - b, a, b] 2, ![m - 1 - a - b, a, b] 1]) 0) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q1 : lpt (icoL t) ![![m - (a + 1) - b, (a + 1), b] 0, ![m - (a + 1) - b, (a + 1), b] 2, ![m - (a + 1) - b, (a + 1), b] 1] = lpt (icoL t) (tcorner (Sum.inl ![![m - 1 - a - b, a, b] 0, ![m - 1 - a - b, a, b] 2, ![m - 1 - a - b, a, b] 1]) 2) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q2 : lpt (icoL t) ![![m - a - (b + 1), a, (b + 1)] 0, ![m - a - (b + 1), a, (b + 1)] 2, ![m - a - (b + 1), a, (b + 1)] 1] = lpt (icoL t) (tcorner (Sum.inl ![![m - 1 - a - b, a, b] 0, ![m - 1 - a - b, a, b] 2, ![m - 1 - a - b, a, b] 1]) 1) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    rw [q0, q1, q2]
    all_goals (congr 1; ext x; simp only [mem_insert, mem_singleton]; tauto)

lemma tri0_down {m : ℤ} (hm : 0 < m) (t : Fin 20) {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b + 2 ≤ m) :
    coxTri m 0 (icoO t) (a + 1, b) (a, b + 1) (a + 1, b + 1) =
      some ((smallTri (icoL t) (Sum.inr (oflip t ![m - 2 - a - b, a, b]))).image (m • ·)) := by
  simp only [coxTri, coxPt_m0 hm _ (by omega : (0 : ℤ) ≤ a + 1) hb (by omega), coxPt_m0 hm _ ha (by omega : (0 : ℤ) ≤ b + 1) (by omega), coxPt_m0 hm _ (by omega : (0 : ℤ) ≤ a + 1) (by omega : (0 : ℤ) ≤ b + 1) (by omega),
    icoO_lpt, smallTri, image_image, image_fin3, image_insert, image_singleton, comp_apply]
  unfold oflip
  split_ifs
  · have q0 : lpt (icoL t) ![m - (a + 1) - b, (a + 1), b] = lpt (icoL t) (tcorner (Sum.inr ![m - 2 - a - b, a, b]) 2) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q1 : lpt (icoL t) ![m - a - (b + 1), a, (b + 1)] = lpt (icoL t) (tcorner (Sum.inr ![m - 2 - a - b, a, b]) 1) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q2 : lpt (icoL t) ![m - (a + 1) - (b + 1), (a + 1), (b + 1)] = lpt (icoL t) (tcorner (Sum.inr ![m - 2 - a - b, a, b]) 0) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    rw [q0, q1, q2]
    all_goals (congr 1; ext x; simp only [mem_insert, mem_singleton]; tauto)
  · have q0 : lpt (icoL t) ![![m - (a + 1) - b, (a + 1), b] 0, ![m - (a + 1) - b, (a + 1), b] 2, ![m - (a + 1) - b, (a + 1), b] 1] = lpt (icoL t) (tcorner (Sum.inr ![![m - 2 - a - b, a, b] 0, ![m - 2 - a - b, a, b] 2, ![m - 2 - a - b, a, b] 1]) 1) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q1 : lpt (icoL t) ![![m - a - (b + 1), a, (b + 1)] 0, ![m - a - (b + 1), a, (b + 1)] 2, ![m - a - (b + 1), a, (b + 1)] 1] = lpt (icoL t) (tcorner (Sum.inr ![![m - 2 - a - b, a, b] 0, ![m - 2 - a - b, a, b] 2, ![m - 2 - a - b, a, b] 1]) 2) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    have q2 : lpt (icoL t) ![![m - (a + 1) - (b + 1), (a + 1), (b + 1)] 0, ![m - (a + 1) - (b + 1), (a + 1), (b + 1)] 2, ![m - (a + 1) - (b + 1), (a + 1), (b + 1)] 1] = lpt (icoL t) (tcorner (Sum.inr ![![m - 2 - a - b, a, b] 0, ![m - 2 - a - b, a, b] 2, ![m - 2 - a - b, a, b] 1]) 0) := by
      congr 1; funext i; fin_cases i <;> simp [tcorner, eIdx, ones3, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring
    rw [q0, q1, q2]
    all_goals (congr 1; ext x; simp only [mem_insert, mem_singleton]; tauto)

/-- **GC(m, 0) of C20 is GP(m, 0)**, for every `m ≥ 1`: the class-`(m, 0)` network of the icosahedron build's labels
is isomorphic to the dual graph of Coxeter's class-`(m, 0)` net. -/
theorem gc_GP_ico (d : ℕ) : Nonempty (gcGraph icoL (d + 1) ≃g coxGraph ((d : ℤ) + 1) 0) := by
  have hm : (0 : ℤ) < (d : ℤ) + 1 := by omega
  refine iso_of_map icoL (d + 1) (coxGraph ((d : ℤ) + 1) 0) (fun _ _ => Iff.rfl) (fun p => ((d : ℤ) + 1) • p)
    (fun S _ T _ x _ y _ h => funext fun z => mul_left_cancel₀ hm.ne' (congrFun h z)) ?_ ?_
  · intro S hS
    obtain ⟨⟨t, X⟩, hP, rfl⟩ := mem_image.1 hS
    rw [Nat.add_sub_cancel, mem_skinMembers] at hP
    refine ⟨t, ?_⟩
    rcases X with n | n
    · obtain ⟨⟨n0, n1, n2⟩, hs⟩ := hP
      simp only [isum] at hs
      obtain ⟨v0, v12⟩ := oflip_val t n
      refine ⟨oflip t n 1, oflip t n 2, Or.inl ⟨?_, ?_⟩⟩
      · rw [inFace3_m0 hm]; rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega
      · rw [tri0_up hm t (by rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega)
          (by rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega) (by rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega)]
        congr 4
        conv_rhs => rw [← oflip_oflip t n]
        congr 1
        funext i; fin_cases i <;> simp [v0] <;> rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega
    · obtain ⟨⟨n0, n1, n2⟩, hs⟩ := hP
      simp only [isum] at hs
      obtain ⟨v0, v12⟩ := oflip_val t n
      refine ⟨oflip t n 1, oflip t n 2, Or.inr ⟨?_, ?_⟩⟩
      · rw [inFace3_m0 hm]; rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega
      · rw [tri0_down hm t (by rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega)
          (by rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega) (by rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega)]
        congr 4
        conv_rhs => rw [← oflip_oflip t n]
        congr 1
        funext i; fin_cases i <;> simp [v0] <;> rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega
  · rintro S' ⟨f, a, b, ⟨hin, hS⟩ | ⟨hin, hS⟩⟩
    · rw [inFace3_m0 hm] at hin
      rw [tri0_up hm f (by omega) (by omega) (by omega), Option.some.injEq] at hS
      refine ⟨_, mem_image.2 ⟨(f, Sum.inl (oflip f ![(d : ℤ) + 1 - 1 - a - b, a, b])), ?_, rfl⟩, hS⟩
      rw [Nat.add_sub_cancel, mem_skinMembers]
      obtain ⟨v0, v12⟩ := oflip_val f ![(d : ℤ) + 1 - 1 - a - b, a, b]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
        Matrix.tail_cons] at v0 v12
      refine ⟨⟨?_, ?_, ?_⟩, ?_⟩ <;> (try simp only [isum]) <;> rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega
    · rw [inFace3_m0 hm] at hin
      rw [tri0_down hm f (by omega) (by omega) (by omega), Option.some.injEq] at hS
      refine ⟨_, mem_image.2 ⟨(f, Sum.inr (oflip f ![(d : ℤ) + 1 - 2 - a - b, a, b])), ?_, rfl⟩, hS⟩
      rw [Nat.add_sub_cancel, mem_skinMembers]
      obtain ⟨v0, v12⟩ := oflip_val f ![(d : ℤ) + 1 - 2 - a - b, a, b]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
        Matrix.tail_cons] at v0 v12
      refine ⟨⟨?_, ?_, ?_⟩, ?_⟩ <;> (try simp only [isum]) <;> rcases v12 with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega

/-! ## Class (m, m): GC(m, 0) of C60 -/

/-- Lattice point `a + b τ` in the coordinates `(U, S, R) / m` of class `(m, m)`. -/
def chi (m a b : ℤ) : Z3 := ![3 * m - a - 2 * b, 2 * a + b, b - a]

/-- `coxPt` of class `(m, m)` divided by `m`. -/
def ptU (O : Fin 3 → Fin 12) (y : Z3) : Option (Fin 12 → ℤ) :=
  if 0 ≤ y 1 ∧ 0 ≤ y 2 ∧ 0 ≤ y 0 then some (lpt O y)
  else if y 1 < 0 ∧ 0 ≤ y 2 + y 1 ∧ 0 ≤ y 0 + y 1 then
    some (lpt ![O 0, O 2, oth (O 0) (O 2) (O 1)] ![y 0 + y 1, y 2 + y 1, -y 1])
  else if y 2 < 0 ∧ 0 ≤ y 0 + y 2 ∧ 0 ≤ y 1 + y 2 then
    some (lpt ![O 0, O 1, oth (O 0) (O 1) (O 2)] ![y 0 + y 2, y 1 + y 2, -y 2])
  else if y 0 < 0 ∧ 0 ≤ y 0 + y 1 ∧ 0 ≤ y 0 + y 2 then
    some (lpt ![O 1, O 2, oth (O 1) (O 2) (O 0)] ![y 0 + y 1, y 0 + y 2, -y 0])
  else none

lemma coxPt_mm {m : ℤ} (hm : 0 < m) (O : Fin 3 → Fin 12) (a b : ℤ) :
    coxPt m m O a b = (ptU O (chi m a b)).map (m • ·) := by
  have e1 : a * (m + m) + b * m = m * (2 * a + b) := by ring
  have e2 : b * m - a * m = m * (b - a) := by ring
  have e3 : m * (3 * m - a - 2 * b + (b - a)) - m * (b - a) = m * (3 * m - a - 2 * b) := by ring
  have e4 : m * (b - a) + m * (2 * a + b) = m * ((b - a) + (2 * a + b)) := by ring
  have e5 : m * m + m * m + m * m - m * (b - a) = m * ((3 * m - a - 2 * b) + (2 * a + b)) := by ring
  have e6 : m * m + m * m + m * m - m * (2 * a + b) = m * ((3 * m - a - 2 * b) + (b - a)) := by ring
  have e7 : m * (2 * a + b) + m * (b - a) = m * ((2 * a + b) + (b - a)) := by ring
  have c0 : chi m a b 0 = 3 * m - a - 2 * b := rfl
  have c1 : chi m a b 1 = 2 * a + b := rfl
  have c2 : chi m a b 2 = b - a := rfl
  simp only [coxPt, ptU, e1, e2, e3, e4, e5, e6, e7, c0, c1, c2, pos_mul_iff hm, neg_mul_iff hm]
  split_ifs <;> simp only [Option.map_some, Option.map_none] <;> rw [← lpt_smul] <;> congr 2 <;>
    funext i <;> fin_cases i <;> simp [chi] <;> ring

lemma inFace3_mm {m : ℤ} (hm : 0 < m) (x y : ℤ) :
    inFace3 m m x y = true ↔ 0 ≤ 2 * x + y ∧ 0 ≤ y - x ∧ x + 2 * y ≤ 9 * m := by
  have e1 : x * (m + m) + y * m = m * (2 * x + y) := by ring
  have e2 : y * m - x * m = m * (y - x) := by ring
  have e3 : m * (2 * x + y) + m * (y - x) = m * (x + 2 * y) := by ring
  have e4 : 3 * (m * m + m * m + m * m) = m * (9 * m) := by ring
  simp only [inFace3, e1, e2, e3, e4, Bool.and_eq_true, decide_eq_true_eq, pos_mul_iff hm, le_mul_iff' hm, and_assoc]

/-- The point with face coordinates `y` (corners `B`; the third coordinate may be negative: unfold across `B 0 B 1`). -/
def cornerVal (B : Fin 3 → Fin 12) (y : Z3) : Fin 12 → ℤ :=
  if 0 ≤ y 2 then lpt B y else lpt ![B 0, B 1, oth (B 0) (B 1) (B 2)] ![y 0 + y 2, y 1 + y 2, -y 2]

lemma lpt3 {nV : ℕ} (p q r : Fin nV) (a b c : ℤ) : lpt ![p, q, r] ![a, b, c] =
    fun w => (if p = w then a else 0) + (if q = w then b else 0) + (if r = w then c else 0) := by
  funext w; simp only [lpt, Fin.sum_univ_three]; rfl

lemma pm_pinv : ∀ k : Fin 6, ∀ i : Fin 3, pm k (pinv k i) = i ∧ pinv k (pm k i) = i := by decide

lemma corner (O : Fin 3 → Fin 12) (hsym : ∀ i j l, oth (O i) (O j) (O l) = oth (O j) (O i) (O l)) (k : Fin 6)
    (y : Z3) (h0 : 0 ≤ y 0) (h1 : 0 ≤ y 1) (h02 : 0 ≤ y 0 + y 2) (h12 : 0 ≤ y 1 + y 2) :
    ptU O (fun i => y (pinv k i)) = some (cornerVal (fun i => O (pm k i)) y) := by
  by_cases hy : 0 ≤ y 2
  · have hall : ∀ i, 0 ≤ y (pinv k i) := fun i => by
      rcases fin3_cases (pinv k i) with h | h | h <;> rw [h] <;> assumption
    rw [ptU, if_pos ⟨hall 1, hall 2, hall 0⟩, cornerVal, if_pos hy,
      lpt_perm O (pm k) (pinv k) (fun i => (pm_pinv k i).1) (fun i => (pm_pinv k i).2)]
  · push_neg at hy
    rw [cornerVal, if_neg (not_le.2 hy)]
    have s10 := hsym 1 0 2
    have s20 := hsym 2 0 1
    have s21 := hsym 2 1 0
    obtain rfl | rfl | rfl | rfl | rfl | rfl : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 := by
      revert k; decide
    all_goals simp only [ptU, pinv, pm]
    all_goals simp <;> split_ifs <;> (try omega) <;> (try rfl) <;>
      (simp only [Option.some.injEq, lpt3, s10, s20, s21]; funext w; split_ifs <;> ring)

/-- Corner coordinates of a triangle of the dodecahedron build (corners `n`) in the half's face. -/
def chartx (c : Z3) : Z3 := ![3 * c 0 + c 1 + 2 * c 2, c 1 + 2 * c 2, c 1 - c 2]
def tkap (Y : Tile) : Z3 := Sum.elim (fun n => chartx n + ![2, 1, 0]) (fun n => chartx n + ![4, 2, 0]) Y
def tsg (Y : Tile) : ℤ := Sum.elim (fun _ => 1) (fun _ => -1) Y
def sideOK (Y : Tile) : Prop := Sum.elim (fun n => n 2 ≤ n 1) (fun n => n 2 ≤ n 1) Y

lemma tile_chart (Y : Tile) (i : Fin 3) : chartx (tcorner Y i) = tkap Y + tsg Y • Wv (tu i) := by
  rcases Y with n | n <;> funext j <;> fin_cases i <;> fin_cases j <;>
    simp [chartx, tkap, tsg, tcorner, Wv, tu, eIdx, ones3_apply, Matrix.vecHead, Matrix.vecTail] <;> ring

lemma W_f : ∀ k : Fin 6, ∀ j : Fin 3, ∃ j' : Fin 3, ∀ t, Wv j (pm k t) = psg k * Wv j' t := by decide
lemma W_b : ∀ k : Fin 6, ∀ j' : Fin 3, ∃ j : Fin 3, ∀ t, Wv j (pm k t) = psg k * Wv j' t := by decide
lemma psg_cases : ∀ k : Fin 6, psg k = 1 ∨ psg k = -1 := by decide
lemma tu_tu : ∀ i : Fin 3, tu (tu i) = i := by decide

lemma chartx_ok {c : Z3} (hc : nonneg c) :
    0 ≤ chartx c 0 ∧ 0 ≤ chartx c 1 ∧ 0 ≤ chartx c 0 + chartx c 2 ∧ 0 ≤ chartx c 1 + chartx c 2 := by
  obtain ⟨h0, h1, h2⟩ := hc
  simp only [chartx]; simp; omega

/-- The corners of a triangle in a half, read in the coordinates of the face's own corner order. -/
lemma core_pt (O : Fin 3 → Fin 12) (k : Fin 6) (Y : Tile) (j j' : Fin 3)
    (hj : ∀ t, Wv j (pm k t) = psg k * Wv j' t) :
    (fun t => tkap Y (pinv k t)) + (tsg Y * psg k) • Wv j = fun t => chartx (tcorner Y (tu j')) (pinv k t) := by
  funext t
  have e := hj (pinv k t)
  rw [(pm_pinv k t).1] at e
  rw [tile_chart, tu_tu]
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, e]
  rcases psg_cases k with h | h <;> rw [h] <;> ring

lemma core_f (O : Fin 3 → Fin 12) (hsym : ∀ i j l, oth (O i) (O j) (O l) = oth (O j) (O i) (O l)) (k : Fin 6)
    (Y : Tile) (hc : ∀ i, nonneg (tcorner Y i)) (j : Fin 3) :
    ∃ i, ptU O ((fun t => tkap Y (pinv k t)) + (tsg Y * psg k) • Wv j) =
      some (cornerVal (fun t => O (pm k t)) (chartx (tcorner Y i))) := by
  obtain ⟨j', hj⟩ := W_f k j
  obtain ⟨a0, a1, a02, a12⟩ := chartx_ok (hc (tu j'))
  exact ⟨tu j', by rw [core_pt O k Y j j' hj]; exact corner O hsym k _ a0 a1 a02 a12⟩

lemma core_b (O : Fin 3 → Fin 12) (hsym : ∀ i j l, oth (O i) (O j) (O l) = oth (O j) (O i) (O l)) (k : Fin 6)
    (Y : Tile) (hc : ∀ i, nonneg (tcorner Y i)) (i : Fin 3) :
    ∃ j, ptU O ((fun t => tkap Y (pinv k t)) + (tsg Y * psg k) • Wv j) =
      some (cornerVal (fun t => O (pm k t)) (chartx (tcorner Y i))) := by
  obtain ⟨j, hj⟩ := W_b k (tu i)
  obtain ⟨a0, a1, a02, a12⟩ := chartx_ok (hc i)
  refine ⟨j, ?_⟩
  rw [core_pt O k Y j (tu i) hj, tu_tu]
  exact corner O hsym k _ a0 a1 a02 a12

def kU (m a b : ℤ) : Z3 := ![3 * m - a - 2 * b - 1, 2 * a + b + 1, b - a]
def kD (m a b : ℤ) : Z3 := ![3 * m - a - 2 * b - 2, 2 * a + b + 2, b - a]

lemma coxTri_up {m : ℤ} (hm : 0 < m) (O : Fin 3 → Fin 12) (a b : ℤ) (V : Fin 3 → Fin 12 → ℤ)
    (hV : ∀ j, ptU O (kU m a b + (1 : ℤ) • Wv j) = some (V j)) :
    coxTri m m O (a, b) (a + 1, b) (a, b + 1) = some (univ.image fun j => m • V j) := by
  have q0 : chi m a b = kU m a b + (1 : ℤ) • Wv 0 := by
    funext i; fin_cases i <;> simp [chi, kU, Wv] <;> ring
  have q1 : chi m (a + 1) b = kU m a b + (1 : ℤ) • Wv 1 := by
    funext i; fin_cases i <;> simp [chi, kU, Wv] <;> ring
  have q2 : chi m a (b + 1) = kU m a b + (1 : ℤ) • Wv 2 := by
    funext i; fin_cases i <;> simp [chi, kU, Wv] <;> ring
  simp only [coxTri, coxPt_mm hm, q0, q1, q2, hV, Option.map_some, image_fin3]

lemma coxTri_down {m : ℤ} (hm : 0 < m) (O : Fin 3 → Fin 12) (a b : ℤ) (V : Fin 3 → Fin 12 → ℤ)
    (hV : ∀ j, ptU O (kD m a b + (-1 : ℤ) • Wv j) = some (V j)) :
    coxTri m m O (a + 1, b) (a, b + 1) (a + 1, b + 1) = some (univ.image fun j => m • V j) := by
  have q0 : chi m (a + 1) b = kD m a b + (-1 : ℤ) • Wv 2 := by
    funext i; fin_cases i <;> simp [chi, kD, Wv] <;> ring
  have q1 : chi m a (b + 1) = kD m a b + (-1 : ℤ) • Wv 1 := by
    funext i; fin_cases i <;> simp [chi, kD, Wv] <;> ring
  have q2 : chi m (a + 1) (b + 1) = kD m a b + (-1 : ℤ) • Wv 0 := by
    funext i; fin_cases i <;> simp [chi, kD, Wv] <;> ring
  simp only [coxTri, coxPt_mm hm, q0, q1, q2, hV, Option.map_some, image_fin3]
  congr 1; ext x; simp only [mem_insert, mem_singleton]; tauto

/-! ### The point map and its left inverse -/

def inF (f : Fin 20) (z : Fin 12) : ℤ := if z ∈ List.ofFn (icoL f) then 1 else 0
def wt (l : Fin 32) (z : Fin 12) : ℤ := if 20 ≤ l.val then (if vx l = z then 3 else 0) else inF (fc l) z
def cw (l l' : Fin 32) (z : Fin 12) : ℤ :=
  if l.val < l'.val ∧ l'.val < 20 then
    inF (fc l) z * inF (fc l') z - inF (fc l) z * (1 - inF (fc l') z) - inF (fc l') z * (1 - inF (fc l) z)
  else 0
/-- Points of the dodecahedron build's labels ↦ points on the icosahedron (scaled by 3): linear on each half. -/
def Ψ1 (p : Fin 32 → ℤ) : Fin 12 → ℤ := fun z => ∑ l, p l * wt l z + ∑ l, ∑ l', min (p l) (p l') * cw l l' z
def Ψm (m : ℤ) (p : Fin 32 → ℤ) : Fin 12 → ℤ := m • Ψ1 p

def mxo (q : Fin 12 → ℤ) (W : List (Fin 12)) : ℤ := (((univ.filter fun z => z ∉ W).sup fun z => (q z).toNat : ℕ) : ℤ)
/-- The left inverse of `Ψ1` on points of the build. -/
def Θ1 (q : Fin 12 → ℤ) (l : Fin 32) : ℤ :=
  if 20 ≤ l.val then max 0 (q (vx l) - mxo q [vx l]) / 3
  else max 0 (q (icoL (fc l) 0) + q (icoL (fc l) 1) + q (icoL (fc l) 2)
      - max (q (icoL (fc l) 0)) (max (q (icoL (fc l) 1)) (q (icoL (fc l) 2)))
      + min (q (icoL (fc l) 0)) (min (q (icoL (fc l) 1)) (q (icoL (fc l) 2))) - mxo q (List.ofFn (icoL (fc l)))) / 3

lemma mxo_ge {q : Fin 12 → ℤ} {W : List (Fin 12)} {z : Fin 12} (hz : z ∉ W) (hq : 0 ≤ q z) : q z ≤ mxo q W := by
  unfold mxo
  have h : (q z).toNat ≤ (univ.filter fun z => z ∉ W).sup fun z => (q z).toNat :=
    Finset.le_sup (f := fun z => (q z).toNat) (by simp [hz])
  calc q z = (((q z).toNat : ℕ) : ℤ) := (Int.toNat_of_nonneg hq).symm
    _ ≤ _ := by exact_mod_cast h

lemma mxo_le {q : Fin 12 → ℤ} {W : List (Fin 12)} {M : ℤ} (hM : 0 ≤ M) (h : ∀ z, z ∉ W → q z ≤ M) :
    mxo q W ≤ M := by
  unfold mxo
  have h' : ((univ.filter fun z => z ∉ W).sup fun z => (q z).toNat) ≤ M.toNat :=
    Finset.sup_le fun z hz => Int.toNat_le_toNat (h z (by simpa using hz))
  calc _ ≤ ((M.toNat : ℕ) : ℤ) := by exact_mod_cast h'
    _ = M := Int.toNat_of_nonneg hM

lemma mxo_nn (q : Fin 12 → ℤ) (W : List (Fin 12)) : 0 ≤ mxo q W := by unfold mxo; positivity

lemma thF {B : Fin 3 → Fin 12} (hB : Injective B) {x : Z3} (h01 : x 1 ≤ x 0) (h12 : x 2 ≤ x 1) (h2 : 0 ≤ x 2)
    (z : Fin 12) : max 0 (lpt B x z - mxo (lpt B x) [z]) / 3 = if B 0 = z then (x 0 - x 1) / 3 else 0 := by
  have b01 : B 0 ≠ B 1 := fun h => absurd (hB h) (by decide)
  have hv := lpt_val hB x
  have nn : ∀ w, 0 ≤ lpt B x w := fun w => by rw [hv]; split_ifs <;> omega
  have le0 : ∀ w, lpt B x w ≤ x 0 := fun w => by rw [hv]; split_ifs <;> omega
  split_ifs with hz
  · subst hz
    have u : mxo (lpt B x) [B 0] ≤ x 1 := mxo_le (by omega) fun w hw => by
      simp only [List.mem_singleton] at hw
      rw [hv]; split_ifs with a <;> first | omega | exact absurd a.symm hw
    have l : x 1 ≤ mxo (lpt B x) [B 0] := by
      have := mxo_ge (q := lpt B x) (W := [B 0]) (z := B 1) (by simpa using b01.symm) (nn _)
      rwa [lpt_self hB] at this
    rw [lpt_self hB]; omega
  · have l : x 0 ≤ mxo (lpt B x) [z] := by
      have := mxo_ge (q := lpt B x) (W := [z]) (z := B 0) (by simpa using hz) (nn _)
      rwa [lpt_self hB] at this
    have := le0 z
    omega

lemma thV {B : Fin 3 → Fin 12} (hB : Injective B) {x : Z3} (h01 : x 1 ≤ x 0) (h12 : x 2 ≤ x 1) (h2 : 0 ≤ x 2)
    {g : Fin 3 → Fin 12} (hg : Injective g) :
    max 0 (lpt B x (g 0) + lpt B x (g 1) + lpt B x (g 2) - max (lpt B x (g 0)) (max (lpt B x (g 1)) (lpt B x (g 2)))
      + min (lpt B x (g 0)) (min (lpt B x (g 1)) (lpt B x (g 2))) - mxo (lpt B x) (List.ofFn g)) / 3 =
    if B 0 ∈ List.ofFn g ∧ B 1 ∈ List.ofFn g ∧ B 2 ∈ List.ofFn g then (x 1 + 2 * x 2) / 3
    else if B 0 ∈ List.ofFn g ∧ B 1 ∈ List.ofFn g ∧ B 2 ∉ List.ofFn g then (x 1 - x 2) / 3 else 0 := by
  have b01 : B 0 ≠ B 1 := fun h => absurd (hB h) (by decide)
  have b02 : B 0 ≠ B 2 := fun h => absurd (hB h) (by decide)
  have b12 : B 1 ≠ B 2 := fun h => absurd (hB h) (by decide)
  have g01 : g 0 ≠ g 1 := fun h => absurd (hg h) (by decide)
  have g02 : g 0 ≠ g 2 := fun h => absurd (hg h) (by decide)
  have g12 : g 1 ≠ g 2 := fun h => absurd (hg h) (by decide)
  have hv := lpt_val hB x
  have nn : ∀ w, 0 ≤ lpt B x w := fun w => by rw [hv]; split_ifs <;> omega
  have mem : ∀ v, v ∈ List.ofFn g ↔ (g 0 = v ∨ g 1 = v ∨ g 2 = v) := by
    intro v; rw [List.mem_ofFn]; constructor
    · rintro ⟨j, rfl⟩; fin_cases j <;> simp
    · rintro (h | h | h) <;> exact ⟨_, h⟩
  have lo : ∀ i, B i ∉ List.ofFn g → x i ≤ mxo (lpt B x) (List.ofFn g) := fun i hi => by
    have := mxo_ge hi (nn (B i)); rwa [lpt_self hB] at this
  have lo0 := lo 0
  have lo1 := lo 1
  have lo2 := lo 2
  have up : mxo (lpt B x) (List.ofFn g) ≤ max (if B 0 ∈ List.ofFn g then 0 else x 0)
      (max (if B 1 ∈ List.ofFn g then 0 else x 1) (if B 2 ∈ List.ofFn g then 0 else x 2)) := by
    apply mxo_le (by split_ifs <;> omega)
    intro w hw
    rw [hv]
    split_ifs with e0 e1 e2 <;> first | omega | (subst_vars; contradiction)
  have mo := mxo_nn (lpt B x) (List.ofFn g)
  have v0 : lpt B x (g 0) = if g 0 = B 0 then x 0 else if g 0 = B 1 then x 1 else if g 0 = B 2 then x 2 else 0 := by
    rw [hv]; simp only [eq_comm]
  have v1 : lpt B x (g 1) = if g 1 = B 0 then x 0 else if g 1 = B 1 then x 1 else if g 1 = B 2 then x 2 else 0 := by
    rw [hv]; simp only [eq_comm]
  have v2 : lpt B x (g 2) = if g 2 = B 0 then x 0 else if g 2 = B 1 then x 1 else if g 2 = B 2 then x 2 else 0 := by
    rw [hv]; simp only [eq_comm]
  generalize mxo (lpt B x) (List.ofFn g) = M at lo0 lo1 lo2 up mo ⊢
  generalize lpt B x (g 0) = q0 at v0 ⊢
  generalize lpt B x (g 1) = q1 at v1 ⊢
  generalize lpt B x (g 2) = q2 at v2 ⊢
  simp only [mem] at lo0 lo1 lo2 up ⊢
  have c : ∀ j, g j = B 0 ∨ g j = B 1 ∨ g j = B 2 ∨ (g j ≠ B 0 ∧ g j ≠ B 1 ∧ g j ≠ B 2) := fun j => by tauto
  rcases c 0 with e0 | e0 | e0 | e0 <;> rcases c 1 with e1 | e1 | e1 | e1 <;> rcases c 2 with e2 | e2 | e2 | e2 <;>
    simp only [e0, e1, e2, b01, b02, b12, b01.symm, b02.symm, b12.symm, ne_eq, eq_self_iff_true, not_false_eq_true, not_true_eq_false,
      ite_true, ite_false, true_or, or_true, false_or, or_false, and_true, true_and, and_false, false_and,
      not_or, not_and, imp_false, and_self, or_self, true_implies, false_implies] at v0 v1 v2 lo0 lo1 lo2 up g01 g02 g12 ⊢ <;> omega

/-! ### Data checks for the class-(m, m) proof (kernel-checked) -/

lemma D_E : ∀ s : Fin 60, ∀ σ : Fin 2, ∀ i, icoO (sf s σ) (pm (sk s σ) i) = pB s σ i := by decide +kernel
lemma D_F : ∀ f : Fin 20, ∀ k : Fin 6, ∀ i, pB (skF f k).1 (skF f k).2 i = icoO f (pm k i) := by decide +kernel
lemma D_sym : ∀ f : Fin 20, ∀ i j l : Fin 3,
    oth (icoO f i) (icoO f j) (icoO f l) = oth (icoO f j) (icoO f i) (icoO f l) := by decide +kernel
lemma D_inj : ∀ s : Fin 60, ∀ σ : Fin 2,
    Injective (pB s σ) ∧ Injective ![pB s σ 0, pB s σ 1, oth (pB s σ 0) (pB s σ 1) (pB s σ 2)] := by decide +kernel
lemma D_W : ∀ s : Fin 60, ∀ σ : Fin 2, ∀ z : Fin 12,
    wt (pA s σ 0) z = (if pB s σ 0 = z then 3 else 0) ∧
    wt (pA s σ 1) z = (if pB s σ 0 = z then 1 else 0) + (if pB s σ 1 = z then 1 else 0) + (if pB s σ 2 = z then 1 else 0) ∧
    wt (pA s σ 2) z = (if pB s σ 0 = z then 1 else 0) + (if pB s σ 1 = z then 1 else 0) +
      (if oth (pB s σ 0) (pB s σ 1) (pB s σ 2) = z then 1 else 0) ∧
    cw (pA s σ 1) (pA s σ 2) z + cw (pA s σ 2) (pA s σ 1) z = (if pB s σ 0 = z then 1 else 0) +
      (if pB s σ 1 = z then 1 else 0) - (if pB s σ 2 = z then 1 else 0) -
      (if oth (pB s σ 0) (pB s σ 1) (pB s σ 2) = z then 1 else 0) ∧
    ∀ i j : Fin 3, (i = 0 ∨ j = 0 ∨ i = j) → cw (pA s σ i) (pA s σ j) z = 0 := by decide +kernel
lemma D_lab1 : ∀ s : Fin 60, ∀ σ : Fin 2, ∀ l : Fin 32, 20 ≤ l.val → (vx l = pB s σ 0 ↔ l = pA s σ 0) := by
  decide +kernel
lemma D_lab2 : ∀ s : Fin 60, ∀ σ : Fin 2, ∀ l : Fin 32, l.val < 20 →
    ((pB s σ 0 ∈ List.ofFn (icoL (fc l)) ∧ pB s σ 1 ∈ List.ofFn (icoL (fc l)) ∧ pB s σ 2 ∈ List.ofFn (icoL (fc l))) ↔
      l = pA s σ 1) := by decide +kernel
lemma D_lab3 : ∀ s : Fin 60, ∀ σ : Fin 2, ∀ l : Fin 32, l.val < 20 →
    ((pB s σ 0 ∈ List.ofFn (icoL (fc l)) ∧ pB s σ 1 ∈ List.ofFn (icoL (fc l)) ∧ pB s σ 2 ∉ List.ofFn (icoL (fc l))) ↔
      l = pA s σ 2) := by decide +kernel
lemma D_lab4 : ∀ s : Fin 60, ∀ σ : Fin 2, 20 ≤ (pA s σ 0).val ∧ (pA s σ 1).val < 20 ∧ (pA s σ 2).val < 20 := by
  decide +kernel
lemma D_dist : ∀ s : Fin 60, ∀ σ : Fin 2, pB s σ 0 ≠ pB s σ 1 ∧ pB s σ 0 ≠ pB s σ 2 ∧ pB s σ 1 ≠ pB s σ 2 ∧
    oth (pB s σ 0) (pB s σ 1) (pB s σ 2) ≠ pB s σ 0 ∧ oth (pB s σ 0) (pB s σ 1) (pB s σ 2) ≠ pB s σ 1 ∧
    oth (pB s σ 0) (pB s σ 1) (pB s σ 2) ≠ pB s σ 2 := by decide +kernel

/-! ### The point map on the build's points, and its left inverse -/

lemma pA_inj (s : Fin 60) (σ : Fin 2) : Injective (pA s σ) :=
  (dod_labels.inj s).comp (by fin_cases σ <;> decide)

lemma psi_lpt (s : Fin 60) (σ : Fin 2) (c : Z3) (hc : nonneg c) :
    Ψ1 (lpt (pA s σ) c) = cornerVal (pB s σ) (chartx c) := by
  obtain ⟨c0, c1, c2⟩ := hc
  have hA := pA_inj s σ
  have nn : ∀ l, 0 ≤ lpt (pA s σ) c l := fun l => by rw [lpt_val hA]; split_ifs <;> omega
  have cn : ∀ j, 0 ≤ c j := fun j => by rcases fin3_cases j with h | h | h <;> rw [h] <;> assumption
  funext z
  have e1 := sum_lpt hA c (fun x l => x * wt l z) (fun _ => zero_mul _)
  have e2 : ∀ l, ∑ l', min (lpt (pA s σ) c l) (lpt (pA s σ) c l') * cw l l' z =
      ∑ j, min (lpt (pA s σ) c l) (c j) * cw l (pA s σ j) z := fun l =>
    sum_lpt hA c (fun x l' => min (lpt (pA s σ) c l) x * cw l l' z) (fun _ => by rw [min_eq_right (nn l), zero_mul])
  have e3 := sum_lpt hA c (fun x l => ∑ j, min x (c j) * cw l (pA s σ j) z)
    (fun l => Finset.sum_eq_zero fun j _ => by rw [min_eq_left (cn j), zero_mul])
  beta_reduce at e1 e3
  simp only [Ψ1, e1, e2]
  rw [e3]
  simp only [Fin.sum_univ_three]
  obtain ⟨w0, w1, w2, wc, wz⟩ := D_W s σ z
  rw [wz 0 0 (by simp), wz 0 1 (by simp), wz 0 2 (by simp), wz 1 0 (by simp), wz 2 0 (by simp), wz 1 1 (by simp),
    wz 2 2 (by simp), w0, w1, w2, min_comm (c 2) (c 1)]
  have hC : cw (pA s σ 2) (pA s σ 1) z = ((if pB s σ 0 = z then 1 else 0) + (if pB s σ 1 = z then 1 else 0) -
      (if pB s σ 2 = z then 1 else 0) - (if oth (pB s σ 0) (pB s σ 1) (pB s σ 2) = z then 1 else 0)) -
      cw (pA s σ 1) (pA s σ 2) z := by rw [← wc]; ring
  rw [hC]
  obtain ⟨hB, hB'⟩ := D_inj s σ
  obtain ⟨b01, b02, b12, z0, z1, z2⟩ := D_dist s σ
  have ex : chartx c 0 = 3 * c 0 + c 1 + 2 * c 2 ∧ chartx c 1 = c 1 + 2 * c 2 ∧ chartx c 2 = c 1 - c 2 := by
    simp [chartx]
  by_cases x2 : 0 ≤ chartx c 2
  on_goal 1 => rw [cornerVal, if_pos x2, lpt_val hB]
  on_goal 2 => rw [cornerVal, if_neg x2, lpt3]
  all_goals
    simp only [ex.1, ex.2.1, ex.2.2] at x2 ⊢
    generalize oth (pB s σ 0) (pB s σ 1) (pB s σ 2) = Z at z0 z1 z2 ⊢
    generalize cw (pA s σ 1) (pA s σ 2) z = C
    have hz : z = pB s σ 0 ∨ z = pB s σ 1 ∨ z = pB s σ 2 ∨ z = Z ∨
        (pB s σ 0 ≠ z ∧ pB s σ 1 ≠ z ∧ pB s σ 2 ≠ z ∧ Z ≠ z) := by
      by_cases h0 : z = pB s σ 0
      · exact Or.inl h0
      by_cases h1 : z = pB s σ 1
      · exact Or.inr (Or.inl h1)
      by_cases h2 : z = pB s σ 2
      · exact Or.inr (Or.inr (Or.inl h2))
      by_cases h3 : z = Z
      · exact Or.inr (Or.inr (Or.inr (Or.inl h3)))
      exact Or.inr (Or.inr (Or.inr (Or.inr ⟨Ne.symm h0, Ne.symm h1, Ne.symm h2, Ne.symm h3⟩)))
    rcases hz with rfl | rfl | rfl | rfl | ⟨n0, n1, n2, n3⟩ <;>
      (try simp only [b01, b02, b12, z0, z1, z2, Ne.symm b01, Ne.symm b02, Ne.symm b12, Ne.symm z0, Ne.symm z1,
        Ne.symm z2, eq_self_iff_true, ite_true, ite_false]) <;>
      (try simp only [n0, n1, n2, n3, ite_false]) <;> (try split_ifs) <;> (try ring_nf) <;> omega

lemma theta_pt (s : Fin 60) (σ : Fin 2) (c : Z3) (hc : nonneg c) (h21 : c 2 ≤ c 1) :
    Θ1 (lpt (pB s σ) (chartx c)) = lpt (pA s σ) c := by
  obtain ⟨c0, c1, c2⟩ := hc
  have hB := (D_inj s σ).1
  have hA := pA_inj s σ
  obtain ⟨a0, a1, a2⟩ := D_lab4 s σ
  have x01 : chartx c 1 ≤ chartx c 0 := by simp [chartx]; omega
  have x12 : chartx c 2 ≤ chartx c 1 := by simp [chartx]; omega
  have x2 : 0 ≤ chartx c 2 := by simp [chartx]; omega
  funext l
  rw [lpt_val hA]
  unfold Θ1
  by_cases hl : 20 ≤ l.val
  · rw [if_pos hl, thF hB x01 x12 x2]
    have n1 : pA s σ 1 ≠ l := fun h => by rw [← h] at hl; omega
    have n2 : pA s σ 2 ≠ l := fun h => by rw [← h] at hl; omega
    by_cases h0 : pA s σ 0 = l
    · rw [if_pos ((D_lab1 s σ l hl).2 h0.symm).symm, if_pos h0]; simp [chartx] <;> omega
    · rw [if_neg (fun h => h0 ((D_lab1 s σ l hl).1 h.symm).symm), if_neg h0, if_neg n1, if_neg n2]
  · rw [if_neg hl, thV hB x01 x12 x2 (ico_labels.inj (fc l))]
    have n0 : pA s σ 0 ≠ l := fun h => by rw [← h] at hl; omega
    rw [if_neg n0]
    by_cases h1 : pA s σ 1 = l
    · rw [if_pos ((D_lab2 s σ l (by omega)).2 h1.symm), if_pos h1]; simp [chartx] <;> omega
    · rw [if_neg (fun h => h1 ((D_lab2 s σ l (by omega)).1 h).symm), if_neg h1]
      by_cases h2 : pA s σ 2 = l
      · rw [if_pos ((D_lab3 s σ l (by omega)).2 h2.symm), if_pos h2]; simp [chartx] <;> omega
      · rw [if_neg (fun h => h2 ((D_lab3 s σ l (by omega)).1 h).symm), if_neg h2]

/-- Coordinates in the order of a half's labels. -/
def tsw (σ : Fin 2) (Y : Tile) : Tile :=
  Sum.elim (fun n => Sum.inl fun i => n (sw σ i)) (fun n => Sum.inr fun i => n (sw σ i)) Y

lemma sw_inv (σ : Fin 2) (i : Fin 3) : sw σ (sw σ i) = i := by fin_cases σ <;> fin_cases i <;> rfl

lemma tc_sw (σ : Fin 2) (Y : Tile) (j : Fin 3) : (fun i => tcorner Y j (sw σ i)) = tcorner (tsw σ Y) (sw σ j) := by
  fin_cases σ <;> rcases Y with n | n <;> fin_cases j <;> funext i <;> fin_cases i <;>
    simp [tcorner, tsw, sw, eIdx, ones3_apply]

lemma smallTri_pA (s : Fin 60) (σ : Fin 2) (Y : Tile) : smallTri (pA s σ) Y = smallTri (dodL s) (tsw σ Y) := by
  have hp : ∀ c : Z3, lpt (pA s σ) c = lpt (dodL s) (fun i => c (sw σ i)) := fun c =>
    lpt_perm (dodL s) (sw σ) (sw σ) (sw_inv σ) (sw_inv σ) c
  simp only [smallTri, image_fin3, hp, tc_sw]
  fin_cases σ
  · rfl
  · ext x; simp only [mem_insert, mem_singleton]
    show _ = lpt (dodL s) (tcorner (tsw 1 Y) 0) ∨ _ = lpt (dodL s) (tcorner (tsw 1 Y) 2) ∨
        _ = lpt (dodL s) (tcorner (tsw 1 Y) 1) ↔ _
    tauto

lemma inSkin_tsw {d : ℕ} {Y : Tile} (σ : Fin 2) (h : inSkin d Y) : inSkin d (tsw σ Y) := by
  rcases Y with n | n <;> obtain ⟨⟨h0, h1, h2⟩, hs⟩ := h <;> fin_cases σ <;>
    simp [tsw, sw, inSkin, nonneg, isum] at * <;> omega

lemma tsw_zero (Y : Tile) : tsw 0 Y = Y := by
  rcases Y with n | n <;> simp only [tsw, Sum.elim_inl, Sum.elim_inr] <;> congr 1 <;> funext i <;> fin_cases i <;> rfl

lemma tsw_tsw (Y : Tile) : tsw 1 (tsw 1 Y) = Y := by
  rcases Y with n | n <;> simp only [tsw, Sum.elim_inl, Sum.elim_inr] <;> congr 1 <;> funext i <;> fin_cases i <;> rfl

lemma side_tsw {Y : Tile} (h : ¬ sideOK Y) : sideOK (tsw 1 Y) := by
  rcases Y with n | n <;> simp [sideOK, tsw, sw] at * <;> omega

lemma gc_pt {d : ℕ} {S : Finset (Fin 32 → ℤ)} (hS : S ∈ gcVerts dodL (d + 1)) {p : Fin 32 → ℤ} (hp : p ∈ S) :
    ∃ s σ c, nonneg c ∧ c 2 ≤ c 1 ∧ p = lpt (pA s σ) c := by
  obtain ⟨⟨s, X⟩, hP, rfl⟩ := mem_image.1 hS
  rw [Nat.add_sub_cancel, mem_skinMembers] at hP
  obtain ⟨i, -, rfl⟩ := mem_image.1 hp
  have hn : ∀ l, 0 ≤ tcorner X i l := corner_nonneg hP i
  have hp' : ∀ σ, lpt (dodL s) (tcorner X i) = lpt (pA s σ) (fun l => tcorner X i (sw σ l)) := fun σ => by
    rw [show pA s σ = fun l => dodL s (sw σ l) from rfl, lpt_perm (dodL s) (sw σ) (sw σ) (sw_inv σ) (sw_inv σ)]
    simp only [sw_inv]
  by_cases h : tcorner X i 2 ≤ tcorner X i 1
  · exact ⟨s, 0, _, ⟨hn _, hn _, hn _⟩, h, hp' 0⟩
  · refine ⟨s, 1, fun l => tcorner X i (sw 1 l), ⟨hn _, hn _, hn _⟩, ?_, hp' 1⟩
    show tcorner X i (sw 1 2) ≤ tcorner X i (sw 1 1)
    rw [show sw 1 2 = 1 from rfl, show sw 1 1 = 2 from rfl]
    omega

lemma theta_psi {d : ℕ} {S : Finset (Fin 32 → ℤ)} (hS : S ∈ gcVerts dodL (d + 1)) {p : Fin 32 → ℤ} (hp : p ∈ S) :
    Θ1 (Ψ1 p) = p := by
  obtain ⟨s, σ, c, hc, h21, rfl⟩ := gc_pt hS hp
  rw [psi_lpt s σ c hc, cornerVal, if_pos (by simp [chartx]; omega), theta_pt s σ c hc h21]

/-! ### Triangles of a half ↔ lattice triangles of a face -/

lemma tkap_nn {d : ℕ} {Y : Tile} (hY : inSkin d Y) (hs : sideOK Y) (t : Fin 3) : 0 ≤ tkap Y t := by
  rcases Y with n | n <;> obtain ⟨⟨h0, h1, h2⟩, -⟩ := hY <;> simp only [sideOK, Sum.elim_inl, Sum.elim_inr] at hs <;>
    fin_cases t <;> simp [tkap, chartx] <;> omega

lemma tkap_sum {d : ℕ} {Y : Tile} (hY : inSkin d Y) : tkap Y 0 + tkap Y 1 + tkap Y 2 = 3 * ((d : ℤ) + 1) := by
  rcases Y with n | n <;> obtain ⟨-, hs⟩ := hY <;> simp [tkap, chartx, isum] at * <;> omega

lemma tsg_cases (Y : Tile) : tsg Y = 1 ∨ tsg Y = -1 := by rcases Y with n | n <;> simp [tsg]

lemma sum_pinv (k : Fin 6) (v : Z3) : v (pinv k 0) + v (pinv k 1) + v (pinv k 2) = v 0 + v 1 + v 2 := by
  obtain rfl | rfl | rfl | rfl | rfl | rfl : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 := by revert k; decide
  all_goals simp [pinv] <;> ring

lemma sum_pm (k : Fin 6) (v : Z3) : v (pm k 0) + v (pm k 1) + v (pm k 2) = v 0 + v 1 + v 2 := by
  obtain rfl | rfl | rfl | rfl | rfl | rfl : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 := by revert k; decide
  all_goals simp [pm] <;> ring

lemma chartx_dvd (c : Z3) (t t' : Fin 3) : (chartx c t - chartx c t') % 3 = 0 := by
  fin_cases t <;> fin_cases t' <;> simp [chartx] <;> omega

lemma img_psi (s : Fin 60) (σ : Fin 2) (Y : Tile) (hc : ∀ i, nonneg (tcorner Y i)) (m : ℤ) :
    (smallTri (pA s σ) Y).image (Ψm m) = univ.image fun i => m • cornerVal (pB s σ) (chartx (tcorner Y i)) := by
  simp only [smallTri, image_image]
  congr 1; funext i; simp only [comp_apply, Ψm, psi_lpt s σ _ (hc i)]

lemma img_core (m : ℤ) (O : Fin 3 → Fin 12) (κ : Z3) (ε : ℤ) (B : Fin 3 → Fin 12) (Y : Tile) (iOf : Fin 3 → Fin 3)
    (hf : ∀ j, ptU O (κ + ε • Wv j) = some (cornerVal B (chartx (tcorner Y (iOf j)))))
    (hb : ∀ i, ∃ j, ptU O (κ + ε • Wv j) = some (cornerVal B (chartx (tcorner Y i)))) :
    (univ.image fun j => m • cornerVal B (chartx (tcorner Y (iOf j)))) =
      univ.image fun i => m • cornerVal B (chartx (tcorner Y i)) := by
  ext x; simp only [mem_image, mem_univ, true_and]
  constructor
  · rintro ⟨j, rfl⟩; exact ⟨iOf j, rfl⟩
  · rintro ⟨i, rfl⟩
    obtain ⟨j, hj⟩ := hb i
    rw [hf j, Option.some.injEq] at hj
    exact ⟨j, by rw [hj]⟩

lemma triE (d : ℕ) (s : Fin 60) (σ : Fin 2) (Y : Tile) (hY : inSkin d Y) (hside : sideOK Y) :
    IsCoxTri ((d : ℤ) + 1) ((d : ℤ) + 1) ((smallTri (pA s σ) Y).image (Ψm ((d : ℤ) + 1))) := by
  have hm : (0 : ℤ) < (d : ℤ) + 1 := by omega
  have hc : ∀ i, nonneg (tcorner Y i) := fun i => ⟨corner_nonneg hY i 0, corner_nonneg hY i 1, corner_nonneg hY i 2⟩
  have hBO : (fun t => icoO (sf s σ) (pm (sk s σ) t)) = pB s σ := funext (D_E s σ)
  rw [img_psi s σ Y hc]
  choose iOf hiOf using core_f (icoO (sf s σ)) (D_sym (sf s σ)) (sk s σ) Y hc
  have hback := core_b (icoO (sf s σ)) (D_sym (sf s σ)) (sk s σ) Y hc
  rw [hBO] at hiOf hback
  rw [← img_core _ _ _ _ _ Y iOf hiOf hback]
  have hsum : tkap Y (pinv (sk s σ) 0) + tkap Y (pinv (sk s σ) 1) + tkap Y (pinv (sk s σ) 2) = 3 * ((d : ℤ) + 1) := by
    rw [sum_pinv]; exact tkap_sum hY
  have hnn : ∀ t, 0 ≤ tkap Y (pinv (sk s σ) t) := fun t => tkap_nn hY hside _
  obtain ⟨j', hj'⟩ := W_f (sk s σ) 0
  have hc0 := core_pt (icoO (sf s σ)) (sk s σ) Y 0 j' hj'
  have r1 := congrFun hc0 1
  have r2 := congrFun hc0 2
  have dv := chartx_dvd (tcorner Y (tu j')) (pinv (sk s σ) 1) (pinv (sk s σ) 2)
  have n0 := hnn 0
  have n1 := hnn 1
  have n2 := hnn 2
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, Wv, Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons] at r1 r2
  rcases (show tsg Y * psg (sk s σ) = 1 ∨ tsg Y * psg (sk s σ) = -1 by
    rcases tsg_cases Y with h | h <;> rcases psg_cases (sk s σ) with h' | h' <;> rw [h, h'] <;> simp) with hε | hε
  · rw [hε] at r1 r2 hiOf hback
    refine ⟨sf s σ, (tkap Y (pinv (sk s σ) 1) - 1 - tkap Y (pinv (sk s σ) 2)) / 3,
      (tkap Y (pinv (sk s σ) 1) - 1 + 2 * tkap Y (pinv (sk s σ) 2)) / 3, Or.inl ⟨?_, ?_⟩⟩
    · rw [inFace3_mm hm]; omega
    · refine coxTri_up hm _ _ _ _ fun j => ?_
      convert hiOf j using 3
      funext t; fin_cases t <;> simp [kU] <;> omega
  · rw [hε] at r1 r2 hiOf hback
    refine ⟨sf s σ, (tkap Y (pinv (sk s σ) 1) - 2 - tkap Y (pinv (sk s σ) 2)) / 3,
      (tkap Y (pinv (sk s σ) 1) - 2 + 2 * tkap Y (pinv (sk s σ) 2)) / 3, Or.inr ⟨?_, ?_⟩⟩
    · rw [inFace3_mm hm]; omega
    · refine coxTri_down hm _ _ _ _ fun j => ?_
      convert hiOf j using 3
      funext t; fin_cases t <;> simp [kD] <;> omega

lemma sgn_lem (e p c : ℤ) (he : e = 1 ∨ e = -1) (hp : p = 1 ∨ p = -1) (hc : c = 1 ∨ c = -1) (h : e * p = c) :
    c * p = e := by
  rcases he with rfl | rfl <;> rcases hp with rfl | rfl <;> rcases hc with rfl | rfl <;> omega

lemma Fup {d : ℕ} (k0 k1 k2 : ℤ) (h01 : k1 ≤ k0) (h12 : k2 ≤ k1) (h2 : 0 ≤ k2) (hs : k0 + k1 + k2 = 3 * ((d : ℤ) + 1))
    (r01 : (k0 - k1 + 2) % 3 = 0) (r12 : (k1 - 1 - k2) % 3 = 0) :
    ∃ Y : Tile, inSkin d Y ∧ tkap Y = ![k0, k1, k2] ∧ tsg Y = 1 := by
  refine ⟨Sum.inl ![(k0 - k1 - 1) / 3, (k1 - 1 + 2 * k2) / 3, (k1 - 1 - k2) / 3], ⟨⟨?_, ?_, ?_⟩, ?_⟩, ?_, rfl⟩
  · simp; omega
  · simp; omega
  · simp; omega
  · simp [isum]; omega
  · funext t; fin_cases t <;> simp [tkap, chartx] <;> omega

lemma Fdown {d : ℕ} (k0 k1 k2 : ℤ) (h01 : k1 ≤ k0) (h12 : k2 ≤ k1) (h2 : 0 ≤ k2)
    (hs : k0 + k1 + k2 = 3 * ((d : ℤ) + 1)) (r01 : (k0 - k1 - 2) % 3 = 0) (r12 : (k1 + 1 - k2) % 3 = 0) :
    ∃ Y : Tile, inSkin d Y ∧ tkap Y = ![k0, k1, k2] ∧ tsg Y = -1 := by
  refine ⟨Sum.inr ![(k0 - k1 - 2) / 3, (k1 - 2 + 2 * k2) / 3, (k1 - 2 - k2) / 3], ⟨⟨?_, ?_, ?_⟩, ?_⟩, ?_, rfl⟩
  · simp; omega
  · simp; omega
  · simp; omega
  · simp [isum]; omega
  · funext t; fin_cases t <;> simp [tkap, chartx] <;> omega

lemma triF (d : ℕ) (S' : Finset (Fin 12 → ℤ)) (h : IsCoxTri ((d : ℤ) + 1) ((d : ℤ) + 1) S') :
    ∃ S ∈ gcVerts dodL (d + 1), S.image (Ψm ((d : ℤ) + 1)) = S' := by
  have hm : (0 : ℤ) < (d : ℤ) + 1 := by omega
  obtain ⟨f, a, b, hcase⟩ := h
  obtain ⟨κ, ε, hε, hsum, hnn, hlat, hcox⟩ : ∃ κ : Z3, ∃ ε : ℤ, (ε = 1 ∨ ε = -1) ∧
      κ 0 + κ 1 + κ 2 = 3 * ((d : ℤ) + 1) ∧ (∀ t, 0 ≤ κ t) ∧
      (∀ j t t', (κ t + ε * Wv j t - (κ t' + ε * Wv j t')) % 3 = 0) ∧
      (∀ V : Fin 3 → Fin 12 → ℤ, (∀ j, ptU (icoO f) (κ + ε • Wv j) = some (V j)) →
        S' = univ.image fun j => ((d : ℤ) + 1) • V j) := by
    rcases hcase with ⟨hin, hS⟩ | ⟨hin, hS⟩
    · rw [inFace3_mm hm] at hin
      refine ⟨kU ((d : ℤ) + 1) a b, 1, Or.inl rfl, by simp [kU]; ring, ?_, ?_, fun V hV => ?_⟩
      · intro t; fin_cases t <;> simp [kU] <;> omega
      · intro j t t'; fin_cases j <;> fin_cases t <;> fin_cases t' <;> simp [kU, Wv] <;> omega
      · rw [coxTri_up hm _ a b V hV] at hS; exact (Option.some.inj hS).symm
    · rw [inFace3_mm hm] at hin
      refine ⟨kD ((d : ℤ) + 1) a b, -1, Or.inr rfl, by simp [kD]; ring, ?_, ?_, fun V hV => ?_⟩
      · intro t; fin_cases t <;> simp [kD] <;> omega
      · intro j t t'; fin_cases j <;> fin_cases t <;> fin_cases t' <;> simp [kD, Wv] <;> omega
      · rw [coxTri_down hm _ a b V hV] at hS; exact (Option.some.inj hS).symm
  obtain ⟨k, hk1, hk2⟩ : ∃ k : Fin 6, κ (pm k 1) ≤ κ (pm k 0) ∧ κ (pm k 2) ≤ κ (pm k 1) := by
    by_contra hk
    push_neg at hk
    have h0 := hk 0; have h1 := hk 1; have h2 := hk 2; have h3 := hk 3; have h4 := hk 4; have h5 := hk 5
    simp [pm] at h0 h1 h2 h3 h4 h5
    omega
  obtain ⟨j0, hj0⟩ := W_b k 0
  have rr : ∀ t t', (κ (pm k t) + ε * psg k * Wv 0 t - (κ (pm k t') + ε * psg k * Wv 0 t')) % 3 = 0 := by
    intro t t'
    have := hlat j0 (pm k t) (pm k t')
    rw [hj0 t, hj0 t'] at this
    rw [mul_assoc, mul_assoc]; exact this
  have r01 := rr 0 1
  have r12 := rr 1 2
  have hs' : κ (pm k 0) + κ (pm k 1) + κ (pm k 2) = 3 * ((d : ℤ) + 1) := by rw [sum_pm]; exact hsum
  have n2 := hnn (pm k 2)
  simp only [Wv, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons] at r01 r12
  obtain ⟨Y, hYs, hYk, hYt⟩ : ∃ Y : Tile, inSkin d Y ∧ tkap Y = ![κ (pm k 0), κ (pm k 1), κ (pm k 2)] ∧
      tsg Y * psg k = ε := by
    rcases (show ε * psg k = 1 ∨ ε * psg k = -1 by
      rcases hε with h | h <;> rcases psg_cases k with h' | h' <;> rw [h, h'] <;> simp) with he | he
    · rw [he] at r01 r12
      obtain ⟨Y, h1, h2, h3⟩ := Fup (d := d) _ _ _ hk1 hk2 n2 hs' (by omega) (by omega)
      refine ⟨Y, h1, h2, ?_⟩
      rw [h3]; exact sgn_lem _ _ _ hε (psg_cases k) (by norm_num) he
    · rw [he] at r01 r12
      obtain ⟨Y, h1, h2, h3⟩ := Fdown (d := d) _ _ _ hk1 hk2 n2 hs' (by omega) (by omega)
      refine ⟨Y, h1, h2, ?_⟩
      rw [h3]; exact sgn_lem _ _ _ hε (psg_cases k) (by norm_num) he
  have hc : ∀ i, nonneg (tcorner Y i) := fun i => ⟨corner_nonneg hYs i 0, corner_nonneg hYs i 1, corner_nonneg hYs i 2⟩
  have hκ' : (fun t => tkap Y (pinv k t)) = κ := by
    funext t; rw [hYk]
    rcases fin3_cases (pinv k t) with h | h | h <;> rw [h] <;> simp <;> rw [← h, (pm_pinv k t).1]
  set s := (skF f k).1
  set σ := (skF f k).2
  have hBO : (fun t => icoO f (pm k t)) = pB s σ := funext fun i => (D_F f k i).symm
  choose iOf hiOf using core_f (icoO f) (D_sym f) k Y hc
  have hback := core_b (icoO f) (D_sym f) k Y hc
  rw [hκ', hYt, hBO] at hiOf hback
  refine ⟨smallTri (pA s σ) Y, ?_, ?_⟩
  · rw [smallTri_pA]
    exact mem_image.2 ⟨(s, tsw σ Y), by rw [Nat.add_sub_cancel, mem_skinMembers]; exact inSkin_tsw σ hYs, rfl⟩
  · rw [hcox _ hiOf, img_psi s σ Y hc, img_core _ _ _ _ _ Y iOf hiOf hback]

/-- **GC(m, 0) of C60 is GP(m, m)**, for every `m ≥ 1`: the class-`(m, 0)` network of the dodecahedron build's labels
(the pentakis dodecahedron) is isomorphic to the dual graph of Coxeter's class-`(m, m)` net on the icosahedron. -/
theorem gc_GP_dod (d : ℕ) : Nonempty (gcGraph dodL (d + 1) ≃g coxGraph ((d : ℤ) + 1) ((d : ℤ) + 1)) := by
  have hm : (0 : ℤ) < (d : ℤ) + 1 := by omega
  refine iso_of_map dodL (d + 1) (coxGraph _ _) (fun _ _ => Iff.rfl) (Ψm ((d : ℤ) + 1)) ?_ ?_
    (fun S' h => triF d S' h)
  · intro S hS T hT x hx y hy h
    have h1 : Ψ1 x = Ψ1 y := funext fun z => mul_left_cancel₀ hm.ne' (by simpa [Ψm] using congrFun h z)
    rw [← theta_psi hS hx, ← theta_psi hT hy, h1]
  · intro S hS
    obtain ⟨⟨s, X⟩, hP, rfl⟩ := mem_image.1 hS
    rw [Nat.add_sub_cancel, mem_skinMembers] at hP
    by_cases hX : sideOK X
    · have := triE d s 0 X hP hX
      rwa [smallTri_pA, tsw_zero] at this
    · have := triE d s 1 (tsw 1 X) (inSkin_tsw 1 hP) (side_tsw hX)
      rwa [smallTri_pA, tsw_tsw] at this

/-- **Every skin of the icosahedron build is GP(d + 1, 0)** (for every closed fan of the build). -/
theorem ico_skin_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    Nonempty (bondGraph (bSteps icoData 20 lam) d ≃g coxGraph ((d : ℤ) + 1) 0) :=
  let ⟨e1⟩ := ico_skin_GC lam hlam d
  let ⟨e2⟩ := gc_GP_ico d
  ⟨e1.trans e2⟩

/-- **Every skin of the dodecahedron build is GP(d + 1, d + 1)** (for every closed fan of the build). -/
theorem dod_skin_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    Nonempty (bondGraph (bSteps dodData 60 lam) d ≃g coxGraph ((d : ℤ) + 1) ((d : ℤ) + 1)) :=
  let ⟨e1⟩ := dod_skin_GC lam hlam d
  let ⟨e2⟩ := gc_GP_dod d
  ⟨e1.trans e2⟩

end DictoHeptahedraProof
