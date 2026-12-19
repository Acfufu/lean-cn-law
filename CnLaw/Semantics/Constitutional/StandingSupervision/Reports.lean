import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国各级人民代表大会常务委员会监督法》报告与移送
2024-11-08 修正施行。https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3737349.html

第14至17条核专项工作报告，第36、37条核执法检查，第43、44条核备案审查。
每次核同一事项。各规则首项为主体、对象、层级和材料一致性核验结果。
未核定或不适格均不作个案判断。各环节分别给出结果，否定只针对所问条件。
-/

namespace CnLaw.Semantics.StandingSupervision.Reports
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值输入校验通过后才返回计算结果"] private def checked
    (valid result : FactStatus) : FactStatus :=
  if valid = .established then result else .undetermined

@[legal_auxiliary "三值校验的通用成立条件"] private theorem checked_ok (v a : FactStatus) :
    checked v a = .established ↔ v = .established ∧ a = .established := by
  cases v <;> simp [checked]

@[legal_auxiliary "三值析取的通用成立条件"] private theorem either_ok (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 会前意见准备与报告中的回应。 -/
@[legal_model] def preparation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 14 "1"
        "常务委员会听取和审议专项工作报告前，常务委员会办事机构应当将各方面对该项工作的意见汇总，交由本级人民政府、监察委员会、人民法院或者人民检察院研究并在专项工作报告中作出回应。"
     methods := [.literal]
     conclusion := "常委会办事机构会前汇总并交办，承办机关研究并在报告中回应，四项合查。"
     scopeNote := "限本级报告机关，不评价回应质量。"
     externalFacts := ["适格性、会前汇总、会前交办汇总意见、研究、在专项工作报告中回应。"] },
   fun v collect send study answer => checked v (collect.and (send.and (study.and answer)))⟩

theorem oversight_preparation_iff (v c s r a : FactStatus) :
    preparation.expected v c s r a = .established ↔
      v = .established ∧ c = .established ∧ s = .established ∧
      r = .established ∧ a = .established := by
  simp only [preparation, checked_ok, FactStatus.and_eq_established_iff]

/-- 已核定的会议日减行为日，以日为单位。负值保留会后行为，缺证不填零。 -/
@[legal_auxiliary "有符号整数差与下限的三值比较"] private def lead
    (minimum : Int) : Option Int → FactStatus
  | none => .undetermined
  | some days => .ofBool (decide (minimum ≤ days))

@[legal_auxiliary "整数下限比较规格"] private theorem lead_ok (m n : Int) :
    lead m (some n) = .established ↔ m ≤ n := by
  by_cases h : m ≤ n <;> simp [lead, h, FactStatus.ofBool]

/-- 分别核征求意见和修改后送交。两次送交同日仍可有先后，顺序另取证。 -/
@[legal_model] def submissions :
    LegalModel (FactStatus → Option Int → FactStatus → Option Int → FactStatus × FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 15 "1"
        "人民政府、监察委员会、人民法院或者人民检察院应当在常务委员会举行会议的二十日前，由其办事机构将专项工作报告送交本级人民代表大会有关专门委员会或者常务委员会有关工作机构征求意见；人民政府、监察委员会、人民法院或者人民检察院对报告修改后，在常务委员会举行会议的十日前送交常务委员会。"
     methods := [.literal]
     conclusion := "分别以会议为基准，征求意见至少提前二十日，修改后送交至少提前十日。"
     assumptions := ["以倒数第指定日为最迟日，会议当日差为零。"]
     scopeNote := "只核两次送交。第二项另查征求意见后修改再送交的顺序，不从提前量推定修改。"
     externalFacts := ["同级适格机关和收件人、办事机构送交征求意见的提前日数、修改顺序、送交常委会的提前日数。"] },
   fun v first revised last =>
     (checked v (lead 20 first), checked v (revised.and (lead 10 last)))⟩

