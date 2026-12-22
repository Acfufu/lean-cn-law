import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》场内委托、交收与交易所保障
2019-12-28 修订公布，2020-03-01 施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html

第106至108条按同一投资者、证券公司和订单分步核验。第114条第3款、第115条
第2款、第116条分别核对风险基金、自律和回避。各主体按相应法条核定。
事实冲突记未定。主体不符或未明时不对该人作肯定或否定评价。
-/

namespace CnLaw.Semantics.CivilCommercial.ExchangeTrading.OrdersAndSafeguards
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值合取的否定判据，供各分量证明复用"]
private theorem andNo (x y : FactStatus) :
    x.and y = .negated ↔ x = .negated ∨ y = .negated := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "三值析取的肯定判据，供各分量证明复用"]
private theorem orYes (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 书面、电话、自助终端和网络。一次委托可同时符合多个描述。 -/
@[legal_model, legal_non_action] inductive Channel where
  | writing | phone | terminal | network
  deriving DecidableEq

@[legal_model] def channels : LegalModel (List Channel) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 106 "1" "以书面、电话、自助终端、网络等方式"
     methods := [.literal]
     conclusion := "四种方式明列，等字保留其他方式。"
     scopeNote := "只列明文方式，不认定任意其他方式均可用。" },
   [.writing, .phone, .terminal, .network]⟩

@[legal_model] def channelTerms : LegalModel.EnumerationMapping channels :=
  { entries := [("书面", [.writing]), ("电话", [.phone]), ("自助终端", [.terminal]), ("网络", [.network])] }

/-- 核对投资者一侧。每项方式事实都指实际委托该证券公司代为买卖。 -/
@[legal_model] def mandate : LegalModel
    (FactStatus → FactStatus → FactStatus → (Channel → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 106 "1"
       "投资者应当与证券公司签订证券交易委托协议，并在证券公司实名开立账户，以书面、电话、自助终端、网络等方式，委托该证券公司代其买卖证券。"
     methods := [.literal]
     conclusion := "协议和实名开户须兼备，委托方式择一即可。"
     scopeNote := "核对同一证券公司，不由委托推定成交。"
     externalFacts := ["投资者身份、签约、实名开户、各明列方式的实际委托、其他合格方式的实际委托。"] },
   fun investor signed opened used other =>
     if investor = .established then
       (signed.and opened).and ((channels.expected.map used).foldr FactStatus.or other)
     else .undetermined⟩

theorem mandate_channels_complete (s o : FactStatus) (u : Channel → FactStatus) (x : FactStatus) :
    (mandate.expected .established s o u x = .established ↔
      (s = .established ∧ o = .established) ∧
      (u .writing = .established ∨ u .phone = .established ∨ u .terminal = .established ∨
       u .network = .established ∨ x = .established)) ∧
    (mandate.expected .established s o u x = .negated ↔
      (s = .negated ∨ o = .negated) ∨
      (u .writing = .negated ∧ u .phone = .negated ∧ u .terminal = .negated ∧
       u .network = .negated ∧ x = .negated)) := by
  simp [mandate, channels, FactStatus.and_eq_established_iff, andNo, orYes, FactStatus.or_eq_negated_iff]

theorem mandate_unlisted_route (x : FactStatus) :
    mandate.expected .established .established .established (fun _ => .negated) x = x := by
  cases x <;> rfl

/-- 先问证券公司是否负核对义务，再问有义务却未按规定核对。 -/
@[legal_model] def identityCheck : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 107 "1"
       "证券公司为投资者开立账户，应当按照规定对投资者提供的身份信息进行核对。"
     methods := [.literal]
     conclusion := "为投资者开户触发核对义务，实际核对只影响是否漏核。"
     scopeNote := "只查所提供身份信息的核对行为，不推定信息真实。"
     externalFacts := ["证券公司身份、为投资者开户、按规定核对。"] },
   fun broker opening checked =>
     if broker = .established then (opening, opening.and checked.not)
     else (.undetermined, .undetermined)⟩

theorem opening_check_omission (o c : FactStatus) :
    (identityCheck.expected .established o c).1 = o ∧
    ((identityCheck.expected .established o c).2 = .established ↔
      o = .established ∧ c = .negated) ∧
    ((identityCheck.expected .established o c).2 = .negated ↔
      o = .negated ∨ c = .established) := by
  cases o <;> cases c <;> decide

@[legal_model] def accountSupply : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 107 "2"
       "证券公司不得将投资者的账户提供给他人使用。"
     methods := [.literal]
     conclusion := "查所提供的是否为投资者账户及是否提供给他人使用，不要求他人已成交。"
     scopeNote := "只判证券公司的提供行为。"
     externalFacts := ["证券公司身份、账户归属、提供给他人使用。"] },
   fun broker owned supplied =>
     if broker = .established then owned.and supplied else .undetermined⟩

