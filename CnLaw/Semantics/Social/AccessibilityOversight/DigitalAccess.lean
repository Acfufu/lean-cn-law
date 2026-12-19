import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国无障碍环境建设法》数字服务、监督与限期改正
2023-06-28 通过，2023-09-01 施行。
https://gxca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_340a68cb6a8e45ae81c121630dd37346.html

第32、51条分查逐步达标与地方标准下限。第58、60、61条按机关区分监督事项。
第66条另查违法、职权及改正经过。一次只核同一事项，证据不足或冲突填未定。
否定只针对所问要件，不推出免责。
-/

namespace CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccess
open CnLaw CnLaw.Organization FactStatus CnLaw.Semantics.Constitution.LocalOrgans

@[legal_auxiliary "三值析取的确证条件"]
private theorem eitherFact (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 按对象认定，可同时符合多类。 -/
@[legal_model, legal_non_action] inductive Medium where
  | website | platform | app
  deriving DecidableEq

@[legal_model] def media : LegalModel (List Medium) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 32 "1"
        "互联网网站、服务平台、移动互联网应用程序"
     methods := [.literal]
     conclusion := "三类对象并列，任一即可满足对象要件。"
     scopeNote := "不另要求具有公共服务机构身份。" },
   [.website, .platform, .app]⟩

@[legal_model] def mediaTerms : LegalModel.EnumerationMapping media :=
  { entries := [("互联网网站", [.website]), ("服务平台", [.platform]), ("移动互联网应用程序", [.app])] }

/-- 两类标准分别审查逐步符合的情况。 -/
@[legal_model, legal_non_action] inductive Standard where
  | design | national
  deriving DecidableEq

@[legal_model] def standards : LegalModel (List Standard) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 32 "1"
        "无障碍网站设计标准和国家信息无障碍标准"
     methods := [.literal]
     conclusion := "和连接两个标准，不能任选其一。"
     scopeNote := "不指定标准编号或替代技术测试。" },
   [.design, .national]⟩

@[legal_model] def standardTerms : LegalModel.EnumerationMapping standards :=
  { entries := [("无障碍网站设计标准", [.design]), ("国家信息无障碍标准", [.national])] }

/-- 分报义务范围和范围内两方面的履行。后者只在范围确定后评价。 -/
@[legal_model] def digital :
    LegalModel (FactStatus → (Medium → FactStatus) → (Standard → FactStatus) →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 32 "1"
        "利用财政资金建立的互联网网站、服务平台、移动互联网应用程序，应当逐步符合无障碍网站设计标准和国家信息无障碍标准。"
     methods := [.literal]
     conclusion := "建立时利用财政资金且属于列名对象才落入本款。履行须分别满足两类逐步符合要求。"
     scopeNote := "不把当前尚未全面达标直接认定为违法。第二款的鼓励不能替代财政资金事实。"
     externalFacts := ["建立资金、对象类别、逐项核定的阶段履行情况。"] },
   fun funded kind progress =>
     let scope := funded.and (media.expected.foldr (fun k r => (kind k).or r) .negated)
     (scope, if scope = .established then all (standards.expected.map progress) else .undetermined)⟩

theorem fiscal_media_scope (f : FactStatus) (k : Medium → FactStatus) (p : Standard → FactStatus) :
    (digital.expected f k p).1 = .established ↔ f = .established ∧
      (k .website = .established ∨ k .platform = .established ∨ k .app = .established) := by
  simp [digital, media, and_eq_established_iff, eitherFact]

theorem progressive_dual_test (f : FactStatus) (k : Medium → FactStatus) (p : Standard → FactStatus) :
    (digital.expected f k p).2 = .established ↔
      (digital.expected f k p).1 = .established ∧
      p .design = .established ∧ p .national = .established := by
  simp [digital, standards, all, and_eq_established_iff]
  split <;> simp_all [and_eq_established_iff]

example : digital.expected .undetermined (fun _ => .established) (fun _ => .negated) =
    (.undetermined, .undetermined) := by decide

