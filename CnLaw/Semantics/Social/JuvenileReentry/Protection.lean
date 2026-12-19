import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国预防未成年人犯罪法》办案、分别执行与安置帮教
2020-12-26 修订，2021-06-01 施行。第51、53、55至58、63条选段。
https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2021/art_9e4015c0908a45d1ae98d0bc6bc95899.html

每次核对同一未成年人在所问环节的事实。先查办案权限和分别执行，
再查帮教与平等待遇。否定仅指所问条件不满足，不能推导其他依据下免责。
主体资格和证据一致性由外部核实，未确认的主体不作个案归责。
-/

namespace CnLaw.Semantics.Social.JuvenileReentry.Protection
open CnLaw CnLaw.Organization

@[legal_auxiliary "仅刻画三值析取的真值表"]
private theorem eitherEstablished (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 同一办案机关自行社会调查与心理测评的许可。 -/
@[legal_model] def assessment :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 51 "1"
        "公安机关、人民检察院、人民法院办理未成年人刑事案件，可以自行或者委托有关社会组织、机构对未成年犯罪嫌疑人或者被告人的成长经历、犯罪原因、监护、教育等情况进行社会调查；根据实际需要并经未成年犯罪嫌疑人、被告人及其法定代理人同意，可以对未成年犯罪嫌疑人、被告人进行心理测评。"
     methods := [.literal]
     conclusion := "自行社会调查与心理测评分列。实际需要和本人及法定代理人同意只限制后者。"
     scopeNote := "限公安机关、人民检察院、人民法院办理该未成年犯罪嫌疑人或被告人案件。不核委托与报告用途。"
     externalFacts := ["办案身份及案件范围、实际需要、本人同意、法定代理人同意。"] },
   fun competent need personal representative =>
     if competent = .established then (.established, need.and (personal.and representative))
     else (.undetermined, .undetermined)⟩

theorem juvenile_testing_consent (a n p r : FactStatus) :
    (assessment.expected a n p r).2 = .established ↔
      a = .established ∧ n = .established ∧ p = .established ∧ r = .established := by
  cases a <;> simp [assessment, FactStatus.and_eq_established_iff]

theorem juvenile_survey_independent (r : FactStatus) :
    assessment.expected .established .established .established r = (.established, r) ∧
    assessment.expected .established .negated .established r = (.established, .negated) := by
  cases r <;> decide

/-- 办案资格已确认时，测评需要和双方同意均不影响自行社会调查许可。 -/
theorem juvenile_survey_permitted (need personal representative : FactStatus) :
    (assessment.expected .established need personal representative).1 = .established := by
  rfl

-- 若调查许可随本人同意变化，本人拒绝测评时调查许可会被误判为否定。
example : assessment.expected .established .established .negated .established =
    (.established, .negated) := by rfl

theorem juvenile_case_authority (a n p r : FactStatus) (h : a ≠ .established) :
    assessment.expected a n p r = (.undetermined, .undetermined) := by
  simp [assessment, h]

/-- 三项羁押或执行事实分别取证，社区矫正另列。 -/
@[legal_model] structure Execution where
  detained : FactStatus
  arrested : FactStatus
  servingInJuvenileFacility : FactStatus
  community : FactStatus

/-- 分别关押、管理和教育的共同触发条件，以及社区矫正分别进行的条件。 -/
@[legal_model] def separation : LegalModel (Execution → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 53 "1"
        "对被拘留、逮捕以及在未成年犯管教所执行刑罚的未成年人，应当与成年人分别关押、管理和教育。对未成年人的社区矫正，应当与成年人分别进行。"
     methods := [.literal]
     conclusion := "拘留、逮捕、在未成年犯管教所服刑任一项触发前三项要求。社区矫正独立判断。"
     scopeNote := "核对各环节是否有义务，不从社区矫正推定羁押，也不判措施能否同时执行。"
     externalFacts := ["同一未成年人各环节的处遇事实。"] },
   fun e => (e.detained.or (e.arrested.or e.servingInJuvenileFacility), e.community)⟩

/-- 分别关押、分别管理、分别教育须逐项落实。 -/
@[legal_model] def custodyGap :
    LegalModel (Execution → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := separation.reading.source
     methods := [.literal]
     conclusion := "分别关押不能替代分别管理和教育。三者任一确认缺失即有缺项。"
     scopeNote := "逐次核对所查羁押或服刑环节，不把三项要求套用于社区矫正。"
     externalFacts := ["所处环节、是否与成年人分别关押、分别管理、分别教育。"] },
   fun e housing management teaching =>
     (separation.expected e).1.and (housing.and (management.and teaching)).not⟩

