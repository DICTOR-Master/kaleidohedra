# 8-XXXVI: every plane through three special points (corners, edge midpoints, face centres, centre) of each 11-faced half
# of 16-I (X = z >= 0, Goldberg's p. 326 half; Y = y >= x, the half the drawing shows); keep planes that halve the volume;
# report the codes of both parts, every 2024-28, and every pair of parts with equal codes and equal sorted edge lengths.
import numpy as np, itertools
exec(open('x36i.py').read().split("cands = {")[0])
def faces_edges(V):
    h = ConvexHull(V); planes = []
    for e in h.equations:
        if not any(np.allclose(e, q, atol=1e-6) for q in planes): planes.append(e)
    on = [set(np.where(np.abs(V @ e[:3] + e[3]) < 1e-6)[0]) for e in planes]
    E = [(i, j) for i, j in itertools.combinations(range(len(V)), 2) if sum(1 for s in on if i in s and j in s) >= 2]
    return on, E
def sig(V):
    _, E = faces_edges(V); return code(V)[3], tuple(np.round(sorted(np.linalg.norm(V[i]-V[j]) for i, j in E), 4))
for name, extra in [("X (z>=0)", [0, 0, -1, 0]), ("Y (y>=x)", [1, -1, 0, 0]), ("16-I", None)]:
    HH = np.vstack([H16, [extra]]) if extra else H16; V = dedup(verts(HH)); vol = ConvexHull(V).volume
    on, E = faces_edges(V)
    S = list(V) + [(V[i]+V[j])/2 for i, j in E] + [V[list(s)].mean(0) for s in on] + [np.zeros(3)]
    S = dedup(np.array(S)); print(name, code(V), "vol", round(vol, 4), "special points", len(S))
    seenpl = []; codes = {}; hits = []; cong = []
    for a, b, c in itertools.combinations(range(len(S)), 3):
        n = np.cross(S[b]-S[a], S[c]-S[a]); nn = np.linalg.norm(n)
        if nn < 1e-9: continue
        n = n/nn; d = -n @ S[a]
        if n[np.argmax(np.abs(n) > 1e-9)] < 0: n, d = -n, -d
        key = tuple(np.round(np.r_[n, d], 6))
        if key in seenpl: continue
        seenpl.append(key)
        s = V @ n + d
        if s.max() < 1e-7 or s.min() > -1e-7: continue
        A = verts(np.vstack([HH, np.r_[n, d]])); B = verts(np.vstack([HH, np.r_[-n, -d]]))
        if A is None or B is None: continue
        A, B = dedup(A), dedup(B)
        if len(A) < 4 or len(B) < 4: continue
        va = ConvexHull(A).volume; vb = ConvexHull(B).volume
        for P_, vp in ((A, va), (B, vb)):
            if code(P_)[3] == "2024-28": hits.append((round(vp, 4), key))
        if abs(va - vol/2) > 1e-6: continue
        sa, sb = sig(A), sig(B)
        codes[(sa[0], sb[0])] = codes.get((sa[0], sb[0]), 0) + 1
        pass
        if sa == sb: cong.append((key, sa[0]))
    print("  planes", len(seenpl), " halving code pairs:", codes)
    print("  2024-28 parts (any volume):", len(hits), sorted(set(h[0] for h in hits))[:20]); [print("    ", h) for h in hits[:8]]
    print("  parts with equal code and edge lengths:", sorted(set(c for _, c in cong)), len(cong))
