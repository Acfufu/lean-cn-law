import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》交易场所与委托申报
2019-12-28 修订，2020-03-01 施行。第97、98条核场所，第106至108条核
同一投资者与同一证券公司的委托交易，第115条第2款核业务规则。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html

每次查一笔业务。各方行为独立取证，未核事实保留未定。主体不符或材料
互相矛盾时不能确认相应场景，不能据此作免责、处罚或交易效力判断。
-/

namespace CnLaw.Semantics.SecuritiesTrading.VenueAndOrders
open CnLaw CnLaw.Organization

/-- 仅表示场所种类，其他全国性场所的国务院批准证据另查。 -/
@[legal_model, legal_non_action] inductive Venue where
  | exchange
  | otherNational
  deriving DecidableEq

@[legal_model] def venueKinds : LegalModel (List Venue) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 97 "1"
       "证券交易所、国务院批准的其他全国性证券交易场所"
     methods := [.literal]
     conclusion := "分列交易所与其他全国性场所，类别本身不证明已获批准。"
     scopeNote := "仅取市场分层主体部分，批准限定在权限判断中落实。" },
   [.exchange, .otherNational]⟩

@[legal_model] def venueTerms : LegalModel.EnumerationMapping venueKinds :=
  { entries := [("证券交易所", [.exchange]), ("其他全国性证券交易场所", [.otherNational])] }

/-- 只判断设立不同市场层次的主体要件。不能定位到任一类别时传 none。 -/
@[legal_model] def tierAuthority : LegalModel (Option Venue → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 97 "1"
       "证券交易所、国务院批准的其他全国性证券交易场所可以根据证券品种、行业特点、公司规模等因素设立不同的市场层次。"
     methods := [.literal]
     conclusion := "国务院批准这一修饰语仅限定其他全国性证券交易场所。"
     scopeNote := "不核设立交易所本身的批准程序，也不封闭分层因素或推定必须分层。"
     externalFacts := ["场所类别及其他全国性场所是否获国务院批准。"] },
   fun kind approved => match kind with
    | some .exchange => .established
    | some .otherNational => approved
    | none => .undetermined⟩

theorem tier_approval_scope (k : Option Venue) (a : FactStatus) :
    (tierAuthority.expected k a = .established ↔
      k = some .exchange ∨ k = some .otherNational ∧ a = .established) ∧
    (tierAuthority.expected k a = .negated ↔
      k = some .otherNational ∧ a = .negated) := by
  cases k with
  | none => cases a <;> decide
  | some v => cases v <;> cases a <;> decide

theorem tier_unclassified (a : FactStatus) :
    tierAuthority.expected none a = .undetermined := by rfl

/-- 非公开发行证券所处的业务环节，用于索引服务记录。 -/
@[legal_model, legal_non_action] inductive Stage where
  | issuance
  | transfer
  deriving DecidableEq

@[legal_model] def regionalStages : LegalModel (List Stage) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 98 "1" "发行、转让"
     methods := [.literal]
     conclusion := "两个环节各自适用，不要求同一笔业务兼具两种性质。"
     scopeNote := "只索引非公开发行证券的服务记录。" },
   [.issuance, .transfer]⟩

@[legal_model] def stageTerms : LegalModel.EnumerationMapping regionalStages :=
  { entries := [("发行", [.issuance]), ("转让", [.transfer])] }

/-- 区域市场提供的服务要素，分别核实是否具备。 -/
@[legal_model, legal_non_action] inductive Resource where
  | premises
  | facilities
  deriving DecidableEq

@[legal_model] def serviceResources : LegalModel (List Resource) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 98 "1" "场所和设施"
     methods := [.literal]
     conclusion := "服务对象需要核查两种要素，不能任选其一。"
     scopeNote := "同一次发行或同一次转让分别核实。" },
   [.premises, .facilities]⟩

@[legal_model] def resourceTerms : LegalModel.EnumerationMapping serviceResources :=
  { entries := [("场所", [.premises]), ("设施", [.facilities])] }

