/-
# Theorem 6, the columns "spikes" and "pits", for the dodecahedron build

Heptahedra counts paper, Theorem 6. 1 January 2027. With Claude (Anthropic). As `SurfaceSpikes`.
-/
import HeptaCounts.SurfaceSpikes
import HeptaCounts.SurfaceDod
open Finset HeptaAngles
open scoped Real

namespace HeptaCells

theorem ln_dod : ∀ T ∈ dodBody, ∀ q ∈ patsL, (around dodBody T q).length = rays 5 6 q := by decide +kernel
theorem sgn_dod {n : ℕ} {T : Tet} (hT : T ∈ dodBody) {p : P3} (hp : isC n p) :
    (0 < deficit dodBody n (L T (toR p)) ↔ sgD (pat p) = 1) ∧ (deficit dodBody n (L T (toR p)) < 0 ↔ sgD (pat p) = -1) := by
  have hv := fun T hT => iso_val (T := T) (p := (15, 20)) (r := (75, 0)) (s := (-25, 50)) (t := 18) (by simp [ev]; linarith [phi_lo]) (by simp [ev]; linarith [phi_hi])
    (dot_dod T hT) (by norm_num) (by norm_num) (by
      have h2 := Real.goldenRatio_sq; have u := phi_hi
      rw [show 2 * ((18 : ℤ) : ℝ) * π / 60 = π - 2 * π / 5 by push_cast; ring, Real.cos_pi_sub, cos72]
      simp only [ev]; push_cast
      rw [div_eq_iff (fun h0 => by linarith)]; nlinarith)
  refine sign_cand build_dodecahedron nd_dod (fun T hT => (hv T hT).1) (fun T hT => (hv T hT).2.1) (fun T hT => (hv T hT).2.2)
    ![(15, 20), (75, 0), (75, 0)] (fun T hT i => by rw [dot_dod T hT]; fin_cases i <;> simp) (by decide +kernel) _ ln_dod sgD _ (mem_dL _ _ _ _ _) ?_ hT hp
  rw [show dL (rays 5 6) sgD oI bI (hI 18) = [((120, -120, -60), 1), ((120, -120, -120), 1), ((120, -240, 0), 1), ((120, 0, -300), 1), ((120, -360, 0), 1),
    ((-72, 0, 0), -1), ((-84, 120, 60), -1), ((-12, 0, 0), -1), ((-24, 0, 60), -1), ((-24, 120, 0), 1)] by decide +kernel]
  obtain ⟨b1, b2, b3⟩ := bd_dod
  have hpi := Real.pi_pos
  intro x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
  have b4 := Real.arccos_nonneg (ev (-25, 50) / ev (75, 0))
  rcases hx with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [val3] <;> linarith

theorem wc_dod (z : ℤ) (c : Fin 5) : Wc dodBody (fun T q => Cnr dodBody T q ∧ sgD q = z) c =
    (if c = 3 ∨ c = 4 then 0 else if 1 = z then (![7200, 10800, 3840] : Fin 3 → ℕ) (if c = 0 then 0 else if c = 1 then 1 else 2) else 0) +
    (if c = 3 ∧ -1 = z then 21600 else 0) + (if c = 4 then (if 1 = z then 7200 else 0) + (if -1 = z then 14400 else 0) else 0) := by
  rw [Wc_eq, show Wq dodBody (fun T q => Cnr dodBody T q ∧ sgD q = z) = fun q => if sgD q = z then Wq dodBody (Cnr dodBody) q else 0
    from funext (Wq_sg dodBody sgD z)]
  by_cases h1 : 1 = z
  · subst h1
    fin_cases c <;> simp [cls, wd0, wd1, wd2, wd3, wd4, wd5, wd6, wd13, wd15, sgD, clq]
  · by_cases h2 : -1 = z
    · subst h2
      fin_cases c <;> simp [cls, wd7, wd8, wd9, wd10, wd11, wd12, wd14, sgD, clq]
    · fin_cases c <;> simp [cls, h1, h2, sgD, clq]
/-- **Theorem 6, spikes, dodecahedron build**, every n ≥ 0 -/
theorem spikes_dodecahedron (n : ℕ) : {X | IsCorner (filled dodecahedron.body n) X ∧ 0 < deficit dodecahedron.body n X}.ncard = 60 * n ^ 2 + 150 * n + 92 := by
  have h := sign_count build_dodecahedron nd_dod ar_dod sgD 1 n (fun d => 0 < d) (fun T hT p hp => (sgn_dod hT hp).1)
    ![60, 90, 32, 0, 60] (fun c => by exact (wc_dod _ c).trans (by revert c; decide +kernel))
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled dodecahedron.body n) X ∧ 0 < deficit dodecahedron.body n X}.ncard = 2 * (60 * n ^ 2 + 150 * n + 92) := by refine h.trans ?_; ring
  omega
/-- **Theorem 6, pits, dodecahedron build**, every n ≥ 0 -/
theorem pits_dodecahedron (n : ℕ) : {X | IsCorner (filled dodecahedron.body n) X ∧ deficit dodecahedron.body n X < 0}.ncard = 30 * (n + 1) * (3 * n + 4) := by
  have h := sign_count build_dodecahedron nd_dod ar_dod sgD (-1) n (fun d => d < 0) (fun T hT p hp => (sgn_dod hT hp).2)
    ![0, 0, 0, 180, 120] (fun c => by exact (wc_dod _ c).trans (by revert c; decide +kernel))
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled dodecahedron.body n) X ∧ deficit dodecahedron.body n X < 0}.ncard = 2 * (30 * (n + 1) * (3 * n + 4)) := by refine h.trans ?_; ring
  omega
/-- no corner of the dodecahedron build has deficit 0 -/
theorem no_flat_dodecahedron (n : ℕ) {X : R3} (h : IsCorner (filled dodecahedron.body n) X) : deficit dodecahedron.body n X ≠ 0 :=
  no_flat build_dodecahedron sgD (by decide +kernel) (fun T _ q hq h0 => absurd h0 (by revert q; decide +kernel))
    (fun _ hT _ hp => sgn_dod hT hp) h

end HeptaCells

#print axioms HeptaCells.spikes_dodecahedron
#print axioms HeptaCells.pits_dodecahedron
#print axioms HeptaCells.no_flat_dodecahedron
