# DICTO's twice-truncated dodecahedron (10 Dec 2026): "a dodecahedron with six pentagons cut down to rhombi and forming two
# triangles, it still has the cubic edges"; "it seems like a hybrid vacuus or permutahedron type plate arrangement"; "it has the
# two opposing truncated triangle plates ... 4 counted so far". With Claude (Anthropic). Float pilot.
# Reading tested: plates = planes through the centre and an edge (Vacuus planes; the 3D case of #105's planes spanned by ridges);
# for each, the cross-section of the solid; which sections are truncated triangles (six sides, all angles 120°, sides alternating).
import numpy as np, itertools
from scipy.spatial import ConvexHull
p = (1 + 5 ** .5) / 2
V = [np.array(v, float) for v in itertools.product((-1, 1), repeat=3)]
for a in (-1, 1):
    for b in (-1, 1): V += [np.array(v, float) for v in ((0, a / p, b * p), (a / p, b * p, 0), (b * p, 0, a / p))]
V = np.array(V) * (p / 2)                                    # edge 1
ax = np.ones(3) / 3 ** .5; top = V[np.argmax(V @ ax)]
nb = V[np.abs(np.linalg.norm(V - top, axis=1) - 1) < 1e-9]; d = (nb @ ax)[0]
S = V[np.abs(V @ ax) < d + 1e-9]                             # cut both corners on the axis through their neighbours
h = ConvexHull(S); F = {}
for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 8)), set()).update(s)
kinds = sorted(len(v) for v in F.values()); print("solid:", len(S), "corners,", len(F), "faces", kinds)
E = set()
for key, vs in F.items():
    vs = list(vs); c = S[vs].mean(0); n = np.array(key[:3]); u = S[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
    vs.sort(key=lambda i: np.arctan2((S[i] - c) @ w, (S[i] - c) @ u))
    for i in range(len(vs)): E.add(tuple(sorted((vs[i], vs[(i + 1) % len(vs)]))))
print("edges:", len(E))
planes = {}
for i, j in E:
    n = np.cross(S[i], S[j])
    if np.linalg.norm(n) < 1e-9: continue
    n /= np.linalg.norm(n); n *= np.sign(n[np.argmax(np.abs(n) > 1e-9)])
    planes.setdefault(tuple(np.round(n, 7)), []).append((i, j))
def section(n):
    pts = []
    for i, j in E:
        a, b = S[i] @ n, S[j] @ n
        if abs(a) < 1e-9: pts.append(S[i])
        if abs(b) < 1e-9: pts.append(S[j])
        if a * b < -1e-18: t = a / (a - b); pts.append(S[i] + t * (S[j] - S[i]))
    P = np.unique(np.round(np.array(pts), 9), axis=0); c = P.mean(0); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
    P = P[np.argsort([np.arctan2((q - c) @ w, (q - c) @ u) for q in P])]
    keep = [k for k in range(len(P)) if np.linalg.norm(np.cross(P[k] - P[k - 1], P[(k + 1) % len(P)] - P[k])) > 1e-9]
    return P[keep]
res = {}
for n in planes:
    Q = section(np.array(n)); k = len(Q)
    sides = [np.linalg.norm(Q[i] - Q[(i + 1) % k]) for i in range(k)]
    ang = [np.degrees(np.arccos(np.clip((Q[i - 1] - Q[i]) @ (Q[(i + 1) % k] - Q[i]) / (np.linalg.norm(Q[i - 1] - Q[i]) * np.linalg.norm(Q[(i + 1) % k] - Q[i])), -1, 1))) for i in range(k)]
    tt = k == 6 and np.allclose(ang, 120, atol=1e-6) and np.allclose(sides[0::2], sides[0], atol=1e-6) and np.allclose(sides[1::2], sides[1], atol=1e-6)
    key = (k, tuple(sorted(np.round(sides, 4))), "TRUNCATED TRIANGLE" if tt else "")
    res.setdefault(key, []).append(n)
print("central planes through an edge:", len(planes))
for (k, s, t), L in sorted(res.items(), key=lambda kv: -len(kv[1])):
    print(f"  {len(L)} planes: {k}-gon section, sides {list(s)} {t}")

# reading 2: central sections at right angles to each of the dodecahedron's 10 three-fold axes
def section2(n):
    Q = section(n)
    keep = [Q[0]]
    for q in Q[1:]:
        if np.linalg.norm(q - keep[-1]) > 1e-7: keep.append(q)
    if np.linalg.norm(keep[0] - keep[-1]) < 1e-7: keep.pop()
    return np.array(keep)
axes = {}
for v in V:
    u = v / np.linalg.norm(v); u *= np.sign(u[np.argmax(np.abs(u) > 1e-9)]); axes[tuple(np.round(u, 7))] = u
print("three-fold axes:", len(axes))
for k, u in axes.items():
    Q = section2(u); m = len(Q)
    sides = [np.linalg.norm(Q[i] - Q[(i + 1) % m]) for i in range(m)]
    ang = [np.degrees(np.arccos(np.clip((Q[i - 1] - Q[i]) @ (Q[(i + 1) % m] - Q[i]) / (np.linalg.norm(Q[i - 1] - Q[i]) * np.linalg.norm(Q[(i + 1) % m] - Q[i])), -1, 1))) for i in range(m)]
    tt = m == 6 and np.allclose(ang, 120, atol=1e-6) and np.allclose(sides[0::2], sides[0], atol=1e-6) and np.allclose(sides[1::2], sides[1], atol=1e-6)
    print(f"  axis {np.round(u, 3)} {'(the cut axis)' if abs(abs(u @ ax) - 1) < 1e-9 else ''}: {m}-gon, sides {np.round(sides, 4).tolist()}, angles {np.round(ang, 2).tolist()} {'TRUNCATED TRIANGLE' if tt else ''}")
