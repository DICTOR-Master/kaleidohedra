import Gaps36PentPrism
/-!
# Lean gaps Parts III-VI (29 Dec 2026): Table 2 rows 7-III, 7-IV, 7-V, every convex member (Part III)

The entry defines 7-III, 7-IV, 7-V by their ten corners (`t3Pts`, `t4Pts`, `t5Pts`). Each list is the pentagon lifted to
heights `0` and `h`, so `pentPrism_faces` applies: seven faces, 15 edges, 250-(10), for every member whose pentagon is
strictly convex in the listed order. `t3_member`, `t4_member`, `t5_member`: the hypothesis holds at one member each
(it is not empty). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

theorem t3Pts_eq (e h : ℝ) : Heptahedra.t3Pts e h = Heptahedra.liftP 0 '' {((0 : ℝ), (0 : ℝ)), (e/2 - 1, -Heptahedra.sq3*e/2),
    (-1/2, -Heptahedra.sq3/2), (1/2, -Heptahedra.sq3/2), (e/2 + 1/2, Heptahedra.sq3*e/2 - Heptahedra.sq3/2)} ∪
    Heptahedra.liftP h '' {((0 : ℝ), (0 : ℝ)), (e/2 - 1, -Heptahedra.sq3*e/2),
    (-1/2, -Heptahedra.sq3/2), (1/2, -Heptahedra.sq3/2), (e/2 + 1/2, Heptahedra.sq3*e/2 - Heptahedra.sq3/2)} := by
  simp only [Heptahedra.t3Pts, Heptahedra.liftP, image_insert_eq, image_singleton, insert_union, singleton_union]

theorem t4Pts_eq (b1 b2 h : ℝ) : Heptahedra.t4Pts b1 b2 h = Heptahedra.liftP 0 '' {((0 : ℝ), (0 : ℝ)), (b1, b2), (1, 0),
    (b2 + 1, 1 - b1), (-b2, b1)} ∪ Heptahedra.liftP h '' {((0 : ℝ), (0 : ℝ)), (b1, b2), (1, 0), (b2 + 1, 1 - b1), (-b2, b1)} := by
  simp only [Heptahedra.t4Pts, Heptahedra.liftP, image_insert_eq, image_singleton, insert_union, singleton_union]

theorem t5Pts_eq (c1 c2 h : ℝ) : Heptahedra.t5Pts c1 c2 h = Heptahedra.liftP 0 '' {((0 : ℝ), (0 : ℝ)), (1/2, -Heptahedra.sq3/2),
    (c1, c2), (3*c1/2 - Heptahedra.sq3*c2/2 - 1, Heptahedra.sq3*c1/2 + 3*c2/2), (1, 0)} ∪
    Heptahedra.liftP h '' {((0 : ℝ), (0 : ℝ)), (1/2, -Heptahedra.sq3/2),
    (c1, c2), (3*c1/2 - Heptahedra.sq3*c2/2 - 1, Heptahedra.sq3*c1/2 + 3*c2/2), (1, 0)} := by
  simp only [Heptahedra.t5Pts, Heptahedra.liftP, image_insert_eq, image_singleton, insert_union, singleton_union]

/-- Table 2, row 7-III, every convex member -/
theorem goldberg7III_faces (e h : ℝ) (hh : 0 < h)
    (hc : Heptahedra.ConvexPos5 (0, 0) (e/2 - 1, -Heptahedra.sq3*e/2) (-1/2, -Heptahedra.sq3/2) (1/2, -Heptahedra.sq3/2)
      (e/2 + 1/2, Heptahedra.sq3*e/2 - Heptahedra.sq3/2)) :
    Octahedra.FaceData (Heptahedra.goldberg7III e h) 10 7 15 [(5, 2), (4, 5), (3, 0)] [(3, 10)] := by
  rw [Heptahedra.goldberg7III, Heptahedra.t3, t3Pts_eq]; exact pentPrism_faces _ _ _ _ _ h hh hc

