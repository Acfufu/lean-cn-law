import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《中华人民共和国招标投标法》法定期限、三家门槛与同日检查

2017 年修正，2017-12-28 施行（cn_03_015）。本模块只处理第 17、23、24、28、34、45、46、47 条
中可直接以整数日计算的期间与门槛；不判断个案节假日、送达在途时间、不可抗力顺延或
招标人内部审批流程。日序以同一连续日序上的非负整数表示；第 28 条的截止时刻与送达时刻
以同一精度的时间戳（例如以分钟计）表示，可区分前、等、后。第 17 条邀请对象、第 28 条
开标前投标人数与评标后有效投标数是三个不同阶段的计数，分别建模、不得互相代入。

第 28 条第 1 款要求“截止时间前”送达，第 2 款要求对“截止时间后”送达的投标文件拒收；
模型以同一精度的时间戳（例如以分钟计）表示截止时刻与送达时刻，前、等、后三种关系均可区分，
恰在截止时刻送达的情形两条均未明示，本模块保留该空档（不把“前”扩张为“前或当时”）。
-/
namespace CnLaw.Semantics.BiddingPeriods
open CnLaw

@[legal_source] def art17p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 17, "1"⟩
  quotation := "招标人采用邀请招标方式的，应当向三个以上具备承担招标项目的能力、资信良好的特定的法人或者其他组织发出投标邀请书。"

@[legal_source] def art23p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 23, "1"⟩
  quotation := "招标人对已发出的招标文件进行必要的澄清或者修改的，应当在招标文件要求提交投标文件截止时间至少十五日前，以书面形式通知所有招标文件收受人。该澄清或者修改的内容为招标文件的组成部分。"

@[legal_source] def art24p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 24, "1"⟩
  quotation := "招标人应当确定投标人编制投标文件所需要的合理时间；但是，依法必须进行招标的项目，自招标文件开始发出之日起至投标人提交投标文件截止之日止，最短不得少于二十日。"

@[legal_source] def art28p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 28, "1"⟩
  quotation := "投标人应当在招标文件要求提交投标文件的截止时间前，将投标文件送达投标地点。招标人收到投标文件后，应当签收保存，不得开启。投标人少于三个的，招标人应当依照本法重新招标。"

@[legal_source] def art28p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 28, "2"⟩
  quotation := "在招标文件要求提交投标文件的截止时间后送达的投标文件，招标人应当拒收。"

@[legal_source] def art34 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 34, "1"⟩
  quotation := "开标应当在招标文件确定的提交投标文件截止时间的同一时间公开进行；开标地点应当为招标文件中预先确定的地点。"

@[legal_source] def art45p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 45, "1"⟩
  quotation := "中标人确定后，招标人应当向中标人发出中标通知书，并同时将中标结果通知所有未中标的投标人。"

@[legal_source] def art46p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 46, "1"⟩
  quotation := "招标人和中标人应当自中标通知书发出之日起三十日内，按照招标文件和中标人的投标文件订立书面合同。招标人和中标人不得再行订立背离合同实质性内容的其他协议。"

@[legal_source] def art47 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_015", "2017-12-28", 47, "1"⟩
  quotation := "依法必须进行招标的项目，招标人应当自确定中标人之日起十五日内，向有关行政监督部门提交招标投标情况的书面报告。"

/-- 第 24 条：依法必须招标项目，从招标文件开始发出至投标截止的最短准备期为 20 日。 -/
@[legal_model] def moduleJudgments (days : Nat) : Bool :=
  decide (20 ≤ days)

@[legal_model] def statuteModel : LegalModel (Nat → Bool) :=
  ⟨{ source := art24p1
     methods := [.literal]
     conclusion := "依法必须招标项目的准备期自招标文件开始发出之日起算，到提交投标文件截止之日止，不足 20 日即违反最短期限。"
     scopeNote := "仅适用于依法必须进行招标的项目；第 1 句的“合理时间”对非必须招标项目保留开放评价。"
     externalFacts := ["招标文件开始发出之日、投标文件提交截止之日，以及项目属于依法必须招标的项目。"] },
   moduleJudgments⟩

/-- 20 日是最短期限，正好 20 日已满足。 -/
theorem prep_iff (days : Nat) :
    statuteModel.expected days = true ↔ 20 ≤ days := by
  simp [statuteModel, moduleJudgments]

