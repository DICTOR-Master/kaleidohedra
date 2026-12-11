# Frustruus (Addition 1a of study 2026-12-08-frustruus-additions) for the two new steps at the Keystone: D′ ⊂ KS and KS ⊂ ID,
# exact in Q(sqrt5) with the same library (frust_lib). Controls: the two volumes add up to the published D′ ⊂ ID Frustruus
# (365/144 + 487√5/432); the cycle12.json ID equals the stations-exact.json ID (same frame as the Keystone data); a pair in the
# wrong order reports inside False. With Claude (Anthropic).
import json, os, sys
FA = '~/k-research/studies/2026-12-08-frustruus-additions/scripts'
sys.path.insert(0, FA)
from frust_lib import *  # noqa
from fractions import Fraction as Fr
ST = '~/k-research/studies/'
D = json.load(open(os.path.join(FA, '..', 'data', 'cycle12.json')))
S = {k: dec(D[k]) for k in ['Dp', 'ID']}
S['KS'] = dec(json.load(open(ST + '2026-12-10-loose-step-dprime-id/data_keystone_exact.json'))['KS'])
SE = json.load(open(ST + '2026-10-25-gnomon-shapes/stations-exact.json'))
same_frame = sorted(map(repr, dec(SE['ID']))) == sorted(map(repr, S['ID']))
Hs = {k: hull(v) for k, v in S.items()}
vol = {k: volume(h) for k, h in Hs.items()}
ok = same_frame
print('frame check (cycle12 ID = stations-exact ID):', same_frame)
for A, B in (('Dp', 'KS'), ('KS', 'ID')):
    c = contact(Hs[A], Hs[B]); V = vol[B] - vol[A]; ok &= c['inside']
    print(f"{A} ⊂ {B}: Frustruus {V!r} = {V.f():.9f} ({(V / vol[B]).f():.4f} of {B}); vol ratio {(vol[B] / vol[A])!r};"
          f" {'tight' if c['contact_corners'] > 0 else 'LOOSE'}; parts {c['parts']}; {c['contact_corners']} corners of {A} on"
          f" {c['Q_faces_touched']} faces of {B}; {c['contact_edges']} contact edges, {c['contact_faces']} contact faces"
          + (f"; thinnest {c['thinnest']:.6f}" if 'thinnest' in c else ''))
pub = Q(Fr(365, 144), Fr(487, 432))
tot = vol['ID'] - vol['Dp']; print('control: the two add up to the published D′ ⊂ ID Frustruus:', tot == pub); ok &= tot == pub
neg = contact(Hs['ID'], Hs['KS'])['inside']; print('negative control ID ⊂ KS reports inside', neg, '(must be False)'); ok &= not neg
print('FINAL ok' if ok else 'FINAL FAIL')
