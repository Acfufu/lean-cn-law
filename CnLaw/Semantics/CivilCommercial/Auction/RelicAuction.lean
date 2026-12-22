import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国拍卖法》拍卖标的与文物拍卖企业条件
2015-04-24 第二次修正。第6至8条逐件检查，第10、12、13条逐企业检查。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html

各事实在同一审查时点核定。缺证或证据相抵而无法核定的一项记为未定。
分别报告条件与义务，不推断实际发证、交易效力或责任。
-/

namespace CnLaw.Semantics.Auction.RelicAuction
open CnLaw CnLaw.Organization

/-- 每次核验一件物品或一项财产权利。 -/
@[legal_model, legal_non_action] inductive Asset where
  | item
  | propertyRight
  deriving DecidableEq

@[legal_model] def assets : LegalModel (List Asset) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 6 "1" "物品或者财产权利"
     methods := [.literal]
     conclusion := "两类标的适用相同的权属或处分依据检查。"
     scopeNote := "资产类别由外部核实。" },
   [.item, .propertyRight]⟩

@[legal_model] def assetTerms : LegalModel.EnumerationMapping assets :=
  { entries := [("物品", [.item]), ("财产权利", [.propertyRight])] }

@[legal_model] def entitlement : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 6 "1"
       "拍卖标的应当是委托人所有或者依法可以处分的物品或者财产权利。"
     methods := [.literal]
     conclusion := "所有权或依法处分权限任一成立即满足本条。"
     scopeNote := "仅核委托人对该标的的权源，不决定可否买卖。"
     externalFacts := ["委托人所有、委托人依法可以处分。"] },
   fun owns power => owns.or power⟩

theorem auction_title_routes (o p : FactStatus) :
    (entitlement.expected o p = .established ↔ o = .established ∨ p = .established) ∧
    (entitlement.expected o p = .negated ↔ o = .negated ∧ p = .negated) := by
  cases o <;> cases p <;> decide

/-- 按标的类别取对应事实，输出禁止与第6、7条合并条件。 -/
@[legal_model] structure AssetFacts where
  owned : FactStatus
  disposable : FactStatus
  lawBan : FactStatus
  regulationBan : FactStatus

@[legal_model] def subjectCheck : LegalModel (AssetFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 7 "1"
       "法律、行政法规禁止买卖的物品或者财产权利，不得作为拍卖标的。"
     supporting := [⟨entitlement.reading.source, .relatedProvision, "分别核对处分依据与禁售。走其中一条权源仍受禁售约束。"⟩]
     methods := [.literal, .systematic]
     conclusion := "任一类规范禁止买卖即禁止作为拍卖标的。通过两条检查还须有权源。"
     scopeNote := "两类禁售按适用规范核定，未查明不当作无禁售。" },
   fun x =>
     let ban := x.lawBan.or x.regulationBan
     (ban, (entitlement.expected x.owned x.disposable).and ban.not)⟩

theorem auction_subject_limits (o p l r : FactStatus) :
    let result := subjectCheck.expected ⟨o,p,l,r⟩
    (result.1 = .established ↔ l = .established ∨ r = .established) ∧
    (result.1 = .negated ↔ l = .negated ∧ r = .negated) ∧
    (result.2 = .established ↔ (o = .established ∨ p = .established) ∧
      l = .negated ∧ r = .negated) ∧
    (result.2 = .negated ↔ (o = .negated ∧ p = .negated) ∨
      l = .established ∨ r = .established) := by
  cases o <;> cases p <;> cases l <;> cases r <;> decide

/-- 各款分别返回义务是否触发、是否有应办而未在拍前办妥的手续。 -/
@[legal_model] def transfer : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 8 "1"
       "依照法律或者按照国务院规定需经审批才能转让的物品或者财产权利，在拍卖前，应当依法办理审批手续。"
     methods := [.literal]
     conclusion := "任一依据要求审批即触发，拍卖时才办理不满足拍前要求。"
     scopeNote := "不从审批推断能否买卖。"
     externalFacts := ["法律要求、国务院规定要求、拍卖前已依法办妥所需审批手续。"] },
   fun law rule prior =>
     let duty := law.or rule
     (duty, duty.and prior.not)⟩

