"""Exact single-corner surround search (gxcorner.py) for the grid survivors that pass the exact edge test.
Usage: python3 corners.py NAME [CORNER] [CAP]      NAME from SHAPES below; CORNER in u+, v+, w+ (default all three).
Corners p and -p need not both be searched: the germ at -p is the point reflection of the germ at p, and the octahedron
is centrally symmetric, so a surround of one gives a mirror surround of the other with copies of the same solid."""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction as F
from mq import MQ
import gxcorner as X

def euclid(nm, p):
    a, b, c = [F(x, 2) for x in p]
    if nm == 'cubic': return (MQ.rat(a), MQ.rat(b), MQ.rat(c))
    if nm.startswith('hex'):
        cc = {'hex 1': 1, 'hex 8/3': F(8, 3), 'hex 3/2': F(3, 2), 'hex 3': 3, 'hex 3/4': F(3, 4)}[nm]
        return (MQ.rat(a + b / 2), MQ.sqrt(F(3, 4)) * b, MQ.sqrt(cc) * c)
    if nm.startswith('tet'):
        cc = {'tet 2': 2, 'tet 1/2': F(1, 2), 'tet 3': 3}[nm]
        return (MQ.rat(a), MQ.rat(b), MQ.sqrt(cc) * c)
    if nm == 'ortho 1 2 3': return (MQ.rat(a), MQ.sqrt(2) * b, MQ.sqrt(3) * c)
    raise KeyError(nm)

# representatives printed by gridexact.py (lattice U = 2u, 2v, 2w)
SHAPES = {
    'V90': ('cubic', [[0, 0, 2], [2, 2, 0], [2, -2, 0]]),        # control: 8-V at 90 deg (four tetrapaks), fills space
    'V60': ('cubic', [[-1, -1, -2], [-1, -1, 0], [-1, 1, 0]]),   # control: 8-V at 60 deg (yangma solid 2-1), fills space
    'X':  ('cubic', [[1, -3, 1], [1, 1, -3], [1, 1, 1]]),        # sporadic H2(pi/4); DICTO's last shape
    'T0': ('cubic', [[0, 2, 4], [4, -2, 0], [4, 2, 0]]),         # sporadic T0
    'G1': ('cubic', [[2, 0, -4], [2, 0, 0], [2, 4, -4]]),
    'G2': ('cubic', [[0, 2, -1], [2, -2, -3], [2, 0, 3]]),
    'G3': ('cubic', [[2, -2, -1], [2, 4, -3], [4, 0, 1]]),
    'G4': ('cubic', [[2, 0, -3], [4, -4, 3], [4, 2, -1]]),
    'G5': ('cubic', [[0, 1, -1], [0, 1, 3], [2, -1, -1]]),
    'G6': ('cubic', [[0, 1, -1], [2, -3, 1], [4, -3, 3]]),
    'G7': ('hex 1', [[0, 2, 1], [2, -2, 1], [4, 2, -1]]),
    'G8': ('hex 1', [[2, -2, -1], [2, 2, -3], [4, 2, 1]]),
    'G9': ('hex 3', [[2, -2, -1], [2, -2, 3], [2, 2, -1]]),
    'G10': ('hex 3', [[0, 3, -1], [2, -3, -1], [2, 3, -1]]),
    'G11': ('tet 1/2', [[2, -3, -3], [2, -1, 3], [2, 1, 1]]),
}

def build(name):
    nm, U = SHAPES[name]
    u, v, w = [euclid(nm, p) for p in U]
    C, faces = X.octa(u, v, w)
    G, angles = X.germs_of(C, faces)
    return C, faces, G, angles

if __name__ == '__main__':
    name = sys.argv[1]; which = sys.argv[2].split(',') if len(sys.argv) > 2 and sys.argv[2] != 'all' else ['u+', 'v+', 'w+']
    cap = int(sys.argv[3]) if len(sys.argv) > 3 else 20000
    C, faces, G, angles = build(name)
    print(name, SHAPES[name], '| dihedral angles (deg):', sorted(round(a.v * 180 / 3.141592653589793, 4) for a in angles))
    for p in which:
        t0 = time.time()
        out = X.search(G, angles, [X.start_piece(G[p])], cap=cap, keep=False)
        print('  corner', p, 'solid angle (deg) %.4f' % (X.solid_angle(G[p], angles) * 180 / 3.141592653589793),
              'dihedrals', sorted(round(angles[e[3]].v * 180 / 3.141592653589793, 3) for e in G[p]['edges']),
              '| status', out['status'], 'states', out['states'], 'complete', len(out['complete']), 'flex', len(out['flex']),
              'dead(gap,overlap)', out['dead_gap'], out['dead_overlap'], '| %.1fs' % (time.time() - t0), flush=True)
