import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.LegalModel.Builders

/-!
# 道路交通安全法第五章（2021-04-29 修正施行）
每项检查针对同一事故和相应主体。三值表示成立、否定和待核。
只核对所引条款的指定条件，不从单一条件未触发推出一般许可。
https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/fl/205308/index.html
-/

namespace CnLaw.Semantics.Administrative.RoadTraffic.AccidentHandling
open CnLaw CnLaw.Organization

@[legal_model] def driverRescueReport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 70 "1"
       "在道路上发生交通事故，车辆驾驶人应当立即停车，保护现场；造成人身伤亡的，车辆驾驶人应当立即抢救受伤人员，并迅速报告执勤的交通警察或者公安机关交通管理部门。因抢救受伤人员变动现场的，应当标明位置。乘车人、过往车辆驾驶人、过往行人应当予以协助。"
     methods := [.literal]
     conclusion := "在道路上发生事故造成人身伤亡时，车辆驾驶人须立即抢救受伤人员并迅速报告。"
     scopeNote := "只判本项触发。先行停车保护现场不以伤亡为条件。"
     externalFacts := ["道路上发生事故、主体是车辆驾驶人、事故造成人身伤亡。"] },
   fun onRoad driver casualty =>
     (onRoad.and driver).and casualty⟩

theorem driver_rescue_report (a b c : FactStatus) :
    (driverRescueReport.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established) ∧
    (driverRescueReport.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model] def immediateExit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 70 "2"
       "在道路上发生交通事故，未造成人身伤亡，当事人对事实及成因无争议的，可以即行撤离现场，恢复交通，自行协商处理损害赔偿事宜；不即行撤离现场的，应当迅速报告执勤的交通警察或者公安机关交通管理部门。"
     methods := [.literal]
     conclusion := "无伤亡且事实及成因无争议时，当事人可以即行撤离、恢复交通并自行协商。"
     scopeNote := "只判断本款许可。未确认分歧不等于无争议。"
     externalFacts := ["道路上发生事故、人身伤亡、对事实或成因有争议。"] },
   fun onRoad casualty dispute =>
     (onRoad.and casualty.not).and dispute.not⟩

theorem immediate_exit_conditions (a b c : FactStatus) :
    (immediateExit.expected a b c = .established ↔
      a = .established ∧ b = .negated ∧ c = .negated) ∧
    (immediateExit.expected a b c = .negated ↔
      a = .negated ∨ b = .established ∨ c = .established) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model] def reportIfStaying :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 70 "2"
       "在道路上发生交通事故，未造成人身伤亡，当事人对事实及成因无争议的，可以即行撤离现场，恢复交通，自行协商处理损害赔偿事宜；不即行撤离现场的，应当迅速报告执勤的交通警察或者公安机关交通管理部门。"
     methods := [.literal, .systematic]
     conclusion := "在道路上发生未造成人身伤亡的交通事故而未即行撤离现场时，不论当事人对事实或成因有无争议，均应当迅速报告。"
     scopeNote := "结合第70条第2款体系读法与《道路交通安全法实施条例》第86、87条核验留场报告义务；是否对事实或成因有争议不影响本项报告义务。伤亡事故报告另见第70条第1款，设施损毁等特殊情形另见《实施条例》第88条。"
     supporting :=
       [⟨⟨⟨.registered "road_traffic_safety_law_impl",
           "2017-10-07", ArticleId.ordinary 86, "1"⟩,
          "机动车与机动车、机动车与非机动车在道路上发生未造成人身伤亡的交通事故，当事人对事实及成因无争议的，在记录交通事故的时间、地点、对方当事人的姓名和联系方式、机动车牌号、驾驶证号、保险凭证号、碰撞部位，并共同签名后，撤离现场，自行协商损害赔偿事宜。当事人对交通事故事实及成因有争议的，应当迅速报警。"⟩,
         .relatedProvision,
         "《道路交通安全法实施条例》第86条明确机动车相关无伤亡事故当事人对事实及成因有争议的，应当迅速报警。"⟩,
        ⟨⟨⟨.registered "road_traffic_safety_law_impl",
           "2017-10-07", ArticleId.ordinary 87, "1"⟩,
          "非机动车与非机动车或者行人在道路上发生交通事故，未造成人身伤亡，且基本事实及成因清楚的，当事人应当先撤离现场，再自行协商处理损害赔偿事宜。当事人对交通事故事实及成因有争议的，应当迅速报警。"⟩,
         .relatedProvision,
         "《道路交通安全法实施条例》第87条明确非机动车与非机动车或者行人无伤亡事故当事人对事实及成因有争议的，应当迅速报警。"⟩]
     externalFacts := ["道路上发生事故、人身伤亡、对事实或成因有争议（仅作独立性对照输入，不构成留场报告的阻却条件）、已即行撤离。"] },
   fun onRoad casualty _dispute left =>
     (onRoad.and casualty.not).and left.not⟩

