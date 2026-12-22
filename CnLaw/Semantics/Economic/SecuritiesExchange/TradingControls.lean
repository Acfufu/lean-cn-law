import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 证券交易所的交易干预与交易结果保护
《中华人民共和国证券法》2019-12-28 修订公布，2020-03-01 施行。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html

每次核同一事件下的指定主体和措施。首参表示主体、对象对应且记录一致。
主体不符或记录冲突填否，不能确认填未定，两者均退回待核。
其余输入均为三值事实。输出只答所列问题，否定不推导反向权限或责任。
-/

namespace CnLaw.Semantics.SecuritiesExchange.TradingControls
open CnLaw CnLaw.Organization

@[legal_auxiliary "仅在输入记录确认匹配时返回计算值，否则保留三值逻辑的未定状态"]
private def checked (matched value : FactStatus) : FactStatus :=
  if matched = .established then value else .undetermined

/-- 核对实际发布即时行情且未经交易所许可的行为。 -/
@[legal_model] def quoteBreach :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 109 "2"
       "未经证券交易所许可，任何单位和个人不得发布证券交易即时行情。"
     methods := [.literal]
     conclusion := "核对实际发布即时行情且未经交易所许可的行为。"
     scopeNote := "限单位或个人发布证券交易即时行情，不判行情表或其他信息的使用权。"
     externalFacts := ["发布主体与行情对应、实际发布、交易所许可覆盖该次发布。"] },
   fun matched published permitted =>
     checked matched (published.and permitted.not)⟩

theorem exchange_quote_breach_status (matched published permitted : FactStatus) :
    quoteBreach.expected matched published permitted =
      if matched ≠ .established then .undetermined
      else if published = .established ∧ permitted = .negated then .established
      else if published = .negated ∨ permitted = .established then .negated
      else .undetermined := by
  cases matched <;> cases published <;> cases permitted <;> decide

/-- 滥用停牌与由此损害投资者合法权益须同时核实。 -/
@[legal_model] def suspensionAbuse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 110 "1"
       "上市公司可以向证券交易所申请其上市交易股票的停牌或者复牌，但不得滥用停牌或者复牌损害投资者的合法权益。"
     methods := [.literal]
     conclusion := "滥用停牌与由此损害投资者合法权益须同时核实。"
     scopeNote := "限上市公司自身上市交易股票的停牌，不从申请推定滥用。"
     externalFacts := ["公司和股票对应、滥用停牌、可归因的权益损害。"] },
   fun matched abuse harm =>
     checked matched (abuse.and harm)⟩

theorem issuer_suspension_abuse_status (matched abuse harm : FactStatus) :
    suspensionAbuse.expected matched abuse harm =
      if matched ≠ .established then .undetermined
      else if abuse = .established ∧ harm = .established then .established
      else if abuse = .negated ∨ harm = .negated then .negated
      else .undetermined := by
  cases matched <;> cases abuse <;> cases harm <;> decide

/-- 交易所决定停牌须核股票上市交易状态及业务规则依据。 -/
@[legal_model] def suspensionPower :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 110 "2"
       "证券交易所可以按照业务规则的规定，决定上市交易股票的停牌或者复牌。"
     methods := [.literal]
     conclusion := "交易所决定停牌须核股票上市交易状态及业务规则依据。"
     scopeNote := "只核交易所的停牌权限，不判复牌或实际决定。"
     externalFacts := ["交易所与股票对应、股票上市交易、业务规则允许该次停牌。"] },
   fun matched listed rules =>
     checked matched (listed.and rules)⟩

theorem exchange_suspension_power_status (matched listed rules : FactStatus) :
    suspensionPower.expected matched listed rules =
      if matched ≠ .established then .undetermined
      else if listed = .established ∧ rules = .established then .established
      else if listed = .negated ∨ rules = .negated then .negated
      else .undetermined := by
  cases matched <;> cases listed <;> cases rules <;> decide

