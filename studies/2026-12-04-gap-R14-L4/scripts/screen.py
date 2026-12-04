#!/usr/bin/env python3
"""Gap R14 / L4 (Concordance; home #35): the lambda test of the loose step O ⊂ rTI on the free-depth (off-axis) Aequi
families. SCREEN, double precision: it locates where t1(s) - 1 changes sign; every claim rests on certify.py.

The lambda test (study 2026-11-21-gaps-batch-c item 1; study 2026-11-25-stellation-cycle, scripts/gaps.py): for a die P
(unit normals u_i, depths d_i) in the Dharma frame (= the dice frame, five-fold axes along (0, phi, 1)),
  s1 = least scale with O inside s1.P  = max over corners o of O and faces i of u_i.o / d_i,
  t1 = how far s1.P reaches toward rTI = max over corners x of P and facets (n, h) of rTI of n.(s1 x) / h;
the die fits in the step iff t1 <= 1 and closes it (touches both O and rTI) iff t1 = 1.

Families (free depth: one face orbit moves along a mirror arc of the group, the depths are re-solved to stay fair,
every face of solid angle 4 pi / N; certify-extend Part 2(c)):
  Ih: an axis orbit set X (one or two of D12, I20, RT30) and a 60-face orbit on one of the three mirror arcs of the
      Moebius triangle D = (0, phi, 1), I = (1, phi^2, 0), RT = (0, 1, 0): 3 arcs x 6 axis sets = 18 families;
  Th: the pyritohedral arc (cos a, sin a, 0), a in (0, pi/2), with axis sets C6, O8 (= I8), C6 + O8: 3 families;
  Th through Goi (No.51, Aequus D.I.RT-56, Th 40 = D12 + I8 + I12 + RT24, t1 = 0.99707): D12 or I12 moved along the
      pyritohedral arc, the other three orbits kept: 2 families.
-> data/screen.json"""
import json, sys, itertools, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
from scipy.optimize import fsolve
phi = (1 + 5 ** .5) / 2
def un(v): v = np.asarray(v, float); return v / np.linalg.norm(v)
# ---- groups (dice frame)
def rot(axis, ang):
    a = un(axis); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K
def closure(gens):
    G = [np.eye(3)]; k = 0
    while k < len(G):
        for g in gens:
            h = g @ G[k]
            if not any(np.abs(h - x).max() < 1e-9 for x in G): G.append(h)
        k += 1
    return G
P3 = np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0.]])
TH = closure([P3, rot((0, 0, 1), np.pi), -np.eye(3)])
IH = closure([P3, rot((0, 0, 1), np.pi), -np.eye(3), rot((0, phi, 1), 2 * np.pi / 5)])
assert len(TH) == 24 and len(IH) == 120
def orbit(G, v):
    out = []
    for g in G:
        w = g @ un(v)
        if not any(np.abs(w - x).max() < 1e-9 for x in out): out.append(w)
    return np.array(out)
Dax, Iax, Rax = un((0, phi, 1)), un((1, phi ** 2, 0)), un((0, 1, 0))
AX = {"D12": Dax, "I20": Iax, "RT30": Rax}
# ---- the step
st = json.load(open("data/stations.json"))
O = np.array(st["O"]["float"]); rTI = np.array(st["rTI"]["float"])
H = ConvexHull(rTI); nR = H.equations[:, :3]; hR = -H.equations[:, 3]
# ---- a die
def die(U, D):
    hs = HalfspaceIntersection(np.hstack([U, -D[:, None]]), np.zeros(3))
    V = hs.intersections
    faces = []
    for i in range(len(U)):
        on = np.where(np.abs(V @ U[i] - D[i]) < 1e-9 * max(1, D[i]))[0]
        faces.append(on)
    return V, faces
def omegas(U, D):
    V, faces = die(U, D); om = []
    for i, f in enumerate(faces):
        if len(f) < 3: om.append(0.0); continue
        P = V[f]; c = P.mean(0); nrm = U[i]
        e1 = un(P[0] - c); e2 = np.cross(nrm, e1)
        P = P[np.argsort(np.arctan2((P - c) @ e2, (P - c) @ e1))]
        a = un(c); tot = 0.0
        for k in range(len(P)):
            b, cc = un(P[k]), un(P[(k + 1) % len(P)])
            tot += 2 * np.arctan2(abs(a @ np.cross(b, cc)), 1 + a @ b + b @ cc + cc @ a)
        om.append(tot)
    return np.array(om), V
def t1_of(U, D, V):
    s1 = (O @ U.T / D).max()
    return ((s1 * V) @ nR.T / hR).max(), s1
def solve_family(G, axis_orbits, moving_rep, fixed_dirs=()):
    """orbits: the axis orbits (fixed), extra fixed orbits, then the moving orbit. Unknowns: log depths of all orbits but
    the first (depth 1). Equations: every orbit but the first has faces of solid angle 4 pi / N (the first follows)."""
    orbs = [orbit(G, a) for a in axis_orbits] + [orbit(G, f) for f in fixed_dirs] + [orbit(G, moving_rep)]
    sizes = [len(o) for o in orbs]; U = np.vstack(orbs); N = len(U); T = 4 * np.pi / N
    return orbs, sizes, U, N, T