theorem report_if_staying (a b c d : FactStatus) :
    (reportIfStaying.expected a b c d = .established ↔
      a = .established ∧ b = .negated ∧ d = .negated) ∧
    (reportIfStaying.expected a b c d = .negated ↔
      a = .negated ∨ b = .established ∨ d = .established) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

@[legal_model] def clearFirst :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 70 "3"
       "在道路上发生交通事故，仅造成轻微财产损失，并且基本事实清楚的，当事人应当先撤离现场再进行协商处理。"
     methods := [.literal]
     conclusion := "仅轻微财产损失且基本事实清楚时，先撤离再协商。"
     scopeNote := "财损程度和基本事实清楚程度分别核实，不以成因无争议替代。"
     externalFacts := ["道路上发生事故、人身伤亡、财产损失轻微且无其他损害、基本事实清楚。"] },
   fun onRoad casualty minorOnly clear =>
     ((onRoad.and casualty.not).and minorOnly).and clear⟩

theorem clear_first_conditions (a b c d : FactStatus) :
    (clearFirst.expected a b c d = .established ↔
      a = .established ∧ b = .negated ∧ c = .established ∧ d = .established) ∧
    (clearFirst.expected a b c d = .negated ↔
      a = .negated ∨ b = .established ∨ c = .negated ∨ d = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- 同一轻微财损事故。仅改变成因争议，即行撤离许可被否定，但先撤后议条件与未即行撤离时的迅速报告义务均成立。 -/
theorem disputed_cause_control :
    immediateExit.expected .established .negated .negated = .established ∧
    immediateExit.expected .established .negated .established = .negated ∧
    clearFirst.expected .established .negated .established .established = .established ∧
    reportIfStaying.expected .established .negated .established .negated = .established ∧
    reportIfStaying.expected .established .negated .undetermined .negated = .established := by
  decide

@[legal_model] def flightReport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 71 "1"
       "车辆发生交通事故后逃逸的，事故现场目击人员和其他知情人员应当向公安机关交通管理部门或者交通警察举报。举报属实的，公安机关交通管理部门应当给予奖励。"
     methods := [.literal]
     conclusion := "车辆肇事逃逸时，现场目击人员或其他知情人员负举报义务。"
     scopeNote := "核对同一人在事故后的身份。"
     externalFacts := ["车辆肇事后逃逸、现场目击、其他知情。"] },
   fun fled witness informed =>
     fled.and (witness.or informed)⟩

theorem flight_report_trigger (a b c : FactStatus) :
    (flightReport.expected a b c = .established ↔
      a = .established ∧ (b = .established ∨ c = .established)) ∧
    (flightReport.expected a b c = .negated ↔
      a = .negated ∨ (b = .negated ∧ c = .negated)) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model] def reportReward :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 71 "1"
       "车辆发生交通事故后逃逸的，事故现场目击人员和其他知情人员应当向公安机关交通管理部门或者交通警察举报。举报属实的，公安机关交通管理部门应当给予奖励。"
     methods := [.literal]
     conclusion := "已就逃逸向交管部门或交警举报且属实，交管部门应给予奖励。"
     scopeNote := "不从存在举报义务推定已举报或举报属实。"
     externalFacts := ["已作本条举报、举报属实。"] },
   fun reported trueReport =>
     reported.and trueReport⟩

theorem reward_requires_verification (a b : FactStatus) :
    (reportReward.expected a b = .established ↔
      a = .established ∧ b = .established) ∧
    (reportReward.expected a b = .negated ↔
      a = .negated ∨ b = .negated) := by
  cases a <;> cases b <;> decide

@[legal_model] def responseBreach :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 72 "1"
       "公安机关交通管理部门接到交通事故报警后，应当立即派交通警察赶赴现场，先组织抢救受伤人员，并采取措施，尽快恢复交通。"
     methods := [.literal]
     conclusion := "交管部门接报后，未立即派警、有伤员却未先组织抢救、未采取尽快恢复交通措施，任一项可构成处置缺失。"
     scopeNote := "检查部门接报后的行为。恢复措施与实际恢复结果分开。"
     externalFacts := ["部门接报、立即派警赶赴现场、有伤员、先组织抢救、采取尽快恢复交通措施。"] },
   fun received dispatched injured rescueFirst measures =>
     received.and (dispatched.not.or ((injured.and rescueFirst.not).or measures.not))⟩

