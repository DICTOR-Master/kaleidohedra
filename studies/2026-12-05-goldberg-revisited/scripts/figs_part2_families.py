# Part II figures: the parametric families as small multiples. For each of the twenty families with free parameters, four members
# across the range of Theorem 1 (Table 2), each built exactly from Goldberg's construction (6-VII from the corners of goldberg6VII
# in the Lean statement file, which hold for every trigonal rhombohedron; 6-XX-0 from his drawing), drawn in one view per family at one scale.
# Exact checks per member: inside the Lean range; six faces; the numbers of corners and edges of the family; positive volume.
# Two cards: the prisms (6-I to 6-V-0) and the cut pieces (6-VII to 6-XXI). With Claude (Anthropic).
# Usage: figs_part2_families.py OUT_A.png OUT_B.png
import sys
from figs_part2_common import *
MARK = {'6-XX-0': 'drawing', '6-XIII': 'naming', '6-XIV': 'naming'}
MARKK = {'drawing': ((162, 198, 152), (45, 105, 45), 'built from his drawing'), 'naming': ((236, 140, 96), (165, 60, 20), 'his drawings swap the names')}
OUTA, OUTB = sys.argv[1], sys.argv[2]
h = Fr(1, 2); q = Fr(1, 4)
def lean7(r, s):
    r, s = Fr(r), Fr(s)
    return [(0, 0, 0), (s, r, s), (r, s, s), (r + s / 2, r / 2 + s, 3 * s / 2), (r / 2 + s, r + s / 2, 3 * s / 2),
            (r + s / 2, r / 4 + 5 * s / 4, r / 4 + 5 * s / 4), (r / 4 + 5 * s / 4, r + s / 2, r / 4 + 5 * s / 4), (r / 2 + s, r / 2 + s, r / 2 + s)]
def convex_base(m):
    b1, c1, c2, d1, d2 = [Fr(x) for x in m[:5]]; A, B, C, D = (0, 0), (b1, 0), (c1, c2), (d1, d2)
    turn = lambda p, q_, r: (q_[0] - p[0]) * (r[1] - p[1]) - (q_[1] - p[1]) * (r[0] - p[0])
    return b1 > 0 and c2 > 0 and d2 > 0 and all(turn(*t) > 0 for t in ((A, B, C), (B, C, D), (C, D, A), (D, A, B))) and m[7] != 0
FAM = [  # key, name, parameter names, members, Lean range
 ('6-I', 'quadrilateral prism', 'base A = 0, B, C, D; lateral edge', [(4, 5, 3, 1, 2, 1, 1, 3), (3, 4, 4, -1, 2, 2, -1, 4), (2, 2, 2, 0, 2, 0, 0, 2), (4, 3, 2, 1, 2, 2, 0, 1)], convex_base),
 ('6-II-1', 'truncated rhombic prism', 'p, q, s, h', [(2, 1, q, 3), (1, 1, h, 2), (2, 1, h, Fr(5, 2)), (1, 2, 1, 3)], lambda m: min(m[:3]) > 0 and 2 * m[2] * m[0] < m[3]),
 ('6-II-0', 'truncated rhombic prism', 'p, q, s', [(2, 1, q), (1, 1, h), (1, 2, 1), (2, 1, 1)], lambda m: min(m) > 0),
 ('6-III-1', 'truncated prism', 'X, x₀, H, m, k', [(3, 2, 2, 2, 0), (3, 2, 2, 2, h), (3, 2, 2, 2, Fr(3, 4)), (4, 1, 3, 1, h)], lambda m: 0 < m[1] < m[0] and m[2] > 0 and m[3] > 0 and 0 <= m[4] and m[4] * m[3] < m[1]),
 ('6-III-0', 'truncated prism', 'X, x₀, H, m', [(3, 2, 2, 2), (4, 1, 2, 2), (3, 2, 4, 1), (Fr(5, 2), 2, 1, 2)], lambda m: 0 < m[1] < m[0] and m[2] > 0 and m[3] > 0),
 ('6-IV-1', 'truncated square prism', 'α, β, t', [(h, q, 2), (h, q, Fr(3, 2)), (1, h, Fr(5, 2)), (h, -q, 2)], lambda m: abs(m[0] + m[1]) + abs(m[0] - m[1]) < m[2]),
 ('6-IV-0', 'truncated square prism', 'α, β', [(h, q), (h, Fr(1, 8)), (1, h), (h, Fr(2, 5))], lambda m: 0 < m[1] < m[0]),
 ('6-V-1', 'truncated square prism', 'α, β, t', [(h, q, 2), (h, q, 1), (1, h, 2), (q, 0, 1)], lambda m: abs(m[0]) + abs(m[1]) < m[2]),
 ('6-V-0', 'truncated square prism', 'α, β', [(h, q), (1, q), (q, q), (1, 1)], lambda m: min(m) > 0),
 ('6-VII', 'ungulated quadrilateral prism', 'r, s', [(3, 1), (2, 0), (1, 2), (-1, 1)], lambda m: m[0] != m[1] and m[0] + 2 * m[1] != 0),
 ('6-VIII', 'ungulated quadrilateral pyramid', 'r, s, a', [(3, 1, 1), (2, 0, h), (2, 0, 3), (3, 1, q)], lambda m: m[0] != m[1] and m[0] + 2 * m[1] != 0 and m[2] > 0),
 ('6-X', 'ungulated quadrilateral pyramid', 'r, s, a', [(2, 0, -q), (2, 0, Fr(1, 3)), (2, 0, Fr(3, 4)), (3, 1, 0)], lambda m: m[0] != m[1] and m[0] + 2 * m[1] != 0 and -h < m[2] < 1),
 ('6-XI', 'double triangular pyramid', 'm', [(0,), (q,), (h,), (Fr(3, 4),)], lambda m: 0 <= m[0] < 1),
 ('6-XIV', 'ungulated quadrilateral pyramid', 'a', [(Fr(-3, 4),), (-h,), (Fr(-1, 3),), (Fr(-1, 8),)], lambda m: -1 < m[0] < 0),
 ('6-XV', 'doubly truncated prism', 'a, h, ζ', [(h, 1, 3), (h, 1, Fr(5, 2)), (Fr(1, 3), h, 2), (1, 1, 4)], lambda m: m[0] > 0 and m[1] > 0 and 2 * m[0] + m[1] < m[2]),
 ('6-XVII', 'ungulated quadrilateral pyramid', 't', [(q,), (h,), (1,), (3,)], lambda m: m[0] > 0),
 ('6-XVIII', 'truncated pentagonal prism', 'w, b, c, L, dx', [(1, 1, 1, 3, 0), (2, 1, 3, 2, 1), (1, 2, h, 2, 0), (1, h, 2, 3, -1)], lambda m: min(m[:4]) > 0),
 ('6-XIX', 'ungulated triangular prism', 'w, c, L, dx, e', [(1, 2, 2, 0, h), (2, 1, 3, 1, 1), (1, 2, 2, 0, q), (1, 1, 3, 1, Fr(3, 4))], lambda m: min(m[:3]) > 0 and 0 < m[4] < m[0]),
 ('6-XX-0', 'double triangular pyramid', 'λ', [(h,), (1,), (2,), (3,)], lambda m: m[0] > 0),
 ('6-XXI', 'frustum of a rhombic pyramid', 'λ', [(h,), (1,), (Fr(3, 2),), (2,)], lambda m: m[0] > 0)]
