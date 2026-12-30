# The C60 Heptahedron (DICTO's name, 30 Dec, decision 1a; earlier Cleo-IcosF), the flat C60 piece: exact Dehn invariant, space-filling test (30 Dec 2026, DICTO's ask of 30 Dec; with Claude (Anthropic)).
# Piece = truncated icosahedron cut by the cone from its centre over one icosahedron face (README Q6(e)).
# Geometry exact in Q(sqrt5) from dodeca_icosa.py; angles exact in sympy (minimal polynomials, no floating point in any decision).
# Controls: the O piece (half cube, Dehn 0, tiles), the DICTO Icosahedron Heptahedron = I piece (Dehn 0, recorded in the study), the truncated icosahedron.
# Run: python3 flat_c60_dehn.py   (needs sympy; dodeca_icosa.py, q5.py alongside)
import sys, io, contextlib, itertools, time
from collections import defaultdict
with contextlib.redirect_stdout(io.StringIO()):
    exec(open('dodeca_icosa.py').read())
import sympy as sp
from sympy import sqrt, Rational as R, pi, I, minimal_polynomial, cyclotomic_poly, totient, Poly
x = sp.Symbol('x')
T1 = time.time()
FAILS2 = []
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS2.append(name)

def s5(q): return R(q.a.numerator, q.a.denominator) + R(q.b.numerator, q.b.denominator) * sqrt(5)
def is_zero_exact(e): return minimal_polynomial(sp.nsimplify(e) if False else e, x) == x
def root_of_unity(z):
    """exact: z is a root of unity iff its minimal polynomial over Q is a cyclotomic polynomial"""
    m = Poly(minimal_polynomial(z, x), x); d = m.degree()
    for n in range(1, 400):
        if totient(n) == d and Poly(cyclotomic_poly(n, x), x) == m: return True, n
    return False, None
def ratpi(th_cs):
    """theta given by (cos, sin), exact; True iff theta is a rational multiple of pi"""
    c, s = th_cs; return root_of_unity(sp.expand(c + I * s))

def edge_data(H, Vs):
    """per edge: (length^2 in Q(sqrt5), cos of the interior dihedral (sympy), sin, the two faces' sizes)"""
    F, E = edges_of(H, Vs); out = []
    for u, w in E:
        fs = [(pl, S) for pl, S in F if u in S and w in S]
        assert len(fs) == 2
        (n1, _), S1 = fs[0]; (n2, _), S2 = fs[1]
        d = dot(n1, n2); c2 = d * d / (dot(n1, n1) * dot(n2, n2))
        c = (-1 if d.sign() > 0 else (1 if d.sign() < 0 else 0)) * sqrt(s5(c2))   # interior angle = pi - angle(outward normals)
        s = sqrt(1 - s5(c2))
        L2 = dot(sub(u, w), sub(u, w))
        out.append((L2, sp.radsimp(c), sp.radsimp(s), tuple(sorted((len(S1), len(S2))))))
    return F, E, out

def dehn(name, H, Vs, verbose=True):
    F, E, ed = edge_data(H, Vs)
    print(f"\n--- {name}: {len(Vs)} vertices, {len(E)} edges, {len(F)} faces ---")
    groups = defaultdict(list)
    for L2, c, s, fz in ed: groups[(L2, c)].append(fz)
    irr = defaultdict(list)   # length^2 -> list of (cos, sin, count)
    for (L2, c), fzs in sorted(groups.items(), key=lambda kv: (float(kv[0][0]), float(kv[0][1]))):
        s = sqrt(1 - c**2)
        rp, n = ratpi((c, sp.radsimp(s)))
        ang = float(sp.acos(c)) * 180 / float(pi)
        tag = f"rational multiple of pi (e^(i theta) a primitive {n}-th root of unity)" if rp else "NOT a rational multiple of pi (minimal polynomial of e^(i theta) not cyclotomic)"
        if verbose: print(f"  {len(fzs):3d} edges  length^2 = {L2} ({float(L2)**0.5:.6f})  faces {sorted(set(fzs))}  cos = {c}  ({ang:.4f} deg): {tag}")
        if not rp: irr[L2].append((c, sp.radsimp(s), len(fzs)))
    return F, E, irr

def class_sum_ratpi(terms):
    """terms (cos, sin, integer count): is sum count_i * theta_i a rational multiple of pi? exact"""
    z = 1
    for c, s, k in terms: z = sp.expand(z * (c + I * s) ** k)
    return root_of_unity(z)

