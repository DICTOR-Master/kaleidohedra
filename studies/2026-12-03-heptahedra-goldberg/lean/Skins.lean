module

public import Mathlib
public import DictoHeptahedra.Tiling

@[expose] public section

/-!
# Skins and their bond networks (Theorem 8 of #126, the cone part and the walls)

In the cone of a centre tetrahedron `O, X₁, X₂, X₃` write points as `O + s₁ a₁ + s₂ a₂ + s₃ a₃` with the steps
`aᵢ = (2/3)(Xᵢ - O)` (`coordMap`). In these coordinates the piece at `n ∈ ℤ³` is the half `∑ tᵢ ≤ 3/2` of the unit cell at
`n` (`t = s - n`) and the window piece at `m` the other half `∑ tᵢ ≥ 3/2` (`coordMap_piece`, `coordMap_window`: these are the
translates of `half1`, `half2`). Skin `d`: the pieces with `∑ nᵢ = d` and the window pieces with `∑ mᵢ = d - 1`.

A contact of positive area between two sets is three points not on a line in their intersection (`areaContact`); it is kept by
the affine coordinate map in both directions (`areaContact_image_iff`), so contacts are read in unit cubes.

* **Pentagon contacts** (`pent_contact_iff`, `pent_piece_piece`, `pent_window_window`): in the whole lattice tiling, a pentagon
  face of a piece and a pentagon face of a window piece overlap in positive area exactly for the piece at `n` and the window
  piece at `n - e_k` (both faces on the plane `s_k = n_k`); two different pieces, or two different window pieces, never have
  overlapping pentagon faces. The overlap is the hexagon `1/2 ≤ ∑ tᵢ ≤ 3/2` on that plane (`pent_overlap`).
* **One cone** (`skin_network`, `skin_network_real`): for two different members of skin `d`, the pentagon contacts and also all
  contacts of positive area are exactly the pairs whose sections by the plane `∑ sᵢ = d + 1` share a side (`lineContact`). The
  sections are the small triangles of the triangle `sᵢ ≥ 0, ∑ sᵢ = d + 1` cut into `(d + 1)²`: pieces give the up triangles,
  window pieces the down triangles (`section_eq`, `skin_sections_cover`, `sections_no_overlap`). So the bond network of skin `d`
  in a cone is the dual graph of that subdivision.
* **A wall between two cones** (`wall_piece_piece`, `wall_window_window`, `wall_window_not_pent`, `wall_piece_window`): for the
  neighbouring cone over the same two outer corners (third step on the other side of the wall), pieces of the two cones meet in
  positive area exactly when both sit on the wall in the same wall cell, and then in their whole pentagon faces; window pieces
  on the wall meet the neighbour's window piece in the same wall cell in positive area, but no pentagon face takes part (they
  meet along triangles); a piece and a window piece of the two cones never meet in positive area.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-! ## Contacts of positive area -/

section Contact

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- A set has positive area (in the sense used here) when it contains three points not on a line. -/
def areaSet (S : Set V) : Prop :=
  ∃ p ∈ S, ∃ q ∈ S, ∃ r ∈ S, LinearIndependent ℝ ![q - p, r - p]

/-- Two sets have a contact of positive area when their intersection contains three points not on a line. -/
def areaContact (A B : Set V) : Prop := areaSet (A ∩ B)

/-- Two sets have a contact of positive length when their intersection contains two different points. -/
def lineContact (A B : Set V) : Prop := ∃ p ∈ A ∩ B, ∃ q ∈ A ∩ B, p ≠ q

lemma areaContact_comm (A B : Set V) : areaContact A B ↔ areaContact B A := by
  unfold areaContact; rw [Set.inter_comm]

lemma lineContact_comm (A B : Set V) : lineContact A B ↔ lineContact B A := by
  unfold lineContact; rw [Set.inter_comm]

lemma areaSet_mono {S T : Set V} (h : S ⊆ T) (hS : areaSet S) : areaSet T := by
  obtain ⟨p, hp, q, hq, r, hr, hli⟩ := hS
  exact ⟨p, h hp, q, h hq, r, h hr, hli⟩

lemma areaContact_mono {A B A' B' : Set V} (hA : A ⊆ A') (hB : B ⊆ B') (h : areaContact A B) :
    areaContact A' B' :=
  areaSet_mono (Set.inter_subset_inter hA hB) h

/-- A set all of whose differences are multiples of one vector (a subset of a line) has no positive area. -/
theorem not_areaSet_of_line {S : Set V} (w : V)
    (h : ∀ p ∈ S, ∀ q ∈ S, ∃ c : ℝ, q - p = c • w) : ¬ areaSet S := by
  rintro ⟨p, hp, q, hq, r, hr, hli⟩
  obtain ⟨c1, h1⟩ := h p hp q hq
  obtain ⟨c2, h2⟩ := h p hp r hr
  rw [LinearIndependent.pair_iff] at hli
  simp only [h1, h2] at hli
  by_cases hc : c1 = 0
  · have := hli 1 0 (by rw [hc]; simp)
    exact one_ne_zero this.1
  · have := hli c2 (-c1) (by module)
    exact hc (neg_eq_zero.mp this.2)

end Contact

/-! ## Unit cells, pieces and window pieces in cone coordinates -/

/-- Cone coordinates. -/
abbrev Pt3 := Fin 3 → ℝ

/-- Lattice indices. -/
abbrev Z3 := Fin 3 → ℤ

lemma fin3_cases (k : Fin 3) : k = 0 ∨ k = 1 ∨ k = 2 := by
  revert k; decide

/-- The unit cell at `n`. -/
def cell (n : Z3) : Set Pt3 :=
  {x | ((n 0 : ℝ) ≤ x 0 ∧ x 0 ≤ n 0 + 1) ∧ ((n 1 : ℝ) ≤ x 1 ∧ x 1 ≤ n 1 + 1) ∧
    ((n 2 : ℝ) ≤ x 2 ∧ x 2 ≤ n 2 + 1)}

/-- The sum of the coordinates of `x` measured from the corner `n`. -/
def tsum (n : Z3) (x : Pt3) : ℝ := (x 0 - n 0) + (x 1 - n 1) + (x 2 - n 2)

/-- The piece at `n`: the half `∑ tᵢ ≤ 3/2` of the cell (a heptahedron: three pentagons on the planes `sᵢ = nᵢ`, three
triangles on `sᵢ = nᵢ + 1`, one hexagon). -/
def piece (n : Z3) : Set Pt3 := {x | x ∈ cell n ∧ tsum n x ≤ 3 / 2}

/-- The window piece at `m`: the other half `∑ tᵢ ≥ 3/2` (three pentagons on `sᵢ = mᵢ + 1`, three triangles on `sᵢ = mᵢ`). -/
def window (m : Z3) : Set Pt3 := {x | x ∈ cell m ∧ 3 / 2 ≤ tsum m x}

/-- The pentagon face of the piece at `n` on the plane `s_k = n_k`. -/
def pentPiece (n : Z3) (k : Fin 3) : Set Pt3 := {x | x ∈ piece n ∧ x k = n k}

/-- The pentagon face of the window piece at `m` on the plane `s_k = m_k + 1`. -/
def pentWindow (m : Z3) (k : Fin 3) : Set Pt3 := {x | x ∈ window m ∧ x k = m k + 1}

/-- The triangle face of the window piece at `m` on the plane `s_k = m_k`. -/
def triWindow (m : Z3) (k : Fin 3) : Set Pt3 := {x | x ∈ window m ∧ x k = m k}

/-- The unit lattice vector `e_k`. -/
def eIdx (k : Fin 3) : Z3 := fun l => if l = k then 1 else 0

/-- Indices with no negative entry (the pieces of the build). -/
def nonneg (n : Z3) : Prop := 0 ≤ n 0 ∧ 0 ≤ n 1 ∧ 0 ≤ n 2

/-- The shell number `n₀ + n₁ + n₂`. -/
def isum (n : Z3) : ℤ := n 0 + n 1 + n 2

