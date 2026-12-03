module

public import Mathlib
public import DictoHeptahedra.Skins

@[expose] public section

/-!
# Gluing the cones: the global bond network of a skin (Theorem 8 of #126)

A build is given by `N` cones from the centre `0`, cone `t` with steps `s t 0, s t 1, s t 2` (two thirds of the edges to the
outer corners). A *closed fan* (`ClosedFan`) is the cone-adjacency hypothesis: each cone has independent steps; across the wall
opposite position `k` of cone `t` lies the cone `partner t k`, sharing the two other steps (positions matched by the
permutations `σ t k`, `σ' t k`) with its third step strictly on the other side of the wall; and two cones that are not
partners are separated by a linear form that vanishes at most along one edge ray (`SepPair`).

* `global_network`: for two different members of skin `d` (anywhere in the build), a pentagon contact happens exactly when
  their sections share a side: the bond network of skin `d` is the dual graph of the surface cut into `(d + 1)²` small
  triangles per face.
* `nbr_spec`: every member of skin `d` has exactly three bond partners, listed by `nbr`.
* `card_skinMembers`, `bond_degree`, `bond_count`: skin `d` has `N (d + 1)²` members, every member has degree 3 in the bond
  graph, and there are `3 N (d + 1)² / 2` bonds.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

open Function

/-! ## Permuting the coordinates of a cone -/

lemma mem_cell_iff (n : Z3) (x : Pt3) : x ∈ cell n ↔ ∀ i, (n i : ℝ) ≤ x i ∧ x i ≤ n i + 1 :=
  ⟨fun h i => cell_bounds h i, fun h => ⟨h 0, h 1, h 2⟩⟩

lemma tsum_eq_sum (n : Z3) (x : Pt3) : tsum n x = ∑ i, (x i - n i) := by
  simp only [tsum, Fin.sum_univ_three]

lemma isum_eq_sum (n : Z3) : isum n = ∑ i, n i := by
  simp only [isum, Fin.sum_univ_three]

lemma nonneg_iff (n : Z3) : nonneg n ↔ ∀ i, 0 ≤ n i := by
  constructor
  · rintro ⟨h0, h1, h2⟩ i
    rcases fin3_cases i with rfl | rfl | rfl
    · exact h0
    · exact h1
    · exact h2
  · intro h; exact ⟨h 0, h 1, h 2⟩

lemma mem_upTri_iff (n : Z3) (x : Pt3) : x ∈ upTri n ↔ (∀ i, (n i : ℝ) ≤ x i) ∧ tsum n x = 1 := by
  constructor
  · rintro ⟨⟨h0, h1, h2⟩, h⟩
    refine ⟨fun i => ?_, h⟩
    rcases fin3_cases i with rfl | rfl | rfl
    · exact h0
    · exact h1
    · exact h2
  · rintro ⟨h, h'⟩; exact ⟨⟨h 0, h 1, h 2⟩, h'⟩

lemma mem_downTri_iff (m : Z3) (x : Pt3) : x ∈ downTri m ↔ (∀ i, x i ≤ m i + 1) ∧ tsum m x = 2 := by
  constructor
  · rintro ⟨⟨h0, h1, h2⟩, h⟩
    refine ⟨fun i => ?_, h⟩
    rcases fin3_cases i with rfl | rfl | rfl
    · exact h0
    · exact h1
    · exact h2
  · rintro ⟨h, h'⟩; exact ⟨⟨h 0, h 1, h 2⟩, h'⟩

section Perm

variable (σ : Equiv.Perm (Fin 3))

lemma comp_symm_comp {α : Type*} (x : Fin 3 → α) : (x ∘ σ.symm) ∘ σ = x := by
  funext i; simp

lemma comp_comp_symm {α : Type*} (x : Fin 3 → α) : (x ∘ σ) ∘ σ.symm = x := by
  funext i; simp

lemma forall_perm (p : Fin 3 → Prop) : (∀ i, p (σ i)) ↔ ∀ i, p i := σ.surjective.forall.symm

lemma cell_perm (n : Z3) (x : Pt3) : x ∘ σ ∈ cell (n ∘ σ) ↔ x ∈ cell n := by
  rw [mem_cell_iff, mem_cell_iff]
  exact forall_perm σ (fun i => (n i : ℝ) ≤ x i ∧ x i ≤ n i + 1)

lemma tsum_perm (n : Z3) (x : Pt3) : tsum (n ∘ σ) (x ∘ σ) = tsum n x := by
  rw [tsum_eq_sum, tsum_eq_sum]
  exact Equiv.sum_comp σ (fun i => x i - n i)

lemma isum_perm (n : Z3) : isum (n ∘ σ) = isum n := by
  rw [isum_eq_sum, isum_eq_sum]
  exact Equiv.sum_comp σ (fun i => n i)

lemma nonneg_perm (n : Z3) : nonneg (n ∘ σ) ↔ nonneg n := by
  rw [nonneg_iff, nonneg_iff]
  exact forall_perm σ (fun i => 0 ≤ n i)

lemma mem_image_perm (S : Set Pt3) (y : Pt3) : y ∈ (fun x => x ∘ σ) '' S ↔ y ∘ σ.symm ∈ S := by
  constructor
  · rintro ⟨x, hx, rfl⟩; rwa [comp_comp_symm]
  · intro h; exact ⟨y ∘ σ.symm, h, comp_symm_comp σ y⟩

lemma piece_perm (n : Z3) : (fun x => x ∘ σ) '' piece n = piece (n ∘ σ) := by
  ext y
  rw [mem_image_perm]
  show (y ∘ σ.symm ∈ cell n ∧ tsum n (y ∘ σ.symm) ≤ 3 / 2) ↔ (y ∈ cell (n ∘ σ) ∧ tsum (n ∘ σ) y ≤ 3 / 2)
  rw [← cell_perm σ n (y ∘ σ.symm), ← tsum_perm σ n (y ∘ σ.symm), comp_symm_comp]

lemma window_perm (m : Z3) : (fun x => x ∘ σ) '' window m = window (m ∘ σ) := by
  ext y
  rw [mem_image_perm]
  show (y ∘ σ.symm ∈ cell m ∧ 3 / 2 ≤ tsum m (y ∘ σ.symm)) ↔ (y ∈ cell (m ∘ σ) ∧ 3 / 2 ≤ tsum (m ∘ σ) y)
  rw [← cell_perm σ m (y ∘ σ.symm), ← tsum_perm σ m (y ∘ σ.symm), comp_symm_comp]

lemma upTri_perm (n : Z3) : (fun x => x ∘ σ) '' upTri n = upTri (n ∘ σ) := by
  ext y
  rw [mem_image_perm, mem_upTri_iff, mem_upTri_iff, ← tsum_perm σ n (y ∘ σ.symm), comp_symm_comp]
  refine and_congr ⟨fun h i => ?_, fun h i => ?_⟩ Iff.rfl
  · have := h (σ i); simpa using this
  · have := h (σ.symm i); simpa using this

