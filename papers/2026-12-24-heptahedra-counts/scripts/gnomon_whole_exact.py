# Gnomon counts of the WHOLE shells of the five Platonic builds of the DICTO Heptahedra (31 Dec 2026; counts paper, open item 3;
# with Claude (Anthropic)). PURPOSE: recount on whole shells (#126 Theorems 7(b), 8: shell n with the turned window pieces that come
# in with it) the corners, edges, faces and Euler characteristic of the 20 Dec gnomon study (studies/2026-12-20-heptahedra-gnomon-
# figurate, which left the window pieces out and is withdrawn), per whole shell n (the gnomon) and for the filled build (body +
# whole shells 1..n).
# CONSTRUCTION (as studies/2026-12-24-heptahedra-shell-distances, whose exact bodies are used unchanged: angle_seq_20dec.py, layer2.py):
# in the cone of a centre tetrahedron (O; T1, T2, T3), t = 3x coordinates in the basis T1, T2, T3: moved piece at cell b = 2(a,b,c),
# a+b+c = n: L = b + {t in [0,2]^3, sum <= 3}; turned window piece at b, a+b+c = n-1: U = b + {t in [0,2]^3, sum >= 3}.
# COUNTS. Literal (as the 20 Dec study): corners (10 per piece), edges (15), faces (7) as point sets, shared ones once.
# Euler characteristic chi from a REFINED CELL COMPLEX (the literal faces do not meet face to face: a window pentagon and a moved
# pentagon overlap in part): every square cell face t_i = 2k of the lattice is cut by the lines y + z = 1 and y + z = 3 (the traces
# of the cut planes of the two cubes on either side) into a triangle, a hexagon and a triangle; every cube edge is cut at its
# midpoint; inside each cube the hexagon sum = 3 separates L and U. All vertices are integer t-points (even points and edge
# midpoints); the hexagon's edges are face diagonals of the cut. This is a regular cell complex, the same from both cones on a
# shared wall (the cut is symmetric in y, z). chi = V - E + F - C over the cells of the closure of the chosen pieces.
# Cells are keyed by the frozenset of their exact world vertices (Z[sqrt5] coordinates as integer pairs, exact_body).
# CONTROLS (must pass): literal corners of whole shell n = c(9n^2+15n+5)/2 + 2r (proved, shell-distances study); literal faces =
# 7c(n+1)^2 - 3c(2n+1)/2 (its wholly shared faces, each shared by 2); figure corners = c(8n^3+51n^2+85n+42)/12 + 2n + 3
# (deltahedra paper, Theorem 2(d)); filled build chi = 1 (a ball: whole-shell deficit study); BUILD-ONLY mode (windows left out)
# reproduces the 20 Dec gnomon terms Vs, Es, Fs, chi_s and the figure chi (regression of this code against that study's code).
# Run in a directory holding angle_seq_20dec.py and layer2.py of studies/2026-12-24-heptahedra-shell-distances/scripts (copied unchanged).
# Usage: python gnomon_whole_exact.py ND NI NC NT NO [build] -> gnomon_whole.json (or gnomon_build.json)
import sys, json, time
src = open('angle_seq_20dec.py').read().split('NMAX = dict(')[0]
exec(src)
NM = dict(zip(ORDER, map(int, sys.argv[1:6]))); BUILD = len(sys.argv) > 6 and sys.argv[6] == 'build'
Sf = solids()
def comps(d): return [] if d < 0 else [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
# ---- local cells of L (t in [0,2]^3, sum <= 3); U = (2,2,2) - L ----
def emb(i, yz):
    j, k = [q for q in range(3) if q != i]; out = []
    for (ti, y, z) in yz:
        p = [0, 0, 0]; p[i] = ti; p[j] = y; p[k] = z; out.append(tuple(p))
    return out
REF_L, LIT_L = [], []
for i in range(3):
    REF_L.append(emb(i, [(0, 0, 0), (0, 1, 0), (0, 0, 1)]))                                   # small triangle on t_i = 0
    REF_L.append(emb(i, [(0, 1, 0), (0, 2, 0), (0, 2, 1), (0, 1, 2), (0, 0, 2), (0, 0, 1)]))  # strip 1 <= y+z <= 3 on t_i = 0
    REF_L.append(emb(i, [(2, 0, 0), (2, 1, 0), (2, 0, 1)]))                                   # cut triangle on t_i = 2
    LIT_L.append(emb(i, [(0, 0, 0), (0, 2, 0), (0, 2, 1), (0, 1, 2), (0, 0, 2)]))             # literal pentagon
    LIT_L.append(emb(i, [(2, 0, 0), (2, 1, 0), (2, 0, 1)]))                                   # literal triangle
HEX = [(0, 1, 2), (1, 0, 2), (2, 0, 1), (2, 1, 0), (1, 2, 0), (0, 2, 1)]
REF_L.append(HEX); LIT_L.append(HEX)
def refl(poly): return [tuple(2 - c for c in p) for p in poly]
REF_U = [refl(p) for p in REF_L]; LIT_U = [refl(p) for p in LIT_L]
CORN_L = sorted({p for f in LIT_L for p in f}); assert len(CORN_L) == 10
def edges_of(polys):
    E = set()
    for P in polys:
        for a in range(len(P)): E.add(frozenset((P[a], P[(a + 1) % len(P)])))
    return E
assert len(edges_of(LIT_L)) == 15 and len(LIT_L) == 7
def world(T, t):
    return tuple(t[0] * T[0][q][s] + t[1] * T[1][q][s] + t[2] * T[2][q][s] for q in range(3) for s in range(2))
def piece_cells(T, base, kind):
    ref = REF_L if kind == 'L' else REF_U; lit = LIT_L if kind == 'L' else LIT_U
    sh = lambda p: world(T, (base[0] + p[0], base[1] + p[1], base[2] + p[2]))
    rf = [frozenset(sh(p) for p in P) for P in ref]
    re = {frozenset(sh(p) for p in e) for e in edges_of(ref)}
    rv = {sh(p) for P in ref for p in P}
    lf = [frozenset(sh(p) for p in P) for P in lit]
    le = {frozenset(sh(p) for p in e) for e in edges_of(lit)}
    lv = {sh(p) for P in lit for p in P}
    c = frozenset(lv)
    return c, rf, re, rv, lf, le, lv
def shell_pieces(body, n, build):
    out = []
    for T in body:
        for a in comps(n): out.append((T, (2 * a[0], 2 * a[1], 2 * a[2]), 'L'))
        if not build:
            for a in comps(n - 1): out.append((T, (2 * a[0], 2 * a[1], 2 * a[2]), 'U'))
    return out
res = {}; t0 = time.time(); ok = True
for nm in ORDER:
    if NM[nm] < 0: continue
    body, scale, V, k = exact_body(nm, Sf); c = len(body)
    r = len({X for T in body for X in T})
    fig = [set(), set(), set(), set(), set(), set(), set()]   # C, RF, RE, RV, LF, LE, LV
    rows = []
    for n in range(NM[nm] + 1):
        sh = [set(), set(), set(), set(), set(), set(), set()]
        for (T, base, kind) in shell_pieces(body, n, BUILD):
            cc, rf, re, rv, lf, le, lv = piece_cells(T, base, kind)
            sh[0].add(cc); sh[1].update(rf); sh[2].update(re); sh[3].update(rv); sh[4].update(lf); sh[5].update(le); sh[6].update(lv)
        for q in range(7): fig[q] |= sh[q]
        g = dict(pieces=len(sh[0]), V=len(sh[6]), E=len(sh[5]), F=len(sh[4]),
                 cV=len(sh[3]), cE=len(sh[2]), cF=len(sh[1]), chi=len(sh[3]) - len(sh[2]) + len(sh[1]) - len(sh[0]))
        f = dict(pieces=len(fig[0]), V=len(fig[6]), E=len(fig[5]), F=len(fig[4]),
                 cV=len(fig[3]), cE=len(fig[2]), cF=len(fig[1]), chi=len(fig[3]) - len(fig[2]) + len(fig[1]) - len(fig[0]))
        rows.append(dict(n=n, shell=g, figure=f))
        if not BUILD:
            exp = c * (9 * n * n + 15 * n + 5) // 2 + 2 * r if n >= 1 else 3 * c + r + 1
            chk = [g['pieces'] == c * (n + 1) ** 2, g['V'] == exp, 2 * g['F'] == 14 * c * (n + 1) ** 2 - 3 * c * (2 * n + 1),
                   12 * f['V'] == c * (8 * n ** 3 + 51 * n * n + 85 * n + 42) + 12 * (2 * n + 3), f['chi'] == 1]
        else:
            T_ = n * (n + 1) // 2
            chk = [g['V'] == c * (5 * n * n + 11 * n + 7) // 2 + 4 - (n == 0), 2 * g['E'] == c * (12 * n * n + 27 * n + 16) + 4,
                   2 * g['F'] == c * (n + 1) * (7 * n + 11), g['chi'] == 2 - c * T_ - (n == 0),
                   12 * f['chi'] == 12 - c * n * (n + 1) * (4 * n + 5)]
        if not all(chk): ok = False
        print(nm, n, 'shell', g, 'figure', f, 'checks', chk, f'{time.time() - t0:.1f}s', flush=True)
    res[nm] = dict(c=c, r=r, rows=rows)
json.dump(res, open('gnomon_build.json' if BUILD else 'gnomon_whole.json', 'w'), indent=0)
print('FINAL ok' if ok else 'FINAL FAIL')
