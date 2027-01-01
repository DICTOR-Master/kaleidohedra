module

public import DodAngles.WinMain
public import DodAngles.PropSD0
public import DodAngles.PropSD1
public import DodAngles.PropSD2
public import DodAngles.PropSD3

@[expose] public section

/-!
# Proposition 5(c) of the paper (property S fails for 312 pairs of the dodecahedron), and the split of Theorem 4(a)

* `lin_iff`, `counts`: of the 2256 ordered pairs of middle cones, the linear ones (`det(a + x b) ≡ 0`, `isLin_iff`)
  are those of `linKeys`: 192 pairs;
* `propS_iff`: a quadratic pair has property (S) iff it is in `sKeys` (1752 pairs), and not iff in `fKeys` (312 pairs);
* `window_split`: the 156 non-empty windows of Theorem 4(a) are 48 linear pairs and 108 quadratic pairs, all of the
  108 in `fKeys` (as Proposition 5(a) requires);
* `linear_partners_disjoint` (Theorem 4(a), last sentence): the windows of the two linear partners of one cone are
  disjoint.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

abbrev PEnt := ℕ × ℕ × ℕ × ℕ × ℕ × List ℕ × ℕ

def propAll : List PEnt := PropSD0D ++ PropSD1D ++ PropSD2D ++ PropSD3D

lemma propAll_ok : propAll.all pOK = true := by
  simp only [propAll, List.all_append, PropSD0D_ok, PropSD1D_ok, PropSD2D_ok, PropSD3D_ok, Bool.and_self]

def pkey (x : PEnt) : ℕ × ℕ := (x.1, x.2.1)

lemma propAll_keys : propAll.map pkey = midPairs := by decide +kernel

/-- The window flags agree with Theorem 4(a). -/
lemma propAll_windows : (propAll.filter (fun x => x.2.2.2.2.2.2 == 1)).map pkey = nonEmptyW := by decide +kernel

def linKeys : List (ℕ × ℕ) := (propAll.filter (fun x => x.2.2.1 == 0)).map pkey
def sKeys : List (ℕ × ℕ) := (propAll.filter (fun x => x.2.2.1 == 1)).map pkey
def fKeys : List (ℕ × ℕ) := (propAll.filter (fun x => x.2.2.1 == 2)).map pkey

lemma counts : linKeys.length = 192 ∧ sKeys.length = 1752 ∧ fKeys.length = 312 := by decide +kernel

lemma window_split : (propAll.filter (fun x => x.2.2.2.2.2.2 == 1 && x.2.2.1 == 0)).length = 48 ∧
    (propAll.filter (fun x => x.2.2.2.2.2.2 == 1 && x.2.2.1 == 1)).length = 0 ∧
    (propAll.filter (fun x => x.2.2.2.2.2.2 == 1 && x.2.2.1 == 2)).length = 108 := by decide +kernel

lemma tags_ok : propAll.all (fun x => x.2.2.1 == 0 || x.2.2.1 == 1 || x.2.2.1 == 2) = true := by
  decide +kernel

lemma pOK_tag {x : PEnt} (h : pOK x = true) :
    (x.2.2.1 = 0 ∧ isLin (cone x.1) (cone x.2.1) = true) ∨
    (x.2.2.1 = 1 ∧ isLin (cone x.1) (cone x.2.1) = false ∧ propS (cone x.1) (cone x.2.1)) ∨
    (x.2.2.1 ≠ 0 ∧ x.2.2.1 ≠ 1 ∧ isLin (cone x.1) (cone x.2.1) = false ∧ ¬ propS (cone x.1) (cone x.2.1)) := by
  unfold pOK at h
  split_ifs at h with h0 h1
  · exact Or.inl ⟨h0, h⟩
  · simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
    exact Or.inr (Or.inl ⟨h1, h.1, propS_of_sOK h.2⟩)
  · simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
    exact Or.inr (Or.inr ⟨h0, h1, h.1, not_propS_of_stOK h.2⟩)

lemma entry_of {j i : ℕ} (hj : j ∈ midI) (hi : i ∈ midI) (hji : j ≠ i) :
    ∃ x ∈ propAll, x.1 = j ∧ x.2.1 = i := by
  have hp := mem_midPairs hj hi hji
  rw [← propAll_keys] at hp
  obtain ⟨x, hx, hxe⟩ := List.mem_map.mp hp
  simp only [pkey, Prod.mk.injEq] at hxe
  exact ⟨x, hx, hxe⟩

lemma mem_keys {j i k : ℕ} (h : (j, i) ∈ (propAll.filter (fun x => x.2.2.1 == k)).map pkey) :
    ∃ x ∈ propAll, x.1 = j ∧ x.2.1 = i ∧ x.2.2.1 = k := by
  obtain ⟨x, hx, hxe⟩ := List.mem_map.mp h
  obtain ⟨hx1, hx2⟩ := List.mem_filter.mp hx
  simp only [pkey, Prod.mk.injEq] at hxe
  exact ⟨x, hx1, hxe.1, hxe.2, by simpa using hx2⟩

lemma key_mem {x : PEnt} (hx : x ∈ propAll) {k : ℕ} (h : x.2.2.1 = k) :
    (x.1, x.2.1) ∈ (propAll.filter (fun x => x.2.2.1 == k)).map pkey :=
  List.mem_map.mpr ⟨x, List.mem_filter.mpr ⟨hx, by simp [h]⟩, rfl⟩

