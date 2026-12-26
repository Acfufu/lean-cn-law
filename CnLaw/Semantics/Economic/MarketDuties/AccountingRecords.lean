import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 会计法 · 核算链条、内部监督与责任梯度（2024 年修正）

`cn_05_004`，2024 年 6 月 28 日修正，2024 年 7 月 1 日施行。正文逐字取自仓库全国语料
`corpus/national/cn_05_004/articles/`（固定镜像 `lexifina/china-law@8cfb75cf` 的《会计法》），
版别身份见 `family`。

本专题覆盖四组规则：
1. 会计年度（第 11 条）与记账本位币、编报货币（第 12 条）；
2. 单向核算证据链（第 14 条第 4、5 款，第 15 条第 1 款，第 20 条第 1 款）及签署人（第 21 条）、文字（第 22 条）；
3. 内部会计监督开放列举（第 25 条）与出纳兼任封闭列举（第 35 条第 2 款）；
4. 会计机构负责人资格析取（第 36 条）、禁业期限（第 38 条、第 40 条第 3 款、第 41 条）及第 40、41、42 条
   2024 年修正后的精确整数「分」（1 元 = 100 分）罚款档位与边界关系。

不评价个案是否构成违法，不定罪，不决定罚款，亦不从不同条款的罚款区间交叠推出同一行为并罚。
-/
namespace CnLaw.Semantics.MarketDuties.AccountingRecords
open CnLaw CnLaw.Organization

inductive Revision where
  | v2024
  deriving DecidableEq, Repr

@[legal_auxiliary "全国目录固定正文摘要，不替代逐条核对"]
def edition : Edition.Version :=
  ⟨"cn_05_004", "lexifina/china-law@8cfb75cf/法律/会计法",
   "08ee07ff995a8d9d3c22b7ebac60ba9bda44c59f58186b3b5b8100b70bc60dfe", 20240701, none⟩

@[legal_edition_family] def family : Edition.Family Revision :=
  let r : Edition.Reference := ⟨edition.instrument, "2024-07-01"⟩
  ⟨r.instrument, [(.v2024, ⟨r, "中华人民共和国会计法"⟩)], by decide, by decide,
   by decide, by decide, [(.v2024, ⟨r, edition⟩)]⟩

/-! ## 第 11 条：会计年度是单值约束 -/

@[legal_source] def art11p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 11 "1"
  quotation := "会计年度自公历1月1日起至12月31日止。"

/-- 起、止两端口径分别核验，第三个参数留给「行业另有规定」的主张：
本条没有这样的口子，因此它不改变结论。 -/
@[legal_model] def fiscalYear : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art11p1
     methods := [.literal]
     conclusion := "会计年度固定为公历 1 月 1 日至 12 月 31 日；本条未授权任何行业或单位另定起止。"
     scopeNote := "只核验会计年度起止，不涉及纳税年度、财政年度或会计分期假设。"
     externalFacts := ["主张的会计年度起月是否为 1 月、止月是否为 12 月、是否存在行业另行规定主张。"] },
   fun starts ends _ => starts.and ends⟩

theorem fiscal_year_iff (s e x : FactStatus) :
    fiscalYear.expected s e x = .established ↔ s = .established ∧ e = .established := by
  cases s <;> cases e <;> cases x <;> decide

/-- 「行业特殊另行规定」在本条不产生第二个可选年度。 -/
theorem fiscal_year_has_no_sector_override (s e x y : FactStatus) :
    fiscalYear.expected s e x = fiscalYear.expected s e y := rfl

/-! ## 第 12 条：记账本位币可选，编报货币须折算为人民币 -/

@[legal_auxiliary "本专题的枚举取值，只用于区分记账本位币选择情形，不自动认定法律含义"] inductive CurrencyChoice where
  | renminbi
  | singleForeign
  | severalForeign
  deriving DecidableEq, Repr

@[legal_source] def art12p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 12 "1"
  quotation := "会计核算以人民币为记账本位币。"

@[legal_source] def art12p2 : LawSource.SourceText where
  provision := .fromFamily family .v2024 12 "2"
  quotation := "业务收支以人民币以外的货币为主的单位，可以选定其中一种货币作为记账本位币，但是编报的财务会计报告应当折算为人民币。"

/-- 第二个参数是「业务收支以人民币以外的货币为主」这一外部事实。 -/
@[legal_model] def bookCurrency : LegalModel (CurrencyChoice → FactStatus → FactStatus) :=
  ⟨{ source := art12p2
     supporting := [⟨art12p1, .relatedProvision, "第 1 款给出人民币的默认地位。"⟩]
     methods := [.literal]
     conclusion := "外币记账须以人民币以外的货币为主，并只能选定其中一种；选两种及以上即违反第 2 款。"
     scopeNote := "只核验记账本位币的选择，不核验折算汇率与折算差额的处理。"
     externalFacts := ["业务收支是否以人民币以外的货币为主、实际选定的记账本位币种类。"] },
   fun choice dominant =>
     match choice with
     | .renminbi => .established
     | .singleForeign => dominant
     | .severalForeign => .negated⟩

