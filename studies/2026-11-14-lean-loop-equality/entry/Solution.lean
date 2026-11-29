module

public import Mathlib
public import LoopEquality

@[expose] public section

/-!
# Proved solution

The same definitions and statements as `Challenge.lean`, with proofs. Each proof
transfers the corresponding theorem of the proof library `LoopEquality`
(namespace `LoopEqualityProof`), whose definitions are copies of the ones below,
so the transfer is by definitional unfolding; the computed values are checked
again here by kernel evaluation (`decide`, `decide +kernel`; no `native_decide`).

Proof architecture (#102, Section 2; details in the module docstrings):
* `LoopEquality.Network`: the four neighbours of an atom; at a site they are the
  bonds (`bond_iff`); the neighbour graph is 4-regular (`regular`).
* `LoopEquality.Levels`, `LoopEquality.Counts`: walk counts as coefficients in the
  group ring `ℤ[ℤ²]`; a gauge lemma (`Levels.Q_eq`) shows that walk counts at a
  site and along each kind of bond do not depend on the stacking (#102 Lemma 2
  (a), (b); the layer gauge of He–Wilson–Ganesh 2024).
* `LoopEquality.Graph`: non-backtracking walks and Hashimoto's edge sequences;
  the transfer lemma (#102 Lemma 3): loops through a bond are determined by the
  walk counts on its four end pairs; loops at a vertex as edge sequences.
* `LoopEquality.Main`: `loop_equality`, `nbLoops_finite`.
* `LoopEquality.ClosedWalks`: `W_closed`, closed walks in Bala's chain form.
* `LoopEquality.LocalFormula`, `LoopEquality.Explicit`: the local loop formula,
  `loopCount`, `loop_count_eq`.
* `LoopEquality.Fibonacci`: the Fibonacci stacking, its aperiodicity, and the
  corollary.
-/

namespace DictoLoopEquality

/-- A close-packed stacking: neighbouring layers in different positions. -/
def IsStacking (σ : ℤ → ZMod 3) : Prop := ∀ k, σ (k + 1) ≠ σ k

/-- Diamond (3C): the stacking ABCABC... -/
def diamond : ℤ → ZMod 3 := fun k => (k : ZMod 3)

/-- An atom label: bilayer `k`, planar point `p`, lower (`0`) or upper (`1`). -/
abbrev Atom := ℤ × (ℤ × ℤ) × Fin 2

/-- `v` is an atom of `G σ`: its planar point has the position of its bilayer. -/
def IsSite (σ : ℤ → ZMod 3) (v : Atom) : Prop :=
  ((v.2.1.1 : ZMod 3) = σ v.1) ∧ ((v.2.1.2 : ZMod 3) = σ v.1)

/-- The six planar vectors of length `1/√3`, in the coordinates above. -/
def shortVecs : Finset (ℤ × ℤ) := {(1, 1), (-2, 1), (1, -2), (-1, -1), (2, -1), (-1, 2)}

/-- The bonds of `G σ`. -/
def Bond (σ : ℤ → ZMod 3) (v w : Atom) : Prop :=
  IsSite σ v ∧ IsSite σ w ∧
    ((v.1 = w.1 ∧ v.2.1 = w.2.1 ∧ v.2.2 ≠ w.2.2) ∨
     (w.1 = v.1 + 1 ∧ v.2.2 = 1 ∧ w.2.2 = 0 ∧ w.2.1 - v.2.1 ∈ shortVecs) ∨
     (v.1 = w.1 + 1 ∧ w.2.2 = 1 ∧ v.2.2 = 0 ∧ v.2.1 - w.2.1 ∈ shortVecs))

/-- Closed non-backtracking loops of length `m` at `v` in `G σ`. -/
def nbLoops (σ : ℤ → ZMod 3) (v : Atom) (m : ℕ) [NeZero m] : Set (Fin m → Atom) :=
  {f | f 0 = v ∧ ∀ i, Bond σ (f i) (f (i + 1)) ∧ f (i + 2) ≠ f i}

end DictoLoopEquality

/-! ## Graphs given by neighbour sets -/

namespace DictoLoopEquality.Graph

open Finset Polynomial

variable {V : Type*} [DecidableEq V] (nbr : V → Finset V)

/-- Walks of length `i` from `x` to `y` in the graph with neighbour sets `nbr`. -/
def W : ℕ → V → V → ℕ
  | 0, x, y => if x = y then 1 else 0
  | i + 1, x, y => ∑ z ∈ nbr x, W i z y

/-- A symmetric loopless graph in which every vertex has `q + 1` neighbours. -/
structure IsRegular (q : ℕ) : Prop where
  symm : ∀ x y, y ∈ nbr x → x ∈ nbr y
  irrefl : ∀ x, x ∉ nbr x
  card : ∀ x, (nbr x).card = q + 1

variable {nbr}

variable (nbr) in
/-- Closed non-backtracking loops of length `m` at `v` (the same shape as `nbLoops`). -/
def loops (v : V) (m : ℕ) [NeZero m] : Set (Fin m → V) :=
  {f | f 0 = v ∧ ∀ i, f (i + 1) ∈ nbr (f i) ∧ f (i + 2) ≠ f i}

end DictoLoopEquality.Graph

namespace DictoLoopEquality.Graph

open Finset

variable {V : Type*} [DecidableEq V] {nbr : V → Finset V}

/-- Integer coefficients with `A j = Σ_i cA q j i · W i` for the non-backtracking
walk counts `A j` in a graph with `q + 1` neighbours everywhere (the standard
recursion `A₂ = A·A₁ − (q+1)A₀`, `A_{j+2} = A·A_{j+1} − q A_j`). -/
def cA (q : ℕ) : ℕ → ℕ → ℤ
  | 0, i => if i = 0 then 1 else 0
  | 1, i => if i = 1 then 1 else 0
  | 2, i => (if i = 2 then 1 else 0) - ((q : ℤ) + 1) * (if i = 0 then 1 else 0)
  | j + 3, i => (if i = 0 then 0 else cA q (j + 2) (i - 1)) - (q : ℤ) * cA q (j + 1) i

/-- Walk data on the two ends of a bond: `d s t j` stands for the number of
non-backtracking walks of length `j` between the ends selected by `s` and `t`. -/
abbrev Data := Bool → Bool → ℕ → ℤ

/-- The bond recursion for non-backtracking walks whose first step is forbidden
(Hashimoto 1989; Bass 1992; #102, Lemma 3), with the walk counts as data. -/
def nbD (d : Data) : ℕ → Bool → Bool → ℤ
  | 0, s, t => d (!s) t 0
  | k + 1, s, t => d (!s) t (k + 1) - nbD d k (!s) t

/-- The bond recursion for non-backtracking edge sequences (entries of the powers
of Hashimoto's edge matrix; #102, Lemma 3), with the walk counts as data. -/
def FD (d : Data) : ℕ → Bool → Bool → ℤ
  | 0, s, t => d s t 0
  | k + 1, s, t => nbD d k s t - FD d k s (!t)

/-- The bond data summed over the `q + 1` bonds at a vertex, when every vertex
has closed-walk counts `w`. -/
def dataW (q : ℕ) (w : ℕ → ℤ) : Data := fun s t j =>
  if s = t then ((q : ℤ) + 1) * ∑ i ∈ range (j + 1), cA q j i * w i
  else ∑ i ∈ range (j + 1), cA q j i * w (i + 1)

/-! Transfer lemmas: the recursive definitions above agree with the library's copies. -/

theorem W_eq_proof (nbr : V → Finset V) : ∀ i x y, W nbr i x y = LoopEqualityProof.Graph.W nbr i x y
  | 0, x, y => by simp only [W, LoopEqualityProof.Graph.W]
  | i + 1, x, y => by simp only [W, LoopEqualityProof.Graph.W, W_eq_proof nbr i]

theorem cA_eq_proof (q : ℕ) : ∀ j i, cA q j i = LoopEqualityProof.Graph.cA q j i
  | 0, i => by simp only [cA, LoopEqualityProof.Graph.cA]
  | 1, i => by simp only [cA, LoopEqualityProof.Graph.cA]
  | 2, i => by simp only [cA, LoopEqualityProof.Graph.cA]
  | j + 3, i => by simp only [cA, LoopEqualityProof.Graph.cA, cA_eq_proof q (j + 2), cA_eq_proof q (j + 1)]

theorem nbD_eq_proof (d : Data) : ∀ k s t, nbD d k s t = LoopEqualityProof.Graph.nbD d k s t
  | 0, s, t => by simp only [nbD, LoopEqualityProof.Graph.nbD]
  | k + 1, s, t => by simp only [nbD, LoopEqualityProof.Graph.nbD, nbD_eq_proof d k]

theorem FD_eq_proof (d : Data) : ∀ k s t, FD d k s t = LoopEqualityProof.Graph.FD d k s t
  | 0, s, t => by simp only [FD, LoopEqualityProof.Graph.FD]
  | k + 1, s, t => by simp only [FD, LoopEqualityProof.Graph.FD, FD_eq_proof d k, nbD_eq_proof d k]

theorem dataW_eq_proof (q : ℕ) (w : ℕ → ℤ) : dataW q w = LoopEqualityProof.Graph.dataW q w := by
  funext s t j
  simp only [dataW, LoopEqualityProof.Graph.dataW, cA_eq_proof]

/-- **Local loop formula.** In a symmetric loopless graph (finite or infinite)
in which every vertex has `q + 1` neighbours and the same closed-walk counts
`w i`, the closed non-backtracking loops of length `m ≥ 3` at any vertex are
finitely many and number `FD (dataW q w) m false false`. -/
theorem loops_ncard_eq_FD {q : ℕ} (hr : IsRegular nbr q) (w : ℕ → ℤ)
    (hw : ∀ x i, (W nbr i x x : ℤ) = w i) (v : V) (m : ℕ) [NeZero m] (hm : 3 ≤ m) :
    (loops nbr v m).Finite ∧ ((loops nbr v m).ncard : ℤ) = FD (dataW q w) m false false := by
  have hr' : LoopEqualityProof.Graph.IsRegular nbr q := ⟨hr.symm, hr.irrefl, hr.card⟩
  have h := LoopEqualityProof.Graph.loops_ncard (nbr := nbr) hm v
  have hw' : ∀ x i, (LoopEqualityProof.Graph.W nbr i x x : ℤ) = w i := fun x i => by
    rw [← W_eq_proof]; exact hw x i
  have e := LoopEqualityProof.Graph.sum_F_eq hr' w hw' v m
  rw [← h.2, ← FD_eq_proof, ← dataW_eq_proof] at e
  exact ⟨h.1, e⟩

end DictoLoopEquality.Graph

/-! ## The neighbours of an atom -/

namespace DictoLoopEquality

open Finset

/-- The triangle `D` of the three shortest vectors of `Λ + t`. -/
def triD : Finset (ℤ × ℤ) := {(1, 1), (-2, 1), (1, -2)}

/-- `d` if `σ (k+1) - σ k = 1`, and `-d` otherwise. -/
def sd (σ : ℤ → ZMod 3) (k : ℤ) (d : ℤ × ℤ) : ℤ × ℤ :=
  if σ (k + 1) - σ k = 1 then d else -d

/-- The four neighbours of an atom. The formula is used at every atom; at a site
of a stacking it is exactly the bond relation (`bond_iff`). -/
def nbr (σ : ℤ → ZMod 3) (v : Atom) : Finset Atom :=
  if v.2.2 = 0 then
    insert (v.1, v.2.1, 1) (triD.image fun d => (v.1 - 1, v.2.1 - sd σ (v.1 - 1) d, 1))
  else
    insert (v.1, v.2.1, 0) (triD.image fun d => (v.1 + 1, v.2.1 + sd σ v.1 d, 0))

/-- At a site of a stacking, the bonds are exactly the neighbours `nbr`. -/
theorem bond_iff {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v w : Atom} (hv : IsSite σ v) :
    Bond σ v w ↔ w ∈ nbr σ v := by
  exact LoopEqualityProof.bond_iff hσ hv

end DictoLoopEquality

/-! ## The closed walks -/

namespace DictoLoopEquality

open Finset AddMonoidAlgebra

/-- `H(a)`: closed walks of length `2a` on the honeycomb net (OEIS A002893),
written with multinomials `C(a, i) C(a - i, j) = a! / (i! j! (a-i-j)!)`. -/
def honeycomb (a : ℕ) : ℕ :=
  ∑ i ∈ range (a + 1), ∑ j ∈ range (a - i + 1), (a.choose i * (a - i).choose j) ^ 2

/-- The chain formula of #102: `Σ_{a ≤ n} C(n, a)² H(a)`. -/
def chainWalks (n : ℕ) : ℕ := ∑ a ∈ range (n + 1), n.choose a ^ 2 * honeycomb a

/-- Closed walks of length `i` at a site: `0` for odd `i`, `chainWalks (i/2)` for even `i`. -/
def closedWalks (i : ℕ) : ℕ := if i % 2 = 0 then chainWalks (i / 2) else 0

/-- The Domb numbers, OEIS A002895: `Σ_k C(n,k)² C(2k,k) C(2n-2k,n-k)`. -/
def domb (n : ℕ) : ℕ :=
  ∑ k ∈ range (n + 1), n.choose k ^ 2 * (2 * k).choose k * (2 * (n - k)).choose (n - k)

/-- **Closed walks at every atom of every stacking** (#102, Lemma 2 (a) and the
Proposition; Thorpe 1972 for periodic polytypes, Nagle 1966 for ice): the
number of closed walks of length `i` at any atom is `closedWalks i`. -/
theorem W_closed (σ : ℤ → ZMod 3) (x : Atom) (i : ℕ) :
    Graph.W (nbr σ) i x x = closedWalks i := by
  rw [Graph.W_eq_proof]
  exact LoopEqualityProof.W_closed σ x i

end DictoLoopEquality

/-! ## The Loop Equality and the explicit count -/

namespace DictoLoopEquality

open Finset

/-- There are finitely many closed non-backtracking loops of each length. -/
theorem nbLoops_finite (σ : ℤ → ZMod 3) (v : Atom) (m : ℕ) [NeZero m] :
    (nbLoops σ v m).Finite := by
  exact LoopEqualityProof.nbLoops_finite σ v m

/-- **The Loop Equality (#102, Theorem 1).** On the tetrahedral network of
every close-packed stacking, periodic or not, at every site and for every
length, the number of closed non-backtracking loops equals the number at a
site of diamond. -/
theorem loop_equality (σ : ℤ → ZMod 3) (hσ : IsStacking σ) (v : Atom) (hv : IsSite σ v)
    (m : ℕ) [NeZero m] :
    (nbLoops σ v m).ncard = (nbLoops diamond (0, (0, 0), 0) m).ncard := by
  exact LoopEqualityProof.loop_equality σ hσ v hv m

/-- The explicit number of closed non-backtracking loops of length `m` at a site:
the local loop formula with `q = 3` applied to the closed-walk counts. -/
def loopCount (m : ℕ) : ℤ :=
  Graph.FD (Graph.dataW 3 (fun i => (closedWalks i : ℤ))) m false false

theorem loopCount_eq_proof (m : ℕ) : loopCount m = LoopEqualityProof.loopCount m := by
  rw [loopCount, Graph.FD_eq_proof, Graph.dataW_eq_proof]
  rfl

/-- **The Loop Equality, explicit form.** For every stacking `σ`, every site `v`
of its tetrahedral network and every `m ≥ 1`, the number of closed
non-backtracking loops of length `m` at `v` is `loopCount m`. -/
theorem loop_count_eq (σ : ℤ → ZMod 3) (hσ : IsStacking σ) (v : Atom) (hv : IsSite σ v)
    (m : ℕ) [NeZero m] : ((nbLoops σ v m).ncard : ℤ) = loopCount m := by
  rw [loopCount_eq_proof]
  exact LoopEqualityProof.loop_count_eq σ hσ v hv m

/-- The first values (#102: 24, 48, 480, 3432 for m = 6, 8, 10, 12). -/
theorem loopCount_values :
    loopCount 3 = 0 ∧ loopCount 4 = 0 ∧ loopCount 5 = 0 ∧ loopCount 6 = 24 ∧ loopCount 7 = 0 ∧
      loopCount 8 = 48 ∧ loopCount 10 = 480 ∧ loopCount 12 = 3432 := by
  decide

/-- #102's values for `m = 14, …, 34`. -/
theorem loopCount_values_34 :
    loopCount 14 = 25704 ∧ loopCount 16 = 194256 ∧ loopCount 18 = 1509072 ∧
      loopCount 20 = 11820000 ∧ loopCount 22 = 93722376 ∧ loopCount 24 = 750276792 ∧
      loopCount 26 = 6056400480 ∧ loopCount 28 = 49241424120 ∧ loopCount 30 = 402912569544 ∧
      loopCount 32 = 3315331754256 ∧ loopCount 34 = 27416593190640 := by
  decide +kernel

/-- The closed walks at a site are the Domb numbers for `i = 2n`, `n < 10`.
The identity for all `n` (Bala's comment on OEIS A002895) is not stated here. -/
theorem closedWalks_domb_small : ∀ n < 10, closedWalks (2 * n) = domb n := by
  decide +kernel

/-- The coefficient of `u^m` in #102's Ihara–Bass series, times `m`. -/
def iharaBass (m : ℕ) : ℚ :=
  (if m % 2 = 0 then 2 else 0) +
    ∑ j ∈ Icc 1 m, if m ≤ 2 * j then
      (m : ℚ) / j * (j.choose (2 * j - m) : ℚ) * (closedWalks (2 * j - m) : ℚ) * (-3) ^ (m - j)
    else 0

/-- `loopCount` agrees with #102's Ihara–Bass coefficients for `1 ≤ m ≤ 12`.
The identity for all `m` is not stated here. -/
theorem loopCount_eq_iharaBass_small : ∀ m ∈ Icc 1 12, (loopCount m : ℚ) = iharaBass m := by
  decide +kernel

end DictoLoopEquality

/-! ## The aperiodic Fibonacci stacking -/

namespace DictoLoopEquality

open Finset

/-- `α = 1/φ² = (3 − √5)/2`, the frequency of `h` in the Fibonacci word. -/
noncomputable def fibAlpha : ℝ := (3 - Real.sqrt 5) / 2

/-- `⌊(k+2)α⌋`: the number of `h` letters at positions `1, …, k` (for `k ≥ 0`). -/
noncomputable def fibFlip (k : ℤ) : ℤ := ⌊((k : ℝ) + 2) * fibAlpha⌋

/-- The Fibonacci letter at position `k` is `h` (cut-and-project form of the
Sturmian word of slope `α`; Morse–Hedlund 1940; Lothaire 2002, Ch. 2). -/
def IsH (k : ℤ) : Prop := fibFlip k ≠ fibFlip (k - 1)

/-- The step `σ(k+1) − σ(k)`: `+1` or `−1`, that is `(−1)^⌊(k+2)α⌋`
(Jagodzinski's rule: the step keeps its direction at a `c` layer and reverses at
an `h` layer). -/
noncomputable def fibStep (k : ℤ) : ZMod 3 := if Even (fibFlip k) then 1 else -1

/-- The Fibonacci stacking: `σ 0 = A` and the steps `fibStep`. -/
noncomputable def fibonacci (k : ℤ) : ZMod 3 :=
  if 0 ≤ k then ∑ n ∈ range k.toNat, fibStep n
  else -∑ n ∈ range (-k).toNat, fibStep (-1 - n)

/-- The Fibonacci stacking is a close-packed stacking. -/
theorem fibonacci_isStacking : IsStacking fibonacci := by
  exact LoopEqualityProof.fibonacci_isStacking

/-- `σ 0 = A`. -/
theorem fibonacci_zero : fibonacci 0 = 0 := by
  exact LoopEqualityProof.fibonacci_zero

/-- `σ 1 = B`. -/
theorem fibonacci_one : fibonacci 1 = 1 := by
  exact LoopEqualityProof.fibonacci_one

/-- **Jagodzinski's rule.** Layer `k` is hexagonal (its two neighbours are in the
same position) exactly when the Fibonacci letter at `k` is `h`. -/
theorem fibonacci_layer_type (k : ℤ) : fibonacci (k - 1) = fibonacci (k + 1) ↔ IsH k := by
  exact LoopEqualityProof.fibonacci_layer_type k

/-- One application of the Fibonacci substitution `c ↦ ch`, `h ↦ c`
(`false` = c, `true` = h). -/
def fibSubst (w : List Bool) : List Bool := w.flatMap fun b => if b then [false] else [false, true]

/-- The substitution applied `n` times to `c`. -/
def fibWord (n : ℕ) : List Bool := (fibSubst)^[n] [false]

/-- The cut-and-project letters agree with the substitution word at positions
`0, …, 99`. Equality at every position is the classical Sturmian
characterisation and is not stated here. -/
theorem isH_eq_word (k : ℕ) (hk : k < 100) : IsH k ↔ (fibWord 10).getD k false = true := by
  exact LoopEqualityProof.isH_eq_word k hk

/-- **The Fibonacci stacking is not periodic.** -/
theorem fibonacci_not_periodic (p : ℤ) (hp : p ≠ 0) : ¬ ∀ k, fibonacci (k + p) = fibonacci k := by
  exact LoopEqualityProof.fibonacci_not_periodic p hp

/-- **Corollary (aperiodic case).** At every site of the aperiodic Fibonacci
stacking, the number of closed non-backtracking loops of length `m` equals
diamond's, and equals the explicit `loopCount m`. -/
theorem fibonacci_loop_equality (v : Atom) (hv : IsSite fibonacci v) (m : ℕ) [NeZero m] :
    (nbLoops fibonacci v m).ncard = (nbLoops diamond (0, (0, 0), 0) m).ncard ∧
      ((nbLoops fibonacci v m).ncard : ℤ) = loopCount m := by
  exact ⟨loop_equality fibonacci fibonacci_isStacking v hv m,
    loop_count_eq fibonacci fibonacci_isStacking v hv m⟩

/-! ## Where the stackings differ: polygons crossing every bilayer at most twice

Proofs: `LoopEquality.Twist` (one flip is one twist), `LoopEquality.Surgery` (the
cut lemma, the surgery on edges), `LoopEquality.Polygons` (degrees),
`LoopEquality.TheoremA` (parity, Theorem A for at most two crossings),
`LoopEquality.CorollaryA1` (one flip), `LoopEquality.Relabel` (relabelling,
mirror), `LoopEquality.FlipRuns` (runs of flips), `LoopEquality.Locality`,
`LoopEquality.Assembly` (`LoopEqualityProof.corollaryA1`). The statement below is
transferred from the library by the lemmas that follow the definitions. -/

open Classical in
/-- The number of edges of `E` at the atom `x`. -/
noncomputable def edgeDeg (E : Finset (Sym2 Atom)) (x : Atom) : ℕ := (E.filter (fun e => x ∈ e)).card

/-- A polygon of `G σ`. -/
def IsPolygon (σ : ℤ → ZMod 3) (E : Finset (Sym2 Atom)) : Prop :=
  E.Nonempty ∧ (∀ e ∈ E, ∃ a b, e = s(a, b) ∧ Bond σ a b) ∧ (∀ x, Even (edgeDeg E x)) ∧
    ∀ F ⊆ E, F.Nonempty → (∀ x, Even (edgeDeg F x)) → F = E

/-- The far side of the cut at bilayer `k`: the upper atom of bilayer `k` and everything above. -/
def IsAbove (k : ℤ) (v : Atom) : Prop := k < v.1 ∨ (v.1 = k ∧ v.2.2 = 1)

/-- The edge `e` crosses the cut at bilayer `k`. -/
def Crosses (k : ℤ) (e : Sym2 Atom) : Prop := ∃ a b, e = s(a, b) ∧ IsAbove k a ∧ ¬ IsAbove k b

open Classical in
/-- The number of edges of `E` crossing the cut at bilayer `k`. -/
noncomputable def crossings (E : Finset (Sym2 Atom)) (k : ℤ) : ℕ := (E.filter (Crosses k)).card

/-- The polygons of `G σ` through `v` with `l` edges that cross every bilayer at most twice. -/
def polysAtMostTwice (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) : Set (Finset (Sym2 Atom)) :=
  {E | IsPolygon σ E ∧ 0 < edgeDeg E v ∧ E.card = l ∧ ∀ k, crossings E k ≤ 2}

theorem edgeDeg_eq_proof (E : Finset (Sym2 Atom)) (x : Atom) : edgeDeg E x = LoopEqualityProof.degS E x := by
  unfold edgeDeg LoopEqualityProof.degS
  congr 1

theorem bond_exists_iff_proof (σ : ℤ → ZMod 3) (e : Sym2 Atom) :
    (∃ a b, e = s(a, b) ∧ Bond σ a b) ↔ LoopEqualityProof.BondS σ e := by
  induction e using Sym2.ind with
  | _ a b =>
    rw [LoopEqualityProof.bondS_mk]
    constructor
    · rintro ⟨a', b', h, hb⟩
      rcases Sym2.eq_iff.mp h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · exact hb
      · exact LoopEqualityProof.bond_symm hb
    · intro h; exact ⟨a, b, rfl, h⟩

theorem isPolygon_iff_proof (σ : ℤ → ZMod 3) (E : Finset (Sym2 Atom)) :
    IsPolygon σ E ↔ LoopEqualityProof.IsPolygon σ E := by
  simp only [IsPolygon, LoopEqualityProof.IsPolygon, LoopEqualityProof.Closed, edgeDeg_eq_proof,
    bond_exists_iff_proof]

theorem crosses_iff_proof (k : ℤ) (e : Sym2 Atom) : Crosses k e ↔ LoopEqualityProof.IsCrossS k e := by
  induction e using Sym2.ind with
  | _ a b =>
    rw [LoopEqualityProof.isCrossS_mk]
    constructor
    · rintro ⟨a', b', h, ha, hb⟩
      rcases Sym2.eq_iff.mp h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · exact Or.inl ⟨ha, hb⟩
      · exact Or.inr ⟨hb, ha⟩
    · rintro (⟨ha, hb⟩ | ⟨ha, hb⟩)
      · exact ⟨a, b, rfl, ha, hb⟩
      · exact ⟨b, a, Sym2.eq_swap, hb, ha⟩

theorem crossings_eq_proof (E : Finset (Sym2 Atom)) (k : ℤ) : crossings E k = LoopEqualityProof.crossN E k := by
  classical
  unfold crossings LoopEqualityProof.crossN
  exact congrArg Finset.card (Finset.filter_congr (fun e _ => crosses_iff_proof k e))

theorem polysAtMostTwice_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) :
    polysAtMostTwice σ v l = LoopEqualityProof.PolysA1 σ v l := by
  ext E
  simp only [polysAtMostTwice, LoopEqualityProof.PolysA1, Set.mem_ofPred_eq, isPolygon_iff_proof,
    edgeDeg_eq_proof, crossings_eq_proof]

/-- **Corollary A1 (the half-turn surgery, every stacking).** For any two stackings
and an atom `v` that is a site of both, the number of polygons through `v` with `l`
edges crossing every bilayer at most twice is the same, for every `l`. -/
theorem corollaryA1 {σ τ : ℤ → ZMod 3} (hσ : IsStacking σ) (hτ : IsStacking τ) {v : Atom}
    (hvσ : IsSite σ v) (hvτ : IsSite τ v) (l : ℕ) :
    (polysAtMostTwice σ v l).ncard = (polysAtMostTwice τ v l).ncard := by
  rw [polysAtMostTwice_eq_proof, polysAtMostTwice_eq_proof]
  exact LoopEqualityProof.corollaryA1 hσ hτ hvσ hvτ l

/-- **Finiteness.** The polygons through `v` with `l` edges crossing every bilayer at
most twice form a finite set, so the counts in `corollaryA1` are genuine counts. -/
theorem polysAtMostTwice_finite (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) : (polysAtMostTwice σ v l).Finite := by
  rw [polysAtMostTwice_eq_proof]
  exact LoopEqualityProof.polysA1_finite σ v l

/-- **Every site counts the same (Corollary A of #102, Version 6).** For every
stacking and every site `v` of it, the polygons through `v` with `l` edges crossing
every bilayer at most twice are as many as at diamond's site `(0, (0, 0), 0)`. -/
theorem corollaryA_everySite {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hv : IsSite σ v) (l : ℕ) :
    (polysAtMostTwice σ v l).ncard = (polysAtMostTwice diamond (0, (0, 0), 0) l).ncard := by
  rw [polysAtMostTwice_eq_proof, polysAtMostTwice_eq_proof]
  exact LoopEqualityProof.corollaryA_everySite hσ hv l

/-! ### Theorem B: the flip formula -/

/-- Flip bilayer `k`: every letter above bilayer `k` is reflected through the letter of bilayer `k`. -/
def flip (σ : ℤ → ZMod 3) (k : ℤ) (j : ℤ) : ZMod 3 := if j ≤ k then σ j else 2 * σ k - σ j

/-- The half-turn `p ↦ c - p` of the planar position of an atom. -/
def halfTurn (c : ℤ × ℤ) (a : Atom) : Atom := (a.1, c - a.2.1, a.2.2)

/-- The lower atom at position `p` of bilayer `k`. -/
def lower (k : ℤ) (p : ℤ × ℤ) : Atom := (k, p, 0)

/-- The upper atom at position `p` of bilayer `k`. -/
def upper (k : ℤ) (p : ℤ × ℤ) : Atom := (k, p, 1)

/-- `a` and `b` are joined by a path of edges of `L`. -/
def Joined (L : Finset (Sym2 Atom)) : Atom → Atom → Prop :=
  Relation.ReflTransGen (fun a b => s(a, b) ∈ L ∧ a ≠ b)

/-- `L` is a linkage with ends `B`: degree 1 at each end, 0 or 2 at every other atom, no nonempty subset of
`L` with every degree even, and no loops. -/
def IsLinkage (L : Finset (Sym2 Atom)) (B : Finset Atom) : Prop :=
  (∀ w ∈ B, edgeDeg L w = 1) ∧ (∀ w ∉ B, edgeDeg L w = 0 ∨ edgeDeg L w = 2) ∧
    (∀ G ⊆ L, G.Nonempty → ¬ ∀ x, Even (edgeDeg G x)) ∧ (∀ e ∈ L, ¬ e.IsDiag)

/-- A linkage of `G σ` below the cut at bilayer `k`, ending at the lower atoms of `P`. -/
def rootLinkage (σ : ℤ → ZMod 3) (k : ℤ) (P : Finset (ℤ × ℤ)) (R : Finset (Sym2 Atom)) : Prop :=
  IsLinkage R (P.image (lower k)) ∧ (∀ e ∈ R, ∀ w ∈ e, ¬ IsAbove k w) ∧
    ∀ e ∈ R, ∃ a b, e = s(a, b) ∧ Bond σ a b

/-- A linkage of `G σ` above the cut at bilayer `k`, ending at the upper atoms of `P`. -/
def farLinkage (σ : ℤ → ZMod 3) (k : ℤ) (P : Finset (ℤ × ℤ)) (F : Finset (Sym2 Atom)) : Prop :=
  IsLinkage F (P.image (upper k)) ∧ (∀ e ∈ F, ∀ w ∈ e, IsAbove k w) ∧
    ∀ e ∈ F, ∃ a b, e = s(a, b) ∧ Bond σ a b

/-- The pairings of the ends by `R` (below) and `F` (above) close into a single cycle: no nonempty proper
subset of `P` is closed under both. -/
def OneCycle (k : ℤ) (P : Finset (ℤ × ℤ)) (R F : Finset (Sym2 Atom)) : Prop :=
  ∀ Q ⊆ P, Q.Nonempty → (∀ p ∈ Q, ∀ q ∈ P, Joined R (lower k p) (lower k q) → q ∈ Q) →
    (∀ p ∈ Q, ∀ q ∈ P, Joined F (upper k p) (upper k q) → q ∈ Q) → Q = P

/-- The polygons of `G σ` through `v` with `l` edges. -/
def polysThrough (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) : Set (Finset (Sym2 Atom)) :=
  {E | IsPolygon σ E ∧ 0 < edgeDeg E v ∧ E.card = l}

/-- Pairs (linkage below through `v`, linkage above) of `G σ`, both ending at `P`, closing into one cycle,
with `l` edges in all (counting the vertical bonds at `P`). -/
def stayPairs (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (k : ℤ) (P : Finset (ℤ × ℤ)) :
    Set (Finset (Sym2 Atom) × Finset (Sym2 Atom)) :=
  {RF | rootLinkage σ k P RF.1 ∧ farLinkage σ k P RF.2 ∧ 0 < edgeDeg RF.1 v ∧
    RF.1.card + P.card + RF.2.card = l ∧ OneCycle k P RF.1 RF.2}

/-- Pairs (linkage below through `v` ending at `P`, linkage above ending at `c - P`) of `G σ` whose
half-turned upper part closes the lower part into one cycle, with `l` edges in all. -/
def flipPairs (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (k : ℤ) (P : Finset (ℤ × ℤ)) (c : ℤ × ℤ) :
    Set (Finset (Sym2 Atom) × Finset (Sym2 Atom)) :=
  {RF | rootLinkage σ k P RF.1 ∧ farLinkage σ k (P.image (fun p => c - p)) RF.2 ∧ 0 < edgeDeg RF.1 v ∧
    RF.1.card + P.card + RF.2.card = l ∧ OneCycle k P RF.1 (RF.2.image (Sym2.map (halfTurn c)))}

/-- The planar positions within `2l` of `v` in both coordinates. -/
def window (v : Atom) (l : ℕ) : Finset (ℤ × ℤ) :=
  Finset.Icc (v.2.1.1 - 2 * l) (v.2.1.1 + 2 * l) ×ˢ Finset.Icc (v.2.1.2 - 2 * l) (v.2.1.2 + 2 * l)

theorem flip_eq_proof (σ : ℤ → ZMod 3) (k : ℤ) : flip σ k = LoopEqualityProof.flipAt σ k := by
  funext j; unfold flip LoopEqualityProof.flipAt LoopEqualityProof.tog; rfl

theorem lower_eq_proof : lower = LoopEqualityProof.loA := rfl
theorem upper_eq_proof : upper = LoopEqualityProof.upA := rfl
theorem isAbove_eq_proof : IsAbove = LoopEqualityProof.IsFar := rfl
theorem joined_eq_proof : Joined = LoopEqualityProof.Conn := rfl
theorem map_halfTurn_proof (c : ℤ × ℤ) : Sym2.map (halfTurn c) = LoopEqualityProof.htS c := rfl

theorem isLinkage_iff_proof (L : Finset (Sym2 Atom)) (B : Finset Atom) :
    IsLinkage L B ↔ LoopEqualityProof.IsLinkageOn L B := by
  simp only [IsLinkage, LoopEqualityProof.IsLinkageOn, LoopEqualityProof.Closed, edgeDeg_eq_proof]

theorem rootLinkage_iff_proof (σ : ℤ → ZMod 3) (k : ℤ) (P : Finset (ℤ × ℤ)) (R : Finset (Sym2 Atom)) :
    rootLinkage σ k P R ↔ LoopEqualityProof.RootL σ k P R := by
  simp only [rootLinkage, LoopEqualityProof.RootL, isLinkage_iff_proof, bond_exists_iff_proof, lower_eq_proof,
    isAbove_eq_proof]

theorem farLinkage_iff_proof (σ : ℤ → ZMod 3) (k : ℤ) (P : Finset (ℤ × ℤ)) (F : Finset (Sym2 Atom)) :
    farLinkage σ k P F ↔ LoopEqualityProof.FarL σ k P F := by
  simp only [farLinkage, LoopEqualityProof.FarL, isLinkage_iff_proof, bond_exists_iff_proof, upper_eq_proof,
    isAbove_eq_proof]

theorem oneCycle_iff_proof (k : ℤ) (P : Finset (ℤ × ℤ)) (R F : Finset (Sym2 Atom)) :
    OneCycle k P R F ↔ LoopEqualityProof.SingleCycle k P R F := Iff.rfl

theorem polysThrough_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) :
    polysThrough σ v l = LoopEqualityProof.Polys σ v l := by
  ext E
  simp only [polysThrough, LoopEqualityProof.Polys, Set.mem_setOf_eq, isPolygon_iff_proof, edgeDeg_eq_proof]

theorem stayPairs_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (k : ℤ) (P : Finset (ℤ × ℤ)) :
    stayPairs σ v l k P = LoopEqualityProof.PartsCross σ v l k P := by
  ext RF
  simp only [stayPairs, LoopEqualityProof.PartsCross, Set.mem_setOf_eq, rootLinkage_iff_proof,
    farLinkage_iff_proof, oneCycle_iff_proof, edgeDeg_eq_proof]

theorem flipPairs_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (k : ℤ) (P : Finset (ℤ × ℤ)) (c : ℤ × ℤ) :
    flipPairs σ v l k P c = LoopEqualityProof.FlipParts σ v l k P c := by
  ext RF
  simp only [flipPairs, LoopEqualityProof.FlipParts, Set.mem_setOf_eq, rootLinkage_iff_proof,
    farLinkage_iff_proof, oneCycle_iff_proof, edgeDeg_eq_proof, map_halfTurn_proof]

theorem window_eq_proof (v : Atom) (l : ℕ) : window v l = LoopEqualityProof.window v l := by
  ext p
  simp only [window, LoopEqualityProof.window, LoopEqualityProof.box, Finset.mem_product, Finset.mem_Icc,
    Finset.mem_image, Finset.mem_univ, and_true]
  constructor
  · intro h
    refine ⟨(v.1, p, 0), ⟨by omega, ?_⟩, rfl⟩
    push_cast; omega
  · rintro ⟨⟨j, q, u⟩, ⟨-, h⟩, rfl⟩
    push_cast at h; omega

open Classical in
/-- **Theorem B (the flip formula).** Flip bilayer `k` of any stacking, with `c ≡ 2·σ k` in both
coordinates, mod 3. For every atom `v` below the cut at bilayer `k`, the polygons through `v` with `l` edges
after the flip are as many as before, plus the sum over the nonempty sets `P` of crossing positions (with
vertical bonds) of `#flipPairs − #stayPairs`: every term is counted in the stacking before the flip. -/
theorem theoremB {σ : ℤ → ZMod 3} {v : Atom} {l : ℕ} {k : ℤ} {c : ℤ × ℤ}
    (hc : (c.1 : ZMod 3) = 2 * σ k ∧ (c.2 : ZMod 3) = 2 * σ k) (hv : ¬ IsAbove k v) :
    ((polysThrough (flip σ k) v l).ncard : ℤ) = (polysThrough σ v l).ncard +
      ∑ P ∈ (window v l).powerset.filter (fun P => P.Nonempty ∧ ∀ p ∈ P, Bond σ (lower k p) (upper k p)),
        (((flipPairs σ v l k P c).ncard : ℤ) - (stayPairs σ v l k P).ncard) := by
  have h := LoopEqualityProof.theoremB (σ := σ) (v := v) (l := l) (k := k) (c := c) hc hv
  rw [flip_eq_proof, polysThrough_eq_proof, polysThrough_eq_proof, window_eq_proof, h]
  congr 1
  apply Finset.sum_congr
  · ext P
    simp only [Finset.mem_filter]
    have : ∀ p, LoopEqualityProof.BondS σ (LoopEqualityProof.vert k p) ↔ Bond σ (lower k p) (upper k p) :=
      fun p => LoopEqualityProof.bondS_mk
    simp only [this]
  · intro P _
    rw [flipPairs_eq_proof, stayPairs_eq_proof]

/-- **The count is not empty.** Diamond has a polygon through its site `(0, (0, 0), 0)` with 6 edges crossing
every bilayer at most twice (a hexagon), so the counts compared by Corollary A are not all zero. -/
theorem polysAtMostTwice_diamond_six_pos : 0 < (polysAtMostTwice diamond (0, (0, 0), 0) 6).ncard := by
  rw [polysAtMostTwice_eq_proof]
  exact LoopEqualityProof.polysA1_diamond_six_pos

/-- The polygons of `G σ` through `v` with `l` edges whose crossing profile is `π`: exactly `π j` edges
cross the cut at bilayer `j`, for every `j`. -/
def polysWithProfile (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (π : ℤ → ℕ) : Set (Finset (Sym2 Atom)) :=
  {E | IsPolygon σ E ∧ 0 < edgeDeg E v ∧ E.card = l ∧ ∀ j, crossings E j = π j}

theorem polysWithProfile_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (π : ℤ → ℕ) :
    polysWithProfile σ v l π = LoopEqualityProof.PolysQ (fun f => f = π) σ v l := by
  ext E
  simp only [polysWithProfile, LoopEqualityProof.PolysQ, Set.mem_setOf_eq, isPolygon_iff_proof,
    edgeDeg_eq_proof, crossings_eq_proof, funext_iff]

/-- **Corollary A of #102, profile by profile.** Fix a length `l` and a crossing profile `π` with every entry
at most 2. For any two stackings and an atom `v` that is a site of both, the polygons through `v` with `l`
edges and exactly that profile are equally many. -/
theorem corollaryA_profile {σ τ : ℤ → ZMod 3} (hσ : IsStacking σ) (hτ : IsStacking τ) {v : Atom}
    (hvσ : IsSite σ v) (hvτ : IsSite τ v) (l : ℕ) (π : ℤ → ℕ) (hπ : ∀ j, π j ≤ 2) :
    (polysWithProfile σ v l π).ncard = (polysWithProfile τ v l π).ncard := by
  rw [polysWithProfile_eq_proof, polysWithProfile_eq_proof]
  exact LoopEqualityProof.corollaryA_profile hσ hτ hvσ hvτ l π hπ

/-- The profile `π` read from the bilayer of `v`: upward from a lower atom, downward from an upper atom. -/
def profileFrom (v : Atom) (π : ℤ → ℕ) : ℤ → ℕ := fun i => if v.2.2 = 0 then π (v.1 + i) else π (v.1 - i)

/-- **Every site counts the same, profile by profile.** For every stacking `σ`, every site `v` of it and every
crossing profile `π` with entries at most 2, the polygons through `v` with `l` edges and profile `π` are as many
as at diamond's site `(0, (0, 0), 0)` with the profile read from `v`'s bilayer. -/
theorem corollaryA_everySite_profile {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hv : IsSite σ v) (l : ℕ)
    (π : ℤ → ℕ) (hπ : ∀ j, π j ≤ 2) :
    (polysWithProfile σ v l π).ncard = (polysWithProfile diamond (0, (0, 0), 0) l (profileFrom v π)).ncard := by
  rw [polysWithProfile_eq_proof, polysWithProfile_eq_proof]
  exact LoopEqualityProof.corollaryA_everySite_profile hσ hv l π hπ

/-! ### Theorem B in #102's form -/

open Classical in
/-- The pairs of crossing points joined by a linkage below the cut. -/
noncomputable def pairBelow (k : ℤ) (R : Finset (Sym2 Atom)) (P : Finset (ℤ × ℤ)) : Finset ((ℤ × ℤ) × (ℤ × ℤ)) :=
  (P ×ˢ P).filter (fun pq => Joined R (lower k pq.1) (lower k pq.2))

open Classical in
/-- The pairs of crossing points joined by a linkage above the cut. -/
noncomputable def pairAbove (k : ℤ) (F : Finset (Sym2 Atom)) (P : Finset (ℤ × ℤ)) : Finset ((ℤ × ℤ) × (ℤ × ℤ)) :=
  (P ×ˢ P).filter (fun pq => Joined F (upper k pq.1) (upper k pq.2))

/-- No nonempty proper subset of `P` is closed under both relations. -/
def OneCycleRel (P : Finset (ℤ × ℤ)) (M M' : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Prop :=
  ∀ Q ⊆ P, Q.Nonempty → (∀ p ∈ Q, ∀ q ∈ P, (p, q) ∈ M → q ∈ Q) → (∀ p ∈ Q, ∀ q ∈ P, (p, q) ∈ M' → q ∈ Q) → Q = P

/-- The number of linkages below the cut through `v`, ending at `P`, with `r` edges and pairing `M`. -/
noncomputable def rootCount (σ : ℤ → ZMod 3) (v : Atom) (k : ℤ) (P : Finset (ℤ × ℤ))
    (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) (r : ℕ) : ℤ :=
  ({R | rootLinkage σ k P R ∧ 0 < edgeDeg R v ∧ R.card = r ∧ pairBelow k R P = M} : Set (Finset (Sym2 Atom))).ncard

/-- The number of linkages above the cut, ending at `P`, with `s` edges and pairing `N`. -/
noncomputable def farCount (σ : ℤ → ZMod 3) (k : ℤ) (P : Finset (ℤ × ℤ)) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ)))
    (s : ℕ) : ℤ :=
  ({F | farLinkage σ k P F ∧ F.card = s ∧ pairAbove k F P = N} : Set (Finset (Sym2 Atom))).ncard

/-- The half-turn `p ↦ c - p` of a set of points and of a set of pairs. -/
def halfTurnSet (c : ℤ × ℤ) (P : Finset (ℤ × ℤ)) : Finset (ℤ × ℤ) := P.image (fun p => c - p)
def halfTurnPairs (c : ℤ × ℤ) (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) : Finset ((ℤ × ℤ) × (ℤ × ℤ)) :=
  M.image (fun pq => (c - pq.1, c - pq.2))

/-- How much the count below the cut changes under the half-turn. -/
noncomputable def asymBelow (σ : ℤ → ZMod 3) (v : Atom) (k : ℤ) (c : ℤ × ℤ) (P : Finset (ℤ × ℤ))
    (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) (r : ℕ) : ℤ :=
  rootCount σ v k P M r - rootCount σ v k (halfTurnSet c P) (halfTurnPairs c M) r

/-- How much the count above the cut changes under the half-turn. -/
noncomputable def asymAbove (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (P : Finset (ℤ × ℤ))
    (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) (s : ℕ) : ℤ :=
  farCount σ k P N s - farCount σ k (halfTurnSet c P) (halfTurnPairs c N) s

open Classical in
/-- The crossing sets: nonempty sets of points of the window or its half-turn whose vertical bonds are bonds. -/
noncomputable def crossingFamily (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (k : ℤ) (c : ℤ × ℤ) : Finset (Finset (ℤ × ℤ)) :=
  (window v l ∪ halfTurnSet c (window v l)).powerset.filter
    (fun P => P.Nonempty ∧ ∀ p ∈ P, Bond σ (lower k p) (upper k p))

open Classical in
/-- Pairings `M, M'` of `P` closing into one cycle and sizes `r, s` with `r + |P| + s = l`. -/
noncomputable def pairingIndex (l : ℕ) (P : Finset (ℤ × ℤ)) :
    Finset ((Finset ((ℤ × ℤ) × (ℤ × ℤ)) × Finset ((ℤ × ℤ) × (ℤ × ℤ))) × (ℕ × ℕ)) :=
  (((P ×ˢ P).powerset ×ˢ (P ×ˢ P).powerset) ×ˢ (Finset.range (l + 1) ×ˢ Finset.range (l + 1))).filter
    (fun x => x.2.1 + P.card + x.2.2 = l ∧ OneCycleRel P x.1.1 x.1.2)

theorem pairBelow_eq_proof (k : ℤ) (R : Finset (Sym2 Atom)) (P : Finset (ℤ × ℤ)) :
    pairBelow k R P = LoopEqualityProof.pairR k R P := rfl
theorem pairAbove_eq_proof (k : ℤ) (F : Finset (Sym2 Atom)) (P : Finset (ℤ × ℤ)) :
    pairAbove k F P = LoopEqualityProof.pairF k F P := rfl

theorem rootCount_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (k : ℤ) (P : Finset (ℤ × ℤ))
    (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) (r : ℕ) : rootCount σ v k P M r = LoopEqualityProof.Wc σ v k P M r := by
  unfold rootCount LoopEqualityProof.Wc LoopEqualityProof.RootSet
  congr 3; ext R
  simp only [Set.mem_setOf_eq, rootLinkage_iff_proof, edgeDeg_eq_proof, pairBelow_eq_proof]

theorem farCount_eq_proof (σ : ℤ → ZMod 3) (k : ℤ) (P : Finset (ℤ × ℤ)) (N : Finset ((ℤ × ℤ) × (ℤ × ℤ)))
    (s : ℕ) : farCount σ k P N s = LoopEqualityProof.Fc σ k P N s := by
  unfold farCount LoopEqualityProof.Fc LoopEqualityProof.FarSet
  congr 3; ext F
  simp only [Set.mem_setOf_eq, farLinkage_iff_proof, pairAbove_eq_proof]

theorem asymBelow_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (k : ℤ) (c : ℤ × ℤ) (P : Finset (ℤ × ℤ))
    (M : Finset ((ℤ × ℤ) × (ℤ × ℤ))) (r : ℕ) : asymBelow σ v k c P M r = LoopEqualityProof.Aw σ v k c P M r := by
  unfold asymBelow LoopEqualityProof.Aw; rw [rootCount_eq_proof, rootCount_eq_proof]; rfl

theorem asymAbove_eq_proof (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (P : Finset (ℤ × ℤ))
    (N : Finset ((ℤ × ℤ) × (ℤ × ℤ))) (s : ℕ) : asymAbove σ k c P N s = LoopEqualityProof.Af σ k c P N s := by
  unfold asymAbove LoopEqualityProof.Af; rw [farCount_eq_proof, farCount_eq_proof]; rfl

theorem crossingFamily_eq_proof (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) (k : ℤ) (c : ℤ × ℤ) :
    crossingFamily σ v l k c = LoopEqualityProof.famP σ v l k c := by
  classical
  unfold crossingFamily LoopEqualityProof.famP
  rw [window_eq_proof]
  apply Finset.filter_congr
  intro P _
  have : ∀ p, LoopEqualityProof.BondS σ (LoopEqualityProof.vert k p) ↔ Bond σ (lower k p) (upper k p) :=
    fun p => LoopEqualityProof.bondS_mk
  simp only [this]

theorem pairingIndex_eq_proof (l : ℕ) (P : Finset (ℤ × ℤ)) :
    pairingIndex l P = LoopEqualityProof.idxSet l P P (LoopEqualityProof.OneCycleRel P) := rfl

/-- **Theorem B of #102, in its own form.** Flip bilayer `k`, with `c ≡ 2·σ k` in both coordinates mod 3. For
every atom `v` below the cut, twice the change in the number of polygons through `v` with `l` edges is minus the sum,
over the crossing sets `P` and the pairings and sizes of `pairingIndex l P`, of the product of the two asymmetries. -/
theorem theoremB_symmetric {σ : ℤ → ZMod 3} {v : Atom} {l : ℕ} {k : ℤ} {c : ℤ × ℤ}
    (hc : (c.1 : ZMod 3) = 2 * σ k ∧ (c.2 : ZMod 3) = 2 * σ k) (hv : ¬ IsAbove k v) :
    2 * (((polysThrough (flip σ k) v l).ncard : ℤ) - (polysThrough σ v l).ncard) =
      - ∑ P ∈ crossingFamily σ v l k c, ∑ x ∈ pairingIndex l P,
          asymBelow σ v k c P x.1.1 x.2.1 * asymAbove σ k c P x.1.2 x.2.2 := by
  rw [flip_eq_proof, polysThrough_eq_proof, polysThrough_eq_proof, crossingFamily_eq_proof,
    LoopEqualityProof.theoremB_sym (σ := σ) (v := v) (l := l) hc hv]
  congr 1
  apply Finset.sum_congr rfl; intro P _
  rw [pairingIndex_eq_proof]
  apply Finset.sum_congr rfl; intro x _
  rw [asymBelow_eq_proof, asymAbove_eq_proof]

/-- **Theorem 5 (a) of #102 for short polygons.** For every stacking and every site `v` of it, the polygons through
`v` with at most 11 edges are as many, length by length, as at diamond's site `(0, (0, 0), 0)`. -/
theorem theorem5a_short {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hv : IsSite σ v) {l : ℕ} (hl : l < 12) :
    (polysThrough σ v l).ncard = (polysThrough diamond (0, (0, 0), 0) l).ncard := by
  rw [polysThrough_eq_proof, polysThrough_eq_proof]
  exact LoopEqualityProof.theorem5a_short hσ hv hl

/-- **Theorem 5 (a) of #102 for l ≤ 17.** For every stacking and every site `v` of it, the polygons through `v` with
`l ≤ 17` edges are as many, length by length, as at diamond's site `(0, (0, 0), 0)`. -/
theorem theorem5a_upto17 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hv : IsSite σ v) {l : ℕ} (hl : l ≤ 17) :
    (polysThrough σ v l).ncard = (polysThrough diamond (0, (0, 0), 0) l).ncard := by
  rw [polysThrough_eq_proof, polysThrough_eq_proof]
  exact LoopEqualityProof.theorem5a_upto17 hσ hv hl

/-- **Finitely many polygons.** For every stacking, site and length, the polygons through the site with `l` edges are
finitely many, so the counts in `theoremB`, `theoremB_symmetric` and Theorem 5 (a) are counts of finite sets. -/
theorem polysThrough_finite (σ : ℤ → ZMod 3) (v : Atom) (l : ℕ) : (polysThrough σ v l).Finite := by
  rw [polysThrough_eq_proof]
  exact LoopEqualityProof.polys_finite σ v l

/-- The c/h letter of bilayer `j` as a number: `1` for h (the bilayers below and above have the same position),
`0` for c. -/
def hLetter (σ : ℤ → ZMod 3) (j : ℤ) : ℤ := if σ (j - 1) = σ (j + 1) then 1 else 0

/-- #102's law term at length 18 for the site `v`: for the lower atom of bilayer `j`,
`12 h_{j-2} + 30 h_{j-1} + 42 h_j + 24 h_{j+1}`; for the upper atom the mirror image. -/
def law18 (σ : ℤ → ZMod 3) (v : Atom) : ℤ :=
  if v.2.2 = 0 then 12 * hLetter σ (v.1 - 2) + 30 * hLetter σ (v.1 - 1) + 42 * hLetter σ v.1 + 24 * hLetter σ (v.1 + 1)
  else 12 * hLetter σ (v.1 + 2) + 30 * hLetter σ (v.1 + 1) + 42 * hLetter σ v.1 + 24 * hLetter σ (v.1 - 1)

/-- **Theorem 5 (b) of #102 at length 18.** At every site `v` of every stacking, the number of polygons of length 18
through `v` is diamond's number minus #102's law term: for the lower atom of bilayer `j`,
`p₁₈(v) = p₁₈(diamond) - 12 h_{j-2} - 30 h_{j-1} - 42 h_j - 24 h_{j+1}`, and the mirror image for the upper atom. -/
theorem theorem5b_18 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hv : IsSite σ v) :
    ((polysThrough σ v 18).ncard : ℤ) = (polysThrough diamond (0, (0, 0), 0) 18).ncard - law18 σ v := by
  rw [polysThrough_eq_proof, polysThrough_eq_proof]
  have hL : ∀ j, hLetter σ j = LoopEqualityProof.hexI σ j := by
    intro j; unfold hLetter LoopEqualityProof.hexI LoopEqualityProof.IsHex; split_ifs <;> simp_all
  have e : law18 σ v = LoopEqualityProof.Phi σ v := by
    unfold law18 LoopEqualityProof.Phi; simp only [hL]
  rw [e]
  exact LoopEqualityProof.theorem5b_18 hσ hv

end DictoLoopEquality
