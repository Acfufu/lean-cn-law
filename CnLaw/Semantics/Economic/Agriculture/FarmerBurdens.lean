import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 《中华人民共和国农业法》农民权益保护、违法负担、筹资筹劳与法律责任

## 法源版本与适用边界
- **正式法名**：《中华人民共和国农业法》（全国法律目录编号 `cn_05_015`）。
- **已建模版本**：2002 年 12 月 28 日第九届全国人大常委会第三十一次会议修订（2003-03-01 起施行），
  经 2009 年 8 月 27 日第一次修正、2012 年 12 月 28 日第十一届全国人大常委会第三十次会议
  《关于修改〈中华人民共和国农业法〉的决定》第二次修正（自 **2013-01-01** 起施行，共 13 章 99 条）。
  法源记录中的 `edition` 取修正通过日 `"2012-12-28"`。
- **修订沿革提示**：2026 年 8 月 28 日第十四届全国人大常委会第二十四次会议已通过第二次全面修订
  （主席令第八十二号，共 14 章 115 条，自 2027-01-01 起施行）。本模块锚定截至 2026 年底现行有效
  且与全国目录 99 条骨架一致的 2012 年修正文本，不将尚未施行的 2026 年修订条号混入现行规则。

## 已建模条款与阅读导航
1. **第 98 条（附则主体扩张）**：国有农林牧渔场等企事业单位实行承包经营的职工适用有关农民的规定。
2. **第 67 条（行政事业性收费、罚款、摊派）**：区分法律、法规、规章三档依据，并列建模第 1 款
   “收费未公布”是否触发拒绝权的严格文义读法与体系读法。
3. **第 93 条（违法收费、罚款、摊派的法律责任）**：制止与公告、已收钱款与人力物力折价偿还（整数分），
   并列建模行政处分的“分句限定读法”与“整条贯通读法”。
4. **第 73 条与第 95 条（村级筹资筹劳与强迫以资代劳）**：过半数表决精确整数门槛（`2 * favor > total`）、
   省级以上上限控制标准、禁止强行以资代劳，以及第 95 条相对第 73 条前两项禁令的专条责任覆盖边界。
5. **第 74 条与第 96 条（有偿服务自愿原则与阶梯责任）**：明列五项有偿服务类别，区分责令改正返还费用、
   以“情节严重”为门槛的行政处分及独立损害赔偿责任。
6. **共享动作词表适配**：将第 93、95、96 条的行政处置与处分动作映射到 `Shared.ActionVocabulary.Action`。

## 共用计算口径与模型边界
- 金额统一采用精确非负整数分（`Nat`），杜绝浮点误差；返回 `Option` 的规则在前提未核定、零基数或越界时
  fail-closed 返回 `none`，不把未知金额填零。
- 事实条件统一采用 `Organization.FactStatus` 三值状态，未核实事实保留 `.undetermined`，不静默塌缩为布尔值。
- 本模块仅建模上述条文的规范逻辑与算术边界，不替代具体机关管辖划分、行政复议/诉讼程序、个案减免、
  罪名认定或《村民委员会组织法》等配套规范的综合裁断。
-/

namespace CnLaw.Semantics.Economic.Agriculture.FarmerBurdens
open CnLaw CnLaw.Organization

/-! ## 辅助定义（可选布尔转三值认识状态） -/

@[legal_auxiliary "将可选布尔核验结果转为三值认识状态，不引入新法律前提"]
def optBoolStatus : Option Bool → FactStatus
  | some true => .established
  | some false => .negated
  | none => .undetermined

/-! ## 一、第 98 条与受保护主体范围 -/

/-- 本专题所涉受保护主体类别；仅按《农业法》第 67、73、74、98 条限定作用域。 -/
@[legal_model, legal_non_action] inductive ProtectedSubject where
  | farmer
  | stateFarmContractWorker
  | agriculturalOrganization
  | otherParty
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第67、73、74、98条所列受保护主体范围外的对照主体"]
  ProtectedSubject.otherParty

@[legal_source] def art98Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 98, "1"⟩
  quotation := "本法有关农民的规定，适用于国有农场、牧场、林场、渔场等企业事业单位实行承包经营的职工。"

@[legal_source] def art67p1Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 67, "1"⟩
  quotation := "任何机关或者单位向农民或者农业生产经营组织收取行政、事业性费用必须依据法律、法规的规定。收费的项目、范围和标准应当公布。没有法律、法规依据的收费，农民和农业生产经营组织有权拒绝。"

/-- 判断主体是否落入本法“有关农民的规定”的适用范围（含第 98 条扩张对象）。 -/
@[legal_model] def isFarmerScope : Option ProtectedSubject → FactStatus
  | some .farmer | some .stateFarmContractWorker => .established
  | some .agriculturalOrganization | some .otherParty => .negated
  | none => .undetermined

/-- 判断主体是否落入“农民或者农业生产经营组织”保护范围（含第 98 条扩张对象）。 -/
@[legal_model] def isFarmerOrOrgScope : Option ProtectedSubject → FactStatus
  | some .farmer | some .stateFarmContractWorker | some .agriculturalOrganization => .established
  | some .otherParty => .negated
  | none => .undetermined

@[legal_model] def art98FarmerScopeModel : LegalModel (List ProtectedSubject) :=
  ⟨{ source := art98Text
     methods := [.literal]
     conclusion := "本法有关农民的规定，除农民外，适用于国有农场、牧场、林场、渔场等企事业单位实行承包经营的职工。"
     scopeNote := "仅判定适用范围延伸；不判断具体职工是否属于农村集体经济组织成员，亦不涵摄一般农业生产经营组织。"
     externalFacts := ["主体是否为农民，或是否为国有农林牧渔场等企事业单位实行承包经营的职工。"] },
   [.farmer, .stateFarmContractWorker]⟩