theorem only_one_functional_currency (d : FactStatus) :
    bookCurrency.expected .severalForeign d = .negated := rfl

theorem single_foreign_requires_dominant (d : FactStatus) :
    bookCurrency.expected .singleForeign d = d := rfl

/-- 第 12 条第 2 款编报货币核验：第一个参数为所选记账本位币，第二个参数为「编报的财务会计报告已折算为人民币」外部事实。
记账本位币的选择不免除折算为人民币的义务；未折算为人民币即违反本款。 -/
@[legal_model] def reportingCurrency : LegalModel (CurrencyChoice → FactStatus → FactStatus) :=
  ⟨{ source := art12p2
     supporting := [⟨art12p1, .relatedProvision, "第 1 款确立人民币记账本位币基准。"⟩]
     methods := [.literal]
     conclusion := "编报的财务会计报告应当折算为人民币；未折算为人民币即违反第 2 款，且记账本位币选择不改变该项义务。"
     scopeNote := "只核验编报货币是否为人民币（含已折算为人民币），不核验折算汇率与折算差额处理。"
     externalFacts := ["实际选定的记账本位币种类、编报的财务会计报告是否已折算为人民币。"] },
   fun _ reportedInRmb => reportedInRmb⟩

theorem reporting_currency_iff (c : CurrencyChoice) (rmb : FactStatus) :
    reportingCurrency.expected c rmb = .established ↔ rmb = .established := Iff.rfl

theorem reporting_currency_negated_non_rmb (c : CurrencyChoice) :
    reportingCurrency.expected c .negated = .negated := rfl

theorem reporting_currency_independent_of_book_currency (c₁ c₂ : CurrencyChoice) (rmb : FactStatus) :
    reportingCurrency.expected c₁ rmb = reportingCurrency.expected c₂ rmb := rfl

/-! ## 第 14 条第 5 款、第 15 条第 1 款、第 20 条第 1 款：单向证据链 -/

@[legal_auxiliary "本专题的枚举取值，显式区分经济业务事项、原始凭证、记账凭证、会计账簿与财务会计报告五个环节"] inductive DocStage where
  | businessEvent
  | originalVoucher
  | accountingVoucher
  | bookEntry
  | report
  deriving DecidableEq, Repr

@[legal_source] def art14p5 : LawSource.SourceText where
  provision := .fromFamily family .v2024 14 "5"
  quotation := "记账凭证应当根据经过审核的原始凭证及有关资料编制。"

@[legal_source] def art15p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 15 "1"
  quotation := "会计账簿登记，必须以经过审核的会计凭证为依据，并符合有关法律、行政法规和国家统一的会计制度的规定。会计账簿包括总账、明细账、日记账和其他辅助性账簿。"

@[legal_source] def art20p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 20 "1"
  quotation := "财务会计报告应当根据经过审核的会计账簿记录和有关资料编制，并符合本法和国家统一的会计制度关于财务会计报告的编制要求、提供对象和提供期限的规定；其他法律、行政法规另有规定的，从其规定。"

/-- 第二个参数是「该环节法定上游输入已经审核」：
经济业务事项与填制/取得原始凭证本身处于上游审核之前；
记账凭证须依据经过审核的原始凭证（第 14 条第 5 款），会计账簿须依据经过审核的会计凭证（第 15 条第 1 款），
财务会计报告须依据经过审核的会计账簿记录（第 20 条第 1 款）。 -/
@[legal_model] def auditedInput : LegalModel (DocStage → FactStatus → FactStatus) :=
  ⟨{ source := art14p5
     supporting := [⟨art15p1, .relatedProvision, "账簿登记的输入是经过审核的会计凭证。"⟩,
                    ⟨art20p1, .relatedProvision, "财务会计报告的输入是经过审核的会计账簿记录。"⟩]
     methods := [.literal, .systematic]
     conclusion := "记账凭证、会计账簿登记与财务会计报告三个下游环节均以未经审核的上游输入为违反；经济业务事项与填制原始凭证阶段不适用该项上游审核前提。"
     scopeNote := "显式区分原始凭证与记账凭证；只核验上游输入是否经过审核，不核验审核是否尽职或报告提供期限。"
     externalFacts := ["所处核算环节、对应法定上游输入（原始凭证/会计凭证/会计账簿记录）是否经过审核。"] },
   fun stage audited =>
     match stage with
     | .businessEvent => .established
     | .originalVoucher => .established
     | .accountingVoucher => audited
     | .bookEntry => audited
     | .report => audited⟩

