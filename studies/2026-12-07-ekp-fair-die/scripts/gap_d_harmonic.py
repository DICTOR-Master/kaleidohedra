# The gap (d) space itself (DICTO 7 Dec 2026: "maybe the space itself is an expression of something valuable"; "harmonic and spherical
# sonar"). With Claude (Anthropic). Float. Space G = hull(Sunstar) minus D0 (both convex, star-shaped about O).
# (1) volume; (2) harmonic fingerprint of the angular mass m(u) = (r_H^3 - r_D^3)/3 (int m dOmega = volume): split into the part
#     invariant under the full icosahedral group (average over its 120 elements) and the rest (the cubic part, Th only), with power
#     per degree l of real spherical harmonics; (3) sonar: the echo delay r_H(u) - r_D(u) (thickness of the space along each ray)
#     and its maxima/minima directions; maps to ../figures/gap_d_harmonic.png.
import itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.special import sph_harm_y
src = open('gap_d_seed.py').read(); exec(src.split('hits = 0')[0])
hD = ConvexHull(D0); DnE, DhE = hD.equations[:, :3], -hD.equations[:, 3]
rad = lambda U, n, h: np.min(np.where(U @ n.T > 1e-12, h / np.maximum(U @ n.T, 1e-12), np.inf), axis=1)
# icosahedral group: closure of a 5-fold turn about a face normal of D0, the coordinate 2-fold turns and -I
def rot(ax, a):
    ax = ax / np.linalg.norm(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
G = [np.eye(3)]; gens = [rot(DnE[0], 2 * np.pi / 5), np.diag([1, -1, -1]), np.diag([-1, 1, -1]), -np.eye(3)]
while True:
    new = [g @ h for g in G for h in gens if not any(np.allclose(g @ h, k) for k in G)]
    uniq = []
    for m in new:
        if not any(np.allclose(m, k) for k in uniq): uniq.append(m)
    if not uniq: break
    G += uniq
assert len(G) == 120, len(G)
assert all(np.allclose(np.sort(np.round(D0 @ g.T, 6), axis=0), np.sort(np.round(D0, 6), axis=0)) for g in G[:10])
# quadrature: Gauss-Legendre in cos(theta) x uniform in azimuth
nt, nphi = 160, 320
x, w = np.polynomial.legendre.leggauss(nt); az = np.arange(nphi) * 2 * np.pi / nphi
TH, AZ = np.meshgrid(np.arccos(x), az, indexing='ij'); W = np.outer(w, np.full(nphi, 2 * np.pi / nphi))
U = np.stack([np.sin(TH) * np.cos(AZ), np.sin(TH) * np.sin(AZ), np.cos(TH)], -1).reshape(-1, 3); Wf = W.ravel()
rH, rD = rad(U, Hn, Hh), rad(U, DnE, DhE)
m = (rH ** 3 - rD ** 3) / 3
vol = (Wf * m).sum(); vH, vD = ConvexHull(np.vstack(sun)).volume, hD.volume
print(f'volume of the space {vol:.6f} (hull {vH:.6f} - D0 {vD:.6f} = {vH - vD:.6f}); share of hull {vol / vH:.4f}')
mI = np.mean([(rad(U @ g, Hn, Hh) ** 3 - rD ** 3) / 3 for g in G], axis=0)          # icosahedral average (rD is invariant)
mC = m - mI
nrm = lambda f: np.sqrt((Wf * f * f).sum())
print(f'harmonic split of the angular mass: icosahedral part {nrm(mI) ** 2 / nrm(m) ** 2:.4f} of the power, cubic part {nrm(mC) ** 2 / nrm(m) ** 2:.4f}')
def spec(f, L=16):
    out = []
    for l in range(L + 1):
        p = 0.0
        for mm in range(-l, l + 1):
            Y = sph_harm_y(l, mm, TH.ravel(), AZ.ravel()); p += abs((Wf * f * np.conj(Y)).sum()) ** 2
        out.append(p)
    return np.array(out)
sI, sC = spec(mI), spec(mC); tot = sI.sum() + sC.sum()
print('power by degree l (share of total): l: icosahedral / cubic')
for l in range(17):
    if sI[l] / tot > 1e-5 or sC[l] / tot > 1e-5: print(f'  l={l:2d}: {sI[l] / tot:.5f} / {sC[l] / tot:.5f}')
t = (rH - rD); k1, k0 = np.argmax(t), np.argmin(t)
print(f'sonar (echo delay = thickness along a ray): max {t[k1]:.6f} towards {np.round(U[k1], 4)}, min {t[k0]:.6f} towards {np.round(U[k0], 4)}')
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
fig, axs = plt.subplots(1, 3, figsize=(15, 4.2), subplot_kw={'projection': 'mollweide'})
for a, f, ttl in zip(axs, [t, mI, mC], ['sonar: thickness of the space along each ray', 'icosahedral part of the mass', 'cubic part of the mass']):
    F = f.reshape(nt, nphi); im = a.pcolormesh(AZ - np.pi, np.pi / 2 - TH, F, shading='auto', cmap='cividis' if 'cubic' not in ttl else 'RdBu_r')
    a.set_title(ttl, fontsize=10); a.set_xticklabels([]); a.set_yticklabels([]); fig.colorbar(im, ax=a, orientation='horizontal', fraction=0.05, pad=0.04)
fig.suptitle('The space between D0 and the Sunstar\'s hull (gap (d) of the stellation cycle)  ·  DICTO', fontsize=11)
import os; os.makedirs('../figures', exist_ok=True); fig.savefig('../figures/gap_d_harmonic.png', dpi=110, bbox_inches='tight')
ok = abs(vol - (vH - vD)) < 1e-3 * vH and abs((Wf).sum() - 4 * np.pi) < 1e-9
print('FINAL ok' if ok else 'FINAL FAIL (quadrature/volume check)')