/-- 取消交易须有法定突发事件导致的结果重大异常、照常交收的重大影响及业务规则依据。 -/
@[legal_model] def cancelPower :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 111 "2"
       "因前款规定的突发性事件导致证券交易结果出现重大异常，按交易结果进行交收将对证券交易正常秩序和市场公平造成重大影响的，证券交易所按照业务规则可以采取取消交易、通知证券登记结算机构暂缓交收等措施，并应当及时向国务院证券监督管理机构报告并公告。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 111 "1"
       "因不可抗力、意外事件、重大技术故障、重大人为差错等突发性事件而影响证券交易正常进行时",
       .relatedProvision, "前款突发事件由外部按开放范围核实，不要求已先采取停牌措施。"⟩]
     conclusion := "取消交易须有法定突发事件导致的结果重大异常、照常交收的重大影响及业务规则依据。"
     scopeNote := "只核交易所取消交易权限，不把暂缓交收通知当取消，不判断事后报告和公告。"
     externalFacts := ["交易所与交易对应、前款突发事件与重大异常的因果、按结果交收对正常秩序和市场公平的重大影响、业务规则允许取消。"] },
   fun matched abnormal impact rules =>
     checked matched ((abnormal.and impact).and rules)⟩

theorem exchange_cancellation_status (matched abnormal impact rules : FactStatus) :
    cancelPower.expected matched abnormal impact rules =
      if matched ≠ .established then .undetermined
      else if abnormal = .established ∧ impact = .established ∧ rules = .established then .established
      else if abnormal = .negated ∨ impact = .negated ∨ rules = .negated then .negated
      else .undetermined := by
  cases matched <;> cases abnormal <;> cases impact <;> cases rules <;> decide

/-- 第111条措施须依本条采取且造成所查损失，重大过错排除该款免责。 -/
@[legal_model] def incidentImmunity :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 111 "3"
       "证券交易所对其依照本条规定采取措施造成的损失，不承担民事赔偿责任，但存在重大过错的除外。"
     methods := [.literal]
     conclusion := "第111条措施须依本条采取且造成所查损失，重大过错排除该款免责。"
     scopeNote := "仅核交易所的本款民事赔偿免责，不反推赔偿成立。"
     externalFacts := ["交易所与损失记录对应、依第111条实际采取措施、该措施与损失的因果关系、交易所重大过错。"] },
   fun matched lawful caused gross =>
     checked matched ((lawful.and caused).and gross.not)⟩

theorem exchange_incident_immunity_status (matched lawful caused gross : FactStatus) :
    incidentImmunity.expected matched lawful caused gross =
      if matched ≠ .established then .undetermined
      else if lawful = .established ∧ caused = .established ∧ gross = .negated then .established
      else if lawful = .negated ∨ caused = .negated ∨ gross = .established then .negated
      else .undetermined := by
  cases matched <;> cases lawful <;> cases caused <;> cases gross <;> decide

/-- 对账户投资者限制交易须核该账户重大异常交易、需要和业务规则。 -/
@[legal_model] def accountRestriction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 112 "2"
       "证券交易所根据需要，可以按照业务规则对出现重大异常交易情况的证券账户的投资者限制交易，并及时报告国务院证券监督管理机构。"
     methods := [.literal]
     conclusion := "对账户投资者限制交易须核该账户重大异常交易、需要和业务规则。"
     scopeNote := "仅核该项限制权限，不推断已限制或已报告。"
     externalFacts := ["交易所、投资者与账户对应、该账户出现重大异常交易情况、限制需要、业务规则允许。"] },
   fun matched abnormal need rules =>
     checked matched ((abnormal.and need).and rules)⟩

theorem exchange_account_restriction_status (matched abnormal need rules : FactStatus) :
    accountRestriction.expected matched abnormal need rules =
      if matched ≠ .established then .undetermined
      else if abnormal = .established ∧ need = .established ∧ rules = .established then .established
      else if abnormal = .negated ∨ need = .negated ∨ rules = .negated then .negated
      else .undetermined := by
  cases matched <;> cases abnormal <;> cases need <;> cases rules <;> decide

/-- 市场出现重大异常波动时，交易所可依业务规则限制交易。 -/
@[legal_model] def marketRestriction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 113 "1"
       "出现重大异常波动的，证券交易所可以按照业务规则采取限制交易、强制停牌等处置措施，并向国务院证券监督管理机构报告；"
     methods := [.literal]
     conclusion := "市场出现重大异常波动时，交易所可依业务规则限制交易。"
     scopeNote := "只核限制交易权限，不判强制停牌、临时停市或报告。"
     externalFacts := ["交易所与市场对应、重大异常波动、业务规则允许相应限制。"] },
   fun matched volatility rules =>
     checked matched (volatility.and rules)⟩

theorem exchange_volatility_restriction_status (matched volatility rules : FactStatus) :
    marketRestriction.expected matched volatility rules =
      if matched ≠ .established then .undetermined
      else if volatility = .established ∧ rules = .established then .established
      else if volatility = .negated ∨ rules = .negated then .negated
      else .undetermined := by
  cases matched <;> cases volatility <;> cases rules <;> decide

