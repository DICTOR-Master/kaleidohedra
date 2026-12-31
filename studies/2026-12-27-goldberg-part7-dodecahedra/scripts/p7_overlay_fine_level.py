"""Part VII (31 Dec 2026): Figure 14 at fine resolution (as p7_overlay_fine.py: float segments from the same draw() call, thin
antialiased red lines over the Lanczos-smoothed scan, x4) for a LEVEL third-view fit of p7_pictorial_level.py (tilt 0, heights =
front view; DICTO 31 Dec "the top and bottom point of goldbergs two projections match"). Nothing refitted: reads lvl_PANEL_MODEL_MODE.json.
Check: the float segments replayed through PIL width 2 give raster_lv's pixels; score recomputed. Use: p7_overlay_fine_level.py JSON OUT.png."""
import sys, os, json, numpy as np
JS, OUT = sys.argv[1], sys.argv[2]; sys.argv = [sys.argv[0], 'level']; sys.path.insert(0, os.getcwd())
SRCL = open('p7_pictorial_level.py').read(); exec(SRCL[:SRCL.index('for row in MYROWS:')])
K, SS, LW = 4, 4, 0.8; GREY, BLUE, RED = (150, 150, 150), (205, 205, 235), (220, 40, 40)
r = json.load(open(JS)); pname, mname = r['row'].split(':'); D, D0 = panel(pname); dt = edt(~D); H, W = D.shape
P = FAM[mname][0](tuple(r['shape'])); x = np.array(r['pose']); psi, k, ox, c = r['psi'], r['k'], r['ox'], r.get('c', 0.0)
Rr = raster_lv(D, P, x, psi, k, ox, c); sc = 0.5 * (dt[Rr].mean() + edt(~Rr)[D].mean())
print(f'SOURCE {JS}: saved {r["score"]:.4f} px, recomputed {sc:.4f} px', flush=True)
class Rec:
    def __init__(s): s.L = []
    def line(s, pts, fill=None, width=None): s.L.append((*pts[0], *pts[1]))
R, F = frames(x); T = third_frame(F, psi, 0.0); T = np.array([k * T[0], T[1] + c * T[2], T[2]]); FL = facelist(P)
ALL = []
for M, t in ((R, (x[6], x[7])), (F, (x[6], x[8])), (T, (ox, x[8]))):
    rc = Rec(); draw(rc, P, FL, M, x[5], np.array(t), False, 2); ALL += rc.L
ALL = np.array(ALL, float)
im = Image.new('L', (W, H), 0); dr = ImageDraw.Draw(im)
for s4 in ALL: dr.line([tuple(s4[:2]), tuple(s4[2:])], fill=255, width=2)
print(f'CHECK replay: {int(((np.array(im) > 0) != Rr).sum())} pixels differ of {int(Rr.sum())}', flush=True)
def up(mask): return np.clip(np.asarray(Image.fromarray((mask * 255).astype(np.uint8)).resize((W * K, H * K), Image.LANCZOS), float) / 255, 0, 1)[..., None]
img = np.full((H * K, W * K, 3), 255.0)
for mask, col in ((D0 & ~D, BLUE), (D, GREY)): a = up(mask); img = img * (1 - a) + np.array(col, float) * a
Z = K * SS; big = Image.new('L', (W * Z, H * Z), 0); dz = ImageDraw.Draw(big); wz = LW * Z
for s4 in ALL:
    p0 = (s4[:2] + 0.5) * Z - 0.5; p1 = (s4[2:] + 0.5) * Z - 0.5; dz.line([tuple(p0), tuple(p1)], fill=255, width=int(round(wz)))
    for p in (p0, p1): dz.ellipse([p[0] - wz / 2, p[1] - wz / 2, p[0] + wz / 2, p[1] + wz / 2], fill=255)
a = np.asarray(big.resize((W * K, H * K), Image.BOX), float)[..., None] / 255; img = img * (1 - a) + np.array(RED, float) * a
Image.fromarray(np.round(img).astype(np.uint8)).save(OUT, optimize=True); print(f'SAVED {OUT}', flush=True)
