import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 农民工欠薪案件中的查询、协助、移送和执行

《保障农民工工资支付条例》第40至42条，国务院令第724号，2019年12月30日公布，
2020年5月1日起施行。见 corpus/migrant_worker_wage_payment_regulation.md。
以人力资源社会保障行政部门依法履职为限。分别判定权限和义务，不推定已经采取措施。
-/

namespace CnLaw.Semantics.WagePayment.ArrearsEnforcement

open CnLaw CnLaw.Organization

/-- 同一份批准必须同时满足层级、部门和负责人要求，并且对应本次查询。 -/
@[legal_model] structure Approval where
  prefecturalCityOrHigher : FactStatus
  localHumanResourcesDepartment : FactStatus
  headApprovedThisQuery : FactStatus

@[legal_model] def authorized (a : Approval) : FactStatus :=
  a.prefecturalCityOrHigher.and
    (a.localHumanResourcesDepartment.and a.headApprovedThisQuery)

/-- 第40条。先识别须报批的查询，再核验本次报批是否符合要求。 -/
@[legal_model] def inquiry : LegalModel
    (FactStatus → FactStatus → Approval → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "migrant_worker_wage_payment_regulation", "2019-12-30", .ordinary 40, "1"⟩
                 quotation := "人力资源社会保障行政部门在查处拖欠农民工工资案件时，需要依法查询相关单位金融账户和相关当事人拥有房产、车辆等情况的，应当经设区的市级以上地方人民政府人力资源社会保障行政部门负责人批准，有关金融机构和登记部门应当予以配合。" }
     methods := [.literal]
     conclusion := "查处农民工欠薪案中依法需要本条查询时须报批。具备相应批准的查询要求有关金融机构和登记部门配合。"
     scopeNote := "限相关单位金融账户与相关当事人房产、车辆等法定范围。未据本条认定未经批准时的其他责任。"
     assumptions := ["将经适格负责人批准作为依本条核对配合义务的前提。"]
     externalFacts := ["案件查处、依法查询必要性及范围、批准机关层级和负责人批准事实。"] },
   fun investigating needed approval =>
     let basis := investigating.and needed
     (basis, basis.and (authorized approval))⟩

theorem approval_iff (a : Approval) :
    (authorized a = .established ↔ a.prefecturalCityOrHigher = .established ∧
      a.localHumanResourcesDepartment = .established ∧ a.headApprovedThisQuery = .established) ∧
    (authorized a = .negated ↔ a.prefecturalCityOrHigher = .negated ∨
      a.localHumanResourcesDepartment = .negated ∨ a.headApprovedThisQuery = .negated) := by
  simp only [authorized, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem inquiry_iff (i n : FactStatus) (a : Approval) :
    ((inquiry.expected i n a).1 = .established ↔ i = .established ∧ n = .established) ∧
    ((inquiry.expected i n a).2 = .established ↔
      (inquiry.expected i n a).1 = .established ∧ authorized a = .established) ∧
    ((inquiry.expected i n a).1 = .negated ↔ i = .negated ∨ n = .negated) ∧
    ((inquiry.expected i n a).2 = .negated ↔
      (inquiry.expected i n a).1 = .negated ∨ authorized a = .negated) := by
  simp only [inquiry, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem approval_level (level : FactStatus) :
    inquiry.expected .established .established ⟨level, .established, .established⟩ =
      (.established, level) := by
  cases level <;> decide

/-- 拒不配合、无法联系和其他符合法条的困难为替代事由。 -/
@[legal_model] def maySeekHelp : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "migrant_worker_wage_payment_regulation", "2019-12-30", .ordinary 41, "1"⟩
                 quotation := "人力资源社会保障行政部门在查处拖欠农民工工资案件时，发生用人单位拒不配合调查、清偿责任主体及相关当事人无法联系等情形的，可以请求公安机关和其他有关部门协助处理。" }
     methods := [.literal]
     conclusion := "查处案件遇到法定困难，可以请求公安机关和其他有关部门协助处理。"
     scopeNote := "无法联系的主体范围及其他同类情形由外部认定，不因无法联系推定涉嫌犯罪。"
     externalFacts := ["查处案件、用人单位拒不配合、法定主体无法联系、其他符合本款的情形。"] },
   fun investigating refusal unreachable other => (investigating.and (refusal.or (unreachable.or other)))⟩

