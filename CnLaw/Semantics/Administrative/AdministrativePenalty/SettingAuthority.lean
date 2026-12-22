import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations

/-!
# 《中华人民共和国行政处罚法》处罚设定权与实施权
2021-01-22 修订，2021-07-15 施行。第5、10至12、16至18条的部分规则。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b19dcd23188b43bead02bf3a04c316b1.html

先查公布与文件层级，再查法规补充设定的实体条件，最后查实施机关。
每次核对同一规定、同一违法行为和拟设处罚组合。事实未核定保留未定。
各项禁止或资格均独立输出，不推断个案应否处罚。
-/

namespace CnLaw.Semantics.AdministrativePenalty.SettingAuthority
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

/-- 第5条第3款。输入为处罚规定是否已公布，输出为本款的援引禁令。 -/
@[legal_model] def publicationBar : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 5 "3"
       "对违法行为给予行政处罚的规定必须公布；未经公布的，不得作为行政处罚的依据。"
     methods := [.literal]
     conclusion := "未公布即不得援引，已公布仅排除这一障碍。"
     scopeNote := "只核处罚规定的公布，不核个案决定的送达。"
     externalFacts := ["规定是否已依法公布。"] },
   FactStatus.not⟩

/-- 第16条中不受一般设定禁令约束的文件类别。 -/
@[legal_model, legal_non_action] inductive Form where
  | statute -- 法律
  | regulation -- 法规
  | rule -- 规章
  deriving DecidableEq

@[legal_model] def forms : LegalModel (List Form) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 16 "1" "法律、法规、规章"
     methods := [.literal]
     conclusion := "列出例外的三类文件。"
     scopeNote := "类别本身不提供具体设定权限。" },
   [.statute, .regulation, .rule]⟩

@[legal_model] def formTerms : LegalModel.EnumerationMapping forms where
  entries := [("法律", [.statute]), ("法规", [.regulation]), ("规章", [.rule])]

/-- 同一份规范性文件对三类身份的核定结果。重复肯定互斥身份时不采信分类。 -/
@[legal_model] def settingBar : LegalModel ((Form → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 16 "1"
       "除法律、法规、规章外，其他规范性文件不得设定行政处罚。"
     methods := [.literal]
     conclusion := "排除全部三类才确定属于不得设定处罚的其他规范性文件。"
     scopeNote := "只查规范性文件设定处罚，未判断实施细节。"
     externalFacts := ["同一文件的法律形式。"] },
   fun f =>
     if (forms.expected.filter fun k => f k == .established).length > 1 then .undetermined
     else .all (forms.expected.map fun k => (f k).not)⟩

/-- 第10条第2款单独限制处罚种类。第二个输入为文件是否为法律。 -/
@[legal_model] def libertyReservation : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 10 "2"
       "限制人身自由的行政处罚，只能由法律设定。"
     methods := [.literal]
     conclusion := "拟设处罚含限制人身自由且依据层级低于法律时违反保留。"
     scopeNote := "单查设定权，不能推出谁有实施权。"
     externalFacts := ["是否含限制人身自由的处罚、设定文件是否为法律。"] },
   fun liberty statute => liberty.and statute.not⟩

/-- 其他规范性文件即使已经公布，也不能自行创设处罚。分别核对两项禁止。 -/
theorem penalty_publication_and_form (published : FactStatus) :
    (settingBar.expected (fun _ => .negated), publicationBar.expected published) =
      (.established, if published = .negated then .established
        else if published = .established then .negated else .undetermined) := by
  cases published <;> decide

theorem penalty_form_bar_iff (f : Form → FactStatus) :
    (settingBar.expected f = .established ↔
      f .statute = .negated ∧ f .regulation = .negated ∧ f .rule = .negated) ∧
    (settingBar.expected f = .negated ↔
      (f .statute = .established ∧ f .regulation ≠ .established ∧ f .rule ≠ .established) ∨
      (f .statute ≠ .established ∧ f .regulation = .established ∧ f .rule ≠ .established) ∨
      (f .statute ≠ .established ∧ f .regulation ≠ .established ∧ f .rule = .established)) := by
  simp only [settingBar, forms, List.filter_cons, List.filter_nil, List.map_cons, List.map_nil]
  cases f .statute <;> cases f .regulation <;> cases f .rule <;> decide

theorem penalty_liberty_reservation_iff (l s : FactStatus) :
    (libertyReservation.expected l s = .established ↔ l = .established ∧ s = .negated) ∧
    (libertyReservation.expected l s = .negated ↔ l = .negated ∨ s = .established) := by
  cases l <;> cases s <;> decide

