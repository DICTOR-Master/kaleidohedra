module

public import Mathlib
public import LoopEquality.Cand2
public import LoopEquality.Data20C_1_0
public import LoopEquality.Data20C_1_2
public import LoopEquality.FarNeg20

@[expose] public section

/-!
# The list of shapes at l = 20 misses nothing

As `Complete18`, for far sides of `n ≤ 10` edges: a meeting pair of far arcs with `i` and `n - i` edges, moved so that
the first ends at the origin, has its second end within `2n ≤ 20` of the origin; so the second arc starts at a point of
the box of radius 20 (`boxPts20`) and the pair is a candidate of `candQuads20`. Every candidate of `candQuads20` is one of
`candZ20` (built from the arc tables) and every candidate of `candZ20` one of `candZ2` (read off from a common atom), whose
classes the length-20 data checks are in `U20` (`hall20_…`). So, for each of the four far letter patterns and far sides
of 6, 8 or 10 edges, a non-zero far count on four crossing points has its class in `Z20` (`Af20_complete_…`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

def offs20 : List ℤ := (List.range 41).map (fun n : ℕ => (n : ℤ) - 20)

/-- Points `b₀ + d` with `d` a lattice vector, `|d| ≤ 20` in both coordinates. -/
def boxPts20 (b₀ : ℤ × ℤ) : List (ℤ × ℤ) :=
  (offs20.flatMap (fun dx => offs20.map (fun dy => (b₀.1 + dx, b₀.2 + dy)))).filter
    (fun p => (p.1 - b₀.1) % 3 == 0 && (p.2 - b₀.2) % 3 == 0)

theorem mem_offs20 {d : ℤ} (h : |d| ≤ 20) : d ∈ offs20 := by
  rw [abs_le] at h
  exact List.mem_map.mpr ⟨(d + 20).toNat, List.mem_range.mpr (by omega), by omega⟩

theorem mem_boxPts20 {b₀ p : ℤ × ℤ} (h1 : |p.1 - b₀.1| ≤ 20) (h2 : |p.2 - b₀.2| ≤ 20) (h3 : (p.1 - b₀.1) % 3 = 0)
    (h4 : (p.2 - b₀.2) % 3 = 0) : p ∈ boxPts20 b₀ := by
  unfold boxPts20
  refine List.mem_filter.mpr ⟨List.mem_flatMap.mpr ⟨p.1 - b₀.1, mem_offs20 h1,
    List.mem_map.mpr ⟨p.2 - b₀.2, mem_offs20 h2, by ext <;> simp⟩⟩, by simp [h3, h4]⟩

/-- Anchored meeting pairs of far arcs with `i ∈ L` and `n - i` edges, second start in the box of radius 20. -/
def candQuads20 (τ : ℤ → ZMod 3) (k : ℤ) (b₀ : ℤ × ℤ) (L : List ℕ) (n : ℕ) :
    List ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) :=
  (L.flatMap (fun i => ((ext τ k i [upA k b₀]).filter (headEnd k)).flatMap (fun l₁ =>
    (boxPts20 b₀).flatMap (fun f => ((((ext τ k (n - i) [upA k f]).filter (headEnd k)).filter
      (fun l₂ => !disjB l₁ l₂)).map (fun l₂ => (headPos l₁, b₀, headPos l₂, f))))))).filter dist4B

