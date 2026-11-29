module

public import Mathlib
public import LoopEquality.Complete16
public import LoopEquality.LetterLocal18

@[expose] public section

/-!
# The list of shapes at l = 18 misses nothing

As `Complete16`, for far sides of `n ≤ 8` edges: a crossing set with a non-zero term carries a pair of far arcs that
meet (at itself or at its half-turn), with `i` and `n - i` edges, `i ∈ L`; moving the start of the first arc to a fixed
point `b₀` by a lattice vector puts the pair in the explicit list `candQuadsN` (second arc starting within 16 of `b₀`).
A kernel check that every candidate's class (and its half-turn's) is in `Z` then gives completeness (`G18_complete`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

def offsN : List ℤ := (List.range 33).map (fun n : ℕ => (n : ℤ) - 16)

/-- Points `b₀ + d` with `d` a lattice vector, `|d| ≤ 16` in both coordinates. -/
def boxPtsN (b₀ : ℤ × ℤ) : List (ℤ × ℤ) :=
  (offsN.flatMap (fun dx => offsN.map (fun dy => (b₀.1 + dx, b₀.2 + dy)))).filter
    (fun p => (p.1 - b₀.1) % 3 == 0 && (p.2 - b₀.2) % 3 == 0)

theorem mem_offsN {d : ℤ} (h : |d| ≤ 16) : d ∈ offsN := by
  rw [abs_le] at h
  exact List.mem_map.mpr ⟨(d + 16).toNat, List.mem_range.mpr (by omega), by omega⟩

theorem mem_boxPtsN {b₀ p : ℤ × ℤ} (h1 : |p.1 - b₀.1| ≤ 16) (h2 : |p.2 - b₀.2| ≤ 16) (h3 : (p.1 - b₀.1) % 3 = 0)
    (h4 : (p.2 - b₀.2) % 3 = 0) : p ∈ boxPtsN b₀ := by
  unfold boxPtsN
  refine List.mem_filter.mpr ⟨List.mem_flatMap.mpr ⟨p.1 - b₀.1, mem_offsN h1,
    List.mem_map.mpr ⟨p.2 - b₀.2, mem_offsN h2, by ext <;> simp⟩⟩, by simp [h3, h4]⟩

/-- Anchored meeting pairs of far arcs with `i ∈ L` and `n - i` edges. -/
def candQuadsN (τ : ℤ → ZMod 3) (k : ℤ) (b₀ : ℤ × ℤ) (L : List ℕ) (n : ℕ) :
    List ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) :=
  (L.flatMap (fun i => ((ext τ k i [upA k b₀]).filter (headEnd k)).flatMap (fun l₁ =>
    (boxPtsN b₀).flatMap (fun f => ((((ext τ k (n - i) [upA k f]).filter (headEnd k)).filter
      (fun l₂ => !disjB l₁ l₂)).map (fun l₂ => (headPos l₁, b₀, headPos l₂, f))))))).filter dist4B

