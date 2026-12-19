import CnLaw.Semantics.Administrative.Cryptography.Regulation

/-!
# 《中华人民共和国密码法》商用密码从业、采购和监管责任
2019-10-26 通过，2020-01-01 施行。第21、24、27、31、37、38、40条节选。
https://www.sca.gov.cn/sca/xxgk/2023-06/04/content_1057225.shtml

同一行为、同一对象、同一判断时点。先查主体和事项，再查具体要件。
证据不足或单项证据冲突填未定。否定仅指所查要件，不推断免责。
-/

namespace CnLaw.Semantics.Cryptography.CommercialOversight
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Cryptography.Regulation (withinScope trade tradeCriteria)

/-- 行政机关或其工作人员借行政手段强制转让商用密码技术。 -/
@[legal_model] def forcedTransfer : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 21 "2"
       "行政机关及其工作人员不得利用行政手段强制转让商用密码技术。"
     methods := [.literal]
     conclusion := "手段与强制转让须指向同一行为，未要求先有外商投资。"
     scopeNote := "只核此项禁令，不评价技术合作合同效力。"
     externalFacts := ["行政机关或其工作人员身份、利用行政手段、强制转让商用密码技术。"] },
   fun actor means coercion => withinScope actor (means.and coercion)⟩

theorem crypto_coercion_iff (a m c : FactStatus) :
    forcedTransfer.expected a m c = .established ↔
      a = .established ∧ m = .established ∧ c = .established := by
  cases a <;> cases m <;> cases c <;> decide

/-- 第24条第一款的技术要求按来源逐类核实。 -/
@[legal_model, legal_non_action] inductive Requirement where
  | law | regulation | mandatoryNational | publishedByOperator
  deriving DecidableEq

@[legal_model] def requirements : LegalModel (List Requirement) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 24 "1"
       "有关法律、行政法规、商用密码强制性国家标准以及该从业单位公开标准"
     methods := [.literal]
     conclusion := "本单位公开标准单列，不能用符合强制性国家标准替代。"
     scopeNote := "仅列第一款来源，不将第二款鼓励采用的标准独立列为强制要求。" },
   [.law, .regulation, .mandatoryNational, .publishedByOperator]⟩

@[legal_model] def requirementTerms : LegalModel.EnumerationMapping requirements where
  entries := [("有关法律", [.law]), ("行政法规", [.regulation]),
    ("商用密码强制性国家标准", [.mandatoryNational]), ("该从业单位公开标准", [.publishedByOperator])]

@[legal_model] def conformity :
    LegalModel (FactStatus → (Requirement → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 24 "1"
       "商用密码从业单位开展商用密码活动，应当符合有关法律、行政法规、商用密码强制性国家标准以及该从业单位公开标准的技术要求。"
     methods := [.literal]
     conclusion := "逐类查全部适用要求，有一类确定违反即不符合。"
     scopeNote := "只核从业单位本次商用密码活动的技术要求。"
     assumptions := ["一类确无适用要求时该类满足，是否存在适用要求尚待查明时填未定。"]
     externalFacts := ["从业单位开展商用密码活动、各类要求适用和满足情况。"] },
   fun scope meets => withinScope scope (FactStatus.all (requirements.expected.map meets))⟩

theorem crypto_technical_iff (s : FactStatus) (f : Requirement → FactStatus) :
    conformity.expected s f = .established ↔
      s = .established ∧ ∀ r, f r = .established := by
  cases s <;> simp [conformity, withinScope, FactStatus.all_eq_established_iff, requirements]
  <;> grind [cases Requirement]

theorem crypto_published_controls (x : FactStatus) :
    conformity.expected .established
      (fun r => if r = .publishedByOperator then x else .established) = x := by
  cases x <;> rfl

/-- 核对采购审查义务。对象为涉及商用密码的网络产品或网络服务。 -/
@[legal_model] def procurement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 27 "2"
       "关键信息基础设施的运营者采购涉及商用密码的网络产品和服务，可能影响国家安全的，应当按照《中华人民共和国网络安全法》的规定，通过国家网信部门会同国家密码管理部门等有关部门组织的国家安全审查。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_070", "2020-01-01"⟩ 37 "2"
       "使用未经安全审查或者安全审查未通过的产品或者服务的", .relatedProvision, "产品或服务均可单独成为使用对象。"⟩]
     conclusion := "采购其中一类且可能影响国家安全即须通过审查，无须已发生损害。"
     scopeNote := "不以第一款的保护要求或评估结果代替本款审查。"
     externalFacts := ["关键信息基础设施运营者身份、所涉采购、可能影响国家安全。"] },
   fun operator purchase risk => withinScope operator (purchase.and risk)⟩

