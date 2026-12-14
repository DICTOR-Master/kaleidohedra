import DictoHeptahedra.Seams

/-!
# Tied networks: distortion and lift (DICTO, 14 Dec 2026)

**Distortion.** A parent whose every wall continues the lattice has, up to a linear map, whole-number corners with every face
(with the centre) a lattice basis: a smooth Fano polytope (toric geometry; classified in 3D by Batyrev and by Watanabe–Watanabe:
18, at most 8 corners, the 8-corner ones hexagonal bipyramids, the 7-corner ones pentagonal bipyramids). Here: the pentagonal
bipyramid, whose regular form breaks 10 of its 15 walls, ties all 15 once distorted to the corners below.

**Lift.** The icosahedron's 12 corners are `±v k` (`k < 6`); the six `v k` are independent over the whole numbers (`ico_indep`), so
`n ↦ ∑ n k • v k` is a one-to-one image of the 6D cubic lattice: each face is `±v a, ±v b, ±v c` with distinct `a, b, c`
(`faces`, `faces_distinct`, the 30 edge facts), so every sector's lattice is the image of a coordinate 3-lattice of one 6D
lattice. (A rank-6 group is not a lattice in 3D, so in 3D the sectors cannot share one lattice: the seams.) Cut-and-project
picture of icosahedral quasicrystals: Kramer–Neri 1984, Duneau–Katz 1985, Elser 1985.

With Claude (Anthropic).
-/

namespace DictoHeptahedra.Lift

open Real DictoHeptahedra.Seams

/-! ## The distorted pentagonal bipyramid: all 15 walls continue -/

def E : Fin 5 → Fin 3 → ℝ := ![![1, 0, 0], ![1, 1, 0], ![0, 1, 0], ![-1, 0, 0], ![0, -1, 0]]
def N : Fin 3 → ℝ := ![0, 0, 1]
def S : Fin 3 → ℝ := ![0, 0, -1]

/-- The five equator walls: across `E k, E (k+1)` from the north face to the south face. -/
theorem equator_same (k : Fin 5) : SameLattice (E k) (E (k + 1)) N S :=
  ⟨0, 0, by ext a; fin_cases a <;> simp [S, N]⟩

/-- The ten meridian walls: across `N, E k` (and `S, E k`) from face `E (k-1)` to face `E (k+1)`. -/
theorem meridian_same_N (k : Fin 5) : SameLattice N (E k) (E (k - 1)) (E (k + 1)) := by
  fin_cases k
  · exact ⟨0, 1, by ext a; fin_cases a <;> simp [E, N] <;> norm_num⟩
  · exact ⟨0, 1, by ext a; fin_cases a <;> simp [E, N] <;> norm_num⟩
  · exact ⟨0, 1, by ext a; fin_cases a <;> simp [E, N] <;> norm_num⟩
  · exact ⟨0, 0, by ext a; fin_cases a <;> simp [E, N] <;> norm_num⟩
  · exact ⟨0, 0, by ext a; fin_cases a <;> simp [E, N] <;> norm_num⟩

theorem meridian_same_S (k : Fin 5) : SameLattice S (E k) (E (k - 1)) (E (k + 1)) := by
  fin_cases k
  · exact ⟨0, 1, by ext a; fin_cases a <;> simp [E, S] <;> norm_num⟩
  · exact ⟨0, 1, by ext a; fin_cases a <;> simp [E, S] <;> norm_num⟩
  · exact ⟨0, 1, by ext a; fin_cases a <;> simp [E, S] <;> norm_num⟩
  · exact ⟨0, 0, by ext a; fin_cases a <;> simp [E, S] <;> norm_num⟩
  · exact ⟨0, 0, by ext a; fin_cases a <;> simp [E, S] <;> norm_num⟩

/-- Every face, with the centre, is a lattice basis (determinant `±1`): the ten faces `N/S, E k, E (k+1)`. -/
theorem faces_unimodular (k : Fin 5) :
    Matrix.det (Matrix.of ![E k, E (k + 1), N]) = 1 ∧ Matrix.det (Matrix.of ![E k, E (k + 1), S]) = -1 := by
  fin_cases k <;> simp [E, N, S, Matrix.det_fin_three] <;> norm_num

/-! ## The icosahedron lifted to the 6D cubic lattice -/

noncomputable def φ : ℝ := (1 + √5) / 2

noncomputable def v : Fin 6 → Fin 3 → ℝ :=
  ![![0, 1, φ], ![0, -1, φ], ![1, φ, 0], ![-1, φ, 0], ![φ, 0, 1], ![φ, 0, -1]]