theorem event_starts_the_chain : auditedInput.expected .businessEvent .negated = .established := rfl

theorem accounting_voucher_needs_audited_original :
    auditedInput.expected .accountingVoucher .negated = .negated := rfl

theorem report_needs_audited_ledger :
    auditedInput.expected .report .negated = .negated := rfl

theorem every_downstream_stage_needs_audit (s : DocStage) :
    auditedInput.expected s .negated = .negated ↔
      s = .accountingVoucher ∨ s = .bookEntry ∨ s = .report := by
  cases s <;> decide

/-! ## 第 14 条第 4 款：不得涂改，金额错误只能重开 -/

@[legal_auxiliary "本专题的枚举取值，区分原始凭证金额错误与其他内容错误"] inductive VoucherError where
  | amount
  | other
  deriving DecidableEq, Repr

@[legal_auxiliary "本专题的枚举取值，区分重开、更正并盖章与直接涂改三种处理方式"] inductive VoucherFix where
  | reissue
  | correctWithSeal
  | alteration
  deriving DecidableEq, Repr

@[legal_source] def art14p4 : LawSource.SourceText where
  provision := .fromFamily family .v2024 14 "4"
  quotation := "原始凭证记载的各项内容均不得涂改；原始凭证有错误的，应当由出具单位重开或者更正，更正处应当加盖出具单位印章。原始凭证金额有错误的，应当由出具单位重开，不得在原始凭证上更正。"

/-- 原始凭证各项内容均不得涂改；金额错误只能由出具单位重开；非金额错误可重开或更正并加盖出具单位印章。 -/
@[legal_model] def voucherCorrection : LegalModel (VoucherError → VoucherFix → FactStatus) :=
  ⟨{ source := art14p4
     methods := [.literal]
     conclusion := "原始凭证各项内容均不得涂改；金额错误必须由出具单位重开、不得在原始凭证上更正；非金额错误可重开或更正并加盖出具单位印章。"
     scopeNote := "只核验更正方式，不核验出错原因、责任或是否另行追责。"
     externalFacts := ["错误是否涉及金额、实际采用的更正或涂改方式。"] },
   fun error fix =>
     match error, fix with
     | _, .alteration => .negated
     | .amount, .reissue => .established
     | .amount, .correctWithSeal => .negated
     | .other, .reissue => .established
     | .other, .correctWithSeal => .established⟩

theorem alteration_always_barred (e : VoucherError) :
    voucherCorrection.expected e .alteration = .negated := by
  cases e <;> rfl

theorem amount_error_must_be_reissued :
    voucherCorrection.expected .amount .correctWithSeal = .negated := rfl

theorem other_error_may_be_corrected :
    voucherCorrection.expected .other .correctWithSeal = .established := rfl

theorem voucher_correction_iff (e : VoucherError) (f : VoucherFix) :
    voucherCorrection.expected e f = .established ↔
      f = .reissue ∨ (e = .other ∧ f = .correctWithSeal) := by
  cases e <;> cases f <;> decide

/-! ## 第 21 条：总会计师增设一名签署岗位（未知保持待核） -/

@[legal_source] def art21p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 21 "1"
  quotation := "财务会计报告应当由单位负责人和主管会计工作的负责人、会计机构负责人（会计主管人员）签名并盖章；设置总会计师的单位，还须由总会计师签名并盖章。"

/-- 参数是「本单位是否设置总会计师」这一三值组织事实；事实待核时返回 `none`，不默认按未设置处理。 -/
@[legal_model] def requiredSigners : LegalModel (FactStatus → Option Nat) :=
  ⟨{ source := art21p1
     methods := [.literal]
     conclusion := "财务会计报告法定签署岗位基数为三项（单位负责人、主管会计工作的负责人、会计机构负责人）；设置总会计师的单位为四项；是否设置总会计师待核时返回 none。"
     scopeNote := "只核验法定签署岗位人数，不自动推导各岗位对应自然人互异，也不核验签名盖章真实性或代签。"
     externalFacts := ["本单位是否设置总会计师。"] },
   fun chief => match chief with
     | .established => some 4
     | .negated => some 3
     | .undetermined => none⟩

theorem base_signers_are_three : requiredSigners.expected .negated = some 3 := rfl

theorem chief_accountant_signers_are_four : requiredSigners.expected .established = some 4 := rfl

theorem undetermined_chief_accountant_is_none : requiredSigners.expected .undetermined = none := rfl

theorem chief_accountant_adds_exactly_one :
    requiredSigners.expected .established = (requiredSigners.expected .negated).map (· + 1) := rfl

/-! ## 第 22 条：中文必需，民族文字与外国文字并用须具备法定主体/地域前提 -/