theorem prep_exact_min : statuteModel.expected 20 = true := by decide

theorem prep_short : statuteModel.expected 19 = false := by decide

theorem prep_below_iff (days : Nat) :
    statuteModel.expected days = false ↔ days < 20 := by
  have h : (decide (20 ≤ days) = false) ↔ days < 20 := by
    rw [decide_eq_false_iff_not, Nat.not_le]
  simpa [statuteModel, moduleJudgments] using h

theorem prep_monotone {a b : Nat} (h : a ≤ b)
    (ha : statuteModel.expected a = true) : statuteModel.expected b = true := by
  rw [prep_iff] at ha ⊢
  omega

/-- 第 23 条：对已发出招标文件的澄清或修改，至迟应在投标截止时间 15 日前书面通知。 -/
@[legal_model] def clarificationRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art23p1
     methods := [.literal]
     conclusion := "以截止日为基准，澄清或修改的书面通知日加上 15 日不得超过截止日；内容成为招标文件组成部分。"
     scopeNote := "仅检验“至少 15 日”的通知期，书面形式、通知覆盖全部收受人以及内容必要性另行核查。"
     externalFacts := ["投标文件提交截止之日、澄清或修改的书面通知之日。"] },
   fun deadline notice => decide (notice + 15 ≤ deadline)⟩

theorem clarification_iff (deadline notice : Nat) :
    clarificationRule.expected deadline notice = true ↔ notice + 15 ≤ deadline := by
  simp [clarificationRule]

theorem clarification_exact (notice : Nat) :
    clarificationRule.expected (notice + 15) notice = true := by
  simp [clarificationRule]

theorem clarification_late (notice : Nat) :
    clarificationRule.expected (notice + 14) notice = false := by
  simp [clarificationRule]

theorem clarification_monotone {d₁ d₂ notice : Nat} (h : d₁ ≤ d₂)
    (hd : clarificationRule.expected d₁ notice = true) :
    clarificationRule.expected d₂ notice = true := by
  rw [clarification_iff] at hd ⊢
  omega

theorem clarification_zero (deadline : Nat) :
    clarificationRule.expected deadline 0 = true ↔ 15 ≤ deadline := by
  rw [clarification_iff]

/-- 第 46 条第 1 款：自中标通知书发出之日起 30 日内订立书面合同。 -/
@[legal_model] def contractRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art46p1
     methods := [.literal]
     conclusion := "以中标通知书发出日为起算点，书面合同不得先于通知书发出日订立，且订立日不得超过第 30 日；同时不得另行订立背离实质性内容的其他协议。"
     scopeNote := "只在双方按招标文件和中标人投标文件订约的前提下检验先后顺序与订立期限，不判断其他协议是否背离实质内容。"
     externalFacts := ["中标通知书发出之日、书面合同订立之日。"] },
   fun notice contractDay => decide (notice ≤ contractDay ∧ contractDay ≤ notice + 30)⟩

theorem contract_iff (notice contractDay : Nat) :
    contractRule.expected notice contractDay = true ↔
      notice ≤ contractDay ∧ contractDay ≤ notice + 30 := by
  simp [contractRule]

theorem contract_before_notice (notice contractDay : Nat) (h : contractDay < notice) :
    contractRule.expected notice contractDay = false := by
  simp [contractRule]
  omega

theorem contract_exact (notice : Nat) :
    contractRule.expected notice (notice + 30) = true := by
  simp [contractRule]

theorem contract_late (notice : Nat) :
    contractRule.expected notice (notice + 31) = false := by
  simp [contractRule]

/-- 通知书发出日向后推迟时，只要合同日仍不早于新的发出日，原先通过的订约仍在窗口内。 -/
theorem contract_monotone {n₁ n₂ day : Nat} (h : n₁ ≤ n₂)
    (hd : contractRule.expected n₁ day = true) (hday : n₂ ≤ day) :
    contractRule.expected n₂ day = true := by
  rw [contract_iff] at hd ⊢
  omega

/-- 第 47 条：依法必须招标项目，自确定中标人之日起 15 日内提交书面报告。 -/
@[legal_model] def reportRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art47
     methods := [.literal]
     conclusion := "以确定中标人之日为起算点，书面报告不得先于确定中标人之日提交，且提交日不得超过第 15 日。"
     scopeNote := "只检验报告先后顺序与 15 日报送期限；报告内容与受理部门按有关行政监督规定另核。"
     externalFacts := ["确定中标人之日、书面报告提交之日。"] },
   fun determination reportDay => decide (determination ≤ reportDay ∧ reportDay ≤ determination + 15)⟩

