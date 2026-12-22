import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 矿业权流转中合同效力、履约救济与登记的分工

《最高人民法院关于审理矿产资源纠纷案件适用法律若干问题的解释》第5至8条，
法释〔2026〕2号，2025年12月13日通过，2026年2月1日起施行。
原文见 corpus/mineral_resources_interp.md。限依第23条等核定适用本解释的案件，
尤其须另核2025年7月1日前法律事实的过渡规则。

各输出只核对支持特定诉请的事由。未触发一项事由不能推出合同无效、
权利消灭或法院应驳回全部请求。转让登记对象及当事人身份逐笔核实。
-/

namespace CnLaw.Semantics.MiningRightsTransfer

open CnLaw CnLaw.Organization

/-- 第5条的合同范围依原文开放，另核争议合同是否属于本条。 -/
@[legal_model] def formation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "mineral_resources_interp", "2025-12-13", .ordinary 5, "1"⟩
                 quotation := "当事人请求确认矿业权转让、出资、抵押或者合作勘查、开采等合同自依法成立之日起生效的，人民法院应予支持，但是国家另有规定、矿业权出让合同或者当事人另有约定的除外。" }
     methods := [.literal]
     conclusion := "依法成立并请求确认自成立日起生效时，国家另有规定、出让合同另有约定或当事人另有约定均可排除本条的一般路径。"
     scopeNote := "限本条所涉矿业权流转等合同。排除一般路径时另查生效规则，不据此确定矿业权归属。"
     externalFacts := ["依法成立、当事人请求确认自成立之日起生效、三类特别规定或约定。"] },
   fun formed claim state grant parties =>
     formed.and (claim.and (state.or (grant.or parties)).not)⟩

theorem formation_iff (f q s g p : FactStatus) :
    formation.expected f q s g p = .established ↔
      f = .established ∧ q = .established ∧ s = .negated ∧ g = .negated ∧ p = .negated := by
  simp only [formation, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.or_eq_negated_iff]

theorem formation_negated_iff (f q s g p : FactStatus) :
    formation.expected f q s g p = .negated ↔
      f = .negated ∨ q = .negated ∨ s = .established ∨ g = .established ∨ p = .established := by
  simp only [formation, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff]

/-- 第6条限矿业权转让、出资合同。第二项按解除并承担违约责任的合并请求核对。 -/
@[legal_model] def performance : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "mineral_resources_interp", "2025-12-13", .ordinary 6, "1"⟩
                 quotation := "矿业权转让、出资合同生效后，矿业权人未依约履行转移矿业权的义务，合同相对人请求其继续履行的，人民法院应予支持。" }
     methods := [.literal, .systematic]
     conclusion := "生效后未按约转移，相对人请求继续履行不另需催告。解除并追究违约责任的路径须经催告且合理期限内仍未履行。"
     scopeNote := "未依约履行指已有转移义务且违反，不从合同成立直接推定。合理期限长短外部核定。"
     supporting := [{ source := { provision := ⟨.registered "mineral_resources_interp", "2025-12-13", .ordinary 6, "2"⟩
                                  quotation := "矿业权人未依约履行转移矿业权的义务，经催告后在合理期限内仍未履行，合同相对人请求解除合同并由矿业权人承担违约责任的，人民法院应予支持。" }
                      role := .relatedProvision
                      scopeNote := "催告与合理期限对应解除并追责的请求。" }]
     externalFacts := ["合同生效、违反转移义务、继续履行请求、催告、催告后合理期限内仍未履行、解除并追责请求。"] },
   fun effective breach perform demand stillFailed terminate =>
     (effective.and (breach.and perform), breach.and (demand.and (stillFailed.and terminate)))⟩

theorem performance_iff (e b p d f t : FactStatus) :
    let r := performance.expected e b p d f t
    (r.1 = .established ↔ e = .established ∧ b = .established ∧ p = .established) ∧
    (r.1 = .negated ↔ e = .negated ∨ b = .negated ∨ p = .negated) ∧
    (r.2 = .established ↔ b = .established ∧ d = .established ∧ f = .established ∧ t = .established) ∧
    (r.2 = .negated ↔ b = .negated ∨ d = .negated ∨ f = .negated ∨ t = .negated) := by
  simp only [performance, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem before_demand (later : FactStatus) :
    performance.expected .established .established .established .negated later .established =
      (.established, .negated) := by cases later <;> decide

/-- 围绕同一矿业权及同一第三人。后合同是否恶意串通订立和是否造成不能取得须独立认定。 -/
@[legal_model] structure Resale where
  transferredAgainAfterEffectiveContract : FactStatus
  registeredToThirdParty : FactStatus
  terminationRefundAndLiabilityClaim : FactStatus
  collusiveSecondContract : FactStatus
  therebyPreventedAcquisition : FactStatus
  invalidityClaim : FactStatus

@[legal_model] def resale : LegalModel (Resale → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "mineral_resources_interp", "2025-12-13", .ordinary 7, "1"⟩
                 quotation := "矿业权转让合同生效后，转让人又将矿业权转让给第三人并办理了转移登记，受让人请求解除合同、返还已付转让款，并由转让人承担违约责任的，人民法院应予支持。" }
     methods := [.literal]
     conclusion := "先合同生效后再转让并登记可触发解除、返还已付款和承担违约责任的请求。确认后合同无效另核恶意串通、登记及因此无法取得。"
     scopeNote := "第一项按原文组合请求核验，不给部分请求下结论。第二项针对转让人与第三人另订的合同。"
     supporting := [{ source := { provision := ⟨.registered "mineral_resources_interp", "2025-12-13", .ordinary 7, "2"⟩
                                  quotation := "转让人与第三人恶意串通另行订立矿业权转让合同并办理了转移登记，导致受让人无法取得矿业权，受让人请求确认转让人与第三人订立的合同无效的，人民法院应予支持。" }
                      role := .relatedProvision
                      scopeNote := "恶意串通订立后合同与取得障碍的因果不得省略。" }]
     externalFacts := ["先后转让、第三人登记、关于先合同的组合请求、恶意串通、取得障碍及因果、确认后合同无效请求。"] },
   fun r =>
     (r.transferredAgainAfterEffectiveContract.and
        (r.registeredToThirdParty.and r.terminationRefundAndLiabilityClaim),
      r.collusiveSecondContract.and (r.registeredToThirdParty.and
        (r.therebyPreventedAcquisition.and r.invalidityClaim)))⟩