@[legal_auxiliary "本专题的枚举取值，区分会计记录使用的文字组合"] inductive Script where
  | chinese
  | chineseAndMinority
  | chineseAndForeign
  | minorityOnly
  | foreignOnly
  deriving DecidableEq, Repr

@[legal_source] def art22p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 22 "1"
  quotation := "会计记录的文字应当使用中文。在民族自治地方，会计记录可以同时使用当地通用的一种民族文字。在中华人民共和国境内的外商投资企业、外国企业和其他外国组织的会计记录可以同时使用一种外国文字。"

/-- 中文始终必需；同时使用当地通用的一种民族文字须处于民族自治地方（`inMinorityRegion`）；
同时使用一种外国文字须为中华人民共和国境内的外商投资企业、外国企业或其他外国组织（`isForeignEntity`）。 -/
@[legal_model] def scriptRule : LegalModel (Script → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art22p1
     methods := [.literal]
     conclusion := "中文是会计记录的必需要素，单独使用民族文字或外国文字均违反本条；与中文同时使用当地通用民族文字须在民族自治地方，同时使用一种外国文字须属境内涉外法定主体。"
     scopeNote := "只核验文字组合与法定地域/主体资格前提，不核验具体语种是否属当地通用或翻译准确性。"
     externalFacts := ["会计记录实际使用的文字组合、是否处于民族自治地方、是否属境内外商投资企业/外国企业/其他外国组织。"] },
   fun script inMinorityRegion isForeignEntity =>
     match script with
     | .chinese => .established
     | .chineseAndMinority => inMinorityRegion
     | .chineseAndForeign => isForeignEntity
     | .minorityOnly => .negated
     | .foreignOnly => .negated⟩

theorem minority_alone_is_not_enough (r f : FactStatus) :
    scriptRule.expected .minorityOnly r f = .negated := rfl

theorem foreign_alone_is_not_enough (r f : FactStatus) :
    scriptRule.expected .foreignOnly r f = .negated := rfl

theorem minority_coscript_requires_autonomous_region (r f : FactStatus) :
    scriptRule.expected .chineseAndMinority r f = r := rfl

theorem foreign_coscript_requires_foreign_entity (r f : FactStatus) :
    scriptRule.expected .chineseAndForeign r f = f := rfl

theorem chinese_is_always_required (s : Script) (r f : FactStatus) :
    scriptRule.expected s r f = .established ↔
      s = .chinese ∨
      (s = .chineseAndMinority ∧ r = .established) ∨
      (s = .chineseAndForeign ∧ f = .established) := by
  cases s <;> cases r <;> cases f <;> decide

/-! ## 第 25 条与第 35 条第 2 款：开放列举对封闭列举 -/

@[legal_auxiliary "本专题的枚举取值，对应第 25 条五项内部会计监督要求"] inductive ControlItem where
  | separationOfDuties
  | majorDecisions
  | propertyInventory
  | internalAudit
  | treasuryOther
  deriving DecidableEq, Repr

@[legal_source] def art25p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 25 "1"
  quotation := "各单位应当建立、健全本单位内部会计监督制度，并将其纳入本单位内部控制制度。单位内部会计监督制度应当符合下列要求：\n（一）记账人员与经济业务事项和会计事项的审批人员、经办人员、财物保管人员的职责权限应当明确，并相互分离、相互制约；\n（二）重大对外投资、资产处置、资金调度和其他重要经济业务事项的决策和执行的相互监督、相互制约程序应当明确；\n（三）财产清查的范围、期限和组织程序应当明确；\n（四）对会计资料定期进行内部审计的办法和程序应当明确；\n（五）国务院财政部门规定的其他要求。"

/-- `.established` 表示本条前四项明确列举，`.undetermined` 表示第（五）项留给国务院财政部门补充，
因此本条属于开放列举，不能推出「只有前四项」。 -/
@[legal_model] def controlEnumerated : LegalModel (ControlItem → FactStatus) :=
  ⟨{ source := art25p1
     methods := [.literal]
     conclusion := "各单位须建立健全内部会计监督制度并纳入内部控制制度；前四项由本条列举，第（五）项为国务院财政部门规定的其他要求，属于开放列举。"
     scopeNote := "只核验列举开放性结构，不核验具体单位制度内容是否已纳入内控或满足各项要求。"
     externalFacts := ["被主张的内部监督要求是否属于本条前四项或国务院财政部门另行规定的其他要求。"] },
   fun item =>
     match item with
     | .treasuryOther => .undetermined
     | _ => .established⟩

theorem internal_control_list_is_open :
    controlEnumerated.expected .treasuryOther = .undetermined := rfl

@[legal_auxiliary "本专题的枚举取值，区分第 35 条第 2 款明确禁止出纳兼任的六项工作与清单外其他工作"] inductive CashierPost where
  | review
  | archive
  | incomeLedger
  | expenseLedger
  | costLedger
  | claimDebtLedger
  | otherNonListed
  deriving DecidableEq, Repr

