import DodAngles.GDBad1
import DodAngles.WinMain
import DodAngles.GeoSmallAll

/-! # GoldenDecomp, upper bound, G3 (part 2): unlinked pairs of listed triples are carried by the quadratic windows

The 48 cones of the covering list are the 48 middle cones of the windows theorem, the 12 half cones with their first
two corners exchanged (`cert_idx`, kernel). Two listed triples of different cones in one class, outside the mirror
lines, form a window pair (Theorem 4(a), `windows`); the window pairs of the linear positions are linked
(`cert_lin_window`, kernel), so an unlinked pair is a quadratic pair and its primitive triples form a link counted by
`Iq n` (`QK_sub`, `card_QKset`): **`#(QK n \ K0) ≤ Iq n`**.

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

def swT (T : Tet) : Tet := (T.2.1, T.1, T.2.2)

/-- The index of a cone of the covering list among the 60 cones. -/
def idxOf (T : Tet) : ℕ := (midI.find? (fun i => decide (cone i = T) || decide (swT (cone i) = T))).getD 0

lemma cert_idx : CT.all (fun T => midI.contains (idxOf T) &&
    (decide (cone (idxOf T) = T) || decide (swT (cone (idxOf T)) = T))) = true := by
  rw [CT_eq]; decide +kernel

lemma cert_idx_inj : (CT.map idxOf).Nodup := by rw [CT_eq]; decide +kernel

def linWinOK : Bool := CT.all (fun T => CT.all (fun W => !(nonEmptyW.contains (idxOf T, idxOf W)) ||
  Cusp.qList.contains (idxOf T, idxOf W) ||
  linPs.any (fun P => (decide (P.H = T) && decide (P.D = W)) || (decide (P.H = W) && decide (P.D = T)))))

lemma cert_lin_window : linWinOK = true := by unfold linWinOK; rw [CT_eq]; decide +kernel

lemma cert_bd_ne : bdG.all (fun b => !decide (b = zvZero)) = true := by decide +kernel

