# Pineapple / seashell shells (DICTO 5 Dec 2026: "an approximation of a Fibonacci type object like a simple shell, then a heptahedron
# that fills it and naturally goes beyond it"; "A [cylinder] but with anything we can add from pineapple or seashell logic").
# With Claude (Anthropic). Double precision; a design picture.
# Pineapple logic: points p_k = (r cos k a, r sin k a, k h) on a cylinder, a = the golden angle (Vogel). The fruitlet of p_k is the
#   face of the tangent plane at p_k in the solid {x : n_k . x <= r} (n_k the outward unit normal at p_k): the helical screw
#   (turn a, lift h) maps every tangent plane to the next, so on an endless cylinder all fruitlets are congruent.
# Seashell logic: shells grow outward by a constant ratio (radii r0, r0 L, r0 L^2 with L = phi), same a and h, so the spiral counts
#   step through Fibonacci numbers (8/13 -> 13/21 -> ...). The piece between shell i and shell i+1 over point k joins fruitlet k of the
#   inner shell to fruitlet k of the outer shell: a frustum when both have the same number of sides, a scutoid-like piece otherwise.
# Output: render of three nested shells (fruitlets coloured by side count) and the table of (inner sides, outer sides) over the points
#   in the middle of the window, JSON.
# Usage: pineapple_shells.py OUT_PREFIX LOGO.png RENDER_CLEO.py
import sys, os, json, itertools, numpy as np
PRE, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], PRE + '.png', LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import HalfspaceIntersection, ConvexHull
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI)
H = 0.05; NPTS = 400; R0 = 1.0; RADII = [R0, R0 * PHI, R0 * PHI ** 2]
def shell(r):
    """the convex hull of the fruitlet centres p_k: its faces are triangles joining neighbouring centres (the tangent planes of a cylinder
    are all parallel to the axis, so they cannot cut out fruitlets: corrected 5 Dec). Returns the hull's corners (= the centres), the
    triangles, and the set of index steps |i - j| over hull edges in the middle of the window (the spiral counts)."""
    k = np.arange(NPTS); P = np.c_[r * np.cos(k * GA), r * np.sin(k * GA), k * H]
    hull = ConvexHull(P)
    tris = [tuple(sorted(t)) for t, eq in zip(hull.simplices, hull.equations) if abs(eq[2]) < 0.5]
    steps = {}
    for t in tris:
        if all(NPTS // 3 <= i < 2 * NPTS // 3 for i in t):
            for i, j in itertools.combinations(t, 2): steps[abs(i - j)] = steps.get(abs(i - j), 0) + 1
    return P, tris, steps
data = {'golden_angle_deg': float(np.degrees(GA)), 'lift_h': H, 'radii': RADII, 'shells': []}
shells = [shell(r) for r in RADII]
for r, (P, tris, steps) in zip(RADII, shells):
    data['shells'].append({'radius': r, 'triangles': len(tris), 'edge_index_steps_middle': {str(k): v for k, v in sorted(steps.items())}})
pairs = []
for a in range(len(RADII) - 1):
    si = set(shells[a][2]); so = set(shells[a + 1][2])
    pairs.append({'inner_radius': RADII[a], 'outer_radius': RADII[a + 1], 'steps_lost': sorted(si - so), 'steps_gained': sorted(so - si), 'steps_kept': sorted(si & so)})
data['between_shells'] = pairs
NEU = {4: np.array([176, 186, 200]) / 255, 5: np.array([120, 132, 150]) / 255, 6: np.array([201, 180, 138]) / 255, 7: np.array([222, 206, 170]) / 255}
TONES = [np.array(t) / 255 for t in ((201, 180, 138), (120, 132, 150), (170, 150, 112), (176, 186, 200), (222, 206, 170), (150, 160, 176))]
def render_shell(P, tris, r):
    allsteps = sorted({abs(i - j) for t in tris for i, j in itertools.combinations(t, 2)})
    pieces = []
    for t in tris:
        st = tuple(sorted(abs(i - j) for i, j in itertools.combinations(t, 2)))
        F = P[list(t)]; m = F.mean(0); n = np.r_[m[:2], 0]; n /= np.linalg.norm(n)
        pieces.append((np.vstack([F, m - 0.01 * n]), TONES[hash(st) % len(TONES)]))
    c = P.mean(0); lim = max(r * 1.15, (P[:, 2].max() - P[:, 2].min()) * 0.6)
    return render(pieces, view(np.array([1.0, 0.25, 0.15])), lim, c)
s = W1 // 2
cv = Image.new('RGB', (3 * s + 40, s + 120), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 16)
d.text((20, 10), 'Pineapple shells: golden-angle fruitlet centres on cylinders, radii growing by phi (seashell); triangles coloured by their index steps', fill=(30, 30, 30), font=fb)
for i, ((P, tris, steps), r) in enumerate(zip(shells, RADII)):
    im = render_shell(P, tris, r); x = 20 + i * s; cv.paste(im.resize((s, s), Image.LANCZOS), (x, 45))
    lab = 'spiral steps ' + ', '.join(sorted(data['shells'][i]['edge_index_steps_middle'], key=int))
    d.text((x + 6, 50 + s), f'radius {r:.3f}: {lab}', fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 10, 6), lg)
cv.save(PRE + '.png'); json.dump(data, open(PRE + '.json', 'w'), indent=1)
print(json.dumps(data, indent=1)[:2500])
print('FINAL ok' if os.path.getsize(PRE + '.png') > 10000 and all(sh['edge_index_steps_middle'] for sh in data['shells']) else 'FINAL FAIL')