@[legal_source] def art35p2 : LawSource.SourceText where
  provision := .fromFamily family .v2024 35 "2"
  quotation := "出纳人员不得兼任稽核、会计档案保管和收入、支出、费用、债权债务账目的登记工作。"

/-- 六项逐一否定，且没有「等」字：六项内由本款直接禁止（`.negated`），
清单外工作（`.otherNonListed`）不被本款本身禁止（`.established`，其他条文或内控限制另核）。 -/
@[legal_model] def cashierMayHold : LegalModel (CashierPost → FactStatus) :=
  ⟨{ source := art35p2
     methods := [.literal]
     conclusion := "出纳人员不得兼任稽核、会计档案保管以及收入、支出、费用、债权债务账目登记；六项为封闭列举，清单外岗位不因本款而被禁止。"
     scopeNote := "只核验本款六项封闭禁止范围，不核验其他条文或单位内部控制制度对一人多岗的其他限制。"
     externalFacts := ["出纳人员实际兼任的岗位是否落入本款六项工作。"] },
   fun post =>
     match post with
     | .otherNonListed => .established
     | _ => .negated⟩

theorem cashier_ban_covers_every_listed_post (p : CashierPost) :
    cashierMayHold.expected p = .negated ↔ p ≠ .otherNonListed := by
  cases p <;> decide

theorem cashier_unlisted_post_not_barred_by_art35p2 :
    cashierMayHold.expected .otherNonListed = .established := rfl

/-! ## 第 36、38、40、41 条：资格析取与禁业期限（未知保持待核） -/

@[legal_auxiliary "本专题的枚举取值，区分会计机构负责人资格条件的满足情形"] inductive Credential where
  | title
  | threeYears
  | neither
  deriving DecidableEq, Repr

@[legal_source] def art36p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 36 "1"
  quotation := "会计人员应当具备从事会计工作所需要的专业能力。"

@[legal_source] def art36p2 : LawSource.SourceText where
  provision := .fromFamily family .v2024 36 "2"
  quotation := "担任单位会计机构负责人（会计主管人员）的，应当具备会计师以上专业技术职务资格或者从事会计工作三年以上经历。"

/-- 第 36 条第 2 款析取条件核验（第 1 款基本专业能力另由外部或 `MarketDuties.Organizations` 核定）。 -/
@[legal_model] def qualifiesAsHead : LegalModel (Credential → FactStatus) :=
  ⟨{ source := art36p2
     supporting := [⟨art36p1, .relatedProvision, "第 1 款为一般会计人员专业能力基础要求。"⟩]
     methods := [.literal]
     conclusion := "担任单位会计机构负责人（会计主管人员）的附加资格条件为析取关系：具备会计师以上专业技术职务资格或者从事会计工作三年以上经历，满足其一即可。"
     scopeNote := "只核验两档附加资格的析取结构，不重复登记第 36 条覆盖分片（该条已由 MarketDuties.Organizations 登记），也不核验职称或年限证据。"
     externalFacts := ["是否具备会计师以上专业技术职务资格、是否从事会计工作满三年。"] },
   fun credential =>
     match credential with
     | .title => .established
     | .threeYears => .established
     | .neither => .negated⟩

theorem qualification_is_a_disjunction (c : Credential) :
    qualifiesAsHead.expected c = .established ↔ c = .title ∨ c = .threeYears := by
  cases c <;> decide

@[legal_auxiliary "禁业期限输出枚举：终身禁业、五年禁业、不触发禁业、事实待核（不静默降级）"] inductive BarDuration where
  | lifetime
  | fiveYears
  | none
  | pending
  deriving DecidableEq, Repr

@[legal_source] def art38p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 38 "1"
  quotation := "因有提供虚假财务会计报告，做假账，隐匿或者故意销毁会计凭证、会计账簿、财务会计报告，贪污，挪用公款，职务侵占等与会计职务有关的违法行为被依法追究刑事责任的人员，不得再从事会计工作。"

@[legal_source] def art40p3 : LawSource.SourceText where
  provision := .fromFamily family .v2024 40 "3"
  quotation := "会计人员有第一款所列行为之一，情节严重的，五年内不得从事会计工作。"

@[legal_source] def art41p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 41 "1"
  quotation := "伪造、变造会计凭证、会计账簿，编制虚假财务会计报告，隐匿或者故意销毁依法应当保存的会计凭证、会计账簿、财务会计报告的，由县级以上人民政府财政部门责令限期改正，给予警告、通报批评，没收违法所得，违法所得二十万元以上的，对单位可以并处违法所得一倍以上十倍以下的罚款，没有违法所得或者违法所得不足二十万元的，可以并处二十万元以上二百万元以下的罚款；对其直接负责的主管人员和其他直接责任人员可以处十万元以上五十万元以下的罚款，情节严重的，可以处五十万元以上二百万元以下的罚款；属于公职人员的，还应当依法给予处分；其中的会计人员，五年内不得从事会计工作；构成犯罪的，依法追究刑事责任。"

