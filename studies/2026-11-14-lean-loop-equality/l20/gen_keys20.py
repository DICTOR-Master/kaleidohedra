# Rewrites the "U20 has no repeated class" block of Orbits20.lean (run after gen_orbits20.py; argument: path of Orbits20.lean).
# 3 Dec: the single declaration U20_keys (decide on Nodup of 536 Finset power-sum keys) peaked at 12.9 GB in con-ron
# checked alone, and a Nodup decide on 536 literal integers still took 12 s and about 6.5 GB in one declaration. Here the
# keys are integers read from the four entries of each quadruple (liKey; equal to the power-sum key of the set when the
# four points are distinct), written as nine literal lists (one per chunk U20c_i, kernel-checked by lk20_i), and the
# no-repeat check is split into 9 within-chunk checks (nb20_i) and 36 between-chunk checks (dj20_i_j), each small.
import re, sys
fn = sys.argv[1]
s = open(fn).read()
U = []
for c in range(9):
    i = s.index("def U20c%d " % c); j = s.index("]\n", i)
    body = s[s.index("[", i) + 1:j]
    U.append([[(int(m[0]), int(m[1])), (int(m[2]), int(m[3])), (int(m[4]), int(m[5])), (int(m[6]), int(m[7]))]
              for m in re.findall(r"\(\((-?\d+), (-?\d+)\), \((-?\d+), (-?\d+)\), \((-?\d+), (-?\d+)\), \((-?\d+), (-?\d+)\)\)", body)])
pc = lambda p: (p[0] + 64) * 128 + (p[1] + 64)
def key(q):
    a = [pc(p) for p in q]
    return sum(a) + 2 ** 17 * sum(x * x for x in a) + 2 ** 48 * sum(x ** 3 for x in a)
K = [[key(q) for q in ch] for ch in U]
allk = [k for ch in K for k in ch]
assert len(allk) == 536 and len(set(allk)) == 536
out = ["""def pcS (p : ℤ × ℤ) : ℤ := (p.1 + 64) * 128 + (p.2 + 64)

/-- A key of a four-point set from three power sums of its point codes: different keys mean different sets. -/
def iKey (S : Finset (ℤ × ℤ)) : ℤ := (∑ p ∈ S, pcS p) + 2 ^ 17 * (∑ p ∈ S, pcS p ^ 2) + 2 ^ 48 * (∑ p ∈ S, pcS p ^ 3)

/-- The same key read from the four entries of a quadruple. -/
def liKey (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : ℤ :=
  (pcS q.1 + pcS q.2.1 + pcS q.2.2.1 + pcS q.2.2.2) +
    2 ^ 17 * (pcS q.1 ^ 2 + pcS q.2.1 ^ 2 + pcS q.2.2.1 ^ 2 + pcS q.2.2.2 ^ 2) +
    2 ^ 48 * (pcS q.1 ^ 3 + pcS q.2.1 ^ 3 + pcS q.2.2.1 ^ 3 + pcS q.2.2.2 ^ 3)

theorem iKey_toSet {q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)} (h : dist4B q = true) : iKey (toSet q) = liKey q := by
  simp only [dist4B, Bool.and_eq_true, bne_iff_ne, ne_eq] at h
  obtain ⟨⟨⟨⟨⟨d12, d13⟩, d14⟩, d23⟩, d24⟩, d34⟩ := h
  have n1 : q.1 ∉ ({q.2.1, q.2.2.1, q.2.2.2} : Finset (ℤ × ℤ)) := by simp [d12, d13, d14]
  have n2 : q.2.1 ∉ ({q.2.2.1, q.2.2.2} : Finset (ℤ × ℤ)) := by simp [d23, d24]
  have n3 : q.2.2.1 ∉ ({q.2.2.2} : Finset (ℤ × ℤ)) := by simp [d34]
  simp only [iKey, liKey, toSet, Finset.sum_insert n1, Finset.sum_insert n2, Finset.sum_insert n3, Finset.sum_singleton]
  ring

/-- No repeated entry, as a Boolean check. -/
def nodupB : List ℤ → Bool
  | [] => true
  | x :: l => !(l.contains x) && nodupB l

theorem nodup_of_nodupB : ∀ {l : List ℤ}, nodupB l = true → l.Nodup
  | [], _ => List.nodup_nil
  | x :: l, h => by
    simp only [nodupB, Bool.and_eq_true, Bool.not_eq_true'] at h
    refine List.nodup_cons.mpr ⟨fun hx => ?_, nodup_of_nodupB h.2⟩
    have := List.contains_iff_mem.mpr hx
    simp_all

/-- A list of chunks without repeats inside a chunk and without common entries between two chunks has no repeats. -/
theorem nodup_flatten_chunks : ∀ (L : List (List ℤ)), (∀ c ∈ L, nodupB c = true) →
    L.Pairwise (fun c d => disjZ c d = true) → L.flatten.Nodup
  | [], _, _ => List.nodup_nil
  | c :: L, h1, h2 => by
    rw [List.flatten_cons, List.nodup_append]
    obtain ⟨h2a, h2b⟩ := List.pairwise_cons.mp h2
    refine ⟨nodup_of_nodupB (h1 c (List.mem_cons_self ..)),
      nodup_flatten_chunks L (fun d hd => h1 d (List.mem_cons_of_mem _ hd)) h2b, ?_⟩
    intro a ha b hb hab
    obtain ⟨d, hd, hbd⟩ := List.mem_flatten.mp hb
    exact disjZ_iff.mp (h2a d hd) a ha (hab ▸ hbd)
"""]
for c in range(9):
    out.append(f"def LK20c{c} : List ℤ := [{', '.join(map(str, K[c]))}]\n")
