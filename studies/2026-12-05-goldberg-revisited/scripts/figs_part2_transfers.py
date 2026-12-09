# Part II figure: the transfers. Row 1 (Proposition 3; Goldberg 1977 §4 and §7): the half of the rhombohedron with edges
# (-1,1,1), (1,-1,1), (1,1,-1) cut into three 6-VII parts by Goldberg's half-planes; one part; its mirror image, which is 6-XIII
# exactly (Lean: goldberg6XIII_eq, the mirror y = z); and 6-XIII's twelve copies in the 16-faced cell. Row 2 (ours): 6-XX; 6-XX-0 at stretch 2, our reconstruction, the
# image of 6-XX under diag(1, 2, 1); one period of the 6-XX tiling (8 copies) and its stretched image, which is a tiling by
# congruent copies of 6-XX-0. The 6-VII part is the hull of the corners of goldberg6VII in the Lean statement file. Exact checks:
# those corners at r, s = 3, 1 are the study's piece; the three parts fill the half rhombohedron; the mirror y = z maps the
# part onto 6-XIII as a point set; the twelve copies fill the 16-faced cell;
# the stretch of 6-XX and of its eight period copies equals 6-XX-0 at 2 and its certificate; both certificates pass.
# With Claude (Anthropic).
# Usage: figs_part2_transfers.py OUT.png
import sys
from figs_part2_common import *
from pentahedra import verify_certificate
OUT = sys.argv[1]
ok = True; cells = []
# --- row 1: 6-VII of the rhombohedron r, s = -1, 1, its mirror image = 6-XIII
def lean7(r, s):
    """the corners of goldberg6VII r s in the Lean statement file (half-planes through the edges at the 3-fold vertex)"""
    r, s = Fr(r), Fr(s)
    return [(0, 0, 0), (s, r, s), (r, s, s), (r + s / 2, r / 2 + s, 3 * s / 2), (r / 2 + s, r + s / 2, 3 * s / 2),
            (r + s / 2, r / 4 + 5 * s / 4, r / 4 + 5 * s / 4), (r / 4 + 5 * s / 4, r + s / 2, r / 4 + 5 * s / 4), (r / 2 + s, r / 2 + s, r / 2 + s)]
good = set(Piece(lean7(3, 1)).pts) == set(piece('6-VII', (3, 1)).pts)          # the Lean corners are the study's piece at 3, 1
P7 = Piece(lean7(-1, 1)); parts = [P7, mapP(H6.CYC, P7), mapP(H6.CYC * H6.CYC, P7)]
half = hullP(from_halfspaces([(Fv(n), F(c)) for n, c in H6.H_halfrh(-1, 1)]))
good &= fills(half, parts) and H6.ftype(P7)['E'] == 12
P13 = piece('6-XIII', ())
SWYZ = Aff([[1, 0, 0], [0, 0, 1], [0, 1, 0]], (0, 0, 0))                      # the mirror y = z
mir = set(mapP(SWYZ, P7).pts) == set(P13.pts)
good &= mir
cs = congruences(P7, P13, H6.I3)
print('6-VII(-1,1) (Lean corners) parts fill the half rhombohedron:', fills(half, parts), H6.ftype(P7), '; mirror y = z image = 6-XIII:', mir, '; congruence signs', cs)
C13 = cert('6-XIII', ()); name, cpts, idx, n = C13['containers'][0]; cell16 = hullP(cpts); in12 = [C13['pieces'][i] for i in idx]
good &= fills(cell16, in12) and n == 12
ok &= good
V = [npts(q) for q in parts]; R = view((0.75, -0.55, 0.45)); c0 = npts(half).mean(0)
lim = np.abs(((np.vstack(V) - c0) @ R.T)[:, :2]).max() * 1.15
cells.append((render([(v, PAL[i]) for i, v in enumerate(explode(V, 0.35, c0))], R, lim, c0), 'half rhombohedron', 'edges (−1,1,1), (1,−1,1), (1,1,−1);\n3 parts of 6-VII, pulled apart'))
cells.append((render([(V[0], PAL[0])], R, lim * 0.8, V[0].mean(0)), '6-VII part', 'r, s = −1, 1'))
V13 = npts(P13); Sm = np.array([[1, 0, 0], [0, 0, 1], [0, 1, 0]], float); Fx = np.diag([-1.0, 1.0, 1.0])
R13 = Fx @ R @ Sm                                    # a rotation: draws 6-XIII as the left-right mirror of the 6-VII panel
cells.append((render([(V13, PAL[1])], R13, lim * 0.8, V13.mean(0)), 'its mirror image in y = z', 'is 6-XIII exactly'))
Vc = [npts(q) for q in in12]; cc = npts(cell16).mean(0); Rc = view((0.75, -0.55, 0.35))
cells.append((render([(v, PAL[i % len(PAL)]) for i, v in enumerate(explode(Vc, 0.5, cc))], Rc, None or np.abs(((np.vstack(explode(Vc, 0.5, cc)) - cc) @ Rc.T)[:, :2]).max() * 1.05, cc),
              '12 copies of 6-XIII', 'make the 16-faced cell (pulled apart)'))
# --- row 2: 6-XX and its stretch 6-XX-0 (ours)
P20 = piece('6-XX', ()); S2 = Aff([[1, 0, 0], [0, 2, 0], [0, 0, 1]], (0, 0, 0))
P200 = piece('6-XX-0', (2,))
g2 = set(mapP(S2, P20).pts) == set(P200.pts)
C20 = cert('6-XX', ()); C200 = cert('6-XX-0', (2,))
v1 = verify_certificate(C20['ref'], C20['pieces'], C20['lattice'], C20['G'], C20['containers'])['ok']
v2 = verify_certificate(C200['ref'], C200['pieces'], C200['lattice'], C200['G'], C200['containers'])['ok']
g2 &= v1 and v2 and all(set(mapP(S2, a).pts) == set(b.pts) for a, b in zip(C20['pieces'], C200['pieces']))
print('6-XX stretched by diag(1,2,1) = 6-XX-0(2):', g2, '; certificates', v1, v2); ok &= g2
Rx = best_view(npts(P200))
pp = [npts(P20), npts(P200)]; lp = max(np.abs(((v - v.mean(0)) @ Rx.T)[:, :2]).max() for v in pp) * 1.2
for Vp, t1, t2, col in ((pp[0], '6-XX', 'Sommerville No. 2 + No. 4', PAL[0]), (pp[1], '6-XX-0 at λ = 2 (ours)', 'the stretch of 6-XX by diag(1, 2, 1)', PAL[2])):
    cells.append((render([(Vp, col)], Rx, lp, Vp.mean(0)), t1, t2))
exs = []
for C in (C20, C200):
    Vs = [npts(q) for q in C['pieces']]; c0 = np.vstack(Vs).mean(0); exs.append((explode(Vs, 0.6, c0), c0))
le = max(np.abs(((np.vstack(e) - c0) @ Rx.T)[:, :2]).max() for e, c0 in exs) * 1.05
for (ex, c0), t1, t2 in zip(exs, ('6-XX: one period', 'stretched by diag(1, 2, 1) (ours)'), ('8 copies (Sommerville No. 1 honeycomb)', '8 copies of 6-XX-0; a tiling again')):
    cells.append((render([(v, PAL[i]) for i, v in enumerate(ex)], Rx, le, c0), t1, t2))
sheet(cells, 4, 'Transfers: 6-XIII as a mirror image of a 6-VII part; 6-XX-0 (ours) as the stretch of 6-XX', cell=330, out=OUT, titlesz=21)
print('FINAL ok' if ok else 'FINAL FAIL')
