module

public import GoldbergRevisited.PentaCover

@[expose] public section

/-!
# Charts along shared segments, for tilings that are not edge-to-edge

`strip_chart`: a point strictly inside a segment `a b` that lies in two convex sets `P` and `N` on opposite sides of
the line (a point `W` of `P` on the left, a point `Z` of `N` on the right) has a ball in `P ∪ N`.
`side_split`: a side with one break point `X` (a corner of the neighbours) has balls along its whole inside when it
has them along both parts and at `X`. Used for James's tiling (7-IX), where corners lie inside sides.
With Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set

/-- **the strip chart**: `P` left of the segment `a b`, `N` right of it, both containing it -/
theorem strip_chart {U P N : Set (ℝ × ℝ)} {a b W Z : ℝ × ℝ} (hPU : P ⊆ U) (cP : Convex ℝ P) (aP : a ∈ P) (bP : b ∈ P)
    (WP : W ∈ P) (hNU : N ⊆ U) (cN : Convex ℝ N) (aN : a ∈ N) (bN : b ∈ N) (ZN : Z ∈ N)
    (hW : 0 < cr2 (b - a) (W - a)) (hZ : cr2 (b - a) (Z - a) < 0) {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    BallIn U (a + t • (b - a)) := by
  set y := a + t • (b - a) with hy
  have e0 : cr2 (b - y) (W - y) = (1 - t) * cr2 (b - a) (W - a) := by
    simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
      smul_eq_mul]; ring
  have e1 : cr2 (W - y) (a - y) = t * cr2 (b - a) (W - a) := by
    simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
      smul_eq_mul]; ring
  have e2 : cr2 (a - y) (Z - y) = t * -cr2 (b - a) (Z - a) := by
    simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
      smul_eq_mul]; ring
  have e3 : cr2 (Z - y) (b - y) = (1 - t) * -cr2 (b - a) (Z - a) := by
    simp only [hy, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
      smul_eq_mul]; ring
  have c0 : 0 < cr2 (b - y) (W - y) := by rw [e0]; exact mul_pos (by linarith) hW
  have c1 : 0 < cr2 (W - y) (a - y) := by rw [e1]; exact mul_pos ht0 hW
  have c2 : 0 < cr2 (a - y) (Z - y) := by rw [e2]; exact mul_pos ht0 (by linarith)
  have c3 : 0 < cr2 (Z - y) (b - y) := by rw [e3]; exact mul_pos (by linarith) (by linarith)
  have yP : y ∈ P := seg_mem cP aP bP ht0.le ht1.le rfl
  have yN : y ∈ N := seg_mem cN aN bN ht0.le ht1.le rfl
  have toV : ∀ V : ℝ × ℝ, y + (1 : ℝ) • (V - y) = V := fun V => by rw [one_smul]; abel
  refine chart_cover (n := 3) ![b - y, W - y, a - y, Z - y] ?_ (fun d => dir4 c0 c1 c2 c3 d) ?_
  · intro j; fin_cases j
    exacts [c0, c1, c2, c3]
  · intro j; fin_cases j
    · exact ⟨P, hPU, cP, yP, ⟨1, one_pos, by simpa using (toV b).symm ▸ bP⟩, ⟨1, one_pos, by simpa using (toV W).symm ▸ WP⟩⟩
    · exact ⟨P, hPU, cP, yP, ⟨1, one_pos, by simpa using (toV W).symm ▸ WP⟩, ⟨1, one_pos, by simpa using (toV a).symm ▸ aP⟩⟩
    · exact ⟨N, hNU, cN, yN, ⟨1, one_pos, by simpa using (toV a).symm ▸ aN⟩, ⟨1, one_pos, by simpa using (toV Z).symm ▸ ZN⟩⟩
    · exact ⟨N, hNU, cN, yN, ⟨1, one_pos, by simpa using (toV Z).symm ▸ ZN⟩, ⟨1, one_pos, by simpa using (toV b).symm ▸ bN⟩⟩

/-- **a side with one break point**: balls along `V0 X`, at `X` and along `X V1` give balls along `V0 V1` -/
theorem side_split {U : Set (ℝ × ℝ)} {V0 V1 X : ℝ × ℝ} {τ : ℝ} (hτ0 : 0 < τ) (hτ1 : τ < 1)
    (hX : X = V0 + τ • (V1 - V0))
    (d1 : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V0 + t • (X - V0))) (cX : BallIn U X)
    (d2 : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (X + t • (V1 - X))) :
    ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V0 + t • (V1 - V0)) := by
  intro t ht0 ht1
  rcases lt_trichotomy t τ with h | h | h
  · refine (d1 (t / τ) (div_pos ht0 hτ0) ((div_lt_one hτ0).2 h)).of_eq ?_
    rw [hX]; ext <;> simp <;> field_simp <;> ring
  · subst h; exact cX.of_eq hX
  · have h1 : 0 < 1 - τ := by linarith
    refine (d2 ((t - τ) / (1 - τ)) (div_pos (by linarith) h1) ((div_lt_one h1).2 (by linarith))).of_eq ?_
    rw [hX]; ext <;> simp <;> field_simp <;> ring

end GoldbergRevisited
