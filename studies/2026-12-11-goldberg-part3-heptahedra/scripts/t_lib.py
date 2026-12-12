# shared helpers for the pentagon tiling pilots (from t2_explore.py, 12 Dec 2026; with Claude (Anthropic))
import numpy as np
from shapely.geometry import Polygon, Point
from shapely.ops import unary_union
DIAG = False
inv = lambda g: (g[0].T, -g[0].T @ g[1])
def iso_pts(p0, p1, q0, q1, refl):
    """isometry sending p0 -> q0, p1 -> q1 (|p1 - p0| = |q1 - q0|); refl: orientation-reversing"""
    da, db = p1 - p0, q1 - q0
    ta, tb = np.arctan2(da[1], da[0]), np.arctan2(db[1], db[0])
    if not refl: t = tb - ta; R = np.array([[np.cos(t), -np.sin(t)], [np.sin(t), np.cos(t)]])
    else: t = tb + ta; R = np.array([[np.cos(t), np.sin(t)], [np.sin(t), -np.cos(t)]])
    return R, q0 - R @ p0
def sat_overlap(Q1, Q2, eps=1e-7):
    """convex polygons overlap in area exactly when no edge line of either separates them (projections overlap by more than eps)"""
    for Q in (Q1, Q2):
        for i in range(len(Q)):
            e = Q[(i + 1) % len(Q)] - Q[i]; n = np.array([-e[1], e[0]]) / np.linalg.norm(e)
            p1, p2 = Q1 @ n, Q2 @ n
            if min(p1.max(), p2.max()) - max(p1.min(), p2.min()) <= eps: return False
    return True
def test_gens(P, gens, R0=7.0):
    """grow copies; a copy is the same as a placed one when its corners coincide (distance 1e-6), not by rounded keys"""
    poly = Polygon(P); cen = P.mean(0); placedP = [P.copy()]; placed = [poly]; frontier = [(np.eye(2), np.zeros(2))]
    while frontier:
        nf = []
        for (R, t) in frontier:
            for (Rg, tg) in gens:
                R2, t2 = R @ Rg, R @ tg + t
                if np.linalg.norm(R2 @ cen + t2 - cen) > R0: continue
                Q = (R2 @ P.T).T + t2
                if any(np.max(np.linalg.norm(Q - Q0, axis=1)) < 1e-4 for Q0 in placedP): continue  # float drift over many steps
                Pc = Polygon(Q)
                for qi, q in enumerate(placed):
                    if np.linalg.norm(Q.mean(0) - placedP[qi].mean(0)) > 2 * np.max(np.linalg.norm(P - cen, axis=1)) + 1e-9: continue
                    if not sat_overlap(Q, placedP[qi]): continue
                    ar = Pc.intersection(q).area
                    if True:
                        if DIAG:
                            Q0 = placedP[qi]; print('ar', ar, 'qi', qi, 'n', len(placed), len(placedP), 'recheck', Polygon(Q).intersection(Polygon(Q0)).area, 'q-vs-Q0', q.symmetric_difference(Polygon(Q0)).area); print('copy', Q.tolist()); print('placed', Q0.tolist()); print('valid', Polygon(Q).is_valid, Polygon(Q0).is_valid, Polygon(Q).area)
                        return f'overlap {ar / poly.area:.3f} tile'
                placedP.append(Q); placed.append(Pc); nf.append((R2, t2))
                if len(placed) > 600: return 'too many'
        frontier = nf
    U = unary_union(placed); disc = Point(cen).buffer(R0 - 2.5 * np.max(np.linalg.norm(P - cen, axis=1)))
    return 'tiles' if disc.difference(U).area < 1e-6 else 'gap'
def corner_map(P, c, theta0, mirror):
    """isometry placing corner c of P at the origin with its sector starting at angle theta0 (ccw)"""
    n = len(P); pc = P[c]
    if not mirror: d = P[(c + 1) % n] - pc; t = theta0 - np.arctan2(d[1], d[0]); R = np.array([[np.cos(t), -np.sin(t)], [np.sin(t), np.cos(t)]])
    else:
        d = P[(c - 1) % n] - pc; F = np.array([[1, 0], [0, -1]]); d2 = F @ d; t = theta0 - np.arctan2(d2[1], d2[0])
        R = np.array([[np.cos(t), -np.sin(t)], [np.sin(t), np.cos(t)]]) @ F
    return R, -R @ pc
def compose(g, h): return (g[0] @ h[0], g[0] @ h[1] + g[1])