def lengths_rationally_related(L2s):
    """pairwise: is length_i / length_j rational? (ratio^2 a rational square)"""
    out = {}
    for a, b in itertools.combinations(L2s, 2):
        r = a / b
        out[(a, b)] = (r.b == 0 and sp.sqrt(R(r.a.numerator, r.a.denominator)).is_rational)
    return out

def verdict(name, irr):
    if not irr: print(f"  {name}: every dihedral angle is a rational multiple of pi -> Dehn invariant 0"); return 0
    nz = []
    for L2, terms in irr.items():
        rp, n = class_sum_ratpi(terms)
        print(f"  {name}: length^2 {L2}: sum of the non-rational angles over these edges is " + ("a rational multiple of pi (contributes 0)" if rp else "NOT a rational multiple of pi"))
        if not rp: nz.append(L2)
    if not nz: return 0
    if len(nz) == 1: return 1
    rel = lengths_rationally_related(nz); print("  several length classes; pairwise rational ratios:", rel); return None

# ======================= the flat C60 piece =======================
print("=== the flat C60 piece: TI cap the cone over one icosahedron face (README Q6(e)) ===")
tI = TETS["I"][0]
Hf, PVf, Ff = cone_piece(HTI, list(tI))
F, E, irr = dehn("flat C60 piece", Hf, PVf)
chk("flat C60 piece: 10 vertices, 15 edges, 7 faces (3 triangles, 3 pentagons, 1 hexagon)", len(PVf) == 10 and len(E) == 15 and describe(F) == {3: 3, 5: 3, 6: 1})
# the TI edge length a and the two TI dihedral angles
_, ETI, edTI = edge_data(HTI, PVTI)
a2 = {L2 for L2, _, _, _ in edTI}; chk("truncated icosahedron: 90 edges, one length", len(ETI) == 90 and len(a2) == 1); a2 = a2.pop()
cTI = {}
for L2, c, s, fz in edTI: cTI.setdefault(fz, set()).add(c)
th1 = cTI[(5, 6)].pop(); th2 = cTI[(6, 6)].pop()
print(f"  TI edge^2 a^2 = {a2}; hexagon-pentagon angle theta1: cos = {th1} ({float(sp.acos(th1))*180/float(pi):.4f} deg); hexagon-hexagon theta2: cos = {th2} ({float(sp.acos(th2))*180/float(pi):.4f} deg)")
chk("theta2 = icosahedron dihedral angle: cos theta2 = -sqrt5/3", is_zero_exact(th2 + sqrt(5) / 3))
chk("theta1: cos^2 theta1 = (5 + 2 sqrt5)/15 (the 142.62 deg of the study)", is_zero_exact(th1**2 - (5 + 2 * sqrt(5)) / 15) and th1.is_negative)
# reduce to the Dehn Canon basis: alpha = arccos(1/sqrt5) (wordAlpha), beta = arccos((3 - sqrt5)/sqrt(3(10 - 2 sqrt5))) (wordBeta)
ca, sa = 1 / sqrt(5), 2 / sqrt(5)
cb = (3 - sqrt(5)) / sqrt(3 * (10 - 2 * sqrt(5))); sb = sqrt(1 - cb**2)
s1 = sqrt(1 - th1**2)
chk("theta1 = alpha + beta exactly (cos and sin agree; the Canon's eps-kind angle)", is_zero_exact(th1 - (ca * cb - sa * sb)) and is_zero_exact(s1 - (sa * cb + ca * sb)))
s2 = sqrt(1 - th2**2)
chk("theta2 = 2 pi - alpha - 2 beta exactly (the Canon's icosa-kind angle)",
    is_zero_exact(th2 - sp.expand(sp.re(sp.expand((ca - I * sa) * (cb - I * sb)**2)))) and is_zero_exact(s2 - sp.expand(sp.im(sp.expand((ca - I * sa) * (cb - I * sb)**2)))))
# the piece's own edges, by kind
kinds = defaultdict(int)
for (L2, c, s, fz) in edge_data(Hf, PVf)[2]:
    if L2 == a2 and is_zero_exact(c - th1): kinds["TI edge, full theta1 (hexagon-pentagon edge, triangle + hexagon)"] += 1
    elif L2 == a2 and is_zero_exact(c**2 - (1 + th2) / 2) and c.is_positive is not False: kinds["TI edge, theta2/2 (hexagon-hexagon edge halved by the mirror plane)"] += 1
    elif is_zero_exact(c): kinds["pi/2 (pentagon centre to corner: triangle meets lateral plane at right angles)"] += 1
    elif is_zero_exact(c - sp.cos(2 * pi / 5)): kinds["2 pi/5 (centre to pentagon centre: five pieces round each five-fold axis)"] += 1
    else: kinds["OTHER " + str(c)] += 1
