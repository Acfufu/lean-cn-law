import CnLaw.Semantics.Administrative.DiplomaticPersonnel.RankAuthority
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国驻外外交人员法》晋升、驻外工资依据和家属待遇
2009-10-31 通过并公布，2010-01-01 施行。https://www.mfa.gov.cn/wjb_673085/zfxxgk_674865/zcfg/fl/201802/t20180214_9276668.shtml
第18、19条沿用已有的外交及领事职务类型。第35、42条比较待遇依据。
第41至45条区分随任、回国和探亲。按同一人、同一事项核定事实，
证据不足或相互抵触的单项填未定。主体不明或不符时不作个案结论。
-/

namespace CnLaw.Semantics.DiplomaticService.PromotionBenefits
open CnLaw CnLaw.Organization CnLaw.Semantics.DiplomaticPersonnel

@[legal_auxiliary "三值析取确证的命题形式"]
private theorem confirmedOr (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 只对已核实的主体给出结果，其他输入不据此推断法律效果。 -/
@[legal_auxiliary "将三值结果限制到已核实的输入域"]
private def withinScope (subject result : FactStatus) : FactStatus :=
  if subject = .established then result else .undetermined


@[legal_model] def juniorPosts : LegalModel (List (DiplomaticPost ⊕ ConsularPost)) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 18 "1"
       "三等秘书、副领事"
     methods := [.literal]
     conclusion := "两类目标职务及其相应衔级适用逐级晋升程序。"
     scopeNote := "限本分句的明列范围。" },
   [.inl .third, .inr .viceConsul]⟩

@[legal_model] def juniorPostsTerms : LegalModel.EnumerationMapping juniorPosts :=
  { entries := [("三等秘书", [.inl .third]),
                ("副领事", [.inr .viceConsul])] }

@[legal_model] def meritPosts : LegalModel (List (DiplomaticPost ⊕ ConsularPost)) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 18 "2"
       "二等秘书、一等秘书、参赞、公使衔参赞、公使或者领事、副总领事"
     methods := [.literal]
     conclusion := "两类职务分列，均须逐级择优。"
     scopeNote := "限本分句的明列范围。" },
   [.inl .second, .inl .first, .inl .counsellor, .inl .ministerCounsellor, .inl .minister, .inr .consul, .inr .deputyConsulGeneral]⟩

@[legal_model] def meritPostsTerms : LegalModel.EnumerationMapping meritPosts :=
  { entries := [("二等秘书", [.inl .second]),
                ("一等秘书", [.inl .first]),
                ("参赞", [.inl .counsellor]),
                ("公使衔参赞", [.inl .ministerCounsellor]),
                ("公使", [.inl .minister]),
                ("领事", [.inr .consul]),
                ("副总领事", [.inr .deputyConsulGeneral])] }

/-- 按目标职务核其本身和相应衔级的一次晋升。权限分别依第16、17条核实。
未满足条件不当然表示已经考核认定不具备条件。 -/
@[legal_model] structure Promotion where
  personnel : FactStatus
  target : DiplomaticPost ⊕ ConsularPost
  qualified : FactStatus
  termMet : FactStatus
  stepwise : FactStatus
  postAuthority : FactStatus
  rankAuthority : FactStatus
  missionRecommendation : FactStatus
  selectedOnMerit : FactStatus
  underSanction : FactStatus

@[legal_model] def advance : LegalModel (Promotion → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 19 "1"
       "驻外外交人员在受处分期间，其职务和衔级不予晋升。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_054", "2010-01-01"⟩ 18 "1"
       "驻外外交人员晋升三等秘书、副领事以及相应的衔级，按照规定的晋升条件、期限，分别依照本法第十六条、第十七条规定的权限逐级晋升；经考核不具备晋升条件的，根据驻外外交机构的意见，经派出部门批准，延期晋升。", .relatedProvision, "逐级程序。"⟩,
       ⟨.inEdition ⟨"cn_04_054", "2010-01-01"⟩ 18 "2"
       "驻外外交人员晋升二等秘书、一等秘书、参赞、公使衔参赞、公使或者领事、副总领事以及相应的衔级，根据晋升条件、期限和驻外外交机构提出的晋升意见，分别依照本法第十六条、第十七条规定的权限，逐级择优晋升。", .relatedProvision, "逐级择优程序。"⟩,
       ⟨.inEdition ⟨"cn_04_054", "2010-01-01"⟩ 18 "3"
       "驻外外交人员晋升职务和衔级的条件、期限另行规定。", .relatedProvision, "条件和期限另核。"⟩]
     conclusion := "处分期间不予晋升。两条路径都查条件、期限、逐级和两项权限，第二款另查晋升意见和择优。"
     scopeNote := "仅查职务及相应衔级一并晋升的列明路径，未列目标仅能按处分阻却，其他情况未决，不推定已经晋升。"
     externalFacts := ["另定的条件、期限是否满足，职务决定及衔级批准授予权限、考核、意见、择优及处分状态。"] },
   fun f =>
     let common := FactStatus.all [f.underSanction.not, f.qualified, f.termMet,
       f.stepwise, f.postAuthority, f.rankAuthority]
     withinScope f.personnel (
       if f.target ∈ juniorPosts.expected then common
       else if f.target ∈ meritPosts.expected then
         common.and (f.missionRecommendation.and f.selectedOnMerit)
       else f.underSanction.not.and .undetermined)⟩

