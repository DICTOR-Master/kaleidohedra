#!/usr/bin/env python3
"""Area 3 Lean (29 Dec 2026): the union instance. 12-X with the inner point on a median is the union of four triangular
pinwheel pieces (7-XXIX-1, Part III's pin3 f g), two pairs of opposite hand (Part VII study, p7_x_union1.py). This script
computes exactly (sympy, numbers a + b sqrt 3 with polynomials in f, g) the tables of the mirror tiling of the piece and
writes lean/Area3Union.lean (tiling) and lean/Area3UnionHull.lean (the union is the hull of its 14 corners; the union lemma).
Run on the compute host (never on the interface machine), with a Python that has sympy:  python3 area3_gen_union.py
With Claude (Anthropic)."""
import os, sys, itertools
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from area3_union_lib import *
LEAN = os.path.join(HERE, '..', 'lean'); CHECK = []
def solve_off(d):
    y0 = Q(2 * d[0] + d[1], 3); y1 = Q(-d[0] - 2 * d[1], 3); y2 = Q(d[3], 2)
    if all(v == int(v) for v in (y0, y1, y2)) and -y0 + y1 == d[2]: return (int(y0), int(y1), int(y2))
def tables():
    lab = {q: label(kmap(*q)) for q in Qs}; ref = {(c, j): lab[(0, c, j)] for c in range(3) for j in range(4)}
    tab = {}
    for q in Qs:
        k, c, j = q; hit = [(r, solve_off(tuple(a - b for a, b in zip(lab[q], ref[r])))) for r in ref]
        hit = [(r, o) for r, o in hit if o is not None]; assert len(hit) == 1, (q, hit)
        r, o = hit[0]; tab[q] = (r, o)
        W = comp(kmap(0, r[0], r[1]), TRm[k]); G = kmap(*q); t = sp.Matrix([sum(o[i] * BAS[i][n] for i in range(3)) for n in range(3)])
        CHECK.append((W[0] - G[0]).applyfunc(red) == sp.zeros(3, 3) and (W[1] + t - G[1]).applyfunc(red) == sp.zeros(3, 1))
    CHECK.append(len({(tab[q], q[0]) for q in Qs}) == 72)
    return lab, ref, tab
def part1():
    lab, ref, tab = tables()
    T = '![' + ',\n  '.join('![' + ', '.join('![' + ', '.join('(%d, %d, %d, %d, %d)' % (*tab[(k, c, j)][0], *tab[(k, c, j)][1]) for j in range(4)) + ']' for c in range(3)) + ']' for k in range(6)) + ']'
    L = '![' + ', '.join('![' + ', '.join('(%d, %d, %d, %d)' % ref[(c, j)] for j in range(4)) + ']' for c in range(3)) + ']'
    alts = ['    | exact pin3_int_%d_%d hf0 hf1 hg' % (a, b) for a in range(6) for b in range(a + 1, 6)]
    alts += ['    | (rw [inter_comm]; exact pin3_int_%d_%d hf0 hf1 hg)' % (a, b) for a in range(6) for b in range(a + 1, 6)]
    s_ = open(os.path.join(HERE, 'area3_union_tiling.lean')).read()
    return s_.replace('{TAB}', T).replace('{LAB}', L).replace('{PININT}', '\n'.join(alts))
if __name__ == '__main__':
    open(os.path.join(LEAN, 'Area3Union.lean'), 'w').write(part1())
    print('tables: 72 exact identities and the injectivity of (reference, lattice vector, piece):', all(CHECK))
    print('FINAL ok' if all(CHECK) else 'FINAL FAIL')
