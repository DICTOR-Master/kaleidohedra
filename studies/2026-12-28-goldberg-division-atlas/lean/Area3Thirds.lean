import Area3Sixths
/-!
# Area 3 (29 Dec 2026): the thirds about the axis (1, 1, 1) have a third of the volume

The wedge `p7cone a b c` (Part VII) with `a + b + c = 0` is the orbit cone of the three turns of the point `(0, b, b + c)`
(`p7cone_eq_orbitCone`), so `volume_orbitCone` gives the volume of every third of the truncated octahedron and of 16-I:
`area3_truncOct_third_volume`, `area3_cell16_third_volume`, and the instances `area3_10XIX_volume`, `area3_12IX_volume`.
With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set MeasureTheory

/-- the three turns of the point `(0, b, b + c)` about the axis `(1, 1, 1)` -/
noncomputable def a3u3 (b c : ℝ) : Fin 3 → Space := ![!₂[0, b, b + c], !₂[b + c, 0, b], !₂[b, b + c, 0]]

def a3pi3 : Fin 3 → Fin 3 → Fin 3 := ![![0, 1, 2], ![1, 2, 0], ![2, 0, 1]]

theorem a3u3_perm (b c : ℝ) (j k : Fin 3) : p7R j (a3u3 b c k) = a3u3 b c (a3pi3 j k) := by
  fin_cases j <;> fin_cases k <;> (ext i; fin_cases i <;> simp [a3u3, a3pi3, p7R0, p7R1, p7R2])

theorem a3u3_inj {b c : ℝ} (h : ¬ (b = 0 ∧ c = 0)) : Function.Injective (a3u3 b c) := by
  intro j k hjk
  have h0 := congrArg (fun z : Space => z 0) hjk
  have h1 := congrArg (fun z : Space => z 1) hjk
  have h2 := congrArg (fun z : Space => z 2) hjk
  fin_cases j <;> fin_cases k <;> first | rfl | (exfalso; simp [a3u3] at h0 h1 h2 <;> exact h ⟨by linarith, by linarith⟩)

/-- **the wedge of Part VII is an orbit cone** -/
theorem p7cone_eq_orbitCone {a b c : ℝ} (hs : a + b + c = 0) : p7cone a b c = orbitCone (a3u3 b c) := by
  ext z
  simp only [p7cone, orbitCone, mem_inter_iff, mem_ofPred_eq, inner3, Fin.forall_fin_succ, a3u3]
  simp
  have ha : a = -b - c := by linarith
  subst ha
  constructor
  · rintro ⟨h1, h2⟩; constructor <;> linarith
  · rintro ⟨h1, h2⟩; constructor <;> linarith

/-- **every third of the truncated octahedron about the axis `(1, 1, 1)` has a third of its volume** -/
theorem area3_truncOct_third_volume {a b c : ℝ} (hs : a + b + c = 0) (hn : ¬ (a = 0 ∧ b = 0)) :
    3 * volume (truncOct ∩ p7cone a b c) = volume truncOct := by
  have hbc : ¬ (b = 0 ∧ c = 0) := fun h => hn ⟨by linarith [h.1, h.2], h.1⟩
  have h := volume_orbitCone isCompact_truncOct7 (a3u3 b c) (a3u3_inj hbc) p7R p7R_inner p7R_truncOct_eq
    (fun j => by rw [a3u3_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, a3u3_perm b c j k⟩)
  rw [p7cone_eq_orbitCone hs, ← h]; norm_num

/-- **every third of 16-I about the axis `(1, 1, 1)` has a third of its volume** -/
theorem area3_cell16_third_volume {a b c : ℝ} (hs : a + b + c = 0) (hn : ¬ (a = 0 ∧ b = 0)) :
    3 * volume (cell16 ∩ p7cone a b c) = volume cell16 := by
  have hbc : ¬ (b = 0 ∧ c = 0) := fun h => hn ⟨by linarith [h.1, h.2], h.1⟩
  have h := volume_orbitCone isCompact_cell16 (a3u3 b c) (a3u3_inj hbc) p7R p7R_inner p7R_cell16_eq
    (fun j => by rw [a3u3_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, a3u3_perm b c j k⟩)
  rw [p7cone_eq_orbitCone hs, ← h]; norm_num

/-- **10-XIX has a third of the volume of the truncated octahedron** -/
theorem area3_10XIX_volume : 3 * volume (truncOct ∩ p7cone 0 1 (-1)) = volume truncOct :=
  area3_truncOct_third_volume (by ring) (fun h => one_ne_zero h.2)

/-- **12-IX has a third of the volume of 16-I**, for every `t` -/
theorem area3_12IX_volume (t : ℝ) : 3 * volume (cell16 ∩ p7cone (3 * t - 1) (-(3 * t) - 1) 2) = volume cell16 :=
  area3_cell16_third_volume (by ring) (fun h => by have := h.1; have := h.2; linarith)

#print axioms area3_truncOct_third_volume
#print axioms area3_cell16_third_volume
#print axioms area3_10XIX_volume
#print axioms area3_12IX_volume
end GoldbergRevisited
