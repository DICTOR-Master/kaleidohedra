# Goldberg Revisited: Lean framework, first piece

DICTO · Goldberg Revisited: Knowns and Unknowns · 5 Dec 2026 · with Claude (Anthropic).

**Purpose.** A reusable Lean 4 theorem, "a convex polytope with a checked tiling certificate tiles space by isometric
copies", so that every Goldberg space-filler can be checked the same way; instantiated on one piece only (foundation
milestone). Pass condition: the build passes with no `sorry` outside the Challenge, no `native_decide`, only the
standard axioms, and a negative control that fails.

**What is proved.**

* `GoldbergRevisited.Cert.tiles` (main theorem): for a certificate `c` (rational corners of a convex piece, `m`
  placed copies by rational rigid motions, a rational period basis, a reach, candidate normals, tetrahedra on the
  corners), if the Boolean check `c.check` is true, the copies `c.motion h k x '' c.piece` (`k < m`, `x ∈ ℤ³`) cover
  space and have pairwise disjoint interiors:

  ```lean
  theorem Cert.tiles {c : Cert} (h : c.check = true) :
      TilesByCopies c.piece (fun p : Fin c.m × (Fin 3 → ℤ) => c.motion h p.1 p.2)
  ```

  The check: motions orthogonal; normals non-zero; lattice determinant `delta > 0`; reach bound along the dual
  vectors; a separating plane (one of the normals) for every two placed copies over all lattice shifts within the
  reach; tetrahedra of each copy pairwise separated; total tetrahedron volume `= delta`. Covering: the parts of the
  translates inside a fundamental domain have total volume at least its volume, so the closed, lattice-invariant
  union has a null complement, which is open, hence empty (the method of the Grünbaum k = 10 entry, here for several
  copies and any rational lattice).
* `volume_tet_ge`: the convex hull of `a, b, c, d` has volume at least `|det(b − a, c − b, d − c)| / 6` (from six
  permuted orthoschemes covering the unit cube; Mathlib has no simplex volume, only lower bounds are needed).
* Instance, the centre pyramid of the cube (square base a face of the unit cube, apex the centre; M. Goldberg, "The
  space-filling pentahedra", J. Combin. Theory A 13 (1972) 437–443, p. 441, "exploding a cube from its center into
  six square pyramids"): `pyrCert_check : pyrCert.check = true` by `decide +kernel` (six copies, lattice `ℤ³`,
  reach 1, nine normals, two tetrahedra of volume 1/12 each: `6 · 1/6 = 1`). Hence `cubePyramid_tiles_Z3` (six
  isometries `g k`; the copies `g k` followed by the integer translations tile space) and `cubePyramid_tilesSpace`,
  stated in `Challenge.lean` (proofs `sorry`) and proved in `Solution.lean`.
* Negative controls: the top copy moved by `(1/10, 0, 0)`: `shifted_sep_fails : shiftedCert.sepOK = false`,
  every other check passes (`shifted_others_pass`, the volume included), `shifted_check_fails`. The lattice `2ℤ³`:
  `wide_vol_fails` (`volQ = 1`, `delta = 8`), every other check passes, `wide_check_fails`. The claims
  `shiftedCert.check = true` and `wideCert.check = true` are rejected by Lean (`decide +kernel` fails).

**Axioms** (`#print axioms`): `cubePyramid_tilesSpace`, `cubePyramid_tiles_Z3`, `Cert.tiles`, `pyrCert_check`,
`shifted_sep_fails`, `shifted_check_fails`, `wide_check_fails`, `volume_tet_ge`: `[propext, Classical.choice,
Quot.sound]`.

**Build.** Lean `v4.35.0-rc2`, Mathlib `v4.35.0-rc2`, on the compute host (private project `goldberg-revisited`,
not public): `lake build` (targets `GoldbergRevisited`, `Challenge`, `Solution`), clean build of the project
modules 1 min 24 s wall clock, peak memory 3.8 GB (Volume 22 s; CubePyramid 37 s, the kernel checks). Axiom check
`lake env lean checks/Axioms.lean`. Modules copied to the DICTO geometry library under `lib/GoldbergRevisited/`
(entry files under `entries/goldberg-revisited/`) and recorded in its MANIFEST.

**Not yet done.** The piece is given by its corners (convex hull); its inequality form is not used or proved. No
Palomar comparator run yet. Next pieces: the other Goldberg pentahedra of the study data.

