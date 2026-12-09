# Part II figure: the parallelepiped route (Goldberg 1977 §3). For 6-II-1, 6-III-1, 6-IV-1 and 6-V-1 at the representatives of
# Table 4: the piece, its copies pulled apart, and the copies assembled into a parallelepiped (a prism with parallel ends over a
# parallelogram). Exact checks: the copies lie in the parallelepiped, have disjoint interiors and their volumes add up to its
# volume, so their union is the parallelepiped. With Claude (Anthropic).
# Usage: figs_part2_parallelepiped.py OUT.png
import sys
from figs_part2_common import *
OUT = sys.argv[1]
ROWS = [('6-II-1', (2, 1, Fr(1, 4), 3), 'p, q, s, h = 2, 1, 1/4, 3', 'and its half-turn about a line parallel to y', (0.55, -0.6, 0.5)),
        ('6-III-1', (3, 2, 2, 2, Fr(1, 2)), 'X, x₀, H, m, k = 3, 2, 2, 2, 1/2', 'two halves: the trapezoidal prism; with its half-turn', None),
        ('6-IV-1', (Fr(1, 2), Fr(1, 4), 2), 'α, β, t = 1/2, 1/4, 2', 'four segments of the twist', (0.55, -0.5, 0.75)),
        ('6-V-1', (Fr(1, 2), Fr(1, 4), 2), 'α, β, t = 1/2, 1/4, 2', 'two double segments of the twist', (0.55, -0.5, 0.75))]
cells = []; ok = True
for key, rep, ptxt, how, vw in ROWS:
    C = cert(key, rep); ps = C['pieces']
    par = hullP([p for q in ps for p in q.pts])                     # the hull of the copies
    good = len(par.faces) == 6 and all(len(f['verts']) == 4 for f in par.faces) and fills(par, ps)
    # parallelepiped: opposite faces parallel (three pairs of opposite normals)
    ns = [f['n'] for f in par.faces]
    good &= all(any(cross(n, m) == (0, 0, 0) and dot(n, m) < 0 for m in ns) for n in ns)
    good &= ps[0].vol * len(ps) == par.vol
    print(key, 'copies', len(ps), 'parallelepiped volume', par.vol, 'piece', ps[0].vol, 'ok' if good else 'FAIL'); ok &= good
    Vs = [npts(q) for q in ps]; Vp = npts(par)
    R = view(vw) if vw else best_view(Vp, [(0.75, -0.55, 0.42), (0.7, 0.5, 0.45), (0.55, -0.75, 0.35), (0.85, -0.3, 0.45)])
    cols = [PAL[i] for i in range(len(Vs))]
    ex = explode(Vs, 0.95 if key in ('6-IV-1', '6-V-1') else 0.55)
    allv = np.vstack(ex); c = Vp.mean(0); lim = np.abs(((allv - c) @ R.T)[:, :2]).max() * 1.06
    a = panel([(Vs[0], PAL[0])], R, center=c, lim=lim * 0.8)
    b = render(list(zip(ex, cols)), R, lim, c)
    d = render(list(zip(Vs, cols)), R, lim, c)
    cells += [(a, key, ptxt), (b, '%d copies, pulled apart' % len(ps), how), (d, 'assembled: a parallelepiped', 'volume %s = %d × %s (exact)' % (fr(par.vol), len(ps), fr(ps[0].vol)))]
sheet(cells, 3, 'The parallelepiped route (Goldberg 1977, §3): copies of the piece make a parallelepiped', cell=400, out=OUT)
print('FINAL ok' if ok else 'FINAL FAIL')