theorem report_iff (determination reportDay : Nat) :
    reportRule.expected determination reportDay = true ↔
      determination ≤ reportDay ∧ reportDay ≤ determination + 15 := by
  simp [reportRule]

theorem report_before_determination (determination reportDay : Nat)
    (h : reportDay < determination) :
    reportRule.expected determination reportDay = false := by
  simp [reportRule]
  omega

theorem report_exact (determination : Nat) :
    reportRule.expected determination (determination + 15) = true := by
  simp [reportRule]

theorem report_late (determination : Nat) :
    reportRule.expected determination (determination + 16) = false := by
  simp [reportRule]

/-- 定标日向后推迟时，只要报告日仍不早于新的定标日，原先通过的报告仍在窗口内。 -/
theorem report_monotone {d₁ d₂ day : Nat} (h : d₁ ≤ d₂)
    (hd : reportRule.expected d₁ day = true) (hday : d₂ ≤ day) :
    reportRule.expected d₂ day = true := by
  rw [report_iff] at hd ⊢
  omega

/-- 第 28 条第 2 款：截止时间后才送达的投标文件，招标人应当拒收。 -/
@[legal_model] def lateRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art28p2
     methods := [.literal]
     conclusion := "到达时刻严格晚于投标截止时刻，即触发拒收义务。"
     scopeNote := "截止时刻与到达时刻须以同一精度的时间戳（例如以分钟计）表示；同日内的先后由时间戳区分。"
     externalFacts := ["招标文件要求的投标截止时刻、投标文件实际送达时刻，同一时间精度。"] },
   fun deadline arrival => decide (deadline < arrival)⟩

/-- 第 28 条第 1 款：投标人应当在截止时间前送达。 -/
@[legal_model] def timelyRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art28p1
     methods := [.literal]
     conclusion := "到达时刻严格早于投标截止时刻，才符合“截止时间前”送达的要求。"
     scopeNote := "只给出“前”的正向条件；遵循同一时间精度，同一日更早或更晚的时刻可区分；第 28 条第 1 款同时要求签收保存且不得开启。"
     externalFacts := ["招标文件要求的投标截止时刻、投标文件实际送达时刻，同一时间精度。"] },
   fun deadline arrival => decide (arrival < deadline)⟩

theorem late_iff (deadline arrival : Nat) :
    lateRule.expected deadline arrival = true ↔ deadline < arrival := by
  simp [lateRule]

theorem timely_iff (deadline arrival : Nat) :
    timelyRule.expected deadline arrival = true ↔ arrival < deadline := by
  simp [timelyRule]

theorem timely_before (arrival : Nat) :
    timelyRule.expected (arrival + 1) arrival = true := by
  simp [timelyRule]

theorem late_after (deadline : Nat) :
    lateRule.expected deadline (deadline + 1) = true := by
  simp [lateRule]

--- 恰在截止时刻送达：第 28 条第 1 款的“前”与第 2 款的“后”均不覆盖。
theorem at_deadline_neither (day : Nat) :
    timelyRule.expected day day = false ∧ lateRule.expected day day = false := by
  simp [timelyRule, lateRule]

theorem at_deadline_not_rejected_and_not_timely (day : Nat) :
    lateRule.expected day day = false ∧ timelyRule.expected day day = false :=
  ⟨(at_deadline_neither day).2, (at_deadline_neither day).1⟩

/-- 同一时间精度（分钟）下，10:00 截止：09:59 在截止前、10:01 在截止后、10:00 恰为截止。 -/
theorem same_precision_before_equal_after :
    timelyRule.expected 600 599 = true ∧
    lateRule.expected 600 601 = true ∧
    timelyRule.expected 600 600 = false ∧
    lateRule.expected 600 600 = false := by
  decide

