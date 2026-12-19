import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国领事特权与豁免条例》（1990-10-30 公布施行）
第4、6、8、10条按进入馆舍、资料、通讯和邮袋程序核验，第12、15条区分
人身限制和作证后果。第27条对同一问题另查条约。各条先给出条例本身的局部判断。
身份、适用期间及第22、26条对个案的影响另核。未决事实不作否定使用。
-/
namespace CnLaw.Semantics.Constitutional.ConsularPrivileges.Inviolability
open CnLaw CnLaw.Organization

/-- 只在主体、对象等适用条件已核实时输出条内判断。 -/
@[legal_model] def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 授权人可以是两位馆长中的任一人。 -/
@[legal_model, legal_non_action] inductive Consenter where
  | postHead | missionHead | delegate
  deriving DecidableEq

@[legal_model] def consenters : LegalModel (List Consenter) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 4 "1"
       "须经领馆馆长或者派遣国使馆馆长或者他们两人中一人授权的人员同意"
     methods := [.literal]
     conclusion := "各类同意主体择一即可，授权不要求两人共同作出。"
     scopeNote := "限中国国家工作人员进入领馆馆舍。" },
   [.postHead, .missionHead, .delegate]⟩

@[legal_model] def consenterMapping : LegalModel.EnumerationMapping consenters :=
  { entries := [("领馆馆长", [.postHead]), ("派遣国使馆馆长", [.missionHead]),
                ("他们两人中一人授权的人员", [.delegate])] }

/-- 分列实际同意和可推定同意。没有查得同意不等于已经遭到拒绝。 -/
@[legal_model] def premises : LegalModel
    (FactStatus → (Consenter → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 4 "1"
       "领馆馆舍不受侵犯。中国国家工作人员进入领馆馆舍，须经领馆馆长或者派遣国使馆馆长或者他们两人中一人授权的人员同意。遇有火灾或者其他灾害须迅速采取保护行动时，可以推定领馆馆长已经同意。"
     methods := [.literal]
     conclusion := "实际同意取任一来源，推定的事实条件要求灾害和迅速保护的必要性兼具。"
     scopeNote := "只核两组条件，不决定是否实际推定或能否推翻明示拒绝。"
     externalFacts := ["国家工作人员进入馆舍的场景、各类有效同意、火灾或其他灾害、保护紧迫性。"] },
   fun scope consent disaster urgent =>
     (withinScope scope ((consenters.expected.map consent).foldr FactStatus.or .negated),
      withinScope scope (disaster.and urgent))⟩

theorem consular_consent_given_iff (f : Consenter → FactStatus) (d u : FactStatus) :
    (premises.expected .established f d u).1 = .established ↔
      f .postHead = .established ∨ f .missionHead = .established ∨ f .delegate = .established := by
  have disj (a b : FactStatus) : a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  simp [premises, withinScope, consenters, disj]

theorem consular_consent_absent_iff (f : Consenter → FactStatus) (d u : FactStatus) :
    (premises.expected .established f d u).1 = .negated ↔
      f .postHead = .negated ∧ f .missionHead = .negated ∧ f .delegate = .negated := by
  simp [premises, withinScope, consenters, FactStatus.or_eq_negated_iff]

theorem consular_presumption_iff (s d u : FactStatus) (f : Consenter → FactStatus) :
    (premises.expected s f d u).2 = .established ↔
      s = .established ∧ d = .established ∧ u = .established := by
  cases s <;> simp [premises, withinScope, FactStatus.and_eq_established_iff]

@[legal_model, legal_non_action] inductive RecordKind where
  | archive | document
  deriving DecidableEq

@[legal_model] def records : LegalModel (List RecordKind) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 6 "1"
       "领馆的档案和文件不受侵犯。"
     methods := [.literal]
     conclusion := "两类资料分别受保护，不要求同时属于两类。"
     scopeNote := "限领馆所属资料，馆舍进入同意不处分资料。" },
   [.archive, .document]⟩

@[legal_model] def recordMapping : LegalModel.EnumerationMapping records :=
  { entries := [("档案", [.archive]), ("文件", [.document])] }

