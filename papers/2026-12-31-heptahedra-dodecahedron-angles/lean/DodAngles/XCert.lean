import DodAngles.AxisCones
import DodAngles.LevelCount

/-!
# Theorem 3, Half 2, the finite facts: the partner forms of the 48 middle cones

For a cone `T` (projected corners in `ℤ[φ]³`) and a vector `V` write, for an integer triple `t`,
`LF T V t = Σ_k t_k (T_k × V) · A ∈ ℤ[φ] = ℤ²`. The points of `T` at `t` and of a cone `W` at `u` point the same way
round the axis only if `Σ_l u_l LF T W_l t = 0`, two integer equations `a · u = b · u = 0`; so `u` is parallel to
`a × b`, and the quadratic form `qF T W t` is the sum of the three entries of `a × b`. Hence (`level_dvd`, module `XForms`): the level of
the primitive triple of `u` divides `qF T W t₀`, `t₀` the primitive triple of `t`.

Checked by the kernel, for the 48 cones `CT = fullG ++ halfG` of the covering list of Theorem 2:

* `cert_pair`: for two different cones `T, W`, `qF T W` is not zero in one of the three edge directions
  `(1,-1,0), (0,1,-1), (1,0,-1)` (with absolute value at most `AQ`), or the nine scalar products of the corners are
  `≤ 0` and the cones share no class (`opp_no`, module `XForms`); `opp_count`: this
  is needed for exactly 48 ordered pairs;
* `cert_axis`: `qF T (g₁, g₂, 0)` is not zero in one of the edge directions, `g` one of the 12 axis pairs;
* `cert_spec`: the special form `e · t` of each cone (`eVec`, Lemma 4) is not zero in one of the edge directions.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

open Cnt (edges toZ Quad)

/-- `Σ_k t_k (T_k × V) · A`, as a pair of integers. -/
def LF (T : Tet) (V : ZV) (t : ℤ × ℤ × ℤ) : ℤ × ℤ :=
  (t.1 * (sA T.1 V).1 + t.2.1 * (sA T.2.1 V).1 + t.2.2 * (sA T.2.2 V).1,
    t.1 * (sA T.1 V).2 + t.2.1 * (sA T.2.1 V).2 + t.2.2 * (sA T.2.2 V).2)

/-- The sum of the entries of `a × b`, `a_l + b_l φ = LF T W_l t`. -/
def qF (T W : Tet) (t : ℤ × ℤ × ℤ) : ℤ :=
  ((LF T W.2.1 t).1 * (LF T W.2.2 t).2 - (LF T W.2.2 t).1 * (LF T W.2.1 t).2) +
    ((LF T W.2.2 t).1 * (LF T W.1 t).2 - (LF T W.1 t).1 * (LF T W.2.2 t).2) +
    ((LF T W.1 t).1 * (LF T W.2.1 t).2 - (LF T W.2.1 t).1 * (LF T W.1 t).2)

/-- The bound of the values `|qF(e)|` used. -/
def AQ : ℕ := 200000

def okQ (T W : Tet) : Bool := edges.any (fun e => decide (qF T W e ≠ 0) && decide ((qF T W e).natAbs ≤ AQ))

/-- All scalar products of corners are `≤ 0`. -/
def opp (T W : Tet) : Bool :=
  [T.1, T.2.1, T.2.2].all (fun U => [W.1, W.2.1, W.2.2].all (fun V => zNP (zvDot U V)))

/-- The 48 cones of the covering list. -/
def CT : List Tet := fullG ++ halfG

/-- The square of the special form `e · t`. -/
def specQ (e t : ℤ × ℤ × ℤ) : ℤ := (t.1 * e.1 + t.2.1 * e.2.1 + t.2.2 * e.2.2) ^ 2

