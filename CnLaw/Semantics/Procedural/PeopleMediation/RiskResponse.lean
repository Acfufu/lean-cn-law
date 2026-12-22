import CnLaw.Semantics.Procedural.PeopleMediation.Organization

/-!
# 人民调解过程中的邀请、风险报告与工作记录

《中华人民共和国人民调解法》2010-08-28 通过并公布，2011-01-01 施行。
https://fgw.sh.gov.cn/ys-gjmy-1.2.3.2.5-h5/20240314/f25a0ec5dab049308e6fbd1ea066478e.html

以已经开展的两方民间纠纷调解为对象。第20条核验邀请有关社会组织人员，
第25条分别核查预防和报告义务，再逐份核对报告证据。第27条区分调解员作记录
与委员会立卷归档。任一环节缺证时保留未定，已知事实足以决定结果的除外。
-/

namespace CnLaw.Semantics.Procedural.PeopleMediation.RiskResponse
open CnLaw CnLaw.Organization
open CnLaw.Semantics.PeopleMediation (mediationFamily)

/-- 只核以有关社会组织人员身份受邀这一途径，不审查其他邀请依据。 -/
@[legal_model] def inviteOrganizationMember :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 20 "1"
       "人民调解员根据调解纠纷的需要，在征得当事人的同意后，可以邀请当事人的亲属、邻里、同事等参与调解，也可以邀请具有专门知识、特定经验的人员或者有关社会组织的人员参与调解。"
     methods := [.literal]
     conclusion := "以有关社会组织人员身份参与时，仍须有调解需要，并经两方事先同意。"
     scopeNote := "限两方纠纷，不据此排除以亲属、邻里、同事等其他身份参与。"
     externalFacts := ["调解需要、甲乙各方是否已在邀请前同意、是否为所涉社会组织的人员、该组织是否与调解事项相关。"] },
   fun needed first second affiliated relevant =>
     needed.and (first.and (second.and (affiliated.and relevant)))⟩

theorem invitation_iff (need a b affiliated relevant : FactStatus) :
    (inviteOrganizationMember.expected need a b affiliated relevant = .established ↔
      need = .established ∧ a = .established ∧ b = .established ∧
      affiliated = .established ∧ relevant = .established) ∧
    (inviteOrganizationMember.expected need a b affiliated relevant = .negated ↔
      need = .negated ∨ a = .negated ∨ b = .negated ∨
      affiliated = .negated ∨ relevant = .negated) := by
  simp [inviteOrganizationMember, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 人民调解员的两项义务，依次为采取针对性预防措施、及时报告。
发现可能激化与可能引起案件是两个判断，分别输入证据。 -/
@[legal_model] def riskDuties :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 25 "1"
       "人民调解员在调解纠纷过程中，发现纠纷有可能激化的，应当采取有针对性的预防措施；对有可能引起治安案件、刑事案件的纠纷，应当及时向当地公安机关或者其他有关部门报告。"
     methods := [.literal]
     conclusion := "发现激化可能触发预防。可能引起治安或刑事案件任一成立即触发报告。"
     scopeNote := "不要求案件实际发生，不以另一项义务或履行情况作为前提。"
     externalFacts := ["调解员是否发现激化可能、纠纷是否可能引起治安案件或刑事案件。"] },
   fun discovered publicOrder crime => (discovered, publicOrder.or crime)⟩

theorem risk_duties_iff (d p c : FactStatus) :
    (riskDuties.expected d p c).1 = d ∧
    ((riskDuties.expected d p c).2 = .established ↔ p = .established ∨ c = .established) ∧
    ((riskDuties.expected d p c).2 = .negated ↔ p = .negated ∧ c = .negated) :=
  ⟨rfl, FactStatus.or_eq_established_iff p c, FactStatus.or_eq_negated_iff p c⟩

/-- 一次实际报告。及时性和对象必须来自同一次报告，不能跨次拼接。 -/
@[legal_model] structure Report where
  timely : FactStatus
  toLocalPolice : FactStatus
  toOtherRelevantDepartment : FactStatus

/-- 对已收集的每份报告核验及时性和对象。complete 表示已核实涵盖全部报告，
不是对履行情况的现成结论。清单不完整时只凭已知的不合格报告不能判定未履行。 -/
@[legal_model] def reportingEvidence : LegalModel (List Report → Bool → FactStatus) :=
  ⟨{ riskDuties.reading with
     conclusion := "存在一次及时报告且该次对象适格，即有履行证据。"
     assumptions := ["在已能评价报告是否及时的时点核查。完整清单为空表示已证实没有报告。"]
     scopeNote := "只核报告行为，不由有无行为推断义务是否发生。"
     externalFacts := ["报告清单是否已核全、各次报告是否及时、收件方是否当地公安机关或其他有关部门。"] },
   fun reports complete =>
     let known := FactStatus.any (reports.map fun r =>
       r.timely.and (r.toLocalPolice.or r.toOtherRelevantDepartment))
     known.or (if complete then .negated else .undetermined)⟩