theorem crypto_review_duty (o p r : FactStatus) :
    procurement.expected o p r = .established ↔
      o = .established ∧ p = .established ∧ r = .established := by
  cases o <;> cases p <;> cases r <;> decide

/-- 监管中索取专有信息，不以对方已披露为条件。 -/
@[legal_model] def disclosureDemand :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 31 "2"
       "密码管理部门和有关部门及其工作人员不得要求商用密码从业单位和商用密码检测、认证机构向其披露源代码等密码相关专有信息"
     methods := [.literal]
     conclusion := "从业单位或检测、认证机构任一身份即可受保护，源代码仅为例示。"
     scopeNote := "只判断要求向其披露的禁令。"
     externalFacts := ["监管部门或其工作人员身份、相对人两类身份、要求向其披露密码相关专有信息。"] },
   fun regulator business agency demand =>
     withinScope regulator (withinScope (business.or agency) demand)⟩

theorem crypto_demand_iff (r b a d : FactStatus) :
    disclosureDemand.expected r b a d = .established ↔
      r = .established ∧ (b = .established ∨ a = .established) ∧ d = .established := by
  cases r <;> cases b <;> cases a <;> cases d <;> decide

/-- 两种禁令相互独立，索取源代码本身不证明强制转让。 -/
theorem crypto_demand_without_transfer (m b : FactStatus) :
    disclosureDemand.expected .established b .established .established = .established ∧
    forcedTransfer.expected .established m .negated = .negated := by
  cases m <;> cases b <;> decide

/-- 同一信息的来源与属性，以及针对它的两类行为。 -/
@[legal_model] structure Disclosure where
  learnedOnDuty : FactStatus
  tradeSecret : FactStatus
  privacy : FactStatus
  leaked : FactStatus
  unlawfullyProvided : FactStatus

/-- 第31条监管保密禁令中的行为要件，亦用于第40条同文部分。 -/
@[legal_model] def exposure (d : Disclosure) : FactStatus :=
  (d.learnedOnDuty.and (d.tradeSecret.or d.privacy)).and (d.leaked.or d.unlawfullyProvided)

@[legal_model] def supervisoryBreach : LegalModel (FactStatus → Disclosure → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 31 "2"
       "并对其在履行职责中知悉的商业秘密和个人隐私严格保密，不得泄露或者非法向他人提供。"
     methods := [.literal]
     conclusion := "商业秘密、个人隐私分别受保护，履职知悉后泄露或非法向他人提供任一即可。"
     scopeNote := "只查本款后段的两种行为，不评价全部保密措施。"
     supporting := [⟨disclosureDemand.reading.source, .relatedProvision, "沿用同款前段的监管主体。"⟩]
     externalFacts := ["监管部门或其工作人员身份、信息来源及属性、泄露和非法提供事实。"] },
   fun regulator d => withinScope regulator (exposure d)⟩

theorem crypto_secrecy_iff (r : FactStatus) (d : Disclosure) :
    supervisoryBreach.expected r d = .established ↔
      r = .established ∧
      (d.learnedOnDuty = .established ∧ (d.tradeSecret = .established ∨ d.privacy = .established)) ∧
      (d.leaked = .established ∨ d.unlawfullyProvided = .established) := by
  have either (x y : FactStatus) : x.or y = .established ↔
      x = .established ∨ y = .established := by cases x <;> cases y <;> decide
  cases r <;> simp [supervisoryBreach, withinScope, exposure, FactStatus.and_eq_established_iff, either]

/-- 同一次使用时的两种瑕疵不能同时为真。只核责令停止使用的条件。 -/
@[legal_model] def stopUse :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 37 "2"
       "关键信息基础设施的运营者违反本法第二十七条第二款规定，使用未经安全审查或者安全审查未通过的产品或者服务的，由有关主管部门责令停止使用"
     methods := [.literal, .systematic]
     supporting := [⟨procurement.reading.source, .relatedProvision, "先核同一采购是否须通过审查。"⟩]
     conclusion := "须审查且已使用，再查使用时未经审查或审查未通过。"
     scopeNote := "未确认审查义务时不判停止使用，不计算罚款。"
     assumptions := ["未经审查与经审查未通过指同一时点同一审查，若均报肯定则待核。"]
     externalFacts := ["采购审查要件、实际使用、使用时两种审查瑕疵。"] },
   fun o p r used absent failed =>
     if absent = .established ∧ failed = .established then .undetermined
     else withinScope (procurement.expected o p r) (used.and (absent.or failed))⟩

