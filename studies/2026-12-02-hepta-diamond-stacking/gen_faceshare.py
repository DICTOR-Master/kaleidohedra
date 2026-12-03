"""Proposition 3 of #127 (face shares in a layer plane), generator of lean/DictoStacking/FaceShare.lean (exact, Fractions).
In the reference windows (h: plane s = 0; c: plane s = -24, coordinates x6) every face lying in the plane is restricted to the
plane in coordinates (y, z) (x = c + y + z): a list of half-planes a y + b z <= d. The generator finds the vertex cycles of the
8 faces and of the 12 intersections of a face with a face across the plane (partners = the contact rules RB, RC of ContactRef),
their shoelace areas, and Farkas certificates for the set claims (h: triangle = triangle; c: triangle inside pentagon).
Lean re-checks every certificate by decide; nothing here is trusted. With Claude (Anthropic)."""
from fractions import Fraction as Fr
from math import atan2, lcm
SH = [((1,1,1),9),((1,-1,-1),9),((-1,1,-1),9),((-1,-1,1),9),((-1,1,1),15),((1,-1,1),15),((1,1,-1),15)]
SHI = [((-1,-1,-1),9),((-1,1,1),9),((1,-1,1),9),((1,1,-1),9),((1,-1,-1),15),((-1,1,-1),15),((-1,-1,1),15)]
STH = [((1,-1,5),27),((3,-3,-3),27),((1,5,-1),27),((-5,-1,-1),27),((-3,3,3),45),((-1,-5,1),45),((5,1,1),45)]
STHI = [((-1,1,-5),27),((-3,3,3),27),((-1,-5,1),27),((5,1,1),27),((3,-3,-3),45),((1,5,-1),45),((-5,-1,-1),45)]
sv = lambda e: e[0]-e[1]-e[2]
def shape(e):
    s = sv(e)
    return (SH if s % 24 == 15 else SHI) if s < 0 else (STH if s % 24 == 15 else STHI)
def faceH(c, e):
    return [(n[0]+n[1], n[0]+n[2], b - n[0]*c + n[0]*e[0] + n[1]*e[1] + n[2]*e[2]) for n, b in shape(e)]
add = lambda a, b: tuple(x+y for x, y in zip(a, b))
def inH(H, v): return all(a*v[0] + b*v[1] <= d for a, b, d in H)
def verts(H):
    pts = set()
    L = [h for h in H if (h[0], h[1]) != (0, 0)]
    for i in range(len(L)):
        for j in range(i+1, len(L)):
            a1, b1, d1 = L[i]; a2, b2, d2 = L[j]; det = a1*b2 - a2*b1
            if det == 0: continue
            v = (Fr(d1*b2 - d2*b1, det), Fr(a1*d2 - a2*d1, det))
            if inH(H, v): pts.add(v)
    pts = list(pts)
    if len(pts) < 3: return pts
    cx = sum(p[0] for p in pts)/len(pts); cy = sum(p[1] for p in pts)/len(pts)
    return sorted(pts, key=lambda p: atan2(float(p[1]-cy), float(p[0]-cx)))
def cyc(V): n = len(V); return [(V[i], V[(i+1) % n], V[(i+2) % n]) for i in range(n)]
cross = lambda a, b, c: (b[0]-a[0])*(c[1]-b[1]) - (b[1]-a[1])*(c[0]-b[0])
on = lambda h, v: h[0]*v[0] + h[1]*v[1] == h[2]
def vcert(H, V):
    return len(V) >= 3 and all(inH(H, v) for v in V) and all(cross(*t) > 0 and any(on(h, t[0]) and on(h, t[1]) and (h[0], h[1]) != (0, 0) for h in H) for t in cyc(V))
shoe = lambda V: sum(t[0][0]*t[1][1] - t[1][0]*t[0][1] for t in cyc(V)) / 2
def farkas(H1, h):
    a, b, d = h
    if (a, b) == (0, 0):
        assert d >= 0; return [0]*len(H1), 1
    V = verts(H1); v = max(V, key=lambda p: a*p[0] + b*p[1]); assert a*v[0] + b*v[1] <= d
    act = [i for i, g in enumerate(H1) if (g[0], g[1]) != (0, 0) and on(g, v)]
    for i in act:
        for j in act:
            a1, b1, _ = H1[i]; a2, b2, _ = H1[j]; det = a1*b2 - a2*b1
            if det == 0: continue
            l1 = Fr(a*b2 - a2*b, det); l2 = Fr(a1*b - a*b1, det)
            if l1 >= 0 and l2 >= 0:
                k = lcm(l1.denominator, l2.denominator); lam = [0]*len(H1); lam[i] += int(l1*k); lam[j] += int(l2*k)
                return lam, k
    raise Exception('no certificate')
