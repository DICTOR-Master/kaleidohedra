"""Part IV (16 Dec 2026): 8-XXX, fourth reading: the four pieces related by the D2 group of the hexagonal prism (2-fold axes z, x, y;
x through a vertex), each interface plane containing one 2-fold axis and turned about it by its own angle (Dirichlet cells were the
special case). Piece = prism with three central half-spaces; kept only if its four images fill the prism (volumes sum to the prism,
pairwise overlaps of zero volume). Grid of angles, heights h. Float survey. With Claude (Anthropic)."""
import sys, numpy as np
exec(open('xxx_halves.py').read().split('found = {}')[0])
def rotax(u): u = np.array(u, float) / np.linalg.norm(u); return 2 * np.outer(u, u) - np.eye(3)
G = [np.eye(3), rotax([0, 0, 1]), rotax([1, 0, 0]), rotax([0, 1, 0])]
step = float(sys.argv[1]) if len(sys.argv) > 1 else 10
found = {}
for h in ([float(x) for x in sys.argv[2:]] or [0.5, 1.0]):
    C = np.array([(np.cos(k * np.pi / 3), np.sin(k * np.pi / 3), z) for k in range(6) for z in (h, -h)]); hull = ConvexHull(C); H0 = hull.equations
    for a in np.radians(np.arange(0, 180, step)):
        n1 = np.array([np.cos(a), np.sin(a), 0])                     # plane contains z axis
        for b in np.radians(np.arange(0, 180, step)):
            n2 = np.array([0, np.cos(b), np.sin(b)])                 # contains x axis
            for c in np.radians(np.arange(0, 180, step)):
                n3 = np.array([np.cos(c), 0, np.sin(c)])             # contains y axis
                for sg in ((1, 1, 1), (1, 1, -1), (1, -1, 1), (1, -1, -1)):
                    cuts = [(s, n, np.zeros(3)) for s, n in zip(sg, (n1, n2, n3))]
                    R = region_off(H0, cuts)
                    if R is None: continue
                    v = ConvexHull(R).volume
                    if abs(4 * v - hull.volume) > 1e-6: continue
                    imgs = [R @ g.T for g in G]; bad = False
                    for i in range(4):
                        for j in range(i + 1, 4):
                            Hi = np.r_[ConvexHull(imgs[i]).equations, ConvexHull(imgs[j]).equations]
                            A, bb = Hi[:, :3], -Hi[:, 3]
                            r = linprog([0, 0, 0, -1], A_ub=np.c_[A, np.linalg.norm(A, axis=1)], b_ub=bb, bounds=[(None, None)] * 3 + [(0, None)])
                            if r.success and r.x[3] > 1e-6: bad = True; break
                        if bad: break
                    if bad: continue
                    g_ = sig(R); s = f'F{g_[1]} E{g_[2]} {g_[0]}'
                    found.setdefault((h, s), tuple(np.round(np.degrees([a, b, c]))) + sg)
for (h, s), v in sorted(found.items()):
    print(f'h {h}: {s} at angles/signs {v}{"   <- Goldberg 8-XXX" if s.endswith("3113-(12)") else ""}')
print('survey report (no claim)')