/-- 法规不受第16条的一般禁止，仍不得设定限制人身自由的处罚。 -/
theorem penalty_regulation_still_reserved (liberty : FactStatus) :
    let f := fun k : Form => FactStatus.ofBool (k == .regulation)
    settingBar.expected f = .negated ∧
    libertyReservation.expected liberty (f .statute) = liberty := by
  cases liberty <;> decide

/-- 两类法规涉及的种类限制。营业执照不泛指一切许可证件。 -/
@[legal_model, legal_non_action] inductive Restriction where
  | liberty -- 限制人身自由
  | businessLicence -- 吊销营业执照
  deriving DecidableEq

@[legal_model] def localExceptions : LegalModel (List Restriction) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 12 "1" "限制人身自由、吊销营业执照"
     methods := [.literal]
     conclusion := "任一项均超出地方性法规的设定种类。"
     scopeNote := "仅列本款两项。" },
   [.liberty, .businessLicence]⟩

@[legal_model] def exceptionTerms : LegalModel.EnumerationMapping localExceptions where
  entries := [("限制人身自由", [.liberty]), ("吊销营业执照", [.businessLicence])]

/-- 行政法规。分别输入拟设种类、法律已有处罚规定、为实施法律。 -/
@[legal_model] def administrativeSupplement :
    LegalModel ((Restriction → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 11 "3"
       "法律对违法行为未作出行政处罚规定，行政法规为实施法律，可以补充设定行政处罚。"
     supporting := [⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 11 "1"
       "行政法规可以设定除限制人身自由以外的行政处罚。", .relatedProvision, "补充设定仍受种类限制。"⟩]
     methods := [.literal, .systematic]
     conclusion := "上位法律无处罚规定且为实施法律，仍须排除限制人身自由。"
     scopeNote := "只判断补充设定的实体条件，不判断程序履行。"
     externalFacts := ["拟设处罚、法律对该行为有无处罚规定及实施目的。"] },
   fun k law purpose => ((k .liberty).not.and law.not).and purpose⟩

/-- 地方性法规。法律与行政法规有无处罚规定分别输入，任一已有就不能走补充路径。 -/
@[legal_model] def localSupplement :
    LegalModel ((Restriction → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 12 "3"
       "法律、行政法规对违法行为未作出行政处罚规定，地方性法规为实施法律、行政法规，可以补充设定行政处罚。"
     supporting := [⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 12 "1"
       "地方性法规可以设定除限制人身自由、吊销营业执照以外的行政处罚。", .relatedProvision, "补充设定的两项排除。"⟩]
     methods := [.literal, .systematic]
     conclusion := "两层均无处罚规定且为实施上位规范，并排除两项禁设种类。"
     scopeNote := "只核补充设定，不评价具体规定或程序履行。"
     externalFacts := ["拟设处罚、两层规范对同一行为有无处罚规定、实施目的。"] },
   fun k law reg purpose =>
     (.all (localExceptions.expected.map fun x => (k x).not) : FactStatus) |>.and
       ((law.or reg).not.and purpose)⟩

theorem penalty_administrative_supplement_iff (k : Restriction → FactStatus) (l p : FactStatus) :
    (administrativeSupplement.expected k l p = .established ↔
      k .liberty = .negated ∧ l = .negated ∧ p = .established) ∧
    (administrativeSupplement.expected k l p = .negated ↔
      k .liberty = .established ∨ l = .established ∨ p = .negated) := by
  simp only [administrativeSupplement]
  cases k .liberty <;> cases l <;> cases p <;> decide

theorem penalty_local_supplement_iff (k : Restriction → FactStatus) (l r p : FactStatus) :
    (localSupplement.expected k l r p = .established ↔
      k .liberty = .negated ∧ k .businessLicence = .negated ∧
      l = .negated ∧ r = .negated ∧ p = .established) ∧
    (localSupplement.expected k l r p = .negated ↔
      k .liberty = .established ∨ k .businessLicence = .established ∨
      l = .established ∨ r = .established ∨ p = .negated) := by
  simp only [localSupplement, localExceptions, List.map_cons, List.map_nil]
  cases k .liberty <;> cases k .businessLicence <;> cases l <;> cases r <;> cases p <;> decide

/-- 两层均无规定、实施目的已核定时，吊销营业执照使两类法规的实体判断分开。 -/
theorem penalty_licence_split (k : Restriction → FactStatus) (h : k .liberty = .negated) :
    administrativeSupplement.expected k .negated .established = .established ∧
    localSupplement.expected k .negated .negated .established = (k .businessLicence).not := by
  simp only [administrativeSupplement, localSupplement, localExceptions, List.map_cons,
    List.map_nil, h]
  cases k .businessLicence <;> decide

/-- 第17条。仅在行政机关身份核实后判断处罚权和本次实施是否在法定职权内。 -/
@[legal_model] def ordinaryPower : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 17 "1"
       "行政处罚由具有行政处罚权的行政机关在法定职权范围内实施。"
     methods := [.literal]
     conclusion := "有一般处罚权仍须核对这一次是否在法定职权内。"
     scopeNote := "仅查行政机关直接实施，身份未确认或不属此类时留待另核。"
     externalFacts := ["行政机关身份、行政处罚权、具体事项的法定职权范围。"] },
   fun agency power withinScope =>
     if agency = .established then power.and withinScope else .undetermined⟩

theorem penalty_ordinary_power_iff (a p w : FactStatus) :
    (ordinaryPower.expected a p w = .established ↔
      a = .established ∧ p = .established ∧ w = .established) ∧
    (ordinaryPower.expected a p w = .negated ↔
      a = .established ∧ (p = .negated ∨ w = .negated)) := by
  cases a <;> cases p <;> cases w <;> decide

/-- 第18条第2款。将地方政府和区划成对列出，国务院无地方区划。 -/
@[legal_model] def decidingBodies :
    LegalModel (List (OrgRef × Option Constitution.LocalOrgans.Unit)) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 18 "2"
       "国务院或者省、自治区、直辖市人民政府"
     methods := [.literal]
     conclusion := "人民政府同时修饰省、自治区和直辖市。"
     scopeNote := "只列有权作出本款决定的主体。" },
   [(.organization stateCouncilOrgId, none),
    (.organizationType Constitution.LocalOrgans.localGovernmentType, some .province),
    (.organizationType Constitution.LocalOrgans.localGovernmentType, some .autonomousRegion),
    (.organizationType Constitution.LocalOrgans.localGovernmentType, some .municipality)]⟩

