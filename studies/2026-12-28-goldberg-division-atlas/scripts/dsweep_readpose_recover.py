# Drawing sweep (29 Dec 2026), recovery test for dsweep_readpose.read_pose (With Claude, Anthropic): project a model at random poses, take 10 of its corners as 'hand corners'
# (+ 1 px noise), check that read_pose finds a pose putting every hand corner within 2 px. Run from ~/scratch/dsweep.
import sys, os, numpy as np
sys.argv = [sys.argv[0]]  # no rows
S = 'studies/2026-12-28-goldberg-division-atlas/scripts/dsweep_readpose.py'
__file__ = os.path.abspath(S); src = open(S).read(); exec(compile(src[:src.index("os.makedirs('out_rp'")], S, 'exec'))
rng = np.random.default_rng(1)
for sym in ['10-XV', '10-XVIII', '10-XIV']:
    for flags in ('p', ''):
        V = np.unique(np.round(members(sym, flags)[0], 9), axis=0)
        for trial in range(2):
            y = np.r_[Rot.random(random_state=rng.integers(1e9)).as_rotvec(), np.log(60.0), 120, 140]
            X = proj(V, y); k = rng.permutation(len(V))[:10]; H = X[k] + rng.normal(0, 1, (10, 2))
            wh = (int(X[:, 0].max() + 20), int(X[:, 1].max() + 20))
            out = read_pose(V, H, wh)
            m, md, yb = out[0]; d = np.linalg.norm(H[:, None] - proj(V, yb)[None], axis=2).min(1)
            print(f'{sym} flags "{flags}" trial {trial}: best {m}/10 within {TOL} px, max {d.max():.2f} px, {len(out)} poses', flush=True)