@[legal_model] def circulation : LegalModel (FactStatus → Option Int → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 15 "2"
        "常务委员会办事机构应当在常务委员会举行会议的七日前，将专项工作报告发给常务委员会组成人员。"
     methods := [.literal]
     conclusion := "常委会办事机构发给组成人员另有七日提前量。"
     assumptions := ["倒数第七日计入。"]
     scopeNote := "只核发给环节，不从送交常委会推定已分发。"
     externalFacts := ["主体与对象、发给组成人员的提前日数。"] },
   fun v days => checked v (lead 7 days)⟩

/-- 同一版报告的整段流程。先后颠倒却声称顺序正确时，单项提前量仍可计算，
合并结论保留未定。同日内的先后须另据送交记录核实。 -/
@[legal_model] def meetingSequence :
    LegalModel (FactStatus → Int → Int → Int → FactStatus → FactStatus) :=
  ⟨{ source := submissions.reading.source
     supporting := [⟨circulation.reading.source, .relatedProvision, "发给组成人员的节点。"⟩]
     methods := [.literal, .systematic]
     conclusion := "同一报送流程按征求意见、修改后送交、发给组成人员核验。提前量均合格仍须查顺序。"
     scopeNote := "限三次日期均已查明的记录，日期缺证时分别核各节点。"
     externalFacts := ["主体与材料一致、三个提前日数、含修改在内的实际顺序。"] },
   fun v a b c ordered =>
     if a < b ∨ b < c then
       checked v (if ordered = .negated then .negated else .undetermined)
     else
       let pair := submissions.expected v (some a) ordered (some b)
       pair.1.and (pair.2.and (circulation.expected v (some c)))⟩

theorem oversight_meeting_sequence (v o : FactStatus) (a b c : Int) :
    meetingSequence.expected v a b c o = .established ↔
      v = .established ∧ o = .established ∧ a ≥ b ∧ b ≥ c ∧
      a ≥ 20 ∧ b ≥ 10 ∧ c ≥ 7 := by
  simp only [meetingSequence, submissions, circulation]
  split <;> simp only [checked_ok, FactStatus.and_eq_established_iff, lead_ok] <;> grind

theorem oversight_reversed_dates (v : FactStatus) (a b c : Int) (h : a < b ∨ b < c) :
    meetingSequence.expected v a b c .established = .undetermined := by
  cases v <;> simp [meetingSequence, h, checked]

example : meetingSequence.expected .established 20 21 7 .established = .undetermined := by decide

theorem oversight_lead_times (v r : FactStatus) (a b c : Int) :
    ((submissions.expected v (some a) r (some b)).1 = .established ∧
     (submissions.expected v (some a) r (some b)).2 = .established ∧
     circulation.expected v (some c) = .established) ↔
     v = .established ∧ a ≥ 20 ∧ r = .established ∧ b ≥ 10 ∧ c ≥ 7 := by
  simp only [submissions, circulation, checked_ok, FactStatus.and_eq_established_iff, lead_ok]
  grind

theorem oversight_missing_days (v : FactStatus) (a b : Option Int) (r : FactStatus) :
    (submissions.expected v none r b).1 = .undetermined ∧
    (submissions.expected v a .established none).2 = .undetermined ∧
    circulation.expected v none = .undetermined := by
  cases v <;> exact ⟨rfl, rfl, rfl⟩

theorem oversight_lead_edges (n : Int) (h : -1 ≤ n ∧ n ≤ 1) :
    let result := FactStatus.ofBool (decide (0 ≤ n))
    submissions.expected .established (some (20+n)) .established (some (10+n)) =
      (result, result) ∧ circulation.expected .established (some (7+n)) = result := by
  have : n = -1 ∨ n = 0 ∨ n = 1 := by omega
  rcases this with h' | h' | h' <;> subst n <;> decide

