import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 网络司法拍卖撤销与撤销后的救济

《最高人民法院关于人民法院网络司法拍卖若干问题的规定》第31、32条，
法释〔2016〕18号，2016年5月30日通过，2017年1月1日起施行。
见 corpus/online_judicial_auction.md。仅考察同一次拍卖，时间效力及程序资格另核。
-/

namespace CnLaw.Semantics.CivilProcedure.OnlineAuctionRevocation

open CnLaw CnLaw.Organization

/-- 第一项的误解与目的落空须沿同一严重失实事项核实因果。 -/
@[legal_model] structure Description where
  seriouslyFalse : FactStatus
  materialMistakeCaused : FactStatus
  purposeFrustratedAsResult : FactStatus
  undetectableAtAuction : FactStatus
  defectPublicized : FactStatus
  responsibilityPublicized : FactStatus

@[legal_model] def misleading (d : Description) : FactStatus :=
  d.seriouslyFalse.and (d.materialMistakeCaused.and (d.purposeFrustratedAsResult.and
    (d.undetectableAtAuction.or (d.defectPublicized.and d.responsibilityPublicized)).not))

theorem description_iff (d : Description) :
    (misleading d = .established ↔ d.seriouslyFalse = .established ∧
      d.materialMistakeCaused = .established ∧ d.purposeFrustratedAsResult = .established ∧
      d.undetectableAtAuction = .negated ∧
      (d.defectPublicized = .negated ∨ d.responsibilityPublicized = .negated)) ∧
    (misleading d = .negated ↔ d.seriouslyFalse = .negated ∨
      d.materialMistakeCaused = .negated ∨ d.purposeFrustratedAsResult = .negated ∨
      d.undetectableAtAuction = .established ∨
      (d.defectPublicized = .established ∧ d.responsibilityPublicized = .established)) := by
  simp only [misleading, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff, iff_self, and_self]

theorem incomplete_disclosure (responsibility : FactStatus) :
    misleading ⟨.established, .established, .established, .negated, .established,
      responsibility⟩ = responsibility.not := by
  cases responsibility <;> decide

/-- 各项中的致损均限于对应行为和该项指定的受损主体，不能跨项借用。 -/
@[legal_model] structure Grounds where
  description : Description
  resultWrongFromListedCause : FactStatus
  seriousHarmFromError : FactStatus
  collusionBetweenSpecifiedActors : FactStatus
  harmFromCollusion : FactStatus
  buyerIneligible : FactStatus
  unlawfulExclusion : FactStatus
  unequalTermsForEqualRights : FactStatus
  otherSeriousBreach : FactStatus
  harmFromOtherBreach : FactStatus

@[legal_model] def anyGround (g : Grounds) : FactStatus :=
  (misleading g.description).or
    ((g.resultWrongFromListedCause.and g.seriousHarmFromError).or
    ((g.collusionBetweenSpecifiedActors.and g.harmFromCollusion).or
    (g.buyerIneligible.or ((g.unlawfulExclusion.or g.unequalTermsForEqualRights).or
    (g.otherSeriousBreach.and g.harmFromOtherBreach)))))

@[legal_model] def mustSupport : LegalModel (FactStatus → FactStatus → Grounds → FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 31, "1"⟩
                 quotation := "当事人、利害关系人提出异议请求撤销网络司法拍卖，符合下列情形之一的，人民法院应当支持：" }
     methods := [.literal]
     conclusion := "当事人或利害关系人提出异议请求撤销，具备第31条任一事由，应支持该请求。"
     scopeNote := "第一项的两种例外仅排除该项。第二项要求严重损害，第三项与第六项不借用这一损害程度门槛。"
     supporting := [
       { source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 31, "1.1"⟩
                     quotation := "（一）由于拍卖财产的文字说明、视频或者照片展示以及瑕疵说明严重失实，致使买受人产生重大误解，购买目的无法实现的，但拍卖时的技术水平不能发现或者已经就相关瑕疵以及责任承担予以公示说明的除外；" }
         role := .relatedProvision
         scopeNote := "严重失实及例外。" },
       { source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 31, "1.2"⟩
                     quotation := "（二）由于系统故障、病毒入侵、黑客攻击、数据错误等原因致使拍卖结果错误，严重损害当事人或者其他竞买人利益的；" }
         role := .relatedProvision
         scopeNote := "结果错误及严重损害。" },
       { source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 31, "1.3"⟩
                     quotation := "（三）竞买人之间，竞买人与网络司法拍卖服务提供者之间恶意串通，损害当事人或者其他竞买人利益的；" }
         role := .relatedProvision
         scopeNote := "恶意串通致损。" },
       { source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 31, "1.4"⟩
                     quotation := "（四）买受人不具备法律、行政法规和司法解释规定的竞买资格的；" }
         role := .relatedProvision
         scopeNote := "竞买资格欠缺。" },
       { source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 31, "1.5"⟩
                     quotation := "（五）违法限制竞买人参加竞买或者对享有同等权利的竞买人规定不同竞买条件的；" }
         role := .relatedProvision
         scopeNote := "违法限制或条件歧视。" },
       { source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 31, "1.6"⟩
                     quotation := "（六）其他严重违反网络司法拍卖程序且损害当事人或者竞买人利益的情形。" }
         role := .relatedProvision
         scopeNote := "其他严重程序违法致损。" }]
     externalFacts := ["申请人身份、异议及请求、每项行为与相应主体、损害程度、因果、技术水平和公示范围。"] },
   fun eligible requested g => eligible.and (requested.and (anyGround g))⟩

