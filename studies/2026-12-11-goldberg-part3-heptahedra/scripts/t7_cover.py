"""7-VII coverage (12 Dec 2026; with Claude (Anthropic)): which t give a convex pentagon (either orientation), over
t in [-50, 50]; and that t and -t give mirror images (corner list conjugated up to a rigid motion). Float."""
import math
def P(t):
    return [(t**6 - 29*t**4 + 3*t**2 + 1, -t*(t**2 + 1)*(t**4 + 14*t**2 - 3)), (7*t**6 - 19*t**4 + 5*t**2 - 1, t*(t**2 + 1)*(t**4 - 10*t**2 + 5)),
            (-3*t**6 - 25*t**4 + 7*t**2 - 3, -t*(t**2 - 3)*(t**2 + 1)**2), (-t**6 - 35*t**4 - 3*t**2 - 1, t*(t**2 + 1)*(t**4 + 14*t**2 - 3)),
            (-t**6 - 19*t**4 + 13*t**2 - 1, t*(t**2 - 3)*(t**2 + 1)**2)]
def crs(S):
    return [ (S[(k+1)%5][0]-S[k][0])*(S[m][1]-S[k][1]) - (S[(k+1)%5][1]-S[k][1])*(S[m][0]-S[k][0])
             for k in range(5) for m in range(5) if m not in (k,(k+1)%5)]
conv=[]
N=200000
for i in range(-N, N+1):
    t = 50*i/N
    c = crs(P(t))
    if all(x > 0 for x in c): conv.append((t,'ccw'))
    elif all(x < 0 for x in c): conv.append((t,'cw'))
runs=[]
for t,o in conv:
    if runs and abs(t-runs[-1][1])<1e-3+50/N and o==runs[-1][2]: runs[-1][1]=t
    else: runs.append([t,t,o])
print('convex runs (t from, to, orientation):', [(round(a,5),round(b,5),o) for a,b,o in runs])
# mirror: y -> -y of P(t) vs P(-t)
ok=True
for t in (0.1,0.3,0.45):
    A=P(t); B=P(-t)
    ok &= all(abs(a[0]-b[0])<1e-9 and abs(a[1]+b[1])<1e-9 for a,b in zip(A,B))
print('P(-t) is the mirror (x, -y) of P(t):', ok)