/-- 对一笔发行或转让核服务范围，再查两项服务是否都已提供。 -/
@[legal_model] def regionalService :
    LegalModel (FactStatus → FactStatus → Stage →
      (Stage → Resource → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 98 "1"
       "按照国务院规定设立的区域性股权市场为非公开发行证券的发行、转让提供场所和设施"
     methods := [.literal]
     conclusion := "发行与转让分别可查，非公开发行限定证券。提供场所与设施两项并列。"
     scopeNote := "仅核本句所述服务。未落入范围不推论其他业务一律禁止。"
     externalFacts := ["市场依规定设立、证券属非公开发行、为本次业务提供场所、提供设施。"] },
   fun formed privateIssue stage provided =>
    if formed = .established then
      (privateIssue, privateIssue.and (FactStatus.all (serviceResources.expected.map (provided stage))))
    else (.undetermined, .undetermined)⟩

theorem regional_service_pair (m s : FactStatus) (stage : Stage)
    (provided : Stage → Resource → FactStatus) :
    (regionalService.expected m s stage provided).1 =
      (if m = .established then s else .undetermined) ∧
    ((regionalService.expected m s stage provided).2 = .established ↔
      m = .established ∧ s = .established ∧
        provided stage .premises = .established ∧ provided stage .facilities = .established) ∧
    ((regionalService.expected m s stage provided).2 = .negated ↔
      m = .established ∧ (s = .negated ∨
        provided stage .premises = .negated ∨ provided stage .facilities = .negated)) := by
  simp only [regionalService, serviceResources, List.map_cons, List.map_nil]
  generalize provided stage .premises = p
  generalize provided stage .facilities = f
  cases m <;> cases s <;> cases p <;> cases f <;> decide

/-- 本笔委托的两项手续，不把委托方式的开放列举当作封闭清单。 -/
@[legal_model] def orderFormalities : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 106 "1"
       "投资者应当与证券公司签订证券交易委托协议，并在证券公司实名开立账户"
     methods := [.literal]
     conclusion := "签约和实名开户并列，不能以其中一项代替另一项。"
     scopeNote := "限向该证券公司委托买卖的投资者，不判委托效力。"
     externalFacts := ["与该公司签订证券交易委托协议、在该公司实名开户。"] },
   fun signed opened => signed.and opened⟩

theorem order_formalities_both (s o : FactStatus) :
    (orderFormalities.expected s o = .established ↔ s = .established ∧ o = .established) ∧
    (orderFormalities.expected s o = .negated ↔ s = .negated ∨ o = .negated) := by
  cases s <;> cases o <;> decide

/-- 开户触发核对义务，第二项查已触发且未按规定核对。 -/
@[legal_model] def identityReview : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 107 "1"
       "证券公司为投资者开立账户，应当按照规定对投资者提供的身份信息进行核对。"
     methods := [.literal]
     conclusion := "核对行为不能由账户实名状态推定。"
     scopeNote := "限证券公司办理投资者开户，不判核对细则。"
     externalFacts := ["办理开户、是否按规定核对所提供身份信息。"] },
   fun opening checked => (opening, opening.and checked.not)⟩

theorem broker_review_omission (o c : FactStatus) :
    (identityReview.expected o c).1 = o ∧
    ((identityReview.expected o c).2 = .established ↔ o = .established ∧ c = .negated) ∧
    ((identityReview.expected o c).2 = .negated ↔ o = .negated ∨ c = .established) := by
  cases o <;> cases c <;> decide

/-- 已交易的投资者。核对开户手续和实际交易所用账户的实名性。 -/
@[legal_model] def accountUse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 107 "3"
       "投资者应当使用实名开立的账户进行交易。"
     supporting := [⟨orderFormalities.reading.source, .relatedProvision, "对照委托手续与实际用账。"⟩]
     methods := [.literal, .systematic]
     conclusion := "已有实名账户不能证明交易使用了实名账户。两问分别返回。"
     scopeNote := "实际使用的账户可能与所查开户记录不同，不推断账户出借。"
     externalFacts := ["签约、所查账户实名开户、本笔交易实际所用账户系实名开立。"] },
   fun signed opened usedReal => (orderFormalities.expected signed opened, usedReal)⟩

theorem trading_account_independence (s o u : FactStatus) :
    (accountUse.expected s o u).1 = orderFormalities.expected s o ∧
    (accountUse.expected s o u).2 = u ∧
    accountUse.expected .established .established u = (.established, u) := by
  cases s <;> cases o <;> cases u <;> decide

/-- 第一项核本次场内集中交易申报，第二项核成交结果对应的清算交收责任基础。 -/
@[legal_model] def floorOrder :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 108 "1"
       "证券公司根据投资者的委托，按照证券交易规则提出交易申报，参与证券交易所场内的集中交易，并根据成交结果承担相应的清算交收责任。"
     methods := [.literal]
     conclusion := "申报须有相应委托并合交易规则。交收责任对应成交结果，不能从申报合规直接推出。"
     scopeNote := "限证券公司已提出的场内集中交易申报。未成交只否定本次成交基础，不处理其他责任。"
     externalFacts := ["申报基于投资者委托、申报符合交易规则、已有对应成交结果。"] },
   fun mandated compliant filled => (mandated.and compliant, filled)⟩

theorem floor_order_requirements (m r t : FactStatus) :
    ((floorOrder.expected m r t).1 = .established ↔ m = .established ∧ r = .established) ∧
    ((floorOrder.expected m r t).1 = .negated ↔ m = .negated ∨ r = .negated) ∧
    (floorOrder.expected m r t).2 = t := by
  cases m <;> cases r <;> cases t <;> decide

