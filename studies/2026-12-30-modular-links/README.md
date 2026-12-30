# Modular links: the polytypes' closed walks, and the DICTO Heptahedra

Study of 30 December 2026. Exact arithmetic throughout (integers, Fractions; floating
point is used nowhere in a check). Scripts in `scripts/`, outputs in `results/`.

## PURPOSE

After an outline of links between number theory, automorphic forms and our work, DICTO
chose "1a" and added: "wondering if heptahedra also have any relevance if explored".

Part 1 (1a): state exactly what the Loop Equality (#102, "Every Site Hears the Same: the
Loop Equality Is a Theorem", DICTO DOI 10.5281/zenodo.24037664) gives once the known
modularity of the Domb numbers is put beside it. Part 2: test, concretely, whether the
DICTO Heptahedra have number-theoretic or modular relevance; a negative is a valid outcome.

## KNOWN (others)

- **Domb numbers.** The closed walks of length 2n at a site of diamond are the Domb
  numbers D_n = sum_k C(n,k)^2 C(2k,k) C(2n-2k,n-k) (Domb 1960; OEIS A002895).
- **Their modular parametrisation (level 6, weight 2).** Chan, Chan and Liu, "Domb's numbers
  and Ramanujan-Sato type series for 1/pi", Adv. Math. 186 (2004) 396-410. In the table
  form of Cooper, "Apéry-like sequences defined by four-term recurrence relations",
  arXiv:2302.00757 (2023), Table 2, row 6(B) (read): with q = e^{2 pi i tau},

      w(tau) = eta(2tau)^6 eta(6tau)^6 / ( eta(tau)^6 eta(3tau)^6 )      = q + 6q^2 + 21q^3 + 68q^4 + ...
      y(tau) = eta(tau)^4 eta(3tau)^4 / ( eta(2tau)^2 eta(6tau)^2 )      = 1 - 4q + 4q^2 - 4q^3 + 20q^4 - ...
      sum_{n>=0} (-1)^n D_n w^n = y        (near tau = i infinity, |w| < 1/16),

  with the differentiation formula q dw/dq = y w sqrt((1+4w)(1+16w)) (Cooper (3.4)-(3.5),
  alpha = 10, gamma = -9). Cooper's Table 1, row 6(B), pairs this with the honeycomb walks
  A002893 (weight 1), and his change of variables (3.3) links the two. The Chan-Chan-Liu
  paper itself was not read here; its content is taken from Cooper's table and from Guttmann,
  "Lattice Green functions in all dimensions" (2010; reference library), which cites it
  together with Rogers, Ramanujan J. 18 (2009) 327-340, for the 1/pi series in the diamond
  coefficients (Guttmann, eqs. (24)-(25)). Zagier's list of sporadic Apéry-like sequences
  (via Cooper, Table 1) and Almkvist-van Straten-Zudilin are the wider context.
- **The closed walks of periodic polytypes** equal diamond's (Nagle 1966 for ice; Thorpe,
  "Random walks in polytype structures", J. Math. Phys. 1972), as #102 credits.
- **Ihara-Bass.** The relation between non-backtracking and ordinary walks on a regular
  graph (Ihara; Bass 1992); #102 uses its per-site form.
- **Theta series of lattices and lattice cosets** are modular forms of weight d/2; for
  sums of three squares the coefficients are tied to class numbers (Gauss). The bcc theta
  series is theta3(q^4)^3 + theta2(q^4)^3 (Conway and Sloane, SPLAG, Ch. 4).
- **Hirzebruch** (Russian Math. Surveys 31:5 (1976) 96-110): the Hilbert modular surface of
  the principal congruence subgroup of level 2 of the Hilbert modular group of Q(sqrt5) is
  the Clebsch diagonal cubic blown up in its 10 Eckardt points; the quotient group is the
  icosahedral group A5, and Klein's icosahedral invariants are the tool (read through
  summaries: Wikipedia "Clebsch surface", the Math-Net.ru listing; full text not read).
