import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Economic.ForeignInvestment.Regime
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港外商投资条例》准入开放边界、跨境资金自由汇兑与政府守信践诺

- **正式法名与版本**：《海南自由贸易港外商投资条例》（海南自由贸易港法规，待登记键 `hainan_ftp_foreign_investment_2025`），2025年7月30日海南省第七届人民代表大会常务委员会第十九次会议通过，海南省人民代表大会常务委员会公告第77号公布，自公布之日起施行。
- **规范重点**：第3条第2款、第7条第2款、第8条第2款、第33条准入开放边界与政策平等；第24条第1款七类资金跨境自由汇兑；第26条政府守信践诺与公共利益变更补偿；并点对点桥接《外商投资法》第4、20、25、34、36条及《立法法》第84条第3款。

## 模型边界
- 事实要件采用三值状态 `FactStatus`；资金类别仅映射条例明列项，“等”字不排除其他合法资金；限制是否“违法”属外部法律评价，合法限制不落入第24条第1款禁止范围。
- 模型仅刻画条文结构、分类边界与桥接关系，不替代具体领域清单核定、个案补偿数额认定或机关裁量。
-/

namespace CnLaw.Semantics.Economic.HainanFtp.ForeignInvestment

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.Interpretation
open CnLaw.Semantics.MarketDuties.Investment
open CnLaw.Semantics.ForeignInvestment.Regime
open CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-! ## 一、法源定位 -/

@[legal_auxiliary "《海南自由贸易港外商投资条例》（2025-07-30公布施行）条款定位辅助，仅返回法源位置"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_foreign_investment_2025" "海南自由贸易港外商投资条例",
   "2025-07-30", .ordinary article, paragraph⟩

/-! ## 二、第3、7、8、33条：准入开放边界与政策平等 -/

@[legal_auxiliary "第3条第2款特别准入负面清单内外归属输入分类"]
inductive AdmissionScope where
  | outsideSpecialList
  | insideSpecialList
  deriving DecidableEq, Repr
@[legal_auxiliary "第3条第2款准入待遇轨道输出分类"]
inductive AdmissionOutcome where
  | nationalTreatmentApply
  | specialListMeasure
  deriving DecidableEq, Repr
@[legal_model] def admissionOutcome (s : AdmissionScope) : AdmissionOutcome :=
  match s with
  | .outsideSpecialList => .nationalTreatmentApply
  | .insideSpecialList => .specialListMeasure

@[legal_model] def admissionOutcomeModel : LegalModel (AdmissionScope → AdmissionOutcome) :=
  ⟨{ source := ⟨hainanProvision 3 "2",
       "海南自由贸易港全面落实外商投资准入前国民待遇加负面清单管理制度，实施特别适用于海南自由贸易港的外商投资准入负面清单。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 33 "1",
          "县级以上人民政府市场监督管理、发展改革、营商环境建设等有关部门在依法办理企业登记注册、项目核准或者备案、行业许可等事项时，应当履行外商投资准入负面清单审核职责，为外国投资者、外商投资企业提供相关咨询服务，并加强跨部门信息共享，简化办理流程。"⟩,
         .relatedProvision, "第33条第1款在登记、核准、备案、许可环节细化负面清单审核职责。"⟩]
     conclusion := "特别负面清单之外适用准入前国民待遇，清单之内适用特别管理措施。"
     scopeNote := "仅判定待遇轨道归属，不判断具体领域是否列入现行特别清单。"
     externalFacts := ["投资项目所属领域及是否列入现行外商投资准入特别管理措施（负面清单）。"] },
   admissionOutcome⟩
@[legal_model] def admissionScopesBinding : LegalModel (List AdmissionScope) :=
  ⟨{ source := admissionOutcomeModel.reading.source
     methods := [.literal]
     conclusion := "第3条第2款将准入管理区分为清单外国民待遇与清单内特别管理措施两类轨道。"
     scopeNote := "清单具体范围由现行特别准入负面清单另定。" },
   [.outsideSpecialList, .insideSpecialList]⟩
