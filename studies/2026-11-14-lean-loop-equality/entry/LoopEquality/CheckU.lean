module

public import Mathlib
public import LoopEquality.Check18

@[expose] public section

/-!
# A fast class test for the completeness pieces

`okZ` decides membership of a normalised four-point set in a `Finset` of `Finset`s, which is slow in the kernel.
`okU U q` instead computes the normalised quad by integer arithmetic (`trQ`, `shiftQ`) and looks it up in the list `U`
by comparing points; `okU_spec` shows it implies the set test for `Z = (U.map toSet).toFinset`.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

abbrev Quad := (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)

def qpts (q : Quad) : List (ℤ × ℤ) := [q.1, q.2.1, q.2.2.1, q.2.2.2]

def trQ (d : ℤ × ℤ) (q : Quad) : Quad := (q.1 + d, q.2.1 + d, q.2.2.1 + d, q.2.2.2 + d)

def negQ (q : Quad) : Quad := (-q.1, -q.2.1, -q.2.2.1, -q.2.2.2)

def shiftQ (q : Quad) : ℤ × ℤ :=
  (-((q.1.1 + q.2.1.1 + q.2.2.1.1 + q.2.2.2.1) / 12), -((q.1.2 + q.2.1.2 + q.2.2.1.2 + q.2.2.2.2) / 12))

def sameQ (a b : Quad) : Bool := (qpts a).all (fun p => (qpts b).contains p) && (qpts b).all (fun p => (qpts a).contains p)

def memU (U : List Quad) (q : Quad) : Bool := U.any (fun u => sameQ q u)

def okU (U : List Quad) (q : Quad) : Bool :=
  memU U (trQ (sc (shiftQ q)) q) && memU U (trQ (sc (shiftQ (negQ q))) (negQ q))

theorem toSet_eq_of_same {a b : Quad} (h : sameQ a b = true) : toSet a = toSet b := by
  unfold sameQ at h
  simp only [Bool.and_eq_true, List.all_eq_true, List.contains_iff_mem] at h
  ext p
  simp only [toSet, Finset.mem_insert, Finset.mem_singleton]
  constructor
  · intro hp; have := h.1 p (by simp only [qpts, List.mem_cons, List.not_mem_nil, or_false]; tauto)
    simpa [qpts] using this
  · intro hp; have := h.2 p (by simp only [qpts, List.mem_cons, List.not_mem_nil, or_false]; tauto)
    simpa [qpts] using this

theorem mem_of_memU {U : List Quad} {q : Quad} (h : memU U q = true) : toSet q ∈ (U.map toSet).toFinset := by
  unfold memU at h
  obtain ⟨u, hu, hs⟩ := List.any_eq_true.mp h
  exact List.mem_toFinset.mpr (List.mem_map.mpr ⟨u, hu, (toSet_eq_of_same hs).symm⟩)

theorem dist4_of_B {q : Quad} (h : dist4B q = true) : Dist4 q.1 q.2.1 q.2.2.1 q.2.2.2 := by
  simp only [dist4B, Bool.and_eq_true, bne_iff_ne, ne_eq] at h
  obtain ⟨⟨⟨⟨⟨d12, d13⟩, d14⟩, d23⟩, d24⟩, d34⟩ := h
  exact ⟨d12, d13, d14, d23, d24, d34⟩

theorem nrm_toSet {q : Quad} (hD : dist4B q = true) : nrm (toSet q) = toSet (trQ (sc (shiftQ q)) q) := by
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := dist4_of_B hD
  have hc : (toSet q).card = 4 := card_four ⟨h12, h13, h14, h23, h24, h34⟩
  have hs : psum (toSet q) = q.1 + q.2.1 + q.2.2.1 + q.2.2.2 := by
    unfold psum toSet
    rw [Finset.sum_insert (by simp [h12, h13, h14]), Finset.sum_insert (by simp [h23, h24]),
      Finset.sum_insert (by simp [h34]), Finset.sum_singleton]; ring
  have hsh : shift (toSet q) = shiftQ q := by
    unfold shift shiftQ; rw [hs, hc]; simp only [Prod.fst_add, Prod.snd_add]; norm_num
  unfold nrm; rw [hsh]
  unfold trP toSet trQ
  simp only [Finset.image_insert, Finset.image_singleton]

theorem gP_toSet (q : Quad) : gP (0, 0) (toSet q) = toSet (negQ q) := by
  have e : ∀ p : ℤ × ℤ, (0, 0) - p = -p := fun p => by ext <;> simp
  unfold gP toSet negQ
  simp only [Finset.image_insert, Finset.image_singleton, e]

theorem dist4B_neg {q : Quad} (h : dist4B q = true) : dist4B (negQ q) = true := by
  simp only [dist4B, negQ, Bool.and_eq_true, bne_iff_ne, ne_eq, neg_inj] at h ⊢; exact h

/-- **The fast test implies the class test.** -/
theorem okU_spec {U : List Quad} {q : Quad} (hD : dist4B q = true) (h : okU U q = true) :
    nrm (toSet q) ∈ (U.map toSet).toFinset ∧ nrm (gP (0, 0) (toSet q)) ∈ (U.map toSet).toFinset := by
  unfold okU at h
  simp only [Bool.and_eq_true] at h
  refine ⟨?_, ?_⟩
  · rw [nrm_toSet hD]; exact mem_of_memU h.1
  · rw [gP_toSet, nrm_toSet (dist4B_neg hD)]; exact mem_of_memU h.2

def pieceU (U : List Quad) (T : ℕ → List (List ℤ)) (n i : ℕ) (f : ℤ × ℤ) : Bool :=
  ((T i).filter (headEndZ 0)).all (fun z₁ => ((((T (n - i)).filter (headEndZ 0)).map (List.map (shZ f)))).all
    (fun z₂ => disjZ z₁ z₂ || !dist4B (headPosZ z₁, (0, 0), headPosZ z₂, f) ||
      okU U (headPosZ z₁, (0, 0), headPosZ z₂, f)))

theorem check_of_piecesU {U : List Quad} {T : ℕ → List (List ℤ)} {L : List ℕ} {n : ℕ}
    (h : ∀ i ∈ L, ∀ f ∈ boxPtsN (0, 0), pieceU U T n i f = true) :
    ∀ q ∈ candZ T L n, nrm (toSet q) ∈ (U.map toSet).toFinset ∧ nrm (gP (0, 0) (toSet q)) ∈ (U.map toSet).toFinset := by
  intro q hq
  unfold candZ at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₁, hz₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨f, hf, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₂, hz₂, rfl⟩ := List.mem_map.mp hq
  obtain ⟨hz₂, hm⟩ := List.mem_filter.mp hz₂
  have hp := h i hi f hf
  unfold pieceU at hp
  rw [List.all_eq_true] at hp
  have hp := hp z₁ hz₁
  rw [List.all_eq_true] at hp
  have hp := hp z₂ hz₂
  simp only [Bool.not_eq_eq_eq_not, Bool.not_true] at hm
  rw [hm, Bool.false_or, hd, Bool.not_true, Bool.false_or] at hp
  exact okU_spec hd hp

end LoopEqualityProof
