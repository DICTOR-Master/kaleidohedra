"""OG angles N1, N2 against the Lean entry (DICTO, 22 Dec 2026; decision 1a, gap 3).

Purpose: identify the two extra angles N1, N2 of the OG and cut OG in Table A with the angles of the Cancelling Packets
entry's OGDehn (cKK, cHex, cTP of Packets/OGAngles.lean), exactly, and certify the relation that turns the Lean
two-term form of the cut OG into Table A's form.  Exact: equal cosines are decided by minimal polynomials, and the
relation by the exact sine of the integer combination (as in dehn_engine.py).
Usage: python og_angles.py
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dehn_engine as de
from dehn_engine import sp, s3, s5

cKK = (80 + 9 * s5) / 109
cHex = sp.sqrt((51 + 18 * s5) / 109)
cTP = sp.sqrt((445 + 16 * s5) / 545)
# Table A's N1, N2 (results/dehn-table.log, line 'angles outside span')
N1 = -sp.Rational(80, 109) - 9 * s5 / 109
r = sp.sqrt(1766490554702370816 - 786046036302968832 * s5)
N2 = -9 * r / 1818238592 - 35 * s5 * r / 16364147328

ok = True
def check(label, cond):
    global ok
    ok &= bool(cond); print(('PASS ' if cond else 'FAIL ') + label, flush=True)

check('cos N1 = -cKK  (N1 = arccos(-cKK), the OG kite-kite angle of og_dehn)', de.is_zero(sp.expand(N1 + cKK)))
check('cos N2 = -cHex (N2 = arccos(-cHex), the kite-hexagon / hexagon-rim angle of og_dehn, cutOG_dehn)',
      de.is_zero(sp.expand(N2 + cHex)))
check('control (must fail): cos N2 = -cTP', not de.is_zero(sp.expand(N2 + cTP)))


def cs(c):
    return (c, sp.sqrt(sp.expand(1 - c * c)))


def mul(a, b):
    return (sp.expand(a[0] * b[0] - a[1] * b[1]), sp.expand(a[0] * b[1] + a[1] * b[0]))


TP = cs(-cTP); A = de.BASIS['A']; n1 = cs(-cKK)
z = mul(mul(TP, TP), mul(A, n1))  # exp(i(2 TP + A + N1))
check('2 arccos(-cTP) + A + N1 is an integer multiple of pi (exact sine zero)', de.is_zero(z[1]))
check('control (must fail): arccos(-cTP) + A + N1 is not', not de.is_zero(mul(TP, mul(A, n1))[1]))
z2 = mul(mul(TP, TP), mul(A, n1))
print('cos(2 TP + A + N1) =', sp.nsimplify(sp.N(z2[0], 50)), flush=True)
print('FINAL', 'ok' if ok else 'FAIL')
