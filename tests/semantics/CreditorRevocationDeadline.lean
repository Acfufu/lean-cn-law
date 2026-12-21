import CnLaw.Semantics.Shared.StatutoryTimePeriodBridge

open CnLaw.Semantics.StatutoryTimePeriodBridge

-- Civil Code Art. 541. With every day treated as a workday, the one-year
-- deadline controls here: the five-year cap is still a year away.
example :
    evaluateCreditorRevocationExact (fun _ => .workday)
      ⟨some ⟨2021, 3, 15⟩, some ⟨2024, 3, 10⟩, some ⟨2025, 3, 10⟩, .rolloverToNextWorkday⟩ =
        .determined .timely := by decide

example :
    evaluateCreditorRevocationExact (fun _ => .workday)
      ⟨some ⟨2021, 3, 15⟩, some ⟨2024, 3, 10⟩, some ⟨2025, 3, 11⟩, .rolloverToNextWorkday⟩ =
        .determined .extinguished := by decide