theorem grounds_iff (g : Grounds) :
    (anyGround g = .established ↔ misleading g.description = .established ∨
      (g.resultWrongFromListedCause = .established ∧ g.seriousHarmFromError = .established) ∨
      (g.collusionBetweenSpecifiedActors = .established ∧ g.harmFromCollusion = .established) ∨
      g.buyerIneligible = .established ∨
      (g.unlawfulExclusion = .established ∨ g.unequalTermsForEqualRights = .established) ∨
      (g.otherSeriousBreach = .established ∧ g.harmFromOtherBreach = .established)) ∧
    (anyGround g = .negated ↔ misleading g.description = .negated ∧
      (g.resultWrongFromListedCause = .negated ∨ g.seriousHarmFromError = .negated) ∧
      (g.collusionBetweenSpecifiedActors = .negated ∨ g.harmFromCollusion = .negated) ∧
      g.buyerIneligible = .negated ∧
      (g.unlawfulExclusion = .negated ∧ g.unequalTermsForEqualRights = .negated) ∧
      (g.otherSeriousBreach = .negated ∨ g.harmFromOtherBreach = .negated)) := by
  simp only [anyGround, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, iff_self, and_self]

theorem support_iff (e r : FactStatus) (g : Grounds) :
    (mustSupport.expected e r g = .established ↔
      e = .established ∧ r = .established ∧ anyGround g = .established) ∧
    (mustSupport.expected e r g = .negated ↔
      e = .negated ∨ r = .negated ∨ anyGround g = .negated) := by
  simp only [mustSupport, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem independent_ground (g : Grounds) (h : g.buyerIneligible = .established) :
    mustSupport.expected .established .established g = .established := by
  exact (support_iff ..).1.mpr ⟨rfl, rfl, (grounds_iff g).1.mpr (.inr (.inr (.inr (.inl h))))⟩

/-- 第32条的主体还包括案外人。法院的行为对应国家赔偿申请，其他主体的行为对应另诉。 -/
@[legal_model] def remedies : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := { provision := ⟨.registered "online_judicial_auction", "2016-05-30", .ordinary 32, "1"⟩
                 quotation := "网络司法拍卖被人民法院撤销，当事人、利害关系人、案外人认为人民法院的拍卖行为违法致使其合法权益遭受损害的，可以依法申请国家赔偿；认为其他主体的行为违法致使其合法权益遭受损害的，可以另行提起诉讼。" }
     methods := [.literal]
     conclusion := "法院已撤销拍卖，适格主体认为法院拍卖行为违法致损的可以申请国家赔偿，认为其他主体违法致损的可以另诉。"
     scopeNote := "两项均指救济途径，不认定行为违法、因果或赔偿请求最终成立。"
     externalFacts := ["法院已撤销、当事人或利害关系人或案外人身份、该人分别认为哪一主体违法致损。"] },
   fun revoked person court other => ((revoked.and (person.and court)), (revoked.and (person.and other)))⟩

theorem routes_iff (revoked person court other : FactStatus) :
    ((remedies.expected revoked person court other).1 = .established ↔
      (revoked = .established ∧ (person = .established ∧ court = .established))) ∧
    ((remedies.expected revoked person court other).1 = .negated ↔
      (revoked = .negated ∨ (person = .negated ∨ court = .negated))) ∧
    ((remedies.expected revoked person court other).2 = .established ↔
      (revoked = .established ∧ (person = .established ∧ other = .established))) ∧
    ((remedies.expected revoked person court other).2 = .negated ↔
      (revoked = .negated ∨ (person = .negated ∨ other = .negated))) := by
  simp only [remedies, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    iff_self, and_self]

theorem support_before_revocation (g : Grounds) (h : g.buyerIneligible = .established)
    (court other : FactStatus) :
    mustSupport.expected .established .established g = .established ∧
    remedies.expected .negated .established court other = (.negated, .negated) := by
  exact ⟨independent_ground g h, rfl⟩

theorem provision_locations :
    ((mustSupport.reading.source :: mustSupport.supporting) ++ [remedies.reading.source]).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
      [(.ordinary 31, "1"), (.ordinary 31, "1.1"), (.ordinary 31, "1.2"),
       (.ordinary 31, "1.3"), (.ordinary 31, "1.4"), (.ordinary 31, "1.5"),
       (.ordinary 31, "1.6"), (.ordinary 32, "1")] := by decide

end CnLaw.Semantics.CivilProcedure.OnlineAuctionRevocation