for k, v in kinds.items(): print(f"  {v} x {k}")
chk("edge kinds: 3 x theta1, 3 x theta2/2 (all length a), 6 x pi/2, 3 x 2pi/5", sorted(kinds.values()) == [3, 3, 3, 6] and not any(k.startswith("OTHER") for k in kinds))
# Dehn invariant: only the length-a edges carry non-rational angles
chk("non-rational angles only on the six TI edges (length a)", list(irr) == [a2] and sum(k for _, _, k in irr[a2]) == 6)
v = verdict("flat C60 piece", irr)
# the sum 3 theta1 + 3 theta2/2 = (3/2)(2 theta1 + theta2) = (3/2)(2 pi + alpha) == (3/2) alpha mod pi
psi = sp.expand((th1 + I * s1)**2 * (th2 + I * s2))    # e^{i(2 theta1 + theta2)}
chk("2 theta1 + theta2 = 2 pi + alpha exactly: e^{i(2 theta1 + theta2)} = (1 + 2i)/sqrt5", is_zero_exact(sp.re(psi) - ca) and is_zero_exact(sp.im(psi) - sa))
print("  => D(flat C60 piece) = a (x) (3 theta1 + (3/2) theta2) = (3/2) a (x) (2 theta1 + theta2) = (3/2) a (x) alpha   (mod Q pi),  a = TI edge")
mp = minimal_polynomial(2 * ca, x)
chk("alpha = arccos(1/sqrt5) is not a rational multiple of pi: 2 cos alpha = 2/sqrt5 has minimal polynomial " + str(mp) + ", not monic in Z[x], so not an algebraic integer (Niven / Dehn 1901; Lean: wordAlpha_not_ratPi)",
    sp.expand(mp - (x**2 - R(4, 5))) == 0 or sp.expand(mp - (5 * x**2 - 4)) == 0)
chk("root-of-unity test agrees: e^{i alpha} = (1 + 2i)/sqrt5 is not a root of unity", not root_of_unity(sp.expand(ca + I * sa))[0])
chk("VERDICT: D(flat C60 piece) = (3/2) a (x) alpha != 0  ->  EXCLUDED as a space-filler (Debrunner 1980)", v == 1)
# cross-check: 20 D(piece) = D(TI)
_, _, irrTI = dehn("truncated icosahedron (control)", HTI, PVTI)
rp, _ = class_sum_ratpi([(th1, s1, 60), (th2, s2, 30), (ca, -sa, 30)])     # 60 theta1 + 30 theta2 - 30 alpha in Q pi (e^{-i alpha} = cos alpha - i sin alpha)
chk("CONTROL: D(TI) = a (x) (60 theta1 + 30 theta2) = 30 a (x) alpha != 0 = 20 x D(flat piece), as 20 congruent copies fill the TI", rp and verdict("TI", irrTI) == 1)

# ======================= controls =======================
print("\n=== controls ===")
HO, VO = PIECES["O"][0]; _, EO, irrO = dehn("O piece (half cube; the TO's octant)", HO, set(VO))
chk("CONTROL O piece: 7 faces, Dehn invariant 0 (it tiles: two make a cube; eight make the truncated octahedron)", verdict("O piece", irrO) == 0)
HIp, VIp = PIECES["I"][0]; _, EI, irrI = dehn("DICTO Icosahedron Heptahedron (I piece; cut from the Cleo-Icos tetrahedron; half the prolate golden rhombohedron)", HIp, set(VIp))
chk("CONTROL DICTO Icosahedron Heptahedron (I piece): Dehn invariant 0, as recorded in the study (half a parallelepiped; two make the prolate golden rhombohedron, which tiles)", verdict("I piece", irrI) == 0)
HC, VC = PIECES["C"][0]; _, _, irrC = dehn("C piece (control)", HC, set(VC), verbose=False)
chk("CONTROL C piece: Dehn invariant 0 (half a parallelepiped)", verdict("C piece", irrC) == 0)
HDp, VDp = PIECES["D"][0]; _, _, irrD = dehn("D piece (control)", HDp, set(VDp), verbose=False)
chk("CONTROL D piece: Dehn invariant 0 (half a parallelepiped)", verdict("D piece", irrD) == 0)

print(f"\nelapsed {time.time() - T1:.1f} s (after the geometry)")
print("FINAL", "ok" if not FAILS2 else "FAIL " + "; ".join(FAILS2))
