import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.CivilCommercial.Bankruptcy.Basic
import CnLaw.Semantics.CivilCommercial.Bankruptcy.Procedure
import CnLaw.Semantics.CivilCommercial.Bankruptcy.CrossBorder
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港企业破产程序条例》主体范围、预重整表决延续、清偿顺位与简易程序（第2、14–15、22、41–42、54、56–61、65条）

- **正式法名**：《海南自由贸易港企业破产程序条例》（地方性法规，待全国目录补充登记键 `hainan_ftp_bankruptcy_2022`）
- **法源版本**：2021年12月1日海南省第六届人民代表大会常务委员会第三十一次会议通过，2021年12月1日海南省人民代表大会常务委员会公告第103号公布，自2022年3月1日起施行
- **官方公布来源**：海南省人民政府网 `https://www.hainan.gov.cn/hainan/dfxfg/202112/40f4c099a054430fb625bc585ca8343a.shtml`
- **阅读导航**：
  1. 第2条：住所地位于海南自由贸易港的企业法人、合伙企业、个人独资企业之破产清算与重整启动条件；
  2. 第14–15条：受理后保全解除、执行中止及未决诉讼/仲裁的处理，对接《企业破产法》第19–20条程序效果接口；
  3. 第22条、第65条：债务人财产涵盖境内外货币、实物、债权、股权、知识产权、用益物权、虚拟财产等，对接破产程序域外效力及外国破产裁判承认执行接口；
  4. 第41–42条：预重整阶段预先草案/协议的表决权延续，未减损权益并经明示者可不重复表决而视为同意，触发但书四项事由之一者应当表决；
  5. 第54条：担保权人特定财产优先受偿、破产费用与共益债务优先、职工债权→社保税款→普通债权顺位及同顺序按比例分配；
  6. 第56–61条：破产程序终结后10日内注销登记、简易程序适用条件、受理之日起4个月内审结及特殊情况最多延长2个月、异议最迟在第一次债权人会议上提出；
  7. 跨法桥接：《立法法》第84条海南自由贸易港法规须以法律规定为依据且限于自贸港范围内实施。

## 共用计算口径与模型边界
- 金额统一采用人民币整数**分**（`Nat`），零浮点误差；“日”按自然日序号表示，“月”按整数月计，不作日历日近似。
- 无特别说明时“以内”“不超过”“十日内”按含本数处理；第56条以程序终结日为第0日，第十日为期内最后一日，第十一日为逾期。
- 第42条“未减损相关权利人权益”“经相关权利人向管理人明示”及四项但书事由为外部核定事实，由输入布尔值/枚举列表承载。
- 第2条“不能清偿到期债务”“资产不足以清偿全部债务或者明显缺乏清偿能力”“有明显丧失清偿能力可能”属个案财务与法律认定事实。
- 本模型不替代管理人的财产调查、债权人会议的个案表决、法院对简易程序转换及实质合并破产的裁量。
-/

namespace CnLaw.Semantics.CivilCommercial.HainanFtp.EnterpriseBankruptcyProcedure

open CnLaw CnLaw.LawSource CnLaw.Interpretation
open CnLaw.Semantics.Bankruptcy
open CnLaw.Semantics.BankruptcyProcedure
open CnLaw.Semantics.BankruptcyCrossBorder

/-! ## 〇、法源定位辅助 -/

