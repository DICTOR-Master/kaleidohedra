#!/usr/bin/env python3
"""gen_closed.py: writes the Lean text for the closed forms of the cell-contact sequences of 4H and 6H.

Purpose: for a periodic c/h word, the table of arrival steps and costs (CellContactLaw.run) becomes periodic up to an added
constant; this script finds the table, the layers first reached at each step, their costs and Hägg sums by direct
computation, and writes them as Lean definitions and lemmas. Nothing computed here is trusted: every line is checked by
Lean (omega, ring). Usage: gen_closed.py H4|H6a|H6b|H6h > CellContactClosed/<name>.lean ; the fitted forms go to stderr; controls are
asserted while generating (the layers and sums reproduce the counts of Proposition 5 for n < 60).
"""
import sys
from fractions import Fraction
from math import gcd

def nxt(s, l, l2):
    x1, x2, y1, y2, z1, z2 = s
    L1 = min(z1 + 1, y1 + 1) if l else min(z1 + 1, x1 + 1)
    L2 = min(z2 + 1, y2 + 1) if l else min(z2 + 1, x2 + 2)
    U1 = min(L1 + 1, z1 + 1) if l2 else L1 + 1
    U2 = min(L2 + 2, z2 + 1) if l2 else L2 + 2
    return (z1, z2, L1, L2, U1, U2)

def run(u, s0, N):
    out = [s0]
    for n in range(N):
        out.append(nxt(out[-1], u(n), u(n + 1)))
    return out

A0 = (1, 1, 0, 0, 1, 2)
def B0(l): return (1 if l else 2, 1 if l else 3, 1, 2, 0, 0)
FIELDS = ['x1', 'x2', 'y1', 'y2', 'z1', 'z2']
NN = 400

def lit(v):
    return str(v) if v >= 0 else '(%d)' % v