theorem response_breach (a b c d e : FactStatus) :
    (responseBreach.expected a b c d e = .established ↔
      a = .established ∧ (b = .negated ∨ (c = .established ∧ d = .negated) ∨ e = .negated)) ∧
    (responseBreach.expected a b c d e = .negated ↔
      a = .negated ∨ (b = .established ∧ (c = .negated ∨ d = .established) ∧ e = .established)) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide

@[legal_model] def custodyBreach :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 72 "2"
       "交通警察应当对交通事故现场进行勘验、检查，收集证据；因收集证据的需要，可以扣留事故车辆，但是应当妥善保管，以备核查。"
     methods := [.literal]
     conclusion := "已因收集证据扣留事故车辆而未妥善保管，构成保管义务违反。"
     scopeNote := "不将证据收集需要等同于已行使扣留权，不评价扣留依据。"
     externalFacts := ["因收集证据实际扣留事故车辆、妥善保管。"] },
   fun retained safeguarded =>
     retained.and safeguarded.not⟩

theorem custody_after_retention (a b : FactStatus) :
    (custodyBreach.expected a b = .established ↔
      a = .established ∧ b = .negated) ∧
    (custodyBreach.expected a b = .negated ↔
      a = .negated ∨ b = .established) := by
  cases a <;> cases b <;> decide

@[legal_model] def findingAndService :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 73 "1"
       "公安机关交通管理部门应当根据交通事故现场勘验、检查、调查情况和有关的检验、鉴定结论，及时制作交通事故认定书，作为处理交通事故的证据。交通事故认定书应当载明交通事故的基本事实、成因和当事人的责任，并送达当事人。"
     methods := [.literal]
     conclusion := "认定书须载明基本事实、成因和当事人责任，并送达当事人。"
     scopeNote := "只核所列记载和送达。认定书作为证据，不直接确定民事赔偿比例。"
     externalFacts := ["已制作认定书，分别核实三个记载事项和向当事人送达的情况。"] },
   fun facts cause liability served =>
     ((facts.and cause).and liability).and served⟩

theorem finding_and_service (a b c d : FactStatus) :
    (findingAndService.expected a b c d = .established ↔
      a = .established ∧ b = .established ∧ c = .established ∧ d = .established) ∧
    (findingAndService.expected a b c d = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

@[legal_model] def suitAfterMediation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 74 "2"
       "经公安机关交通管理部门调解，当事人未达成协议或者调解书生效后不履行的，当事人可以向人民法院提起民事诉讼。"
     methods := [.literal]
     conclusion := "经交管部门调解未达成协议，或者调解书生效后不履行的，可提起民事诉讼。"
     scopeNote := "仅查第二款。第一款允许当事人就赔偿争议直接起诉，调解并非前置程序。"
     externalFacts := ["同一赔偿争议已经交管部门调解、已达成协议、调解书已生效、存在生效后不履行。"] },
   fun mediated agreement effective laterDefault =>
     mediated.and (agreement.not.or (effective.and laterDefault))⟩

theorem post_mediation_route (a b c d : FactStatus) :
    (suitAfterMediation.expected a b c d = .established ↔
      a = .established ∧ (b = .negated ∨ (c = .established ∧ d = .established))) ∧
    (suitAfterMediation.expected a b c d = .negated ↔
      a = .negated ∨ (b = .established ∧ (c = .negated ∨ d = .negated))) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

@[legal_model] def rescueBreach :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 75 "1"
       "医疗机构对交通事故中的受伤人员应当及时抢救，不得因抢救费用未及时支付而拖延救治。肇事车辆参加机动车第三者责任强制保险的，由保险公司在责任限额范围内支付抢救费用；抢救费用超过责任限额的，未参加机动车第三者责任强制保险或者肇事后逃逸的，由道路交通事故社会救助基金先行垫付部分或者全部抢救费用，道路交通事故社会救助基金管理机构有权向交通事故责任人追偿。"
     methods := [.literal]
     conclusion := "受伤人员应获及时抢救，医疗机构不得因抢救费用未及时支付拖延救治。"
     scopeNote := "核医疗机构救治，不推定付款主体。"
     externalFacts := ["存在受伤人员、及时抢救、因费用未及时支付而拖延救治。"] },
   fun injured timely delayedForCost =>
     injured.and (timely.not.or delayedForCost)⟩