@[legal_model] def tradingAccount : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 107 "3"
       "投资者应当使用实名开立的账户进行交易。"
     methods := [.literal]
     conclusion := "核查投资者交易却未使用实名开立账户的情形。"
     scopeNote := "另有实名账户不证明本次使用。"
     externalFacts := ["投资者身份、实际交易、所用账户是否实名开立。"] },
   fun investor trades realName =>
     if investor = .established then trades.and realName.not else .undetermined⟩

theorem broker_account_supply_test (a p : FactStatus) :
    (accountSupply.expected .established a p = .established ↔ a = .established ∧ p = .established) ∧
    (accountSupply.expected .established a p = .negated ↔ a = .negated ∨ p = .negated) := by
  cases a <;> cases p <;> decide

theorem investor_traded_without_real_name (t r : FactStatus) :
    (tradingAccount.expected .established t r = .established ↔ t = .established ∧ r = .negated) ∧
    (tradingAccount.expected .established t r = .negated ↔ t = .negated ∨ r = .established) := by
  cases t <;> cases r <;> decide

/-- 即使已按规定核对，提供给他人使用仍单独命中禁令。 -/
example : identityCheck.expected .established .established .established = (.established, .negated) ∧
    accountSupply.expected .established .established .established = .established := by decide

/-- 前一分量查申报和参与，后一分量查是否有成交结果据以承担相应责任。 -/
@[legal_model] def brokerTrade : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 108 "1"
       "证券公司根据投资者的委托，按照证券交易规则提出交易申报，参与证券交易所场内的集中交易，并根据成交结果承担相应的清算交收责任。"
     methods := [.literal]
     conclusion := "依委托、依规则申报和参与集中交易合查。相应清算交收责任另据成交结果。"
     scopeNote := "不推定申报瑕疵使成交失效，不判责任金额。"
     externalFacts := ["证券公司身份、依委托、依规则申报、参与场内集中交易、存在据以交收的成交结果。"] },
   fun broker instructed declared participated result =>
     if broker = .established then ((instructed.and declared).and participated, result)
     else (.undetermined, .undetermined)⟩

theorem broker_execution_and_result (i d p r : FactStatus) :
    let out := brokerTrade.expected .established i d p r
    (out.1 = .established ↔ (i = .established ∧ d = .established) ∧ p = .established) ∧
    (out.1 = .negated ↔ (i = .negated ∨ d = .negated) ∨ p = .negated) ∧ out.2 = r := by
  simp [brokerTrade, FactStatus.and_eq_established_iff, andNo]

/-- 证券与资金是交收的两类对象。 -/
@[legal_model, legal_non_action] inductive Asset where
  | securities | funds
  deriving DecidableEq

@[legal_model] def assets : LegalModel (List Asset) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 108 "1" "证券和资金的清算交收"
     methods := [.literal]
     conclusion := "和字并列两类对象，不能任选其一。"
     scopeNote := "对象限清算交收，不扩至登记过户。" },
   [.securities, .funds]⟩

@[legal_model] def assetTerms : LegalModel.EnumerationMapping assets :=
  { entries := [("证券", [.securities]), ("资金", [.funds])] }