@[legal_model] def art98FarmerScopeMapping : LegalModel.EnumerationMapping art98FarmerScopeModel :=
  { entries :=
      [("农民", [.farmer]),
       ("国有农场、牧场、林场、渔场等企业事业单位实行承包经营的职工", [.stateFarmContractWorker])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art67ProtectedSubjectsModel : LegalModel (List ProtectedSubject) :=
  ⟨{ source := art67p1Text
     methods := [.literal, .systematic]
     supporting := [⟨art98Text, .relatedProvision, "有关农民的规定适用于国有农林牧渔场等企事业单位实行承包经营的职工。"⟩]
     conclusion := "第 67 条、第 74 条等保护对象为农民和农业生产经营组织，结合第 98 条包含国有农林牧渔场等企事业单位实行承包经营的职工。"
     scopeNote := "不把非农业生产经营组织的一般第三方纳入本条特别拒绝权与责任主体。"
     externalFacts := ["相对人的法定主体身份。"] },
   [.farmer, .stateFarmContractWorker, .agriculturalOrganization]⟩

@[legal_model] def art67ProtectedSubjectsMapping :
    LegalModel.EnumerationMapping art67ProtectedSubjectsModel :=
  { entries :=
      [("农民", [.farmer]),
       ("国有农场、牧场、林场、渔场等企业事业单位实行承包经营的职工", [.stateFarmContractWorker]),
       ("农业生产经营组织", [.agriculturalOrganization])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def subjectScopeBinding :=
  LegalModel.mk art67ProtectedSubjectsModel.reading (isFarmerScope, isFarmerOrOrgScope)

/-- 第 98 条与第 67 条受保护主体的精确刻画：农业生产经营组织归入“农民或组织”范围，但非“农民”个人范围。 -/
theorem art98_subject_scope_iff (s : ProtectedSubject) :
    (isFarmerScope (some s) = .established ↔ s = .farmer ∨ s = .stateFarmContractWorker) ∧
    (isFarmerOrOrgScope (some s) = .established ↔
      s = .farmer ∨ s = .stateFarmContractWorker ∨ s = .agriculturalOrganization) := by
  cases s <;> decide

/-! ## 二、第 67 条：行政事业性收费、罚款与摊派的依据层级与拒绝权 -/

/-- 第 67 条三款分别规范的三类负担行为。 -/
@[legal_model, legal_non_action] inductive BurdenKind where
  | adminFee
  | fine
  | exaction
  deriving DecidableEq, Repr

/-- 第 67 条所涉规范性依据层级；`none` 表示无上述依据。 -/
@[legal_model, legal_non_action] inductive NormBasis where
  | law
  | regulation
  | rule
  | none
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第67条所列法律、法规、规章之外的无规范依据对照情形"]
  NormBasis.none

@[legal_source] def art67p2Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 67, "2"⟩
  quotation := "任何机关或者单位对农民或者农业生产经营组织进行罚款处罚必须依据法律、法规、规章的规定。没有法律、法规、规章依据的罚款，农民和农业生产经营组织有权拒绝。"

@[legal_source] def art67p3Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 67, "3"⟩
  quotation := "任何机关或者单位不得以任何方式向农民或者农业生产经营组织进行摊派。除法律、法规另有规定外，任何机关或者单位以任何方式要求农民或者农业生产经营组织提供人力、财力、物力的，属于摊派。农民和农业生产经营组织有权拒绝任何方式的摊派。"

@[legal_model] def art67BurdenKindsModel : LegalModel (List BurdenKind) :=
  ⟨{ source := art67p1Text
     methods := [.literal, .systematic]
     supporting :=
       [⟨art67p2Text, .relatedProvision, "第 2 款规范罚款处罚。"⟩,
        ⟨art67p3Text, .relatedProvision, "第 3 款规范摊派。"⟩]
     conclusion := "第 67 条三款分别规范行政、事业性费用收取，罚款处罚，以及摊派三类行为。"
     scopeNote := "不含第 68 条集资、第 69 条征税及第 70 条中小学收费的独立规则。" },
   [.adminFee, .fine, .exaction]⟩

@[legal_model] def art67BurdenKindsMapping : LegalModel.EnumerationMapping art67BurdenKindsModel :=
  { entries :=
      [("行政、事业性费用", [.adminFee]),
       ("罚款处罚", [.fine]),
       ("摊派", [.exaction])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art67FeeBasesModel : LegalModel (List NormBasis) :=
  ⟨{ source := art67p1Text
     methods := [.literal]
     conclusion := "收取行政、事业性费用必须依据法律、法规，不包括规章。"
     scopeNote := "仅判定第 67 条第 1 款所认可的规范位阶，不审查该法律、法规本身是否仍有效。" },
   [.law, .regulation]⟩

@[legal_model] def art67FeeBasesMapping : LegalModel.EnumerationMapping art67FeeBasesModel :=
  { entries := [("法律", [.law]), ("法规", [.regulation])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art67FineBasesModel : LegalModel (List NormBasis) :=
  ⟨{ source := art67p2Text
     methods := [.literal]
     conclusion := "罚款处罚可以依据法律、法规或者规章。"
     scopeNote := "仅判定第 67 条第 2 款的依据层级，不代替《行政处罚法》对规章设定罚款限额的审查。" },
   [.law, .regulation, .rule]⟩

@[legal_model] def art67FineBasesMapping : LegalModel.EnumerationMapping art67FineBasesModel :=
  { entries := [("法律", [.law]), ("法规", [.regulation]), ("规章", [.rule])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art67ExactionExceptionBasesModel : LegalModel (List NormBasis) :=
  ⟨{ source := art67p3Text
     methods := [.literal]
     conclusion := "要求提供人力、财力、物力仅在法律、法规另有规定时不构成摊派，规章不构成例外。"
     scopeNote := "仅判定第 67 条第 3 款的例外位阶，不判断第 73 条经村民民主表决的筹资筹劳。" },
   [.law, .regulation]⟩

@[legal_model] def art67ExactionExceptionBasesMapping :
    LegalModel.EnumerationMapping art67ExactionExceptionBasesModel :=
  { entries := [("法律", [.law]), ("法规", [.regulation])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 按第 67 条三款判定所涉规范依据是否满足法定层级要求；`none` 表示依据层级未核定。 -/
@[legal_model] def hasArt67Basis (kind : BurdenKind) (basis : Option NormBasis) : FactStatus :=
  match basis with
  | Option.none => .undetermined
  | Option.some b =>
    match kind with
    | .adminFee => FactStatus.ofBool (art67FeeBasesModel.expected.contains b)
    | .fine => FactStatus.ofBool (art67FineBasesModel.expected.contains b)
    | .exaction => FactStatus.ofBool (art67ExactionExceptionBasesModel.expected.contains b)

/-- 判断行为是否违反第 67 条：主体受保护，且缺乏相应法定依据，或（针对行政事业性收费）未公布项目、范围和标准。 -/
@[legal_model] def art67Violation (kind : BurdenKind) (subject : Option ProtectedSubject)
    (basis : Option NormBasis) (feePublished : FactStatus) : FactStatus :=
  let sub := isFarmerOrOrgScope subject
  let lackBasis := (hasArt67Basis kind basis).not
  match kind with
  | .adminFee => sub.and (lackBasis.or feePublished.not)
  | .fine | .exaction => sub.and lackBasis

/-- 第 67 条拒绝权（严格文义读法）：第 1 款第 3 句仅以“没有法律、法规依据”触发拒绝权，
    不因有法定依据但未公布项目、范围和标准而单独派生拒绝权。 -/
@[legal_model] def art67RefusalRightLiteral (kind : BurdenKind) (subject : Option ProtectedSubject)
    (basis : Option NormBasis) : FactStatus :=
  (isFarmerOrOrgScope subject).and (hasArt67Basis kind basis).not

/-- 第 67 条拒绝权（体系/目的读法）：第 1 款第 2 句的强制公布义务与第 3 句连读，
    未公布收费项目、范围和标准时，农民与农业生产经营组织同样有权拒绝。 -/
@[legal_model] def art67RefusalRightSystematic (kind : BurdenKind) (subject : Option ProtectedSubject)
    (basis : Option NormBasis) (feePublished : FactStatus) : FactStatus :=
  art67Violation kind subject basis feePublished

@[legal_model] def art67RulesBinding :=
  LegalModel.mk
    { source := art67p1Text
      methods := [.literal, .systematic]
      supporting :=
        [⟨art67p2Text, .relatedProvision, "罚款依据包含规章。"⟩,
         ⟨art67p3Text, .relatedProvision, "摊派例外仅限法律、法规另有规定。"⟩,
         ⟨art98Text, .relatedProvision, "国有农林牧渔场承包经营职工适用农民条款。"⟩]
      conclusion := "行政事业性收费与摊派例外均要求法律、法规依据，罚款允许法律、法规或规章依据；第 1 款未公布收费项目、范围和标准构成违法，但其是否单独触发第 3 句拒绝权存在文义与体系两种读法，模型并列呈现。"
      scopeNote := "不替代《行政处罚法》对规章设定罚款权限的限制，也不对未公布收费拒绝权作终局选边。"
      externalFacts := ["相对人主体类别、收费/罚款/要求提供人力财力物力的实际规范依据位阶、收费项目范围和标准是否公布。"] }
    (hasArt67Basis, art67Violation, art67RefusalRightLiteral, art67RefusalRightSystematic)

/-- 第 67 条三类行为的法定依据层级充要条件。 -/
theorem art67_basis_iff (kind : BurdenKind) (b : NormBasis) :
    hasArt67Basis kind (some b) = .established ↔
      match kind with
      | .adminFee => b = .law ∨ b = .regulation
      | .fine => b = .law ∨ b = .regulation ∨ b = .rule
      | .exaction => b = .law ∨ b = .regulation := by
  cases kind <;> cases b <;> decide

/-- 关键层级分水岭：仅有规章依据时，满足第 67 条第 2 款罚款依据要求，
    但对第 1 款收费与第 3 款要求提供人力财力物力均不构成法定依据，农民有权拒绝。 -/
theorem art67_rule_splits_fine_from_fee_and_exaction (s : ProtectedSubject)
    (hs : isFarmerOrOrgScope (some s) = .established) :
    hasArt67Basis .fine (some .rule) = .established ∧
    hasArt67Basis .adminFee (some .rule) = .negated ∧
    hasArt67Basis .exaction (some .rule) = .negated ∧
    art67RefusalRightLiteral .adminFee (some s) (some .rule) = .established ∧
    art67RefusalRightLiteral .exaction (some s) (some .rule) = .established ∧
    art67RefusalRightLiteral .fine (some s) (some .rule) = .negated := by
  cases s <;> simp_all [isFarmerOrOrgScope, hasArt67Basis, art67RefusalRightLiteral,
    art67FeeBasesModel, art67FineBasesModel, art67ExactionExceptionBasesModel,
    FactStatus.ofBool, FactStatus.not, FactStatus.and]

/-- 反隐藏冲突（第 67 条第 1 款解释分歧）：收费有法律或法规依据但未公布项目、范围和标准时，
    行为本身违反第 67 条，而拒绝权在严格文义读法下为否定、在体系读法下为成立。 -/
theorem art67_unpub_fee_refusal_divergence (s : ProtectedSubject) (b : NormBasis)
    (hs : isFarmerOrOrgScope (some s) = .established)
    (hb : b = .law ∨ b = .regulation) :
    art67Violation .adminFee (some s) (some b) .negated = .established ∧
    art67RefusalRightLiteral .adminFee (some s) (some b) = .negated ∧
    art67RefusalRightSystematic .adminFee (some s) (some b) .negated = .established := by
  rcases hb with rfl | rfl <;>
    (cases s <;> simp_all [isFarmerOrOrgScope, art67Violation, art67RefusalRightLiteral,
      art67RefusalRightSystematic, hasArt67Basis, art67FeeBasesModel,
      FactStatus.ofBool, FactStatus.not, FactStatus.or, FactStatus.and])

/-! ## 三、第 93 条：违法收费、罚款、摊派的法律责任与分号作用域分歧 -/

/-- 第 93、95、96 条中的行政处置与处分动作类型。 -/
@[legal_model, legal_action] inductive EnforcementAction where
  | stopViolation
  | publicNotice
  | orderReturn
  | orderCompensateInKind
  | orderRectify
  | adminDiscipline
  deriving DecidableEq, Repr

@[legal_source] def art93Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 93, "1"⟩
  quotation := "违反本法第六十七条规定，向农民或者农业生产经营组织违法收费、罚款、摊派的，上级主管机关应当予以制止，并予公告；已经收取钱款或者已经使用人力、物力的，由上级主管机关责令限期归还已经收取的钱款或者折价偿还已经使用的人力、物力，并由上级主管机关或者所在单位给予直接负责的主管人员和其他直接责任人员行政处分；情节严重，构成犯罪的，依法追究刑事责任。"

@[legal_model] def art93ActionsModel : LegalModel (List EnforcementAction) :=
  ⟨{ source := art93Text
     methods := [.literal]
     conclusion := "第 93 条规定制止、公告、责令限期归还或折价偿还以及行政处分四类行政处置与处分动作（不含刑事追责转致）。"
     scopeNote := "仅枚举本条行政处置动作，不合并各动作的触发条件。" },
   [.stopViolation, .publicNotice, .orderReturn, .orderCompensateInKind, .adminDiscipline]⟩

@[legal_model] def art93ActionsMapping : LegalModel.EnumerationMapping art93ActionsModel :=
  { entries :=
      [("予以制止", [.stopViolation]),
       ("并予公告", [.publicNotice]),
       ("责令限期归还", [.orderReturn]),
       ("折价偿还", [.orderCompensateInKind]),
       ("行政处分", [.adminDiscipline])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 上级主管机关予以制止并予公告的前提：确认存在第 67 条违法行为。 -/
@[legal_model] def art93StopAndNotice (violation : FactStatus) : FactStatus :=
  violation

/-- 责令限期归还已收取钱款与折价偿还已使用人力、物力的合计金额（整数分）。
    仅当违反第 67 条成立、已收取钱款或使用人力物力成立且核定折算总额大于 0 分时返回总额；
    否则 fail-closed 返回 `none`（不将未确认或未核算额填零）。 -/
@[legal_model] def art93RestitutionFen (violation hasCollectedOrUsed : FactStatus)
    (collectedMoneyFen laborValueFen materialValueFen : Nat) : Option Nat :=
  let total := collectedMoneyFen + laborValueFen + materialValueFen
  if violation = .established && hasCollectedOrUsed = .established && total > 0 then
    some total
  else
    none

/-- 第 93 条行政处分（分句限定读法）：行政处分附属于第二分句，
    以“已经收取钱款或者已经使用人力、物力”为前置要件。 -/
@[legal_model] def art93DisciplineClauseBound
    (violation hasCollectedOrUsed responsibleHead otherDirect : FactStatus) : FactStatus :=
  FactStatus.all [violation, hasCollectedOrUsed, responsibleHead.or otherDirect]

/-- 第 93 条行政处分（整条贯通读法）：只要违反第 67 条且查明直接责任人员，
    不以实际收取钱款或使用人力物力为前提即触发行政处分。 -/
@[legal_model] def art93DisciplineBroad
    (violation responsibleHead otherDirect : FactStatus) : FactStatus :=
  FactStatus.all [violation, responsibleHead.or otherDirect]

/-- 第 93 条刑事责任转致：违反第 67 条、情节严重且构成犯罪。 -/
@[legal_model] def art93CriminalReferral (violation serious crime : FactStatus) : FactStatus :=
  FactStatus.all [violation, serious, crime]

@[legal_model] def art93LiabilityBinding :=
  LegalModel.mk
    { source := art93Text
      methods := [.literal, .systematic]
      supporting :=
        [⟨art67p1Text, .relatedProvision, "违法收费前提。"⟩,
         ⟨art67p2Text, .relatedProvision, "违法罚款前提。"⟩,
         ⟨art67p3Text, .relatedProvision, "违法摊派前提。"⟩]
      conclusion := "违反第 67 条即触发上级主管机关制止与公告；已收取钱款或使用人力、物力时责令限期归还或折价偿还；行政处分是否以实际收取钱款或使用人力物力为前提存在分句限定与整条贯通两种读法，模型并列呈现；刑事追责须同时满足情节严重且构成犯罪。"
      scopeNote := "不设定限期归还天数、折价估价方法、具体处分档次或罪名。"
      assumptions :=
        ["输入金额为已核定的非负整数分，且已实际收取或使用人力物力时核定总额须大于 0 分；未知金额不得填零。"]
      externalFacts :=
        ["是否违反第 67 条、是否已实际收取钱款或使用人力物力、核定金额与折价、直接责任人员认定、情节是否严重及是否构成犯罪。"] }
    (art93StopAndNotice, art93RestitutionFen, art93DisciplineClauseBound,
      art93DisciplineBroad, art93CriminalReferral)

/-- 第 93 条返还与折价偿还总额的充要条件。 -/
theorem art93_restitution_iff (v c : FactStatus) (m l mat total : Nat) :
    art93RestitutionFen v c m l mat = some total ↔
      v = .established ∧ c = .established ∧ m + l + mat > 0 ∧ total = m + l + mat := by
  unfold art93RestitutionFen
  constructor
  · intro h
    dsimp only at h
    split at h
    · rename_i hc
      cases h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      exact ⟨hc.1.1, hc.1.2, hc.2, rfl⟩
    · cases h
  · rintro ⟨rfl, rfl, hp, rfl⟩
    simp [hp]

/-- 第 93 条返还空值分支：违法未确立、未收取/使用或核定总额为 0 分时一律返回 `none`。 -/
theorem art93_restitution_none_iff (v c : FactStatus) (m l mat : Nat) :
    art93RestitutionFen v c m l mat = none ↔
      v ≠ .established ∨ c ≠ .established ∨ m + l + mat = 0 := by
  unfold art93RestitutionFen
  by_cases hv : v = .established
  · by_cases hc : c = .established
    · by_cases hp : m + l + mat > 0
      · simp [hv, hc, hp]; omega
      · simp [hv, hc, hp]; omega
    · simp [hv, hc]
  · simp [hv]

/-- 反隐藏冲突（第 93 条分号作用域分歧）：违法摊派已实施但尚未收取钱款或使用人力、物力时，
    制止与公告成立且返还为空，而行政处分在分句限定读法下为否定、在整条贯通读法下为成立。 -/
theorem art93_discipline_scope_divergence (h r : FactStatus)
    (hresp : h = .established ∨ r = .established) :
    art93StopAndNotice .established = .established ∧
    art93RestitutionFen .established .negated 0 0 0 = none ∧
    art93DisciplineClauseBound .established .negated h r = .negated ∧
    art93DisciplineBroad .established h r = .established := by
  rcases hresp with rfl | rfl
  · cases r <;> decide
  · cases h <;> decide

/-- 第 93 条刑事责任转致充要条件：须同时满足违反第 67 条、情节严重且构成犯罪。 -/
theorem art93_criminal_referral_iff (v s c : FactStatus) :
    art93CriminalReferral v s c = .established ↔
      v = .established ∧ s = .established ∧ c = .established := by
  cases v <;> cases s <;> cases c <;> decide

/-! ## 四、第 73 条与第 95 条：村级筹资筹劳表决、上限控制、强行以资代劳及责任缺口 -/

/-- 第 73 条明列的村级筹资筹劳实施主体。 -/
@[legal_model, legal_non_action] inductive CollectiveActor where
  | ruralCollectiveOrg
  | villagersCommittee
  | otherActor
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第73条所列筹资筹劳实施主体之外的对照主体"]
  CollectiveActor.otherActor

/-- 第 73 条第 1 款明列的筹资筹劳法定目的。 -/
@[legal_model, legal_non_action] inductive CollectivePurpose where
  | productionDevelopment
  | publicWelfare
  | otherPurpose
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第73条第1款所列筹资筹劳法定目的之外的对照情形"]
  CollectivePurpose.otherPurpose

@[legal_source] def art73p1Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 73, "1"⟩
  quotation := "农村集体经济组织或者村民委员会为发展生产或者兴办公益事业，需要向其成员（村民）筹资筹劳的，应当经成员（村民）会议或者成员（村民）代表会议过半数通过后，方可进行。"

@[legal_source] def art73p2Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 73, "2"⟩
  quotation := "农村集体经济组织或者村民委员会依照前款规定筹资筹劳的，不得超过省级以上人民政府规定的上限控制标准，禁止强行以资代劳。"

@[legal_source] def art95Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 95, "1"⟩
  quotation := "违反本法第七十三条第二款规定，强迫农民以资代劳的，由乡（镇）人民政府责令改正，并退还违法收取的资金。"

@[legal_model] def art73ActorsModel : LegalModel (List CollectiveActor) :=
  ⟨{ source := art73p1Text
     methods := [.literal]
     conclusion := "依第 73 条可发起村级筹资筹劳的主体为农村集体经济组织或者村民委员会。"
     scopeNote := "仅限本条明列的两类组织，不含政府机关或外部企业。" },
   [.ruralCollectiveOrg, .villagersCommittee]⟩

@[legal_model] def art73ActorsMapping : LegalModel.EnumerationMapping art73ActorsModel :=
  { entries :=
      [("农村集体经济组织", [.ruralCollectiveOrg]),
       ("村民委员会", [.villagersCommittee])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art73PurposesModel : LegalModel (List CollectivePurpose) :=
  ⟨{ source := art73p1Text
     methods := [.literal]
     conclusion := "筹资筹劳的目的限于发展生产或者兴办公益事业。"
     scopeNote := "具体项目是否属于发展生产或兴办公益事业须由外部事实核定。" },
   [.productionDevelopment, .publicWelfare]⟩

@[legal_model] def art73PurposesMapping : LegalModel.EnumerationMapping art73PurposesModel :=
  { entries :=
      [("发展生产", [.productionDevelopment]),
       ("兴办公益事业", [.publicWelfare])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art95ActionsModel : LegalModel (List EnforcementAction) :=
  ⟨{ source := art95Text
     methods := [.literal]
     conclusion := "第 95 条规定乡（镇）人民政府对强迫农民以资代劳采取责令改正并退还违法收取资金两项处置。"
     scopeNote := "仅列明第 95 条规定的处置动作，不含行政处分或罚款。" },
   [.orderRectify, .orderReturn]⟩

@[legal_model] def art95ActionsMapping : LegalModel.EnumerationMapping art95ActionsModel :=
  { entries :=
      [("责令改正", [.orderRectify]),
       ("退还违法收取的资金", [.orderReturn])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第 73 条第 1 款“过半数通过”的精确整数判定：要求基数 `total > 0` 且 `favor ≤ total`，
    严格满足 `2 * favor > total`；非法基数或票数越界时 fail-closed 返回 `none`。
    注：分母 `total` 取全体成员（代表）数还是实到会人数由外部法源口径核定后传入。 -/
@[legal_model] def art73MajorityVote (favor total : Nat) : Option Bool :=
  if total = 0 || favor > total then none
  else some (2 * favor > total)

/-- 第 73 条第 2 款省级以上人民政府上限控制标准校验（筹资额以分为单位、筹劳以工日为单位）。 -/
@[legal_model] def art73WithinCap (fundFen fundCapFen laborUnits laborCapUnits : Nat) : Bool :=
  fundFen ≤ fundCapFen && laborUnits ≤ laborCapUnits

/-- 第 73 条第 1、2 款筹资筹劳合法性总判断：主体合法、目的合法、过半数通过、不超上限且未强行以资代劳。 -/
@[legal_model] def art73LawfulFundAndLabor
    (actor : Option CollectiveActor) (purpose : Option CollectivePurpose)
    (votePassed : Option Bool) (withinCap forcedMoneyForLabor : FactStatus) : FactStatus :=
  let actorOk : FactStatus := match actor with
    | some a => FactStatus.ofBool (art73ActorsModel.expected.contains a)
    | none => .undetermined
  let purposeOk : FactStatus := match purpose with
    | some p => FactStatus.ofBool (art73PurposesModel.expected.contains p)
    | none => .undetermined
  FactStatus.all [actorOk, purposeOk, optBoolStatus votePassed, withinCap, forcedMoneyForLabor.not]

/-- 第 95 条乡（镇）人民政府责令改正并退还违法收取资金（整数分）。
    仅针对违反第 73 条第 2 款后段“强迫农民以资代劳”且已违法收取正额资金的情形。 -/
@[legal_model] def art95TownshipRefundFen
    (subject : Option ProtectedSubject) (forcedMoneyForLabor : FactStatus)
    (collectedFen : Nat) : Option Nat :=
  if isFarmerScope subject = .established && forcedMoneyForLabor = .established && collectedFen > 0 then
    some collectedFen
  else
    none

@[legal_model] def art73And95Binding :=
  LegalModel.mk
    { source := art73p1Text
      methods := [.literal, .systematic]
      supporting :=
        [⟨art73p2Text, .relatedProvision, "不得超过省级以上人民政府上限控制标准，禁止强行以资代劳。"⟩,
         ⟨art95Text, .relatedProvision, "第 95 条仅就违反第 73 条第 2 款强迫农民以资代劳设定乡（镇）人民政府责令改正并退还资金责任。"⟩,
         ⟨art98Text, .relatedProvision, "本法有关农民的规定形式上适用于国有农林牧渔场承包经营职工。"⟩]
      conclusion := "筹资筹劳须同时具备适格村级主体、法定目的、成员（代表）会议过半数通过、未超省级上限及未强行以资代劳五项要件；而第 95 条专条责任仅指向强迫农民以资代劳，对未经表决过半数或超上限筹资筹劳本身未设专条罚则。"
      scopeNote := "过半数分母（全体成员抑或到会成员）、省级具体上限数额、以及未经表决/超上限筹资筹劳能否转致第 67 条第 3 款摊派或《村民委员会组织法》处置，均须结合配套规范与法学复核判断。"
      assumptions :=
        ["表决基数与赞成票为非负整数；筹资额与上限为整数分，筹劳与上限为整数工日；第 95 条返还金额为正整数分。"]
      externalFacts :=
        ["实施主体类别、项目目的、合法会议表决基数与赞成票数、省级以上上限控制标准、是否存在强迫以资代劳及实收资金额。"] }
    (art73MajorityVote, art73WithinCap, art73LawfulFundAndLabor, art95TownshipRefundFen)

/-- 第 73 条第 1 款“过半数”精确充要条件与 fail-closed 校验。 -/
theorem art73_majority_iff (favor total : Nat) :
    art73MajorityVote favor total = some true ↔
      total > 0 ∧ favor ≤ total ∧ 2 * favor > total := by
  unfold art73MajorityVote
  by_cases h : total = 0 ∨ favor > total
  · simp [h]; omega
  · simp [h]; omega

/-- 第 73 条表决空值分支：零基数或赞成票超过总票基数时 fail-closed 返回 `none`。 -/
theorem art73_majority_none_iff (favor total : Nat) :
    art73MajorityVote favor total = none ↔ total = 0 ∨ favor > total := by
  unfold art73MajorityVote
  by_cases h : total = 0 ∨ favor > total
  · simp [h]
  · simp [h]

/-- 过半数精确临界：偶数基数下恰好一半不通过，多一票即通过。 -/
theorem art73_majority_tie_fails (k : Nat) (hk : k > 0) :
    art73MajorityVote k (2 * k) = some false ∧
    art73MajorityVote (k + 1) (2 * k) = some true := by
  unfold art73MajorityVote
  constructor <;> (simp; omega)

/-- 第 73 条第 2 款上限控制临界：恰好等于上限合格，超 1 分或超 1 工日即越界。 -/
theorem art73_cap_boundary (fundCap laborCap : Nat) :
    art73WithinCap fundCap fundCap laborCap laborCap = true ∧
    art73WithinCap (fundCap + 1) fundCap laborCap laborCap = false ∧
    art73WithinCap fundCap fundCap (laborCap + 1) laborCap = false := by
  unfold art73WithinCap
  simp

/-- 第 73 条筹资筹劳合法性的全称充要条件。 -/
theorem art73_lawful_iff (a : CollectiveActor) (p : CollectivePurpose)
    (v : Option Bool) (cap forced : FactStatus) :
    art73LawfulFundAndLabor (some a) (some p) v cap forced = .established ↔
      (a = .ruralCollectiveOrg ∨ a = .villagersCommittee) ∧
      (p = .productionDevelopment ∨ p = .publicWelfare) ∧
      v = some true ∧ cap = .established ∧ forced = .negated := by
  cases a <;> cases p <;> cases v with
  | none => cases cap <;> cases forced <;> decide
  | some b => cases b <;> cases cap <;> cases forced <;> decide

/-- 第 73 条第 2 款：筹资额与筹劳量各自不超过对应上限，当且仅当双项检查通过。 -/
theorem art73_within_cap_iff (fundFen fundCapFen laborUnits laborCapUnits : Nat) :
    art73WithinCap fundFen fundCapFen laborUnits laborCapUnits = true ↔
      fundFen ≤ fundCapFen ∧ laborUnits ≤ laborCapUnits := by
  simp only [art73WithinCap, Bool.and_eq_true, decide_eq_true_eq]

/-- 第 73 条：将实际票数与双项上限检查结果代入合法性判断，直接以原始数值刻画成立条件。 -/
theorem art73_lawful_with_caps_iff (a : CollectiveActor) (p : CollectivePurpose)
    (favor total fundFen fundCapFen laborUnits laborCapUnits : Nat) (forced : FactStatus) :
    art73LawfulFundAndLabor (some a) (some p) (art73MajorityVote favor total)
      (FactStatus.ofBool (art73WithinCap fundFen fundCapFen laborUnits laborCapUnits))
      forced = .established ↔
      (a = .ruralCollectiveOrg ∨ a = .villagersCommittee) ∧
      (p = .productionDevelopment ∨ p = .publicWelfare) ∧
      (total > 0 ∧ favor ≤ total ∧ 2 * favor > total) ∧
      (fundFen ≤ fundCapFen ∧ laborUnits ≤ laborCapUnits) ∧ forced = .negated := by
  have ofBool_iff (b : Bool) : FactStatus.ofBool b = .established ↔ b = true := by
    cases b <;> decide
  rw [art73_lawful_iff, art73_majority_iff, ofBool_iff, art73_within_cap_iff]

-- 两项均低于上限。若误要求双项恰等，合法性判断会从成立变为否定。
example :
    art73LawfulFundAndLabor (some .villagersCommittee) (some .publicWelfare)
      (art73MajorityVote 6 10) (FactStatus.ofBool (art73WithinCap 99 100 1 2))
      .negated = .established := by decide

/-- 第 95 条乡（镇）人民政府退还资金的充要条件。 -/
theorem art95_refund_iff (s : Option ProtectedSubject) (forced : FactStatus) (amt out : Nat) :
    art95TownshipRefundFen s forced amt = some out ↔
      isFarmerScope s = .established ∧ forced = .established ∧ amt > 0 ∧ out = amt := by
  unfold art95TownshipRefundFen
  constructor
  · intro h
    split at h
    · rename_i hc
      cases h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      exact ⟨hc.1.1, hc.1.2, hc.2, rfl⟩
    · cases h
  · rintro ⟨hs, rfl, ha, rfl⟩
    simp [hs, ha]

/-- 第 95 条空值分支：非农民范围、未确认强迫以资代劳或金额为 0 分时均返回 `none`。 -/
theorem art95_refund_none_iff (s : Option ProtectedSubject) (forced : FactStatus) (amt : Nat) :
    art95TownshipRefundFen s forced amt = none ↔
      isFarmerScope s ≠ .established ∨ forced ≠ .established ∨ amt = 0 := by
  unfold art95TownshipRefundFen
  by_cases hs : isFarmerScope s = .established
  · by_cases hf : forced = .established
    · by_cases ha : amt > 0
      · simp [hs, hf, ha]; omega
      · simp [hs, hf, ha]; omega
    · simp [hs, hf]
  · simp [hs]

/-- 反隐藏冲突（第 73 条与第 95 条之间的专条责任覆盖缺口）：
    无论（1）未经成员会议过半数通过（恰好半数）即筹资，还是（2）超过省级上限 1 分筹资，
    只要未实施“强迫以资代劳”，均明确违反第 73 条，但第 95 条专条退还责任均不触发（返回 `none`）。 -/
theorem art73_art95_sanction_gap (k fundCap laborCap collected : Nat) (hk : k > 0) :
    art73LawfulFundAndLabor (some .villagersCommittee) (some .publicWelfare)
      (art73MajorityVote k (2 * k)) .established .negated = .negated ∧
    art95TownshipRefundFen (some .farmer) .negated collected = none ∧
    art73LawfulFundAndLabor (some .villagersCommittee) (some .publicWelfare)
      (art73MajorityVote (k + 1) (2 * k))
      (FactStatus.ofBool (art73WithinCap (fundCap + 1) fundCap laborCap laborCap))
      .negated = .negated := by
  have htie := art73_majority_tie_fails k hk
  have hcap := art73_cap_boundary fundCap laborCap
  refine ⟨?_, ?_, ?_⟩
  · simp [htie.1, art73LawfulFundAndLabor, art73ActorsModel, art73PurposesModel,
      optBoolStatus, FactStatus.ofBool, FactStatus.not, FactStatus.all, FactStatus.and]
  · simp [art95TownshipRefundFen]
  · simp [htie.2, hcap.2.1, art73LawfulFundAndLabor, art73ActorsModel, art73PurposesModel,
      optBoolStatus, FactStatus.ofBool, FactStatus.not, FactStatus.all, FactStatus.and]

/-! ## 五、第 74 条与第 96 条：有偿服务自愿原则与阶梯法律责任 -/

/-- 第 74 条明列的五类有偿服务，另保留开放兜底对照项。 -/
@[legal_model, legal_non_action] inductive PaidServiceKind where
  | production
  | technology
  | information
  | culture
  | insurance
  | otherService
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第74条“等有偿服务”开放兜底项的对照表示，具体范围须外部核定"]
  PaidServiceKind.otherService

@[legal_source] def art74Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 74, "1"⟩
  quotation := "任何单位和个人向农民或者农业生产经营组织提供生产、技术、信息、文化、保险等有偿服务，必须坚持自愿原则，不得强迫农民和农业生产经营组织接受服务。"

@[legal_source] def art96Text : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", 96, "1"⟩
  quotation := "违反本法第七十四条规定，强迫农民和农业生产经营组织接受有偿服务的，由有关人民政府责令改正，并返还其违法收取的费用；情节严重的，给予直接负责的主管人员和其他直接责任人员行政处分；造成农民和农业生产经营组织损失的，依法承担赔偿责任。"

@[legal_model] def art74ListedServicesModel : LegalModel (List PaidServiceKind) :=
  ⟨{ source := art74Text
     methods := [.literal]
     conclusion := "第 74 条明列生产、技术、信息、文化、保险五类有偿服务，并以“等”保留同类有偿服务开放外延。"
     scopeNote := "仅对明列五项建立字面词项映射；其他有偿服务须由外部事实核定后方适用自愿原则。" },
   [.production, .technology, .information, .culture, .insurance]⟩

@[legal_model] def art74ListedServicesMapping :
    LegalModel.EnumerationMapping art74ListedServicesModel :=
  { entries :=
      [("生产", [.production]),
       ("技术", [.technology]),
       ("信息", [.information]),
       ("文化", [.culture]),
       ("保险", [.insurance])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def art96ActionsModel : LegalModel (List EnforcementAction) :=
  ⟨{ source := art96Text
     methods := [.literal]
     conclusion := "第 96 条规定有关人民政府责令改正、返还违法收取费用及情节严重时的行政处分（民事赔偿责任另项判断）。"
     scopeNote := "不替代民事损失数额核算或行政处分具体种类。" },
   [.orderRectify, .orderReturn, .adminDiscipline]⟩

@[legal_model] def art96ActionsMapping : LegalModel.EnumerationMapping art96ActionsModel :=
  { entries :=
      [("责令改正", [.orderRectify]),
       ("返还其违法收取的费用", [.orderReturn]),
       ("行政处分", [.adminDiscipline])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 判断是否构成违反第 74 条的强迫接受有偿服务行为；服务类别未核定时保持 `.undetermined`。 -/
@[legal_model] def art74Violation (subject : Option ProtectedSubject)
    (service : Option PaidServiceKind) (forced : FactStatus) : FactStatus :=
  let serviceKnown : FactStatus := match service with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [isFarmerOrOrgScope subject, serviceKnown, forced]

/-- 第 96 条基础责任：有关人民政府责令改正并返还违法收取的费用（正整数分）。 -/
@[legal_model] def art96RefundFen (violation : FactStatus) (feeFen : Nat) : Option Nat :=
  if violation = .established && feeFen > 0 then some feeFen else none

/-- 第 96 条加重行政处分：须同时满足违法成立、情节严重且存在直接责任人员。 -/
@[legal_model] def art96Discipline (violation serious responsibleHead otherDirect : FactStatus) :
    FactStatus :=
  FactStatus.all [violation, serious, responsibleHead.or otherDirect]

/-- 第 96 条民事赔偿责任：独立于“情节严重”，取决于违法成立且造成农民或组织损失。 -/
@[legal_model] def art96Damages (violation causedLoss : FactStatus) : FactStatus :=
  violation.and causedLoss

@[legal_model] def art74And96Binding :=
  LegalModel.mk
    { source := art96Text
      methods := [.literal, .systematic]
      supporting :=
        [⟨art74Text, .relatedProvision, "有偿服务自愿原则与禁止强迫规则。"⟩,
         ⟨art98Text, .relatedProvision, "国有农林牧渔场承包经营职工适用农民条款。"⟩]
      conclusion := "强迫农民或农业生产经营组织接受有偿服务的，由有关人民政府责令改正并返还违法收取费用；行政处分以“情节严重”为法定门槛；造成损失的独立承担赔偿责任。"
      scopeNote := "未量化“情节严重”的裁量基准，不代替具体损害赔偿额计算。"
      assumptions := ["返还费用为已核定的正整数分；未确认违法或费用为 0 分时 fail-closed 返回 none。"]
      externalFacts := ["相对人主体类别、是否属有偿服务、是否存在强迫、违法收费额、情节是否严重、直接责任人员与损失事实。"] }
    (art74Violation, art96RefundFen, art96Discipline, art96Damages)

/-- 第 74 条强迫接受有偿服务违法的全称充要条件。 -/
theorem art74_violation_iff (s : ProtectedSubject) (svc : PaidServiceKind) (forced : FactStatus) :
    art74Violation (some s) (some svc) forced = .established ↔
      (s = .farmer ∨ s = .stateFarmContractWorker ∨ s = .agriculturalOrganization) ∧
      forced = .established := by
  cases s <;> cases svc <;> cases forced <;> decide

/-- 第 96 条三层阶梯责任的充要条件。 -/
theorem art96_graduated_liability_iff (v serious h r loss : FactStatus) (fee out : Nat) :
    (art96RefundFen v fee = some out ↔ v = .established ∧ fee > 0 ∧ out = fee) ∧
    (art96Discipline v serious h r = .established ↔
      v = .established ∧ serious = .established ∧ (h = .established ∨ r = .established)) ∧
    (art96Damages v loss = .established ↔ v = .established ∧ loss = .established) := by
  refine ⟨?_, ?_, ?_⟩
  · unfold art96RefundFen
    constructor
    · intro h
      split at h
      · rename_i hc
        cases h
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
        exact ⟨hc.1, hc.2, rfl⟩
      · cases h
    · rintro ⟨rfl, hf, rfl⟩
      simp [hf]
  · cases v <;> cases serious <;> cases h <;> cases r <;> decide
  · cases v <;> cases loss <;> decide

/-- 第 96 条返还费用空值分支：违法未确立或费用为 0 分时返回 `none`。 -/
theorem art96_refund_none_iff (v : FactStatus) (fee : Nat) :
    art96RefundFen v fee = none ↔ v ≠ .established ∨ fee = 0 := by
  unfold art96RefundFen
  by_cases hv : v = .established
  · by_cases hf : fee > 0
    · simp [hv, hf]; omega
    · simp [hv, hf]; omega
  · simp [hv]

/-- 第 96 条“情节严重”门槛与第 93 条的对照：强迫收费未达“情节严重”时，
    仍须返还费用并在造成损失时承担赔偿责任，但阻断第 96 条行政处分；
    若情节严重未核定，则行政处分保持待定而非静默否定。 -/
theorem art96_serious_threshold_isolates_discipline (fee : Nat) (hfee : fee > 0) :
    art96RefundFen .established fee = some fee ∧
    art96Damages .established .established = .established ∧
    art96Discipline .established .negated .established .negated = .negated ∧
    art96Discipline .established .undetermined .established .negated = .undetermined ∧
    art93DisciplineBroad .established .established .negated = .established := by
  simp [art96RefundFen, hfee, art96Damages, art96Discipline, art93DisciplineBroad,
    FactStatus.and, FactStatus.or, FactStatus.all]

/-! ## 六、共享动作概念的本专题解释适配 -/

/-- 将本专题第 93、95、96 条的法定行政处置与处分动作映射到共享抽象动作词表；
    各动作的主体、触发前提与法律效果仍严格受各自条文解释约束。 -/
@[legal_model] def enforcementActionConcepts :
    LegalModel (EnforcementAction → List CnLaw.Semantics.Shared.ActionVocabulary.Action) :=
  LegalModel.mk
    { source := art93Text
      methods := [.literal, .systematic]
      supporting :=
        [⟨art95Text, .relatedProvision, "乡（镇）人民政府责令改正并退还违法收取的资金。"⟩,
         ⟨art96Text, .relatedProvision, "有关人民政府责令改正、返还费用及情节严重时给予行政处分。"⟩]
      conclusion := "制止、责令限期归还、折价偿还、责令改正对应采取行政处置措施（takeMeasure），公告对应公布（publish），行政处分对应处分（discipline）。"
      scopeNote := "仅记录跨专题抽象行为词义成分，不改变第 93、95、96 条各自的管辖机关与前置门槛。" }
    (fun
      | .stopViolation => [.takeMeasure]
      | .publicNotice => [.publish]
      | .orderReturn => [.takeMeasure]
      | .orderCompensateInKind => [.takeMeasure]
      | .orderRectify => [.takeMeasure]
      | .adminDiscipline => [.discipline])

/-! ## 七、有限必要的模型边界回归（匿名 example） -/

-- 第 67 条：未核定依据层级时，三种负担的依据状态均保持待定，不静默放行或否定。
example : hasArt67Basis .adminFee none = .undetermined ∧
    hasArt67Basis .fine none = .undetermined ∧
    hasArt67Basis .exaction none = .undetermined := by decide

-- 第 93 条：1 分钱款与 0 分钱款的临界对照，以及多渠道（钱款 + 人力折价 + 物力折价）合并核算。
example : art93RestitutionFen .established .established 1 0 0 = some 1 ∧
    art93RestitutionFen .established .established 0 0 0 = none ∧
    art93RestitutionFen .established .established 100 250 150 = some 500 := by decide

-- 第 73 条与第 95 条：零基数或票数越界 fail-closed；4 票中 2 票不通过、3 票通过；
-- 强迫以资代劳 1 分触发第 95 条退还，非农民范围的农业生产经营组织不落入第 95 条农民个人范围。
example : art73MajorityVote 0 0 = none ∧
    art73MajorityVote 5 4 = none ∧
    art73MajorityVote 2 4 = some false ∧
    art73MajorityVote 3 4 = some true ∧
    art95TownshipRefundFen (some .farmer) .established 1 = some 1 ∧
    art95TownshipRefundFen (some .stateFarmContractWorker) .established 1 = some 1 ∧
    art95TownshipRefundFen (some .agriculturalOrganization) .established 1 = none := by decide

-- 第 74 条与第 96 条：服务类别未知保持待定；强迫接受保险服务收取 1 分即触发返还。
example : art74Violation (some .farmer) none .established = .undetermined ∧
    art74Violation (some .agriculturalOrganization) (some .insurance) .established = .established ∧
    art96RefundFen .established 1 = some 1 ∧
    art96RefundFen .established 0 = none := by decide

/-- 第 73 条仅复用村民委员会的组织类别，具体主体及筹资筹劳权限仍依本条核定。 -/
@[legal_model, legal_organization_use] def art73ActorsRefs :
    CnLaw.Organization.OrganizationReferences art73ActorsMapping :=
  ⟨fun
    | .villagersCommittee => some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.villageCommitteeType)
    | .ruralCollectiveOrg | .otherActor => none⟩

-- 核对本专题各引文的条、款定位，防止同条不同款或相邻条文错配。
example :
    [art67p1Text, art67p2Text, art67p3Text, art73p1Text, art73p2Text, art74Text,
      art93Text, art95Text, art96Text, art98Text].map
        (fun t => (t.provision.article, t.provision.paragraph)) =
    [(67, "1"), (67, "2"), (67, "3"), (73, "1"), (73, "2"), (74, "1"),
      (93, "1"), (95, "1"), (96, "1"), (98, "1")] := by rfl

-- 表决结果或主体缺失时保留待核状态。
example : optBoolStatus none = .undetermined ∧
    isFarmerScope none = .undetermined ∧ isFarmerOrOrgScope none = .undetermined := by decide

example : art73ActorsRefs.referent .villagersCommittee =
    some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.villageCommitteeType) := by rfl

end CnLaw.Semantics.Economic.Agriculture.FarmerBurdens
