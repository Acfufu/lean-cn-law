import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国特种设备安全法》单位履责、人员上岗与举报处理
2013-06-29 通过，2014-01-01 施行。第7条、第8条第1款、第12条、
第13条第2款、第14、15条。每次核同一业务环节、岗位或设备，允许兼具多种身份。
https://www.samr.gov.cn/tzsbj/zcfg/flfg/art/2019/art_39715c5a62f64e32aa522fcc2afd6298.html

先分辨单位制度与技术要求，再核举报、人员与设备。单项不满足不推出责任或处罚。
-/

namespace CnLaw.Semantics.SpecialEquipment.SafetyDuties
open CnLaw CnLaw.Organization

/-- 输入已核实的业务环节。检验和检测分别保留，不能仅据该身份认定是使用单位。 -/
@[legal_model, legal_non_action] inductive Sector where
  | production | business | use | inspection | testing
  deriving DecidableEq

@[legal_model] def systemUnits : LegalModel (List Sector) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 7 "1"
        "特种设备生产、经营、使用单位"
     methods := [.literal]
     conclusion := "按原文分别识别业务环节，兼营逐项核验。"
     scopeNote := "只列本处明示范围，实际身份另核。" },
   [.production, .business, .use]⟩

@[legal_model] def systemUnitsTerms : LegalModel.EnumerationMapping systemUnits :=
  { entries := [("生产", [.production]),
                ("经营", [.business]),
                ("使用单位", [.use])] }

@[legal_model] def systems : LegalModel (Sector → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 7 "1"
        "特种设备生产、经营、使用单位应当遵守本法和其他有关法律、法规，建立、健全特种设备安全和节能责任制度，加强特种设备安全和节能管理，确保特种设备生产、经营、使用安全，符合节能要求。"
     methods := [.literal]
     conclusion := "建立、健全责任制度同时涉及安全和节能，任一明确欠缺即未同时满足。"
     scopeNote := "仅核单位责任制度。主体未核实或环节不属明列范围时不评价履行。"
     externalFacts := ["该环节的单位身份、安全及节能责任制度是否分别建立健全。"] },
   fun sector unit safety energy =>
     if sector ∈ systemUnits.expected ∧ unit = .established then safety.and energy
     else .undetermined⟩

@[legal_model] def technicalSectors : LegalModel (List Sector) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 8 "1"
        "特种设备生产、经营、使用、检验、检测"
     methods := [.literal]
     conclusion := "按原文分别识别业务环节，兼营逐项核验。"
     scopeNote := "只列本处明示范围，实际身份另核。" },
   [.production, .business, .use, .inspection, .testing]⟩

@[legal_model] def technicalSectorsTerms : LegalModel.EnumerationMapping technicalSectors :=
  { entries := [("生产", [.production]),
                ("经营", [.business]),
                ("使用", [.use]),
                ("检验", [.inspection]),
                ("检测", [.testing])] }

@[legal_model] def technicalCompliance : LegalModel (Sector → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 8 "1"
        "特种设备生产、经营、使用、检验、检测应当遵守有关特种设备安全技术规范及相关标准。"
     methods := [.literal]
     conclusion := "检验与检测亦在范围内，安全技术规范与相关标准须同时遵守。"
     scopeNote := "按已核实的特种设备业务环节检查，不要求另有生产、经营或使用单位身份。"
     externalFacts := ["有关规范与相关标准的适用及遵守情况。"] },
   fun sector code standard =>
     if sector ∈ technicalSectors.expected then code.and standard else .undetermined⟩

theorem equipment_systems_scope (s : Sector) (u a b : FactStatus) :
    systems.expected s u a b =
      if s = .inspection ∨ s = .testing ∨ u ≠ .established then .undetermined
      else a.and b := by
  cases s <;> cases u <;> simp [systems, systemUnits]

theorem equipment_standards_both (s : Sector) (a b : FactStatus) :
    (technicalCompliance.expected s a b = .established ↔
      a = .established ∧ b = .established) ∧
    (technicalCompliance.expected s a b = .negated ↔ a = .negated ∨ b = .negated) := by
  cases s <;> cases a <;> cases b <;> decide

