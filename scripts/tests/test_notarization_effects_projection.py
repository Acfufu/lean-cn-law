"""Check Articles 36–38 against the national Notarization Law records."""

from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROBE = """\
import CnLaw.Semantics.Administrative.Notarization.EffectsProjection
import CnLawNational.N.Administrative.S047
import CnLawNormVerify.Adapter

/-! 《中华人民共和国公证法》第36至38条。固定抽取记录与旧模型之间的回归检查。
https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml
严格核对本次快照，不能定位或字段不符时不把缺证转换成否定事实。 -/

namespace NotarizationEffectsTest
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Notarization.EffectsAndReview
open CnLaw.Semantics.Administrative.Notarization.EffectsProjection
open CnLawNational.N.Administrative.S047 CnLawNational.S.Administrative.S047

private def fixedSnapshot : CnLawNormVerify.Snapshot :=
  { law := "cn_04_047", edition := "2017-09-01", items := CnLawNational.N.Administrative.S047.items }

#guard CnLawNormVerify.snapshotMatchesSource fixedSnapshot statute "2018-01-01"
#guard CnLawNational.S.Administrative.S047.sha256 == "fe9f2813c690f1b979351689c264f5ddd3ecf6f03c0307063f37331e4e6fa4a0"

private def accepts {α : Type} [DecidableEq α] {m : LegalModel (List α)}
    (p : LegalModel.EnumerationProjection m) : Bool :=
  let checks := CnLawNormVerify.enumerationProjectionRegressions m p fixedSnapshot
  !checks.isEmpty && checks.all id

#guard accepts proofProjection
#guard accepts applicationProjection
#guard accepts courtProjection
#guard accepts formProjection
#guard !accepts (m := applicationConditions) { applicationProjection with prerequisites := applicationProjection.prerequisites.eraseIdx 2 }

private def readChecks {α : Type} {m : LegalModel (List α)}
    (p : LegalModel.EnumerationProjection m) (sectionKey : Sec) (article : Nat)
    (para : String) (idx : Nat) (it : Item) : Option (List α) := do
  let [n] := it.rules | none
  let kind ← match p.relation with
    | .effect => some NKind.effect
    | .right => some NKind.right
    | .procedure => some NKind.procedure
    | _ => none
  guard (it.read && it.loc.valid && decide (it.loc = ⟨sectionKey, para, some idx⟩))
  guard (decide (m.reading.source.provision =
    ⟨.registered "cn_04_047", "2017-09-01", .ordinary article, para⟩))
  guard (n.kind == kind && n.who == p.actor && n.cond == p.prerequisites &&
    n.exc == p.exceptions && n.when == p.proceduralTiming.getD "" &&
    n.amt.isEmpty && n.scope.isEmpty && n.refs.isEmpty &&
    n.quote == m.reading.source.quotation)
  p.decode n.what

example :
    proofConditions.reading.source.quotation = evidence.reading.source.quotation ∧
    applicationConditions.reading.source.quotation = enforcement.reading.source.quotation ∧
    courtConditions.reading.source.quotation = refusal.reading.source.quotation ∧
    courtConditions.reading.source.quotation = service.reading.source.quotation ∧
    formConditions.reading.source.quotation = formRequirement.reading.source.quotation := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

example (c n s : FactStatus) :
    (readChecks proofProjection s_36 36 "1" 0 i_42).map (assessProof.expected c n s) =
      some (evidence.expected c n s) := by
  have h : readChecks proofProjection s_36 36 "1" 0 i_42 =
      proofProjection.decode "作为认定事实的根据" := by decide +kernel
  rw [h, rebuttal_alignment]

example (d : DebtInstrument) (i e r c b o : FactStatus) :
    (readChecks applicationProjection s_37 37 "1" 0 i_43).map (assessApplication.expected d) =
      some (enforcement.expected d) ∧
    (readChecks courtProjection s_37 37 "2" 1 i_44).map (assessCourt.expected i e r c b o) =
      some (refusal.expected i e, service.expected r c b o) := by
  have a : readChecks applicationProjection s_37 37 "1" 0 i_43 =
      applicationProjection.decode "向有管辖权的人民法院申请执行经公证的债权文书" := by decide +kernel
  have t : readChecks courtProjection s_37 37 "2" 1 i_44 =
      courtProjection.decode "裁定不予执行并将裁定书送达双方当事人和公证机构" := by decide +kernel
  rw [a, t]
  exact ⟨application_alignment d, court_alignment i e r c b o⟩

example (s a n : FactStatus) :
    (readChecks formProjection s_38 38 "1" 0 i_45).map (assessForm.expected s a n) =
      some (formRequirement.expected s a n) := by
  have h : readChecks formProjection s_38 38 "1" 0 i_45 =
      formProjection.decode "不具有法律效力" := by decide +kernel
  rw [h, referral_alignment]

-- 合成变异。只看行为会漏掉删除承诺条件的错误。
example :
    let missing := { i_43 with rules := i_43.rules.map fun n => { n with cond := n.cond.eraseIdx 2 } }
    applicationProjection.decode missing.rules.head!.what = some applicationConditions.expected ∧
    readChecks applicationProjection s_37 37 "1" 0 missing = none ∧
    readChecks courtProjection s_37 37 "2" 1 { i_44 with loc := i_43.loc } = none ∧
    readChecks courtProjection s_37 37 "2" 1
      { i_44 with rules := i_44.rules.map fun n =>
        { n with what := "裁定不予执行并将裁定书送达双方当事人" } } = none ∧
    readChecks proofProjection s_36 36 "1" 0
      { i_42 with rules := i_42.rules.map fun n => { n with exc := [] } } = none ∧
    readChecks formProjection s_38 38 "1" 0
      { i_45 with rules := i_45.rules.map fun n => { n with cond := [] } } = none := by
  decide +kernel

example (other office : FactStatus) :
    (applicationProjection.decode "向有管辖权的人民法院申请执行经公证的债权文书").map
      (assessApplication.expected ⟨.established, .established, .undetermined, other, .established⟩) =
        some .undetermined ∧
    (courtProjection.decode "裁定不予执行并将裁定书送达双方当事人和公证机构").map
      (assessCourt.expected .established .established .established .established .established office) =
        some (.established, office) := by
  rw [application_alignment, court_alignment]
  cases other <;> cases office <;> decide

end NotarizationEffectsTest
"""


class NotarizationEffectsTests(unittest.TestCase):
    def test_effects_projection(self):
        subprocess.run(
            ["lake", "build", "CnLawNormVerify.Adapter", "CnLawNational.N.Administrative.S047",
             "CnLaw.Semantics.Administrative.Notarization.EffectsProjection"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "--stdin"], cwd=ROOT, input=PROBE, text=True, check=True,
        )