/-- 三个独立三值事实输入：
1. `criminal`：是否因第 38 条所列与会计职务有关的违法行为被依法追究刑事责任；
2. `art40SeriousAccounting`：是否属会计人员有第 40 条第 1 款所列行为且情节严重；
3. `art41Accounting`：是否属第 41 条所列行为中的会计人员。

当 `criminal = .established` 时恒为终身禁业（`.lifetime`）；
当 `criminal = .undetermined` 时恒返回 `.pending`，不静默降级为五年禁业或无禁业；
仅当 `criminal = .negated` 时，才依第 40 条第 3 款与第 41 条的强克莱尼析取决定五年禁业、无禁业或待核。 -/
@[legal_model] def disbarment : LegalModel (FactStatus → FactStatus → FactStatus → BarDuration) :=
  ⟨{ source := art38p1
     supporting := [⟨art40p3, .relatedProvision, "第 40 条第 3 款对情节严重的会计人员设五年禁业。"⟩,
                    ⟨art41p1, .relatedProvision, "第 41 条规定伪造变造等行为中的会计人员五年内不得从事会计工作。"⟩]
     methods := [.literal, .systematic]
     conclusion := "因第 38 条所列与会计职务相关违法行为被依法追究刑事责任的终身禁业；未追究该类刑事责任且触发第 40 条第 3 款或第 41 条会计人员禁业条件的，五年内不得从事会计工作；刑事追责状态待核时保持待核，不静默降级。"
     scopeNote := "只核验三项触发条件的优先序与未知闭环，不判断个案是否构成犯罪、是否情节严重或是否属于会计人员。"
     externalFacts := ["是否因第 38 条所列与会计职务相关违法行为被依法追究刑事责任、是否触发第 40 条第 3 款、是否属第 41 条中的会计人员。"] },
   fun criminal art40SeriousAccounting art41Accounting =>
     match criminal with
     | .established => .lifetime
     | .undetermined => .pending
     | .negated =>
       match art40SeriousAccounting.or art41Accounting with
       | .established => .fiveYears
       | .negated => .none
       | .undetermined => .pending⟩

theorem disbarment_lifetime_iff (c s a41 : FactStatus) :
    disbarment.expected c s a41 = .lifetime ↔ c = .established := by
  cases c <;> cases s <;> cases a41 <;> decide

theorem disbarment_five_years_iff (c s a41 : FactStatus) :
    disbarment.expected c s a41 = .fiveYears ↔
      c = .negated ∧ (s = .established ∨ a41 = .established) := by
  cases c <;> cases s <;> cases a41 <;> decide

theorem disbarment_none_iff (c s a41 : FactStatus) :
    disbarment.expected c s a41 = .none ↔
      c = .negated ∧ s = .negated ∧ a41 = .negated := by
  cases c <;> cases s <;> cases a41 <;> decide

theorem disbarment_undetermined_criminal_pending (s a41 : FactStatus) :
    disbarment.expected .undetermined s a41 = .pending := rfl

theorem criminal_conviction_bars_permanently :
    disbarment.expected .established .negated .negated = .lifetime := rfl

theorem serious_violation_bars_five_years :
    disbarment.expected .negated .established .negated = .fiveYears := rfl

theorem art41_accounting_bars_five_years :
    disbarment.expected .negated .negated .established = .fiveYears := rfl

theorem lifetime_does_not_collapse_to_five_years :
    disbarment.expected .established .established .established = .lifetime := rfl

/-! ## 第 40、41、42 条：2024 年修正后数额阶梯（单位：整数分，1 元 = 100 分） -/

@[legal_auxiliary "2024 年《会计法》定额罚款档位枚举，区分条款、主体与情节档次（第 42 条主体涵盖单位与个人违法行为人）"]
inductive PenaltyBand where
  | art40UnitGeneral
  | art40UnitSerious
  | art40PersonGeneral
  | art40PersonSerious
  | art41UnitFixed
  | art41PersonGeneral
  | art41PersonSerious
  | art42ViolatorGeneral
  | art42ViolatorSerious
  deriving DecidableEq, Repr

@[legal_auxiliary "法定罚款档位结构：显式区分裁量性（可以）、是否明列法定固定下限及整数分上下限"]
structure FineBandSpec where
  /-- 条文是否使用「可以」裁量处罚。 -/
  discretionary : Bool
  /-- 条文是否明列固定罚款下限（如「二十万元以下」无固定下限，记为 `false`）。 -/
  hasStatutoryFloor : Bool
  /-- 下限（分；无固定法定下限时为 `0`）。 -/
  minFen : Nat
  /-- 上限（分）。 -/
  maxFen : Nat
  deriving DecidableEq, Repr