@[legal_auxiliary "地方性法规《海南自由贸易港企业破产程序条例》（2022-03-01施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_bankruptcy_2022" "海南自由贸易港企业破产程序条例",
   "2022-03-01", .ordinary article, paragraph⟩

/-! ## 一、第2条：适用主体扩展与破产程序启动条件 -/

/-- 第2条第3款明列的三类债务人主体。 -/
@[legal_model, legal_non_action] inductive DebtorEntityType where
  | enterpriseLegalPerson
  | partnershipEnterprise
  | soleProprietorship
  deriving DecidableEq, Repr

@[legal_model] def debtorEntityTypes : List DebtorEntityType :=
  [.enterpriseLegalPerson, .partnershipEnterprise, .soleProprietorship]

@[legal_model] def debtorEntityTypesBinding : LegalModel (List DebtorEntityType) :=
  ⟨{ source := ⟨hainanProvision 2 "3",
       "本条例所称债务人包括企业法人、合伙企业、个人独资企业。"⟩
     methods := [.literal]
     conclusion := "第2条第3款将条例债务人明列为企业法人、合伙企业、个人独资企业三类主体。"
     scopeNote := "主体范围以住所地位于海南自由贸易港为前提；合伙企业、个人独资企业投资人的偿债责任另见第66条。" },
   debtorEntityTypes⟩

@[legal_model] def debtorEntityTypesMapping :
    LegalModel.EnumerationMapping debtorEntityTypesBinding :=
  { entries :=
      [("企业法人", [.enterpriseLegalPerson]),
       ("合伙企业", [.partnershipEnterprise]),
       ("个人独资企业", [.soleProprietorship])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第2条第1款破产清算启动要件。 -/
@[legal_model] def art2CleanupEligible
    (residenceInPort unableToPay insolventOrLacksCapacity : Bool) : Bool :=
  residenceInPort && unableToPay && insolventOrLacksCapacity

@[legal_model] def art2CleanupEligibleModel :
    LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 2 "1",
       "住所地位于海南自由贸易港的债务人不能清偿到期债务，并且资产不足以清偿全部债务或者明显缺乏清偿能力的，依照本条例规定清理债务。"⟩
     methods := [.literal]
     conclusion := "第2条第1款要求同时具备住所地在海南自由贸易港、不能清偿到期债务、资产不足以清偿全部债务或者明显缺乏清偿能力三项要件。"
     scopeNote := "“资产不足以清偿全部债务或者明显缺乏清偿能力”为择一要件，合并为单一已核定事实输入。"
     externalFacts := ["债务人住所地；是否不能清偿到期债务；是否资产不足以清偿全部债务或者明显缺乏清偿能力。"] },
   art2CleanupEligible⟩

/-- 第2条第2款重整启动要件：具备前款情形之一或者有明显丧失清偿能力可能。 -/
@[legal_model] def art2ReorganizationEligible
    (residenceInPort unableToPay insolventOrLacksCapacity likelyLoseCapacity : Bool) : Bool :=
  residenceInPort && ((unableToPay && insolventOrLacksCapacity) || likelyLoseCapacity)

@[legal_model] def art2ReorganizationEligibleModel :
    LegalModel (Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 2 "2",
       "债务人有前款规定情形，或者有明显丧失清偿能力可能的，可以依照本条例规定进行重整。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 2 "1",
          "住所地位于海南自由贸易港的债务人不能清偿到期债务，并且资产不足以清偿全部债务或者明显缺乏清偿能力的，依照本条例规定清理债务。"⟩,
         .relatedProvision, "第2款“前款规定情形”承接第1款的住所地、不能清偿到期债务及资产不足或明显缺乏清偿能力要件。"⟩]
     conclusion := "重整申请可在具备第1款清算原因之一时提出，也可在债务人有明显丧失清偿能力可能时提出；二者均以债务人在自贸港有住所为地域前提。"
     scopeNote := "“有明显丧失清偿能力可能”为独立于“不能清偿到期债务”的择一启动事由，由个案事实核定。" },
   art2ReorganizationEligible⟩

theorem art2_cleanup_iff (r u i : Bool) :
    art2CleanupEligible r u i = true ↔ r = true ∧ u = true ∧ i = true := by
  cases r <;> cases u <;> cases i <;> decide

theorem art2_reorganization_iff (r u i l : Bool) :
    art2ReorganizationEligible r u i l = true ↔
      r = true ∧ ((u = true ∧ i = true) ∨ l = true) := by
  cases r <;> cases u <;> cases i <;> cases l <;> decide

/-! ## 二、第14–15条：受理后保全、执行与争议处理 -/

/-- 第14–15条受理后事项的法定期限效果：调用《企业破产法》第19–20条程序效果接口。 -/
@[legal_model] def hainanAcceptanceEffect (events : List Event) (matter : Matter) : Option Effect :=
  effect (phase (.accept :: events)) (some matter)

@[legal_model] def hainanAcceptanceEffectModel :
    LegalModel (List Event → Matter → Option Effect) :=
  ⟨{ source := ⟨hainanProvision 14 "1",
       "人民法院受理破产申请后，有关债务人财产的保全措施应当解除，执行程序应当中止。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 15 "1",
          "人民法院受理破产申请后，有关债务人的民事诉讼，只能向受理破产申请的人民法院提起。当事人之间在破产申请受理前订立有仲裁条款或者仲裁协议的，应当向选定的仲裁机构申请仲裁。"⟩,
         .relatedProvision, "第15条承接受理后新增诉讼与既有仲裁协议的分流，与第14条共同对应受理后事项处理规则。"⟩]
     conclusion := "第14条、第15条与《企业破产法》第19、20条接口一致：受理后对债务人财产的保全措施解除、执行程序中止；未决争议在管理人接管前中止、接管后继续。"
     scopeNote := "仅接口既有 Procedure 模块的抽象事项效果；诉讼与仲裁在 effect 中共享中止/继续判定，不另区分管辖法院与仲裁机构。" },
   hainanAcceptanceEffect⟩