/-- 只问本款明示的报告人路径是否具备。 -/
@[legal_model] def presenter :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 16 "1"
        "专项工作报告由人民政府、监察委员会、人民法院或者人民检察院的负责人向本级人民代表大会常务委员会报告，人民政府也可以委托有关部门负责人向本级人民代表大会常务委员会报告。"
     methods := [.literal]
     conclusion := "负责人直接报告为共同路径，委托有关部门负责人一途只明授人民政府。"
     scopeNote := "仅核本款明示依据，不排除其他法源。"
     externalFacts := ["报告机关适格、机关负责人直接报告、报告机关为人民政府、已委托有关部门负责人报告。"] },
   fun v direct govt delegate => checked v (direct.or (govt.and delegate))⟩

theorem oversight_presenter_paths (v d g t : FactStatus) :
    presenter.expected v d g t = .established ↔
    v = .established ∧ (d = .established ∨ g = .established ∧ t = .established) := by
  simp only [presenter, checked_ok, either_ok, FactStatus.and_eq_established_iff]

example : presenter.expected .established .negated .negated .established = .negated := by decide

/-- 同一承办机关的交办及报告记录。交办材料是否齐备由各条分别确定。 -/
@[legal_model] structure Handling where
  valid : FactStatus
  opinions : FactStatus
  studied : FactStatus
  consulted : FactStatus
  written : FactStatus
  resolution : FactStatus
  executionInTime : FactStatus

/-- 第一项核交办至书面报告的顺序，第二项核已作决议且按期报告执行情况。 -/
@[legal_model] def followUp (x : Handling) (materials : FactStatus) : FactStatus × FactStatus :=
  (checked x.valid (materials.and (x.studied.and (x.consulted.and x.written))),
   if x.resolution = .negated ∧ x.executionInTime = .established then .undetermined
   else checked x.valid (x.resolution.and x.executionInTime))

@[legal_model] def specialReply : LegalModel (Handling → FactStatus × FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 17 "1"
        "常务委员会组成人员对专项工作报告的审议意见交由本级人民政府、监察委员会、人民法院或者人民检察院研究处理。人民政府、监察委员会、人民法院或者人民检察院应当将研究处理情况由其办事机构送交本级人民代表大会有关专门委员会或者常务委员会有关工作机构征求意见后，向常务委员会提出书面报告。常务委员会认为必要时，可以对专项工作报告作出决议；本级人民政府、监察委员会、人民法院或者人民检察院应当在决议规定的期限内，将执行决议的情况向常务委员会报告。"
     methods := [.literal]
     conclusion := "交办审议意见，研究处理后由办事机构征求意见，再向常委会书面报告。决议期限只约束执行情况报告。"
     scopeNote := "第二项否定不等于逾期，可能根本没有决议。不核作出决议的必要性。"
     externalFacts := ["本级承办机关与材料一致性、审议意见交办、研究处理、办事机构送有关专门委员会或工作机构征求意见、其后向常委会书面报告、是否作出决议及是否按决议期限报告执行情况。"] },
   fun x => followUp x x.opinions⟩

theorem oversight_special_reply (x : Handling) :
    (specialReply.expected x).1 = .established ↔
    x.valid = .established ∧ x.opinions = .established ∧ x.studied = .established ∧
    x.consulted = .established ∧ x.written = .established := by
  simp only [specialReply, followUp, checked_ok, FactStatus.and_eq_established_iff]

/-- 检查结束后提出与提请审议分别取证。 -/
@[legal_model] def inspectionReferral :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 36 "1"
        "执法检查结束后，执法检查组应当及时提出执法检查报告，由委员长会议或者主任会议决定提请常务委员会审议。"
     methods := [.literal]
     conclusion := "检查结束、检查组及时提出报告、相应会议决定提请审议依次核验。"
     scopeNote := "不为及时设定日数，不由提请推定已经审议。"
     externalFacts := ["主体适格、检查结束、其后检查组及时提出、委员长会议或主任会议随后决定提请。"] },
   fun v ended prompt referred => checked v (ended.and (prompt.and referred))⟩