theorem rescue_without_payment (a b c : FactStatus) :
    (rescueBreach.expected a b c = .established ↔
      a = .established ∧ (b = .negated ∨ c = .established)) ∧
    (rescueBreach.expected a b c = .negated ↔
      a = .negated ∨ (b = .established ∧ c = .negated)) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model] def fundGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 75 "1"
       "医疗机构对交通事故中的受伤人员应当及时抢救，不得因抢救费用未及时支付而拖延救治。肇事车辆参加机动车第三者责任强制保险的，由保险公司在责任限额范围内支付抢救费用；抢救费用超过责任限额的，未参加机动车第三者责任强制保险或者肇事后逃逸的，由道路交通事故社会救助基金先行垫付部分或者全部抢救费用，道路交通事故社会救助基金管理机构有权向交通事故责任人追偿。"
     methods := [.literal]
     conclusion := "抢救费用超限、未参保、肇事后逃逸任一项成立，触发救助基金垫付事由。"
     scopeNote := "只查有抢救费用时的垫付事由，不确定垫付数额、实际支付或追偿。"
     externalFacts := ["抢救费用超过适用责任限额、肇事车辆已参加交强险、肇事后逃逸。"] },
   fun overLimit insured fled =>
     (overLimit.or insured.not).or fled⟩

theorem fund_advance_ground (a b c : FactStatus) :
    (fundGround.expected a b c = .established ↔
      a = .established ∨ b = .negated ∨ c = .established) ∧
    (fundGround.expected a b c = .negated ↔
      a = .negated ∧ b = .established ∧ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model] def insuredLayer :
    LegalModel (Nat → Nat → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 76 "1"
       "机动车发生交通事故造成人身伤亡、财产损失的，由保险公司在机动车第三者责任强制保险责任限额范围内予以赔偿；不足的部分，按照下列规定承担赔偿责任："
     methods := [.literal]
     conclusion := "保险人在责任限额内赔偿，另列不足部分。"
     scopeNote := "同一已核定赔偿项目和对应可用限额，单位分。限于有保险且适用本款的事故，不跨分项挪用限额。"
     externalFacts := ["核定损失、对应交强险可用责任限额。"] },
   fun loss limit => (min loss limit, loss - min loss limit)⟩

theorem insurance_partition (loss limit : Nat) :
    (insuredLayer.expected loss limit).1 = min loss limit ∧
    (insuredLayer.expected loss limit).1 + (insuredLayer.expected loss limit).2 = loss ∧
    ((insuredLayer.expected loss limit).2 = 0 ↔ loss ≤ limit) := by
  change min loss limit = min loss limit ∧
    min loss limit + (loss - min loss limit) = loss ∧ (loss - min loss limit = 0 ↔ loss ≤ limit)
  omega

@[legal_model] def motorShares :
    LegalModel (Nat → Nat → Nat → Nat → Option (Nat × Nat × Nat)) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 76 "1.1"
       "（一）机动车之间发生交通事故的，由有过错的一方承担赔偿责任；双方都有过错的，按照各自过错的比例分担责任。"
     methods := [.literal]
     conclusion := "两机动车按过错权重分担不足部分，返回双方分子与共同分母。"
     scopeNote := "已核定两车权重，单方有过错时另一方权重为零。两者均为零不分配，不对分以下份额取整。"
     externalFacts := ["核定损失和对应可用责任限额（分）、双方过错权重。"] },
   fun loss limit a b =>
     let residual := (insuredLayer.expected loss limit).2
     if a + b = 0 then none else some (residual * a, residual * b, a + b)⟩

theorem shares_defined (loss limit a b : Nat) :
    (motorShares.expected loss limit a b).isSome = true ↔ 0 < a + b := by
  change (if a + b = 0 then none else some (_, _, a + b) : Option (Nat × Nat × Nat)).isSome = true ↔ _
  split <;> simp_all <;> omega

theorem shares_exact (loss limit a b x y d : Nat)
    (h : motorShares.expected loss limit a b = some (x, y, d)) :
    d = a + b ∧ 0 < d ∧ x = (loss - limit) * a ∧ y = (loss - limit) * b ∧
    min loss limit * d + (x + y) = loss * d := by
  simp only [motorShares, insuredLayer] at h
  split at h
  · contradiction
  · obtain ⟨rfl, rfl, rfl⟩ := Prod.mk.inj (Option.some.inj h) |>.imp_right Prod.mk.inj
    have rem : loss - min loss limit = loss - limit := by omega
    refine ⟨rfl, by omega, by rw [rem], by rw [rem], ?_⟩
    rw [← Nat.mul_add, ← Nat.add_mul, show min loss limit + (loss - min loss limit) = loss by omega]