## Families 5-II-0 and 5-III: every member tiles space (5 Dec 2026)

**Purpose.** Palomar judged single instances elementary; the first target is Goldberg's pentahedra as *families*.
Pass condition: Lean theorems for every parameter value in Goldberg's range (made exact) for 5-II-0 and 5-III, the
TRD trapezoid pyramid and the cube's centre pyramid as instances, a negative control, no `sorry` outside the
Challenge, no `native_decide`, standard axioms only. Met.

**Method.** Goldberg's own constructions, with one observation: in both families every member is the image of one
rational member under a linear map `L` that commutes with the linear parts of all of Goldberg's motions. For 5-II-0,
`L = diag(p, q, s p)` and the motions (identity, the half-turn `(x, y, z) ↦ (x, -y, 2 s p - z)`, the screw
`(x, y, z) ↦ (-x, -y, z + 2 s p)`, their product) have diagonal matrices. For 5-III, `L` is the circulant matrix with
columns `(r, s, s)`, `(s, r, s)`, `(s, s, r)`, and the motions (rotations about the 3-fold axis, three half-turns)
are permutation matrices and their negatives. Then `L ∘ g ∘ L⁻¹` is again an isometry for each motion `g` (same
linear part, translation mapped by `L`), so the checked tiling of the rational member (`Cert.tiles`) is carried to
every member. This route (b) works here only because of the commutation. The negative control below shows that it
fails for non-commuting motions.

**What is proved** (`Challenge.lean` statements with proofs `sorry`; `Solution.lean` proofs; definitions copied in
`GoldbergRevisited/FamilyStatement.lean`):

```lean
def goldberg5II0 (p q s : ℝ) : Set Space :=
  convexHull ℝ {!₂[-p, 0, -(s * p)], !₂[0, q, 0], !₂[p, 0, s * p], !₂[-p, 0, 3 * (s * p)], !₂[0, q, 2 * (s * p)]}
def goldberg5III (r s : ℝ) : Set Space :=
  convexHull ℝ {!₂[0, 0, 0], !₂[r, s, s], !₂[r + s, r + s, 2 * s], !₂[s, r, s],
    !₂[(r + 2 * s) / 2, (r + 2 * s) / 2, (r + 2 * s) / 2]}

theorem goldberg5II0_tilesSpace (p q s : ℝ) (hp : 0 < p) (hq : 0 < q) (hs : 0 < s) :
    TilesSpace (goldberg5II0 p q s)
theorem goldberg5II0_tiles_lattice (p q s : ℝ) (hp : 0 < p) (hq : 0 < q) (hs : 0 < s) :
    ∃ g : Fin 4 → Space ≃ᵃⁱ[ℝ] Space,
      TilesByCopies (goldberg5II0 p q s) (fun i : Fin 4 × (Fin 3 → ℤ) => (g i.1).trans
        (AffineIsometryEquiv.constVAdd ℝ Space
          ((i.2 0 : ℝ) • !₂[p, -q, 0] + (i.2 1 : ℝ) • !₂[p, q, 0] + (i.2 2 : ℝ) • !₂[0, 0, 4 * (s * p)])))
theorem goldberg5II0_rhombus120_tilesSpace : TilesSpace (goldberg5II0 (√3 / 6) (1 / 2) (√2 / 2))
theorem trdTrapezoidPyramid_congruent :
    ∃ g : Space ≃ᵃⁱ[ℝ] Space, g '' goldberg5II0 (√3 / 6) (1 / 2) (√2 / 2) = trdTrapezoidPyramid
theorem trdTrapezoidPyramid_tilesSpace : TilesSpace trdTrapezoidPyramid

theorem goldberg5III_tilesSpace (r s : ℝ) (h1 : r ≠ s) (h2 : r + 2 * s ≠ 0) :
    TilesSpace (goldberg5III r s)
theorem goldberg5III_tiles_lattice (r s : ℝ) (h1 : r ≠ s) (h2 : r + 2 * s ≠ 0) :
    ∃ g : Fin 6 → Space ≃ᵃⁱ[ℝ] Space,
      TilesByCopies (goldberg5III r s) (fun i : Fin 6 × (Fin 3 → ℤ) => (g i.1).trans
        (AffineIsometryEquiv.constVAdd ℝ Space
          ((i.2 0 : ℝ) • !₂[r, s, s] + (i.2 1 : ℝ) • !₂[s, r, s] + (i.2 2 : ℝ) • !₂[s, s, r])))
theorem goldberg5III_one_zero : goldberg5III 1 0 = cubePyramid
```

