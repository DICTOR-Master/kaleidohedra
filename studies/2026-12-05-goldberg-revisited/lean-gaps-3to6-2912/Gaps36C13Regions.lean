import Gaps36C13R1
import Gaps36C13R2
import Gaps36C13R3
import Gaps36C13R4
import Gaps36C13R5
/-!
# Lean gaps Parts III-VI (29 Dec 2026): the 13-I family, the five regions for EVERY member

Goldberg's family of 13-I (Part V, Section 4.11): the Dirichlet region `cell13 a h` of `(a, 1/2 - a, 0)` under the
4₂ screw group with layer height `h`, for every `0 < a < 1/2` and `h > 0`. With `t = |1/2 - 2a|` and `D = h²`:

| region | theorem | corners, faces, edges | faces by sides | corners by degree |
|---|---|---|---|---|
| `D < t` | `c13_region1` (13-I) | 21, 13, 32 | 1 hexagon, 10 pentagons, 2 quadrilaterals | 1 of degree 4, 20 of degree 3 |
| `D = t` | `c13_region2` (13-I-0) | 19, 13, 30 | 8 pentagons, 5 quadrilaterals | 3 of degree 4, 16 of degree 3 |
| `t < D < 1/4 + t²` | `c13_region3` (8060-(24)) | 24, 14, 36 | 8 hexagons, 6 quadrilaterals | 24 of degree 3 |
| `D = 1/4 + t²` | `c13_region4` ((12)0-68) | 14, 12, 24 | 12 quadrilaterals | 6 of degree 4, 8 of degree 3 |
| `D > 1/4 + t²` | `c13_region5` (4080-2(16)) | 18, 12, 28 | 4 hexagons, 8 quadrilaterals | 2 of degree 4, 16 of degree 3 |

For `0 < a ≤ 1/4` the face set itself is given: the region is the hull of explicit corners, rational functions of `a`
and `D` (`c13_region1_hull` to `c13_region5_hull`); for `a ≥ 1/4` it is the mirror image `x ↔ y` of the member
`1/2 - a` (`cell13_swap`). Every face is the bisector plane of a listed orbit point (`C13Rk.rkf`, indices `nidx`).

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

theorem c13_mirror {a h : ℝ} {nv nf ne : ℕ} {fs vs : List (ℕ × ℕ)}
    (hF : Octahedra.FaceData (cell13 (1 / 2 - a) h) nv nf ne fs vs) : Octahedra.FaceData (cell13 a h) nv nf ne fs vs := by
  have := faceData_swap hF
  rwa [← cell13_swap, sub_sub_cancel] at this

theorem c13_abs_low {a : ℝ} (ha : a ≤ 1 / 4) : |1 / 2 - 2 * a| = 1 / 2 - 2 * a := abs_of_nonneg (by linarith)
theorem c13_abs_high {a : ℝ} (ha : 1 / 4 < a) : |1 / 2 - 2 * a| = 1 / 2 - 2 * (1 / 2 - a) := by
  rw [abs_of_neg (by linarith)]; ring
theorem c13_sq_mirror (a : ℝ) : (1 / 2 - 2 * (1 / 2 - a)) ^ 2 = (1 / 2 - 2 * a) ^ 2 := by ring

/-- `D < t`: the row of 13-I, every member -/
theorem c13_region1 {a h : ℝ} (ha0 : 0 < a) (ha1 : a < 1 / 2) (hh : 0 < h) (hr : h ^ 2 < |1 / 2 - 2 * a|) :
    Octahedra.FaceData (cell13 a h) 21 13 32 [(6, 1), (5, 10), (4, 2), (3, 0)] [(4, 1), (3, 20)] := by
  have hD0 : 0 < h ^ 2 := by positivity
  rcases le_or_gt a (1 / 4) with ha | ha
  · rw [c13_abs_low ha] at hr
    have ha4 : a < 1 / 4 := by linarith
    exact (C13R1.r1_main ha0 ha4.le hh rfl (C13R1.r1pos ha0 ha4 hD0 hr)).2
  · rw [c13_abs_high ha] at hr
    have ha4 : 1 / 2 - a < 1 / 4 := by linarith
    exact c13_mirror (C13R1.r1_main (by linarith) ha4.le hh rfl (C13R1.r1pos (by linarith) ha4 hD0 hr)).2

/-- `D = t`: the row of 13-I-0, every member -/
theorem c13_region2 {a h : ℝ} (ha0 : 0 < a) (ha1 : a < 1 / 2) (hh : 0 < h) (hr : h ^ 2 = |1 / 2 - 2 * a|) :
    Octahedra.FaceData (cell13 a h) 19 13 30 [(5, 8), (4, 5), (3, 0)] [(4, 3), (3, 16)] := by
  have hD0 : 0 < h ^ 2 := by positivity
  rcases le_or_gt a (1 / 4) with ha | ha
  · rw [c13_abs_low ha] at hr
    have ha4 : a < 1 / 4 := by linarith
    exact (C13R2.r2_main ha0 ha4.le hh rfl hr (C13R2.r2pos ha0 ha4)).2
  · rw [c13_abs_high ha] at hr
    have ha4 : 1 / 2 - a < 1 / 4 := by linarith
    exact c13_mirror (C13R2.r2_main (by linarith) ha4.le hh rfl hr (C13R2.r2pos (by linarith) ha4)).2