/-- Table 2, row 7-IV, every convex member -/
theorem goldberg7IV_faces (b1 b2 h : ℝ) (hh : 0 < h)
    (hc : Heptahedra.ConvexPos5 (0, 0) (b1, b2) (1, 0) (b2 + 1, 1 - b1) (-b2, b1)) :
    Octahedra.FaceData (Heptahedra.goldberg7IV b1 b2 h) 10 7 15 [(5, 2), (4, 5), (3, 0)] [(3, 10)] := by
  rw [Heptahedra.goldberg7IV, Heptahedra.t4, t4Pts_eq]; exact pentPrism_faces _ _ _ _ _ h hh hc

/-- Table 2, row 7-V, every convex member -/
theorem goldberg7V_faces (c1 c2 h : ℝ) (hh : 0 < h)
    (hc : Heptahedra.ConvexPos5 (0, 0) (1/2, -Heptahedra.sq3/2) (c1, c2)
      (3*c1/2 - Heptahedra.sq3*c2/2 - 1, Heptahedra.sq3*c1/2 + 3*c2/2) (1, 0)) :
    Octahedra.FaceData (Heptahedra.goldberg7V c1 c2 h) 10 7 15 [(5, 2), (4, 5), (3, 0)] [(3, 10)] := by
  rw [Heptahedra.goldberg7V, Heptahedra.t5, t5Pts_eq]; exact pentPrism_faces _ _ _ _ _ h hh hc

theorem sq3_facts : Heptahedra.sq3 * Heptahedra.sq3 = 3 ∧ 0 < Heptahedra.sq3 := by
  unfold Heptahedra.sq3
  exact ⟨Real.mul_self_sqrt (by norm_num), Real.sqrt_pos.mpr (by norm_num)⟩

/-- the hypothesis of `goldberg7IV_faces` holds at `(b1, b2) = (6/13, -4/13)` -/
theorem t4_member : Heptahedra.ConvexPos5 (0, 0) ((6/13 : ℝ), (-4/13 : ℝ)) (1, 0) ((-4/13 : ℝ) + 1, 1 - (6/13 : ℝ)) (-(-4/13 : ℝ), (6/13 : ℝ)) := by
  simp only [Heptahedra.ConvexPos5, Heptahedra.cr2, Prod.fst_sub, Prod.snd_sub]
  norm_num

/-- the hypothesis of `goldberg7III_faces` holds at `e = 1/2` -/
theorem t3_member : Heptahedra.ConvexPos5 (0, 0) ((1/2 : ℝ)/2 - 1, -Heptahedra.sq3*(1/2)/2) (-1/2, -Heptahedra.sq3/2) (1/2, -Heptahedra.sq3/2)
    ((1/2 : ℝ)/2 + 1/2, Heptahedra.sq3*(1/2)/2 - Heptahedra.sq3/2) := by
  obtain ⟨h3, hp⟩ := sq3_facts
  simp only [Heptahedra.ConvexPos5, Heptahedra.cr2, Prod.fst_sub, Prod.snd_sub]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> nlinarith

/-- the hypothesis of `goldberg7V_faces` holds at `(c1, c2) = (5/4, -3√3/4)` -/
theorem t5_member : Heptahedra.ConvexPos5 (0, 0) (1/2, -Heptahedra.sq3/2) ((5/4 : ℝ), -(3*Heptahedra.sq3/4))
    (3*(5/4 : ℝ)/2 - Heptahedra.sq3*(-(3*Heptahedra.sq3/4))/2 - 1, Heptahedra.sq3*(5/4 : ℝ)/2 + 3*(-(3*Heptahedra.sq3/4))/2) (1, 0) := by
  obtain ⟨h3, hp⟩ := sq3_facts
  simp only [Heptahedra.ConvexPos5, Heptahedra.cr2, Prod.fst_sub, Prod.snd_sub]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> nlinarith

end GoldbergRevisited
