module

public import Mathlib
public import LoopEquality.Orbits18
public import LoopEquality.Law18c

@[expose] public section

/-!
# Assembly at length 18: the full sum over `U18` equals the orbit-reduced sum (length 20, milestone 3c)

For every root letters `a₁ a₂`, far letters `b₁ b₂` and site kind, the sum of the table values over the 131 classes of `U18`
equals the sum over the 27 orbit representatives of `orb18` of orbit size times the table value (`U18_sum_reduce`). With
`Reduced18` this re-derives the registered length-18 sums from the reduced data (`S18_reduced`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

lemma opP_injective (g : Fin 6) : Function.Injective (opP g) := by
  fin_cases g
  · exact fun _ _ h => h
  · exact rotP_injective
  · exact rotP_injective.comp rotP_injective
  · exact mirP_injective
  · exact mirP_injective.comp rotP_injective
  · exact mirP_injective.comp (rotP_injective.comp rotP_injective)

lemma classK_opP (σ : ℤ → ZMod 3) (k : ℤ) (g : Fin 6) (p : ℤ × ℤ) (h : ClassK σ k p) : ClassK σ k (opP g p) := by
  fin_cases g
  · exact h
  · exact classK_rot σ k p h
  · exact classK_rot σ k _ (classK_rot σ k p h)
  · exact classK_mir σ k p h
  · exact classK_mir σ k _ (classK_rot σ k p h)
  · exact classK_mir σ k _ (classK_rot σ k _ (classK_rot σ k p h))

lemma four_class {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (hcl : ∀ p, ClassK σ k p → ClassK σ k (f p))
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    ∀ p ∈ ({f p₁, f p₂, f p₃, f p₄} : Finset (ℤ × ℤ)), ClassK σ k p := by
  intro p hp; simp only [Finset.mem_insert, Finset.mem_singleton] at hp
  rcases hp with rfl | rfl | rfl | rfl <;> exact hcl _ (hV _ (by simp))

/-- One step: a column symmetry applied to a four-point set keeps its value. -/
lemma valS_step {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (h : ColSym σ k f) (hf : Function.Injective f)
    (hcl : ∀ p, ClassK σ k p → ClassK σ k (f p)) (hc : GoodCentre σ k (0, 0)) {v : Atom}
    (hv : (v.2.1.1 - v.2.1.2) % 3 = 0) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS σ k (0, 0) v {f p₁, f p₂, f p₃, f p₄} = valS σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  rw [← image_four]; exact valS_colSym h hf hcl hc hv hD hV

/-- **The six column maps keep the value of a four-point set.** -/
theorem valS_opP (σ : ℤ → ZMod 3) (k : ℤ) (hc : GoodCentre σ k (0, 0)) {v : Atom} (hv : (v.2.1.1 - v.2.1.2) % 3 = 0)
    (g : Fin 6) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS σ k (0, 0) v {opP g p₁, opP g p₂, opP g p₃, opP g p₄} = valS σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  have R := fun {q₁ q₂ q₃ q₄ : ℤ × ℤ} (hD : Dist4 q₁ q₂ q₃ q₄) (hV : ∀ p ∈ ({q₁, q₂, q₃, q₄} : Finset (ℤ × ℤ)), ClassK σ k p) =>
    valS_step (colSym_rot σ k) rotP_injective (classK_rot σ k) hc hv hD hV
  have M := fun {q₁ q₂ q₃ q₄ : ℤ × ℤ} (hD : Dist4 q₁ q₂ q₃ q₄) (hV : ∀ p ∈ ({q₁, q₂, q₃, q₄} : Finset (ℤ × ℤ)), ClassK σ k p) =>
    valS_step (colSym_mir σ k) mirP_injective (classK_mir σ k) hc hv hD hV
  have DR := dist4_map rotP_injective hD
  have VR := four_class (classK_rot σ k) hV
  fin_cases g
  · rfl
  · exact R hD hV
  · simp only [opP]
    rw [R (dist4_map rotP_injective hD) (four_class (classK_rot σ k) hV), R hD hV]
  · exact M hD hV
  · simp only [opP]
    rw [M DR VR, R hD hV]
  · simp only [opP]
    rw [M (dist4_map rotP_injective DR) (four_class (classK_rot σ k) VR), R DR VR, R hD hV]

/-- **Members of an orbit have the value of the representative.** -/
theorem valS_member (σ : ℤ → ZMod 3) (k : ℤ) (hc : GoodCentre σ k (0, 0)) {v : Atom} (hv : (v.2.1.1 - v.2.1.2) % 3 = 0)
    (g : Fin 6) (i j : ℤ) {q r : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)} (hD : Dist4 r.1 r.2.1 r.2.2.1 r.2.2.2)
    (hV : ∀ p ∈ toSet r, ClassK σ k p) (h : toSet q = (toSet r).image (fun p => tr3 i j (opP g p))) :
    valS σ k (0, 0) v (toSet q) = valS σ k (0, 0) v (toSet r) := by
  rw [h]; unfold toSet at hV ⊢
  rw [show ((fun p => tr3 i j (opP g p)) : ℤ × ℤ → ℤ × ℤ) = tr3 i j ∘ opP g from rfl, ← Finset.image_image, image_four,
    valS_tr3 hc v i j (dist4_map (opP_injective g) hD) (four_class (classK_opP σ k g) hV), valS_opP σ k hc hv g hD hV]

lemma classK_good {a₁ a₂ b₁ b₂ : ZMod 3} {p : ℤ × ℤ} (h : GoodPt p) : ClassK (sab a₁ a₂ b₁ b₂) 0 p := by
  obtain ⟨⟨h1, h2⟩, -⟩ := h; simp [ClassK, sab, h1, h2]

lemma goodCentre_sab (a₁ a₂ b₁ b₂ : ZMod 3) : GoodCentre (sab a₁ a₂ b₁ b₂) 0 (0, 0) := by simp [GoodCentre, sab]

lemma repA_res (a₁ a₂ : ZMod 3) (j : ℤ) (u : Fin 2) : ((repA a₁ a₂ j u).2.1.1 - (repA a₁ a₂ j u).2.1.2) % 3 = 0 := by
  unfold repA; split_ifs <;> simp

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem orb18_rep_mem : orb18.all (fun x => U18.contains x.1) = true := by decide +kernel

/-- **Assembly.** The sum over `U18` equals the orbit-reduced sum. -/
theorem U18_sum_reduce (a₁ a₂ b₁ b₂ : ZMod 3) (ha : a₁ ≠ 0) (ha₂ : a₂ ≠ a₁) (hb : b₁ ≠ 0) (hb₂ : b₂ ≠ b₁) (j : ℤ) (u : Fin 2) :
    (U18.map (fun q => combZ (rowW (Tof a₁ a₂) (mirA (repA a₁ a₂ j u)) q) (rowA (Tof b₁ b₂) q))).sum =
      (orb18.map (fun x => (x.2.length : ℤ) * combZ (rowW (Tof a₁ a₂) (mirA (repA a₁ a₂ j u)) x.1) (rowA (Tof b₁ b₂) x.1))).sum := by
  set v := repA a₁ a₂ j u
  set σ := sab a₁ a₂ b₁ b₂
  have hc := goodCentre_sab a₁ a₂ b₁ b₂
  have hv : (v.2.1.1 - v.2.1.2) % 3 = 0 := repA_res a₁ a₂ j u
  have facts : ∀ q ∈ U18, Dist4 q.1 q.2.1 q.2.2.1 q.2.2.2 ∧ ∀ p ∈ toSet q, ClassK σ 0 p := by
    intro q hq; obtain ⟨hD, g1, g2, g3, g4, -⟩ := u18_props hq
    refine ⟨hD, fun p hp => ?_⟩
    simp only [toSet, Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl <;> exact classK_good ‹_›
  have key : ∀ q ∈ U18, combZ (rowW (Tof a₁ a₂) (mirA v) q) (rowA (Tof b₁ b₂) q) = valS σ 0 (0, 0) v (toSet q) := by
    intro q hq; obtain ⟨hD, g1, g2, g3, g4, -⟩ := u18_props hq
    rw [← shapeVal18_eq (tabOK_of _ _ ha ha₂) (tabOK_of _ _ hb hb₂) v hD g1 g2 g3 g4]
    exact (valS_eq σ 0 hc v hD (facts q hq).2).symm
  have hperm := List.isPerm_iff.mp orb18_perm
  have sum_fm : ∀ (l : List (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × List (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × Fin 6 × ℤ × ℤ)))
      (f : (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × List (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × Fin 6 × ℤ × ℤ)) → List ℤ),
      (l.flatMap f).sum = (l.map fun a => (f a).sum).sum := by
    intro l f; induction l with
    | nil => rfl
    | cons a l ih => simp [List.flatMap_cons, List.sum_append, ih]
  rw [List.map_congr_left key, ← (hperm.map _).sum_eq, List.map_flatMap, sum_fm]
  refine congrArg List.sum (List.map_congr_left fun x hx => ?_)
  have hx1 : x.1 ∈ U18 := by
    have := List.all_eq_true.mp orb18_rep_mem x hx; simpa using this
  have hmem := List.all_eq_true.mp (List.all_eq_true.mp orb18_members x hx)
  rw [List.map_map]
  have hc' : ∀ y ∈ x.2, ((fun q => valS σ 0 (0, 0) v (toSet q)) ∘ (fun y : ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × Fin 6 × ℤ × ℤ => y.1)) y =
      valS σ 0 (0, 0) v (toSet x.1) := by
    intro y hy
    exact valS_member σ 0 hc hv y.2.1 y.2.2.1 y.2.2.2 (facts x.1 hx1).1 (facts x.1 hx1).2 (of_decide_eq_true (hmem y hy))
  rw [List.map_congr_left hc', List.map_const', List.sum_replicate, nsmul_eq_mul, key x.1 hx1]

/-- **The registered length-18 sums, from the reduced data.** -/
theorem S18_reduced (a₁ a₂ b₁ b₂ : ZMod 3) (ha : a₁ ≠ 0) (ha₂ : a₂ ≠ a₁) (hb : b₁ ≠ 0) (hb₂ : b₂ ≠ b₁) (j : ℤ) (u : Fin 2)
    (hred : (orb18.map (fun x => (x.2.length : ℤ) * combZ (rowW (Tof a₁ a₂) (mirA (repA a₁ a₂ j u)) x.1)
      (rowA (Tof b₁ b₂) x.1))).sum = coefK j u * dHex a₁ b₁) :
    (U18.map (fun q => combZ (rowW (Tof a₁ a₂) (mirA (repA a₁ a₂ j u)) q) (rowA (Tof b₁ b₂) q))).sum = coefK j u * dHex a₁ b₁ := by
  rw [U18_sum_reduce a₁ a₂ b₁ b₂ ha ha₂ hb hb₂ j u, hred]

end LoopEqualityProof
