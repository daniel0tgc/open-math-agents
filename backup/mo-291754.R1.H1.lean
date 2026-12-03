import OMAReductions.R_mo_291754_R1
import Mathlib

-- Exactly 120 integer points lie on x^2+y^2+z^2 = 74 (box search).
theorem OMA.r3_74 :
    (((Finset.Icc (-8 : ℤ) 8) ×ˢ (Finset.Icc (-8 : ℤ) 8) ×ˢ (Finset.Icc (-8 : ℤ) 8)).filter
      (fun p => p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = (74 : ℤ))).card = 120 := by
  decide +kernel

open OMA.S_mo_291754 in
theorem OMA.solution : OMA.R_mo_291754_R1.H1 := by
  refine ⟨Real.sqrt_nonneg _, ?_⟩
  have h74 : Real.sqrt 74 ^ 2 = 74 := Real.sq_sqrt (by norm_num)
  have heq : spherePoints (Real.sqrt 74) = ((((Finset.Icc (-8 : ℤ) 8) ×ˢ (Finset.Icc (-8 : ℤ) 8) ×ˢ
      (Finset.Icc (-8 : ℤ) 8)).filter
      (fun p => p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = (74 : ℤ)) : Finset (ℤ × ℤ × ℤ)) :
        Set (ℤ × ℤ × ℤ)) := by
    ext p
    rw [Finset.mem_coe, Finset.mem_filter, Finset.mem_product, Finset.mem_product]
    simp only [Finset.mem_Icc]
    show ((p.1 : ℝ) ^ 2 + (p.2.1 : ℝ) ^ 2 + (p.2.2 : ℝ) ^ 2) = Real.sqrt 74 ^ 2 ↔ _
    rw [h74]
    constructor
    · intro hp
      have hpm : p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = (74 : ℤ) := by exact_mod_cast hp
      refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, hpm⟩ <;>
        nlinarith [sq_nonneg p.1, sq_nonneg p.2.1, sq_nonneg p.2.2]
    · rintro ⟨_, hpm⟩
      exact_mod_cast hpm
  rw [heq, Set.ncard_coe_finset, OMA.r3_74]
  norm_num
