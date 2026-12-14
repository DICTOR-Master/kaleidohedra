import DictoHeptahedra.Lattice
namespace DictoHeptahedra.Shadow
open Real Lift Props Tied Walls
/-- **the cones over the twenty faces cover space** -/
theorem cones_cover_neg (x : Fin 3 → ℝ) : ∃ f ∈ faces, ∃ u : Fin 3 → ℝ, (∀ i, 0 ≤ u i) ∧ x = placeR f u := by
  obtain ⟨f, hf, hmax⟩ := faces.toFinset.exists_max_image (fun g => faceSum g ⬝ᵥ x) ⟨_, List.mem_toFinset.2 (List.mem_cons_self ..)⟩
  rw [List.mem_toFinset] at hf
  set h := 2 + 3 * φ
  have hD := face_det f hf
  set D := det3 (sc (cr f 0)) (sc (cr f 1)) (sc (cr f 2))
  have hD' : D ≠ 0 := hD
  set w : Fin 3 → ℝ := ![D⁻¹ * det3 x (sc (cr f 1)) (sc (cr f 2)), D⁻¹ * det3 (sc (cr f 0)) x (sc (cr f 2)),
    D⁻¹ * det3 (sc (cr f 0)) (sc (cr f 1)) x]
  have hx : x = ∑ i, w i • sc (cr f i) := by
    have e := cramer3 (sc (cr f 0)) (sc (cr f 1)) (sc (cr f 2)) x
    have h1 : x = D⁻¹ • (D • x) := by rw [smul_smul, inv_mul_cancel₀ hD', one_smul]
    rw [h1, e, smul_add, smul_add, smul_smul, smul_smul, smul_smul, Fin.sum_univ_three]
    rfl
  have hw : ∀ i, 0 ≤ w i := by
    intro i
    obtain ⟨g, hg, hni, hj⟩ := face_nbr f hf i
    have hle : faceSum g ⬝ᵥ x ≤ faceSum f ⬝ᵥ x := hmax g (List.mem_toFinset.2 hg)
    have hfi : ∀ j, faceSum f ⬝ᵥ sc (cr f j) = h := fun j => ico_faces_on f hf _ (face_mem f hf j)
    have hgj : ∀ j, j ≠ i → faceSum g ⬝ᵥ sc (cr f j) = h := fun j hji => ico_faces_on g hg _ (hj j hji)
    have hgi : faceSum g ⬝ᵥ sc (cr f i) ≤ h := (face_strict g hg _ hni).le
    have key : (faceSum f - faceSum g) ⬝ᵥ x = w i * (h - faceSum g ⬝ᵥ sc (cr f i)) := by
      rw [hx, dotProduct_sum, Finset.sum_eq_single i]
      · rw [dotProduct_smul, sub_dotProduct, hfi, smul_eq_mul]
      · intro j _ hji; rw [dotProduct_smul, sub_dotProduct, hfi, hgj j hji, sub_self, smul_zero]
      · intro hh; exact absurd (Finset.mem_univ _) hh
    rw [sub_dotProduct] at key
    have : 0 ≤ w i * (h - faceSum g ⬝ᵥ sc (cr f i)) := by rw [← key]; linarith
    by_contra hneg
    push_neg at hneg
    nlinarith
  refine ⟨f, hf, fun i => (3 / 2 : ℝ) * w i, fun i => by linarith [hw i], ?_⟩
  rw [placeR_eq, hx, Finset.smul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [smul_smul]; congr 1; ring

end DictoHeptahedra.Shadow