theorem oversight_inspection_referral (v e p r : FactStatus) :
    inspectionReferral.expected v e p r = .established ↔
      v = .established ∧ e = .established ∧ p = .established ∧ r = .established := by
  simp only [inspectionReferral, checked_ok, FactStatus.and_eq_established_iff]

@[legal_model] def inspectionContent :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 36 "2.1"
        "（一）对所检查的法律、法规或者相关法律制度实施情况进行评价，提出执法中存在的问题和改进执法工作的建议；"
     supporting := [⟨LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 36 "2.2"
        "（二）对有关法律、法规提出修改完善的建议。", .relatedProvision,
        "第二项在执法改进建议之外另要求修改完善法律、法规的建议。"⟩]
     methods := [.literal]
     conclusion := "两项并列，评价、问题、改进执法建议和修改完善规范建议均须核实。"
     scopeNote := "核内容是否列入，不评价建议是否应采纳。"
     externalFacts := ["检查组报告适格、实施评价、执法问题、改进执法建议、修改完善有关法律法规建议。"] },
   fun v assessment issues practice law =>
     checked v (assessment.and (issues.and (practice.and law)))⟩

theorem oversight_inspection_contents (v a i p l : FactStatus) :
    inspectionContent.expected v a i p l = .established ↔
      v = .established ∧ a = .established ∧ i = .established ∧
      p = .established ∧ l = .established := by
  simp only [inspectionContent, checked_ok, FactStatus.and_eq_established_iff]

@[legal_model] def inspectionReply : LegalModel (Handling → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 37 "1"
        "常务委员会组成人员对执法检查报告的审议意见及执法检查报告交由本级人民政府、监察委员会、人民法院或者人民检察院研究处理。人民政府、监察委员会、人民法院或者人民检察院应当将研究处理情况由其办事机构送交本级人民代表大会有关专门委员会或者常务委员会有关工作机构征求意见后，向常务委员会提出书面报告。常务委员会认为必要时，可以对执法检查报告作出决议；本级人民政府、监察委员会、人民法院或者人民检察院应当在决议规定的期限内，将执行决议的情况向常务委员会报告。"
     methods := [.literal]
     conclusion := "交办材料须兼有审议意见和检查报告。研究处理后先征求意见再书面报告，另核决议执行报告。"
     scopeNote := "只查第一款，不从材料齐全推定已经跟踪检查。"
     externalFacts := ["本级承办机关与材料一致性、审议意见及检查报告各自交办、研究处理、办事机构送法定机构征求意见、其后向常委会书面报告、决议及按期报告执行情况。"] },
   fun x report => followUp x (x.opinions.and report)⟩

theorem oversight_inspection_reply (x : Handling) (report : FactStatus) :
    (inspectionReply.expected x report).1 = .established ↔
      (specialReply.expected x).1 = .established ∧ report = .established := by
  simp only [inspectionReply, followUp, checked_ok, FactStatus.and_eq_established_iff,
    oversight_special_reply]
  grind

/-- 即使执行情况按期报告，也不能补足未交办的检查报告。 -/
theorem oversight_missing_inspection (x : Handling) (h : x.valid = .established) :
    (inspectionReply.expected x .negated).1 = .negated ∧
    (inspectionReply.expected x .undetermined).1 ≠ .established := by
  constructor
  · simp only [inspectionReply, followUp, checked, h, ite_true]
    cases x.opinions <;> rfl
  · simp [oversight_inspection_reply]

theorem oversight_resolution_period (x : Handling) (report : FactStatus) :
    (specialReply.expected x).2 = (inspectionReply.expected x report).2 ∧
    ((inspectionReply.expected x report).2 = .established ↔
      x.valid = .established ∧ x.resolution = .established ∧ x.executionInTime = .established) := by
  simp only [specialReply, inspectionReply, followUp, true_and]
  split <;> simp [checked_ok, FactStatus.and_eq_established_iff] <;> grind

example (x : Handling) :
    (specialReply.expected { x with resolution := .negated, executionInTime := .established }).2 =
      .undetermined := rfl