/-- 三家门槛的通用计数判断：只回答某一明确阶段的计数是否不少于三个，不指明阶段。 -/
@[legal_model] def quorumRule : LegalModel (Nat → Bool) :=
  ⟨{ source := art28p1
     supporting := [⟨art17p1, .relatedProvision, "邀请招标须向三个以上特定对象发出投标邀请书，邀请对象同为三家门槛。"⟩]
     methods := [.literal, .systematic]
     conclusion := "通用三家门槛：对某一明确阶段的计数判断是否不少于三个；本身不指明计数阶段。"
     scopeNote := "只作通用计数，不单独当作第 28 条的重新招标依据。邀请对象（第 17 条）、开标前实际投标人数（第 28 条）与评标后有效投标数是三个不同阶段，不得互相代入；具体入口见 invitationThreshold 与 article28Threshold。"
     externalFacts := ["某一明确阶段的计数（邀请对象数、开标前实际投标人数或评标后有效投标数），调用方须按阶段分别取值。"] },
   fun count => decide (3 ≤ count)⟩

theorem quorum_iff (count : Nat) :
    quorumRule.expected count = true ↔ 3 ≤ count := by
  simp [quorumRule]

theorem quorum_two : quorumRule.expected 2 = false := by decide

theorem quorum_three : quorumRule.expected 3 = true := by decide

theorem quorum_monotone {a b : Nat} (h : a ≤ b) (ha : quorumRule.expected a = true) :
    quorumRule.expected b = true := by
  rw [quorum_iff] at ha ⊢
  omega

theorem quorum_below_iff (count : Nat) :
    quorumRule.expected count = false ↔ count < 3 := by
  have h : (decide (3 ≤ count) = false) ↔ count < 3 := by
    rw [decide_eq_false_iff_not, Nat.not_le]
  simpa [quorumRule] using h

/-- 同一依法必须招标项目三个阶段的计数：受邀对象数、开标前实际投标人数、评标后有效投标数。 -/
@[legal_model] structure BidderCounts where
  invited : Nat
  submittedBeforeOpening : Nat
  validAfterEvaluation : Nat
  deriving DecidableEq, Repr

/-- 第 17 条入口：只取邀请招标的受邀对象数。 -/
@[legal_model] def invitationThreshold (c : BidderCounts) : Bool :=
  quorumRule.expected c.invited

/-- 第 28 条第 1 款入口：显式只取开标前实际递交投标文件的投标人数，不取评标后有效数。 -/
@[legal_model] def article28Threshold (c : BidderCounts) : Bool :=
  quorumRule.expected c.submittedBeforeOpening

/-- 第 28 条“投标人少于三个的，应当依照本法重新招标”：只由开标前实际投标人数决定。 -/
@[legal_model] def article28RetenderRequired (c : BidderCounts) : Bool :=
  decide (c.submittedBeforeOpening < 3)

/-- 第 17 条邀请招标的邀请对象门槛：只作用于受邀对象计数。 -/
@[legal_model] def invitationRule : LegalModel (BidderCounts → Bool) :=
  ⟨{ source := art17p1
     methods := [.literal]
     conclusion := "邀请招标的邀请对象不少于三个：只取邀请对象数，不取开标前投标人数或评标后有效投标数。"
     scopeNote := "只核对邀请对象数量；邀请对象是否具备承担能力与良好资信、邀请书是否发出另行核查。"
     externalFacts := ["邀请招标方式下实际发出投标邀请书的特定法人或者其他组织数。"] },
   invitationThreshold⟩

/-- 第 28 条第 1 款的三家门槛：只作用于开标前实际投标人数。 -/
@[legal_model] def article28QuorumRule : LegalModel (BidderCounts → Bool) :=
  ⟨{ source := art28p1
     methods := [.literal]
     conclusion := "第 28 条的三家门槛只取开标前实际递交投标文件的投标人数，不取评标后有效投标数。"
     scopeNote := "只核对开标前实际投标人数是否不少于三个；评标后有效投标数不足三个时的竞争性判断不由本规则代替。"
     externalFacts := ["依法必须招标项目开标前实际递交投标文件的独立投标人数（联合体按一个投标人计）。"] },
   article28Threshold⟩

/-- 第 28 条第 1 款的重新招标义务：以开标前实际投标人数是否少于三个为唯一计数依据。 -/
@[legal_model] def article28RetenderRule : LegalModel (BidderCounts → Bool) :=
  ⟨{ source := art28p1
     methods := [.literal]
     conclusion := "开标前实际投标人少于三个的，招标人应当依照本法重新招标；该结论不取评标后有效投标数。"
     scopeNote := "只判断第 28 条的重新招标义务是否由开标前人数触发；评标委员会依法作出的其他评标处理不在本规则内。"
     externalFacts := ["依法必须招标项目开标前实际递交投标文件的独立投标人数（联合体按一个投标人计）。"] },
   article28RetenderRequired⟩