@[legal_model] def deferral : LegalModel (FactStatus → (DiplomaticPost ⊕ ConsularPost) → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 18 "1"
       "驻外外交人员晋升三等秘书、副领事以及相应的衔级，按照规定的晋升条件、期限，分别依照本法第十六条、第十七条规定的权限逐级晋升；经考核不具备晋升条件的，根据驻外外交机构的意见，经派出部门批准，延期晋升。"
     methods := [.literal, .systematic]
     supporting := [⟨juniorPosts.reading.source, .relatedProvision, "第一款的目标职务。"⟩]
     conclusion := "经考核不具备条件、依据驻外外交机构意见并经派出部门批准才符合延期程序。"
     scopeNote := "只核第一款延期。条件与考核不合格就同一条件直接冲突时未决。延期不发生晋升效果。"
     externalFacts := ["考核已认定不具备条件、延期所据意见及派出部门批准。"] },
   fun personnel target qualified failed opinion approved =>
     withinScope personnel (
       if target ∈ juniorPosts.expected then
         if qualified = .established ∧ failed = .established then .undetermined
         else failed.and (opinion.and approved)
       else .undetermined)⟩

theorem dipPromo_routes (p : DiplomaticPost ⊕ ConsularPost) :
    ¬ (p ∈ juniorPosts.expected ∧ p ∈ meritPosts.expected) := by
  cases p with
  | inl x => cases x <;> decide
  | inr x => cases x <;> decide

theorem dipPromo_screen (f : Promotion) :
    advance.expected f = .established ↔
      f.personnel = .established ∧ f.underSanction = .negated ∧
      f.qualified = .established ∧ f.termMet = .established ∧
      f.stepwise = .established ∧ f.postAuthority = .established ∧
      f.rankAuthority = .established ∧ (f.target ∈ juniorPosts.expected ∨
        (f.target ∈ meritPosts.expected ∧ f.missionRecommendation = .established ∧
          f.selectedOnMerit = .established)) := by
  have hn : f.underSanction.not = .established ↔ f.underSanction = .negated := by
    cases f.underSanction <;> decide
  simp only [advance, withinScope, FactStatus.all]
  have hu := (FactStatus.and_undetermined_not_established f.underSanction.not).1
  (repeat' split) <;> (try simp only [FactStatus.and_eq_established_iff, hn]) <;> grind

theorem dipPromo_bar (f : Promotion) (h : f.personnel = .established)
    (d : f.underSanction = .established) : advance.expected f = .negated := by
  simp only [advance, withinScope, h, d, FactStatus.all]
  (repeat' split) <;> first | rfl | grind

theorem dipPromo_delay (f : Promotion) (e o a : FactStatus) :
    deferral.expected f.personnel f.target f.qualified e o a = .established ↔
      f.personnel = .established ∧ f.target ∈ juniorPosts.expected ∧
      f.qualified ≠ .established ∧ e = .established ∧ o = .established ∧ a = .established := by
  simp only [deferral, withinScope]
  (repeat' split) <;> (try simp only [FactStatus.and_eq_established_iff]) <;> grind

theorem dipPromo_conflict (f : Promotion) (o a : FactStatus)
    (q : f.qualified = .established) :
    deferral.expected f.personnel f.target f.qualified .established o a = .undetermined := by
  simp [deferral, withinScope, q]

example : juniorPosts.expected = [.inl .third, .inr .viceConsul] ∧
    meritPosts.expected = [.inl .second, .inl .first, .inl .counsellor,
      .inl .ministerCounsellor, .inl .minister, .inr .consul, .inr .deputyConsulGeneral] :=
  ⟨rfl, rfl⟩

example : advance.expected ⟨.established, .inr .consul, .established, .established,
    .established, .established, .established, .negated, .established, .negated⟩ = .negated := by rfl

/-- 驻外工资与随任配偶休假的法定考量因素。 -/
@[legal_model, legal_non_action] inductive Factor where
  | post | rank | grade | years | livingConditions
  deriving DecidableEq

@[legal_model] def payFactors : LegalModel (List Factor) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 35 "1"
       "职务、衔级与级别"
     methods := [.literal]
     conclusion := "三项结合，级别独立于衔级。"
     scopeNote := "限本分句的明列范围。" },
   [.post, .rank, .grade]⟩

@[legal_model] def payFactorsTerms : LegalModel.EnumerationMapping payFactors :=
  { entries := [("职务", [.post]),
                ("衔级", [.rank]),
                ("级别", [.grade])] }

@[legal_model] def accompany : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 41 "1"
       "驻外外交人员的配偶随任，应当经派出部门批准。"
     methods := [.literal]
     conclusion := "随任须有派出部门针对随任的批准。"
     scopeNote := "只查驻外外交人员配偶的批准要件，实际随任另核。" },
   fun spouse approval => withinScope spouse approval⟩

@[legal_model] def endTogether : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 41 "2"
       "驻外外交人员任期结束或者提前调回的，随任配偶应当同时结束随任。"
     methods := [.literal]
     conclusion := "实际随任且任期结束或提前调回即须同时结束随任。"
     scopeNote := "核触发时点，不以批准证明代替随任事实，也不推断已同时结束。" },
   fun spouse accompanying termEnd earlyRecall =>
     withinScope spouse (accompanying.and (termEnd.or earlyRecall))⟩