for c in range(9):
    out.append(f"set_option maxHeartbeats 0 in\ntheorem lk20_{c} : U20c{c}.map liKey = LK20c{c} := by decide +kernel\n")
for c in range(9):
    out.append(f"theorem nb20_{c} : nodupB LK20c{c} = true := by decide +kernel\n")
for c in range(9):
    for d in range(c + 1, 9):
        out.append(f"theorem dj20_{c}_{d} : disjZ LK20c{c} LK20c{d} = true := by decide +kernel\n")
lks = ", ".join(f"LK20c{c}" for c in range(9))
out.append(f"""theorem U20_keys : (U20.map liKey).Nodup := by
  have e : U20.map liKey = [{lks}].flatten := by
    simp only [U20, List.map_append, {', '.join(f'lk20_{c}' for c in range(9))}, List.flatten_cons, List.flatten_nil,
      List.append_nil, List.append_assoc]
  rw [e]
  apply nodup_flatten_chunks
  · intro c hc
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hc
    rcases hc with {' | '.join(['rfl'] * 9)}
    exacts [{', '.join(f'nb20_{c}' for c in range(9))}]
  · simp only [List.pairwise_cons, List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq,
      List.Pairwise.nil, and_true, false_implies, implies_true, and_self, {', '.join(f'dj20_{c}_{d}' for c in range(9) for d in range(c + 1, 9))}]

theorem U20_nodup : (U20.map toSet).Nodup := by
  have e : U20.map liKey = (U20.map toSet).map iKey := by
    rw [List.map_map]
    refine List.map_congr_left fun q hq => ?_
    have h := List.all_eq_true.mp U20_ok q hq
    simp only [u18ok, Bool.and_eq_true] at h
    exact (iKey_toSet h.1.1.1.1.1).symm
  have h := U20_keys
  rw [e] at h
  exact List.Nodup.of_map _ h
""")
i = s.index("def pcS (p : ℤ × ℤ)")
j = s.index("def orb20c0 ")
s = s[:i] + "\n".join(out) + "\n" + s[j:]
open(fn, "w").write(s)
print("rewrote", fn)
