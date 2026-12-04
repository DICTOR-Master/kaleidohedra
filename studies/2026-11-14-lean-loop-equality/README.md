**Status (19 November 2026): set aside by DICTO as not viable for Palomar for now (pre-score 3). Not submitted.**

# Palomar preparation (2026-11-14)

DICTO said yes to preparing a Palomar submission on 14 November 2026. This study covers steps 1–3 only: the rules, a working Lean workspace, and the choice of a first entry. **Nothing has been submitted.** No issue or pull request was opened anywhere. Submission needs DICTO's word.

**Conclusion.** The first entry should be **#43 Theorem 4, the octahedral constant 3**, with the covering lemma and sharpness in the same Challenge. The second should be **#102, the Loop Equality**: it is the most notable result, but it is a much larger formalisation. The Challenge statements of both compile against Palomar's toolchain (`lean/`, every proof `sorry`).

**Status:** rules read; workspace built (FINAL ok); statements typecheck. **15 Nov: #43 Theorem 4 is fully proved in Lean** (`lean/OctahedralNestingProof.lean`, no `sorry`, only the three allowed axioms; §5). On 15 Nov DICTO decided that it will **not** be the first Palomar entry, because the covering lemma is known (LITERATURE.md). No Palomar repository was prepared.

## 1. Rules (read 14 Nov 2026)

**Sources read.** The URL in the brief, `github.com/PalomarRegistry/PalomarDatabase`, returns 404. The registry's repositories are under the `PalomarRegistry` organisation, and the database repository is `henriqueheine/PalomarDatabase`, which the policy repository links to. Files read, at these commits:

- PalomarRegistry/PalomarPolicy @ 28bd48b: `README.md`, `CONTRIBUTING.md` (the binding submitter standard; sections 1–5, 7 and 9 in full), `LICENSE`
- PalomarRegistry/PalomarTemplate @ 2891de4: `README.md`, `CONTRIBUTING.md`, `lean-toolchain`, `lakefile.toml`, `lake-manifest.json`, `formalization.yaml`, `comparator.json`, `Challenge.lean`, `Solution.lean`, `PalomarTemplate.lean`, `PalomarTemplate/Basic.lean`, `LICENSE`
- PalomarRegistry/PalomarSubmission @ 14aa8d6: `README.md`, `toolchains.json`, `verification-profile.json`, `LICENSE`
- henriqueheine/PalomarDatabase @ 23da4f1: `README.md`, `LICENSE`
- https://submit.palomar-registry.org/llms.txt

**Lean and mathlib versions.** Palomar sets a **floor, not a pin**. `toolchains.json` says `"minimum": "v4.35.0-rc2"`: this is the first release with `lake comparator`. A submission is judged with the toolchain in its own `lean-toolchain`, which must match the `lean-toolchain` of the resolved Mathlib revision exactly. The official template pins `leanprover/lean4:v4.35.0-rc2` and Mathlib tag `v4.35.0-rc2`, which is commit `065356127b1dc0016f66b7283ce0ce2c4055aa55`. This workspace uses that same pair. Later pairs, such as v4.35.0 with Mathlib `v4.35.0` (56a0058), would also be accepted.

**Axioms.** `comparator.json` may permit only `propext`, `Quot.sound` and `Classical.choice`. Comparator rejects any proved declaration that depends on `sorryAx`, `Lean.ofReduceBool` or a custom axiom. **`sorry` and `native_decide` are therefore banned in proofs** (`native_decide` uses `Lean.ofReduceBool`). The proof is checked by Lean's kernel and by the independent NanoDa kernel, and a con-ron replay is also attempted. Plain `decide`, `norm_num` and `ring` are allowed.

**Entry format.** The entry is a public GitHub repository at a fixed 40-character commit. It contains:
- `lean-toolchain`
- `lakefile.toml` or `lakefile.lean`
- a committed `lake-manifest.json`
- exactly one root licence file
- `formalization.yaml`, in the upstream v0.4 self-reporting format
- `comparator.json`, which lists `challenge_module`, `solution_module`, `theorem_names`, optionally `definition_names`, and `permitted_axioms`
- `Challenge.lean`: the small, auditable statement, with one `sorry` per advertised theorem. It may import only Lean core, Mathlib, Tau Ceti or CSLib, and is limited to 1,000 lines and 100 KiB.
- `Solution.lean`: the same declarations with proofs. It may import any pinned public GitHub dependency.

Further rules:
- Every `.lean` file must use the module system (`module`, `public import`) and have at most 10,000 lines.
- No build output may be committed.
- One Comparator configuration makes one entry.
- Identifiers have the form `PALOMAR-YYYY-MM-DD-NNNNNN-vN`. A later commit of the same configuration becomes the next version.
- Before submitting, run the reusable PalomarSubmission workflow as a preflight (`execution_profile: palomar-standard-v1`). The only way in is the form at submit.palomar-registry.org.

**Review and what is acceptable.** Two gates:
1. Mechanical verification, as above.
2. An automated AI editorial review. A language model works through fixed prompts, and no person reads the submission before the outcome. It checks classification, metadata and provenance, alignment between the statement and the informal account, fidelity of definitions, and literature and notability.

Each check is scored from 1 to 5, and the minimum is 4. **A notability score below 4 means rejection.** The result must "plausibly warrant a research paper or a serious research note", and the reviewer must be able to name a credible research audience. Being proven, novel or large is not enough on its own. Trivial results, definitions built to manufacture a conclusion, and repackaged work are not indexed. Novelty may be claimed only after a credible literature search; otherwise the metadata must say novelty is unknown. The outcomes are neutral (may register), revision_required or rejected. There is no appeal: a submitter resubmits a corrected commit.

**Authorship and AI disclosure.** `project.authors` and `responsible_maintainers` must be humans: here, DICTO. They must not name an AI model, agent or tool, following the Leiden Declaration's human-authorship principle. AI contributions are declared in `automation.methods` (method `agent`, models, tool setup, and optionally cost) and in the narrative account of the work, including human review. `review.status` must be honest, for example `self-assessed` or `agent-reviewed`. The submitter declares that they are a responsible author or maintainer. A false declaration counts as material misrepresentation. Write access is proved separately, either by browser sign-in or by a tag plus a gist.

**Licence.** The submitted repository needs exactly one standard SPDX licence, which must match `project.license`. The template supports Apache-2.0, and other licences permitted by Palomar policy are possible. Papers that are cited, such as DICTO's papers under CC BY-SA 4.0, keep their own licences. Palomar's own policy and database metadata are released under CC0 1.0, and its submission tooling under MIT.

## 2. Workspace

A Lake project on the compute host, outside this repository. Its `.lake` folder (7.5 GB) is not committed.
- `lean-toolchain`: `leanprover/lean4:v4.35.0-rc2` (Lean 4.35.0-rc2, commit 11acb17)
- `lakefile.toml`: Mathlib `rev = "v4.35.0-rc2"`
- `lake-manifest.json`: the template's manifest, copied unchanged. Mathlib resolves to `065356127b1dc0016f66b7283ce0ce2c4055aa55`. After `lake update`, the manifest was byte-identical to the template's.
- Mathlib cache: `lake exe cache get` completed; 8,723 files were decompressed.
- Smoke module: imports Mathlib and proves `0 ≤ x^2` and `√5·√5 = 5`. `lake build` finished with "Build completed successfully (8933 jobs)" and the job ended with **FINAL ok**.
- The two statement files below build in the same project (only `sorry` warnings). A sanity module checks by `decide` that `IsOctahedralRotation` selects exactly 24 of the 48 signed permutations, and that diamond is a stacking.

## 3. Candidates

