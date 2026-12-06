# Heptahedral Tonal Harmonies, step 1: is the piece's spectrum inside its parallelepiped's? (6 Dec 2026)

DICTO's working title: "Heptahedral Tonal Harmonies". He wants each paper led by a theorem. With Claude (Anthropic). For DICTO, not for
publication.

**Known.** Neumann tones of the five DICTO Heptahedra and their flip pairs (studies/2026-12-02-sound-of-heptahedra), and of the four
Penta-die pieces (studies/2026-12-06-penta-die-music, cell-coordinate mesh). There, the pair's tones 2-5 repeat the piece's tones
1-4 to within about 1 cent. **Question.** The candidate theorem: for a DICTO heptahedron H (a tetrahedron with three corners cut at a
third, the centre corner O kept) and its parallelepiped P = H ∪ c(H) (c = the point reflection through P's centre), is every Neumann
eigenvalue of H a Neumann eigenvalue of P? **New here.** No, not even the lowest one. This is proved exactly for DICTO O (P = cube) and
seen numerically, with the gaps resolved, for every shape tested. The theorem that does hold, for every tetrahedron, is an
inequality (Theorem 2 below). The near-unisons are explained exactly by the same identity: restricting a mode of P to H keeps its
Rayleigh quotient.

> **Status box.** Step 1 of the paper. Numerics: job tonal-incl (FINAL ok). Symmetry heptahedron bell: jobs tonal-sym (fan mesh, FINAL FAIL,
> understood, section 5) and tonal-sym2 (FINAL ok). Information for DICTO; nothing here is released.

## 1. Setting

H = {X = O + α a1 + β a2 + γ a3 : 0 ≤ α, β, γ ≤ 1, α + β + γ ≤ 3/2}, ai = (2/3)(Xi − O), for a tetrahedron O X1 X2 X3 (#126).
P = the cell 0 ≤ α, β, γ ≤ 1. The point reflection c: (α, β, γ) → (1 − α, 1 − β, 1 − γ) maps P to itself and H onto P \ H. The
hexagon α + β + γ = 3/2 is mapped to itself, but no point of it except its centre stays fixed. Neumann eigenvalues
0 = μ1 < μ2 ≤ … of H and 0 = λ1 < λ2 ≤ … of P, counted with multiplicity.

## 2. Results

**Theorem 1 (exact; DICTO O, P = unit cube).** The lowest nonzero Neumann eigenvalue of the O piece lies strictly between 0 and π².
The cube's nonzero eigenvalues π²(l² + m² + n²) are all ≥ π², so μ2(H) is not an eigenvalue of P. **The candidate theorem is false.**

Proof. Let u = cos πx − cos πy on H = {0 ≤ x, y, z ≤ 1, x + y + z ≤ 3/2}. The following are checked in exact arithmetic
(scripts/exact_cube.py, logs/exact_cube.out, FINAL ok): ∫_H u = 0; ∫_H |∇u|² = π²/2; ∫_H u² = 1/2. Hence the Rayleigh quotient is
exactly π². The normal derivative of u on the hexagon x + y + z = 3/2 at its corner (1, 1/2, 0) is π/√3 ≠ 0. Since
μ2 = min{R(v) : v ∈ H¹(H), ∫v = 0}, we get μ2 ≤ π². Equality would make u a minimiser. A minimiser is a weak Neumann
eigenfunction: ∫∇u·∇v = μ2 ∫uv for all v ∈ H¹(H). Green's formula with −Δu = π²u would then give ∫_∂H (∂u/∂n) v = 0 for all v,
so ∂u/∂n = 0 on ∂H, contradicting the corner value (∂u/∂n is continuous on the open hexagon and nonzero near that corner).
So μ2 < π². ∎ (Numerically μ2 = μ3 = 9.385348, 43.55 cents below π²; table below.)

**Theorem 2 (exact; every tetrahedron, every corner kept).** Split P's Neumann spectrum by parity under c: even eigenvalues
0 = e1 ≤ e2 ≤ … (U∘c = U) and odd ones o1 ≤ o2 ≤ … (U∘c = −U). Then for every k,

  μk(H) ≤ ek and μk(H) ≤ ok.

Proof. c is an isometry of P, so Neumann eigenfunctions of P can be chosen even or odd. If U and W have the same parity, then UW
and ∇U·∇W are even under c, and c maps H onto the rest of P. So ∫_H UW = ½∫_P UW and ∫_H ∇U·∇W = ½∫_P ∇U·∇W. Restriction to H
therefore scales both quadratic forms by ½ on the span of any k eigenfunctions of one parity. It is injective: if U|H = 0, then
U = ±U∘c vanishes on c(H) too. That gives a k-dimensional subspace of H¹(H) on which the Rayleigh quotient is at most ek (or ok).
By min-max (Courant–Hilbert), μk(H) ≤ ek and μk(H) ≤ ok. ∎
CONTROL (numerical, every shape): for every computed P mode of one parity, the Rayleigh quotient on H of its restriction equals
λ_P to 1e-12 (discrete identity, because the mesh is itself symmetric under c).

**Why inclusion fails (the obstruction).** If c were a mirror reflection in the cut plane, the even extension of a Neumann
eigenfunction of H would be an eigenfunction of P, and inclusion would hold exactly (domain doubling; the same reflection principle
drives transplantation in Buser–Conway–Doyle–Semmler 1994). A point reflection does not fix the hexagon. The extension
U(c(x)) = u(x) takes the value u(x) on one side of the hexagon at x and u(c(x)) on the other, so U is continuous only if
u(x) = u(c(x)) along the whole hexagon, which Theorem 1 shows can fail. The same holds in the other direction: restricting an
eigenfunction of P to H gives the right equation and the right value of the Rayleigh quotient, but in general not ∂n = 0 on the
hexagon.

**Why the near-unisons occur (exact identity).** Let v = U|H be the restriction of a P mode of one parity, normalised in L²(H),
and expand v = Σ c_j φ_j in H's eigenfunctions. Theorem 2's identity gives λ_P = R(v) = Σ c_j² μ_j, so λ_P − μ_k =
Σ_{j≠k} c_j² (μ_j − μ_k). A P mode whose restriction is almost a single H mode (overlap |c_k| close to 1) therefore sounds almost
with it. The gap is second order in the defect: 1 − c_k² of 5e-6 gives about 0.1 cent. The mode analysis at n = 24 shows exactly
this (data/inclusion.json, "modes"). Regular piece: P mode 2 has overlap 0.999995 with H mode 1, gap −0.106 c; P mode 21 has
0.999999 with H mode 11, gap −0.008 c; P mode 8 has 0.99977 with H mode 4, gap −0.96 c. P modes whose restriction spreads over
several H modes (overlap ≤ 0.997) miss by 17-56 c.

## 3. Numerics (scripts/inclusion.py, job tonal-incl; logs/inclusion.out; data/inclusion.json)

Method: the cell-coordinate Kuhn mesh of the music study (exactly conforming for H and P, symmetric under c), P2 elements, levels
n = 8, 12, 16, 20, 24. Richardson extrapolation fits λ(n) = L + C n^(−p) to the last three levels (fitted p ≈ 3.2-3.9). The stated
uncertainty is max(|L − λ24|/10, |L − L′|), with L′ the extrapolation from levels 12, 16, 20. Every FE value is a Rayleigh-Ritz upper
bound. P3 elements are not available in the scikit-fem version used. A first run that included n = 32 was stopped after 23 min,
still in the cube control, because the host was heavily loaded; n = 32 was then dropped.
Control: unit cube, extrapolated error against π²(l² + m² + n²) 6.1e-7 (raw n = 24: 5.1e-5); stated uncertainty up to 5.2e-6.

Hk = H's k-th nonzero eigenvalue (tone k; = μ_(k+1) above). Gap of each one (extrapolated) from the nearest P eigenvalue, in cents (frequency), and the gap in units of the stated
uncertainty. True size, shapes at their own scale (unit edges at O; R at the die scale).

| shape | H1 | H2 | H3 | H4 | H5 | H6 | H7 | H8 | H9 | H10 | H11 | H12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| regular (60°) | -0.106 c (549) | -17.620 c (54260) | -17.620 c (52054) | -0.962 c (1351) | -32.135 c (23633) | -32.135 c (17720) | -1.271 c (740) | -1.271 c (732) | -30.199 c (17687) | -0.279 c (131) | -0.008 c (2) | +12.025 c (3724) |
| I (63.435°) | -0.105 c (572) | -19.806 c (65651) | -19.806 c (62986) | -1.285 c (1679) | -56.276 c (39943) | -56.276 c (30813) | +9.024 c (5239) | +9.024 c (5215) | +37.052 c (19418) | -0.346 c (149) | -0.003 c (1) | +54.653 c (16768) |
| O (P = cube) | -43.549 c (178674) | -43.549 c (162508) | -2.743 c (4425) | -22.717 c (15263) | -22.717 c (13163) | -99.529 c (48412) | -1.863 c (633) | -1.863 c (521) | -0.152 c (43) | -73.131 c (13383) | +37.692 c (7909) | +37.692 c (7082) |
| T (109.471°) | -76.082 c (57948) | -76.082 c (52737) | -63.561 c (17668) | +49.618 c (14220) | +49.618 c (12559) | -5.329 c (498) | -1.366 c (128) | +32.415 c (2949) | +32.415 c (2390) | +42.034 c (2332) | +42.033 c (2229) | -31.484 c (1048) |
| Penta-die R | -0.050 c (546) | -0.169 c (492) | -0.350 c (245) | -0.632 c (146) | -1.122 c (111) | -0.353 c (274) | -2.109 c (103) | -0.331 c (63) | -9.350 c (1085) | +4.468 c (140) | -0.228 c (13) | -2.353 c (407) |
| asymmetric | -87.192 c (338684) | -34.449 c (159276) | +39.728 c (230728) | -139.165 c (138463) | +6.785 c (5756) | +7.582 c (8553) | -27.268 c (18455) | -3.892 c (3189) | -13.361 c (7730) | -6.850 c (2727) | +13.804 c (5642) | -52.243 c (18549) |

Raw values: O piece H1 = H2 = 9.385348 against π² = 9.869604; Penta-die R H1-H4 = 9.158869, 26.204398, 51.560727, 85.782480 against
P2, P4, P6, P8 = 9.159401, 26.209508, 51.581588, 85.845092 (true size, die scale).

- 70 of 72 gaps are resolved (≥ 13 uncertainties; most are hundreds to hundreds of thousands). The smallest resolved gap is 0.050 c
  (Penta-die R, H1).
- Two are not resolved at this precision: the regular piece's H11 (−0.008 c, 2.4 uncertainties) and I's H11 (−0.003 c, 1.1). For
  both, the matching P mode (odd) restricts to H with overlap 0.999999. Whether these two are exact coincidences is OPEN. The blocker
  is precision: settling them needs about ten times smaller uncertainty there (a finer level or higher-order elements). The identity
  in section 2 predicts a gap of order (1 − c²) × (spacing to the neighbouring H modes) ≈ 1e-6 relative for that overlap, which is
  the size measured. No symmetry reason for an exact coincidence is known.
- The O piece (P = cube, exact spectrum): its tones sit 43.5, 2.7, 22.7, 99.5 … c from the cube's. Theorem 1 proves the first.
- The asymmetric tetrahedron (no symmetry): gaps of 3.9-139 c everywhere; no near-unison at all.
- **Cross-check with the music study.** For the Penta-die R, the piece's tones 1-4 match the pair's tones **2, 4, 6, 8** (P2, P4,
  P6, P8; all even under c), not the pair's tones 2-5 as written in studies/2026-12-06-penta-die-music section 1. The Hz pairs
  quoted there (220.00/220.01, 372.13/372.16, 521.99/522.10, 673.30/673.54) are these matches: tones 2-5 of R's pair lie at 752,
  1252, 1662 and 1981 c above its tone 1, and the piece's tones 1-4 at 752, 1662, 2248 and 2688. That README line needs the
  correction "pair tones 2, 4, 6, 8". The sizes agree with ours (there 0.08, 0.14, 0.36, 0.6 c at n = 24; here −0.050, −0.169,
  −0.350, −0.632 c extrapolated).

**When the near-unisons are close (information, consistent with the overlaps; not a theorem).** The near-unisons are best for the
long Penta-die R: P is a needle whose second moments are in the ratio 0.035 : 0.044 : 0.337 (7.6 : 1). Its hexagon is nearly
transverse: the hexagon's normal is 8.6° from the needle's axis. For a mode that varies only along the axis, the point reflection c
acts like the mirror in the middle cross-section. For that mirror, domain doubling is exact. So P's even modes restrict to H almost
as Neumann modes (overlaps 0.99999-0.9996 for P2-P10), giving H1-H5 within 0.05-1.1 c. The regular and I pieces (P about twice as long
as wide, hexagon exactly transverse) have only some near-unisons: modes with little cross-axis variation. The cube (O; no long axis),
T (P flat) and the asymmetric piece (hexagon 17.8° off the axis, 1.7 : 1) have few or none. To prove: an asymptotic statement for
thin P (the gap tending to 0 with the aspect ratio), not attempted here.


## 4. Verdict

**The candidate theorem (every Neumann eigenvalue of H is one of P) is FALSE.**
- Proved exactly for DICTO O (Theorem 1): the lowest tone of the O piece lies strictly below every nonzero tone of the cube.
- Seen numerically, with resolved gaps, for the regular, I, T, Penta-die R and asymmetric pieces. Even the lowest tone misses:
  by 0.106, 0.105, 76.1, 0.050 and 87.2 c respectively, at 549, 572, 57948, 546 and 338684 uncertainties.
- Not even "at least the low ones" holds.

What holds exactly, for every tetrahedron and its kept corner, is Theorem 2: μk(H) ≤ ek and μk(H) ≤ ok (the even and odd parts of
P's spectrum under the point reflection). The identity behind it, R_H(U|H) = λ_P for a mode of one parity, gives the exact
formula λ_P − μk = Σ_{j≠k} c_j² (μ_j − μk) for the near-unisons. Exact inclusion would need a mirror join; the heptahedron and its
flip are joined by a point reflection, which moves the hexagon's points (except its centre).
Open: the two unresolved near-coincidences (regular H11, I H11; blocker precision), and a thin-limit theorem for the needle-like
pairs (the Penta-die pieces).

## 5. The Penta-die's symmetry heptahedron: tones and bell (DICTO 6 Dec; scripts/symmetry_tones2.py, bell_sample.py)

The symmetry heptahedron is two of the Penta-die's 120 mirror sectors joined: 2 triangles, 4 quadrilaterals, 1 hexagon
(data/symmetry_heptahedron.json, copied from studies/2026-12-05-penta-die-heptahedra). It is not a cut tetrahedron, so it is
meshed as a general convex polyhedron.
- **First mesher** (centroid fan, refined; scripts/symmetry_tones.py, job tonal-sym, logs/symmetry_tones_fan.out): FINAL FAIL
  because R's control failed. R's level 3 to level 4 change was 12% (tone 7), and R at level 4 differed from the music study by
  1.1e-2. This is the same unsettled fan mesh the music study met for its thin pieces. The symmetry shape changed by only 5.9e-3,
  but the method was dropped.
- **Second mesher** (job tonal-sym2, FINAL ok, logs/symmetry_tones2.out): a Delaunay tetrahedralisation of a point set whose hull
  is the shape (corners, edge points, a triangular lattice in each face, a jittered interior lattice; duplicate edge points
  removed; flat simplices removed). Checks: mesh volume = hull volume (1e-12); every boundary triangle on a face plane (1e-9).
  Levels s = 8, 11, 15 (spacing = thinnest width / s), P2. Cube control 2.5e-4 (s = 11). **R by this mesher agrees with the music
  study's cell-mesh n = 24 tones to 1.1e-4 at worst (tones 1-8).** The symmetry shape's last-level change is at most 4.7e-5
  (under 0.05 c). The tones used are the finest level, because the Delaunay meshes are not nested, so extrapolation is only a
  cross-check (it agrees to 1e-5).

Tones at true size on the score's scale (R's tone 1 = 220 Hz), in cents above R's tone 1:

| tone | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| symmetry heptahedron, Hz | 214.14 | 251.65 | 367.98 | 376.22 | 448.86 | 518.53 | 542.33 | 569.37 |
| cents above R1 | −46.8 | +232.7 | +890.6 | +928.9 | +1234.5 | +1484.3 | +1562.0 | +1646.2 |
| R, Hz (music study) | 220.00 | 372.13 | 521.99 | 673.30 | 823.75 | 907.42 | 973.18 | 1036.50 |

Facts seen (information): the symmetry heptahedron has 6.79 times R's volume, yet its lowest tone is only 46.8 c below R's. Its
tone 3 lies 19.4 c below R's tone 2. Its tones are far denser than R's: 8 tones within 1.41 octaves, against R's 2.24.

**Bell sample** (scripts/bell_sample.py; logs/bell_sample.out): the music study's bell() and reverb() unchanged, each shape's own
eight tones, struck tone = tone 1. Symmetry bell three times (0.5-5.5 s), alternating with R (8-14 s), both together at 16.5 s,
decaying to 21 s. 48 kHz stereo 16-bit, peak −1.00 dBFS, RMS −13.0 dBFS, 0 clipped samples; the Ogg (Vorbis q7) decodes to a
peak of −0.9 dB. Reading folder: penta-die-symmetry-heptahedron-bell.ogg / .wav (audio not committed).

## 6. Prior art (sources checked)

Checked (free copies opened unless marked):
- **Rowlett, Blom, Nordell, Thim, Vahnberg 2021**, "Crystallographic groups, strictly tessellating polytopes, and analytic
  eigenfunctions", Amer. Math. Monthly 128, arXiv:2012.03288 (opened, Theorem 2 and Corollary 1). A polytope's first Dirichlet
  eigenfunction is real analytic iff the polytope strictly tessellates iff it is an alcove of a crystallographic Coxeter group, and
  then all eigenfunctions are trigonometric. Dirichlet only. Relevance: closed-form spectra exist only for alcoves. Our H and P are
  not alcoves (dihedral angles such as arccos(1/√3) at the hexagon of the O piece are not π/m), so no closed form was expected;
  Theorem 1 uses the cube's closed form only.
- **Bérard 1980**, "Spectres et groupes cristallographiques I", Invent. Math. 58, 179-199 (NOT opened; as cited by Rowlett et al.:
  alcoves have complete trigonometric Dirichlet eigenfunctions with explicit eigenvalues).
- **McCartin 2008**, Applied Math. Sciences 2 (58), 2891-2901 (NOT opened; per Rowlett et al., the planar classification under
  Dirichlet or Neumann conditions: rectangles and three triangles).
- **Buser, Conway, Doyle, Semmler 1994**, "Some planar isospectral domains", IMRN, arXiv:1005.1839 (opened, Transplantation). An
  eigenfunction of one domain is rebuilt on another from its pieces on congruent triangles, joined by the reflection principle
  (mirror reflections). The same proof with plus signs gives Neumann isospectrality. Relevance: exact spectral relations under
  gluing come from mirror joins. Our join is a point reflection, which is the obstruction in section 2.
- **Gordon, Webb, Wolpert 1992**, "One cannot hear the shape of a drum", Bull. AMS 27, arXiv:math/9207215 (opened, abstract and
  method): isospectral non-congruent planar domains by an extension of Sunada's method. Context only.
- **Kac 1966**, "Can one hear the shape of a drum?", Amer. Math. Monthly 73 (link only, not opened). **Sunada 1985**, Ann. of Math.
  121 (not opened; cited through Gordon–Webb–Wolpert). Context only.
- **Laugesen, Siudeja 2009**, "Maximizing Neumann fundamental tones of triangles", arXiv:0907.1562 (opened, abstract), and the
  related triangle papers found by search (Laugesen–Siudeja arXiv:0907.1552; Laugesen–Pan–Son arXiv:1102.0071; search summaries only).
  These are Neumann tones of triangles. Searches for Neumann eigenvalues of tetrahedra found no closed forms and no study of a
  tetrahedron piece against its parallelepiped.
- Even/odd splitting of the Neumann spectrum under a symmetry is standard (e.g. arXiv:1410.6702 on the square; search result
  only, not opened). The min-max principle is Courant–Hilbert (standard). Theorem 2's restriction argument is a direct use of these; no
  source stating it for point-reflection halves was found. It is presented as ours, standard in method.
- Music side (context, already in the library): Tymoczko 2006 and Callender–Quinn–Tymoczko 2008 (geometry of chords; voice-leading
  spaces as quotients of R^n, used in the 2 Dec study). Sethares, "Tuning, Timbre, Spectrum, Scale" (Springer, 2nd ed. 2005) and
  Rossing's bell and percussion acoustics (books; not opened, no free copy) are the standard references for deriving scales and
  consonance from the overtones of a struck body. The bell timbre here (a shape's own tones as partials) is the same idea, and is
  credited to that line of work when the paper uses it.
Library: Rowlett et al. 2021, Gordon–Webb–Wolpert 1992, Buser–Conway–Doyle–Semmler 1994 and Laugesen–Siudeja 2009 were added as
open copies, and Kac 1966, Bérard 1980 and McCartin 2008 as link entries (papers/MANIFEST.json, category spectral-2026-12-06;
INDEX.html rebuilt; INDEX.pdf still to rebuild where Playwright is installed).

## Files

- scripts/inclusion.py: H and P spectra, Richardson, gaps, mode analysis (parity, R_H identity, overlaps). Usage in its header.
- scripts/exact_cube.py: Theorem 1's exact data (sympy).
- scripts/symmetry_tones.py (fan mesh, superseded by the next), scripts/symmetry_tones2.py, scripts/bell_sample.py.
- data/: inclusion.json, symmetry_tones2.json, symmetry_heptahedron.json, R_heptahedron.json, music_tones_n24.json (copies of the
  inputs from the Penta-die studies).
- logs/: inclusion.out, exact_cube.out, symmetry_tones_fan.out, symmetry_tones2.out, bell_sample.out.
