import OMAReductions.R_oeis_a236192_R1
import Mathlib

-- The range n <= 100 and 370 < n is empty, so the hypothesis holds vacuously.
theorem OMA.solution : OMA.R_oeis_a236192_R1.H1 := by
  intro n h1 h2
  omega