theorem one_fen_residual (limit : Nat) :
    motorShares.expected (limit + 1) limit 1 1 = some (1, 1, 2) ∧
    motorShares.expected (limit + 1) limit 0 0 = none := by
  simp [motorShares, insuredLayer, Nat.min_eq_right (Nat.le_succ limit)]

@[legal_model] def offRoadReference :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 77 "1"
       "车辆在道路以外通行时发生的事故，公安机关交通管理部门接到报案的，参照本法有关规定办理。"
     methods := [.literal]
     conclusion := "车辆在道路以外通行时发生事故，交管部门接到报案后参照有关规定办理。"
     scopeNote := "不先套用道路内事故定义，不由参照办理推出实体赔偿责任。"
     externalFacts := ["事故在道路以外、车辆正通行、公安机关交通管理部门已接到报案。"] },
   fun offRoad travelling received =>
     (offRoad.and travelling).and received⟩

theorem off_road_reference (a b c : FactStatus) :
    (offRoadReference.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established) ∧
    (offRoadReference.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

-- 条号属于可核对的数据。仅调整条号而保留计算逻辑时也应使回归失败。
example : driverRescueReport.reading.source.provision.article = .ordinary 70 := rfl

/-! ### 逐款核对问题
枚举值表示应当审查的法律问题。每个问题保留相应条件，列入清单不表示该条件已经满足。
分号或句号后的分支仍受原款共同前提约束。数值计算与事实待核由专题函数分别处理。 -/

@[legal_model, legal_non_action] inductive AccidentIssue where
  | stopAndProtect | injuryRescueAndPromptReport | markRescueDisplacement | assistanceByPassengersAndPassingDriversAndPedestrians
  | uncontestedExitAndSettlement | promptReportIfStaying
  | minorDamageClearFactsExitBeforeTalks
  | witnessOrInformedReport | verifiedReportReward
  | dispatchImmediately | rescueFirst | restoreTrafficPromptly
  | sceneInspectionAndEvidence | retentionForEvidenceOnly | custodyAfterRetention
  | professionalExaminationReferral | appraiserSignature
  | timelyFindingFromEvidence | recordFactsCauseResponsibility | serveParties
  | requestPoliceMediation | directCivilAction
  | suitAfterNoAgreementOrDefault
  | timelyTreatment | noPaymentDelay | insuredRescueUpToLimit | fundAdvanceOnAnyGround | fundManagerRecourse
  | compulsoryInsuranceFirst | distributeOnlyShortfall
  | atFaultMotoristLiable | bothAtFaultProRata
  | motorLiableAbsentVulnerableFault | reductionOnProvenFault | faultlessMotorTenPercentCap
  | deliberateCollisionExemption
  | offRoadReportReferenceProcedure
  deriving DecidableEq, Repr

@[legal_model] def art70_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 70) "1"
    "在道路上发生交通事故，车辆驾驶人应当立即停车，保护现场；造成人身伤亡的，车辆驾驶人应当立即抢救受伤人员，并迅速报告执勤的交通警察或者公安机关交通管理部门。因抢救受伤人员变动现场的，应当标明位置。乘车人、过往车辆驾驶人、过往行人应当予以协助。").literalModel
    "道路事故中停车保护现场与伤亡时抢救报告分开。救人移位须标明位置，乘车人及过往驾驶人、行人须协助。"
    "第70条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.stopAndProtect, .injuryRescueAndPromptReport, .markRescueDisplacement, .assistanceByPassengersAndPassingDriversAndPedestrians]

@[legal_model] def art70_1Terms : LegalModel.EnumerationMapping art70_1 :=
  art70_1.mapEntries
    [("在道路上发生交通事故，车辆驾驶人应当立即停车，保护现场；", [.stopAndProtect]),
     ("造成人身伤亡的，车辆驾驶人应当立即抢救受伤人员，并迅速报告执勤的交通警察或者公安机关交通管理部门。", [.injuryRescueAndPromptReport]),
     ("因抢救受伤人员变动现场的，应当标明位置。", [.markRescueDisplacement]),
     ("乘车人、过往车辆驾驶人、过往行人应当予以协助。", [.assistanceByPassengersAndPassingDriversAndPedestrians])]