/-- 实际登记入口 `invitationRule.expected` 与第 17 条专用判断函数相等。 -/
theorem invitationRule_expected_eq :
    invitationRule.expected = invitationThreshold := rfl

/-- 实际登记入口 `article28QuorumRule.expected` 与第 28 条门槛专用判断函数相等。 -/
theorem article28QuorumRule_expected_eq :
    article28QuorumRule.expected = article28Threshold := rfl

/-- 实际登记入口 `article28RetenderRule.expected` 与第 28 条重新招标专用判断函数相等。 -/
theorem article28RetenderRule_expected_eq :
    article28RetenderRule.expected = article28RetenderRequired := rfl

theorem invitationThreshold_iff (c : BidderCounts) :
    invitationThreshold c = true ↔ 3 ≤ c.invited := by
  simp [invitationThreshold, quorumRule]

theorem article28Threshold_iff (c : BidderCounts) :
    article28Threshold c = true ↔ 3 ≤ c.submittedBeforeOpening := by
  simp [article28Threshold, quorumRule]

theorem article28RetenderRequired_iff (c : BidderCounts) :
    article28RetenderRequired c = true ↔ c.submittedBeforeOpening < 3 := by
  simp [article28RetenderRequired]

/-- 实际登记入口的任意计数充要刻画：第 17 条只由受邀对象数是否不少于三个决定。 -/
theorem invitationRule_expected_iff (c : BidderCounts) :
    invitationRule.expected c = true ↔ 3 ≤ c.invited := by
  rw [invitationRule_expected_eq]
  exact invitationThreshold_iff c

/-- 实际登记入口的任意计数充要刻画：第 28 条门槛只由开标前实际递交数是否不少于三个决定。 -/
theorem article28QuorumRule_expected_iff (c : BidderCounts) :
    article28QuorumRule.expected c = true ↔ 3 ≤ c.submittedBeforeOpening := by
  rw [article28QuorumRule_expected_eq]
  exact article28Threshold_iff c

/-- 实际登记入口的任意计数充要刻画：第 28 条重新招标义务只由开标前实际递交数是否少于三个决定。 -/
theorem article28RetenderRule_expected_iff (c : BidderCounts) :
    article28RetenderRule.expected c = true ↔ c.submittedBeforeOpening < 3 := by
  rw [article28RetenderRule_expected_eq]
  exact article28RetenderRequired_iff c

/-- 第 28 条的门槛与重新招标义务只取决于开标前实际投标人数，不随评标后有效数改变。 -/
theorem article28_result_independent_of_valid_count
    (invited submitted v₁ v₂ : Nat) :
    article28Threshold ⟨invited, submitted, v₁⟩ = article28Threshold ⟨invited, submitted, v₂⟩ ∧
    article28RetenderRequired ⟨invited, submitted, v₁⟩ =
      article28RetenderRequired ⟨invited, submitted, v₂⟩ := by
  simp [article28Threshold, article28RetenderRequired]

/-- 邀请三家但仅两家在开标前递交：邀请数量达标（第 17 条），开标前投标人数不足（第 28 条）。 -/
theorem invited_three_submitted_two :
    invitationThreshold ⟨3, 2, 2⟩ = true ∧
    article28Threshold ⟨3, 2, 2⟩ = false ∧
    article28RetenderRequired ⟨3, 2, 2⟩ = true := by decide

/-- 三家在开标前按时递交、评标否决一份后仅余两家有效（另两份具有竞争性、无其他否决事由）：
开标前人数达标，第 28 条的重新招标义务不因评标后有效数为 2 而触发；评标后是否明显缺乏竞争
由评标委员会依《评标委员会和评标方法暂行规定》第 27 条判断，不由本模型代替。 -/
theorem valid_two_after_evaluation_no_article28_retender :
    invitationThreshold ⟨3, 3, 2⟩ = true ∧
    article28Threshold ⟨3, 3, 2⟩ = true ∧
    article28RetenderRequired ⟨3, 3, 2⟩ = false := by decide