theorem meet_in_candN {τ : ℤ → ZMod 3} {k : ℤ} {a b e f b₀ : ℤ × ℤ} (hD : Dist4 a b e f) {L : List ℕ} {n i : ℕ}
    (hn : n ≤ 8) (hi : i ∈ L) (hin : i ≤ n)
    {l₁ l₂ : List Atom} (h1 : l₁ ∈ arcList τ k a b i) (h2 : l₂ ∈ arcList τ k e f (n - i)) (hm : disjB l₁ l₂ = false)
    (ht : GoodVec (b₀ - b)) (hf3 : ((f - b).1) % 3 = 0 ∧ ((f - b).2) % 3 = 0) :
    ∃ q ∈ candQuadsN τ k b₀ L n, toSet q = trP (b₀ - b) {a, b, e, f} := by
  set t := b₀ - b
  have h1' : l₁.map (posA t) ∈ arcList τ k (a + t) b₀ i := by
    rw [mem_arcList]; have := farPaths_translate ht (mem_arcList.mp h1); rwa [show b + t = b₀ by simp [t]] at this
  have h2' : l₂.map (posA t) ∈ arcList τ k (e + t) (f + t) (n - i) := by
    rw [mem_arcList]; exact farPaths_translate ht (mem_arcList.mp h2)
  obtain ⟨w, hw1, hw2⟩ : ∃ w, w ∈ l₁ ∧ w ∈ l₂ := by
    unfold disjB at hm
    simp only [List.all_eq_false, Bool.not_eq_eq_eq_not, Bool.not_false, List.contains_iff_mem] at hm
    obtain ⟨w, hw, h⟩ := hm
    exact ⟨w, hw, by simpa using h⟩
  obtain ⟨b1, b2⟩ := farPath_bound h1 hw1
  obtain ⟨c1, c2⟩ := farPath_bound h2 hw2
  have hc : ((n - i : ℕ) : ℤ) = (n : ℤ) - i := Nat.cast_sub hin
  have hn' : (n : ℤ) ≤ 8 := by exact_mod_cast hn
  rw [hc] at c1 c2
  have hbox : f + t ∈ boxPtsN b₀ := by
    apply mem_boxPtsN
    · simp only [Prod.fst_add, t, Prod.fst_sub]; rw [abs_le] at b1 c1 ⊢; constructor <;> linarith [b1.1, b1.2, c1.1, c1.2]
    · simp only [Prod.snd_add, t, Prod.snd_sub]; rw [abs_le] at b2 c2 ⊢; constructor <;> linarith [b2.1, b2.2, c2.1, c2.2]
    · simp only [Prod.fst_add, t, Prod.fst_sub]; simp only [Prod.fst_sub] at hf3; omega
    · simp only [Prod.snd_add, t, Prod.snd_sub]; simp only [Prod.snd_sub] at hf3; omega
  refine ⟨(a + t, b₀, e + t, f + t), ?_, ?_⟩
  · unfold candQuadsN
    refine List.mem_filter.mpr ⟨?_, ?_⟩
    swap
    · obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
      have hb : b₀ = b + t := by simp [t]
      simp only [dist4B, Bool.and_eq_true, bne_iff_ne, ne_eq]
      rw [hb]
      refine ⟨⟨⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩ <;> intro h <;> simp_all
    simp only [List.mem_flatMap, List.mem_map, List.mem_filter, Bool.not_eq_eq_eq_not, Bool.not_true]
    refine ⟨i, hi, l₁.map (posA t), ⟨arcList_ext h1', (arcList_head h1').1⟩,
      f + t, hbox, l₂.map (posA t), ⟨⟨arcList_ext h2', (arcList_head h2').1⟩, by rw [disjB_map]; exact hm⟩, ?_⟩
    rw [(arcList_head h1').2, (arcList_head h2').2]
  · unfold toSet trP
    simp only [Finset.image_insert, Finset.image_singleton]
    rw [show b + t = b₀ by simp [t]]

section
open Classical

/-- A non-zero meeting count with `n` edges gives a meeting pair of arcs, split `i + (n - i)` with `i ∈ L`. -/
theorem pick_meetN {τ : ℤ → ZMod 3} {k : ℤ} {a b e f : ℤ × ℤ} (hab : a ≠ b) (hef : e ≠ f) {n : ℕ} {L : List ℕ}
    (hL : ∀ i, i ≤ n → 2 ≤ i → 2 ≤ n - i → i % 2 = 0 → i ∈ L) (h : meetCountL τ k a b e f n ≠ 0) :
    ∃ i, i ∈ L ∧ i ≤ n ∧ ∃ l₁ ∈ arcList τ k a b i, ∃ l₂ ∈ arcList τ k e f (n - i), disjB l₁ l₂ = false := by
  unfold meetCountL at h
  obtain ⟨i, hi, hne⟩ := Finset.exists_ne_zero_of_sum_ne_zero h
  have hin : i ≤ n := by simpa [Nat.lt_succ_iff] using hi
  obtain ⟨⟨l₁, l₂⟩, hm⟩ := List.exists_mem_of_length_pos (by exact_mod_cast Nat.pos_of_ne_zero (by exact_mod_cast hne))
  obtain ⟨hp, hd⟩ := List.mem_filter.mp hm
  obtain ⟨h1, h2⟩ := List.mem_product.mp hp
  have ne1 : arcList τ k a b i ≠ [] := List.ne_nil_of_mem h1
  have ne2 : arcList τ k e f (n - i) ≠ [] := List.ne_nil_of_mem h2
  have c1 : ¬ (i % 2 = 1 ∨ i = 0) := fun hc => ne1 (arcList_nil hab hc)
  have c2 : ¬ ((n - i) % 2 = 1 ∨ n - i = 0) := fun hc => ne2 (arcList_nil hef hc)
  have g1 : 2 ≤ i := by omega
  have g2 : 2 ≤ n - i := by omega
  exact ⟨i, hL i hin g1 g2 (by omega), hin, l₁, h1, l₂, h2, by simpa using hd⟩