@[legal_model] def decidingTerms : LegalModel.EnumerationMapping decidingBodies where
  entries := [("国务院", [(.organization stateCouncilOrgId, none)]),
    ("省、自治区、直辖市人民政府",
      [(.organizationType Constitution.LocalOrgans.localGovernmentType, some .province),
       (.organizationType Constitution.LocalOrgans.localGovernmentType, some .autonomousRegion),
       (.organizationType Constitution.LocalOrgans.localGovernmentType, some .municipality)])]

@[legal_model, legal_organization_use] def decidingRefs : OrganizationReferences decidingTerms :=
  ⟨fun x => some x.1⟩

/-- 只查国务院与地方人民政府两条路径。其他标识不足以推断机关类别。
最后一项核对是否由一个行政机关行使有关行政机关的行政处罚权。 -/
@[legal_model] def concentration :
    LegalModel (OrgRef → Option Constitution.LocalOrgans.Unit → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 18 "2"
       "国务院或者省、自治区、直辖市人民政府可以决定一个行政机关行使有关行政机关的行政处罚权。"
     methods := [.literal]
     conclusion := "核对决定主体和拟集中行使的事项，权限成立不等于已经决定。"
     scopeNote := "不判断受权机关是否满足限制人身自由的特殊要求。"
     assumptions := ["国务院配空区划，地方人民政府配核定区划。不一致或缺证留待核实。"]
     externalFacts := ["决定机关、区划类别和拟决定的内容。"] },
   fun body area target =>
     if (body, area) ∈ decidingBodies.expected then target
     else if body = .organizationType Constitution.LocalOrgans.localGovernmentType ∧ area.isSome
       then .negated else .undetermined⟩

theorem penalty_council_concentration (area : Option Constitution.LocalOrgans.Unit) (t : FactStatus) :
    concentration.expected (.organization stateCouncilOrgId) area t =
      if area.isNone then t else .undetermined := by
  cases area with
  | none => rfl
  | some u => cases u <;> rfl

theorem penalty_local_concentration (area : Option Constitution.LocalOrgans.Unit) (t : FactStatus) :
    concentration.expected (.organizationType Constitution.LocalOrgans.localGovernmentType) area t =
      match area with
      | none => .undetermined
      | some .province | some .autonomousRegion | some .municipality => t
      | _ => .negated := by
  cases area with
  | none => rfl
  | some u => cases u <;> rfl