/-- 至少有一项可比较的技术要求。每项按实质保障水平判定是否不低于国家要求。 -/
@[legal_model] def localFloor : LegalModel (FactStatus → FactStatus → List FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 51 "2"
        "地方结合本地实际制定的地方标准不得低于国家标准的相关技术要求。"
     methods := [.literal]
     conclusion := "逐项核对，持平合格，某项较高不能抵销另一项较低。清单未核全时仍保留已知不合格项。"
     scopeNote := "仅限本款地方标准。无可比项时以未定占首项，不假设技术指标数值越大越好。"
     externalFacts := ["清单是否核全、首项与其余各项是否达到相应要求。"] },
   fun complete first rest =>
     (all (first :: rest)).and (if complete = .established then .established else .undetermined)⟩

theorem local_floor_complete (c a : FactStatus) (xs : List FactStatus) :
    localFloor.expected c a xs = .established ↔
      (∀ x ∈ a :: xs, x = .established) ∧ c = .established := by
  cases c <;> simp [localFloor, and_eq_established_iff, all_eq_established_iff]

theorem local_floor_no_offset (c a : FactStatus) (xs : List FactStatus) :
    localFloor.expected c a (.negated :: xs) = .negated := by
  cases a <;> rfl

example : localFloor.expected .negated .established [] = .undetermined := rfl

/-- 地方与中央分开，主管部门按所属政府的层级及本事项的职权认定。 -/
@[legal_model, legal_non_action] inductive Body where
  | localGov | centralGov | localDept | centralDept
  deriving DecidableEq

@[legal_model] def inspectors : LegalModel (List (Body × Level)) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 58 "1"
        "县级以上人民政府及其有关主管部门"
     methods := [.literal]
     conclusion := "以上包括县级，政府和有关主管部门均在列。中央按高于县级处理。"
     scopeNote := "仅列机关类型与层级，不由名称推定管辖。" },
   [(.localGov, .county), (.localGov, .aboveCounty), (.centralGov, .aboveCounty),
    (.localDept, .county), (.localDept, .aboveCounty), (.centralDept, .aboveCounty)]⟩

@[legal_model] def inspectorTerms : LegalModel.EnumerationMapping inspectors :=
  { entries := [("县级以上人民政府", [(.localGov, .county), (.localGov, .aboveCounty),
      (.centralGov, .aboveCounty)]), ("其有关主管部门", [(.localDept, .county),
      (.localDept, .aboveCounty), (.centralDept, .aboveCounty)])] }

@[legal_model, legal_organization_use] def inspectorRefs : OrganizationReferences inspectorTerms :=
  ⟨fun
    | (.localGov, _) => some (.organizationType localGovernmentType)
    | (.centralGov, _) => some (.organization OrganizationAuthority.stateCouncilOrgId)
    | _ => none⟩

example : inspectorRefs.referent (.localGov, .county) = some (.organizationType localGovernmentType) ∧
    inspectorRefs.referent (.centralGov, .aboveCounty) =
      some (.organization OrganizationAuthority.stateCouncilOrgId) := ⟨rfl, rfl⟩

/-- 输出一般监督检查和联合检查的依据。身份或层级未核、矛盾或范围外均不作个案判断。 -/
@[legal_model] def inspections :
    LegalModel (Option (Body × Level) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 58 "1"
        "县级以上人民政府及其有关主管部门依法对无障碍环境建设进行监督检查，根据工作需要开展联合监督检查。"
     methods := [.literal]
     conclusion := "工作需要限定联合检查，不限制一般检查。"
     scopeNote := "仅查无障碍环境建设，未判断个案检查是否合法。"
     externalFacts := ["核定的政府或有关主管部门及层级、联合检查的工作需要。"] },
   fun actor need =>
     if actor.any inspectors.expected.contains then (.established, need)
     else (.undetermined, .undetermined)⟩

