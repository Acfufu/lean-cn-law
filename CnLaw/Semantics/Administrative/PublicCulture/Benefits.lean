import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 公共文化设施补助、捐赠税惠与专用基金
《中华人民共和国公共文化服务保障法》2016-12-25 通过，依第65条自 2017-03-01 施行。
https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202012/t20201204_905423.html

每行是一种完整事实认定。传入同一事项所有仍可能的认定，保留事实间的相关性。
空表表示缺证。行内 false 和 none 均为已排除，不能用来填补未知事实。
-/

namespace CnLaw.Semantics.Administrative.PublicCulture.Benefits
open CnLaw CnLaw.Organization

@[legal_auxiliary "对互为备选的完整认定取一致结论，空集不作全称推断"]
private def consensus {α : Type} (test : α → Bool) (xs : List α) : FactStatus :=
  if xs.isEmpty then .undetermined
  else if xs.all test then .established
  else if xs.any test then .undetermined else .negated

@[legal_auxiliary "非空且所有备选通过"]
private theorem yes {α : Type} (p : α → Bool) (xs : List α) :
    consensus p xs = .established ↔ xs ≠ [] ∧ ∀ x ∈ xs, p x = true := by
  cases xs <;> simp [consensus, List.all_eq_true] <;> split <;> simp_all

@[legal_auxiliary "非空且没有通过的备选"]
private theorem no {α : Type} (p : α → Bool) (xs : List α) :
    consensus p xs = .negated ↔ xs ≠ [] ∧ ∀ x ∈ xs, p x = false := by
  cases xs with
  | nil => simp [consensus]
  | cons a xs =>
    cases h : p a <;> simp [consensus, h, List.any_eq_true] <;> split <;> simp_all

@[legal_auxiliary "无证据或同时存在通过与不通过的备选"]
private theorem pending {α : Type} (p : α → Bool) (xs : List α) :
    consensus p xs = .undetermined ↔ xs = [] ∨
      (∃ x ∈ xs, p x = true) ∧ (∃ x ∈ xs, p x = false) := by
  rw [FactStatus.eq_undetermined_iff_of_established_negated (yes p xs) (no p xs)]
  by_cases h : xs = []
  · simp [h]
  · simp [h, and_comm]

@[legal_model] structure Facility where
  publicCultural : Bool
  free : Bool
  preferential : Bool

@[legal_model] def subsidy : LegalModel (List Facility → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_064", "2016-12-25"⟩ 47 "1"
    "免费或者优惠开放的公共文化设施，按照国家规定享受补助。").literalModel
    "公共文化设施免费、优惠开放任一即可进入按国家规定享受补助的范围。"
    "只核条内条件。国家规定的具体资格、额度和拨付另查。"
    (consensus fun f => f.publicCultural && (f.free || f.preferential))
    (externalFacts := ["同一设施的性质和开放方式的全部可能认定。"])

theorem subsidy_iff (xs : List Facility) :
    subsidy.expected xs = .established ↔ xs ≠ [] ∧
      ∀ f ∈ xs, f.publicCultural = true ∧ (f.free = true ∨ f.preferential = true) := by
  simp [subsidy, LawSource.SourceText.literalModel, LegalModel.literal, yes]

theorem subsidy_excluded_iff (xs : List Facility) :
    subsidy.expected xs = .negated ↔ xs ≠ [] ∧
      ∀ f ∈ xs, f.publicCultural = false ∨ (f.free = false ∧ f.preferential = false) := by
  simp only [subsidy, LawSource.SourceText.literalModel, LegalModel.literal, no,
    Bool.and_eq_false_iff, Bool.or_eq_false_iff]

theorem subsidy_pending_iff (xs : List Facility) :
    subsidy.expected xs = .undetermined ↔ xs = [] ∨
      (∃ f ∈ xs, f.publicCultural = true ∧ (f.free = true ∨ f.preferential = true)) ∧
      (∃ f ∈ xs, f.publicCultural = false ∨ (f.free = false ∧ f.preferential = false)) := by
  simp only [subsidy, LawSource.SourceText.literalModel, LegalModel.literal, pending,
    Bool.and_eq_false_iff, Bool.or_eq_false_iff, Bool.and_eq_true, Bool.or_eq_true]