lemma downTri_perm (m : Z3) : (fun x => x ∘ σ) '' downTri m = downTri (m ∘ σ) := by
  ext y
  rw [mem_image_perm, mem_downTri_iff, mem_downTri_iff, ← tsum_perm σ m (y ∘ σ.symm), comp_symm_comp]
  refine and_congr ⟨fun h i => ?_, fun h i => ?_⟩ Iff.rfl
  · have := h (σ i); simpa using this
  · have := h (σ.symm i); simpa using this

lemma pentPiece_perm (n : Z3) (k : Fin 3) :
    (fun x => x ∘ σ) '' pentPiece n k = pentPiece (n ∘ σ) (σ.symm k) := by
  ext y
  rw [mem_image_perm]
  show (y ∘ σ.symm ∈ piece n ∧ (y ∘ σ.symm) k = n k) ↔ (y ∈ piece (n ∘ σ) ∧ y (σ.symm k) = (n ∘ σ) (σ.symm k))
  rw [← mem_image_perm, piece_perm]
  simp

lemma pentWindow_perm (m : Z3) (k : Fin 3) :
    (fun x => x ∘ σ) '' pentWindow m k = pentWindow (m ∘ σ) (σ.symm k) := by
  ext y
  rw [mem_image_perm]
  show (y ∘ σ.symm ∈ window m ∧ (y ∘ σ.symm) k = m k + 1) ↔
    (y ∈ window (m ∘ σ) ∧ y (σ.symm k) = (m ∘ σ) (σ.symm k) + 1)
  rw [← mem_image_perm, window_perm]
  simp

/-- A member with its coordinates permuted. -/
def tperm (X : Tile) : Tile := Sum.map (fun n => n ∘ σ) (fun m => m ∘ σ) X

lemma solid_perm (X : Tile) : (fun x => x ∘ σ) '' solid X = solid (tperm σ X) := by
  rcases X with n | m
  · exact piece_perm σ n
  · exact window_perm σ m

lemma sect_perm (X : Tile) : (fun x => x ∘ σ) '' sect X = sect (tperm σ X) := by
  rcases X with n | m
  · exact upTri_perm σ n
  · exact downTri_perm σ m

lemma pent_perm (X : Tile) (k : Fin 3) : (fun x => x ∘ σ) '' pent X k = pent (tperm σ X) (σ.symm k) := by
  rcases X with n | m
  · exact pentPiece_perm σ n k
  · exact pentWindow_perm σ m k

lemma inSkin_perm (d : ℕ) (X : Tile) : inSkin d (tperm σ X) ↔ inSkin d X := by
  rcases X with n | m
  · show (nonneg (n ∘ σ) ∧ isum (n ∘ σ) = d) ↔ (nonneg n ∧ isum n = d)
    rw [nonneg_perm, isum_perm]
  · show (nonneg (m ∘ σ) ∧ isum (m ∘ σ) + 1 = d) ↔ (nonneg m ∧ isum m + 1 = d)
    rw [nonneg_perm, isum_perm]

end Perm

lemma inSkin_nonneg {d : ℕ} {X : Tile} (h : inSkin d X) : nonneg (tileIdx X) := by
  rcases X with n | m
  · exact h.1
  · exact h.1

lemma cell_nonneg {n : Z3} (hn : nonneg n) {x : Pt3} (hx : x ∈ cell n) (i : Fin 3) : 0 ≤ x i := by
  have h1 := (cell_bounds hx i).1
  have h2 : (0 : ℝ) ≤ n i := by exact_mod_cast (nonneg_iff n).mp hn i
  linarith

lemma pent_sub_solid (X : Tile) (k : Fin 3) : pent X k ⊆ solid X := by
  rcases X with n | m
  · exact pentPiece_sub n k
  · exact pentWindow_sub m k

/-! ## Sets of positive length -/

/-- A set with two different points. -/
def lineSet {α : Type*} (S : Set α) : Prop := ∃ p ∈ S, ∃ q ∈ S, p ≠ q

lemma lineSet_image_iff {α β : Type*} {f : α → β} (hf : Injective f) (S : Set α) :
    lineSet (f '' S) ↔ lineSet S := by
  constructor
  · rintro ⟨_, ⟨p, hp, rfl⟩, _, ⟨q, hq, rfl⟩, hpq⟩
    exact ⟨p, hp, q, hq, fun h => hpq (by rw [h])⟩
  · rintro ⟨p, hp, q, hq, hpq⟩
    exact ⟨_, ⟨p, hp, rfl⟩, _, ⟨q, hq, rfl⟩, fun h => hpq (hf h)⟩

/-- Different members of one skin with the same shell number: their triangles share no side. -/
lemma no_line_same_sum {A B : Set Pt3} {n m : Z3} (hA : A ⊆ cell n) (hB : B ⊆ cell m) {c : ℝ} (hAl : A ⊆ level c)
    (hs : isum n = isum m) (hne : n ≠ m) : ¬ lineContact A B := by
  simp only [isum] at hs
  by_cases e0 : n 0 = m 0 <;> by_cases e1 : n 1 = m 1 <;> by_cases e2 : n 2 = m 2
  · exact absurd (funext fun l => by rcases fin3_cases l with rfl | rfl | rfl <;> assumption) hne
  · exfalso; omega
  · exfalso; omega
  · exact no_line_two_diff hA hB hAl (by decide : (1 : Fin 3) ≠ 2) e1 e2
  · exfalso; omega
  · exact no_line_two_diff hA hB hAl (by decide : (0 : Fin 3) ≠ 2) e0 e2
  · exact no_line_two_diff hA hB hAl (by decide : (0 : Fin 3) ≠ 1) e0 e1
  · exact no_line_two_diff hA hB hAl (by decide : (0 : Fin 3) ≠ 1) e0 e1

/-! ## The wall in coordinates: sections -/

lemma down_wall_pt {m : Z3} (hm : nonneg m) {x : Pt3} (hx : x ∈ downTri m) (h2 : x 2 = 0) :
    x 0 = m 0 + 1 ∧ x 1 = m 1 + 1 := by
  obtain ⟨⟨a0, a1, a2⟩, ht⟩ := hx
  simp only [tsum] at ht
  have : (0 : ℝ) ≤ m 2 := by exact_mod_cast hm.2.2
  constructor <;> linarith

lemma down_wall_not_line {m : Z3} (hm : nonneg m) {S : Set Pt3} (hS : S ⊆ downTri m ∩ {x | x 2 = 0}) :
    ¬ lineSet S := by
  rintro ⟨p, hp, q, hq, hpq⟩
  obtain ⟨hp1, hp2⟩ := hS hp
  obtain ⟨hq1, hq2⟩ := hS hq
  have a := down_wall_pt hm hp1 hp2
  have b := down_wall_pt hm hq1 hq2
  apply hpq
  funext l
  rcases fin3_cases l with rfl | rfl | rfl
  · rw [a.1, b.1]
  · rw [a.2, b.2]
  · rw [show p 2 = 0 from hp2, show q 2 = 0 from hq2]