theorem crypto_stop_iff (o p r u a f : FactStatus) :
    stopUse.expected o p r u a f = .established ↔
      (o = .established ∧ p = .established ∧ r = .established) ∧
      u = .established ∧ (a = .established ∨ f = .established) ∧
      ¬ (a = .established ∧ f = .established) := by
  rw [← crypto_review_duty]
  simp only [stopUse]
  generalize procurement.expected o p r = s
  cases s <;> cases a <;> cases f <;> cases u <;> decide

theorem crypto_review_conflict (o p r u : FactStatus) :
    stopUse.expected o p r u .established .established = .undetermined := by rfl

theorem crypto_before_use (a f : FactStatus) (h : ¬ (a = .established ∧ f = .established)) :
    stopUse.expected .established .established .established .negated a f = .negated := by
  cases a <;> cases f <;> first | rfl | exact False.elim (h ⟨rfl, rfl⟩)

/-- 按同一商用密码分别查进口、出口。行为事实与违反相应管理要求的事实分开。 -/
@[legal_model] structure Transaction where
  occurred : FactStatus
  /-- 对应方向的具体不合规事实，含适用清单及许可要求的外部核对。 -/
  noncompliance : FactStatus

@[legal_model] def tradeReferral :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      Transaction → Transaction → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 38 "1"
       "违反本法第二十八条实施进口许可、出口管制的规定，进出口商用密码的，由国务院商务主管部门或者海关依法予以处罚。"
     methods := [.literal, .systematic]
     supporting := [⟨tradeCriteria.reading.source, .relatedProvision, "进口和出口适用事由不同。"⟩,
       ⟨trade.reading.source, .relatedProvision, "消费类例外限制两个方向。"⟩]
     conclusion := "按进口、出口分别核对制度范围、实际行为和对应不合规事实，不能跨方向拼接。"
     scopeNote := "只核本条处罚前提。范围未确认时不判，具体管辖和处罚内容另核。"
     externalFacts := ["第28条五项事实、各方向是否实际进出口及对应具体不合规事实。"] },
   fun c n i e t inbound outbound =>
     let scope := trade.expected c n i e t
     (withinScope scope.1 (inbound.occurred.and inbound.noncompliance),
      withinScope scope.2 (outbound.occurred.and outbound.noncompliance))⟩

theorem crypto_trade_referral_iff (c n i e t : FactStatus) (x y : Transaction) :
    let result := tradeReferral.expected c n i e t x y
    (result.1 = .established ↔
      (c = .negated ∧ (n = .established ∨ i = .established) ∧ e = .established) ∧
      x.occurred = .established ∧ x.noncompliance = .established) ∧
    (result.2 = .established ↔
      (c = .negated ∧ ((n = .established ∨ i = .established) ∨ t = .established)) ∧
      y.occurred = .established ∧ y.noncompliance = .established) := by
  have gate (s v : FactStatus) :
      withinScope s v = .established ↔ s = .established ∧ v = .established := by
    cases s <;> cases v <;> decide
  obtain ⟨hi, he⟩ := Regulation.trade_iff c n i e t
  simp only [tradeReferral, gate, FactStatus.and_eq_established_iff, hi, he, and_self]

theorem crypto_consumer_referral (n i e t : FactStatus) (x y : Transaction) :
    tradeReferral.expected .established n i e t x y = (.undetermined, .undetermined) := by
  simp only [tradeReferral, (Regulation.consumer_override n i e t).1]
  rfl

theorem crypto_cross_direction (i t : FactStatus) :
    tradeReferral.expected .negated .established i .established t
      ⟨.established, .negated⟩ ⟨.negated, .established⟩ = (.negated, .negated) := by
  cases i <;> cases t <;> rfl

@[legal_model] def disclosureDiscipline : LegalModel (FactStatus → Disclosure → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_070", "2020-01-01"⟩ 40 "1"
       "密码管理部门和有关部门、单位的工作人员在密码工作中滥用职权、玩忽职守、徇私舞弊，或者泄露、非法向他人提供在履行职责中知悉的商业秘密和个人隐私的，依法给予处分。"
     methods := [.literal, .systematic]
     supporting := [⟨supervisoryBreach.reading.source, .relatedProvision, "复用信息和行为要件，独立审查人员身份。"⟩]
     conclusion := "处分分支针对工作人员，部门违反保密禁令不能替代对具体人员的核实。"
     scopeNote := "限密码工作中泄露或非法提供信息分支，不涵盖其他失职行为。"
     externalFacts := ["所列部门或单位工作人员在密码工作中的行为、同一信息的来源、属性与披露方式。"] },
   fun staff d => withinScope staff (exposure d)⟩