/-- `t < D < 1/4 + t²`: the row 8060-(24) of 14-VIII, every member -/
theorem c13_region3 {a h : ℝ} (ha0 : 0 < a) (ha1 : a < 1 / 2) (hh : 0 < h) (hr1 : |1 / 2 - 2 * a| < h ^ 2)
    (hr2 : h ^ 2 < 1 / 4 + (1 / 2 - 2 * a) ^ 2) :
    Octahedra.FaceData (cell13 a h) 24 14 36 [(6, 8), (5, 0), (4, 6), (3, 0)] [(3, 24)] := by
  rcases le_or_gt a (1 / 4) with ha | ha
  · rw [c13_abs_low ha] at hr1
    exact (C13R3.r3_main ha0 ha hh rfl (C13R3.r3pos ha0 ha hr1 hr2)).2
  · rw [c13_abs_high ha] at hr1
    rw [← c13_sq_mirror a] at hr2
    exact c13_mirror (C13R3.r3_main (by linarith) (by linarith) hh rfl (C13R3.r3pos (by linarith) (by linarith) hr1 hr2)).2

/-- `D = 1/4 + t²`: twelve quadrilaterals, (12)0-68, every member -/
theorem c13_region4 {a h : ℝ} (ha0 : 0 < a) (ha1 : a < 1 / 2) (hh : 0 < h) (hr : h ^ 2 = 1 / 4 + (1 / 2 - 2 * a) ^ 2) :
    Octahedra.FaceData (cell13 a h) 14 12 24 [(4, 12), (3, 0)] [(4, 6), (3, 8)] := by
  rcases le_or_gt a (1 / 4) with ha | ha
  · exact (C13R4.r4_main ha0 ha hh rfl hr (C13R4.r4pos ha0 ha)).2
  · rw [← c13_sq_mirror a] at hr
    exact c13_mirror (C13R4.r4_main (by linarith) (by linarith) hh rfl hr (C13R4.r4pos (by linarith) (by linarith))).2

/-- `D > 1/4 + t²`: the row 4080-2(16), every member -/
theorem c13_region5 {a h : ℝ} (ha0 : 0 < a) (ha1 : a < 1 / 2) (hh : 0 < h) (hr : 1 / 4 + (1 / 2 - 2 * a) ^ 2 < h ^ 2) :
    Octahedra.FaceData (cell13 a h) 18 12 28 [(6, 4), (5, 0), (4, 8), (3, 0)] [(4, 2), (3, 16)] := by
  rcases le_or_gt a (1 / 4) with ha | ha
  · exact (C13R5.r5_main ha0 ha hh rfl (C13R5.r5pos ha0 ha hr)).2
  · rw [← c13_sq_mirror a] at hr
    exact c13_mirror (C13R5.r5_main (by linarith) (by linarith) hh rfl (C13R5.r5pos (by linarith) (by linarith) hr)).2

/-! ### the face sets, `0 < a ≤ 1/4`: the region is the hull of explicit corners -/

theorem c13_region1_hull {a h : ℝ} (ha0 : 0 < a) (ha4 : a < 1 / 4) (hh : 0 < h) (hr : h ^ 2 < 1 / 2 - 2 * a) :
    cell13 a h = convexHull ℝ (Set.range (C13R1.r1V a (h ^ 2) h)) :=
  (C13R1.r1_main ha0 ha4.le hh rfl (C13R1.r1pos ha0 ha4 (by positivity) hr)).1

theorem c13_region2_hull {a h : ℝ} (ha0 : 0 < a) (ha4 : a < 1 / 4) (hh : 0 < h) (hr : h ^ 2 = 1 / 2 - 2 * a) :
    cell13 a h = convexHull ℝ (Set.range (C13R2.r2V a h)) :=
  (C13R2.r2_main ha0 ha4.le hh rfl hr (C13R2.r2pos ha0 ha4)).1

theorem c13_region3_hull {a h : ℝ} (ha0 : 0 < a) (ha4 : a ≤ 1 / 4) (hh : 0 < h) (hr1 : 1 / 2 - 2 * a < h ^ 2)
    (hr2 : h ^ 2 < 1 / 4 + (1 / 2 - 2 * a) ^ 2) :
    cell13 a h = convexHull ℝ (Set.range (C13R3.r3V a (h ^ 2) h)) :=
  (C13R3.r3_main ha0 ha4 hh rfl (C13R3.r3pos ha0 ha4 hr1 hr2)).1

theorem c13_region4_hull {a h : ℝ} (ha0 : 0 < a) (ha4 : a ≤ 1 / 4) (hh : 0 < h) (hr : h ^ 2 = 1 / 4 + (1 / 2 - 2 * a) ^ 2) :
    cell13 a h = convexHull ℝ (Set.range (C13R4.r4V a h)) :=
  (C13R4.r4_main ha0 ha4 hh rfl hr (C13R4.r4pos ha0 ha4)).1

theorem c13_region5_hull {a h : ℝ} (ha0 : 0 < a) (ha4 : a ≤ 1 / 4) (hh : 0 < h) (hr : 1 / 4 + (1 / 2 - 2 * a) ^ 2 < h ^ 2) :
    cell13 a h = convexHull ℝ (Set.range (C13R5.r5V a (h ^ 2) h)) :=
  (C13R5.r5_main ha0 ha4 hh rfl (C13R5.r5pos ha0 ha4 hr)).1

end GoldbergRevisited
