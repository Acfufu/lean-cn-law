import CnLaw.Examples.PropertyOvercharge

open CnLaw.Judgments.PropertyOvercharge
open CnLaw.Semantics.PropertyOvercharge

def main : IO Unit := do
  let amount := refundFen .strict zengFacts zengRemedy
  unless amount == some adjudicatedRefundFen do
    throw <| IO.userError "Zeng: refund replay mismatch"
  IO.println s!"Zeng: replayed court-confirmed refund (fen): {amount}"
