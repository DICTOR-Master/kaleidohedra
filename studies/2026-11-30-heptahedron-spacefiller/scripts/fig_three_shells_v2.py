"""#126 Figure 5, v2 (DICTO 14 Dec 2026: the Platonic solids in their colours, not grey; the first draft three-shells-platonic.png is
kept). Three shells round each Platonic solid by the shell rule of layer2.py (each piece (T, t) spawns copies moved by (2/3)(X - T0)
for its three cut corners X; duplicates removed): body + shells of 1, 3, 6, 10 times the body. Every piece in its solid's agreed
colour (dodecahedron violet, icosahedron blue, cube green, tetrahedron red, octahedron yellow), flat shading as in the first
draft, the outermost shell a darker shade. Checks: piece counts per shell F*T(s+1) (D 60, I 20, C 24, T 4, O 8 times 1, 3, 6, 10). With Claude
(Anthropic). Usage: python3 fig_three_shells_v2.py OUT.png (run beside layer2.py, render_cleo.py, netfig_common.py)."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
import netfig_common as NC
# the look of the first draft: flat shading (faces barely lit), only the colour changes (DICTO 14 Dec: "the grey was flat")
_old = 'colr * (0.66 + 0.40 * max(0.0, nv @ LIGHT)) + 0.10 * max(0.0, nv @ LIGHT) ** 12'
assert _old in NC._src
_a = sys.argv; sys.argv = [_a[0], '/dev/null', NC.LOGO]; exec(NC._src.replace(_old, 'colr * (0.88 + 0.14 * max(0.0, nv @ LIGHT))'), NC._g); sys.argv = _a
_src = open('layer2.py').read(); exec(_src[:_src.index('DEPTH = int(sys.argv[1])')])      # cut, solids, spawn, key
COL = {'dodecahedron': (138, 92, 196), 'icosahedron': (58, 112, 205), 'cube': (72, 142, 72), 'tetrahedron': (205, 62, 40),
       'octahedron': (232, 200, 82)}
SHADE = [1.0, 1.0, 1.0, 0.78]                           # bold colours; outermost shell a darker shade (as the first draft's darker grey)
S = solids(); ok = True; cells = []
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    lay = [(np.array(T, float), np.zeros(3)) for T in S[nm]]; seen = {key(T, t) for T, t in lay}; shells = [lay]
    for s in range(3):
        nxt = []
        for T, t in spawn(shells[-1]):
            k = key(T, t)
            if k not in seen: seen.add(k); nxt.append((T, t))
        shells.append(nxt)
    F = len(S[nm]); counts = [len(x) for x in shells]; good = counts == [F * m for m in (1, 3, 6, 10)]; ok &= good
    print(nm, counts, 'ok' if good else 'FAIL', flush=True)
    base = np.array(COL[nm]) / 255; items = []
    for s, sh in enumerate(shells):
        c = base * SHADE[s]
        items += [(cut(T) + t, c) for T, t in sh]
    V = np.vstack([v for v, _ in items]); R = view((0.62, 0.38, 0.69)); lim = 1.08 * np.abs((V @ R.T)[:, :2]).max()
    im = render(items, R, lim, np.zeros(3), size=900)
    cells.append((im, nm, ' + '.join(map(str, counts)) + ' heptahedra, no overlaps'))
sheet(cells, 3, 'Three shells round each Platonic solid, grown by the same rule (pieces moved out by 2/3)', out=OUT, cell=600,
      note='shells of 1, 3, 6, 10 times the body (triangular numbers) · outermost shell darker')
print('FINAL ok' if ok else 'FAIL')
