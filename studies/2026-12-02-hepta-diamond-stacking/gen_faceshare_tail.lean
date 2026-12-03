/-! ## Proposition 3 in the reference windows -/

/-- **h plane: the triangles meet whole** (below: the HI piece's triangle; above: the turned piece's triangle). -/
theorem h_triangles_whole :
    Poly (faceH 0 (15, 15, 15)) = Poly (faceH 0 ((15, 15, 15) + (10, -10, -10))) ∧
    Poly (faceH 0 (1, -7, -7)) = Poly (faceH 0 ((1, -7, -7) + (-10, 10, 10))) :=
  ⟨Set.Subset.antisymm (subCheck_sound _ _ _ cert_h_tri_lo_sub) (subCheck_sound _ _ _ cert_h_tri_lo_sup),
    Set.Subset.antisymm (subCheck_sound _ _ _ cert_h_tri_up_sub) (subCheck_sound _ _ _ cert_h_tri_up_sup)⟩

/-- **c plane: a triangle lies inside the pentagon across the plane** (from below and from above). -/
theorem c_triangle_in_pentagon :
    Poly (faceH (-24) (15, 27, 27)) ⊆ Poly (faceH (-24) ((15, 27, 27) + (0, -12, -12))) ∧
    Poly (faceH (-24) (9, 9, 9)) ⊆ Poly (faceH (-24) ((9, 9, 9) + (0, 12, 12))) :=
  ⟨subCheck_sound _ _ _ cert_c_tri_lo_sub, subCheck_sound _ _ _ cert_c_tri_up_sub⟩

end DictoStacking
