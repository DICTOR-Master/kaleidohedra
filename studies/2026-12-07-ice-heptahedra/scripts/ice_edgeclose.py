# Corner level (test 1): can the 7 shape-allowed illegal contacts on a chair hexagon be completed round the hexagon's edges?
# With Claude (Anthropic). Float. For a contact A|B across a regular hexagon, matched in each of its 12 ways (B's hexagon reversed onto
# A's), every hexagon edge e needs 360° = angle_A(e) + angle_B(e) + a sum of dihedral angles of other cells' edges (any of the 4 cells).
# A contact is FORBIDDEN if, in every matching, some edge cannot close (remaining angle not a sum of 1-3 catalogue dihedrals).
# Legal contacts (seen in real ice) are the control: each must close in at least one matching.
import itertools, numpy as np
src = open('ice_selfkey.py').read(); exec(src.split('obs = set()')[0])
def cell_faces(j):
    ctr = P[j]; sel = np.where((np.linalg.norm(P - ctr, axis=1) < 2.4) & (np.linalg.norm(P - ctr, axis=1) > 1e-9))[0]
    Q = P[sel] - ctr; nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
    U = []
    for p in V:
        if not any(np.linalg.norm(p - q) < 1e-7 for q in U): U.append(p)
    U = np.array(U); F = []
    for t, (n, h) in enumerate(zip(N, d)):
        on = [i for i, p in enumerate(U) if abs(n @ p - h) < 1e-7]
        if len(on) < 3: continue
        cc_ = U[on].mean(0); u = U[on[0]] - cc_; u /= np.linalg.norm(u); w = np.cross(n, u)
        F.append((n, sorted(on, key=lambda i: np.arctan2((U[i] - cc_) @ w, (U[i] - cc_) @ u)), sel[t]))
    return U, F
def dihedral(n1, n2): return np.pi - np.arccos(np.clip(n1 @ n2, -1, 1))          # interior dihedral between two faces
reps = {}; CAT = set()
for i in range(6, 34):
    for k in (0, 1):
        t = ctype(i, k)
        if t in reps: continue
        j = idx[(i, k, 0, 0)]; U, F = cell_faces(j); reps[t] = (U, F)
for t, (U, F) in reps.items():
    for (n1, f1, _), (n2, f2, _) in itertools.combinations(F, 2):
        if len(set(f1) & set(f2)) == 2: CAT.add(round(dihedral(n1, n2), 6))
CAT = sorted(CAT)
sums = set()
for r in (1, 2, 3):
    for combo in itertools.combinations_with_replacement(CAT, r): sums.add(round(sum(combo), 5))
def hex_edges(t):
    U, F = reps[t]; out = []
    for n, f, _ in F:
        if len(f) != 6: continue
        ang = []
        for a in range(6):
            e = {f[a], f[(a + 1) % 6]}; m = next(n2 for n2, f2, _ in F if f2 is not f and e <= set(f2)); ang.append(dihedral(n, m))
        out.append(ang)
    return out
def closes(A, B):
    for ha in hex_edges(A):
        for hb in hex_edges(B):
            hb_r = hb[::-1]
            for rot in range(6):
                for seqb in (np.roll(hb_r, rot), np.roll(hb, rot)):
                    if all(round(2 * np.pi - x - y, 5) in sums for x, y in zip(ha, seqb)): return True
    return False
legal = [('cc', 'cc'), ('cc', 'ch'), ('ch', 'hc'), ('hh', 'hh'), ('ch', 'ch')]
illegal = [('cc', 'hc'), ('cc', 'hh'), ('ch', 'hh'), ('hc', 'hc'), ('hc', 'hh')]
print('dihedral angles in the four cells (deg):', [round(np.degrees(x), 3) for x in CAT])
okc = True
for A, B in legal:
    r = closes(A, B); okc &= r; print(f'control legal {A}|{B}: closes {r}')
for A, B in illegal: print(f'illegal {A}|{B}: {"can close (NOT forbidden)" if closes(A, B) else "FORBIDDEN by edge closure"}')
print('FINAL ok' if okc else 'FINAL FAIL (a legal contact failed to close: test too strict)')