theorem broker_fill_separate (m r : FactStatus) :
    (floorOrder.expected m r .established).2 = .established ∧
    floorOrder.expected .established .established .negated = (.established, .negated) := by
  cases m <;> cases r <;> decide

/-- 在交易所交易，查遵守依法制定的规则之义务与违反该规则的自律处置依据。 -/
@[legal_model] def exchangeDiscipline :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 115 "2"
       "在证券交易所从事证券交易，应当遵守证券交易所依法制定的业务规则。违反业务规则的，由证券交易所给予纪律处分或者采取其他自律管理措施。"
     methods := [.literal]
     conclusion := "先核场内交易与规则依法制定，再查违反事实。后者触发交易所自律处置，不能直接选定处分。"
     scopeNote := "仅核本款所述交易与规则。交易场景不符时不评断其他场景中的自律权限。"
     externalFacts := ["在证券交易所从事证券交易、所涉业务规则依法制定、行为违反该规则。"] },
   fun trading lawful breach =>
    if trading = .established then (lawful, lawful.and breach)
    else (.undetermined, .undetermined)⟩

theorem exchange_rule_trigger (t l b : FactStatus) :
    (exchangeDiscipline.expected t l b).1 =
      (if t = .established then l else .undetermined) ∧
    ((exchangeDiscipline.expected t l b).2 = .established ↔
      t = .established ∧ l = .established ∧ b = .established) ∧
    ((exchangeDiscipline.expected t l b).2 = .negated ↔
      t = .established ∧ (l = .negated ∨ b = .negated)) := by
  cases t <;> cases l <;> cases b <;> decide

theorem exchange_breach_pending (b : FactStatus) :
    exchangeDiscipline.expected .established .established b = (.established, b) ∧
    exchangeDiscipline.expected .negated .established b = (.undetermined, .undetermined) := by
  cases b <;> decide

/-- 同一交易规则已经核定为交易所依法制定且适用。本笔申报即使有委托，
也不能用委托弥补违反规则的事实。未查明是否合规时，处置依据仍待核。 -/
theorem floor_breach_link (r t : FactStatus) :
    (exchangeDiscipline.expected .established .established r.not).2 =
      (floorOrder.expected .established r t).1.not ∧
    (floorOrder.expected .negated r t).1 = .negated := by
  cases r <;> cases t <;> decide

/-- 已核实违反业务规则时，分别检查交易所是否给予纪律处分或采取其他自律措施。 -/
@[legal_model] def selfRegulation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := exchangeDiscipline.reading.source
     methods := [.literal]
     conclusion := "两类处置至少有一类已采取即有处置记录。"
     scopeNote := "仅查已确认适用本款的违反行为，不判断选择是否适当或两者能否并用。"
     externalFacts := ["交易所给予纪律处分、交易所采取其他自律管理措施。"] },
   fun discipline other => discipline.or other⟩

theorem exchange_response_alternatives (d o : FactStatus) :
    (selfRegulation.expected d o = .established ↔ d = .established ∨ o = .established) ∧
    (selfRegulation.expected d o = .negated ↔ d = .negated ∧ o = .negated) := by
  cases d <;> cases o <;> decide

example :
    let supplied := fun (stage : Stage) (resource : Resource) =>
      if stage = .transfer ∧ resource = .facilities then FactStatus.negated else .established
    regionalService.expected .established .established .issuance supplied =
      (.established, .established) ∧
    regionalService.expected .established .established .transfer supplied =
      (.established, .negated) := by decide

example : accountUse.expected .established .established .negated =
    (.established, .negated) := by decide

example : identityReview.expected .established .undetermined =
    (.established, .undetermined) := by decide

example : floorOrder.expected .established .negated .established =
    (.negated, .established) := by decide

example : selfRegulation.expected .undetermined .established = .established := by decide

-- 按原文顺序锁定每个模型的主引及所有辅引。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let refs := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (pos r.source, r.supporting.map (fun a => pos a.source))
    [refs venueKinds.reading, refs tierAuthority.reading, refs regionalStages.reading,
     refs serviceResources.reading,
     refs regionalService.reading, refs orderFormalities.reading, refs identityReview.reading,
     refs accountUse.reading, refs floorOrder.reading, refs exchangeDiscipline.reading,
     refs selfRegulation.reading] =
    [((97, "1"), []), ((97, "1"), []), ((98, "1"), []), ((98, "1"), []), ((98, "1"), []),
     ((106, "1"), []), ((107, "1"), []), ((107, "3"), [(106, "1")]),
     ((108, "1"), []), ((115, "2"), []), ((115, "2"), [])] := by rfl

end CnLaw.Semantics.SecuritiesTrading.VenueAndOrders