@[legal_model] def recordProtection : LegalModel
    (FactStatus → (RecordKind → FactStatus) → FactStatus) :=
  ⟨{ records.reading with
     supporting := [⟨premises.reading.source, .relatedProvision, "第四条的同意仅及进入。"⟩]
     externalFacts := ["资料是否属于领馆、是否为档案或文件。"] },
   fun belongs kind => withinScope belongs ((records.expected.map kind).foldr FactStatus.or .negated)⟩

/-- 即使可以推定同意进入，只要有一类已核实，领馆资料仍受保护。 -/
theorem consular_records_during_emergency (f : Consenter → FactStatus) (k : RecordKind → FactStatus) :
    (premises.expected .established f .established .established).2 = .established ∧
    (recordProtection.expected .established k = .established ↔
      k .archive = .established ∨ k .document = .established) := by
  refine ⟨rfl, ?_⟩
  simp only [recordProtection, records, List.map, List.foldr]
  generalize k .archive = a
  generalize k .document = b
  cases a <;> cases b <;> decide

/-- 派遣国的三类通讯相对方。 -/
@[legal_model, legal_non_action] inductive Correspondent where
  | government | embassy | otherPost
  deriving DecidableEq

@[legal_model] def partners : LegalModel (List Correspondent) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 8 "1"
       "领馆为公务目的可以同派遣国政府以及派遣国使馆和其他领馆自由通讯。"
     methods := [.literal]
     conclusion := "公务目的与列明相对方须同时核实。"
     scopeNote := "仅判断首句的直接依据，未列对象不据此推断禁止。" },
   [.government, .embassy, .otherPost]⟩

@[legal_model] def partnerMapping : LegalModel.EnumerationMapping partners :=
  { entries := [("派遣国政府", [.government]), ("派遣国使馆", [.embassy]), ("其他领馆", [.otherPost])] }

@[legal_model] def communication : LegalModel
    (FactStatus → FactStatus → (Correspondent → FactStatus) → FactStatus) :=
  ⟨{ partners.reading with externalFacts := ["领馆身份、公务目的、相对方所属类别。"] },
   fun post official recipient => withinScope post
     (official.and ((partners.expected.map recipient).foldr FactStatus.or .negated))⟩

theorem consular_correspondence_iff (s p : FactStatus) (f : Correspondent → FactStatus) :
    communication.expected s p f = .established ↔ s = .established ∧ p = .established ∧
      (f .government = .established ∨ f .embassy = .established ∨ f .otherPost = .established) := by
  have disj (a b : FactStatus) : a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  cases s <;> simp [communication, partners, withinScope, FactStatus.and_eq_established_iff, disj]

/-- 同一领事邮袋。要求须针对领事官员或其授权人员，由中方有关机关人员在场见证开拆。 -/
@[legal_model] structure BagInquiry where
  authority : FactStatus -- 中国有关机关
  grounds : FactStatus -- 对夹带限定范围以外物品有重大理由
  requested : FactStatus -- 已提出开拆要求
  properOpener : FactStatus -- 要求由领事官员或其授权人员开拆
  witnessed : FactStatus -- 要求在中国有关机关人员在场时开拆
  officerRefused : FactStatus -- 领事官员本人拒绝该要求

@[legal_model] structure BagResult where
  unilateralOpeningAndDetentionBar : FactStatus
  mayRequest : FactStatus
  returnToOrigin : FactStatus
  deriving DecidableEq