theorem resale_iff (r : Resale) :
    ((resale.expected r).1 = .established ↔
      r.transferredAgainAfterEffectiveContract = .established ∧
      r.registeredToThirdParty = .established ∧ r.terminationRefundAndLiabilityClaim = .established) ∧
    ((resale.expected r).1 = .negated ↔
      r.transferredAgainAfterEffectiveContract = .negated ∨
      r.registeredToThirdParty = .negated ∨ r.terminationRefundAndLiabilityClaim = .negated) ∧
    ((resale.expected r).2 = .established ↔ r.collusiveSecondContract = .established ∧
      r.registeredToThirdParty = .established ∧ r.therebyPreventedAcquisition = .established ∧
      r.invalidityClaim = .established) ∧
    ((resale.expected r).2 = .negated ↔ r.collusiveSecondContract = .negated ∨
      r.registeredToThirdParty = .negated ∨ r.therebyPreventedAcquisition = .negated ∨
      r.invalidityClaim = .negated) := by
  simp only [resale, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem separate_collusion (collusion : FactStatus) :
    resale.expected ⟨.established, .established, .established, collusion,
      .established, .established⟩ = (.established, collusion) := by
  cases collusion <;> decide

/-- 由受让人请求确认自记簿时取得，以及当事人在证簿冲突时请求以簿为准。 -/
@[legal_model] def register : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "mineral_resources_interp", "2025-12-13", .ordinary 8, "1"⟩
                 quotation := "受让人请求确认自矿业权相关事项记载于矿业权登记簿时取得矿业权的，人民法院应予支持。" }
     methods := [.literal]
     conclusion := "以记簿时点核对受让人取得请求。证簿记载冲突时，以簿为准的请求有登记簿确有错误的证明例外。"
     scopeNote := "第一项的记载指已核实对应本次受让的真实登记事实。第二项例外成立时不推定证书正确。"
     supporting := [{ source := { provision := ⟨.registered "mineral_resources_interp", "2025-12-13", .ordinary 8, "2"⟩
                                  quotation := "矿业权证书与矿业权登记簿记载不一致，当事人请求以矿业权登记簿为准的，除有证据证明矿业权登记簿确有错误外，人民法院应予支持。" }
                      role := .relatedProvision
                      scopeNote := "证明登记簿确有错误不同于仅有不一致。" }]
     externalFacts := ["对应受让事项的登记、按记簿时点确认取得的请求、证簿不一致、以簿为准请求、登记簿错误已获证明。"] },
   fun recorded acquisition mismatch priority errorProved =>
     (recorded.and acquisition, mismatch.and (priority.and errorProved.not))⟩

theorem register_iff (r a m p e : FactStatus) :
    let out := register.expected r a m p e
    (out.1 = .established ↔ r = .established ∧ a = .established) ∧
    (out.1 = .negated ↔ r = .negated ∨ a = .negated) ∧
    (out.2 = .established ↔ m = .established ∧ p = .established ∧ e = .negated) ∧
    (out.2 = .negated ↔ m = .negated ∨ p = .negated ∨ e = .established) := by
  simp only [register, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

theorem formation_before_entry :
    formation.expected .established .established .negated .negated .negated = .established ∧
    register.expected .negated .established .negated .negated .undetermined =
      (.negated, .negated) ∧
    register.expected .established .established .established .established .undetermined =
      (.established, .undetermined) := by decide

theorem provision_locations :
    ([formation.reading.source] ++ (performance.reading.source :: performance.supporting) ++
      (resale.reading.source :: resale.supporting) ++ (register.reading.source :: register.supporting)).map
        (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 5, "1"), (.ordinary 6, "1"), (.ordinary 6, "2"), (.ordinary 7, "1"),
       (.ordinary 7, "2"), (.ordinary 8, "1"), (.ordinary 8, "2")] := by decide

end CnLaw.Semantics.MiningRightsTransfer