theorem auction_transfer_timing (l r b : FactStatus) :
    let result := transfer.expected l r b
    (result.1 = .established ↔ l = .established ∨ r = .established) ∧
    (result.1 = .negated ↔ l = .negated ∧ r = .negated) ∧
    (result.2 = .established ↔ (l = .established ∨ r = .established) ∧ b = .negated) ∧
    (result.2 = .negated ↔ (l = .negated ∧ r = .negated) ∨ b = .established) := by
  cases l <;> cases r <;> cases b <;> decide

@[legal_model] def relicProcedure : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 8 "2"
       "委托拍卖的文物，在拍卖前，应当经拍卖人住所地的文物行政管理部门依法鉴定、许可。"
     methods := [.literal]
     conclusion := "委托拍卖的文物须在拍前完成两项手续，均以拍卖人住所地为准。"
     scopeNote := "只查本款，不能用一般转让审批自动代替。"
     externalFacts := ["是否为委托拍卖的文物、拍卖人住所地文物行政管理部门拍前依法鉴定、该部门拍前依法许可。"] },
   fun relic appraisal permit => (relic, relic.and (appraisal.and permit).not)⟩

theorem auction_relic_omissions (d a p : FactStatus) :
    let result := relicProcedure.expected d a p
    result.1 = d ∧
    (result.2 = .established ↔ d = .established ∧ (a = .negated ∨ p = .negated)) ∧
    (result.2 = .negated ↔ d = .negated ∨ (a = .established ∧ p = .established)) := by
  cases d <;> cases a <;> cases p <;> decide

theorem auction_approval_no_substitute (r a : FactStatus) :
    transfer.expected .established r .established = (.established, .negated) ∧
    relicProcedure.expected .established a .negated = (.established, .established) := by
  cases r <;> cases a <;> decide

@[legal_model] def auctioneer : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 10 "1"
       "拍卖人是指依照本法和《中华人民共和国公司法》设立的从事拍卖活动的企业法人。"
     methods := [.literal]
     conclusion := "企业法人、两法设立要求与从事拍卖活动缺一不可。"
     scopeNote := "只判断本法拍卖人身份，两法设立合规性分别外核，不据此推断已获许可。" },
   fun corporate underAuctionLaw underCompanyLaw active =>
     FactStatus.all [corporate, underAuctionLaw, underCompanyLaw, active]⟩

theorem auction_enterprise_identity (c a l t : FactStatus) :
    (auctioneer.expected c a l t = .established ↔
      c = .established ∧ a = .established ∧ l = .established ∧ t = .established) ∧
    (auctioneer.expected c a l t = .negated ↔
      c = .negated ∨ a = .negated ∨ l = .negated ∨ t = .negated) := by
  cases c <;> cases a <;> cases l <;> cases t <;> decide

/-- 第12条六项。其他条件须依适用的法律、行政法规核实。 -/
@[legal_model, legal_non_action] inductive Requirement where
  | capital
  | organization
  | staff
  | rules
  | development
  | other
  deriving DecidableEq

@[legal_model] def requirements : LegalModel (List Requirement) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 12 "1" "企业申请取得从事拍卖业务的许可，应当具备下列条件"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 12 "1.1" "（一）有一百万元人民币以上的注册资本；", .relatedProvision, "注册资本。"⟩,
       ⟨.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 12 "1.2" "（二）有自己的名称、组织机构、住所和章程；", .relatedProvision, "四项均需具备。"⟩,
       ⟨.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 12 "1.3" "（三）有与从事拍卖业务相适应的拍卖师和其他工作人员；", .relatedProvision, "两类人员均须适配。"⟩,
       ⟨.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 12 "1.4" "（四）有符合本法和其他有关法律规定的拍卖业务规则；", .relatedProvision, "规则合规。"⟩,
       ⟨.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 12 "1.5" "（五）符合国务院有关拍卖业发展的规定；", .relatedProvision, "发展规定。"⟩,
       ⟨.inEdition ⟨"cn_03_011", "2015-04-24"⟩ 12 "1.6" "（六）法律、行政法规规定的其他条件。", .relatedProvision, "保留其他条件。"⟩]
     conclusion := "六项累计，以上含本数。"
     scopeNote := "仅审查企业申请条件，不作许可决定。" },
   [.capital, .organization, .staff, .rules, .development, .other]⟩