/-- 两项权限可分别成立。共同固定交易所、对象及各自规则依据。 -/
theorem exchange_restrictions_separate (need : FactStatus) :
    (accountRestriction.expected .established .negated need .established,
     marketRestriction.expected .established .established .established) =
      (.negated, .established) ∧
    (accountRestriction.expected .established .established need .established,
     marketRestriction.expected .established .negated .established) =
      (need, .negated) := by
  cases need <;> decide

/-- 第113条措施须依本条采取且造成所查损失，重大过错排除该款免责。 -/
@[legal_model] def volatilityImmunity :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 113 "2"
       "证券交易所对其依照本条规定采取措施造成的损失，不承担民事赔偿责任，但存在重大过错的除外。"
     methods := [.literal]
     conclusion := "第113条措施须依本条采取且造成所查损失，重大过错排除该款免责。"
     scopeNote := "仅核交易所的本款民事赔偿免责，不反推赔偿成立。"
     externalFacts := ["交易所与损失记录对应、依第113条实际采取措施、该措施与损失的因果关系、交易所重大过错。"] },
   fun matched lawful caused gross =>
     checked matched ((lawful.and caused).and gross.not)⟩

theorem exchange_volatility_immunity_status (matched lawful caused gross : FactStatus) :
    volatilityImmunity.expected matched lawful caused gross =
      if matched ≠ .established then .undetermined
      else if lawful = .established ∧ caused = .established ∧ gross = .negated then .established
      else if lawful = .negated ∨ caused = .negated ∨ gross = .established then .negated
      else .undetermined := by
  cases matched <;> cases lawful <;> cases caused <;> cases gross <;> decide

/-- 就拟取消交易核对结果变更禁令，依规则交易受保护，第111条第2款取消权限成立时适用例外。 -/
@[legal_model] def resultProtection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 117 "1"
       "按照依法制定的交易规则进行的交易，不得改变其交易结果，但本法第一百一十一条第二款规定的除外。"
     methods := [.literal, .systematic]
     supporting := [⟨cancelPower.reading.source, .relatedProvision, "仅就取消交易调用明文转致的例外。"⟩]
     conclusion := "就拟取消交易核对结果变更禁令，依规则交易受保护，第111条第2款取消权限成立时适用例外。"
     scopeNote := "只判断该句对本次取消的禁止，不推断已取消、其他变更合法或违规交易者免责。"
     externalFacts := ["交易所与交易对应、按依法制定的交易规则交易、突发事件导致结果重大异常、照常交收的重大影响、业务规则允许取消。"] },
   fun matched regular abnormal impact rules =>
     checked matched (regular.and (cancelPower.expected matched abnormal impact rules).not)⟩

theorem exchange_result_protection_status (matched regular abnormal impact rules : FactStatus) :
    resultProtection.expected matched regular abnormal impact rules =
      if matched ≠ .established then .undetermined
      else if regular = .negated ∨
          (abnormal = .established ∧ impact = .established ∧ rules = .established) then .negated
      else if regular = .established ∧
          (abnormal = .negated ∨ impact = .negated ∨ rules = .negated) then .established
      else .undetermined := by
  cases matched <;> cases regular <;> cases abnormal <;> cases impact <;> cases rules <;> decide

/-- 即使重大异常和规则依据已明，交收影响待核仍不能确认取消权限或禁令。 -/
theorem exchange_settlement_impact_controls (impact : FactStatus) :
    (cancelPower.expected .established .established impact .established,
     resultProtection.expected .established .established .established impact .established) =
      (impact, impact.not) := by
  cases impact <;> decide

-- 依条款顺序锁定主引及各自的支持依据。
example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (loc r.source, r.supporting.map (fun x => loc x.source))
    [positions quoteBreach.reading,
     positions suspensionAbuse.reading,
     positions suspensionPower.reading,
     positions cancelPower.reading,
     positions incidentImmunity.reading,
     positions accountRestriction.reading,
     positions marketRestriction.reading,
     positions volatilityImmunity.reading,
     positions resultProtection.reading] =
    [((109, "2"), []),
     ((110, "1"), []),
     ((110, "2"), []),
     ((111, "2"), [(111, "1")]),
     ((111, "3"), []),
     ((112, "2"), []),
     ((113, "1"), []),
     ((113, "2"), []),
     ((117, "1"), [(111, "2")])] := by rfl

end CnLaw.Semantics.SecuritiesExchange.TradingControls