set_option maxHeartbeats 4000000 in
set_option maxRecDepth 100000 in
/-- The 48 cones of the covering list, as literals. -/
def CTL : List Tet :=
  [(((2, -4), (0, 0), 2, 6), ((5, -5), (15, 0), 0, 5), (0, -5), (-15, 15), 5, 10),
    (((2, -4), (0, 0), 2, 6), ((5, -5), (-15, 0), 0, 5), (0, -5), (15, -15), 5, 10),
    (((-1, 2), (6, 3), -1, -3), ((5, -5), (15, 0), 0, 5), (-15, 10), (0, 15), 5, -5),
    (((-1, 2), (6, 3), -1, -3), ((15, -5), (15, 0), -10, -5), (-10, 10), (0, 0), 0, -10),
    (((-2, -1), (3, 9), 3, 4), ((5, -5), (15, 0), 0, 5), (0, -5), (-15, 15), 5, 10),
    (((-2, -1), (3, 9), 3, 4), ((5, -5), (15, 0), 0, 5), (-15, 10), (0, 15), 5, -5),
    (((-2, -1), (3, 9), 3, 4), ((-15, 5), (15, 0), 10, 5), (0, -5), (-15, 15), 5, 10),
    (((-2, -1), (3, 9), 3, 4), ((-15, 10), (0, 15), 5, -5), (15, -10), (0, 15), -5, 5),
    (((4, 2), (0, 0), -6, -8), ((15, -5), (15, 0), -10, -5), (0, 5), (-15, 15), -5, -10),
    (((4, 2), (0, 0), -6, -8), ((15, -5), (15, 0), -10, -5), (-10, 10), (0, 0), 0, -10),
    (((4, 2), (0, 0), -6, -8), ((15, -5), (-15, 0), -10, -5), (-10, 10), (0, 0), 0, -10),
    (((4, 2), (0, 0), -6, -8), ((15, -5), (-15, 0), -10, -5), (0, 5), (15, -15), -5, -10),
    (((1, -2), (6, 3), 1, 3), ((-15, 5), (15, 0), 10, 5), (10, -10), (0, 0), 0, 10),
    (((1, -2), (6, 3), 1, 3), ((-5, 5), (15, 0), 0, -5), (15, -10), (0, 15), -5, 5),
    (((-2, -1), (-3, -9), 3, 4), ((5, -5), (-15, 0), 0, 5), (-15, 10), (0, -15), 5, -5),
    (((-2, -1), (-3, -9), 3, 4), ((5, -5), (-15, 0), 0, 5), (0, -5), (15, -15), 5, 10),
    (((-2, -1), (-3, -9), 3, 4), ((-15, 5), (-15, 0), 10, 5), (0, -5), (15, -15), 5, 10),
    (((-2, -1), (-3, -9), 3, 4), ((-15, 10), (0, -15), 5, -5), (15, -10), (0, -15), -5, 5),
    (((-4, -2), (0, 0), 6, 8), ((-15, 5), (15, 0), 10, 5), (0, -5), (-15, 15), 5, 10),
    (((-4, -2), (0, 0), 6, 8), ((-15, 5), (15, 0), 10, 5), (10, -10), (0, 0), 0, 10),
    (((-4, -2), (0, 0), 6, 8), ((-15, 5), (-15, 0), 10, 5), (10, -10), (0, 0), 0, 10),
    (((-4, -2), (0, 0), 6, 8), ((-15, 5), (-15, 0), 10, 5), (0, -5), (15, -15), 5, 10),
    (((-1, 2), (-6, -3), -1, -3), ((5, -5), (-15, 0), 0, 5), (-15, 10), (0, -15), 5, -5),
    (((-1, 2), (-6, -3), -1, -3), ((15, -5), (-15, 0), -10, -5), (-10, 10), (0, 0), 0, -10),
    (((2, 1), (3, 9), -3, -4), ((15, -5), (15, 0), -10, -5), (0, 5), (-15, 15), -5, -10),
    (((2, 1), (3, 9), -3, -4), ((-5, 5), (15, 0), 0, -5), (0, 5), (-15, 15), -5, -10),
    (((2, 1), (3, 9), -3, -4), ((-5, 5), (15, 0), 0, -5), (15, -10), (0, 15), -5, 5),
    (((2, 1), (3, 9), -3, -4), ((-15, 10), (0, 15), 5, -5), (15, -10), (0, 15), -5, 5),
    (((-2, 4), (0, 0), -2, -6), ((-5, 5), (15, 0), 0, -5), (0, 5), (-15, 15), -5, -10),
    (((-2, 4), (0, 0), -2, -6), ((-5, 5), (-15, 0), 0, -5), (0, 5), (15, -15), -5, -10),
    (((1, -2), (-6, -3), 1, 3), ((-15, 5), (-15, 0), 10, 5), (10, -10), (0, 0), 0, 10),
    (((1, -2), (-6, -3), 1, 3), ((-5, 5), (-15, 0), 0, -5), (15, -10), (0, -15), -5, 5),
    (((2, 1), (-3, -9), -3, -4), ((15, -5), (-15, 0), -10, -5), (0, 5), (15, -15), -5, -10),
    (((2, 1), (-3, -9), -3, -4), ((-5, 5), (-15, 0), 0, -5), (0, 5), (15, -15), -5, -10),
    (((2, 1), (-3, -9), -3, -4), ((-5, 5), (-15, 0), 0, -5), (15, -10), (0, -15), -5, 5),
    (((2, 1), (-3, -9), -3, -4), ((-15, 10), (0, -15), 5, -5), (15, -10), (0, -15), -5, 5),
    (((0, -5), (-15, 15), 5, 10), ((2, -4), (0, 0), 2, 6), (0, -5), (15, -15), 5, 10),
    (((15, -5), (15, 0), -10, -5), ((-1, 2), (6, 3), -1, -3), (-15, 10), (0, 15), 5, -5),
    (((-15, 5), (15, 0), 10, 5), ((-2, -1), (3, 9), 3, 4), (15, -10), (0, 15), -5, 5),
    (((0, 5), (-15, 15), -5, -10), ((4, 2), (0, 0), -6, -8), (0, 5), (15, -15), -5, -10),
    (((-15, 5), (15, 0), 10, 5), ((1, -2), (6, 3), 1, 3), (15, -10), (0, 15), -5, 5),
    (((-15, 5), (-15, 0), 10, 5), ((-2, -1), (-3, -9), 3, 4), (15, -10), (0, -15), -5, 5),
    (((0, -5), (-15, 15), 5, 10), ((-4, -2), (0, 0), 6, 8), (0, -5), (15, -15), 5, 10),
    (((15, -5), (-15, 0), -10, -5), ((-1, 2), (-6, -3), -1, -3), (-15, 10), (0, -15), 5, -5),
    (((15, -5), (15, 0), -10, -5), ((2, 1), (3, 9), -3, -4), (-15, 10), (0, 15), 5, -5),
    (((0, 5), (-15, 15), -5, -10), ((-2, 4), (0, 0), -2, -6), (0, 5), (15, -15), -5, -10),
    (((-15, 5), (-15, 0), 10, 5), ((1, -2), (-6, -3), 1, 3), (15, -10), (0, -15), -5, 5),
    (((15, -5), (-15, 0), -10, -5), ((2, 1), (-3, -9), -3, -4), (-15, 10), (0, -15), 5, -5)]

lemma CT_eq : CT = CTL := by decide +kernel
lemma CT_length : CT.length = 48 := by rw [CT_eq]; decide +kernel
lemma CT_nodup : CT.Nodup := by rw [CT_eq]; decide +kernel

lemma cert_pair : CT.all (fun T => CT.all (fun W => decide (T = W) || okQ T W || opp T W)) = true := by
  rw [CT_eq]; decide +kernel

lemma cert_axis : CT.all (fun T => axisG.all (fun g => okQ T (g.1, g.2, zvZero))) = true := by
  rw [CT_eq]; decide +kernel

lemma cert_spec : CT.all (fun T => edges.any (fun d => decide (specQ (eVec T) d ≠ 0))) = true := by
  rw [CT_eq]; decide +kernel

/-- The forms vanish in all three edge directions, and the corner products are `≤ 0`, for exactly 48 ordered pairs. -/
lemma opp_count : (CT.flatMap (fun T => CT.map (fun W => opp T W && !okQ T W))).count true = 48 := by
  rw [CT_eq]; decide +kernel

end DodAngles

#print axioms DodAngles.cert_pair
#print axioms DodAngles.cert_axis
#print axioms DodAngles.cert_spec
#print axioms DodAngles.opp_count