theorem joint_access_inspection (b : Body) (l : Level) (n : FactStatus) :
    inspections.expected (some (b, l)) n = (.established, .established) ↔
      (l = .aboveCounty ∨ (l = .county ∧ (b = .localGov ∨ b = .localDept))) ∧
      n = .established := by
  cases b <;> cases l <;> cases n <;> decide

theorem county_inspection_need (n : FactStatus) :
    inspections.expected (some (.localDept, .county)) n = (.established, n) ∧
    inspections.expected (some (.localDept, .belowCounty)) n = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl⟩

/-- 同一评估周期分查定期委托第三方和该次结果公布、接受监督的完整履行。 -/
@[legal_model] def assessments :
    LegalModel (Option (Body × Level) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 60 "1"
        "县级以上地方人民政府有关主管部门定期委托第三方机构开展无障碍环境建设评估，并将评估结果向社会公布，接受社会监督。"
     methods := [.literal]
     conclusion := "仅县级及以上地方政府有关主管部门承担本条任务。定期委托不替代公布和接受监督。"
     scopeNote := "按已到核查阶段的同一评估任务判断，不推定定期等于每年。"
     externalFacts := ["机关身份和层级、定期委托第三方、向社会公布该评估结果、接受社会监督。"] },
   fun actor commissioned disclosed supervised =>
     match actor with
     | some (.localDept, .county) | some (.localDept, .aboveCounty) =>
       (commissioned, commissioned.and (disclosed.and supervised))
     | _ => (.undetermined, .undetermined)⟩

theorem assessment_public_steps (b : Body) (l : Level) (c d s : FactStatus) :
    (assessments.expected (some (b, l)) c d s).2 = .established ↔
      b = .localDept ∧ l ≠ .belowCounty ∧ c = .established ∧ d = .established ∧
      s = .established := by
  cases b <;> cases l <;> simp [assessments, and_eq_established_iff]

/-- 政府自身建立制度与定期发布建设情况的合并履行。 -/
@[legal_model] def regularReports :
    LegalModel (Option (Body × Level) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 61 "1"
        "县级以上人民政府建立无障碍环境建设信息公示制度，定期发布无障碍环境建设情况。"
     methods := [.literal]
     conclusion := "政府须兼有制度和定期发布。以上包括县级，本条未限定地方。"
     scopeNote := "只核政府履行情况，不推定公布一次评估结果即已定期发布。"
     externalFacts := ["机关身份和层级、建立公示制度、定期发布情况。"] },
   fun actor system periodic =>
     match actor with
     | some (.localGov, .county) | some (.localGov, .aboveCounty) | some (.centralGov, .aboveCounty) =>
       system.and periodic
     | _ => .undetermined⟩

theorem government_access_reports (b : Body) (l : Level) (i p : FactStatus) :
    regularReports.expected (some (b, l)) i p = .established ↔
      ((b = .localGov ∧ l ≠ .belowCounty) ∨ (b = .centralGov ∧ l = .aboveCounty)) ∧
      i = .established ∧ p = .established := by
  cases b <;> cases l <;> simp [regularReports, and_eq_established_iff]

theorem access_actor_unknown (n c d s i p : FactStatus) :
    inspections.expected none n = (.undetermined, .undetermined) ∧
    assessments.expected none c d s = (.undetermined, .undetermined) ∧
    regularReports.expected none i p = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

example : assessments.expected (some (.localDept, .county)) .established .negated .established =
    (.established, .negated) ∧
    regularReports.expected (some (.localDept, .county)) .established .established =
    .undetermined := by decide

/-- 第66条明列的主管领域。其他相关主管部门须另有职权依据。 -/
@[legal_model, legal_non_action] inductive Sector where
  | cyberspace | industryIT | telecom | broadcasting | press
  deriving DecidableEq

@[legal_model] def sectors : LegalModel (List Sector) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 66 "1"
        "网信、工业和信息化、电信、广播电视、新闻出版等相关主管部门"
     methods := [.literal]
     conclusion := "列出五个领域，等所及其他相关主管部门另核。"
     scopeNote := "领域名称不直接赋予个案职权。" },
   [.cyberspace, .industryIT, .telecom, .broadcasting, .press]⟩