theorem juvenile_separation_failure (e : Execution) (h m t : FactStatus) :
    custodyGap.expected e h m t = .established ↔
      (separation.expected e).1 = .established ∧
      (h = .negated ∨ m = .negated ∨ t = .negated) := by
  have missing : (h.and (m.and t)).not = .established ↔
      h = .negated ∨ m = .negated ∨ t = .negated := by
    cases h <;> cases m <;> cases t <;> decide
  simp only [custodyGap, FactStatus.and_eq_established_iff, missing]

@[legal_model] def continuedSchooling : LegalModel (Execution → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 53 "2"
        "对有上述情形且没有完成义务教育的未成年人，公安机关、人民检察院、人民法院、司法行政部门应当与教育行政部门相互配合，保证其继续接受义务教育。"
     methods := [.literal, .systematic]
     supporting := [⟨separation.reading.source, .relatedProvision, "上述情形含前款两句。"⟩]
     conclusion := "任一前款情形且未完成义务教育，触发有关机关与教育行政部门配合保障继续受教育的义务。"
     scopeNote := "仅核共同触发条件，不分配个案中各机关具体任务。"
     externalFacts := ["前款各情形、是否已完成义务教育。"] },
   fun e completed =>
     let pair := separation.expected e
     (pair.1.or pair.2).and completed.not⟩

theorem juvenile_custody_scope (e : Execution) :
    (separation.expected e).1 = .established ↔
      e.detained = .established ∨ e.arrested = .established ∨
      e.servingInJuvenileFacility = .established := by
  simp only [separation, eitherEstablished]

theorem juvenile_schooling_scope (e : Execution) (c : FactStatus) :
    continuedSchooling.expected e c = .established ↔
      (e.detained = .established ∨ e.arrested = .established ∨
       e.servingInJuvenileFacility = .established ∨ e.community = .established) ∧
      c = .negated := by
  cases c <;> simp [continuedSchooling, separation, FactStatus.and_eq_established_iff,
    eitherEstablished, or_assoc, FactStatus.not]

theorem juvenile_community_only (c : FactStatus) :
    let e : Execution := ⟨.negated, .negated, .negated, .established⟩
    separation.expected e = (.negated, .established) ∧
    continuedSchooling.expected e c = c.not := by
  cases c <;> decide

/-- 对已核实的社区矫正机构与未成年对象，分别查告知与就具体事项配合的缺项。 -/
@[legal_model] def communitySupport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 55 "1"
        "社区矫正机构应当告知未成年社区矫正对象安置帮教的有关规定，并配合安置帮教工作部门落实或者解决未成年社区矫正对象的就学、就业等问题。"
     methods := [.literal]
     conclusion := "告知规定独立于具体困难。对就学、就业等问题另核是否配合安置帮教工作部门落实或解决。"
     scopeNote := "逐个问题核对。未解决不当然等于未配合。"
     externalFacts := ["机构与对象关系、已告知、有本条所指问题、已就该问题配合。"] },
   fun relation notified issue assisted =>
     if relation = .established then (notified.not, issue.and assisted.not)
     else (.undetermined, .undetermined)⟩

/-- 矫正关系已确认时，告知缺口只取告知状态的三值否定。 -/
theorem juvenile_notice_gap_eq_not (notified issue assisted : FactStatus) :
    (communitySupport.expected .established notified issue assisted).1 = notified.not := by
  rfl

-- 若一有就学问题便排除告知缺口，就会漏掉已配合却未告知的情形。
example : communitySupport.expected .established .negated .established .established =
    (.established, .negated) := by rfl

theorem juvenile_support_unconfirmed_relation (relation notified issue assisted : FactStatus)
    (h : relation ≠ .established) :
    communitySupport.expected relation notified issue assisted = (.undetermined, .undetermined) := by
  simp [communitySupport, h]

theorem juvenile_support_missing (n i a : FactStatus) :
    (communitySupport.expected .established n i a).2 = .established ↔
      i = .established ∧ a = .negated := by
  cases a <;> simp [communitySupport, FactStatus.and_eq_established_iff, FactStatus.not]

theorem juvenile_notice_independent (a : FactStatus) :
    communitySupport.expected .established .negated .negated a = (.established, .negated) ∧
    communitySupport.expected .established .established .established a =
      (.negated, a.not) := by
  cases a <;> decide

