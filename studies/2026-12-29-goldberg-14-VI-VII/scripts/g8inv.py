"""Invariants of the plan of one region-3 cell (class 0), in lattice units, page frame: Y along the kite's tail (down the page in
Fig. 5), X across. Identification of the features is made once at the sample member (exact) and carried by the fixed combinatorics.
With Claude (Anthropic)."""
import numpy as np
from fractions import Fraction as Fr
from g8lib import *


class Inv:
    def __init__(self, a0=Fr(5, 24), D0=Fr(1, 10)):
        self.fa = Fast(a0, D0)
        verts, faces, P = own_cell(a0, D0); self.P = P; self.faces = faces
        self.kite = [cyc for j, cyc in faces if P[j][0][0] == 0 and P[j][0][1] == 0 and P[j][0][2] > 0][0]
        V = np.array([[float(x) for x in v] for v in verts]); K = V[self.kite, :2]
        mir = np.array([1, -1]) / np.sqrt(2); al = K @ mir; srt = np.argsort(al)
        ends = [srt[0], srt[-1]]; sides = [i for i in range(4) if i not in ends]; sal = al[sides].mean()
        tip, short = (ends[0], ends[1]) if abs(al[ends[0]] - sal) > abs(al[ends[1]] - sal) else (ends[1], ends[0])
        self.tip, self.short, self.sides = self.kite[tip], self.kite[short], [self.kite[i] for i in sides]
        self.ey = np.sign((K[tip] - K[short]) @ mir) * mir; self.ex = np.array([self.ey[1], -self.ey[0]])
        # vertical face across the axis on the tail side: the shared face with the 'up' partner
        self.line = None
        for j, cyc in faces:
            n = np.array([float(x) for x in P[j][0]])
            if n[2] == 0 and abs(abs(n[:2] @ self.ey) - np.linalg.norm(n[:2])) < 1e-12 and n[:2] @ self.ey > 0: self.line = cyc
        assert self.line is not None
        E = set()
        for j, cyc in faces:
            for k in range(len(cyc)): E.add(tuple(sorted((cyc[k], cyc[k - 1]))))
        self.spokes = []
        for sv in self.sides:
            for e in E:
                if sv in e:
                    o = e[0] if e[1] == sv else e[1]
                    if o not in self.kite: self.spokes.append((sv, o))
        assert len(self.spokes) == 2

    def at(self, a, D):
        V = self.fa.verts(a, D); X = V[:, :2] @ self.ex; Y = V[:, :2] @ self.ey
        side_y = Y[self.sides].mean(); yl = Y[self.line].mean()
        r = {}
        r['kite width'] = abs(X[self.sides[0]] - X[self.sides[1]])
        r['kite short part'] = side_y - Y[self.short]
        r['kite tail'] = Y[self.tip] - side_y
        r['tip to shared face'] = yl - Y[self.tip]
        r['axial length'] = yl - Y.min()
        r['short corner to far end'] = Y[self.short] - Y.min()
        ang = []
        for sv, o in self.spokes:
            ang.append(np.degrees(np.arctan2(Y[sv] - Y[o], abs(X[o] - X[sv]))))
        r['spoke angle deg'] = float(np.mean(ang))
        r['spoke ends apart'] = abs(X[self.spokes[0][1]] - X[self.spokes[1][1]])
        return r


# Fig. 5 readings (crop px, 300 dpi; unit = 552.5 / sqrt 2 = 390.7 px from the two upper down-kites), each: list of readings
U = 552.5 / np.sqrt(2)
READ = {
    'kite width': [62.5, 65.0, 70.0, 66.0, 66.0, 66.5],
    'kite short part': [11.0, 12.0, 13.5, 15.0, 14.0, 15.0],
    'kite tail': [70.0, 76.5, 75.5, 75.0, 72.5, 79.0],
    'tip to shared face': [24.5, 26.5, 25.5, 25.0, 31.0, 24.0],
    'axial length': [274.0, 280.0, 278.0, 278.5, 270.5],
    'short corner to far end': [168.5, 165.0, 161.5, 163.5, 152.5],
    'spoke angle deg': [21.2, 21.1, 20.1, 21.1],
    'spoke ends apart': [282.5, 275.0],
}
