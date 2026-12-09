# Part II figure: the volume route and the half lemma. For each piece cut from a known space-filler through a symmetry axis or by a
# plane that a symmetry reverses (Goldberg 1977 §§4-9; 1976 §3), the n copies assembled into the parent and pulled apart along the
# cutting planes, at the representatives of Table 4. Colours label the copies. Exact checks: each copy lies in the parent, the
# copies have disjoint interiors, their volumes add up to the parent's, and n is Goldberg's count. With Claude (Anthropic).
# Usage: figs_part2_volume.py OUT.png
import sys
from figs_part2_common import *
OUT = sys.argv[1]
SPEC = [('6-VIII', (3, 1, 1), 'r, s, a = 3, 1, 1', 'rhombohedron', (0.85, -0.25, 0.45), 0.55),
        ('6-X', (2, 0, Fr(1, 3)), 'r, s, a = 2, 0, 1/3 (cube)', 'cube', (1.0, 0.75, 0.95), 0.45),
        ('6-XI', (Fr(1, 3),), 'm = 1/3', 'double pyramid', (0.75, -0.45, 0.45), 0.6),
        ('6-XII', (), '', 'truncated octahedron', (0.8, -0.45, 0.4), 0.5),
        ('6-XIV', (Fr(-1, 2),), 'a = −1/2', '16-faced cell', (0.75, -0.55, 0.35), 0.55),
        ('6-XV', (Fr(1, 2), 1, 3), 'a, h, ζ = 1/2, 1, 3', '5-XII', (0.7, -0.6, 0.35), 0.6),
        ('6-XVII', (1,), 't = 1', 'clam (6-XVI)', (0.3, -0.85, 0.45), 0.6),
        ('6-XIX', (1, 2, 2, 0, Fr(1, 2)), 'w, c, L, dx, e = 1, 2, 2, 0, 1/2', 'triangular prism', (0.55, -0.6, 0.6), 0.6)]
def tv(x, key):
    # true volume: the equilateral-prism basis of 6-XV has Gram determinant 3/4, so true volume = coordinate volume × √3/2
    y = Fr(x) / 2
    return fr(x) if key != '6-XV' else ('%d√3/%d' % (y.numerator, y.denominator) if y.denominator > 1 else '%d√3' % y.numerator)
cells = []; ok = True
for key, rep, ptxt, pname, vw, k in SPEC:
    C = cert(key, rep); name, cpts, idx, n = C['containers'][0]
    parent = hullP(cpts); ps = [C['pieces'][i] for i in idx]
    good = fills(parent, ps) and len(ps) == n
    print(key, name, 'copies', len(ps), 'parent volume', parent.vol, 'ok' if good else 'FAIL'); ok &= good
    G = Gof(key); Vs = [npts(q, G) for q in ps]; R = view(vw); c0 = npts(parent, G).mean(0)
    ex = explode(Vs, k, c0); lim = np.abs(((np.vstack(ex) - c0) @ R.T)[:, :2]).max() * 1.05
    items = [(V, PAL[i % len(PAL)]) for i, V in enumerate(Vs)]
    exi = [(V, PAL[i % len(PAL)]) for i, V in enumerate(ex)]
    cells += [(render(items, R, lim, c0), key, '%d copies make the %s\n%s' % (len(ps), pname, ptxt)),
              (render(exi, R, lim, c0), 'pulled apart', 'volume %s = %d × %s (exact)' % (tv(parent.vol, key), len(ps), tv(ps[0].vol, key)))]
sheet(cells, 4, 'The volume route and the half lemma: n copies inside the parent space-filler', cell=330, out=OUT)
print('FINAL ok' if ok else 'FINAL FAIL')
