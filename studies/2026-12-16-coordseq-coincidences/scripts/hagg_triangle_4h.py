"""OEIS draft worksheet (18 Dec 2026; DICTO "1 a": the Hägg sums layer by layer; held until the rule paper is out). The triangle
T(n, k) = Hägg sum between bilayers k and n (0 <= k < n) of the 4H (ABAC) stacking: the size of the sum of the Hägg signs of the
slanted crossings between them. Two ways: (1) running sums of the signs, T = |S_n - S_k|; (2) directly from the letters: the sum of
the signs between two bilayers is the net number of cyclic steps A->B->C from letter k to letter n, counted one bilayer at a time
(no sign variable). Also: row k read along the triangle's diagonals gives each bilayer's list (cubic 1, 0, 1, 0, ...; hexagonal
1, 2, 1, 0, ...). Prints the data (rows n = 1.., <= 260 characters) for an OEIS search. EXACT. With Claude (Anthropic)."""
st = 'ABAC'; P = 4; L = ['ABC'.index(c) for c in st]
e = lambda j: 1 if (L[(j + 1) % P] - L[j % P]) % 3 == 1 else -1
S = [0]
for j in range(60): S.append(S[-1] + e(j))
T1 = lambda n, k: abs(S[n] - S[k])
def T2(n, k):
    net = 0
    for j in range(k, n):
        a, b = L[j % P], L[(j + 1) % P]; net += 1 if b == (a + 1) % 3 else -1
    return abs(net)
ok = all(T1(n, k) == T2(n, k) for n in range(1, 50) for k in range(n))
rows = []; s = ''
for n in range(1, 40):
    row = [T1(n, k) for k in range(n)]; t = (s + ', ' if s else '') + ', '.join(map(str, row))
    if len(t) > 260: break
    s = t; rows.append(row)
diag_c = [T1(k + j, k) for k, j in [(0, j) for j in range(1, 9)]]; diag_h = [T1(1 + j, 1) for j in range(1, 9)]
print(f'two ways agree, n < 50: {ok}; bilayer 0 (cubic) outward: {diag_c}; bilayer 1 (hexagonal) outward: {diag_h}')
print(f'DATA rows n = 1..{len(rows)}, {len(s)} chars'); print(s.replace(', ', ','))
print('FINAL ok' if ok and diag_c[:4] == [1, 0, 1, 0] and diag_h[:4] == [1, 2, 1, 0] else 'FINAL FAIL')
# formula check (worksheet): T(n, k) = A000035(n - k) (n - k mod 2) for even k (cubic bilayers), A007877(n - k) (repeat 0, 1, 2, 1)
# for odd k (hexagonal bilayers); and the program given on the worksheet prints the Data
f = all(T1(n, k) == ((n - k) % 2 if k % 2 == 0 else [0, 1, 2, 1][(n - k) % 4]) for n in range(1, 50) for k in range(n))
def hagg(N):
    s = [0]
    for j in range(N): s.append(s[-1] + [1, -1, -1, 1][j % 4])
    return [abs(s[n] - s[k]) for n in range(1, N + 1) for k in range(n)]
pg = hagg(12) == [x for r in rows for x in r]
print(f'formula via A000035 / A007877: {f}; worksheet program prints the Data: {pg}'); print('FINAL ok' if f and pg else 'FINAL FAIL')
