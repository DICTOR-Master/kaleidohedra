# Switch the exact arithmetic of geom.py (copied unchanged from studies/2026-11-21-rt-pyramids-sat) from Z[phi] to Z[sqrt2].
# Numbers are int pairs (a, b) = a + b*sqrt2. Import this module BEFORE tsat/msat when the ring is sqrt2: it patches geom's
# globals, which geom's own functions (zdot, zcross, pair_axes, ...) look up at call time.  With Claude (Anthropic).
import numpy as np, geom
R2 = 2**.5
def zmul(x, y): return np.stack([x[..., 0]*y[..., 0] + 2*x[..., 1]*y[..., 1], x[..., 0]*y[..., 1] + x[..., 1]*y[..., 0]], -1)
def zsign(x):
    a, b = x[..., 0], x[..., 1]
    return np.where(a*a > 2*b*b, np.sign(a), np.sign(b))     # a + b sqrt2: |a| > |b| sqrt2 decides by a, else by b (0 only if a = b = 0)
def zf(x): return x[..., 0] + x[..., 1]*R2
def use_sqrt2():
    geom.zmul, geom.zsign, geom.zf, geom.PHI = zmul, zsign, zf, R2