| | Statement | Mathlib pieces | Missing from Mathlib | Size | Risks | Whose |
|---|---|---|---|---|---|---|
| **A. #43 Theorem 4** (octahedral constant 3), with the covering lemma and sharpness | `lean/OctahedralNesting.lean` | `EuclideanSpace ℝ (Fin 3)`, inner product, `convexHull`, pointwise `•` on sets, finite-dimensional separation (`geometric_hahn_banach_*`), `Equiv.Perm.sign`, `Fintype` sums, `Real.sqrt` | an octahedral group (defined here as 24 signed permutations); polytopes and facets (avoided: the body is given by half-spaces) | 600–1,000 lines; 1–2 weeks | no floating point. Only √3 appears. The 24 rotations are a finite case split (`fin_cases`/`decide`). The moment identities Σt = 0, Σt² = 8, Σt³ = 0 are polynomial identities (`ring`). Main risk: notability. | DICTO's: Conjecture 2 in #43 v1, proved in v2 (proof with Claude). The moment/3-design method is classical (Delsarte–Goethals–Seidel). A literature search is needed before any novelty claim. |
| **B. #102 Loop Equality** (closed non-backtracking loops at every site of every close-packed stacking equal diamond's) | `lean/LoopEquality.lean` | `ZMod 3`, `Finset`, `Set.ncard`/`Set.Finite`, `Fin m` cyclic indices | non-backtracking walks; Ihara–Bass; the Fourier step over the layers (needs either torus integration or a group-ring/Laurent-polynomial replacement); walks on infinite locally finite graphs | 2,000–4,000 lines; 4–8 weeks | no floating point, no transcendental functions. Hard parts: the cancellation argument (each bond layer crossed equally often upwards and downwards), the reduction of NB loops to walks between bond ends, and finiteness. | Conjecture DICTO's (#74); proof with Claude. Known and credited: closed walks (Nagle 1966, Thorpe 1972) and site-averaged periodic loops (Guido–Isola–Lapidus 2008). New: every site, aperiodic stackings, and the corollaries. |
| C. #103 yantra, Theorem 2 (R1 in whole-number fractions) | explicit rational depths, half-widths and apices; 18 marmas (three lines concurrent), 6 corner touches, 7 apex-on-base points, great-triangle corners on the circle, admissibility inequalities | `ℚ`, `Matrix.det` or explicit line equations, `norm_num`, `decide` | a "Śrī Yantra" definition (bespoke; fidelity must be argued) | 200–400 lines; 2–4 days | exact over ℚ, no risk in the proof. Risk is in the Challenge definitions and in notability: one rational configuration is likely to be judged a computation. | R1 is DICTO's. |
| C′. #103 Theorem 1 (quadratic family) or Theorem 5 (viewpoint, β* = −y_H) | Theorem 1: 31 condition polynomials vanish or are multiples of the closing polynomial over ℚ(u, v, Q, S, b₁). Theorem 5: T_β fixes the circle, keeps incidences, and centres the bindu only at β = −y_H | `Polynomial`/`MvPolynomial`, `ring`, `field_simp` | nothing essential | Theorem 1: 1–3 weeks (large polynomials; `ring` may time out). Theorem 5: 2–4 days. | Theorems 9 and 10 (degrees 160 and 348) are out of reach without `native_decide`. Theorem 5 is largely classical (translations of the Klein model). | Theorem 1 and the uniqueness of β* are DICTO's; the Klein map is classical. |
| D. Switch theorem (#52/#53; study 2026-11-08-switch-theorem) | Theorem A: det[pᵢ, \|pᵢ\|² − wᵢ, 1] = c·(S₀ − λS_A). Theorem B: at a switch point, every like bond on one side is A–A and on the other B–B (a single switch). | `Matrix.det`, cofactor expansion, `affineIndependent` | regular (weighted Delaunay) subdivisions, lower hulls, pushing | A: 200–400 lines, 2–4 days. B: 1–3 months. | A on its own is the classical lifted test (Edelsbrunner–Shah), so it fails the notability floor. B needs a large theory. | The question (the DICTONIC loops, the web of bonds) is DICTO's; proofs with Claude; pushing is classical. |
| E. Delian walk, #93 Theorem B (for t ∈ (0, 1/3) ∪ (1/3, 1), every tiling by T(t), O(t) is #51's) | tilings of ℝ³ by congruent copies, face to face or not | almost none: Mathlib has no polyhedral tilings, dihedral angles at edges, or Dehn invariant | over 10,000 lines; months | angle sums use the irrationality of arccos(1/3)/π, which is not in Mathlib. Every case analysis is geometric. | The walk is DICTO's (#51); the theorem is DICTO's (#93, proofs with Claude). |

**Ranking for a first entry:** A, B, C/C′, D, E.
- **A** is small and exact, makes a general and sharp claim, and the trusted Challenge is short and uses only standard Mathlib notions.
- **B** has the clearest research audience (polytypes, spin ice, Ihara zeta functions) and is already checked on aiXiv, but it is about four times larger.
- **C** risks rejection on notability unless Theorem 1 carries it.
- **D** and **E** need theory Mathlib does not have.

**Short series:**
1. #43 Theorem 4, with the covering lemma and sharpness.
2. #43 Corollary 7 (pyritohedral 3, tetrahedral 9) and Lemma 3 (polar(P(S)) = T(polar S)), as a second configuration in the same repository.
3. #43 Theorem 2, the icosahedral constant 15 − 6√5. It needs 60 rotations in ℚ(√5); the exact proof by averaging three mirror images (study 2026-11-08-octahedral-constant) is the better route.
4. #102 Loop Equality.

## 4. Recommended first entry: the Lean statement

`lean/OctahedralNesting.lean` (compiles; four `sorry`s, one for each advertised declaration). Its main theorem:

```lean
theorem octahedral_nesting {ι : Type*} [Fintype ι] [Nonempty ι]
    (n : ι → E3) (h : ι → ℝ) (hn : ∀ i, ‖n i‖ = 1) (hh : ∀ i, 0 < h i)
    (hsym : OctahedrallySymmetric n h) :
    halfspaceBody n h ⊆ (3 : ℝ) • footHull n h
```

It is accompanied by `covering` (∀ unit u, w, ∃ an octahedral rotation g with 1/√3 ≤ ⟪g u, w⟫), `cube_admissible` and `octahedral_nesting_sharp` (for 0 ≤ c < 3 the cube is not inside c·P; the hypothesis 0 ≤ c was added on 15 Nov, §5).

**Fidelity notes for the informal account:**
1. The statement is made in the standard frame (symmetry axes along the coordinate axes). The paper's statement for any frame follows by rotating S.
2. The body is given by finitely many half-spaces, and P is the hull of their foot points. Applied to the facets of S, this is Theorem 4 exactly. It is slightly more general, because redundant half-spaces are allowed: they only enlarge P.
3. The hypothesis requires octahedral symmetry of the half-space family. For the facet family of a symmetric S this holds automatically.
4. Boundedness is not assumed. It follows, because every octahedral orbit of a normal positively spans ℝ³.

**Proof plan.** Take x in S.
1. By the covering lemma, every hᵢ ≥ |x|/√3, because the rotated copies of x lie in S.
2. For any unit v, the covering lemma also gives a face normal with ⟪nⱼ, v⟫ ≥ 1/√3, so the foot points reach ⟪hⱼnⱼ, v⟫ ≥ |x|/3 ≥ ⟪x/3, v⟫.
3. Separation then puts x/3 in P.

The covering lemma uses the moments over the 24 rotations and the cubic (t − m)(t + 1/(3m))² (#43 v2). This route is shorter than the one through Theorem 1.

`lean/LoopEquality.lean` (compiles; two `sorry`s) is the Challenge for the second entry.

## Before any submission (DICTO's word needed)

- Make a literature search for Theorem 4 and the covering lemma (foot-point hulls, pedal polytopes, covering radii of the orbits of finite rotation groups) and record it. If nothing is found, say "novelty unknown".
- Choose the repository: a new public repository under DICTO's account.
- Licence: Apache-2.0, as in the template.
- `formalization.yaml`:
  - authors: DICTO
  - automation: `agent`, Claude Code (Opus)
  - review: self-assessed
  - sources: #43 (DOI) with relationship `formalizes`. Since #43 already presents the result, this is not `original-proof`.
- Run the PalomarSubmission reusable-workflow preflight.

## 5. Formal proof of #43 Theorem 4 (15 Nov 2026)

DICTO approved the formalisation on 15 Nov 2026. Files:
- `lean/OctahedralNesting.lean`: the statement (Challenge form, four `sorry`s). Changed from 14 Nov in one place: `octahedral_nesting_sharp` now has the hypothesis `0 ≤ c` (see note 6 below).
- `lean/OctahedralNestingProof.lean`: the same definitions and theorems, all proved (274 lines). It ends with four `#print axioms` lines.

**Proof route.** This is the shorter route from §4: it does not use Theorem 1.
- (a) The 24 rotations are an explicit list `rot : Fin 24 → …` of signed permutations. `decide` checks that each has determinant `sign σ · ∏ sᵢ = 1`, that the list has no repeats, and that it contains every rotation of the group.
- (b) Covering lemma, in a general form: `‖u‖‖w‖/√3 ≤ ⟪g u, w⟫` for some g. Write t_g = ⟪g u, w⟫. The identities Σt = 0, Σt² = 8‖u‖²‖w‖² and Σt³ = 0 over the list are `ring` identities. Then use the cubic (M − t)(t + M)² with M = ‖u‖‖w‖/√3: it is the paper's cubic, since 1/(3m) = m at m = 1/√3.
- (c) Separation: a point outside the finite foot-point hull is strictly separated from it (`geometric_hahn_banach_closed_point`, then the Riesz vector `InnerProductSpace.toDual`).
- (d) Theorem 4. For x in the body, every hᵢ ≥ ‖x‖/√3, by covering with u = nᵢ, w = x and the symmetry. Every direction v has a normal with ⟪v, nⱼ⟫ ≥ ‖v‖/√3, so ⟪v, hⱼnⱼ⟫ ≥ ‖x‖‖v‖/3 ≥ ⟪v, x⟫/3. Hence x/3 cannot be separated from P.
- (e) Sharpness: the point (1, 1, 1) of the cube, against the half-space Σyᵢ ≤ 1, which contains the octahedron P.

**Informal ↔ formal correspondence** (paper v3, Theorem 4: "Every convex polytope S with octahedral rotational symmetry about O satisfies S ⊂ 3·P(S), and the constant is sharp (cube, octahedron).")
1. *Frame.* Formally, the symmetry axes lie along the coordinate axes, and O is the 24 signed permutation matrices of determinant 1 in `EuclideanSpace ℝ (Fin 3)`. The paper's statement in any frame follows by a rotation, which preserves S, P(S) and scaling.
2. *What "body" means.* S is given as `halfspaceBody n h` = {x : ⟪nᵢ, x⟫ ≤ hᵢ for all i}, for a nonempty finite family of unit normals nᵢ. P(S) is `footHull n h`, the convex hull of the foot points hᵢnᵢ. With the facet planes of S as the family, this is the paper's S and P(S). Redundant half-spaces are allowed, so the formal theorem is slightly more general: extra foot points can only enlarge P.
3. *Symmetry hypothesis.* `OctahedrallySymmetric n h`: every rotation carries each plane of the family to a plane of the family. This holds for the facet family of an octahedrally symmetric S.
4. *Strengthenings.* (i) Boundedness of S is not assumed. (ii) The hypothesis hᵢ > 0 (O inside S) stays in the statement to match the paper, but the proof does not use it: for a symmetric family, the covering step already forces hᵢ ≥ ‖x‖/√3 ≥ 0 whenever S is nonempty. (iii) The covering lemma is proved for all u, w with the bound ‖u‖‖w‖/√3. The stated `covering` is the unit case.
5. *Covering lemma, credit.* That every O-orbit on the unit sphere comes within angle arccos(1/√3) of every direction is the statement that S²/O has diameter arccos(1/√3). This is **known**: S. Greenwald, Indiana Univ. Math. J. 49 (2000) 1449–1479; W. D. Dunbar, S. J. Greenwald, J. McGowan, C. Searle, Differential Geom. Appl. 27 (2009) 307–319, Table 2; see also J. McGowan, Compositio Math. 87 (1993) 79–98 (LITERATURE.md). The moment proof used here is the one in #43 v2. The containment S ⊂ 3·P(S) for the foot-point hull was not found in print (LITERATURE.md), but it is close to the known diameter.
6. *Sharpness.* The formal statement covers the cube only (the octahedron is not formalised). It needs **0 ≤ c**: the 14 Nov draft said "for every c < 3", which is false for c ≤ −3, since c·P is then |c| times the centrally symmetric octahedron, which contains the cube for |c| ≥ 3. With 0 ≤ c < 3 it matches the paper's meaning of "sharp".

**Milestone log (15 Nov 2026).** Every check was run on the compute host, in the workspace pinned to Lean v4.35.0-rc2 and Mathlib v4.35.0-rc2.
- (a) Group lemma (`rot_isOctahedralRotation`, `rot_injective`, `rot_surjective`) compiles.
- (b) Covering lemma (`exists_ge_of_moments`, `covering_general`, `covering`) compiles.
- (c) Separation (`separation`, `le_dist`, `exists_foot`) compiles.
- (d) Main theorem `octahedral_nesting` compiles.
- (e) `cube_admissible` and `octahedral_nesting_sharp` (with `0 ≤ c`) compile. The draft's sharpness statement without `0 ≤ c` was found to be false.
- (f) Full build (job `kyushindo-t4-lean`): `lake build PalomarDicto.OctahedralNesting PalomarDicto.OctahedralNestingProof` gave "Build completed successfully (8932 jobs)". The proof file contains no `sorry` and no `native_decide`, and the only warning is the unused `hh`. **FINAL ok.**
- (g) Axioms output:

```
'DictoKyushindo.covering' depends on axioms: [propext, Classical.choice, Quot.sound]
'DictoKyushindo.octahedral_nesting' depends on axioms: [propext, Classical.choice, Quot.sound]
'DictoKyushindo.cube_admissible' depends on axioms: [propext, Classical.choice, Quot.sound]
'DictoKyushindo.octahedral_nesting_sharp' depends on axioms: [propext, Classical.choice, Quot.sound]
```

**Not done, on DICTO's decision (15 Nov):** no Palomar repository and no submission. The notability estimate is 2 out of 5 (LITERATURE.md). The proof stays here as a checked formalisation of #43 Theorem 4.

## Loop Equality (#102): formal proof (15 November 2026)

DICTO approved formalising #102 Theorem 1 on 15 November 2026. **Nothing has been submitted, and no Palomar repository has been created.**

**Status:** proved in Lean (Lean v4.35.0-rc2, Mathlib v4.35.0-rc2). There is no `sorry` and no `native_decide`, and the axioms are only `propext`, `Classical.choice` and `Quot.sound`.

**Files:**
- `lean/LoopEquality/`: Defs, Graph, Levels, Network, Counts, Main and Axioms, 1,488 lines in all.
- `loop-equality-outline.md`: the proof outline and the correspondence notes.
- `LITERATURE.md`, second part: the literature search and a notability estimate of 3 out of 5.

The statement is `lean/LoopEquality.lean` (the Challenge) unchanged, and it needed no extra hypothesis.

**Milestone log:**
| Milestone | Content |
|---|---|
| (a) | definitions and statement typecheck; generic graph part (`Graph.lean`), gauge lemma (`Levels.lean`), network (`Network.lean`) |
| (b) | key local lemma: walk counts at a site and along a bond do not depend on the stacking (`Counts.lean`) |
| (c) | counting lemma: #102 Lemma 3 transfer and loops as edge sequences (`Graph.transfer`, `Graph.loops_ncard`) |
| (d) | main theorems `loop_equality` and `nbLoops_finite` with no `sorry` (`Main.lean`) |
| (e) | clean build of all modules through the job wrapper on the compute host: FINAL ok; `#print axioms` for both theorems gives `[propext, Classical.choice, Quot.sound]` |

**Before any submission (DICTO's word needed):**
- Package the proof as Challenge.lean (the statement file) plus Solution.lean, which re-exports `LoopEquality.Main`.
- Check with the PalomarSubmission preflight that the comparator accepts declarations proved in imported modules; otherwise inline them.
- Write formalization.yaml v0.4: source #102 with relationship `formalizes`, authors DICTO, automation `agent`, Claude Code (Opus), review `self-assessed`.
- Note that the notability estimate (3 out of 5) is below the floor of 4.

## Loop Equality strengthened: explicit count and the Fibonacci companion (15 November 2026)

On 15 November DICTO chose "b and possibly c": strengthen #102 with its explicit count, then scout a companion. He then chose the **aperiodic Fibonacci stacking** as the companion, to be formalised in full. **Nothing has been submitted, and no repository has been created.**

**Conclusion.** The formal development now proves the count itself, not only the equality with diamond:

```lean
theorem loop_count_eq (σ : ℤ → ZMod 3) (hσ : IsStacking σ) (v : Atom) (hv : IsSite σ v)
    (m : ℕ) [NeZero m] : ((nbLoops σ v m).ncard : ℤ) = loopCount m
```

Here `loopCount` is an explicit, computable integer function: the local loop formula applied to the closed-walk counts, which come in closed form (#102 Proposition; the Domb numbers in Bala's chain form). All fifteen values in #102 (m = 6, 8, …, 34: 24, 48, 480, …, 27416593190640) are proved from it. The Fibonacci stacking is proved to be a stacking, aperiodic, and to satisfy the Loop Equality with the same explicit count.

**Status:**
- 11 modules, 2,372 lines, no `sorry` and no `native_decide`.
- `#print axioms` gives `[propext, Classical.choice, Quot.sound]` for all 15 theorems.
- Clean build FINAL ok.
- Notability estimate: 3.5 out of 5, still below the floor of 4 (LITERATURE.md, last part).

**New files** (in `lean/LoopEquality/`; the files from the first proof are unchanged except `Axioms.lean`):

| File | Lines | Content |
|---|---|---|
| `ClosedWalks.lean` | 269 | `W_closed`: closed walks at every atom of every stacking = `closedWalks i` (0 for odd i; Σ_a C(n,a)² H(a) for i = 2n). `chain_eq_domb_small`: equals Domb's closed form for n < 10 |
| `LocalFormula.lean` | 218 | `cA`, `A_eq_sum` (non-backtracking walks as explicit combinations of walks); `nbD`, `FD`, `F_eq_FD`, `FD_sum`; `sum_F_eq`, the local loop formula for graphs with q + 1 neighbours and equal closed-walk counts |
| `Explicit.lean` | 80 | `loopCount`, `loop_count_eq`, `loopCount_values`, `loopCount_values_34`, `iharaBass`, `loopCount_eq_iharaBass_small` (m ≤ 12), `closedWalks_domb_small` |
| `Fibonacci.lean` | 303 | `fibonacci`, `fibonacci_isStacking`, `fibonacci_layer_type`, `isH_eq_word` (k < 100), `isH_not_periodic`, `fibonacci_not_periodic`, `fibonacci_loop_equality` |
| `Axioms.lean` | 23 | `#print axioms` for the 15 theorems |
| `../SphereLoops.lean` | 50 | companion statement only (#102 Corollary 3, proof `sorry`; not in the library) |

**Correspondence notes:** `loop-equality-outline.md`, Section 7. **Companions:** `COMPANIONS.md`.

**What is not formalised:**
- the Ihara–Bass series for all m (checked for m ≤ 12);
- Bala's identity, chain form = Domb's closed form, for all n (checked for n < 10);
- the equality of the cut-and-project and substitution forms of the Fibonacci word at every position (checked for k < 100; this is the classical Sturmian characterisation).

**Milestone log (15 November 2026).** Quick checks used `lake env lean` on the compute host; the full build ran through the job wrapper. Lean v4.35.0-rc2, Mathlib v4.35.0-rc2.

| Milestone | Content |
|---|---|
| (b1) | `ClosedWalks.lean` compiles: `W_closed` (#102 Proposition, closed walks in chain form) |
| (b2) | `LocalFormula.lean` compiles: `sum_F_eq` (Lemma 3 summed over the bonds, linear in the walk data) |
| (b3) | `Explicit.lean` compiles: `loop_count_eq`; #102's 15 values by `decide` and `decide +kernel`; Ihara–Bass coefficients agree for m ≤ 12. Control: a deliberately wrong value (`loopCount 24 = 750276793`) is rejected |
| (f) | `Fibonacci.lean` compiles: stacking, Jagodzinski types, word check, aperiodicity, loop corollary |
| (g) | full clean rebuild of the `LoopEquality` library (job `loop-explicit-lean`): "Build completed successfully (8942 jobs)". Negative control: no `sorry` or `native_decide` in the sources. Positive control: 15 axiom lines, all `[propext, Classical.choice, Quot.sound]`. **FINAL ok** |
| (c) | `SphereLoops.lean` (#102 Corollary 3 statement) typechecks with `sorry` |

## Palomar entry packaged and scored (15 November 2026)

DICTO (15 Nov): "move forward with Palomar, if score guaranteed". **Nothing submitted, and no repository created or pushed.**

- **Package:** `entry/` (text files; the build cache is not included). One Comparator configuration with 17 theorems. `Solution.lean` is the Challenge with proofs, transferred from the library (namespace `LoopEqualityProof`).
- **Preflight:** `PREFLIGHT.md`. `lake comparator` accepts the Solution: Lean kernel, NanoDa and con-ron. The axioms are the three standard ones, and a wrong Challenge is rejected.
- **Score:** `SCORE.md`, with the blind replay in `replay-review.json`. **Notability 3 out of 5, below the floor, so the outcome would be `rejected`.** The condition "score guaranteed" is not met, and the entry stays local.

## Version (Palomar-ready) (16 November 2026)

Palomar now requires every committed Lean file of a submitted repository to use the module system (`module` first, module doc comments after it), with at most 10,000 physical lines per file and the Challenge within 1,000 lines and 100 KiB. DICTO approved making the work ready in this repository (16 Nov: "count them and do whichever fits").

- **Module form.** All 29 Lean files of this study, `entry/` (14) and the workspace `lean/` (15), already start with `module` and use `public import` and `@[expose] public section`, so no file changed. The longest file has well under 10,000 lines; `entry/Challenge.lean` has 363 lines and 15,825 bytes.
- **Rebuild from the repository copies (job ymod-small2, FINAL ok).** `entry/`: Palomar's source check passes; the clean `lake build` completes (8,947 jobs); the comparator accepts the solution with con-ron (4 workers), NanoDa and Lean's kernel ("Your solution is okay!"). `lean/`: the library `LoopEquality.*` builds clean (8,942 jobs); `LoopEquality.lean` (2 `sorry`, the statement), `OctahedralNesting.lean` (4 `sorry`, the statement), `SphereLoops.lean` (1 `sorry`, the statement) and `OctahedralNestingProof.lean` typecheck, and the four proved theorems depend only on `propext`, `Classical.choice` and `Quot.sound`.
- **Whole repository.** `scripts/palomar_source_check.py` (repository root) checks every committed `.lean` file against these rules; it ends FINAL ok.
- Nothing was submitted, and no workflow or runner was added.

## 28 Nov 2026: a paper with all the Lean mathematics (DICTO: "3... we do a paper anyway with all the lean math"; 1 and 2 yes)
Paper regardless of the Palomar score; Palomar only if an honest re-score reaches 4. Content: #102 Theorem 1 (formal, done) + Theorem 5's
local laws: Theorem A (twist bijection, all lengths) and the l = 18 law via Theorem B with its finite tables (plan:
studies/2026-11-15-polygon-bijection §7: parts 1-4 about 2,900-5,000 lines; l = 18 tables (1038 arcs, 7713 meeting pairs) plausible for
kernel decide as checked certificates; l = 20 beyond the kernel without native_decide, so stated as checked, not formal). Others' work
(Thorpe 1972, Herrero 2014, Joyce/Guttmann, Nagle, Grigorchuk-Zuk, Lenz-Pogorzelski-Schmidt, Guttmann-Jensen) enters as credited
literature; Guttmann-Jensen's absolute diamond counts enter as a stated hypothesis. Milestones, each self-contained:
 M1 plane lattice, Gamma+, Tog, Lemma 1 (flip = twist of the far half), Lemma 2.   M2 cut lemma, arcs, Theorem A.
 M3 product structure and Theorem B.   M4 six-crossing vanishing, reach lemma.   M5 l = 18 tables by decide.   Then the paper.

### Open questions drawn from others' work (DICTO 28 Nov: "we can phrase some of others work as asked or open questions")
Candidates for the paper's last section; each to be checked against its source before it is printed (stated exactly, credited):
 Q1 (Herrero 2014): open self-avoiding walks on ice Ih and Ic differ from length 15. Is there an exact local law for open walks, as
    Theorem B gives for polygons?
 Q2 (Benito et al. 2023): self-avoiding walks on hcp and fcc differ beyond some length. Does a twist argument give the sphere-packing law?
 Q3 (Nagle's ice series; #102 v5: first difference at 16 bonds): does the local law determine the residual-entropy difference between
    ice Ih and Ic to all orders?
 Q4 (Guttmann-Jensen 2009): can diamond's polygon counts, the constants of Theorem 5, be certified formally?
 Q5 (Joyce; Guttmann 2010): the escape probability is the same at every site of every stacking (Theorem 1); can Joyce's closed form for
    diamond's Green function be formalised?
 Q6 (Grigorchuk-Zuk 2004; Lenz-Pogorzelski-Schmidt 2019): the per-site Ihara zeta function is the same at every site of every stacking;
    which of their analytic results for infinite graphs (radius of convergence, spectral bounds) then hold uniformly over all stackings?
 Q7 (Xu, Lin and Zhang, as in #102): the open question on S_h and S_c, which #102 does not decide.
Refined (DICTO 28 Nov: "some of those questions though closed will not have been formalized in Lean"): three kinds, stated as such.
 (a) Closed and now formalised here: Thorpe 1972 (closed-walk equality on periodic polytypes, the periodic case of Theorem 1; confirm
     the closed-walk theorem name in the package before saying so); the rooted Hashimoto-Bass local formula as used.
 (b) Closed, not formalised (the formalisation is the open part): Guttmann-Jensen's diamond polygon counts (Q4); Joyce's closed form for
     diamond's Green function (Q5); Herrero's and Benito et al.'s enumerations (the counts of Q1, Q2); the infinite-graph zeta results
     of Grigorchuk-Zuk and Lenz-Pogorzelski-Schmidt for each stacking (Q6).
 (c) Open mathematics: local laws for open walks (Q1, Q2); Nagle's entropy difference to all orders (Q3); uniform statements over all
     stackings (Q6, beyond what Theorem 1 gives at once); Xu-Lin-Zhang (Q7).
 (d) (DICTO 28 Nov: "and truly still open questions"): long-standing problems open in the literature itself, which our setting touches
     but does not claim to close. Candidates, each to be confirmed open from a current source before printing: the exact connective
     constant of the diamond lattice (known exactly only for the honeycomb, Duminil-Copin and Smirnov); the exact residual entropy of
     ice (Pauling's estimate, Nagle's series; no closed form); Xu-Lin-Zhang's question on S_h and S_c (moved here from (c)).
     (c) keeps only the new questions our own results raise (Q1-Q3 laws, Q6 uniform statements).

### Milestone 1 DONE (28 Nov 2026): one flip is one twist (lean/LoopEquality/Twist.lean, 230 lines)
Built in the entry workspace (Lean v4.35.0-rc2, Mathlib v4.35.0-rc2): `lake build LoopEquality.Twist` completed, no errors, no
warnings; axioms of every main theorem: propext, Classical.choice, Quot.sound only. Proved: `flipAt_isStacking` (the flipped
stacking is a stacking), `flipAt_hex` (the c/h letter changes at bilayer k and nowhere else), `flip_is_twist` (Lemma 1: the half-turn
p -> c - p of the far half, c = 2 sigma(k) mod 3, carries sites onto sites of the flipped network, fixes the root half, and within each
half preserves bonds and non-bonds), `halfturn_two_points` (Lemma 2). Uses the published definitions (namespace LoopEqualityProof).
The file sits in the entry workspace as an extra module only; the Palomar entry's own files are unchanged.
Next: Milestone 2 (cut lemma: the vertical bonds of bilayer k are the only bonds between the halves; arcs, crossing sets; Theorem A).

### Milestone 2 DONE (28 Nov 2026): the cut, the surgery and Theorem A for at most two crossings
Files (built, no errors or warnings; axioms propext, Classical.choice, Quot.sound only):
- Surgery.lean (2a): `bond_symm`; the cut lemma `cut` (a far-root bond is the vertical bond of bilayer k); `crossing_bond_flip`;
  the surgery `surg` on ordered edges with `surg_bond_iff` (bonds before iff after) and `surg_surg`.
- Polygons.lean (2c part 1, replaces the ordered-edge Degrees.lean of 2b): the surgery `surgS` on unordered edges (`Sym2 Atom`),
  `degS_surg_root`, `degS_surg_far` (degrees kept when the half-turn keeps the crossing edges).
- TheoremA.lean (2c part 2): polygon = minimal nonempty closed (even-degree) set of bonds; `even_card_cross` (parity: a closed
  loopless edge set crosses the cut an even number of times); `surgery_polygon` (Theorem A for polygons crossing bilayer k at most
  twice: the surgered set is a polygon of the flipped network, same number of edges, same crossing edges).
Scope (stated exactly): the formal Theorem A is the n <= 2 case, which is all that Corollary A1 uses; the n = 4 symmetric cases
(parallelogram, toggle mirror) of the paper are not formalised.
Milestone 2d DONE (28 Nov): `bijOn_surgery` (Corollary A1 at one flip: for a set S of at most two crossing edges kept by the
G (flipAt sigma k), and equal counts for every length and crossing profile).
  half-turn and v in the root half, the surgery is a bijection between the polygons through v with crossing edges S in G sigma and in
  G (flipAt sigma k), keeping the number of edges) and `bijOn_two_crossings` (S = the vertical bonds at p != q, centre p + q by
  Lemma 2). Built, standard axioms only. The case S = {} (no crossing) is `bijOn_surgery` with any centre c = 2 sigma(k).
Next: Milestone 2e: all bilayers at once (Corollary A1 in full: change the letters one at a time; a polygon of length l meets only
finitely many bilayers, #102 Lemma 4) -- then Milestone 3 (Theorem B).
Milestone 2e DONE (28 Nov): CorollaryA1.lean. `ncard_polysA1_flip`: for an atom v in the root half of bilayer k and every length l,
G sigma and G (flipAt sigma k) have the same number of polygons through v with l edges crossing every bilayer at most twice. The
half-turn centre is read from each polygon's own crossing set (`centreOf`: p + q for the vertical bonds at p != q; polygons not crossing
k are unchanged); `crossN_surg` (the surgery keeps the crossing number at every bilayer); `cross_eq_vert`; `flipMap_flipMap`. Built,
standard axioms only. Counts as Set.ncard (equal also when infinite; finiteness is not needed for the equality).
Next: Milestone 2f: from one flip to every stacking (flips below v by the mirror k -> -k; finitely many flips; locality).
Milestone 2f-1 DONE (28 Nov): Relabel.lean. `ncard_polysA1_relabel` (the whole-network half-turn p -> c - p, c = 2a, maps G sigma
at v onto G (tog a o sigma) at htA c v: equal counts); `ncard_polysA1_mirror` (bilayer j -> -j with lower/upper exchanged: equal
counts); `ncard_polysA1_flipBelow` (a flip below v keeps the counts at v: mirror + the flip above, `mirS_flipBelow`). Built, no sorry,
standard axioms only. (A first attempt via relabelling alone did not close; replaced by the mirror before any build was claimed.)
Next: 2f-2 (any finite run of c/h flips keeps the counts; stackings with the same c/h word near v) and 2f-3 (locality).
Milestone 2f-2 DONE (28 Nov): FlipRuns.lean. `flipFor v sigma k` flips the c/h letter of bilayer k keeping the positions on v's
side (above by flipAt when v is in the root half, below by flipBelow otherwise); `flipBelow_hex`, `flipFor_hex` (the c/h letter
changes at k only); `ncard_polysA1_flipRun` (any finite run of such flips keeps the counts at v, every length); `flipRun_hex` (after a
run, the letter at j is sigma's flipped once per occurrence of j). Built, no sorry, standard axioms only.
Next: 2f-3, locality (a polygon of length l through v stays within bilayers |j - v.1| <= l; stackings agreeing there have the same
polygons), which together with 2f-2 gives Corollary A1 for every stacking.
Milestone 2f-3 DONE (28 Nov): Locality.lean. `must_cross` (a polygon through v that reaches the far side of a cut with v on the root
side crosses it, by minimality); `reach_bound`, `reach_bound_below` (every atom of a polygon through v with l edges lies within
bilayers v.1 - l - 1 .. v.1 + l + 1; different cuts are crossed by different edges); `polysA1_local` (stackings agreeing on those
bilayers have exactly the same polygons). Built, no sorry, standard axioms only.
Next: 2f-4, the assembly: Corollary A1 for every pair of stackings with v a site of both (flip run on the window from 2f-2, locality,
a relabel fixing v's letter when the next letter differs, and a lattice translation).
Milestone 2f-4 DONE (28 Nov): Assembly.lean. Lattice translations (`ncard_polysA1_translate`); positions from the c/h word
(`eq_up`, `eq_down`, `eq_window`); `flipRun_at_v`; and **`corollaryA1`: for any two stackings sigma, tau and any atom v that is a site
of both, and every l, the polygons through v with l edges crossing every bilayer at most twice are equally many** (flip the differing
c/h letters on the window, relabel by tog of v's letter if the next letter differs, translate back to v, locality). Built
(lake build LoopEquality.Assembly, 8940 jobs), no sorry in any file, axioms propext, Classical.choice, Quot.sound only.
MILESTONE 2 COMPLETE. Scope, stated exactly: the count is over all such polygons (every bilayer crossed at most twice), not split by
crossing profile; the n = 4 symmetric cases of Theorem A are not formalised.
Next: Milestone 3, Theorem B (the exact local formula for the rest: product structure, symmetrisation, locality f = all - bad).

### Milestone 3 design (28 Nov): Theorem B in Lean
Theorem B (study 2026-11-15-polygon-bijection §3): p_l(v; G') - p_l(v; G) = -1/2 sum A_w A_f. Formal route, each step built and committed:
- 3a Linkages: `LAdj L a b := s(a,b) in L and a != b`; `Conn L := ReflTransGen (LAdj L)`; `IsLinkage L B` (ends B of degree 1, other
  atoms degree 0 or 2, no nonempty closed subset, no loops); the PATH LEMMA: in a linkage each end is connected to exactly one other
  end (degree <= 2 and acyclic => components are paths). Mathlib has Reachable / ReflTransGen but, as far as found, not this lemma: it
  is the main new work of Milestone 3.
- 3b Product structure: a polygon crossing k at the points S is a root linkage plus a far linkage with ends at S whose pairings join
  into one cycle on S, and conversely (both directions).
- 3c Flip transfer: by Lemma 1 the twist maps far linkages of G with ends gS and pairing gM onto far linkages of G' with ends S and
  pairing M (bijection, sizes kept).
- 3d Counting: finiteness of linkages of a given size near S (locality as in 2f-3), the translation-weighted root counts w, and the
  symmetrisation algebra -> Theorem B.
- 3e Locality of A: f = all - bad for n = 4 (needed before the l = 18 tables of Milestone 5).
Compute: all Lean checks and builds on the compute host (entry workspace), as for Milestones 1-2.

### Palomar-ready (28 Nov 2026; DICTO: "make sure all parts are engineered for running on Palomar register without further work")
The new modules now live in the entry itself (entry/LoopEquality/*.lean, the canonical copy; the duplicates under lean/ were removed)
and the entry carries the new theorem in Palomar's layout:
- Challenge.lean: plain definitions (edgeDeg, IsPolygon, IsAbove, Crosses, crossings, polysAtMostTwice) and `corollaryA1` with sorry;
  Solution.lean: the same definitions word for word, transfer lemmas, and the proof from `LoopEqualityProof.corollaryA1`;
  comparator.json: 18 theorems; formalization.yaml describes Corollary A.
- Preflight on the compute host (entry branch `stackings`, commits 60150fe, 4a9ce3b): source checker pass (module headers, file sizes);
  18 proof sorries in Challenge = 18 compared theorems; no sorry/native_decide in proofs (mentions only in comments); clean build
  8955 jobs; comparator (job palomar-loop-v2-comparator): con-ron accepted 17395 declarations (--verified), nanoda accepts, Lean
  kernel accepts, "Your solution is okay!"; negative control (job palomar-loop-v2-negctl): statement changed l -> l + 1 rejected
  ("Challenge and solution theorem statement do not match: 'DictoLoopEquality.corollaryA1'"), Challenge restored.
- Not run here (as on 15 Nov): Palomar's GitHub workflow itself (needs a public repository at a fixed commit), Ruby metadata validator.
Rule for every later milestone: each new theorem goes into the entry the same way (Challenge + Solution + comparator) and the
comparator plus a negative control are rerun before the milestone counts as done.
PUBLISHED (28 Nov 2026, DICTO "publish repository"): https://github.com/DICTOR-Master/loop-equality-lean (public), main = efd98a2
(the entry branch `stackings`: Theorem 1 + Corollary A, 18 compared theorems). History checked before publishing: authors "DICTO"
with a local placeholder address, no machine names, paths or personal e-mail. The compute-host repository keeps its old main
(26fc584) untouched; its branch `stackings` is what was published. Palomar submission itself is DICTO's (fixed commit efd98a2...).
Milestone 3a DONE (28 Nov): entry/LoopEquality/Linkage.lean. `handshake`; `partner_exists` (an end is joined to another end, by
parity); `compGraph` (the component as a connected Mathlib SimpleGraph), `degree_compGraph`, `ends_le_two` (a component holds at most
two ends, by Mathlib's Connected.card_vert_le_card_edgeSet_add_one), `partner_unique`. So in an edge set with degrees <= 2, each end
has exactly one partner: the pairing of a linkage is well defined. Built, standard axioms only.
Next: 3b product structure. After Theorem B: Milestone 4 (f = all - bad; six-crossing terms vanish to l = 20) and Milestone 5
(length-18 tables by kernel decide as certificates), each Palomar-ready (DICTO 28 Nov: "and length-18 milestones").
Milestone 3b part 1 DONE (28 Nov): entry/LoopEquality/Product.lean `all_edges_of_touched`, `propagate` (a subset with even degree at
every degree-2 atom of K contains all of a path of K once it contains one edge of it). Built, standard axioms.
3b part 2 NEEDS FIRST (found 28 Nov): `polygon_deg_le_two`: a minimal even edge set (our IsPolygon) has every degree <= 2. Standard
(a circuit is a cycle) but not yet proved. Route: if deg_E x >= 4, take e = s(x,y) in E; in E \ {e}, x and y are joined (parity, as in
`partner_exists`); a Mathlib walk between them -> `Walk.bypass` (a path, `bypass_isPath`) -> cycle `cons e path`; its edge set F is
even (`Walk.IsTrail.even_countP_edges_iff` with u = v) and has degree 2 at x (path endpoint: `neighborSet_toSubgraph_endpoint`), so
F is a proper even subset of E: contradiction. Bridge needed: Walk.edges (nodup for trails) <-> our Finset (Sym2 Atom) and degS.
Then 3b part 2: polygon -> (root part, far part) are linkages ending at the crossing points, and no proper set of crossing points is
closed under both pairings (else the paths through it + their vertical bonds form a smaller closed set); 3b part 3: the converse by
`propagate` (a closed subset contains a whole path once it meets it, hence closes up a set of crossing points under both pairings).
Better route for `polygon_deg_le_two` (chosen 28 Nov; avoids counting at a vertex of a walk): E minimal even, e = s(x,y) in E,
E' = E \ {e}. (1) x, y joined in E' (parity). (2) K := (edges of E' inside the component of x) + e is even and inside E, so K = E:
E' is connected on the atoms of E. (3) E' has no cycle: a Mathlib cycle walk in it gives an even nonempty edge set (via
`Walk.IsTrail.even_countP_edges_iff`, edges nodup) strictly inside E. (4) So E' is a tree on the atoms of E: |E'| = |V| - 1
(`IsTree.card_edgeFinset`), |E| = |V|. (5) Handshake: degrees >= 2 summing to 2|V| are all 2.

## READINESS COUNTDOWN (DICTO 28 Nov: "count down readiness as we go ... till Palomar paper is fully ready with all requirements")
Done on 28 Nov: Corollary A in the entry; finiteness (`polysAtMostTwice_finite`); every site counts the same
(`corollaryA_everySite`, vs diamond's site); 20 compared theorems; comparator accepted (con-ron 17,765 declarations, nanoda, Lean);
negative controls rejected; repository public.
Remaining (22), struck off as they pass:
Lean / Palomar entry: 1 degree lemma `polygon_deg_le_two` · 2 product structure (3b) · 3 flip transfer (3c) · 4 counting and
Theorem B (3d) · 5 Theorem B in the entry (Challenge/Solution/comparator + negative control) · 6 Corollary A profile by profile ·
7 non-emptiness witness (a hexagon at l = 6) · 8 Challenge header, results list, naming, #102 Version 6 source · 9 README and
formalization.yaml for all theorems; new public commit · 10 length-18 law (Milestones 4, 5) · 11 notability re-score.
Paper #125: 12 title (DICTO) · 13 Theorem B section · 14 two figures · 15 correlation table and OEIS trail · 16 compared vs library
statements; Fable wording fixes · 17 general OEIS acknowledgement · 18 Thorpe "first formal proof" check · 19 open problems confirmed
open · 20 Benito et al. opened · 21 second Fable attack after Theorem B · 22 DICTO's final read ok (then Zenodo release; Palomar
submission is DICTO's).
Item 1 DONE (28 Nov): entry/LoopEquality/Degree.lean `polygon_deg_le_two` (tree route), built, standard axioms. Countdown 21.
Item 2 (product structure) formal shape: `IsLinkageOn L B` (degree 1 on B, 0 or 2 elsewhere, no nonempty closed subset, no loops);
`SingleCycle P R F` (no nonempty proper Q of crossing points closed under both pairings Conn R (low p) (low q), Conn F (up p) (up q));
`parts_to_polygon` (root linkage + vertical bonds + far linkage + SingleCycle = polygon; proof by `propagate`) and `polygon_to_parts`.
Item 2 DONE (28 Nov): Parts.lean `parts_to_polygon`, `polygon_to_parts` (both directions of the product structure), whole library
builds, standard axioms. Countdown 20 (items 18-20 literature checks also done: papers/2026-11-28-loop-equality-lean/literature-checks).
Item 3 DONE (28 Nov): Transfer.lean flip_transfer (involution lemmas linkage_image, conn_image), built, standard axioms. Countdown 16.
Item 4 design (28 Nov, decision 1 given to DICTO): Theorem B in Lean in PER-SITE form: for v on the root side of k, polygons of G'
through v = sum over crossing sets S (finite: inside box v (2l)), pairings M, M' (single cycle) of w_v(S, M) * f(c - S, c - M'),
w_v = root linkages of G through v, f = far linkages of G (flip transfer). Then Delta = -1/2 sum A_w A_f by finite-sum algebra.
Equivalent to the paper's translate-weighted form; the paper will quote the Lean form.
Step 4a: root bonds unchanged by the flip (`bond_root_flip`).
DICTO 28 Nov on decision 1: "lets do it your way first and by sites if further proof is required after next attack" -> per-site
form now; revisit after the second Fable attack.
Item 4 progress: Counting.lean `ncard_polysCross` (product structure as a count), `ncard_partsCross_flip`, `theoremB_count`
(polygons of the flipped stacking crossing at P = pairs of G-parts with far ends at c - P, half-turned far part closing one cycle),
built, standard axioms. Remaining for item 4: sum over P (finite, in the box) and the -1/2 sum A_w A_f algebra.
Item 12 DONE (28 Nov): title = option 1, DICTO: "1 with proviso of possible slight change later if prudent otherwise ok". Countdown 15.
Item 4 DONE (28 Nov): TheoremB.lean `theoremB` (flip formula: #polys(flipAt sigma k) = #polys(sigma) + sum over nonempty crossing
sets P in the window with vertical bonds of (#FlipParts - #PartsCross), all counted in G sigma), with ncard_polys_sum,
polysCross_empty_flip, root_of_no_cross. Built, standard axioms. The -1/2 sum A_w A_f symmetrisation is finite algebra on top, needed
only for the locality tables (item 10). Countdown 14.
Item 5 DONE (28 Nov): Theorem B in the entry (Challenge/Solution, comparator 21 theorems: con-ron, nanoda, Lean accept; negative control l -> l+1 rejected 'do not match: theoremB'). Countdown 13.
Item 7 DONE (28 Nov): Witness.lean hexagon through diamond's (0,(0,0),0), polysA1_diamond_six_pos; entry theorem polysAtMostTwice_diamond_six_pos (22 theorems): comparator accepts, negative control (6 -> 7) rejected. Countdown 12.
Item 8 DONE (28 Nov): Challenge header lists Corollary A, the witness and the flip formula, names them (Corollary A of #102; Theorem B), sources #125 (its DOI is written in at release, with item 9).
Paper items 13 (Theorem B section), 15 (correlation table + OEIS trail), 17 (OEIS acknowledgement) DONE (28 Nov); #102 v6 cited for Corollary A/Theorem B; draft PDF rebuilt. Countdown 8: Lean 6, 9, 10, 11; paper 14 figures, 16 library comparison (incl. A038515 factor), 21 second Fable, 22 read ok.
Item 6 DONE (28 Nov): every step generalised to a crossing condition Q (PolysQ); corollaryA_profile in the entry (23 theorems; con-ron accepted 18893 declarations; nanoda, Lean accept; negative control bound 2 -> 3 rejected). DICTO 28 Nov: full #102 §5 scope before release (new items: Theorem 8 per profile; -1/2 sum A A algebra; locality + Lemma 7; Theorem 5(a),(b) tables).
Countdown item 1 (Theorem 8 per profile) DONE 28 Nov: entry 24 theorems, con-ron 18903 declarations, negative control rejected.
Item 2 design (28 Nov): Theorem B, -1/2 sum A_w A_f form, per site. 2a pairR/pairF (relations on P from Conn R / Conn F),
OneCycleRel P M M' (SingleCycle iff OneCycleRel of the pairings). 2b linkages with r edges ending at P lie within 2r of P (finite).
2c #PartsCross = sum over M, M' (subsets of P x P), r + |P| + s = l, OneCycleRel: W(P,M,r) * Fc(P,M',s). 2d Fc in the flipped
stacking = Fc(c - P, c - M') before (flip_transfer). 2e symmetrisation over a g-invariant finite family of crossing sets.
Countdown item 2 (Theorem B in #102's form) DONE in library 28 Nov: Pairings.lean + BSym.lean theoremB_sym (2*Delta = - sum A_w A_f over a half-turn-closed family of crossing sets), built, standard axioms. Next: into the entry.
Item 2 in the entry 28 Nov: theoremB_symmetric (25 theorems; con-ron 19027 declarations; negative control 2* -> 3* rejected).
Item 3: Lemma7.lean term_zero_of_large (terms with 3|P| > l vanish: only |P| <= 6 for l <= 20), built, standard axioms. NOTE: per site, the 6-crossing terms vanish only after summing over translates of P when the 6-bond side is the root side (#102 weights the root side over translates); the far 6-bond side vanishes termwise.

## Theorem 5 plan (Fable review, 28 Nov; advisory, unmeasured timings)
Feasible. Shortcuts: (1) minimal-size lemma L5 (a side with s = |P| edges is all 2-bond arcs, unique and disjoint; A = 0 there;
gives Lemma 7) -> tables only to F <= l - 10: 48 meeting pairs (l = 16), 720 (l = 18), 7713 (l = 20), not 74,493; (2) one c/h
letter per half; (3) Delta = Y - X as a join of two short lists of meeting pairs (no table in the kernel). Transfer matrices /
generating functions NOT sound for self-avoiding polygons. Per-site sums need translation regrouping (L4) for the root weight.
Statement (b) as differences from diamond, no absolute constants: p18(v;sigma) + 12h(k-2) + 30h(k-1) + 42h(k) + 24h(k+1) =
p18(v0; diamond); p20: 30, 114, 204, 12. Diamond's 349236 / 2362200 only as a labelled hypothesis. Lemma list L0-L10 (~2500-3500
lines), milestones: M0 kernel pilot (Nat-coded half, arc search, meeting pairs, join; #eval vs halves.py, then decide +kernel timing)
-> M1 far flips (a) l <= 10 -> M2 single arcs, linkage = arcs, (a) l <= 12 -> M3 locality, regrouping, L5, (a) l <= 14, Lemma 7
-> M4 enumerators, (a) l <= 16 -> M5 l = 18 law -> M6 l = 20 law. Fallback if slow at l = 20: chunk, pack paths, 3-fold turn,
toggle identity; else release l <= 18 machine-checked, l = 20 checked outside Lean.
M0 PILOT (28 Nov): Nat-coded half (pilot/Pilot.lean in the entry workspace, not in the library) reproduces Python exactly (30/168 arcs, 384/5760 raw meeting triples); kernel decide: fmax 6 in 3 s, fmax 8 in 17 s (incl. ~1 s start). fmax 10 running.
M0 fmax 10: kernel 231 s (61704 raw triples) -> brute force feasible for all Theorem 5 tables. M1 DONE: Short.lean theorem5a_short (l <= 11: every site = diamond, all polygons), built, standard axioms.
Entry 26 theorems (theorem5a_short), con-ron 19043; pilot moved out of the entry to studies/.../pilot (it broke the source rules: 'must use the module header keyword'; caught by check-lean-sources, fixed same session).
M2 progress: Parity.lean theorem5a_odd (no polygon of odd length); SingleArc.lean Fc_two (two-point far counts unchanged by the half-turn: flip transfer about c, then about the midpoint). Built, standard axioms.
L5 (far, minimal size) design (28 Nov): with |F| = |Q| every edge holds exactly one end (end -> edge injective, card equal);
each non-end atom is a lower atom (k+1, m, 0) of degree 2 joined to two ends p, q (an arc p - m - q). Mid-swap m -> p + q - m
(the centre of the other triangle on p, q) maps minimal far linkages of tau onto those of any tau' with tau' k = tau k and
tau' (k+1) the other letter: so Fc_tau(Q, M, |Q|) = Fc_tau'(Q, M, |Q|); with fc_transfer: Af(P, N, |P|) = 0.
L5 far DONE: Minimal.lean Af_min (far asymmetry at size |P| is 0: middle-atom swap m -> p+q-m is a bijection of minimal far linkages between tau and flipAt tau k, then fc_transfer). Built, standard axioms.
Theorem 5 (a) at l = 12 DONE (theorem5a_12; Twelve.lean term_zero_12, flip_keeps_12; Theorem5.lean FlipLaw, corollaryFL). With theorem5a_short (<= 11) and theorem5a_odd: (a) holds for all l <= 13. Next: l = 14 (needs the root side at minimal size with translation regrouping, L4).
l = 14 plan (28 Nov): terms have |P| in {2, 4}; |P| = 2 vanish (Fc_two); |P| = 4 with sizes even (rootL_card_even, farL_card_even):
(6,4) vanish (Af_min); (4,6) root minimal: per site, cancel in pairs by an involution on (P, M, R) with v in R: half-turn about
v's own crossing point (v an end) or about the midpoint of v's arc (v a middle), then the middle swap; it fixes v and turns
A_f into -A_f (A_f antisymmetric under every good half-turn: far counts are translation-invariant). Steps: Fc translation
invariance; the root side through the mirror (root linkages of sigma at k = far linkages of the mirrored stacking at -k).
l = 14 progress (28 Nov): Pairing14.lean: farSet_htS, swapF_htS (swap commutes with the half-turn), pairMap (half-turn then
swap: lands in the half-turned set, involutive), count_sym (equal counts for conditions it keeps), cond_end, cond_mid, mirror
transport Wc_mir. Remaining for l = 14: (i) support: W(P,M)*Af != 0 -> P in the window (polygon); (ii) the arc at v is unique
(mid uniqueness: decide over shortVecs); (iii) Finset.sum_involution on (P, M) with centre 2 p0 (v an end) or p + q (v a middle);
(iv) flip_keeps_14, FlipLaw 14, theorem5a_14, entry.
Theorem 5 (a) at l = 14 DONE (28 Nov): Fourteen.lean. window_of_term (a non-zero term lives in the window: its parts close
into a polygon, of sigma or of the flipped stacking); minFar_finite; cenAt / cenSet (centre of the arc at v); Wc_cen (the
minimal root count through v split by centre, via the mirror); Wcen_g (count kept by the pairing map about that centre);
f14_g (each centre's part changes sign under its half-turn), f14_sum (Finset.sum_involution), term14 (every other term is 0),
sumWc_14, flip_keeps_14, theorem5a_of_law (the l = 12 assembly for any l), theorem5a_14, theorem5a_upto15.
Axioms: propext, Classical.choice, Quot.sound. Entry: theorem5a_upto13 -> theorem5a_upto15 (27 theorems); comparator v12
and negative control (l <= 15 -> l <= 16) running.
Comparator v12 (28 Nov): "Your solution is okay!", 19321 declarations, three kernels; negative control (l <= 15 -> l <= 16)
rejected ("do not match: theorem5a_upto15"). Next for l = 16: the minimal-root cancellation for any l (removes the (4, 8)
terms); the (6, 6) terms with |P| = 4 need locality (item 3) and the counting tables (item 4, 48 meeting pairs).
minRoot_zero DONE (28 Nov, MinRoot.lean): the minimal-root terms of Theorem B sum to zero at EVERY length (the l = 14 argument
for any l). At l = 16 only the (6, 6) terms with |P| = 4 remain; all such linkages are flat (two sublayers next to the cut).
l16/l16_terms.py (dbb): sum over P, M != N of W(P,M,6) * A_f(P,N,6) = 0 for all 4 letter patterns x 2 site kinds (FINAL ok);
60 / 36 (P, M) carry non-zero products that cancel only across translates of P (#102's weighted root side, probe16.py:
both asymmetries sit on one pairing per shape). First run had a bug of mine (disjoint 2-arc + 4-arc = 8 atoms, tested 7, so
it counted pairs meeting in one atom); found by comparing shape by shape with #102's probe16 (12 shapes, +-1 / -+5).
Lean route for l = 16: (i) A_f(P,N,6) = meet(gP,gN) - meet(P,N) (single-arc products are half-turn symmetric, Fc_two);
(ii) translation regrouping of the root count (atoms of v's kind on a 6-edge linkage: always 5 ends-sublayer, 3 lower);
(iii) support: A_f(S,N,6) != 0 only on the pairing of S that holds the meeting shape; root likewise via the mirror.
Items 2-3 (28 Nov): Split.lean (compPart / restPart of a linkage are linkages on the ends joined / not joined to x0, no common
atom; linkage_union joins atom-disjoint linkages; conn_union_left; conn_level_bound + farL_in_box: every atom of a linkage
lies within 2|L| of an end; farSet_finite). FourPoint.lean fc_four: far linkages on {a,b,c,d} paired a b | c d = pairs of
atom-disjoint arcs. Meet.lean: fc_four_meet (count = sum_i Fc(ab,i) Fc(cd,s-i) - #meeting pairs) and Af_four (far
asymmetry = #meeting pairs at gP - #meeting pairs at P, via Fc_two). Standard axioms.
Next: pairing relations of 4-end linkages are matchings; verified arc enumeration (arcs of length <= 4 for l = 16); the
root side by the mirror; regrouping over translates; the finite check.
Item 4, verified arc search (28 Nov): Path.lean (path_linkage: a simple path is an arc; arc_to_path: every arc is a simple
path; conn_two_ends; path_unique; fc_two_paths: Fc({a,b}, i) = number of simple far paths). Enum.lean (computable nbrs /
ext with mem_ext = exact specification, ext_nodup, fc_two_enum: arc counts are list lengths). Kernel test on diamond: 63 far
paths of 4 edges from an end atom, 24 of them arcs (= #102's 30 arcs of length <= 4 minus the 6 of length 2); decide ~3 s.
Next: meeting pairs and root counts through v from the enumeration; reduction of the sum over crossing sets to a finite
candidate list; normalisation of the stacking (only the letters near k matter) and of v; the l = 16 check by decide.
l = 16 assembly (28 Nov): Matching.lean (linkage_four, pairF_four: a 4-end linkage pairs its ends by a matching).
Regroup.lean: Wc_translate, Af_translate (lattice translations), class normalisation nrm by coordinate sum (shift,
nrm_trP, shift_nrm), regroup: sum over crossing sets of G v = sum over class representatives S and lattice translates of v
(G invariant under joint translation). Next: G for l = 16 and its invariance; Z = normalised meeting shapes from the arc
enumeration with a completeness proof; T(S); stacking normalisation; decide.
Full local preflight v12 (28 Nov): clean build, source rules, 0 sorry/native_decide, 27 compared theorems all with standard
axioms, comparator ok on con-ron / nanoda / Lean kernels, metadata parses, git clean: FINAL ok. Entry README and
formalization.yaml updated to 27 theorems and Theorem 5 (a) to l = 15 (l = 16 and the laws at 18, 20 listed as not formalised).
l = 16 (28 Nov, cont.): Sixteen.lean (G16, G16_translate, bonds_of_Wc, G16_support, term16, sumWc_16_iff: the change at
l = 16 is minus the sum of the (6,6) terms; T16, near_of_Wc, mem_T16, sum16_regroup). FourPoint.fc_four_pred. PathPairs.lean
(arcList, ncard_arcPairs_cond: arc pairs with an atom condition = filtered products of enumerated path lists). Counts.lean
(meetCountL, throughCountL; ncard_meetPairs, Wc_four via the mirror, Af_four_enum). Mt.lean (the three matchings; root and far
pairings carrying linkages are matchings; G16_mt). Remaining: the shape list Z with completeness, stacking normalisation,
the kernel check.
l = 16 (28 Nov, cont. 2): Weighted.lean (sum_through_eq_weighted: summing the root count through v + 3f over all shifts f
= weighted root count, each pair of root arcs weighted by its atoms of v's kind; so only v's layer and sublayer matter).
ShapeVal.lean (oneCycle_two, not_oneCycle_self; wR, aF, shapeVal; shape_sum: the (6,6) terms of a shape summed over the
translates of v = shapeVal, an explicit computable six-term sum). Mistake fixed same session: a new module named Counts.lean
overwrote the walk-count module of that name (restored from git; arc counts now ArcCounts.lean; guard: ls before creating a
module, full build before commit).
Design note for the last step: a deduplicated list of normalised shapes is too costly for the kernel (about 15k candidates).
Planned instead: anchor each labelled meeting pair of far arcs at the start of its first arc (no normalisation, no
deduplication): sum = sum over anchored meeting pairs of [weighted root count at gP - at P]; the far meeting pairs are
enumerated from the anchor (first arc from b0, second arc from every end point f in the 12-box, kept if it meets the first).
l = 16 kernel feasibility (28 Nov): l16/shapes16.py: diamond's far letters give 384 anchored meeting pairs (= the M0 pilot's
384), 68 crossing sets, 17 normalised shapes with half-turn images (l16/shapes16-diamond.txt). shapeVal over the 17 shapes
sums to 0 for v = lower atom of bilayer 0 and for v = upper atom of bilayer -1 (per-shape values +-5, #102's weights).
Kernel: with sums restricted to arcs of 2 and 4 edges, `decide +kernel` of the 17-shape total takes about 85 s, standard
axioms. Remaining: restricted sums = full sums (no arcs of other lengths), shape list per far pattern with completeness,
letter locality (far letters k, k+1; root k-1, k), v kinds, assembly into flip_keeps_16 and the entry.
l = 16 assembly (28 Nov, cont. 3): ArcLen (arcs have even length >= 2; sums reduce to lengths 2 and 4), Height (arcs of
<= 4 edges stay in bilayers k, k+1), LetterLocal (G16_congr: only the letters of bilayers k-1, k, k+1), Complete16
(path translation; candQuads generator, 384 candidates for diamond's letters = the pilot's 384; G16_complete), Final16
(shapeVal4 fast form, v kinds, wR4_zero), Data16 (shape lists zq1, zq2 from l16/shapes16.py; kernel checks hcheck16,
zq_props, sum16_kernel over 9 letter patterns x 3 kinds of v), Law16 (flip_of_sum, sumG16_zero, flip_keeps_16_norm,
normalisation to any bilayer and letters, flipLaw_16, theorem5a_16, theorem5a_upto17). Law16 checks against a stub of
Data16 (sorry in the three kernel facts); the real Data16 build: first run hit the kernel's default heartbeat limit on
hcheck16 and sum16_kernel (zq_props passed); rerun with maxHeartbeats 0 on those two (job lean-data16b).
SCOPE 2 PREFLIGHT-READY (28 Nov): entry commit a3482af (branch stackings): Theorem 5 (a) for l <= 17 (theorem5a_upto17),
27 compared theorems, standard axioms. The l = 16 kernel checks (Data16, generated by l16/gen_data16.py) are 1,507 small
decide +kernel evaluations: far asymmetries per far letter, root weights per root letter and kind of v (two stackings,
Split16), completeness in one piece per start point of the second arc. First version as one big decide needed 49-54 GB
(OOM in the comparator); split version: build 9.6 min, 5.7 GB; comparator 17.4 min, 9.2 GB; full local preflight from a
clean build FINAL ok in 28.5 min, peak 9.8 GB (registry runner: 16 GB, 5.5 h budget). Negative control (l <= 17 -> 18)
rejected. #125 draft updated to scope 2 (Lemmas 17-20, Theorem 21, Figures 1-2, checks table); draft PDF in the reading folder.
Not pushed anywhere: the entry has no public remote on the build host; DICTO's go needed.
Second (Fable) review of #125 and the entry (28 Nov): approve after must-fixes; all findings judged and applied.
Entry: polysThrough_finite compared (28 theorems), Challenge docstring and formalization.yaml scope brought to the
scope (commit 63222b2). Numbers now on file: comparator v14 (commit a3482af): con-ron 23,856 declarations, 17.4 min, job
peak 9.2 GB; preflight v14 clean build 9000 jobs, 28.5 min, peak 9.8 GB (logs palomar-loop-v14-comparator,
palomar-loop-preflight-v14 on the build host); length 18 sizing: l16/shapes18_size.out (s = 8: 5,376 anchored meeting
pairs, 524 sets, 131 classes; s = 6 control 384 / 17). Preflight v15 and negative controls on 63222b2 running.
Theorem 5 (b) plan (DICTO agreed all four decisions, 28 Nov): l = 18 first; Boolean checker proved equal once (control:
reproduce l = 16 faster); arc_layer for 8-edge arcs. Decision 3 (only four-crossing terms needed) holds from #102's study data:
studies/2026-11-15-polygon-bijection/data/law24/law-drop6.txt (six-crossing terms dropped) gives at l = 18 and l = 20 exactly
Theorem 5 (b) of #102 (line 16: "CHECK l=18 law = Theorem 5 of #102 ... ok"; line 7: l = 20 law, equal to #102); the drop
fails first at l = 22. Six-crossing terms at 18 and 20 have a side of minimal size (Lemmas 17, 18). Remaining terms: four
crossing points, (R, F) = (6, 8), (8, 6) at 18; (6, 10), (8, 8), (10, 6) at 20 (A != 0 needs >= 6 bonds per side).
Where the l = 16 kernel time goes (jobs l18-prof16, l18-split16, 28 Nov): Data16.lean alone 9.5 min, peak 6.5 GB; 539 of
~570 s are kernel type checking. Each kind alone (Mathlib import included): root weights wr (918 checks) 288 s, 5.1 GB;
completeness pc (486) 150 s, 4.6 GB; far asymmetries af (102) 102 s, 4.2 GB, i.e. about 1 s per far check. At 18 the far
side has 131 classes per letter (17 at 16) and arcs of up to 8 edges, so the same encoding scales by well over an order of
magnitude: the new checker must cut the per-check kernel cost first in the far evaluation (aF4) and the root weights (wR4).
Encoding pilots for Theorem 5 (b) (28 Nov, l18/pilot_nat.py, l18/pilot_tab.py; same 102 far values as Data16, all agree):
- current af checks: ~99 s kernel (102 s file, 2.7 s header), 4.2 GB;
- pilot 1, Nat-coded atoms (offset 129 = 3 * 43, sites by Nat % 3, neighbours generated): 24.4 s kernel, 1.8 GB (4x);
- pilot 2, arcs enumerated once per (letter, length) from the origin as literal tables grouped by end point, each checked
  once against the enumerator; shape checks translate and read the tables: about 2 s kernel for the 102 checks plus the 4
  table checks, 1.6 GB (about 50x). Micro-profile: re-enumerating arcs per shape was the cost (2 steps ~0.1 s).
Controls: a changed value rejected; a corrupted table entry rejected by its table check. The pilot's table check is length +
containment; the real one adds Nodup (then the table is exactly the enumerator's set).
Next: the proved version: (1) Nat encoding injective and nbrs/ext commute with it; (2) table check => table = arcList up to
order; (3) translation (farPaths_translate); (4) the same for root weights (wR4) and completeness (pc); control: all of l = 16
re-proved with the new checker, timed against today's 9.5 min / 6.5 GB; then l = 18.
29 Nov: ArcTable.lean (branch law18 of the entry, commit 2dd9dbe; full build 9001 jobs; standard axioms): ext commutes
with lattice translation (ext_posA); integer keys keyZ, injective on |x|, |y| <= 200 (keyZ_inj); disjointness by keys;
arc lists, meeting counts and far asymmetries from one table per (letter, length) (arcList_keys, meet4_eq_meetZ,
aF4_eq_aFZ). Control (l18/gen_far16_tab.py): all 102 far values of Data16 re-proved through the tables in 7.5 s total
(library load included) against ~100 s; a wrong value and a corrupted table entry are both rejected. Pilot 3 (tables on
the library's own atoms, no keys) took 27 s, so the keys earn their proof.
Next: root weights (wR4, 918 checks, 288 s) by the same tables (mirror side), then completeness pieces (pc, 150 s).
29 Nov: root weights from the tables (ArcTable: decode_keyZ, typZ_keyZ, weight_pairs_key, wRoot4_eq_wRootZ, wR4_eq_wRootZ;
law18 commit after full build 9001 jobs). Control (l18/gen_root16_tab.py): all 918 root weights of Data16 through the tables
in 20 s total against 288 s; a wrong value rejected. Far (102) and root (918) together: about 25 s against 390 s.
Remaining for l = 18 (each a milestone): completeness pieces by tables; arcs of up to 6 edges and linkages of 8 edges
((2,6), (4,4), (6,2)); arc_layer for arcs reaching a third bilayer; letter locality for bilayers k-2..k+1; the change law
(non-zero: Theorem 5 (b) states the change under a flip, not invariance); regrouping and completeness at 18.
29 Nov: decision 4 done: arc_layer8 (arcs of at most 8 edges stay in bilayers k..k+2), from path_ht; law18 branch, full build.
29 Nov: preflight v16b on the submitted commit ff45c20, in its own copy: FINAL ok (28 theorems, standard axioms, three kernels accept).
29 Nov: Palomar automated review of ff45c20: no problems identified (mechanical verification passed, editorial checks no blocking problem); DICTO registered the entry.
30 Nov: alerts cleared for this study's jobs (palomar-loop v2-v13 comparators and negative controls, preflight-full, lean-pilot-m0/-10, l18-prof16/-split16: all recorded above; v13-comparator = the 54 GB OOM, superseded by the split Data16; preflight-v16 = stopped by me, rerun as v16b, FINAL ok).
30 Nov (law18 branch, full builds, standard axioms): FlipChange.lean flip_change: the change of the count under one flip is
minus the sum of the W * Af terms, any length (flip_of_sum is its zero case). Eighteen.lean: G18 (four crossing points, sides
(6,8) or (8,6)), G18_translate, G18_support, term18 and sumWc_18_iff (every other term at 18 is minimal-root, killed by
minRoot_zero, or zero), T18 (shift window radius 16), sum18_regroup. Next: shape values at 18 (wR/aF over arcs of 2+4 / 2+6, 4+4,
6+2 edges, from the tables), letter locality for bilayers k-2..k+2, completeness by tables, then the change law per flip.
30 Nov: Mt18.lean (Grs: four-point terms with fixed side lengths, any length; Grs_mt; G18_split) and ShapeVal18.lean (wRL, aFL, shapeValRS; sum_through_eq_weightedL for n <= 8 with window T18; shape_sum18 = (6,8) value + (8,6) value), generated from the length-16 proofs (l18/gen_sv18.py); law18 branch, full builds, standard axioms. Next: letter locality at 18, completeness at 18, kernel data, change law.
30 Nov: LetterLocal18.lean (farSetN_layers, farSetN/FcN/AfN/WcN_congr for n <= 8, G18_congr: letters k-2..k+2); generated by l18/gen_ll18.py; full build, standard axioms.
30 Nov: Complete18.lean (offsN/boxPtsN radius 16, candQuadsN for any list of splits L and far length n <= 8, meet_in_candN, pick_meetN, class_in_ZN, class_of_AfN, G18_complete from two kernel checks hcheck6 ([2,4], 6) and hcheck8 ([2,4,6], 8)); full build, standard axioms.
30 Nov: CandTable.lean (headEndZ, headPosZ, candZ from the key tables; candQuadsN_sub: every candQuadsN candidate is in candZ); full build, standard axioms.
30 Nov: l18/law18_terms.py (job l18-law-terms, output l18/law18_terms.out): the Lean pipeline's own definitions (candidate classes, shapeValRS (6,8)+(8,6), flip_change sign) give exactly #102's Theorem 5 (b) change at 18 for all 4 x 4 letter patterns and 7 root-side kinds (112 cases): 42 (lower, bilayer 0), 24 (lower, -1), 30 (upper, -1), 12 (upper, -2), 0 otherwise, times the change of h0; 131 shape classes per far pattern. FINAL ok. Next: Data18 (kernel data through the tables) and Law18 (assembly and induction over flips).
30 Nov: Prep18.lean (ext_congr: ext from far atoms reads only far letters; arcList_congr; sum_range_eqG, meetCountL_eqG, wRootL_eqG: full sums = sums over even lengths [2,4] / [2,4,6]). Data18 pilot (l18/pilot18.py): table checks ~3 s (483 paths at length 6), one value < 0.3 s, one completeness slice 32 s and ~14 GB: completeness must be split per start point.
30 Nov: THEOREM 5 (b) AT LENGTH 18 PROVED IN LEAN (law18 branch; library commit 5ff62e4 full build, standard axioms; entry
commit with theorem5b_18 as the 29th compared theorem). Chain: flip_change -> sumWc_18_iff (Eighteen) -> sum18_regroup ->
G18_complete (Complete18, CandTable, Cand2, CodeU) -> shape_sum18 (ShapeVal18) -> shapeVal18_eq (Val18, tables) ->
Data18 kernel sums (all 80 = #102's law, cross-checked in l18/law18_terms.py) -> sumG18_val (Law18c) -> flip18 (Law18d) ->
F18 = p18 + Phi invariant under every flip (and mirror, shift, relabel) -> corollaryF18 -> theorem5b_18 (Law18e):
p18(v) = p18(diamond) - Phi(v), Phi = 12 h_{j-2} + 30 h_{j-1} + 42 h_j + 24 h_{j+1} (lower atom; mirror for upper).
Data18 build: Data18T 93 s / 4.0 GB, Data18C 684 s / 6.0 GB, Data18V 639 s / 5.1 GB.
Methods (also in BAG-OF-TRICKS): (1) arc tables checked once per letter pattern, read by translation (ArcTable); (2) meeting
pairs from common atoms instead of trying every shift (Cand2: 59 min / 18 GB -> 11 min / 6 GB); (3) four-point classes as
one integer code via insertion sort, so the class test is an integer lookup (CodeU); (4) LESSON: in Lean's module system
`decide +kernel` cannot unfold imported definitions whose bodies are not exported (Mathlib's List.insertionSort,
List.mergeSort): evaluated code must use our own definitions (isort); test kernel evaluation inside a `module` file.
Running: job l18-entry-check (full preflight with the 29-theorem entry, negative control 42 -> 41).
30 Nov: l18-entry-check OOM-killed (54.2 GB peak) in the clean build: Data16, Data18T/C/V compiled in parallel. Fix: chained imports Data16 -> Data18T -> Data18C -> Data18V (gen_data18.py), entry commit on law18; rerun l18-entry-check2. Lesson: heavy kernel-data modules must be chained, or a parallel build sums their memory (Palomar's runner has 16 GB).
30 Nov: ACCEPTANCE (4 cores, 16 GB cap): three kernels accept 29 theorems (con-ron peak 12.1 GB, comparator 3768 s); control law18 42->41 rejected ('Const does not match'). PUSHED (DICTO 'push ok if complete'): public main = fbd82e8 (full fbd82e8c3b172f14490fc6b8024c6dbd5c86ba51).
30 Nov: DICTO submitted fbd82e8 to Palomar (29 theorems).
30 Nov: Palomar: fbd82e8 mechanically verified (DICTO); editorial report awaited.
30 Nov: Palomar review of fbd82e8 asked: note 'polygons' not 'loops'; proof account to cover length 18. Fixed: README step 9 + certificates (c906e31, README only). Pushed public main = c906e31826bd291082e8edb1abcb59f0ce88a0da.
30 Nov: DICTO submitted c906e31 to Palomar (verification run 46271465843).
30 Nov: Palomar review of c906e31: no problems identified; registration offered; DICTO registering (29 theorems, Theorem 5(b) at 18).
1 Dec: LENGTH-20 PILOT (DICTO "yes start the length 20 pilot now"): l18/law20_terms.py (output l18/law20_terms.out): the Lean
pipeline's own definitions with side splits (6,10), (8,8), (10,6) and far classes of 6, 8 and 10 edges (536 per far pattern, window
radius 20) give exactly #102's Theorem 5 (b) change at 20 (204, 12 lower; 114, 30 upper; 0 otherwise, times the change of h0) for all
4 x 4 letter patterns and 7 root-side kinds: 112/112, about 4 min per far pattern. Open before Lean: the (4,12)/(12,4) terms (assumed
zero as at 18; the 12-edge far classes alone exceed 280 s, so a job), and the data size at 20 against the 16 GB runner.
1 Dec: LENGTH-20 ZERO CHECK (job law20zero; first run OOM at 10 GB on the small host, rerun with a 40 GB cage): the four-point terms
with side splits (4,12) and (12,4) sum to zero in all 112 cases (1632 far classes of up to 12 edges per far pattern; output
l18/law20_zero.out). So at length 20 the change under a flip is exactly the (6,10) + (8,8) + (10,6) terms, which give #102's law
(112/112, l18/law20_terms.out). Next for Lean at 20: data size of the tables and classes against Palomar's 16 GB runner.
1 Dec: LENGTH-20 DATA SIZE (DICTO "start the length 20 data size check for Palomar"; l18/data20_size.py, same definitions):
l = 18 -> 20: arc-table paths 2058 -> 13914 (x 6.8; new 8-edge arcs, 2406-3522 per letter pattern), candidate meeting pairs
62304 -> 554784 (x 8.9; 123120 per pattern at far length 10), four-point classes 592 -> 2736 (x 4.6), sums 160 -> 240.
Linear estimates from the l = 18 builds: tables ~27 GB, completeness ~53 GB, values ~35 GB, so each must be split (3, 5, 3
pieces) to stay under the 16 GB runner, as Data18C was. The binding risk is the whole replay: at 18 con-ron peaked at 12.1 GB and
the comparator took 63 min; if that scales with the data (x 7-9), length 20 does not fit 16 GB whatever the split. Next: measure
how con-ron's peak scales (pilot on part of the l = 20 data) and use the letter symmetry (patterns 10/20 and 12/21 give equal
counts) and translation to cut the data before any Lean build.
1 Dec: LENGTH-20 FEASIBILITY (DICTO yes to items 1-3). (1) Replay scaling from the logs: comparator at 28 theorems (no l = 18
data) peak 9.2 GB / 17 min; at 29 (with it) con-ron 12.1 GB / 63 min: the l = 18 data cost about 2.9 GB and 46 min. Unreduced
l = 20 data (x 7-9) projects to 30-35 GB and 6-7 h: over the runner (16 GB, 5.5 h). (2) Symmetry (l18/data20_orbits.py): the
point group of the start atom's column, rotations (x, y) -> (-x - y, x) and the mirror (x, y) -> (y, x), keeps every position
class and bond (checked), and the half-turn (x, y) -> (-x, -y) maps letter pattern b to -b: together 12 maps. Orbits at l = 20:
table paths 13914 -> 1162, meeting pairs 554784 -> 46232 (both x 12.0, exactly the group order). Reduced l = 20 data is smaller
than the unreduced l = 18 data (2058 paths, 62304 pairs), so it projects to about +2 GB and under an hour: within the runner.
(3) Not triggered. Cost: a Lean symmetry layer (the 12 maps preserve the network of sigma and of -sigma, and the arc tables,
meeting counts and root weights are equivariant), then the data generated over orbit representatives.
1 Dec: LENGTH 20, MILESTONE 1 (branch law20 of the entry repo, not pushed): LoopEquality/Symmetry20.lean (mirror l20/). rotP (x, y) ->
(-x - y, x), mirP (x, y) -> (y, x), negP p -> -p with negS (negated letters); liftA to atoms. Proved: triD and shortVecs kept;
sites kept (negP: sites of negS sigma); nbr_rot, nbr_mir, nbr_neg (nbr of the image = image of nbr; neg for stackings);
bond_rot, bond_mir, bond_neg (iff). Standard axioms only. Negative control: a wrong rotation (x, y) -> (-x - y, y) breaks it
(errors). Next (milestone 2): equivariance of ext / arcList / meetCountL / wRootL under the 12 maps (far atoms and letters
carried along), then orbit representatives at l = 18 as the control.
1 Dec: LENGTH 20, MILESTONE 2 (branch law20): LoopEquality/Equivariance20.lean (mirror l20/). IsSym tau tau' k f g (bijection of
atoms, upA k p -> upA k (f p), farness kept, bonds of tau to bonds of tau'); farPaths_map, arcList_perm (arc lists equal up to
order), meetCountL_sym, wRootL_sym (with KeepsType: typB kept); instances isSym_rot, isSym_mir (tau to tau), isSym_neg (tau to
negS tau); keepsType_rot/mir/neg. Standard axioms only. Negative control: claiming the half-turn is a symmetry from sigma to sigma
(not to negS sigma) fails. Next (milestone 3): orbit representatives at l = 18 as the control (the reduced data must reproduce the
registered Theorem 5 (b) at 18), then the l = 20 data and law.
1 Dec: LENGTH 20, MILESTONE 3a (branch law20): LoopEquality/ShapeSym.lean (mirror l20/): ColSym (a column symmetry for sigma at k
and for mirS sigma at -k, fixing the origin, keeping atom kinds); colSym_rot, colSym_mir; shapeValRS_sym: shapeValRS sigma k (0,0)
v r s is unchanged when the four points are rotated or mirrored (v with equal coordinates mod 3, true at sites). Standard axioms.
Negative control: centre (3, 0) instead of (0, 0) fails. The length-20 lemmas moved to namespace LoopEqualityProof.Sym20 (names
clashed with the library when imported together). Next (3b): the class list is closed under the 12 maps; orbit representatives
with multiplicities; kernel check at l = 18 that the reduced sums equal the registered ones.
1 Dec: LENGTH 20, MILESTONE 3b part (i): orbits and translations. l18/orbits18.py: the l = 18 classes (131 per far pattern) are
closed under the column's D3 after nrm; 27 orbits per pattern (17 of size 6, 9 of size 3, 1 of size 2); the half-turn maps the
classes of pattern b onto those of -b. Lean (ShapeSym, commit 33886dd): tr3 (translation by (3i, 3j)) is a symmetry (isSym_tr3:
sites, neighbours, bonds), keeps kinds, and shapeValRS_tr3: shape values are invariant under it; standard axioms; negative
control (translation by 2 instead of 3) fails. With shapeValRS_sym this makes the value of a class depend only on its orbit.
Next (3b ii): orbit list with multiplicities as kernel data and the sum identity sum over Z18 = sum over orbits x size, then the
reduced l = 18 sums against the registered law.
1 Dec: LENGTH 20, MILESTONE 3b part (ii) (branch law20, commit c12775b): LoopEquality/OrbitSum.lean (mirror l20/). valS: the value
of a four-point set (sum over translates of G18, as in shape_sum18), so independent of the order of the points; valS_colSym
(rotation, mirror; ClassK kept by classK_rot, classK_mir) and valS_tr3 (translations by 3): the value of a class depends only on
its orbit; sum_orbits: a sum over a disjoint union of orbits = sum over representatives x orbit sizes. Standard axioms; negative
control (a shift by (1, 0) claimed to keep classes) fails. Next, 3c: kernel data for l = 18 (27 orbit representatives per
pattern, their orbits as explicit images, Z18 = disjoint union checked by decide) and the reduced sums against the registered law.
1 Dec: LENGTH 20, MILESTONE 3c (a): THE LENGTH-18 CONTROL PASSES (branch law20). Orbits18.lean (l20/gen_orbits18.py from the
registered U18): 131 classes in 27 orbits; orb18_members (every witness: member = representative mapped by one of the six column
maps, then translated by (3i, 3j)) and orb18_perm (the members are exactly U18) by kernel, 4 s, 3.9 GB. Reduced18.lean
(l20/gen_reduced18.py): 80 theorems R18_*: for every root/far letter pattern and site kind, the sum over the 27 representatives of
orbit size x the table value combZ (rowW ..) (rowA ..) = coefK j u * dHex a1 b1, #102's law; build 16 min (shared with two leftover
duplicate processes from my first launches, stopped on DICTO's word), peak 6.2 GB; standard axioms; negative control (law + 1 in
one case) rejected. Still to do for milestone 3: the assembly theorem, full sum over U18 = reduced sum (from orb18_* + valS
invariance + shapeVal18_eq), so the reduced data can replace the full data in the proof chain.

1 Dec: LENGTH 20, MILESTONE 3 COMPLETE (branch law20, commit bf1f4a7, local): LoopEquality/Assembly18.lean and Final18r.lean
(mirror l20/; Final18r from l20/gen_final18r.py). Refactor first: the registered letters sab are not a stacking, so the bond
lemmas (bond_rot/mir/neg/tr3) and isSym_*/valS_tr3 are now proved for any letter function, straight from the bond definition.
Assembly18: opP_injective, classK_opP, valS_opP (each column map keeps a class value), valS_member (each orbit member has its
representative's value, from the kernel-checked witnesses orb18_members), U18_sum_reduce (for every letter pattern and site kind:
sum over the 131 classes of U18 = sum over the 27 representatives times orbit sizes; from orb18_perm + shapeVal18_eq +
invariance), S18_reduced. Final18r: 80 theorems S18r_* re-derive the 80 registered length-18 sums from the reduced data R18_*
alone. Build: lake build LoopEquality.Final18r ok (9012 jobs, 15m56s, 6.1 GB). Axioms of U18_sum_reduce and S18r_1_0_1_0_0_0:
propext, Classical.choice, Quot.sound. Negative controls: (A) S18r with the law term + 1 rejected (type mismatch); (B) Orbits18
with one member dropped from a six-member orbit rejected (decide: orb18_perm false). Next: milestone 4, the length-20 data over
orbit representatives.
1 Dec: LENGTH 20, MILESTONE 4a PILOT (DICTO "start milestone 4"): l20/gen_tab20_pilot.py, the arc table of one far pattern (1, 0)
in Data18T's form (tab_ + near_ by decide +kernel). 6 edges (402 paths, control): 20 s, 7.2 GB. 8 edges (2406 paths, new at 20):
18 min 9 s, 10.5 GB, no errors. Time grows x 54 for x 6 paths, so the unsplit tables (4 patterns) would cost over an hour of
replay. Pilot 2 running: l20/gen_tab20_split.py splits the table by its first 2 or 3 steps (ext_add: ext (m + n) p =
(ext m p).flatMap (ext n), proved once; 9 or 21 prefixes listed by kernel; one small check per prefix; assembly by rewriting).
Split pilot (pattern (1, 0), 8 edges): split by the first 3 steps (21 pieces) 1 min 6 s, 7.1 GB; by the first 2 (9 pieces)
2 min 18 s, 7.3 GB; unsplit 18 min 9 s, 10.5 GB. MILESTONE 4a DONE (branch law20, local): ExtAdd.lean (ext_add, mirror l20/) and
Data20T.lean (l20/gen_data20t.py): the 8-edge tables of all four far patterns (2406, 3522, 2406, 3522 paths), each split by its
first 3 steps, and tabOK20_x_y : TabOK (sg x y) 0 [2, 4, 6, 8] with Data18T's 2-, 4-, 6-edge tables. lake build 5 min 46 s,
peak 4.6 GB. Axioms of tabOK20_1_2, tabOK20_2_1, ext_add: propext, Classical.choice, Quot.sound. Negative control: one key + 1
in one piece (pattern (1, 2), piece 5) rejected by decide. Next, 4b: the length-20 class list (far sides 6, 8, 10) and its
orbits under the 12 maps, as kernel data like Orbits18.
1 Dec: MILESTONE 4b DONE (branch law20, local): Orbits20.lean (l20/gen_orbits20.py). U20 = the classes for far sides of 6, 8, 10
edges (radius 20): 536, the same for all four far patterns, U18 inside U20; 96 orbits under the six column maps and translations
by 3 (83 of size 6, 12 of size 3, 1 of size 2). Kernel: U20_ok, U20_nodup, orb20_members, orb20_perm. First builds OOM-killed at
16 GB: per-check measurement showed U20_nodup by decide on Finset equality alone peaks at 23 GB (others <= 8.5 GB, ~20 s); replaced
by U20_keys (three power sums of the point codes are pairwise different, decide) + List.Nodup.of_map. Build 1 min 2 s, 9.6 GB.
Axioms standard (U20_nodup: propext, Quot.sound). Negative control: one orbit member dropped -> orb20_perm false. Next, 4c:
completeness at 20 (far sides up to 10 edges, shift box 20).
1 Dec: MILESTONE 4c (completeness data at 20), pilots. l20/gen_data20c.py. (1) Data18C's form per first arc: one pattern
OOM-killed at 30 GB (11 min); a single 10-edge piece (one 2-edge arc against all 870 8-edge arcs) alone > 30 GB; the same
with the second arcs as a literal of 100: 12 s, 8.3 GB; of 870: > 30 GB. (2) Both arcs in chunks of <= 10 (CodeU20.lean:
pieceS, candZ2_all_chunks, proved): memory fine (~9 GB) but one pattern > 1 h (cap). (3) Timing inside one check: candidate
generation ~0 s, class lookup (okC: codes.contains over 536 codes) 9.6 s. Fix: codes in a balanced search tree (ZT, ZT.mem,
ZT.mem_sound, okT, okC_of_okT, candZ2_all_chunksT, in CodeU20.lean, built): the same check 1.6 s; ZT20_perm (tree = codes up to
order) by decide, negligible. Full build running (job data20c): Data20C.lean (C20, U20_inR, ZT20) + Data20C_x_y.lean per far
pattern (1264 chunk-pair checks), hall20_x_y_n : (candZ2 T20_x_y L n).all (okC C20) for n = 6, 8, 10.
MILESTONE 4c DATA DONE (branch law20, local commit below): lake build of Data20C_1_0, _1_2, _2_0, _2_1 (with Data20C, CodeU20):
17 min 38 s, peak 5.2 GB, no errors. hall20_x_y_n : (candZ2 T20_x_y L n).all (okC C20) = true for all four far patterns and
n = 6, 8, 10. Axioms (hall20_1_0_10, hall20_2_1_8, candZ2_all_chunksT): propext, Classical.choice, Quot.sound. Negative controls:
a tree of half the codes fails a chunk check (decide: false) and fails ZT20_perm (decide: false). CodeU20.lean mirrored to l20/.
Next (4c bridge): Complete20 = Complete18 with far sides up to 10 edges and shift box 20 (candZ at radius 20 into candZ2), then
milestone 5 (length-20 values over the 96 orbit representatives and the law).
1 Dec: MILESTONE 4c COMPLETE (branch law20, local commit 93ecd0f): LoopEquality/Complete20.lean (mirror l20/). Box of radius 20
(boxPts20) for far sides up to 10 edges (two arcs of i and n - i edges meeting: second start within 2n <= 20); candQuads20,
meet_in_cand20, class_in_Z20, class_of_Af20 (n <= 10); candZ20 and candQuads20_sub; candZ20_sub2 (into candZ2, inBox_posA20);
check_of_candZ2C20; hcheck20_x_y_n for the 4 far patterns and n = 6, 8, 10 from hall20_x_y_n; Af20_complete (sigma 0 = 0, any
tables T with TabOK [2, 4, 6, 8] and the three checks) and Af20_complete_x_y (class of any four crossing points with a non-zero
far count of 6, 8 or 10 edges is in Z20). lake build 12.9 s (file 9.2 s), 3.0 GB. Axioms (Af20_complete, Af20_complete_2_1):
propext, Classical.choice, Quot.sound. Negative control: the same proofs with n <= 11 fail (meet_in_cand20: linarith, the box
of 20 is too small for 22). Next, milestone 5: the length-20 surviving terms (G20: which far/root side pairs survive the
minimal-size lemmas at 20, letter locality for 10-edge arcs), values over the 96 orbit representatives, and the law at 20.
1 Dec: MILESTONE 5 STARTED (DICTO "start milestone 5"). 5a DONE (commit 2f0b15e): Twenty.lean (mirror l20/). Root side + far
side + crossing points = 20 (idxSet); with six crossing points the sides have 14 edges between them, so one side has exactly 6
(minimal) and the term is cancelled (minRoot_zero) or zero (Af_min), as #102 Lemma 7; G20 = four crossing points with sides
(6, 10), (8, 8), (10, 6); term20, sumWc_20_iff, G20_translate, G20_support, T20 (radius 20), sum20_regroup. Build 6 s, 3.0 GB;
axioms standard; negative control: (8, 8) dropped from G20 -> term20 fails (omega). 5b DONE (commit below): LetterLocal20.lean:
each arc of a side of at most 10 edges has at most 8 (both arcs >= 2), so arc_layer8 applies and the length-20 terms see only
bilayers k - 2 to k + 2 (G20_congr), the same window as at 18, so the 4 far letter patterns sg x y still cover every stacking.
Build 2 s; axioms standard; negative control: sides up to 12 -> fails (omega). Next 5c: values over the 96 orbit representatives.
1 Dec: MILESTONE 5c DONE (branch law20, local). Val20.lean (commit 7f10713): Ls20, wZ20, aZ20, wRL_eq20, aFL_eq20, rows of nine
(rowW20, rowA20: matchings x sides 6, 8, 10), combZ20 = (6,10) + (8,8) + (10,6) parts, shapeVal20_eq; built first time. Pilot
krows20: one far + one root row by kernel 6.8 s incl. import, 7.1 GB. Rows by Lean's own evaluator (l20/gen_rows20_eval.py,
192 lines) and l20/gen_rows20.py: all 80 reduced sums (orbit size x combZ20 over the 96 representatives) = coefK20 j u * dHex a1
b1 with coefK20 = 204 (bilayer 0 lower), 12 (-1 lower), 114 (-1 upper), 30 (-2 upper), 0 otherwise: 0 mismatches. Kernel files:
Rows20A_x_y (8 chunk checks, 170-241 s each), Rows20W_x_y (40 chunk checks, 419-565 s), Reduced20 (sizes20, sum_wsum20, 80 R20_*
by literal arithmetic, 16 s); whole build 9 min 45 s, peak 8.8 GB. Axioms (R20_1_0_2_1_1_1, rows_RW20_2_1_0_0) standard. Negative
controls: R20 with law + 1 rejected (kernel); one far row value changed rejected (decide). Next 5d: the assembly at 20 (full sum
over U20 = orbit sum, as Assembly18 / Final18r) and the length-20 law theorem through sum20_regroup, Af20_complete, G20_congr.
3 Dec: MILESTONE 5d DONE: THEOREM 5 (b) AT LENGTH 20 PROVED IN LEAN (branch law20 in the own copy ~/lean/l20-assembly on the
compute host; not pushed; registered 2a70b4e untouched; comparator.json, formalization.yaml and README not edited). (The study's
l20/ files that were modified/uncommitted before this step were mirrors of the committed milestones 1-5c, not a started 5d.)
Commit 9291fba: ShapeVal20 (G20_split; sum_through_eq_weightedL20 with window T20 and sides up to 10 edges; shape_sum20),
Law20a (wRL_zero10, shapeValRS_zero10, u20_props, G20_complete, sumG20_of_data), Assembly20 (valS20 and its invariance under
the column maps and translations by 3, valS20_member, U20_sum_reduce: the sum over the 536 classes of U20 = the sum over the 96
orbit representatives times orbit sizes), Law20b (S20_of: the 80 sums by letters = coefK20 j u * dHex, from U20_sum_reduce and
R20_*; l20/gen_law20b.py), Law20c (Phi20, Phi20_flipAt, sumG20_val, flip20, F20 invariant under every flip, corollaryF20,
theorem5b_20). Statement (as theorem5b_18): IsStacking σ -> IsSite σ v -> (Polys σ v 20).ncard = (Polys diamond (0,(0,0),0)
20).ncard - Phi20 σ v, Phi20 = 30 h_{j-2} + 114 h_{j-1} + 204 h_j + 12 h_{j+1} for the lower atom of bilayer j, mirror for the
upper (#102: 2362200 - 30h[-2] - 114h[-1] - 204h[0] - 12h[1]; l18/law20_terms.out). Challenge.lean: law20 and theorem5b_20
(sorry) beside theorem5b_18; Solution.lean: the proof through LoopEqualityProof.theorem5b_20 (commit eda7a0b). Axioms of
DictoLoopEquality.theorem5b_20: propext, Classical.choice, Quot.sound. Negative controls: Phi20 204 -> 203 (one atom, and both)
rejected at Phi20_flipAt; in the comparator, Challenge law20 204 -> 203 rejected ("Const does not match").
Entry engineering for the combined 18+20 entry (coordinator's word; all in ~/lean/l20-assembly): (1) heavy length-20 data chained
by imports (Data18V -> Data20T -> Orbits20 -> Data20C -> Data20C_1_0 -> Data20C_1_2 -> Rows20A/W ...): an unchained clean build
was OOM-killed at 16 GB (job l20-assembly); chained clean build 8497 s, 7975 MB (l20-clean16). (2) CI build and comparator
timeout-minutes 360. (3) con-ron per declaration (--jobs=1; l20-cr16): U20_keys 12.9 GB -> rewritten (l20/gen_keys20.py: integer
keys from the quadruples, 9 literal chunks, 9 + 36 checks of 0.06-0.18 GB); far-row chunks 8.6 GB and combined root-row chunks
4.9-6.8 GB -> one orbit representative per declaration (l20/gen_rows20_split.py; 0.93-1.16 GB); completeness chunks up to 4.0 GB
(about 2.2 MB per candidate quadruple) -> pieces of at most 450 candidates (l20/gen_data20c_split.py, all_split; 0.68-0.79 GB);
root rows of the five site kinds in one pass (RowAll20, l20/gen_rows20w_all.py). The submitted 2a70b4e was merged into law20
(ab25e6c); its Data18C pieces measure 0.11-0.73 GB alone, so PAIRBUD was not lowered. (4) Half-turn (FarNeg20, commit 3307b20):
far letters (2, 0), (2, 1) are the negations of (1, 0), (1, 2) (isSym_neg), so far asymmetries change sign (meetCountL_neg,
aFL_neg, rowA20_neg, rows_RA20_neg) and completeness transfers (AfC20, afc_neg); Data20C_2_0/_2_1 deleted, Rows20A_2_x without
kernel data, statements of Af20_complete_2_x and rows_RA20_2_x unchanged; negative controls: aFL_neg without the sign fails,
RA20_2_0 without the negation fails. Root rows Rows20W_2_x stay (root weights at q relate to the other pattern at -q, not a
representative). Palomar's limits (palomar-ref/PalomarSubmission/SECURITY.md): 19,800 s (330 min) verifier allowance on a
16-core 32 GB runner.
PALOMAR-STYLE RUNS (16 CPUs by taskset, 32 GB cgroup, fresh clone, clean lake build + scripts/verify-comparator.sh with 30
theorems, theorem5b_20 added to comparator.json in the scratch clone only): l20-palomar (8fdfea1): con-ron OOM at 32 GB (16
workers; the 29 registered theorems on the old c906e31 data alone 28.9 GB). l20-palomar2 (45498b0, split checks): build 7549 s,
comparator 12239 s, total 329 min, peak 22.7 GB, all three kernels accept. l20-palomar3 (3307b20, half-turn): build 5326 s
(89 min), comparator 8453 s (141 min: con-ron 20.7 min, NanoDa 21.2 min, Lean's leanchecker 98.5 min, single-threaded),
TOTAL 229 min of 330 (margin 101 min), cgroup peak 20.2 GB (margin about 12 GB of 32), "Your solution is okay!". Controls
(statement): law18 42 -> 41 and law20 204 -> 203 rejected in 26-27 s ("Const does not match"). Alone at --jobs=1: rows_RA20_2_0
1.73 GB (closure); Af20_complete_2_1 closure hit the 20-min cap at 1.4 GB (not a rejection: the full comparator accepts).
Remaining time is dominated by Lean's single-threaded kernel replay; Rows20W_2_x (root rows of letters (2, x)) are the next
candidate if more margin is needed.
4 Dec: ENTRY UPDATE TO LENGTH 20 (DICTO "go ahead with length 20 update"). Final commit 54ff4d2 (full
54ff4d2cf83dad82886b2e6dc87f2d4efe7fd049) on top of the registered 2a70b4e (fast-forward, 23 commits): comparator.json + theorem5b_20
(30 theorems); formalization.yaml (description, source note, scope: length 20 formalised, law 30, 114, 204, 12; controls in review
notes); README (statement, proof account step 10, files, correspondence rows, measured run); CI docs job: swap + vm.overcommit_memory=1
(2a70b4e's docs job failed with "resource exhausted (error code: 12, not enough memory)" at the srcUri.github facets); build and
comparator jobs 360 min. Gates on 54ff4d2, fresh clones, run side by side on separate CPUs: A (16 CPUs, 32 GB): build 5292 s +
comparator 8590 s = 231 min of 330 (con-ron 21, NanoDa 21, Lean's kernel 100 min), peak 21.3 GB, three kernels accept, controls
42->41 and 204->203 rejected. B (4 CPUs, 16 GB, the GitHub runner size; con-ron used 4 workers): build 7153 s + comparator
11870 s = 317 min, peak 7.3 GB, three kernels accept. Pushed to the public repository's main (2a70b4e..54ff4d2); GitHub CI run
47244497235 all green: build 1 h 58 min, comparator 4 h 48 min (limit 6 h), documentation 1 h 43 min (the swap fix works), metadata and README checks. Not submitted to Palomar (DICTO submits).