/-- The linear pairs (`det(a + x b) ≡ 0`, `isLin_iff`) among the ordered pairs of middle cones are those of `linKeys`. -/
theorem lin_iff {j i : ℕ} (hj : j ∈ midI) (hi : i ∈ midI) (hji : j ≠ i) :
    isLin (cone j) (cone i) = true ↔ (j, i) ∈ linKeys := by
  obtain ⟨x, hx, rfl, rfl⟩ := entry_of hj hi hji
  rcases pOK_tag (List.all_eq_true.mp propAll_ok x hx) with ⟨h0, hl⟩ | ⟨h1, hl, -⟩ | ⟨h0, h1, hl, -⟩
  · exact ⟨fun _ => key_mem hx h0, fun _ => hl⟩
  all_goals refine ⟨fun h => by rw [hl] at h; exact absurd h (by simp), fun hm => ?_⟩
  all_goals obtain ⟨y, hy, hy1, hy2, hy0⟩ := mem_keys hm
  all_goals rcases pOK_tag (List.all_eq_true.mp propAll_ok y hy) with ⟨-, hyl⟩ | ⟨h, -⟩ | ⟨h, -⟩
  all_goals first
    | (rw [hy1, hy2] at hyl; rw [hl] at hyl; exact absurd hyl (by simp))
    | omega

/-- **Proposition 5(c).** A quadratic pair of middle cones has property (S) iff it is in `sKeys` (1752 pairs); the
312 quadratic pairs of `fKeys` do not. -/
theorem propS_iff {j i : ℕ} (hj : j ∈ midI) (hi : i ∈ midI) (hji : j ≠ i) (hq : isLin (cone j) (cone i) = false) :
    (propS (cone j) (cone i) ↔ (j, i) ∈ sKeys) ∧ ((j, i) ∈ fKeys ↔ ¬ propS (cone j) (cone i)) := by
  obtain ⟨x, hx, rfl, rfl⟩ := entry_of hj hi hji
  have hsk : ∀ {y : PEnt}, y ∈ propAll → y.1 = x.1 → y.2.1 = x.2.1 → y.2.2.1 = 1 → propS (cone x.1) (cone x.2.1) := by
    intro y hy h1 h2 h3
    rcases pOK_tag (List.all_eq_true.mp propAll_ok y hy) with ⟨h, -⟩ | ⟨-, -, hS⟩ | ⟨-, h, -⟩
    · omega
    · rwa [h1, h2] at hS
    · omega
  have hfk : ∀ {y : PEnt}, y ∈ propAll → y.1 = x.1 → y.2.1 = x.2.1 → y.2.2.1 = 2 → ¬ propS (cone x.1) (cone x.2.1) := by
    intro y hy h1 h2 h3
    rcases pOK_tag (List.all_eq_true.mp propAll_ok y hy) with ⟨h, -⟩ | ⟨h, -⟩ | ⟨-, -, -, hS⟩
    · omega
    · omega
    · rwa [h1, h2] at hS
  rcases pOK_tag (List.all_eq_true.mp propAll_ok x hx) with ⟨-, hl⟩ | ⟨h1, -, hS⟩ | ⟨h0, h1, -, hS⟩
  · rw [hl] at hq; exact absurd hq (by simp)
  · refine ⟨⟨fun _ => key_mem hx h1, fun _ => hS⟩, ⟨fun hm => ?_, fun h => absurd hS h⟩⟩
    obtain ⟨y, hy, hy1, hy2, hy0⟩ := mem_keys hm
    exact absurd hS (hfk hy hy1 hy2 hy0)
  · have h2 : x.2.2.1 = 2 := by
      have := List.all_eq_true.mp tags_ok x hx
      simp only [Bool.or_eq_true, beq_iff_eq] at this
      omega
    refine ⟨⟨fun h => absurd h hS, fun hm => ?_⟩, ⟨fun _ => hS, fun _ => key_mem hx h2⟩⟩
    obtain ⟨y, hy, hy1, hy2, hy0⟩ := mem_keys hm
    exact hsk hy hy1 hy2 hy0

/-- **Theorem 4(a), last sentence.** The windows of the two linear partners of one cone are disjoint. -/
lemma linear_partners_ok : nonEmptyW.all (fun p => nonEmptyW.all (fun p2 =>
    !(p.1 == p2.1 && p.2 != p2.2 && isLin (cone p.1) (cone p.2) && isLin (cone p2.1) (cone p2.2)) ||
      !decide ((p.2, p2.2) ∈ nonEmptyW))) = true := by decide +kernel

theorem linear_partners_disjoint {j i1 i2 : ℕ} (h1 : (j, i1) ∈ nonEmptyW) (h2 : (j, i2) ∈ nonEmptyW)
    (l1 : isLin (cone j) (cone i1) = true) (l2 : isLin (cone j) (cone i2) = true) (h12 : i1 ≠ i2)
    {t u v : ℕ × ℕ × ℕ} (hm : ¬ inMirror (lin3n (cone j) t)) (hu : pos3 u) (hv : pos3 v)
    (s1 : sameDir (lin3n (cone j) t) (lin3n (cone i1) u)) (s2 : sameDir (lin3n (cone j) t) (lin3n (cone i2) v)) :
    False := by
  have := List.all_eq_true.mp (List.all_eq_true.mp linear_partners_ok _ h1) _ h2
  have hne : (i1, i2) ∉ nonEmptyW := fun hmem => by simp [l1, l2, h12, hmem] at this
  have hmid : ∀ {p : ℕ × ℕ}, p ∈ nonEmptyW → p.2 ∈ midI := by
    intro p hp
    have := nonEmptyW_sub hp
    simp only [midPairs, List.mem_flatMap, List.mem_map, List.mem_filter] at this
    obtain ⟨a, -, b, ⟨hb, -⟩, rfl⟩ := this
    exact hb
  exact windows_disjoint (hmid h1) (hmid h2) h12 hne hm hu hv s1 s2

end DodAngles