theorem dipSpouse_approval (s a : FactStatus) :
    accompany.expected s a = .established ↔ s = .established ∧ a = .established := by
  cases s <;> cases a <;> decide

theorem dipSpouse_end (s c t r : FactStatus) :
    endTogether.expected s c t r = .established ↔ s = .established ∧
      c = .established ∧ (t = .established ∨ r = .established) := by
  by_cases h : s = .established <;>
    simp [endTogether, withinScope, h, FactStatus.and_eq_established_iff, confirmedOr]

theorem dipSpouse_recall (t : FactStatus) :
    endTogether.expected .established .established t .established = .established ∧
    endTogether.expected .established .undetermined t .established = .undetermined := by
  cases t <;> decide

@[legal_model] def leaveFactors : LegalModel (List Factor) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 42 "1"
       "职务和衔级、任职年限和驻在国生活条件"
     methods := [.literal]
     conclusion := "核驻外外交人员的职务、衔级、任职年限及驻在国生活条件。"
     scopeNote := "限本分句的明列范围。" },
   [.post, .rank, .years, .livingConditions]⟩

@[legal_model] def leaveFactorsTerms : LegalModel.EnumerationMapping leaveFactors :=
  { entries := [("职务", [.post]),
                ("衔级", [.rank]),
                ("任职年限", [.years]),
                ("驻在国生活条件", [.livingConditions])] }

