import Mathlib

/-!
# The atoms' sequences fix the polytype

Setting (rule paper #138, Theorem 2). A stacking is a periodic word `s : ℤ → ℤ` of signs `±1`
(the Hägg word); `S` is a running sum of it (`S (j+1) - S j = s (j+1)`). The atom at layer `i`
has up-sums `W S i k = |S (i+k) - S i|` and down-sums `V S i k = |S i - S (i-k)|`, and its
coordination sequence gives exactly these two sequences. `D S` is the SET of all these sequences,
over all atoms (no multiplicities, no labels saying which atom or which direction).

Main theorem `atoms_fix_polytype`: if two words `s`, `t` (periods may differ) have the same data,
then `t` is `s` shifted, possibly turned over, possibly with every sign changed:
`∃ c, ∃ ε ∈ {1, -1}, (∀ j, t j = ε * s (c + j)) ∨ (∀ j, t j = ε * s (c - j))`.

Proof. A component is *one-signed* when its walk never changes sign; then its successive
differences read off the word (`Reads`). A component is *good* (`Good`, a property of the
component and of the data set alone) when it never returns to 0 or when one of its values is
the largest value in the whole data. Every good component is one-signed (`reads_of_good`), and
some good component exists (`exists_good`: drift ≠ 0 gives one that never returns to 0; drift 0
gives one reaching the range max S - min S). Apply both to a good component of `t`, which is a
good component of `s` because the data sets are equal, and combine the two readings using
periodicity (`combine`).

Control: `control_no_sign_change` refutes the variant without the sign change (ε = 1 only).
-/

namespace HaggAllAtoms

/-- A Hägg word: signs ±1, periodic with some positive period. -/
def IsWord (s : ℤ → ℤ) : Prop :=
  (∀ j, s j = 1 ∨ s j = -1) ∧ ∃ n : ℤ, 0 < n ∧ ∀ j, s (j + n) = s j

/-- `S` is a running sum of `s`. -/
def IsRunSum (s S : ℤ → ℤ) : Prop := ∀ j, S (j + 1) - S j = s (j + 1)

/-- Up-sums of the atom at layer `i`. -/
def W (S : ℤ → ℤ) (i : ℤ) (k : ℕ) : ℤ := |S (i + k) - S i|

/-- Down-sums of the atom at layer `i`. -/
def V (S : ℤ → ℤ) (i : ℤ) (k : ℕ) : ℤ := |S i - S (i - k)|

/-- The data: the set of all atoms' sequences, up and down. -/
def D (S : ℤ → ℤ) : Set (ℕ → ℤ) := {f | ∃ i, f = W S i ∨ f = V S i}

/-- The successive differences of `f` read off the word `s`, forwards or backwards, up to sign. -/
def Reads (s : ℤ → ℤ) (f : ℕ → ℤ) : Prop :=
  ∃ e : ℤ, (e = 1 ∨ e = -1) ∧ ∃ i : ℤ,
    (∀ k : ℕ, f (k + 1) - f k = e * s (i + k + 1)) ∨ (∀ k : ℕ, f (k + 1) - f k = e * s (i - k))

/-- A component chosen from the data alone: it never returns to 0, or it reaches the largest
value of the whole data set. -/
def Good (E : Set (ℕ → ℤ)) (f : ℕ → ℤ) : Prop :=
  (∀ k : ℕ, 0 < k → f k ≠ 0) ∨ (∃ k : ℕ, ∀ g ∈ E, ∀ m : ℕ, g m ≤ f k)

lemma memW (S : ℤ → ℤ) (i : ℤ) : W S i ∈ D S := by
  show ∃ j, W S i = W S j ∨ W S i = V S j
  exact ⟨i, Or.inl rfl⟩

lemma memV (S : ℤ → ℤ) (i : ℤ) : V S i ∈ D S := by
  show ∃ j, V S i = W S j ∨ V S i = V S j
  exact ⟨i, Or.inr rfl⟩

lemma mem_D_val {S : ℤ → ℤ} {g : ℕ → ℤ} (hg : g ∈ D S) (m : ℕ) : ∃ a b, g m = |S a - S b| := by
  obtain ⟨i, hi⟩ : ∃ i, g = W S i ∨ g = V S i := hg
  rcases hi with rfl | rfl
  · exact ⟨_, _, rfl⟩
  · exact ⟨_, _, rfl⟩

/-- Every difference `|S a - S b|` occurs as a value in the data. -/
lemma pair_val (S : ℤ → ℤ) (a b : ℤ) : ∃ f ∈ D S, ∃ k : ℕ, f k = |S a - S b| := by
  rcases le_total a b with h | h
  · obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (sub_nonneg.mpr h)
    refine ⟨W S a, memW S a, k, ?_⟩
    have : a + (k : ℤ) = b := by omega
    show |S (a + k) - S a| = |S a - S b|
    rw [this, abs_sub_comm]
  · obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (sub_nonneg.mpr h)
    refine ⟨V S a, memV S a, k, ?_⟩
    have : a - (k : ℤ) = b := by omega
    show |S a - S (a - k)| = |S a - S b|
    rw [this]

lemma W_step (S : ℤ → ℤ) (i : ℤ) (k : ℕ) :
    W S i (k + 1) - W S i k = |S (i + k + 1) - S i| - |S (i + k) - S i| := by
  simp only [W, Nat.cast_add, Nat.cast_one, add_assoc]

lemma V_step (S : ℤ → ℤ) (i : ℤ) (k : ℕ) :
    V S i (k + 1) - V S i k = |S i - S (i - k - 1)| - |S i - S (i - k)| := by
  simp only [V, Nat.cast_add, Nat.cast_one, sub_add_eq_sub_sub]

section reads
variable {s S : ℤ → ℤ} {i : ℤ}

lemma readsW (hS : IsRunSum s S) (h : ∀ m : ℕ, 0 ≤ S (i + m) - S i) : Reads s (W S i) :=
  ⟨1, Or.inl rfl, i, Or.inl fun k => by
    rw [W_step]
    have h1 := h (k + 1); have h2 := h k
    simp only [Nat.cast_add, Nat.cast_one, ← add_assoc] at h1
    rw [abs_of_nonneg h1, abs_of_nonneg h2]
    linarith [hS (i + k)]⟩

lemma readsW' (hS : IsRunSum s S) (h : ∀ m : ℕ, S (i + m) - S i ≤ 0) : Reads s (W S i) :=
  ⟨-1, Or.inr rfl, i, Or.inl fun k => by
    rw [W_step]
    have h1 := h (k + 1); have h2 := h k
    simp only [Nat.cast_add, Nat.cast_one, ← add_assoc] at h1
    rw [abs_of_nonpos h1, abs_of_nonpos h2]
    linarith [hS (i + k)]⟩

lemma readsV (hS : IsRunSum s S) (h : ∀ m : ℕ, 0 ≤ S i - S (i - m)) : Reads s (V S i) :=
  ⟨1, Or.inl rfl, i, Or.inr fun k => by
    rw [V_step]
    have h1 := h (k + 1); have h2 := h k
    simp only [Nat.cast_add, Nat.cast_one, sub_add_eq_sub_sub] at h1
    rw [abs_of_nonneg h1, abs_of_nonneg h2]
    have := hS (i - k - 1); rw [sub_add_cancel] at this
    linarith⟩

lemma readsV' (hS : IsRunSum s S) (h : ∀ m : ℕ, S i - S (i - m) ≤ 0) : Reads s (V S i) :=
  ⟨-1, Or.inr rfl, i, Or.inr fun k => by
    rw [V_step]
    have h1 := h (k + 1); have h2 := h k
    simp only [Nat.cast_add, Nat.cast_one, sub_add_eq_sub_sub] at h1
    rw [abs_of_nonpos h1, abs_of_nonpos h2]
    have := hS (i - k - 1); rw [sub_add_cancel] at this
    linarith⟩

end reads

/-- A walk with steps ±1 from 0 that never returns to 0 keeps one sign. -/
lemma nz (g : ℕ → ℤ) (h0 : g 0 = 0) (hstep : ∀ k, g (k + 1) - g k = 1 ∨ g (k + 1) - g k = -1)
    (hnz : ∀ k, 0 < k → g k ≠ 0) : (∀ m, 0 ≤ g m) ∨ (∀ m, g m ≤ 0) := by
  have g1 := hstep 0
  simp only [zero_add, h0, sub_zero] at g1
  rcases g1 with g1 | g1
  · left
    have key : ∀ m, 1 ≤ g (m + 1) := by
      intro m
      induction m with
      | zero => show 1 ≤ g 1; omega
      | succ m ih =>
        have h1 := hstep (m + 1); have h2 := hnz (m + 1 + 1) (by omega); omega
    intro m
    cases m with
    | zero => omega
    | succ m => have := key m; omega
  · right
    have key : ∀ m, g (m + 1) ≤ -1 := by
      intro m
      induction m with
      | zero => show g 1 ≤ -1; omega
      | succ m ih =>
        have h1 := hstep (m + 1); have h2 := hnz (m + 1 + 1) (by omega); omega
    intro m
    cases m with
    | zero => omega
    | succ m => have := key m; omega

/-- If `|S d - S c|` bounds every difference of `S`, then `c` is a lowest or a highest point. -/
lemma globalext {S : ℤ → ℤ} {c d : ℤ} (B : ∀ a b, |S a - S b| ≤ |S d - S c|) :
    (∀ y, S c ≤ S y) ∨ (∀ y, S y ≤ S c) := by
  rcases le_total (S c) (S d) with h | h
  · left; intro y
    have h1 := (abs_le.mp (B d y)).2
    rw [abs_of_nonneg (by linarith : (0 : ℤ) ≤ S d - S c)] at h1
    linarith
  · right; intro y
    have h1 := (abs_le.mp (B d y)).1
    rw [abs_of_nonpos (by linarith : S d - S c ≤ 0)] at h1
    linarith

/-- Every good component is one-signed, so it reads off the word. -/
lemma reads_of_good {s S : ℤ → ℤ} (hs : IsWord s) (hS : IsRunSum s S) {f : ℕ → ℤ}
    (hf : f ∈ D S) (hg : Good (D S) f) : Reads s f := by
  obtain ⟨i, hi⟩ : ∃ i, f = W S i ∨ f = V S i := hf
  rcases hi with rfl | rfl
  · rcases hg with hnz | ⟨k, hk⟩
    · rcases nz (fun m : ℕ => S (i + m) - S i) (by simp)
        (fun k => by
          show (S (i + ((k + 1 : ℕ) : ℤ)) - S i) - (S (i + k) - S i) = 1 ∨
            (S (i + ((k + 1 : ℕ) : ℤ)) - S i) - (S (i + k) - S i) = -1
          simp only [Nat.cast_add, Nat.cast_one, ← add_assoc]
          rcases hs.1 (i + k + 1) with h | h
          · left; linarith [hS (i + k)]
          · right; linarith [hS (i + k)])
        (fun k hk h0 => hnz k hk (by
          show |S (i + k) - S i| = 0
          rw [show S (i + k) - S i = 0 from h0, abs_zero])) with h | h
      · exact readsW hS h
      · exact readsW' hS h
    · have B : ∀ a b, |S a - S b| ≤ |S (i + k) - S i| := fun a b => by
        obtain ⟨g, hg, m, hm⟩ := pair_val S a b
        rw [← hm]; exact hk g hg m
      rcases globalext B with h | h
      · exact readsW hS (fun m => by linarith [h (i + m)])
      · exact readsW' hS (fun m => by linarith [h (i + m)])
  · rcases hg with hnz | ⟨k, hk⟩
    · rcases nz (fun m : ℕ => S i - S (i - m)) (by simp)
        (fun k => by
          show (S i - S (i - ((k + 1 : ℕ) : ℤ))) - (S i - S (i - k)) = 1 ∨
            (S i - S (i - ((k + 1 : ℕ) : ℤ))) - (S i - S (i - k)) = -1
          simp only [Nat.cast_add, Nat.cast_one, sub_add_eq_sub_sub]
          have := hS (i - k - 1); rw [sub_add_cancel] at this
          rcases hs.1 (i - k) with h | h
          · left; linarith
          · right; linarith)
        (fun k hk h0 => hnz k hk (by
          show |S i - S (i - k)| = 0
          rw [show S i - S (i - k) = 0 from h0, abs_zero])) with h | h
      · exact readsV hS h
      · exact readsV' hS h
    · have B : ∀ a b, |S a - S b| ≤ |S (i - k) - S i| := fun a b => by
        obtain ⟨g, hg, m, hm⟩ := pair_val S a b
        rw [← hm, abs_sub_comm]; exact hk g hg m
      rcases globalext B with h | h
      · exact readsV' hS (fun m => by linarith [h (i - m)])
      · exact readsV hS (fun m => by linarith [h (i - m)])

/-- The running sum drifts by `σ = S n - S 0` over each period. -/
lemma drift {s S : ℤ → ℤ} {n : ℤ} (hS : IsRunSum s S) (hper : ∀ j, s (j + n) = s j) :
    ∀ j, S (j + n) = S j + (S n - S 0) := by
  have step : ∀ j, S (j + 1 + n) - S (j + 1) = S (j + n) - S j := by
    intro j
    have h1 := hS (j + n); have h2 := hS j; have h3 := hper (j + 1)
    rw [show j + n + 1 = j + 1 + n by ring] at h1
    linarith
  intro j
  have key : S (j + n) - S j = S n - S 0 := by
    refine Int.induction_on j ?_ ?_ ?_
    · simp
    · intro i ih; linarith [step i]
    · intro i ih
      have := step (-(i : ℤ) - 1)
      rw [show -(i : ℤ) - 1 + 1 = -i by ring] at this
      linarith
  linarith

/-- Positive drift: some layer is a strict minimum of everything after it. -/
lemma exists_escape (S : ℤ → ℤ) (n σ : ℤ) (hn : 0 < n) (hσ : 0 < σ)
    (hd : ∀ j, S (j + n) = S j + σ) : ∃ i, ∀ k : ℕ, 0 < k → S i < S (i + k) := by
  obtain ⟨i0, hi0, hmin⟩ := Finset.exists_min_image (Finset.Ico 0 n) S ⟨0, by simp [hn]⟩
  have hq : ∀ q : ℕ, ∀ y, 0 ≤ y → y < n → S i0 ≤ S (y + q * n) := by
    intro q
    induction q with
    | zero => intro y h0 h1; simpa using hmin y (Finset.mem_Ico.mpr ⟨h0, h1⟩)
    | succ q ih =>
      intro y h0 h1
      rw [show y + ((q + 1 : ℕ) : ℤ) * n = (y + q * n) + n by push_cast; ring, hd]
      linarith [ih y h0 h1]
  have low : ∀ m, 0 ≤ m → S i0 ≤ S m := by
    intro m hm
    obtain ⟨q, hq'⟩ := Int.eq_ofNat_of_zero_le (Int.ediv_nonneg hm hn.le)
    have e : m = m % n + (q : ℤ) * n := by
      rw [← hq']; linarith [Int.emod_add_ediv_mul m n]
    rw [e]
    exact hq q _ (Int.emod_nonneg m hn.ne') (Int.emod_lt_of_pos m hn)
  have hF : ((Finset.Ico 0 n).filter (fun j => S j = S i0)).Nonempty :=
    ⟨i0, Finset.mem_filter.mpr ⟨hi0, rfl⟩⟩
  obtain ⟨i, hiF, himax⟩ : ∃ i, i ∈ (Finset.Ico 0 n).filter (fun j => S j = S i0) ∧
      ∀ j ∈ (Finset.Ico 0 n).filter (fun j => S j = S i0), j ≤ i :=
    ⟨_, Finset.max'_mem _ hF, fun j hj => Finset.le_max' _ j hj⟩
  rw [Finset.mem_filter, Finset.mem_Ico] at hiF
  obtain ⟨⟨hi1, hi1'⟩, hi2⟩ := hiF
  refine ⟨i, fun k hk => ?_⟩
  by_cases hlt : i + k < n
  · have h1 : S i0 ≤ S (i + k) := hmin _ (Finset.mem_Ico.mpr ⟨by omega, hlt⟩)
    rcases h1.lt_or_eq with h1 | h1
    · rw [hi2]; exact h1
    · exfalso
      have := himax (i + k) (Finset.mem_filter.mpr ⟨Finset.mem_Ico.mpr ⟨by omega, hlt⟩, h1.symm⟩)
      omega
  · have h2 := low (i + k - n) (by omega)
    have h3 := hd (i + k - n)
    rw [sub_add_cancel] at h3
    linarith

/-- A good component always exists. -/
lemma exists_good {s S : ℤ → ℤ} (hs : IsWord s) (hS : IsRunSum s S) :
    ∃ f ∈ D S, Good (D S) f := by
  obtain ⟨n, hn, hper⟩ := hs.2
  have hd := drift hS hper
  rcases lt_trichotomy (S n - S 0) 0 with h | h | h
  · obtain ⟨i, hi⟩ := exists_escape (fun j => -S j) n (-(S n - S 0)) hn (by linarith)
      (fun j => by show -S (j + n) = -S j + -(S n - S 0); rw [hd j]; ring)
    refine ⟨W S i, memW S i, Or.inl fun k hk => ?_⟩
    have this : -S i < -S (i + k) := hi k hk
    show |S (i + k) - S i| ≠ 0
    exact abs_ne_zero.mpr (by intro h'; linarith)
  · have hP : ∀ j, S (j + n) = S j := fun j => by rw [hd j, h, add_zero]
    have ext : ∀ y, ∃ z, 0 ≤ z ∧ z < n ∧ S y = S z := fun y => by
      obtain ⟨z, hz, e⟩ := Function.Periodic.exists_mem_Ico₀ (f := S) (c := n) hP hn y
      exact ⟨z, hz.1, hz.2, e⟩
    obtain ⟨i0, -, hmin⟩ := Finset.exists_min_image (Finset.Ico 0 n) S ⟨0, by simp [hn]⟩
    obtain ⟨i1, -, hmax⟩ := Finset.exists_max_image (Finset.Ico 0 n) S ⟨0, by simp [hn]⟩
    have gmin : ∀ y, S i0 ≤ S y := fun y => by
      obtain ⟨z, h0, h1, e⟩ := ext y
      rw [e]; exact hmin z (Finset.mem_Ico.mpr ⟨h0, h1⟩)
    have gmax : ∀ y, S y ≤ S i1 := fun y => by
      obtain ⟨z, h0, h1, e⟩ := ext y
      rw [e]; exact hmax z (Finset.mem_Ico.mpr ⟨h0, h1⟩)
    obtain ⟨f, hf, k, hk⟩ := pair_val S i1 i0
    refine ⟨f, hf, Or.inr ⟨k, fun g hg m => ?_⟩⟩
    obtain ⟨a, b, hab⟩ := mem_D_val hg m
    rw [hab, hk, abs_of_nonneg (sub_nonneg.mpr (gmin i1))]
    exact abs_le.mpr ⟨by linarith [gmin a, gmax b, gmin b, gmax a],
      by linarith [gmin a, gmax b, gmin b, gmax a]⟩
  · obtain ⟨i, hi⟩ := exists_escape S n _ hn h hd
    refine ⟨W S i, memW S i, Or.inl fun k hk => ?_⟩
    have := hi k hk
    show |S (i + k) - S i| ≠ 0
    exact abs_ne_zero.mpr (by intro h'; linarith)

lemma per_nat {u : ℤ → ℤ} {n : ℤ} (hu : ∀ x, u (x + n) = u x) :
    ∀ N : ℕ, ∀ x, u (x + N * n) = u x := by
  intro N
  induction N with
  | zero => intro x; simp
  | succ N ih =>
    intro x
    rw [show x + ((N + 1 : ℕ) : ℤ) * n = (x + (N : ℤ) * n) + n by push_cast; ring, hu, ih]

lemma common {u : ℤ → ℤ} {n n' : ℤ} (hn' : 0 < n') (hu : ∀ x, u (x + n) = u x) :
    ∀ x, u (x + n * n') = u x := by
  intro x
  have := per_nat hu n'.toNat x
  rw [Int.toNat_of_nonneg hn'.le] at this
  rw [mul_comm]; exact this

/-- Two periodic functions that agree from some point on agree everywhere. -/
lemma ext_ge {u v : ℤ → ℤ} {n n' a : ℤ} (hn : 0 < n) (hn' : 0 < n')
    (hu : ∀ x, u (x + n) = u x) (hv : ∀ x, v (x + n') = v x)
    (h : ∀ m, a ≤ m → u m = v m) : ∀ j, u j = v j := by
  intro j
  have hu2 := common hn' hu
  have hv2 : ∀ x, v (x + n * n') = v x := by
    intro x; rw [mul_comm]; exact common hn hv x
  obtain ⟨N, hN⟩ := Int.eq_ofNat_of_zero_le (le_max_right (a - j) 0)
  have hP : 1 ≤ n * n' := by nlinarith
  have hN0 : (0 : ℤ) ≤ N := by positivity
  have hge : a ≤ j + (N : ℤ) * (n * n') := by
    have := le_max_left (a - j) 0
    rw [hN] at this
    nlinarith [mul_le_mul_of_nonneg_left hP hN0]
  rw [← per_nat hu2 N j, ← per_nat hv2 N j]
  exact h _ hge

/-- Two periodic functions that agree up to some point agree everywhere. -/
lemma ext_le {u v : ℤ → ℤ} {n n' a : ℤ} (hn : 0 < n) (hn' : 0 < n')
    (hu : ∀ x, u (x + n) = u x) (hv : ∀ x, v (x + n') = v x)
    (h : ∀ m, m ≤ a → u m = v m) : ∀ j, u j = v j := by
  intro j
  have hu2 := common hn' hu
  have hv2 : ∀ x, v (x + n * n') = v x := by
    intro x; rw [mul_comm]; exact common hn hv x
  obtain ⟨N, hN⟩ := Int.eq_ofNat_of_zero_le (le_max_right (j - a) 0)
  have hP : 1 ≤ n * n' := by nlinarith
  have hN0 : (0 : ℤ) ≤ N := by positivity
  have hle : j - (N : ℤ) * (n * n') ≤ a := by
    have := le_max_left (j - a) 0
    rw [hN] at this
    nlinarith [mul_le_mul_of_nonneg_left hP hN0]
  have e1 := per_nat hu2 N (j - N * (n * n'))
  have e2 := per_nat hv2 N (j - N * (n * n'))
  rw [sub_add_cancel] at e1 e2
  rw [e1, e2]
  exact h _ hle

/-- Two readings of one component give the relation between the two words. -/
lemma combine {s t : ℤ → ℤ} {f : ℕ → ℤ} (hs : IsWord s) (ht : IsWord t)
    (rs : Reads s f) (rt : Reads t f) :
    ∃ c : ℤ, ∃ ε ∈ ({1, -1} : Set ℤ),
      (∀ j, t j = ε * s (c + j)) ∨ (∀ j, t j = ε * s (c - j)) := by
  obtain ⟨n, hn, hpn⟩ := hs.2
  obtain ⟨n', hn', hpn'⟩ := ht.2
  obtain ⟨e, he, i, hs'⟩ := rs
  obtain ⟨e', he', i', ht'⟩ := rt
  have hmem : e * e' ∈ ({1, -1} : Set ℤ) := by
    rcases he with rfl | rfl <;> rcases he' with rfl | rfl <;> norm_num
  have flip : ∀ x y : ℤ, e' * x = e * y → x = e * e' * y := by
    intro x y hxy; rcases he' with rfl | rfl <;> linarith
  have pf : ∀ c x, e * e' * s (c + (x + n)) = e * e' * s (c + x) := by
    intro c x; rw [← add_assoc, hpn]
  have pb : ∀ c x, e * e' * s (c - (x + n)) = e * e' * s (c - x) := by
    intro c x
    have := hpn (c - (x + n))
    rw [show c - (x + n) + n = c - x by ring] at this
    rw [this]
  rcases hs' with hsf | hsb <;> rcases ht' with htf | htb
  · -- s forwards, t forwards: a shift
    refine ⟨i - i', e * e', hmem, Or.inl ?_⟩
    refine ext_ge (a := i' + 1) (v := fun m => e * e' * s (i - i' + m)) hn' hn hpn' (pf _) ?_
    intro m hm
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show (0 : ℤ) ≤ m - i' - 1 by omega)
    obtain rfl : m = i' + k + 1 := by omega
    show t (i' + k + 1) = e * e' * s (i - i' + (i' + k + 1))
    rw [show i - i' + (i' + (k : ℤ) + 1) = i + k + 1 by ring]
    exact flip _ _ ((htf k).symm.trans (hsf k))
  · -- s forwards, t backwards: turned over
    refine ⟨i + i' + 1, e * e', hmem, Or.inr ?_⟩
    refine ext_le (a := i') (v := fun m => e * e' * s (i + i' + 1 - m)) hn' hn hpn' (pb _) ?_
    intro m hm
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show (0 : ℤ) ≤ i' - m by omega)
    obtain rfl : m = i' - k := by omega
    show t (i' - k) = e * e' * s (i + i' + 1 - (i' - k))
    rw [show i + i' + 1 - (i' - (k : ℤ)) = i + k + 1 by ring]
    exact flip _ _ ((htb k).symm.trans (hsf k))
  · -- s backwards, t forwards: turned over
    refine ⟨i + i' + 1, e * e', hmem, Or.inr ?_⟩
    refine ext_ge (a := i' + 1) (v := fun m => e * e' * s (i + i' + 1 - m)) hn' hn hpn' (pb _) ?_
    intro m hm
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show (0 : ℤ) ≤ m - i' - 1 by omega)
    obtain rfl : m = i' + k + 1 := by omega
    show t (i' + k + 1) = e * e' * s (i + i' + 1 - (i' + k + 1))
    rw [show i + i' + 1 - (i' + (k : ℤ) + 1) = i - k by ring]
    exact flip _ _ ((htf k).symm.trans (hsb k))
  · -- s backwards, t backwards: a shift
    refine ⟨i - i', e * e', hmem, Or.inl ?_⟩
    refine ext_le (a := i') (v := fun m => e * e' * s (i - i' + m)) hn' hn hpn' (pf _) ?_
    intro m hm
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show (0 : ℤ) ≤ i' - m by omega)
    obtain rfl : m = i' - k := by omega
    show t (i' - k) = e * e' * s (i - i' + (i' - k))
    rw [show i - i' + (i' - (k : ℤ)) = i - k by ring]
    exact flip _ _ ((htb k).symm.trans (hsb k))

/-- **Main theorem.** All atoms' sequences together (as a set) fix the polytype up to shift,
turning over and changing every sign, whatever the two periods. -/
theorem atoms_fix_polytype {s t S T : ℤ → ℤ} (hs : IsWord s) (ht : IsWord t)
    (hS : IsRunSum s S) (hT : IsRunSum t T) (hD : D S = D T) :
    ∃ c : ℤ, ∃ ε ∈ ({1, -1} : Set ℤ),
      (∀ j, t j = ε * s (c + j)) ∨ (∀ j, t j = ε * s (c - j)) := by
  obtain ⟨f, hfD, hfg⟩ := exists_good ht hT
  have rt := reads_of_good ht hT hfD hfg
  rw [← hD] at hfD hfg
  have rs := reads_of_good hs hS hfD hfg
  exact combine hs ht rs rt

/-! ## Control: without the sign change the statement is false -/

lemma W_neg (S : ℤ → ℤ) (i : ℤ) : W (fun j => -S j) i = W S i := by
  funext k; simp only [W]; rw [neg_sub_neg, abs_sub_comm]

lemma V_neg (S : ℤ → ℤ) (i : ℤ) : V (fun j => -S j) i = V S i := by
  funext k; simp only [V]; rw [neg_sub_neg, abs_sub_comm]

/-- Changing every sign leaves the data unchanged. -/
lemma D_neg (S : ℤ → ℤ) : D (fun j => -S j) = D S := by
  ext f; simp only [D, Set.mem_ofPred_eq, W_neg, V_neg]

/-- The false variant "ε = 1 only" is refuted: the words `+++…` (3C) and `−−−…` have the same
data, but neither is a shift or a turning-over of the other. -/
theorem control_no_sign_change : ¬ ∀ s t S T : ℤ → ℤ, IsWord s → IsWord t →
    IsRunSum s S → IsRunSum t T → D S = D T →
    ∃ c : ℤ, (∀ j, t j = s (c + j)) ∨ (∀ j, t j = s (c - j)) := by
  intro h
  have hw1 : IsWord (fun _ => (1 : ℤ)) := ⟨fun _ => Or.inl rfl, 1, one_pos, fun _ => rfl⟩
  have hw2 : IsWord (fun _ => (-1 : ℤ)) := ⟨fun _ => Or.inr rfl, 1, one_pos, fun _ => rfl⟩
  obtain ⟨c, h1 | h1⟩ := h (fun _ => 1) (fun _ => -1) (fun j => j) (fun j => -j) hw1 hw2
    (fun j => by show (j + 1) - j = (1 : ℤ); ring)
    (fun j => by show -(j + 1) - -j = (-1 : ℤ); ring)
    (D_neg (fun j : ℤ => j)).symm
  · have := h1 0; norm_num at this
  · have := h1 0; norm_num at this

end HaggAllAtoms

#print axioms HaggAllAtoms.atoms_fix_polytype
#print axioms HaggAllAtoms.control_no_sign_change
