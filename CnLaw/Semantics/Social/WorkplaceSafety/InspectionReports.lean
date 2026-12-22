import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国安全生产法》检查留痕、举报处理与奖励
第68、69、73至76条。2021-09-01 施行的修正文本，2026-11-06 修改未涉及这些条款。
https://www.samr.gov.cn/tzsbj/zcfg/flfg/art/2021/art_d8ec5ba871464b49bfd0a0275bb57756.html

按同一事项逐环节核实。主体资格不成立或不明时不作该主体的个案判断。
同一事实证据冲突填未定。否定仅针对所问要件，不认定违法或免责。
-/

namespace CnLaw.Semantics.WorkplaceSafety.InspectionReports
open CnLaw CnLaw.Organization FactStatus
open CnLaw.Semantics.Constitution.LocalOrgans

/-- 拒签后的追加义务，以及该义务已触发而至少一项尚缺。 -/
@[legal_model] def refusal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 68 "1"
        "被检查单位的负责人拒绝签字的，检查人员应当将情况记录在案，并向负有安全生产监督管理职责的部门报告。"
     methods := [.literal]
     conclusion := "负责人拒签即须记载并报告。单做一项不能完成这两项义务。"
     scopeNote := "仅查拒签处置。未见签字不等于拒签，不评价一般检查记录是否完整。"
     externalFacts := ["检查人员身份、负责人拒签、拒签情况已入案、已向法定部门报告。"] },
   fun inspector refused recorded reported =>
     if inspector = established then (refused, refused.and (recorded.and reported).not)
     else (undetermined, undetermined)⟩

theorem refusal_steps_missing (r a b : FactStatus) :
    let out := refusal.expected established r a b
    out.1 = r ∧
    (out.2 = established ↔ r = established ∧ (a = negated ∨ b = negated)) ∧
    (out.2 = negated ↔ r = negated ∨ (a = established ∧ b = established)) := by
  cases r <;> cases a <;> cases b <;> decide

/-- 依次给出互通义务、按职责独立判断移送留档、将分别检查作为移送留档的共同前提。 -/
@[legal_model] def inspection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 69 "1"
        "负有安全生产监督管理职责的部门在监督检查中，应当互相配合，实行联合检查；确需分别进行检查的，应当互通情况，发现存在的安全问题应当由其他有关部门进行处理的，应当及时移送其他有关部门并形成记录备查，接受移送的部门应当及时进行处理。"
     methods := [.literal]
     conclusion := "确需分别检查触发互通。按后一个条件句独立判断，发现应由其他部门处理的问题就须及时移送并留档。若分号后共用分别检查前提，则还须确需分别检查。"
     scopeNote := "限监管部门监督检查。后两项并列两种文义读法，不选定其一，不推定对方已接收。"
     externalFacts := ["监管部门检查场景、确需分别检查、发现安全问题、该问题应由其他有关部门处理。"] },
   fun inspecting separate found other =>
     if inspecting = established then
       let transfer := found.and other
       (separate, transfer, separate.and transfer)
     else (undetermined, undetermined, undetermined)⟩

@[legal_model] def receivingDuty : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := inspection.reading.source
     methods := [.literal]
     conclusion := "对受移送部门，以实际接受移送判及时处理义务，不以前端是否留档为条件。"
     scopeNote := "仅核本条接受移送环节，不确定及时的具体时长。"
     externalFacts := ["受移送的有关部门身份、实际接受移送。"] },
   fun department accepted => if department = established then accepted else undetermined⟩

theorem inspection_transfer_triggers (s f o : FactStatus) :
    let out := inspection.expected established s f o
    out.1 = s ∧
    (out.2.1 = established ↔ f = established ∧ o = established) ∧
    (out.2.1 = negated ↔ f = negated ∨ o = negated) ∧
    (out.2.2 = established ↔ s = established ∧ f = established ∧ o = established) ∧
    (out.2.2 = negated ↔ s = negated ∨ f = negated ∨ o = negated) := by
  cases s <;> cases f <;> cases o <;> decide

/-- 无须分别检查却发现应交其他部门处理的问题，两种读法对本条移送义务的触发结论不同。 -/
theorem joint_inspection_referral_split :
    Interpretation.DisagreeOn
      (fun x : FactStatus × FactStatus × FactStatus =>
        x.1 = negated ∧ x.2.1 = established ∧ x.2.2 = established)
      (fun x => (inspection.expected established x.1 x.2.1 x.2.2).2.1 = established)
      (fun x => (inspection.expected established x.1 x.2.1 x.2.2).2.2 = established) := by
  exact ⟨(negated, established, established), ⟨rfl, rfl, rfl⟩, Or.inl ⟨rfl, by decide⟩⟩

theorem transfer_without_receipt (a : FactStatus) :
    inspection.expected established established established established =
      (established, established, established) ∧
    (receivingDuty.expected established a = established ↔ a = established) ∧
    (receivingDuty.expected established a = negated ↔ a = negated) ∧
    receivingDuty.expected established undetermined = undetermined := by
  cases a <;> decide