@[legal_model] def admissionScopesMapping : LegalModel.EnumerationMapping admissionScopesBinding :=
  { entries :=
      [("准入前国民待遇", [.outsideSpecialList]),
       ("外商投资准入负面清单", [.insideSpecialList])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

theorem admission_tracks_dichotomy (s : AdmissionScope) :
    admissionOutcomeModel.expected s = .nationalTreatmentApply ↔ s = .outsideSpecialList := by
  cases s <;> decide
@[legal_auxiliary "第7条第2款政策措施公平竞争审查与反歧视结果输出分类"]
inductive PolicyReviewOutcome where
  | outsideListedPolicyFields
  | lawfulEqualPolicy
  | fairCompetitionReviewMissing
  | discriminatoryPolicyProhibited
  deriving DecidableEq, Repr
@[legal_model] def policyReviewOutcome (coveredFields fairCompetitionReviewDone discriminatory : Bool) :
    PolicyReviewOutcome :=
  if !coveredFields then .outsideListedPolicyFields
  else if discriminatory then .discriminatoryPolicyProhibited
  else if !fairCompetitionReviewDone then .fairCompetitionReviewMissing
  else .lawfulEqualPolicy

@[legal_model] def policyReviewOutcomeModel :
    LegalModel (Bool → Bool → Bool → PolicyReviewOutcome) :=
  ⟨{ source := ⟨hainanProvision 7 "2",
       "县级以上人民政府及其有关部门在制定产业发展、招商引资、招标投标、政府采购、经营行为规范、资质标准、要素保障等与生产经营活动密切相关的政策措施时，应当进行公平竞争审查，不得针对外商投资企业制定、实施或者变相实施歧视性政策措施。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 7 "1",
          "外商投资企业依法平等适用国家和海南自由贸易港支持企业发展的各项政策。"⟩,
         .relatedProvision, "第1款确立外商投资企业平等适用各项支持政策的原则底线。"⟩]
     conclusion := "列入七类与生产经营密切相关的政策措施须公平竞争审查，且不得对外商投资企业直接或变相歧视；歧视性措施即使审查完备仍属禁止。"
     scopeNote := "仅判断政策措施本身的合法性分类，不审查个案措施制定权限或补偿救济。"
     externalFacts := ["政策措施是否属于所列七类事项；是否完成公平竞争审查；是否存在针对性或变相歧视性内容。"] },
   policyReviewOutcome⟩

theorem discriminatory_policy_always_prohibited (reviewDone : Bool) :
    policyReviewOutcome true reviewDone true = .discriminatoryPolicyProhibited := rfl

theorem fair_review_required_absent_discrimination :
    policyReviewOutcome true false false = .fairCompetitionReviewMissing ∧
    policyReviewOutcome true true false = .lawfulEqualPolicy := ⟨rfl, rfl⟩
@[legal_model] def procurementEqualAccess (differentialTreatment unreasonableSupplierCondition
    distinguishDomestic : Bool) : Bool :=
  !(differentialTreatment || unreasonableSupplierCondition || distinguishDomestic)

@[legal_model] def procurementEqualAccessModel :
    LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 8 "2",
       "政府采购的采购人、采购代理机构不得在政府采购信息发布、供应商条件确定和资格审查、评标标准等方面，对外商投资企业实行差别待遇或者歧视待遇，不得以所有制形式、组织形式、股权结构、投资者国别、产品或者服务品牌以及其他不合理的条件限定供应商，不得对外商投资企业在中国境内生产的产品、提供的服务和内资企业区别对待。"⟩
     methods := [.literal]
     supporting :=
       [⟨⟨hainanProvision 8 "1",
          "海南自由贸易港依法保障外商投资企业平等参与政府采购，及时、完整、准确公开政府采购信息，为外商投资企业获取采购公告、招标文件等信息提供便利服务。"⟩,
         .relatedProvision, "第1款确立外商投资企业平等参与政府采购及采购信息公开要求。"⟩]
     conclusion := "三项禁止（差别或歧视待遇、不合理条件限定供应商、对境内生产产品或服务区别对待）任一成立，即破坏采购平等参与。"
     scopeNote := "不判断采购程序争议救济及采购标的国际标准适用的具体选择。" },
   procurementEqualAccess⟩
theorem procurement_prohibitions_break_equal_access (d u x : Bool) :
    procurementEqualAccess d u x = true ↔ d = false ∧ u = false ∧ x = false := by
  cases d <;> cases u <;> cases x <;> decide
@[legal_model] def art33NegativeListReview (triggered reviewDone : Bool) : Option Bool :=
  if triggered then some reviewDone else none

@[legal_model] def art33NegativeListReviewModel : LegalModel (Bool → Bool → Option Bool) :=
  ⟨{ source := ⟨hainanProvision 33 "1",
       "县级以上人民政府市场监督管理、发展改革、营商环境建设等有关部门在依法办理企业登记注册、项目核准或者备案、行业许可等事项时，应当履行外商投资准入负面清单审核职责，为外国投资者、外商投资企业提供相关咨询服务，并加强跨部门信息共享，简化办理流程。"⟩
     methods := [.literal]
     conclusion := "办理企业登记、项目核准或备案、行业许可等事项时，触发准入负面清单审核职责；未触发该事项时不适用本款判断。"
     scopeNote := "仅判断审核职责触发关系，不判断具体许可或登记结果。" },
   art33NegativeListReview⟩