@[legal_model] def factorReview : LegalModel (FactStatus → FactStatus → FactStatus → (Factor → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 42 "1"
       "驻外外交人员配偶随任期间，根据驻外外交人员的职务和衔级、任职年限和驻在国生活条件，享受规定的休假待遇。"
     methods := [.literal, .systematic]
     supporting := [⟨payFactors.reading.source, .relatedProvision, "驻外工资的三项依据。"⟩,
       ⟨leaveFactors.reading.source, .relatedProvision, "配偶休假的四项依据。"⟩]
     conclusion := "分别核对驻外工资和随任期间配偶休假的法定依据是否均已查明。"
     scopeNote := "只查资料完整性，未查齐不否定待遇。第二项同时要求配偶身份和实际随任。"
     externalFacts := ["本人身份、配偶关系、是否在随任期间及各项资料是否已经核实。"] },
   fun personnel spouse accompanying known =>
     (withinScope personnel (FactStatus.all (payFactors.expected.map known)),
      withinScope (personnel.and spouse)
        (accompanying.and (FactStatus.all (leaveFactors.expected.map known))))⟩

theorem dipLeave_basis (k : Factor → FactStatus) (c : FactStatus) :
    (factorReview.expected .established .established c k).2 = .established ↔
      c = .established ∧ k .post = .established ∧ k .rank = .established ∧
      k .years = .established ∧ k .livingConditions = .established := by
  simp [factorReview, withinScope, leaveFactors, FactStatus.all,
    FactStatus.and_eq_established_iff]

theorem dipPay_basis (s c : FactStatus) (k : Factor → FactStatus) :
    (factorReview.expected .established s c k).1 = .established ↔
      k .post = .established ∧ k .rank = .established ∧ k .grade = .established := by
  simp [factorReview, withinScope, payFactors, FactStatus.all, FactStatus.and_eq_established_iff]

theorem dipLeave_grade (g : FactStatus) :
    factorReview.expected .established .established .established
      (fun x => if x = .grade then g else .established) = (g, .established) := by
  cases g <;> rfl

/-- 前两类另查在编，其余按企业性质或现役身份查明。 -/
@[legal_model, legal_non_action] inductive Employment where
  | organ | institution | soleEnterprise | soleCompany | controlledCompany | activeService
  deriving DecidableEq

@[legal_model] def employments : LegalModel (List Employment) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 43 "1"
       "国家机关、事业单位在编人员，国有独资企业、国有独资公司、国有资本控股公司人员或者现役军人"
     methods := [.literal]
     conclusion := "前两类共用在编限定。企业人员及现役军人另列。"
     scopeNote := "限本分句的明列范围。" },
   [.organ, .institution, .soleEnterprise, .soleCompany, .controlledCompany, .activeService]⟩

@[legal_model] def employmentsTerms : LegalModel.EnumerationMapping employments :=
  { entries := [("国家机关", [.organ]),
                ("事业单位", [.institution]),
                ("国有独资企业", [.soleEnterprise]),
                ("国有独资公司", [.soleCompany]),
                ("国有资本控股公司", [.controlledCompany]),
                ("现役军人", [.activeService])] }

