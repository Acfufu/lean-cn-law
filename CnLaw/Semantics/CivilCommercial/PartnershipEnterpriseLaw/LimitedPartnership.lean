import CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-!
# 《中华人民共和国合伙企业法》第三章有限合伙企业
（第 60–68、75–77、79–84 条，共 18 条；第 69–74、78 条已由既有专题模块覆盖）

法源：《中华人民共和国合伙企业法》（2006 年修订，2007-06-01 施行，`cn_03_012`）。
官方公开文本：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html

核心建模要点：
1. 完整建模第 60 条第三章优先于第二章第一节至第五节（且排除第六节特殊普通合伙）之适用顺位；
2. 完整刻画第 61 条人数上下限（2 至 50 人且至少 1 名普通合伙人）与第 75 条单角色退化转换机制；
3. 精确证明第 64 条有限合伙人严禁劳务出资、第 68 条八项不视为执行合伙事务安全港清单、第 76 条
   表见普通合伙人与越权交易双轨责任、第 82–84 条双向身份转换的转换前债务无限连带对称性；
4. 对第 81 条退伙有限合伙人仅以“退伙时从有限合伙企业中取回的财产”担责在存在未实缴认缴出资时的
   文义与体系解释分歧（潜在解释空白 `interpretiveGap`）建立双候选解释并证明精确分歧域定理。
-/

namespace CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.LimitedPartnership
open CnLaw CnLaw.Organization CnLaw.Interpretation
open CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions

/-! ## 第 60 条 · 第三章特别规定优先与第二章前五节兜底适用 -/

@[legal_source]
def art60Source : LawSource.SourceText :=
  family.source .v2006 60 "1" "有限合伙企业及其合伙人适用本章规定；本章未作规定的，适用本法第二章第一节至第五节关于普通合伙企业及其合伙人的规定。"

@[legal_auxiliary "第 60 条规范顺位函数的输出分类标签，实质判断由 art60ApplicableChapter 绑定"]
inductive Chapter3RuleSource where
  | chapter3Special
  | chapter2Sections1To5Fallback
  | undetermined
  deriving DecidableEq, Repr

@[legal_model]
def art60ApplicableChapter : LegalModel (FactStatus → Chapter3RuleSource) :=
  LegalModel.literal art60Source
    "有限合伙企业及其合伙人优先适用第三章；仅确认第三章未作规定时，兜底适用第二章第一节至第五节（不含第六节特殊普通合伙）。"
    "第三章是否已有专门规定未核清时保持 undetermined。"
    (fun chapter3HasRule =>
      match chapter3HasRule with
      | .established => .chapter3Special
      | .negated => .chapter2Sections1To5Fallback
      | .undetermined => .undetermined)
    (externalFacts := ["第三章对该有限合伙事项是否已作专门规定"])

theorem art60_full_iff (c : FactStatus) :
    (art60ApplicableChapter.expected c = .chapter3Special ↔ c = .established) ∧
    (art60ApplicableChapter.expected c = .chapter2Sections1To5Fallback ↔ c = .negated) ∧
    (art60ApplicableChapter.expected c = .undetermined ↔ c = .undetermined) := by
  cases c <;> decide

/-! ## 第 61 条 · 有限合伙人设立人数（2 至 50 人）与至少 1 名普通合伙人 -/

@[legal_source]
def art61p1Source : LawSource.SourceText :=
  family.source .v2006 61 "1" "有限合伙企业由二个以上五十个以下合伙人设立；但是，法律另有规定的除外。"

@[legal_source]
def art61p2Source : LawSource.SourceText :=
  family.source .v2006 61 "2" "有限合伙企业至少应当有一个普通合伙人。"

@[legal_model]
structure Art61HeadcountInput where
  gpCount? : Option Nat
  lpCount? : Option Nat
  lawVariesHeadcountCap : FactStatus
  otherLawHeadcountMet : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art61FormationHeadcountValid : LegalModel (Art61HeadcountInput → FactStatus) :=
  LegalModel.literal art61p1Source
    "有限合伙企业设立须至少有 1 名普通合伙人；合伙人总数（普通 + 有限）原则上须在 2 人以上 50 人以下，法律另有规定的从其规定。"
    "本条第 1 款允许法律另有规定（如创业投资基金等特别法），第 2 款至少一名普通合伙人不含另有规定除外。仅剩一类合伙人时的存续后果见第 75 条。"
    (fun x =>
      let gpOk := match x.gpCount? with
        | some g => FactStatus.ofBool (decide (1 ≤ g))
        | none => .undetermined
      let defaultTotalOk := match x.gpCount?, x.lpCount? with
        | some g, some l => FactStatus.ofBool (decide (2 ≤ g + l ∧ g + l ≤ 50))
        | _, _ => .undetermined
      let totalOk := fs_if x.lawVariesHeadcountCap x.otherLawHeadcountMet defaultTotalOk
      gpOk.and totalOk)
    (supporting := [.related art61p2Source "有限合伙企业至少应当有一个普通合伙人"])
    (externalFacts := ["普通合伙人人数与有限合伙人人数", "法律对人数上下限是否另有规定及是否满足"])

theorem art61_headcount_established_iff (x : Art61HeadcountInput) :
    art61FormationHeadcountValid.expected x = .established ↔
      (∃ g, x.gpCount? = some g ∧ 1 ≤ g) ∧
      ((x.lawVariesHeadcountCap = .established ∧ x.otherLawHeadcountMet = .established) ∨
       (x.lawVariesHeadcountCap = .negated ∧
         ∃ g l, x.gpCount? = some g ∧ x.lpCount? = some l ∧ 2 ≤ g + l ∧ g + l ≤ 50)) := by
  dsimp only [art61FormationHeadcountValid, LegalModel.literal]
  rw [FactStatus.and_eq_established_iff, fs_if_eq_established_iff]
  cases hg : x.gpCount? <;> cases hl : x.lpCount? <;>
    simp [fs_ofBool_eq_established_iff]