@[legal_model] def art70_2 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 70) "2"
    "在道路上发生交通事故，未造成人身伤亡，当事人对事实及成因无争议的，可以即行撤离现场，恢复交通，自行协商处理损害赔偿事宜；不即行撤离现场的，应当迅速报告执勤的交通警察或者公安机关交通管理部门。").literalModel
    "无伤亡且事实和成因无争议时可以即撤、恢复交通、自行协商；无伤亡而未即行撤离现场时（结合《道路交通安全法实施条例》第86、87条，不论对事实及成因有无争议）均须迅速报告。"
    "第70条 2，仅列本处核对事项。留场报告义务不以事实及成因无争议为前提，适用与否须结合具体事实及相关例外。"
    [.uncontestedExitAndSettlement, .promptReportIfStaying]

@[legal_model] def art70_2Terms : LegalModel.EnumerationMapping art70_2 :=
  art70_2.mapEntries
    [("在道路上发生交通事故，未造成人身伤亡，当事人对事实及成因无争议的，可以即行撤离现场，恢复交通，自行协商处理损害赔偿事宜；", [.uncontestedExitAndSettlement]),
     ("不即行撤离现场的，应当迅速报告执勤的交通警察或者公安机关交通管理部门。", [.promptReportIfStaying])]

@[legal_model] def art70_3 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 70) "3"
    "在道路上发生交通事故，仅造成轻微财产损失，并且基本事实清楚的，当事人应当先撤离现场再进行协商处理。").literalModel
    "仅有轻微财损且基本事实清楚时先撤离再协商。"
    "第70条 3，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.minorDamageClearFactsExitBeforeTalks]

@[legal_model] def art70_3Terms : LegalModel.EnumerationMapping art70_3 :=
  art70_3.mapSingle
    "在道路上发生交通事故，仅造成轻微财产损失，并且基本事实清楚的，当事人应当先撤离现场再进行协商处理。"

@[legal_model] def art71_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 71) "1"
    "车辆发生交通事故后逃逸的，事故现场目击人员和其他知情人员应当向公安机关交通管理部门或者交通警察举报。举报属实的，公安机关交通管理部门应当给予奖励。").literalModel
    "目击者及其他知情人须举报逃逸，交管部门在举报属实时须奖励。"
    "第71条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.witnessOrInformedReport, .verifiedReportReward]

@[legal_model] def art71_1Terms : LegalModel.EnumerationMapping art71_1 :=
  art71_1.mapEntries
    [("车辆发生交通事故后逃逸的，事故现场目击人员和其他知情人员应当向公安机关交通管理部门或者交通警察举报。", [.witnessOrInformedReport]),
     ("举报属实的，公安机关交通管理部门应当给予奖励。", [.verifiedReportReward])]

@[legal_model] def art72_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 72) "1"
    "公安机关交通管理部门接到交通事故报警后，应当立即派交通警察赶赴现场，先组织抢救受伤人员，并采取措施，尽快恢复交通。").literalModel
    "交管部门接报后须立即派警，先组织救人并采取措施尽快恢复交通。"
    "第72条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.dispatchImmediately, .rescueFirst, .restoreTrafficPromptly]

@[legal_model] def art72_1Terms : LegalModel.EnumerationMapping art72_1 :=
  art72_1.mapSingle
    "公安机关交通管理部门接到交通事故报警后，应当立即派交通警察赶赴现场，先组织抢救受伤人员，并采取措施，尽快恢复交通。"

@[legal_model] def art72_2 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 72) "2"
    "交通警察应当对交通事故现场进行勘验、检查，收集证据；因收集证据的需要，可以扣留事故车辆，但是应当妥善保管，以备核查。").literalModel
    "勘验检查、取证是交警职责。因取证需要可以扣车，扣后须妥善保管备查。"
    "第72条 2，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.sceneInspectionAndEvidence, .retentionForEvidenceOnly, .custodyAfterRetention]

@[legal_model] def art72_2Terms : LegalModel.EnumerationMapping art72_2 :=
  art72_2.mapEntries
    [("交通警察应当对交通事故现场进行勘验、检查，收集证据；", [.sceneInspectionAndEvidence]),
     ("因收集证据的需要，可以扣留事故车辆，但是应当妥善保管，以备核查。", [.retentionForEvidenceOnly, .custodyAfterRetention])]