- **Scissors congruence.** Volume and Dehn invariant decide Euclidean scissors congruence in
  3D (Sydler 1965); the group-homology and K-theory reading is Dupont and Sah (1982) and
  Dupont's book (2001), and Zakharevich, "Scissors congruence as K-theory" (2011; reference
  library). A space-filling polyhedron has Dehn invariant zero (Debrunner 1980; Lagarias and
  Moews 1995, reference library).

## RESULTS, part 1: the polytypes' closed walks are modular

**Statement.** Let sigma be any close-packed stacking (3C, 2H, 4H, 6H, 9R, any other,
periodic or not; the scope of #102 Theorem 1 and Lemma 2(a): full close-packed layers,
nearest-neighbour bonds) and v any site of its tetrahedral network. By #102, Lemma 2(a),
the number W_{2n}(v) of closed walks of length 2n at v is D_n, and odd closed walks are 0.
Hence, with w and y as above, for tau near i infinity,

    sum_{m>=0} W_m(v) x^m  =  y(tau)      whenever x^2 = -w(tau),

that is, the closed-walk generating function at every site of every stacking is the
weight-2 form y of level 6, read through the level-6 function -w. y is a holomorphic
modular form of weight 2 for Gamma0(6) (its eta exponents satisfy the Gordon-Hughes-Newman
conditions; orders at the cusps infinity, 0, 1/2, 1/3: 0, 1, 0, 1). w is a modular function
for Gamma0(6) with divisor (Ligozat's formula) zeros at the cusps infinity, 1/2 and poles at
0, 1/3, so of degree 2 on X0(6); the Atkin-Lehner involution W3 permutes its eta factors
(1<->3, 2<->6), so w o W3 = c w, and c = 1 because W3's coset contains the elliptic element
(3, 1; -12, -3) fixing tau0 = (-1 + i/sqrt3)/4, where w(tau0) is not 0 (eta has no zeros).
So w is the hauptmodul of Gamma0(6)+3, and by the differentiation formula its only critical
points in the upper half-plane are where w = -1/4 or -1/16 (elliptic points of order 2).

**Checks** (`scripts/part1_checks.py`, `results/part1_results.json`), all exact, 40 terms:
1. the q-expansion of sum (-1)^n D_n w^n equals that of y to q^39 (PASS);
2. series reversion from w and y alone recovers D_0..D_39 and equals the binomial sum
   (PASS); 3. (q dw/dq)^2 = y^2 w^2 (1+4w)(1+16w) to q^39 (PASS);
4. Cooper's correspondence to the honeycomb: sum (-1)^n D_n (x/(1-10x+9x^2))^n =
   (1-10x+9x^2) H(x)^2, H = sum of A002893 (PASS, 40 terms).
Independently, `scripts/find_domb_param.py` searched all eta quotients on {1,2,3,6} with
exponents in [-12,12] (weight 0, order 1, both signs) for which sum D_n t^n is again an eta
quotient: exactly one, t = -w, form y (30 terms), so the parametrisation was found again
from the numbers, not only copied.

**Non-backtracking loops (A400949).** Let T(u) = sum t_m u^m, t_m the loops at a site
(#102 Theorem 1), and G(s) = sum D_n s^n. Then, exactly,

    T(u) = 2u^2/(1-u^2) - 1 + (1-3u^2)/(1+3u^2) * G( u^2/(1+3u^2)^2 ).

Proof. #102 Theorem 1 gives sum t_m u^m/m = -log(1-u^2) - E[log(1 - u lambda + 3u^2)],
where E[lambda^i] = W_i (the moments at the site; all identities are of formal power series,
each coefficient a finite sum). Apply u d/du: T = 2u^2/(1-u^2) + E[(u lambda - 6u^2)/(1 - u
lambda + 3u^2)], and (u lambda - 6u^2)/(1 - u lambda + 3u^2) = -1 + (1-3u^2)/(1 - u lambda +
3u^2). Finally E[1/(1 - u lambda + 3u^2)] = (1/(1+3u^2)) sum_i W_i x^i with x = u/(1+3u^2),
and sum_i W_i x^i = G(x^2) since odd W_i vanish. QED. (The substitution x = u/(1+qu^2) is
the standard one between non-backtracking and ordinary walks on a (q+1)-regular graph.)
Check: this closed form equals the Ihara-Bass series of #102 for all m <= 79 and the 15
published values m = 6..34 (PASS). So

    T(u) = 2u^2/(1-u^2) - 1 + (1-3u^2)/(1+3u^2) * y(tau)      whenever  w(tau) = -u^2/(1+3u^2)^2.

The loops are thus an algebraic (rational in u) transform of the same weight-2 form. They
are not modular in the variable u in the way the closed walks are, and this is proved:
w is a hauptmodul, so some tau1 in the upper half-plane has w(tau1) = -1/12; it is not an
elliptic point ((1 - 1/3)(1 - 4/3) is not 0), so dw/dtau is not 0 there (y and w do not
vanish). But s = v/(1+3v)^2, v = u^2, has ds/dv = (1-3v)/(1+3v)^3 = 0 at v = 1/3, s = 1/12.
Near tau1, v - 1/3 is a branch of a square root of (tau - tau1): v (and u) is not a
single-valued function of tau, so it is not a modular function for any group.

**Known and ours.** Known: the modularity of the Domb generating function (Chan, Chan, Liu
2004; Cooper's table), the equality of closed walks with diamond's for periodic polytypes
(Nagle; Thorpe 1972), the Ihara-Bass relation. Follows from ours (#102): the modular
statement at every single site and for aperiodic stackings (e.g. the Fibonacci stacking),
and the exact transform carrying it to the non-backtracking loops A400949 at every site,
with the proof that the transform's variable is not modular. The closed form of T(u) is
elementary; it was not found in the sources checked (Cooper 2023, Guttmann 2010, OEIS
A400949 and A002895 entries), which is not a claim that it is new.

## RESULTS, part 2: do the DICTO Heptahedra have modular relevance?

**(a) Shells by distance: relevant only through Z^3 (trivial).** Tiling: the truncated-
octahedron tiling by half-cubes, pieces p + s.Q, p in B = 2Z^3 u (2Z^3+(1,1,1)),
s in {+-1}^3 (ladder draft, Proposition 1). The centroid of Q is exactly (35/96)(1,1,1)
(volume 1/2; `scripts/theta_halfcube.py`). Centroids about a point of B, scaled by 96:
X = 96p + 35s. Their theta series is exactly

    Theta(q) = sum_pieces q^{|X|^2} = 8 (A^3 + B^3),
    A = sum_{x = 35 mod 192} q^{x^2},   B = sum_{x = 61 mod 192} q^{x^2},

checked against direct enumeration of all pieces for every norm up to 2,000,000 (PASS). It
is a modular form of weight 3/2 (a cube of one-dimensional theta functions with
characteristics, standard: Shimura 1973) for a congruence subgroup of large level. First 40
norms N = |96 x|^2 (|x|^2 = N/9216) and counts:
N = 3675, 11163, 24603, 27099, 38043, 50523, 51483, 53979, 71451, 73947, 77403, 84891,
98331, 100827, 104283, 111771, 124251, 125211, 127707, 131739, 138651, 145179, 147675,
154587, 171099, 172059, 174555, 178011, 185499, 192027, 197979, 201435, 205467, 212379,
218907, 224859, 225819, 228315, 232347, 244827;
counts 8, 8, 24, 24, 24, 24, 8, 24, 24, 8, 48, 48, 24, 24, 24, 24, 24, 48, 24, 24, 24, 24,
48, 8, 24, 48, 48, 24, 48, 8, 48, 48, 24, 24, 48, 48, 24, 48, 48, 24.
Control: the cell centres (B) give theta3(q^4)^3 + theta2(q^4)^3, checked to norm 400
(first 40 in `results/theta_halfcube.json`). Verdict: the series is modular only because
every set here is a union of cosets of a cubic lattice; it factors into one-dimensional
thetas, and the piece enters through one rational number, the centroid offset 35/96. All
norms are sums of three odd squares in fixed classes mod 192: the arithmetic (sums of three
squares, class numbers) is that of Z^3, not of the heptahedra.

**(b) Closed walks on the networks: no match, no modular structure seen.** The papers
define pieces, not a graph; we take the corner graph (all corners of heptahedra and
windows; piece edges split at every corner on them). Counted exactly at the centre, lengths
0-25, with a completeness check (every vertex within graph distance 13 lies where all its
pieces are built; an earlier under-built run failed the check and differed from length 18
on, so the check is sensitive): the #126/#136 networks of the tetrahedron (degree 4 at the
centre), octahedron (6), cube (14), and the #130 networks of the truncated octahedron (38)
and rhombic dodecahedron (26); and the periodic half-cube tiling of the ladder draft at its
three kinds of vertex (a point of B; a point of Z^3 not in B; an edge midpoint; degree 6
each). E.g. octahedron network: 1, 0, 6, 0, 66, 72, 1020, 2568, 19266, 70176, ...; half-cube
tiling at a point of B: 1, 0, 6, 0, 66, 72, 1044, 2832, 22002, 89136, ... (all in
`results/nw_*.json`). Odd closed walks occur in every case (triangles in the cut faces), so
no case is bipartite like diamond. Compared exactly (`scripts/compare_apery.py`; 768 tests:
full sequence, even and odd parts, shifts 0/1, scalings c a(n) r^n) with Domb, honeycomb
A002893, simple cubic A002896, bcc A002897, fcc A002899, Franel A000172, Apéry A005259 and
A005258, Zagier's sporadic 6(A), level 8 and level 9, Almkvist-Zudilin A125143, A290575,
A000984, A002894: no match. The OEIS (eight queries, first ten terms after the leading
1, 0; control query with Domb terms returned A002895): none of the eight sequences found.
Verdict: the cone networks are not periodic, so there is no lattice Green function and no
reason for modularity; the periodic half-cube tiling has a D-finite site generating function
(as every periodic graph), but nothing Apéry-like or modular is seen in 26 terms.

**(c) The golden field: shared field only.** The D and I pieces have coordinates in Q(sqrt5),
so their volumes lie in Q(sqrt5) and their dihedral angles are arccosines of elements of
Q(sqrt5) (ladder draft, Section 4). Hirzebruch's 1976 link is between the icosahedral group
A5 (with Klein's invariants) and the level-2 congruence quotient of the Hilbert modular
group of Q(sqrt5); it concerns the symmetry group, not lengths, angles, volumes or Dehn
invariants of solids. Nothing of our pieces was found to land in it: the overlap is the
field Q(sqrt5) and the icosahedral symmetry that every icosahedral object shares.

**(d) Background (one sentence).** Volume and Dehn invariant classify Euclidean scissors
congruence in 3D (Sydler 1965), and Dupont and Sah place the Dehn invariant in a sequence
of group homology and K-theory (Dupont 2001; Zakharevich 2011); every space-filler, so every
DICTO Heptahedron that tiles with its point reflection, has Dehn invariant zero (Debrunner
1980), which is where our pieces meet that theory, not in modular forms.

## OPEN

- The networks of the icosahedron and dodecahedron (#136) were not counted: they need
  exact arithmetic in Q(sqrt5) in the network builder (the seams change the corner graph);
  the cuboctahedral network of #136 Theorem 2 was not counted (its squares are split into
  two triangles in the twin picture, into four in #126: the graph depends on that choice).
- Whether the periodic half-cube tiling's site generating functions satisfy a short linear
  recurrence was not tested (26 terms are too few for the expected order).
- The Chan-Chan-Liu paper and Hirzebruch's paper were not read in full (content from Cooper
  2023, Guttmann 2010 and summaries).

## Method notes

Compute: foreground calls of 110 s or less, eight cores; network sizes S = 14 (T, O, C) and
17 (TO, RD) shells of the cut cube grid; periodic tiling on 32^3 cubes.

FINAL ok (part 1: all checks PASS; part 2: (a) modular only through Z^3, (b) no match in
768 exact tests and 8 OEIS queries, (c) shared field only, (d) background) — conditional on
the cited statements of Chan-Chan-Liu (via Cooper 2023, Table 2) and Hirzebruch (via
summaries), which were not read in full.