theorem art14_art15_procedure_bridge (events : List Event) (f : Forum) :
    hainanAcceptanceEffect events (.preservation true true) = some .lift ∧
    hainanAcceptanceEffect events (.enforcement true true) = some .suspend ∧
    hainanAcceptanceEffect events (.dispute f true true false false) =
      some (if Event.takeover ∈ events then .proceed else .suspend) := by
  unfold hainanAcceptanceEffect
  refine ⟨?_, ?_, ?_⟩
  · simpa using (property_after_accept events true true).1
  · simpa using (property_after_accept events true true).2
  · simpa using dispute_after_accept events f

/-! ## 三、第22条、第65条：债务人财产范围与跨境效力 -/

/-- 第22条债务人财产涵盖境内外财产，对接破产程序域外效力接口。 -/
@[legal_model] def hainanEstateExtraterritorial (e : DomesticBankruptcyEstate) : Bool :=
  extraterritorialEffectApplies e

@[legal_model] def hainanEstateExtraterritorialModel :
    LegalModel (DomesticBankruptcyEstate → Bool) :=
  ⟨{ source := ⟨hainanProvision 22 "1",
       "破产申请受理时属于债务人的全部财产、破产申请受理后至破产程序终结前债务人取得的财产，为债务人财产，包括债务人在境内外所有的货币、实物以及依法享有的可以用货币估价并可以依法转让的债权、股权、知识产权、用益物权、虚拟财产等财产和财产权益。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 65 "1",
          "本条例没有规定的，适用《中华人民共和国民事诉讼法》《中华人民共和国企业破产法》和其他法律、行政法规的有关规定。"⟩,
         .relatedProvision, "第65条转致《企业破产法》，其第5条确立破产程序对债务人境外财产发生效力。"⟩]
     conclusion := "第22条将债务人财产明列涵盖境内外货币、实物、债权、股权、知识产权、用益物权、虚拟财产等；境内外财产一并纳入债务人财产，对接破产程序域外效力接口。"
     scopeNote := "DomesticBankruptcyEstate.commencedUnderLaw 在本桥接中表示债务人已进入海南自贸港破产程序并结合第65条适用《企业破产法》；境外财产未查明时由接口函数保持 none。" },
   hainanEstateExtraterritorial⟩

/-- 第65条转致适用《企业破产法》第5条的外国破产裁判承认执行接口。 -/
@[legal_model] def hainanForeignRulingOutcome (c : ForeignRulingCase) : RecognitionOutcome :=
  evalForeignRuling c

@[legal_model] def hainanForeignRulingModel :
    LegalModel (ForeignRulingCase → RecognitionOutcome) :=
  ⟨{ source := ⟨hainanProvision 65 "1",
       "本条例没有规定的，适用《中华人民共和国民事诉讼法》《中华人民共和国企业破产法》和其他法律、行政法规的有关规定。"⟩
     methods := [.literal, .systematic]
     conclusion := "本条例未另设外国破产裁判承认与执行规则，依第65条转致适用《企业破产法》第5条第2款，由条约或互惠、程序前提与四项否决事由共同决定。"
     scopeNote := "本模型仅将第65条的补充适用接口与既有 evalForeignRuling 对接，不改变其四项否决事由的既有判断。" },
   hainanForeignRulingOutcome⟩