class Word:
    """A table word: letters by residue mod Pc (set R of residues that are c)."""
    def __init__(self, st, R):
        self.st, self.R = st, sorted(R)
        self.name = 'c%s_%s' % (st.name, ''.join(map(str, self.R)) or 'n')
        Pc = st.Pc
        self.c = lambda i: (i % Pc) in self.R
        self.A = run(lambda n: self.c(n), A0, NN)
        self.B = run(lambda n: self.c(-n), B0(self.c(0)), NN)
        P = st.P
        # shift per period
        self.a = self.A[200 + P][2] - self.A[200][2]
        self.b = self.A[200 + P][3] - self.A[200][3]
        def per_from(T):
            n0 = 0
            for n in range(NN - P - 1, -1, -1):
                sh = tuple(T[n][i] + (self.a if i % 2 == 0 else self.b) for i in range(6))
                if T[n + P] != sh:
                    n0 = n + 1
                    break
            return n0
        self.N0 = max(per_from(self.A), per_from(self.B))
        assert self.N0 < 40, self.N0

    def field_expr(self, T, f, var='n'):
        N0, P = self.N0, self.st.P
        sh = self.a if f % 2 == 0 else self.b
        parts = []
        for n in range(N0):
            parts.append('if %s = %d then %d else ' % (var, n, T[n][f]))
        q = '((%s - %d) / %d)' % (var, N0, P)
        for r in range(P):
            val = '%d + %d * %s' % (T[N0 + r][f], sh, q)
            if r < P - 1:
                parts.append('if (%s - %d) %% %d = %d then %s else ' % (var, N0, P, r, val))
            else:
                parts.append(val)
        return '(' + ''.join(parts) + ')'

    def d(self, s):
        k = s // 2
        if s % 2 == 0:
            return (self.A[k][2], self.A[k][3]) if k >= 0 else (self.B[-k][4], self.B[-k][5])
        return (self.A[k][4], self.A[k][5]) if k >= 0 else (self.B[-k][2], self.B[-k][3])

    def lean(self):
        st, nm = self.st, self.name
        Pc, P, N0, a, b = st.Pc, st.P, self.N0, self.a, self.b
        cond = ' ∨ '.join('i %% %d = %d' % (Pc, r) for r in self.R)
        o = []
        o.append('/-- A word of %s as it is read from a start: letter `i` is c when `i` is in the residues %s modulo %d. -/' % (st.name, self.R, Pc))
        o.append('def %s : ℤ → Bool := fun i => decide (%s)\n' % (nm, cond))
        mk = lambda t: '⟨%s⟩' % ', '.join(map(str, t))
        for side, T in (('A', self.A), ('B', self.B)):
            o.append('/-! The table of `%s` going %s: its first %d rows (each from the one before by `next`), and the period. -/\n'
                     % (nm, 'up' if side == 'A' else 'down', N0 + P + 1))
            o.append('theorem tbl%s_%s_0 : run%s %s 0 = %s := rfl\n' % (side, nm, side, nm, mk(T[0])))
            for i in range(1, N0 + P + 1):
                o.append('theorem tbl%s_%s_%d : run%s %s %d = %s := by' % (side, nm, i, side, nm, i, mk(T[i])))
                o.append('  have h := tbl%s_%s_%d' % (side, nm, i - 1))
                o.append('  unfold run%s at h ⊢' % side)
                o.append('  rw [run_succ, h]')
                o.append('  first | rfl | simp [next, nL1, nL2, nU1, nU2, %s]\n' % nm)
            o.append('theorem per%s_%s (n : ℕ) (hn : %d ≤ n) :\n    run%s %s n = shift (%d * ((n - %d) / %d)) (%d * ((n - %d) / %d)) (run%s %s (%d + (n - %d) %% %d)) := by'
                     % (side, nm, N0, side, nm, a, N0, P, b, N0, P, side, nm, N0, N0, P))
            o.append('  have h1 := tbl%s_%s_%d' % (side, nm, N0 + P))
            o.append('  have h0 := tbl%s_%s_%d' % (side, nm, N0))
            o.append('  unfold run%s at h1 h0 ⊢' % side)
            o.append('  refine run_periodic _ _ %d %d %d %d (fun n _ => ?_) ?_ n hn' % (N0, P, a, b))
            o.append('  · simp only [%s, decide_eq_decide]' % nm)
            o.append('    omega')
            o.append('  · rw [show (%d : ℕ) + %d = %d from rfl, h1, h0]' % (N0, P, N0 + P))
            o.append('    rfl\n')
            for f in (2, 3, 4, 5):
                fname = FIELDS[f]
                sh = a if f % 2 == 0 else b
                X = '(run%s %s n).%s' % (side, nm, fname)
                cl = ['(n = %d ∧ %s = %d)' % (i, X, T[i][f]) for i in range(N0)]
                cl += ['(%d ≤ n ∧ (n - %d) %% %d = %d ∧ %s = %d + %d * ((n - %d) / %d))' % (N0, N0, P, r, X, T[N0 + r][f], sh, N0, P) for r in range(P)]
                o.append('theorem f%s_%s_%s (n : ℕ) :\n    %s := by' % (side, nm, fname, ' ∨\n    '.join(cl)))
                ind = '  '
                if N0 > 0:
                    o.append('  rcases Nat.lt_or_ge n %d with hn | hn' % N0)
                    o.append('  · interval_cases n')
                    for i in range(N0):
                        o.append('    · rw [tbl%s_%s_%d]; decide' % (side, nm, i))
                    o.append('  · have hp := per%s_%s n hn' % (side, nm))
                    ind = '    '
                else:
                    o.append('  have hn : 0 ≤ n := Nat.zero_le n')
                    o.append('  have hp := per%s_%s n hn' % (side, nm))
                o.append(ind + 'have hr := Nat.mod_lt (n - %d) (show 0 < %d by norm_num)' % (N0, P))
                o.append(ind + 'rcases (show %s from by omega) with hr | %s' % (' ∨ '.join('(n - %d) %% %d = %d' % (N0, P, r) for r in range(P)), ' | '.join(['hr'] * (P - 1))))
                for r in range(P):
                    o.append(ind + '· rw [hr, show run%s %s (%d + %d) = %s from tbl%s_%s_%d] at hp' % (side, nm, N0, r, mk(T[N0 + r]), side, nm, N0 + r))
                    if N0 + r > 0:
                        o.append(ind + '  iterate %d right' % (N0 + r))
                    if r < P - 1:
                        o.append(ind + '  left')
                    o.append(ind + '  exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩')
                o.append('')
        return '\n'.join(o)