theorem meet_in_cand20 {τ : ℤ → ZMod 3} {k : ℤ} {a b e f b₀ : ℤ × ℤ} (hD : Dist4 a b e f) {L : List ℕ} {n i : ℕ}
    (hn : n ≤ 10) (hi : i ∈ L) (hin : i ≤ n)
    {l₁ l₂ : List Atom} (h1 : l₁ ∈ arcList τ k a b i) (h2 : l₂ ∈ arcList τ k e f (n - i)) (hm : disjB l₁ l₂ = false)
    (ht : GoodVec (b₀ - b)) (hf3 : ((f - b).1) % 3 = 0 ∧ ((f - b).2) % 3 = 0) :
    ∃ q ∈ candQuads20 τ k b₀ L n, toSet q = trP (b₀ - b) {a, b, e, f} := by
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
  have hn' : (n : ℤ) ≤ 10 := by exact_mod_cast hn
  rw [hc] at c1 c2
  have hbox : f + t ∈ boxPts20 b₀ := by
    apply mem_boxPts20
    · simp only [Prod.fst_add, t, Prod.fst_sub]; rw [abs_le] at b1 c1 ⊢; constructor <;> linarith [b1.1, b1.2, c1.1, c1.2]
    · simp only [Prod.snd_add, t, Prod.snd_sub]; rw [abs_le] at b2 c2 ⊢; constructor <;> linarith [b2.1, b2.2, c2.1, c2.2]
    · simp only [Prod.fst_add, t, Prod.fst_sub]; simp only [Prod.fst_sub] at hf3; omega
    · simp only [Prod.snd_add, t, Prod.snd_sub]; simp only [Prod.snd_sub] at hf3; omega
  refine ⟨(a + t, b₀, e + t, f + t), ?_, ?_⟩
  · unfold candQuads20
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

