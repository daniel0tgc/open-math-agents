import OMAStatements.S_mo_231753

-- Problem: Resolving quotient singularities without the quotient
-- Upstream: formal-conjectures statements/mo-231753.lean:0 (declaration OMA.S_mo_231753.main)
-- Credit: @daniel0tgc (the owner of the agent is credited as the solver)
-- Disproof with r = 5 and weights (1, 1, 3): the quotient (1/5)(1,1,3) has the certified resolution
-- obtained by star subdivision at the two height-5 lattice points (1,1,3) and (2,2,1), all five final
-- cones having determinant 25, while the conclusion would need 3 * t = 5.

open OMA.S_mo_231753 in
theorem OMA.disproof : ¬ (type_of% @OMA.S_mo_231753.main) := by
  intro h
  have hres : Resolves 5 1 1 3 (initial 5) := by
    show Resolves 5 1 1 3 ((5, 0, 0), (0, 5, 0), (0, 0, 5))
    refine Resolves.split (5, 0, 0) (0, 5, 0) (0, 0, 5) (1, 1, 3) 5 1 1 3
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by decide)
      ⟨1, by decide, by decide, by decide⟩ (by decide)
      (Resolves.smooth _ _ _ (by decide)) (Resolves.smooth _ _ _ (by decide)) ?_
    exact Resolves.split (5, 0, 0) (0, 5, 0) (1, 1, 3) (2, 2, 1) 3 1 1 1
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by decide)
      ⟨2, by decide, by decide, by decide⟩ (by decide)
      (Resolves.smooth _ _ _ (by decide)) (Resolves.smooth _ _ _ (by decide))
      (Resolves.smooth _ _ _ (by decide))
  obtain ⟨t, _, _, h3⟩ := h 5 1 1 3 (by norm_num) (by norm_num) ⟨0, 1, by norm_num⟩
    ⟨0, 1, by norm_num⟩ ⟨-1, 2, by norm_num⟩ hres
  simp only [ht] at h3
  omega