@[legal_model] def sectorTerms : LegalModel.EnumerationMapping sectors :=
  { entries := [("网信", [.cyberspace]), ("工业和信息化", [.industryIT]), ("电信", [.telecom]),
                ("广播电视", [.broadcasting]), ("新闻出版", [.press])] }

/-- 同一事项的执法依据。逾期指已过该命令规定的期限，未改按该期限核定。 -/
@[legal_model] structure Record where
  duty : FactStatus
  unlawfulFailure : FactStatus
  competent : Sector → FactStatus
  otherCompetent : FactStatus
  ordered : FactStatus
  elapsed : FactStatus
  uncorrected : FactStatus

/-- 依次输出实体事由、该机关责令限期改正的依据、逾期通报批评的依据。 -/
@[legal_model] def correction : LegalModel (Record → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_029", "2023-09-01"⟩ 66 "1"
        "违反本法规定，不依法履行无障碍信息交流义务的，由网信、工业和信息化、电信、广播电视、新闻出版等相关主管部门责令限期改正；逾期未改正的，予以通报批评。"
     methods := [.literal]
     conclusion := "先核义务主体和违法不履行，再核机关职权。通报批评还须已责令且逾期未改。"
     scopeNote := "仅查本条要件，不处理电信业务经营者专门罚则或推定公示违法名单。"
     externalFacts := ["义务适用、违法不履行、候选机关在明列或其他领域对本事项的职权。",
                       "已依法责令限期改正、期限已过、到期未改。"] },
   fun r =>
     let ground := if r.duty = .established then r.unlawfulFailure else .undetermined
     let power := sectors.expected.foldr (fun k t => (r.competent k).or t) r.otherCompetent
     let basis := if power = .established then ground else .undetermined
     let late := if r.ordered = .negated ∧ r.elapsed = .established then .undetermined
                 else r.ordered.and (r.elapsed.and r.uncorrected)
     (ground, basis, if basis = .established then late else .undetermined)⟩

theorem access_order_basis (r : Record) :
    (correction.expected r).2.1 = .established ↔
      ((∃ k, r.competent k = .established) ∨ r.otherCompetent = .established) ∧
      r.duty = .established ∧ r.unlawfulFailure = .established := by
  have h : (∃ k, r.competent k = .established) ↔
      r.competent .cyberspace = .established ∨ r.competent .industryIT = .established ∨
      r.competent .telecom = .established ∨ r.competent .broadcasting = .established ∨
      r.competent .press = .established := by
    constructor
    · rintro ⟨k, hk⟩
      cases k <;> simp [hk]
    · rintro (h | h | h | h | h)
      · exact ⟨.cyberspace, h⟩
      · exact ⟨.industryIT, h⟩
      · exact ⟨.telecom, h⟩
      · exact ⟨.broadcasting, h⟩
      · exact ⟨.press, h⟩
  simp [correction, sectors, eitherFact, h, or_assoc]
  split <;> simp_all
  split <;> simp_all

theorem access_criticism_sequence (r : Record) :
    (correction.expected r).2.2 = .established ↔
      (correction.expected r).2.1 = .established ∧ r.ordered = .established ∧
      r.elapsed = .established ∧ r.uncorrected = .established := by
  change (if (correction.expected r).2.1 = .established then
    (if r.ordered = .negated ∧ r.elapsed = .established then undetermined
     else r.ordered.and (r.elapsed.and r.uncorrected)) else undetermined) = established ↔ _
  split
  · split
    · rename_i h
      simp [h.1]
    · simp_all [and_eq_established_iff]
  · simp_all

theorem access_impossible_expiry (r : Record) (h : r.ordered = .negated)
    (e : r.elapsed = .established) : (correction.expected r).2.2 = .undetermined := by
  simp [correction, h, e]