/-- The triple of the window cone. -/
def tr (T : Tet) (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := if cone (idxOf T) = T then t else sw01 t

lemma tr_spec {T : Tet} (hT : T ∈ CT) (t : ℕ × ℕ × ℕ) :
    idxOf T ∈ midI ∧ lin3n T t = lin3n (cone (idxOf T)) (tr T t) := by
  have c := List.all_eq_true.mp cert_idx T hT
  rw [Bool.and_eq_true, Bool.or_eq_true] at c
  have hm : idxOf T ∈ midI := by simpa using c.1
  refine ⟨hm, ?_⟩
  unfold tr
  by_cases h : cone (idxOf T) = T
  · rw [if_pos h, h]
  · rw [if_neg h]
    have h' : swT (cone (idxOf T)) = T := of_decide_eq_true (c.2.resolve_left (fun h0 => h (of_decide_eq_true h0)))
    obtain ⟨a, b, c⟩ := t
    rw [show lin3n T (a, b, c) = lin3n (swT (cone (idxOf T))) (a, b, c) by rw [h']]
    exact swapH_lin (cone (idxOf T)) b a c

lemma tr_mem {T : Tet} {n : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ posNC n) : tr T t ∈ posNC n := by
  unfold tr
  split_ifs
  · exact ht
  · exact posNC_sw01 ht

lemma pos3_of_posNC {n : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ posNC n) : pos3 t := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨h1, h2, h3, -⟩ := mem_posNC_mk.mp ht
  exact ⟨h1, h2, h3⟩

lemma pres_forms {n : ℕ} {t : ℕ × ℕ × ℕ} (hp : AnDef.pres n t) : ∃ f ∈ Thm142.forms, lev t ∣ Thm142.lf f n := by
  obtain ⟨a, b, c⟩ := t
  rw [AnDef.pres_iff] at hp
  simp only [lev]
  rcases hp with h | h | ⟨-, -, -, h⟩ | ⟨-, h | h⟩
  · exact ⟨(1, 0), by decide, by simpa [Thm142.lf] using h⟩
  · exact ⟨(1, 1), by decide, by simpa [Thm142.lf] using h⟩
  · exact ⟨(1, 2), by decide, by simpa [Thm142.lf] using h⟩
  · exact ⟨(2, 1), by decide, by simpa [Thm142.lf] using h⟩
  · exact ⟨(2, 3), by decide, by simpa [Thm142.lf] using h⟩

lemma lf_pos {f : ℕ × ℕ} (hf : f ∈ Thm142.forms) {n : ℕ} (hn : 1 ≤ n) : 0 < Thm142.lf f n := by
  have := (Thm142.forms_bound hf).1
  unfold Thm142.lf
  positivity

open Classical in
/-- The keys of the links of the quadratic pairs at shell `n`. -/
noncomputable def QKset (n : ℕ) : Finset (List ℕ) :=
  Cusp.qPairs.biUnion (fun p => Thm142.forms.biUnion (fun f => Thm142.forms.biUnion (fun g =>
    (Thm142.lf f n).divisors.biUnion (fun e => (Thm142.lf g n).divisors.biUnion (fun e' =>
      (Cusp.links (cone p.1) (cone p.2) (Thm142.lf f n / e) (Thm142.lf g n / e')).image
        (fun l => dirKey (lin3n (cone p.1) l.1)))))))

theorem card_QKset (n : ℕ) : (QKset n).card ≤ Cusp.Iq n := by
  classical
  unfold QKset Cusp.Iq Thm142.Icount
  refine card_biUnion_le.trans (sum_le_sum fun p _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun f _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun g _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun e _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun e' _ => ?_)
  exact card_image_le

lemma key_prim (T : Tet) {t : ℕ × ℕ × ℕ} (h1 : 1 ≤ t.1) (h2 : 1 ≤ t.2.1) (h3 : 1 ≤ t.2.2)
    (hne : lin3n T t ≠ zvZero) : dirKey (lin3n T (prim t)) = dirKey (lin3n T t) := by
  obtain ⟨e, c0, -, -, -, -⟩ := prim_facts t h1 h2 h3
  conv_rhs => rw [e]
  exact (key_kmul T c0 _ (by rw [← e]; exact hne)).symm

set_option maxRecDepth 100000 in
/-- **An unlinked pair of listed triples outside `K0` is a link of a quadratic pair.** -/
theorem QK_sub {n : ℕ} (hn : 1 ≤ n) : QK n \ K0 ⊆ QKset n := by
  classical
  intro k hk
  have hkQ := (mem_sdiff.mp hk).1
  have hk0 := (mem_sdiff.mp hk).2
  unfold QK at hkQ
  clear hk
  obtain ⟨⟨x, y⟩, hxy, hkx⟩ := mem_image.mp hkQ
  obtain ⟨hxyI, hT, hkey, n1, n2⟩ := mem_filter.mp hxy
  obtain ⟨hx, hy⟩ := mem_product.mp hxyI
  obtain ⟨T, t⟩ := x
  obtain ⟨W, u⟩ := y
  simp only at hT hkey n1 n2 hkx
  rw [← hkx] at hk0 ⊢
  obtain ⟨hTC, htp⟩ := IT_mem hx
  obtain ⟨hWC, hup⟩ := IT_mem hy
  simp only at hTC htp hWC hup
  obtain ⟨hj, eT⟩ := tr_spec hTC t
  obtain ⟨hi, eW⟩ := tr_spec hWC u
  set j := idxOf T
  set i := idxOf W
  have hji : j ≠ i := by
    intro h
    exact hT (List.inj_on_of_nodup_map cert_idx_inj hTC hWC h)
  have t'm := tr_mem (T := T) htp
  have u'm := tr_mem (T := W) hup
  set t' := tr T t
  set u' := tr W u
  have nx := IT_ne hx
  have ny := IT_ne hy
  simp only at nx ny
  rw [eT] at nx
  rw [eW] at ny
  have hkey' : dirKey (lin3n (cone j) t') = dirKey (lin3n (cone i) u') := by
    have := hkey; simp only [keyI] at this; rwa [eT, eW] at this
  have hsd := (dirKey_eq_iff nx ny).mp hkey'
  -- outside the mirror lines
  have hnm : ¬ inMirror (lin3n (cone j) t') := by
    rintro ⟨b, hb, hc⟩
    have hb0 : b ≠ zvZero := by simpa using List.all_eq_true.mp cert_bd_ne b hb
    apply hk0
    apply mem_K0_of_mir
    have hk' : keyI (T, t) = dirKey (lin3n (cone j) t') := by simp only [keyI]; rw [eT]
    rw [hk']
    refine List.mem_toFinset.mpr (List.mem_flatMap.mpr ⟨b, hb, ?_⟩)
    rcases par_key nx hb0 hc with e | e <;> simp [lineKeys, e]
  -- the window
  have hwin : win j i := ⟨t', u', pos3_of_posNC t'm, pos3_of_posNC u'm, hnm, hsd⟩
  have hne := (windows hj hi hji).mp hwin
  have hq : (j, i) ∈ Cusp.qList := by
    have c := List.all_eq_true.mp (List.all_eq_true.mp cert_lin_window T hTC) W hWC
    rw [Bool.or_eq_true, Bool.or_eq_true] at c
    rcases c with (c | c) | c
    · exact absurd (List.elem_iff.mpr hne) (by simpa using c)
    · simpa using c
    · exfalso
      obtain ⟨P, hP, hc⟩ := List.any_eq_true.mp c
      rw [Bool.or_eq_true, Bool.and_eq_true, Bool.and_eq_true] at hc
      rcases hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · exact n1 ⟨P, hP, of_decide_eq_true h1, of_decide_eq_true h2⟩
      · exact n2 ⟨P, hP, of_decide_eq_true h1, of_decide_eq_true h2⟩
  -- the link of the primitive triples
  obtain ⟨a1, a2, a3⟩ := pos3_of_posNC t'm
  obtain ⟨b1, b2, b3⟩ := pos3_of_posNC u'm
  obtain ⟨-, -, p1, p2, p3, pg⟩ := prim_facts t' a1 a2 a3
  obtain ⟨-, -, q1, q2, q3, qg⟩ := prim_facts u' b1 b2 b3
  obtain ⟨f, hf, hdf⟩ := pres_forms (pres_prim hn t'm)
  obtain ⟨g, hg, hdg⟩ := pres_forms (pres_prim hn u'm)
  have kP := key_prim (cone j) a1 a2 a3 nx
  have kQ := key_prim (cone i) b1 b2 b3 ny
  have nP : lin3n (cone j) (prim t') ≠ zvZero := by
    intro h0; apply nx
    obtain ⟨e, c0, -⟩ := prim_facts t' a1 a2 a3
    rw [e, lin_kmul, h0]; simp [zvZsmul, zpZsmul, zvZero]
  have nQ : lin3n (cone i) (prim u') ≠ zvZero := by
    intro h0; apply ny
    obtain ⟨e, c0, -⟩ := prim_facts u' b1 b2 b3
    rw [e, lin_kmul, h0]; simp [zvZsmul, zpZsmul, zvZero]
  have hsdP : sameDir (lin3n (cone j) (prim t')) (lin3n (cone i) (prim u')) :=
    (dirKey_eq_iff nP nQ).mp (by rw [kP, kQ]; exact hkey')
  have Lf := lf_pos hf hn
  have Lg := lf_pos hg hn
  have hlink : (prim t', prim u') ∈ Cusp.links (cone j) (cone i)
      (Thm142.lf f n / (Thm142.lf f n / lev (prim t'))) (Thm142.lf g n / (Thm142.lf g n / lev (prim u'))) := by
    rw [Nat.div_div_self hdf Lf.ne', Nat.div_div_self hdg Lg.ne']
    exact Cusp.mem_links.mpr ⟨⟨p1, p2, p3⟩, ⟨q1, q2, q3⟩, pg, qg, rfl, rfl, hsdP⟩
  have hkk : keyI (T, t) = dirKey (lin3n (cone j) (prim t')) := by simp only [keyI]; rw [eT, kP]
  rw [hkk]
  unfold QKset
  refine mem_biUnion.mpr ⟨(j, i), List.mem_toFinset.mpr hq, mem_biUnion.mpr ⟨f, hf, mem_biUnion.mpr ⟨g, hg,
    mem_biUnion.mpr ⟨Thm142.lf f n / lev (prim t'), ?_, mem_biUnion.mpr ⟨Thm142.lf g n / lev (prim u'), ?_,
      mem_image.mpr ⟨_, hlink, rfl⟩⟩⟩⟩⟩⟩
  · exact Nat.mem_divisors.mpr ⟨Nat.div_dvd_of_dvd hdf, Lf.ne'⟩
  · exact Nat.mem_divisors.mpr ⟨Nat.div_dvd_of_dvd hdg, Lg.ne'⟩

end DodAngles.GDec
