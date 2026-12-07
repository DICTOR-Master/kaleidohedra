# Belts of the golden zonohedra (Fable review item 11b): a zonohedron is a parallelohedron (tiles by translations) iff every belt has 4 or 6
# faces (Venkov 1954; McMullen 1980). Belt of zone g = faces containing an edge parallel to g. With Claude (Anthropic). Float.
import numpy as np
exec(open('place.py').read().split("TYPE = {")[0])
def belts(Z):
    V, F = zonotope(Z); out = []
    for g in Z:
        g = g / np.linalg.norm(g); out.append(sum(1 for n, c, k in F if abs(n @ g) < 1e-7))
    return out
ok = True
for name, Z in (('CONTROL RD', [unit(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]),
                ('CONTROL truncated octahedron', [unit(v) for v in ([1, 1, 0], [1, -1, 0], [1, 0, 1], [1, 0, -1], [0, 1, 1], [0, 1, -1])]),
                ('DICTO skewed RD', D4), ('DICTO skewed ED #16', D4 + [E16]), ('DICTO skewed ED #18', D4 + [E18])):
    b = belts(Z); t = all(x in (4, 6) for x in b); print(f'{name}: belts {b} -> ' + ('parallelohedron (tiles by translations)' if t else 'NOT a parallelohedron'))
    if name.startswith('CONTROL'): ok &= t
print('FINAL ok' if ok else 'FINAL FAIL')