example : subsidy.expected [⟨true, true, false⟩, ⟨true, false, true⟩] = .established := by decide
example : subsidy.expected [⟨false, true, true⟩, ⟨true, false, false⟩] = .negated := by decide

@[legal_model, legal_non_action] inductive Donor where
  | citizen | legalPerson | otherOrganization
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Channel where
  | publicInterestSociety | government | department
  deriving DecidableEq

/-- 层级以人民政府相对县级的比较结果表示。部门随所属政府，公益性社会团体忽略此值。 -/
@[legal_model] structure Donation where
  donor : Option Donor
  propertyDonated : Bool
  forService : Bool
  via : Option Channel
  governmentVsCounty : Ordering

@[legal_model] def tax : LegalModel (List Donation → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_064", "2016-12-25"⟩ 50 "1"
    "公民、法人和其他组织通过公益性社会团体或者县级以上人民政府及其部门，捐赠财产用于公共文化服务的，依法享受税收优惠。").literalModel
    "列明主体捐赠财产用于公共文化服务，还须经公益性社会团体或县级及以上人民政府或其部门。"
    "只核本款明示条件，不判定税种、税额、扣除比例或实际核准。"
    (consensus fun d => d.donor.isSome && d.propertyDonated && d.forService &&
      match d.via with
      | some .publicInterestSociety => true
      | some .government | some .department => d.governmentVsCounty != .lt
      | none => false)
    (externalFacts := ["捐赠主体、财产捐赠及用途、经由的组织资格和所属政府层级的全部可能认定。"])

theorem tax_iff (xs : List Donation) :
    tax.expected xs = .established ↔ xs ≠ [] ∧ ∀ d ∈ xs,
      d.donor ≠ none ∧ d.propertyDonated = true ∧ d.forService = true ∧
      (d.via = some .publicInterestSociety ∨
        ((d.via = some .government ∨ d.via = some .department) ∧
          (d.governmentVsCounty = .eq ∨ d.governmentVsCounty = .gt))) := by
  simp only [tax, LawSource.SourceText.literalModel, LegalModel.literal, yes]
  apply and_congr_right
  intro _
  apply forall_congr'
  intro d
  apply forall_congr'
  intro _
  cases d with
  | mk who gift use via level =>
    cases via with
    | none => simp
    | some c => cases who <;> cases c <;> cases level <;> simp

theorem tax_excluded_iff (xs : List Donation) :
    tax.expected xs = .negated ↔ xs ≠ [] ∧ ∀ d ∈ xs,
      d.donor = none ∨ d.propertyDonated = false ∨ d.forService = false ∨
      d.via = none ∨ (d.via ≠ some .publicInterestSociety ∧ d.governmentVsCounty = .lt) := by
  simp only [tax, LawSource.SourceText.literalModel, LegalModel.literal, no]
  apply and_congr_right
  intro _
  apply forall_congr'
  intro d
  apply forall_congr'
  intro _
  cases d with
  | mk who gift use via level =>
    cases via with
    | none => simp
    | some c =>
      cases c <;> cases level <;>
        simp only [Bool.and_eq_false_iff] <;> simp [or_assoc]

theorem tax_pending_iff (xs : List Donation) :
    tax.expected xs = .undetermined ↔ xs = [] ∨
      (∃ d ∈ xs, tax.expected [d] = .established) ∧
      (∃ d ∈ xs, tax.expected [d] = .negated) := by
  simp [tax, LawSource.SourceText.literalModel, LegalModel.literal, pending, yes, no]

theorem department_threshold (who : Donor) (level : Ordering) :
    tax.expected [⟨some who, true, true, some .department, level⟩] =
      if level = .lt then .negated else .established := by
  cases level <;> rfl

theorem society_independent (who : Donor) (level : Ordering) :
    tax.expected [⟨some who, true, true, some .publicInterestSociety, level⟩] =
      .established := by rfl

example : tax.expected [⟨some .citizen, true, true, some .government, .eq⟩,
    ⟨some .citizen, true, true, some .department, .lt⟩] = .undetermined := by decide

example : tax.expected [⟨some .legalPerson, true, false, some .government, .gt⟩,
    ⟨some .legalPerson, true, true, none, .gt⟩] = .negated := by decide

