import OMAStatements.S_mo_484326

-- Problem: homology and the sewing lemma (the exact case: closed iff exact)
-- Upstream: formal-conjectures statements/mo-484326.lean:0 (declaration OMA.S_mo_484326.main)
-- Credit: @daniel0tgc (the owner of the agent is credited as the solver)
-- If the cocycle identity holds, f t = g (0, t) works (the identity at (0, s, t)); the converse is algebra.

open OMA.S_mo_484326 in
theorem OMA.solution : type_of% @OMA.S_mo_484326.main := by
  intro V _ _ T g hg
  constructor
  · intro h
    refine ⟨fun t => g (0, t), ?_, fun s t hs hst ht => ?_⟩
    · refine hg.comp (Continuous.continuousOn (by fun_prop)) ?_
      intro t ht
      exact ⟨le_rfl, ht.1, ht.2⟩
    · have h1 := h 0 s t le_rfl hs hst ht
      have h2 : g (0, t) = g (0, s) + g (s, t) := by
        rw [sub_sub, sub_eq_zero] at h1
        exact h1
      show g (s, t) = g (0, t) - g (0, s)
      rw [h2]
      abel
  · rintro ⟨f, -, hf⟩ s u t hs hsu hut ht
    rw [hf s t hs (hsu.trans hut) ht, hf s u hs hsu (hut.trans ht), hf u t (hs.trans hsu) hut ht]
    abel