@[legal_model] def art72_3 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 72) "3"
    "对当事人的生理、精神状况等专业性较强的检验，公安机关交通管理部门应当委托专门机构进行鉴定。鉴定结论应当由鉴定人签名。").literalModel
    "专业检验由交管部门委托专门机构鉴定，鉴定人须签名。"
    "第72条 3，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.professionalExaminationReferral, .appraiserSignature]

@[legal_model] def art72_3Terms : LegalModel.EnumerationMapping art72_3 :=
  art72_3.mapEntries
    [("对当事人的生理、精神状况等专业性较强的检验，公安机关交通管理部门应当委托专门机构进行鉴定。", [.professionalExaminationReferral]),
     ("鉴定结论应当由鉴定人签名。", [.appraiserSignature])]

@[legal_model] def art73_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 73) "1"
    "公安机关交通管理部门应当根据交通事故现场勘验、检查、调查情况和有关的检验、鉴定结论，及时制作交通事故认定书，作为处理交通事故的证据。交通事故认定书应当载明交通事故的基本事实、成因和当事人的责任，并送达当事人。").literalModel
    "交管部门须依现场调查及检验鉴定及时制作认定书作为证据，记载事实、成因与责任并送达。"
    "第73条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.timelyFindingFromEvidence, .recordFactsCauseResponsibility, .serveParties]

@[legal_model] def art73_1Terms : LegalModel.EnumerationMapping art73_1 :=
  art73_1.mapEntries
    [("公安机关交通管理部门应当根据交通事故现场勘验、检查、调查情况和有关的检验、鉴定结论，及时制作交通事故认定书，作为处理交通事故的证据。", [.timelyFindingFromEvidence]),
     ("交通事故认定书应当载明交通事故的基本事实、成因和当事人的责任，并送达当事人。", [.recordFactsCauseResponsibility, .serveParties])]

@[legal_model] def art74_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 74) "1"
    "对交通事故损害赔偿的争议，当事人可以请求公安机关交通管理部门调解，也可以直接向人民法院提起民事诉讼。").literalModel
    "赔偿争议可申请交管调解，也可直接提起民事诉讼。"
    "第74条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.requestPoliceMediation, .directCivilAction]

@[legal_model] def art74_1Terms : LegalModel.EnumerationMapping art74_1 :=
  art74_1.mapSingle
    "对交通事故损害赔偿的争议，当事人可以请求公安机关交通管理部门调解，也可以直接向人民法院提起民事诉讼。"

@[legal_model] def art74_2 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 74) "2"
    "经公安机关交通管理部门调解，当事人未达成协议或者调解书生效后不履行的，当事人可以向人民法院提起民事诉讼。").literalModel
    "调解未达协议或生效调解书未获履行，均可起诉。"
    "第74条 2，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.suitAfterNoAgreementOrDefault]

@[legal_model] def art74_2Terms : LegalModel.EnumerationMapping art74_2 :=
  art74_2.mapSingle
    "经公安机关交通管理部门调解，当事人未达成协议或者调解书生效后不履行的，当事人可以向人民法院提起民事诉讼。"

@[legal_model] def art75_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 75) "1"
    "医疗机构对交通事故中的受伤人员应当及时抢救，不得因抢救费用未及时支付而拖延救治。肇事车辆参加机动车第三者责任强制保险的，由保险公司在责任限额范围内支付抢救费用；抢救费用超过责任限额的，未参加机动车第三者责任强制保险或者肇事后逃逸的，由道路交通事故社会救助基金先行垫付部分或者全部抢救费用，道路交通事故社会救助基金管理机构有权向交通事故责任人追偿。").literalModel
    "医疗机构须及时抢救，不能因迟付费用拖延。保险限额内支付、超限或未保或逃逸时基金部分或全部垫付、管理机构追偿分别核对。"
    "第75条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.timelyTreatment, .noPaymentDelay, .insuredRescueUpToLimit, .fundAdvanceOnAnyGround, .fundManagerRecourse]

@[legal_model] def art75_1Terms : LegalModel.EnumerationMapping art75_1 :=
  art75_1.mapEntries
    [("医疗机构对交通事故中的受伤人员应当及时抢救，不得因抢救费用未及时支付而拖延救治。", [.timelyTreatment, .noPaymentDelay]),
     ("肇事车辆参加机动车第三者责任强制保险的，由保险公司在责任限额范围内支付抢救费用；", [.insuredRescueUpToLimit]),
     ("抢救费用超过责任限额的，未参加机动车第三者责任强制保险或者肇事后逃逸的，由道路交通事故社会救助基金先行垫付部分或者全部抢救费用，道路交通事故社会救助基金管理机构有权向交通事故责任人追偿。", [.fundAdvanceOnAnyGround, .fundManagerRecourse])]