@[legal_model] def bag : LegalModel (FactStatus → BagInquiry → BagResult) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 10 "1"
       "领事邮袋不得开拆或者扣留。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_019", "1990-10-30"⟩ 10 "2"
       "领事邮袋以装载来往公文、公务文件及公务用品为限，应予加封并附有可资识别的外部标记。如中国有关机关有重大理由认为领事邮袋装有上述物品以外的物品时，可要求领事官员或者其授权的人员在中国有关机关人员在场的情况下开拆；如领事官员拒绝此项要求，领事邮袋应予退回至原发送地点。",
       .relatedProvision, "要求开拆与拒绝后的退回针对同一邮袋。"⟩]
     conclusion := "重大理由只支持要求开拆。核实符合条件的要求后，按官员是否拒绝判定退回。"
     scopeNote := "未确认有效要求时不裁定退回，不推断封识瑕疵消灭保护。"
     externalFacts := ["邮袋资格、机关资格、重大理由、要求是否提出、指定开拆人资格和中方在场要求、官员拒绝。"] },
   fun qualified x =>
     let power := withinScope (qualified.and x.authority) x.grounds
     ⟨withinScope qualified .established, power,
      withinScope (((power.and x.requested).and x.properOpener).and x.witnessed) x.officerRefused⟩⟩

theorem consular_bag_request_limit (x : BagInquiry) :
    (bag.expected .established x).unilateralOpeningAndDetentionBar = .established ∧
    ((bag.expected .established x).mayRequest = .established ↔
      x.authority = .established ∧ x.grounds = .established) := by
  cases x with
  | mk a g r o w f => cases a <;> simp [bag, withinScope, FactStatus.established_and]

theorem consular_bag_return_iff (q : FactStatus) (x : BagInquiry) :
    (bag.expected q x).returnToOrigin = .established ↔
      ((q = .established ∧ x.authority = .established) ∧ x.grounds = .established) ∧
      x.requested = .established ∧ x.properOpener = .established ∧
      x.witnessed = .established ∧ x.officerRefused = .established := by
  have guard (a b : FactStatus) : withinScope a b = .established ↔
      a = .established ∧ b = .established := by cases a <;> simp [withinScope]
  simp only [bag, guard, FactStatus.and_eq_established_iff, and_assoc]

theorem consular_bag_missing_request (q a g o w f : FactStatus) :
    (bag.expected q ⟨a, g, .negated, o, w, f⟩).returnToOrigin = .undetermined := by
  simp only [bag]
  generalize withinScope _ g = p
  cases p <;> rfl

/-- 两项均输出例外是否成立，不授权采取措施。 -/
@[legal_model] def liberty : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 12 "2"
       "领事官员不受逮捕或者拘留，但有严重犯罪情形，依照法定程序予以逮捕或者拘留的不在此限。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_019", "1990-10-30"⟩ 12 "3"
       "领事官员不受监禁，但为执行已经发生法律效力的判决的不在此限。",
       .relatedProvision, "监禁例外另有要件。"⟩]
     conclusion := "严重犯罪与法定程序共同构成逮捕拘留例外。监禁要求为执行同一已生效判决。"
     scopeNote := "限适用本条的领事官员，不评断犯罪严重性或判决效力。"
     externalFacts := ["人员适用性、严重犯罪情形、程序合法性、执行目的及所涉判决效力。"] },
   fun officer grave procedure execution effective =>
     (withinScope officer (grave.and procedure), withinScope officer (execution.and effective))⟩

theorem consular_custody_exceptions (g p e v : FactStatus) :
    ((liberty.expected .established g p e v).1 = .established ↔
      g = .established ∧ p = .established) ∧
    ((liberty.expected .established g p e v).2 = .established ↔
      e = .established ∧ v = .established) :=
  ⟨FactStatus.and_eq_established_iff g p, FactStatus.and_eq_established_iff e v⟩

theorem consular_custody_unverified (g p e v : FactStatus) :
    liberty.expected .undetermined g p e v = (.undetermined, .undetermined) ∧
    liberty.expected .negated g p e v = (.undetermined, .undetermined) ∧
    liberty.expected .established .established .undetermined .established .undetermined =
      (.undetermined, .undetermined) := by exact ⟨rfl, rfl, rfl⟩

/-- 限已核实属于第十五条适用范围的领馆成员。 -/
@[legal_model] structure Testimony where
  noDuty : FactStatus
  expertRefusal : FactStatus
  noCoercionOrPenalty : FactStatus
  staffBarLiteral : FactStatus
  staffBarWithExpertException : FactStatus

