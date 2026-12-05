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
