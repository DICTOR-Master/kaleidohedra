# DICTO 10 Dec: "the problem is the two sides of the dodecahedrons tilting to make hexagons". The three-pentagon cap is rigid, so:
# keep both regular caps (mirror images) and regular squares between their far edges; is the forced hexagon planar, and what is it?
# With Claude (Anthropic). Float pilot.
import numpy as np
exec(open('scripts/fit.py').read().split("# the band:")[0])
cap[:, 2] -= cap[:, 2].min()
# squares: each joins a far edge (two low corners) of the top cap to its mirror image; regular -> gap 1 between the caps' low planes
top = cap.copy(); top[:, 2] -= top[:, 2].min(); top[:, 2] += .5; bot = top.copy(); bot[:, 2] *= -1
TL = top[top[:, 2] < .5 + 1e-9]; TH = top[top[:, 2] > .5 + 1e-9]; BL = bot[bot[:, 2] > -.5 - 1e-9]; BH = bot[bot[:, 2] < -.5 - 1e-9]
d = lambda a, b: np.linalg.norm(a - b)
# the far edges of the cap: pairs of low corners at distance 1
far = [(i, j) for i in range(6) for j in range(i + 1, 6) if abs(d(TL[i], TL[j]) - 1) < 1e-9]
print("far edges (square tops):", len(far))
# hexagon round a high corner h: h, its two low neighbours (distance 1), their mirrors, and h's mirror
for h in TH[:1]:
    nb = [l for l in TL if abs(d(h, l) - 1) < 1e-9]
    hm = h * [1, 1, -1]; nbm = [l * [1, 1, -1] for l in nb]
    H = np.array([h, nb[0], nbm[0], hm, nbm[1], nb[1]])
    n = np.cross(H[1] - H[0], H[5] - H[0]); n /= np.linalg.norm(n)
    off = [abs((x - H[0]) @ n) for x in H]
    print("hexagon planar:", max(off) < 1e-9, "(max off-plane", round(max(off), 9), ")")
    sides = [round(d(H[k], H[(k + 1) % 6]), 6) for k in range(6)]
    ang = [round(np.degrees(np.arccos(np.clip(((H[k - 1] - H[k]) @ (H[(k + 1) % 6] - H[k])) / (d(H[k - 1], H[k]) * d(H[(k + 1) % 6], H[k])), -1, 1))), 4) for k in range(6)]
    print("hexagon sides:", sides, "angles:", ang)
    sq = [d(TL[i], BL[j]) for i in range(6) for j in range(6) if abs(TL[i][0] - BL[j][0]) < 1e-9 and abs(TL[i][1] - BL[j][1]) < 1e-9]
    print("square sides (vertical):", sorted(set(np.round(sq, 6))))