theorem class_in_ZN {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {b₀ : ℤ × ℤ}
    (hb₀ : (b₀.1 : ZMod 3) = σ k ∧ (b₀.2 : ZMod 3) = σ k) {Z : Finset (Finset (ℤ × ℤ))} {n : ℕ} (hn : n ≤ 8)
    {L : List ℕ} (hL : ∀ i, i ≤ n → 2 ≤ i → 2 ≤ n - i → i % 2 = 0 → i ∈ L)
    (hcheck : ∀ q ∈ candQuadsN σ k b₀ L n, nrm (toSet q) ∈ Z ∧ nrm (gP c (toSet q)) ∈ Z)
    {x y z t : ℤ × ℤ} (hD : Dist4 x y z t)
    (hV : ∀ p ∈ ({x, y, z, t} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k)
    (hA : Af σ k c {x, y, z, t} (pr2 x y ∪ pr2 z t) n ≠ 0) : nrm {x, y, z, t} ∈ Z := by
  obtain ⟨hxy, hxz, hxt, hyz, hyt, hzt⟩ := hD
  have hdis : ∀ p ∈ ({x, y} : Finset (ℤ × ℤ)), ∀ q ∈ ({z, t} : Finset (ℤ × ℤ)), p ≠ q := by
    intro p hp q hq; simp only [Finset.mem_insert, Finset.mem_singleton] at hp hq
    rcases hp with rfl | rfl <;> rcases hq with rfl | rfl <;> assumption
  rw [Af_four_enum hc hV hdis hxy hzt] at hA
  have hne : ({x, y, z, t} : Finset (ℤ × ℤ)).Nonempty := ⟨x, by simp⟩
  have gc : ∀ p ∈ ({x, y, z, t} : Finset (ℤ × ℤ)), ((c - p).1 : ZMod 3) = σ k ∧ ((c - p).2 : ZMod 3) = σ k := by
    intro p hp; obtain ⟨h1, h2⟩ := hV p hp; unfold GoodCentre at hc
    simp only [Prod.fst_sub, Prod.snd_sub, Int.cast_sub, hc.1, hc.2, h1, h2]; constructor <;> ring
  by_cases hP : meetCountL σ k x y z t n = 0
  · rw [hP, sub_zero] at hA
    obtain ⟨i, hi, hin, l₁, h1, l₂, h2, hm⟩ := pick_meetN (by intro h; exact hxy (by simpa using h))
      (by intro h; exact hzt (by simpa using h)) hL hA
    have hy' := gc y (by simp); have ht' := gc t (by simp)
    have hDg : Dist4 (c - x) (c - y) (c - z) (c - t) := dist4_g c ⟨hxy, hxz, hxt, hyz, hyt, hzt⟩
    obtain ⟨q, hq, hqs⟩ := meet_in_candN hDg hn hi hin h1 h2 hm (goodVec_of_res hb₀ hy') (mod3_of_res ht' hy')
    have := (hcheck q hq).2
    rw [hqs] at this
    have hg : gP c (trP (b₀ - (c - y)) {c - x, c - y, c - z, c - t}) = trP (-(b₀ - (c - y))) {x, y, z, t} := by
      rw [gP_trP, ← gP_quad, gP_gP]
    rw [hg, nrm_good (goodVec_neg (goodVec_of_res hb₀ hy')) hne] at this
    exact this
  · obtain ⟨i, hi, hin, l₁, h1, l₂, h2, hm⟩ := pick_meetN hxy hzt hL hP
    have hy' := hV y (by simp); have ht' := hV t (by simp)
    obtain ⟨q, hq, hqs⟩ := meet_in_candN ⟨hxy, hxz, hxt, hyz, hyt, hzt⟩ hn hi hin h1 h2 hm (goodVec_of_res hb₀ hy')
      (mod3_of_res ht' hy')
    have := (hcheck q hq).1
    rwa [hqs, nrm_good (goodVec_of_res hb₀ hy') hne] at this

theorem class_of_AfN {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {b₀ : ℤ × ℤ}
    (hb₀ : (b₀.1 : ZMod 3) = σ k ∧ (b₀.2 : ZMod 3) = σ k) {Z : Finset (Finset (ℤ × ℤ))} {n : ℕ} (hn : n ≤ 8)
    {L : List ℕ} (hL : ∀ i, i ≤ n → 2 ≤ i → 2 ≤ n - i → i % 2 = 0 → i ∈ L)
    (hcheck : ∀ q ∈ candQuadsN σ k b₀ L n, nrm (toSet q) ∈ Z ∧ nrm (gP c (toSet q)) ∈ Z)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k)
    {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} (hA : Af σ k c {p₁, p₂, p₃, p₄} N n ≠ 0) : nrm {p₁, p₂, p₃, p₄} ∈ Z := by
  have hN := Af_ne_zero_mem hD hA
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  unfold Mt at hN
  simp only [Finset.mem_insert, Finset.mem_singleton] at hN
  rcases hN with e | e | e <;> rw [e] at hA
  · exact class_in_ZN hc hb₀ hn hL hcheck ⟨h12, h13, h14, h23, h24, h34⟩ hV hA
  · rw [quad_perm2] at hA hV ⊢
    exact class_in_ZN hc hb₀ hn hL hcheck ⟨h13, h12, h14, h23.symm, h34, h24⟩ hV hA
  · rw [quad_perm3] at hA hV ⊢
    exact class_in_ZN hc hb₀ hn hL hcheck ⟨h14, h12, h13, h24.symm, h34.symm, h23⟩ hV hA

/-- **Completeness of the shape list at l = 18**, from the two candidate checks (far sides of 6 and of 8 edges). -/
theorem G18_complete {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) (v : Atom) {b₀ : ℤ × ℤ}
    (hb₀ : (b₀.1 : ZMod 3) = σ k ∧ (b₀.2 : ZMod 3) = σ k) {Z : Finset (Finset (ℤ × ℤ))}
    (hcheck6 : ∀ q ∈ candQuadsN σ k b₀ [2, 4] 6, nrm (toSet q) ∈ Z ∧ nrm (gP c (toSet q)) ∈ Z)
    (hcheck8 : ∀ q ∈ candQuadsN σ k b₀ [2, 4, 6] 8, nrm (toSet q) ∈ Z ∧ nrm (gP c (toSet q)) ∈ Z) :
    ∀ P, G18 σ k c v P ≠ 0 → nrm P ∈ Z := by
  intro P h
  unfold G18 at h
  obtain ⟨x, -, hne⟩ := Finset.exists_ne_zero_of_sum_ne_zero h
  split_ifs at hne with hcond
  swap
  · exact absurd rfl hne
  have hW := left_ne_zero_of_mul hne
  have hA := right_ne_zero_of_mul hne
  obtain ⟨p₁, p₂, p₃, p₄, hD, rfl⟩ := exists_four hcond.1
  have hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k :=
    fun p hp => bondS_vert_iff.mp (bonds_of_Wc hW p hp)
  rcases hcond.2 with ⟨-, hs⟩ | ⟨-, hs⟩ <;> rw [hs] at hA
  · exact class_of_AfN hc hb₀ (by norm_num) (fun i h1 h2 h3 h4 => by interval_cases i <;> simp_all) hcheck8 hD hV hA
  · exact class_of_AfN hc hb₀ (by norm_num) (fun i h1 h2 h3 h4 => by interval_cases i <;> simp_all) hcheck6 hD hV hA

end

end LoopEqualityProof