@[legal_source] def art40p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 40 "1"
  quotation := "违反本法规定，有下列行为之一的，由县级以上人民政府财政部门责令限期改正，给予警告、通报批评，对单位可以并处二十万元以下的罚款，对其直接负责的主管人员和其他直接责任人员可以处五万元以下的罚款；情节严重的，对单位可以并处二十万元以上一百万元以下的罚款，对其直接负责的主管人员和其他直接责任人员可以处五万元以上五十万元以下的罚款；属于公职人员的，还应当依法给予处分：\n（一）不依法设置会计账簿的；\n（二）私设会计账簿的；\n（三）未按照规定填制、取得原始凭证或者填制、取得的原始凭证不符合规定的；\n（四）以未经审核的会计凭证为依据登记会计账簿或者登记会计账簿不符合规定的；\n（五）随意变更会计处理方法的；\n（六）向不同的会计资料使用者提供的财务会计报告编制依据不一致的；\n（七）未按照规定使用会计记录文字或者记账本位币的；\n（八）未按照规定保管会计资料，致使会计资料毁损、灭失的；\n（九）未按照规定建立并实施单位内部会计监督制度或者拒绝依法实施的监督或者不如实提供有关会计资料及有关情况的；\n（十）任用会计人员不符合本法规定的。"

@[legal_source] def art42p1 : LawSource.SourceText where
  provision := .fromFamily family .v2024 42 "1"
  quotation := "授意、指使、强令会计机构、会计人员及其他人员伪造、变造会计凭证、会计账簿，编制虚假财务会计报告或者隐匿、故意销毁依法应当保存的会计凭证、会计账簿、财务会计报告的，由县级以上人民政府财政部门给予警告、通报批评，可以并处二十万元以上一百万元以下的罚款；情节严重的，可以并处一百万元以上五百万元以下的罚款；属于公职人员的，还应当依法给予处分；构成犯罪的，依法追究刑事责任。"