theorem access_missing_power (r : Record) (h : ∀ k, r.competent k ≠ .established)
    (o : r.otherCompetent ≠ .established) :
    (correction.expected r).2 = (.undetermined, .undetermined) := by
  simp [correction, sectors, eitherFact, h, o]

/-- 单凭对阶段履行的不利评价，不能补足建立资金证据。 -/
theorem digital_funding_unresolved (r : Record) (k : Medium → FactStatus)
    (p : Standard → FactStatus) :
    (correction.expected { r with duty := (digital.expected .undetermined k p).1 }) =
      (.undetermined, .undetermined, .undetermined) := by
  simp [correction, digital, and_eq_established_iff]

/-- 即便改正事由成立，尚未逾期也不能据此通报批评。 -/
theorem access_before_expiry (r : Record) (h : r.elapsed = .negated) :
    (correction.expected r).2.2 ≠ .established := by
  rw [Ne, access_criticism_sequence]
  simp [h]

example : correction.expected ⟨.established, .established, fun _ => .negated,
    .established, .negated, .negated, .established⟩ =
    (.established, .established, .negated) := by decide

example : correction.expected ⟨.established, .established, fun _ => .negated,
    .established, .established, .established, .established⟩ =
    (.established, .established, .established) := by decide

example : correction.expected ⟨.negated, .established, fun _ => .established,
    .negated, .established, .established, .established⟩ =
    (.undetermined, .undetermined, .undetermined) := by decide

/-- 适格机关的一般检查依据恒成立，只有联合检查随工作需要取值。 -/
theorem access_inspection_outcomes (actor : Option (Body × Level)) (need : FactStatus) :
    inspections.expected actor need =
      match actor with
      | some (_, .aboveCounty) | some (.localGov, .county) | some (.localDept, .county) =>
        (.established, need)
      | _ => (.undetermined, .undetermined) := by
  rcases actor with _ | ⟨b, l⟩
  · rfl
  · cases b <;> cases l <;> rfl

-- 若一般检查也要求联合需要，县政府此处会得到双否定。
example : inspections.expected (some (.localGov, .county)) .negated =
    (.established, .negated) := rfl

/-- 县级和县级以上更高层级的地方主管部门，委托一项只取决于定期委托事实。 -/
theorem access_assessment_commission (actor : Option (Body × Level)) (c d s : FactStatus) :
    (assessments.expected actor c d s).1 =
      match actor with
      | some (.localDept, .county) | some (.localDept, .aboveCounty) => c
      | _ => .undetermined := by
  rcases actor with _ | ⟨b, l⟩
  · rfl
  · cases b <;> cases l <;> rfl

-- 委托列若固定为肯定，会把已核实的未委托误判为已委托。
example : assessments.expected (some (.localDept, .county)) .negated .negated .negated =
    (.negated, .negated) := rfl

/-- 义务成立时照录违法不履行事实，职权与改正经过均不影响实体事由。 -/
theorem access_correction_ground (r : Record) :
    (correction.expected r).1 =
      if r.duty = .established then r.unlawfulFailure else .undetermined := by
  rfl

-- 若用责改依据替代实体事由，全部职权未核时首列会误为未定。
example : correction.expected ⟨.established, .established, fun _ => .undetermined,
    .undetermined, .undetermined, .undetermined, .undetermined⟩ =
    (.established, .undetermined, .undetermined) := rfl

-- 按原文次序锁定全部主引与辅引位置。
example :
    [media.reading, standards.reading, digital.reading, localFloor.reading,
     inspectors.reading, inspections.reading, assessments.reading, regularReports.reading,
     sectors.reading, correction.reading].map (fun r =>
       (r.source.provision.article, r.source.provision.paragraph) ::
       r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [[(32, "1")], [(32, "1")], [(32, "1")], [(51, "2")], [(58, "1")],
     [(58, "1")], [(60, "1")], [(61, "1")], [(66, "1")], [(66, "1")]] := rfl

end CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccess
