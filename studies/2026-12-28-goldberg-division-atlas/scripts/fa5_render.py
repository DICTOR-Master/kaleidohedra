"""Fable area 5: picture of 1/6 of 16-I (the cone over a cube face) for the comparison with Goldberg's 10-VI drawing
(Structural Topology 7, p. 42). Floats for the picture only. With Claude (Anthropic)."""
import pickle, numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
F = pickle.load(open('fa5_part6.pkl', 'rb')); F = [np.array([[float(x) for x in v] for v in f]) for f in F]
c = np.mean(np.vstack(F), axis=0)
def draw(ax, view, up, title):
    view = np.array(view, float); view /= np.linalg.norm(view); up = np.array(up, float)
    ex = np.cross(up, view); ex /= np.linalg.norm(ex); ey = np.cross(view, ex); E = {}
    for f in F:
        n = np.cross(f[1] - f[0], f[2] - f[0]); n = n if n @ (f[0] - c) > 0 else -n; vis = n @ view > 1e-9
        for i in range(len(f)):
            k = tuple(sorted((tuple(np.round(f[i], 9)), tuple(np.round(f[(i + 1) % len(f)], 9))))); E[k] = E.get(k, False) or vis
    for (a, b), vis in E.items():
        a, b = np.array(a), np.array(b); ax.plot([a @ ex, b @ ex], [a @ ey, b @ ey], 'k-' if vis else 'k--', lw=1.6 if vis else 0.8)
    ax.set_aspect('equal'); ax.axis('off'); ax.set_title(title, fontsize=9)
fig, A = plt.subplots(1, 2, figsize=(11, 4))
draw(A[0], (-0.3, 1, -1), (-1, 0, 0), 'our 1/6 of 16-I: centre of 16-I down, seen across the long edge')
draw(A[1], (-0.3, 1, 1), (-1, 0, 0), 'the same, turned a quarter about the axis')
plt.tight_layout(); plt.savefig('fa5_render.png', dpi=75)