theorem art22_estate_scope_bridge (e : DomesticBankruptcyEstate) :
    hainanEstateExtraterritorial e = true ↔ e.commencedUnderLaw = true := by
  unfold hainanEstateExtraterritorial
  exact art5_para1_extraterritorial_iff e

theorem art22_estate_total_bridge (e : DomesticBankruptcyEstate) (f : Nat)
    (hc : hainanEstateExtraterritorial e = true) (hf : e.foreignPropertyFen = some f) :
    totalEffectiveEstateFen e = some (e.domesticPropertyFen + f) := by
  have hc' : e.commencedUnderLaw = true := by
    simpa [hainanEstateExtraterritorial, extraterritorialEffectApplies] using hc
  exact art5_para1_total_estate_conserved e f hc' hf

theorem art65_foreign_ruling_bridge (c : ForeignRulingCase) :
    hainanForeignRulingOutcome c = .recognizedAndEnforced ↔
      proceduralPrerequisitesMet c = true ∧
      hasTreatyOrReciprocity c.reviewBasis = true ∧
      noVetoGrounds c.veto = true := by
  unfold hainanForeignRulingOutcome
  exact art5_para2_recognized_iff c

/-! ## 四、第41–42条：预重整程序与表决权延续 -/

/-- 第41条预重整阶段形成的两种预先成果。 -/
@[legal_model, legal_non_action] inductive PreReorgInstrument where
  | preDraftPlan
  | preAgreement
  deriving DecidableEq, Repr

@[legal_model] def preReorgInstruments : List PreReorgInstrument :=
  [.preDraftPlan, .preAgreement]

@[legal_model] def preReorgInstrumentsBinding : LegalModel (List PreReorgInstrument) :=
  ⟨{ source := ⟨hainanProvision 41 "1",
       "申请重整前，债务人可以预先制定重整计划草案并征求相关债权人、出资人等利害关系人的意见，或者与债权人、出资人等利害关系人就债务清偿、出资人权益调整等协商签订协议。"⟩
     methods := [.literal]
     conclusion := "第41条第1款允许债务人在申请重整前预先制定重整计划草案，或者与相关利害关系人协商签订协议。"
     scopeNote := "预先草案或预先协议可在重整程序中提交债权人会议表决或纳入重整计划草案（第41条第2款）；管理人可沿用预重整已有工作成果（第3款）。" },
   preReorgInstruments⟩

