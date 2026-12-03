module

public import Mathlib
public import LoopEquality.Law20a
public import LoopEquality.Assembly18
public import LoopEquality.Reduced20

@[expose] public section

/-!
# Assembly at length 20: the full sum over `U20` equals the orbit-reduced sum

As `OrbitSum` and `Assembly18`, at length 20. `valS20` is the length-20 value of a four-point set (the sum over its
translates of `G20`), equal to the (6, 10) + (8, 8) + (10, 6) shape values for any ordering of its points (`valS20_eq`), so
unchanged under the column maps and translations by 3 (`valS20_opP`, `valS20_tr3`); each orbit member has its
representative's value (`valS20_member`, from the kernel-checked witnesses `orb20_members`). For every root letters
`a₁ a₂`, far letters `b₁ b₂` and site kind, the sum of the table values over the 536 classes of `U20` equals the sum over
the 96 orbit representatives of `orb20` of orbit size times the table value (`U20_sum_reduce`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

set_option maxHeartbeats 0
set_option maxRecDepth 100000

def Tof20 (x y : ZMod 3) : ℕ → List (List ℤ) :=
  if x = 1 ∧ y = 0 then T20_1_0 else if x = 1 ∧ y = 2 then T20_1_2 else if x = 2 ∧ y = 0 then T20_2_0 else T20_2_1

theorem tabOK20_of (x y : ZMod 3) (hx : x ≠ 0) (hy : y ≠ x) : TabOK (sg x y) 0 [2, 4, 6, 8] (Tof20 x y) := by
  rcases (pats x y hx hy) with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact tabOK20_1_0
  · exact tabOK20_1_2
  · exact tabOK20_2_0
  · exact tabOK20_2_1

theorem afc20_of (x y : ZMod 3) (hx : x ≠ 0) (hy : y ≠ x) : AfC20 (sg x y) := by
  rcases (pats x y hx hy) with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_1_0 hn hD hV hA
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_1_2 hn hD hV hA
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_2_0 hn hD hV hA
  · intro n hn p₁ p₂ p₃ p₄ hD hV N hA; exact Af20_complete_2_1 hn hD hV hA

/-- The length-20 value of a four-point set. -/
noncomputable def valS20 (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (v : Atom) (S : Finset (ℤ × ℤ)) : ℤ :=
  ∑ f ∈ T20 v S, G20 σ k c (posA (sc f) v) S

lemma valS20_eq (σ : ℤ → ZMod 3) (k : ℤ) (hc : GoodCentre σ k (0, 0)) (v : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}
    (hD : Dist4 p₁ p₂ p₃ p₄) (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS20 σ k (0, 0) v {p₁, p₂, p₃, p₄} =
      shapeValRS σ k (0, 0) v 6 10 p₁ p₂ p₃ p₄ + shapeValRS σ k (0, 0) v 8 8 p₁ p₂ p₃ p₄ +
        shapeValRS σ k (0, 0) v 10 6 p₁ p₂ p₃ p₄ :=
  shape_sum20 hc v hD hV

/-- **Invariance under a column symmetry** that keeps the position classes. -/
theorem valS20_colSym {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (h : ColSym σ k f) (hf : Function.Injective f)
    (hcl : ∀ p, ClassK σ k p → ClassK σ k (f p)) (hc : GoodCentre σ k (0, 0)) {v : Atom}
    (hv : (v.2.1.1 - v.2.1.2) % 3 = 0) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS20 σ k (0, 0) v (({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)).image f) = valS20 σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  have hV' : ∀ p ∈ ({f p₁, f p₂, f p₃, f p₄} : Finset (ℤ × ℤ)), ClassK σ k p := by
    intro p hp; simp only [Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl <;> exact hcl _ (hV _ (by simp))
  rw [image_four, valS20_eq σ k hc v (dist4_map hf hD) hV', valS20_eq σ k hc v hD hV,
    shapeValRS_sym h hv, shapeValRS_sym h hv, shapeValRS_sym h hv]

/-- **Invariance under translation by multiples of 3.** -/
theorem valS20_tr3 {σ : ℤ → ZMod 3} {k : ℤ} (hc : GoodCentre σ k (0, 0)) (v : Atom) (i j : ℤ)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄) (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS20 σ k (0, 0) v (({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)).image (tr3 i j)) = valS20 σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  have hcl : ∀ p, ClassK σ k p → ClassK σ k (tr3 i j p) := by
    rintro ⟨x, y⟩ ⟨h1, h2⟩
    simp only [ClassK, tr3, Prod.mk_add_mk] at h1 h2 ⊢; push_cast
    simp only [show (3 : ZMod 3) = 0 from by decide, zero_mul, add_zero]; exact ⟨h1, h2⟩
  have hV' : ∀ p ∈ ({tr3 i j p₁, tr3 i j p₂, tr3 i j p₃, tr3 i j p₄} : Finset (ℤ × ℤ)), ClassK σ k p := by
    intro p hp; simp only [Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl <;> exact hcl _ (hV _ (by simp))
  rw [image_four, valS20_eq σ k hc v (dist4_map (tr3_injective i j) hD) hV', valS20_eq σ k hc v hD hV,
    shapeValRS_tr3, shapeValRS_tr3, shapeValRS_tr3]

/-- One step: a column symmetry applied to a four-point set keeps its value. -/
lemma valS20_step {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (h : ColSym σ k f) (hf : Function.Injective f)
    (hcl : ∀ p, ClassK σ k p → ClassK σ k (f p)) (hc : GoodCentre σ k (0, 0)) {v : Atom}
    (hv : (v.2.1.1 - v.2.1.2) % 3 = 0) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS20 σ k (0, 0) v {f p₁, f p₂, f p₃, f p₄} = valS20 σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  rw [← image_four]; exact valS20_colSym h hf hcl hc hv hD hV

/-- **The six column maps keep the value of a four-point set.** -/
theorem valS20_opP (σ : ℤ → ZMod 3) (k : ℤ) (hc : GoodCentre σ k (0, 0)) {v : Atom} (hv : (v.2.1.1 - v.2.1.2) % 3 = 0)
    (g : Fin 6) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS20 σ k (0, 0) v {opP g p₁, opP g p₂, opP g p₃, opP g p₄} = valS20 σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  have R := fun {q₁ q₂ q₃ q₄ : ℤ × ℤ} (hD : Dist4 q₁ q₂ q₃ q₄) (hV : ∀ p ∈ ({q₁, q₂, q₃, q₄} : Finset (ℤ × ℤ)), ClassK σ k p) =>
    valS20_step (colSym_rot σ k) rotP_injective (classK_rot σ k) hc hv hD hV
  have M := fun {q₁ q₂ q₃ q₄ : ℤ × ℤ} (hD : Dist4 q₁ q₂ q₃ q₄) (hV : ∀ p ∈ ({q₁, q₂, q₃, q₄} : Finset (ℤ × ℤ)), ClassK σ k p) =>
    valS20_step (colSym_mir σ k) mirP_injective (classK_mir σ k) hc hv hD hV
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
theorem valS20_member (σ : ℤ → ZMod 3) (k : ℤ) (hc : GoodCentre σ k (0, 0)) {v : Atom} (hv : (v.2.1.1 - v.2.1.2) % 3 = 0)
    (g : Fin 6) (i j : ℤ) {q r : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)} (hD : Dist4 r.1 r.2.1 r.2.2.1 r.2.2.2)
    (hV : ∀ p ∈ toSet r, ClassK σ k p) (h : toSet q = (toSet r).image (fun p => tr3 i j (opP g p))) :
    valS20 σ k (0, 0) v (toSet q) = valS20 σ k (0, 0) v (toSet r) := by
  rw [h]; unfold toSet at hV ⊢
  rw [show ((fun p => tr3 i j (opP g p)) : ℤ × ℤ → ℤ × ℤ) = tr3 i j ∘ opP g from rfl, ← Finset.image_image, image_four,
    valS20_tr3 hc v i j (dist4_map (opP_injective g) hD) (four_class (classK_opP σ k g) hV), valS20_opP σ k hc hv g hD hV]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem orb20_rep_mem : orb20.all (fun x => U20.contains x.1) = true := by decide +kernel

/-- **Assembly.** The sum over `U20` equals the orbit-reduced sum. -/
theorem U20_sum_reduce (a₁ a₂ b₁ b₂ : ZMod 3) (ha : a₁ ≠ 0) (ha₂ : a₂ ≠ a₁) (hb : b₁ ≠ 0) (hb₂ : b₂ ≠ b₁) (j : ℤ) (u : Fin 2) :
    (U20.map (fun q => combZ20 (rowW20 (Tof20 a₁ a₂) (mirA (repA a₁ a₂ j u)) q) (rowA20 (Tof20 b₁ b₂) q))).sum =
      (orb20.map (fun x => (x.2.length : ℤ) * combZ20 (rowW20 (Tof20 a₁ a₂) (mirA (repA a₁ a₂ j u)) x.1) (rowA20 (Tof20 b₁ b₂) x.1))).sum := by
  set v := repA a₁ a₂ j u
  set σ := sab a₁ a₂ b₁ b₂
  have hc := goodCentre_sab a₁ a₂ b₁ b₂
  have hv : (v.2.1.1 - v.2.1.2) % 3 = 0 := repA_res a₁ a₂ j u
  have facts : ∀ q ∈ U20, Dist4 q.1 q.2.1 q.2.2.1 q.2.2.2 ∧ ∀ p ∈ toSet q, ClassK σ 0 p := by
    intro q hq; obtain ⟨hD, g1, g2, g3, g4, -⟩ := u20_props hq
    refine ⟨hD, fun p hp => ?_⟩
    simp only [toSet, Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl <;> exact classK_good ‹_›
  have key : ∀ q ∈ U20, combZ20 (rowW20 (Tof20 a₁ a₂) (mirA v) q) (rowA20 (Tof20 b₁ b₂) q) = valS20 σ 0 (0, 0) v (toSet q) := by
    intro q hq; obtain ⟨hD, g1, g2, g3, g4, -⟩ := u20_props hq
    rw [← shapeVal20_eq (tabOK20_of _ _ ha ha₂) (tabOK20_of _ _ hb hb₂) v hD g1 g2 g3 g4]
    exact (valS20_eq σ 0 hc v hD (facts q hq).2).symm
  have hperm := List.isPerm_iff.mp orb20_perm
  have sum_fm : ∀ (l : List (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × List (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × Fin 6 × ℤ × ℤ)))
      (f : (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × List (((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × Fin 6 × ℤ × ℤ)) → List ℤ),
      (l.flatMap f).sum = (l.map fun a => (f a).sum).sum := by
    intro l f; induction l with
    | nil => rfl
    | cons a l ih => simp [List.flatMap_cons, List.sum_append, ih]
  rw [List.map_congr_left key, ← (hperm.map _).sum_eq, List.map_flatMap, sum_fm]
  refine congrArg List.sum (List.map_congr_left fun x hx => ?_)
  have hx1 : x.1 ∈ U20 := by
    have := List.all_eq_true.mp orb20_rep_mem x hx; simpa using this
  have hmem := List.all_eq_true.mp (List.all_eq_true.mp orb20_members x hx)
  rw [List.map_map]
  have hc' : ∀ y ∈ x.2, ((fun q => valS20 σ 0 (0, 0) v (toSet q)) ∘ (fun y : ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × Fin 6 × ℤ × ℤ => y.1)) y =
      valS20 σ 0 (0, 0) v (toSet x.1) := by
    intro y hy
    exact valS20_member σ 0 hc hv y.2.1 y.2.2.1 y.2.2.2 (facts x.1 hx1).1 (facts x.1 hx1).2 (of_decide_eq_true (hmem y hy))
  rw [List.map_congr_left hc', List.map_const', List.sum_replicate, nsmul_eq_mul, key x.1 hx1]

end LoopEqualityProof