/-- 即使两套制度齐备，也不能据此确认已遵守具体标准。 -/
theorem equipment_systems_not_standards (s : Sector) (h : s ≠ .inspection) (k : s ≠ .testing)
    (code : FactStatus) :
    systems.expected s .established .established .established = .established ∧
    technicalCompliance.expected s code .negated = .negated := by
  rw [equipment_systems_scope, ite_eq_right (by simp [h, k])]
  exact ⟨rfl, (equipment_standards_both ..).2.mpr (.inr rfl)⟩

@[legal_model, legal_non_action] inductive Reporter where
  | unit | individual
  deriving DecidableEq

@[legal_model] def reporters : LegalModel (List Reporter) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 12 "1" "任何单位和个人"
     methods := [.literal]
     conclusion := "举报人不以设备所有人或受害人为限。"
     scopeNote := "仅列有权举报的主体。" },
   [.unit, .individual]⟩

@[legal_model] def reporterTerms : LegalModel.EnumerationMapping reporters :=
  { entries := [("单位", [.unit]), ("个人", [.individual])] }

@[legal_model, legal_non_action] inductive Recipient where
  | regulator | related
  deriving DecidableEq

@[legal_model] def recipients : LegalModel (List Recipient) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 12 "1" "负责特种设备安全监督管理的部门和有关部门"
     methods := [.literal]
     conclusion := "列出两种接收部门身份，同一部门可兼具。"
     scopeNote := "不据此推断具体部门的调查或处罚权限。" },
   [.regulator, .related]⟩

@[legal_model] def recipientTerms : LegalModel.EnumerationMapping recipients :=
  { entries := [("负责特种设备安全监督管理的部门", [.regulator]), ("有关部门", [.related])] }

@[legal_model] def reportHandling :
    LegalModel (Reporter → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 12 "1"
        "任何单位和个人有权向负责特种设备安全监督管理的部门和有关部门举报涉及特种设备安全的违法行为，接到举报的部门应当及时处理。"
     methods := [.literal]
     conclusion := "举报可指向监管部门或有关部门。对同一部门，接到该举报才触发及时处理义务。"
     scopeNote := "任何单位或个人均可举报。首项核举报途径，次项核义务触发，不要求先认定违法成立。未确认属于法定接收部门时两项均待核。"
     externalFacts := ["举报内容是否涉及特种设备安全违法行为、部门两种身份及是否接到该举报。"] },
   fun who matter regulator related received =>
     let eligible := recipients.expected.any fun kind =>
       match kind with
       | .regulator => regulator == .established
       | .related => related == .established
     if who ∈ reporters.expected ∧ eligible then (matter, matter.and received)
     else (.undetermined, .undetermined)⟩

theorem equipment_report_routes (who : Reporter) (m r d got : FactStatus) :
    reportHandling.expected who m r d got =
      if r = .established ∨ d = .established then (m, m.and got)
      else (.undetermined, .undetermined) := by
  cases who <;> cases r <;> cases d <;> simp [reportHandling, reporters, recipients]

theorem equipment_receipt_controls_duty (who : Reporter) (got r : FactStatus) :
    reportHandling.expected who .established r .established got = (.established, got) := by
  rw [equipment_report_routes, ite_eq_left (.inr rfl), FactStatus.established_and]

example : reportHandling.expected .individual .undetermined .established .negated .negated =
    (.undetermined, .negated) := rfl

/-- 同一人可兼任不同岗位。资格须对应本次工作。 -/
@[legal_model, legal_non_action] inductive Post where
  | safetyManager | tester | operator
  deriving DecidableEq

@[legal_model] def staffingUnits : LegalModel (List Sector) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 13 "2"
        "特种设备生产、经营、使用单位"
     methods := [.literal]
     conclusion := "按原文分别识别业务环节，兼营逐项核验。"
     scopeNote := "只列本处明示范围，实际身份另核。" },
   [.production, .business, .use]⟩

@[legal_model] def staffingUnitsTerms : LegalModel.EnumerationMapping staffingUnits :=
  { entries := [("生产", [.production]),
                ("经营", [.business]),
                ("使用单位", [.use])] }

@[legal_model] def staffingPosts : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 13 "2"
        "特种设备安全管理人员、检测人员和作业人员"
     methods := [.literal]
     conclusion := "按原文分别识别岗位，兼岗逐岗核验。"
     scopeNote := "只列本处明示范围，实际身份另核。" },
   [.safetyManager, .tester, .operator]⟩

