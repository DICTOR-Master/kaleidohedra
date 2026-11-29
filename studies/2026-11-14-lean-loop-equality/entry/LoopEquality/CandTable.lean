module

public import Mathlib
public import LoopEquality.Complete18

@[expose] public section

/-!
# The candidate list from the arc tables

`candQuadsN` (Complete18) enumerates far arcs from every start point of a box. `candZ` builds the same candidates from
the integer-key tables of the arcs from the origin (ArcTable), shifting each second arc to its start point; every
candidate of `candQuadsN` is one of `candZ` (`candQuadsN_sub`), so a kernel check over `candZ` gives the completeness
checks `hcheck6`, `hcheck8` of `G18_complete` without re-enumerating arcs.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

def headEndZ (k : ℤ) (l : List ℤ) : Bool := match l.head? with | some z => kjZ z == k && kuZ z == 1 | none => false

def headPosZ (l : List ℤ) : ℤ × ℤ := match l.head? with | some z => (kxZ z, kyZ z) | none => (0, 0)

/-- The anchored candidates from the tables `T` (arcs from the origin as key lists). -/
def candZ (T : ℕ → List (List ℤ)) (L : List ℕ) (n : ℕ) : List ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) :=
  (L.flatMap (fun i => ((T i).filter (headEndZ 0)).flatMap (fun z₁ =>
    (boxPtsN (0, 0)).flatMap (fun f => (((((T (n - i)).filter (headEndZ 0)).map (List.map (shZ f))).filter
      (fun z₂ => !disjZ z₁ z₂)).map (fun z₂ => (headPosZ z₁, (0, 0), headPosZ z₂, f))))))).filter dist4B

theorem headEndZ_key (k : ℤ) {l : List Atom} (h : ∀ w ∈ l, InBox w) : headEndZ k (l.map keyZ) = headEnd k l := by
  cases l with
  | nil => rfl
  | cons a l =>
    obtain ⟨h1, h2, -, -⟩ := decode_keyZ (h a (by simp))
    simp only [headEndZ, headEnd, List.map_cons, List.head?_cons, endB, h1, h2]
    congr 1
    obtain ⟨j, p, u⟩ := a
    fin_cases u <;> rfl

theorem headPosZ_key {l : List Atom} (h : ∀ w ∈ l, InBox w) : headPosZ (l.map keyZ) = headPos l := by
  cases l with
  | nil => rfl
  | cons a l =>
    obtain ⟨-, -, h3, h4⟩ := decode_keyZ (h a (by simp))
    simp only [headPosZ, headPos, List.map_cons, List.head?_cons, h3, h4]

theorem headEnd_posA (k : ℤ) (t : ℤ × ℤ) (l : List Atom) : headEnd k (l.map (posA t)) = headEnd k l := by
  cases l <;> rfl

theorem res_zero3 {p : ℤ} (h : p % 3 = 0) : (p : ZMod 3) = 0 :=
  (ZMod.intCast_zmod_eq_zero_iff_dvd p 3).mpr (Int.dvd_of_emod_eq_zero h)

theorem goodVec_of_boxPtsN {f : ℤ × ℤ} (hf : f ∈ boxPtsN (0, 0)) : GoodVec f := by
  unfold boxPtsN at hf
  have h := (List.mem_filter.mp hf).2
  simp only [sub_zero, Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨res_zero3 h.1, res_zero3 h.2⟩

theorem small_of_boxPtsN {f : ℤ × ℤ} (hf : f ∈ boxPtsN (0, 0)) : |f.1| ≤ 16 ∧ |f.2| ≤ 16 := by
  unfold boxPtsN offsN at hf
  obtain ⟨hf, -⟩ := List.mem_filter.mp hf
  obtain ⟨dx, hdx, hf⟩ := List.mem_flatMap.mp hf
  obtain ⟨dy, hdy, rfl⟩ := List.mem_map.mp hf
  obtain ⟨a, ha, rfl⟩ := List.mem_map.mp hdx
  obtain ⟨b, hb, rfl⟩ := List.mem_map.mp hdy
  simp only [List.mem_range] at ha hb
  simp only [zero_add, abs_le]
  omega

/-- **Every candidate of `candQuadsN` is a candidate of `candZ`.** -/
theorem candQuadsN_sub {σ : ℤ → ZMod 3} {L L' : List ℕ} {n : ℕ} {T : ℕ → List (List ℤ)}
    (hT : TabOK σ 0 L' T) (hL : ∀ i ∈ L, i ∈ L' ∧ n - i ∈ L') :
    ∀ q ∈ candQuadsN σ 0 (0, 0) L n, q ∈ candZ T L n := by
  intro q hq
  unfold candQuadsN at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨l₁, hl₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨f, hf, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨l₂, hl₂, rfl⟩ := List.mem_map.mp hq
  obtain ⟨hl₂, hm⟩ := List.mem_filter.mp hl₂
  obtain ⟨hl₂, he₂⟩ := List.mem_filter.mp hl₂
  obtain ⟨hl₁, he₁⟩ := List.mem_filter.mp hl₁
  obtain ⟨hi1, hi2⟩ := hL i hi
  have hgf := goodVec_of_boxPtsN hf
  have hsf := small_of_boxPtsN hf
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
  unfold candZ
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

end LoopEqualityProof