theorem penalty_concentration_identity (b : OrgRef) (a : Option Constitution.LocalOrgans.Unit)
    (t : FactStatus) (hc : b ≠ .organization stateCouncilOrgId)
    (hg : b ≠ .organizationType Constitution.LocalOrgans.localGovernmentType) :
    concentration.expected b a t = .undetermined := by
  simp [concentration, decidingBodies, hc, hg]

example : decidingBodies.expected.map decidingRefs.referent =
    [some (.organization stateCouncilOrgId),
     some (.organizationType Constitution.LocalOrgans.localGovernmentType),
     some (.organizationType Constitution.LocalOrgans.localGovernmentType),
     some (.organizationType Constitution.LocalOrgans.localGovernmentType)] := rfl

/-- 第18条第3款的机关身份。其他机关须有法律规定。 -/
@[legal_model, legal_non_action] inductive Executor where
  | police
  | statutoryOther
  deriving DecidableEq

@[legal_model] def executors : LegalModel (List Executor) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 18 "3" "公安机关和法律规定的其他机关"
     methods := [.literal]
     conclusion := "两类机关均在主体范围内，无须共同行使。"
     scopeNote := "其他机关的法律依据另核。" },
   [.police, .statutoryOther]⟩

@[legal_model] def executorTerms : LegalModel.EnumerationMapping executors where
  entries := [("公安机关", [.police]), ("法律规定的其他机关", [.statutoryOther])]

@[legal_model, legal_organization_use] def executorRefs : OrganizationReferences executorTerms :=
  ⟨fun
    | .police => some (.organizationType publicSecurityType)
    | .statutoryOther => none⟩

/-- 单查限制人身自由的处罚权主体。两种互斥身份同时成立表示输入冲突。 -/
@[legal_model] def libertyExecutor : LegalModel ((Executor → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 18 "3"
       "限制人身自由的行政处罚权只能由公安机关和法律规定的其他机关行使。"
     methods := [.literal]
     conclusion := "公安机关或有法律依据的其他机关满足身份限制。"
     scopeNote := "仅限限制人身自由的处罚，不能凭身份认定具体职权。"
     externalFacts := ["同一机关是否为公安机关、是否为法律规定的其他机关。"] },
   fun e =>
     if e .police = .established ∧ e .statutoryOther = .established then .undetermined
     else (e .police).or (e .statutoryOther)⟩

theorem penalty_liberty_executor_iff (e : Executor → FactStatus) :
    (libertyExecutor.expected e = .established ↔
      (e .police = .established ∧ e .statutoryOther ≠ .established) ∨
      (e .police ≠ .established ∧ e .statutoryOther = .established)) ∧
    (libertyExecutor.expected e = .negated ↔
      e .police = .negated ∧ e .statutoryOther = .negated) := by
  simp only [libertyExecutor]
  cases e .police <;> cases e .statutoryOther <;> decide

/-- 即使是公安机关，具有处罚权也不代替对具体事项职权范围的审查。 -/
theorem penalty_police_scope (w : FactStatus) :
    libertyExecutor.expected (fun e => .ofBool (e == .police)) = .established ∧
    ordinaryPower.expected .established .established w = w := by
  cases w <;> decide

example : executors.expected.map executorRefs.referent =
    [some (.organizationType publicSecurityType), none] := rfl
example : libertyExecutor.expected (fun _ => .established) = .undetermined := rfl
example : settingBar.expected (fun _ => .established) = .undetermined := rfl
example : localSupplement.expected (fun _ => .negated) .undetermined .established .established =
    .negated := rfl
example : localSupplement.expected (fun _ => .negated) .undetermined .negated .established =
    .undetermined := rfl

-- 按主引条款顺序锁定主引及各自辅引。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [publicationBar.reading, libertyReservation.reading, administrativeSupplement.reading,
     localExceptions.reading, localSupplement.reading, forms.reading, settingBar.reading,
     ordinaryPower.reading, decidingBodies.reading, concentration.reading,
     executors.reading, libertyExecutor.reading].map positions =
      [[(5,"3")], [(10,"2")], [(11,"3"),(11,"1")], [(12,"1")], [(12,"3"),(12,"1")],
       [(16,"1")], [(16,"1")], [(17,"1")], [(18,"2")], [(18,"2")], [(18,"3")], [(18,"3")]] := rfl

end CnLaw.Semantics.AdministrativePenalty.SettingAuthority