example : specialReply.expected ⟨.established, .established, .established, .established,
    .established, .negated, .undetermined⟩ = (.established, .negated) := by decide

/-- 第43条的两种句法范围。第一项仅对后一分支要求修改或废止的必要性，
第二项对两个分支均要求该判断。两项都要求制定机关不予修改或者废止。 -/
@[legal_model] def judicialReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 43 "1"
        "全国人民代表大会宪法和法律委员会、有关专门委员会、常务委员会工作机构经审查认为最高人民法院或者最高人民检察院作出的具体应用法律的解释同宪法或者法律相抵触，或者存在合宪性、合法性问题需要修改或者废止，而最高人民法院或者最高人民检察院不予修改或者废止的，应当提出撤销或者要求最高人民法院或者最高人民检察院予以修改、废止的议案、建议，或者提出由全国人民代表大会常务委员会作出法律解释的议案、建议，由委员长会议决定提请常务委员会审议。"
     methods := [.literal]
     conclusion := "逗号分支可支持就近修饰，两个审查结论也可能共享末尾的必要性限定。并列计算提出议案、建议的义务。"
     scopeNote := "限法定审查主体审查两高具体应用法律的解释。输出只问提出义务，不判撤销生效。"
     externalFacts := ["审查主体及对象适格、审查认为抵触、认为存在合宪性或合法性问题、认为需要修改或废止、制定机关不予修改或废止。"] },
   fun v conflict issue need refused =>
     (checked v ((conflict.or (issue.and need)).and refused),
      checked v (((conflict.or issue).and need).and refused))⟩

theorem oversight_review_triggers (v c i n r : FactStatus) :
    ((judicialReview.expected v c i n r).1 = .established ↔
      v = .established ∧ (c = .established ∨ i = .established ∧ n = .established) ∧
      r = .established) ∧
    ((judicialReview.expected v c i n r).2 = .established ↔
      v = .established ∧ ((c = .established ∨ i = .established) ∧ n = .established) ∧
      r = .established) := by
  simp [judicialReview, checked_ok, FactStatus.and_eq_established_iff, either_ok]

/-- 抵触与不予改废均已确认，必要性尚无单独结论时，两种读法得出不同证据状态。 -/
theorem oversight_review_scope (i : FactStatus) :
    judicialReview.expected .established .established i .undetermined .established =
      (.established, .undetermined) ∧
    judicialReview.expected .established .established i .established .established =
      (.established, .established) := by
  cases i <;> decide

theorem oversight_no_refusal (c i n : FactStatus) :
    judicialReview.expected .established c i n .negated = (.negated, .negated) := by
  cases c <;> cases i <;> cases n <;> decide

@[legal_model] def reviewReferral :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := judicialReview.reading.source
     methods := [.literal]
     conclusion := "撤销、要求制定机关改废、由全国人大常委会作法律解释三种议案或建议至少有一，再由委员长会议决定提请。"
     scopeNote := "只查提出及决定提请两环节，另查提出义务是否触发。"
     externalFacts := ["主体与对象、三类议案或建议分别是否提出、委员长会议随后决定提请常委会审议。"] },
   fun v revoke amend interpret refer => checked v ((revoke.or (amend.or interpret)).and refer)⟩

theorem oversight_review_referral (v a b c d : FactStatus) :
    reviewReferral.expected v a b c d = .established ↔
      v = .established ∧ (a = .established ∨ b = .established ∨ c = .established) ∧
      d = .established := by
  simp only [reviewReferral, checked_ok, FactStatus.and_eq_established_iff, either_ok]