/-- 依次为提前通知家庭、提前通知司法行政部门、协助落实安置帮教的义务。 -/
@[legal_model] def releaseNotice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 56 "1"
        "对刑满释放的未成年人，未成年犯管教所应当提前通知其父母或者其他监护人按时接回，并协助落实安置帮教措施。没有父母或者其他监护人、无法查明其父母或者其他监护人的，未成年犯管教所应当提前通知未成年人原户籍所在地或者居住地的司法行政部门安排人员按时接回，由民政部门或者居民委员会、村民委员会依法对其进行监护。"
     methods := [.literal, .systematic]
     conclusion := "无监护人或无法查明时改变接回通知对象。协助落实措施不以家庭接回为条件。"
     scopeNote := "限未成年犯管教所对刑满释放未成年人的职责。不判断后续监护归属。"
     externalFacts := ["管教所与释放对象关系、没有父母或其他监护人、无法查明父母或其他监护人。"] },
   fun release absent untraceable =>
     let substitute := absent.or untraceable
     if release = .established then (substitute.not, substitute, .established)
     else (.undetermined, .undetermined, .undetermined)⟩

/-- 核对替代路径中是否已提前通知法定地点之一的司法行政部门安排按时接回。 -/
@[legal_model] def pickupNotice :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := releaseNotice.reading.source
     methods := [.literal]
     conclusion := "替代路径触发且原户籍所在地、居住地两处均未按要求通知，才确认该通知缺项。"
     scopeNote := "只核管教所通知，不以实际接回代替。"
     externalFacts := ["释放与监护事实、两地司法行政部门是否获提前通知安排按时接回。"] },
   fun release absent untraceable registered residence =>
     if release = .established then
       (releaseNotice.expected release absent untraceable).2.1.and (registered.or residence).not
     else .undetermined⟩

theorem juvenile_pickup_switch (a u : FactStatus) :
    releaseNotice.expected .established a u = (.negated, .established, .established) ↔
      a = .established ∨ u = .established := by
  cases a <;> cases u <;> decide

theorem juvenile_pickup_uncertain (a u : FactStatus) (h : a.or u = .undetermined) :
    releaseNotice.expected .established a u = (.undetermined, .undetermined, .established) := by
  simp [releaseNotice, h, FactStatus.not]

theorem juvenile_pickup_omission (a u h r : FactStatus) :
    pickupNotice.expected .established a u h r = .established ↔
      (a = .established ∨ u = .established) ∧ h = .negated ∧ r = .negated := by
  have neg (s : FactStatus) : s.not = .established ↔ s = .negated := by cases s <;> decide
  simp [pickupNotice, releaseNotice, FactStatus.and_eq_established_iff, neg,
    eitherEstablished, FactStatus.or_eq_negated_iff]

/-- 对每一名法定帮教主体，核对有效措施和协助工作两项是否均已落实。 -/
@[legal_model] def localSupport :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 57 "1"
        "未成年人的父母或者其他监护人和学校、居民委员会、村民委员会对接受社区矫正、刑满释放的未成年人，应当采取有效的帮教措施，协助司法机关以及有关部门做好安置帮教工作。"
     methods := [.literal]
     conclusion := "社区矫正或刑满释放任一情形触发帮教，采取有效措施与协助工作均须落实。"
     scopeNote := "逐一核对父母或其他监护人、学校、居民委员会、村民委员会，不核第二款聘请权限。"
     externalFacts := ["主体与未成年人关系、社区矫正、刑满释放、有效措施、协助司法机关及有关部门。"] },
   fun actor community released effective assistance =>
     if actor = .established then
       (community.or released).and (effective.and assistance).not
     else .undetermined⟩

theorem juvenile_local_support_gap (c r e a : FactStatus) :
    localSupport.expected .established c r e a = .established ↔
      (c = .established ∨ r = .established) ∧ (e = .negated ∨ a = .negated) := by
  have gap : (e.and a).not = .established ↔ e = .negated ∨ a = .negated := by
    cases e <;> cases a <;> decide
  simp [localSupport, FactStatus.and_eq_established_iff, eitherEstablished, gap]

/-- 同等权利的明列领域。 -/
@[legal_model, legal_non_action] inductive Field where
  | resumption | advancement | employment
  deriving DecidableEq

@[legal_model] def namedFields : LegalModel (List Field) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 58 "1"
        "在复学、升学、就业等方面"
     methods := [.literal]
     conclusion := "提取明列的三个领域，等字所及其他领域另核。"
     scopeNote := "不限定同等权利仅及于明列领域。" },
   [.resumption, .advancement, .employment]⟩

@[legal_model] def fieldTerms : LegalModel.EnumerationMapping namedFields where
  entries := [("复学", [.resumption]), ("升学", [.advancement]), ("就业", [.employment])]

/-- 同一待遇事项。明列领域按项核对，其他事项是否属于等字范围另行取证。 -/
@[legal_model] structure Treatment where
  released : FactStatus
  community : FactStatus
  inField : Field → FactStatus
  coveredElsewhere : FactStatus
  discrimination : FactStatus

