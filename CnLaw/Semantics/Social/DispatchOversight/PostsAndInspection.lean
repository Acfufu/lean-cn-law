import CnLaw.Kernel.Organization
import CnLaw.Semantics.Social.LaborContract.Editions

/-!
# 《中华人民共和国劳动合同法》派遣岗位、退回与监督检查
2012 年修正，2013-07-01 起施行。第 65 条第 2 款区分退回和解除，
第 66 条前两款查岗位，第 73 至 76 条选段区分监督职责、检查对象和查阅权。
同次判断限同一派遣关系或同一检查事项。证据矛盾或未核实的事实填未定。
-/

namespace CnLaw.Semantics.Social.DispatchOversight.PostsAndInspection
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Social.LaborContract.Editions

/-- 只判断本款列明的退回事由。另查实际退回后派遣单位的解除依据。 -/
@[legal_model] def returnAndRelease :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 65 "2"
        "被派遣劳动者有本法第三十九条和第四十条第一项、第二项规定情形的，用工单位可以将劳动者退回劳务派遣单位，劳务派遣单位依照本法有关规定，可以与劳动者解除劳动合同。"
     methods := [.literal, .systematic]
     conclusion := "列举不同事由，任一具备即有本款退回依据。退回许可不证明已退回或派遣单位可解除。"
     scopeNote := "限已确认的被派遣劳动者和对应两单位。第二项只核本款退回路径，不排除其他依据。"
     externalFacts := ["依次为第39条、第40条第1项、第2项事由、实际退回、派遣单位另具本法解除条件。"] },
   fun a b c returned basis =>
     let ground := (a.or b).or c
     (ground, if ground.and returned = .established then basis else .undetermined)⟩

theorem dispatch_return_grounds (a b c r d : FactStatus) :
    ((returnAndRelease.expected a b c r d).1 = .established ↔
      a = .established ∨ b = .established ∨ c = .established) ∧
    ((returnAndRelease.expected a b c r d).1 = .negated ↔
      a = .negated ∧ b = .negated ∧ c = .negated) := by
  simp only [returnAndRelease]
  cases a <;> cases b <;> cases c <;> decide

theorem dispatch_release_after_return (a b c r d : FactStatus) :
    (returnAndRelease.expected a b c r d).2 =
      if r = .established ∧ (a = .established ∨ b = .established ∨ c = .established)
      then d else .undetermined := by
  cases a <;> cases b <;> cases c <;> cases r <;> rfl

/-- 岗位可以兼具多种性质。 -/
@[legal_model, legal_non_action] inductive Post where
  | temporary -- 临时性
  | auxiliary -- 辅助性
  | substitute -- 替代性
  deriving DecidableEq

@[legal_model] def posts : LegalModel (List Post) :=
  ⟨{ source := laborContractFamily.source .amended2012 66 "1"
        "劳务派遣用工是补充形式，只能在临时性、辅助性或者替代性的工作岗位上实施。"
     methods := [.literal]
     conclusion := "只能限定岗位范围，或者允许任一路径。"
     scopeNote := "只列岗位，不判断派遣比例。" },
   [.temporary, .auxiliary, .substitute]⟩

@[legal_model] def postTerms : LegalModel.EnumerationMapping posts :=
  { entries := [("临时性", [.temporary]), ("辅助性", [.auxiliary]), ("替代性", [.substitute])] }

@[legal_model] def classifyPost :
    LegalModel (Option Nat → FactStatus → FactStatus → FactStatus → FactStatus → Post → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 66 "2"
        "前款规定的临时性工作岗位是指存续时间不超过六个月的岗位；辅助性工作岗位是指为主营业务岗位提供服务的非主营业务岗位；替代性工作岗位是指用工单位的劳动者因脱产学习、休假等原因无法工作的一定期间内，可以由其他劳动者替代工作的岗位。"
     methods := [.literal]
     conclusion := "岗位存续期含六个月。辅助性须同时非主营且服务主营，替代性要求原劳动者不能工作的特定期间与可替代性。"
     scopeNote := "原因不限于脱产学习、休假。不核辅助岗位确定程序。"
     externalFacts := ["岗位存续自然月数（有余进一，缺证填空）、非主营、服务主营、处在原劳动者因相应原因无法工作的期间、可由他人替代。"] },
   fun months nonCore serves absence replaceable kind =>
     match kind with
     | .temporary => match months with
       | some n => .ofBool (n ≤ 6)
       | none => .undetermined
     | .auxiliary => nonCore.and serves
     | .substitute => absence.and replaceable⟩

