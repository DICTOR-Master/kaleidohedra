module

public import DodAngles.PropSCert

@[expose] public section

/-!
# Proposition 5(b) of the paper: the icosahedron

The 20 cones of the icosahedron build, projected along its axis (`icoCone`); the 10 with no corner on the axis
(`icoMid`). For the 90 ordered pairs of them:

* `ico_classify`: 80 pairs are quadratic with property (S) (`icoS`), 10 are linear (`icoL`, a cone and its opposite);
* `ico_no_coincidence`: no ray strictly inside one of the 10 cones lies in the class of a ray strictly inside another
  (by Proposition 5(a) for the 80, and by emptiness certificates for the 10 linear pairs, whose sectors are disjoint).

`mA`, `mB` are taken with the fixed vector `dA` of the checker; for cones projected along the icosahedron axis `A'`,
`(U × V) · dA = r · (U × V) · A'` with a fixed positive `r ∈ ℚ(φ)`, a rational invertible change of the pair `(a, b)`,
under which property (S) and linearity do not change.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

def icoPB : List Tet := icosahedron.body.map (projTet icosahedron.axis)
def icoCone (k : ℕ) : Tet := icoPB.getD k zT

/-- The cones with no corner on the axis. -/
def icoMid : List ℕ := (List.range 20).filter (fun k =>
  !decide ((icoCone k).1 = zvZero) && !decide ((icoCone k).2.1 = zvZero) && !decide ((icoCone k).2.2 = zvZero))

lemma icoMid_eq : icoMid = [1, 3, 4, 6, 7, 11, 13, 14, 15, 16] := by decide +kernel

def icoPairs : List (ℕ × ℕ) := icoMid.flatMap (fun j => (icoMid.filter (fun i => i != j)).map (fun i => (j, i)))

lemma icoPairs_length : icoPairs.length = 90 := by decide +kernel

/-- The 80 quadratic pairs with an (S) combination `(x, y)`. -/
def icoS : List (ℕ × ℕ × ℤ × ℤ) := [
  (1, 3, (-16), 12),
  (1, 4, (-16), 12),
  (1, 6, 16, (-12)),
  (1, 7, (-28), 16),
  (1, 11, (-28), 16),
  (1, 13, (-16), 12),
  (1, 14, 16, (-12)),
  (1, 16, (-16), 12),
  (3, 1, (-28), 16),
  (3, 4, 16, (-12)),
  (3, 6, (-28), 16),
  (3, 7, 16, (-12)),
  (3, 13, (-16), 12),
  (3, 14, (-16), 12),
  (3, 15, (-16), 12),
  (3, 16, (-16), 12),
  (4, 1, 16, (-12)),
  (4, 3, (-16), 12),
  (4, 6, (-28), 16),
  (4, 7, (-28), 16),
  (4, 11, 16, (-12)),
  (4, 13, (-16), 12),
  (4, 15, (-16), 12),
  (4, 16, (-16), 12),
  (6, 1, (-16), 12),
  (6, 3, 28, (-16)),
  (6, 4, 28, (-16)),
  (6, 7, 16, (-12)),
  (6, 11, 16, (-12)),
  (6, 14, 16, (-12)),
  (6, 15, 16, (-12)),
  (6, 16, (-16), 12),
  (7, 1, 28, (-16)),
  (7, 3, (-16), 12),
  (7, 4, 28, (-16)),
  (7, 6, (-16), 12),
  (7, 11, 16, (-12)),
  (7, 13, 16, (-12)),
  (7, 14, 16, (-12)),
  (7, 15, 16, (-12)),
  (11, 1, 28, (-16)),
  (11, 4, (-16), 12),
  (11, 6, (-16), 12),
  (11, 7, (-16), 12),
  (11, 13, (-28), 16),
  (11, 14, 16, (-12)),
  (11, 15, (-28), 16),
  (11, 16, 16, (-12)),
  (13, 1, 16, (-12)),
  (13, 3, 16, (-12)),
  (13, 4, 16, (-12)),
  (13, 7, (-16), 12),
  (13, 11, 28, (-16)),
  (13, 14, 28, (-16)),
  (13, 15, (-16), 12),
  (13, 16, 16, (-12)),
  (14, 1, (-16), 12),
  (14, 3, 16, (-12)),
  (14, 6, (-16), 12),
  (14, 7, (-16), 12),
  (14, 11, (-16), 12),
  (14, 13, (-28), 16),
  (14, 15, 16, (-12)),
  (14, 16, (-28), 16),
  (15, 3, 16, (-12)),
  (15, 4, 16, (-12)),
  (15, 6, (-16), 12),
  (15, 7, (-16), 12),
  (15, 11, 28, (-16)),
  (15, 13, 16, (-12)),
  (15, 14, (-16), 12),
  (15, 16, (-28), 16),
  (16, 1, 16, (-12)),
  (16, 3, 16, (-12)),
  (16, 4, 16, (-12)),
  (16, 6, 16, (-12)),
  (16, 11, (-16), 12),
  (16, 13, (-16), 12),
  (16, 14, 28, (-16)),
  (16, 15, 28, (-16))]