theorem assistance_iff (investigating refusal unreachable other : FactStatus) :
    (maySeekHelp.expected investigating refusal unreachable other = .established ↔
      (investigating = .established ∧ (refusal = .established ∨ (unreachable = .established ∨ other = .established)))) ∧
    (maySeekHelp.expected investigating refusal unreachable other = .negated ↔
      (investigating = .negated ∨ (refusal = .negated ∧ (unreachable = .negated ∧ other = .negated)))) := by
  simp only [maySeekHelp, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    iff_self, and_self]

/-- 移送审查不等于定罪。 -/
@[legal_model] def mustRefer : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "migrant_worker_wage_payment_regulation", "2019-12-30", .ordinary 41, "2"⟩
                 quotation := "人力资源社会保障行政部门发现拖欠农民工工资的违法行为涉嫌构成拒不支付劳动报酬罪的，应当按照有关规定及时移送公安机关审查并作出决定。" }
     methods := [.literal]
     conclusion := "发现欠薪违法行为涉嫌构成拒不支付劳动报酬罪，应按规定及时移送公安机关。"
     scopeNote := "不以曾请求协助或已经定罪为前提，罪名构成与移送程序另核。"
     externalFacts := ["发现拖欠农民工工资的违法行为、该行为涉嫌构成本款所指犯罪。"] },
   fun discovered suspected => (discovered.and suspected)⟩

theorem referral_iff (discovered suspected : FactStatus) :
    (mustRefer.expected discovered suspected = .established ↔
      (discovered = .established ∧ suspected = .established)) ∧
    (mustRefer.expected discovered suspected = .negated ↔
      (discovered = .negated ∨ suspected = .negated)) := by
  cases discovered <;> cases suspected <;> decide

theorem independent_routes :
    maySeekHelp.expected .established .established .undetermined .undetermined = .established ∧
    mustRefer.expected .established .undetermined = .undetermined ∧
    maySeekHelp.expected .established .negated .negated .negated = .negated ∧
    mustRefer.expected .established .established = .established := by decide

@[legal_model] def mayApply : LegalModel
    (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "migrant_worker_wage_payment_regulation", "2019-12-30", .ordinary 42, "1"⟩
                 quotation := "人力资源社会保障行政部门作出责令支付被拖欠的农民工工资的决定，相关单位不支付的，可以依法申请人民法院强制执行。" }
     methods := [.literal]
     conclusion := "作出责令支付欠薪的决定而相关单位不支付，可以依法申请人民法院强制执行。"
     scopeNote := "仅核对本条申请事由，其他法定申请要件和法院是否准予执行另核。"
     externalFacts := ["针对该单位作出的责令支付决定、该单位是否支付。"] },
   fun decision paid => (decision.and paid.not)⟩

theorem application_iff (decision paid : FactStatus) :
    (mayApply.expected decision paid = .established ↔
      (decision = .established ∧ paid = .negated)) ∧
    (mayApply.expected decision paid = .negated ↔
      (decision = .negated ∨ paid = .established)) := by
  cases decision <;> cases paid <;> decide

theorem payment_unresolved (decision : FactStatus) :
    mayApply.expected decision .undetermined ≠ .established := by
  cases decision <;> decide

theorem provision_locations :
    [inquiry.provision, maySeekHelp.provision, mustRefer.provision, mayApply.provision].map
      (fun p => (p.article, p.paragraph)) =
    [(.ordinary 40, "1"), (.ordinary 41, "1"), (.ordinary 41, "2"), (.ordinary 42, "1")] := by decide

end CnLaw.Semantics.WagePayment.ArrearsEnforcement