/-- 形成书面材料和转交处理分别判断。调查核实指完成核查，不要求举报内容属实。 -/
@[legal_model] def complaint :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 73 "1"
        "受理的举报事项经调查核实后，应当形成书面材料；需要落实整改措施的，报经有关负责人签字并督促落实。对不属于本部门职责，需要由其他有关部门进行调查处理的，转交其他有关部门处理。"
     methods := [.literal]
     conclusion := "受理且已调查核实触发书面材料义务。转交另查职责与调查处理需要，不以本部门先完成核查为条件。"
     scopeNote := "仅查监管部门收到安全生产举报后的两项义务，不判整改、签字或受理程序是否合法。"
     externalFacts := ["监管部门身份、已受理、已调查核实、属于本部门职责、需其他有关部门调查处理。"] },
   fun regulator admitted investigated own needOther =>
     if regulator = established then (admitted.and investigated, own.not.and needOther)
     else (undetermined, undetermined)⟩

theorem complaint_written_after_check (a i o n : FactStatus) :
    let w := (complaint.expected established a i o n).1
    (w = established ↔ a = established ∧ i = established) ∧
    (w = negated ↔ a = negated ∨ i = negated) := by
  cases a <;> cases i <;> cases o <;> cases n <;> decide

theorem complaint_referral_conditions (a i o n : FactStatus) :
    let r := (complaint.expected established a i o n).2
    (r = established ↔ o = negated ∧ n = established) ∧
    (r = negated ↔ o = established ∨ n = negated) := by
  cases o <;> cases n <;> cases a <;> cases i <;> decide

/-- 第一项为事项是否触发组织核查处理，第二项核拟组织者是否符合层级及身份要求。 -/
@[legal_model] def fatalReport : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 73 "2"
        "涉及人员死亡的举报事项，应当由县级以上人民政府组织核查处理。"
     methods := [.literal]
     conclusion := "涉及死亡触发组织核查处理。人民政府身份和县级以上层级缺一不可，县级在内。"
     scopeNote := "第二项单查候选组织者资格，不判断具体管辖或实际履行。"
     externalFacts := ["举报事项涉及死亡、候选者为人民政府、达到县级（含本级）。"] },
   fun death government countyOrHigher => (death, government.and countyOrHigher)⟩

theorem fatal_report_organizer (d g c : FactStatus) :
    let out := fatalReport.expected d g c
    out.1 = d ∧ (out.2 = established ↔ g = established ∧ c = established) ∧
      (out.2 = negated ↔ g = negated ∨ c = negated) := by
  cases d <;> cases g <;> cases c <;> decide

theorem referral_and_death_review (a g c : FactStatus) :
    complaint.expected established a negated negated established = (negated, established) ∧
    (fatalReport.expected established g c).1 = established := by
  cases a <;> exact ⟨rfl, rfl⟩

/-- 对任何单位或个人，核向负有安全生产监督管理职责的部门报告或举报的事由。 -/
@[legal_model] def publicGround : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 74 "1"
        "任何单位或者个人对事故隐患或者安全生产违法行为，均有权向负有安全生产监督管理职责的部门报告或者举报。"
     methods := [.literal]
     conclusion := "隐患和违法任一即可，不要求隐患重大。"
     scopeNote := "仅查权利事由，不认定举报属实、已受理或享有奖励。"
     externalFacts := ["报告或举报所涉事项是否为事故隐患、安全生产违法行为。"] },
   fun hazard violation => hazard.or violation⟩

theorem public_safety_grounds (h v : FactStatus) :
    (publicGround.expected h v = established ↔ h = established ∨ v = established) ∧
    (publicGround.expected h v = negated ↔ h = negated ∧ v = negated) := by
  cases h <;> cases v <;> decide

/-- 第75条的居民委员会、村民委员会。 -/
@[legal_model, legal_non_action] inductive Committee where
  | residents | villagers
  deriving DecidableEq

@[legal_model] def committees : LegalModel (List Committee) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 75 "1" "居民委员会、村民委员会"
     methods := [.literal]
     conclusion := "两类委员会均为报告义务主体。"
     scopeNote := "仅列明主体，具体身份另核。" },
   [.residents, .villagers]⟩

@[legal_model] def committeeMapping : LegalModel.EnumerationMapping committees where
  entries := [("居民委员会", [.residents]), ("村民委员会", [.villagers])]

@[legal_model, legal_organization_use] def committeeRefs : OrganizationReferences committeeMapping :=
  ⟨fun
    | .residents => some (.organizationType residentCommitteeType)
    | .villagers => some (.organizationType villageCommitteeType)⟩