@[legal_model] def postScope : LegalModel ((Post → FactStatus) → FactStatus) :=
  ⟨{ source := posts.reading.source
     methods := [.literal, .systematic]
     conclusion := "逐类核查，一项成立即可，全部否定才排除。"
     scopeNote := "仅判断岗位条件，不推出整体合规。"
     supporting := [⟨classifyPost.reading.source, .relatedProvision, "各类岗位的法定定义。"⟩]
     externalFacts := ["同一岗位逐类认定结果。"] },
   fun f => posts.expected.foldr (fun p acc => (f p).or acc) .negated⟩

theorem dispatch_post_duration (n : Nat) (a b c d : FactStatus) :
    (classifyPost.expected (some n) a b c d .temporary = .established ↔ n ≤ 6) ∧
    (classifyPost.expected (some n) a b c d .temporary = .negated ↔ 6 < n) ∧
    classifyPost.expected none a b c d .temporary = .undetermined := by
  by_cases h : n ≤ 6 <;> simp [classifyPost, h, FactStatus.ofBool] <;> omega

theorem dispatch_post_edges (a b c d : FactStatus) :
    classifyPost.expected (some 5) a b c d .temporary = .established ∧
    classifyPost.expected (some 6) a b c d .temporary = .established ∧
    classifyPost.expected (some 7) a b c d .temporary = .negated := by
  exact ⟨rfl, rfl, rfl⟩

theorem dispatch_post_pairs (m : Option Nat) (a b c d : FactStatus) :
    let f := classifyPost.expected m a b c d
    (f .auxiliary = .established ↔ a = .established ∧ b = .established) ∧
    (f .auxiliary = .negated ↔ a = .negated ∨ b = .negated) ∧
    (f .substitute = .established ↔ c = .established ∧ d = .established) ∧
    (f .substitute = .negated ↔ c = .negated ∨ d = .negated) := by
  simp only [classifyPost]
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem dispatch_post_alternatives (f : Post → FactStatus) :
    (postScope.expected f = .established ↔
      f .temporary = .established ∨ f .auxiliary = .established ∨ f .substitute = .established) ∧
    (postScope.expected f = .negated ↔
      f .temporary = .negated ∧ f .auxiliary = .negated ∧ f .substitute = .negated) := by
  change ((f .temporary).or ((f .auxiliary).or ((f .substitute).or .negated)) = _ ↔ _) ∧
    ((f .temporary).or ((f .auxiliary).or ((f .substitute).or .negated)) = _ ↔ _)
  cases f .temporary <;> cases f .auxiliary <;> cases f .substitute <;> decide

/-- 即使岗位超过六个月，辅助性成立仍满足岗位范围。 -/
theorem dispatch_long_auxiliary (n : Nat) (c d : FactStatus) :
    postScope.expected (classifyPost.expected (some (7 + n)) .established .established c d) =
      .established := by
  exact (dispatch_post_alternatives _).1.mpr (.inr (.inl rfl))

/-- 在地方劳动行政部门这一主体类别内，分别核层级与地域。 -/
@[legal_model] def localScope : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 73 "2"
        "县级以上地方人民政府劳动行政部门负责本行政区域内劳动合同制度实施的监督管理。"
     methods := [.literal]
     conclusion := "县级本身在内，地域须属本行政区域。"
     scopeNote := "只查地方劳动行政部门的层级与地域，不判断具体执法授权。"
     externalFacts := ["达到县级、本区域内实施劳动合同制度。"] },
   fun level territory => level.and territory⟩

theorem dispatch_local_limits (l t : FactStatus) :
    (localScope.expected l t = .established ↔ l = .established ∧ t = .established) ∧
    (localScope.expected l t = .negated ↔ l = .negated ∨ t = .negated) := by
  cases l <;> cases t <;> decide