/-- On the wall `x₂ = 0`, the sections of two members (no negative index) share a segment exactly when both are the same up
triangle sitting on the wall. -/
lemma wall_line_coord {X Y : Tile} (hX : nonneg (tileIdx X)) (hY : nonneg (tileIdx Y)) :
    lineSet (sect X ∩ sect Y ∩ {x | x 2 = 0}) ↔ ∃ n, X = Sum.inl n ∧ Y = Sum.inl n ∧ n 2 = 0 := by
  rcases X with n | m <;> rcases Y with n' | m'
  · constructor
    · rintro ⟨p, hp, q, hq, hpq⟩
      have hn : nonneg n := hX
      have hn' : nonneg n' := hY
      have h2 : n 2 = 0 := wall_idx hn (upTri_sub n hp.1.1) hp.2
      have h2' : n' 2 = 0 := wall_idx hn' (upTri_sub n' hp.1.2) hp.2
      have hcA : ∀ x ∈ upTri n ∩ upTri n' ∩ {x | x 2 = 0}, x ∈ cell n := fun x hx => upTri_sub n hx.1.1
      have hcB : ∀ x ∈ upTri n ∩ upTri n' ∩ {x | x 2 = 0}, x ∈ cell n' := fun x hx => upTri_sub n' hx.1.2
      have hl : p 0 + p 1 + p 2 = q 0 + q 1 + q 2 := by
        have a := hp.1.1.2; have b := hq.1.1.2
        simp only [tsum] at a b; linarith
      have hp2 : p 2 = q 2 := by rw [show p 2 = 0 from hp.2, show q 2 = 0 from hq.2]
      have e0 : n 0 = n' 0 := by
        by_contra h
        exact hpq (eq_of_two_level hl (by decide : (0 : Fin 3) ≠ 2) (fix_cells hcA hcB h p hp q hq) hp2)
      have e1 : n 1 = n' 1 := by
        by_contra h
        exact hpq (eq_of_two_level hl (by decide : (1 : Fin 3) ≠ 2) (fix_cells hcA hcB h p hp q hq) hp2)
      have hnn : n' = n := by
        funext l
        rcases fin3_cases l with rfl | rfl | rfl
        · exact e0.symm
        · exact e1.symm
        · rw [h2, h2']
      exact ⟨n, rfl, by rw [hnn], h2⟩
    · rintro ⟨n0, h1, h2, h3⟩
      have e1 : n = n0 := Sum.inl_injective h1
      have e2 : n' = n0 := Sum.inl_injective h2
      rw [e1, e2]
      have c2 : ((n0 2 : ℤ) : ℝ) = 0 := by exact_mod_cast h3
      refine ⟨![n0 0 + 1, n0 1, 0], ⟨⟨?_, ?_⟩, ?_⟩, ![n0 0, n0 1 + 1, 0], ⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
      rotate_right
      · intro h; have := congrFun h 0; simp at this
      all_goals
        first
        | (simp; done)
        | (refine ⟨⟨?_, ?_, ?_⟩, ?_⟩ <;> norm_num [tsum, c2])
  · refine iff_of_false (down_wall_not_line hY fun x hx => ⟨hx.1.2, hx.2⟩) ?_
    rintro ⟨n0, -, h, -⟩; exact Sum.inr_ne_inl h
  · refine iff_of_false (down_wall_not_line hX fun x hx => ⟨hx.1.1, hx.2⟩) ?_
    rintro ⟨n0, h, -, -⟩; exact Sum.inr_ne_inl h
  · refine iff_of_false (down_wall_not_line hX fun x hx => ⟨hx.1.1, hx.2⟩) ?_
    rintro ⟨n0, h, -, -⟩; exact Sum.inr_ne_inl h

/-! ## Cones with steps given as a function -/

section Fan

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The cone map from the centre `0` with steps `st`. -/
def cmap (st : Fin 3 → V) : Pt3 → V := coordMap 0 (st 0) (st 1) (st 2)

lemma cmap_eq_sum (st : Fin 3 → V) (x : Pt3) : cmap st x = ∑ i, x i • st i := by
  simp [cmap, coordMap, Fin.sum_univ_three]

lemma cmap_perm (st : Fin 3 → V) (σ : Equiv.Perm (Fin 3)) (x : Pt3) : cmap (st ∘ σ) (x ∘ σ) = cmap st x := by
  rw [cmap_eq_sum, cmap_eq_sum]
  exact Equiv.sum_comp σ (fun i => x i • st i)

lemma image_cmap_perm (st : Fin 3 → V) (σ : Equiv.Perm (Fin 3)) (S : Set Pt3) :
    cmap st '' S = cmap (st ∘ σ) '' ((fun x => x ∘ σ) '' S) := by
  rw [Set.image_image]
  congr 1
  funext x
  exact (cmap_perm st σ x).symm

/-- Independent steps. -/
def Indep (st : Fin 3 → V) : Prop := ∀ x : Pt3, cmap st x = 0 → x = 0

lemma Indep.hind {st : Fin 3 → V} (h : Indep st) :
    ∀ a b c : ℝ, a • st 0 + b • st 1 + c • st 2 = 0 → a = 0 ∧ b = 0 ∧ c = 0 := by
  intro a b c habc
  have h0 := h ![a, b, c] (by simp only [cmap, coordMap]; simpa using habc)
  exact ⟨by simpa using congrFun h0 0, by simpa using congrFun h0 1, by simpa using congrFun h0 2⟩

lemma Indep.perm {st : Fin 3 → V} (h : Indep st) (σ : Equiv.Perm (Fin 3)) : Indep (st ∘ σ) := by
  intro x hx
  rw [← comp_symm_comp σ x, cmap_perm] at hx
  have h' := h _ hx
  calc x = (x ∘ σ.symm) ∘ σ := (comp_symm_comp σ x).symm
    _ = 0 := by rw [h']; rfl

lemma Indep.inj {st : Fin 3 → V} (h : Indep st) : Injective (cmap st) :=
  coordMap_inj 0 (st 0) (st 1) (st 2) h.hind

lemma lineContact_image_iff {st : Fin 3 → V} (h : Indep st) (A B : Set Pt3) :
    lineContact (cmap st '' A) (cmap st '' B) ↔ lineContact A B := by
  show lineSet (cmap st '' A ∩ cmap st '' B) ↔ lineSet (A ∩ B)
  rw [← Set.image_inter h.inj, lineSet_image_iff h.inj]

/-! ## The canonical wall -/

/-- Two cones over the same steps `st 0, st 1` with third steps `st 2` and `st' 2 = α st 0 + β st 1 - γ st 2`, `γ > 0`:
pentagon contacts and side contacts of sections both happen exactly between the same up member on the wall. -/
theorem wall_canon {st st' : Fin 3 → V} (hi : Indep st) {α β γ : ℝ} (hγ : 0 < γ) (h0 : st' 0 = st 0)
    (h1 : st' 1 = st 1) (h2 : st' 2 = α • st 0 + β • st 1 - γ • st 2) {X Y : Tile} (hX : nonneg (tileIdx X))
    (hY : nonneg (tileIdx Y)) :
    ((∃ k l, areaContact (cmap st '' pent X k) (cmap st' '' pent Y l)) ↔
        ∃ n, X = Sum.inl n ∧ Y = Sum.inl n ∧ n 2 = 0) ∧
      (lineContact (cmap st '' sect X) (cmap st' '' sect Y) ↔ ∃ n, X = Sum.inl n ∧ Y = Sum.inl n ∧ n 2 = 0) := by
  have e : ∀ S : Set Pt3, cmap st' '' S = coordMap 0 (st 0) (st 1) (α • st 0 + β • st 1 - γ • st 2) '' S :=
    fun S => by
      show coordMap 0 (st' 0) (st' 1) (st' 2) '' S = _
      rw [h0, h1, h2]
  have e' : ∀ S : Set Pt3, cmap st '' S = coordMap 0 (st 0) (st 1) (st 2) '' S := fun S => rfl
  have hind := hi.hind
  simp only [e, e']
  refine ⟨?_, ?_⟩
  · rcases X with n | m <;> rcases Y with n' | m'
    · constructor
      · rintro ⟨k, l, hc⟩
        have hc' := areaContact_mono (Set.image_mono (pentPiece_sub n k)) (Set.image_mono (pentPiece_sub n' l)) hc
        obtain ⟨h2', h'⟩ := ((wall_piece_piece 0 (st 0) (st 1) (st 2) hind hγ hX hY).1).mp hc'
        exact ⟨n, rfl, congrArg Sum.inl h', h2'⟩
      · rintro ⟨n0, e1, e2, e3⟩
        have f1 : n = n0 := Sum.inl_injective e1
        have f2 : n' = n0 := Sum.inl_injective e2
        subst f1; subst f2
        exact ⟨2, 2, ((wall_piece_piece 0 (st 0) (st 1) (st 2) hind hγ hX hY).2).mpr ⟨e3, rfl⟩⟩
    · refine iff_of_false ?_ ?_
      · rintro ⟨k, l, hc⟩
        exact (wall_piece_window 0 (st 0) (st 1) (st 2) hind hγ hX hY).1
          (areaContact_mono (Set.image_mono (pentPiece_sub n k)) (Set.image_mono (pentWindow_sub m' l)) hc)
      · rintro ⟨n0, -, h, -⟩; exact Sum.inr_ne_inl h
    · refine iff_of_false ?_ ?_
      · rintro ⟨k, l, hc⟩
        exact (wall_piece_window 0 (st 0) (st 1) (st 2) hind hγ hY hX).2
          (areaContact_mono (Set.image_mono (pentWindow_sub m k)) (Set.image_mono (pentPiece_sub n' l)) hc)
      · rintro ⟨n0, h, -, -⟩; exact Sum.inr_ne_inl h
    · refine iff_of_false ?_ ?_
      · rintro ⟨k, l, hc⟩
        exact (wall_window_window 0 (st 0) (st 1) (st 2) hind hγ hX hY).2.1 k l hc
      · rintro ⟨n0, h, -, -⟩; exact Sum.inr_ne_inl h
  · have hA : ∀ x ∈ sect X, 0 ≤ x 2 := nonneg_cell2 hX (sect_sub X)
    have hB : ∀ x ∈ sect Y, 0 ≤ x 2 := nonneg_cell2 hY (sect_sub Y)
    show lineSet (_ ∩ _) ↔ _
    rw [wall_inter 0 (st 0) (st 1) (st 2) hind hγ hA hB, lineSet_image_iff (coordMap_inj 0 _ _ _ hind)]
    exact wall_line_coord hX hY

/-! ## Builds, members and the closed fan -/

variable {N : ℕ}

/-- The solid of a member `(t, X)` of the build: member `X` of cone `t`. -/
def rSolid (s : Fin N → Fin 3 → V) (P : Fin N × Tile) : Set V := cmap (s P.1) '' solid P.2

/-- The section (small triangle) of a member. -/
def rSect (s : Fin N → Fin 3 → V) (P : Fin N × Tile) : Set V := cmap (s P.1) '' sect P.2

/-- The pentagon faces of a member. -/
def rPent (s : Fin N → Fin 3 → V) (P : Fin N × Tile) (k : Fin 3) : Set V := cmap (s P.1) '' pent P.2 k

/-- A bond: a pentagon face of one member and a pentagon face of the other overlap in positive area. -/
def rPentContact (s : Fin N → Fin 3 → V) (P Q : Fin N × Tile) : Prop :=
  ∃ k l, areaContact (rPent s P k) (rPent s Q l)

lemma rPentContact_comm (s : Fin N → Fin 3 → V) (P Q : Fin N × Tile) :
    rPentContact s P Q ↔ rPentContact s Q P :=
  ⟨fun ⟨k, l, h⟩ => ⟨l, k, (areaContact_comm _ _).mp h⟩, fun ⟨k, l, h⟩ => ⟨l, k, (areaContact_comm _ _).mp h⟩⟩

/-- Two cones separated by a linear form: nonnegative on the steps of `t`, positive on all but at most one of them
(`k`, the shared edge), nonpositive on the steps of `t'`. -/
def SepPair (s : Fin N → Fin 3 → V) (t t' : Fin N) : Prop :=
  ∃ f : V →ₗ[ℝ] ℝ, ∃ k : Fin 3, (∀ i, 0 ≤ f (s t i)) ∧ (∀ i, i ≠ k → 0 < f (s t i)) ∧ ∀ j, f (s t' j) ≤ 0

/-- **The cone-adjacency hypothesis** of a build (a closed fan). -/
structure ClosedFan (s : Fin N → Fin 3 → V) (partner : Fin N → Fin 3 → Fin N)
    (σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)) : Prop where
  ind : ∀ t, Indep (s t)
  opp : ∀ t k, σ t k 2 = k
  ne : ∀ t k, partner t k ≠ t
  inj : ∀ t, Injective (partner t)
  wall : ∀ t k, ∃ α β γ : ℝ, 0 < γ ∧ s (partner t k) (σ' t k 0) = s t (σ t k 0) ∧
    s (partner t k) (σ' t k 1) = s t (σ t k 1) ∧
    s (partner t k) (σ' t k 2) = α • s t (σ t k 0) + β • s t (σ t k 1) - γ • s t (σ t k 2)
  sep : ∀ t t', t ≠ t' → (∀ k, partner t k ≠ t') → SepPair s t t'

variable {s : Fin N → Fin 3 → V} {partner : Fin N → Fin 3 → Fin N} {σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)}

lemma same_char {t : Fin N} (hi : Indep (s t)) {d : ℕ} {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y)
    (hXY : X ≠ Y) :
    (rPentContact s (t, X) (t, Y) ↔ lineContact (rSect s (t, X)) (rSect s (t, Y))) ∧
      (lineContact (rSect s (t, X)) (rSect s (t, Y)) ↔ lineContact (sect X) (sect Y)) := by
  have h2 : lineContact (rSect s (t, X)) (rSect s (t, Y)) ↔ lineContact (sect X) (sect Y) :=
    lineContact_image_iff hi (sect X) (sect Y)
  refine ⟨?_, h2⟩
  rw [h2]
  exact (skin_network_real 0 (s t 0) (s t 1) (s t 2) hi.hind d hX hY hXY).1

lemma wall_char (hF : ClosedFan s partner σ σ') (t : Fin N) (k : Fin 3) {d : ℕ} {X Y : Tile} (hX : inSkin d X)
    (hY : inSkin d Y) :
    (rPentContact s (t, X) (partner t k, Y) ↔
        ∃ n, tperm (σ t k) X = Sum.inl n ∧ tperm (σ' t k) Y = Sum.inl n ∧ n 2 = 0) ∧
      (lineContact (rSect s (t, X)) (rSect s (partner t k, Y)) ↔
        ∃ n, tperm (σ t k) X = Sum.inl n ∧ tperm (σ' t k) Y = Sum.inl n ∧ n 2 = 0) := by
  obtain ⟨α, β, γ, hγ, h0, h1, h2⟩ := hF.wall t k
  have hi : Indep (s t ∘ σ t k) := (hF.ind t).perm (σ t k)
  have W := wall_canon (st := s t ∘ σ t k) (st' := s (partner t k) ∘ σ' t k) hi hγ h0 h1 h2
    (X := tperm (σ t k) X) (Y := tperm (σ' t k) Y) (inSkin_nonneg ((inSkin_perm _ d X).mpr hX))
    (inSkin_nonneg ((inSkin_perm _ d Y).mpr hY))
  have eP : ∀ a, rPent s (t, X) a = cmap (s t ∘ σ t k) '' pent (tperm (σ t k) X) ((σ t k).symm a) := fun a => by
    show cmap (s t) '' pent X a = _
    rw [image_cmap_perm (s t) (σ t k), pent_perm]
  have eQ : ∀ b, rPent s (partner t k, Y) b =
      cmap (s (partner t k) ∘ σ' t k) '' pent (tperm (σ' t k) Y) ((σ' t k).symm b) := fun b => by
    show cmap (s (partner t k)) '' pent Y b = _
    rw [image_cmap_perm (s (partner t k)) (σ' t k), pent_perm]
  have sP : rSect s (t, X) = cmap (s t ∘ σ t k) '' sect (tperm (σ t k) X) := by
    show cmap (s t) '' sect X = _
    rw [image_cmap_perm (s t) (σ t k), sect_perm]
  have sQ : rSect s (partner t k, Y) = cmap (s (partner t k) ∘ σ' t k) '' sect (tperm (σ' t k) Y) := by
    show cmap (s (partner t k)) '' sect Y = _
    rw [image_cmap_perm (s (partner t k)) (σ' t k), sect_perm]
  refine ⟨?_, by rw [sP, sQ]; exact W.2⟩
  rw [← W.1]
  simp only [rPentContact, eP, eQ]
  constructor
  · rintro ⟨a, b, h⟩; exact ⟨_, _, h⟩
  · rintro ⟨a, b, h⟩; exact ⟨σ t k a, σ' t k b, by simpa using h⟩

lemma fin3_two_other (k : Fin 3) : ∃ i j : Fin 3, i ≠ j ∧ i ≠ k ∧ j ≠ k := by
  revert k; decide

lemma sep_zero {t t' : Fin N} (h : SepPair s t t') :
    ∃ k, ∀ x y : Pt3, (∀ i, 0 ≤ x i) → (∀ j, 0 ≤ y j) → cmap (s t) x = cmap (s t') y → ∀ i, i ≠ k → x i = 0 := by
  obtain ⟨f, k, hf0, hfpos, hf'⟩ := h
  refine ⟨k, fun x y hx hy hxy i hik => ?_⟩
  have e1 : f (cmap (s t) x) = ∑ j, x j * f (s t j) := by
    rw [cmap_eq_sum, map_sum]; simp [map_smul]
  have e2 : f (cmap (s t') y) = ∑ j, y j * f (s t' j) := by
    rw [cmap_eq_sum, map_sum]; simp [map_smul]
  have h1 : 0 ≤ ∑ j, x j * f (s t j) := Finset.sum_nonneg fun j _ => mul_nonneg (hx j) (hf0 j)
  have h2 : ∑ j, y j * f (s t' j) ≤ 0 := Finset.sum_nonpos fun j _ => mul_nonpos_of_nonneg_of_nonpos (hy j) (hf' j)
  have h3 : ∑ j, x j * f (s t j) = 0 := by
    have := congrArg f hxy
    rw [e1, e2] at this
    linarith
  have h4 := (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => mul_nonneg (hx j) (hf0 j))).mp h3 i (Finset.mem_univ _)
  exact (mul_eq_zero.mp h4).resolve_right (hfpos i hik).ne'

lemma solid_nonneg {X : Tile} (hX : nonneg (tileIdx X)) {x : Pt3} (hx : x ∈ solid X) (i : Fin 3) : 0 ≤ x i :=
  cell_nonneg hX (solid_sub X hx) i

lemma sect_nonneg {X : Tile} (hX : nonneg (tileIdx X)) {x : Pt3} (hx : x ∈ sect X) (i : Fin 3) : 0 ≤ x i :=
  cell_nonneg hX (sect_sub X hx) i

lemma sep_char {t t' : Fin N} (hs : SepPair s t t') (hi : Indep (s t)) {d : ℕ} {X Y : Tile} (hX : inSkin d X)
    (hY : inSkin d Y) :
    ¬ rPentContact s (t, X) (t', Y) ∧ ¬ lineContact (rSect s (t, X)) (rSect s (t', Y)) := by
  obtain ⟨k, hk⟩ := sep_zero hs
  obtain ⟨i, j, hij, hik, hjk⟩ := fin3_two_other k
  have nX := inSkin_nonneg hX
  have nY := inSkin_nonneg hY
  constructor
  · rintro ⟨a, b, hc⟩
    have hsub : rPent s (t, X) a ∩ rPent s (t', Y) b ⊆
        cmap (s t) '' (pent X a ∩ {x | x i = 0 ∧ x j = 0}) := by
      rintro P ⟨⟨x, hx, rfl⟩, ⟨y, hy, hxy⟩⟩
      have hx0 := solid_nonneg nX (pent_sub_solid X a hx)
      have hy0 := solid_nonneg nY (pent_sub_solid Y b hy)
      exact ⟨x, ⟨hx, hk x y hx0 hy0 hxy.symm i hik, hk x y hx0 hy0 hxy.symm j hjk⟩, rfl⟩
    have h1 := (areaSet_image_iff 0 (s t 0) (s t 1) (s t 2) hi.hind _).mp (areaSet_mono hsub hc)
    refine line_pair hij (fun p hp q hq => ?_) (fun p hp q hq => ?_) h1
    · rw [hp.2.1, hq.2.1]
    · rw [hp.2.2, hq.2.2]
  · rintro ⟨P, ⟨⟨x, hx, rfl⟩, ⟨y, hy, hxy⟩⟩, Q, ⟨⟨x', hx', rfl⟩, ⟨y', hy', hxy'⟩⟩, hPQ⟩
    have z1 := hk x y (sect_nonneg nX hx) (sect_nonneg nY hy) hxy.symm
    have z2 := hk x' y' (sect_nonneg nX hx') (sect_nonneg nY hy') hxy'.symm
    have l1 : x 0 + x 1 + x 2 = (d : ℝ) + 1 := sect_level d hX hx
    have l2 : x' 0 + x' 1 + x' 2 = (d : ℝ) + 1 := sect_level d hX hx'
    have hxx : x = x' := eq_of_two_level (p := x) (q := x') (by rw [l1, l2]) hij (by rw [z1 i hik, z2 i hik])
      (by rw [z1 j hjk, z2 j hjk])
    exact hPQ (by rw [hxx])

/-- **Theorem 8, the whole build.** For a closed fan, two different members of skin `d` have a bond (pentagon contact)
exactly when their small triangles share a side: the bond network of skin `d` is the dual graph of the surface cut into
`(d + 1)²` small triangles per face. -/
theorem global_network (hF : ClosedFan s partner σ σ') (d : ℕ) {P Q : Fin N × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact s P Q ↔ lineContact (rSect s P) (rSect s Q) := by
  obtain ⟨t, X⟩ := P
  obtain ⟨t', Y⟩ := Q
  by_cases htt : t = t'
  · subst htt
    have hXY : X ≠ Y := fun h => hPQ (by rw [h])
    exact (same_char (hF.ind _) hP hQ hXY).1
  · by_cases hk : ∃ k, partner t k = t'
    · obtain ⟨k, rfl⟩ := hk
      exact (wall_char hF t k hP hQ).1.trans (wall_char hF t k hP hQ).2.symm
    · push_neg at hk
      obtain ⟨h1, h2⟩ := sep_char (hF.sep t t' htt hk) (hF.ind t) hP hQ
      exact iff_of_false h1 h2

/-! ## The three bond partners of a member -/

lemma sub_eIdx_self (n : Z3) (k : Fin 3) : (n - eIdx k) k = n k - 1 := by simp [eIdx]

lemma sub_eIdx_ne (n : Z3) {k l : Fin 3} (h : l ≠ k) : (n - eIdx k) l = n l := by simp [eIdx, h]

lemma add_eIdx_self (n : Z3) (k : Fin 3) : (n + eIdx k) k = n k + 1 := by simp [eIdx]

lemma add_eIdx_ne (n : Z3) {k l : Fin 3} (h : l ≠ k) : (n + eIdx k) l = n l := by simp [eIdx, h]

lemma isum_sub_eIdx (n : Z3) (k : Fin 3) : isum (n - eIdx k) = isum n - 1 := by
  rcases fin3_cases k with rfl | rfl | rfl <;> simp [isum, eIdx] <;> ring

lemma isum_add_eIdx (n : Z3) (k : Fin 3) : isum (n + eIdx k) = isum n + 1 := by
  rcases fin3_cases k with rfl | rfl | rfl <;> simp [isum, eIdx] <;> ring

lemma nonneg_sub_eIdx {n : Z3} (hn : nonneg n) {k : Fin 3} (hk : 1 ≤ n k) : nonneg (n - eIdx k) := by
  rw [nonneg_iff] at hn ⊢
  intro l
  by_cases h : l = k
  · subst h; rw [sub_eIdx_self]; omega
  · rw [sub_eIdx_ne n h]; exact hn l

lemma nonneg_add_eIdx {m : Z3} (hm : nonneg m) (k : Fin 3) : nonneg (m + eIdx k) := by
  rw [nonneg_iff] at hm ⊢
  intro l
  by_cases h : l = k
  · subst h; rw [add_eIdx_self]; have := hm l; omega
  · rw [add_eIdx_ne m h]; exact hm l

/-- The three bond partners of a member: for a piece at `n`, across side `k` the window piece at `n - e_k` if `n_k ≥ 1`,
otherwise the piece of the partner cone across the wall; for a window piece at `m`, the pieces at `m + e_k`. -/
def nbr (partner : Fin N → Fin 3 → Fin N) (σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)) (P : Fin N × Tile)
    (k : Fin 3) : Fin N × Tile :=
  Sum.elim
    (fun n => if 1 ≤ n k then (P.1, Sum.inr (n - eIdx k))
      else (partner P.1 k, Sum.inl ((n ∘ σ P.1 k) ∘ (σ' P.1 k).symm)))
    (fun m => (P.1, Sum.inl (m + eIdx k))) P.2

/-- **Three bonds per member.** -/
theorem nbr_spec (hF : ClosedFan s partner σ σ') (d : ℕ) {P : Fin N × Tile} (hP : inSkin d P.2) :
    (∀ k, inSkin d (nbr partner σ σ' P k).2) ∧ (∀ k, nbr partner σ σ' P k ≠ P) ∧ Injective (nbr partner σ σ' P) ∧
      ∀ R : Fin N × Tile, inSkin d R.2 → R ≠ P → (rPentContact s P R ↔ ∃ k, R = nbr partner σ σ' P k) := by
  obtain ⟨t, X⟩ := P
  rcases X with n | m
  · have hn : nonneg n := hP.1
    have hs : isum n = d := hP.2
    have e1 : ∀ k, 1 ≤ n k → nbr partner σ σ' (t, Sum.inl n) k = (t, Sum.inr (n - eIdx k)) := fun k h => by
      simp [nbr, h]
    have e2 : ∀ k, ¬ 1 ≤ n k → nbr partner σ σ' (t, Sum.inl n) k =
        (partner t k, Sum.inl ((n ∘ σ t k) ∘ (σ' t k).symm)) := fun k h => by
      simp [nbr, h]
    refine ⟨fun k => ?_, fun k => ?_, fun k k' hkk => ?_, fun R hR hRP => ?_⟩
    · by_cases h : 1 ≤ n k
      · rw [e1 k h]
        exact ⟨nonneg_sub_eIdx hn h, by rw [isum_sub_eIdx, hs]; ring⟩
      · rw [e2 k h]
        exact ⟨(nonneg_perm _ _).mpr ((nonneg_perm _ _).mpr hn), by rw [isum_perm, isum_perm, hs]⟩
    · by_cases h : 1 ≤ n k
      · rw [e1 k h]; intro h'; exact Sum.inr_ne_inl (congrArg Prod.snd h')
      · rw [e2 k h]; intro h'; exact hF.ne t k (congrArg Prod.fst h')
    · by_cases h : 1 ≤ n k <;> by_cases h' : 1 ≤ n k'
      · rw [e1 k h, e1 k' h'] at hkk
        have h3 := Sum.inr_injective (congrArg Prod.snd hkk)
        by_contra hne
        have h4 := congrFun h3 k
        rw [sub_eIdx_self, sub_eIdx_ne n hne] at h4
        omega
      · rw [e1 k h, e2 k' h'] at hkk
        exact absurd (congrArg Prod.fst hkk).symm (hF.ne t k')
      · rw [e2 k h, e1 k' h'] at hkk
        exact absurd (congrArg Prod.fst hkk) (hF.ne t k)
      · rw [e2 k h, e2 k' h'] at hkk
        exact hF.inj t (congrArg Prod.fst hkk)
    · obtain ⟨t', Y⟩ := R
      rw [global_network hF d hP hR (Ne.symm hRP)]
      by_cases htt : t' = t
      · subst htt
        have hYX : Y ≠ Sum.inl n := fun h => hRP (by rw [h])
        rw [(same_char (hF.ind _) hP hR (Ne.symm hYX)).2]
        rcases Y with n' | m'
        · have hn' : n ≠ n' := fun h => hYX (by rw [h])
          refine iff_of_false (no_line_same_sum (upTri_sub n) (upTri_sub n') (upTri_level n)
            (by rw [hs]; exact hR.2.symm) hn') ?_
          rintro ⟨k, hk⟩
          by_cases h : 1 ≤ n k
          · rw [e1 k h] at hk; exact Sum.inl_ne_inr (congrArg Prod.snd hk)
          · rw [e2 k h] at hk; exact hF.ne _ k (congrArg Prod.fst hk).symm
        · show lineContact (upTri n) (downTri m') ↔ _
          rw [tri_up_down (n := n) (m := m') (by rw [hs]; exact hR.2)]
          constructor
          · rintro ⟨k, hk⟩
            have h : 1 ≤ n k := by
              have := (nonneg_iff _).mp hR.1 k
              rw [hk, sub_eIdx_self] at this
              omega
            exact ⟨k, by rw [e1 k h, hk]⟩
          · rintro ⟨k, hk⟩
            by_cases h : 1 ≤ n k
            · rw [e1 k h] at hk; exact ⟨k, Sum.inr_injective (congrArg Prod.snd hk)⟩
            · rw [e2 k h] at hk; exact absurd (congrArg Prod.fst hk).symm (hF.ne _ k)
      · by_cases hk : ∃ k, partner t k = t'
        · obtain ⟨k, rfl⟩ := hk
          rw [(wall_char hF t k hP hR).2]
          constructor
          · rintro ⟨n0, h1, h2, h3⟩
            have h1' : n ∘ σ t k = n0 := Sum.inl_injective h1
            subst h1'
            have hnk : n k = 0 := by
              have h3' : n (σ t k 2) = 0 := h3
              rwa [hF.opp t k] at h3'
            have hnk' : ¬ 1 ≤ n k := by omega
            refine ⟨k, ?_⟩
            rw [e2 k hnk']
            rcases Y with y | y
            · have hy : y ∘ σ' t k = n ∘ σ t k := Sum.inl_injective h2
              rw [← hy, comp_comp_symm]
            · exact absurd h2 Sum.inr_ne_inl
          · rintro ⟨k', hk'⟩
            by_cases h : 1 ≤ n k'
            · rw [e1 k' h] at hk'; exact absurd (congrArg Prod.fst hk') (hF.ne t k)
            · rw [e2 k' h] at hk'
              have hkk : k = k' := hF.inj t (congrArg Prod.fst hk')
              rw [hkk]
              have hY : Y = Sum.inl ((n ∘ σ t k') ∘ (σ' t k').symm) := congrArg Prod.snd hk'
              refine ⟨n ∘ σ t k', rfl, ?_, ?_⟩
              · rw [hY]
                show Sum.inl (((n ∘ σ t k') ∘ (σ' t k').symm) ∘ σ' t k') = _
                rw [comp_symm_comp]
              · show n (σ t k' 2) = 0
                rw [hF.opp]
                have := (nonneg_iff n).mp hn k'
                omega
        · push_neg at hk
          refine iff_of_false (sep_char (hF.sep t t' (Ne.symm htt) hk) (hF.ind t) hP hR).2 ?_
          rintro ⟨k, hk'⟩
          by_cases h : 1 ≤ n k
          · rw [e1 k h] at hk'; exact htt (congrArg Prod.fst hk')
          · rw [e2 k h] at hk'; exact hk k (congrArg Prod.fst hk').symm
  · have hm : nonneg m := hP.1
    have hs : isum m + 1 = d := hP.2
    have e3 : ∀ k, nbr partner σ σ' (t, Sum.inr m) k = (t, Sum.inl (m + eIdx k)) := fun k => rfl
    refine ⟨fun k => ?_, fun k => ?_, fun k k' hkk => ?_, fun R hR hRP => ?_⟩
    · rw [e3]
      exact ⟨nonneg_add_eIdx hm k, by rw [isum_add_eIdx]; exact hs⟩
    · rw [e3]; intro h; exact Sum.inl_ne_inr (congrArg Prod.snd h)
    · rw [e3, e3] at hkk
      have h := Sum.inl_injective (congrArg Prod.snd hkk)
      by_contra hne
      have h4 := congrFun h k
      rw [add_eIdx_self, add_eIdx_ne m hne] at h4
      omega
    · obtain ⟨t', Y⟩ := R
      rw [global_network hF d hP hR (Ne.symm hRP)]
      by_cases htt : t' = t
      · subst htt
        have hYX : Y ≠ Sum.inr m := fun h => hRP (by rw [h])
        rw [(same_char (hF.ind _) hP hR (Ne.symm hYX)).2]
        rcases Y with n' | m'
        · show lineContact (downTri m) (upTri n') ↔ _
          rw [lineContact_comm, tri_up_down (n := n') (m := m) (by rw [hs]; exact hR.2.symm)]
          constructor
          · rintro ⟨k, hk⟩
            exact ⟨k, by rw [e3, hk, sub_add_cancel]⟩
          · rintro ⟨k, hk⟩
            rw [e3] at hk
            have h := Sum.inl_injective (congrArg Prod.snd hk)
            exact ⟨k, by rw [h, add_sub_cancel_right]⟩
        · have hm' : m ≠ m' := fun h => hYX (by rw [h])
          refine iff_of_false (no_line_same_sum (downTri_sub m) (downTri_sub m') (downTri_level m)
            (by have := hR.2; omega) hm') ?_
          rintro ⟨k, hk⟩
          rw [e3] at hk
          exact Sum.inr_ne_inl (congrArg Prod.snd hk)
      · by_cases hk : ∃ k, partner t k = t'
        · obtain ⟨k, rfl⟩ := hk
          refine iff_of_false ?_ ?_
          · rw [(wall_char hF t k hP hR).2]
            rintro ⟨n0, h1, -, -⟩
            exact Sum.inr_ne_inl h1
          · rintro ⟨k', hk'⟩
            rw [e3] at hk'
            exact hF.ne t k (congrArg Prod.fst hk')
        · push_neg at hk
          refine iff_of_false (sep_char (hF.sep t t' (Ne.symm htt) hk) (hF.ind t) hP hR).2 ?_
          rintro ⟨k', hk'⟩
          rw [e3] at hk'
          exact htt (congrArg Prod.fst hk')

end Fan

/-! ## Counting the members of a skin -/

/-- The members of skin `d` in one cone, listed by `(i, j) ∈ [0, d]²`: up triangles for `i + j ≤ d`, down triangles else. -/
def skinTile (d : ℕ) (p : ℕ × ℕ) : Tile :=
  if p.1 + p.2 ≤ d then Sum.inl ![(p.1 : ℤ), (p.2 : ℤ), (d : ℤ) - p.1 - p.2]
  else Sum.inr ![(d : ℤ) - p.2, (d : ℤ) - p.1, (p.1 : ℤ) + p.2 - d - 1]

/-- The members of skin `d` in one cone. -/
def skinFinset (d : ℕ) : Finset Tile := (Finset.range (d + 1) ×ˢ Finset.range (d + 1)).image (skinTile d)

theorem mem_skinFinset (d : ℕ) (X : Tile) : X ∈ skinFinset d ↔ inSkin d X := by
  constructor
  · intro h
    obtain ⟨⟨i, j⟩, hij, rfl⟩ := Finset.mem_image.mp h
    simp only [Finset.mem_product, Finset.mem_range] at hij
    unfold skinTile
    split_ifs with h1
    · refine ⟨⟨?_, ?_, ?_⟩, ?_⟩ <;> simp [isum] <;> omega
    · refine ⟨⟨?_, ?_, ?_⟩, ?_⟩ <;> simp [isum] <;> omega
  · intro h
    rcases X with n | m
    · obtain ⟨⟨h0, h1, h2⟩, hs⟩ := h
      simp only [isum] at hs
      refine Finset.mem_image.mpr ⟨((n 0).toNat, (n 1).toNat), ?_, ?_⟩
      · simp only [Finset.mem_product, Finset.mem_range]; omega
      · unfold skinTile
        rw [if_pos (by simp only; omega)]
        congr 1
        funext l
        rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> omega
    · obtain ⟨⟨h0, h1, h2⟩, hs⟩ := h
      simp only [isum] at hs
      refine Finset.mem_image.mpr ⟨(((d : ℤ) - m 1).toNat, ((d : ℤ) - m 0).toNat), ?_, ?_⟩
      · simp only [Finset.mem_product, Finset.mem_range]; omega
      · unfold skinTile
        rw [if_neg (by simp only; omega)]
        congr 1
        funext l
        rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> omega

theorem card_skinFinset (d : ℕ) : (skinFinset d).card = (d + 1) ^ 2 := by
  unfold skinFinset
  rw [Finset.card_image_of_injOn, Finset.card_product, Finset.card_range, sq]
  rintro ⟨i, j⟩ hij ⟨i', j'⟩ hij' h
  simp only [Finset.coe_product, Finset.coe_range, Set.mem_prod, Set.mem_Iio] at hij hij'
  simp only [skinTile] at h
  split_ifs at h with h1 h2 h2 <;>
    first
    | exact absurd h Sum.inl_ne_inr
    | exact absurd h Sum.inr_ne_inl
    | (have h3 := Sum.inl_injective h
       have a := congrFun h3 0
       have b := congrFun h3 1
       simp at a b
       simp only [Prod.mk.injEq]; omega)
    | (have h3 := Sum.inr_injective h
       have a := congrFun h3 0
       have b := congrFun h3 1
       simp at a b
       simp only [Prod.mk.injEq]; omega)

/-- The members of skin `d` of a build with `N` cones. -/
def skinMembers {N : ℕ} (d : ℕ) : Finset (Fin N × Tile) := Finset.univ ×ˢ skinFinset d

theorem mem_skinMembers {N : ℕ} {d : ℕ} {P : Fin N × Tile} : P ∈ skinMembers d ↔ inSkin d P.2 := by
  simp [skinMembers, mem_skinFinset]

/-- **Pieces of skin `d`** (pieces and window pieces): `N (d + 1)²`. -/
theorem card_skinMembers {N : ℕ} (d : ℕ) : (skinMembers (N := N) d).card = N * (d + 1) ^ 2 := by
  simp [skinMembers, Finset.card_product, card_skinFinset]

section Graph

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {N : ℕ}

/-- The bond graph of skin `d`: members, joined by pentagon contacts. -/
def bondGraph (s : Fin N → Fin 3 → V) (d : ℕ) : SimpleGraph (skinMembers (N := N) d) :=
  SimpleGraph.fromRel fun P Q => rPentContact s P.1 Q.1

lemma bondGraph_adj (s : Fin N → Fin 3 → V) (d : ℕ) (P Q : skinMembers (N := N) d) :
    (bondGraph s d).Adj P Q ↔ P ≠ Q ∧ rPentContact s P.1 Q.1 := by
  simp only [bondGraph, SimpleGraph.fromRel_adj]
  constructor
  · rintro ⟨h1, h2 | h2⟩
    · exact ⟨h1, h2⟩
    · exact ⟨h1, (rPentContact_comm _ _ _).mp h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨h1, Or.inl h2⟩

open Classical in
/-- **Every member has exactly three bonds.** -/
theorem bond_degree {s : Fin N → Fin 3 → V} {partner : Fin N → Fin 3 → Fin N}
    {σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)} (hF : ClosedFan s partner σ σ') (d : ℕ) (P : skinMembers (N := N) d) :
    (bondGraph s d).degree P = 3 := by
  have hP := mem_skinMembers.mp P.2
  obtain ⟨hsk, hne, hinj, hadj⟩ := nbr_spec hF d hP
  let g : Fin 3 → skinMembers (N := N) d := fun k => ⟨nbr partner σ σ' P.1 k, mem_skinMembers.mpr (hsk k)⟩
  have hg : Injective g := fun k k' h => hinj (congrArg Subtype.val h)
  have key : (bondGraph s d).neighborFinset P = Finset.univ.image g := by
    ext Q
    simp only [SimpleGraph.mem_neighborFinset, Finset.mem_image, Finset.mem_univ, true_and, bondGraph_adj]
    constructor
    · rintro ⟨hPQ, hc⟩
      have hQP : Q.1 ≠ P.1 := fun h => hPQ (Subtype.ext h.symm)
      obtain ⟨k, hk⟩ := (hadj Q.1 (mem_skinMembers.mp Q.2) hQP).mp hc
      exact ⟨k, Subtype.ext hk.symm⟩
    · rintro ⟨k, rfl⟩
      exact ⟨fun h => hne k (congrArg Subtype.val h).symm, (hadj _ (hsk k) (hne k)).mpr ⟨k, rfl⟩⟩
  rw [← SimpleGraph.card_neighborFinset_eq_degree, key, Finset.card_image_of_injective _ hg, Finset.card_univ,
    Fintype.card_fin]

open Classical in
/-- **Bonds of skin `d`**: twice their number is `3 N (d + 1)²`. -/
theorem bond_count {s : Fin N → Fin 3 → V} {partner : Fin N → Fin 3 → Fin N}
    {σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)} (hF : ClosedFan s partner σ σ') (d : ℕ) :
    2 * (bondGraph s d).edgeFinset.card = 3 * (N * (d + 1) ^ 2) := by
  rw [← SimpleGraph.sum_degrees_eq_twice_card_edges]
  simp only [bond_degree hF d, Finset.sum_const, Finset.card_univ, smul_eq_mul]
  rw [Fintype.card_coe, card_skinMembers]
  ring

end Graph

end DictoHeptahedraProof