@[legal_model] def staffingPostsTerms : LegalModel.EnumerationMapping staffingPosts :=
  { entries := [("特种设备安全管理人员", [.safetyManager]),
                ("检测人员", [.tester]),
                ("作业人员", [.operator])] }

@[legal_model] def staffing : LegalModel (Sector → FactStatus → Post → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 13 "2"
        "特种设备生产、经营、使用单位应当按照国家有关规定配备特种设备安全管理人员、检测人员和作业人员，并对其进行必要的安全教育和技能培训。"
     methods := [.literal]
     conclusion := "按规定配备和对相关人员开展必要教育培训分别核验。配备不足仍可核已配人员的教育培训。"
     scopeNote := "按岗位核配备合规性，对该岗实际人员核教育和培训。无人可核时后两项输入未定，不从配备不合规推断无人。"
     externalFacts := ["单位身份、该岗按国家规定配备情况、必要安全教育与技能培训情况。"] },
   fun sector unit post staffed education training =>
     if sector ∈ staffingUnits.expected ∧ unit = .established ∧ post ∈ staffingPosts.expected
     then (staffed, education.and training) else (.undetermined, .undetermined)⟩

theorem equipment_staffing_checks (s : Sector) (u : FactStatus) (p : Post)
    (a e t : FactStatus) :
    staffing.expected s u p a e t =
      if s = .inspection ∨ s = .testing ∨ u ≠ .established then (.undetermined, .undetermined)
      else (a, e.and t) := by
  cases s <;> cases p <;> cases u <;> simp [staffing, staffingUnits, staffingPosts]

@[legal_model] def workPosts : LegalModel (List Post) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 14 "1"
        "特种设备安全管理人员、检测人员和作业人员"
     methods := [.literal]
     conclusion := "按原文分别识别岗位，兼岗逐岗核验。"
     scopeNote := "只列本处明示范围，实际身份另核。" },
   [.safetyManager, .tester, .operator]⟩

@[legal_model] def workPostsTerms : LegalModel.EnumerationMapping workPosts :=
  { entries := [("特种设备安全管理人员", [.safetyManager]),
                ("检测人员", [.tester]),
                ("作业人员", [.operator])] }

@[legal_model] def workCheck : LegalModel (Post → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 14 "1"
        "特种设备安全管理人员、检测人员和作业人员应当按照国家有关规定取得相应资格，方可从事相关工作。特种设备安全管理人员、检测人员和作业人员应当严格执行安全技术规范和管理制度，保证特种设备安全。"
     methods := [.literal]
     conclusion := "从事相关工作前须已取得相应资格。工作中严格执行安全技术规范和管理制度另核。"
     scopeNote := "按该岗位的一次工作核资格前提和两项执行要求。事后取证不能倒推事前具备，不判断安全结果。"
     externalFacts := ["是否属该岗人员、工作前依国家规定取得相应资格、规范和制度的执行情况。"] },
   fun post inRole prior code rules =>
     if post ∈ workPosts.expected ∧ inRole = .established then (prior, code.and rules)
     else (.undetermined, .undetermined)⟩

theorem equipment_work_requirements (p : Post) (role q c r : FactStatus) :
    workCheck.expected p role q c r =
      if role = .established then (q, c.and r) else (.undetermined, .undetermined) := by
  cases p <;> simp [workCheck, workPosts]

/-- 培训齐备与从事该项工作前已取得资格可以分离。 -/
theorem equipment_training_not_qualification (p : Post) (q : FactStatus) :
    staffing.expected .use .established p .established .established .established =
      (.established, .established) ∧
    workCheck.expected p .established q .established .established = (q, .established) := by
  rw [equipment_staffing_checks, equipment_work_requirements]
  exact ⟨rfl, rfl⟩

theorem equipment_execution_failure (p : Post) (q c r : FactStatus) :
    (workCheck.expected p .established q c r).2 = .negated ↔
      c = .negated ∨ r = .negated := by
  rw [equipment_work_requirements]
  change c.and r = .negated ↔ _
  cases c <;> cases r <;> decide

@[legal_model] def careUnits : LegalModel (List Sector) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 15 "1"
        "特种设备生产、经营、使用单位"
     methods := [.literal]
     conclusion := "按原文分别识别业务环节，兼营逐项核验。"
     scopeNote := "只列本处明示范围，实际身份另核。" },
   [.production, .business, .use]⟩