/-- 设立方式开放。核对拟设基金的用途安排，不推定财产实际支付。 -/
@[legal_model] structure FundPlan where
  establishingFund : Bool
  publicServicePurpose : Bool
  otherPurpose : Bool

@[legal_model] def encouragement : LegalModel (List FundPlan → FactStatus) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_064", "2016-12-25"⟩ 50 "2"
    "国家鼓励通过捐赠等方式设立公共文化服务基金，专门用于公共文化服务。").literalModel
    "鼓励设立专用于公共文化服务的基金，捐赠仅为例示。"
    "只判断是否属于本款鼓励的设立安排，不创设强制义务或税惠。"
    (consensus fun f => f.establishingFund && f.publicServicePurpose && !f.otherPurpose)
    (externalFacts := ["设立计划及是否兼有公共文化服务以外用途的全部可能认定。"])

theorem fund_iff (xs : List FundPlan) :
    encouragement.expected xs = .established ↔ xs ≠ [] ∧ ∀ f ∈ xs,
      f.establishingFund = true ∧ f.publicServicePurpose = true ∧ f.otherPurpose = false := by
  simp [encouragement, LawSource.SourceText.literalModel, LegalModel.literal, yes, and_assoc]

theorem fund_excluded_iff (xs : List FundPlan) :
    encouragement.expected xs = .negated ↔ xs ≠ [] ∧ ∀ f ∈ xs,
      f.establishingFund = false ∨ f.publicServicePurpose = false ∨ f.otherPurpose = true := by
  simp only [encouragement, LawSource.SourceText.literalModel, LegalModel.literal, no,
    Bool.and_eq_false_iff, Bool.not_eq_false', or_assoc]

theorem fund_pending_iff (xs : List FundPlan) :
    encouragement.expected xs = .undetermined ↔ xs = [] ∨
      (∃ f ∈ xs, encouragement.expected [f] = .established) ∧
      (∃ f ∈ xs, encouragement.expected [f] = .negated) := by
  simp [encouragement, LawSource.SourceText.literalModel, LegalModel.literal, pending, yes, no]

theorem dedicated_fund_cannot_replace_channel (who : Donor) (level : Ordering) :
    encouragement.expected [⟨true, true, false⟩] = .established ∧
    tax.expected [⟨some who, true, true, none, level⟩] = .negated := by
  exact ⟨rfl, rfl⟩

example : encouragement.expected [⟨true, true, true⟩] = .negated := by decide

/-- 固定为公民捐赠且用途符合，单凭开放与渠道证据即可实现九种组合。
每一组都有非空事实认定，不借空输入制造未定。 -/
theorem independent_benefits (s t : FactStatus) :
    ∃ (fs : List Facility) (ds : List Donation),
      fs ≠ [] ∧ ds ≠ [] ∧ (∀ f ∈ fs, f.publicCultural = true) ∧
      (∀ d ∈ ds, d.donor = some .citizen ∧ d.propertyDonated = true ∧ d.forService = true) ∧
      subsidy.expected fs = s ∧ tax.expected ds = t := by
  let a : Facility := ⟨true, false, true⟩
  let b : Facility := ⟨true, false, false⟩
  let c : Donation := ⟨some .citizen, true, true, some .government, .eq⟩
  let d : Donation := ⟨some .citizen, true, true, some .government, .lt⟩
  refine ⟨(match s with
    | .established => [a]
    | .negated => [b]
    | .undetermined => [a, b]), (match t with
    | .established => [c]
    | .negated => [d]
    | .undetermined => [c, d]), ?_⟩
  cases s <;> cases t <;> simp [a, b, c, d] <;> exact ⟨rfl, rfl⟩

/-! 第50条第一款的主体与渠道分别绑定到计算使用的类型。 -/

@[legal_model] def donors : LegalModel (List Donor) :=
  tax.reading.source.literalModel "公民、法人和其他组织均可作为捐赠人。"
    "仅核主体类别。" [.citizen, .legalPerson, .otherOrganization]

@[legal_model] def donorTerms : LegalModel.EnumerationMapping donors :=
  donors.mapEntries [("公民", [.citizen]), ("法人", [.legalPerson]), ("其他组织", [.otherOrganization])]

@[legal_model] def channels : LegalModel (List Channel) :=
  tax.reading.source.literalModel "渠道分为公益性社会团体、县级以上人民政府及其部门。"
    "层级限制由捐赠税惠规则另核。" [.publicInterestSociety, .government, .department]

@[legal_model] def channelTerms : LegalModel.EnumerationMapping channels :=
  channels.mapEntries [("公益性社会团体", [.publicInterestSociety]),
    ("县级以上人民政府", [.government]), ("其部门", [.department])]

@[legal_model, legal_non_action] inductive BenefitClause where
  | facilitySubsidy | donationRelief | dedicatedFund
  deriving DecidableEq

@[legal_model] def subsidyClause : LegalModel (List BenefitClause) :=
  subsidy.reading.source.literalModel "符合开放条件的设施按国家规定享受补助。"
    "第四十七条第一款。" [.facilitySubsidy]

@[legal_model] def subsidyTerms : LegalModel.EnumerationMapping subsidyClause :=
  subsidyClause.mapSingleExplicit "免费或者优惠开放的公共文化设施，按照国家规定享受补助" [.facilitySubsidy]

@[legal_model] def taxClause : LegalModel (List BenefitClause) :=
  tax.reading.source.literalModel "符合渠道及用途条件的捐赠人依法享受税收优惠。"
    "第五十条第一款。" [.donationRelief]

@[legal_model] def taxTerms : LegalModel.EnumerationMapping taxClause :=
  taxClause.mapSingleExplicit
    "公民、法人和其他组织通过公益性社会团体或者县级以上人民政府及其部门，捐赠财产用于公共文化服务的，依法享受税收优惠"
    [.donationRelief]

@[legal_model] def fundClause : LegalModel (List BenefitClause) :=
  encouragement.reading.source.literalModel "国家鼓励设立专用基金。"
    "第五十条第二款，保留捐赠以外方式。" [.dedicatedFund]

@[legal_model] def fundTerms : LegalModel.EnumerationMapping fundClause :=
  fundClause.mapSingleExplicit "国家鼓励通过捐赠等方式设立公共文化服务基金，专门用于公共文化服务" [.dedicatedFund]

@[legal_auxiliary "三款共用已登记的行为映射，区分利益错接与未识别的残句"]
private def decodeBenefit (text : String) : Option (List BenefitClause) :=
  subsidyTerms.decodeExact "按照国家规定享受补助"
    "免费或者优惠开放的公共文化设施，按照国家规定享受补助" text <|>
  taxTerms.decodeExact "依法享受税收优惠"
    "公民、法人和其他组织通过公益性社会团体或者县级以上人民政府及其部门，捐赠财产用于公共文化服务的，依法享受税收优惠" text <|>
  fundTerms.decodeExact "鼓励通过捐赠等方式设立公共文化服务基金，专门用于公共文化服务"
    "国家鼓励通过捐赠等方式设立公共文化服务基金，专门用于公共文化服务" text

@[norm_projection] def subsidyProjection : LegalModel.EnumerationProjection subsidyClause :=
  subsidyTerms.statement .right "免费或者优惠开放的公共文化设施"
    (decode := decodeBenefit)
    (prerequisites := ["免费或者优惠开放"])
    (wrongActors := ["公共文化设施管理单位"])
    (wrongStatements := ["依法享受税收优惠"])

@[norm_projection] def taxProjection : LegalModel.EnumerationProjection taxClause :=
  taxTerms.statement .right "公民、法人和其他组织"
    (decode := decodeBenefit)
    (prerequisites := ["通过公益性社会团体或者县级以上人民政府及其部门捐赠财产用于公共文化服务"])
    (wrongActors := ["公益性社会团体"])
    (wrongStatements := ["按照国家规定享受补助"])

@[norm_projection] def fundProjection : LegalModel.EnumerationProjection fundClause :=
  fundTerms.statement .purpose "国家"
    (decode := decodeBenefit)
    (wrongActors := ["公民、法人和其他组织"])
    (wrongStatements := ["依法享受税收优惠"])
    (variants := [(fun _ => "鼓励通过捐赠等方式设立公共文化服务基金", none)])

end CnLaw.Semantics.Administrative.PublicCulture.Benefits
