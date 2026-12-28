"""Part VII (29 Dec 2026): STRIP Goldberg's projection lines from a panel before corner extraction and scoring (input cleaning only;
no model or fit setting changes). Goldberg's panels carry, besides the three drawn views, thin projection lines joining the views
(an L down the left, a base line along the bottom). They are extra ink for extract_corners and for the chamfer score.
One rule for every panel (controls included; no per-panel setting):
 (1) F = the ink closed with a disk of radius G (default 3: bridges print and scan gaps up to ~6 px, e.g. a 1-px break in the 12-VII
     front outline) and every background region filled except the largest (the outside; the panel edge counts as a wall, so a view
     running off the panel, as in the recovery test's control drawings, is filled too; with no ink on the panel edge, as on all
     of Goldberg's panels cut here, this is the plain hole fill): each drawn view is a closed outline, so it becomes a solid region; a projection
     line encloses nothing and stays a thin line (2-3 px wide on the Fig. 6 / Fig. 7 panels; drawn edges 3-4 px).
 (2) core = F opened with a disk of radius R (default 3, diameter 7 px): the solid views survive, every line under 7 px wide goes.
 (3) ink farther than M px (default 10) from the core is removed (the projection lines away from the views, and stray specks).
 (4) a projection line runs on from the removed part (3) to the view it touches: the whole skeleton branch of the ink that holds
     removed pixels (skeleton of the ink traced between junctions, as p7_cornerpose.extract_corners does) is a connector, and every
     ink pixel whose nearest skeleton pixel lies on a connector branch is removed too, except within NODE px (default 3) of the
     junction where the line meets the view (the view's own corner). A drawn edge of a view is never on such a branch: every view
     corner joins at least two edges, so a line touching it makes a junction and its branch ends there.
 (5) ink joined to the panel edge is never removed (a view running off the panel, as in the recovery test's control drawings;
     Goldberg's panels cut here have no ink on the edge, so this changes nothing there).
 Ink near a view that is on no connector branch is kept (also the tips of acute corners, which the opening rounds off; shown blue).
On a synthetic drawing (rendered views, no projection lines) the step must remove nothing; p7_recover.py reports the count.
strip(D) -> (cleaned D, info dict). Use alone: p7_strip.py PANEL.png [OUT.png] writes an overlay (kept ink black, removed red,
band ink kept as corner tips blue). With Claude (Anthropic)."""
import os, numpy as np
from scipy.ndimage import binary_fill_holes, binary_opening, binary_closing, distance_transform_edt, label
from scipy.ndimage import convolve
from skimage.morphology import skeletonize
SR = float(os.environ.get('STRIP_R', 3)); SM = float(os.environ.get('STRIP_M', 10))
SN = float(os.environ.get('STRIP_NODE', 3)); SD0 = 1.5; SG = float(os.environ.get('STRIP_G', 3))
def _disk(r):
    k = int(np.ceil(r)); y, x = np.mgrid[-k:k + 1, -k:k + 1]; return x * x + y * y <= r * r + 1e-9
def filled(D, g=SG):
    C = binary_closing(np.pad(D, 8), structure=_disk(g))[8:-8, 8:-8] if g > 0 else np.asarray(D, bool)
    lab, n = label(~C)                         # background regions; the panel edge counts as a wall
    if n == 0: return C
    out = np.argmax(np.bincount(lab.ravel())[1:]) + 1
    return lab != out                          # everything but the one outside region (the largest) is filled
def strip(D, r=SR, m=SM, g=SG, node=SN):
    D = np.asarray(D, bool); F = filled(D, g)
    core = binary_opening(F, structure=_disk(r))
    if not core.any(): return D.copy(), {'removed': 0, 'connector': 0, 'branches': 0, 'views': 0, 'ink': int(D.sum())}
    dc = distance_transform_edt(~core); far = D & (dc > m)
    sk = skeletonize(D); nb = convolve(sk.astype(int), np.ones((3, 3), int), mode='constant') - 1
    nodes = sk & (nb >= 3); br, nbr = label(sk & ~nodes, structure=np.ones((3, 3)))   # junctions only; free ends stay on their branch
    hitb = np.unique(br[far & (br > 0)]); hitb = hitb[hitb > 0]
    conn = np.isin(br, hitb)
    _, (iy, ix) = distance_transform_edt(~sk, return_indices=True)           # nearest skeleton pixel of every pixel
    dn = distance_transform_edt(~nodes) if nodes.any() else np.full(D.shape, np.inf)
    cut = D & conn[iy, ix] & (dn > node)
    lab, _ = label(D, structure=np.ones((3, 3)))     # (5) ink joined to the panel edge (a view running off the panel) is never removed
    edge = np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]]); edge = edge[edge > 0]
    if len(edge): guard = np.isin(lab, edge); far &= ~guard; cut &= ~guard
    keep = D & ~far & ~cut
    views = label(core, structure=np.ones((3, 3)))[1]
    return keep, {'removed': int((D & ~keep).sum()), 'far': int(far.sum()), 'connector': int((cut & ~far).sum()),
                  'branches': int(len(hitb)), 'views': views, 'ink': int(D.sum())}
def overlay(D, keep, path):
    from PIL import Image
    D = np.asarray(D, bool); dc = distance_transform_edt(~binary_opening(filled(D), structure=_disk(SR)))
    im = np.full(D.shape + (3,), 255, np.uint8); im[keep] = [0, 0, 0]; im[keep & (dc > SD0)] = [30, 90, 230]
    im[D & ~keep] = [230, 30, 30]; Image.fromarray(im).save(path)
if __name__ == '__main__':
    import sys
    from PIL import Image
    D = np.array(Image.open(sys.argv[1]).convert('L')) < 128; K, info = strip(D); print(sys.argv[1], info)
    if len(sys.argv) > 2: overlay(D, K, sys.argv[2])
