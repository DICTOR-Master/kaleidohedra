theorem xPts_finite (a b L d : ℝ) : (xPts a b L d).Finite := by unfold xPts; exact Set.toFinite _

/-- **the tiling by Goldberg's 12-X**, for every inner point and every `0 ≤ d ≤ L`: six copies and the lattice -/
theorem cellX_isTiling @HYP@ :
    IsTiling (cellX a b L d) (fun p : Fin 6 × (Fin 3 → ℤ) =>
      (xFam L p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (xB L) p.2))) := by
  have hdet : rdet (xB L 0) (xB L 1) (xB L 2) = 36 * L := by simp [xB, rdet]; ring
  have hpos : 0 < 36 * L := by linarith
  refine tiling_of_cells (b := xB L) (by rw [hdet]; exact hpos.ne') ((xPts_finite a b L d).isCompact_convexHull (𝕜 := ℝ))
    (convex_convexHull ℝ _) (xFam L) ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
@GLUE@
  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := cellX_volume @HARGS@
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 36 * L = 6 * L + (6 * L + (6 * L + (6 * L + (6 * L + (6 * L + 0))))) by ring]
    exact hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv hv0)))))

/-- **Goldberg's 12-X fills space, for every inner point `P = a E₂ + b E₃` of the triangle and every `0 ≤ d ≤ L`** -/
theorem area3_12X_family (ha : 0 < a) (hb : 0 < b) (hab : a + b < 1) (hd : 0 ≤ d) (hdL : d ≤ L) (hL : 0 < L) :
    FillsSpace (cellX a b L d) := ⟨_, _, cellX_isTiling ha hb (by linarith) hd (by linarith) hL⟩

/-- **Goldberg's 12-X-0 (`d = L`) fills space, for every inner point of the triangle** -/
theorem area3_12X0_family (ha : 0 < a) (hb : 0 < b) (hab : a + b < 1) (hL : 0 < L) :
    FillsSpace (cellX a b L L) := area3_12X_family ha hb hab hL.le le_rfl hL

#print axioms area3_12X_family
#print axioms area3_12X0_family

end XFam

end GoldbergRevisited
