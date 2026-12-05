# A single chain of one Scutoid-Frustum (DICTO 5 Dec 2026: "if we were building a DNA chain with Scutoid-Frusta how would we start";
# "A first" = one congruent piece per step, stacked by a screw). With Claude (Anthropic). Double precision; a design picture.
# Points p_k on a helix (radius 1, turn a per step, rise h per step); the piece of p_k is its Voronoi cell among all p_j (the region nearer
# to p_k than to any other point; flat faces on the bisector planes) capped outside by the plane at distance R across the radial
# direction of p_k. The screw (turn a, lift h) carries every piece onto the next, so all pieces are congruent and stack into one column.
# Reported: the faces of one piece (which neighbours p_{k+m} it touches), and whether the inner part and the outer part of the piece see
# different neighbours (the scutoid character). Turns: 36 deg (B-DNA, 10 per turn) and the golden angle; rise h = 0.34 (B-DNA proportion).
# Usage: helix_chain.py OUT_PREFIX LOGO.png RENDER_CLEO.py
import sys, os, json, numpy as np
PRE, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], PRE + '.png', LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import HalfspaceIntersection, ConvexHull
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI); H = float(os.environ.get("RISE", "0.34")); RCAP = 1.6; M = 40
def piece(a, k0=0):
    ks = np.arange(-M, M + 1); P = np.c_[np.cos(ks * a), np.sin(ks * a), ks * H]
    p = P[M + k0] if False else np.array([np.cos(k0 * a), np.sin(k0 * a), k0 * H])
    hs, lab = [], []
    for k, q in zip(ks, P):
        if k == k0: continue
        n = q - p; c = (q @ q - p @ p) / 2; hs.append(np.r_[n, -c]); lab.append(int(k - k0))     # n.x <= c
    u = np.array([np.cos(k0 * a), np.sin(k0 * a), 0.0]); hs.append(np.r_[u, -RCAP]); lab.append('cap')
    hs = np.array(hs); hi = HalfspaceIntersection(hs, p * 0.999)
    V = hi.intersections; h = ConvexHull(V)
    used = {}
    for i, eq in enumerate(hs):
        on = np.abs(V @ eq[:3] + eq[3]) < 1e-9 * max(1, np.linalg.norm(eq[:3]))
        if on.sum() >= 3: used[lab[i]] = int(on.sum())
    return V, used, p
def inner_outer(V, used, a):
    """neighbour steps touched by the piece's part nearer the axis than the helix radius versus farther out"""
    hs = {}
    return None
res = {'rise_h': H, 'cap_R': RCAP, 'chains': []}
rows = []
TONES = [np.array(t) / 255 for t in ((201, 180, 138), (120, 132, 150), (170, 150, 112), (176, 186, 200), (222, 206, 170), (150, 160, 176))]
for name, a in (('B-DNA turn 36 deg', np.radians(36.0)), ('golden angle 137.5 deg', GA)):
    V, used, p = piece(a)
    steps = sorted(k for k in used if k != 'cap')
    # inner vs outer neighbours: corners of each face, split by distance from the axis
    rr = np.hypot(V[:, 0], V[:, 1]); inner, outer = set(), set()
    ks = np.arange(-M, M + 1)
    for k in steps:
        q = np.array([np.cos(k * a), np.sin(k * a), k * H]); n = q - p; c = (q @ q - p @ p) / 2
        on = np.abs(V @ n - c) < 1e-9 * max(1, np.linalg.norm(n))
        if (rr[on] < 1).any(): inner.add(k)
        if (rr[on] > 1).any(): outer.add(k)
    res['chains'].append({'turn': name, 'faces': len(used), 'neighbour_steps': steps, 'cap_face_corners': used.get('cap'),
                          'steps_touched_inside_helix_radius': sorted(inner), 'steps_touched_outside': sorted(outer),
                          'scutoid_character': sorted(inner) != sorted(outer)})
    # render: the piece alone, and a stack of 12
    lim = np.linalg.norm(V - V.mean(0), axis=1).max() * 1.3
    one = render([(V, TONES[0])], view(np.array([0.9, 0.35, 0.25])), lim, V.mean(0))
    stack = []
    for j in range(12):
        Rz = np.array([[np.cos(j * a), -np.sin(j * a), 0], [np.sin(j * a), np.cos(j * a), 0], [0, 0, 1]])
        stack.append((V @ Rz.T + np.array([0, 0, j * H]), TONES[j % len(TONES)]))
    allv = np.vstack([s for s, _ in stack]); cc = allv.mean(0)
    st = render(stack, view(np.array([1.0, 0.3, 0.12])), np.linalg.norm(allv - cc, axis=1).max() * 1.05, cc)
    rows.append((one, st, name))
s = W1 // 2
cv = Image.new('RGB', (4 * s + 40, s + 130), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 16)
d.text((20, 10), 'One piece per step on a helix (Voronoi cell of the helix points, capped outside): the piece, and 12 stacked', fill=(30, 30, 30), font=fb)
for i, (one, st, name) in enumerate(rows):
    x = 20 + 2 * i * s; cv.paste(one.resize((s, s), Image.LANCZOS), (x, 45)); cv.paste(st.resize((s, s), Image.LANCZOS), (x + s, 45))
    c = res['chains'][i]; d.text((x + 6, 50 + s), f"{name}: {c['faces']} faces, neighbours {c['neighbour_steps']}", fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 10, 6), lg)
cv.save(PRE + '.png'); json.dump(res, open(PRE + '.json', 'w'), indent=1); print(json.dumps(res, indent=1))
print('FINAL ok' if os.path.getsize(PRE + '.png') > 10000 else 'FINAL FAIL')