/-- 分列机构有交收依据但未完成规则要求的交收、未为证券公司客户办理证券登记过户。 -/
@[legal_model] def settlement : LegalModel
    (FactStatus → FactStatus → (Asset → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 108 "1"
       "证券登记结算机构根据成交结果，按照清算交收规则，与证券公司进行证券和资金的清算交收，并为证券公司客户办理证券的登记过户手续。"
     methods := [.literal]
     conclusion := "按成交结果分别核查两类交收是否齐备和证券登记过户是否办理。"
     scopeNote := "只查待办事项，不认定已逾期或应赔偿。"
     externalFacts := ["证券登记结算机构身份、据以办理的成交结果、逐类按规则与证券公司清算交收、为客户办理证券登记过户。"] },
   fun agency result settled transferred =>
     if agency = .established then
       (result.and (FactStatus.all (assets.expected.map settled)).not, result.and transferred.not)
     else (.undetermined, .undetermined)⟩

theorem clearing_legs_outstanding (r : FactStatus) (s : Asset → FactStatus) (t : FactStatus) :
    let pending := (settlement.expected .established r s t).1
    (pending = .established ↔ r = .established ∧
      (s .securities = .negated ∨ s .funds = .negated)) ∧
    (pending = .negated ↔ r = .negated ∨
      (s .securities = .established ∧ s .funds = .established)) := by
  simp only [settlement, assets, List.map, FactStatus.all, FactStatus.and_established, ↓reduceIte]
  cases r <;> cases s .securities <;> cases s .funds <;> decide

theorem clearing_transfer_outstanding (r : FactStatus) (s : Asset → FactStatus) (t : FactStatus) :
    ((settlement.expected .established r s t).2 = .established ↔ r = .established ∧ t = .negated) ∧
    ((settlement.expected .established r s t).2 = .negated ↔ r = .negated ∨ t = .established) := by
  simp only [settlement, ↓reduceIte]
  cases r <;> cases t <;> decide

example (i p : FactStatus) :
    brokerTrade.expected .established i .negated p .established = (.negated, .established) := by
  cases i <;> cases p <;> rfl

/-- 以已收存的同一笔基金为对象。分别查未专户存放和擅用。 -/
@[legal_model] def fundCustody : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 114 "3"
       "证券交易所应当将收存的风险基金存入开户银行专门账户，不得擅自使用。"
     methods := [.literal]
     conclusion := "专户存放与禁止擅用并行，存入专户不授权使用。"
     scopeNote := "只查已收存的风险基金，不从存款地点推断使用权限。"
     externalFacts := ["证券交易所身份、存入开户银行专门账户、实际使用、该次使用有无权限。"] },
   fun exchange deposited used authorized =>
     if exchange = .established then (deposited.not, used.and authorized.not)
     else (.undetermined, .undetermined)⟩

theorem fund_deposit_and_unauthorized_use (d u a : FactStatus) :
    let out := fundCustody.expected .established d u a
    out.1 = d.not ∧ (out.2 = .established ↔ u = .established ∧ a = .negated) ∧
    (out.2 = .negated ↔ u = .negated ∨ a = .established) := by
  simp only [fundCustody, ↓reduceIte]
  cases u <;> cases a <;> decide

example : fundCustody.expected .established .established .established .undetermined =
    (.negated, .undetermined) := by rfl

/-- 所查交易违反业务规则与交易所尚未采取任一处置的状态。 -/
@[legal_model] def selfRegulation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 115 "2"
       "在证券交易所从事证券交易，应当遵守证券交易所依法制定的业务规则。违反业务规则的，由证券交易所给予纪律处分或者采取其他自律管理措施。"
     methods := [.literal]
     conclusion := "在所交易须守依法制定的业务规则。违规时处分或其他自律措施任一路径可回应。"
     scopeNote := "只查本款交易场景的违规和未处置，不选定处分种类或排斥并用。"
     externalFacts := ["交易所身份、在该所交易、遵守依法制定的适用业务规则、该所给予纪律处分、该所采取其他自律管理措施。"] },
   fun exchange trading complies discipline other =>
     if exchange = .established then
       let breach := trading.and complies.not
       (breach, breach.and (discipline.or other).not)
     else (.undetermined, .undetermined)⟩

theorem exchange_rule_breach (t c d o : FactStatus) :
    ((selfRegulation.expected .established t c d o).1 = .established ↔
      t = .established ∧ c = .negated) ∧
    ((selfRegulation.expected .established t c d o).1 = .negated ↔
      t = .negated ∨ c = .established) := by
  simp only [selfRegulation, ↓reduceIte]
  cases t <;> cases c <;> decide

theorem exchange_response_missing (t c d o : FactStatus) :
    let pending := (selfRegulation.expected .established t c d o).2
    (pending = .established ↔ (t = .established ∧ c = .negated) ∧
      (d = .negated ∧ o = .negated)) ∧
    (pending = .negated ↔ (t = .negated ∨ c = .established) ∨
      (d = .established ∨ o = .established)) := by
  cases t <;> cases c <;> cases d <;> cases o <;> decide

/-- 交易所负责人及其他从业人员。 -/
@[legal_model, legal_non_action] inductive Staff where
  | head | otherWorker
  deriving DecidableEq

@[legal_model] def staffRoles : LegalModel (List Staff) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 116 "1" "证券交易所的负责人和其他从业人员"
     methods := [.literal]
     conclusion := "负责人以外的交易所从业人员也受本条约束。"
     scopeNote := "不扩及其他机构的工作人员。" },
   [.head, .otherWorker]⟩

@[legal_model] def roleTerms : LegalModel.EnumerationMapping staffRoles :=
  { entries := [("负责人", [.head]), ("其他从业人员", [.otherWorker])] }

/-- 利害关系涉及本人或亲属。 -/
@[legal_model, legal_non_action] inductive InterestParty where
  | oneself | relative
  deriving DecidableEq