/-- 有一份同时符合即可。否定需要证据完整且每一份都逾时或对象不符。 -/
theorem reporting_evidence_iff (rs : List Report) (complete : Bool) :
    (reportingEvidence.expected rs complete = .established ↔
      ∃ r ∈ rs, r.timely = .established ∧
        (r.toLocalPolice = .established ∨ r.toOtherRelevantDepartment = .established)) ∧
    (reportingEvidence.expected rs complete = .negated ↔
      complete = true ∧ ∀ r ∈ rs, r.timely = .negated ∨
        (r.toLocalPolice = .negated ∧ r.toOtherRelevantDepartment = .negated)) := by
  cases complete <;>
    simp [reportingEvidence, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
      FactStatus.any_eq_established_iff, FactStatus.any_eq_negated_iff, List.mem_map,
      FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 对预防和报告分别检查是否存在应做而未做的情形。 -/
@[legal_model] def omissions :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → List Report → Bool →
      FactStatus × FactStatus) :=
  ⟨{ riskDuties.reading with
     conclusion := "未履行须同时有该项义务和未采取对应行动的证据。"
     assumptions := reportingEvidence.reading.assumptions
     scopeNote := "否定未履行包括未触发和已经履行两种情形，不判断法律责任。"
     externalFacts := riskDuties.reading.externalFacts ++ reportingEvidence.reading.externalFacts ++
       ["是否采取了有针对性的预防措施。"] },
   fun discovered publicOrder crime targeted reports complete =>
     let duties := riskDuties.expected discovered publicOrder crime
     (duties.1.and targeted.not, duties.2.and (reportingEvidence.expected reports complete).not)⟩

/-- 从原始风险、行动和报告清单刻画两项未履行，逐一排除把另一项行动当成替代的情形。 -/
theorem omissions_iff (d p c t : FactStatus) (rs : List Report) (complete : Bool) :
    let out := omissions.expected d p c t rs complete
    (out.1 = .established ↔ d = .established ∧ t = .negated) ∧
    (out.1 = .negated ↔ d = .negated ∨ t = .established) ∧
    (out.2 = .established ↔ (p = .established ∨ c = .established) ∧
      complete = true ∧ ∀ r ∈ rs, r.timely = .negated ∨
        (r.toLocalPolice = .negated ∧ r.toOtherRelevantDepartment = .negated)) ∧
    (out.2 = .negated ↔ (p = .negated ∧ c = .negated) ∨
      ∃ r ∈ rs, r.timely = .established ∧
        (r.toLocalPolice = .established ∨ r.toOtherRelevantDepartment = .established)) := by
  simp [omissions, riskDuties, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff,
    (reporting_evidence_iff rs complete).1, (reporting_evidence_iff rs complete).2]

/-- 及时但对象不符与迟报当地公安不能合成合规报告。清单不全则保留未定。 -/
theorem separate_reports :
    let rs : List Report := [⟨.established, .negated, .negated⟩, ⟨.negated, .established, .negated⟩]
    omissions.expected .established .established .negated .established rs true =
      (.negated, .established) ∧
    omissions.expected .established .established .negated .established rs false =
      (.negated, .undetermined) := by decide

/-- 仅核人民调解员作记录与委员会将调解登记、工作记录立卷的情况。
有无调解协议不影响这两类材料的检查，其他材料另核。 -/
@[legal_model] def records : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := mediationFamily.source .enacted2010 27 "1"
       "人民调解员应当记录调解情况。人民调解委员会应当建立调解工作档案，将调解登记、调解工作记录、调解协议书等材料立卷归档。"
     methods := [.literal]
     conclusion := "调解员作成记录不代表委员会已将调解登记与工作记录一并立卷归档。"
     scopeNote := "第二项只核这两类材料，不评价调解协议书等其余材料或全部档案管理。"
     assumptions := ["同一份真实工作记录已归档可证明记录已作成。已证实未作成且称已归档时，两项冲突证据退回核实。"]
     externalFacts := ["工作记录是否制作、该记录是否归档、委员会是否已将调解登记立卷归档。"] },
   fun made filed registration =>
     let conflict := decide (made = .negated ∧ filed = .established)
     let record : FactStatus := if conflict = true then .undetermined
                   else if filed = .established then .established else made
     let archive : FactStatus := if conflict = true then .undetermined
                    else if made = .negated then .negated else filed
     (record, registration.and archive)⟩

/-- 作成未明但确定未归档时，仅第二项可以确定为否。
作成和归档证据冲突时，若调解登记也未归档，仍能单独否定第二项。 -/
theorem record_stages (made filed reg : FactStatus) :
    let out := records.expected made filed reg
    (out.1 = .established ↔ made = .established ∨
      (made = .undetermined ∧ filed = .established)) ∧
    (out.1 = .negated ↔ made = .negated ∧ filed ≠ .established) ∧
    (out.2 = .established ↔ made ≠ .negated ∧ filed = .established ∧ reg = .established) ∧
    (out.2 = .negated ↔ reg = .negated ∨ filed = .negated ∨
      (made = .negated ∧ filed ≠ .established)) := by
  cases made <;> cases filed <;> cases reg <;> decide

end CnLaw.Semantics.Procedural.PeopleMediation.RiskResponse
