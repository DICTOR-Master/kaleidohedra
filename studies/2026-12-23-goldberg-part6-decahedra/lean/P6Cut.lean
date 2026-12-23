module

public import GoldbergRevisited.HexaFill
public import GoldbergRevisited.TruncPrism

@[expose] public section

/-!
# Part VI: a parent cut by a plane is the hull of the corners of the cut

`hull_cut`: if `cp` is a checked `PCert` of a parent and `c` a checked `PCert` of the piece (its corners, the cutting plane among
its faces), every corner of the piece satisfies the parent's face planes and the cutting plane, and every face plane of the piece is
a positive multiple of a face plane of the parent or of the cutting plane (all checked by `cutOK`, a decidable test), then the hull
of the piece's corners is the parent cut by the plane. With `PCert.S_eq` (#134 v3, HexaFill), which says that the hull of the
corners is the solid of the face planes.
-/

namespace GoldbergRevisited

open Set DictoNesting

theorem toSp_mk3 (a b c : ℚ) : toSp ![a, b, c] = !₂[(a : ℝ), (b : ℝ), (c : ℝ)] := by
  unfold toSp; congr 1; funext i; fin_cases i <;> simp

/-- the ratio used by `posMul` -/
def ratioQ (a a' : Q3) : ℚ := if a' 0 ≠ 0 then a 0 / a' 0 else if a' 1 ≠ 0 then a 1 / a' 1 else a 2 / a' 2

/-- `(a, b)` is a positive multiple of `(a', b')` -/
def posMul (a : Q3) (b : ℚ) (a' : Q3) (b' : ℚ) : Bool :=
  decide (0 < ratioQ a a') && eqQ a (ratioQ a a' • a') && decide (b = ratioQ a a' * b')

theorem posMul_spec {a a' : Q3} {b b' : ℚ} (h : posMul a b a' b' = true) :
    ∃ k : ℚ, 0 < k ∧ a = k • a' ∧ b = k * b' := by
  unfold posMul at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨_, h.1.1, eq_of_eqQ h.1.2, h.2⟩

theorem inner_toSp_toSp (n v : Q3) : inner ℝ (toSp n) (toSp v) = (dotQ n v : ℝ) := by
  rw [inner3]; simp only [toSp_apply, dotQ]; push_cast; ring

theorem dot3_sh (c : PCert) (j : Fin c.nF) (z : Space) :
    dot3 (c.a j) (c.sh z) = inner ℝ (toSp (c.A j)) z - (dotQ (c.A j) c.o : ℝ) := by
  rw [inner3]
  simp only [PCert.a, PCert.sh, dot3, rv, toSp_apply, dotQ, Pi.sub_apply]
  push_cast
  ring

theorem inner_smul_toSp (k : ℚ) (n : Q3) (z : Space) :
    inner ℝ (toSp (k • n)) z = (k : ℝ) * inner ℝ (toSp n) z := by
  rw [inner3, inner3]; simp only [toSp_apply, Pi.smul_apply, smul_eq_mul]; push_cast; ring

/-- the decidable test of `hull_cut` -/
def cutOK (cp c : PCert) (n : Q3) (d : ℚ) : Bool :=
  c.rc.all (fun z => cp.inP z && decide (dotQ n z ≤ d)) &&
  (List.range c.nF).all (fun j =>
    posMul (c.A j) (c.B j + dotQ (c.A j) c.o) n d ||
    (List.range cp.nF).any (fun i => posMul (c.A j) (c.B j + dotQ (c.A j) c.o) (cp.A i) (cp.B i + dotQ (cp.A i) cp.o)))

theorem hull_cut {cp c : PCert} (hcp : cp.check = true) (hc : c.check = true) {n : Q3} {d : ℚ}
    (h : cutOK cp c n d = true) :
    hullL c.rc = hullL cp.rc ∩ {z | inner ℝ (toSp n) z ≤ (d : ℝ)} := by
  unfold cutOK at h
  rw [Bool.and_eq_true, List.all_eq_true, List.all_eq_true] at h
  obtain ⟨hin, hf⟩ := h
  apply Subset.antisymm
  · have hconv : Convex ℝ {z : Space | inner ℝ (toSp n) z ≤ (d : ℝ)} :=
      convex_halfSpace_le (innerₗ Space (toSp n)).isLinear _
    apply convexHull_min _ ((convex_convexHull ℝ _).inter hconv)
    rintro _ ⟨v, hv, rfl⟩
    have h1 := hin v hv
    rw [Bool.and_eq_true, decide_eq_true_eq] at h1
    refine ⟨?_, ?_⟩
    · show toSp v ∈ hullL cp.rc
      rw [← PCert.S_eq hcp]; exact PCert.mem_S_of_inP h1.1
    · show inner ℝ (toSp n) (toSp v) ≤ (d : ℝ)
      rw [inner_toSp_toSp]; exact_mod_cast h1.2
  · rintro z ⟨hzP, hzH⟩
    rw [← PCert.S_eq hcp, PCert.mem_S_iff] at hzP
    have hzH' : inner ℝ (toSp n) z ≤ (d : ℝ) := hzH
    rw [← PCert.S_eq hc, PCert.mem_S_iff]
    intro j
    have hj := hf j (List.mem_range.2 j.2)
    rw [Bool.or_eq_true, List.any_eq_true] at hj
    rw [dot3_sh]
    show _ ≤ (c.B j : ℝ)
    rcases hj with hj | ⟨i, hi, hj⟩
    · obtain ⟨k, hk, hA, hB⟩ := posMul_spec hj
      have hk' : (0 : ℝ) < k := by exact_mod_cast hk
      have hB' : (c.B j : ℝ) + (dotQ (c.A j) c.o : ℝ) = (k : ℝ) * d := by exact_mod_cast hB
      rw [show toSp (c.A j) = toSp (k • n) by rw [hA], inner_smul_toSp]
      nlinarith [mul_le_mul_of_nonneg_left hzH' hk'.le]
    · obtain ⟨k, hk, hA, hB⟩ := posMul_spec hj
      have hi' : i < cp.nF := List.mem_range.1 hi
      have hp := hzP ⟨i, hi'⟩
      rw [dot3_sh] at hp
      change inner ℝ (toSp (cp.A i)) z - (dotQ (cp.A i) cp.o : ℝ) ≤ (cp.B i : ℝ) at hp
      have hk' : (0 : ℝ) < k := by exact_mod_cast hk
      have hB' : (c.B j : ℝ) + (dotQ (c.A j) c.o : ℝ) =
          (k : ℝ) * ((cp.B i : ℝ) + (dotQ (cp.A i) cp.o : ℝ)) := by exact_mod_cast hB
      rw [show toSp (c.A j) = toSp (k • cp.A i) by rw [hA], inner_smul_toSp]
      nlinarith [mul_le_mul_of_nonneg_left hp hk'.le]

end GoldbergRevisited