/-- The six lifts are independent over the whole numbers. -/
theorem ico_indep (n : Fin 6 → ℤ) (h : ∑ k, (n k : ℝ) • v k = 0) : n = 0 := by
  have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
  simp [Fin.sum_univ_six, v, φ] at h0 h1 h2
  obtain ⟨a1, b1⟩ := int_sqrt5 (a := 2 * (n 2 - n 3) + (n 4 + n 5)) (b := n 4 + n 5) (by push_cast; linarith)
  obtain ⟨a2, b2⟩ := int_sqrt5 (a := 2 * (n 0 - n 1) + (n 2 + n 3)) (b := n 2 + n 3) (by push_cast; linarith)
  obtain ⟨a3, b3⟩ := int_sqrt5 (a := (n 0 + n 1) + 2 * (n 4 - n 5)) (b := n 0 + n 1) (by push_cast; linarith)
  funext k; fin_cases k <;> simp <;> omega

/-- The twenty faces, as signed indices: each face is `±v a, ±v b, ±v c`. -/
def faces : List (List (Bool × Fin 6)) :=
  [[(true, 0), (true, 1), (true, 4)], [(true, 0), (true, 1), (false, 5)], [(true, 0), (true, 2), (true, 3)],
   [(true, 0), (true, 2), (true, 4)], [(true, 0), (true, 3), (false, 5)], [(false, 0), (false, 1), (false, 4)],
   [(false, 0), (false, 1), (true, 5)], [(false, 0), (false, 2), (false, 3)], [(false, 0), (false, 2), (false, 4)],
   [(false, 0), (false, 3), (true, 5)], [(true, 1), (false, 2), (false, 3)], [(true, 1), (false, 2), (false, 5)],
   [(true, 1), (false, 3), (true, 4)], [(false, 1), (true, 2), (true, 3)], [(false, 1), (true, 2), (true, 5)],
   [(false, 1), (true, 3), (false, 4)], [(true, 2), (true, 4), (true, 5)], [(false, 2), (false, 4), (false, 5)],
   [(true, 3), (false, 4), (false, 5)], [(false, 3), (true, 4), (true, 5)]]

theorem faces_card : faces.length = 20 := rfl

/-- No face holds both `v k` and `-v k`: its three corners lift to three different 6D axes. -/
theorem faces_distinct : ∀ f ∈ faces, (f.map Prod.snd).Nodup := by decide

/-- Squared distance. -/
noncomputable def d2 (x y : Fin 3 → ℝ) : ℝ := (x 0 - y 0) ^ 2 + (x 1 - y 1) ^ 2 + (x 2 - y 2) ^ 2

lemma hs : √5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)

/-! The 30 edges of the faces above have length 2 (squared 4). -/
theorem ico_edge_0p_1p : d2 (v 0) (v 1) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0p_4p : d2 (v 0) (v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1p_4p : d2 (v 1) (v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0p_5m : d2 (v 0) (-v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1p_5m : d2 (v 1) (-v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0p_2p : d2 (v 0) (v 2) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0p_3p : d2 (v 0) (v 3) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_2p_3p : d2 (v 2) (v 3) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_2p_4p : d2 (v 2) (v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_3p_5m : d2 (v 3) (-v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0m_1m : d2 (-v 0) (-v 1) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0m_4m : d2 (-v 0) (-v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1m_4m : d2 (-v 1) (-v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0m_5p : d2 (-v 0) (v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1m_5p : d2 (-v 1) (v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0m_2m : d2 (-v 0) (-v 2) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_0m_3m : d2 (-v 0) (-v 3) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_2m_3m : d2 (-v 2) (-v 3) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_2m_4m : d2 (-v 2) (-v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_3m_5p : d2 (-v 3) (v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1p_2m : d2 (v 1) (-v 2) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1p_3m : d2 (v 1) (-v 3) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_2m_5m : d2 (-v 2) (-v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_3m_4p : d2 (-v 3) (v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1m_2p : d2 (-v 1) (v 2) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_1m_3p : d2 (-v 1) (v 3) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_2p_5p : d2 (v 2) (v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_3p_4m : d2 (v 3) (-v 4) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_4p_5p : d2 (v 4) (v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])
theorem ico_edge_4m_5m : d2 (-v 4) (-v 5) = 4 := by
  simp only [d2, v, φ]; simp; (try ring_nf); (try nlinarith [hs])

end DictoHeptahedra.Lift