@[legal_model] def art76_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 76) "1"
    "机动车发生交通事故造成人身伤亡、财产损失的，由保险公司在机动车第三者责任强制保险责任限额范围内予以赔偿；不足的部分，按照下列规定承担赔偿责任：").literalModel
    "机动车事故造成伤亡或财损，先适用交强险限额，余款分情形处理。"
    "第76条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.compulsoryInsuranceFirst, .distributeOnlyShortfall]

@[legal_model] def art76_1Terms : LegalModel.EnumerationMapping art76_1 :=
  art76_1.mapSingle
    "机动车发生交通事故造成人身伤亡、财产损失的，由保险公司在机动车第三者责任强制保险责任限额范围内予以赔偿；不足的部分，按照下列规定承担赔偿责任："

@[legal_model] def art76_1_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 76) "1.1"
    "（一）机动车之间发生交通事故的，由有过错的一方承担赔偿责任；双方都有过错的，按照各自过错的比例分担责任。").literalModel
    "两机动车间由过错方承担，双方均有过错按比例分担。"
    "第76条 1.1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.atFaultMotoristLiable, .bothAtFaultProRata]

@[legal_model] def art76_1_1Terms : LegalModel.EnumerationMapping art76_1_1 :=
  art76_1_1.mapEntries
    [("（一）机动车之间发生交通事故的，由有过错的一方承担赔偿责任；", [.atFaultMotoristLiable]),
     ("双方都有过错的，按照各自过错的比例分担责任。", [.bothAtFaultProRata])]

@[legal_model] def art76_1_2 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 76) "1.2"
    "（二）机动车与非机动车驾驶人、行人之间发生交通事故，非机动车驾驶人、行人没有过错的，由机动车一方承担赔偿责任；有证据证明非机动车驾驶人、行人有过错的，根据过错程度适当减轻机动车一方的赔偿责任；机动车一方没有过错的，承担不超过百分之十的赔偿责任。").literalModel
    "涉及非机动车驾驶人或行人时，对方无过错、证据证明对方过错及机动车无过错分别对应担责、适当减责及百分之十上限，条件可能并存。"
    "第76条 1.2，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.motorLiableAbsentVulnerableFault, .reductionOnProvenFault, .faultlessMotorTenPercentCap]

@[legal_model] def art76_1_2Terms : LegalModel.EnumerationMapping art76_1_2 :=
  art76_1_2.mapEntries
    [("（二）机动车与非机动车驾驶人、行人之间发生交通事故，非机动车驾驶人、行人没有过错的，由机动车一方承担赔偿责任；", [.motorLiableAbsentVulnerableFault]),
     ("有证据证明非机动车驾驶人、行人有过错的，根据过错程度适当减轻机动车一方的赔偿责任；", [.reductionOnProvenFault]),
     ("机动车一方没有过错的，承担不超过百分之十的赔偿责任。", [.faultlessMotorTenPercentCap])]

@[legal_model] def art76_2 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 76) "2"
    "交通事故的损失是由非机动车驾驶人、行人故意碰撞机动车造成的，机动车一方不承担赔偿责任。").literalModel
    "非机动车驾驶人或行人故意碰撞造成的损失，机动车一方免责。"
    "第76条 2，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.deliberateCollisionExemption]

@[legal_model] def art76_2Terms : LegalModel.EnumerationMapping art76_2 :=
  art76_2.mapSingle
    "交通事故的损失是由非机动车驾驶人、行人故意碰撞机动车造成的，机动车一方不承担赔偿责任。"

@[legal_model] def art77_1 : LegalModel (List AccidentIssue) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_044", "2021-04-29"⟩ (.ordinary 77) "1"
    "车辆在道路以外通行时发生的事故，公安机关交通管理部门接到报案的，参照本法有关规定办理。").literalModel
    "道路外通行事故由交管部门接报后参照办理。"
    "第77条 1，仅列本处核对事项。适用与否须结合具体事实及相关例外。"
    [.offRoadReportReferenceProcedure]

@[legal_model] def art77_1Terms : LegalModel.EnumerationMapping art77_1 :=
  art77_1.mapSingle
    "车辆在道路以外通行时发生的事故，公安机关交通管理部门接到报案的，参照本法有关规定办理。"

end CnLaw.Semantics.Administrative.RoadTraffic.AccidentHandling