@[legal_model] def careUnitsTerms : LegalModel.EnumerationMapping careUnits :=
  { entries := [("生产", [.production]),
                ("经营", [.business]),
                ("使用单位", [.use])] }

/-- 对同一设备，依次记录日常两项是否齐备、法定检验义务是否触发、
已触发且两项检验要求均履行、已触发且至少一项明确欠缺。 -/
@[legal_model] structure CareResult where
  routine : FactStatus
  required : FactStatus
  fulfilled : FactStatus
  missing : FactStatus
  deriving DecidableEq

@[legal_model] def care : LegalModel (Sector → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → CareResult) :=
  ⟨{ source := .inEdition ⟨"cn_06_022", "2014-01-01"⟩ 15 "1"
        "特种设备生产、经营、使用单位对其生产、经营、使用的特种设备应当进行自行检测和维护保养，对国家规定实行检验的特种设备应当及时申报并接受检验。"
     methods := [.literal]
     conclusion := "自行检测和维护保养不以实行法定检验为条件。国家规定实行检验时须及时申报并接受检验。"
     scopeNote := "主体与设备关系未确认时全部待核。末两项均以触发为条件，未触发时均否，不推定已经履行。"
     externalFacts := ["本单位与该设备在该环节的关系、自行检测、维护保养、国家检验要求、及时申报、接受检验。"] },
   fun sector linked selfTest upkeep mandatory timely accepted =>
     if sector ∈ careUnits.expected ∧ linked = .established then
       let both := timely.and accepted
       ⟨selfTest.and upkeep, mandatory, mandatory.and both, mandatory.and both.not⟩
     else ⟨.undetermined, .undetermined, .undetermined, .undetermined⟩⟩

theorem equipment_care_scope (s : Sector) (l d u m t a : FactStatus) :
    care.expected s l d u m t a =
      if s = .inspection ∨ s = .testing ∨ l ≠ .established then
        ⟨.undetermined, .undetermined, .undetermined, .undetermined⟩
      else ⟨d.and u, m, m.and (t.and a), m.and (t.not.or a.not)⟩ := by
  have demorgan : (t.and a).not = t.not.or a.not := by cases t <;> cases a <;> rfl
  cases s <;> cases l <;> simp [care, careUnits, demorgan]

theorem equipment_inspection_missing (s : Sector) (h : s ≠ .inspection) (k : s ≠ .testing)
    (d u m t a : FactStatus) :
    (care.expected s .established d u m t a).missing = .established ↔
      m = .established ∧ (t = .negated ∨ a = .negated) := by
  rw [equipment_care_scope, ite_eq_right (by simp [h, k])]
  change m.and (t.not.or a.not) = .established ↔ _
  cases m <;> cases t <;> cases a <;> decide

theorem equipment_routine_survives (d u t a : FactStatus) :
    care.expected .production .established d u .negated t a =
      ⟨d.and u, .negated, .negated, .negated⟩ := by
  rw [equipment_care_scope, ite_eq_right (by decide)]
  cases t <;> cases a <;> rfl

example : care.expected .business .established .established .established
    .undetermined .negated .established =
    ⟨.established, .undetermined, .negated, .undetermined⟩ := rfl

-- 逐一固定主引与辅引位置，按条文顺序核对。
example :
    [systemUnits.reading,
     systems.reading,
     technicalSectors.reading,
     technicalCompliance.reading,
     reporters.reading,
     recipients.reading,
     reportHandling.reading,
     staffingUnits.reading,
     staffingPosts.reading,
     staffing.reading,
     workPosts.reading,
     workCheck.reading,
     careUnits.reading,
     care.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun x => (x.source.provision.article, x.source.provision.paragraph)))) =
    [((7, "1"), []),
     ((7, "1"), []),
     ((8, "1"), []),
     ((8, "1"), []),
     ((12, "1"), []),
     ((12, "1"), []),
     ((12, "1"), []),
     ((13, "2"), []),
     ((13, "2"), []),
     ((13, "2"), []),
     ((14, "1"), []),
     ((14, "1"), []),
     ((15, "1"), []),
     ((15, "1"), [])] := rfl

end CnLaw.Semantics.SpecialEquipment.SafetyDuties
