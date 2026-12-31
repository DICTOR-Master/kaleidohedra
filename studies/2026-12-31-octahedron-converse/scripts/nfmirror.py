"""Control: run nfcorner.py's search on the MIRROR image (z -> -z) of the octahedron built from NAME.json.  For
ctl_g3_24 the frame of nfcorner.py is the mirror of tetcorners.py's, so the mirrored run should repeat tetcorners.py's
state counts (226, 2473, 489 at u+, v+, w+) exactly.   Usage: python3 nfmirror.py NAME [CORNERS]"""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nfcorner as N, gxcorner as X
nm = sys.argv[1]
corners = sys.argv[2].split(',') if len(sys.argv) > 2 else ['u+', 'v+', 'w+']
info, el = N.load(nm)
u, v, w = N.octa(el)
mir = lambda t: (t[0], t[1], -t[2])
N.KNOWN[:] = [mir(k) for k in N.KNOWN]
C, faces = X.octa(mir(u), mir(v), mir(w))
G, angles = X.germs_of(C, faces)
for p in corners:
    t0 = time.time(); o = N.search(G, angles, [X.start_piece(G[p])], cap=200000)
    print('[%s mirrored] %s status %s states %d complete %d flex %d | %.1fs' % (nm, p, o['status'], o['states'],
          len(o['complete']), len(o['flex']), time.time() - t0), flush=True)