@[legal_model] def preReorgInstrumentsMapping :
    LegalModel.EnumerationMapping preReorgInstrumentsBinding :=
  { entries :=
      [("预先制定重整计划草案", [.preDraftPlan]),
       ("协商签订协议", [.preAgreement])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第42条但书所列应当重新表决的四项事由。 -/
@[legal_model, legal_non_action] inductive PreReorgRevoteGround where
  | adverseModification
  | concealmentOrFalseDisclosure
  | materialChangeOfCircumstances
  | courtRequiredVote
  deriving DecidableEq, Repr

@[legal_model] def preReorgRevoteGrounds : List PreReorgRevoteGround :=
  [.adverseModification, .concealmentOrFalseDisclosure, .materialChangeOfCircumstances, .courtRequiredVote]

@[legal_model] def preReorgRevoteGroundsBinding : LegalModel (List PreReorgRevoteGround) :=
  ⟨{ source := ⟨hainanProvision 42 "1",
       "但存在下列情形的，相关权利人应当对重整计划草案进行表决：（一）重整计划草案对预先制定的重整计划草案或者预先达成的协议内容进行了修改，并对相关权利人产生不利影响的；（二）债务人隐瞒重要信息、披露虚假信息的；（三）客观情况发生重大变化的；（四）人民法院认为应当进行表决的其他情形。"⟩
     methods := [.literal]
     conclusion := "第42条但书明列四项应当重新表决事由：草案修改并对相关权利人产生不利影响、债务人隐瞒重要信息或披露虚假信息、客观情况发生重大变化、人民法院认为应当进行表决的其他情形。"
     scopeNote := "四项事由为并列择一，任一成立即阻却“视为同意”的免表决效果。" },
   preReorgRevoteGrounds⟩

@[legal_model] def preReorgRevoteGroundsMapping :
    LegalModel.EnumerationMapping preReorgRevoteGroundsBinding :=
  { entries :=
      [("产生不利影响", [.adverseModification]),
       ("隐瞒重要信息", [.concealmentOrFalseDisclosure]),
       ("客观情况发生重大变化", [.materialChangeOfCircumstances]),
       ("认为应当进行表决", [.courtRequiredVote])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第42条预重整表决权延续的法律效果：视为同意免于重复表决，或者应当重新表决。 -/
@[legal_model, legal_non_action] inductive PreReorgVoteEffect where
  | deemedConsent
  | mustVote
  deriving DecidableEq, Repr

@[legal_model] def preReorgVoteEffects : List PreReorgVoteEffect :=
  [.deemedConsent, .mustVote]

@[legal_model] def preReorgVoteEffectsBinding : LegalModel (List PreReorgVoteEffect) :=
  ⟨{ source := ⟨hainanProvision 42 "1",
       "相关权利人在重整前已经同意债务人预先制定的重整计划草案或者已经达成相关协议，在重整程序中制定的重整计划草案未减损相关权利人权益的，经相关权利人向管理人明示，相关权利人可以不参与重整程序中制定的重整计划草案表决，视为其同意重整程序中制定的重整计划草案。但存在下列情形的，相关权利人应当对重整计划草案进行表决："⟩
     methods := [.literal, .systematic]
     supporting := preReorgRevoteGroundsBinding.reading.supporting
     conclusion := "第42条对预重整阶段已同意草案或已达成协议的权利人设“明示＋未减损＋无但书事由”的免重复表决路径，法律效果为视为同意；否则应当对重整计划草案进行表决。"
     scopeNote := "“经相关权利人向管理人明示”为免表决前提，缺此明示不能直接视为同意。" },
   preReorgVoteEffects⟩

@[legal_model] def preReorgVoteEffectsMapping :
    LegalModel.EnumerationMapping preReorgVoteEffectsBinding :=
  { entries :=
      [("视为其同意", [.deemedConsent]),
       ("应当对重整计划", [.mustVote])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第41–42条预重整表决权延续判定（确定性规则，无未决分支）。 -/
@[legal_model] def preReorgVoteEffect? (preConsent : Option PreReorgInstrument)
    (expressNoticeToAdministrator noImpairmentOfRights : Bool)
    (grounds : List PreReorgRevoteGround) : PreReorgVoteEffect :=
  match preConsent with
  | none => .mustVote
  | some _ =>
      if !expressNoticeToAdministrator then .mustVote
      else if !noImpairmentOfRights then .mustVote
      else if grounds.isEmpty then .deemedConsent
      else .mustVote

@[legal_model] def preReorgVoteEffectModel :
    LegalModel (Option PreReorgInstrument → Bool → Bool → List PreReorgRevoteGround → PreReorgVoteEffect) :=
  ⟨{ source := preReorgVoteEffectsBinding.reading.source
     methods := [.literal, .systematic]
     supporting := preReorgVoteEffectsBinding.reading.supporting
     conclusion := "重整前无预重整同意成果的应当表决；已有预重整草案/协议但未经权利人向管理人明示，或者重整计划草案减损其权益的，应当表决；同时满足明示与未减损且不存在第42条但书任一情形的，可不参与表决并视为同意；一旦存在任一但书事由，恢复应当表决。"
     scopeNote := "但书事由由调用方按已核定事实列出；列表为空表示四项事由均不成立。"
     externalFacts := ["是否存在重整前已经同意草案或达成协议的权利人；是否向管理人明示；权益是否被减损；四项但书事由是否成立。"] },
   preReorgVoteEffect?⟩

theorem art42_deemed_consent_iff (i : PreReorgInstrument) (g : List PreReorgRevoteGround) :
    preReorgVoteEffect? (some i) true true g = .deemedConsent ↔ g = [] := by
  unfold preReorgVoteEffect?
  cases g with
  | nil => simp
  | cons _ _ => simp

theorem art42_no_express_notice_must_vote (i : PreReorgInstrument) (g : List PreReorgRevoteGround) :
    preReorgVoteEffect? (some i) false true g = .mustVote := rfl

theorem art42_adverse_modification_must_vote (i : PreReorgInstrument)
    (rest : List PreReorgRevoteGround) :
    preReorgVoteEffect? (some i) true true (.adverseModification :: rest) = .mustVote := by
  simp [preReorgVoteEffect?]

theorem art42_no_pre_consent_must_vote (g : List PreReorgRevoteGround) :
    preReorgVoteEffect? none true true g = .mustVote := rfl

/-! ## 五、第54条：担保优先与破产财产清偿顺位 -/

/-- 第54条第1款担保权人就特定财产优先受偿额，对接 `securedRecoveryFen`。 -/
@[legal_model] def hainanSecuredRecoveryFen (collateralFen claimFen : Nat) : Nat :=
  securedRecoveryFen collateralFen claimFen

@[legal_model] def hainanSecuredRecoveryModel : LegalModel (Nat → Nat → Nat) :=
  ⟨{ source := ⟨hainanProvision 54 "1",
       "对破产人的特定财产享有担保权的权利人，对该特定财产享有优先受偿的权利。"⟩
     methods := [.literal, .systematic]
     conclusion := "第54条第1款担保权人对特定财产优先受偿，受偿额不超过担保物变价款与担保债权额中的较小者。"
     scopeNote := "未完全受偿的余额及放弃优先受偿权利的债权依第54条第3款作为普通债权；本模型仅刻画优先受偿上限。" },
   hainanSecuredRecoveryFen⟩

/-- 第54条第2款破产财产清偿顺位，对接 `liquidate`。 -/
@[legal_model] def hainanLiquidate (assetsFen : Nat) (c : ClaimClasses) : Distribution :=
  liquidate assetsFen c

@[legal_model] def hainanLiquidateModel :
    LegalModel (Nat → ClaimClasses → Distribution) :=
  ⟨{ source := ⟨hainanProvision 54 "2",
       "破产财产在优先清偿破产费用和共益债务后，依照下列顺序清偿：（一）破产人所欠职工的工资和医疗、伤残补助、抚恤费用，所欠的应当划入职工个人账户的基本养老保险、基本医疗保险费用，以及法律、行政法规规定应当支付给职工的补偿金；（二）破产人欠缴的除前项规定以外的社会保险费用和破产人所欠税款；（三）普通破产债权。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 54 "1",
          "对破产人的特定财产享有担保权的权利人，对该特定财产享有优先受偿的权利。"⟩,
         .relatedProvision, "第1款担保权优先受偿位于第2款破产财产顺位之前，担保物变价余额方归入破产财产。"⟩]
     conclusion := "第54条第2款确立破产费用、共益债务先行清偿后，职工债权→除个人账户外的社会保险费用及税款→普通破产债权的静态顺位瀑布。"
     scopeNote := "`ClaimClasses` 将破产费用与共益债务分列两段，与第54条第2款“优先清偿破产费用和共益债务”合并优先口径一致；不替代第41、42条费用认定。" },
   hainanLiquidate⟩

/-- 第54条第4款同一顺序按比例分配，对接 `proRataFen`。 -/
@[legal_model] def hainanProRataFen (poolFen totalFen claimFen : Nat) : Nat :=
  proRataFen poolFen totalFen claimFen

@[legal_model] def hainanProRataModel : LegalModel (Nat → Nat → Nat → Nat) :=
  ⟨{ source := ⟨hainanProvision 54 "4",
       "破产财产不足以清偿同一顺序的清偿要求的，按照比例分配。"⟩
     methods := [.literal]
     conclusion := "第54条第4款同一顺序破产财产不足时按债权额比例分配，单户受偿额向下取整到分。"
     scopeNote := "可分配额不超过该顺序债权总额时，单户受偿额不超过其债权额，多余尾差留存。" },
   hainanProRataFen⟩

theorem art54_liquidation_conserved_bridge (assetsFen : Nat) (c : ClaimClasses) :
    (hainanLiquidate assetsFen c).totalFen = min assetsFen c.totalFen := by
  unfold hainanLiquidate
  exact liquidate_conserved assetsFen c

theorem art54_ordinary_paid_implies_senior_full_bridge (assetsFen : Nat) (c : ClaimClasses)
    (h : 0 < (hainanLiquidate assetsFen c).ordinaryFen) :
    (hainanLiquidate assetsFen c).feesFen = c.feesFen ∧
    (hainanLiquidate assetsFen c).commonBenefitFen = c.commonBenefitFen ∧
    (hainanLiquidate assetsFen c).employeeFen = c.employeeFen ∧
    (hainanLiquidate assetsFen c).taxSocialFen = c.taxSocialFen := by
  have h' : 0 < (liquidate assetsFen c).ordinaryFen := by
    simpa [hainanLiquidate] using h
  exact liquidate_ordinary_paid_implies_senior_full assetsFen c h'

theorem art54_secured_recovery_bounded (collateralFen claimFen : Nat) :
    hainanSecuredRecoveryFen collateralFen claimFen ≤ collateralFen ∧
    hainanSecuredRecoveryFen collateralFen claimFen ≤ claimFen := by
  unfold hainanSecuredRecoveryFen securedRecoveryFen
  exact ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩

theorem art54_pro_rata_not_overpaid (poolFen totalFen claimFen : Nat)
    (h : poolFen ≤ totalFen) :
    hainanProRataFen poolFen totalFen claimFen ≤ claimFen := by
  unfold hainanProRataFen
  exact proRata_le_claim poolFen totalFen claimFen h

/-! ## 六、第56–61条：注销登记、简易程序审限与异议节点 -/

/-- 第56条破产程序终结后10日内办理注销登记。 -/
@[legal_model] def deregistrationWithinTenDays (terminationDay deregistrationDay : Nat) : Bool :=
  decide (terminationDay ≤ deregistrationDay) && decide (deregistrationDay ≤ terminationDay + 10)

@[legal_model] def deregistrationWithinTenDaysModel : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := ⟨hainanProvision 56 "1",
       "管理人应当自破产程序终结之日起十日内，持人民法院终结破产程序的裁定，向破产人的原税务机关、原登记机关办理注销登记，相关部门应当予以办理。"⟩
     methods := [.literal]
     conclusion := "第56条以破产程序终结之日起十日为注销登记办理期间，以终结日为第0日，第十日为期内最后一日。"
     scopeNote := "十日按自然日序号计算；未区分工作日与非工作日。" },
   deregistrationWithinTenDays⟩

theorem art56_deregistration_ten_day_boundary (t : Nat) :
    deregistrationWithinTenDays t (t + 10) = true ∧
    deregistrationWithinTenDays t (t + 11) = false ∧
    deregistrationWithinTenDays (t + 1) t = false := by
  unfold deregistrationWithinTenDays
  refine ⟨?_, ?_, ?_⟩
  · simp only [Bool.and_eq_true, decide_eq_true_eq]
    omega
  · simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega
  · simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega

/-- 第57条简易程序适用条件：债权债务关系明确、财产状况清晰且具备八项情形之一。 -/
@[legal_model] def simplifiedProcedureEligible
    (clearDebtRelation clearPropertyStatus meetsListedCircumstance : Bool) : Bool :=
  clearDebtRelation && clearPropertyStatus && meetsListedCircumstance

@[legal_model] def simplifiedProcedureEligibleModel : LegalModel (Bool → Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 57 "1",
       "对于债权债务关系明确、债务人财产状况清晰且具备下列情形之一的破产案件，由审判员一人适用简易程序独任审理；确有必要的，可以由合议庭审理："⟩
     methods := [.literal]
     conclusion := "第57条要求债权债务关系明确、债务人财产状况清晰，并具备八项法定情形之一的，方可适用简易程序。"
     scopeNote := "八项法定情形合并为已核定择一事实输入；独任审理与合议庭审理的组织形式由法院依“确有必要”裁量。" },
   simplifiedProcedureEligible⟩

/-- 第58条简易程序审限：受理之日起4个月，特殊情况延长不超过2个月（整数月）。 -/
@[legal_model] def simplifiedTrialMonths? (specialCircumstances : Bool) (extensionMonths : Nat) : Option Nat :=
  if extensionMonths = 0 then some 4
  else if specialCircumstances then
    if extensionMonths ≤ 2 then some (4 + extensionMonths) else none
  else none

@[legal_model] def simplifiedTrialMonthsModel : LegalModel (Bool → Nat → Option Nat) :=
  ⟨{ source := ⟨hainanProvision 58 "2",
       "适用简易程序审理的破产案件，人民法院应当在裁定受理之日起四个月内审结。因特殊情况需要延长审理期限的，可以延长不超过二个月。"⟩
     methods := [.literal]
     conclusion := "第58条第2款基础审限为受理之日起四个月；因特殊情况可延长不超过两个月，总审限上限为六个月。"
     scopeNote := "以整数月计：无延期为4个月，特殊情况申请1或2个月分别得5或6个月；无特殊情况申请延期或申请超过2个月均返回 none（fail-closed）。" },
   simplifiedTrialMonths?⟩

/-- 第61条第1款异议提出时点：会前、会上或会后。 -/
@[legal_auxiliary "第61条简易程序异议提出阶段：第一次债权人会议之前、会议当日、会议之后"]
inductive SimplifiedObjectionStage where
  | beforeFirstMeeting
  | atFirstMeeting
  | afterFirstMeeting
  deriving DecidableEq, Repr

@[legal_model] def simplifiedObjectionTimely (stage : SimplifiedObjectionStage) : Bool :=
  match stage with
  | .beforeFirstMeeting => true
  | .atFirstMeeting => true
  | .afterFirstMeeting => false

@[legal_model] def simplifiedObjectionTimelyModel : LegalModel (SimplifiedObjectionStage → Bool) :=
  ⟨{ source := ⟨hainanProvision 61 "1",
       "债务人、债权人、管理人及其他利害关系人认为不宜适用简易程序的，最迟应当在第一次债权人会议上提出异议，由人民法院决定是否将简易程序转为普通程序。"⟩
     methods := [.literal]
     conclusion := "第61条第1款将异议截止节点定为“最迟应当在第一次债权人会议上提出”：会前或会议当日提出均在期内，会议之后提出为逾期。"
     scopeNote := "异议是否成立及是否转为普通程序由受理法院决定，本模型仅判断提出时点，不预设实体异议成立。" },
   simplifiedObjectionTimely⟩

theorem art57_simplified_eligibility_iff (a b c : Bool) :
    simplifiedProcedureEligible a b c = true ↔ a = true ∧ b = true ∧ c = true := by
  cases a <;> cases b <;> cases c <;> decide

theorem art58_simplified_trial_limit_boundary :
    simplifiedTrialMonths? true 0 = some 4 ∧
    simplifiedTrialMonths? true 2 = some 6 ∧
    simplifiedTrialMonths? true 3 = none ∧
    simplifiedTrialMonths? false 1 = none := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem art61_objection_deadline_boundary :
    simplifiedObjectionTimely .beforeFirstMeeting = true ∧
    simplifiedObjectionTimely .atFirstMeeting = true ∧
    simplifiedObjectionTimely .afterFirstMeeting = false := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 七、法条级点对点上位法桥接（《立法法》第84条） -/

/-- 点对点桥接定理（《海南自由贸易港企业破产程序条例》第1条、第22条 ↔ 《立法法》第84条第3款）：
海南自由贸易港法规须以法律规定为依据并限于海南自由贸易港范围内实施；仅有全国人大或其常委会授权决定而欠缺法律规定依据时，审查结论恒为否定。 -/
theorem hainan_ftp_authorization_art84_bridge :
    (∀ zone : CnLaw.Organization.FactStatus,
      CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
        ⟨.hainanFreeTradePort, .established, .established, .negated, zone⟩ = .negated) ∧
    hainanEstateExtraterritorial
      { commencedUnderLaw := true, domesticPropertyFen := 0, foreignPropertyFen := none } = true := by
  refine ⟨?_, rfl⟩
  intro zone
  exact (CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84_distinct_authorization_bases zone).2.2

end CnLaw.Semantics.CivilCommercial.HainanFtp.EnterpriseBankruptcyProcedure