@[legal_model, legal_non_action] inductive Party where
  | agency -- 劳务派遣单位
  | userUnit -- 用工单位
  deriving DecidableEq

@[legal_model] def parties : LegalModel (List Party) :=
  ⟨{ source := laborContractFamily.source .amended2012 74 "1.3"
        "（三）劳务派遣单位和用工单位遵守劳务派遣有关规定的情况；"
     methods := [.literal]
     conclusion := "两方遵守派遣规定的情况均属检查事项。"
     scopeNote := "分别检查，不以双方共同违法为前提。" },
   [.agency, .userUnit]⟩

@[legal_model] def partyTerms : LegalModel.EnumerationMapping parties :=
  { entries := [("劳务派遣单位", [.agency]), ("用工单位", [.userUnit])] }

/-- 针对一个检查对象核查本项范围。主体不符时不判断该机关的其他权限。 -/
@[legal_model] def inspection :
    LegalModel (FactStatus → FactStatus → FactStatus → Party → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 74 "1"
        "县级以上地方人民政府劳动行政部门依法对下列实施劳动合同制度的情况进行监督检查"
     methods := [.literal, .systematic]
     conclusion := "在地方监督范围内，逐方核查事项是否涉及遵守派遣规定。"
     scopeNote := "仅查第三项。其他事项不在本项不排除其他检查依据。"
     supporting := [⟨parties.reading.source, .relatedProvision, "第三项所列双方。"⟩,
       ⟨localScope.reading.source, .relatedProvision, "地方监督的地域与层级。"⟩]
     externalFacts := ["地方劳动行政部门身份、县级以上、本区域内、被检查方、是否涉及遵守派遣规定。"] },
   fun actor l t p matter =>
     if actor.and (localScope.expected l t) = .established ∧ p ∈ parties.expected
     then matter else .undetermined⟩

theorem dispatch_inspection_both (a l t m : FactStatus) (p : Party) :
    inspection.expected a l t p m =
      if a = .established ∧ l = .established ∧ t = .established then m else .undetermined := by
  cases p <;> simp [inspection, parties, FactStatus.and_eq_established_iff, dispatch_local_limits]

@[legal_model, legal_non_action] inductive DocumentLink where
  | individual -- 与劳动合同有关
  | collective -- 与集体合同有关
  deriving DecidableEq

@[legal_model] def links : LegalModel (List DocumentLink) :=
  ⟨{ source := laborContractFamily.source .amended2012 75 "1" "有权查阅与劳动合同、集体合同有关的材料"
     methods := [.literal]
     conclusion := "两类关联都可支持查阅。"
     scopeNote := "只列材料关联，不涉及实地检查。" },
   [.individual, .collective]⟩

@[legal_model] def linkTerms : LegalModel.EnumerationMapping links :=
  { entries := [("劳动合同", [.individual]), ("集体合同", [.collective])] }

@[legal_model] def access :
    LegalModel (FactStatus → FactStatus → (DocumentLink → FactStatus) → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 75 "1"
        "县级以上地方人民政府劳动行政部门实施监督检查时，有权查阅与劳动合同、集体合同有关的材料"
     methods := [.literal, .systematic]
     conclusion := "派遣事项属于检查范围且正在实施检查时，材料与任一合同有关即可查阅。"
     scopeNote := "限第三项检查路径。未确认该路径时不判断其他查阅依据。"
     supporting := [⟨inspection.reading.source, .relatedProvision, "检查主体。"⟩,
       ⟨parties.reading.source, .relatedProvision, "派遣检查事项。"⟩]
     externalFacts := ["本项检查范围判断、实际实施检查、材料与两类合同各自的关联。"] },
   fun scope underway f =>
     if scope.and underway = .established then
       links.expected.foldr (fun k acc => (f k).or acc) .negated
     else .undetermined⟩

theorem dispatch_document_links (f : DocumentLink → FactStatus) :
    (access.expected .established .established f = .established ↔
      f .individual = .established ∨ f .collective = .established) ∧
    (access.expected .established .established f = .negated ↔
      f .individual = .negated ∧ f .collective = .negated) := by
  change ((f .individual).or ((f .collective).or .negated) = _ ↔ _) ∧
    ((f .individual).or ((f .collective).or .negated) = _ ↔ _)
  cases f .individual <;> cases f .collective <;> decide