class Stacking:
    def __init__(self, name, Pc, Rc, Pe, e_lean, e_py, P):
        self.name, self.Pc, self.Rc, self.Pe, self.e_lean, self.e, self.P = name, Pc, Rc, Pe, e_lean, e_py, P
        for k in range(-30, 30):
            assert (self.e(k) == self.e(k - 1)) == ((k % Pc) in Rc)
        h = [0]
        for k in range(Pe):
            h.append(h[-1] + (1 if self.e(k) else -1))
        assert h[Pe] == 0
        self.h = h[:Pe]
        self.words = {}

    def hagg(self, k): return self.h[k % self.Pe]

    def word(self, R):
        key = tuple(sorted(R))
        if key not in self.words:
            self.words[key] = Word(self, key)
        return self.words[key]

    def lean_head(self):
        o = []
        nm = self.name
        o.append('/-! ## %s -/\n' % nm)
        o.append('/-- The Hägg signs of %s. -/' % nm)
        o.append('def e%s : ℤ → Bool := %s\n' % (nm, self.e_lean))
        tab = ''.join('if k %% %d = %d then %s else ' % (self.Pe, r, lit(self.h[r])) for r in range(self.Pe - 1)) + lit(self.h[self.Pe - 1])
        o.append('theorem w_%s (t : ℤ) : w e%s t = (fun k : ℤ => %s) (t / 2) := by' % (nm, nm, tab))
        o.append('  unfold w')
        o.append('  refine hagg_unique e%s (fun k : ℤ => %s) (by simp) (fun k => ?_) _' % (nm, tab))
        o.append('  simp only [sgn, e%s, decide_eq_true_eq]' % nm)
        o.append('  split_ifs <;> omega\n')
        return '\n'.join(o)