/-- 评标后有效数为 2 或 3 时，第 28 条的门槛与重新招标结论完全相同。 -/
theorem valid_two_result_same_as_valid_three :
    (article28Threshold ⟨3, 3, 2⟩, article28RetenderRequired ⟨3, 3, 2⟩) =
      (article28Threshold ⟨3, 3, 3⟩, article28RetenderRequired ⟨3, 3, 3⟩) := by decide

/-- 直接经三个实际登记出口复核 3/2/2：邀请达标，递交不足须重新招标。 -/
theorem registered_exports_three_two_two :
    invitationRule.expected ⟨3, 2, 2⟩ = true ∧
    article28QuorumRule.expected ⟨3, 2, 2⟩ = false ∧
    article28RetenderRule.expected ⟨3, 2, 2⟩ = true := by decide

/-- 直接经三个实际登记出口复核 3/3/2：邀请与递交达标，评后有效二不触发第 28 条重新招标。 -/
theorem registered_exports_three_three_two :
    invitationRule.expected ⟨3, 3, 2⟩ = true ∧
    article28QuorumRule.expected ⟨3, 3, 2⟩ = true ∧
    article28RetenderRule.expected ⟨3, 3, 2⟩ = false := by decide

/-- 将第 28 条门槛错接为第 17 条邀请入口，在全称充要刻画下被 3/2/2 反例拒绝。 -/
theorem miswired_invitation_export_refuted :
    ¬ ∀ c : BidderCounts,
      invitationThreshold c = true ↔ 3 ≤ c.submittedBeforeOpening := by
  intro h
  have h322 := h ⟨3, 2, 2⟩
  simp [invitationThreshold, quorumRule] at h322

/-- 将第 28 条重新招标出口错接为评后有效数少于三个，在全称充要刻画下被 3/3/2 反例拒绝。 -/
theorem miswired_valid_count_retender_refuted :
    ¬ ∀ c : BidderCounts,
      decide (c.validAfterEvaluation < 3) = true ↔ c.submittedBeforeOpening < 3 := by
  intro h
  have h332 := h ⟨3, 3, 2⟩
  simp at h332

/-- 第 34 条：同日检查——开标日须与投标截止日相同；只比较日期，不比较具体时刻。 -/
@[legal_model] def openingRule : LegalModel (Nat → Nat → Bool) :=
  ⟨{ source := art34
     methods := [.literal]
     conclusion := "同日检查：开标日必须等于招标文件确定的投标截止日；地点须为招标文件预先确定的地点。"
     scopeNote := "只比较日期是否同一，是必要条件而非充分条件；不检验具体时刻（同日 10 时截止、11 时开标仍通过本项），公开方式与地点预先确定另行核查。"
     externalFacts := ["招标文件确定的投标截止之日与开标之日。"] },
   fun deadline opening => decide (opening = deadline)⟩

theorem opening_iff (deadline opening : Nat) :
    openingRule.expected deadline opening = true ↔ opening = deadline := by
  simp [openingRule]

theorem opening_same (day : Nat) :
    openingRule.expected day day = true := by
  simp [openingRule]

theorem opening_later (deadline : Nat) :
    openingRule.expected deadline (deadline + 1) = false := by
  simp [openingRule]

/-- 同一项目的期间事实；布尔开关表示是否存在已发出的澄清或修改。 -/
@[legal_model] structure TimeFacts where
  prepDays : Nat
  deadline : Nat
  hasClarification : Bool
  clarificationDay : Nat
  awardNotice : Nat
  contractDay : Nat
  determination : Nat
  reportDay : Nat
  deriving DecidableEq, Repr

@[legal_model] def timeCheck (f : TimeFacts) : Bool :=
  statuteModel.expected f.prepDays &&
    (!f.hasClarification || clarificationRule.expected f.deadline f.clarificationDay) &&
    contractRule.expected f.awardNotice f.contractDay &&
    reportRule.expected f.determination f.reportDay &&
    decide (f.determination ≤ f.awardNotice)