* Ranges. 5-II-0: `p, q` the half-diagonals of the rhombus (rhombus angle `2 arctan (q/p)`, any angle in (0°, 180°)),
  `s` the slope of the cut, all positive: every member of the family (the study's construction `c_5II(p, q, s, s p)`).
  5-III: `r ≠ s`, `r + 2 s ≠ 0`, exactly the non-degenerate rhombohedra (determinant `(r - s)² (r + 2 s)`); every
  rhombohedron is similar to one of these.
* Instances. The TRD trapezoid pyramid (corners `A (0,0,0)`, `B (1,-2,-1)`, `C (1,-2,1)`, `F (2,-1,-2)`, `G (2,-1,2)` in
  the TRD frame, put in Euclidean coordinates by `e₁ = (1/3, 0, 0)`, `e₂ = (1/6, √3/6, 0)`, `e₃ = (0, 0, √6/12)`, which
  have the frame's Gram matrix) is the image of the 5-II-0 member `p = √3/6, q = 1/2, s = √2/2` (rhombus angle 120°)
  under the rotation by 150° about `z` and a translation, with the vertex map `A→F, B→B, C→A, D→G, E→C` of finding 13.
  The cube's centre pyramid is `goldberg5III 1 0`.
* General tools (`Transfer.lean`): `tiles_map`, `Cert.tiles_conj`, `Cert.tiles_conj_lattice` (any checked certificate
  carried by any invertible linear map commuting with its motions), `tilesSpace_image`, the maps `diagL`/`circL` with
  Boolean commutation checks `Mot.diagOK`/`Mot.circOK`.
* Certificates (`decide +kernel`): `iiCert_check` (5-II-0 at `p = q = s = 1`: corners `(-1,0,-1)`, `(0,1,0)`,
  `(1,0,1)`, `(-1,0,3)`, `(0,1,2)`; four motions; periods `(1,-1,0)`, `(1,1,0)`, `(0,0,4)`; 13 normals; 2 tetrahedra
  per piece; volume `4 · 2 = 8`), `iiiCert_check` (the cube centre pyramid with Goldberg's rhombohedron motions;
  `pyrCert` of the first milestone uses quarter-turns, which do not commute with circulant maps).

**Negative controls** (`FamilyControls.lean`). (1) Perturbed cut: corner `D` moved to `(-1, 0, 7/2)`:
`iiPerturbed_fails` (separation fails, volume `26/3 ≠ 8`), `iiPerturbed_check_fails`; the claim
`iiPerturbed.check = true` is rejected (`checks/NegControlFamilyII.lean`). (2) Non-commuting motions: `pyrMots_circ_fails`
(the quarter-turn about `x` fails `circOK`), and `quarterTurn_conj_not_isometry`: for `r, s = 3, 1` and `w = (0,1,1)`,
`‖L (A w)‖² = 8` but `‖L w‖² = 36`, so `L A L⁻¹` is not an isometry and the commutation hypothesis cannot be dropped;
the claim `∀ k, (pyrMots k).circOK = true` is rejected (`checks/NegControlFamilyIII.lean`). In the same check-file setup
the true claims `iiCert.check = true` and `∀ k, (iiiMots k).circOK = true` pass, so the rejections are not an artefact.

**Axioms** (`#print axioms`, `checks/Axioms.lean`): all ten family/instance theorems above, `Cert.tiles_conj`,
`iiCert_check`, `iiiCert_check` and the four negative-control theorems: `[propext, Classical.choice, Quot.sound]`.
No `sorry` outside `Challenge.lean`, no `native_decide`.

**Build.** Clean build of all project modules (`rm -rf .lake/build; ./build.sh`): 1 min 53 s wall clock, peak memory
3.8 GB (new modules: Transfer 6.4 s, FamilyII 8.8 s, FamilyIII 10 s, FamilyTRD 6.7 s, FamilyControls 5.0 s). New
modules copied to the DICTO geometry library `lib/GoldbergRevisited/` (entry files `entries/goldberg-revisited/`,
MANIFEST updated).

**Caveat on the statement.** `TilesSpace` allows any index type and does not require non-empty interior, so a flat
(degenerate) set also satisfies it. The family theorems avoid degenerate members by their hypotheses, but the
definition itself does not exclude them. A stronger statement (locally finite, or countably many copies) would fix
this for Palomar; `Cert.tiles` already gives countably many copies (`Fin m × ℤ³`), and the `_tiles_lattice` forms state
them.

**What remains (17 entries).** Same route, immediate: 5-IV (rhombohedron cut from a 3-fold vertex: three cyclic
rotations, circulant map). Not a linear image of one member, so they need a parametric argument (several independent
z-scales, or cuts that move with a parameter): 5-I (any oblique triangular prism: an affine image of one prism, but
the half-turn about a lateral axis does not commute with a general shear), 5-II-1 (`h₀` and `s p` independent),
5-VIII-1/0, 5-IX, 5-X, 5-XI to 5-XIV (families in `a, λ, h, k, f`). No parameter: 5-V, 5-VI-0, 5-VII (single rational
certificates), 5-VI-1 (family in `k`). For the parametric families, route (c) (a certificate whose separation and
volume checks are polynomial identities in the parameters) or a two-step transfer (a commuting map for some parameters
combined with a separate certificate in the others) is the next step.

## A stricter definition of "fills space"; 5-IV, 5-V, 5-VI-0, 5-VII (5 Dec 2026)

**Purpose.** (1) DICTO: the definition used so far (`TilesByCopies`: cover + pairwise disjoint interiors, any index
type) did not exclude a flat set, and a Palomar reviewer could object. Replace it with a standard definition and
re-prove everything with it. (2) More pentahedra with the new definition. Pass condition: every earlier theorem
re-proved with the new definition, new families/instances with their own negative controls, no `sorry` outside the
Challenge, no `native_decide`, standard axioms only. Met.

**The definition** (in `Challenge.lean` and `GoldbergRevisited/Statement.lean`, word for word; the old names
`TilesByCopies`, `TilesSpace` are deleted):

```lean
def IsConvexBody (P : Set Space) : Prop :=
  IsCompact P ∧ Convex ℝ P ∧ (interior P).Nonempty

def IsTiling {ι : Type} (P : Set Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) : Prop :=
  IsConvexBody P ∧ Countable ι ∧ (⋃ i, g i '' P) = univ ∧
    (Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))) ∧
    ∀ B : Set Space, Bornology.IsBounded B → {i | (g i '' P ∩ B).Nonempty}.Finite

def FillsSpace (P : Set Space) : Prop :=
  ∃ (ι : Type) (g : ι → Space ≃ᵃⁱ[ℝ] Space), IsTiling P g
```

That is: (d) `P` compact, convex, non-empty interior; countably many isometric copies that (a) cover space, (b) have
pairwise disjoint interiors, (c) are locally finite (every bounded set meets finitely many copies).

**The certificate theorem with the new conclusion.** `Cert.tiles (h : c.check = true) : IsTiling c.piece (fun p :
Fin c.m × (Fin 3 → ℤ) => c.motion h p.1 p.2)`. The new parts: `Cert.locFinite` (a copy meeting a set of norm
`≤ R₁` has lattice vector of norm `≤ R₁ + R₂`, `R₂` bounding all placed copies, so its integer coordinates are bounded
through the dual vectors: finitely many); `Cert.isConvexBody_piece` (convex hull of finitely many points, so compact
and convex; the tetrahedron volumes add up to `delta > 0`, so some placed copy has positive volume, and a convex set
of positive volume has non-empty interior because its frontier is null, Mathlib `Convex.addHaar_frontier`; the
copy is an isometric image of the piece); countability of `Fin m × ℤ³` is automatic. Carried along: `tiles_map`
(linear equivalence: images of bounded sets under `L⁻¹` are bounded, convex bodies go to convex bodies),
`Cert.tiles_conj`, `Cert.tiles_conj_lattice`, `fillsSpace_image`.

**Re-proved with the new definition** (`Solution.lean`, statements word for word as in `Challenge.lean`):
`cubePyramid_fillsSpace`, `cubePyramid_tiles_Z3`, `goldberg5II0_fillsSpace`, `goldberg5II0_tiles_lattice`
(`p, q, s > 0`), `goldberg5II0_rhombus120_fillsSpace`, `trdTrapezoidPyramid_congruent`,
`trdTrapezoidPyramid_fillsSpace`, `goldberg5III_fillsSpace`, `goldberg5III_tiles_lattice` (`r ≠ s`,
`r + 2 s ≠ 0`), `goldberg5III_one_zero`. The proofs of the family modules did not change (they go through
`Cert.tiles_conj_lattice`); the old negative controls pass unchanged.

**New pieces** (definitions in `Challenge.lean`, copied in `FamilyStatement.lean`):

* **5-IV, every member** (`FamilyIV.lean`): `goldberg5IV r s` = convex hull of `E (0,0,0)`, `A = u+v+w`,
  `B = w+u`, `C = w`, `D = w+v` for the rhombohedron edges `u, v, w = (r,s,s), (s,r,s), (s,s,r)`.
  `goldberg5IV_fillsSpace (r s : ℝ) (h1 : r ≠ s) (h2 : r + 2 * s ≠ 0)` and `goldberg5IV_tiles_lattice` (three placed
  copies, then the lattice spanned by the rhombohedron edges). Method: certificate `ivCert` of the cube member
  (`r, s = 1, 0`: apex `0` over the face `z = 1`, the three cyclic rotations about `x = y = z`, lattice `ℤ³`, normals
  the axes and the planes `x = y`, `y = z`, `x = z`, two tetrahedra of volume 1/6 each, `3 · 2 · 1/6 = 1`), carried
  by the circulant map, as for 5-III (the cyclic permutation matrices pass `Mot.circOK`).
* **5-V** (`Penta5V.lean`): `goldberg5V` = hull of `A (-1,0,0)`, `B (-1/2,1/2,1/2)`, `C (-1/2,-1/2,1/2)`,
  `D (1,0,0)`, `E (1/2,1/2,1/2)`, `F (1/2,-1/2,1/2)` (the regular sphenoid `(-1,0,0)`, `(1,0,0)`, `(0,-1,1)`, `(0,1,1)`
  cut by `z = 1/2`). `goldberg5V_fillsSpace`. Certificate: 12 copies per period of the Sommerville No. 1 honeycomb.
* **5-VI-0** (`Penta5VI0.lean`): `goldberg5VI0` = hull of `A, B, C` as above, `D (0,0,0)`, `E (1/2,1/2,1/2)` (5-V cut by
  `x = y`). `goldberg5VI0_fillsSpace`. 24 copies per period.
* **5-VII** (`Penta5VII.lean`): `goldberg5VII` = hull of `A (-1,0,0)`, `B (-1/2,0,1/2)`, `C (-1/2,1/2,1/2)`, `D (1,0,0)`,
  `E (1/2,0,1/2)`, `F (1/2,1/2,1/2)` (5-V cut by `y = 0`). `goldberg5VII_fillsSpace`. 24 copies per period.

For 5-V, 5-VI-0, 5-VII the study's certificates (`data/pentahedra.json`) are already rational in an orthonormal
basis; no change of basis was needed. The Lean certificates are generated from them by `scripts/gen_certs.py` (Lean
project; copy in the library entry): for each piece an orthogonal rational map from the representative (Goldberg's
letters) onto it (all signed permutation matrices, integer translations); a unimodular change of the BCC lattice basis
(`(2,0,0), (0,2,0), (1,1,1)` → `(-1,-1,1), (-2,0,0), (-1,-1,-1)`, determinant 4) and lattice shifts of the copies so
that reach 1 holds (the shift along basis vector `r` changes only the `r`-th dual coordinate, so each coordinate is
reduced on its own); separating normals chosen greedily from face normals and edge cross products (30, 21, 33
normals); a fan triangulation from `A`. The script runs the same checks as `Cert.check`, in the same order, in exact
rational arithmetic, before Lean does.

**Negative controls.** 5-IV: `ivPerturbed` (apex moved to `(1/10,0,0)`): separation fails, volume still passes
(`ivPerturbed_fails`), `ivPerturbed_check_fails`. 5-V and 5-VII: corner `A` moved to `(-11/10,0,0)`; 5-VI-0: apex
`D` moved to `(0,0,-1/10)`: `g5vPerturbed_sep_fails`, `g5vi0Perturbed_sep_fails`, `g5viiPerturbed_sep_fails` and the
`_check_fails` forms. Expected-fail files `checks/NegControlFamilyIV.lean`, `checks/NegControlPenta5V.lean`,
`checks/NegControlPenta5VI0.lean`, `checks/NegControlPenta5VII.lean`: each claim `check = true` is rejected by Lean,
as are the four earlier ones (shifted, wide, perturbed 5-II-0, quarter-turns not circulant). For the definition:
`not_isTiling_of_interior_empty` (a set with empty interior is never tiled) and `flatSquare_not_fillsSpace` (the unit
square in the plane `z = 0` does not fill space), `FamilyControls.lean`.

**Axioms.** `checks/Axioms.lean`: 48 `#print axioms` (the 15 Challenge statements, the framework theorems `Cert.tiles`,
`Cert.fillsSpace`, `Cert.locFinite`, `Cert.isConvexBody_piece`, `Cert.tiles_conj`, `Cert.tiles_conj_lattice`,
`tiles_map`, `fillsSpace_image`, `volume_tet_ge`, the seven certificate checks, all negative controls): all
`[propext, Classical.choice, Quot.sound]`. No `sorry` outside `Challenge.lean`, no `native_decide`.

**Build.** Clean build (`rm -rf .lake/build`), in stages so that two large kernel checks never run at once under the
14 GB cap: framework to `FamilyIV` 1 min 7 s; `Penta5V` 31 s; `Penta5VI0` 1 min 2 s (peak 9.6 GB); `Penta5VII`
1 min 30 s (peak 12.8 GB); the rest 12 s. Total 4 min 22 s wall clock. The memory of the 24-copy checks is high;
`Cert.sepRow` / `Cert.check_of_rows` split the separation check by placed copy (peak 4.9 GB for 5-V) but lose the
kernel's sharing between rows (5-VII then exceeded 280 s), so the instances keep one evaluation. Halving the pair
loop (each unordered pair is now checked twice, `(i, j, x)` and `(j, i, -x)`) is the next saving.

**Commits.** DICTO geometry library `ab02502` (modules `lib/GoldbergRevisited/`, entry files
`entries/goldberg-revisited/` including `scripts/gen_certs.py`, MANIFEST records). Lean project on the compute host
updated in place (private, not pushed).

**Route (c), not started; design recorded.** For the families that are not linear images of one member:

1. *Parametric certificate.* Corners and translations affine in the parameters, linear parts of the motions fixed
   rational orthogonal matrices (true for 5-IX: the six face rotations and the half-turn about each face axis do not
   depend on `a`; for 5-VIII-0 the translations depend linearly on `h`, `cot θ`). `Cert.tiles` is generalised to real
   data with the Boolean checks replaced by Prop fields (the soundness proofs are already over ℝ after the casts).
   The obligations are polynomial inequalities on the parameter region (one separating normal per pair within reach,
   normals may depend on the parameters, e.g. the cut normal `(1 - a, 1, 0)` of 5-IX) and one polynomial volume
   identity (`ring`). They are discharged by generated `nlinarith` / `positivity` calls; most pairs are separated by
   an axis with parameter-free bounds.
2. *Cut route (likely shorter for most remaining entries).* Goldberg builds 5-VI-1, 5-VII, 5-VIII, 5-IX, 5-X, 5-XI and
   5-XIII as halves of pieces that already tile. Two lemmas would cover them: a split lemma (if `P` tiles, `P` is the
   union of `P₁` and `σ '' P₁` for an isometry `σ`, both inside `P`, with disjoint interiors, then `P₁` tiles: index by
   `ι × Bool`) and a clipping lemma (`convexHull S ∩ {f ≤ c}` = convex hull of the points of `S` with `f ≤ c` and
   the crossing points of the edges `[s, t]` with `f s ≤ c ≤ f t`), which gives the union property for every
   parameter at once. 5-IX would then follow from 5-III (cube member) for every `a`; 5-X from 5-IV.
3. *5-XI to 5-XIV (prism basis with √3).* A rational orthonormal copy looks possible: put the screw axis along
   `(1,1,1)`, where the 120° rotation is the cyclic permutation matrix (rational), with the base triangle
   `(1,-1,0), (0,1,-1), (-1,0,1)` in the plane `x + y + z = 0`; heights along the axis then enter as rational multiples
   of `(1,1,1)`. Not yet checked.

**What remains (13 entries).** 5-I, 5-II-1, 5-VI-1, 5-VIII-1, 5-VIII-0, 5-IX, 5-X, 5-XI, 5-XII, 5-XIII-1, 5-XIII-0,
5-XIV-1, 5-XIV-0 (all families; by route (c) or the cut route above). Proved so far, with the strict definition:
5-II-0 and 5-III and 5-IV (every member), 5-V, 5-VI-0, 5-VII, and the instances (cube centre pyramid, TRD trapezoid
pyramid). No Palomar comparator run yet.
