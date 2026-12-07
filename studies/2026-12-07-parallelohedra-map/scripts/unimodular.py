# Does a zonohedron tile space by translations? Classical test (Shephard; McMullen): its zone vectors must form a unimodular system,
# i.e. the nonzero |det| of all triples are equal (after scaling the vectors to the edges used). With Claude (Anthropic). Float.
import itertools, numpy as np
exec(open('place.py').read().split("TYPE = {")[0])
def dets(Z):
    return sorted({round(abs(np.linalg.det(np.array(t))), 6) for t in itertools.combinations(Z, 3)} - {0.0})
for name, Z in (('CONTROL RD', [unit(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]),
                ('CONTROL truncated octahedron', [unit(v) for v in ([1, 1, 0], [1, -1, 0], [1, 0, 1], [1, 0, -1], [0, 1, 1], [0, 1, -1])]),
                ('DICTO skewed RD', D4), ('DICTO skewed ED #16', D4 + [E16]), ('DICTO skewed ED #18', D4 + [E18])):
    d = dets(Z); print(f'{name}: distinct nonzero triple volumes {d} -> ' + ('UNIMODULAR (tiles by translations)' if len(d) == 1 else 'not unimodular (no translation tiling)'))
print('FINAL ok' if len(dets([unit(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])])) == 1 else 'FINAL FAIL')
