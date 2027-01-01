"""Distinct distances from the centre O among the corners of whole shell n, for the five Johnson deltahedra (builds of #126,
deltahedra paper Section 6), extended to n = NMAX.  Exact: |X - O|^2 is an element of the solid's number field; it is written in
the field's monomial basis with whole-number coordinates (common denominator cleared), so two distances are equal exactly when
their coordinate vectors are equal.  Also writes the Gram matrices (per cone class) in that basis, for the structure analysis.
Usage: python3 terms.py <deltahedra study dir> <out.json> [NMAX]
Study 2027-01-01-heptahedra-distance-formulas (DICTO; with Claude, Anthropic)."""
import sys, json, itertools, time
from fractions import Fraction as Fr
from math import lcm
import numpy as np

STUDY, OUT = sys.argv[1], sys.argv[2]
NMAX = int(sys.argv[3]) if len(sys.argv) > 3 else 80
sys.path.insert(0, STUDY + '/scripts')
import solids as SOL
from field import sub, dot

G = json.load(open(STUDY + '/results/geometry.json'))
T0 = time.time()
O10 = [(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)]


def comps(d):
    return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]


def shell_u(n):
    """corners of whole shell n in one cone, as triples u (point O + sum (u_i/3)(X_i - O)); as counts.py of the 29 Dec study"""
    S = set()
    for a in comps(n):
        for o in O10:
            S.add((2 * a[0] + o[0], 2 * a[1] + o[1], 2 * a[2] + o[2]))
    if n >= 1:
        for m in comps(n - 1):
            for o in O10:
                S.add((2 * m[0] + 2 - o[0], 2 * m[1] + 2 - o[1], 2 * m[2] + 2 - o[2]))
    return np.array(sorted(S), dtype=np.int64)


def vec(F, el):
    return [el.d.get(b, Fr(0)) for b in F.basis]


MAKERS = [SOL.triangular_bipyramid, SOL.pentagonal_bipyramid, SOL.snub_disphenoid, SOL.triaugmented_triangular_prism,
          SOL.gyroelongated_square_bipyramid]
out = {'_nmax': NMAX}
for make in MAKERS:
    sd = make()
    F, V, name = sd['F'], sd['V'], sd['name']
    faces = [tuple(f) for f in G[name]['faces']]
    O = tuple(sum((v[i] for v in V), F.const(0)) * Fr(1, len(V)) for i in range(3))
    grams = {}
    for f in faces:
        d = [sub(V[i], O) for i in sorted(f)]
        best = None
        for pm in itertools.permutations(range(3)):
            Gm = tuple(dot(d[pm[i]], d[pm[j]]) for i in range(3) for j in range(i, 3))
            k = tuple(repr(g) for g in Gm)
            if best is None or k < best[0]:
                best = (k, Gm)
        grams[best[0]] = best[1]
    # |X-O|^2 = (1/9) u^T Gram u ; coordinates in the basis, times L
    gl = list(grams.values())
    allfr = [c for Gm in gl for g in Gm for c in vec(F, g)]
    L = lcm(*[c.denominator for c in allfr])
    # forms[class][basis] = integer coefficients (g11, g12, g13, g22, g23, g33) * L
    forms = [[[int(vec(F, g)[b] * L) for g in Gm] for b in range(F.dim)] for Gm in gl]
    dist = []
    for n in range(NMAX + 1):
        U = shell_u(n)
        u1, u2, u3 = U[:, 0], U[:, 1], U[:, 2]
        mons = [u1 * u1, 2 * u1 * u2, 2 * u1 * u3, u2 * u2, 2 * u2 * u3, u3 * u3]
        rows = []
        for fm in forms:
            cols = [sum(c * m for c, m in zip(fb, mons)) for fb in fm]
            rows.append(np.stack(cols, axis=1))
        A = np.concatenate(rows, axis=0)
        assert np.abs(A).max() < 2 ** 62
        dist.append(int(np.unique(A, axis=0).shape[0]))
    ctl = G[name]['distinct_distances_per_whole_shell']
    ok = dist[:len(ctl)] == ctl
    out[name] = dict(field_basis=[str(b) for b in F.basis], field_generators=F.names, denominator=L,
                     gram_classes=len(gl), gram_forms_times_L=forms, distances=dist, control_29dec_terms_equal=ok)
    print(name, 'classes', len(gl), 'dim', F.dim, 'L', L, 'control 0..24', 'ok' if ok else 'FAIL', '%.1fs' % (time.time() - T0), flush=True)
    print('  ', dist, flush=True)
out['_final'] = 'ok' if all(out[k]['control_29dec_terms_equal'] for k in out if not k.startswith('_')) else 'FAIL'
json.dump(out, open(OUT, 'w'), indent=1)
print('FINAL', out['_final'])