# classes: (name, plane c, base core, partners); partners from ContactRef: RB from below (touch_*_lo_*), RC from above (touch_*_up_*)
CL = [('hH', 0, (9,9,9), [(-6,-6,-18),(6,-6,-6)]), ('hHI', 0, (15,15,15), [(10,-10,-10)]),
      ('hTH', 0, (1,-7,-7), [(-10,10,10)]), ('hTHI', 0, (3,-9,3), [(-6,6,6),(6,6,18)]),
      ('cH', -24, (9,21,21), [(0,-12,-12),(6,-6,-6)]), ('cHI', -24, (15,27,27), [(0,-12,-12)]),
      ('cUH', -24, (9,9,9), [(0,12,12)]), ('cUHI', -24, (15,15,15), [(-6,6,6),(0,12,12)])]
q = lambda x: f"({x.numerator} : ℚ)" if x.denominator == 1 else f"(({x.numerator} : ℚ) / {x.denominator})"
vl = lambda V: "[" + ", ".join(f"({q(v[0])}, {q(v[1])})" for v in V) + "]"
z3 = lambda e: f"({e[0]}, {e[1]}, {e[2]})"
out = []; ok = True; facts = []
for name, c, e, parts in CL:
    H = faceH(c, e); V = verts(H); ok &= vcert(H, V); A = shoe(V)
    out.append(f"/-- The face of the class `{name}` in its plane: {len(V)} vertices. -/\ndef V_{name} : List Q2 := {vl(V)}\n")
    shares = []
    for k, v in enumerate(parts):
        H2 = H + faceH(c, add(e, v)); X = verts(H2); ok &= vcert(H2, X); s = shoe(X) / A; shares.append(s)
        n2 = len(verts(faceH(c, add(e, v))))
        out.append(f"def X_{name}_{k} : List Q2 := {vl(X)}\n")
        facts.append((name, c, e, k, v, len(V), n2, s))
    ok &= sum(shares) == 1
    print(f"{name}: face with {len(V)} vertices, area x2 {2*A}; partners {parts}: shares {[str(s) for s in shares]}, sum {sum(shares)}")
# set claims: h triangles whole (both ways, both sides); c triangle inside pentagon (both sides)
SETS = [('h_tri_lo', 0, (15,15,15), (10,-10,-10), True), ('h_tri_up', 0, (1,-7,-7), (-10,10,10), True),
        ('c_tri_lo', -24, (15,27,27), (0,-12,-12), False), ('c_tri_up', -24, (9,9,9), (0,12,12), False)]
certs = []
for name, c, e, v, both in SETS:
    A = faceH(c, e); B = faceH(c, add(e, v))
    cAB = [farkas(A, h) for h in B]; certs.append((name, c, e, v, 'sub', cAB))
    if both: certs.append((name, c, e, v, 'sup', [farkas(B, h) for h in A]))
cl = lambda cs: "[" + ", ".join(f"({l}, {k})" for l, k in cs) + "]"
lean = open('gen_faceshare_head.lean').read()
lean += "\n".join(out) + "\n"
for name, c, e, k, v, n1, n2, s in facts:
    lean += (f"theorem share_{name}_{k} : vcert (faceH ({c}) {z3(e)} ++ faceH ({c}) ({z3(e)} + {z3(v)})) X_{name}_{k} = true ∧\n"
             f"    shoe X_{name}_{k} / shoe V_{name} = {q(s)} := by\n  decide +kernel\n\n")
for name, c, e, *_ in CL:
    n = len(verts(faceH(c, e)))
    lean += f"theorem face_{name} : vcert (faceH ({c}) {z3(e)}) V_{name} = true ∧ V_{name}.length = {n} := by\n  decide +kernel\n\n"
for name, c, e, v, d, cs in certs:
    A, B = (f"faceH ({c}) {z3(e)}", f"faceH ({c}) ({z3(e)} + {z3(v)})")
    H1, H2 = (A, B) if d == 'sub' else (B, A)
    lean += f"theorem cert_{name}_{d} : subCheck ({H1}) ({H2}) {cl(cs)} = true := by\n  decide +kernel\n\n"
lean += open('gen_faceshare_tail.lean').read()
open(__import__('sys').argv[1] if len(__import__('sys').argv) > 1 else 'lean/DictoStacking/FaceShare.lean', 'w').write(lean)
print('vertex certificates and sums', ok)
print('FINAL ok' if ok else 'FINAL FAIL')