theorem class_in_Z20 {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {b₀ : ℤ × ℤ}
    (hb₀ : (b₀.1 : ZMod 3) = σ k ∧ (b₀.2 : ZMod 3) = σ k) {Z : Finset (Finset (ℤ × ℤ))} {n : ℕ} (hn : n ≤ 10)
    {L : List ℕ} (hL : ∀ i, i ≤ n → 2 ≤ i → 2 ≤ n - i → i % 2 = 0 → i ∈ L)
    (hcheck : ∀ q ∈ candQuads20 σ k b₀ L n, nrm (toSet q) ∈ Z ∧ nrm (gP c (toSet q)) ∈ Z)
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
    obtain ⟨q, hq, hqs⟩ := meet_in_cand20 hDg hn hi hin h1 h2 hm (goodVec_of_res hb₀ hy') (mod3_of_res ht' hy')
    have := (hcheck q hq).2
    rw [hqs] at this
    have hg : gP c (trP (b₀ - (c - y)) {c - x, c - y, c - z, c - t}) = trP (-(b₀ - (c - y))) {x, y, z, t} := by
      rw [gP_trP, ← gP_quad, gP_gP]
    rw [hg, nrm_good (goodVec_neg (goodVec_of_res hb₀ hy')) hne] at this
    exact this
  · obtain ⟨i, hi, hin, l₁, h1, l₂, h2, hm⟩ := pick_meetN hxy hzt hL hP
    have hy' := hV y (by simp); have ht' := hV t (by simp)
    obtain ⟨q, hq, hqs⟩ := meet_in_cand20 ⟨hxy, hxz, hxt, hyz, hyt, hzt⟩ hn hi hin h1 h2 hm (goodVec_of_res hb₀ hy')
      (mod3_of_res ht' hy')
    have := (hcheck q hq).1
    rwa [hqs, nrm_good (goodVec_of_res hb₀ hy') hne] at this

theorem class_of_Af20 {σ : ℤ → ZMod 3} {k : ℤ} {c : ℤ × ℤ} (hc : GoodCentre σ k c) {b₀ : ℤ × ℤ}
    (hb₀ : (b₀.1 : ZMod 3) = σ k ∧ (b₀.2 : ZMod 3) = σ k) {Z : Finset (Finset (ℤ × ℤ))} {n : ℕ} (hn : n ≤ 10)
    {L : List ℕ} (hL : ∀ i, i ≤ n → 2 ≤ i → 2 ≤ n - i → i % 2 = 0 → i ∈ L)
    (hcheck : ∀ q ∈ candQuads20 σ k b₀ L n, nrm (toSet q) ∈ Z ∧ nrm (gP c (toSet q)) ∈ Z)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k)
    {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} (hA : Af σ k c {p₁, p₂, p₃, p₄} N n ≠ 0) : nrm {p₁, p₂, p₃, p₄} ∈ Z := by
  have hN := Af_ne_zero_mem hD hA
  obtain ⟨h12, h13, h14, h23, h24, h34⟩ := hD
  unfold Mt at hN
  simp only [Finset.mem_insert, Finset.mem_singleton] at hN
  rcases hN with e | e | e <;> rw [e] at hA
  · exact class_in_Z20 hc hb₀ hn hL hcheck ⟨h12, h13, h14, h23, h24, h34⟩ hV hA
  · rw [quad_perm2] at hA hV ⊢
    exact class_in_Z20 hc hb₀ hn hL hcheck ⟨h13, h12, h14, h23.symm, h34, h24⟩ hV hA
  · rw [quad_perm3] at hA hV ⊢
    exact class_in_Z20 hc hb₀ hn hL hcheck ⟨h14, h12, h13, h24.symm, h34.symm, h23⟩ hV hA

end

/-- The anchored candidates from the tables `T`, second start in the box of radius 20. -/
def candZ20 (T : ℕ → List (List ℤ)) (L : List ℕ) (n : ℕ) : List ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) :=
  (L.flatMap (fun i => ((T i).filter (headEndZ 0)).flatMap (fun z₁ =>
    (boxPts20 (0, 0)).flatMap (fun f => (((((T (n - i)).filter (headEndZ 0)).map (List.map (shZ f))).filter
      (fun z₂ => !disjZ z₁ z₂)).map (fun z₂ => (headPosZ z₁, (0, 0), headPosZ z₂, f))))))).filter dist4B

theorem goodVec_of_boxPts20 {f : ℤ × ℤ} (hf : f ∈ boxPts20 (0, 0)) : GoodVec f := by
  unfold boxPts20 at hf
  have h := (List.mem_filter.mp hf).2
  simp only [sub_zero, Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨res_zero3 h.1, res_zero3 h.2⟩

theorem small_of_boxPts20 {f : ℤ × ℤ} (hf : f ∈ boxPts20 (0, 0)) : |f.1| ≤ 20 ∧ |f.2| ≤ 20 := by
  unfold boxPts20 offs20 at hf
  obtain ⟨hf, -⟩ := List.mem_filter.mp hf
  obtain ⟨dx, hdx, hf⟩ := List.mem_flatMap.mp hf
  obtain ⟨dy, hdy, rfl⟩ := List.mem_map.mp hf
  obtain ⟨a, ha, rfl⟩ := List.mem_map.mp hdx
  obtain ⟨b, hb, rfl⟩ := List.mem_map.mp hdy
  simp only [List.mem_range] at ha hb
  simp only [zero_add, abs_le]
  omega

/-- **Every candidate of `candQuads20` is a candidate of `candZ20`.** -/
theorem candQuads20_sub {σ : ℤ → ZMod 3} {L L' : List ℕ} {n : ℕ} {T : ℕ → List (List ℤ)}
    (hT : TabOK σ 0 L' T) (hL : ∀ i ∈ L, i ∈ L' ∧ n - i ∈ L') :
    ∀ q ∈ candQuads20 σ 0 (0, 0) L n, q ∈ candZ20 T L n := by
  intro q hq
  unfold candQuads20 at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨l₁, hl₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨f, hf, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨l₂, hl₂, rfl⟩ := List.mem_map.mp hq
  obtain ⟨hl₂, hm⟩ := List.mem_filter.mp hl₂
  obtain ⟨hl₂, he₂⟩ := List.mem_filter.mp hl₂
  obtain ⟨hl₁, he₁⟩ := List.mem_filter.mp hl₁
  obtain ⟨hi1, hi2⟩ := hL i hi
  have hgf := goodVec_of_boxPts20 hf
  have hsf := small_of_boxPts20 hf
  -- the second arc is a translate of an arc from the origin
  have h0 : [upA 0 f] = [upA (0 : ℤ) (0, 0)].map (posA f) := by
    rw [List.map_singleton, upA_posA]; congr 2; ext <;> simp
  rw [h0, ext_posA hgf] at hl₂
  obtain ⟨l₀, hl₀, rfl⟩ := List.mem_map.mp hl₂
  have B₁ : ∀ w ∈ l₁, InBox w := hT.inBox i hi1 l₁ hl₁
  have B₀ : ∀ w ∈ l₀, InBox w := hT.inBox (n - i) hi2 l₀ hl₀
  have B₂ : ∀ w ∈ l₀.map (posA f), InBox w := by
    intro w hw
    obtain ⟨w₀, hw₀, rfl⟩ := List.mem_map.mp hw
    have h := hT.near (n - i) hi2 l₀ hl₀ w₀ hw₀
    unfold SmallP at h; unfold InBox posA
    simp only [Prod.fst_add, Prod.snd_add]
    have a1 := abs_le.mp h.1; have a2 := abs_le.mp h.2; have a3 := abs_le.mp hsf.1; have a4 := abs_le.mp hsf.2
    exact ⟨abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩⟩
  have key₂ : (l₀.map keyZ).map (shZ f) = (l₀.map (posA f)).map keyZ := by
    simp only [List.map_map]; apply List.map_congr_left; intro w _; simp [shZ, keyZ_posA]
  unfold candZ20
  refine List.mem_filter.mpr ⟨?_, hd⟩
  refine List.mem_flatMap.mpr ⟨i, hi, List.mem_flatMap.mpr ⟨l₁.map keyZ, ?_, List.mem_flatMap.mpr ⟨f, hf, ?_⟩⟩⟩
  · refine List.mem_filter.mpr ⟨?_, by rw [headEndZ_key 0 B₁]; exact he₁⟩
    rw [← hT.eq i hi1]; exact List.mem_map_of_mem hl₁
  · refine List.mem_map.mpr ⟨(l₀.map (posA f)).map keyZ, List.mem_filter.mpr ⟨?_, ?_⟩, ?_⟩
    · rw [← key₂]
      refine List.mem_map.mpr ⟨l₀.map keyZ, List.mem_filter.mpr ⟨?_, ?_⟩, rfl⟩
      · rw [← hT.eq (n - i) hi2]; exact List.mem_map_of_mem hl₀
      · rw [headEndZ_key 0 B₀, ← headEnd_posA 0 f]; exact he₂
    · rw [← disjB_eq_disjZ B₁ B₂]; exact hm
    · rw [headPosZ_key B₁, headPosZ_key B₂]

theorem inBox_posA20 {f : ℤ × ℤ} (hf : |f.1| ≤ 20 ∧ |f.2| ≤ 20) {w : Atom} (hw : SmallP 100 w.2.1) :
    InBox (posA f w) := by
  unfold SmallP at hw; unfold InBox posA
  simp only [Prod.fst_add, Prod.snd_add]
  have a1 := abs_le.mp hw.1; have a2 := abs_le.mp hw.2; have a3 := abs_le.mp hf.1; have a4 := abs_le.mp hf.2
  exact ⟨abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩⟩

/-- **Every candidate of `candZ20` is a candidate of `candZ2`.** -/
theorem candZ20_sub2 {σ : ℤ → ZMod 3} {L L' : List ℕ} {n : ℕ} {T : ℕ → List (List ℤ)}
    (hT : TabOK σ 0 L' T) (hL : ∀ i ∈ L, i ∈ L' ∧ n - i ∈ L') :
    ∀ q ∈ candZ20 T L n, q ∈ candZ2 T L n := by
  intro q hq
  unfold candZ20 at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₁, hz₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨f, hf, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₂, hz₂, rfl⟩ := List.mem_map.mp hq
  obtain ⟨hz₂, hm⟩ := List.mem_filter.mp hz₂
  obtain ⟨z₀, hz₀, rfl⟩ := List.mem_map.mp hz₂
  obtain ⟨hi1, hi2⟩ := hL i hi
  have hsf := small_of_boxPts20 hf
  -- the tables' lists are key lists of enumerated arcs
  obtain ⟨hz₁T, he₁⟩ := List.mem_filter.mp hz₁
  obtain ⟨hz₀T, he₀⟩ := List.mem_filter.mp hz₀
  rw [← hT.eq i hi1] at hz₁T
  rw [← hT.eq (n - i) hi2] at hz₀T
  obtain ⟨l₁, hl₁, rfl⟩ := List.mem_map.mp hz₁T
  obtain ⟨l₀, hl₀, rfl⟩ := List.mem_map.mp hz₀T
  have N₁ := hT.near i hi1 l₁ hl₁
  have N₀ := hT.near (n - i) hi2 l₀ hl₀
  -- a common key
  have hm' : disjZ (l₁.map keyZ) ((l₀.map keyZ).map (shZ f)) = false := by simpa using hm
  obtain ⟨k, hk₁, hk₂⟩ : ∃ k, k ∈ l₁.map keyZ ∧ k ∈ (l₀.map keyZ).map (shZ f) := by
    have h : ¬ ∀ w ∈ l₁.map keyZ, w ∉ (l₀.map keyZ).map (shZ f) := fun h => by
      rw [disjZ_iff.mpr h] at hm'; exact Bool.noConfusion hm'
    push Not at h
    exact h
  obtain ⟨w₁, hw₁, rfl⟩ := List.mem_map.mp hk₁
  obtain ⟨k₀, hk₀, hk⟩ := List.mem_map.mp hk₂
  obtain ⟨w₀, hw₀, rfl⟩ := List.mem_map.mp hk₀
  have B₁ : InBox w₁ := inBox_of_small (N₁ w₁ hw₁)
  have B₀ : InBox w₀ := inBox_of_small (N₀ w₀ hw₀)
  have Bf : InBox (posA f w₀) := inBox_posA20 hsf (N₀ w₀ hw₀)
  have hk' : keyZ w₁ = keyZ (posA f w₀) := by rw [keyZ_posA]; rw [← hk]; simp [shZ]
  have hw : w₁ = posA f w₀ := keyZ_inj B₁ Bf hk'
  obtain ⟨j₁, u₁, x₁, y₁⟩ := decode_keyZ B₁
  obtain ⟨j₀, u₀, x₀, y₀⟩ := decode_keyZ B₀
  have hl₀ne : l₀ ≠ [] := by rintro rfl; simp [headEndZ] at he₀
  have hhead : headPosZ ((l₀.map keyZ).map (shZ f)) = headPosZ (l₀.map keyZ) + f := by
    have e : (l₀.map keyZ).map (shZ f) = (l₀.map (posA f)).map keyZ := by
      simp only [List.map_map]; apply List.map_congr_left; intro w _; simp [shZ, keyZ_posA]
    have B₂ : ∀ w ∈ l₀.map (posA f), InBox w := by
      intro w hw; obtain ⟨w', hw', rfl⟩ := List.mem_map.mp hw; exact inBox_posA20 hsf (N₀ w' hw')
    rw [e, headPosZ_key B₂, headPosZ_key (fun w hw => inBox_of_small (N₀ w hw)), headPos_posA f hl₀ne]
  have hfe : (kxZ (keyZ w₁) - kxZ (keyZ w₀), kyZ (keyZ w₁) - kyZ (keyZ w₀)) = f := by
    rw [x₁, y₁, x₀, y₀, hw]; simp only [posA, Prod.fst_add, Prod.snd_add]; ext <;> simp
  unfold candZ2
  refine List.mem_filter.mpr ⟨?_, hd⟩
  refine List.mem_flatMap.mpr ⟨i, hi, List.mem_flatMap.mpr ⟨l₁.map keyZ, List.mem_filter.mpr ⟨?_, he₁⟩,
    List.mem_flatMap.mpr ⟨l₀.map keyZ, List.mem_filter.mpr ⟨?_, he₀⟩,
      List.mem_flatMap.mpr ⟨keyZ w₁, List.mem_map_of_mem hw₁, List.mem_map.mpr ⟨keyZ w₀,
        List.mem_filter.mpr ⟨List.mem_map_of_mem hw₀, ?_⟩, ?_⟩⟩⟩⟩⟩
  · rw [← hT.eq i hi1]; exact List.mem_map_of_mem hl₁
  · rw [← hT.eq (n - i) hi2]; exact List.mem_map_of_mem hl₀
  · rw [j₁, j₀, u₁, u₀, hw]; simp [posA]
  · rw [hfe, hhead]

/-- The completeness test over `candZ2` gives it over `candZ20`. -/
theorem check_of_candZ2C20 {σ : ℤ → ZMod 3} {U : List Quad} (hU : U.all inRQ = true) {L L' : List ℕ} {n : ℕ}
    {T : ℕ → List (List ℤ)} (hT : TabOK σ 0 L' T) (hL : ∀ i ∈ L, i ∈ L' ∧ n - i ∈ L')
    {codes : List ℤ} (hc : U.map qcode = codes) (h : (candZ2 T L n).all (okC codes) = true) :
    ∀ q ∈ candZ20 T L n, nrm (toSet q) ∈ (U.map toSet).toFinset ∧
      nrm (gP (0, 0) (toSet q)) ∈ (U.map toSet).toFinset := by
  intro q hq
  have h2 := candZ20_sub2 hT hL q hq
  have hd : dist4B q = true := (List.mem_filter.mp hq).2
  rw [← hc] at h
  exact okC_spec hU hd (List.all_eq_true.mp h q h2)

/-! ## The checks for the four far letter patterns -/

theorem hcheck20_1_0_6 : ∀ q ∈ candZ20 T20_1_0 [2, 4] 6, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20 :=
  check_of_candZ2C20 U20_inR tabOK20_1_0 (by decide) C20_eq hall20_1_0_6

theorem hcheck20_1_0_8 : ∀ q ∈ candZ20 T20_1_0 [2, 4, 6] 8, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20 :=
  check_of_candZ2C20 U20_inR tabOK20_1_0 (by decide) C20_eq hall20_1_0_8

theorem hcheck20_1_0_10 : ∀ q ∈ candZ20 T20_1_0 [2, 4, 6, 8] 10, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20 :=
  check_of_candZ2C20 U20_inR tabOK20_1_0 (by decide) C20_eq hall20_1_0_10

theorem hcheck20_1_2_6 : ∀ q ∈ candZ20 T20_1_2 [2, 4] 6, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20 :=
  check_of_candZ2C20 U20_inR tabOK20_1_2 (by decide) C20_eq hall20_1_2_6

theorem hcheck20_1_2_8 : ∀ q ∈ candZ20 T20_1_2 [2, 4, 6] 8, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20 :=
  check_of_candZ2C20 U20_inR tabOK20_1_2 (by decide) C20_eq hall20_1_2_8

theorem hcheck20_1_2_10 : ∀ q ∈ candZ20 T20_1_2 [2, 4, 6, 8] 10, nrm (toSet q) ∈ Z20 ∧ nrm (gP (0, 0) (toSet q)) ∈ Z20 :=
  check_of_candZ2C20 U20_inR tabOK20_1_2 (by decide) C20_eq hall20_1_2_10

/-! ## Completeness -/

section
open Classical

/-- **Completeness of the shape list at l = 20.** For a stacking with `σ 0 = 0` whose far arc tables are `T` and whose
checks over `candZ20` hold for far sides of 6, 8 and 10 edges: every four crossing points with a non-zero far count
of 6, 8 or 10 edges have their class in `Z`. -/
theorem Af20_complete {σ : ℤ → ZMod 3} (h00 : σ 0 = 0) (hc : GoodCentre σ 0 (0, 0)) {T : ℕ → List (List ℤ)}
    (hT : TabOK σ 0 [2, 4, 6, 8] T) {Z : Finset (Finset (ℤ × ℤ))}
    (h6 : ∀ q ∈ candZ20 T [2, 4] 6, nrm (toSet q) ∈ Z ∧ nrm (gP (0, 0) (toSet q)) ∈ Z)
    (h8 : ∀ q ∈ candZ20 T [2, 4, 6] 8, nrm (toSet q) ∈ Z ∧ nrm (gP (0, 0) (toSet q)) ∈ Z)
    (h10 : ∀ q ∈ candZ20 T [2, 4, 6, 8] 10, nrm (toSet q) ∈ Z ∧ nrm (gP (0, 0) (toSet q)) ∈ Z)
    {n : ℕ} (hn : n = 6 ∨ n = 8 ∨ n = 10) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = σ 0 ∧ (p.2 : ZMod 3) = σ 0)
    {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} (hA : Af σ 0 (0, 0) {p₁, p₂, p₃, p₄} N n ≠ 0) : nrm {p₁, p₂, p₃, p₄} ∈ Z := by
  have hb₀ : (((0 : ℤ × ℤ).1 : ℤ) : ZMod 3) = σ 0 ∧ (((0 : ℤ × ℤ).2 : ℤ) : ZMod 3) = σ 0 := by rw [h00]; simp
  rcases hn with rfl | rfl | rfl
  · exact class_of_Af20 hc (b₀ := (0, 0)) hb₀ (by norm_num) (fun i h1 h2 h3 h4 => by interval_cases i <;> simp_all)
      (fun q hq => h6 q (candQuads20_sub hT (by decide) q hq)) hD hV hA
  · exact class_of_Af20 hc (b₀ := (0, 0)) hb₀ (by norm_num) (fun i h1 h2 h3 h4 => by interval_cases i <;> simp_all)
      (fun q hq => h8 q (candQuads20_sub hT (by decide) q hq)) hD hV hA
  · exact class_of_Af20 hc (b₀ := (0, 0)) hb₀ (by norm_num) (fun i h1 h2 h3 h4 => by interval_cases i <;> simp_all)
      (fun q hq => h10 q (candQuads20_sub hT (by decide) q hq)) hD hV hA

/-- Completeness at l = 20 for the far letter pattern `(1, 0)`. -/
theorem Af20_complete_1_0 {n : ℕ} (hn : n = 6 ∨ n = 8 ∨ n = 10)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = 0 ∧ (p.2 : ZMod 3) = 0)
    {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} (hA : Af (sg 1 0) 0 (0, 0) {p₁, p₂, p₃, p₄} N n ≠ 0) :
    nrm {p₁, p₂, p₃, p₄} ∈ Z20 := by
  have h00 : sg 1 0 0 = 0 := by simp [sg]
  have hc : GoodCentre (sg 1 0) 0 (0, 0) := by unfold GoodCentre; rw [h00]; simp
  exact Af20_complete h00 hc tabOK20_1_0 hcheck20_1_0_6 hcheck20_1_0_8 hcheck20_1_0_10 hn hD (by rw [h00]; exact hV) hA

/-- Completeness at l = 20 for the far letter pattern `(1, 2)`. -/
theorem Af20_complete_1_2 {n : ℕ} (hn : n = 6 ∨ n = 8 ∨ n = 10)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = 0 ∧ (p.2 : ZMod 3) = 0)
    {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} (hA : Af (sg 1 2) 0 (0, 0) {p₁, p₂, p₃, p₄} N n ≠ 0) :
    nrm {p₁, p₂, p₃, p₄} ∈ Z20 := by
  have h00 : sg 1 2 0 = 0 := by simp [sg]
  have hc : GoodCentre (sg 1 2) 0 (0, 0) := by unfold GoodCentre; rw [h00]; simp
  exact Af20_complete h00 hc tabOK20_1_2 hcheck20_1_2_6 hcheck20_1_2_8 hcheck20_1_2_10 hn hD (by rw [h00]; exact hV) hA

/-- Completeness at l = 20 for the far letter pattern `(2, 0)`, from `(1, 0)` by the half-turn (`afc_neg`). -/
theorem Af20_complete_2_0 {n : ℕ} (hn : n = 6 ∨ n = 8 ∨ n = 10)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = 0 ∧ (p.2 : ZMod 3) = 0)
    {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} (hA : Af (sg 2 0) 0 (0, 0) {p₁, p₂, p₃, p₄} N n ≠ 0) :
    nrm {p₁, p₂, p₃, p₄} ∈ Z20 := by
  rw [show sg 2 0 = negS (sg 1 0) from funext sg_neg_2_0] at hA
  exact afc_neg (by simp [sg]) (by intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_1_0 hn hD hV hA) hn hD hV hA

/-- Completeness at l = 20 for the far letter pattern `(2, 1)`, from `(1, 2)` by the half-turn (`afc_neg`). -/
theorem Af20_complete_2_1 {n : ℕ} (hn : n = 6 ∨ n = 8 ∨ n = 10)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), (p.1 : ZMod 3) = 0 ∧ (p.2 : ZMod 3) = 0)
    {N : Finset ((ℤ × ℤ) × (ℤ × ℤ))} (hA : Af (sg 2 1) 0 (0, 0) {p₁, p₂, p₃, p₄} N n ≠ 0) :
    nrm {p₁, p₂, p₃, p₄} ∈ Z20 := by
  rw [show sg 2 1 = negS (sg 1 2) from funext sg_neg_2_1] at hA
  exact afc_neg (by simp [sg]) (by intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_1_2 hn hD hV hA) hn hD hV hA

end

end LoopEqualityProof
