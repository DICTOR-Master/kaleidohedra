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