theorem art61_headcount_negated_iff (x : Art61HeadcountInput) :
    art61FormationHeadcountValid.expected x = .negated ↔
      (∃ g, x.gpCount? = some g ∧ g = 0) ∨
      (x.lawVariesHeadcountCap = .established ∧ x.otherLawHeadcountMet = .negated) ∨
      (x.lawVariesHeadcountCap = .negated ∧
        ∃ g l, x.gpCount? = some g ∧ x.lpCount? = some l ∧ (g + l < 2 ∨ 50 < g + l)) := by
  dsimp only [art61FormationHeadcountValid, LegalModel.literal]
  rw [fs_and_eq_negated_iff, fs_if_eq_negated_iff]
  cases hg : x.gpCount? with
  | none => cases hl : x.lpCount? <;> simp
  | some g =>
    cases hl : x.lpCount? with
    | none => simp [fs_ofBool_eq_negated_iff, Nat.not_le]
    | some l =>
      simp only [fs_ofBool_eq_negated_iff, decide_eq_false_iff_not, Option.some.injEq,
        exists_eq_left']
      constructor
      · intro h
        rcases h with h1 | h2 | h3
        · left; omega
        · right; left; exact h2
        · right; right; exact ⟨h3.1, g, l, rfl, rfl, by omega⟩
      · intro h
        rcases h with h1 | h2 | h3
        · left; omega
        · right; left; exact h2
        · rcases h3 with ⟨hc, g', l', rfl, rfl, hgl⟩
          right; right; exact ⟨hc, by omega⟩

theorem art61_headcount_boundaries :
    art61FormationHeadcountValid.expected ⟨some 1, some 1, .negated, .undetermined⟩ = .established ∧
    art61FormationHeadcountValid.expected ⟨some 1, some 49, .negated, .undetermined⟩ = .established ∧
    art61FormationHeadcountValid.expected ⟨some 1, some 50, .negated, .undetermined⟩ = .negated ∧
    art61FormationHeadcountValid.expected ⟨some 0, some 5, .negated, .undetermined⟩ = .negated ∧
    art61FormationHeadcountValid.expected ⟨some 1, some 0, .negated, .undetermined⟩ = .negated := by
  decide

/-! ## 第 62 条 · 有限合伙企业名称标明“有限合伙”字样 -/

@[legal_source]
def art62Source : LawSource.SourceText :=
  family.source .v2006 62 "1" "有限合伙企业名称中应当标明“有限合伙”字样。"

@[legal_model]
def art62LimitedNameCompliant : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art62Source
    "有限合伙企业名称中应当标明“有限合伙”字样；非有限合伙企业不适用本条要求。"
    "违反本条未标明字样的行政处罚见第 94 条。"
    (fun isLP containsLPText => fs_if isLP containsLPText .established)
    (externalFacts := ["企业是否为有限合伙企业", "名称中是否标明“有限合伙”字样"])

theorem art62_name_established_iff (l c : FactStatus) :
    art62LimitedNameCompliant.expected l c = .established ↔
      l = .negated ∨ (l = .established ∧ c = .established) := by
  cases l <;> cases c <;> decide

theorem art62_name_negated_iff (l c : FactStatus) :
    art62LimitedNameCompliant.expected l c = .negated ↔
      l = .established ∧ c = .negated := by
  cases l <;> cases c <;> decide

/-! ## 第 63 条 · 有限合伙协议额外六项法定载明事项 -/

@[legal_source]
def art63Source : LawSource.SourceText :=
  family.source .v2006 63 "0" "合伙协议除符合本法第十八条的规定外，还应当载明下列事项：\n（一）普通合伙人和有限合伙人的姓名或者名称、住所；\n（二）执行事务合伙人应具备的条件和选择程序；\n（三）执行事务合伙人权限与违约处理办法；\n（四）执行事务合伙人的除名条件和更换程序；\n（五）有限合伙人入伙、退伙的条件、程序以及相关责任；\n（六）有限合伙人和普通合伙人相互转变程序。"

@[legal_model, legal_non_action]
inductive LPExtraClause where
  | gpAndLpIdentitiesAndDomiciles
  | managingPartnerQualificationAndSelection
  | managingPartnerAuthorityAndBreachRemedy
  | managingPartnerExpulsionAndReplacement
  | lpAdmissionWithdrawalAndLiability
  | gpLpMutualConversionProcedure
  deriving DecidableEq, Repr

@[legal_model]
def art63ExtraClauses : LegalModel (List LPExtraClause) :=
  LegalModel.literal art63Source
    "有限合伙协议除须载明第 18 条十项事项外，还须载明本条六项专项事项。"
    "第 18 条基础条款完整性通过 `art18Compliant` 输入联核。"
    [.gpAndLpIdentitiesAndDomiciles, .managingPartnerQualificationAndSelection,
     .managingPartnerAuthorityAndBreachRemedy, .managingPartnerExpulsionAndReplacement,
     .lpAdmissionWithdrawalAndLiability, .gpLpMutualConversionProcedure]

@[legal_model]
def art63ExtraClauseTerms : LegalModel.EnumerationMapping art63ExtraClauses :=
  art63ExtraClauses.mapAtoms
    [("普通合伙人和有限合伙人的姓名或者名称、住所", .gpAndLpIdentitiesAndDomiciles),
     ("执行事务合伙人应具备的条件和选择程序", .managingPartnerQualificationAndSelection),
     ("执行事务合伙人权限与违约处理办法", .managingPartnerAuthorityAndBreachRemedy),
     ("执行事务合伙人的除名条件和更换程序", .managingPartnerExpulsionAndReplacement),
     ("有限合伙人入伙、退伙的条件、程序以及相关责任", .lpAdmissionWithdrawalAndLiability),
     ("有限合伙人和普通合伙人相互转变程序", .gpLpMutualConversionProcedure)]

@[legal_model]
def art63LPAgreementComplete :
    LegalModel (FactStatus → (LPExtraClause → FactStatus) → FactStatus) :=
  LegalModel.literal art63Source
    "有限合伙协议须同时满足第 18 条十项必备条款与本条六项额外载明事项。"
    "缺失载明事项不直接等同协议无效，依第 19 条第 3 款协商或依法补足。"
    (fun art18Compliant extraPresent =>
      art18Compliant.and (FactStatus.all (art63ExtraClauses.expected.map extraPresent)))
    (externalFacts := ["是否符合第 18 条载明要求", "本条六项专项事项在协议中的载明情况"])

theorem art63_complete_established_iff (a18 : FactStatus) (p : LPExtraClause → FactStatus) :
    art63LPAgreementComplete.expected a18 p = .established ↔
      a18 = .established ∧ ∀ c, p c = .established := by
  dsimp only [art63LPAgreementComplete, LegalModel.literal, art63ExtraClauses]
  rw [FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff]
  apply and_congr_right
  intro _
  constructor
  · intro h c
    cases c <;> exact h _ (by simp)
  · intro h s hs
    simp only [List.mem_map] at hs
    rcases hs with ⟨c, _, rfl⟩
    exact h c

theorem art63_complete_negated_iff (a18 : FactStatus) (p : LPExtraClause → FactStatus) :
    art63LPAgreementComplete.expected a18 p = .negated ↔
      a18 = .negated ∨ ∃ c, p c = .negated := by
  dsimp only [art63LPAgreementComplete, LegalModel.literal, art63ExtraClauses]
  simp only [List.map, FactStatus.all, fs_and_eq_negated_iff]
  constructor
  · intro h
    rcases h with h | h | h | h | h | h | h | h
    · exact Or.inl h
    · exact Or.inr ⟨.gpAndLpIdentitiesAndDomiciles, h⟩
    · exact Or.inr ⟨.managingPartnerQualificationAndSelection, h⟩
    · exact Or.inr ⟨.managingPartnerAuthorityAndBreachRemedy, h⟩
    · exact Or.inr ⟨.managingPartnerExpulsionAndReplacement, h⟩
    · exact Or.inr ⟨.lpAdmissionWithdrawalAndLiability, h⟩
    · exact Or.inr ⟨.gpLpMutualConversionProcedure, h⟩
    · cases h
  · intro h
    rcases h with h | ⟨c, hc⟩
    · exact Or.inl h
    · cases c <;> simp [hc]

/-! ## 第 64 条 · 有限合伙人出资形式许可与劳务出资绝对禁令 -/

@[legal_source]
def art64p1Source : LawSource.SourceText :=
  family.source .v2006 64 "1" "有限合伙人可以用货币、实物、知识产权、土地使用权或者其他财产权利作价出资。"

@[legal_source]
def art64p2Source : LawSource.SourceText :=
  family.source .v2006 64 "2" "有限合伙人不得以劳务出资。"

@[legal_model, legal_non_action]
inductive LPContributionForm where
  | money
  | goods
  | intellectualProperty
  | landUseRight
  | otherPropertyRight
  | labor
  deriving DecidableEq, Repr

@[legal_model]
def art64AllowedForms : LegalModel (List LPContributionForm) :=
  LegalModel.literal art64p1Source
    "有限合伙人仅限以货币、实物、知识产权、土地使用权或其他财产权利作价出资，排除劳务。"
    "普通合伙人出资形式（允许劳务出资）对照见第 16 条。"
    [.money, .goods, .intellectualProperty, .landUseRight, .otherPropertyRight]

@[legal_model]
def art64AllowedFormTerms : LegalModel.EnumerationMapping art64AllowedForms :=
  art64AllowedForms.mapAtoms
    [("货币", .money), ("实物", .goods), ("知识产权", .intellectualProperty),
     ("土地使用权", .landUseRight), ("其他财产权利", .otherPropertyRight)]

@[legal_model]
def art64ProhibitedForms : LegalModel (List LPContributionForm) :=
  LegalModel.literal art64p2Source
    "第 64 条第 2 款明文禁止有限合伙人以劳务出资。"
    "与第 64 条第 1 款五类财产性出资共同覆盖 LPContributionForm 全部构造子。"
    [.labor]

@[legal_model]
def art64ProhibitedFormTerms : LegalModel.EnumerationMapping art64ProhibitedForms :=
  art64ProhibitedForms.mapAtoms [("劳务", .labor)]

@[legal_model]
def art64ContributionPermitted : LegalModel (Option LPContributionForm → FactStatus) :=
  LegalModel.literal art64p1Source
    "有限合伙人五类财产性出资形式合法，劳务出资被绝对禁止，出资形式未核清时保持待定。"
    "非货币财产评估作价及权属移转仍依第 16 条第 2 款、第 17 条第 2 款核定。"
    (fun form? =>
      match form? with
      | none => .undetermined
      | some .labor => .negated
      | some _ => .established)
    (supporting := [.related art64p2Source "有限合伙人不得以劳务出资的强制禁令"])
    (externalFacts := ["有限合伙人拟采用的出资形式"])

theorem art64_full_iff (f? : Option LPContributionForm) :
    (art64ContributionPermitted.expected f? = .established ↔
      ∃ f, f? = some f ∧ f ≠ .labor) ∧
    (art64ContributionPermitted.expected f? = .negated ↔ f? = some .labor) ∧
    (art64ContributionPermitted.expected f? = .undetermined ↔ f? = none) := by
  cases f? with
  | none => simp [art64ContributionPermitted, LegalModel.literal]
  | some f => cases f <;> simp [art64ContributionPermitted, LegalModel.literal]

/-! ## 第 65 条 · 有限合伙人按期足额出资义务、补缴与违约责任 -/

@[legal_source]
def art65Source : LawSource.SourceText :=
  family.source .v2006 65 "1" "有限合伙人应当按照合伙协议的约定按期足额缴纳出资；未按期足额缴纳的，应当承担补缴义务，并对其他合伙人承担违约责任。"

@[legal_model]
structure Art65Outcome where
  contributionCompliant : FactStatus
  makeUpDutyAndBreachLiability : FactStatus
  shortfallFen : Nat
  deriving DecidableEq, Repr

/-- 第 65 条有限合伙人出资履行与补缴违约责任（金额单位：人民币分）：
- 仅当按期缴付（`timelyPaid = .established`）且 `agreedFen ≤ paidFen` 时合规；
- 若逾期缴付（`timelyPaid = .negated`）或未足额缴付（`paidFen < agreedFen`），触发补缴义务与对其他合伙人的违约责任；
- 缺口数额 `shortfallFen = agreedFen - paidFen`。 -/
@[legal_model]
def art65LPContributionDuty : LegalModel (FactStatus → Nat → Nat → Art65Outcome) :=
  LegalModel.literal art65Source
    "有限合伙人须按期且足额缴纳认缴出资；未按期或未足额的，负补缴义务并对其他合伙人承担违约责任。"
    "违约金具体数额依合伙协议第 18 条第（十）项约定核定。"
    (fun timelyPaid agreedFen paidFen =>
      let fullAmount := FactStatus.ofBool (decide (agreedFen ≤ paidFen))
      let compliant := timelyPaid.and fullAmount
      ⟨compliant, compliant.not, agreedFen - paidFen⟩)
    (externalFacts := ["是否按协议约定期限缴纳", "认缴出资额（分）与实际缴付额（分）"])

theorem art65_full_iff (t : FactStatus) (agreed paid : Nat) :
    let res := art65LPContributionDuty.expected t agreed paid
    (res.contributionCompliant = .established ↔ t = .established ∧ agreed ≤ paid) ∧
    (res.contributionCompliant = .negated ↔ t = .negated ∨ paid < agreed) ∧
    (res.makeUpDutyAndBreachLiability = .established ↔ t = .negated ∨ paid < agreed) ∧
    (res.makeUpDutyAndBreachLiability = .negated ↔ t = .established ∧ agreed ≤ paid) ∧
    (res.shortfallFen = agreed - paid) ∧
    (0 < res.shortfallFen ↔ paid < agreed) := by
  dsimp only [art65LPContributionDuty, LegalModel.literal]
  cases t <;> by_cases h : agreed ≤ paid <;>
    simp [h, FactStatus.ofBool, FactStatus.and, FactStatus.not] <;> omega

/-! ## 第 66 条 · 有限合伙人姓名/名称及认缴出资额登记义务 -/

@[legal_source]
def art66Source : LawSource.SourceText :=
  family.source .v2006 66 "1" "有限合伙企业登记事项中应当载明有限合伙人的姓名或者名称及认缴的出资数额。"

@[legal_model]
def art66RegistrationRecordCompliant : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art66Source
    "有限合伙企业登记事项须同时载明有限合伙人的姓名或名称以及认缴出资数额。"
    "未按规定办理登记或变更登记的责任另见第 13、95 条。"
    (fun lpIdentityRecorded lpSubscribedAmountRecorded =>
      lpIdentityRecorded.and lpSubscribedAmountRecorded)
    (externalFacts := ["登记事项是否载明有限合伙人姓名或名称", "登记事项是否载明有限合伙人认缴出资数额"])

theorem art66_established_iff (i a : FactStatus) :
    art66RegistrationRecordCompliant.expected i a = .established ↔
      i = .established ∧ a = .established := by
  cases i <;> cases a <;> decide

theorem art66_negated_iff (i a : FactStatus) :
    art66RegistrationRecordCompliant.expected i a = .negated ↔
      i = .negated ∨ a = .negated := by
  cases i <;> cases a <;> decide

/-! ## 第 67 条 · 有限合伙由普通合伙人执行事务及报酬约定权 -/

@[legal_source]
def art67Source : LawSource.SourceText :=
  family.source .v2006 67 "1" "有限合伙企业由普通合伙人执行合伙事务。执行事务合伙人可以要求在合伙协议中确定执行事务的报酬及报酬提取方式。"

@[legal_model]
structure Art67Outcome where
  eligibleToExecuteAffairs : FactStatus
  mayRequestRemunerationClause : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art67LPExecutionAuthority : LegalModel (FactStatus → FactStatus → Art67Outcome) :=
  LegalModel.literal art67Source
    "有限合伙企业只能由普通合伙人执行事务；担任执行事务合伙人的普通合伙人有权要求在合伙协议中确定报酬及提取方式。"
    "多个普通合伙人时具体委任程序依合伙协议第 63 条第（二）项核定。"
    (fun isGeneralPartner isDesignatedManager =>
      ⟨isGeneralPartner, isGeneralPartner.and isDesignatedManager⟩)
    (externalFacts := ["该合伙人是否为普通合伙人", "该普通合伙人是否为执行事务合伙人"])

theorem art67_full_iff (gp mgr : FactStatus) :
    let res := art67LPExecutionAuthority.expected gp mgr
    (res.eligibleToExecuteAffairs = gp) ∧
    (res.mayRequestRemunerationClause = .established ↔
      gp = .established ∧ mgr = .established) ∧
    (res.mayRequestRemunerationClause = .negated ↔
      gp = .negated ∨ mgr = .negated) := by
  cases gp <;> cases mgr <;>
    simp [art67LPExecutionAuthority, LegalModel.literal, FactStatus.and]

/-! ## 第 68 条 · 有限合伙人不得执行事务与八项法定安全港清单 -/

@[legal_source]
def art68p1Source : LawSource.SourceText :=
  family.source .v2006 68 "1" "有限合伙人不执行合伙事务，不得对外代表有限合伙企业。"

@[legal_source]
def art68p2Source : LawSource.SourceText :=
  family.source .v2006 68 "2" "有限合伙人的下列行为，不视为执行合伙事务：\n（一）参与决定普通合伙人入伙、退伙；\n（二）对企业的经营管理提出建议；\n（三）参与选择承办有限合伙企业审计业务的会计师事务所；\n（四）获取经审计的有限合伙企业财务会计报告；\n（五）对涉及自身利益的情况，查阅有限合伙企业财务会计账簿等财务资料；\n（六）在有限合伙企业中的利益受到侵害时，向有责任的合伙人主张权利或者提起诉讼；\n（七）执行事务合伙人怠于行使权利时，督促其行使权利或者为了本企业的利益以自己的名义提起诉讼；\n（八）依法为本企业提供担保。"

@[legal_model, legal_non_action]
inductive LPSafeHarborAct where
  | decideGPAdmissionWithdrawal
  | adviseManagement
  | selectAuditFirm
  | obtainAuditedFinancialReport
  | inspectAccountsForOwnInterest
  | claimOrSueForHarmedInterest
  | urgeOrDerivativeSuitOnManagerInaction
  | provideLawfulGuaranteeForFirm
  deriving DecidableEq, Repr

@[legal_auxiliary "第 68 条行为分流函数的输入包装分类，八项法定安全港由 art68SafeHarborTerms 绑定"]
inductive LPConductKind where
  | safeHarbor (act : LPSafeHarborAct)
  | externalRepresentationOrManagement
  deriving DecidableEq, Repr

@[legal_model]
def art68SafeHarborActs : LegalModel (List LPSafeHarborAct) :=
  LegalModel.literal art68p2Source
    "第 68 条第 2 款明确列举八项有限合伙人行为不视为执行合伙事务。"
    "第（五）项查阅权以“涉及自身利益”为前提，第（七）项代表诉讼以“执行事务合伙人怠于行使权利”为前提。"
    [.decideGPAdmissionWithdrawal, .adviseManagement, .selectAuditFirm,
     .obtainAuditedFinancialReport, .inspectAccountsForOwnInterest,
     .claimOrSueForHarmedInterest, .urgeOrDerivativeSuitOnManagerInaction,
     .provideLawfulGuaranteeForFirm]

@[legal_model]
def art68SafeHarborTerms : LegalModel.EnumerationMapping art68SafeHarborActs :=
  art68SafeHarborActs.mapAtoms
    [("参与决定普通合伙人入伙、退伙", .decideGPAdmissionWithdrawal),
     ("对企业的经营管理提出建议", .adviseManagement),
     ("参与选择承办有限合伙企业审计业务的会计师事务所", .selectAuditFirm),
     ("获取经审计的有限合伙企业财务会计报告", .obtainAuditedFinancialReport),
     ("对涉及自身利益的情况，查阅有限合伙企业财务会计账簿等财务资料", .inspectAccountsForOwnInterest),
     ("在有限合伙企业中的利益受到侵害时，向有责任的合伙人主张权利或者提起诉讼", .claimOrSueForHarmedInterest),
     ("执行事务合伙人怠于行使权利时，督促其行使权利或者为了本企业的利益以自己的名义提起诉讼", .urgeOrDerivativeSuitOnManagerInaction),
     ("依法为本企业提供担保", .provideLawfulGuaranteeForFirm)]

@[legal_model]
structure Art68Outcome where
  deemedExecutingAffairs : FactStatus
  prohibitedForLP : FactStatus
  deriving DecidableEq, Repr

/-- 第 68 条有限合伙人行为分类与安全港核验：
- 八项安全港行为中，第（五）项另须核验 `involvesOwnInterest`，第（七）项另须核验 `managerNeglectedRight`，
  第（八）项另须核验 `guaranteeLawful`；满足法定前提的安全港行为明确不视为执行合伙事务；
- 超出安全港对外代表企业或执行合伙事务的，受第 68 条第 1 款禁止（违规后果见第 76 条）。 -/
@[legal_model]
def art68LPConductCheck :
    LegalModel (Option LPConductKind → FactStatus → FactStatus → FactStatus → Art68Outcome) :=
  LegalModel.literal art68p1Source
    "有限合伙人不得执行合伙事务或对外代表企业；但符合法定前提的八项安全港行为明确不视为执行合伙事务。"
    "未核清具体行为类别或安全港附加前提时保持待定，不默认为越权。"
    (fun conduct? involvesOwnInterest managerNeglectedRight guaranteeLawful =>
      match conduct? with
      | none => ⟨.undetermined, .undetermined⟩
      | some .externalRepresentationOrManagement => ⟨.established, .established⟩
      | some (.safeHarbor act) =>
        let prereq := match act with
          | .inspectAccountsForOwnInterest => involvesOwnInterest
          | .urgeOrDerivativeSuitOnManagerInaction => managerNeglectedRight
          | .provideLawfulGuaranteeForFirm => guaranteeLawful
          | _ => .established
        ⟨prereq.not, prereq.not⟩)
    (supporting := [.related art68p2Source "八项不视为执行合伙事务的法定安全港行为"])
    (externalFacts := ["有限合伙人行为类别", "是否涉及自身利益（第 5 项）", "执行事务合伙人是否怠于行使权利（第 7 项）", "担保是否依法提供（第 8 项）"])

theorem art68_full_iff (c? : Option LPConductKind) (own negl lawg : FactStatus) :
    let res := art68LPConductCheck.expected c? own negl lawg
    (res.deemedExecutingAffairs = res.prohibitedForLP) ∧
    (res.prohibitedForLP = .established ↔
      c? = some .externalRepresentationOrManagement ∨
      (c? = some (.safeHarbor .inspectAccountsForOwnInterest) ∧ own = .negated) ∨
      (c? = some (.safeHarbor .urgeOrDerivativeSuitOnManagerInaction) ∧ negl = .negated) ∨
      (c? = some (.safeHarbor .provideLawfulGuaranteeForFirm) ∧ lawg = .negated)) ∧
    (res.prohibitedForLP = .negated ↔
      c? = some (.safeHarbor .decideGPAdmissionWithdrawal) ∨
      c? = some (.safeHarbor .adviseManagement) ∨
      c? = some (.safeHarbor .selectAuditFirm) ∨
      c? = some (.safeHarbor .obtainAuditedFinancialReport) ∨
      c? = some (.safeHarbor .claimOrSueForHarmedInterest) ∨
      (c? = some (.safeHarbor .inspectAccountsForOwnInterest) ∧ own = .established) ∨
      (c? = some (.safeHarbor .urgeOrDerivativeSuitOnManagerInaction) ∧ negl = .established) ∨
      (c? = some (.safeHarbor .provideLawfulGuaranteeForFirm) ∧ lawg = .established)) := by
  cases c? with
  | none =>
    simp [art68LPConductCheck, LegalModel.literal]
  | some c =>
    cases c with
    | externalRepresentationOrManagement =>
      simp [art68LPConductCheck, LegalModel.literal]
    | safeHarbor act =>
      cases act <;> cases own <;> cases negl <;> cases lawg <;>
        simp [art68LPConductCheck, LegalModel.literal, FactStatus.not]

/-! ## 第 75 条 · 有限合伙单角色退化：仅剩有限合伙人解散 vs 仅剩普通合伙人转型 -/

@[legal_source]
def art75Source : LawSource.SourceText :=
  family.source .v2006 75 "1" "有限合伙企业仅剩有限合伙人的，应当解散；有限合伙企业仅剩普通合伙人的，转为普通合伙企业。"

@[legal_auxiliary "第 75 条单角色退化函数的输出状态分类，实质判断由 art75RoleTransition 绑定"]
inductive Art75CompositionTransition where
  | remainsLimitedPartnership
  | mustDissolveOnlyLPsLeft
  | convertsToGeneralPartnership
  | noPartnersRemaining
  deriving DecidableEq, Repr

@[legal_model]
def art75RoleTransition : LegalModel (Nat → Nat → Art75CompositionTransition) :=
  LegalModel.literal art75Source
    "有限合伙企业同时保有普通与有限合伙人时维持有限合伙形态；仅剩有限合伙人应当解散；仅剩普通合伙人转为普通合伙企业；无合伙人剩余另触发解散。"
    "仅剩普通合伙人但仅余 1 人且满 30 天时，仍须联动核查第 85 条第（四）项法定人数不足解散事由。"
    (fun gpCount lpCount =>
      match gpCount, lpCount with
      | 0, 0 => .noPartnersRemaining
      | 0, _ + 1 => .mustDissolveOnlyLPsLeft
      | _ + 1, 0 => .convertsToGeneralPartnership
      | _ + 1, _ + 1 => .remainsLimitedPartnership)
    (externalFacts := ["剩余普通合伙人人数", "剩余有限合伙人人数"])

theorem art75_full_characterization (g l : Nat) :
    (art75RoleTransition.expected g l = .noPartnersRemaining ↔ g = 0 ∧ l = 0) ∧
    (art75RoleTransition.expected g l = .mustDissolveOnlyLPsLeft ↔ g = 0 ∧ 0 < l) ∧
    (art75RoleTransition.expected g l = .convertsToGeneralPartnership ↔ 0 < g ∧ l = 0) ∧
    (art75RoleTransition.expected g l = .remainsLimitedPartnership ↔ 0 < g ∧ 0 < l) := by
  cases g <;> cases l <;> simp [art75RoleTransition, LegalModel.literal]

/-! ## 第 76 条 · 表见普通合伙人责任与有限合伙人未经授权交易赔偿责任 -/

@[legal_source]
def art76p1Source : LawSource.SourceText :=
  family.source .v2006 76 "1" "第三人有理由相信有限合伙人为普通合伙人并与其交易的，该有限合伙人对该笔交易承担与普通合伙人同样的责任。"

@[legal_source]
def art76p2Source : LawSource.SourceText :=
  family.source .v2006 76 "2" "有限合伙人未经授权以有限合伙企业名义与他人进行交易，给有限合伙企业或者其他合伙人造成损失的，该有限合伙人应当承担赔偿责任。"

@[legal_model]
structure Art76Input where
  thirdPartyReasonablyBelievedGP : FactStatus
  transactedWithLP : FactStatus
  actedWithoutAuthorizationInFirmName : FactStatus
  causedLossToFirmOrOtherPartners : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art76Outcome where
  apparentGPUnlimitedLiabilityForTx : FactStatus
  unauthorizedTradeCompensationLiable : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
def art76ApparentGPAndUnauthorizedTrade : LegalModel (Art76Input → Art76Outcome) :=
  LegalModel.literal art76p1Source
    "第三人有理由相信有限合伙人为普通合伙人并与其交易的，该有限合伙人对该笔交易承担与普通合伙人同样的无限连带责任；未经授权以企业名义交易造成企业或其他合伙人损失的，承担赔偿责任。"
    "两款要件各自独立：第 1 款限该笔交易对外担责，第 2 款系对内损害赔偿责任。"
    (fun x =>
      ⟨x.thirdPartyReasonablyBelievedGP.and x.transactedWithLP,
       x.actedWithoutAuthorizationInFirmName.and x.causedLossToFirmOrOtherPartners⟩)
    (supporting := [.related art76p2Source "有限合伙人未经授权以企业名义交易致损的赔偿责任"])
    (externalFacts := ["第三人是否有理由相信其为普通合伙人", "是否与该有限合伙人达成该笔交易", "是否未经授权以企业名义交易", "是否给企业或其他合伙人造成损失"])

theorem art76_full_iff (x : Art76Input) :
    let res := art76ApparentGPAndUnauthorizedTrade.expected x
    (res.apparentGPUnlimitedLiabilityForTx = .established ↔
      x.thirdPartyReasonablyBelievedGP = .established ∧ x.transactedWithLP = .established) ∧
    (res.apparentGPUnlimitedLiabilityForTx = .negated ↔
      x.thirdPartyReasonablyBelievedGP = .negated ∨ x.transactedWithLP = .negated) ∧
    (res.unauthorizedTradeCompensationLiable = .established ↔
      x.actedWithoutAuthorizationInFirmName = .established ∧ x.causedLossToFirmOrOtherPartners = .established) ∧
    (res.unauthorizedTradeCompensationLiable = .negated ↔
      x.actedWithoutAuthorizationInFirmName = .negated ∨ x.causedLossToFirmOrOtherPartners = .negated) := by
  rcases x with ⟨b, t, u, l⟩
  cases b <;> cases t <;> cases u <;> cases l <;>
    simp [art76ApparentGPAndUnauthorizedTrade, LegalModel.literal, FactStatus.and]

/-! ## 第 77 条 · 新入伙有限合伙人对入伙前债务以认缴出资额为限担责 -/

@[legal_source]
def art77Source : LawSource.SourceText :=
  family.source .v2006 77 "1" "新入伙的有限合伙人对入伙前有限合伙企业的债务，以其认缴的出资额为限承担责任。"

@[legal_model]
structure Art77LiabilityResult where
  applies : FactStatus
  liabilityCapFen : Nat
  deriving DecidableEq, Repr

@[legal_model]
def art77NewLPPreAdmissionLiability : LegalModel (FactStatus → FactStatus → Nat → Nat → Art77LiabilityResult) :=
  LegalModel.literal art77Source
    "新入伙有限合伙人对入伙前有限合伙企业债务，仅以其认缴出资额（分）为限承担责任（与第 44 条新入伙普通合伙人无限连带责任严格区分）。"
    "若该新入伙有限合伙人此后转为普通合伙人，另适用第 83 条溯及承担无限连带责任。"
    (fun admittedAsLP debtPreAdmission debtFen subscribedFen =>
      let app := admittedAsLP.and debtPreAdmission
      let cap := match app with
        | .established => min debtFen subscribedFen
        | _ => 0
      ⟨app, cap⟩)
    (externalFacts := ["是否依法作为有限合伙人新入伙", "债务是否发生于入伙前", "债务额与认缴出资额（分）"])

theorem art77_full_iff (a p : FactStatus) (debt sub : Nat) :
    let res := art77NewLPPreAdmissionLiability.expected a p debt sub
    (res.applies = .established ↔ a = .established ∧ p = .established) ∧
    (res.applies = .negated ↔ a = .negated ∨ p = .negated) ∧
    (a = .established ∧ p = .established → res.liabilityCapFen = min debt sub ∧
      res.liabilityCapFen ≤ debt ∧ res.liabilityCapFen ≤ sub) ∧
    (¬ (a = .established ∧ p = .established) → res.liabilityCapFen = 0) := by
  dsimp only [art77NewLPPreAdmissionLiability, LegalModel.literal]
  cases a <;> cases p <;> simp [FactStatus.and, Nat.min_le_left, Nat.min_le_right]

/-! ## 第 79 条与第 80 条 · 有限合伙人丧失民事行为能力不退伙与死亡/终止直接继承资格 -/

@[legal_source]
def art79Source : LawSource.SourceText :=
  family.source .v2006 79 "1" "作为有限合伙人的自然人在有限合伙企业存续期间丧失民事行为能力的，其他合伙人不得因此要求其退伙。"

@[legal_model]
def art79WithdrawalDemandBarred : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art79Source
    "自然人有限合伙人在存续期间丧失民事行为能力的，其他合伙人绝对不得以此为由要求其退伙（对照第 48 条第 2 款普通合伙人须一致同意转有限合伙否则退伙）。"
    "若同时存在第 78 条所列其他当然退伙事由，仍依第 78 条另行核查。"
    (fun isNaturalPersonLP duringExistence lostCivilCapacity =>
      isNaturalPersonLP.and (duringExistence.and lostCivilCapacity))
    (externalFacts := ["是否为自然人有限合伙人", "是否处于企业存续期间", "是否丧失民事行为能力"])

theorem art79_established_iff (n e l : FactStatus) :
    art79WithdrawalDemandBarred.expected n e l = .established ↔
      n = .established ∧ e = .established ∧ l = .established := by
  cases n <;> cases e <;> cases l <;> decide

theorem art79_negated_iff (n e l : FactStatus) :
    art79WithdrawalDemandBarred.expected n e l = .negated ↔
      n = .negated ∨ e = .negated ∨ l = .negated := by
  cases n <;> cases e <;> cases l <;> decide

@[legal_source]
def art80Source : LawSource.SourceText :=
  family.source .v2006 80 "1" "作为有限合伙人的自然人死亡、被依法宣告死亡或者作为有限合伙人的法人及其他组织终止时，其继承人或者权利承受人可以依法取得该有限合伙人在有限合伙企业中的资格。"

@[legal_model]
def art80HeirOrSuccessorMayAcquireLPStatus :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal art80Source
    "自然人有限合伙人死亡/宣告死亡或法人/其他组织有限合伙人终止时，其合法继承人或权利承受人可直接依法取得有限合伙人资格，无需第 50 条所述全体合伙人一致同意。"
    "继承人或权利承受人放弃取得资格及财产份额结算事宜另按协议及第 51、52 条核定。"
    (fun naturalLPDeceasedOrDeclared orgLPTerminated isLawfulHeirOrSuccessor =>
      (naturalLPDeceasedOrDeclared.or orgLPTerminated).and isLawfulHeirOrSuccessor)
    (externalFacts := ["自然人有限合伙人是否死亡或宣告死亡", "法人或其他组织有限合伙人是否终止", "主张者是否为合法继承人或权利承受人"])

theorem art80_established_iff (d t s : FactStatus) :
    art80HeirOrSuccessorMayAcquireLPStatus.expected d t s = .established ↔
      (d = .established ∨ t = .established) ∧ s = .established := by
  cases d <;> cases t <;> cases s <;> decide

theorem art80_negated_iff (d t s : FactStatus) :
    art80HeirOrSuccessorMayAcquireLPStatus.expected d t s = .negated ↔
      (d = .negated ∧ t = .negated) ∨ s = .negated := by
  cases d <;> cases t <;> cases s <;> decide

/-! ## 第 81 条 · 退伙有限合伙人责任封顶及未实缴认缴出资多解释分歧（`interpretiveGap`） -/

@[legal_source]
def art81Source : LawSource.SourceText :=
  family.source .v2006 81 "1" "有限合伙人退伙后，对基于其退伙前的原因发生的有限合伙企业债务，以其退伙时从有限合伙企业中取回的财产承担责任。"

/-- 第 81 条在退伙有限合伙人同时存在“未实缴认缴出资”时的两种解释口径（供法学复核）：
- `.literalRetrievedOnly`（严格文义读法）：仅以退伙时实际取回财产 `retrievedFen` 为限担责；
- `.retrievedPlusUnpaidSubscribed`（体系债权人保护读法，联结第 2 条第 3 款与第 65 条）：
  以取回财产与尚未实缴的认缴出资之和 `retrievedFen + unpaidSubscribedFen` 为限担责。 -/
@[legal_model, legal_non_action]
inductive Art81CapReading where
  | literalRetrievedOnly
  | retrievedPlusUnpaidSubscribed
  deriving DecidableEq, Repr

@[legal_model]
def art81CapReadings : LegalModel (List Art81CapReading) :=
  LegalModel.literal art81Source
    "对第 81 条“以其退伙时从有限合伙企业中取回的财产承担责任”并列呈现严格文义与体系债权人保护两读法。"
    "两读法仅并列呈现供法学复核，不预设权威排序。"
    [.literalRetrievedOnly, .retrievedPlusUnpaidSubscribed]

@[legal_model]
def art81CapReadingTerms : LegalModel.EnumerationMapping art81CapReadings :=
  art81CapReadings.mapSingle "以其退伙时从有限合伙企业中取回的财产承担责任"

@[legal_model]
structure Art81Input where
  withdrawnAsLP : FactStatus
  debtBasedOnPreWithdrawalCause : FactStatus
  debtFen : Nat
  retrievedPropertyFen : Nat
  unpaidSubscribedFen : Nat
  deriving DecidableEq, Repr

@[legal_model]
structure Art81Outcome where
  applies : FactStatus
  liabilityCapFen : Nat
  deriving DecidableEq, Repr

@[legal_model]
def art81WithdrawingLPLiability : LegalModel (Art81CapReading → Art81Input → Art81Outcome) :=
  LegalModel.literal art81Source
    "有限合伙人退伙后对基于退伙前原因发生的债务，严格文义以退伙时取回财产为限担责；若存在未实缴认缴出资，体系读法将其纳入债权人追索上限。两种口径并列呈现，不预选其一。"
    "待法学复核的解释空白（interpretiveGap）：第 81 条原文未明示退伙时零取回但尚欠认缴出资情形下未实缴出资是否豁免。"
    (fun reading x =>
      let app := x.withdrawnAsLP.and x.debtBasedOnPreWithdrawalCause
      let baseCap := match reading with
        | .literalRetrievedOnly => x.retrievedPropertyFen
        | .retrievedPlusUnpaidSubscribed => x.retrievedPropertyFen + x.unpaidSubscribedFen
      let cap := match app with
        | .established => min x.debtFen baseCap
        | _ => 0
      ⟨app, cap⟩)
    (externalFacts := ["是否已作为有限合伙人退伙", "债务是否基于退伙前原因发生", "债务额、退伙取回财产额及未实缴认缴出资额（分）"])

/-- 第 81 条退伙有限合伙人责任封顶双候选解释对（严格文义 × 体系债权人保护，均标为 `unverified` 待法学复核）。 -/
@[legal_model]
def art81CapDualCandidates :
    LegalModel (Candidate (Nat × Nat × Nat) × Candidate (Nat × Nat × Nat)) :=
  LegalModel.literal art81Source
    "第 81 条并列呈现严格文义读法（仅以退伙时取回财产为限）与体系债权人保护读法（取回财产加计未实缴认缴出资）。"
    "两候选解释均标为 unverified 供法学复核，不预设权威效力。"
    ({ id := "cn_03_012_art81_literal_retrieved_only"
       provisionId := "cn_03_012:81:1"
       methods := [.literal]
       basis := { kind := .statutoryText, sourceTitle := "中华人民共和国合伙企业法第81条" }
       status := .unverified
       applies := fun _ => True
       holds := fun (debt, retrieved, unpaid) =>
         (art81WithdrawingLPLiability.expected .literalRetrievedOnly
           ⟨.established, .established, debt, retrieved, unpaid⟩).liabilityCapFen = debt },
     { id := "cn_03_012_art81_retrieved_plus_unpaid"
       provisionId := "cn_03_012:81:1"
       methods := [.systematic, .purposive]
       basis := { kind := .doctrinalOpinion, sourceTitle := "合伙企业法第81条与第2条第3款、第65条体系解释" }
       status := .unverified
       applies := fun _ => True
       holds := fun (debt, retrieved, unpaid) =>
         (art81WithdrawingLPLiability.expected .retrievedPlusUnpaidSubscribed
           ⟨.established, .established, debt, retrieved, unpaid⟩).liabilityCapFen = debt })

theorem art81_full_iff (r : Art81CapReading) (x : Art81Input) :
    let res := art81WithdrawingLPLiability.expected r x
    (res.applies = .established ↔
      x.withdrawnAsLP = .established ∧ x.debtBasedOnPreWithdrawalCause = .established) ∧
    (res.applies = .negated ↔
      x.withdrawnAsLP = .negated ∨ x.debtBasedOnPreWithdrawalCause = .negated) ∧
    (x.withdrawnAsLP = .established ∧ x.debtBasedOnPreWithdrawalCause = .established →
      res.liabilityCapFen = match r with
        | .literalRetrievedOnly => min x.debtFen x.retrievedPropertyFen
        | .retrievedPlusUnpaidSubscribed => min x.debtFen (x.retrievedPropertyFen + x.unpaidSubscribedFen)) ∧
    (¬ (x.withdrawnAsLP = .established ∧ x.debtBasedOnPreWithdrawalCause = .established) →
      res.liabilityCapFen = 0) := by
  rcases x with ⟨w, p, d, ret, unp⟩
  cases r <;> cases w <;> cases p <;>
    simp [art81WithdrawingLPLiability, LegalModel.literal, FactStatus.and]

/-- 全称精确刻画第 81 条两读法的责任上限分歧域：
当且仅当退伙取回财产严格小于债务额且存在正的未实缴认缴出资时，两种解释给出严格不同的法定责任上限。 -/
theorem art81_readings_cap_strictly_disagree_iff (debt retrieved unpaid : Nat) :
    (art81WithdrawingLPLiability.expected .literalRetrievedOnly
        ⟨.established, .established, debt, retrieved, unpaid⟩).liabilityCapFen <
      (art81WithdrawingLPLiability.expected .retrievedPlusUnpaidSubscribed
        ⟨.established, .established, debt, retrieved, unpaid⟩).liabilityCapFen ↔
      retrieved < debt ∧ 0 < unpaid := by
  dsimp only [art81WithdrawingLPLiability, LegalModel.literal, FactStatus.and]
  omega

/-- 全称精确刻画第 81 条两候选解释对“是否足额覆盖该笔债务”的精确分歧域：
当且仅当 `retrieved < debt ≤ retrieved + unpaid` 时，体系读法支持全额清偿而文义读法拒绝全额清偿。 -/
theorem art81_full_coverage_candidates_disagree_iff (debt retrieved unpaid : Nat) :
    (art81CapDualCandidates.expected.2.holds (debt, retrieved, unpaid) ∧
      ¬ art81CapDualCandidates.expected.1.holds (debt, retrieved, unpaid)) ↔
      retrieved < debt ∧ debt ≤ retrieved + unpaid := by
  dsimp only [art81CapDualCandidates, art81WithdrawingLPLiability, LegalModel.literal, FactStatus.and]
  omega

/-! ## 第 82、83、84 条 · 普通合伙人与有限合伙人相互转变及转换前债务无限连带对称性 -/

@[legal_source]
def art82Source : LawSource.SourceText :=
  family.source .v2006 82 "1" "除合伙协议另有约定外，普通合伙人转变为有限合伙人，或者有限合伙人转变为普通合伙人，应当经全体合伙人一致同意。"

@[legal_source]
def art83Source : LawSource.SourceText :=
  family.source .v2006 83 "1" "有限合伙人转变为普通合伙人的，对其作为有限合伙人期间有限合伙企业发生的债务承担无限连带责任。"

@[legal_source]
def art84Source : LawSource.SourceText :=
  family.source .v2006 84 "1" "普通合伙人转变为有限合伙人的，对其作为普通合伙人期间合伙企业发生的债务承担无限连带责任。"

@[legal_model, legal_non_action]
inductive RoleConversionDirection where
  | gpToLp
  | lpToGp
  deriving DecidableEq, Repr

@[legal_model]
def art82ConversionDirections : LegalModel (List RoleConversionDirection) :=
  LegalModel.literal art82Source
    "第 82 条涵盖普通合伙人转变为有限合伙人及有限合伙人转变为普通合伙人两种转变方向。"
    "两方向转换前债务无限连带责任分别见第 84 条与第 83 条。"
    [.gpToLp, .lpToGp]

@[legal_model]
def art82ConversionDirectionTerms : LegalModel.EnumerationMapping art82ConversionDirections :=
  art82ConversionDirections.mapAtoms
    [("普通合伙人转变为有限合伙人", .gpToLp), ("有限合伙人转变为普通合伙人", .lpToGp)]

@[legal_model]
structure Art82To84Input where
  direction : RoleConversionDirection
  agreementVariesRule : FactStatus
  agreedRuleMet : FactStatus
  unanimousConsent : FactStatus
  debtOccurredBeforeConversion : FactStatus
  deriving DecidableEq, Repr

@[legal_model]
structure Art82To84Outcome where
  conversionAuthorized : FactStatus
  preConversionDebtUnlimitedJointLiability : FactStatus
  deriving DecidableEq, Repr

/-- 第 82 至 84 条身份转换授权与转换前债务无限连带责任：
- 授权（第 82 条）：合伙协议另有约定的从约定，无另约须全体合伙人一致同意；
- 责任（第 83、84 条）：无论 LP→GP（第 83 条）还是 GP→LP（第 84 条），只要合法完成转换，
  该合伙人对转换前期间企业发生的债务均承担无限连带责任（双向对称的债权人强保护结构）。 -/
@[legal_model]
def art82To84RoleConversion : LegalModel (Art82To84Input → Art82To84Outcome) :=
  LegalModel.literal art82Source
    "普通与有限合伙人相互转变除协议另有约定外须经全体合伙人一致同意；无论何种方向转变，转换人对转换前期间企业发生的债务均承担无限连带责任。"
    "若普通合伙人转变后导致有限合伙企业无剩余普通合伙人，还须联动第 75 条（应当解散）。"
    (fun x =>
      let auth := fs_if x.agreementVariesRule x.agreedRuleMet x.unanimousConsent
      let preUnlimited := auth.and x.debtOccurredBeforeConversion
      ⟨auth, preUnlimited⟩)
    (supporting :=
      [.related art83Source "有限合伙人转为普通合伙人对其作有限合伙人期间债务溯及承担无限连带责任",
       .related art84Source "普通合伙人转为有限合伙人对其作普通合伙人期间债务继续承担无限连带责任"])
    (externalFacts := ["身份转变方向（GP→LP 或 LP→GP）", "协议是否另有约定及满足情况", "全体合伙人是否一致同意", "涉案债务是否发生于转换前期间"])

theorem art82_to_84_full_iff (x : Art82To84Input) :
    let res := art82To84RoleConversion.expected x
    (res.conversionAuthorized = .established ↔
      (x.agreementVariesRule = .established ∧ x.agreedRuleMet = .established) ∨
      (x.agreementVariesRule = .negated ∧ x.unanimousConsent = .established)) ∧
    (res.conversionAuthorized = .negated ↔
      (x.agreementVariesRule = .established ∧ x.agreedRuleMet = .negated) ∨
      (x.agreementVariesRule = .negated ∧ x.unanimousConsent = .negated)) ∧
    (res.preConversionDebtUnlimitedJointLiability = .established ↔
      res.conversionAuthorized = .established ∧ x.debtOccurredBeforeConversion = .established) ∧
    (res.preConversionDebtUnlimitedJointLiability = .negated ↔
      res.conversionAuthorized = .negated ∨ x.debtOccurredBeforeConversion = .negated) := by
  rcases x with ⟨dir, v, a, u, d⟩
  cases dir <;> cases v <;> cases a <;> cases u <;> cases d <;>
    simp [art82To84RoleConversion, LegalModel.literal, fs_if, FactStatus.and]

/-- 第 82 条专项：合伙人身份相互转变的协议另约或全体一致同意授权条件。 -/
theorem art82_conversion_authorization_iff (dir : RoleConversionDirection) (v a u d : FactStatus) :
    let res := art82To84RoleConversion.expected ⟨dir, v, a, u, d⟩
    (res.conversionAuthorized = .established ↔
      (v = .established ∧ a = .established) ∨ (v = .negated ∧ u = .established)) ∧
    (res.conversionAuthorized = .negated ↔
      (v = .established ∧ a = .negated) ∨ (v = .negated ∧ u = .negated)) := by
  exact ⟨(art82_to_84_full_iff ⟨dir, v, a, u, d⟩).1, (art82_to_84_full_iff ⟨dir, v, a, u, d⟩).2.1⟩

/-- 第 83 条专项：有限合伙人转变为普通合伙人对其作有限合伙人期间企业债务的溯及无限连带责任。 -/
theorem art83_lp_to_gp_unlimited_liability_iff (v a u d : FactStatus) :
    let res := art82To84RoleConversion.expected ⟨.lpToGp, v, a, u, d⟩
    (res.preConversionDebtUnlimitedJointLiability = .established ↔
      res.conversionAuthorized = .established ∧ d = .established) ∧
    (res.preConversionDebtUnlimitedJointLiability = .negated ↔
      res.conversionAuthorized = .negated ∨ d = .negated) := by
  exact ⟨(art82_to_84_full_iff ⟨.lpToGp, v, a, u, d⟩).2.2.1,
    (art82_to_84_full_iff ⟨.lpToGp, v, a, u, d⟩).2.2.2⟩

/-- 第 84 条专项：普通合伙人转变为有限合伙人对其作普通合伙人期间企业债务的继续无限连带责任。 -/
theorem art84_gp_to_lp_unlimited_liability_iff (v a u d : FactStatus) :
    let res := art82To84RoleConversion.expected ⟨.gpToLp, v, a, u, d⟩
    (res.preConversionDebtUnlimitedJointLiability = .established ↔
      res.conversionAuthorized = .established ∧ d = .established) ∧
    (res.preConversionDebtUnlimitedJointLiability = .negated ↔
      res.conversionAuthorized = .negated ∨ d = .negated) := by
  exact ⟨(art82_to_84_full_iff ⟨.gpToLp, v, a, u, d⟩).2.2.1,
    (art82_to_84_full_iff ⟨.gpToLp, v, a, u, d⟩).2.2.2⟩

/-- 证明第 83 条（LP→GP）与第 84 条（GP→LP）在转换前债务无限连带责任上具有完全方向对称性。 -/
theorem art83_art84_conversion_direction_symmetry (v a u d : FactStatus) :
    art82To84RoleConversion.expected ⟨.gpToLp, v, a, u, d⟩ =
      art82To84RoleConversion.expected ⟨.lpToGp, v, a, u, d⟩ := by
  rfl

end CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.LimitedPartnership
