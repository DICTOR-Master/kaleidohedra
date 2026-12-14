import DictoHeptahedra.Cones
namespace DictoHeptahedra.Shadow
open Real Lift Props Tied Walls
/-- **two real points of the cones over any two faces coincide exactly when their lifts do** -/
theorem cone_incidence_neg {f g : List (Bool × Fin 6)} (hf : f ∈ faces) (hg : g ∈ faces) {u w : Fin 3 → ℝ} : placeR f u = placeR g w ↔ liftR f u = liftR g w := by
  constructor
  swap
  · intro h; rw [placeR_proj, placeR_proj, h]
  intro hx
  have hx' : ∑ i, u i • sc (cr f i) = ∑ j, w j • sc (cr g j) := by
    rw [placeR_eq, placeR_eq] at hx
    exact smul_right_injective _ (by norm_num) hx
  set h := 2 + 3 * φ
  have onf : ∀ i, faceSum f ⬝ᵥ sc (cr f i) = h := fun i => ico_faces_on f hf _ (face_mem f hf i)
  have ong : ∀ i, faceSum g ⬝ᵥ sc (cr g i) = h := fun i => ico_faces_on g hg _ (face_mem g hg i)
  have lef : ∀ j, faceSum f ⬝ᵥ sc (cr g j) ≤ h := fun j => by
    by_cases hm : cr g j ∈ f
    · exact (ico_faces_on f hf _ hm).le
    · exact (face_strict f hf _ hm).le
  have leg : ∀ i, faceSum g ⬝ᵥ sc (cr f i) ≤ h := fun i => by
    by_cases hm : cr f i ∈ g
    · exact (ico_faces_on g hg _ hm).le
    · exact (face_strict g hg _ hm).le
  have s1 := congrArg (fun x => faceSum f ⬝ᵥ x) hx'
  have s2 := congrArg (fun x => faceSum g ⬝ᵥ x) hx'
  simp only [Fin.sum_univ_three, dotProduct_add, dotProduct_smul, smul_eq_mul, onf, ong] at s1 s2
  have t : ∀ j, 0 ≤ w j * (h - faceSum f ⬝ᵥ sc (cr g j)) := fun j => mul_nonneg (hw j) (by linarith [lef j])
  have r : ∀ i, 0 ≤ u i * (h - faceSum g ⬝ᵥ sc (cr f i)) := fun i => mul_nonneg (hu i) (by linarith [leg i])
  have tot : (w 0 * (h - faceSum f ⬝ᵥ sc (cr g 0)) + w 1 * (h - faceSum f ⬝ᵥ sc (cr g 1)) +
      w 2 * (h - faceSum f ⬝ᵥ sc (cr g 2))) + (u 0 * (h - faceSum g ⬝ᵥ sc (cr f 0)) +
      u 1 * (h - faceSum g ⬝ᵥ sc (cr f 1)) + u 2 * (h - faceSum g ⬝ᵥ sc (cr f 2))) = 0 := by
    linear_combination s1 - s2
  have tz : ∀ j, w j * (h - faceSum f ⬝ᵥ sc (cr g j)) = 0 := by
    intro j; fin_cases j <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] <;>
      linarith [t 0, t 1, t 2, r 0, r 1, r 2]
  have hmem : ∀ j, w j ≠ 0 → ∃ i, cr f i = cr g j := by
    intro j hj
    have hm : cr g j ∈ f := by
      by_contra hm
      have := face_strict f hf _ hm
      have := tz j
      rcases mul_eq_zero.mp this with h0 | h0
      · exact hj h0
      · linarith
    exact face_idx f hf _ hm
  have hdist : ∀ i j : Fin 3, cr f i = cr f j → i = j := face_dist f hf
  set w' : Fin 3 → ℝ := fun i => ∑ j, if cr g j = cr f i then w j else 0
  have hsc := regroup f g w sc hdist hmem
  rw [← hx', ← sub_eq_zero, ← Finset.sum_sub_distrib] at hsc
  simp only [← sub_smul, Fin.sum_univ_three] at hsc
  obtain ⟨e0, e1, e2⟩ := indep3 (face_det f hf) hsc
  have huw : u = w' := by
    funext i; fin_cases i <;> simp only [w', Fin.sum_univ_three, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] <;>
      linarith [e0, e1, e2]
  rw [liftR_eq, liftR_eq, regroup f g w Er hdist hmem, huw]

end DictoHeptahedra.Shadow
