"""Exact two-corner argument for shape X (DICTO's 'last shape', the octahedron of the sporadic rational tetrahedron
H2(pi/4)), after DICTO's settle2.py, in exact arithmetic.
1. Enumerate every surround of the 150-degree corner P (gxcorner.search; exact; no FLEX state may occur).
2. In each surround, every copy that shows a CORNER at P is fixed (rotation and translation).  Copies that show only an
   edge (lunes) may slide and are ignored; ignoring copies removes constraints, so a contradiction found without them is
   valid.
3. At each neighbouring corner Pn of the original tile: if Pn is interior to a fixed copy -> contradiction; collect the
   corner germs at Pn of the original and of the fixed copies having a corner at Pn (copies with Pn on an edge or face
   are ignored, again only weakening); if two of them overlap -> contradiction; else run the corner search from them.
   No surround and no FLEX -> contradiction.
Usage: python3 settle_x.py [SHAPE] [CORNER]   (defaults X, w+; the controls V60, V90 must NOT be refuted)"""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mq import MQ
from fractions import Fraction as F
import gxcorner as X
from corners import build, SHAPES

def qmap(pc):
    A, B = pc['A'], pc['B']
    def Q(x):
        c_ = [X.vdot(a, x) for a in A]
        return tuple(B[0][i] * c_[0] + B[1][i] * c_[1] + B[2][i] * c_[2] for i in range(3))
    return Q

def place_germ(g, Q):
    return dict(kind='cone', v=g['v'], normals=[Q(n) for n in g['normals']], gens=[Q(x) for x in g['rays']],
                rays=[Q(x) for x in g['rays']], edges_placed=[(Q(u), Q(w1[0]), Q(w2[0]), k) for u, w1, w2, k in g['edges']],
                mirror=False, A=None, B=None, tau=1)

def where(pt, corners, faces):
    """'interior', 'corner q', 'boundary', 'outside' for point pt and the copy with corner positions `corners`"""
    for q, x in corners.items():
        if X.veq(x, pt): return 'corner ' + q
    cen = tuple(sum((corners[q][i] for q in corners), MQ()) * MQ.rat(F(1, 6)) for i in range(3))
    zero = False
    for f in faces:
        a, b, c = [corners[q] for q in f]; n = X.vcross(X.vsub(b, a), X.vsub(c, a))
        s0 = X.sign(X.vdot(n, X.vsub(cen, a))); s = X.sign(X.vdot(n, X.vsub(pt, a)))
        if s == 0: zero = True
        elif s != s0: return 'outside'
    return 'boundary' if zero else 'interior'

if __name__ == '__main__':
    name = sys.argv[1] if len(sys.argv) > 1 else 'X'; P = sys.argv[2] if len(sys.argv) > 2 else 'w+'
    C, faces, G, angles = build(name)
    t0 = time.time()
    out = X.search(G, angles, [X.start_piece(G[P])], cap=50000, keep=True)
    print(name, 'corner', P, 'solid angle (deg) %.4f' % (X.solid_angle(G[P], angles) * 57.29577951308232),
          '| status', out['status'], '| surrounds', len(out['complete']), '| FLEX', len(out['flex']))
    assert out['status'] == 'done'
    if out['flex']: print('FLEX states present: the argument below is not complete');
    nbrs = sorted({q for f in faces if P in f for q in f if q != P})
    allref = True
    for si, comp in enumerate(out['complete']):
        fixed = []
        for pc in comp[1:]:
            if pc['kind'] != 'cone': continue
            Q = qmap(pc); v = pc['v']
            pos = {q: X.vadd(C[P], Q(X.vsub(C[q], C[v]))) for q in C}
            fixed.append((pc, Q, pos))
        nl = sum(1 for pc in comp if pc['kind'] == 'lune')
        print(' surround %d: %d pieces = original + %d fixed copies (corner at P) + %d lunes (ignored)' % (si + 1, len(comp), len(fixed), nl))
        refuted = False
        for Pn in nbrs:
            pt = C[Pn]; germs = [X.start_piece(G[Pn])]; why = None
            for pc, Q, pos in fixed:
                w = where(pt, pos, faces)
                if w == 'interior': why = 'corner %s lies inside a fixed copy' % Pn; break
                if w.startswith('corner'): germs.append(place_germ(G[w.split()[1]], Q))
            if why is None:
                bad = [(i, j) for i in range(len(germs)) for j in range(i) if not X.separated(germs[i], germs[j])]
                if bad: why = 'germs at %s overlap' % Pn
            if why is None:
                r = X.search(G, angles, germs, cap=50000, keep=False)
                st = '%s: %d germs given, search %s, surrounds %d, FLEX %d' % (Pn, len(germs), r['status'], len(r['complete']), len(r['flex']))
                print('    ', st)
                if r['status'] == 'done' and not r['complete'] and not r['flex']: why = 'corner %s cannot be surrounded' % Pn
            else:
                print('    ', why)
            if why: refuted = True; print('     -> surround %d is impossible: %s' % (si + 1, why)); break
        allref &= refuted
    print('RESULT:', name, 'cannot fill space (every surround of corner %s leads to a contradiction)' % P if allref and not out['flex']
          else 'not refuted by this argument', '| %.1fs' % (time.time() - t0))
