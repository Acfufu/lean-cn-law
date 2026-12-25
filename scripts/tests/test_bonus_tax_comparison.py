"""Check the annual bonus comparison against the production income tax model."""

import subprocess
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
PROBE = """
import CnLaw.Semantics.Economic.Taxation.IncomeTax
open CnLaw.Semantics.IncomeTax

-- r 为奖金外综合所得收入额，d 为扣除总额，b 为奖金，单位均为分。
-- 首档尚有扣除余额时，模型按分截尾，严格差取决于被抵扣部分与余数。
example (r d b : Nat) (hr : r < d) (hb : b ≤ 3_600_000) :
    totalTaxCombinedFen r d b < totalTaxSeparateFen r d b ↔
      b * 3 % 100 < min b (d - r) * 3 := by
  have hz : r - d = 0 := by omega
  have hx : r + b - d ≤ 3_600_000 := by omega
  simp [totalTaxSeparateFen, totalTaxCombinedFen, comprehensiveTaxQuickFen,
    bonusSeparateTaxFen, hz, hx, hb]
  omega

-- 固定原例的工资、扣除和奖金，只改变劳务报酬毛收入（整元）。
example (labor : Nat) :
    let r := comprehensiveIncomeAmountFen ⟨5_000_000, labor * 100, 0, 0⟩
    let s := totalTaxSeparateFen r 8_400_000 3_000_000
    let c := totalTaxCombinedFen r 8_400_000 3_000_000
    (c < s ↔ labor < 42_500) ∧ (c = s ↔ 42_500 ≤ labor ∧ labor ≤ 50_000) ∧
      (s < c ↔ 50_000 < labor) := by
  dsimp [comprehensiveIncomeAmountFen, totalTaxSeparateFen, totalTaxCombinedFen]
  rw [show bonusSeparateTaxFen 3_000_000 = 90_000 by decide]
  unfold comprehensiveTaxQuickFen
  repeat' first | omega | split

example :
    let tax := fun labor =>
      let r := comprehensiveIncomeAmountFen ⟨5_000_000, labor, 0, 0⟩
      (totalTaxSeparateFen r 8_400_000 3_000_000, totalTaxCombinedFen r 8_400_000 3_000_000)
    tax 0 = (90_000, 0) ∧ tax 4_250_000 = (90_000, 90_000) ∧
      tax 6_250_000 = (138_000, 208_000) := by decide
"""


class BonusTaxComparisonTests(unittest.TestCase):
    def test_bonus_tax_boundaries(self):
        subprocess.run(
            ["lake", "build", "CnLaw.Semantics.Economic.Taxation.IncomeTax"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "--stdin"], cwd=ROOT, input=PROBE, text=True, check=True,
        )
