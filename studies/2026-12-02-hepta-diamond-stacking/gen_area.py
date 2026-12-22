#!/usr/bin/env python3
"""Generate FaceArea.lean: the areas of the faces of Proposition 3 of paper #127 and of their parts (exact, Fractions).

For each pentagon face in a reference layer plane (coordinates x6, plane s = c, point (c + y + z, y, z)), its intersections
with the two faces across the plane, and each triangle face: the half-planes H (faceH, as in gen_faceshare.py), the vertex
cycle, the fan triangulation from the first vertex, a separating line for every pair of triangles, and a decision tree giving
for each point of the polygon its triangle and barycentric weights. Lean re-checks everything (decide, linarith).
Usage: gen_area.py out.lean.  With Claude (Anthropic)."""
import sys
from fractions import Fraction as Fr
from math import atan2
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
    cx = sum(p[0] for p in pts)/len(pts); cy = sum(p[1] for p in pts)/len(pts)
    return sorted(pts, key=lambda p: atan2(float(p[1]-cy), float(p[0]-cx)))
cr = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])
def area(V): return sum(cr(V[0], V[i], V[i+1]) for i in range(1, len(V)-1)) / 2

def R(x):   # a rational as a real literal
    x = Fr(x)
    return f"({x.numerator} : ℝ)" if x.denominator == 1 else f"({x.numerator} / {x.denominator} : ℝ)"
def Q(x):
    x = Fr(x)
    return f"({x.numerator} : ℚ)" if x.denominator == 1 else f"(({x.numerator} : ℚ) / {x.denominator})"
def lin(f):  # f(y, z) affine, as (cy, cz, c0)
    return f"({R(f[0])} * y + {R(f[1])} * z + {R(f[2])})"
def affine(fn):
    c0 = fn((0, 0)); return (fn((1, 0)) - c0, fn((0, 1)) - c0, c0)

def poly_block(name, Hexpr, H, V):
    n = len(V); T = [(V[0], V[i], V[i+1]) for i in range(1, n-1)]; k = len(T)
    assert all(cr(*t) > 0 for t in T)
    S = [[((Fr(0), Fr(0)), Fr(0))]*k for _ in range(k)]
    for i in range(k):
        for j in range(k):
            if i == j: continue
            lo, hi = min(i, j), max(i, j)
            A = V[0]; Dv = (V[lo+2][0]-A[0], V[lo+2][1]-A[1])
            nv = (-Dv[1], Dv[0]); e = nv[0]*A[0] + nv[1]*A[1]
            if i > j: nv = (-nv[0], -nv[1]); e = -e
            dq = lambda p: nv[0]*p[0] + nv[1]*p[1]
            assert all(dq(p) <= e for p in T[i]) and all(dq(p) >= e for p in T[j]), (name, i, j)
            S[i][j] = (nv, e)
    tq = lambda t: "(" + ", ".join(f"({Q(p[0])}, {Q(p[1])})" for p in t) + ")"
    out = [f"def H_{name} : List HP := [" + ", ".join(f"({a}, {b}, {d})" for a, b, d in H) + "]",
           f"def T_{name} : Fin {k} → Q2 × Q2 × Q2 := ![" + ", ".join(tq(t) for t in T) + "]",
           f"def S_{name} : Fin {k} → Fin {k} → Q2 × ℚ := ![" + ", ".join(
               "![" + ", ".join(f"(({Q(s[0][0])}, {Q(s[0][1])}), {Q(s[1])})" for s in row) + "]" for row in S) + "]",
           f"theorem H_{name}_eq : {Hexpr} = H_{name} := by decide +kernel",
           f"theorem chk_{name} : (∀ i, inH H_{name} (T_{name} i).1 = true ∧ inH H_{name} (T_{name} i).2.1 = true ∧\n"
           f"    inH H_{name} (T_{name} i).2.2 = true) ∧ ∀ i j, i ≠ j → sepOK (S_{name} i j) (T_{name} i) (T_{name} j) := by\n"
           f"  decide +kernel",
           ]
    cov = [f"theorem cover_{name} : Poly H_{name} ⊆ ⋃ i, triQ (T_{name} i) := by",
           "  rintro ⟨y, z⟩ hq",
           f"  have hq' : ∀ h ∈ H_{name}, (h.1 : ℝ) * y + (h.2.1 : ℝ) * z ≤ h.2.2 := hq"]
    for idx, (a, b, d) in enumerate(H):
        if (a, b) == (0, 0): continue
        cov.append(f"  have h{idx} := hq' ({a}, {b}, {d}) (by simp [H_{name}])")
        cov.append(f"  norm_num at h{idx}")
    def leaf(i, ind):
        A, B, C = T[i]; D = cr(A, B, C)
        wb = affine(lambda q: Fr((q[0]-A[0])*(C[1]-A[1]) - (q[1]-A[1])*(C[0]-A[0])) / D)
        wc = affine(lambda q: Fr((B[0]-A[0])*(q[1]-A[1]) - (B[1]-A[1])*(q[0]-A[0])) / D)
        wa = (-wb[0]-wc[0], -wb[1]-wc[1], 1-wb[2]-wc[2])
        # check exactness on the corners
        for q, w in ((A, (1, 0, 0)), (B, (0, 1, 0)), (C, (0, 0, 1))):
            ev = lambda f: f[0]*q[0] + f[1]*q[1] + f[2]
            assert (ev(wa), ev(wb), ev(wc)) == w
        return (f"{ind}exact mem_iUnion.2 ⟨{i}, triQ_of _ {lin(wa)} {lin(wb)} {lin(wc)} (by linarith) (by linarith) (by linarith)"
                f" (by ring) (Prod.ext (by simp [T_{name}, toR2]; ring) (by simp [T_{name}, toR2]; ring))⟩")
    def tree(i, ind):
        if i == k - 1: return [leaf(i, ind)]
        A = V[0]; Dv = (V[i+2][0]-A[0], V[i+2][1]-A[1])
        f = affine(lambda q: Dv[0]*(q[1]-A[1]) - Dv[1]*(q[0]-A[0]))
        return ([f"{ind}rcases le_or_gt {lin(f)} 0 with g{i} | g{i}", f"{ind}· " + leaf(i, "").lstrip()]
                + [f"{ind}· " + l.lstrip() if j == 0 else "  " + l for j, l in enumerate(tree(i+1, ind))])
    cov += tree(0, "  ")
    A = area(V)
    ar = [f"theorem area_{name} : volume (Poly H_{name}) = ENNReal.ofReal {R(A)} := by",
          f"  rw [volume_poly_fan H_{name} T_{name} S_{name} cover_{name} chk_{name}, ← ENNReal.ofReal_sum_of_nonneg (fun i _ => by positivity)]",
          "  congr 1",
          f"  have h : ∑ i, |crQ (T_{name} i)| / 2 = {Q(A)} := by decide +kernel",
          "  have := congrArg (fun x : ℚ => (x : ℝ)) h",
          "  push_cast at this",
          "  exact this"]
    return "\n".join(out) + "\n\n" + "\n".join(cov) + "\n\n" + "\n".join(ar) + "\n", A