ok = True; blocks = []
for key, name, pn, mems, rng in FAM:
    ref = None; Ps = []
    for m in mems:
        P = Piece(lean7(*m)) if key == '6-VII' else piece(key, m)
        t = H6.ftype(P); good = rng(tuple(Fr(x) for x in m)) and t['F'] == 6 and P.vol > 0
        ref = ref or (t['V'], t['E']); good &= (t['V'], t['E']) == ref; ok &= good
        print(key, m, t['V'], t['E'], P.vol, 'ok' if good else 'FAIL'); Ps.append(P)
    good = ref == (ENT[key]['edges'] - 4, ENT[key]['edges']) or key == '6-XIV'      # 6-XIV: 11 edges (Goldberg printed 12)
    good &= key != '6-XIV' or ref == (7, 11); ok &= good
    G = Gof(key); Vs = [npts(P, G) for P in Ps]; R = best_view(Vs[0])
    lim = max(np.abs(((V - V.mean(0)) @ R.T)[:, :2]).max() for V in Vs) * 1.12
    # 27 Dec 2026 (DICTO): marked pieces in their own colours, labelled: 6-XX-0 built from his drawing (green); 6-XIII, 6-XIV named as in his text, his drawings swap the names (orange)
    tone = np.array(MARKK[MARK[key]][0]) / 255 if key in MARK else PAL[0]
    ims = [render([(V, tone)], R, lim, V.mean(0), size=360) for V in Vs]
    blocks.append((key, name, pn, mems, ims, ref))
def label(m): return ', '.join(fr(x) for x in m) if len(m) < 6 else 'B (%s, 0), C (%s, %s), D (%s, %s)\nlateral (%s, %s, %s)' % tuple(fr(x) for x in m)
def card(blks, title, out):
    T, LB, HD = 300, 34, 44; bw = 4 * T + 30
    rows = (len(blks) + 1) // 2; W = 2 * bw + 30; Hh = 80 + rows * (HD + T + LB + 18) + 60
    cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
    dr.text((20, 16), title, fill=(30, 30, 30), font=font(36, True))
    for i, (key, name, pn, mems, ims, ref) in enumerate(blks):
        r, c = divmod(i, 2); x0 = 20 + c * (bw + 10); y0 = 80 + r * (HD + T + LB + 18)
        dr.text((x0 + 4, y0 + 4), key, fill=(30, 30, 30), font=font(30, True))
        kw = dr.textlength(key, font=font(30, True))
        hdr = '%s · %d edges · %s' % (name, ref[1], pn); dr.text((x0 + 16 + kw, y0 + 10), hdr, fill=(80, 80, 80), font=font(24))
        if key in MARK: dr.text((x0 + 30 + kw + dr.textlength(hdr, font=font(24)), y0 + 10), MARKK[MARK[key]][2].upper(), fill=MARKK[MARK[key]][1], font=font(22, True))
        for j, (im, m) in enumerate(zip(ims, mems)):
            xx = x0 + j * T; cv.paste(im.resize((T, T), Image.LANCZOS), (xx, y0 + HD))
            for li, lt in enumerate(label(m).split('\n')):
                f = font(24 if len(lt) < 22 else 19)
                dr.text((xx + T / 2 - dr.textlength(lt, font=f) / 2, y0 + HD + T - 14 + 22 * li if '\n' in label(m) else y0 + HD + T + 2), lt, fill=(50, 50, 50), font=f)
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (W - lg.width - 16, Hh - lg.height - 10), lg)
    dr.text((W - lg.width - 270, Hh - 42), 'DICTO · dictospheres.com', fill=(120, 110, 95), font=font(20))
    cv.save(out)
card(blocks[:9], 'The families with parameters, I: prisms (four members each, every one exact)', OUTA)
card(blocks[9:], 'The families with parameters, II: pieces cut from space-fillers (four members each, every one exact)', OUTB)
print('FINAL ok' if ok else 'FINAL FAIL')