/-- The plane `s₀ + s₁ + s₂ = c` (the outer face of the cone's tetrahedron scaled by `2c/3`). -/
def level (c : ℝ) : Set Pt3 := {x | x 0 + x 1 + x 2 = c}

/-- The up triangle at `n`: corners `n + e₀, n + e₁, n + e₂`. -/
def upTri (n : Z3) : Set Pt3 :=
  {x | ((n 0 : ℝ) ≤ x 0 ∧ (n 1 : ℝ) ≤ x 1 ∧ (n 2 : ℝ) ≤ x 2) ∧ tsum n x = 1}

/-- The down triangle at `m`: corners `m + e₀ + e₁, m + e₀ + e₂, m + e₁ + e₂`. -/
def downTri (m : Z3) : Set Pt3 :=
  {x | (x 0 ≤ m 0 + 1 ∧ x 1 ≤ m 1 + 1 ∧ x 2 ≤ m 2 + 1) ∧ tsum m x = 2}

lemma cell_bounds {n : Z3} {x : Pt3} (hx : x ∈ cell n) (i : Fin 3) : (n i : ℝ) ≤ x i ∧ x i ≤ n i + 1 := by
  obtain ⟨h0, h1, h2⟩ := hx
  rcases fin3_cases i with rfl | rfl | rfl
  · exact h0
  · exact h1
  · exact h2

lemma eq_of_bounds {a b : ℤ} (hab : a ≠ b) {x y : ℝ} (hx : (a : ℝ) ≤ x ∧ x ≤ a + 1) (hx' : (b : ℝ) ≤ x ∧ x ≤ b + 1)
    (hy : (a : ℝ) ≤ y ∧ y ≤ a + 1) (hy' : (b : ℝ) ≤ y ∧ y ≤ b + 1) : x = y := by
  rcases lt_or_gt_of_ne hab with h | h
  · have h1 : a + 1 ≤ b := by omega
    have h2 : (a : ℝ) + 1 ≤ b := by exact_mod_cast h1
    linarith [hx.2, hx'.1, hy.2, hy'.1]
  · have h1 : b + 1 ≤ a := by omega
    have h2 : (b : ℝ) + 1 ≤ a := by exact_mod_cast h1
    linarith [hx.1, hx'.2, hy.1, hy'.2]

/-- Two cells that differ in coordinate `i` meet only where `sᵢ` is one fixed number. -/
lemma fix_cells {S : Set Pt3} {n m : Z3} (hn : ∀ x ∈ S, x ∈ cell n) (hm : ∀ x ∈ S, x ∈ cell m) {i : Fin 3}
    (hi : n i ≠ m i) : ∀ p ∈ S, ∀ q ∈ S, p i = q i := fun p hp q hq =>
  eq_of_bounds hi (cell_bounds (hn p hp) i) (cell_bounds (hm p hp) i) (cell_bounds (hn q hq) i)
    (cell_bounds (hm q hq) i)

lemma fin3_third (i j : Fin 3) : ∃ k : Fin 3, k ≠ i ∧ k ≠ j := by
  revert i j; decide

lemma fin3_cover (i j k l : Fin 3) (hij : i ≠ j) (hki : k ≠ i) (hkj : k ≠ j) : l = i ∨ l = j ∨ l = k := by
  revert i j k l; decide

/-- Two fixed coordinates: no positive area. -/
lemma line_pair {S : Set Pt3} {i j : Fin 3} (hij : i ≠ j) (hi : ∀ p ∈ S, ∀ q ∈ S, p i = q i)
    (hj : ∀ p ∈ S, ∀ q ∈ S, p j = q j) : ¬ areaSet S := by
  obtain ⟨k, hki, hkj⟩ := fin3_third i j
  refine not_areaSet_of_line (Pi.single k 1) fun p hp q hq => ⟨q k - p k, ?_⟩
  funext l
  rcases fin3_cover i j k l hij hki hkj with h | h | h <;> rw [h]
  · rw [Pi.sub_apply, hi p hp q hq, sub_self, Pi.smul_apply, Pi.single_apply, if_neg (Ne.symm hki), smul_zero]
  · rw [Pi.sub_apply, hj p hp q hq, sub_self, Pi.smul_apply, Pi.single_apply, if_neg (Ne.symm hkj), smul_zero]
  · simp

/-- One fixed coordinate and a fixed coordinate sum: no positive area. -/
lemma line_sum {S : Set Pt3} {k : Fin 3} (hk : ∀ p ∈ S, ∀ q ∈ S, p k = q k)
    (hs : ∀ p ∈ S, ∀ q ∈ S, p 0 + p 1 + p 2 = q 0 + q 1 + q 2) : ¬ areaSet S := by
  rcases fin3_cases k with rfl | rfl | rfl
  · refine not_areaSet_of_line ![0, 1, -1] fun p hp q hq => ⟨q 1 - p 1, ?_⟩
    have e1 := hk p hp q hq; have e2 := hs p hp q hq
    funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> linarith
  · refine not_areaSet_of_line ![1, 0, -1] fun p hp q hq => ⟨q 0 - p 0, ?_⟩
    have e1 := hk p hp q hq; have e2 := hs p hp q hq
    funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> linarith
  · refine not_areaSet_of_line ![1, -1, 0] fun p hp q hq => ⟨q 0 - p 0, ?_⟩
    have e1 := hk p hp q hq; have e2 := hs p hp q hq
    funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> linarith

/-- Two cells that differ in two coordinates meet in no positive area. -/
lemma no_area_two_diff {A B : Set Pt3} {n m : Z3} (hA : A ⊆ cell n) (hB : B ⊆ cell m) {i j : Fin 3} (hij : i ≠ j)
    (hi : n i ≠ m i) (hj : n j ≠ m j) : ¬ areaContact A B :=
  line_pair hij (fix_cells (fun x hx => hA hx.1) (fun x hx => hB hx.2) hi)
    (fix_cells (fun x hx => hA hx.1) (fun x hx => hB hx.2) hj)

lemma piece_sub (n : Z3) : piece n ⊆ cell n := fun _ h => h.1
lemma window_sub (m : Z3) : window m ⊆ cell m := fun _ h => h.1
lemma pentPiece_sub (n : Z3) (k : Fin 3) : pentPiece n k ⊆ piece n := fun _ h => h.1
lemma pentWindow_sub (m : Z3) (k : Fin 3) : pentWindow m k ⊆ window m := fun _ h => h.1

lemma upTri_sub (n : Z3) : upTri n ⊆ cell n := by
  rintro x ⟨⟨h0, h1, h2⟩, ht⟩
  simp only [tsum] at ht
  exact ⟨⟨h0, by linarith⟩, ⟨h1, by linarith⟩, ⟨h2, by linarith⟩⟩

lemma downTri_sub (m : Z3) : downTri m ⊆ cell m := by
  rintro x ⟨⟨h0, h1, h2⟩, ht⟩
  simp only [tsum] at ht
  exact ⟨⟨by linarith, h0⟩, ⟨by linarith, h1⟩, ⟨by linarith, h2⟩⟩

lemma upTri_level (n : Z3) : upTri n ⊆ level ((isum n : ℝ) + 1) := by
  rintro x ⟨-, ht⟩
  simp only [tsum] at ht
  simp only [level, isum, Set.mem_ofPred_eq]; push_cast; linarith

lemma downTri_level (m : Z3) : downTri m ⊆ level ((isum m : ℝ) + 2) := by
  rintro x ⟨-, ht⟩
  simp only [tsum] at ht
  simp only [level, isum, Set.mem_ofPred_eq]; push_cast; linarith

lemma sub_eIdx_eq {n m : Z3} (k : Fin 3) (hk : m k = n k - 1) (ho : ∀ l, l ≠ k → m l = n l) : m = n - eIdx k := by
  funext l
  by_cases h : l = k
  · subst h; simp [eIdx, hk]
  · simp [eIdx, h, ho l h]

/-! ## Pentagon contacts in the lattice tiling (the unit-cube contact lemma) -/

/-- A face on a plane `s_k = c` and a face on `s_l = c'` of two cells: if they meet in positive area, then `k = l` and the
cells agree in every other coordinate. -/
lemma face_contact {A B : Set Pt3} {n m : Z3} (hA : A ⊆ cell n) (hB : B ⊆ cell m) {k l : Fin 3} {ck cl : ℝ}
    (hk : ∀ x ∈ A, x k = ck) (hl : ∀ x ∈ B, x l = cl) (hc : areaContact A B) :
    k = l ∧ ∀ i, i ≠ k → n i = m i := by
  have fk : ∀ p ∈ A ∩ B, ∀ q ∈ A ∩ B, p k = q k := fun p hp q hq => by rw [hk p hp.1, hk q hq.1]
  have fl : ∀ p ∈ A ∩ B, ∀ q ∈ A ∩ B, p l = q l := fun p hp q hq => by rw [hl p hp.2, hl q hq.2]
  refine ⟨?_, fun i hik => ?_⟩
  · by_contra hkl
    exact line_pair hkl fk fl hc
  · by_contra hi
    exact line_pair hik (fix_cells (fun x hx => hA hx.1) (fun x hx => hB hx.2) hi) fk hc

/-- Three points of the hexagon where the pentagon of the piece at `n` on `s_k = n_k` meets the pentagon of the window piece
at `n - e_k`. -/
lemma pent_contact_mk (n : Z3) (k : Fin 3) : areaContact (pentPiece n k) (pentWindow (n - eIdx k) k) := by
  rcases fin3_cases k with rfl | rfl | rfl
  · refine ⟨![n 0, n 1 + 1, n 2], ⟨?_, ?_⟩, ![n 0, n 1, n 2 + 1], ⟨?_, ?_⟩, ![n 0, n 1 + 1, n 2 + 1 / 2], ⟨?_, ?_⟩, ?_⟩
    rotate_right
    · rw [LinearIndependent.pair_iff]
      intro s t hst
      have e1 := congrFun hst 1; have e2 := congrFun hst 2
      simp at e1 e2
      constructor <;> linarith
    all_goals (refine ⟨⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_⟩, ?_⟩ <;> norm_num [tsum, eIdx])
  · refine ⟨![n 0 + 1, n 1, n 2], ⟨?_, ?_⟩, ![n 0, n 1, n 2 + 1], ⟨?_, ?_⟩, ![n 0 + 1, n 1, n 2 + 1 / 2], ⟨?_, ?_⟩, ?_⟩
    rotate_right
    · rw [LinearIndependent.pair_iff]
      intro s t hst
      have e1 := congrFun hst 0; have e2 := congrFun hst 2
      simp at e1 e2
      constructor <;> linarith
    all_goals (refine ⟨⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_⟩, ?_⟩ <;> norm_num [tsum, eIdx])
  · refine ⟨![n 0 + 1, n 1, n 2], ⟨?_, ?_⟩, ![n 0, n 1 + 1, n 2], ⟨?_, ?_⟩, ![n 0 + 1, n 1 + 1 / 2, n 2], ⟨?_, ?_⟩, ?_⟩
    rotate_right
    · rw [LinearIndependent.pair_iff]
      intro s t hst
      have e1 := congrFun hst 0; have e2 := congrFun hst 1
      simp at e1 e2
      constructor <;> linarith
    all_goals (refine ⟨⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_⟩, ?_⟩ <;> norm_num [tsum, eIdx])

/-- **Unit-cube contact lemma (pentagons).** In the lattice tiling by pieces and window pieces, a pentagon face of the piece
at `n` and a pentagon face of the window piece at `m` overlap in positive area exactly when `m = n - e_k` for some `k`. -/
theorem pent_contact_iff (n m : Z3) :
    (∃ k l, areaContact (pentPiece n k) (pentWindow m l)) ↔ ∃ k, m = n - eIdx k := by
  constructor
  · rintro ⟨k, l, hc⟩
    obtain ⟨hkl, ho⟩ := face_contact (fun x hx => (pentPiece_sub n k hx).1) (fun x hx => (pentWindow_sub m l hx).1)
      (fun x hx => hx.2) (fun x hx => hx.2) hc
    subst hkl
    obtain ⟨p, hp, -⟩ := hc
    have h1 : (n k : ℝ) = m k + 1 := by rw [← hp.1.2, hp.2.2]
    have h2 : n k = m k + 1 := by exact_mod_cast h1
    exact ⟨k, sub_eIdx_eq k (by omega) fun l hl => (ho l hl).symm⟩
  · rintro ⟨k, rfl⟩
    exact ⟨k, k, pent_contact_mk n k⟩

/-- Two different pieces of the tiling never have overlapping pentagon faces. -/
theorem pent_piece_piece {n n' : Z3} {k l : Fin 3} (hc : areaContact (pentPiece n k) (pentPiece n' l)) : n = n' := by
  obtain ⟨hkl, ho⟩ := face_contact (fun x hx => (pentPiece_sub n k hx).1) (fun x hx => (pentPiece_sub n' l hx).1)
    (fun x hx => hx.2) (fun x hx => hx.2) hc
  subst hkl
  obtain ⟨p, hp, -⟩ := hc
  have h1 : (n k : ℝ) = n' k := by rw [← hp.1.2, hp.2.2]
  have h2 : n k = n' k := by exact_mod_cast h1
  funext i
  by_cases hi : i = k
  · rw [hi]; exact h2
  · exact ho i hi

/-- Two different window pieces of the tiling never have overlapping pentagon faces. -/
theorem pent_window_window {m m' : Z3} {k l : Fin 3} (hc : areaContact (pentWindow m k) (pentWindow m' l)) :
    m = m' := by
  obtain ⟨hkl, ho⟩ := face_contact (fun x hx => (pentWindow_sub m k hx).1) (fun x hx => (pentWindow_sub m' l hx).1)
    (fun x hx => hx.2) (fun x hx => hx.2) hc
  subst hkl
  obtain ⟨p, hp, -⟩ := hc
  have h1 : (m k : ℝ) + 1 = m' k + 1 := by rw [← hp.1.2, hp.2.2]
  have h2 : m k = m' k := by exact_mod_cast (add_right_cancel h1)
  funext i
  by_cases hi : i = k
  · rw [hi]; exact h2
  · exact ho i hi

/-- The whole contact of the piece at `n` and the window piece at `n - e_k` lies in their pentagon faces on `s_k = n_k`. -/
theorem contact_in_pentagons (n : Z3) (k : Fin 3) :
    piece n ∩ window (n - eIdx k) ⊆ pentPiece n k ∩ pentWindow (n - eIdx k) k := by
  rintro x ⟨hx, hy⟩
  have a := cell_bounds hx.1 k
  have b := cell_bounds hy.1 k
  have e : (((n - eIdx k) k : ℤ) : ℝ) = n k - 1 := by simp [eIdx]
  rw [e] at b
  have hxk : x k = n k := by linarith [a.1, b.2]
  exact ⟨⟨hx, hxk⟩, ⟨hy, by rw [e, hxk]; ring⟩⟩

/-- **The overlap is a hexagon**: the pentagon of the piece at `n` on `s_k = n_k` and the pentagon of the window piece at
`n - e_k` overlap in the points of the cell on that plane with `1/2 ≤ ∑ tᵢ ≤ 3/2` (`t = s - n`). -/
theorem pent_overlap (n : Z3) (k : Fin 3) (x : Pt3) :
    x ∈ pentPiece n k ∩ pentWindow (n - eIdx k) k ↔
      x ∈ cell n ∧ x k = n k ∧ 1 / 2 ≤ tsum n x ∧ tsum n x ≤ 3 / 2 := by
  have e : (((n - eIdx k) k : ℤ) : ℝ) = n k - 1 := by simp [eIdx]
  have ho : ∀ l, l ≠ k → (((n - eIdx k) l : ℤ) : ℝ) = n l := fun l hl => by simp [eIdx, hl]
  have hts : ∀ y : Pt3, tsum (n - eIdx k) y = tsum n y + 1 := fun y => by
    rcases fin3_cases k with rfl | rfl | rfl <;> simp [tsum, eIdx] <;> ring
  constructor
  · rintro ⟨⟨⟨hc, ht⟩, hk⟩, ⟨⟨-, ht'⟩, -⟩⟩
    rw [hts] at ht'
    exact ⟨hc, hk, by linarith, ht⟩
  · rintro ⟨hc, hk, h1, h2⟩
    refine ⟨⟨⟨hc, h2⟩, hk⟩, ⟨⟨?_, by rw [hts]; linarith⟩, by rw [e, hk]; ring⟩⟩
    have hb : ∀ l, (((n - eIdx k) l : ℤ) : ℝ) ≤ x l ∧ x l ≤ ((n - eIdx k) l : ℤ) + 1 := fun l => by
      by_cases hl : l = k
      · subst hl; rw [e, hk]; constructor <;> linarith
      · rw [ho l hl]; have := cell_bounds hc l; constructor <;> linarith [this.1, this.2]
    exact ⟨hb 0, hb 1, hb 2⟩

/-! ## One cone: skin `d` and the subdivided triangle -/

/-- In a skin, the piece at `n` and the window piece at `m` (shell numbers `d` and `d - 1`) meet in positive area exactly when
`m = n - e_k`. -/
theorem skin_piece_window {n m : Z3} (hs : isum m + 1 = isum n) :
    areaContact (piece n) (window m) ↔ ∃ k, m = n - eIdx k := by
  simp only [isum] at hs
  constructor
  · intro hc
    by_cases e0 : n 0 = m 0 <;> by_cases e1 : n 1 = m 1 <;> by_cases e2 : n 2 = m 2
    · exfalso; omega
    · exact ⟨2, sub_eIdx_eq 2 (by omega) fun l hl => by
        rcases fin3_cases l with rfl | rfl | rfl
        · exact e0.symm
        · exact e1.symm
        · exact absurd rfl hl⟩
    · exact ⟨1, sub_eIdx_eq 1 (by omega) fun l hl => by
        rcases fin3_cases l with rfl | rfl | rfl
        · exact e0.symm
        · exact absurd rfl hl
        · exact e2.symm⟩
    · exact absurd hc (no_area_two_diff (piece_sub n) (window_sub m) (by decide : (1 : Fin 3) ≠ 2) e1 e2)
    · exact ⟨0, sub_eIdx_eq 0 (by omega) fun l hl => by
        rcases fin3_cases l with rfl | rfl | rfl
        · exact absurd rfl hl
        · exact e1.symm
        · exact e2.symm⟩
    · exact absurd hc (no_area_two_diff (piece_sub n) (window_sub m) (by decide : (0 : Fin 3) ≠ 2) e0 e2)
    · exact absurd hc (no_area_two_diff (piece_sub n) (window_sub m) (by decide : (0 : Fin 3) ≠ 1) e0 e1)
    · exact absurd hc (no_area_two_diff (piece_sub n) (window_sub m) (by decide : (0 : Fin 3) ≠ 1) e0 e1)
  · rintro ⟨k, rfl⟩
    exact areaContact_mono (pentPiece_sub n k) (pentWindow_sub _ k) (pent_contact_mk n k)

/-- Two cells with the same shell number that are different differ in two coordinates. -/
lemma two_diff_of_same_sum {A B : Set Pt3} {n m : Z3} (hA : A ⊆ cell n) (hB : B ⊆ cell m) (hs : isum n = isum m)
    (hne : n ≠ m) : ¬ areaContact A B := by
  simp only [isum] at hs
  by_cases e0 : n 0 = m 0 <;> by_cases e1 : n 1 = m 1 <;> by_cases e2 : n 2 = m 2
  · exact absurd (funext fun l => by rcases fin3_cases l with rfl | rfl | rfl <;> assumption) hne
  · exfalso; omega
  · exfalso; omega
  · exact no_area_two_diff hA hB (by decide : (1 : Fin 3) ≠ 2) e1 e2
  · exfalso; omega
  · exact no_area_two_diff hA hB (by decide : (0 : Fin 3) ≠ 2) e0 e2
  · exact no_area_two_diff hA hB (by decide : (0 : Fin 3) ≠ 1) e0 e1
  · exact no_area_two_diff hA hB (by decide : (0 : Fin 3) ≠ 1) e0 e1

/-- Points of the plane `∑ sᵢ = c` that agree in two coordinates are equal. -/
lemma eq_of_two_level {p q : Pt3} (hl : p 0 + p 1 + p 2 = q 0 + q 1 + q 2) {i j : Fin 3} (hij : i ≠ j)
    (hi : p i = q i) (hj : p j = q j) : p = q := by
  rcases fin3_cases i with rfl | rfl | rfl <;> rcases fin3_cases j with rfl | rfl | rfl <;>
    first
    | exact absurd rfl hij
    | (funext l; rcases fin3_cases l with rfl | rfl | rfl <;> linarith)

/-- Two triangles in cells that differ in two coordinates share at most a point. -/
lemma no_line_two_diff {A B : Set Pt3} {n m : Z3} (hA : A ⊆ cell n) (hB : B ⊆ cell m) {c : ℝ} (hAl : A ⊆ level c)
    {i j : Fin 3} (hij : i ≠ j) (hi : n i ≠ m i) (hj : n j ≠ m j) : ¬ lineContact A B := by
  rintro ⟨p, hp, q, hq, hpq⟩
  have fi := fix_cells (S := A ∩ B) (fun x hx => hA hx.1) (fun x hx => hB hx.2) hi
  have fj := fix_cells (S := A ∩ B) (fun x hx => hA hx.1) (fun x hx => hB hx.2) hj
  have lp : p 0 + p 1 + p 2 = c := hAl hp.1
  have lq : q 0 + q 1 + q 2 = c := hAl hq.1
  exact hpq (eq_of_two_level (by rw [lp, lq]) hij (fi p hp q hq) (fj p hp q hq))

/-- The up triangle at `n` and the down triangle at `m` (shell numbers `d`, `d - 1`) share a side exactly when
`m = n - e_k`. -/
theorem tri_up_down {n m : Z3} (hs : isum m + 1 = isum n) :
    lineContact (upTri n) (downTri m) ↔ ∃ k, m = n - eIdx k := by
  have hs' := hs
  simp only [isum] at hs'
  constructor
  · intro hc
    by_cases e0 : n 0 = m 0 <;> by_cases e1 : n 1 = m 1 <;> by_cases e2 : n 2 = m 2
    · exfalso; omega
    · exact ⟨2, sub_eIdx_eq 2 (by omega) fun l hl => by
        rcases fin3_cases l with rfl | rfl | rfl
        · exact e0.symm
        · exact e1.symm
        · exact absurd rfl hl⟩
    · exact ⟨1, sub_eIdx_eq 1 (by omega) fun l hl => by
        rcases fin3_cases l with rfl | rfl | rfl
        · exact e0.symm
        · exact absurd rfl hl
        · exact e2.symm⟩
    · exact absurd hc (no_line_two_diff (upTri_sub n) (downTri_sub m) (upTri_level n)
        (by decide : (1 : Fin 3) ≠ 2) e1 e2)
    · exact ⟨0, sub_eIdx_eq 0 (by omega) fun l hl => by
        rcases fin3_cases l with rfl | rfl | rfl
        · exact absurd rfl hl
        · exact e1.symm
        · exact e2.symm⟩
    · exact absurd hc (no_line_two_diff (upTri_sub n) (downTri_sub m) (upTri_level n)
        (by decide : (0 : Fin 3) ≠ 2) e0 e2)
    · exact absurd hc (no_line_two_diff (upTri_sub n) (downTri_sub m) (upTri_level n)
        (by decide : (0 : Fin 3) ≠ 1) e0 e1)
    · exact absurd hc (no_line_two_diff (upTri_sub n) (downTri_sub m) (upTri_level n)
        (by decide : (0 : Fin 3) ≠ 1) e0 e1)
  · rintro ⟨k, rfl⟩
    rcases fin3_cases k with rfl | rfl | rfl
    · refine ⟨![n 0, n 1 + 1, n 2], ⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩,
        ![n 0, n 1, n 2 + 1], ⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩, ?_⟩
      rotate_right
      · intro h; have := congrFun h 1; simp at this
      all_goals norm_num [tsum, eIdx]
    · refine ⟨![n 0 + 1, n 1, n 2], ⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩,
        ![n 0, n 1, n 2 + 1], ⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩, ?_⟩
      rotate_right
      · intro h; have := congrFun h 0; simp at this
      all_goals norm_num [tsum, eIdx]
    · refine ⟨![n 0 + 1, n 1, n 2], ⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩,
        ![n 0, n 1 + 1, n 2], ⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩, ?_⟩
      rotate_right
      · intro h; have := congrFun h 0; simp at this
      all_goals norm_num [tsum, eIdx]

/-- The section of the piece at `n` by the plane `∑ sᵢ = ∑ nᵢ + 1` is the up triangle at `n`. -/
theorem piece_section (n : Z3) : piece n ∩ level ((isum n : ℝ) + 1) = upTri n := by
  ext x
  simp only [piece, upTri, cell, level, tsum, isum, Set.mem_inter_iff, Set.mem_ofPred_eq]
  push_cast
  constructor
  · rintro ⟨⟨⟨⟨a0, -⟩, ⟨a1, -⟩, ⟨a2, -⟩⟩, -⟩, hl⟩
    exact ⟨⟨a0, a1, a2⟩, by linarith⟩
  · rintro ⟨⟨a0, a1, a2⟩, ht⟩
    exact ⟨⟨⟨⟨a0, by linarith⟩, ⟨a1, by linarith⟩, ⟨a2, by linarith⟩⟩, by linarith⟩, by linarith⟩

/-- The section of the window piece at `m` by the plane `∑ sᵢ = ∑ mᵢ + 2` is the down triangle at `m`. -/
theorem window_section (m : Z3) : window m ∩ level ((isum m : ℝ) + 2) = downTri m := by
  ext x
  simp only [window, downTri, cell, level, tsum, isum, Set.mem_inter_iff, Set.mem_ofPred_eq]
  push_cast
  constructor
  · rintro ⟨⟨⟨⟨-, b0⟩, ⟨-, b1⟩, ⟨-, b2⟩⟩, -⟩, hl⟩
    exact ⟨⟨b0, b1, b2⟩, by linarith⟩
  · rintro ⟨⟨b0, b1, b2⟩, ht⟩
    exact ⟨⟨⟨⟨by linarith, b0⟩, ⟨by linarith, b1⟩, ⟨by linarith, b2⟩⟩, by linarith⟩, by linarith⟩

/-- Members of a skin: `Sum.inl n` is the piece at `n`, `Sum.inr m` the window piece at `m`. -/
abbrev Tile := Z3 ⊕ Z3

/-- The solid of a member. -/
def solid (X : Tile) : Set Pt3 := Sum.elim piece window X

/-- The section of a member by the plane `∑ sᵢ = d + 1`: up triangle or down triangle. -/
def sect (X : Tile) : Set Pt3 := Sum.elim upTri downTri X

/-- The pentagon faces of a member. -/
def pent (X : Tile) (k : Fin 3) : Set Pt3 := Sum.elim (fun n => pentPiece n k) (fun m => pentWindow m k) X

/-- Membership of skin `d`: pieces of shell `d` and the window pieces that come in with it (shell number `d - 1`). -/
def inSkin (d : ℕ) (X : Tile) : Prop := Sum.elim (fun n => nonneg n ∧ isum n = d) (fun m => nonneg m ∧ isum m + 1 = d) X

/-- The cell of a member. -/
def tileIdx (X : Tile) : Z3 := Sum.elim id id X

lemma solid_sub (X : Tile) : solid X ⊆ cell (tileIdx X) := by
  rcases X with n | m
  · exact piece_sub n
  · exact window_sub m

lemma sect_sub (X : Tile) : sect X ⊆ cell (tileIdx X) := by
  rcases X with n | m
  · exact upTri_sub n
  · exact downTri_sub m

lemma sect_level (d : ℕ) {X : Tile} (hX : inSkin d X) : sect X ⊆ level ((d : ℝ) + 1) := by
  rcases X with n | m
  · have h : (isum n : ℝ) = d := by exact_mod_cast hX.2
    have := upTri_level n; rw [h] at this; exact this
  · have h : (isum m : ℝ) + 1 = d := by exact_mod_cast hX.2
    have := downTri_level m
    rw [show (isum m : ℝ) + 2 = d + 1 by linarith] at this; exact this

/-- **Sections.** The section of a member of skin `d` by the plane `∑ sᵢ = d + 1` is its small triangle. -/
theorem section_eq (d : ℕ) {X : Tile} (hX : inSkin d X) : solid X ∩ level ((d : ℝ) + 1) = sect X := by
  rcases X with n | m
  · have h : (isum n : ℝ) = d := by exact_mod_cast hX.2
    have := piece_section n; rw [h] at this; exact this
  · have h : (isum m : ℝ) + 1 = d := by exact_mod_cast hX.2
    have := window_section m
    rw [show (isum m : ℝ) + 2 = d + 1 by linarith] at this; exact this

/-- **The sections cover the triangle** `sᵢ ≥ 0, ∑ sᵢ = d + 1`: every point of it lies in the up triangle of a piece of skin
`d` or in the down triangle of a window piece of skin `d`. -/
theorem skin_sections_cover (d : ℕ) {x : Pt3} (h0 : 0 ≤ x 0) (h1 : 0 ≤ x 1) (h2 : 0 ≤ x 2)
    (hs : x 0 + x 1 + x 2 = d + 1) : ∃ X : Tile, inSkin d X ∧ x ∈ sect X := by
  have a0 := Int.floor_le (x 0); have b0 := Int.lt_floor_add_one (x 0)
  have a1 := Int.floor_le (x 1); have b1 := Int.lt_floor_add_one (x 1)
  have a2 := Int.floor_le (x 2); have b2 := Int.lt_floor_add_one (x 2)
  have g0 : 0 ≤ ⌊x 0⌋ := Int.floor_nonneg.mpr h0
  have g1 : 0 ≤ ⌊x 1⌋ := Int.floor_nonneg.mpr h1
  have g2 : 0 ≤ ⌊x 2⌋ := Int.floor_nonneg.mpr h2
  have hk : ((((d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋)) : ℤ) : ℝ) =
      (x 0 - ⌊x 0⌋) + (x 1 - ⌊x 1⌋) + (x 2 - ⌊x 2⌋) := by push_cast; linarith
  have hk0 : 0 ≤ (d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋) := by
    have : (0 : ℝ) ≤ ((((d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋)) : ℤ) : ℝ) := by rw [hk]; linarith
    exact_mod_cast this
  have hk3 : (d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋) < 3 := by
    have : ((((d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋)) : ℤ) : ℝ) < 3 := by rw [hk]; linarith
    exact_mod_cast this
  obtain hc | hc | hc : (d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋) = 0 ∨
      (d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋) = 1 ∨ (d : ℤ) + 1 - (⌊x 0⌋ + ⌊x 1⌋ + ⌊x 2⌋) = 2 := by omega
  · -- a lattice point: the corner of an up triangle
    rw [hc] at hk; push_cast at hk
    have e0 : x 0 = ⌊x 0⌋ := by linarith
    have e1 : x 1 = ⌊x 1⌋ := by linarith
    have e2 : x 2 = ⌊x 2⌋ := by linarith
    have hpos : 1 ≤ ⌊x 0⌋ ∨ 1 ≤ ⌊x 1⌋ ∨ 1 ≤ ⌊x 2⌋ := by omega
    rcases hpos with h | h | h
    · refine ⟨Sum.inl ![⌊x 0⌋ - 1, ⌊x 1⌋, ⌊x 2⌋], ⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩
      all_goals (try simp only [isum, tsum, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, Int.cast_sub, Int.cast_one])
      all_goals first | omega | linarith
    · refine ⟨Sum.inl ![⌊x 0⌋, ⌊x 1⌋ - 1, ⌊x 2⌋], ⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩
      all_goals (try simp only [isum, tsum, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, Int.cast_sub, Int.cast_one])
      all_goals first | omega | linarith
    · refine ⟨Sum.inl ![⌊x 0⌋, ⌊x 1⌋, ⌊x 2⌋ - 1], ⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩
      all_goals (try simp only [isum, tsum, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, Int.cast_sub, Int.cast_one])
      all_goals first | omega | linarith
  · rw [hc] at hk; push_cast at hk
    refine ⟨Sum.inl ![⌊x 0⌋, ⌊x 1⌋, ⌊x 2⌋], ⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩
    all_goals (try simp only [isum, tsum, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, Int.cast_sub, Int.cast_one])
    all_goals first | omega | linarith
  · rw [hc] at hk; push_cast at hk
    refine ⟨Sum.inr ![⌊x 0⌋, ⌊x 1⌋, ⌊x 2⌋], ⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨⟨?_, ?_, ?_⟩, ?_⟩⟩
    all_goals (try simp only [isum, tsum, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, Int.cast_sub, Int.cast_one])
    all_goals first | omega | linarith

/-- **No overlaps**: two different small triangles of skin `d` meet in no positive area. -/
theorem sections_no_overlap (d : ℕ) {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y) (hXY : X ≠ Y) :
    ¬ areaContact (sect X) (sect Y) := by
  have hidx : tileIdx X ≠ tileIdx Y := by
    rcases X with n | m <;> rcases Y with n' | m'
    · exact fun h => hXY (by simp only [tileIdx, Sum.elim_inl, id] at h; rw [h])
    · intro h; simp only [tileIdx, Sum.elim_inl, Sum.elim_inr, id] at h
      have := hX.2; have := hY.2; subst h; omega
    · intro h; simp only [tileIdx, Sum.elim_inl, Sum.elim_inr, id] at h
      have := hX.2; have := hY.2; subst h; omega
    · exact fun h => hXY (by simp only [tileIdx, Sum.elim_inr, id] at h; rw [h])
  obtain ⟨i, hi⟩ := Function.ne_iff.mp hidx
  refine line_sum (k := i) (fix_cells (fun x hx => sect_sub X hx.1) (fun x hx => sect_sub Y hx.2) hi) ?_
  intro p hp q hq
  have e1 : p 0 + p 1 + p 2 = (d : ℝ) + 1 := sect_level d hX hp.1
  have e2 : q 0 + q 1 + q 2 = (d : ℝ) + 1 := sect_level d hX hq.1
  rw [e1, e2]

/-- The pentagon contact between two members. -/
def pentContact (X Y : Tile) : Prop := ∃ k l, areaContact (pent X k) (pent Y l)

/-- **Theorem 8, one cone.** For two different members of skin `d` in one cone, a pentagon contact, and also any contact of
positive area, happens exactly when their small triangles in the plane `∑ sᵢ = d + 1` share a side. So the bond network of
skin `d` in a cone is the dual graph of the triangle cut into `(d + 1)²` small triangles (pieces up, window pieces down). -/
theorem skin_network (d : ℕ) {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y) (hXY : X ≠ Y) :
    (pentContact X Y ↔ lineContact (sect X) (sect Y)) ∧
      (areaContact (solid X) (solid Y) ↔ lineContact (sect X) (sect Y)) := by
  rcases X with n | m <;> rcases Y with n' | m'
  · have hne : n ≠ n' := fun h => hXY (by rw [h])
    have hs : isum n = isum n' := by rw [hX.2, hY.2]
    have hl : ¬ lineContact (upTri n) (upTri n') := by
      intro hc
      simp only [isum] at hs
      by_cases e0 : n 0 = n' 0 <;> by_cases e1 : n 1 = n' 1 <;> by_cases e2 : n 2 = n' 2
      · exact hne (funext fun l => by rcases fin3_cases l with rfl | rfl | rfl <;> assumption)
      · omega
      · omega
      · exact no_line_two_diff (upTri_sub n) (upTri_sub n') (upTri_level n) (by decide : (1 : Fin 3) ≠ 2) e1 e2 hc
      · omega
      · exact no_line_two_diff (upTri_sub n) (upTri_sub n') (upTri_level n) (by decide : (0 : Fin 3) ≠ 2) e0 e2 hc
      · exact no_line_two_diff (upTri_sub n) (upTri_sub n') (upTri_level n) (by decide : (0 : Fin 3) ≠ 1) e0 e1 hc
      · exact no_line_two_diff (upTri_sub n) (upTri_sub n') (upTri_level n) (by decide : (0 : Fin 3) ≠ 1) e0 e1 hc
    refine ⟨⟨fun ⟨k, l, hc⟩ => absurd (pent_piece_piece hc) hne, fun h => absurd h hl⟩,
      ⟨fun hc => absurd hc (two_diff_of_same_sum (piece_sub n) (piece_sub n') hs hne), fun h => absurd h hl⟩⟩
  · have hs : isum m' + 1 = isum n := by rw [hX.2, hY.2]
    refine ⟨?_, ?_⟩
    · exact (pent_contact_iff n m').trans (tri_up_down hs).symm
    · exact (skin_piece_window hs).trans (tri_up_down hs).symm
  · have hs : isum m + 1 = isum n' := by rw [hX.2, hY.2]
    refine ⟨?_, ?_⟩
    · show (∃ k l, areaContact (pentWindow m k) (pentPiece n' l)) ↔ lineContact (downTri m) (upTri n')
      rw [lineContact_comm, tri_up_down hs, ← pent_contact_iff]
      constructor
      · rintro ⟨k, l, h⟩; exact ⟨l, k, (areaContact_comm _ _).mp h⟩
      · rintro ⟨k, l, h⟩; exact ⟨l, k, (areaContact_comm _ _).mp h⟩
    · show areaContact (window m) (piece n') ↔ lineContact (downTri m) (upTri n')
      rw [lineContact_comm, areaContact_comm, skin_piece_window hs, tri_up_down hs]
  · have hne : m ≠ m' := fun h => hXY (by rw [h])
    have hs : isum m = isum m' := by have := hX.2; have := hY.2; omega
    have hl : ¬ lineContact (downTri m) (downTri m') := by
      intro hc
      simp only [isum] at hs
      by_cases e0 : m 0 = m' 0 <;> by_cases e1 : m 1 = m' 1 <;> by_cases e2 : m 2 = m' 2
      · exact hne (funext fun l => by rcases fin3_cases l with rfl | rfl | rfl <;> assumption)
      · omega
      · omega
      · exact no_line_two_diff (downTri_sub m) (downTri_sub m') (downTri_level m) (by decide : (1 : Fin 3) ≠ 2) e1 e2 hc
      · omega
      · exact no_line_two_diff (downTri_sub m) (downTri_sub m') (downTri_level m) (by decide : (0 : Fin 3) ≠ 2) e0 e2 hc
      · exact no_line_two_diff (downTri_sub m) (downTri_sub m') (downTri_level m) (by decide : (0 : Fin 3) ≠ 1) e0 e1 hc
      · exact no_line_two_diff (downTri_sub m) (downTri_sub m') (downTri_level m) (by decide : (0 : Fin 3) ≠ 1) e0 e1 hc
    refine ⟨⟨fun ⟨k, l, hc⟩ => absurd (pent_window_window hc) hne, fun h => absurd h hl⟩,
      ⟨fun hc => absurd hc (two_diff_of_same_sum (window_sub m) (window_sub m') hs hne), fun h => absurd h hl⟩⟩

/-! ## The real pieces: the affine coordinate map -/

section Real

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The point of the cone with coordinates `x` (steps `a, b, c` from `o`). -/
def coordMap (o a b c : V) (x : Pt3) : V := o + x 0 • a + x 1 • b + x 2 • c

/-- The linear part. -/
def linC (a b c : V) (u : Pt3) : V := u 0 • a + u 1 • b + u 2 • c

lemma coordMap_sub (o a b c : V) (x y : Pt3) : coordMap o a b c y - coordMap o a b c x = linC a b c (y - x) := by
  simp only [coordMap, linC, Pi.sub_apply]; module

lemma linC_comb (a b c : V) (s t : ℝ) (u v : Pt3) :
    s • linC a b c u + t • linC a b c v = linC a b c (s • u + t • v) := by
  simp only [linC, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; module

lemma linC_eq_zero (a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {u : Pt3} (h : linC a b c u = 0) : u = 0 := by
  obtain ⟨h0, h1, h2⟩ := hind _ _ _ h
  funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp [h0, h1, h2]

lemma coordMap_inj (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0) :
    Function.Injective (coordMap o a b c) := by
  intro x y h
  have : linC a b c (x - y) = 0 := by rw [← coordMap_sub, h, sub_self]
  exact sub_eq_zero.mp (linC_eq_zero a b c hind this)

lemma li_linC_iff (a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0) (u v : Pt3) :
    LinearIndependent ℝ ![linC a b c u, linC a b c v] ↔ LinearIndependent ℝ ![u, v] := by
  rw [LinearIndependent.pair_iff, LinearIndependent.pair_iff]
  constructor
  · intro h s t hst
    exact h s t (by rw [linC_comb, hst]; simp [linC])
  · intro h s t hst
    exact h s t (linC_eq_zero a b c hind (by rw [← linC_comb]; exact hst))

/-- Positive area is kept by the coordinate map, both ways. -/
theorem areaSet_image_iff (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (S : Set Pt3) : areaSet (coordMap o a b c '' S) ↔ areaSet S := by
  constructor
  · rintro ⟨_, ⟨p, hp, rfl⟩, _, ⟨q, hq, rfl⟩, _, ⟨r, hr, rfl⟩, hli⟩
    rw [coordMap_sub, coordMap_sub] at hli
    exact ⟨p, hp, q, hq, r, hr, (li_linC_iff a b c hind _ _).mp hli⟩
  · rintro ⟨p, hp, q, hq, r, hr, hli⟩
    refine ⟨_, ⟨p, hp, rfl⟩, _, ⟨q, hq, rfl⟩, _, ⟨r, hr, rfl⟩, ?_⟩
    rw [coordMap_sub, coordMap_sub]
    exact (li_linC_iff a b c hind _ _).mpr hli

/-- **Contacts of positive area are kept by the affine coordinate map**, so they can be read in unit cubes. -/
theorem areaContact_image_iff (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (A B : Set Pt3) : areaContact (coordMap o a b c '' A) (coordMap o a b c '' B) ↔ areaContact A B := by
  unfold areaContact
  rw [← Set.image_inter (coordMap_inj o a b c hind)]
  exact areaSet_image_iff o a b c hind _

/-- The piece at `n` is the first half of the parallelepiped (`half1`, the cut tetrahedron) moved by the lattice vector `n`. -/
theorem coordMap_piece (o a b c : V) (n : Z3) :
    coordMap o a b c '' piece n = tshift (latv a b c (n 0) (n 1) (n 2)) (half1 o a b c) := by
  ext y
  rw [mem_tshift]
  constructor
  · rintro ⟨x, ⟨⟨⟨h0, h0'⟩, ⟨h1, h1'⟩, ⟨h2, h2'⟩⟩, ht⟩, rfl⟩
    simp only [tsum] at ht
    refine ⟨x 0 - n 0, x 1 - n 1, x 2 - n 2, by linarith, by linarith, by linarith, by linarith, by linarith,
      by linarith, by linarith, ?_⟩
    simp only [coordMap, latv, pt]; module
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, hy⟩
    rw [sub_eq_iff_eq_add] at hy
    refine ⟨![n 0 + s, n 1 + t, n 2 + r], ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_⟩, ?_⟩
    rotate_right
    · rw [hy]; simp only [coordMap, latv, pt, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.head_cons, Matrix.tail_cons]; module
    all_goals simp [tsum] <;> linarith

/-- The window piece at `m` is the second half of the parallelepiped (`half2`) moved by the lattice vector `m`. -/
theorem coordMap_window (o a b c : V) (m : Z3) :
    coordMap o a b c '' window m = tshift (latv a b c (m 0) (m 1) (m 2)) (half2 o a b c) := by
  ext y
  rw [mem_tshift]
  constructor
  · rintro ⟨x, ⟨⟨⟨h0, h0'⟩, ⟨h1, h1'⟩, ⟨h2, h2'⟩⟩, ht⟩, rfl⟩
    simp only [tsum] at ht
    refine ⟨x 0 - m 0, x 1 - m 1, x 2 - m 2, by linarith, by linarith, by linarith, by linarith, by linarith,
      by linarith, by linarith, ?_⟩
    simp only [coordMap, latv, pt]; module
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, hy⟩
    rw [sub_eq_iff_eq_add] at hy
    refine ⟨![m 0 + s, m 1 + t, m 2 + r], ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_⟩, ?_⟩
    rotate_right
    · rw [hy]; simp only [coordMap, latv, pt, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.head_cons, Matrix.tail_cons]; module
    all_goals simp [tsum] <;> linarith

/-- **Theorem 8, one cone, real pieces.** The same statement for the real pieces of the cone of any tetrahedron (edges from
`o` independent). -/
theorem skin_network_real (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (d : ℕ) {X Y : Tile} (hX : inSkin d X) (hY : inSkin d Y) (hXY : X ≠ Y) :
    ((∃ k l, areaContact (coordMap o a b c '' pent X k) (coordMap o a b c '' pent Y l)) ↔
        lineContact (sect X) (sect Y)) ∧
      (areaContact (coordMap o a b c '' solid X) (coordMap o a b c '' solid Y) ↔ lineContact (sect X) (sect Y)) := by
  obtain ⟨h1, h2⟩ := skin_network d hX hY hXY
  refine ⟨?_, by rw [areaContact_image_iff o a b c hind]; exact h2⟩
  simp only [areaContact_image_iff o a b c hind]
  exact h1

/-! ## A wall between two cones -/

/-- Two cones over the same two outer steps `a, b`, with third steps `c` and `c' = α a + β b - γ c`, `γ > 0` (on the other
side of the wall): a common point has the same coordinates in both, and lies on the wall. -/
lemma wall_meet (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {x y : Pt3} (hx : 0 ≤ x 2) (hy : 0 ≤ y 2)
    (h : coordMap o a b c x = coordMap o a b (α • a + β • b - γ • c) y) : x = y ∧ x 2 = 0 := by
  have h0 : (x 0 - y 0 - α * y 2) • a + (x 1 - y 1 - β * y 2) • b + (x 2 + γ * y 2) • c = 0 := by
    have := sub_eq_zero.mpr h
    rw [← this]; simp only [coordMap]; module
  obtain ⟨e0, e1, e2⟩ := hind _ _ _ h0
  have hgy : 0 ≤ γ * y 2 := mul_nonneg hγ.le hy
  have hx2 : x 2 = 0 := by linarith
  have hy2 : y 2 = 0 := by
    have : γ * y 2 = 0 := by linarith
    exact (mul_eq_zero.mp this).resolve_left hγ.ne'
  rw [hy2, mul_zero, sub_zero] at e0 e1
  refine ⟨funext fun l => ?_, hx2⟩
  rcases fin3_cases l with rfl | rfl | rfl
  · linarith
  · linarith
  · rw [hx2, hy2]

lemma wall_inter (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {A B : Set Pt3} (hA : ∀ x ∈ A, 0 ≤ x 2) (hB : ∀ y ∈ B, 0 ≤ y 2) :
    coordMap o a b c '' A ∩ coordMap o a b (α • a + β • b - γ • c) '' B =
      coordMap o a b c '' (A ∩ B ∩ {x | x 2 = 0}) := by
  ext P
  constructor
  · rintro ⟨⟨x, hx, rfl⟩, ⟨y, hy, hxy⟩⟩
    obtain ⟨rfl, h2⟩ := wall_meet o a b c hind hγ (hA x hx) (hB y hy) hxy.symm
    exact ⟨x, ⟨⟨hx, hy⟩, h2⟩, rfl⟩
  · rintro ⟨x, ⟨⟨hx, hy⟩, h2⟩, rfl⟩
    refine ⟨⟨x, hx, rfl⟩, ⟨x, hy, ?_⟩⟩
    simp only [Set.mem_ofPred_eq] at h2
    simp only [coordMap, h2, zero_smul, add_zero]

lemma wall_contact_iff (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {A B : Set Pt3} (hA : ∀ x ∈ A, 0 ≤ x 2) (hB : ∀ y ∈ B, 0 ≤ y 2) :
    areaContact (coordMap o a b c '' A) (coordMap o a b (α • a + β • b - γ • c) '' B) ↔
      areaSet (A ∩ B ∩ {x | x 2 = 0}) := by
  unfold areaContact
  rw [wall_inter o a b c hind hγ hA hB]
  exact areaSet_image_iff o a b c hind _

lemma nonneg_cell2 {n : Z3} (hn : nonneg n) {A : Set Pt3} (hA : A ⊆ cell n) : ∀ x ∈ A, 0 ≤ x 2 := fun x hx => by
  have := (cell_bounds (hA hx) 2).1
  have h2 : (0 : ℝ) ≤ n 2 := by exact_mod_cast hn.2.2
  linarith

/-- On the wall `s₂ = 0` a cell with `n ≥ 0` is reached only when `n₂ = 0`. -/
lemma wall_idx {n : Z3} (hn : nonneg n) {x : Pt3} (hx : x ∈ cell n) (h2 : x 2 = 0) : n 2 = 0 := by
  have := (cell_bounds hx 2).1
  rw [h2] at this
  have h' : n 2 ≤ 0 := by exact_mod_cast this
  have := hn.2.2
  omega

/-- On the wall, two cells with no negative index that meet in positive area are the same cell. -/
lemma wall_same_cell {A B : Set Pt3} {n m : Z3} (hn : nonneg n) (hm : nonneg m) (hA : A ⊆ cell n) (hB : B ⊆ cell m)
    (hc : areaSet (A ∩ B ∩ {x | x 2 = 0})) : n = m ∧ n 2 = 0 := by
  have hfix2 : ∀ p ∈ A ∩ B ∩ {x | x 2 = 0}, ∀ q ∈ A ∩ B ∩ {x | x 2 = 0}, p 2 = q 2 :=
    fun p hp q hq => by rw [hp.2, hq.2]
  have hcA : ∀ x ∈ A ∩ B ∩ {x | x 2 = 0}, x ∈ cell n := fun x hx => hA hx.1.1
  have hcB : ∀ x ∈ A ∩ B ∩ {x | x 2 = 0}, x ∈ cell m := fun x hx => hB hx.1.2
  have e0 : n 0 = m 0 := by
    by_contra h
    exact line_pair (by decide : (0 : Fin 3) ≠ 2) (fix_cells hcA hcB h) hfix2 hc
  have e1 : n 1 = m 1 := by
    by_contra h
    exact line_pair (by decide : (1 : Fin 3) ≠ 2) (fix_cells hcA hcB h) hfix2 hc
  obtain ⟨p, hp, -⟩ := hc
  have n2 := wall_idx hn (hcA p hp) hp.2
  have m2 := wall_idx hm (hcB p hp) hp.2
  refine ⟨funext fun l => ?_, n2⟩
  rcases fin3_cases l with rfl | rfl | rfl
  · exact e0
  · exact e1
  · rw [n2, m2]

/-- **Wall, pieces.** A piece of one cone (index `n ≥ 0`) and a piece of the neighbouring cone (index `n' ≥ 0`, coordinates
of the neighbour) meet in positive area exactly when both sit on the wall (`n₂ = 0`) in the same wall cell (`n' = n`); then
they meet in their pentagon faces on the wall. -/
theorem wall_piece_piece (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {n n' : Z3} (hn : nonneg n) (hn' : nonneg n') :
    (areaContact (coordMap o a b c '' piece n) (coordMap o a b (α • a + β • b - γ • c) '' piece n') ↔
        n 2 = 0 ∧ n' = n) ∧
      (areaContact (coordMap o a b c '' pentPiece n 2) (coordMap o a b (α • a + β • b - γ • c) '' pentPiece n' 2) ↔
        n 2 = 0 ∧ n' = n) := by
  have hPn := nonneg_cell2 hn (piece_sub n)
  have hPn' := nonneg_cell2 hn' (piece_sub n')
  have hQn := nonneg_cell2 hn (fun x hx => piece_sub n (pentPiece_sub n 2 hx))
  have hQn' := nonneg_cell2 hn' (fun x hx => piece_sub n' (pentPiece_sub n' 2 hx))
  -- the three wall points of the pentagon
  have hmk : n 2 = 0 → areaSet (pentPiece n 2 ∩ pentPiece n 2 ∩ {x | x 2 = 0}) := fun h2 => by
    have c2 : ((n 2 : ℤ) : ℝ) = 0 := by exact_mod_cast h2
    refine ⟨![n 0, n 1, 0], ⟨⟨?_, ?_⟩, ?_⟩, ![n 0 + 1, n 1, 0], ⟨⟨?_, ?_⟩, ?_⟩, ![n 0, n 1 + 1, 0], ⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
    rotate_right
    · rw [LinearIndependent.pair_iff]
      intro s t hst
      have e0 := congrFun hst 0; have e1 := congrFun hst 1
      simp at e0 e1
      constructor <;> linarith
    all_goals
      first
      | (simp; done)
      | (refine ⟨⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_⟩, ?_⟩ <;> norm_num [tsum, c2])
  refine ⟨⟨fun hc => ?_, ?_⟩, ⟨fun hc => ?_, ?_⟩⟩
  · obtain ⟨h1, h2⟩ := wall_same_cell hn hn' (piece_sub n) (piece_sub n') ((wall_contact_iff o a b c hind hγ hPn hPn').mp hc)
    exact ⟨h2, h1.symm⟩
  · rintro ⟨h2, hnn⟩
    rw [hnn]
    exact (wall_contact_iff o a b c hind hγ hPn hPn).mpr
      (areaSet_mono (Set.inter_subset_inter (Set.inter_subset_inter (pentPiece_sub n 2) (pentPiece_sub n 2)) le_rfl)
        (hmk h2))
  · obtain ⟨h1, h2⟩ := wall_same_cell hn hn' (fun x hx => piece_sub n (pentPiece_sub n 2 hx))
      (fun x hx => piece_sub n' (pentPiece_sub n' 2 hx)) ((wall_contact_iff o a b c hind hγ hQn hQn').mp hc)
    exact ⟨h2, h1.symm⟩
  · rintro ⟨h2, hnn⟩
    rw [hnn]
    exact (wall_contact_iff o a b c hind hγ hQn hQn).mpr (hmk h2)

/-- **Wall, window pieces.** A window piece of one cone and one of the neighbouring cone meet in positive area exactly when
both sit on the wall in the same wall cell; they meet in a triangle face (on the wall), and no pentagon face of either takes
part in any contact of positive area across the wall. -/
theorem wall_window_window (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {m m' : Z3} (hm : nonneg m) (hm' : nonneg m') :
    (areaContact (coordMap o a b c '' window m) (coordMap o a b (α • a + β • b - γ • c) '' window m') ↔
        m 2 = 0 ∧ m' = m) ∧
      (∀ k l : Fin 3, ¬ areaContact (coordMap o a b c '' pentWindow m k)
        (coordMap o a b (α • a + β • b - γ • c) '' pentWindow m' l)) ∧
      (coordMap o a b c '' window m ∩ coordMap o a b (α • a + β • b - γ • c) '' window m' ⊆
        coordMap o a b c '' triWindow m 2) := by
  have hWm := nonneg_cell2 hm (window_sub m)
  have hWm' := nonneg_cell2 hm' (window_sub m')
  refine ⟨⟨fun hc => ?_, ?_⟩, fun k l hc => ?_, ?_⟩
  · obtain ⟨h1, h2⟩ := wall_same_cell hm hm' (window_sub m) (window_sub m')
      ((wall_contact_iff o a b c hind hγ hWm hWm').mp hc)
    exact ⟨h2, h1.symm⟩
  · rintro ⟨h2, hnn⟩
    rw [hnn]
    refine (wall_contact_iff o a b c hind hγ hWm hWm).mpr ?_
    have c2 : ((m 2 : ℤ) : ℝ) = 0 := by exact_mod_cast h2
    refine ⟨![m 0 + 1, m 1 + 1, 0], ⟨⟨?_, ?_⟩, ?_⟩, ![m 0 + 1, m 1 + 1 / 2, 0], ⟨⟨?_, ?_⟩, ?_⟩,
      ![m 0 + 1 / 2, m 1 + 1, 0], ⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
    rotate_right
    · rw [LinearIndependent.pair_iff]
      intro s t hst
      have e0 := congrFun hst 0; have e1 := congrFun hst 1
      norm_num at e0 e1
      constructor <;> linarith
    all_goals
      first
      | (simp; done)
      | (refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_⟩ <;> norm_num [tsum, c2])
  · have hA := nonneg_cell2 hm (fun x hx => window_sub m (pentWindow_sub m k hx))
    have hB := nonneg_cell2 hm' (fun x hx => window_sub m' (pentWindow_sub m' l hx))
    have hs := (wall_contact_iff o a b c hind hγ hA hB).mp hc
    have hfix2 : ∀ p ∈ pentWindow m k ∩ pentWindow m' l ∩ {x | x 2 = 0},
        ∀ q ∈ pentWindow m k ∩ pentWindow m' l ∩ {x | x 2 = 0}, p 2 = q 2 := fun p hp q hq => by rw [hp.2, hq.2]
    have hfixk : ∀ p ∈ pentWindow m k ∩ pentWindow m' l ∩ {x | x 2 = 0},
        ∀ q ∈ pentWindow m k ∩ pentWindow m' l ∩ {x | x 2 = 0}, p k = q k :=
      fun p hp q hq => by rw [hp.1.1.2, hq.1.1.2]
    by_cases hk : k = 2
    · subst hk
      obtain ⟨p, hp, -⟩ := hs
      have e1 : p 2 = m 2 + 1 := hp.1.1.2
      have e2 : p 2 = 0 := hp.2
      have : (0 : ℝ) ≤ m 2 := by exact_mod_cast hm.2.2
      linarith
    · exact line_pair hk hfixk hfix2 hs
  · rintro P ⟨⟨x, hx, rfl⟩, ⟨y, hy, hxy⟩⟩
    obtain ⟨rfl, h2⟩ := wall_meet o a b c hind hγ (hWm x hx) (hWm' y hy) hxy.symm
    refine ⟨x, ⟨hx, ?_⟩, rfl⟩
    have := wall_idx hm hx.1 h2
    rw [h2, this]; simp

/-- **Wall, a piece and a window piece** of the two cones never meet in positive area. -/
theorem wall_piece_window (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 < γ) {n m : Z3} (hn : nonneg n) (hm : nonneg m) :
    ¬ areaContact (coordMap o a b c '' piece n) (coordMap o a b (α • a + β • b - γ • c) '' window m) ∧
      ¬ areaContact (coordMap o a b c '' window m) (coordMap o a b (α • a + β • b - γ • c) '' piece n) := by
  have key : ∀ {A B : Set Pt3}, A ⊆ piece n → B ⊆ window m → ¬ areaSet (A ∩ B ∩ {x | x 2 = 0}) := by
    intro A B hA hB hc
    obtain ⟨h1, h2⟩ := wall_same_cell hn hm (fun x hx => piece_sub n (hA hx)) (fun x hx => window_sub m (hB hx)) hc
    subst h1
    refine line_sum (k := 2) (fun p hp q hq => by rw [hp.2, hq.2]) ?_ hc
    intro p hp q hq
    have a := (hA hp.1.1).2; have b := (hB hp.1.2).2
    have a' := (hA hq.1.1).2; have b' := (hB hq.1.2).2
    simp only [tsum] at a b a' b'
    linarith
  constructor
  · intro hc
    exact key le_rfl le_rfl ((wall_contact_iff o a b c hind hγ (nonneg_cell2 hn (piece_sub n))
      (nonneg_cell2 hm (window_sub m))).mp hc)
  · intro hc
    have hs := (wall_contact_iff o a b c hind hγ (nonneg_cell2 hm (window_sub m))
      (nonneg_cell2 hn (piece_sub n))).mp hc
    rw [Set.inter_comm (window m)] at hs
    exact key le_rfl le_rfl hs

end Real

end DictoHeptahedraProof