CL = [('hH', 0, (9,9,9), [(-6,-6,-18),(6,-6,-6)], 'hHI', (15,15,15)),
      ('hTHI', 0, (3,-9,3), [(-6,6,6),(6,6,18)], 'hTH', (1,-7,-7)),
      ('cH', -24, (9,21,21), [(0,-12,-12),(6,-6,-6)], 'cHI', (15,27,27)),
      ('cUHI', -24, (15,15,15), [(-6,6,6),(0,12,12)], 'cUH', (9,9,9))]
z3 = lambda e: f"({e[0]}, {e[1]}, {e[2]})"
body = []; shares = []; ok = True
for name, c, e, parts, tname, te in CL:
    H = faceH(c, e); V = verts(H); assert len(V) == 5
    blk, A = poly_block(name, f"faceH ({c}) {z3(e)}", H, V); body.append(blk)
    Ht = faceH(c, te); Vt = verts(Ht); assert len(Vt) == 3
    blk, At = poly_block(tname, f"faceH ({c}) {z3(te)}", Ht, Vt); body.append(blk)
    ok &= A == 7 * At
    body.append(f"theorem ref_seven_{name} : volume (Poly (faceH ({c}) {z3(e)})) = 7 * volume (Poly (faceH ({c}) {z3(te)})) := by\n"
                f"  rw [H_{name}_eq, H_{tname}_eq, area_{name}, area_{tname}, ← ENNReal.ofReal_ofNat 7, ← ENNReal.ofReal_mul (by norm_num)]\n"
                f"  norm_num\n")
    for kk, v in enumerate(parts):
        H2 = H + faceH(c, add(e, v)); X = verts(H2); nm = f"{name}_{kk}"
        blk, AX = poly_block(nm, f"faceH ({c}) {z3(e)} ++ faceH ({c}) ({z3(e)} + {z3(v)})", H2, X); body.append(blk)
        s = AX / A; ok &= s in (Fr(1, 7), Fr(6, 7))
        num = "ENNReal.ofReal_one" if s.numerator == 1 else "ENNReal.ofReal_ofNat"
        body.append(f"theorem ref_share_{nm} : volume (Poly (faceH ({c}) {z3(e)} ++ faceH ({c}) ({z3(e)} + {z3(v)}))) /\n"
                    f"    volume (Poly (faceH ({c}) {z3(e)})) = {s.numerator} / 7 := by\n"
                    f"  rw [H_{nm}_eq, H_{name}_eq, area_{nm}, area_{name}, ← ENNReal.ofReal_div_of_pos (by norm_num),\n"
                    f"    show {R(AX)} / {R(A)} = {s.numerator} / 7 by norm_num, ENNReal.ofReal_div_of_pos (by norm_num), {num},\n"
                    f"    ENNReal.ofReal_ofNat]\n")
        shares.append((nm, s, AX))
    print(name, 'area', A, 'triangle', At, 'parts', [(nm, str(s)) for nm, s, _ in shares[-2:]])
head = open(sys.argv[2]).read()
open(sys.argv[1], 'w').write(head + "\n".join(body) + "\nend DictoStacking.Area\n")
print("FINAL ok" if ok else "FINAL FAIL (areas)")