/-- 2024 年《会计法》第 40、41、42 条各定额罚款档位（单位：分，1 元 = 100 分）：
- 第 40 条一般档：单位 ≤20 万元（无固定下限），个人 ≤5 万元（无固定下限）；
- 第 40 条情节严重：单位 20–100 万元，个人 5–50 万元；
- 第 41 条定额档：单位（无违法所得或不足 20 万元）20–200 万元；个人一般 10–50 万元，情节严重 50–200 万元；
- 第 42 条违法行为人（涵盖单位与个人）：一般 20–100 万元，情节严重 100–500 万元。
全部档位均为「可以」裁量罚款。 -/
@[legal_model] def bandRange : LegalModel (PenaltyBand → FineBandSpec) :=
  ⟨{ source := art41p1
     supporting := [⟨art40p1, .relatedProvision, "第 40 条第 1 款单位与责任人员一般档及情节严重档。"⟩,
                    ⟨art42p1, .relatedProvision, "第 42 条授意、指使、强令违法行为人一般档及情节严重档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "2024 年修正后各定额档均为可以并处/处以的裁量罚款；第 40 条一般档无固定下限，其单位上限 20 万元与第 40 条严重档、第 41 条定额档、第 42 条一般档下限相接，无十五万元断档；第 40 条严重档个人区间与第 41 条一般档个人区间在 10–50 万元交叠，但各自触发事实独立，不推出同案并罚。"
     scopeNote := "仅并列刻画法定罚款档位与端点关系，不涵盖责令限期改正、警告、通报批评、没收违法所得、公职人员处分与刑事追责，也不决定个案适用哪一档。"
     externalFacts := ["实际适用的条款、主体身份、情节是否严重及违法所得数额。"] },
   fun band =>
     match band with
     | .art40UnitGeneral => ⟨true, false, 0, 20000000⟩
     | .art40UnitSerious => ⟨true, true, 20000000, 100000000⟩
     | .art40PersonGeneral => ⟨true, false, 0, 5000000⟩
     | .art40PersonSerious => ⟨true, true, 5000000, 50000000⟩
     | .art41UnitFixed => ⟨true, true, 20000000, 200000000⟩
     | .art41PersonGeneral => ⟨true, true, 10000000, 50000000⟩
     | .art41PersonSerious => ⟨true, true, 50000000, 200000000⟩
     | .art42ViolatorGeneral => ⟨true, true, 20000000, 100000000⟩
     | .art42ViolatorSerious => ⟨true, true, 100000000, 500000000⟩⟩

/-- 第 41 条单位罚款完整分档规则（单位：分）：
违法所得达到 20 万元（`20000000` 分）以上的，并处违法所得 1 倍以上 10 倍以下罚款；
没有违法所得或不足 20 万元的，并处 20 万元以上 200 万元以下定额罚款。 -/
@[legal_model] def art41UnitFineRange : LegalModel (Nat → FineBandSpec) :=
  ⟨{ source := art41p1
     methods := [.literal]
     conclusion := "第 41 条对单位罚款以违法所得 20 万元（20000000 分）为界：不足 20 万元适用 20–200 万元定额档，达到 20 万元以上适用违法所得 1 倍至 10 倍档，在 20 万元临界点两档区间连续相接。"
     scopeNote := "仅建模第 41 条单位罚款金额分档与倍数上限，不涉及没收违法所得与其他附随处置。"
     externalFacts := ["经核定的违法所得金额（分）。"] },
   fun illegalIncomeFen =>
     if 20000000 ≤ illegalIncomeFen then
       ⟨true, true, illegalIncomeFen, 10 * illegalIncomeFen⟩
     else
       ⟨true, true, 20000000, 200000000⟩⟩

theorem all_bands_are_discretionary (b : PenaltyBand) :
    (bandRange.expected b).discretionary = true := by
  cases b <;> rfl

theorem art40_general_bands_have_no_fixed_floor :
    (bandRange.expected .art40UnitGeneral).hasStatutoryFloor = false ∧
    (bandRange.expected .art40PersonGeneral).hasStatutoryFloor = false := by
  decide

/-- 2024 年修正后，第 40 条一般档单位上限（20 万元 = 20000000 分）与第 41 条定额下限精确相接，不存在十五万元空档。 -/
theorem art40_unit_cap_meets_art41_fixed_floor :
    (bandRange.expected .art40UnitGeneral).maxFen = (bandRange.expected .art41UnitFixed).minFen ∧
    (bandRange.expected .art40UnitGeneral).maxFen = 20000000 := by
  decide

/-- 第 41 条 20 万元（20000000 分）临界点及 ±1 分邻域核验：
19999999 分走定额档（20000000–200000000 分）；20000000 分进入 1–10 倍档且上下限仍为 20000000–200000000 分（无断崖）；
20000001 分起 10 倍上限达 200000010 分，严格突破定额上限。 -/
theorem art41_unit_threshold_neighbors :
    art41UnitFineRange.expected 19999999 = ⟨true, true, 20000000, 200000000⟩ ∧
    art41UnitFineRange.expected 20000000 = ⟨true, true, 20000000, 200000000⟩ ∧
    art41UnitFineRange.expected 20000001 = ⟨true, true, 20000001, 200000010⟩ := by
  decide

/-- 全称倍数突破定理：只要违法所得严格高于 20 万元（20000000 分），第 41 条单位 10 倍罚款上限必严格高于 200 万元定额上限。 -/
theorem art41_multiple_exceeds_fixed_cap (income : Nat) (h : 20000000 < income) :
    (bandRange.expected .art41UnitFixed).maxFen < (art41UnitFineRange.expected income).maxFen := by
  have hge : 20000000 ≤ income := Nat.le_of_lt h
  simp [bandRange, art41UnitFineRange, hge]
  omega

/-- 第 40 条情节严重责任人员档（5–50 万元）与第 41 条一般责任人员档（10–50 万元）在 10 万元（10000000 分）处交叠；
两条款触发事实独立，区间交叠不表示同一行为并罚。 -/
theorem art40_serious_person_overlaps_art41_general_person :
    (bandRange.expected .art40PersonSerious).minFen ≤ 10000000 ∧
    10000000 ≤ (bandRange.expected .art40PersonSerious).maxFen ∧
    (bandRange.expected .art41PersonGeneral).minFen ≤ 10000000 ∧
    10000000 ≤ (bandRange.expected .art41PersonGeneral).maxFen := by
  decide

theorem art41_and_art42_share_the_same_floor :
    (bandRange.expected .art41UnitFixed).minFen = (bandRange.expected .art42ViolatorGeneral).minFen ∧
    (bandRange.expected .art41UnitFixed).minFen = 20000000 := by
  decide

/-- 第 40、41、42 条各自一般档与情节严重档均首尾相接（分别在 20 万、5 万、50 万、100 万元处接续）。 -/
theorem art40_art41_art42_tiers_contiguous :
    (bandRange.expected .art40UnitGeneral).maxFen = (bandRange.expected .art40UnitSerious).minFen ∧
    (bandRange.expected .art40PersonGeneral).maxFen = (bandRange.expected .art40PersonSerious).minFen ∧
    (bandRange.expected .art41PersonGeneral).maxFen = (bandRange.expected .art41PersonSerious).minFen ∧
    (bandRange.expected .art42ViolatorGeneral).maxFen = (bandRange.expected .art42ViolatorSerious).minFen := by
  decide

end CnLaw.Semantics.MarketDuties.AccountingRecords