theorem art33_review_obligation_triggered (done : Bool) :
    art33NegativeListReview true done = some done ∧ art33NegativeListReview false done = none :=
  ⟨rfl, rfl⟩
@[legal_model] def art33InfoRequestLawful (sharedObtainable unrelatedInfo usedAsPrecondition : Bool) :
    Bool :=
  !sharedObtainable && !unrelatedInfo && !usedAsPrecondition

@[legal_model] def art33InfoRequestLawfulModel : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 33 "2",
       "县级以上人民政府商务、市场监督管理部门应当做好业务系统对接和工作衔接，为外国投资者、外商投资企业报送投资信息提供指导。通过部门共享能够获得的投资信息，不得再行要求外国投资者、外商投资企业报送；不得要求外国投资者、外商投资企业报送与外商投资无关的信息；不得将报送投资信息作为外国投资者、外商投资企业办理企业登记或者其他手续的前置条件。"⟩
     methods := [.literal]
     conclusion := "部门共享可得的投资信息不得重复要求报送，不得要求与外商投资无关的信息，不得将报送投资信息作为登记或其他手续前置条件。"
     scopeNote := "不直接推出违反第2款的法律责任，责任条款须另行核定。" },
   art33InfoRequestLawful⟩

theorem art33_reporting_prohibitions (s u p : Bool) :
    art33InfoRequestLawful s u p = true ↔ s = false ∧ u = false ∧ p = false := by
  cases s <;> cases u <;> cases p <;> decide

/-! ## 三、第24条第1款：跨境资金自由汇入汇出保障 -/

@[legal_auxiliary "第24条第1款所列七类合法资金及收益输入分类"]
inductive LawfulFundCategory where
  | capitalContribution
  | profit
  | capitalGains
  | assetDisposalProceeds
  | ipLicenseFee
  | compensationOrDamages
  | liquidationProceeds
  deriving DecidableEq, Repr
@[legal_auxiliary "第24条第1款法定汇兑币种输入分类"]
inductive RemittanceCurrency where
  | renminbi
  | foreignExchange
  deriving DecidableEq, Repr
@[legal_auxiliary "第24条第1款对币种、数额及频次限制的性质输入分类"]
inductive RestrictionNature where
  | noRestriction
  | lawfulRestriction
  | unlawfulRestriction
  deriving DecidableEq, Repr
@[legal_auxiliary "第24条第1款汇兑保障结论输出分类"]
inductive RemittanceOutcome where
  | freeRemittance
  | lawfulRestrictionAllowed
  | unlawfulRestrictionProhibited
  deriving DecidableEq, Repr
@[legal_model] def remittanceOutcome (_category : LawfulFundCategory)
    (_currency : RemittanceCurrency) (restriction : RestrictionNature) : RemittanceOutcome :=
  match restriction with
  | .noRestriction => .freeRemittance
  | .lawfulRestriction => .lawfulRestrictionAllowed
  | .unlawfulRestriction => .unlawfulRestrictionProhibited

@[legal_model] def remittanceOutcomeModel :
    LegalModel (LawfulFundCategory → RemittanceCurrency → RestrictionNature → RemittanceOutcome) :=
  ⟨{ source := ⟨hainanProvision 24 "1",
       "外国投资者在海南自由贸易港内的出资、利润、资本收益、资产处置所得、取得的知识产权许可使用费、依法获得的补偿或者赔偿、清算所得等，可以依法以人民币或者外汇自由汇入、汇出，任何单位和个人不得违法对币种、数额以及汇入、汇出的频次等进行限制。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 24 "3",
          "外商投资企业的外籍职工的工资收入和其他合法收入，可以依法自由汇出，探索实施外籍职工薪酬购汇便利化措施。"⟩,
         .relatedProvision, "第3款对外籍职工工资收入及其他合法收入规定自由汇出平行保障。"⟩]
     conclusion := "七类法定资金及收益均可以人民币或外汇自由汇入汇出；对币种、数额、频次等的限制须区分合法限制与违法限制，违法限制一律禁止。"
     scopeNote := "“等”表明列举具有示例性；其他合法资金汇兑与限制是否违法须结合外汇管理、反洗钱等规范外部核定。"
     assumptions := ["合法限制（有法律依据的外汇管理、反洗钱等措施）不属于第24条第1款所禁止的违法限制。"]
     externalFacts := ["资金是否属于列举类别或其他合法资金；限制是否具有法律依据而属合法限制。"] },
   remittanceOutcome⟩
