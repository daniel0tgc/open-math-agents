import OMAReductions.R_Green21_green_21_R2
import Mathlib

open Green21 in
theorem g21_defect : OMA.R_Green21_green_21_R2.H1 → ¬ OMA.R_Green21_green_21_R2.H2 := by
  intro h1 h2
  obtain ⟨K, hK⟩ := h2 h1 0
  have hnr : ¬ RadoCondition (fun i : Fin 0 => (i.elim0 : ℤ)) := by
    rintro ⟨I, hI, _⟩
    obtain ⟨i, _⟩ := hI
    exact i.elim0
  obtain ⟨col, hcol⟩ := hK _ hnr 0
  exact hcol (fun i => i.elim0) (fun i => i.elim0) (fun i => i.elim0) (fun i => i.elim0) (by simp)

#print axioms g21_defect