/-- 所查委员会身份、辖区内生产经营单位、发现隐患、发现违法。 -/
@[legal_model] def localDuty :
    LegalModel ((Committee → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 75 "1"
        "居民委员会、村民委员会发现其所在区域内的生产经营单位存在事故隐患或者安全生产违法行为时，应当向当地人民政府或者有关部门报告。"
     methods := [.literal, .systematic]
     supporting := [⟨publicGround.reading.source, .relatedProvision, "仅复用两种事由的择一关系，另核实际发现。"⟩]
     conclusion := "两类委员会发现本区域生产经营单位有任一问题，均须向当地人民政府或者有关部门报告。"
     scopeNote := "只判断义务触发。同一主体两类身份均确证时证据矛盾，或两类均未确证时，个案义务未定。"
     externalFacts := ["委员会类别与身份核实结果、单位与区域关系、分别发现隐患或违法。"] },
   fun role localUnit hazardFound violationFound =>
     let evidence := committees.expected.map role
     if evidence.count established = 1 then
       localUnit.and (publicGround.expected hazardFound violationFound)
     else undetermined⟩

theorem committee_discovery_duty (role : Committee → FactStatus) (l h v : FactStatus)
    (one : (role .residents = established ∧ role .villagers ≠ established) ∨
           (role .villagers = established ∧ role .residents ≠ established)) :
    let duty := localDuty.expected role l h v
    (duty = established ↔ l = established ∧ (h = established ∨ v = established)) ∧
    (duty = negated ↔ l = negated ∨ (h = negated ∧ v = negated)) := by
  have count : (committees.expected.map role).count established = 1 := by
    change [role .residents, role .villagers].count established = 1
    revert one
    generalize role .residents = r
    generalize role .villagers = w
    cases r <;> cases w <;> decide
  simp only [localDuty, ite_eq_left count]
  cases l <;> cases h <;> cases v <;> decide

theorem committee_identity_unresolved (role : Committee → FactStatus) (l h v : FactStatus)
    (same : role .residents = established ↔ role .villagers = established) :
    localDuty.expected role l h v = undetermined := by
  have count : (committees.expected.map role).count established ≠ 1 := by
    change [role .residents, role .villagers].count established ≠ 1
    revert same
    generalize role .residents = r
    generalize role .villagers = w
    cases r <;> cases w <;> decide
  simp only [localDuty, ite_eq_right count]

/-- 仅查法定奖励的事由和有功条件。 -/
@[legal_model] def rewardGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 76 "1"
        "县级以上各级人民政府及其有关部门对报告重大事故隐患或者举报安全生产违法行为的有功人员，给予奖励。"
     methods := [.literal]
     conclusion := "报告重大隐患、举报违法是两条路径。有功要求适用于两者。"
     scopeNote := "供县级以上各级人民政府及其有关部门核对。不计算奖金或代判有功。"
     externalFacts := ["已报告重大事故隐患、已举报安全生产违法行为、就所查行为有功。"] },
   fun majorReport violationTip merit => (majorReport.or violationTip).and merit⟩

theorem safety_reward_routes (m v p : FactStatus) :
    (rewardGround.expected m v p = established ↔
      (m = established ∨ v = established) ∧ p = established) ∧
    (rewardGround.expected m v p = negated ↔
      (m = negated ∧ v = negated) ∨ p = negated) := by
  cases m <;> cases v <;> cases p <;> decide

/-- 只发现并报告非重大隐患，未举报违法。报告权、属地报告义务与奖励条件不同。 -/
theorem ordinary_hazard_no_reward (k : Committee) (p : FactStatus) :
    publicGround.expected established negated = established ∧
    localDuty.expected (fun x => if x = k then established else negated)
      established established negated = established ∧
    rewardGround.expected negated negated p = negated := by
  cases k <;> cases p <;> decide

theorem inspection_roles_unconfirmed (s a b c d : FactStatus)
    (hs : s ≠ established) :
    refusal.expected s a b c = (undetermined, undetermined) ∧
    inspection.expected s a b c = (undetermined, undetermined, undetermined) ∧
    receivingDuty.expected s a = undetermined ∧
    complaint.expected s a b c d = (undetermined, undetermined) := by
  cases s <;> first | contradiction | exact ⟨rfl, rfl, rfl, rfl⟩

example : committees.expected.map committeeRefs.referent =
    [some (.organizationType residentCommitteeType), some (.organizationType villageCommitteeType)] := by rfl

example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [refusal.reading, inspection.reading, receivingDuty.reading, complaint.reading,
     fatalReport.reading, publicGround.reading, committees.reading, localDuty.reading,
     rewardGround.reading].map (fun r => (pos r.source, r.supporting.map (fun x => pos x.source))) =
      [((68,"1"), []), ((69,"1"), []), ((69,"1"), []), ((73,"1"), []), ((73,"2"), []),
       ((74,"1"), []), ((75,"1"), []), ((75,"1"), [(74,"1")]), ((76,"1"), [])] := by rfl

end CnLaw.Semantics.WorkplaceSafety.InspectionReports