class Kind:
    """Atoms of bilayer class k (mod Pc), lower (p = 0) or upper (p = 1)."""
    def __init__(self, st, k, p):
        self.st, self.k, self.p = st, k, p
        Pc = st.Pc
        if p == 0:
            R = [r for r in range(Pc) if ((r + k) % Pc) in st.Rc]
        else:
            R = [r for r in range(Pc) if ((k - r) % Pc) in st.Rc]
        self.word = st.word(R)
        self.sig = 1 if p == 0 else -1
        self.tau = 2 * k + p
        self.M = 2 * Pc
        self.name = '%s_%d' % (st.name, self.tau)
        self.a = self.word.a
        self.b = self.word.b
        S = 2 * NN - 4
        self.data = {}
        for s in range(-S, S + 1):
            d, kap = self.word.d(s)
            ws = set()
            for twin in (0, Pc):
                t0 = self.tau + 2 * twin
                ws.add(abs(st.hagg((t0 + self.sig * s) // 2) - st.hagg(t0 // 2)))
            assert len(ws) == 1
            self.data.setdefault(d, []).append((s, kap, ws.pop()))
        # the periodic regime
        P2 = 2 * st.P
        def periodic_from(m):
            for j in range(12):
                cur = sorted(self.data[m + self.a * j])
                nx = sorted((s + (P2 if s > 0 else -P2), kap + self.b, v) for (s, kap, v) in cur)
                if nx != sorted(self.data[m + self.a * (j + 1)]):
                    return False
            return True
        B = 0
        for m in range(60, 0, -1):
            if not periodic_from(m):
                B = m
                break
        self.B = max(B, 1)
        # counts
        def ball4(n):
            tot = 0
            for d in range(n + 1):
                for (s, kap, v) in self.data[d]:
                    tot += 4 * (3 * n * n + 3 * n + 1) - 12 * n * kap + 3 * kap * (kap - 2) - v * v
            return tot
        self.b4 = [ball4(n) for n in range(100)]
        self.c4 = [1 * 4] + [self.b4[n] - self.b4[n - 1] for n in range(1, 100)]
        assert all(c % 4 == 0 for c in self.c4)
        self.seq = [c // 4 for c in self.c4]

    def T(self, s, j=False):
        """Lean text of the layer t0 + sig*(s + sign(s)*2P*j)."""
        v = self.sig * s
        txt = 't0 + %d' % v if v >= 0 else 't0 - %d' % (-v)
        if j:
            sl = self.sig * (1 if s > 0 else -1) * 2 * self.st.P
            txt += (' + %d * (j : ℤ)' % sl) if sl > 0 else (' - %d * (j : ℤ)' % (-sl))
        return txt

    def idx(self, rho):
        base = '%d + %d * j + 1' % (self.B, self.a)
        return base if rho == 0 else base + ' + %d' % rho

    def lean(self):
        st, nm, wn = self.st, self.name, self.word.name
        e = 'e' + st.name
        ht = '(ht : t0 %% %d = %d)' % (self.M, self.tau)
        sexp = 't - t0' if self.p == 0 else 't0 - t'
        o = []
        o.append('/-! ### %s, atoms of the layers `t0 ≡ %d (mod %d)` -/\n' % (st.name, self.tau, self.M))
        for fn, C, g in (('arrive', 'arriveC', 'd0'), ('cost', 'costC', 'k0')):
            o.append('theorem %s_%s (t0 t : ℤ) %s : %s %s t0 t = %s %s (%s) := by' % (fn, nm, ht, fn, e, g, wn, sexp))
            o.append('  unfold %s %s' % (fn, C))
            o.append('  rw [%s (by omega)]' % ('ite_eq_left' if self.p == 0 else 'ite_eq_right'))
            o.append('  congr 1')
            o.append('  funext i')
            o.append('  simp only [isC, %s, %s, decide_eq_decide]' % (e, wn))
            o.append('  omega\n')

        def data_lemma(lname, m_txt, rows, withj):
            jb = ' (j : ℕ)' if withj else ''
            Ts = [self.T(s, withj) for (s, kap, v) in rows]
            lst = '([%s] : List ℤ)' % ', '.join(Ts)
            parts = ['New %s t0 (%s) = %s.toFinset' % (e, m_txt, lst), '%s.Nodup' % lst]
            for (s, kap, v), T in zip(rows, Ts):
                parts.append('cost %s t0 (%s) = %d%s' % (e, T, kap, (' + %d * j' % self.b) if withj else ''))
            for (s, kap, v), T in zip(rows, Ts):
                parts.append('(w %s (%s) - w %s t0 = %d ∨ w %s (%s) - w %s t0 = -%d)' % (e, T, e, v, e, T, e, v))
            o.append('theorem %s (t0 : ℤ) %s%s :\n    %s := by' % (lname, ht, jb, ' ∧\n    '.join(parts)))
            o.append('  refine ⟨?_, ?_, %s⟩' % ', '.join(['?_'] * (2 * len(rows))))
            o.append('  · ext t')
            o.append('    rw [mem_New, arrive_%s t0 t ht]' % nm)
            o.append('    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]')
            o.append('    split_ifs')
            for sd, fl, arg in (('A', 'y1', '((%s) / 2).toNat'), ('B', 'z1', '(-((%s) / 2)).toNat'), ('A', 'z1', '((%s) / 2).toNat'), ('B', 'y1', '(-((%s) / 2)).toNat')):
                o.append('    · have hs := f%s_%s_%s %s' % (sd, wn, fl, arg % sexp))
                o.append('      omega')
            o.append('  · simp <;> omega')
            for T in Ts:
                sx = ('%s - t0' % T) if self.p == 0 else ('t0 - (%s)' % T)
                o.append('  · rw [cost_%s t0 _ ht]' % nm)
                o.append('    simp only [k0, kL, kU]')
                o.append('    split_ifs')
                for sd, fl, arg in (('A', 'y2', '((%s) / 2).toNat'), ('B', 'z2', '(-((%s) / 2)).toNat'), ('A', 'z2', '((%s) / 2).toNat'), ('B', 'y2', '(-((%s) / 2)).toNat')):
                    o.append('    · have hs := f%s_%s_%s %s' % (sd, wn, fl, arg % sx))
                    o.append('      omega')
            for _ in rows:
                o.append('  · simp only [w_%s]' % st.name)
                o.append('    split_ifs <;> omega')
            o.append('')

        def nkq_lemma(lname, dname, m_txt, rows, withj):
            jb = ' (j : ℕ)' if withj else ''
            n = len(rows)
            b = self.b
            def K(j): return sum(kap + b * j for (s, kap, v) in rows)
            def Q(j): return sum(3 * (kap + b * j) * (kap + b * j - 2) - v * v for (s, kap, v) in rows)
            if withj:
                k1 = K(1) - K(0)
                q2 = (Q(2) - 2 * Q(1) + Q(0)) // 2
                q1 = Q(1) - Q(0) - q2
                Kt = '%s + %s * (j : ℤ)' % (lit(K(0)), lit(k1))
                Qt = '%s + %s * (j : ℤ) + %s * (j : ℤ) ^ 2' % (lit(Q(0)), lit(q1), lit(q2))
                for j in range(5):
                    assert K(j) == K(0) + k1 * j and Q(j) == Q(0) + q1 * j + q2 * j * j
            else:
                Kt, Qt = lit(K(0)), lit(Q(0))
            o.append('theorem %s (t0 : ℤ) %s%s :\n    Nm %s t0 (%s) = %d ∧ Km %s t0 (%s) = %s ∧\n    Qm %s t0 (%s) = %s := by'
                     % (lname, ht, jb, e, m_txt, n, e, m_txt, Kt, e, m_txt, Qt))
            cs = ['c%d' % i for i in range(n)]
            ws = ['w%d' % i for i in range(n)]
            o.append('  obtain ⟨hN, hnd, %s⟩ := %s t0 ht%s' % (', '.join(cs + ws), dname, ' j' if withj else ''))
            o.append('  obtain ⟨h1, h2, h3⟩ := sums_of_list %s t0 _ _ hnd hN' % e)
            o.append('  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,')
            o.append('    %s] at h1 h2 h3' % ', '.join(cs + ['sq_of %s' % x for x in ws]))
            o.append('  refine ⟨?_, ?_, ?_⟩')
            o.append('  · rw [h1]; all_goals norm_num')
            o.append('  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)')
            o.append('  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)\n')
            return (n, K, Q)

        B, a = self.B, self.a
        small = {}
        for m in range(1, B + 1):
            rows = sorted(self.data[m])
            data_lemma('dats_%s_%d' % (nm, m), str(m), rows, False)
            small[m] = nkq_lemma('nkqs_%s_%d' % (nm, m), 'dats_%s_%d' % (nm, m), str(m), rows, False)
        cls = {}
        for rho in range(a):
            rows = sorted(self.data[B + 1 + rho])
            data_lemma('dat_%s_%d' % (nm, rho), self.idx(rho), rows, True)
            cls[rho] = nkq_lemma('nkq_%s_%d' % (nm, rho), 'dat_%s_%d' % (nm, rho), self.idx(rho), rows, True)

        # partial sums over range (B + a*j + 1)
        def Nat(m):
            if m == 0: return 1
            if m <= B: return small[m][0]
            return cls[(m - B - 1) % a][0]
        def Kat(m):
            if m == 0: return 0
            if m <= B: return small[m][1](0)
            return cls[(m - B - 1) % a][1]((m - B - 1) // a)
        def Qat(m):
            if m == 0: return 0
            if m <= B: return small[m][2](0)
            return cls[(m - B - 1) % a][2]((m - B - 1) // a)
        def SN(n): return sum(Nat(m) for m in range(n + 1))
        def SK(n): return sum(Kat(m) for m in range(n + 1))
        def quad(f):
            f0, f1, f2 = f(0), f(1), f(2)
            c2 = Fraction(f2 - 2 * f1 + f0, 2)
            c1 = f1 - f0 - c2
            assert c2.denominator == 1 and c1.denominator == 1
            for j in range(8):
                assert f(j) == f0 + c1 * j + c2 * j * j
            return '%s + %s * (j : ℤ) + %s * (j : ℤ) ^ 2' % (lit(f0), lit(int(c1)), lit(int(c2)))
        sfacts = lambda i: ', '.join('(nkqs_%s_%d t0 ht).%s' % (nm, m, i) for m in range(1, B + 1))
        for S, fn, i, z in (('N', SN, '1', 'Nm_zero'), ('K', SK, '2.1', 'Km_zero')):
            o.append('theorem sum%s_%s (t0 : ℤ) %s (j : ℕ) :\n    ∑ m ∈ range (%d + %d * j + 1), %sm %s t0 m = %s := by'
                     % (S, nm, ht, B, a, S, e, quad(lambda j: fn(B + a * j))))
            o.append('  induction j with')
            o.append('  | zero => norm_num [Finset.sum_range_succ, %s, %s]' % (z, sfacts(i)))
            o.append('  | succ j ih =>')
            o.append('    rw [show %d + %d * (j + 1) + 1 = %d + %d * j + 1 + %d from by ring, sum_block%d, ih, %s]'
                     % (B, a, B, a, a, a, ', '.join('(nkq_%s_%d t0 ht j).%s' % (nm, r, i) for r in range(a))))
            o.append('    push_cast; ring\n')

        # the counts
        def AF(n):
            M = n + 1
            return (4 * (3 * M * M + 3 * M + 1) * Nat(M) - 12 * M * Kat(M) + Qat(M) + 24 * M * SN(n) - 12 * SK(n))
        for n in range(60):
            assert AF(n) == self.c4[n + 1], (nm, n)
        for i in range(B):
            o.append('theorem cnts_%s_%d (t0 : ℤ) %s :\n    4 * ((Ball %s t0 (%d + 1) \\ Ball %s t0 %d).ncard : ℤ) = %d := by'
                     % (nm, i, ht, e, i, e, i, self.c4[i + 1]))
            o.append('  rw [four_count_succ]')
            o.append('  unfold arrivalForm')
            fs = ', '.join('(nkqs_%s_%d t0 ht).1, (nkqs_%s_%d t0 ht).2.1, (nkqs_%s_%d t0 ht).2.2' % (nm, m, nm, m, nm, m) for m in range(1, i + 2))
            o.append('  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, %s]\n' % fs)
        for rho in range(a):
            nidx = '%d + %d * j' % (B, a) + ('' if rho == 0 else ' + %d' % rho)
            o.append('theorem cnt_%s_%d (t0 : ℤ) %s (j : ℕ) :\n    4 * ((Ball %s t0 (%s + 1) \\ Ball %s t0 (%s)).ncard : ℤ) =\n      %s := by'
                     % (nm, rho, ht, e, nidx, e, nidx, quad(lambda j: self.c4[B + a * j + rho + 1])))
            o.append('  rw [four_count_succ]')
            o.append('  unfold arrivalForm')
            rw = []
            if rho > 0:
                o.append('  rw [show %d + %d * j + %d + 1 = %d + %d * j + 1 + %d from by ring]' % (B, a, rho, B, a, rho))
                rw.append('sum_pre%d (Nm %s t0) (%d + %d * j + 1)' % (rho, e, B, a))
                rw.append('sum_pre%d (Km %s t0) (%d + %d * j + 1)' % (rho, e, B, a))
            rw += ['sumN_%s t0 ht' % nm, 'sumK_%s t0 ht' % nm]
            for r in range(rho):
                rw += ['(nkq_%s_%d t0 ht j).1' % (nm, r), '(nkq_%s_%d t0 ht j).2.1' % (nm, r)]
            if rho == 0:
                rw += ['(nkq_%s_%d t0 ht j).1' % (nm, rho), '(nkq_%s_%d t0 ht j).2.1' % (nm, rho), '(nkq_%s_%d t0 ht j).2.2' % (nm, rho)]
                o.append('  rw [%s]' % ', '.join(rw))
            else:
                o.append('  rw [%s]' % ', '.join(rw))
                o.append('  rw [(nkq_%s_%d t0 ht j).1, (nkq_%s_%d t0 ht j).2.1, (nkq_%s_%d t0 ht j).2.2]' % (nm, rho, nm, rho, nm, rho))
            o.append('  push_cast; ring\n')
        return '\n'.join(o)

class Seq:
    """One sequence: the kinds that share it; the closed form per residue, found by fitting and checked in Lean."""
    def __init__(self, name, title, kinds):
        self.name, self.title, self.kinds = name, title, kinds
        k0 = kinds[0]
        for k in kinds:
            assert k.seq == k0.seq, name
        self.seq = k0.seq
        self.a = k0.a
        a = self.a
        self.polys = []
        den = 1
        for r in range(a):
            ns = [n for n in range(40, 40 + 3 * a) if n % a == r]
            n0, n1, n2 = ns
            y0, y1, y2 = (Fraction(self.seq[n]) for n in ns)
            c2 = (y2 - 2 * y1 + y0) / (2 * a * a)
            c1 = (y1 - y0) / a - c2 * (n0 + n1)
            c0 = y0 - c1 * n0 - c2 * n0 * n0
            self.polys.append((c2, c1, c0))
            for c in (c2, c1, c0):
                den = den * c.denominator // gcd(den, c.denominator)
        self.D = den
        self.valid = 1
        for n in range(99, 0, -1):
            c2, c1, c0 = self.polys[n % a]
            if c2 * n * n + c1 * n + c0 != self.seq[n]:
                self.valid = n + 1
                break
        assert self.valid == 1 or self.valid <= min(k.B for k in kinds) + 1, (name, self.valid)

    def lean(self):
        nm, a, D = self.name, self.a, self.D
        st = self.kinds[0].st
        e = 'e' + st.name
        o = []
        def P(r):
            c2, c1, c0 = (int(c * D) for c in self.polys[r])
            return '%s * (n : ℤ) ^ 2 + %s * (n : ℤ) + %s' % (lit(c2), lit(c1), lit(c0))
        body = ''.join('if n %% %d = %d then %s\n    else ' % (a, r, P(r)) for r in range(a - 1)) + P(a - 1)
        o.append('/-- The closed form of %s, times %d: a quadratic in the distance `n` for each residue of `n` modulo %d. -/' % (self.title, D, a))
        o.append('def form_%s (n : ℕ) : ℤ :=\n    %s\n' % (nm, body))
        V = self.valid - 1   # the theorem holds at n + 1 for n ≥ V
        for k in self.kinds:
            kn = k.name
            B = k.B
            ht = '(ht : t0 %% %d = %d)' % (k.M, k.tau)
            hv = ' (hn : %d ≤ n)' % V if V > 0 else ''
            o.append('theorem count_%s (t0 : ℤ) %s (n : ℕ)%s :\n    %d * ((Ball %s t0 (n + 1) \\ Ball %s t0 n).ncard : ℤ) = form_%s (n + 1) := by'
                     % (kn, ht, hv, D, e, e, nm))
            alts = ['n = %d' % i for i in range(V, B)] + ['%d ≤ n' % B]
            pats = ['rfl'] * (B - V) + ['hB']
            o.append('  rcases (show %s from by omega) with %s' % (' ∨ '.join(alts), ' | '.join(pats)))
            for i in range(V, B):
                o.append('  · have h := cnts_%s_%d t0 ht' % (kn, i))
                o.append('    norm_num [form_%s] at h ⊢' % nm)
                o.append('    linarith')
            o.append('  · obtain ⟨j, hj⟩ : ∃ j : ℕ, %s :=\n      ⟨(n - %d) / %d, by omega⟩'
                     % (' ∨ '.join(('n = %d + %d * j + %d' % (B, a, r)) if r else ('n = %d + %d * j' % (B, a)) for r in range(a)), B, a))
            o.append('    rcases hj with %s' % ' | '.join(['rfl'] * a))
            for r in range(a):
                o.append('    · have h := cnt_%s_%d t0 ht j' % (kn, r))
                o.append('      unfold form_%s' % nm)
                o.append('      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)')
            o.append('')
        return '\n'.join(o), V

HEAD = """module

public import Mathlib
public import HaggSum
public import CellContact
public import CellContactLaw
%s

@[expose] public section

/-!
# %s

%s

This file is written by the script `gen_closed.py` (study 2026-12-22-cellcontact-closed-forms): the tables, the layers first
reached at each step, their costs and Hägg sums were found by computation and are checked here, line by line, by `omega`,
`ring` and `rfl`. Scheme (general lemmas in `CellContactClosed.Base`): `tbl*` the first rows of the table of the word;
`per*` its period up to added constants (`run_periodic`); `f*` every row in closed form; `dat*` the layers first reached at
a step with their costs and Hägg sums; `nkq*` the three sums of the step; `sumN*`, `sumK*` their partial sums; `cnt*` the
count (`four_count_succ`); `count_*` the closed form.

With Claude (Anthropic).
-/

open Finset

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false

namespace CellContact

open HaggSum
"""

def main():
    st4 = Stacking('4H', 2, [0], 4, 'fun k => decide ((k + 1) % 4 < 2)', lambda k: (k + 1) % 4 < 2, 4)
    st6 = Stacking('6H', 3, [0, 1], 6, 'fun k => decide ((k + 1) % 6 < 3)', lambda k: (k + 1) % 6 < 3, 6)
    S = {
        'hex4H': (st4, 'the cell-contact sequence of the atoms of the h bilayers of 4H', [(1, 0), (1, 1)]),
        'cub4H': (st4, 'the cell-contact sequence of the atoms of the c bilayers of 4H', [(0, 0), (0, 1)]),
        'a6H': (st6, 'the cell-contact sequence of 6H, lower atoms of the first c bilayer and upper atoms of the second', [(0, 0), (1, 1)]),
        'b6H': (st6, 'the cell-contact sequence of 6H, upper atoms of the first c bilayer and lower atoms of the second', [(0, 1), (1, 0)]),
        'h6H': (st6, 'the cell-contact sequence of the atoms of the h bilayers of 6H', [(2, 0), (2, 1)]),
    }
    FILES = {
        'H4': (['hex4H', 'cub4H'], True, 'public import CellContactClosed.Base', 'The cell-contact sequences of 4H in closed form',
               'The Hägg signs of 4H are `+ + − −` in turn (letters c, h). `count_4H_2`, `count_4H_3`: the atoms of the h bilayers;\n`count_4H_0`, `count_4H_1`: the atoms of the c bilayers.'),
        'H6a': (['a6H'], True, 'public import CellContactClosed.Base', 'The cell-contact sequences of 6H in closed form, part 1',
                'The Hägg signs of 6H are `+ + + − − −` in turn (letters c, c, h). `count_6H_0`, `count_6H_3`: the lower atoms of the\nfirst c bilayer and the upper atoms of the second.'),
        'H6b': (['b6H'], False, 'public import CellContactClosed.Base\npublic import CellContactClosed.H6a', 'The cell-contact sequences of 6H in closed form, part 2',
                '`count_6H_1`, `count_6H_2`: the upper atoms of the first c bilayer and the lower atoms of the second.'),
        'H6h': (['h6H'], False, 'public import CellContactClosed.Base\npublic import CellContactClosed.H6a', 'The cell-contact sequences of 6H in closed form, part 3',
                '`count_6H_4`, `count_6H_5`: the atoms of the h bilayers, from distance 6 on; `cnts_6H_4_*`, `cnts_6H_5_*`: distances 1 to 5.'),
    }
    which = sys.argv[1]
    names, head, imports, title, doc = FILES[which]
    out, info = [HEAD % (imports, title, doc)], []
    heads, words = set(), set()
    for sname in names:
        st, title, ks = S[sname]
        kinds = [Kind(st, k, p) for (k, p) in ks]
        sq = Seq(sname, title, kinds)
        if st.name not in heads and head:
            heads.add(st.name)
            out.append(st.lean_head())
        for k in kinds:
            if k.word.name not in words:
                words.add(k.word.name)
                out.append(k.word.lean())
        for k in kinds:
            out.append(k.lean())
        txt, V = sq.lean()
        out.append(txt)
        info.append('%s: times %d, period %d, valid from n = %d, kinds %s, B = %s, N0 = %s, shift (%d, %d); terms %s'
                    % (sname, sq.D, sq.a, V + 1, [k.name for k in kinds], [k.B for k in kinds], [k.word.N0 for k in kinds],
                       kinds[0].a, kinds[0].b, sq.seq[:16]))
        for r in range(sq.a):
            info.append('   n = %d mod %d: a(n) = %s n^2 + %s n + %s' % ((r, sq.a) + tuple(str(c) for c in sq.polys[r])))
    out.append('end CellContact')
    sys.stderr.write('\n'.join(info) + '\n')
    print('\n'.join(out))

main()
