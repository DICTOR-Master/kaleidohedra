# DICTO · dictospheres.com — keyed stackings entry: print the exact cell data as Lean (Face/Cell literals). With Claude (Anthropic).
# Coordinates in units of 1/24 of the frame. Metal: RD (window prev C, own A, next B) and TRD (prev B, next B), faces in cyclic order, neighbour vector nu (the face is the
# bisector of the atom 0 and nu), class 1 = RD in-plane, 2 = TRD in-plane, 3 = between layers; corner marks: 1 = dot (pole
# corner), 2 = the corner opposite the dot, 0 = none; edge marks on RD in-plane faces: the two edges with the larger rise.
import sys, os
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()): from metal_data import DATA
def q(r):
    r = Fr(r) * 24; assert r.denominator == 1
    return str(r.numerator)
def v(p): return f'⟨{q(p[0])}, {q(p[1])}, {q(p[2])}⟩'
def face(C, d, metal=True):
    P = [C[i] for i in d['idx']]; n = len(P)
    cls = {'rdIn': 1, 'trdIn': 2, 'btw': 3}[d['cls']]
    cm = [0] * n
    if 'dot' in d: cm[d['dot']] = 1; cm[(d['dot'] + 2) % 4] = 2
    em = [False] * n
    for e in d.get('edges', []): em[e] = True
    return (f"  {{ nu := {v(d['nu'])}\n    corners := [{', '.join(v(p) for p in P)}]\n"
            f"    cls := {cls}, cmarks := [{', '.join(map(str, cm))}], emarks := [{', '.join('true' if b else 'false' for b in em)}] }}")
for kind, name in (('RD', 'rd'), ('TRD', 'trd')):
    C, F = DATA[kind]
    print(f'/-- the {"rhombic" if kind == "RD" else "trapezo-rhombic"} dodecahedron ({"c" if kind == "RD" else "h"}): the cell of a site of a layer over A, '
          f'the layers below and above over {"C and B" if kind == "RD" else "B and B"}; faces in cyclic order -/')
    print(f'def {name} : Cell where\n  faces := [\n' + ',\n'.join(face(C, d) for d in F) + ']\n')
