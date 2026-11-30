# Root cause of "Kuo #90 -> C60 (reverse) straws 1.0% short" (30 Nov 2026; with Claude (Anthropic)).
# Independent volume of each straw: random points in the shell between start and end solids; for each point x find the time lam*
# where the growing solid first contains it (bisection; the solids are nested) and the face k that reaches it (largest A_k(lam*).x).
# Compare per-face Monte Carlo volume with the lofted straw volume of hs_page_data.py. Usage: CORE=GPc_1_1 DIE=90 RHO=0.7 SWAP=1
import os, sys, numpy as np
os.environ.setdefault('GRIDN', '61'); os.environ['OUT'] = '/tmp/diag_page.json'
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hs_page_data.py')).read()
cut_at = src.index('names_ = json.load')
exec(compile(src[:cut_at], 'hs_page_data', 'exec'))
loft_vol = []
for k in range(NF):
    V, T = loft(F, k, 0.0); loft_vol.append(np.einsum('ij,ij->i', V[T[:, 0]], np.cross(V[T[:, 1]], V[T[:, 2]])).sum() / 6)
loft_vol = np.array(loft_vol)
inside = lambda lam, X: ((((1 - lam) * a0 + lam * a1) @ X.T) <= 1 + 1e-12).all(0)
P1 = F[-1][0]; lo, hi = P1.min(0), P1.max(0)
rng = np.random.default_rng(1); N = 200000
X = rng.uniform(lo, hi, (N, 3)); X = X[inside(1.0, X) & ~inside(0.0, X)]
boxvol = np.prod(hi - lo); shell_mc = len(X) / N * boxvol
a, b = np.zeros(len(X)), np.ones(len(X))
for _ in range(40):
    m = (a + b) / 2; ins = inside_each = ((((1 - m)[:, None, None] * a0[None] + m[:, None, None] * a1[None]) @ X[:, :, None])[:, :, 0] <= 1 + 1e-12).all(1)
    b = np.where(ins, m, b); a = np.where(ins, a, m)
lam = b; Aat = (1 - lam)[:, None, None] * a0[None] + lam[:, None, None] * a1[None]
k = np.argmax((Aat @ X[:, :, None])[:, :, 0], axis=1)
mc_vol = np.bincount(k, minlength=NF) / N * boxvol
print(f"shell: exact {shell:.6f}, Monte Carlo {shell_mc:.6f}; lofted straws total {loft_vol.sum():.6f} ({100 * (loft_vol.sum() / shell - 1):+.2f}%)")
d = loft_vol - mc_vol; se = np.sqrt(np.bincount(k, minlength=NF)) / N * boxvol
order = np.argsort(d)
for i in order[:6]:
    print(f"face {i:2d}: lofted {loft_vol[i]:.5f}  MC {mc_vol[i]:.5f} +- {se[i]:.5f}  diff {d[i]:+.5f}  (start face area {'0' if len(F[0][1][i]) < 3 else 'ok'}, vertices start {len(F[0][1][i])} end {len(F[-1][1][i])})")
print(f"faces short by more than 3 sigma: {int((d < -3 * se).sum())}; long by more than 3 sigma: {int((d > 3 * se).sum())}")
print("FINAL ok" if abs(shell_mc / shell - 1) < 0.01 else "FINAL FAIL (Monte Carlo shell does not match)")
