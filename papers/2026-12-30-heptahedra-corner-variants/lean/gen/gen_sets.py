"""Generate the exact solid data of a Platonic solid for CornerVariants/SetData.lean, in Q(sqrt5).

Usage: python3 gen_sets.py <T|C|O|D|I> > CornerVariants/Solid<X>.lean
Faces are found exactly (planes through three corners with all corners on one side); outer normal of a face = the sum of
its corners; corners of each face in cyclic order (counterclockwise seen from outside); points = corners, face centres,
the midpoint of one edge at corner 0. Apexes: corner = point 0, face centre = centre of face 0, edge midpoint = last point.
Every fact is asserted here in exact arithmetic and checked again in Lean.
Q5 arithmetic as in ../../../2026-12-30-heptahedra-ladder/lean/gen/gen_flat.py. With Claude (Anthropic).
"""
import sys, itertools
from fractions import Fraction as Fr

RAD = 5


class Q5:
    __slots__ = ("a", "b")

    def __init__(self, a, b=0):
        self.a = Fr(a); self.b = Fr(b)

    def __add__(s, o): o = q(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = q(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return q(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = q(o); return Q5(s.a * o.a + RAD * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def conj(s): return Q5(s.a, -s.b)
    def norm(s): return s.a * s.a - RAD * s.b * s.b
    def __truediv__(s, o):
        o = q(o); n = o.norm(); assert n != 0
        r = s * o.conj(); return Q5(r.a / n, r.b / n)
    def iszero(s): return s.a == 0 and s.b == 0
    def __eq__(s, o): o = q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if a > 0 and b > 0: return 1
        if a < 0 and b < 0: return -1
        if a > 0: return 1 if a * a > RAD * b * b else -1
        return -1 if a * a > RAD * b * b else 1
    def f(s): return float(s.a) + float(s.b) * RAD ** 0.5


def q(x): return x if isinstance(x, Q5) else Q5(x)


def frac(r):
    r = Fr(r)
    if r.denominator == 1:
        return str(r.numerator) if r.numerator >= 0 else f"({r.numerator})"
    return f"({r.numerator} / {r.denominator})"


def lean(x):
    x = q(x)
    if x.b == 0: return frac(x.a)
    bs = "√5" if x.b == 1 else f"{frac(x.b)} * √5"
    if x.a == 0: return f"({bs})"
    return f"({frac(x.a)} + {bs})"


def vlean(v): return "![" + ", ".join(lean(c) for c in v) + "]"


def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def sub(u, v): return [u[i] - v[i] for i in range(3)]
def add(u, v): return [u[i] + v[i] for i in range(3)]
def smul(c, u): return [c * x for x in u]
def cross(u, v): return [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
def det(u, v, w): return dot(u, cross(v, w))


phi = Q5(Fr(1, 2), Fr(1, 2))
iphi = phi - 1


def corners(name):
    o, m = Q5(1), Q5(-1)
    if name == "T":
        return [[o, o, o], [o, m, m], [m, o, m], [m, m, o]]
    if name == "C":
        return [[a, b, c] for a in (o, m) for b in (o, m) for c in (o, m)]
    if name == "O":
        z = Q5(0)
        return [[o, z, z], [m, z, z], [z, o, z], [z, m, z], [z, z, o], [z, z, m]]
    if name == "D":
        z = Q5(0)
        P = [[a, b, c] for a in (o, m) for b in (o, m) for c in (o, m)]
        for s1 in (1, -1):
            for s2 in (1, -1):
                P.append([z, s1 * phi, s2 * iphi])
                P.append([s1 * iphi, z, s2 * phi])
                P.append([s1 * phi, s2 * iphi, z])
        return P
    if name == "I":
        z = Q5(0)
        P = []
        for s1 in (1, -1):
            for s2 in (1, -1):
                P.append([z, Q5(s1), s2 * phi])
                P.append([Q5(s1), s2 * phi, z])
                P.append([s2 * phi, z, Q5(s1)])
        return P
    raise SystemExit("unknown solid")


def build(name):
    V = corners(name)
    nV = len(V)
    faces = {}
    for i, j, k in itertools.combinations(range(nV), 3):
        n = cross(sub(V[j], V[i]), sub(V[k], V[i]))
        if all(c.iszero() for c in n): continue
        s = [dot(n, sub(V[p], V[i])).sign() for p in range(nV)]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            faces[frozenset(p for p in range(nV) if s[p] == 0)] = None
    F = sorted((sorted(f) for f in faces), key=lambda t: t)
    K = len(F[0])
    assert all(len(f) == K for f in F)
    N, H, fv = [], [], []
    for f in F:
        n = [sum((V[p][t] for p in f), Q5(0)) for t in range(3)]
        h = dot(n, V[f[0]])
        assert h.sign() > 0 and all(dot(n, V[p]) == h for p in f)
        assert all((h - dot(n, V[p])).sign() >= 0 for p in range(nV))
        # cyclic order: neighbours at least distance
        d2 = lambda a, b: dot(sub(V[a], V[b]), sub(V[a], V[b]))
        md = min(d2(a, b).f() for a, b in itertools.combinations(f, 2))
        adj = {a: [b for b in f if b != a and abs(d2(a, b).f() - md) < 1e-9] for a in f}
        assert all(len(adj[a]) == 2 for a in f)
        cyc = [f[0]]
        nxt = adj[f[0]][0]
        while nxt != f[0]:
            prev = cyc[-1]; cyc.append(nxt)
            nxt = [b for b in adj[nxt] if b != prev][0]
        assert len(cyc) == K
        if dot(cross(sub(V[cyc[1]], V[cyc[0]]), sub(V[cyc[2]], V[cyc[1]])), n).sign() < 0:
            cyc = [cyc[0]] + cyc[1:][::-1]
        N.append(n); H.append(h); fv.append(cyc)
    nF = len(F)
    eg = []
    for f in range(nF):
        row = []
        for j in range(K):
            a, b = fv[f][j], fv[f][(j + 1) % K]
            gs = [g for g in range(nF) if g != f and a in fv[g] and b in fv[g]]
            assert len(gs) == 1
            row.append(gs[0])
        eg.append(row)
    cen = [smul(Fr(1, K), [sum((V[p][t] for p in fv[f]), Q5(0)) for t in range(3)]) for f in range(nF)]
    # the edge at corner 0: corner 0 and the next corner of the first face containing it
    f0 = [f for f in range(nF) if 0 in fv[f]][0]
    j0 = fv[f0].index(0)
    u = fv[f0][(j0 + 1) % K]
    mid = smul(Fr(1, 2), add(V[0], V[u]))
    Pt = V + cen + [mid]
    nP = len(Pt)
    Z = [[(H[f] - dot(N[f], Pt[p])).iszero() for p in range(nP)] for f in range(nF)]
    for f in range(nF):
        for p in range(nP):
            assert (H[f] - dot(N[f], Pt[p])).sign() >= 0
    # sums
    tot = [sum((N[f][t] for f in range(nF)), Q5(0)) for t in range(3)]
    assert all(c.iszero() for c in tot)
    betas = set()
    for f in range(nF):
        s = [sum((N[eg[f][j]][t] for j in range(K)), Q5(0)) for t in range(3)]
        t0 = [t for t in range(3) if not N[f][t].iszero()][0]
        b = s[t0] / N[f][t0]
        assert all(s[t] == b * N[f][t] for t in range(3))
        betas.add(b)
    assert len(betas) == 1
    beta = betas.pop()
    dets = [[det(N[f], N[eg[f][j]], N[eg[f][(j - 1) % K]]) for j in range(K)] for f in range(nF)]
    assert all(not d.iszero() for r in dets for d in r)
    return dict(V=V, nV=nV, F=nF, K=K, N=N, H=H, fv=fv, eg=eg, Pt=Pt, nP=nP, Z=Z, beta=beta, dets=dets, u=u,
                cen=cen)


NAMES = {"T": "tetrahedron", "C": "cube", "O": "octahedron", "D": "dodecahedron", "I": "icosahedron"}


def emit(name, S):
    F, K, nP, nV = S["F"], S["K"], S["nP"], S["nV"]
    out = []
    w = out.append
    w("import CornerVariants.SetData\n")
    w(f"/-!\n# The {NAMES[name]}: exact data and its three sets (generated by `gen/gen_sets.py {name}`)\n")
    w(f"{F} faces with {K} corners each, {nV} corners; points: the corners `0..{nV - 1}`, the face centres "
      f"`{nV}..{nV + F - 1}`, the midpoint `{nP - 1}` of the edge from corner 0 to corner {S['u']}. Outer normal of a face: "
      f"the sum of its corners. Apexes: corner `Pt 0`, edge midpoint `Pt {nP - 1}`, face centre `Pt {nV}` (centre of "
      f"face 0). Every geometric fact is checked here from the coordinates (`s5sign`: exact in ℚ(√5)), every "
      f"combinatorial fact by `decide`.\n\nWith Claude (Anthropic).\n-/\n")
    w(f"namespace CornerVariants.Solid{name}\n\nopen CornerVariants\n")
    w(f"noncomputable def N : Fin {F} → R3 :=\n  ![" + ",\n    ".join(vlean(n) for n in S["N"]) + "]\n")
    w(f"noncomputable def H : Fin {F} → ℝ :=\n  ![" + ", ".join(lean(h) for h in S["H"]) + "]\n")
    w(f"noncomputable def Pt : Fin {nP} → R3 :=\n  ![" + ",\n    ".join(vlean(p) for p in S["Pt"]) + "]\n")
    w(f"def Z : Fin {F} → Fin {nP} → Bool :=\n  ![" + ",\n    ".join(
        "![" + ", ".join("true" if z else "false" for z in row) + "]" for row in S["Z"]) + "]\n")
    w(f"def fv : Fin {F} → Fin {K} → Fin {nP} :=\n  ![" + ", ".join(
        "![" + ", ".join(str(x) for x in row) + "]" for row in S["fv"]) + "]\n")
    w(f"def eg : Fin {F} → Fin {K} → Fin {F} :=\n  ![" + ", ".join(
        "![" + ", ".join(str(x) for x in row) + "]" for row in S["eg"]) + "]\n")
    w(f"def cf : Fin {F} → Fin {nP} := ![" + ", ".join(str(nV + f) for f in range(F)) + "]\n")
    w(f"noncomputable def β : Fin {F} → ℝ := fun _ => {lean(S['beta'])}\n")
    for f in range(F):
        w(f"lemma Z_{f} (p : Fin {nP}) :")
        w(f"    (Z {f} p = true → dotL (N {f}) (Pt p) = H {f}) ∧ (Z {f} p = false → dotL (N {f}) (Pt p) < H {f}) := by")
        w(f"  fin_cases p <;> simp [Z, N, Pt, H, dotL_apply] <;> s5sign\n")
    w(f"theorem hZ : ZOK N H Pt Z := by\n  intro f p\n  fin_cases f")
    for f in range(F):
        w(f"  · exact Z_{f} p")
    w("")
    w(f"theorem sumN : ∑ f, N f = 0 := by\n  funext i; fin_cases i <;> simp [Fin.sum_univ_succ, N] <;> s5sign\n")
    for f in range(F):
        w(f"lemma sumEg_{f} : ∑ j, N (eg {f} j) = β {f} • N {f} := by")
        w(f"  funext i; fin_cases i <;> simp [Fin.sum_univ_succ, N, eg, β] <;> s5sign\n")
    w(f"theorem sumEg (f : Fin {F}) : ∑ j, N (eg f j) = β f • N f := by")
    w(f"  fin_cases f")
    w("  exacts [" + ", ".join(f"sumEg_{f}" for f in range(F)) + "]\n")
    for f in range(F):
        for j in range(K):
            d = S["dets"][f][j]
            lem = "ne_of_gt" if d.sign() > 0 else "ne_of_lt"
            w(f"lemma ind_{f}_{j} : det3 (N {f}) (N (eg {f} {j})) (N (eg {f} ({j} - 1))) ≠ 0 := by")
            w(f"  apply {lem} <;> simp [det3, N, eg] <;> s5sign\n")
    w(f"theorem ind (f : Fin {F}) (j : Fin {K}) : det3 (N f) (N (eg f j)) (N (eg f (j - 1))) ≠ 0 := by")
    w(f"  fin_cases f <;> fin_cases j")
    w("  exacts [" + ", ".join(f"ind_{f}_{j}" for f in range(F) for j in range(K)) + "]\n")
    for f in range(F):
        w(f"lemma cen_{f} : Pt (cf {f}) = (1 / {K} : ℝ) • ∑ j, Pt (fv {f} j) := by")
        w(f"  funext i; fin_cases i <;> simp [Fin.sum_univ_succ, Pt, cf, fv] <;> s5sign\n")
    w(f"theorem cen (f : Fin {F}) : Pt (cf f) = (1 / {K} : ℝ) • ∑ j, Pt (fv f j) := by")
    w(f"  fin_cases f")
    w("  exacts [" + ", ".join(f"cen_{f}" for f in range(F)) + "]\n")
    w(f"/-- The edge midpoint apex. -/\ntheorem mid : Pt {nP - 1} = (1 / 2 : ℝ) • (Pt 0 + Pt {S['u']}) := by")
    w(f"  funext i; fin_cases i <;> simp [Pt] <;> s5sign\n")
    w(f"theorem geo : Geo N H Pt Z fv eg cf β :=\n  ⟨hZ, sumN, sumEg, ind, fun f => by simpa using cen f⟩\n")
    w(f"theorem comb : Comb Z fv eg cf := ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide,"
      f" by decide⟩\n")
    if K == 3:
        w(f"theorem tcomb : TriComb Z fv := by unfold TriComb; decide\n")
    # sets
    apexes = [("corner", 0), ("edge", nP - 1), ("face", nV)]
    for nm, a in apexes:
        far = [f for f in range(F) if not S["Z"][f][a]]
        Ncones = len(far) * (1 if K == 3 else K)
        if K == 3:
            w(f"/-- **The {nm} set of the {NAMES[name]}**: Corollary 2 and Theorem 1 for its {Ncones} cones. -/")
            w(f"theorem {nm}_set : Cor2 (solid N H) (Pt {a}) (triX Z Pt fv {a}) :=")
            w(f"  tri_set geo comb tcomb {a} ⟨{far[0]}, by decide⟩\n")
            w(f"theorem {nm}_card : Fintype.card (TriCone Z {a}) = {Ncones} := by decide\n")
        else:
            w(f"/-- **The {nm} set of the {NAMES[name]}**: Corollary 2 and Theorem 1 for its {Ncones} cones. -/")
            w(f"theorem {nm}_set : Cor2 (solid N H) (Pt {a}) (fanX Z Pt fv cf {a}) :=")
            w(f"  fan_set geo comb {a} ⟨({far[0]}, 0), by decide⟩\n")
            w(f"theorem {nm}_card : Fintype.card (FanCone {K} Z {a}) = {Ncones} := by decide\n")
    w(f"end CornerVariants.Solid{name}")
    return "\n".join(out)


if __name__ == "__main__":
    name = sys.argv[1]
    S = build(name)
    print(emit(name, S))
    sys.stderr.write(f"{name}: F={S['F']} K={S['K']} nV={S['nV']} nP={S['nP']} beta={lean(S['beta'])}\n")