/-- The 10 linear pairs with an emptiness certificate. -/
def icoL : List (ℕ × ℕ × List (List ℕ)) := [
  (1, 15, [[0, 0, 0, 0, 0, 0, 0, 9191, 738], [1, 0, 0, 0, 0, 0, 0, 5832, 1288], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (3, 11, [[0, 0, 0, 0, 0, 0, 0, 6809, 737], [1, 0, 0, 0, 0, 0, 0, 3312, 1287], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (4, 14, [[0, 0, 0, 0, 0, 0, 0, 9191, 738], [1, 0, 0, 0, 0, 0, 0, 5832, 1288], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (6, 13, [[0, 0, 0, 0, 0, 0, 0, 6809, 737], [1, 0, 0, 0, 0, 0, 0, 3312, 1287], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (7, 16, [[0, 0, 0, 0, 0, 0, 0, 9191, 738], [1, 0, 0, 0, 0, 0, 0, 5832, 1288], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (11, 3, [[0, 0, 0, 0, 0, 0, 0, 9191, 738], [1, 0, 0, 0, 0, 0, 0, 5832, 1288], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (13, 6, [[0, 0, 0, 0, 0, 0, 0, 9191, 738], [1, 0, 0, 0, 0, 0, 0, 5832, 1288], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (14, 4, [[0, 0, 0, 0, 0, 0, 0, 6809, 737], [1, 0, 0, 0, 0, 0, 0, 3312, 1287], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (15, 1, [[0, 0, 0, 0, 0, 0, 0, 9191, 738], [1, 0, 0, 0, 0, 0, 0, 5832, 1288], [2, 0, 0, 0, 0, 0, 0, 7872, 80]]),
  (16, 7, [[0, 0, 0, 0, 0, 0, 0, 6809, 737], [1, 0, 0, 0, 0, 0, 0, 3312, 1287], [2, 0, 0, 0, 0, 0, 0, 7872, 80]])]

lemma icoS_ok : icoS.all (fun x => !isLin (icoCone x.1) (icoCone x.2.1) &&
    sOK (icoCone x.1) (icoCone x.2.1) x.2.2.1 x.2.2.2) = true := by decide +kernel

lemma icoL_ok : icoL.all (fun x => isLin (icoCone x.1) (icoCone x.2.1) &&
    certOK (icoCone x.1) (icoCone x.2.1) (decC x.2.2)) = true := by decide +kernel

lemma ico_lengths : icoS.length = 80 ∧ icoL.length = 10 := by decide +kernel

lemma ico_cover : icoPairs.all (fun p => (icoS.map (fun x => (x.1, x.2.1))).contains p ||
    (icoL.map (fun x => (x.1, x.2.1))).contains p) = true := by decide +kernel

lemma mem_icoPairs {j i : ℕ} (hj : j ∈ icoMid) (hi : i ∈ icoMid) (hji : j ≠ i) : (j, i) ∈ icoPairs := by
  simp only [icoPairs, List.mem_flatMap, List.mem_map, List.mem_filter, bne_iff_ne, ne_eq, Prod.mk.injEq]
  exact ⟨j, hj, i, ⟨hi, fun h => hji h.symm⟩, rfl, rfl⟩

/-- **Proposition 5(b)**, classification: every ordered pair of different cones off the axis is quadratic with
property (S), or linear. -/
theorem ico_classify {j i : ℕ} (hj : j ∈ icoMid) (hi : i ∈ icoMid) (hji : j ≠ i) :
    (isLin (icoCone j) (icoCone i) = false ∧ propS (icoCone j) (icoCone i)) ∨
      (isLin (icoCone j) (icoCone i) = true ∧ ∃ C, certOK (icoCone j) (icoCone i) C = true) := by
  have := List.all_eq_true.mp ico_cover _ (mem_icoPairs hj hi hji)
  simp only [Bool.or_eq_true, List.contains_iff_mem, List.mem_map] at this
  rcases this with ⟨x, hx, hxe⟩ | ⟨x, hx, hxe⟩
  · have h := List.all_eq_true.mp icoS_ok x hx
    simp only [Prod.mk.injEq] at hxe
    obtain ⟨rfl, rfl⟩ := hxe
    simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
    exact Or.inl ⟨h.1, propS_of_sOK h.2⟩
  · have h := List.all_eq_true.mp icoL_ok x hx
    simp only [Prod.mk.injEq] at hxe
    obtain ⟨rfl, rfl⟩ := hxe
    simp only [Bool.and_eq_true] at h
    exact Or.inr ⟨h.1, _, h.2⟩

/-- **Proposition 5(b).** No ray strictly inside one of the 10 cones off the axis lies in the class of a ray strictly
inside another: the interior coincidences of the icosahedron are absent. -/
theorem ico_no_coincidence {j i : ℕ} (hj : j ∈ icoMid) (hi : i ∈ icoMid) (hji : j ≠ i) {t u : ℕ × ℕ × ℕ}
    (ht : pos3 t) (hu : pos3 u) : ¬ sameDir (lin3n (icoCone j) t) (lin3n (icoCone i) u) := by
  rcases ico_classify hj hi hji with ⟨-, hS⟩ | ⟨-, C, hC⟩
  · exact propS_sound hS ht hu
  · exact cert_sound hC ht hu

end DodAngles