@[legal_model] def requirementTerms : LegalModel.EnumerationMapping requirements :=
  { entries := [("有一百万元人民币以上的注册资本", [.capital]),
                ("有自己的名称、组织机构、住所和章程", [.organization]),
                ("有与从事拍卖业务相适应的拍卖师和其他工作人员", [.staff]),
                ("有符合本法和其他有关法律规定的拍卖业务规则", [.rules]),
                ("符合国务院有关拍卖业发展的规定", [.development]),
                ("法律、行政法规规定的其他条件", [.other])] }

@[legal_model] structure Application where
  name : FactStatus
  structureInPlace : FactStatus
  domicile : FactStatus
  charter : FactStatus
  suitableAuctioneers : FactStatus
  suitableStaff : FactStatus
  lawfulRules : FactStatus
  development : FactStatus
  other : FactStatus

@[legal_auxiliary "任意自然数下限的三态比较，缺值时未定，单位及门槛由调用方给出。"]
private def atLeast (k : Nat) : Option Nat → FactStatus
  | none => .undetermined
  | some n => if k ≤ n then .established else .negated

@[legal_model] def application : LegalModel (Option Nat → Application → FactStatus) :=
  ⟨{ requirements.reading with
     assumptions := ["注册资本按人民币分记录，未核定为缺值。"]
     externalFacts := ["企业自有名称、组织机构、住所和章程，人员适配性，业务规则与相关规定、其他条件的符合情况。"] },
   fun fen x => FactStatus.all (requirements.expected.map fun
     | .capital => atLeast 100000000 fen
     | .organization => FactStatus.all [x.name, x.structureInPlace, x.domicile, x.charter]
     | .staff => x.suitableAuctioneers.and x.suitableStaff
     | .rules => x.lawfulRules
     | .development => x.development
     | .other => x.other)⟩