@[legal_model] def combinedModel : LegalModel (TimeFacts → Bool) :=
  ⟨{ source := art24p1
     supporting := [⟨art23p1, .relatedProvision, "存在澄清或修改时，通知日至截止日不得少于 15 日。"⟩,
       ⟨art45p1, .relatedProvision, "中标人确定后，招标人向中标人发出中标通知书。"⟩,
       ⟨art46p1, .relatedProvision, "中标通知书发出后 30 日内订立书面合同。"⟩,
       ⟨art47, .relatedProvision, "确定中标人后 15 日内提交书面报告。"⟩]
     methods := [.literal, .systematic]
     conclusion := "同一依法必须招标项目须同时满足准备期不少于 20 日、澄清通知提前 15 日、定标后发出中标通知书、通知书发出后 30 日内订约、定标后 15 日内报告，且各组起止日期先后不得倒置。"
     scopeNote := "五项独立累加，不因其中一项满足而免除其余义务；各期间起算点互不混用，订约与报告须分别不早于其起算日。"
     externalFacts := ["同一项目的准备期、截止日、澄清日、中标通知书发出日、合同日、定标日、报告日。"] },
   timeCheck⟩

theorem combined_iff (f : TimeFacts) :
    combinedModel.expected f = true ↔
      statuteModel.expected f.prepDays = true ∧
      (f.hasClarification = false ∨
        clarificationRule.expected f.deadline f.clarificationDay = true) ∧
      contractRule.expected f.awardNotice f.contractDay = true ∧
      reportRule.expected f.determination f.reportDay = true ∧
      f.determination ≤ f.awardNotice := by
  cases f with
  | mk prepDays deadline hasClarification clarificationDay awardNotice contractDay determination reportDay =>
    cases hasClarification <;> simp [combinedModel, timeCheck, and_assoc]

theorem combined_requires_prep (f : TimeFacts) (h : combinedModel.expected f = true) :
    statuteModel.expected f.prepDays = true :=
  ((combined_iff f).mp h).1

theorem combined_requires_contract (f : TimeFacts) (h : combinedModel.expected f = true) :
    contractRule.expected f.awardNotice f.contractDay = true :=
  ((combined_iff f).mp h).2.2.1

theorem combined_requires_report (f : TimeFacts) (h : combinedModel.expected f = true) :
    reportRule.expected f.determination f.reportDay = true :=
  ((combined_iff f).mp h).2.2.2.1

theorem combined_requires_decision_order (f : TimeFacts)
    (h : combinedModel.expected f = true) :
    f.determination ≤ f.awardNotice :=
  ((combined_iff f).mp h).2.2.2.2

theorem combined_of_parts (f : TimeFacts)
    (hp : statuteModel.expected f.prepDays = true)
    (hc : f.hasClarification = false ∨
      clarificationRule.expected f.deadline f.clarificationDay = true)
    (hk : contractRule.expected f.awardNotice f.contractDay = true)
    (hr : reportRule.expected f.determination f.reportDay = true)
    (ho : f.determination ≤ f.awardNotice) :
    combinedModel.expected f = true :=
  (combined_iff f).mpr ⟨hp, hc, hk, hr, ho⟩

/-- 一项满足其余三项不满足，整体仍不满足；不存在“任一项满足即合法”。 -/
theorem combined_counterexample :
    let f : TimeFacts := ⟨25, 40, false, 0, 50, 81, 49, 64⟩
    combinedModel.expected f = false ∧
    contractRule.expected f.awardNotice f.contractDay = false := by decide

/-- 四项期间均合规，但定标日早于通知日的要求不得倒置。 -/
theorem combined_reversed_award_counterexample :
    let f : TimeFacts := ⟨25, 40, false, 0, 50, 80, 51, 64⟩
    combinedModel.expected f = false := by decide

/-- 四项均在期限内且时序合规的一个合成见证：第 49 日定标、第 50 日通知、第 80 日订约、第 64 日报告。 -/
theorem combined_witness :
    let f : TimeFacts := ⟨25, 40, true, 25, 50, 80, 49, 64⟩
    combinedModel.expected f = true := by decide

theorem combined_strict_deadline_cycle :
    let f : TimeFacts := ⟨20, 40, true, 25, 50, 80, 49, 64⟩
    combinedModel.expected f = true ∧
    (combinedModel.expected { f with contractDay := 81 } = false) ∧
    (combinedModel.expected { f with reportDay := 65 } = false) := by decide

/-- α 就是 moduleJudgments 的类型；模型期望值直接复用该判断函数。 -/
theorem statuteModel_expected_eq : statuteModel.expected = moduleJudgments := rfl

end CnLaw.Semantics.BiddingPeriods