@[legal_model] def lawfulFundCategoriesBinding : LegalModel (List LawfulFundCategory) :=
  ⟨{ source := ⟨hainanProvision 24 "1",
       "外国投资者在海南自由贸易港内的出资、利润、资本收益、资产处置所得、取得的知识产权许可使用费、依法获得的补偿或者赔偿、清算所得等，可以依法以人民币或者外汇自由汇入、汇出，任何单位和个人不得违法对币种、数额以及汇入、汇出的频次等进行限制。"⟩
     methods := [.literal]
     conclusion := "第24条第1款明列七类可自由汇入汇出的合法资金及收益。"
     scopeNote := "“等”字保留其他同类合法资金适用空间，本枚举仅映射明列七类。" },
   [.capitalContribution, .profit, .capitalGains, .assetDisposalProceeds,
    .ipLicenseFee, .compensationOrDamages, .liquidationProceeds]⟩
@[legal_model] def lawfulFundCategoriesMapping :
    LegalModel.EnumerationMapping lawfulFundCategoriesBinding :=
  { entries :=
      [("出资、利润", [.capitalContribution, .profit]),
       ("资本收益", [.capitalGains]),
       ("资产处置所得", [.assetDisposalProceeds]),
       ("知识产权许可使用费", [.ipLicenseFee]),
       ("获得的补偿或者赔偿", [.compensationOrDamages]),
       ("清算所得", [.liquidationProceeds])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

theorem art24_all_categories_both_currencies_free (category : LawfulFundCategory)
    (currency : RemittanceCurrency) :
    remittanceOutcome category currency .noRestriction = .freeRemittance := rfl

theorem art24_unlawful_restriction_always_prohibited (category : LawfulFundCategory)
    (currency : RemittanceCurrency) :
    remittanceOutcome category currency .unlawfulRestriction = .unlawfulRestrictionProhibited ∧
      remittanceOutcome category currency .lawfulRestriction = .lawfulRestrictionAllowed := ⟨rfl, rfl⟩

/-! ## 四、第26条：政府守信践诺与公共利益变更补偿边界 -/

@[legal_auxiliary "第26条规定不得作为违约毁约理由的四类事由及公共利益需要分类"]
inductive AlterationGround where
  | administrativeDivisionAdjustment
  | governmentTransition
  | agencyFunctionAdjustment
  | responsiblePersonReplacement
  | publicInterestNeed
  | otherGround
  deriving DecidableEq, Repr

/-- 第26条变更审查三元组：`（变更事由成立, 法定权限与程序齐备, 补偿要件齐备）`。 -/
@[legal_model] def art26ChangeCheck (ground : AlterationGround)
    (need authority procedure timely fair reasonable : FactStatus) :
    FactStatus × FactStatus × FactStatus :=
  match ground with
  | .administrativeDivisionAdjustment | .governmentTransition
  | .agencyFunctionAdjustment | .responsiblePersonReplacement =>
      (.negated, .negated, .negated)
  | .publicInterestNeed =>
      (need, authority.and procedure,
       if need = .established then timely.and (fair.and reasonable) else .undetermined)
  | .otherGround => (.undetermined, .undetermined, .undetermined)

@[legal_model] def art26ChangeCheckModel :
    LegalModel (AlterationGround → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := ⟨hainanProvision 26 "2",
       "因国家利益、社会公共利益需要改变政策承诺、合同约定的，应当依照法定权限和程序进行，并依法对外国投资者、外商投资企业因此受到的损失及时予以公平、合理的补偿。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 26 "1",
          "县级以上人民政府及其有关部门应当履行向外国投资者、外商投资企业依法作出的政策承诺以及依法订立的各类合同，不得以行政区划调整、政府换届、机构或者职能调整以及相关责任人更替等为由违约毁约。"⟩,
         .relatedProvision, "第1款确立履约原则并明列四类不得免责的变更事由。"⟩]
     conclusion := "行政区划调整、政府换届、机构或职能调整、相关责任人更替四类事由不得作为违约毁约或变更抗辩；仅国家利益、社会公共利益需要可依法定权限和程序改变，并须及时、公平、合理补偿；其他事由未决。"
     scopeNote := "不判断原政策承诺或合同是否合法成立，不替代违法变更情形下的其他救济，补偿数额留待个案核定。"
     assumptions := ["四类禁止事由与公共利益需要按实际变更主因分类；竞合时须另行核定真实依据。"]
     externalFacts := ["变更原因分类；是否存在国家利益或社会公共利益需要；法定权限与程序；及时、公平、合理补偿履行情况。"] },
   art26ChangeCheck⟩

theorem art26_listed_grounds_never_excuse_breach (g : AlterationGround)
    (hg : g = .administrativeDivisionAdjustment ∨ g = .governmentTransition ∨
      g = .agencyFunctionAdjustment ∨ g = .responsiblePersonReplacement)
    (n a p t f r : FactStatus) :
    art26ChangeCheck g n a p t f r = (.negated, .negated, .negated) := by
  rcases hg with rfl | rfl | rfl | rfl <;> rfl

theorem art26_public_interest_lawful_iff (n a p t f r : FactStatus) :
    art26ChangeCheck .publicInterestNeed n a p t f r =
      (n, a.and p, if n = .established then t.and (f.and r) else .undetermined) := rfl

/-! ## 五、点对点上位法桥接定理 -/

/-- 桥接一（第3条第2款、第33条 ↔ 《外商投资法》第4条第2款、第36条第1款）：特别负面清单外准入前国民待遇以本条表述的秩序建立，与上位法清单外国民待遇核对轨道一致；清单内特别管理措施在上位法轨道留待具体分类，禁止领域则触发恢复原状与违法所得没收。 -/
theorem art3_art33_admission_upper_bridge :
    admissionOutcomeModel.expected .outsideSpecialList = .nationalTreatmentApply ∧
    admissionOutcomeModel.expected .insideSpecialList = .specialListMeasure ∧
    nationalTreatment.expected (some .outsideList) .established = .established ∧
    nationalTreatment.expected (some .outsideList) .negated = .negated ∧
    nationalTreatment.expected (some .prohibited) .established = .undetermined ∧
    restoration.expected .established .established = (.established, .established) ∧
    restoration.expected .established .negated = (.established, .negated) := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 桥接二（第26条 ↔ 《外商投资法》第25条第1、2款）：四类禁止事由不成立变更理由；第2款公共利益变更的权限、程序与补偿结构与条例第26条第2款同构，补偿按及时、公平、合理三项评价。 -/
theorem art26_upper_regime_bridge (n a p t f r : FactStatus) :
    art26ChangeCheck .publicInterestNeed n a p t f r =
        change.expected .established .established n a p (t.and (f.and r)) ∧
      performance.expected .established .established = .established ∧
      art26ChangeCheck .administrativeDivisionAdjustment n a p t f r =
        (.negated, .negated, .negated) := ⟨rfl, rfl, rfl⟩

/-- 桥接三（第26条第2款补偿 ↔ 《外商投资法》第20条第2款征收征用补偿结构）：条例要求及时、公平、合理补偿，与上位法征收征用补偿的法定程序及三项补偿评价要件同构对齐。 -/
theorem art26_taking_compensation_bridge (t : Taking) :
    (takingCheck.expected t).2 = .established ↔
      t.covered = .established ∧ t.procedure = .established ∧ t.timely = .established ∧
        t.fair = .established ∧ t.reasonable = .established ∧
        art26ChangeCheck .publicInterestNeed .established .established .established
          t.timely t.fair t.reasonable = (.established, .established,
            t.timely.and (t.fair.and t.reasonable)) := by
  by_cases hc : t.covered = .established <;>
    simp [takingCheck, art26ChangeCheck, hc, FactStatus.and_eq_established_iff]

/-- 桥接四（第33条第2款报送禁令 ↔ 《外商投资法》第34条第2款信息报告禁令）：部门共享可获得时再行要求报送即违反重复报送禁令，且必要性不能消除该禁令。 -/
theorem art33_reporting_upper_bridge (necessary : FactStatus) :
    reporting.expected necessary .established .established = (.established, necessary.and .negated) ∧
    art33InfoRequestLawful true false false = false := ⟨rfl, rfl⟩

/-- 桥接五（条例海南自由贸易港法规属性 ↔ 《立法法》第84条第3款）：以法律规定为依据且限于海南自由贸易港范围内实施，满足特殊授权法规有效性要件；欠缺法律规定依据时即使存在其他授权决定亦无效。 -/
theorem hainan_ftp_foreign_investment_art84_bridge :
    art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    admissionOutcomeModel.expected .outsideSpecialList = .nationalTreatmentApply := by
  exact ⟨rfl, rfl, rfl⟩

end CnLaw.Semantics.Economic.HainanFtp.ForeignInvestment
