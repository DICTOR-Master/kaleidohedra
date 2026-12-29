"""Invariant bands on region 3 (a <= 1/4; t < D < 1/4 + t^2). With Claude (Anthropic)."""
import sys
sys.path.insert(0, '.')
from g8inv import *
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
inv = Inv()
na, nd = 240, 240
A = np.linspace(0.002, 0.25, na); Dq = np.linspace(0.0005, 0.9995, nd)   # D = t + q (U - t)
names = list(READ)
G = {k: np.full((nd, na), np.nan) for k in names}; AA = np.zeros((nd, na)); DD = np.zeros((nd, na))
for i, a in enumerate(A):
    t = abs(.5 - 2 * a); Uc = .25 + t * t
    for j, q in enumerate(Dq):
        D = t + q * (Uc - t); AA[j, i] = a; DD[j, i] = D
        r = inv.at(a, D)
        for k in names: G[k][j, i] = r[k]
meas = {}; chi = np.zeros((nd, na))
for k in names:
    v = np.array(READ[k]); scale = 1 if 'deg' in k else 1 / U
    m = v.mean() * scale; sd = max(v.std(ddof=1), 2.0 if 'deg' not in k else 0.5) * scale
    meas[k] = (m, sd); chi += ((G[k] - m) / sd) ** 2
    inb = np.abs(G[k] - m) <= 2 * sd
    print(f'{k:26s} read {m:.4f} +- {sd:.4f} (1 sd of one reading); model range on region {np.nanmin(G[k]):.4f} .. {np.nanmax(G[k]):.4f}; '
          f'within 2 sd on {inb.mean() * 100:.1f}% of the grid')
j, i = np.unravel_index(np.argmin(chi), chi.shape)
print(f'BEST (all invariants): a = {AA[j, i]:.4f}, D = {DD[j, i]:.4f} (t = {abs(.5 - 2 * AA[j, i]):.4f}, U = {.25 + (.5 - 2 * AA[j, i]) ** 2:.4f}), chi2 = {chi[j, i]:.2f} on {len(names)} invariants')
for k in names:
    m, sd = meas[k]; print(f'   {k:26s} model {G[k][j, i]:.4f} read {m:.4f} -> {(G[k][j, i] - m) / sd:+.2f} sd')
# leave-one-out and per-invariant best curves
for k in names:
    c2 = chi - ((G[k] - meas[k][0]) / meas[k][1]) ** 2; jj, ii = np.unravel_index(np.argmin(c2), c2.shape)
    print(f'without {k:26s}: a = {AA[jj, ii]:.4f}, D = {DD[jj, ii]:.4f}, chi2 {c2[jj, ii]:.2f}')
np.savez('out/inv_grid.npz', A=AA, D=DD, chi=chi, **{k.replace(' ', '_'): G[k] for k in names})
fig, ax = plt.subplots(figsize=(8, 7)); cols = plt.cm.tab10(np.arange(len(names)))
for c, k in zip(cols, names):
    m, sd = meas[k]
    ax.contourf(AA, DD, (np.abs(G[k] - m) <= 2 * sd).astype(float), levels=[0.5, 1.5], colors=[c], alpha=0.18)
    cs = ax.contour(AA, DD, G[k] - m, levels=[0], colors=[c], linewidths=1.5)
    ax.plot([], [], color=c, label=k)
ax.plot(A, np.abs(.5 - 2 * A), 'k-', lw=1); ax.plot(A, .25 + (.5 - 2 * A) ** 2, 'k-', lw=1)
ax.plot(AA[j, i], DD[j, i], 'k*', ms=14)
ax.set_xlabel('a'); ax.set_ylabel('D = h^2'); ax.legend(fontsize=7, loc='upper right'); ax.set_xlim(0, .25); ax.set_ylim(0, .55)
ax.set_title('Fig. 5 invariants on region 3: line = reading, band = 2 sd')
plt.savefig('out/inv_bands.png', dpi=90, bbox_inches='tight')