def run_family(name, G, axis_orbits, fixed_dirs, arc, svals, x0=None):
    rows = []; x = x0
    for s in svals:
        v = arc(s)
        orbs, sizes, U, N, T = solve_family(G, axis_orbits, v, fixed_dirs)
        # faces must stay distinct
        if (U @ U.T - 2 * np.eye(N)).max() > 1 - 1e-9:
            rows.append(dict(s=float(s), note="orbits meet")); x = None; continue
        m = len(orbs)
        def F(y):
            D = np.repeat(np.r_[0.0, y], sizes); D = np.exp(D)
            try: om, V = omegas(U, D)
            except Exception: return np.full(m - 1, 10.0)
            idx = np.cumsum([0] + sizes)
            return np.array([om[idx[k]:idx[k + 1]].mean() - T for k in range(1, m)])
        best = None
        starts = [x] if x is not None else []
        starts += [np.zeros(m - 1)] + [np.random.default_rng(k).uniform(-1, 1, m - 1) for k in range(6)]
        for st0 in starts:
            y, info, ier, msg = fsolve(F, st0, full_output=True, xtol=1e-13)
            if ier == 1 and np.abs(F(y)).max() < 1e-10 and np.abs(y).max() < 3:
                best = y; break
        if best is None:
            rows.append(dict(s=float(s), note="no fair depth found")); x = None; continue
        x = best
        D = np.exp(np.repeat(np.r_[0.0, x], sizes)); om, V = omegas(U, D)
        if np.abs(om - T).max() > 1e-8:
            rows.append(dict(s=float(s), note="not fair on every face")); x = None; continue
        t1, s1 = t1_of(U, D, V)
        rows.append(dict(s=float(s), N=int(N), sizes=sizes, logdepths=[float(q) for q in x], corners=len(V), t1=float(t1), s1=float(s1)))
    cross = []
    good = [r for r in rows if "t1" in r]
    for a, b in zip(good, good[1:]):
        if (a["t1"] - 1) * (b["t1"] - 1) < 0 and b["s"] - a["s"] < 0.05 and a["corners"] == b["corners"]:
            cross.append((a["s"], b["s"], a["t1"], b["t1"]))
    return dict(family=name, rows=rows, crossings=cross,
                t1_range=[min(r["t1"] for r in good), max(r["t1"] for r in good)] if good else None,
                fits=sum(1 for r in good if r["t1"] <= 1), samples=len(good))

FAMS = []
arcs = {"D-I": (Dax, Iax), "I-RT": (Iax, Rax), "D-RT": (Dax, Rax)}
axsets = [("D12",), ("I20",), ("RT30",), ("D12", "I20"), ("D12", "RT30"), ("I20", "RT30")]
for an, (a, b) in arcs.items():
    for ax in axsets:
        FAMS.append((f"Ih: {' + '.join(ax)} + 60 on the arc {an}", IH, [AX[k] for k in ax], [],
                     (lambda a, b: (lambda s: un((1 - s) * a + s * b)))(a, b)))
pyr = lambda s: np.array([np.cos(s * np.pi / 2), np.sin(s * np.pi / 2), 0.0])
for ax, nm in (([(1, 0, 0)], "C6"), ([(1, 1, 1)], "O8 (= I8)"), ([(1, 0, 0), (1, 1, 1)], "C6 + O8")):
    FAMS.append((f"Th: {nm} + 12 on the pyritohedral arc", TH, [un(a) for a in ax], [], pyr))
# Goi's orbits: D12 rep (phi, 1, 0) at angle atan(1/phi); I12 rep (1, phi^2, 0) at angle atan(phi^2); I8 (1,1,1); RT24 (1, phi, phi^2)
aD, aI = np.arctan(1 / phi) / (np.pi / 2), np.arctan(phi ** 2) / (np.pi / 2)
FAMS.append(("Th through Goi: D12 moved on the pyritohedral arc (I8 + I12 + RT24 kept)", TH, [un((1, 1, 1))], [un((1, phi ** 2, 0)), un((1, phi, phi ** 2))], pyr))
FAMS.append(("Th through Goi: I12 moved on the pyritohedral arc (I8 + D12 + RT24 kept)", TH, [un((1, 1, 1))], [un((phi, 1, 0)), un((1, phi, phi ** 2))], pyr))

if __name__ == "__main__":
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 200
    svals = np.linspace(0, 1, n + 1)[1:-1]
    import multiprocessing as mpc
    def job(k):
        name, G, axo, fixed, arc = FAMS[k]
        return run_family(name, G, axo, fixed, arc, svals)
    with mpc.get_context("fork").Pool(4) as pool:
        out = []
        for k, r in enumerate(pool.imap(job, range(len(FAMS)))):
            out.append(r)
            print(f"PROGRESS {(k + 1) / len(FAMS):.2f} {r['family']}: samples {r['samples']}, t1 in {r['t1_range']}, fits {r['fits']}, crossings {r['crossings']}", flush=True)
    # the Goi check: at the D12 angle the first Goi family is Goi itself (t1 = 0.99707 in the 25 Nov screen)
    # control: Goi itself on both Goi families (25 Nov screen: t1 = 0.99707)
    goi = [run_family(FAMS[-2][0], *FAMS[-2][1:], [aD])["rows"][0], run_family(FAMS[-1][0], *FAMS[-1][1:], [aI])["rows"][0]]
    print("control Goi:", [(r.get("t1"), r.get("corners"), r.get("N")) for r in goi], flush=True)
    json.dump(dict(families=out, goi_angles=[aD, aI], goi_control=goi), open("data/screen.json", "w"), indent=1)
    print("Goi at s =", aD, "(D12) and", aI, "(I12) on the pyritohedral arc")
    print("STEP screen done")