/-- officer 在成员中区分官员与另两类人员。拒绝事实须与本次要求对应。 -/
@[legal_model] def testimony : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Testimony) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 15 "1"
       "领馆成员可以被要求在司法或者行政程序中到场作证，但没有义务就其执行职务所涉及事项作证。领馆成员有权拒绝以鉴定人身份就派遣国的法律提出证词。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_019", "1990-10-30"⟩ 15 "2"
       "领事官员拒绝作证，不得对其采取强制措施或者给予处罚。",
       .relatedProvision, "官员拒绝作证的后果独立于事项性质。"⟩,
       ⟨.inEdition ⟨"cn_02_019", "1990-10-30"⟩ 15 "3"
       "领馆行政技术人员和领馆服务人员除执行职务所涉及事项外，不得拒绝作证。",
       .relatedProvision, "比较单读第三款与一并保留第一款鉴定拒绝权时的禁止范围。"⟩,
       ⟨.inEdition ⟨"cn_02_019", "1990-10-30"⟩ 28 "1.7"
       "（七）“领馆成员”是指领事官员、领馆行政技术人员和领馆服务人员；",
       .relatedProvision, "在已核实的成员范围内区分官员和其余两类。"⟩]
     conclusion := "职务事项无作证义务。鉴定拒绝权须同时核实身份和法律所属。另列拒证保护及两种不得拒证的读法。"
     scopeNote := "仅限适用本条的成员在司法或行政程序被要求作证。不确定两种读法的采纳状态。"
     assumptions := ["两种读法只比较第三款禁止范围，均保留第一款原文条件。"]
     externalFacts := ["场景、官员身份、职务关联、鉴定人身份、派遣国法律及实际拒绝。"] },
   fun scope officer official expert sendingLaw declined =>
     let special := expert.and sendingLaw
     let staff := withinScope scope officer.not
     ⟨withinScope scope official, withinScope scope special,
      withinScope (scope.and officer) declined,
      withinScope staff official.not, withinScope staff (official.not.and special.not)⟩⟩

theorem consular_officer_declines (d e l : FactStatus) :
    let t := testimony.expected .established .established d e l .established
    t.noCoercionOrPenalty = .established ∧ t.noDuty = d ∧
      (t.expertRefusal = .established ↔ e = .established ∧ l = .established) :=
  ⟨rfl, rfl, FactStatus.and_eq_established_iff e l⟩

/-- 仅比较确定相反的结论。鉴定资格未决时，合读的禁止也可能未决。 -/
theorem consular_staff_refusal_divergence (d e l r : FactStatus) :
    let t := testimony.expected .established .negated d e l r
    (t.staffBarLiteral = .established ∧ t.staffBarWithExpertException = .negated) ↔
      d = .negated ∧ e = .established ∧ l = .established := by
  change (d.not = .established ∧ d.not.and (e.and l).not = .negated) ↔ _
  cases d <;> cases e <;> cases l <;> decide

theorem consular_staff_expert_witness (r : FactStatus) :
    let t := testimony.expected .established .negated .negated .established .established r
    t.expertRefusal = .established ∧ t.staffBarLiteral = .established ∧
    t.staffBarWithExpertException = .negated ∧ t.noCoercionOrPenalty = .undetermined :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- 同一问题在两项条约依据下分别核定。并行依据不一致时不擅定顺序。 -/
@[legal_model] def treatyChoice : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_019", "1990-10-30"⟩ 27 "1"
       "中国缔结或者参加的国际条约对领事特权与豁免另有规定的，按照国际条约的规定办理，但中国声明保留的条款除外。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_02_019", "1990-10-30"⟩ 27 "2"
       "中国与外国签订的双边条约或者协定对领事特权与豁免另有规定的，按照条约或者协定的规定执行。",
       .relatedProvision, "另查双边规定。"⟩]
     conclusion := "第一款扣除中国声明保留的条款。第二款独立核对。均无另规才取条例判断。"
     scopeNote := "比较同一命题，不自行判断条约生效、适用及条约之间的协调。"
     assumptions := ["各依据内部先核定适用性与结论。适用路径未明或并行结论不一致时保留未决。"]
     externalFacts := ["条例结论、国际条约另规及保留、双边另规、各自结论。"] },
   fun domestic international reserved bilateral iResult bResult =>
     match international.and reserved.not, bilateral with
     | .negated, .negated => domestic
     | .established, .negated => iResult
     | .negated, .established => bResult
     | .established, .established => if iResult = bResult then iResult else .undetermined
     | _, _ => .undetermined⟩

