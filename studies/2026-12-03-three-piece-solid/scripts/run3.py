# Usage: run3.py KIND 'l1;l2;l3' TIMEOUT OUTPREFIX   (li: module coordinates; k = 3, so all apex classes; R2 unused)
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kinds3, tsat
tsat.kind_data = kinds3.geom.kind_data
if sys.argv[1] == 'INFO':
    for k in ('HEPTA', 'THREE', 'BODY'):
        E, T = kinds3.geom.kind_data(k)
        print(k, 'vertices', len(T[0]), 'orientations', len(T), 'module basis', [list(E[i, :, 0]) for i in range(3)])
        P = kinds3.geom.Piece(T[0], E); v6 = tsat.exact_volume6(P); print('  6*volume', v6.tolist())
    sys.exit()
lat = [[int(x) for x in v.split(',')] for v in sys.argv[2].split(';')]
tsat.solve(sys.argv[1], lat, 0, float(sys.argv[3]), sys.argv[4])
