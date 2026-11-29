module

public import Mathlib
public import LoopEquality.CheckU

@[expose] public section

/-!
# Meeting pairs found from their common atom

Two far arcs from the origin's table meet after the second is shifted by `f` exactly when an atom of the first equals
an atom of the second moved by `f`; so `f` can be read off from the two atoms (`candZ2`) instead of trying every `f` of
the box (`candZ`). Every candidate of `candZ` is a candidate of `candZ2` (`candZ_sub2`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

/-- Anchored meeting pairs from pairs of table arcs and a common atom (same bilayer and sublayer). -/
def candZ2 (T : ℕ → List (List ℤ)) (L : List ℕ) (n : ℕ) : List Quad :=
  (L.flatMap (fun i => ((T i).filter (headEndZ 0)).flatMap (fun z₁ => ((T (n - i)).filter (headEndZ 0)).flatMap
    (fun z₂ => z₁.flatMap (fun a => (z₂.filter (fun b => kjZ a == kjZ b && kuZ a == kuZ b)).map (fun b =>
      (headPosZ z₁, ((0 : ℤ), (0 : ℤ)), headPosZ z₂ + (kxZ a - kxZ b, kyZ a - kyZ b),
        (kxZ a - kxZ b, kyZ a - kyZ b)))))))).filter dist4B

theorem headPos_posA (f : ℤ × ℤ) {l : List Atom} (hl : l ≠ []) : headPos (l.map (posA f)) = headPos l + f := by
  cases l with
  | nil => exact absurd rfl hl
  | cons a l => rfl

theorem inBox_posA {f : ℤ × ℤ} (hf : |f.1| ≤ 16 ∧ |f.2| ≤ 16) {w : Atom} (hw : SmallP 100 w.2.1) :
    InBox (posA f w) := by
  unfold SmallP at hw; unfold InBox posA
  simp only [Prod.fst_add, Prod.snd_add]
  have a1 := abs_le.mp hw.1; have a2 := abs_le.mp hw.2; have a3 := abs_le.mp hf.1; have a4 := abs_le.mp hf.2
  exact ⟨abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩⟩

theorem inBox_of_small {w : Atom} (hw : SmallP 100 w.2.1) : InBox w := by
  unfold SmallP at hw; unfold InBox
  exact ⟨hw.1.trans (by norm_num), hw.2.trans (by norm_num)⟩

/-- **Every candidate of `candZ` is a candidate of `candZ2`.** -/
theorem candZ_sub2 {σ : ℤ → ZMod 3} {L L' : List ℕ} {n : ℕ} {T : ℕ → List (List ℤ)}
    (hT : TabOK σ 0 L' T) (hL : ∀ i ∈ L, i ∈ L' ∧ n - i ∈ L') :
    ∀ q ∈ candZ T L n, q ∈ candZ2 T L n := by
  intro q hq
  unfold candZ at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₁, hz₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨f, hf, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₂, hz₂, rfl⟩ := List.mem_map.mp hq
  obtain ⟨hz₂, hm⟩ := List.mem_filter.mp hz₂
  obtain ⟨z₀, hz₀, rfl⟩ := List.mem_map.mp hz₂
  obtain ⟨hi1, hi2⟩ := hL i hi
  have hsf := small_of_boxPtsN hf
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
  have Bf : InBox (posA f w₀) := inBox_posA hsf (N₀ w₀ hw₀)
  have hk' : keyZ w₁ = keyZ (posA f w₀) := by rw [keyZ_posA]; rw [← hk]; simp [shZ]
  have hw : w₁ = posA f w₀ := keyZ_inj B₁ Bf hk'
  obtain ⟨j₁, u₁, x₁, y₁⟩ := decode_keyZ B₁
  obtain ⟨j₀, u₀, x₀, y₀⟩ := decode_keyZ B₀
  have hl₀ne : l₀ ≠ [] := by rintro rfl; simp [headEndZ] at he₀
  have hhead : headPosZ ((l₀.map keyZ).map (shZ f)) = headPosZ (l₀.map keyZ) + f := by
    have e : (l₀.map keyZ).map (shZ f) = (l₀.map (posA f)).map keyZ := by
      simp only [List.map_map]; apply List.map_congr_left; intro w _; simp [shZ, keyZ_posA]
    have B₂ : ∀ w ∈ l₀.map (posA f), InBox w := by
      intro w hw; obtain ⟨w', hw', rfl⟩ := List.mem_map.mp hw; exact inBox_posA hsf (N₀ w' hw')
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

/-- The completeness test over `candZ2` gives it over `candZ`. -/
theorem check_of_candZ2 {σ : ℤ → ZMod 3} {U : List Quad} {L L' : List ℕ} {n : ℕ} {T : ℕ → List (List ℤ)}
    (hT : TabOK σ 0 L' T) (hL : ∀ i ∈ L, i ∈ L' ∧ n - i ∈ L') (h : (candZ2 T L n).all (okU U) = true) :
    ∀ q ∈ candZ T L n, nrm (toSet q) ∈ (U.map toSet).toFinset ∧ nrm (gP (0, 0) (toSet q)) ∈ (U.map toSet).toFinset := by
  intro q hq
  have h2 := candZ_sub2 hT hL q hq
  have hd : dist4B q = true := (List.mem_filter.mp hq).2
  exact okU_spec hd (List.all_eq_true.mp h q h2)

end LoopEqualityProof
