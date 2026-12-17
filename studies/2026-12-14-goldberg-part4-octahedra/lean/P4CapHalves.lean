module

public import GoldbergRevisited.Hepta7XXXIV
public import GoldbergRevisited.HeptaHalf

@[expose] public section

/-!
# Goldberg's 8-VII-1, 8-VII-2, 8-VII-3 (halves of the capped cubes of Stein's clusters) fill space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335, Section 5: the seven-cube star cluster, the
thirteen-cube cluster and the cluster of a cube with half a cube on each face tile space (Stein); dividing the central cube into
six square pyramids makes each arm a nine-faced capped cube (or capped double cube, capped half-cube), and "if each of these
capped cubes is divided into congruent parts by a plane through the axis, but not containing an edge, then the resultant parts
are eight-faced space-fillers, designated by 8-VII-1, 8-VII-2 and 8-VII-3".

Part III (`Hepta7XXXIV.lean`) proves that the arms fill space: `capPrism2` (the seven-cube cluster's arm, `[-1, 1]² × [0, 2]`
with apex `(0, 0, 3)`), `capPrism4` (the thirteen-cube cluster's, `[-1, 1]² × [0, 4]`, apex `(0, 0, 5)`) and `capPrism1` (the
half-cube cluster's, `[-1, 1]² × [0, 1]`, apex `(0, 0, 2)`). The half-turn about the axis maps each onto itself and exchanges the
two sides of every plane through the axis, so every such half fills space (`fillsSpace_half`). Goldberg's octahedra are the
planes not containing an edge (F8, 15 edges, 143-36, checked exactly in the Part IV study, `exact_vii.py`); the theorem holds
for every plane through the axis.
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- the half-turn about the `z`-axis -/
def p4hTurnZ : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]]

theorem p4hTurnZ_ortho : OrthoR p4hTurnZ := by
  simp only [OrthoR, p4hTurnZ]; norm_num

noncomputable def p4sigZ : Space ≃ᵃⁱ[ℝ] Space := isoR p4hTurnZ p4hTurnZ_ortho 0

theorem p4sigZ_apply (z : Space) : p4sigZ z = !₂[-z 0, -z 1, z 2] := by
  ext i; fin_cases i <;> simp [p4sigZ, isoR_coord, p4hTurnZ]

theorem p4sigZ_pt (a b c : ℝ) : p4sigZ !₂[a, b, c] = !₂[-a, -b, c] := by
  rw [p4sigZ_apply]; ext i; fin_cases i <;> simp

theorem p4sigZ_sigZ (z : Space) : p4sigZ (p4sigZ z) = z := by
  rw [p4sigZ_apply, p4sigZ_apply]; ext i; fin_cases i <;> simp

theorem p4sigZ_cp1 : p4sigZ '' capPrism1 ⊆ capPrism1 := by
  rw [capPrism1, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism1Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p4sigZ_pt] <;> norm_num [capPrism1Pts]

theorem p4sigZ_cp2 : p4sigZ '' capPrism2 ⊆ capPrism2 := by
  rw [capPrism2, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism2Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p4sigZ_pt] <;> norm_num [capPrism2Pts]

theorem p4sigZ_cp4 : p4sigZ '' capPrism4 ⊆ capPrism4 := by
  rw [capPrism4, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism4Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p4sigZ_pt] <;> norm_num [capPrism4Pts]

theorem p4sigZ_swap (a b : ℝ) (z : Space) :
    inner ℝ (!₂[a, b, 0] : Space) (p4sigZ z) - 0 = -(inner ℝ (!₂[a, b, 0] : Space) z - 0) := by
  simp [inner3, p4sigZ_apply]; ring

theorem p4_ne_zero_ab {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) : (!₂[a, b, 0] : Space) ≠ 0 := by
  intro h0; apply hn
  exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0⟩

/-- **Goldberg's 8-VII-1**: the capped cube of the seven-cube cluster halved by the plane through its axis with normal `(a, b, 0)` -/
def goldberg8VII1 (a b : ℝ) : Set Space := capPrism2 ∩ {z | inner ℝ (!₂[a, b, 0] : Space) z ≤ 0}

/-- **Goldberg's 8-VII-2**: the capped double cube of the thirteen-cube cluster, halved likewise -/
def goldberg8VII2 (a b : ℝ) : Set Space := capPrism4 ∩ {z | inner ℝ (!₂[a, b, 0] : Space) z ≤ 0}

/-- **Goldberg's 8-VII-3**: the capped half-cube of the half-cube cluster, halved likewise -/
def goldberg8VII3 (a b : ℝ) : Set Space := capPrism1 ∩ {z | inner ℝ (!₂[a, b, 0] : Space) z ≤ 0}

/-- **every half of 8-VII-1 fills space** -/
theorem goldberg8VII1_fillsSpace {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) : FillsSpace (goldberg8VII1 a b) :=
  fillsSpace_half capPrism2_fillsSpace (by rw [capPrism2, capPrism2Pts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [capPrism2]; exact convex_convexHull ℝ _) p4sigZ (image_eq_of_invol p4sigZ_sigZ p4sigZ_cp2) p4sigZ_sigZ
    (p4_ne_zero_ab hn) 0 (p4sigZ_swap a b)

/-- **every half of 8-VII-2 fills space** -/
theorem goldberg8VII2_fillsSpace {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) : FillsSpace (goldberg8VII2 a b) :=
  fillsSpace_half capPrism4_fillsSpace (by rw [capPrism4, capPrism4Pts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [capPrism4]; exact convex_convexHull ℝ _) p4sigZ (image_eq_of_invol p4sigZ_sigZ p4sigZ_cp4) p4sigZ_sigZ
    (p4_ne_zero_ab hn) 0 (p4sigZ_swap a b)

/-- **every half of 8-VII-3 fills space** -/
theorem goldberg8VII3_fillsSpace {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) : FillsSpace (goldberg8VII3 a b) :=
  fillsSpace_half capPrism1_fillsSpace (by rw [capPrism1, capPrism1Pts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [capPrism1]; exact convex_convexHull ℝ _) p4sigZ (image_eq_of_invol p4sigZ_sigZ p4sigZ_cp1) p4sigZ_sigZ
    (p4_ne_zero_ab hn) 0 (p4sigZ_swap a b)

end GoldbergRevisited