theorem crypto_staff_scope (s : FactStatus) (d : Disclosure) :
    disclosureDiscipline.expected s d = .established ↔
      s = .established ∧ (d.learnedOnDuty = .established ∧
        (d.tradeSecret = .established ∨ d.privacy = .established)) ∧
      (d.leaked = .established ∨ d.unlawfullyProvided = .established) := by
  exact crypto_secrecy_iff s d

theorem crypto_privacy_discipline (secret leak : FactStatus) :
    let d : Disclosure := ⟨.established, secret, .established, leak, .established⟩
    supervisoryBreach.expected .established d = .established ∧
    disclosureDiscipline.expected .undetermined d = .undetermined ∧
    disclosureDiscipline.expected .established d = .established := by
  cases secret <;> cases leak <;> decide

/-- 审查义务未获确认时，使用事实与任一审查瑕疵都不能使停用判断转为确定。 -/
theorem crypto_stop_pending (o p r u a f : FactStatus)
    (h : procurement.expected o p r ≠ .established) :
    stopUse.expected o p r u a f = .undetermined := by
  simp only [stopUse, withinScope, ite_eq_right h, ite_self]

theorem crypto_stop_in_scope (o p r u a f : FactStatus)
    (h : procurement.expected o p r = .established)
    (consistent : ¬ (a = .established ∧ f = .established)) :
    stopUse.expected o p r u a f = u.and (a.or f) := by
  simp only [stopUse, ite_eq_right consistent, withinScope, ite_eq_left h]

theorem crypto_import_pending (c n i e t : FactStatus) (x y : Transaction)
    (h : (trade.expected c n i e t).1 ≠ .established) :
    (tradeReferral.expected c n i e t x y).1 = .undetermined := by
  simp only [tradeReferral, withinScope, ite_eq_right h]

theorem crypto_import_in_scope (c n i e t : FactStatus) (x y : Transaction)
    (h : (trade.expected c n i e t).1 = .established) :
    (tradeReferral.expected c n i e t x y).1 = x.occurred.and x.noncompliance := by
  simp only [tradeReferral, withinScope, ite_eq_left h]

theorem crypto_export_pending (c n i e t : FactStatus) (x y : Transaction)
    (h : (trade.expected c n i e t).2 ≠ .established) :
    (tradeReferral.expected c n i e t x y).2 = .undetermined := by
  simp only [tradeReferral, withinScope, ite_eq_right h]

theorem crypto_export_in_scope (c n i e t : FactStatus) (x y : Transaction)
    (h : (trade.expected c n i e t).2 = .established) :
    (tradeReferral.expected c n i e t x y).2 = y.occurred.and y.noncompliance := by
  simp only [tradeReferral, withinScope, ite_eq_left h]

-- 风险待核，已经使用未经审查的服务。若改判否定，违反 crypto_stop_pending。
example :
    stopUse.expected .established .established .undetermined .established .established .negated =
      .undetermined := by decide

-- 仅国际义务使出口落入范围。已出口但违规待核，出口改判否定会违反 crypto_export_in_scope。
example (x : Transaction) :
    tradeReferral.expected .negated .negated .negated .negated .established
      x ⟨.established, .undetermined⟩ = (.undetermined, .undetermined) := by rfl

-- 同一采购，未经审查即使用与审查未通过仍使用分别触发。未查明风险则待核。
example :
    stopUse.expected .established .established .established .established .established .negated =
      .established ∧
    stopUse.expected .established .established .established .established .negated .established =
      .established ∧
    stopUse.expected .established .established .undetermined .established .negated .established =
      .undetermined := by decide

-- 按原文顺序固定主引、辅引的位置。
example :
    [forcedTransfer.reading, requirements.reading, conformity.reading, procurement.reading,
     disclosureDemand.reading, supervisoryBreach.reading, stopUse.reading, tradeReferral.reading,
     disclosureDiscipline.reading].map (fun r =>
       (r.source.provision.article, r.source.provision.paragraph,
        r.supporting.map fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [(21, "2", []), (24, "1", []), (24, "1", []), (27, "2", [(37, "2")]),
     (31, "2", []), (31, "2", [(31, "2")]), (37, "2", [(27, "2")]),
     (38, "1", [(28, "1"), (28, "2")]), (40, "1", [(31, "2")])] := rfl

end CnLaw.Semantics.Cryptography.CommercialOversight
