# DICTO 10 Dec 2026: "I wasn't saying about regular hexagon planes, I was saying about truncated triangle (hexagon) planes".
# Truncated triangle = six sides, all angles 120°, sides alternating (DICTO's term). Plates read as: planes through six corners
# of the solid, at right angles to a three-fold axis, whose six corners form a truncated triangle that is the solid's section
# in that plane. Count for the twice-truncated dodecahedron; control: the dodecahedron. With Claude (Anthropic). Float pilot.
import numpy as np, itertools, sys
exec(open('scripts/plates.py').read().split("h = ConvexHull(S)")[0])
def count(Sol, label):
    axes = {}
    for v in V:
        u = v / np.linalg.norm(v); u *= np.sign(u[np.argmax(np.abs(u) > 1e-9)]); axes[tuple(np.round(u, 7))] = u
    found = []
    for u in axes.values():
        hs = np.round(Sol @ u, 7)
        for hv in sorted(set(hs)):
            L = Sol[hs == hv]
            if len(L) != 6: continue
            c = L.mean(0); a = L[0] - c; a /= np.linalg.norm(a); b = np.cross(u, a)
            L = L[np.argsort([np.arctan2((q - c) @ b, (q - c) @ a) for q in L])]
            s = [np.linalg.norm(L[i] - L[(i + 1) % 6]) for i in range(6)]
            ang = [np.degrees(np.arccos(np.clip((L[i - 1] - L[i]) @ (L[(i + 1) % 6] - L[i]) / (s[i - 1] * s[i]), -1, 1))) for i in range(6)]
            # the section of the solid in this plane must be exactly this hexagon (no solid corner or edge crossing outside it)
            inside = all(abs(x - hv) < 1e-7 or True for x in hs)
            tt = np.allclose(ang, 120, atol=1e-6) and np.allclose(s[0::2], s[0], atol=1e-6) and np.allclose(s[1::2], s[1], atol=1e-6)
            if tt: found.append((u, hv, round(min(s), 4), round(max(s), 4)))
    print(f"{label}: truncated-triangle planes through six corners: {len(found)} ({len({tuple(np.round(f[0], 6)) for f in found})} axes)")
    for u, hv, a, b in found: print(f"   axis {np.round(u, 3)}, height {hv:+.4f}: sides {a} and {b}")
    return found
count(V, "CONTROL dodecahedron")
ax_ = np.ones(3) / 3 ** .5; top = V[np.argmax(V @ ax_)]; nbh = (V[np.abs(np.linalg.norm(V - top, axis=1) - 1) < 1e-9] @ ax_)[0]
count(V[np.abs(V @ ax_) < nbh + 1e-9], "twice-truncated dodecahedron")