@[legal_model] def transfer :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := LawSource.SourceText.inEdition ⟨"cn_02_039", "2024-11-08"⟩ 44 "1"
        "备案审查机关应当建立健全备案审查衔接联动机制，对应当由其他机关处理的审查要求或者审查建议，及时移送有关机关处理。"
     methods := [.literal]
     conclusion := "审查要求或建议应由其他机关处理触发移送，再核是否及时移送有关机关。"
     scopeNote := "只核个案移送，不评价机制建设，不自定及时的日数。"
     externalFacts := ["备案审查机关及要求或建议适格、应由其他机关处理、移送有关机关、及时性。"] },
   fun v other sent prompt => (checked v other, checked v (other.and (sent.and prompt)))⟩

theorem oversight_transfer_steps (v o s p : FactStatus) :
    (transfer.expected v o s p).2 = .established ↔
      (transfer.expected v o s p).1 = .established ∧ s = .established ∧ p = .established := by
  simp only [transfer, checked_ok, FactStatus.and_eq_established_iff, and_assoc]

theorem oversight_invalid_record (x : Handling) (h : x.valid ≠ .established)
    (a b c d : FactStatus) :
    specialReply.expected x = (.undetermined, .undetermined) ∧
    inspectionReply.expected x a = (.undetermined, .undetermined) ∧
    judicialReview.expected x.valid a b c d = (.undetermined, .undetermined) ∧
    transfer.expected x.valid a b c = (.undetermined, .undetermined) := by
  simp [specialReply, inspectionReply, followUp, judicialReview, transfer, checked, h]

/-- 核验通过后，义务状态只取决于是否应由其他机关处理，未送或迟送均不改变它。 -/
theorem oversight_transfer_duty_status (v o s p : FactStatus) :
    (transfer.expected v o s p).1 = if v = .established then o else .undetermined := by
  rfl

theorem oversight_transfer_duty_iff (v o s p : FactStatus) :
    (transfer.expected v o s p).1 = .established ↔ v = .established ∧ o = .established := by
  exact checked_ok v o

theorem oversight_transfer_timely_iff (v o s p : FactStatus) :
    (transfer.expected v o s p).2 = .established ↔
      v = .established ∧ o = .established ∧ s = .established ∧ p = .established := by
  simp only [transfer, checked_ok, FactStatus.and_eq_established_iff]

theorem oversight_transfer_timely_negated_iff (v o s p : FactStatus) :
    (transfer.expected v o s p).2 = .negated ↔
      v = .established ∧ (o = .negated ∨ s = .negated ∨ p = .negated) := by
  cases v <;> cases o <;> cases s <;> cases p <;> decide

/-- 已确认应移送时，履行事实没有否定证据但至少一项待核，履行结论也待核。 -/
theorem oversight_transfer_pending (s p : FactStatus)
    (hs : s ≠ .negated) (hp : p ≠ .negated) (h : s = .undetermined ∨ p = .undetermined) :
    transfer.expected .established .established s p = (.established, .undetermined) := by
  cases s <;> cases p <;> simp_all <;> rfl

-- 若把义务改为 checked v (other.and sent)，此例首项会变成否定，违反义务充要条件。
example :
    transfer.expected .established .established .negated .negated = (.established, .negated) ∧
    checked .established (FactStatus.established.and .negated) = .negated :=
  ⟨rfl, rfl⟩

-- 修改前后的条序不同，校验本版各节点及检查报告两项的定位。
example :
    [preparation.reading.source, submissions.reading.source, circulation.reading.source,
     presenter.reading.source, specialReply.reading.source, inspectionReferral.reading.source,
     inspectionContent.reading.source, inspectionReply.reading.source, judicialReview.reading.source,
     transfer.reading.source].map (fun s => (s.provision.article, s.provision.paragraph)) =
    [(14,"1"), (15,"1"), (15,"2"), (16,"1"), (17,"1"), (36,"1"), (36,"2.1"),
     (37,"1"), (43,"1"), (44,"1")] ∧
    inspectionContent.reading.supporting.map
      (fun s => (s.source.provision.article, s.source.provision.paragraph)) = [(36,"2.2")] :=
  ⟨rfl, rfl⟩

end CnLaw.Semantics.StandingSupervision.Reports