@[legal_auxiliary "三值合取的通用否定消去律，供化简嵌套合取使用。"]
private theorem negativeAnd (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

theorem auction_application_complete (fen : Option Nat) (x : Application) :
    application.expected fen x = .established ↔
      (∃ n, fen = some n ∧ 100000000 ≤ n) ∧ x.name = .established ∧
      x.structureInPlace = .established ∧ x.domicile = .established ∧
      x.charter = .established ∧ x.suitableAuctioneers = .established ∧
      x.suitableStaff = .established ∧ x.lawfulRules = .established ∧
      x.development = .established ∧ x.other = .established := by
  cases fen with
  | none => simp [application, requirements, FactStatus.all, FactStatus.and_eq_established_iff, atLeast]
  | some n =>
    by_cases h : 100000000 ≤ n <;>
      simp [application, requirements, FactStatus.all, FactStatus.and_eq_established_iff, atLeast, h, and_assoc]

theorem auction_application_shortfall (fen : Option Nat) (x : Application) :
    application.expected fen x = .negated ↔
      (∃ n, fen = some n ∧ n < 100000000) ∨ x.name = .negated ∨
      x.structureInPlace = .negated ∨ x.domicile = .negated ∨
      x.charter = .negated ∨ x.suitableAuctioneers = .negated ∨
      x.suitableStaff = .negated ∨ x.lawfulRules = .negated ∨
      x.development = .negated ∨ x.other = .negated := by
  cases fen with
  | none => simp [application, requirements, FactStatus.all, negativeAnd, atLeast, or_assoc]
  | some n =>
    by_cases h : 100000000 ≤ n <;>
      simp [application, requirements, FactStatus.all, negativeAnd, atLeast, h, ← Nat.not_le, or_assoc]

/-- 比较资本变化时保留所有非资本条件的实际状态。 -/
theorem auction_application_fen (x : Application) :
    let rest := FactStatus.all [x.name, x.structureInPlace, x.domicile, x.charter,
      x.suitableAuctioneers, x.suitableStaff, x.lawfulRules, x.development, x.other]
    application.expected (some 0) x = .negated ∧
    application.expected (some 1) x = .negated ∧
    application.expected (some 99999999) x = .negated ∧
    application.expected (some 100000000) x = rest ∧
    application.expected (some 100000001) x = rest ∧
    application.expected none x = FactStatus.undetermined.and rest := by
  have assoc (a b c : FactStatus) : (a.and b).and c = a.and (b.and c) := by
    cases a <;> cases b <;> cases c <;> decide
  simp [application, requirements, FactStatus.all, atLeast, assoc, FactStatus.established_and,
    FactStatus.and_established]
    <;> rfl

/-- 第13条的条件检查与主体适用分开。第二分量只在确认拍卖企业经营文物拍卖时判断。 -/
@[legal_model] def relicBusiness : LegalModel (Option Nat → FactStatus → FactStatus →
    FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_011", "2015-04-24"⟩ 13 "1"
       "拍卖企业经营文物拍卖的，应当有一千万元人民币以上的注册资本，有具有文物拍卖专业知识的人员。"
     methods := [.literal]
     conclusion := "以上含本数，资本与专业人员同时要求。"
     scopeNote := "首项仅核两条件，次项核适用主体是否满足。不能由此认定具备全部经营资格。"
     assumptions := ["注册资本按人民币分记录。"]
     externalFacts := ["具有文物拍卖专业知识的人员、拍卖企业身份、经营文物拍卖分别核定。"] },
   fun fen expert enterprise business =>
     let conditions := (atLeast 1000000000 fen).and expert
     (conditions, if enterprise.and business = .established then conditions else .undetermined)⟩

theorem auction_relic_requirements (fen : Option Nat) (p e b : FactStatus) :
    let result := (relicBusiness.expected fen p e b).1
    (result = .established ↔ (∃ n, fen = some n ∧ 1000000000 ≤ n) ∧ p = .established) ∧
    (result = .negated ↔ (∃ n, fen = some n ∧ n < 1000000000) ∨ p = .negated) := by
  cases fen with
  | none => cases p <;> simp [relicBusiness, atLeast, negativeAnd, FactStatus.and_eq_established_iff]
  | some n =>
    by_cases h : 1000000000 ≤ n <;>
      simp [relicBusiness, atLeast, negativeAnd, FactStatus.and_eq_established_iff, ← Nat.not_le, h]

theorem auction_relic_scope (fen : Option Nat) (p e b : FactStatus) :
    let result := relicBusiness.expected fen p e b
    result.2 = if e = .established ∧ b = .established then result.1 else .undetermined := by
  simp [relicBusiness, FactStatus.and_eq_established_iff]

theorem auction_relic_fen (p : FactStatus) :
    let check := fun n => (relicBusiness.expected n p .established .established).2
    check (some 0) = .negated ∧ check (some 1) = .negated ∧
    check (some 999999999) = .negated ∧ check (some 1000000000) = p ∧
    check (some 1000000001) = p ∧ check none = FactStatus.undetermined.and p := by
  cases p <;> decide

/-- 即便一般申请条件齐备，处于两门槛之间的企业仍不满足文物拍卖资本条件。 -/
theorem auction_capital_interval (n : Nat) (p : FactStatus)
    (lo : 100000000 ≤ n) (hi : n < 1000000000) :
    application.expected (some n)
      ⟨.established,.established,.established,.established,.established,
       .established,.established,.established,.established⟩ = .established ∧
    (relicBusiness.expected (some n) p .established .established).2 = .negated := by
  constructor
  · simp [auction_application_complete, lo]
  · simp [relicBusiness, atLeast, Nat.not_le.mpr hi]
    <;> rfl

example :
    let loc := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    [assets.reading, entitlement.reading, subjectCheck.reading, transfer.reading,
     relicProcedure.reading, auctioneer.reading, requirements.reading, application.reading,
     relicBusiness.reading].map (fun r => (loc r.source, r.supporting.map fun s => loc s.source)) =
    [((6,"1"), []), ((6,"1"), []), ((7,"1"), [(6,"1")]), ((8,"1"), []),
     ((8,"2"), []), ((10,"1"), []),
     ((12,"1"), [(12,"1.1"), (12,"1.2"), (12,"1.3"), (12,"1.4"), (12,"1.5"), (12,"1.6")]),
     ((12,"1"), [(12,"1.1"), (12,"1.2"), (12,"1.3"), (12,"1.4"), (12,"1.5"), (12,"1.6")]),
     ((13,"1"), [])] := rfl

end CnLaw.Semantics.Auction.RelicAuction
