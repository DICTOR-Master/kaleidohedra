"""Prior art for caps row 50 (solid U): compare U with every rebuilt Goldberg solid in
goldberg-builds.json, exactly (sympy). Invariants under isometry + scaling: face-size multiset,
vertex-degree multiset, and the pairwise squared-distance multiset divided by its least value.
Purpose: decide exactly whether any rebuilt Goldberg solid is congruent or similar to U."""
import json, sys, itertools
from sympy import Symbol, Rational, sympify, simplify, nsimplify, Matrix, sqrt, S
from collections import Counter

def U_corners():
    pts = set()
    for p in set(itertools.permutations((4, 2, 2))):
        for sg in itertools.product((1, -1), repeat=3):
            if sg.count(-1) % 2 == 0:
                pts.add(tuple(a * b for a, b in zip(p, sg)))
    return [tuple(S(c) for c in q) for q in sorted(pts)]

def z(x):
    return simplify(x) == 0

def hull_faces(P):
    n = len(P); planes = []
    for i, j, k in itertools.combinations(range(n), 3):
        a, b, c = Matrix(P[i]), Matrix(P[j]), Matrix(P[k])
        nv = (b - a).cross(c - a)
        if all(z(t) for t in nv):
            continue
        d = nv.dot(a)
        vals = [simplify(nv.dot(Matrix(q)) - d) for q in P]
        pos = any(v.is_positive for v in vals); neg = any(v.is_negative for v in vals)
        for v in vals:
            if v != 0 and v.is_positive is None:
                raise ValueError("sign undecided: %s" % v)
        if pos and neg:
            continue
        on = frozenset(m for m, v in enumerate(vals) if v == 0)
        if on not in planes:
            planes.append(on)
    return planes

def is_extreme_in_face(P, face):
    # drop points lying strictly between two others on a line (non-corners of the face polygon)
    keep = set(face)
    for m in face:
        for a, b in itertools.combinations([x for x in face if x != m], 2):
            A, B, M = Matrix(P[a]), Matrix(P[b]), Matrix(P[m])
            if all(z(t) for t in (B - A).cross(M - A)):
                t = simplify((M - A).dot(B - A) / (B - A).dot(B - A))
                if t.is_positive and (1 - t).is_positive:
                    keep.discard(m)
    return keep

def invariants(P):
    F = hull_faces(P)
    faces = [is_extreme_in_face(P, f) for f in F]
    verts = set().union(*faces)
    fs = Counter(len(f) for f in faces)
    deg = Counter(sum(1 for f in faces if v in f) for v in verts)
    V = [P[v] for v in sorted(verts)]
    d2 = sorted((simplify(sum((x - y) ** 2 for x, y in zip(p, q))) for p, q in itertools.combinations(V, 2)), key=lambda e: float(e))
    m = d2[0]
    ratios = [simplify(e / m) for e in d2]
    return len(faces), len(verts), fs, deg, ratios

def code(fs):
    # Goldberg's face code: counts of hexagons, pentagons, quadrilaterals, triangles (larger first)
    mx = max(fs)
    return "".join(str(fs.get(k, 0)) for k in range(mx, 2, -1))

def main(path):
    data = json.load(open(path))["symbols"]
    U = U_corners()
    nf, nv, fs, deg, rU = invariants(U)
    assert (nf, nv) == (8, 12) and fs == Counter({3: 4, 6: 4}) and deg == Counter({3: 12}), (nf, nv, fs, deg)
    print("U: F=%d V=%d faces %s degrees %s code %s" % (nf, nv, dict(fs), dict(deg), code(fs)))
    hits = []; skipped = []
    for sym, ent in data.items():
        mode = ent.get("mode"); ex = ent.get("exact") or {}
        members = []
        if mode == "example" and "example" in ex:
            members.append(("example", [[sympify(c) for c in q] for q in ex["example"]["corners"]]))
        elif mode == "sliders" and "corners" in ex:
            loc = {s: Symbol(s) for s in ex["syms"]}; syms = [loc[s] for s in ex["syms"]]
            for tag, pick in (("mid", lambda lo, hi: (lo + hi) / 2), ("lo+", lambda lo, hi: lo + (hi - lo) / 5)):
                sub = {s: pick(sympify(b[0], locals=loc), sympify(b[1], locals=loc)) for s, b in zip(syms, ex["box"])}
                members.append((tag, [[sympify(c, locals=loc).subs(sub) for c in q] for q in ex["corners"]]))
        else:
            skipped.append(sym); continue
        for tag, P in members:
            P = [tuple(p) for p in P]
            P = list(dict.fromkeys(P))
            try:
                inv = invariants(P)
            except Exception as e:
                print("%-14s %-7s ERROR %s" % (sym, tag, e)); continue
            nf2, nv2, fs2, deg2, r2 = inv
            same_type = (fs2 == fs and deg2 == deg)
            similar = same_type and len(r2) == len(rU) and all(z(a - b) for a, b in zip(r2, rU))
            print("%-14s %-7s F=%d V=%d code %s-%s type=U? %s similar? %s" % (
                sym, tag, nf2, nv2, code(fs2), "".join("%d^%d" % (k, deg2[k]) for k in sorted(deg2)), same_type, similar))
            if same_type:
                hits.append((sym, tag, similar))
    print("not rebuilt (mode none or no corners), compared by printed row only:", " ".join(skipped))
    print("same face-vertex type as U:", hits)
    print("FINAL ok" if not any(h[2] for h in hits) else "FINAL: SIMILAR SOLID FOUND")

main(sys.argv[1])
