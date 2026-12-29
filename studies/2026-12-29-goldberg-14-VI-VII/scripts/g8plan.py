"""Plan views (z-buffer) of a two-layer cluster of the own model, page frame. With Claude (Anthropic).
Page frame: X right, Y down; model vector m -> s * (m . ex, m . ey) + (X0, Y0)."""
import numpy as np
from PIL import Image, ImageDraw
from fractions import Fraction as Fr
from g8lib import *


def cell_float(verts, faces, P):
    V = np.array([[float(x) for x in v] for v in verts])
    F = [(cyc, np.array([float(x) for x in P[j][0]]), float(P[j][1])) for j, cyc in faces]
    return V, F


def rot2(k):
    """the screw of the orbit: class k = R^k (class 0) raised by k in zeta (k = 0..3); R = quarter turn (x, y) -> (-y, x)"""
    c, s = [(1, 0), (0, 1), (-1, 0), (0, -1)][k]
    return np.array([[c, -s], [s, c]], float)


def placed(V, k, T, dz):
    """class-k copy of the class-0 cell V, translated by T (model plane) and dz (zeta)"""
    R = rot2(k); W = V.copy(); W[:, :2] = V[:, :2] @ R.T + np.array(T, float); W[:, 2] = V[:, 2] + PAR[k] + dz
    return W


def zbuffer(cells, F, ex, ey, s, X0, Y0, shape, Dz=1.0):
    """cells: list of (W, tag). F: faces of the class-0 cell (cycles + normals, only cycles used). Returns face-id image, tag image."""
    hgt = np.full(shape, -1e9); fid = np.full(shape, -1, int); tag = np.full(shape, -1, int)
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]]
    nid = 0
    for W, tg in cells:
        P2 = np.c_[s * (W[:, :2] @ ex) + X0, s * (W[:, :2] @ ey) + Y0]
        for cyc, n, c in F:
            Q = W[cyc]
            # plane through Q: fit z = alpha + beta X + gamma Y in page coordinates
            A = np.c_[np.ones(len(cyc)), P2[cyc]]
            if np.linalg.matrix_rank(A) < 3: nid += 1; continue           # vertical face
            coef = np.linalg.lstsq(A, Q[:, 2], rcond=None)[0]
            im = Image.new('1', (shape[1], shape[0]), 0); ImageDraw.Draw(im).polygon([tuple(p) for p in P2[cyc]], fill=1)
            m = np.array(im, bool)
            if not m.any(): nid += 1; continue
            z = coef[0] + coef[1] * xx[m] + coef[2] * yy[m]
            sel = z > hgt[m]
            idx = np.where(m); ii, jj = idx[0][sel], idx[1][sel]
            hgt[ii, jj] = z[sel]; fid[ii, jj] = nid; tag[ii, jj] = tg
            nid += 1
    return fid, tag


def edges_of(fid):
    e = np.zeros(fid.shape, bool)
    e[:, 1:] |= fid[:, 1:] != fid[:, :-1]; e[1:, :] |= fid[1:, :] != fid[:-1, :]
    return e
