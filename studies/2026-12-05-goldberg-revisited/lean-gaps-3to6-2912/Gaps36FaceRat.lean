import GoldbergRevisited.P4FamCert
/-!
# Lean gaps Parts III-VI (29 Dec 2026): face data of a solid with rational corners, by one kernel check

`faceData_of_rat`: for rational corners `V`, rational face planes `N` and an incidence table `I`, the face data of the
convex hull (`Octahedra.FaceData`: numbers of corners, faces and edges, Euler's relation, Goldberg's face-vertex formula)
follow from decidable statements about rational numbers and the table, each closed by `decide +kernel`. It is
`faceData_of_slack` (Part IV) with the slack `d_j - n_j · V i` computed in `ℚ`.

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-- the convex hull of finitely many rational points -/
noncomputable def ratHull {n : ℕ} (V : Fin n → Q3) : Set Space := convexHull ℝ (Set.range fun i => toSp (V i))

theorem inner_toSp_toSp36 (n v : Q3) : inner ℝ (toSp n) (toSp v) = (dotQ n v : ℝ) := by
  rw [inner3]; simp only [toSp_apply, dotQ]; push_cast; ring

/-- **face data from a rational certificate**: every hypothesis is decidable -/
theorem faceData_of_rat {nv nf ne : ℕ} {fs vs : List (ℕ × ℕ)} (V : Fin nv → Q3) (N : Fin nf → Q3 × ℚ)
    (I : Fin nv → Fin nf → Bool) (W : Fin nf → Fin nv × Fin nv × Fin nv × Fin nf × Fin nf)
    (hS : ∀ i j, if I i j = true then (N j).2 - dotQ (N j).1 (V i) = 0 else 0 < (N j).2 - dotQ (N j).1 (V i))
    (hrow : ∀ i i', i ≠ i' → ∃ j, I i j ≠ I i' j)
    (hoff : ∀ j, ∃ i, I i j = false)
    (hW : ∀ j, I (W j).1 j = true ∧ I (W j).2.1 j = true ∧ I (W j).2.2.1 j = true ∧ I (W j).1 (W j).2.2.2.1 = true ∧
      I (W j).2.1 (W j).2.2.2.1 = true ∧ I (W j).2.2.1 (W j).2.2.2.1 = false ∧ I (W j).1 (W j).2.2.2.2 = true ∧
      I (W j).2.1 (W j).2.2.2.2 = false)
    (hcomb : (∀ i, 3 ≤ (Finset.univ.filter fun j => I i j = true).card) ∧
      (∀ j k, j ≠ k → ∃ i, I i j ≠ I i k) ∧
      (Finset.univ.filter fun p : Fin nf × Fin nf =>
        p.1 < p.2 ∧ 2 ≤ (Finset.univ.filter fun i => I i p.1 = true ∧ I i p.2 = true).card).card = ne ∧
      nv + nf = ne + 2 ∧
      (∀ q ∈ fs, (Finset.univ.filter fun j => (Finset.univ.filter fun i => I i j = true).card = q.1).card = q.2) ∧
      (∀ q ∈ vs, (Finset.univ.filter fun i => (Finset.univ.filter fun j => I i j = true).card = q.1).card = q.2) ∧
      (fs.map Prod.snd).sum = nf ∧ (vs.map Prod.snd).sum = nv) :
    Octahedra.FaceData (ratHull V) nv nf ne fs vs := by
  refine faceData_of_slack (fun i => toSp (V i)) (fun j => (toSp (N j).1, ((N j).2 : ℝ))) I
    (fun i j => (((N j).2 - dotQ (N j).1 (V i) : ℚ) : ℝ)) W rfl ?_ hrow hoff hW hcomb
  intro i j
  refine ⟨by simp only [inner_toSp_toSp36]; push_cast; ring, ?_⟩
  have h := hS i j
  by_cases hI : I i j = true
  · simp only [hI, ↓reduceIte] at h ⊢; exact_mod_cast h
  · simp only [hI] at h ⊢; exact_mod_cast h

/-- the face data of a rational hull hold for every invertible linear image (so in every frame) -/
theorem faceData_ratHull_image {nv nf ne : ℕ} {fs vs : List (ℕ × ℕ)} {V : Fin nv → Q3}
    (h : Octahedra.FaceData (ratHull V) nv nf ne fs vs) (A : Space ≃L[ℝ] Space) :
    Octahedra.FaceData (A '' ratHull V) nv nf ne fs vs := faceData_image h A

end GoldbergRevisited