theorem dispatch_access_pending (a l t m u : FactStatus) (p : Party) (f : DocumentLink → FactStatus)
    (h : a ≠ .established ∨ l ≠ .established ∨ t ≠ .established ∨
      m ≠ .established ∨ u ≠ .established) :
    access.expected (inspection.expected a l t p m) u f = .undetermined := by
  simp only [access, FactStatus.and_eq_established_iff, dispatch_inspection_both]
  split <;> grind

/-- 明示的主管领域。其他有关主管部门另核，不能仅凭“等”取得职权。 -/
@[legal_model, legal_non_action] inductive Field where
  | construction -- 建设
  | health -- 卫生
  | safety -- 安全生产监督管理
  deriving DecidableEq

@[legal_model] def fields : LegalModel (List Field) :=
  ⟨{ source := laborContractFamily.source .amended2012 76 "1"
        "县级以上人民政府建设、卫生、安全生产监督管理等有关主管部门"
     methods := [.literal]
     conclusion := "列出明示领域，等字保留其他有关主管部门。"
     scopeNote := "领域不等于具体机构身份。" },
   [.construction, .health, .safety]⟩

@[legal_model] def fieldTerms : LegalModel.EnumerationMapping fields :=
  { entries := [("建设", [.construction]), ("卫生", [.health]), ("安全生产监督管理", [.safety])] }

@[legal_model] def sectorScope :
    LegalModel (FactStatus → (Field → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 76 "1"
        "县级以上人民政府建设、卫生、安全生产监督管理等有关主管部门在各自职责范围内，对用人单位执行劳动合同制度的情况进行监督管理。"
     methods := [.literal]
     conclusion := "明示或另核的有关主管部门均受层级和职责范围限制。"
     scopeNote := "只判断主管部门监督范围。未确认主体时不判权限，不授予劳动行政部门的查阅权。"
     externalFacts := ["县级以上人民政府所属、按领域核定主管身份、其他有关主管身份、用人单位执行劳动合同制度事项在其职责内。"] },
   fun level f other duty =>
     let actor := fields.expected.foldr (fun k acc => (f k).or acc) other
     if actor = .established then level.and duty else .undetermined⟩

theorem dispatch_sector_competence (l o d : FactStatus) (f : Field → FactStatus) :
    sectorScope.expected l f o d =
      if f .construction = .established ∨ f .health = .established ∨
        f .safety = .established ∨ o = .established then l.and d else .undetermined := by
  change (if (f .construction).or ((f .health).or ((f .safety).or o)) = .established
    then l.and d else FactStatus.undetermined) = _
  cases f .construction <;> cases f .health <;> cases f .safety <;> cases o <;> rfl

theorem dispatch_other_sector (l d : FactStatus) :
    (sectorScope.expected l (fun _ => .negated) .established d = .established ↔
      l = .established ∧ d = .established) ∧
    (sectorScope.expected l (fun _ => .negated) .established d = .negated ↔
      l = .negated ∨ d = .negated) ∧
    sectorScope.expected l (fun _ => .negated) .undetermined d = .undetermined := by
  cases l <;> cases d <;> decide

-- 按条文顺序锁定每个主引及其辅引。
example :
    [returnAndRelease.reading, posts.reading, classifyPost.reading, postScope.reading,
     localScope.reading, parties.reading, inspection.reading, links.reading, access.reading,
     fields.reading, sectorScope.reading].map (fun r =>
       (r.source :: r.supporting.map (·.source)).map
         (fun s => (s.provision.article, s.provision.paragraph))) =
      [[(65,"2")], [(66,"1")], [(66,"2")], [(66,"1"), (66,"2")],
       [(73,"2")], [(74,"1.3")], [(74,"1"), (74,"1.3"), (73,"2")],
       [(75,"1")], [(75,"1"), (74,"1"), (74,"1.3")], [(76,"1")], [(76,"1")]] := by rfl

end CnLaw.Semantics.Social.DispatchOversight.PostsAndInspection
