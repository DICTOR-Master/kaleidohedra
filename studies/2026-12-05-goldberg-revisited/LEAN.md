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
  5-III: `r ≠ s`, `r + 2 s ≠ 0`, exactly the non-degenerate members (determinant `(r - s)² (r + 2 s)`). The edges
  `(r, s, s)`, `(s, r, s)`, `(s, s, r)` have equal lengths and equal pairwise dot products `2 r s + s²`: these are the
  rhombohedra with threefold symmetry about a body diagonal (trigonal), and every trigonal rhombohedron is similar to
  one of them (the face-angle cosine `(2 r s + s²) / (r² + 2 s²)` takes every value in `(-1/2, 1)`).
* Instances. The TRD trapezoid pyramid (corners `A (0,0,0)`, `B (1,-2,-1)`, `C (1,-2,1)`, `F (2,-1,-2)`, `G (2,-1,2)` in
  the TRD frame, put in Euclidean coordinates by `e₁ = (1/3, 0, 0)`, `e₂ = (1/6, √3/6, 0)`, `e₃ = (0, 0, √6/12)`, which
  have the frame's Gram matrix) is the image of the 5-II-0 member `p = √3/6, q = 1/2, s = √2/2` (rhombus angle 120°)
  under the rotation by 150° about `z` and a translation, with the vertex map `A→F, B→B, C→A, D→G, E→C` of finding 13.
  The cube's centre pyramid is `goldberg5III 1 0`.
* General tools (`Transfer.lean`): `tiles_map`, `Cert.tiles_conj`, `Cert.tiles_conj_lattice` (any checked certificate
  carried by any invertible linear map commuting with the linear parts of its motions; the conjugated motions keep
  those orthogonal parts and their translations, lattice shifts included, are carried through the map; full affine
  motions need not commute: for 5-II-0 at `p = q = 1`, `s = 2` the half-turn's translation `(0, 0, 2)` becomes
  `(0, 0, 4)`), `tilesSpace_image`, the maps `diagL`/`circL` with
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

## The remaining thirteen pentahedra: every member fills space (5 Dec 2026)

**Purpose.** Finish Part I (pentahedra) in Lean: `FillsSpace` (the strict definition above, unchanged) for every member
of 5-I, 5-II-1, 5-VI-1, 5-VIII-1, 5-VIII-0, 5-IX, 5-X, 5-XI, 5-XII, 5-XIII-1, 5-XIII-0, 5-XIV-1, 5-XIV-0. Pass
condition: each stated in `Challenge.lean` and proved in `Solution.lean` with identical statements, standard axioms
only, no `sorry` outside the Challenge, no `native_decide`, a negative control for the new certificate and for each
new general lemma, clean full build. Met: all thirteen are proved. With the earlier six, all 19 entries of Goldberg's
Table II (1972, 1974) now fill space in Lean, every family for every member in Goldberg's range.

**Method: the cut route, with one new observation.** Every one of the thirteen pieces except 5-XI is a *truncated
triangular prism*: three parallel lateral edges (5-I to 5-X: along `x`, `y`, `z` or `(1, -1, 1)`; 5-XII to 5-XIV:
the vertical edges of Goldberg's equilateral prism column), one of them of length zero for the trapezoidal pyramids.
Writing `tp O d u v` for the convex hull of `O i + u i • d` and `O i + v i • d` (triangle `O`, lateral direction `d`,
lower and upper heights `u`, `v`), all of Goldberg's cuts become statements about heights, for every parameter at
once. 5-XI (Goldberg's "truncated pyramid") is not of this form; it is handled by a clipping lemma.

General results (`GoldbergRevisited/Split.lean`, `GoldbergRevisited/TruncPrism.lean`):

* `fillsSpace_of_split` (**split lemma**): `FillsSpace Q`, `Q = ⋃ j < n, τ j '' P` with every `τ j '' P ⊆ Q`, the
  `τ j '' P` with pairwise disjoint interiors, `P` compact convex ⟹ `FillsSpace P` (copies indexed by `ι × Fin n`;
  `P` has non-empty interior because a closed convex set with empty interior is null, so `Q` would be null).
  `fillsSpace_of_split2` is the case `n = 2`.
* `clip_subset` (**clipping lemma**): for a linear `f`, `f ≤ c` on `S`, `f > c` on `T`, a convex `K` containing `S`
  and the crossing points of all segments `[s, t]` with the plane `f = c`: `convexHull (S ∪ T) ∩ {f ≤ c} ⊆ K`
  (crossing points of convex combinations are convex combinations of crossing points: central projection).
  `cross_eq_of` identifies a crossing point from an explicit point of the segment.
* `fr_mem_tp`, `tp_sub`: `tp O d u v` (`u ≤ v`) is exactly the set of points `O₀ + a (O₁ - O₀) + b (O₂ - O₀) + t d`
  with `a, b ≥ 0`, `a + b ≤ 1` and `t` between the two height planes (no invertibility needed).
  `tp_slice`: `tp O d u w = tp O d u v ∪ tp O d v w` for `u ≤ v ≤ w`. `tp_disjoint`: for a non-degenerate frame
  (`det(O₁ - O₀, O₂ - O₀, d) ≠ 0`) and `u ≤ v ≤ v' ≤ w`, `tp O d u v` and `tp O d v' w` have disjoint interiors.
  `image_tp`: an isometry that permutes the lateral lines carries a `tp` to a `tp`.
* `tp_prism_fillsSpace`: a prism with parallel ends, `tp O d u (u + T)` (`T ≠ 0`, non-degenerate frame), fills space.
  Certificate `prismCert` (`decide +kernel`): the standard prism `0, e₁, e₂, e₃, e₁ + e₃, e₂ + e₃` and its point
  reflection in `(1/2, 1/2, 1/2)` fill the unit cube (lattice `ℤ³`, reach 1, six normals, three tetrahedra of volume
  1/6 per prism); `-I` commutes with every linear map (`Mot.scalOK`), so `Cert.tiles_conj` carries the tiling to
  every prism (Goldberg's n = 2 for 5-I).
* `tp_split_fillsSpace` (lower half of a `tp` that fills space, exchanged with the upper half by an isometry) and
  `tp_stack3_fillsSpace` (three congruent `tp` stacked by one screw).
* `isoR A h t`: the isometry `z ↦ t + A z` for a real matrix with orthonormal columns (used for the screws and
  half-turns of the equilateral column, whose entries involve `√3`).

**What is proved** (`Challenge.lean` statements, proofs `sorry`; `Solution.lean` proofs; definitions copied word for
word in `GoldbergRevisited/PentaStatement.lean`; the 1974 pieces in the column over `O₁ = (0, 0)`, `O₂ = (1, 0)`,
`O₃ = (1/2, √3/2)`):

```lean
theorem goldberg5I_fillsSpace (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (hb : b₁ ≠ 0) (hc : c₂ ≠ 0) (hd : d₃ ≠ 0) :
    FillsSpace (goldberg5I b₁ c₁ c₂ d₁ d₂ d₃)
theorem goldberg5II1_fillsSpace (p q s h₀ : ℝ) (hp : 0 < p) (hq : 0 < q) (hs : 0 < s) (hu : s * p < h₀) :
    FillsSpace (goldberg5II1 p q s h₀)
theorem goldberg5VI1_fillsSpace (k : ℝ) (hk0 : 0 < k) (hk1 : k < 1) : FillsSpace (goldberg5VI1 k)
theorem goldberg5VIII1_fillsSpace (h c W : ℝ) (hh : 0 < h) (hc : 0 < c) (hW : 3 * (h * c) < W) :
    FillsSpace (goldberg5VIII1 h c W)
theorem goldberg5VIII0_fillsSpace (h c : ℝ) (hh : 0 < h) (hc : 0 < c) : FillsSpace (goldberg5VIII0 h c)
theorem goldberg5IX_fillsSpace (a : ℝ) (ha0 : 0 < a) (ha2 : a < 2) : FillsSpace (goldberg5IX a)
theorem goldberg5X_fillsSpace (t : ℝ) (ht0 : 0 < t) (ht1 : t < 1) : FillsSpace (goldberg5X t)
theorem goldberg5XI_fillsSpace (a l : ℝ) (ha : 0 < a) (hl0 : 0 < l) (hl1 : l < 1) :
    FillsSpace (goldberg5XI a l)
theorem goldberg5XII_fillsSpace (a h : ℝ) (ha : 0 < a) (hh : 0 < h) : FillsSpace (goldberg5XII a h)
theorem goldberg5XIII1_fillsSpace (a h k : ℝ) (ha : 0 < a) (hh : 0 < h) (hk0 : 0 < k) (hkh : k < h) :
    FillsSpace (goldberg5XIII1 a h k)
theorem goldberg5XIII0_fillsSpace (a h : ℝ) (ha : 0 < a) (hh : 0 < h) : FillsSpace (goldberg5XIII0 a h)
theorem goldberg5XIV1_fillsSpace (p q f : ℝ) (hp : 0 < p) (hq : 0 < q) (hf : 0 < f) :
    FillsSpace (goldberg5XIV1 p q f)
theorem goldberg5XIV0_fillsSpace (p q : ℝ) (hp : 0 < p) (hq : 0 < q) : FillsSpace (goldberg5XIV0 p q)
```

The pieces (corners as in `scripts/pentahedra.py`, Euclidean coordinates; `c = cot θ` for 5-VIII):

* `goldberg5I b₁ c₁ c₂ d₁ d₂ d₃` = hull of `0, (b₁,0,0), (c₁,c₂,0), (d₁,d₂,d₃), (b₁+d₁,d₂,d₃), (c₁+d₁,c₂+d₂,d₃)`
  (every triangular prism up to congruence). Proof: `tp_prism_fillsSpace` directly (`g5I_fillsSpace`).
* `goldberg5II1 p q s h₀` = hull of `(-p,0,-sp), (0,q,0), (p,0,sp), (-p,0,2h₀+sp), (0,q,2h₀), (p,0,2h₀-sp)`. It is
  `tp` over the half-rhombus (lateral direction `z`) between `(-sp, 0, sp)` and `(2h₀+sp, 2h₀, 2h₀-sp)`; the
  half-turn `(x,y,z) ↦ (-x, y, 4h₀ - z)` (Goldberg's half-turn followed by his screw) carries it onto `tp` between
  the second heights and the first raised by `4h₀`, a prism with parallel ends (`g5II1_fillsSpace`; works for
  `0 ≤ sp ≤ h₀`, so 5-II-0 is covered again).
* `goldberg5VIII1 h c W` = hull of `0, (0,h,0), (hc,0,h), (W/2-hc/2,0,0), (W/2+hc/2,h,0), (W/2-hc/2,0,h)`;
  `goldberg5VIII0 h c` (W = 3hc) = hull of `0, (0,h,0), (hc,0,h), (hc,0,0), (2hc,h,0)`. `tp` over `0, (0,h,0),
  (0,0,h)` along `x` between `(0, 0, hc)` and `(x₀, x₀+hc, x₀)`, `x₀ = W/2 - hc/2`; the glide reflection
  `(x,y,z) ↦ (x + x₀, z, y)` stacks a second copy above it, and the two form a prism with parallel ends
  (`tp8_fillsSpace`, `0 ≤ hc`, `3hc ≤ W`, `hc < W`). The tiling found here uses mirror copies; Goldberg's own tiling
  by eight directly congruent copies (study certificate) is not formalised.
* `goldberg5IX a` = hull of `(-1,1-a,-1), (1,a-1,-1), 0, (-1,-1,-1), (1,-1,-1)`: the lower half of the cube's centre
  pyramid (5-III at `r, s = 2, 0`, translated), cut at the heights `(2-a, a, 0)` along `y`; the half-turn about the
  `z`-axis exchanges the halves (`g5IX_fillsSpace`, `0 ≤ a ≤ 2`).
* `goldberg5X t` = hull of `(1-t,1+t,1-t), (1+t,1-t,t-1), 0, (0,2,0), (1,1,-1)`: half of 5-IV at `r, s = -1, 1`
  (lateral direction `(1,-1,1)`), exchanged by the half-turn about the altitude `(1,1,0)` (`g5X_fillsSpace`,
  `0 ≤ t ≤ 1`).
* `goldberg5VI1 k` = hull of `(-1,0,0), (-1/2,1/2,1/2), (-1/2,-1/2,1/2), 0, (k/2,1/2,1/2), (-k/2,-1/2,1/2)`: half of
  5-V (`tp` along `x` between `0` and `(2, 1, 1)`, cut at `(1, (1+k)/2, (1-k)/2)`), exchanged by the half-turn about
  the `z`-axis (`g5VI1_fillsSpace`, `-1 ≤ k ≤ 1`).
* `goldberg5XII a h` = hull of `(O₁,0), (O₂,a), (O₃,2a), (O₁,3a+h), (O₂,a+h), (O₃,2a+h)`: three copies stacked by
  the 120-degree screw `O₁ → O₂ → O₃` with rise `a + h` form a prism with parallel ends (`tp12_fillsSpace`,
  `a, h ≥ 0`, `a + h > 0`; `h = 0` is the family-1 tetrahedron).
* `goldberg5XIII1 a h k` = hull of `(O₁,0), (O₂,a), (O₃,2a), (O₁,(3a+h)/2), (O₂,a+h-k), (O₃,2a+k)`;
  `goldberg5XIII0 a h` (k = 0) = hull of the same with the last corner dropped (it equals `(O₃, 2a)`). 5-XII is
  sliced at these heights; the half-turn about Goldberg's axis Y-Y exchanges the parts (`tp13_fillsSpace`,
  `0 ≤ k ≤ h`).
* `goldberg5XIV1 p q f` = hull of `(O₁,0), (O₂,p), (O₃,p+q), (O₁,2p+q+f), (O₂,2p+2q+f), (O₃,p+q+f)`;
  `goldberg5XIV0 p q` (f = 0) = the five distinct corners. Three copies stacked by the screw `O₁ → O₃ → O₂` with
  rise `p + q + f` (`tp14_fillsSpace`).
* `goldberg5XI a l` = hull of `A (0,0,0)`, `B = (1-l)·C'`, `C (0,0,3a/2)`, `D (1,0,a)`, `E (3/4,√3/4,3a/2)`,
  `F (1-l,0,a+2al)` with `C' = (1/2,√3/2,2a)`, `D' = (0,0,3a)`. The cut plane is `N · z = 3a(1-l)/4`,
  `N = (κ, -√3 κ, (1-l)/2)`, `κ = a(1/4 - l)`; `A, D` lie on one side, `C', D'` on the other, and the four edges cross
  it at `B, C, E, F` (checked by hand and in Lean: `f(A) = 0`, `f(D) = 3a/4 - 3al/2`, `f(C') = 3a/4`,
  `f(D') = 3a(1-l)/2`). The clipping lemma gives tetrahedron ∩ {f ≤ c} ⊆ piece; the half-turn about X-X (height
  `3a/2`) maps the tetrahedron to itself and reverses `f - c` (`g5XI_fillsSpace`).

The statements use Goldberg's open ranges (the study's positive parameters); nothing is stated at the ends. What the
convex hull is at each closed end is computed exactly in `scripts/closed_ends.py` (output `data/closed-ends.txt`)
and tabulated in the section of 6 Dec below: some ends lose dimension, some are other entries, some tetrahedra, and
some are pentahedra not identified with another entry.

**Negative controls** (`GoldbergRevisited/PentaControls.lean`). Certificate: `prismPerturbed` (corner `e₃` moved to
`(0,0,11/10)`): `prismPerturbed_sep_fails`, `prismPerturbed_check_fails`. Split lemma, disjointness hypothesis:
`split_dup_not_tiling` (cutting each copy of a tiling into two equal "pieces", `τ = ![id, id]`, never gives a tiling).
Clipping lemma, crossing hypothesis: `clip_needs_crossings` (`S = {0}`, `T = {(2,0,0)}`, `f = x`, `c = 1`,
`K = {0}`: the conclusion fails at `(1,0,0)`). Slicing lemma, order hypothesis: `tp_slice_needs_order` (heights
`0, 2, 1`: the corner `(0,0,2)` is in the union but not in `tp` between `0` and `1`). Expected-fail files, each
rejected by Lean: `checks/NegControlPrism.lean` (`prismPerturbed.check = true`), `checks/NegControlClip.lean` (the
clipping lemma applied with `K = {0}`: the crossing obligation fails), `checks/NegControlSlice.lean` (the slicing
lemma with `2 ≤ 1`), `checks/NegControlPenta5IX.lean` (the 5-IX proof at `a = 3`). The four earlier expected-fail
files still fail. The statement comparison (`entries/goldberg-revisited/scripts/compare_statements.py` in the
library: every Challenge theorem word for word in Solution, every Challenge definition word for word in the
statement modules) gives `theorems 28 definitions 25 FINAL ok`, and reports `FINAL FAIL` when one hypothesis of
`goldberg5VI1_fillsSpace` or one corner of `goldberg5VI1` is altered.

**Axioms.** `checks/Axioms.lean`: 80 `#print axioms` (the 28 Challenge statements, the framework theorems including
`fillsSpace_of_split`, `fillsSpace_of_split2`, `disjoint_interior_of_sides`, `clip_subset`, `cross_eq_of`,
`fr_mem_tp`, `tp_sub`, `tp_slice`, `tp_disjoint`, `image_tp`, `tp_prism_fillsSpace`, `tp_split_fillsSpace`,
`tp_stack3_fillsSpace`, the eight certificate checks including `prismCert_check`, all negative controls): every one
`[propext, Classical.choice, Quot.sound]`. No `sorry` outside `Challenge.lean` (28 `sorry` warnings, all there), no
`native_decide`.

**Build.** Clean build (`rm -rf .lake/build`), staged so that two large kernel checks never run together under the
14 GB cap: framework to `FamilyIV` 1 min 9 s (3.8 GB); `Penta5V` 31 s (6.4 GB); the new modules (`Split`,
`TruncPrism`, `PentaStatement`, `PentaCuts`, `PentaPrisms`, `PentaColumns`, `PentaControls`) 33 s (3.6 GB);
`Penta5VI0` 1 min 2 s (9.6 GB); `Penta5VII` 1 min 30 s (12.9 GB); the rest (`Challenge`, `Solution`, remaining
modules) 12 s (3.1 GB). Total 4 min 57 s wall clock, peak 12.9 GB (unchanged: 5-VII). The new modules use no large
kernel computation (the prism certificate is small); the cuts are proved symbolically.

**Commits.** DICTO geometry library `2e427e2` (new modules `lib/GoldbergRevisited/Split.lean`, `TruncPrism.lean`,
`PentaStatement.lean`, `PentaCuts.lean`, `PentaPrisms.lean`, `PentaColumns.lean`, `PentaControls.lean`; entry files
`Challenge.lean`, `Solution.lean`, `checks/`, `scripts/compare_statements.py`; MANIFEST records). The library has no
remote; committed only. Lean project on the compute host updated in place (private).

**What remains.** For Part I nothing on `FillsSpace`: all 19 entries are proved for every member. Not done:
Goldberg's direct-copy tilings where ours use mirror copies (the prism lemma uses the point reflection, so every
tiling built on it, 5-I, 5-II-1, 5-VIII, 5-XI to 5-XIV, contains mirror copies, and 5-VIII also through the glide
reflection; `FillsSpace` allows all isometries, so the theorems stand, but "tiles with directly congruent copies
only", true by the study's certificates, is not stated in Lean); his n and p counts as Lean statements; the Dehn
invariants in Lean; no Palomar comparator run.

## Palomar comparator: one definitions module (6 Dec 2026)

**What failed.** Palomar's comparator (`lake comparator` with the toolchain's kernels, `scripts/verify-comparator.sh`
copied from the Heptahedra entry) rejected the Part I entry: `Const does not match between challenge and target
'GoldbergRevisited.goldberg5XIV0'`. The negative copy (5-IX hypothesis `a < 2` changed to `a < 3`) was rejected too,
as it must be.

**Why.** The definitions read word for word the same in `Challenge.lean` and in the library (the statement
comparison passed), but their constants differed. Lean abstracts proof terms inside a definition into auxiliary
constants named after the first definition of the file that needs one, and reuses them for later definitions of the
same file. In `Challenge.lean` all 26 definitions are in one file, and the shared helper is
`GoldbergRevisited.intShift._proof_1`; the library spread the same definitions over `Statement.lean`,
`FamilyStatement.lean` and `PentaStatement.lean`, so `PentaStatement.lean` made its own `goldberg5I._proof_1`.
Seen with `set_option pp.all true` and `#print` of each definition in both contexts.

**Fix.** One library module, `GoldbergRevisited/Statement.lean`, holds the whole definitions block of
`Challenge.lean` (from `namespace` to `-- END DEFINITIONS`) verbatim, in the same order, under the same header
(`module`, `public import Mathlib`, `@[expose] public section`) and the same `open Set`. `FamilyStatement.lean` and
`PentaStatement.lean` are deleted; `FamilyII.lean` and `PentaCuts.lean` import `Statement` instead. No theorem name
or statement changed. Check: `pp.all` printing of all 26 definitions and of every `_proof_` helper constant gives
identical output in the library and in `Challenge` (6,415 lines each; helpers `intShift._proof_1`,
`goldberg5II0._proof_1`, `trdTrapezoidPyramid._proof_1`, `trdTrapezoidPyramid._proof_2`, `goldberg5XI._proof_1`
in both).

**Guard.** `scripts/compare_statements.py` now fails unless the definitions block of `Challenge.lean` occurs verbatim
in `Statement.lean` and no other library module defines one of its names (on the old three-module layout it reports
`FINAL FAIL (41)`; on the new one `theorems 28 definitions 25 FINAL ok`). The entry README says that
`verify-comparator.sh` is the acceptance test.

**Build.** Staged rebuild under the 14 GB cap, one module at a time: all modules exit 0; `Penta5V` 32 s (6.4 GB),
`Penta5VI0` 1 min 4 s (9.6 GB), `Penta5VII` 1 min 34 s (12.8 GB), every other module under 30 s (at most 3.8 GB).
`check-lean-sources.py` passes. `checks/Axioms.lean`: 80 results, all `[propext, Classical.choice, Quot.sound]`;
the twelve expected-fail control files are still rejected by Lean.

**Gate result** (job `gbgateA4`, 9 min 1 s in all). Entry: `lake comparator` exit 0, 7 min 58 s; con-ron accepts
(44,876 declarations), nanoda accepts, Lean's default kernel accepts: "Your solution is okay!". Negative copy:
rejected in 1 min 0 s with `Challenge and solution theorem statement do not match:
'GoldbergRevisited.goldberg5IX_fillsSpace'`, its only change. Largest single process 0.84 GB resident.

**Commits.** DICTO geometry library `fbd88c9` (`lib/GoldbergRevisited/Statement.lean` with all definitions,
`FamilyStatement.lean` and `PentaStatement.lean` removed, the two imports, the stricter `compare_statements.py`,
MANIFEST records; no remote, committed only). Lean project on the compute host updated in place (private). No
Palomar submission.

## Documentation and metadata: closed ends, trigonal rhombohedra, linear parts, Goldberg as source (6 Dec 2026)

**Purpose.** Palomar's automated review of the entry passed the mechanical verification and asked for four
documentation and metadata fixes, with no change to any statement or definition. Pass condition: every claim in
the entry files exactly what the Lean proves; the statements and the definitions block unchanged
(`compare_statements.py` FINAL ok); the full preflight on a fresh clone FINAL ok. Met.

1. **Closed ends.** The theorems are stated on Goldberg's open ranges and nothing is stated at the ends. Exact
   computation (`scripts/closed_ends.py`, sympy, each end at two parameter points; output `data/closed-ends.txt`,
   `FINAL ok`) of the convex hull of the corners at each single closed end (other parameters inside their ranges):

   | Hull at the end | Ends |
   |---|---|
   | lower-dimensional (empty interior, not a convex body) | 5-I `b₁ = 0`, `c₂ = 0`, `d₃ = 0` (dim 2); 5-II-1 `p = 0`, `q = 0` (2); 5-II-0 `p = 0` (1), `q = 0`, `s = 0` (2); 5-III and 5-IV `r = s` (1), `r + 2s = 0` (2); 5-VIII-1 `h = 0` (1); 5-VIII-0 `h = 0` (0), `c = 0` (2); 5-XI `a = 0` (2) |
   | another entry (same corners) | 5-II-1 `h₀ = sp` = 5-II-0; 5-VI-1 `k = 1` = 5-VI-0; 5-VIII-1 `W = 3hc` = 5-VIII-0; 5-XIII-1 `k = 0` = 5-XIII-0; 5-XIV-1 `f = 0` = 5-XIV-0 |
   | triangular prism (5-I) | 5-II-1 `s = 0`; 5-VIII-1 `c = 0`; 5-XII `a = 0` |
   | tetrahedron | 5-IX `a = 0`, `a = 2`; 5-X `t = 0`, `t = 1`; 5-XI `l = 0`, `l = 1`; 5-XII `h = 0`; 5-XIII-1 `h = 0` (then `k = 0`); 5-XIII-0 `h = 0` |
   | 3-dimensional pentahedron, not identified with another entry | 5-VI-1 `k = 0` (truncated prism: 5-V halved by its mirror plane `x = 0`); 5-XIII-1 `a = 0` (truncated prism), `k = h` (pyramid; not congruent to 5-XIII-0 at the same `a, h`, corner matching); 5-XIII-0 `a = 0`; 5-XIV-1 `p = 0`, `q = 0` (truncated prisms); 5-XIV-0 `p = 0`, `q = 0` (pyramids) |

   So the sentence "the lemmas also hold at the closed ends, which are other entries or tetrahedra" was wrong on
   both counts (some ends are flat; some are pentahedra that are not other entries) and is replaced by this table in
   `formalization.yaml` (fidelity) and a pointer in the README.
2. **Sources.** Goldberg 1972 and 1974 are `formalizes` (schema v0.4), `author_endorsement: n/a`: their Table II
   constructions supply the pieces and the proof routes, and Theorem 1 of #129 is his claim stated for every member
   and proved; Corollary 3 (TRD pyramid) is #129's own. #129 stays `formalizes`; the entry is source-based.
3. **5-III and 5-IV are trigonal.** The edges `(r,s,s)`, `(s,r,s)`, `(s,s,r)` have equal lengths and equal pairwise dot
   products `2rs + s²`: threefold symmetry about the body diagonal. Docs and docstrings (Challenge, Solution,
   Statement module header) say so and describe the tilings (six face pyramids from the centre; three pyramids from a
   3-fold vertex placed by the rotations about the diagonal; lattice of the edges). Definitions block unchanged.
4. **Linear parts.** The transfer map commutes with the linear parts of the motions, not with the motions:
   5-II-0 at `p = q = 1`, `s = 2`, the half-turn's translation `(0, 0, 2)` becomes `(0, 0, 4)` under `diag(1, 1, 2)`.
   README, formalization.yaml, the Solution proof note, `Transfer.lean` title and the `FamilyII/III/IV` docstrings
   say: conjugation keeps the orthogonal linear parts and carries the translation vectors, lattice shifts included,
   through the map.

CI: the build and comparator jobs got the same swap (16 GB) and memory-overcommit step as the docs job (the l20 entry's
fix), after "hosted runner lost communication" on the 13 GB certificate modules.

**Commit and preflight.** Entry repository as one fresh commit `b26dbaf1264a202f2b1e7da74c2963669d2d97a6` (no other
history), force-pushed to `github.com/DICTOR-Master/goldberg-revisited-lean` main on DICTO's word. Preflight
(job `palomar-goldberg-preflight2`, fresh clone of the commit): source rules ok; clean build 2 min 46 s, peak
12.8 GB; 0 `sorry`/`native_decide` in proofs; 28 compared theorems, 28 Challenge sorries, Challenge 348 lines; 28
theorems with `propext`, `Classical.choice`, `Quot.sound` only; one definitions block FINAL ok; comparator 7 min 34 s
(0.84 GB): con-ron (44,876 declarations), nanoda and Lean's kernel accept, "Your solution is okay!"; metadata parses;
git clean; negative copy (5-IX `a < 2` → `a < 3`) rejected (`theorem statement do not match:
'GoldbergRevisited.goldberg5IX_fillsSpace'`); FINAL ok. Library mirror: the same docstring files copied into
`lib/GoldbergRevisited/` and `entries/goldberg-revisited/` (statement check FINAL ok; not committed).

**#129 v2.** The paper's Table 2 (row 5-III and the caption on closed ranges) and Contributions (5) carry the same
overstatements; corrections listed for the next version (not republished).

## Part II, the hexahedra: milestone 1, 17 of 26 entries fill space for every member (8 Dec 2026)

**Purpose.** Start Goldberg Part II (the space-filling hexahedra, DICTO approved 8 Dec 2026; same route as Part I:
Lean, comparator gate, paper, Palomar). Milestone 1: `FillsSpace` (Part I's strict definition, unchanged) for every
hexahedron family whose certificate is exact in the study (section "Hexahedra" of the README, `data/hexahedra.json`),
every member of each family, in a new module set of the Part I library, without breaking Part I. Pass condition: no
`sorry`, no `native_decide`, standard axioms only, a negative control for the new certificate and for each new
general lemma, clean full build, peak memory per module modest. Met for 17 entries; 9 are pending (below).

**Method: three routes.** (1) *Single certificates* (rational, no parameter): Part I's `Cert` checked by
`decide +kernel`; the large ones (24 copies) split into a rest, the reach by directions and the separation row by row
(`Cert.check_of_parts`, `Cert.reachOK_of`, soundness from Part I's `check_of_rows`), each in its own module
`HexaCert*.lean` that does not import the statements, so edits there never re-run the kernel checks. (2) *Linear
transfer* (Part I's `Cert.tiles_conj`): a family that is the image of one rational member under a linear map
commuting with the linear parts of the certificate's motions: `diag(p, q, s p)` for 6-II-0 (diagonal motions),
the circulant map for 6-VII and 6-XXI (cyclic permutation matrices and their negatives; the stretch of 6-XXI along
`x = y = z` is the circulant map with `r = (lam + 2)/3`, `s = (lam - 1)/3`), and a new commutation check
`Mot.yBlockOK` (`diag(1, lam, 1)` commutes with motions that keep the `y`-axis and the `xz`-plane) for our 6-XX-0.
The certificates are generated by `scripts/hexa_certs.py` from the study data (the study representative carried to
the base member by the inverse map), which simulates `Cert.check` exactly first. (3) *Truncated prisms over any
polygon* (new, `HexaPrism.lean`): `pr B d c w c' w'`, the points `b + t d` with `b ∈ hull B` and
`c + ⟪w, b⟫ ≤ t ≤ c' + ⟪w', b⟫`; `pr_eq_hull` (it is the hull of the lifted corners: the lift is an affine map, and a
point between the two lifts lies on their segment), `pr_slice`, `pr_disjoint` (base in a plane `⟪ν, b⟫ = 0`,
`⟪ν, d⟫ ≠ 0`: the two parts lie on the two sides of the plane `⟪N, z⟫ = c₁`, `N = ((1 + ⟪w₁, d⟫)/⟪ν, d⟫) ν - w₁`,
`⟪N, d⟫ = 1`), `pr_stack2_fillsSpace` (Part I's split lemma for two stacked pieces), and
`parallelepiped_fillsSpace` (the unit cube certificate `cubeCert`, one copy and the identity, carried by any
invertible linear map). Goldberg's constructions of §3 then become: the piece and its image under a screw or a
point reflection form a prism with parallel ends over a parallelogram, which is a parallelepiped.

**What is proved** (definitions in `GoldbergRevisited/HexaStatement.lean`, one module, corners as in the study):

| entry | theorem | hypotheses (every member) | route |
|---|---|---|---|
| 6-II-0 | `goldberg6II0_fillsSpace p q s` | `p, q, s > 0` | transfer `diag(p, q, s p)`, certificate `hii_0Cert` (2 copies) |
| 6-II-1 | `goldberg6II1_fillsSpace p q s h` | `p, q, s > 0`, `2 s p < h` | prism over the rhombus; half-turn about `z` with advance `h`; two form a parallelepiped |
| 6-III-1 | `goldberg6III1_fillsSpace X x₀ H m k` | `0 < x₀ < X`, `H, m > 0`, `0 ≤ k`, `k m < x₀` | prism along `x` over the rectangle; half-turn about `z` exchanges the halves of the trapezoidal prism; its point reflection in the midpoint of a slanted face completes a parallelepiped |
| 6-III-0 | `goldberg6III0_fillsSpace X x₀ H m` | `0 < x₀ < X`, `H, m > 0` | = 6-III-1 at `k = x₀/m` |
| 6-IV-1 | `goldberg6IV1_fillsSpace α β t` | `|α + β| + |α - β| < t` | the twist (quarter-turn about `z`, advance `t`) stacks two into the 6-V-1 piece |
| 6-IV-0 | `goldberg6IV0_fillsSpace α β` | `0 < β < α` | = 6-IV-1 at `t = 2 α` |
| 6-V-1 | `goldberg6V1_fillsSpace α β t` | `|α| + |β| < t` | half-turn about `z` with advance `2 t`; two form a parallelepiped |
| 6-V-0 | `goldberg6V0_fillsSpace α β` | `α, β > 0` | = 6-V-1 at `t = α + β` |
| 6-VI | `goldberg6VI_fillsSpace` | none | certificate `hviCert` (4 copies, lattice `2ℤ³`) |
| 6-VII | `goldberg6VII_fillsSpace r s` | `r ≠ s`, `r + 2 s ≠ 0` (every trigonal rhombohedron) | transfer by the circulant map, base the cube (`hviiCert`, 6 copies) |
| 6-IX | `goldberg6IX_fillsSpace` | none | certificate `hixCert` (12 copies), in parts |
| 6-XII | `goldberg6XII_fillsSpace` | none | certificate `hxiiCert` (24 copies, BCC lattice), in parts |
| 6-XIII | `goldberg6XIII_fillsSpace` | none | certificate `hxiiiCert` (24 copies, FCC lattice), in parts |
| 6-XVI | `goldberg6XVI_fillsSpace` | none | certificate `hxviCert` (12 clams per BCC period), in parts |
| 6-XX | `goldberg6XX_fillsSpace` | none | certificate `hxxCert` (8 copies, Sommerville No. 1 honeycomb) |
| 6-XX-0 (**ours**) | `goldberg6XX0_fillsSpace lam` | `lam > 0` | transfer `diag(1, lam, 1)` of `hxxCert` (`yBlockOK`); our reconstruction, not Goldberg's |
| 6-XXI | `goldberg6XXI_fillsSpace lam` | `lam > 0` | transfer by the stretch along `x = y = z`, base the seven-cube cluster (`hxxiCert`, 3 copies, lattice `(1,0,3)`, `(0,1,5)`, `(0,0,7)`) |

Ranges are Goldberg's open ranges where he gives them (6-II-1 `h > 2 s p`; 6-III-1 `k < x₀/m`; 6-IV-1
`t > |α + β| + |α - β|`; 6-IV-0 `α > β > 0`; 6-V-1 `t > |α| + |β|`); the proofs (`g6V_core`, `g6IV_core`,
`g6III_half`) hold on the closed ranges, which is how the 11-edge members follow from the 12-edge ones.
6-XX-0-s is 6-XX (`lam = 1`). Part I's modules and statements are unchanged.

**Negative controls** (`GoldbergRevisited/HexaControls.lean`). Certificate: `hviPerturbed` (the vertex `(1, 1, 1)`
of 6-VI moved to `(11/10, 1, 1)`, outside the cube): `hviPerturbed_sep_fails`, `hviPerturbed_check_fails`, and
`hviPerturbed_row0_fails` (the row split sees it); moving the centre to `(1/10, 0, 0)` instead leaves gaps, the
separation passes and only the volume fails (116/15 against 8; probed, not stated). `y`-block check:
`quarterZ_yBlock_fails` and `quarterZ_conj_not_isometry` (`diag(1, 2, 1)` conjugate of the quarter-turn about `z`
maps the unit vector `(1, 0, 0)` to `(0, 2, 0)`). Prism lemmas: `pr_eq_hull_needs_order` (heights 1 and 0: empty
prism, non-empty hull), `pr_slice_needs_order` (heights 0, 2, 1), `pr_disjoint_needs_order` (slabs `0 ≤ z ≤ 2`,
`1 ≤ z ≤ 3`: interiors meet). Expected-fail files, each rejected by Lean: `checks/NegControlHexaVI.lean`,
`checks/NegControlHexaXX0.lean`, `checks/NegControlHexaPrism.lean`.

**Axioms.** `checks/HexaAxioms.lean`: 44 `#print axioms` (the 17 theorems, the nine certificate checks, the new
tools and lemmas, the controls): every one within `[propext, Classical.choice, Quot.sound]` (43 exactly these three; `quarterZ_yBlock_fails` uses only `propext`, `Quot.sound`). No `sorry`, no `native_decide`
in the Part II modules. Part I's `checks/Axioms.lean` unchanged (80 of 80 standard), `compare_statements.py` FINAL ok.

**Build** (job `hexa-full-build`, clean `rm -rf .lake/build`, staged, each heavy module alone under a 14 GB cap):
framework (Part I up to `FamilyIV`, `HexaBasic`, `HexaPrism`) 1 min 8 s, 3.8 GB; Part I certificates `Penta5V` 31 s
6.4 GB, `Penta5VI0` 1 min 2 s 9.6 GB, `Penta5VII` 1 min 29 s 12.8 GB (as before); **`HexaCertXII` 7 min 0 s, 7.3 GB;
`HexaCertXIII` 8 min 19 s, 9.2 GB**; `HexaCertIX` 56 s, 3.7 GB; `HexaCertXVI` 1 min 8 s, 3.9 GB; everything else
(the other Part II modules, `Challenge`, `Solution`) 28 s, 4.9 GB. About 22 min wall clock in all; peak 12.8 GB (Part
I's 5-VII, unchanged), Part II peak 9.2 GB. Lake times of the light Part II modules: `HexaVII` 16 s, `HexaXX` 13 s,
`HexaPrisms` 10 s, the rest under 10 s. The heavy checks are split by rows (each `sepRow` its own declaration),
which keeps 6-XII and 6-XIII (363k and 446k dot products in the separation check, more than Part I's 5-VII with
278k at 12.8 GB) below 10 GB. Checks (job `hexa-checks`, after fixing the scoping of `NegControlHexaPrism.lean`,
which in the first job failed on a name, not on the order hypothesis): 44 of 44 standard, Part I 80 of 80, the three
controls rejected (the prism control now at the order obligation), Part I's `compare_statements.py`
`theorems 28 definitions 25 FINAL ok`, FINAL ok.

**Where.** Compute host project `~/lean/goldberg-revisited` (private; not a git repository): new modules
`GoldbergRevisited/HexaStatement.lean`, `HexaBasic.lean`, `HexaPrism.lean`, `HexaPrisms.lean`, `HexaII0.lean`,
`HexaVI.lean`, `HexaVII.lean`, `HexaIX.lean`, `HexaXII.lean`, `HexaXIII.lean`, `HexaXVI.lean`, `HexaXX.lean`,
`HexaXXI.lean`, `HexaCertIX.lean`, `HexaCertXII.lean`, `HexaCertXIII.lean`, `HexaCertXVI.lean`, `HexaControls.lean`;
`scripts/hexa_certs.py`; `checks/HexaAxioms.lean` and the three expected-fail files. Copied to the DICTO geometry
library (`lib/GoldbergRevisited/`, check files and script under `entries/goldberg-revisited-part2/`), commit
`842db8f` (no remote). Nothing pushed; the registered Part I entry (`~/lean/goldberg-pub`) untouched.

**Pending (9 entries), with the blocker.**
* **6-I** (every quadrilateral prism) and **6-XVIII** (house-pentagon prism halved through its axis): both come down
  to "a prism with parallel ends over a centrally symmetric hexagon fills space" (6-I: the prism and its point
  reflection in the centre of a lateral face; 6-XVIII: the pentagonal prism and its point reflection in the midpoint
  of the floor edge), for all parameters. A hexagon is not a union of copies forming a parallelogram, so the
  parallelepiped route does not apply; the lattice tiling needs Part I's covering argument (`Cert.tiles`, by volume)
  with real, parametric data: separation and volume conditions proved as polynomial inequalities. Planned as a
  real-data version of `Cert.tiles`.
* **6-VIII, 6-X, 6-XIV** (half-planes from `d = (1, a, -1 - a)` about the 3-fold axis of a rhombohedron, of the
  cube/rhombohedron, of the seven-faced half of the 16-faced cell), **6-XI** (two perpendicular planes through the
  axis of the double pyramid, direction `(1, m)`), **6-XVII** (the clam cut through its axis, normal `(1, t, -t)`),
  **6-XIX** (the isosceles triangular prism cut through its axis), **6-XV** (5-XII cut through its axis `Y-Y`): each
  is a known space-filler cut by planes through a symmetry axis, with the cut position a free parameter. The piece
  is not a truncated prism in any one direction (its heights are a minimum of two affine functions), so `pr` does
  not apply; they need the cut route: the covering `Q ∩ W ⊆ hull (piece)` by Part I's clipping lemma applied to the
  simplices of a decomposition adapted to the cut, plus the cover of space by the rotated wedges.
* Not reconstructable (study): 6-XX-1, 6-XX-2 (no construction in the text). 6-XX-0 is ours (marked).

**Next (milestone 2).** (a) The two routes above for the 9 pending entries. (b) Statement layout for the comparator:
Part I's lesson (one definitions module, verbatim the Challenge block) applies; Part II's definitions are already one
module (`HexaStatement.lean`) but it imports Part I's `Statement.lean` for `Space`, `FillsSpace`; the Part II entry
needs one Challenge block with both, so the two statement modules will be merged into the entry's single
definitions module (or the Part II block made self-contained) before the gate. (c) The entry repository
(Challenge/Solution, `compare_statements.py` for the Part II names, `verify-comparator.sh`), local gate on the
compute host, then the paper draft (Theorem: every member of the 17 + pending families fills space; the three
routes; the findings of the study as the correction list).

## Part II, milestone 2 (first part): 20 of 26; the host project under git (8 Dec 2026)

**Protection first.** The compute-host project `~/lean/goldberg-revisited` is now a git repository (author DICTO,
`.lake/` and `logs/` ignored): `21f498f` is the state of milestone 1 (Part I and the 17 hexahedra), followed by
`802f2de` (lattice covering), `004027d` (hexagonal prisms), `51e8ad4` (6-XVIII), `a3112d7` (6-I), `38b64c8`
(controls), `7ed0748` (6-XI). Working tree clean after the full build. Not pushed anywhere.

**Purpose and pass condition** as for milestone 1 (every member, standard axioms, no `sorry`/`native_decide`,
controls, clean full build), for the nine pending entries. Met for three: 6-I, 6-XVIII, 6-XI.

**New tools.**
* `HexaLattice.lean`: Part I's covering argument (`Cert.tiles`, by volume) for **real data**: `lattice_cover` (any
  lattice basis with `det ≠ 0`, any finite family of compact cells: pairwise null intersections of the lattice
  translates and total volume at least the covolume give a cover), `lattice_locFinite`, `tiling_of_cells` (isometric
  copies of one piece as cells give `IsTiling`), `volume_isometry_image` (isometries preserve volume).
* `HexaHexagon.lean`, `HexaQuad.lean`: a prism with parallel ends over a convex centrally symmetric hexagon, in slab
  coordinates (four slabs of width 1 whose functionals take the values `(a, 1, 0)`, `(u, u - 1, 0)`, `(1, β, 0)`,
  `(0, 0, 1)` on the lattice basis, `a ≥ 0`, `0 ≤ u ≤ 1`): `hex_int` (for integers `(x₀, x₁) ≠ 0` one of
  `|a x₀ + x₁|`, `|u x₀ + (u - 1) x₁|`, `|x₀ + β x₁|` is at least 1), `gap_null`, `HexData.lattice_null`,
  `HexData.fillsSpace`; `hexOf` builds the slab data from the three edge vectors for every convex hexagon
  (`det(f₁, f₂, E) > 0`, `det(f₁, f₃, E), det(f₂, f₃, E) ≥ 0`), with the twelve corners in the prism
  (`hexPt_corner_mem`); `volume_tp_par_ge` (a triangular prism with parallel ends is an affine image of the standard
  prism, volume at least `|T det(O₁ - O₀, O₂ - O₀, d)| / 2`).
* The **volume route** for pieces cut from a space-filler `Q` through a symmetry axis (`HexaWedge.lean`, first used
  for 6-XI): the `n` symmetric copies of the piece lie in `Q` and in the `n` sectors of the cutting planes (only the
  easy direction: the corners are on the right sides), the piece contains tetrahedra of total volume `vol(Q)/n`, and
  `tiling_of_cells` with the copies of `Q` as the lattice structure gives the tiling. No clipping, no proof that the
  copies cover `Q`: the cover follows from the volumes.

**What is proved** (definitions added to `HexaStatement.lean`):

| entry | theorem | hypotheses (every member) | route |
|---|---|---|---|
| 6-I | `goldberg6I_fillsSpace b₁ c₁ c₂ d₁ d₂ e₁ e₂ e₃` | `b₁, c₂, d₂ > 0`, left turns at `C`, `D` (convex quadrilateral `0, (b₁, 0), (c₁, c₂), (d₁, d₂)`), `e₃ ≠ 0` | the prism and its point reflection in the centre of the lateral face over `AB` (when `b₁ d₂ - c₁ d₂ + c₂ d₁ ≥ 0`) or over `CD` (otherwise) form a convex centrally symmetric hexagonal prism; lattice tiling; `e₃ < 0` by the mirror in `z = 0` |
| 6-XVIII | `goldberg6XVIII_fillsSpace w b c L dx` | `w, b, c, L > 0`, `dx` any | the pentagonal prism over the house and its point reflection form a hexagonal prism (lattice `(-2w, 0, 0)`, `(-w, -c - 2b, 0)`, `(dx, 0, L)`; volume from three triangular prisms); the half-turn about the axis exchanges the halves (`pr_stack2_fillsSpace`) |
| 6-XI | `goldberg6XI_fillsSpace m` | `0 ≤ m < 1` | volume route: `Q` the octahedral double pyramid (certificate `octCert`, 3 copies per `2ℤ³`), four quarter-turns of the piece in the quadrants of `u = x + m y`, `v = -m x + y`, four tetrahedra of volume `(1 ∓ m)/6` each pair, 12 copies of volume `2/3` per covolume 8 |

**Negative controls** (`HexaControls.lean`): `smallCube_not_cover` (the cube `[0, 1/2]³`, volume `1/8 < 1`, misses
`(3/4, 3/4, 3/4)` under `ℤ³`: the volume hypothesis of `lattice_cover` cannot be dropped); `hex_int_needs_sign`
(`a = -1`: all three values vanish at `(1, 1)`); expected-fail `checks/NegControlHexaLattice.lean` (`hex_int` with
`a = -1`, rejected at `0 ≤ a`). The milestone 1 controls are unchanged and still rejected.

**Axioms.** `checks/HexaAxioms.lean`: 64 `#print axioms`, all within `[propext, Classical.choice, Quot.sound]`; no
`sorry`, no `native_decide` in Part II; Part I 80 of 80; Part I `compare_statements.py` FINAL ok.

**Build** (job `hexa-full-build2`, clean, staged as before): framework 1 min 9 s, 3.8 GB; Part I certificates as
before (peak 12.8 GB, `Penta5VII`); `HexaCertXII` 7 min 0 s, 7.3 GB; `HexaCertXIII` 8 min 18 s, 9.2 GB;
`HexaCertIX` 56 s, `HexaCertXVI` 1 min 7 s (under 4 GB); everything else 51 s, 4.9 GB (new modules: `HexaLattice`
4 s, `HexaHexagon` 5 s, `HexaHouse` 10 s, `HexaQuad` 10 s, `HexaWedge` 8 s). About 22 min in all; four
expected-fail files rejected; FINAL ok. DICTO geometry library commit `7ea6d10` (modules, check files, manifest
records for the Part II modules only).

**Pending (6 entries): 6-VIII, 6-X, 6-XIV, 6-XV, 6-XVII, 6-XIX.** Each is a cut of a known space-filler through a
symmetry axis, so the volume route of 6-XI applies; not done in this run. What each needs: (1) the parent `Q` as
lattice cells — for 6-VIII and 6-X the rhombohedron (or the cube) family, every member (the circulant image of the
unit cube with its lattice; the null intersections carried by the linear map), for 6-XIV the seven-faced half of the
16-faced cell (rational, a certificate), for 6-XVII the clam (rational: the certificate of 6-XVI), for 6-XIX the
isosceles triangular prism (two copies per lattice period, parametric), for 6-XV the column of 5-XII (parametric);
(2) the separating planes of the `n` copies (corners on the right sides); (3) the precise blocker: a decomposition
of the piece into tetrahedra whose volumes add up to exactly `vol(Q)/n` **for every value of the cut parameter**
(`a` for 6-VIII, 6-X, 6-XIV with corners rational in `a`; `t` for 6-XVII; `e` for 6-XIX; `ζ` for 6-XV), with the
tetrahedra pairwise separated. 6-XX-1 and 6-XX-2 stay "not reconstructable".

**Not reached:** (c) the combined definitions module, the Part II entry repository and the comparator gate.

## Part II, milestone 2 (second part): all 26; one definitions block; local entry; three-kernel gate (9 Dec 2026)

**Purpose and pass condition.** The six pending entries by the volume route, then the Part II entry as Part I's:
one verbatim definitions block, `compare_statements.py` FINAL ok, and the local comparator gate (Lean kernel, NanoDa,
con-ron) accepting the entry and rejecting a copy with one changed hypothesis. **Met.**

**The six entries** (host commits `b6a1793` … `43d829a`), every member:

| entry | theorem | hypotheses | route |
|---|---|---|---|
| 6-XVII | `goldberg6XVII_fillsSpace t` | `t > 0` | `fillsSpace_half`: the clam (6-XVI) cut by the plane `-x - t y + t z = 0`, which the turn `(x, y, z) ↦ (-x, z, y)` reverses |
| 6-XIX | `goldberg6XIX_fillsSpace w c L dx e` | `w, c, L > 0`, `0 < e < w` | `fillsSpace_half` on the isosceles triangular prism (Part I `tp_prism_fillsSpace`), half-turn about the `y`-axis |
| 6-X | `goldberg6X_fillsSpace r s a` | `r ≠ s`, `r + 2s ≠ 0`, `-1/2 < a < 1` | cube frame: three copies by the 3-fold turns in the unit cube, volume `≥ 1/3`, then the circulant map to every trigonal rhombohedron |
| 6-VIII | `goldberg6VIII_fillsSpace r s a` | `r ≠ s`, `r + 2s ≠ 0`, `a > 0` | cube frame: six copies (`± ` 3-fold turns), five tetrahedra of total volume `1/6`, circulant map |
| 6-XIV | `goldberg6XIV_fillsSpace a` | `-1 < a < 0` | the 6-VIII cube piece mirrored in `y = z`, carried to the rhombohedron `(-1,1,1), (1,-1,1), (1,1,-1)` |
| 6-XV | `goldberg6XV_fillsSpace a h ζ` | `a, h > 0`, `ζ > 2a + h` | `fillsSpace_half` on 5-XII (Part I), clipping in the equilateral-prism frame |

6-VIII is stated for `a > 0`: the study's formula for the branch `a < -1` puts corners outside the cube, so that
branch is not stated.

**One definitions block.** The Part II definitions are appended to `GoldbergRevisited/Statement.lean` after the Part I
block (unchanged, so Part I's `compare_statements.py` is still FINAL ok); `HexaStatement.lean` removed.

**The comparator lesson of Part II.** First gate run: entry build, `compare_statements.py`, axioms all fine, but
con-ron was killed by the memory limit (44.5 GB). Probe (one theorem per run, 40 GB, 40 min): the 6-XII and the
6-XIII certificates (`decide +kernel`) each ran past 40 min in con-ron; the other 24 theorems passed all three
kernels in 7 min 30 s at 0.87 GB. Both certificates are now replaced (host `23db959`):
* **6-XIII** is the mirror in `y = z` of the 6-VII piece of the rhombohedron `r, s = -1, 1` (`goldberg6XIII_eq`), so
  it follows from `goldberg6VII_fillsSpace` (24 s build).
* **6-XII** by the volume route (`HexaXII.lean`, 1 min 24 s, 4.0 GB): the 24 rotations of the cube put the piece in
  the 24 sectors of the vertices of the truncated octahedron (`xii_sector`: on the sector of `vtx k`, the form
  `⟨vtx k, ·⟩` is the largest of the 24, so two copies meet in a plane); every copy lies in
  `{|zᵢ| ≤ 2, Σ |zᵢ| ≤ 3}`, which lies on its side of the bisecting plane of every non-zero vector of the
  body-centred cubic lattice `(4,0,0), (0,4,0), (2,2,2)` (`xii_voronoi`, by parity: all coordinates even or all odd);
  six tetrahedra from the centre give volume `≥ 4/3`; `24 · 4/3 = 32 =` the covolume, and `tiling_of_cells` gives
  the tiling.
The remaining certificates (Part I's, 6-IX, 6-XVI, `octCert` for 6-XI) pass all three kernels.

**Controls.** New expected-fail files: `NegControlHexaXIISector.lean` (the sector inequality at `(0, 2, 1)`, outside
the sector; the same tactic proves it at `(0, 1, 2)`) and `NegControlHexaVoronoi.lean` (the bisecting-plane
inequality of `(2, 2, 2)` at `(2, 2, 1/2)`, outside the truncated octahedron; the same tactic proves it at
`(1, 1, 1)`). All six Part II expected-fail files are rejected.

**Axioms.** `checks/HexaAxioms.lean`: 78 of 78 within `[propext, Classical.choice, Quot.sound]` (the six new
theorems and the new tools added); no `sorry`, no `native_decide`.

**Local entry** `~/lean/goldberg-hexa-entry` on the compute host (git, local only, not pushed; commits `8a9da89`,
`728016e`, `9e3de34`), laid out as Part I's: `Challenge.lean` (the whole definitions block of `Statement.lean`,
`-- END DEFINITIONS`, 26 theorems with `sorry` in `GoldbergRevisited.Hexahedra`), `Solution.lean` (each from the
library theorem), the library, `comparator.json` (26 names, no definition names, standard axioms, NanoDa on),
`scripts/compare_statements.py`, `check-lean-sources.py`, `verify-comparator.sh`, README, LICENSE.

**Gate** (job `hexa-gate2`, script `~/lean/goldberg-hexa-gate.sh`): host library builds (incremental after the
changed modules), Part II axioms 78 of 78, Part I comparison FINAL ok, six controls rejected; entry build ok, 26
`sorry` warnings (Challenge only), `compare_statements.py` FINAL ok (26 theorems, 51 definitions), source rules ok,
26 of 26 standard axioms; **comparator: con-ron (45 977 declarations), NanoDa and the Lean kernel accept, 7 min 1 s,
0.86 GB**; negative copy (6-XI hypothesis `m < 1` changed to `m < 2`) **rejected** ("statement do not match"), exit 1.
FINAL ok.

**Not done in this run:** the DICTO geometry library copy (its `lib/GoldbergRevisited/Statement.lean` and Part I
files carry uncommitted edits from other work; the merged Statement.lean is not copied over them until those are
settled); the paper draft (after DICTO sees the result).

## Part II release (9 Dec 2026, paper #134)

Release metadata added to the local entry (README, formalization.yaml v0.4, CI workflow and `docbuild/` as Part I's,
same package name `GoldbergRevisited` and identical manifests; `scripts/gen_certs.py`, `hexa_certs.py`), history
squashed to one release commit `a9f5b48` (local history kept on the host branch `local-history`), pushed as the public
repository DICTOR-Master/goldberg-revisited-part2-lean. Gate `hexa-release-gate` (fresh clone of a9f5b48): Palomar
metadata parser and source rules ok; clean build 266 s (largest process 12.8 GB); 26/26 standard axioms; comparator
453 s, con-ron (45,977 declarations), NanoDa, Lean kernel accept; controls (6-XI `m < 2`; 6-VI corner moved) rejected;
compare_statements FINAL ok; six expected-fail files fail; clone clean. FINAL ok. Palomar block:
`papers/2026-12-09-goldberg-revisited-part2/PALOMAR-BLOCK.md` (not submitted).
