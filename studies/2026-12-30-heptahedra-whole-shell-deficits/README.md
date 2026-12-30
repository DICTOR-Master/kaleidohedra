# Shell deficits of the DICTO Heptahedra on WHOLE shells (3D pilot, 30 Dec 2026)

PURPOSE: the 3D pilot of DICTO's angle idea, redone on whole shells. His words, 20 Dec: "an oeis sequence based on a 2d reading of the
angles of my DICTO Heptahedron how each shell of each platonic solid adds up to 360 degrees starting from the core outwards and
including the pits/ spikes"; "counting upwards a few degrees at a time getting infinitely smaller divisions". The 20 Dec pilot
(studies/2026-12-20-heptahedra-shell-deficits) was superseded on 21 Dec (DICTO decision 1a) because its shells left out #126's turned
window fillers (#126 Theorems 7(b), 8: "skin d ... the filled shell"). On 30 Dec he asked whether the pilot had gone out (it had
not). Question: on whole shells, do new deficit values keep appearing shell after shell ("infinitely smaller divisions"), or does
the list close? Which counts per shell are candidate sequences? A pilot page for DICTO to choose terms; no OEIS search or submission.

METHOD: whole shells as in studies/2026-12-21-heptahedra-whole-shells (#126 Theorems 7, 8): whole shell n = the pieces H(T) moved by
(2/3)(a T1 + b T2 + c T3), a + b + c = n, plus the turned pieces H'(T) moved by (2/3)(a T1 + b T2 + c T3), a + b + c = n − 1, where
H'(T) is the point reflection of H(T) in (1/3)(T1 + T2 + T3), i.e. H(−T) moved by (2/3)(T1 + T2 + T3); whole shell 0 = the body;
(n + 1)² N pieces in whole shell n (N = 60, 20, 24, 4, 8). For D, I, C, O, −T is again a body tetrahedron; for T the four turned
pieces are new shapes. The outer surface of body + whole shells 1..n, its corners, deficits (360° minus the face angles), shapes
(convex / dimple / saddle by fold kinds), both readings (closed: pieces touching along an edge kept joined; opened: those contacts
opened), components and tunnels are computed by the 20 Dec pilot's code, copied unchanged (scripts/shell_deficits_20dec.py; every
function before its main()): exact Q(√5) plane grouping, exact convex clipping of opposite faces, T-junctions, half-edge pairing,
vertex cycles, coplanar merging. Exact forms of the deficits: face angles rational degrees or ± arccos √c, c in Q(√5); relations
between them by PSLQ at 40 digits, checked to 1e-30 (scripts/post.py, as the 20 Dec post.py). Candidate formulas: the exact quadratic
through n = 0, 1, 2, tested on every further computed shell.
Computed: D whole shells 0..7, I and C 0..9, T and O 0..12; each ring computed from scratch; each call under 110 s on 8 cores
(D n = 7: 12240 pieces, 45 s).
Scripts: scripts/whole_deficits.py (pieces of whole shells, rings; mode build = control), scripts/check_control.py,
scripts/post.py (exact forms, checks, sequences), scripts/fig_whole_deficits.py (page, from the 20 Dec fig_deficits.py),
scripts/shell_deficits_20dec.py (the pilot's surface code, unchanged); proof: scripts/locality.py, scripts/predict.py.
Results: results/ring_whole_<solid>_<n>.json (one ring each), results/mesh_whole_<solid>_<n>.json (n ≤ 2, page),
results/summary.txt (every ring, both readings, every deficit value with count, shapes and exact form), results/table.json,
results/sequences.json, results/run.log, results/post.log; control: results/ring_build_<solid>_<n>.json, results/control-run.log,
results/control_build_20dec.json, results/control-check.log; proof: results/classes_<solid>_<n>.json, results/proof_counts.json,
results/locality.log, results/predict.log (the "fit, not proved" status in results/sequences.json predates the proof).
Page: figures/heptahedra-whole-shell-deficits-pilot-3012-2115.pdf (reading folder: 4-UNFINISHED-heptahedra-whole-shell-deficits-pilot-3012-2115.pdf).

CHECKS (post.py FINAL ok; check_control.py FINAL ok):
- Pieces per whole shell = (n + 1)² N, no piece repeated, all five solids, every ring.
- Turned piece: for every body tetrahedron the window piece at m = 0 has exactly the corner set of the point reflection of H(T) in
  (1/3)(T1 + T2 + T3) (exact, Q(√5)).
- Descartes, exact, every ring and both readings (108 ring readings): the total of the exact deficit forms, reduced in the PSLQ basis,
  is exactly 360° × χ = 720° × (1 − tunnels) (rational part 720°, every basis coefficient 0); the integer count
  360·V − 180·Σ(sides − 2) over all vertex copies equals 360·χ; mpmath total within 1e-33 of 720°.
- Every half-edge paired; every vertex cycle closed; exactly one surface, outer, in every ring; no inner cavity; core solid angles add
  to 4π (12°, 36°, 30°, 180°, 90° per piece in the 720° measure).
- Control: the 20 Dec shells (build pieces only), recomputed with the same script in mode build, n = 0..4, all five solids, both
  readings: pieces, corners, spikes, pits, flat, convex, dimple, saddle, χ, components, non-manifold half-edges, every distinct deficit
  value and its count equal the 20 Dec results (D corners 212, 932, 2402, 4862, 8552; tunnels 0, 90, 390, 1020, 2100). So the whole-shell
  differences come from the window pieces, not from the code.

RESULTS (closed reading; the opened reading gives the same surface in every ring: with the windows filled there is no edge where
pieces of the surface meet along an edge only, 0 non-manifold half-edges).
"Infinitely smaller divisions": NOT seen on whole shells either. For every solid the list of deficit values is complete at n = 1
and is the same list at every later shell: PROVED for every n (PROOF below; computed and equal up to n = 7 for D, 9 for I and C,
12 for T and O).
The smallest |deficit| is the body's for D, I, C (2.7547° = 2β − 72°, 3.4349° = α − 60°, 19.4712° = 2α − 90°) and for O (30°); for T a
smaller value comes in at n = 1 (21.0576° = 4α − 120°, a pit) and stays the smallest. What grows is the number of corners, not the
fineness of the angles. Whole shells close the 20 Dec windows: 0 tunnels at every shell, proved (20 Dec, without the window pieces:
N·n(n+1)(4n+5)/12 tunnels).
Deficit values (all of them; exact; α, β as in the 20 Dec pilot):
- D (10; α = arccos √(5/9), β = arccos √(1/3 + 2√5/15)): −216°, −252° + α + 2β (−135.4349°), −36°, −72° + α (−30.1897°), −72° + 2β (2.7547°),
  360° − 6β (135.7358°), 360° − 5α (150.9484°), 360° − 2α − 2β (201.6246°), 360° − 4β (210.4905°), 360° − α − 2β (243.4349°).
- I (5; α = arccos √(1/5)): −240° + 2α (−113.1301°), α − 60° (3.4349°), 360° − 5α (42.8253°), 360° − 4α (106.2602°), 360° − 3α (169.6952°).
- C (9; α = arccos √(1/3)): −180°, −90°, 90° − 2α (−19.4712°), 2α − 90° (19.4712°), 360° − 6α (31.5863°), 8α − 360° (77.8849°), 2α (109.4712°),
  360° − 4α (141.0576°), 180°.
- T (4; α = arccos √(2/3)): 8α − 360° (−77.8849°), 120° − 4α (−21.0576°), 6α − 180° (31.5863°), 120° − 2α (49.4712°).
- O (3): −60°, 30°, 90°.
Every pit (deficit < 0) is a saddle; dimples have positive deficits (as on 20 Dec). Counts per value grow by vertex / edge / face of
the scaled solid (e.g. D at n ≥ 1: 360° − 6β ×20 and 360° − 5α ×12 fixed; −36°, −72° + α, −72° + 2β ×60(n + 1); 360° − 4β ×30n;
360° − 2α − 2β ×60n; −216° ×30n(n + 1); −252° + α + 2β ×60n(n + 1); 360° − α − 2β ×60n²): proved for every n >= 1
(PROOF, Step 4; all five solids in results/proof_counts.json).
Candidate sequences per whole shell n (body + whole shells 1..n). Each formula is PROVED for every n >= 1 (PROOF below) and holds at
n = 0 by computation; it was first found as the quadratic through n = 0, 1, 2, and every computed shell agrees.
- corners: D 212, 722, 1532, 2642, 4052, 5762, 7772, 10082 = 150n² + 360n + 212; I 72, 242, 512, 882, 1352, ... = 50n² + 120n + 72;
  C 62, 242, 542, 962, 1502, ... = 60n² + 120n + 62; T 16, 50, 104, 178, 272, ... = 10n² + 24n + 16; O 24, 80, 176, 312, 488, ... = 20n² + 36n + 24.
  (Leading term (5/2)N n² for all five.)
- spikes (deficit > 0): D 92, 302, 632, 1082, ... = 60n² + 150n + 92; I 72, 182, 332, 522, ... = 20n² + 90n + 72; C 38, 122, 254, 434, ... =
  24n² + 60n + 38; T 16, 32, 56, 88, ... = 4n² + 12n + 16; O 24, 56, 104, 168, ... = 8n² + 24n + 24.
- pits (deficit < 0): D 120, 420, 900, 1560, ... = 30(n + 1)(3n + 4); I 0, 60, 180, 360, ... = 30n(n + 1); C 24, 120, 288, 528, ... =
  12(n + 1)(3n + 2); T 0, 18, 48, 90, ... = 6n(n + 2); O 0, 24, 72, 144, ... = 12n(n + 1).
- tunnels: 0 at every shell, all five solids, both readings (proved, PROOF Step 6).
- distinct deficit values: D 5, then 10; I 2, then 5; C 4, then 9; T 2, then 4; O 1, then 3 (constant from n = 1, proved).
- also (results/sequences.json): convex D 30n(n + 1), I 10n(n + 1), C 12n(n + 1), T 2n² + 14n + 16, O 4n² + 28n + 24; dimple D 30n² + 60n + 32,
  I 10n² + 20n + 12, C 12n² + 24n + 14, T 2n(n − 1), O 4n(n − 1); saddle D 90(n + 1)(n + 2), I 30(n + 1)(n + 2), C 12(n + 1)(3n + 4),
  T 6n(n + 2), O 12n(n + 1) (for T and O every pit is a saddle and every saddle a pit).

PROOF (30 Dec 2026, item 2 of the first OPEN list; scripts/locality.py, scripts/predict.py; results/classes_<solid>_<n>.json,
results/proof_counts.json, results/locality.log, results/predict.log; locality.py ok on every classified ring, predict.py FINAL ok).
Statement. For all five solids and every n >= 1: (i) the number of corners of each deficit value and shape is the polynomial of
results/proof_counts.json ("per_value_n_ge_1"); so corners, spikes, pits, convex, dimple, saddle are the quadratics of RESULTS, which
also hold at n = 0 (computed); (ii) the deficit values are the n = 1 list; (iii) the surface is one sphere, 0 tunnels; (iv) the closed
and opened readings agree. Starting shell n0 = 1; neighbourhood radius 1/(2√3) in the s-coordinates of each cone containing the corner (a face plane s_i ∈ Z or
Σ s ∈ Z + 1/2 not through a point of (1/2)Z³ is at least that far from it, so in that ball W_n is a cone from the corner and fixes
its type); every class occurs from n = 3 on.
Step 1 (coordinates). In the cone K_T = {Σ s_i a_i : s >= 0}, a_i = (2/3) T_i, of a body tetrahedron T = (O, T1, T2, T3), H(T) is the
tetrahedron {s >= 0, Σ s <= 3/2} cut at a third of each edge at T1, T2, T3, i.e. L = {0 <= s_i <= 1, Σ s <= 3/2}, the lower half of the
unit cube; the turned piece H'(T) (point reflection in s = (1/2, 1/2, 1/2)) is the upper half U = {0 <= s_i <= 1, Σ s >= 3/2}. So the
pieces of body + whole shells 1..n in K_T are k + L (k in Z³, k >= 0, Σ k <= n) and k + U (Σ k <= n − 1):
R_n = ∪_{Σk <= n−1} (k + [0,1]³) ∪ ∪_{Σk = n} (k + L). At a point s > 0 with no integer coordinate and Σ frac(s) ≠ 3/2, s is in R_n
iff g(s) <= n, g(s) = Σ ⌊s_i⌋ + [Σ frac(s_i) > 3/2]; R_n is the closure of such points. (a) g(s + e_i) = g(s) + 1, and g(s + v) = g(s)
for v in Λ = {v in Z³ : Σ v = 0}; (b) g is non-decreasing in each s_i (crossing an integer adds 1 to Σ⌊s⌋ and takes 1 from Σ frac);
(c) {s >= 0, Σ s <= n} ⊆ R_n ⊆ {Σ s <= n + 2}. Every piece of cone T lies in K_T; the cones tile space, two cones meet in a wall
(two shared generators) or along a ray through a shared corner T_i, and there the coordinates along the shared generators are the
same in both cones (same a_i), so both give the same set: W_n ∩ K_T = R_n for the build W_n = ∪_T R_n.
Step 2 (half-lattice, slab). Piece faces lie on the planes s_i ∈ Z and Σ s ∈ Z + 1/2. A corner (neither flat nor inside a straight
edge) inside a cone lies on 3 independent such planes, on a wall on 2 independent lines, on a ray where a plane meets it: its
s-coordinates are in (1/2)Z. By (c) it lies in n <= Σ s <= n + 2: level λ = Σ s − n ∈ {0, 1/2, 1, 3/2, 2}. (Checked on every corner of
every classified ring, 0 failures.)
Step 3 (locality). The type of a corner (deficit, sign, shape, vertex cycles) depends only on W_n near it. Inside K_T that is R_n near
s, unchanged by s -> s + v (v in Λ) and carried to R_{n+1} by s -> s + e_i, by (a): the class of an interior corner is (T, f = s mod 1,
λ). On a wall between K_T and K_T' (shared T_j, T_k) both cones change in the same way under (s_j, s_k) -> + (1, −1), and under
+ (1, 0) with n -> n + 1, since a_j, a_k are common: class (wall, f_j, f_k, λ). On a ray t a_i every cone of the star shares a_i: class
(ray, λ = t − n). All points of one class have translated neighbourhoods, so one type. (Checked: one type per class, and the same
class list and types at n = 1, 2, 3 and the last shell: predict.py (a).)
Step 4 (counts). The points of an interior class at level n in the open cone are f + q, q in Z³, q_i >= 1 where f_i = 0, q_i >= 0
otherwise, Σ q = n + λ − Σ f: C(m + 2, 2) of them, m = n + λ − Σ f − #{f_i = 0}. Walls: m + 1 (same m in two coordinates); rays: 1.
Since Σ f + #{f_i = 0} <= 3 (walls: <= 2) and λ >= 0: m >= n − 3 (walls m >= n − 2). So (m + 1)(m + 2)/2 and m + 1 are exact for every
n >= 1 (they give 0 at m = −1, −2), and every class has a corner for every n >= 3. Hence the classes found at n = 3 are all the
classes, and for every n >= 1 the count of each type is the sum of their polynomials: an exact quadratic. For n >= 3 every class is
present, so the value list is that of the n = 3 classes; n = 1, 2 computed: the same list.
Step 5 (the computed part). Classes at n = 3 (exact): D 602 (300 interior, 270 wall, 32 ray), I 202 (100, 90, 12), C 218 (120, 84,
14), T 42 (20, 18, 4), O 64 (40, 24, 0). Their polynomials give, for every deficit value and shape, exactly the computed counts at
every computed shell n >= 1 (D 1..7, I and C 1..9, T and O 1..12), and their sums are the quadratics of RESULTS (predict.py (b)-(d)).
Step 6 (tunnels, readings). The total deficit at shell n is Σ count × value, a quadratic in n for n >= 1 (Step 4), equal to 720°
exactly at n = 1, 2, 3 (CHECKS): so 720° and χ = 2 for every n >= 1. W_n is connected (by (b) each cone part is closed downwards, so
every point joins O inside W_n) and its complement is connected (closed upwards: from an outside point the path s + t(1, 1, 1) stays
outside and goes to infinity); so its boundary is connected (Mayer–Vietoris for a compact M in S³ with M and S³ \ M connected).
At n = 3, where every class occurs, every vertex has one vertex cycle and no half-edge is non-manifold; by Step 3 this holds at every
n (a non-manifold edge would end at corners with non-manifold neighbourhoods). One connected closed surface with χ = 2: a sphere,
0 tunnels; with no edge-only contacts the closed and opened readings are the same surface.
Rests on computation: the exact surfaces at n = 0..3 (the pilot's code, exact Q(√5), with its controls) and the class list at n = 3.
Not in Lean.

OPEN (for DICTO):
1. Which terms for the pilot: (a) corners per whole shell, (b) spikes, (c) pits, (d) the distinct deficit values with their exact forms
   (a finite list per solid, not a growing sequence), (e) tunnels (0 on whole shells: no sequence). Closed and opened readings agree,
   so no choice of reading is needed.
2. (Done 30 Dec: PROOF above.) Not in Lean; a Lean form would state Steps 1-4 for the half-cube pieces and check the n = 3 class list.

FINAL ok: all checks pass; the per-shell formulas, the closed list of deficit values and 0 tunnels are proved for every n (PROOF),
resting on the exact computation at n = 0..3; open only DICTO's choice of terms (OPEN 1).