@[legal_model] def employmentTest : LegalModel ((Employment → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 43 "1"
       "驻外外交人员配偶为国家机关、事业单位在编人员，国有独资企业、国有独资公司、国有资本控股公司人员或者现役军人的，随任期间和结束随任回国后在原单位的工作安排，按照国家规定办理；原单位不得因其随任将其开除、辞退或者收取补偿金、管理费等费用。"
     methods := [.literal, .systematic]
     supporting := [⟨employments.reading.source, .relatedProvision, "人员类别。"⟩]
     conclusion := "各类身份择一，只有国家机关和事业单位人员另查在编。"
     scopeNote := "仅核身份条件，不处理用人关系争议。" },
   fun member staffed =>
     ((member .organ |>.or (member .institution)).and staffed).or
       ((member .soleEnterprise).or ((member .soleCompany).or
         ((member .controlledCompany).or (member .activeService))))⟩

/-- 逐次核原单位同一行为及其原因。收费保留补偿金、管理费以外的费用。 -/
@[legal_model] structure UnitConduct where
  becauseOfPosting : FactStatus
  expulsion : FactStatus
  dismissal : FactStatus
  compensation : FactStatus
  managementFee : FactStatus
  otherFee : FactStatus

@[legal_model] def originalUnit : LegalModel (FactStatus → (Employment → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus → UnitConduct → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 43 "1"
       "驻外外交人员配偶为国家机关、事业单位在编人员，国有独资企业、国有独资公司、国有资本控股公司人员或者现役军人的，随任期间和结束随任回国后在原单位的工作安排，按照国家规定办理；原单位不得因其随任将其开除、辞退或者收取补偿金、管理费等费用。"
     methods := [.literal, .systematic]
     supporting := [⟨employmentTest.reading.source, .relatedProvision, "限定配偶人员范围。"⟩]
     conclusion := "随任期间或结束随任并回国后，原单位工作安排按国家规定办理。另查原单位是否因随任实施禁行行为。"
     scopeNote := "第一项只判断工作安排适用阶段，第二项不增设回国条件。主体或人员范围未确认时均未决。"
     externalFacts := ["同一次随任期间、已结束、已回国，以及原单位因随任开除、辞退或收费的综合事实。"] },
   fun spouse member staffed during ended returned u =>
     let act := u.expulsion.or (u.dismissal.or (u.compensation.or (u.managementFee.or u.otherFee)))
     let scope := spouse.and (employmentTest.expected member staffed)
     if during = .established ∧ ended = .established then (.undetermined, .undetermined)
     else (withinScope scope (during.or (ended.and returned)),
           withinScope scope (u.becauseOfPosting.and act))⟩

theorem dipSpouse_staff (m : Employment → FactStatus) (b : FactStatus) :
    employmentTest.expected m b = .established ↔
      ((m .organ = .established ∨ m .institution = .established) ∧ b = .established) ∨
      m .soleEnterprise = .established ∨ m .soleCompany = .established ∨
      m .controlledCompany = .established ∨ m .activeService = .established := by
  simp only [employmentTest, confirmedOr, FactStatus.and_eq_established_iff]

/-- 阶段无冲突时，工作安排只依赖两条路径的三值事实，原单位行为不影响判断。 -/
theorem dipSpouse_workResult (m : Employment → FactStatus) (b d e r : FactStatus)
    (u : UnitConduct) (h : employmentTest.expected m b = .established)
    (consistent : ¬ (d = .established ∧ e = .established)) :
    (originalUnit.expected .established m b d e r u).1 = d.or (e.and r) := by
  simp [originalUnit, consistent, h, withinScope, FactStatus.and_eq_established_iff]

/-- 若只保留结束回国路径，合格配偶正在随任、未结束、未回国时，
第一项会从肯定变成否定，违反下述充要条件的反向蕴含。 -/
theorem dipSpouse_workStage (m : Employment → FactStatus) (b d e r : FactStatus)
    (u : UnitConduct) (h : employmentTest.expected m b = .established)
    (consistent : ¬ (d = .established ∧ e = .established)) :
    (originalUnit.expected .established m b d e r u).1 = .established ↔
      d = .established ∨ (e = .established ∧ r = .established) := by
  rw [dipSpouse_workResult m b d e r u h consistent, confirmedOr,
    FactStatus.and_eq_established_iff]

theorem dipSpouse_return (m : Employment → FactStatus) (b e r : FactStatus) (u : UnitConduct)
    (h : employmentTest.expected m b = .established) :
    (originalUnit.expected .established m b .negated e r u).1 = .established ↔
      e = .established ∧ r = .established := by
  simp [originalUnit, h, withinScope, confirmedOr,
    FactStatus.and_eq_established_iff]

theorem dipSpouse_protection (m : Employment → FactStatus) (b d e r : FactStatus)
    (u : UnitConduct) (h : employmentTest.expected m b = .established)
    (consistent : ¬ (d = .established ∧ e = .established)) :
    (originalUnit.expected .established m b d e r u).2 = .established ↔
      u.becauseOfPosting = .established ∧ (u.expulsion = .established ∨
        u.dismissal = .established ∨ u.compensation = .established ∨
        u.managementFee = .established ∨ u.otherFee = .established) := by
  simp [originalUnit, consistent, h, withinScope, confirmedOr,
    FactStatus.and_eq_established_iff]

theorem dipSpouse_inconsistent (s b r : FactStatus) (m : Employment → FactStatus)
    (u : UnitConduct) :
    originalUnit.expected s m b .established .established r u =
      (.undetermined, .undetermined) := by rfl

/-- 配偶获准探亲时按规定核实的待遇项目。 -/
@[legal_model, legal_non_action] inductive VisitBenefit where
  | leave | travel | subsidy
  deriving DecidableEq

@[legal_model] def visitBenefits : LegalModel (List VisitBenefit) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 44 "1"
       "探亲假、旅费和补贴"
     methods := [.literal]
     conclusion := "三个待遇项目逐项核实。"
     scopeNote := "限本分句的明列范围。" },
   [.leave, .travel, .subsidy]⟩

@[legal_model] def visitBenefitsTerms : LegalModel.EnumerationMapping visitBenefits :=
  { entries := [("探亲假", [.leave]),
                ("旅费", [.travel]),
                ("补贴", [.subsidy])] }

@[legal_model] def spouseVisit : LegalModel (FactStatus → FactStatus → FactStatus → (VisitBenefit → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 44 "1"
       "驻外外交人员配偶未随任的，经派出部门批准，可以赴驻外外交机构探亲，按照规定享受相应的探亲假、旅费和补贴。"
     methods := [.literal, .systematic]
     supporting := [⟨visitBenefits.reading.source, .relatedProvision, "相应待遇。"⟩]
     conclusion := "未随任且经派出部门批准方可赴驻外外交机构探亲。另查相应三项待遇是否均按规定落实。"
     scopeNote := "第一项只查许可，第二项为该路径下全部待遇落实的核查，不计算金额或假期。"
     externalFacts := ["配偶身份、随任事实、探亲批准及按规定核实的各项待遇落实情况。"] },
   fun spouse accompanying approved provided =>
     let permit := accompanying.not.and approved
     (withinScope spouse permit, withinScope spouse
       (permit.and (FactStatus.all (visitBenefits.expected.map provided))))⟩

theorem dipSpouse_visit (s c a : FactStatus) (p : VisitBenefit → FactStatus) :
    (spouseVisit.expected s c a p).1 = .established ↔
      s = .established ∧ c = .negated ∧ a = .established := by
  cases s <;> cases c <;> cases a <;> simp [spouseVisit, withinScope] <;> decide

theorem dipSpouse_benefits (p : VisitBenefit → FactStatus) :
    (spouseVisit.expected .established .negated .established p).2 = .established ↔
      p .leave = .established ∧ p .travel = .established ∧ p .subsidy = .established := by
  simp [spouseVisit, visitBenefits, withinScope, FactStatus.all, FactStatus.and_eq_established_iff]
  exact fun _ _ _ => rfl

theorem dipSpouse_visitProvision (s c a : FactStatus) (p : VisitBenefit → FactStatus) :
    (spouseVisit.expected s c a p).2 = .established ↔
      s = .established ∧ c = .negated ∧ a = .established ∧
      p .leave = .established ∧ p .travel = .established ∧ p .subsidy = .established := by
  cases s <;> cases c <;> simp [spouseVisit, withinScope, visitBenefits, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.not]

theorem dipSpouse_distinct (p : VisitBenefit → FactStatus) :
    accompany.expected .established .established = .established ∧
    (spouseVisit.expected .established .negated .undetermined p).1 = .undetermined ∧
    (spouseVisit.expected .established .established .established p).1 = .negated := by
  exact ⟨rfl, rfl, rfl⟩

@[legal_model] def childTravel : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_054", "2010-01-01"⟩ 45 "1"
       "驻外外交人员的未成年子女，经派出部门批准，可以赴驻外外交机构随居或者探亲。"
     methods := [.literal]
     conclusion := "随居与探亲分别查派出部门的批准是否涵盖该目的，两者均须系未成年子女。"
     scopeNote := "只判断赴驻外外交机构的两项条件，不推定须分别发文或已经成行。"
     externalFacts := ["驻外外交人员子女身份、未成年事实、随居批准及探亲批准。"] },
   fun child minor residence visit =>
     (withinScope child (minor.and residence), withinScope child (minor.and visit))⟩

theorem dipChild_approval (s m r v : FactStatus) :
    ((childTravel.expected s m r v).1 = .established ↔
      s = .established ∧ m = .established ∧ r = .established) ∧
    ((childTravel.expected s m r v).2 = .established ↔
      s = .established ∧ m = .established ∧ v = .established) := by
  by_cases h : s = .established <;>
    simp [childTravel, withinScope, h, FactStatus.and_eq_established_iff]

theorem dipChild_pending (r v : FactStatus) (s : FactStatus) (h : s ≠ .established)
    (m : FactStatus) :
    childTravel.expected s m r v = (.undetermined, .undetermined) ∧
    childTravel.expected .established .undetermined .established .established =
      (.undetermined, .undetermined) := by
  exact ⟨by simp [childTravel, withinScope, h], rfl⟩

example : childTravel.expected .established .established .negated .established =
    (.negated, .established) := rfl

-- 按条款顺序同时锁定主引和各自的辅引。
example :
    [juniorPosts.reading,
     deferral.reading,
     meritPosts.reading,
     advance.reading,
     payFactors.reading,
     accompany.reading,
     endTogether.reading,
     leaveFactors.reading,
     factorReview.reading,
     employments.reading,
     employmentTest.reading,
     originalUnit.reading,
     visitBenefits.reading,
     spouseVisit.reading,
     childTravel.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun x => (x.source.provision.article, x.source.provision.paragraph)))) =
    [((18, "1"), []),
     ((18, "1"), [(18, "1")]),
     ((18, "2"), []),
     ((19, "1"), [(18, "1"), (18, "2"), (18, "3")]),
     ((35, "1"), []),
     ((41, "1"), []),
     ((41, "2"), []),
     ((42, "1"), []),
     ((42, "1"), [(35, "1"), (42, "1")]),
     ((43, "1"), []),
     ((43, "1"), [(43, "1")]),
     ((43, "1"), [(43, "1")]),
     ((44, "1"), []),
     ((44, "1"), [(44, "1")]),
     ((45, "1"), [])] := rfl

end CnLaw.Semantics.DiplomaticService.PromotionBenefits