@[legal_model] def interestParties : LegalModel (List InterestParty) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 116 "1" "与其本人或者其亲属有利害关系的"
     methods := [.literal]
     conclusion := "本人或亲属任一方的利害关系均可满足关系条件。"
     scopeNote := "不借用其他法律的亲属范围。" },
   [.oneself, .relative]⟩

@[legal_model] def partyTerms : LegalModel.EnumerationMapping interestParties :=
  { entries := [("本人", [.oneself]), ("亲属", [.relative])] }

/-- 无可确认的本条身份时返回未定，单独保留利害关系的判断。 -/
@[legal_model] def recusal : LegalModel
    (Option Staff → FactStatus → (InterestParty → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 116 "1"
       "证券交易所的负责人和其他从业人员执行与证券交易有关的职务时，与其本人或者其亲属有利害关系的，应当回避。"
     methods := [.literal]
     conclusion := "先看利害关系。对法定人员，还须正在执行与证券交易有关的职务才须回避。"
     scopeNote := "只判义务，不判是否已回避或违反义务的后果。"
     assumptions := ["身份不符、矛盾或未核以空值表示。"]
     externalFacts := ["所内身份、执行交易相关职务、对本人和亲属分别核定利害关系。"] },
   fun role duty related =>
     let interest := (interestParties.expected.map related).foldr FactStatus.or .negated
     (interest, if role.any (staffRoles.expected.contains ·) then duty.and interest else .undetermined)⟩

theorem recusal_unverified_role (d : FactStatus) (r : InterestParty → FactStatus) :
    (recusal.expected none d r).2 = .undetermined ∧
    ((recusal.expected none d r).1 = .established ↔
      r .oneself = .established ∨ r .relative = .established) ∧
    ((recusal.expected none d r).1 = .negated ↔
      r .oneself = .negated ∧ r .relative = .negated) := by
  simp [recusal, interestParties, orYes, FactStatus.or_eq_negated_iff]

theorem exchange_recusal_conditions (role : Staff) (d : FactStatus) (r : InterestParty → FactStatus) :
    let required := (recusal.expected (some role) d r).2
    (required = .established ↔ d = .established ∧
      (r .oneself = .established ∨ r .relative = .established)) ∧
    (required = .negated ↔ d = .negated ∨
      (r .oneself = .negated ∧ r .relative = .negated)) := by
  cases role <;> simp [recusal, staffRoles, interestParties, orYes, andNo,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_negated_iff]

example : recusal.expected (some .otherWorker) .established
    (fun | .oneself => .undetermined | .relative => .established) =
    (.established, .established) := by rfl

-- 身份不符和证据不足都不能直接给出否定评价。各次调用独立取任意事实。
example (who a b c d : FactStatus) (h : who ≠ .established)
    (u : Channel → FactStatus) (s : Asset → FactStatus) :
    mandate.expected who a b u c = .undetermined ∧
    identityCheck.expected who a b = (.undetermined, .undetermined) ∧
    accountSupply.expected who a b = .undetermined ∧
    tradingAccount.expected who a b = .undetermined ∧
    brokerTrade.expected who a b c d = (.undetermined, .undetermined) ∧
    settlement.expected who a s b = (.undetermined, .undetermined) ∧
    fundCustody.expected who a b c = (.undetermined, .undetermined) ∧
    selfRegulation.expected who a b c d = (.undetermined, .undetermined) := by
  simp [mandate, identityCheck, accountSupply, tradingAccount, brokerTrade, settlement,
    fundCustody, selfRegulation, h]

-- 实名开户且电话委托，并不能证明本次交易实际使用的账户实名开立。
example : mandate.expected .established .established .established
    (fun | .phone => .established | _ => .negated) .negated = .established ∧
    tradingAccount.expected .established .established .undetermined = .undetermined := by decide

-- 固定各判断的主法源及全部辅助法源位置，按条文顺序核对。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [channels.reading,
     mandate.reading,
     identityCheck.reading,
     accountSupply.reading,
     tradingAccount.reading,
     brokerTrade.reading,
     assets.reading,
     settlement.reading,
     fundCustody.reading,
     selfRegulation.reading,
     staffRoles.reading,
     interestParties.reading,
     recusal.reading].map
      (fun r => (pos r.source, r.supporting.map fun b => pos b.source)) =
    [((106, "1"), []),
     ((106, "1"), []),
     ((107, "1"), []),
     ((107, "2"), []),
     ((107, "3"), []),
     ((108, "1"), []),
     ((108, "1"), []),
     ((108, "1"), []),
     ((114, "3"), []),
     ((115, "2"), []),
     ((116, "1"), []),
     ((116, "1"), []),
     ((116, "1"), [])] := by rfl

end CnLaw.Semantics.CivilCommercial.ExchangeTrading.OrdersAndSafeguards
