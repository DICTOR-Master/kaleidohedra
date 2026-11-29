module

public import Mathlib
public import LoopEquality.Cand2

@[expose] public section

/-!
# Four-point sets as integer codes

A point with coordinates in `[-64, 64)` is the integer `pcode p`; a four-point set is the integer `qcode q` made from the
four point codes sorted by insertion (`isort`, defined here so that importing modules can evaluate it). Equal codes of in-range quads mean equal point sets
(`qcode_inj`), so membership of a normalised class in the shape list is one integer lookup (`okC`, `okC_spec`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

def pcode (p : ℤ × ℤ) : ℤ := (p.1 + 64) * 128 + (p.2 + 64)

def inR (p : ℤ × ℤ) : Bool := decide (-64 ≤ p.1) && decide (p.1 < 64) && decide (-64 ≤ p.2) && decide (p.2 < 64)

def inRQ (q : Quad) : Bool := inR q.1 && inR q.2.1 && inR q.2.2.1 && inR q.2.2.2

/-- The four point codes of a quad. -/
def pcl (q : Quad) : List ℤ := [pcode q.1, pcode q.2.1, pcode q.2.2.1, pcode q.2.2.2]

/-- Base-16384 number of a list. -/
def lcode (l : List ℤ) : ℤ := l.foldl (fun acc x => acc * 16384 + x) 0

/-- Insertion sort of integers (our own, so that importing modules can evaluate it). -/
def ins (x : ℤ) : List ℤ → List ℤ
  | [] => [x]
  | y :: l => if x ≤ y then x :: y :: l else y :: ins x l

def isort : List ℤ → List ℤ
  | [] => []
  | x :: l => ins x (isort l)

theorem ins_perm (x : ℤ) : ∀ l : List ℤ, (ins x l).Perm (x :: l)
  | [] => List.Perm.refl _
  | y :: l => by
    unfold ins
    split_ifs
    · exact List.Perm.refl _
    · exact ((ins_perm x l).cons y).trans (List.Perm.swap x y l)

theorem isort_perm : ∀ l : List ℤ, (isort l).Perm l
  | [] => List.Perm.refl _
  | x :: l => (ins_perm x (isort l)).trans ((isort_perm l).cons x)

def qcode (q : Quad) : ℤ := lcode (isort (pcl q))

theorem pcode_inj {p q : ℤ × ℤ} (hp : inR p = true) (hq : inR q = true) (h : pcode p = pcode q) : p = q := by
  simp only [inR, Bool.and_eq_true, decide_eq_true_eq] at hp hq
  unfold pcode at h
  ext <;> omega

theorem pcode_range {p : ℤ × ℤ} (hp : inR p = true) : 0 ≤ pcode p ∧ pcode p < 16384 := by
  simp only [inR, Bool.and_eq_true, decide_eq_true_eq] at hp
  unfold pcode; omega

theorem lcode_inj4 {l m : List ℤ} (hl : l.length = 4) (hm : m.length = 4) (rl : ∀ x ∈ l, 0 ≤ x ∧ x < 16384)
    (rm : ∀ x ∈ m, 0 ≤ x ∧ x < 16384) (h : lcode l = lcode m) : l = m := by
  match l, m, hl, hm with
  | [x₁, x₂, x₃, x₄], [y₁, y₂, y₃, y₄], _, _ =>
    simp only [lcode, List.foldl_cons, List.foldl_nil, zero_mul, zero_add] at h
    have := rl x₁ (by simp); have := rl x₂ (by simp); have := rl x₃ (by simp); have := rl x₄ (by simp)
    have := rm y₁ (by simp); have := rm y₂ (by simp); have := rm y₃ (by simp); have := rm y₄ (by simp)
    have e1 : x₁ = y₁ := by omega
    have e2 : x₂ = y₂ := by omega
    have e3 : x₃ = y₃ := by omega
    have e4 : x₄ = y₄ := by omega
    rw [e1, e2, e3, e4]

theorem pcl_range {q : Quad} (hq : inRQ q = true) : ∀ x ∈ pcl q, 0 ≤ x ∧ x < 16384 := by
  simp only [inRQ, Bool.and_eq_true] at hq
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hq
  intro x hx
  simp only [pcl, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl | rfl
  exacts [pcode_range h1, pcode_range h2, pcode_range h3, pcode_range h4]

/-- **Equal codes of in-range quads: equal point sets.** -/
theorem qcode_inj {a b : Quad} (ha : inRQ a = true) (hb : inRQ b = true) (h : qcode a = qcode b) :
    toSet a = toSet b := by
  have pa := isort_perm (pcl a)
  have pb := isort_perm (pcl b)
  have heq := lcode_inj4 (by rw [pa.length_eq]; rfl) (by rw [pb.length_eq]; rfl)
    (fun x hx => pcl_range ha x (pa.subset hx)) (fun x hx => pcl_range hb x (pb.subset hx)) h
  have hp : (pcl a).Perm (pcl b) := pa.symm.trans (heq ▸ pb)
  have dirn : ∀ {x y : Quad}, inRQ x = true → inRQ y = true → (pcl x).Perm (pcl y) → toSet x ⊆ toSet y := by
    intro x y hx hy hxy p hp'
    have rx := hx; have ry := hy
    simp only [inRQ, Bool.and_eq_true] at hx hy
    obtain ⟨⟨⟨x1, x2⟩, x3⟩, x4⟩ := hx
    obtain ⟨⟨⟨y1, y2⟩, y3⟩, y4⟩ := hy
    simp only [toSet, Finset.mem_insert, Finset.mem_singleton] at hp' ⊢
    have hpr : inR p = true := by rcases hp' with rfl | rfl | rfl | rfl <;> assumption
    have hm : pcode p ∈ pcl y := hxy.subset (by simp only [pcl]; rcases hp' with rfl | rfl | rfl | rfl <;> simp)
    simp only [pcl, List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with h | h | h | h
    · exact Or.inl (pcode_inj hpr y1 h)
    · exact Or.inr (Or.inl (pcode_inj hpr y2 h))
    · exact Or.inr (Or.inr (Or.inl (pcode_inj hpr y3 h)))
    · exact Or.inr (Or.inr (Or.inr (pcode_inj hpr y4 h)))
  exact Finset.Subset.antisymm (dirn ha hb hp) (dirn hb ha hp.symm)

def okC (codes : List ℤ) (q : Quad) : Bool :=
  let n₁ := trQ (sc (shiftQ q)) q; let n₂ := trQ (sc (shiftQ (negQ q))) (negQ q)
  inRQ n₁ && codes.contains (qcode n₁) && inRQ n₂ && codes.contains (qcode n₂)

theorem mem_of_code {U : List Quad} (hU : U.all inRQ = true) {q : Quad} (hq : inRQ q = true)
    (h : (U.map qcode).contains (qcode q) = true) : toSet q ∈ (U.map toSet).toFinset := by
  obtain ⟨u, hu, he⟩ := List.mem_map.mp (List.contains_iff_mem.mp h)
  exact List.mem_toFinset.mpr (List.mem_map.mpr ⟨u, hu, qcode_inj (List.all_eq_true.mp hU u hu) hq he⟩)

/-- **The code test implies the class test.** -/
theorem okC_spec {U : List Quad} (hU : U.all inRQ = true) {q : Quad} (hD : dist4B q = true)
    (h : okC (U.map qcode) q = true) :
    nrm (toSet q) ∈ (U.map toSet).toFinset ∧ nrm (gP (0, 0) (toSet q)) ∈ (U.map toSet).toFinset := by
  unfold okC at h
  simp only [Bool.and_eq_true] at h
  obtain ⟨⟨⟨r1, c1⟩, r2⟩, c2⟩ := h
  refine ⟨?_, ?_⟩
  · rw [nrm_toSet hD]; exact mem_of_code hU r1 c1
  · rw [gP_toSet, nrm_toSet (dist4B_neg hD)]; exact mem_of_code hU r2 c2

theorem check_of_candZ2C {σ : ℤ → ZMod 3} {U : List Quad} (hU : U.all inRQ = true) {L L' : List ℕ} {n : ℕ}
    {T : ℕ → List (List ℤ)} (hT : TabOK σ 0 L' T) (hL : ∀ i ∈ L, i ∈ L' ∧ n - i ∈ L')
    {codes : List ℤ} (hc : U.map qcode = codes) (h : (candZ2 T L n).all (okC codes) = true) :
    ∀ q ∈ candZ T L n, nrm (toSet q) ∈ (U.map toSet).toFinset ∧ nrm (gP (0, 0) (toSet q)) ∈ (U.map toSet).toFinset := by
  intro q hq
  have h2 := candZ_sub2 hT hL q hq
  have hd : dist4B q = true := (List.mem_filter.mp hq).2
  rw [← hc] at h
  exact okC_spec hU hd (List.all_eq_true.mp h q h2)


/-! ## The check in chunks of first arcs -/

/-- The candidates of `candZ2` with first-arc length `i` and first arc `z₁`. -/
def pieceC (T : ℕ → List (List ℤ)) (n i : ℕ) (z₁ : List ℤ) : List Quad :=
  (((T (n - i)).filter (headEndZ 0)).flatMap (fun z₂ => z₁.flatMap (fun a =>
    (z₂.filter (fun b => kjZ a == kjZ b && kuZ a == kuZ b)).map (fun b =>
      (headPosZ z₁, ((0 : ℤ), (0 : ℤ)), headPosZ z₂ + (kxZ a - kxZ b, kyZ a - kyZ b),
        (kxZ a - kxZ b, kyZ a - kyZ b)))))).filter dist4B

/-- The first-arc check for arc number `k` of the filtered table (empty arc beyond the end: nothing to check). -/
def arcOK (codes : List ℤ) (T : ℕ → List (List ℤ)) (n i k : ℕ) : Bool :=
  (pieceC T n i (((T i).filter (headEndZ 0)).getD k [])).all (okC codes)

theorem candZ2_all {T : ℕ → List (List ℤ)} {L : List ℕ} {n : ℕ} {codes : List ℤ}
    (h : ∀ i ∈ L, ∃ N, ((T i).filter (headEndZ 0)).length ≤ N ∧ (List.range N).all (arcOK codes T n i) = true) :
    (candZ2 T L n).all (okC codes) = true := by
  rw [List.all_eq_true]
  intro q hq
  unfold candZ2 at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₁, hz₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨N, hN, hall⟩ := h i hi
  obtain ⟨k, hk, rfl⟩ := List.mem_iff_getElem.mp hz₁
  have hk' := List.all_eq_true.mp hall k (List.mem_range.mpr (by omega))
  unfold arcOK at hk'
  rw [List.getD_eq_getElem _ _ hk] at hk'
  refine List.all_eq_true.mp hk' q ?_
  unfold pieceC
  exact List.mem_filter.mpr ⟨hq, hd⟩

end LoopEqualityProof