/-- 同等权利适用与歧视禁止违反分列。 -/
@[legal_model] def equality : LegalModel (Treatment → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 58 "1"
        "刑满释放和接受社区矫正的未成年人，在复学、升学、就业等方面依法享有与其他未成年人同等的权利，任何单位和个人不得歧视。"
     methods := [.literal]
     conclusion := "两类未成年人各自享有同等权利。任何单位或个人有歧视行为才确认违反禁止。"
     scopeNote := "就同一事项核对，不推定必然录取或录用。"
     externalFacts := ["对象身份、具体领域、其他领域是否依法涵盖、歧视事实。"] },
   fun t =>
     let field := namedFields.expected.foldr (fun f acc => (t.inField f).or acc) t.coveredElsewhere
     let right := (t.released.or t.community).and field
     (right, right.and t.discrimination)⟩

theorem juvenile_equal_scope (t : Treatment) :
    (equality.expected t).1 = .established ↔
      (t.released = .established ∨ t.community = .established) ∧
      (t.inField .resumption = .established ∨ t.inField .advancement = .established ∨
       t.inField .employment = .established ∨ t.coveredElsewhere = .established) := by
  simp [equality, namedFields, FactStatus.and_eq_established_iff, eitherEstablished]

theorem juvenile_open_field (d : FactStatus) :
    equality.expected ⟨.established, .negated, fun _ => .negated, .undetermined, d⟩ =
      (.undetermined, FactStatus.undetermined.and d) := by rfl

/-- 第58条路径的责令改正事由与特定人员处分条件。 -/
@[legal_model] def redress :
    LegalModel (Treatment → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_013", "2021-06-01"⟩ 63 "1"
        "违反本法规定，在复学、升学、就业等方面歧视相关未成年人的，由所在单位或者教育、人力资源社会保障等部门责令改正；拒不改正的，对直接负责的主管人员或者其他直接责任人员依法给予处分。"
     methods := [.literal, .systematic]
     supporting := [⟨equality.reading.source, .relatedProvision, "本模型仅接续第58条歧视禁止。"⟩]
     conclusion := "歧视触发责令改正。对直接负责的主管人员或其他直接责任人员另查责令后拒不改正。"
     scopeNote := "首项只查责令事由，不判具体机关管辖。责令未核实或责任身份不明、不符时不判个人处分。"
     assumptions := ["拒不改正按对本次责令的后续反应核实。"]
     externalFacts := ["同一待遇事实、所在单位或有权部门已责令、其后拒不改正、所查人员直接责任身份。"] },
   fun t ordered refused responsible =>
     let breach := (equality.expected t).2
     (breach, if ordered = .established ∧ responsible = .established then
        breach.and refused else .undetermined)⟩

theorem juvenile_correction_ground (t : Treatment) (o f p : FactStatus) :
    (redress.expected t o f p).1 = .established ↔
      (equality.expected t).1 = .established ∧ t.discrimination = .established := by
  simp only [redress, equality, FactStatus.and_eq_established_iff]

theorem juvenile_discipline_conditions (t : Treatment) (o f p : FactStatus) :
    (redress.expected t o f p).2 = .established ↔
      o = .established ∧ p = .established ∧
      (equality.expected t).2 = .established ∧ f = .established := by
  cases o <;> cases p <;> simp [redress, FactStatus.and_eq_established_iff]

theorem juvenile_refusal_without_order (t : Treatment) (p : FactStatus) :
    redress.expected t .negated .established p = ((equality.expected t).2, .undetermined) := by
  simp [redress]

example : redress.expected
    ⟨.negated, .established, fun f => if f = .employment then .established else .negated,
      .undetermined, .established⟩ .established .negated .established =
    (.established, .negated) := by decide

example : releaseNotice.expected .established .negated .negated =
    (.established, .negated, .established) := by rfl

-- 按原文次序锁定主引和各模型的辅引位置。
example :
    [assessment.reading, separation.reading, custodyGap.reading, continuedSchooling.reading,
     communitySupport.reading, releaseNotice.reading, pickupNotice.reading,
     localSupport.reading, namedFields.reading, equality.reading, redress.reading].map
      (fun r =>
        let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
        (pos r.source, r.supporting.map fun x => pos x.source)) =
    [((51, "1"), []), ((53, "1"), []), ((53, "1"), []), ((53, "2"), [(53, "1")]),
     ((55, "1"), []), ((56, "1"), []), ((56, "1"), []), ((57, "1"), []),
     ((58, "1"), []), ((58, "1"), []), ((63, "1"), [(58, "1")])] := by rfl

end CnLaw.Semantics.Social.JuvenileReentry.Protection