theorem consular_treaty_reservation (d i b : FactStatus) :
    treatyChoice.expected d .established .negated .negated i b = i ∧
    treatyChoice.expected d .established .established .negated i b = d ∧
    treatyChoice.expected d .established .established .established i b = b ∧
    treatyChoice.expected d .established .undetermined .negated i b = .undetermined :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- 第一款明确无另规、第二款有另规时，保留状态与其他结论均不影响双边结果。 -/
theorem consular_bilateral_only (d reserved i b : FactStatus) :
    treatyChoice.expected d .negated reserved .established i b = b := by
  cases reserved <;> rfl

theorem consular_parallel_treaties (d i b : FactStatus) :
    treatyChoice.expected d .established .negated .established i b = .established ↔
      i = .established ∧ b = .established := by
  change (if i = b then i else FactStatus.undetermined) = .established ↔ _
  cases i <;> cases b <;> decide

/-- 两路均适用时，任一结论待核或两者相反，恰为模型保留未决的情形。 -/
theorem consular_parallel_unresolved (d i b : FactStatus) :
    treatyChoice.expected d .established .negated .established i b = .undetermined ↔
      i = .undetermined ∨ b = .undetermined ∨ i ≠ b := by
  change (if i = b then i else FactStatus.undetermined) = .undetermined ↔ _
  cases i <;> cases b <;> decide

/-- 合成输入：条例两种读法不同，已确认另规允许拒证时，禁止结论均为否。 -/
theorem consular_staff_treaty_override (r b : FactStatus) :
    let t := testimony.expected .established .negated .negated .established .established r
    (t.staffBarLiteral ≠ t.staffBarWithExpertException) ∧
    treatyChoice.expected t.staffBarLiteral .established .negated .negated .negated b = .negated ∧
    treatyChoice.expected t.staffBarWithExpertException .established .negated .negated .negated b =
      .negated := by
  exact ⟨(by intro h; cases h), rfl, rfl⟩

example : (premises.expected .established (fun
    | .delegate => .established
    | _ => .undetermined) .established .negated) = (.established, .negated) := rfl

example : bag.expected .established ⟨.established, .undetermined, .established,
    .established, .established, .established⟩ =
    ⟨.established, .undetermined, .undetermined⟩ := rfl

example : liberty.expected .established .established .negated .established .established =
    (.negated, .established) := rfl

-- 第一款无另规时若误取条例结论，此例会由否变为是。
example : treatyChoice.expected .established .negated .undetermined .established
    .established .negated = .negated := rfl

example : treatyChoice.expected .negated .established .negated .established .negated .established =
    .undetermined := rfl

example : treatyChoice.expected .negated .established .negated .established .established .negated =
    .undetermined := rfl

-- 按原文顺序锁定主引文及全部辅引文。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [consenters.reading, premises.reading, records.reading, recordProtection.reading,
     partners.reading, communication.reading, bag.reading, liberty.reading,
     testimony.reading, treatyChoice.reading].map
      (fun r => (pos r.source, r.supporting.map (fun x => pos x.source))) =
    [((4, "1"), []), ((4, "1"), []), ((6, "1"), []), ((6, "1"), [(4, "1")]),
     ((8, "1"), []), ((8, "1"), []), ((10, "1"), [(10, "2")]), ((12, "2"), [(12, "3")]),
     ((15, "1"), [(15, "2"), (15, "3"), (28, "1.7")]), ((27, "1"), [(27, "2")])] := rfl

end CnLaw.Semantics.Constitutional.ConsularPrivileges.Inviolability
