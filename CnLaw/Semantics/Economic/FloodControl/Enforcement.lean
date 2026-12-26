import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary

/-!
# 侵占防汛物资和阻碍执法的责任与决定机关
《中华人民共和国防洪法》第37、60、61、63条，1998-01-01 施行，2016-07-02 第三次修正施行。
https://yjglj.gz.gov.cn/gkmlpt/content/10/10574/post_10574556.html

每次核同一行为与对象。分别查询各条文字上的责任入口，不裁断竞合。
未归类或证据冲突时使用待定值，不能把缺证填成排除。
-/

namespace CnLaw.Semantics.FloodControl.Enforcement
open CnLaw CnLaw.Organization

/-! ## 第37条第1款与第60条第1款 -/

@[legal_model, legal_action] inductive Interference where
  | destroy | occupy | impair
  deriving DecidableEq, Repr

@[legal_model] def forbidden : LegalModel (List Interference) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_028", "2016-07-02"⟩ (.ordinary 37) "1"
    "任何单位和个人不得破坏、侵占、毁损水库大坝、堤防、水闸、护岸、抽水站、排水渠系等防洪工程和水文、通信设施以及防汛备用的器材、物料等。").literalModel
    "单位和个人均受三类行为禁令约束。" "限本款保护对象，侵占不另要求已造成损坏。"
    [.destroy, .occupy, .impair]

@[legal_model] def forbiddenMap : LegalModel.EnumerationMapping forbidden :=
  forbidden.mapSingleExplicit
    "任何单位和个人不得破坏、侵占、毁损水库大坝、堤防、水闸、护岸、抽水站、排水渠系等防洪工程和水文、通信设施以及防汛备用的器材、物料等"
    [.destroy, .occupy, .impair]

@[norm_projection] def forbiddenProjection : LegalModel.EnumerationProjection forbidden :=
  forbiddenMap.statement .prohibition "任何单位和个人"
    (decode := forbiddenMap.decodeWrapped "任何单位和个人")
    (variants := [(fun t => t.replace "侵占、" "", none)])

/-- 两条均明列的对象直接归入。大坝单核第60条，两处“等”的外延分别取证。 -/
@[legal_model, legal_non_action] inductive Asset where
  | levee | sluice | revetment | pumpStation | drainage
  | hydrology | communications | reserveEquipment | reserveMaterial
  | reservoirDam (under60 : FactStatus)
  | other (under37 under60 : FactStatus)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "非明列对象的两条独立归类证据，不把开放范围拟制为法定对象名"] Asset.other

/-- 大坝的载荷只记录第60条归类。第37条明列本身不提供这项证据。 -/
@[legal_model] def namedAssets : LegalModel (List Asset) :=
  forbidden.reading.source.literalModel
    "第37条直接列明十种对象。" "不封闭两处等字的外延，大坝的跨条证据留待个案提供。"
    [.reservoirDam .undetermined, .levee, .sluice, .revetment, .pumpStation,
     .drainage, .hydrology, .communications, .reserveEquipment, .reserveMaterial]

@[legal_model] def namedAssetMap : LegalModel.EnumerationMapping namedAssets :=
  namedAssets.mapAtoms
    [("水库大坝", .reservoirDam .undetermined), ("堤防", .levee), ("水闸", .sluice),
     ("护岸", .revetment), ("抽水站", .pumpStation), ("排水渠系", .drainage),
     ("水文", .hydrology), ("通信设施", .communications),
     ("防汛备用的器材", .reserveEquipment), ("物料", .reserveMaterial)]

/-- 已定性行为用 known，未归类时另给是否命中三类之一的证据。 -/
@[legal_model, legal_non_action] inductive Conduct where
  | known (kind : Interference)
  | unresolved (oneOfThree : FactStatus)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "行为未归类时携带归属证据，不增设第四类行为"] Conduct.unresolved

@[legal_model] def namedConduct : LegalModel (List Conduct) :=
  forbidden.reading.source.literalModel
    "已定性的三种行为沿用禁令清单。" "未归类时另核证据。"
    (forbidden.expected.map Conduct.known)

@[legal_model] def namedConductMap : LegalModel.EnumerationMapping namedConduct :=
  namedConduct.mapAtoms [("破坏", .known .destroy), ("侵占", .known .occupy), ("毁损", .known .impair)]

@[legal_model] def breach : LegalModel (Asset → Conduct → FactStatus) :=
  forbidden.reading.source.literalModel
    "核对象与行为是否同时落入第37条。" "其他对象按该条归类证据判断。"
    (fun asset act =>
      let covered := match asset with
        | .other status _ => status
        | .reservoirDam _ => FactStatus.ofBool (decide (Asset.reservoirDam .undetermined ∈ namedAssets.expected))
        | a => FactStatus.ofBool (decide (a ∈ namedAssets.expected))
      covered.and (match act with
        | .known k => FactStatus.ofBool (decide (Conduct.known k ∈ namedConduct.expected))
        | .unresolved s => s))
    (externalFacts := ["对象类别及开放范围归属", "行为类别或属于三类之一的证据"])

theorem protected_scope (a : Asset) (k : Interference) :
    breach.expected a (.known k) =
      match a with
      | .other s _ => s
      | _ => .established := by
  cases a <;> cases k <;> first | rfl | exact FactStatus.and_established _

theorem unresolved_scope (x y s : FactStatus) :
    breach.expected (.other x y) (.unresolved s) = s.and x := by
  cases x <;> cases s <;> rfl

@[legal_model, legal_non_action] inductive Consequence where
  | stop | remedy | discretionaryFine (ceilingYuan : Nat)
  | civil | publicOrder | criminal
  deriving DecidableEq, Repr

@[legal_model] def sanctions : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_028", "2016-07-02"⟩ (.ordinary 60) "1"
    "违反本法规定，破坏、侵占、毁损堤防、水闸、护岸、抽水站、排水渠系等防洪工程和水文、通信设施以及防汛备用的器材、物料的，责令停止违法行为，采取补救措施，可以处五万元以下的罚款；造成损坏的，依法承担民事责任；应当给予治安管理处罚的，依照治安管理处罚法的规定处罚；构成犯罪的，依法追究刑事责任。").literalModel
    "停止、补救和可处罚款并列，另按损坏、治安要件与犯罪分别转致。"
    "只查本条文字，不判定外法责任或可否并罚。"
    [.stop, .remedy, .discretionaryFine 50000, .civil, .publicOrder, .criminal]

@[legal_model] def sanctionsMap : LegalModel.EnumerationMapping sanctions :=
  sanctions.mapEntries [("违反本法规定，破坏、侵占、毁损堤防、水闸、护岸、抽水站、排水渠系等防洪工程和水文、通信设施以及防汛备用的器材、物料的，责令停止违法行为，采取补救措施，可以处五万元以下的罚款",
                  [.stop, .remedy, .discretionaryFine 50000]),
                ("造成损坏的，依法承担民事责任", [.civil]),
                ("应当给予治安管理处罚的，依照治安管理处罚法的规定处罚", [.publicOrder]),
                ("构成犯罪的，依法追究刑事责任", [.criminal])]

@[norm_projection] def sanctionsProjection : LegalModel.EnumerationProjection sanctions :=
  sanctionsMap.statement .penalty
    "违反本法规定，破坏、侵占、毁损堤防、水闸、护岸、抽水站、排水渠系等防洪工程和水文、通信设施以及防汛备用的器材、物料的单位或个人"
    (decode := sanctionsMap.decodeHeadTail "；" "违反本法规定，破坏、侵占、毁损堤防、水闸、护岸、抽水站、排水渠系等防洪工程和水文、通信设施以及防汛备用的器材、物料的，")
    (prerequisites := ["破坏、侵占、毁损堤防、水闸、护岸、抽水站、排水渠系等防洪工程和水文、通信设施以及防汛备用的器材、物料"])
    (quantityConstraint := some "五万元以下")
    (variants := [(fun t => t.replace "可以处" "应当处", none)])
    (wrongStatements := ["责令停止违法行为，采取补救措施，可以处五万元以下的罚款；造成损坏的，依法承担民事责任；应当给予治安管理处罚的，依照治安管理处罚法的规定处罚"])

/-- 只走由第37条违反进入第60条的路径。 -/
@[legal_model] def trigger : LegalModel (Asset → Conduct → FactStatus) :=
  sanctions.reading.source.literalModel
    "先核禁令违反，再核第60条对象范围。" "第37条单列大坝不替代第60条概括语归类。"
    (fun a c => (breach.expected a c).and (match a with
      | .reservoirDam s | .other _ s => s
      | _ => .established))
    (supporting := [⟨forbidden.reading.source, .relatedProvision, "第37条作为本路径的违反依据。"⟩])
    (externalFacts := ["同一行为、对象及两条分别归类的结论"])

theorem dam_distinction (s : FactStatus) (k : Interference) :
    breach.expected (.reservoirDam s) (.known k) = .established ∧
    trigger.expected (.reservoirDam s) (.known k) = s := by
  cases k <;> cases s <;> decide

theorem open_scope (x y s : FactStatus) :
    trigger.expected (.other x y) (.unresolved s) = (s.and x).and y := by
  change (breach.expected _ _).and y = _
  rw [unresolved_scope]

theorem trigger_exact (a : Asset) (k : Conduct) :
    trigger.expected a k =
      match a with
      | .reservoirDam s | .other _ s => (breach.expected a k).and s
      | _ => breach.expected a k := by
  cases a <;> first | rfl | exact FactStatus.and_established _

/-- 每项查询都先核是否为原文列出的后果，罚款参数为法定上界。 -/
@[legal_model] def consequence : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → Consequence → FactStatus) :=
  sanctions.reading.source.literalModel
    "停止和补救不以损坏为前提。治安转致未明列非罪条件。" "同一行为独立核各项。"
    (fun base damage security crime q =>
      if q ∈ sanctions.expected then
        match q with
        | .civil => base.and damage
        | .publicOrder => base.and security
        | .criminal => base.and crime
        | _ => base
      else .negated)
    (externalFacts := ["第60条触发状态", "造成损坏", "应受治安处罚", "构成犯罪"])

theorem consequences_exact (b d s c : FactStatus) :
    let result := consequence.expected b d s c
    result .stop = b ∧ result .remedy = b ∧ result (.discretionaryFine 50000) = b ∧
    result .civil = b.and d ∧ result .publicOrder = b.and s ∧ result .criminal = b.and c := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- none 表示选择不罚，some 表示仅核拟罚金额的上限，单位分。 -/
@[legal_model] def fineChoice : LegalModel (Asset → Conduct → Option Nat → FactStatus) :=
  sanctions.reading.source.literalModel
    "命中本条仍可不罚，拟罚另核上限。" "不设起罚额，零仅供上限测试。"
    (fun a k proposed =>
      let base := trigger.expected a k
      match proposed with
      | none => base
      | some fen =>
        let available := consequence.expected base .undetermined .undetermined .undetermined
          (.discretionaryFine 50000)
        available.and (FactStatus.ofBool (decide (fen ≤ 50000 * 100))))
    (externalFacts := ["侵害事实", "裁量选择与拟罚金额（分）"])

theorem fine_cutoff (a : Asset) (k : Conduct) (fen : Nat) :
    fineChoice.expected a k none = trigger.expected a k ∧
    fineChoice.expected a k (some fen) =
      if fen < 5000001 then trigger.expected a k else .negated := by
  refine ⟨rfl, ?_⟩
  change (trigger.expected a k).and (FactStatus.ofBool (decide (fen ≤ 5000000))) = _
  split
  · have h : fen ≤ 5000000 := by omega
    simp [h, FactStatus.ofBool, FactStatus.and_established]
  · have h : ¬ fen ≤ 5000000 := by omega
    simp [h, FactStatus.ofBool, FactStatus.and_negated]

example :
    let check := fineChoice.expected .reserveMaterial (.known .occupy)
    check none = .established ∧ check (some 5000000) = .established ∧
    check (some 5000001) = .negated ∧
    consequence.expected (check none) .negated .undetermined .negated .civil = .negated := by
  decide

@[legal_model] def interferenceConcepts :
    LegalModel (Interference → List CnLaw.Semantics.Shared.ActionVocabulary.Action) :=
  ⟨{ source := forbidden.reading.source
     methods := [.literal]
     conclusion := "侵占对应 encroach，破坏与毁损只提取实施行为这一共同成分。"
     scopeNote := "保留本法三种具体行为的区分。"
     supporting := [⟨sanctions.reading.source, .relatedProvision, "第60条承接同三类行为。"⟩] },
   fun
     | .destroy => [.conduct]
     | .occupy => [.encroach]
     | .impair => [.conduct]⟩

/-! ## 第61条第1款 -/

@[legal_model] def criminalBranch : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_028", "2016-07-02"⟩ (.ordinary 61) "1"
    "阻碍、威胁防汛指挥机构、水行政主管部门或者流域管理机构的工作人员依法执行职务，构成犯罪的，依法追究刑事责任").literalModel
    "阻碍或威胁所列人员依法履职，构成犯罪时追究刑责。" "犯罪认定外给。"
    [.criminal]

@[legal_model] def criminalMap : LegalModel.EnumerationMapping criminalBranch :=
  criminalBranch.mapSingleExplicit "阻碍、威胁防汛指挥机构、水行政主管部门或者流域管理机构的工作人员依法执行职务，构成犯罪的，依法追究刑事责任" [.criminal]

@[norm_projection] def criminalProjection : LegalModel.EnumerationProjection criminalBranch :=
  criminalMap.statement .penalty "阻碍、威胁防汛指挥机构、水行政主管部门或者流域管理机构的工作人员依法执行职务的行为人"
    (decode := criminalMap.decodeWrapped "阻碍、威胁防汛指挥机构、水行政主管部门或者流域管理机构的工作人员依法执行职务，")
    (prerequisites := ["阻碍、威胁防汛指挥机构、水行政主管部门或者流域管理机构的工作人员依法执行职务", "构成犯罪"])

@[legal_model] def securityBranch : LegalModel (List Consequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_028", "2016-07-02"⟩ (.ordinary 61) "1"
    "尚不构成犯罪，应当给予治安管理处罚的，依照治安管理处罚法的规定处罚。").literalModel
    "非罪且应受治安处罚时转致。" "承接前段同一履职事实。"
    [.publicOrder]

@[legal_model] def securityMap : LegalModel.EnumerationMapping securityBranch :=
  securityBranch.mapSingleExplicit "尚不构成犯罪，应当给予治安管理处罚的，依照治安管理处罚法的规定处罚" [.publicOrder]

@[norm_projection] def securityProjection : LegalModel.EnumerationProjection securityBranch :=
  securityMap.statement .penalty "尚不构成犯罪，应当给予治安管理处罚的行为人"
    (decode := securityMap.decodeWrapped "尚不构成犯罪，应当给予治安管理处罚的，")
    (prerequisites := ["阻碍、威胁防汛指挥机构、水行政主管部门或者流域管理机构的工作人员依法执行职务",
      "尚不构成犯罪", "应当给予治安管理处罚"])

/-- 身份按是否属于所列三类之一给证，不推测实际机构沿革。 -/
@[legal_model] def obstruction : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  criminalBranch.reading.source.literalModel
    "阻碍、威胁任一即可，还须人员身份和依法履职。" "仅核两分支共同前提。"
    (fun hinder threaten staff lawful => (hinder.or threaten).and (staff.and lawful))
    (externalFacts := ["阻碍", "威胁", "防汛指挥机构、水行政主管部门或者流域管理机构工作人员", "依法执行职务"])

theorem obstruction_iff (h t s l : FactStatus) :
    obstruction.expected h t s l = .established ↔
      (h = .established ∨ t = .established) ∧ s = .established ∧ l = .established := by
  change (h.or t).and (s.and l) = .established ↔ _
  simp only [FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem obstruction_status (h t s l : FactStatus) :
    obstruction.expected h t s l = (h.or t).and (l.and s) := by
  cases s <;> cases l <;> rfl

@[legal_model] def dutyLiability : LegalModel
    (FactStatus → FactStatus → FactStatus → Consequence → FactStatus) :=
  securityBranch.reading.source.literalModel
    "同一履职事件的治安分支须有非罪结论，刑责分支须构成犯罪。"
    "仅判断第61条两条路径。"
    (fun base crime security q =>
      if q ∈ criminalBranch.expected then base.and crime
      else if q ∈ securityBranch.expected then base.and (crime.not.and security)
      else .negated)
    (supporting := [⟨criminalBranch.reading.source, .relatedProvision, "共同前提与刑责分支。"⟩])
    (externalFacts := ["阻碍或威胁所列人员依法履职", "构成犯罪", "应受治安处罚"])

theorem duty_branches (b c s : FactStatus) :
    dutyLiability.expected b c s .criminal = b.and c ∧
    dutyLiability.expected b c s .publicOrder = (b.and c.not).and s ∧
    ¬ (dutyLiability.expected b c s .criminal = .established ∧
       dutyLiability.expected b c s .publicOrder = .established) := by
  cases b <;> cases c <;> cases s <;> decide

/-- 仅对比文字条件，既不推定两行为同一，也不决定并罚。 -/
theorem different_security_tests (c d : FactStatus) :
    consequence.expected .established d .established c .publicOrder = .established ∧
    dutyLiability.expected .established c .established .publicOrder = c.not := by
  cases c <;> exact ⟨rfl, rfl⟩

/-! ## 第63条第1款。按所问处理事项分流，同一事件可有多个事项。 -/

@[legal_model, legal_non_action] inductive Channel where
  | water | basin | securityLaw
  deriving DecidableEq, Repr

@[legal_model] def waterRoute : LegalModel (List Channel) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_028", "2016-07-02"⟩ (.ordinary 63) "1"
    "除本法第五十九条的规定外，本章规定的行政处罚和行政措施，由县级以上人民政府水行政主管部门决定").literalModel
    "一般路径包括县级以上人民政府水行政主管部门。" "排除第59条，另受本款但书限制。"
    [.water]

@[legal_model] def waterMap : LegalModel.EnumerationMapping waterRoute :=
  waterRoute.mapSingleExplicit "除本法第五十九条的规定外，本章规定的行政处罚和行政措施，由县级以上人民政府水行政主管部门决定" [.water]

@[norm_projection] def waterProjection : LegalModel.EnumerationProjection waterRoute :=
  waterMap.statement .authority "县级以上人民政府水行政主管部门"
    (decode := waterMap.decodeExact "决定本章规定的行政处罚和行政措施（除本法第五十九条规定外）"
      "除本法第五十九条的规定外，本章规定的行政处罚和行政措施，由县级以上人民政府水行政主管部门决定")
    (prerequisites := ["除本法第五十九条规定外", "本章规定的行政处罚和行政措施"])
    (exceptions := ["本法第五十九条规定的情形"])

@[legal_model] def basinRoute : LegalModel (List Channel) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_028", "2016-07-02"⟩ (.ordinary 63) "1"
    "或者由流域管理机构按照国务院水行政主管部门规定的权限决定。").literalModel
    "流域管理机构受规定权限限制。" "承接前段同一事项和排除范围。"
    [.basin]

@[legal_model] def basinMap : LegalModel.EnumerationMapping basinRoute :=
  basinRoute.mapSingleExplicit "或者由流域管理机构按照国务院水行政主管部门规定的权限决定" [.basin]

@[norm_projection] def basinProjection : LegalModel.EnumerationProjection basinRoute :=
  basinMap.statement .authority "流域管理机构"
    (decode := basinMap.decodeExact "按照国务院水行政主管部门规定的权限决定本章规定的行政处罚和行政措施（除本法第五十九条规定外）"
      "或者由流域管理机构按照国务院水行政主管部门规定的权限决定")
    (prerequisites := ["除本法第五十九条规定外", "按照国务院水行政主管部门规定的权限"])
    (exceptions := ["本法第五十九条规定的情形"])

@[legal_model] def specialRoute : LegalModel (List Channel) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_028", "2016-07-02"⟩ (.ordinary 63) "1"
    "但是，本法第六十条、第六十一条规定的治安管理处罚的决定机关，按照治安管理处罚法的规定执行。").literalModel
    "两条中的治安管理处罚按治安管理处罚法确定决定机关。" "不指定具体治安决定机关。"
    [.securityLaw]

@[legal_model] def specialMap : LegalModel.EnumerationMapping specialRoute :=
  specialRoute.mapSingleExplicit "但是，本法第六十条、第六十一条规定的治安管理处罚的决定机关，按照治安管理处罚法的规定执行" [.securityLaw]

@[norm_projection] def specialProjection : LegalModel.EnumerationProjection specialRoute :=
  specialMap.statement .procedure "治安管理处罚的决定机关"
    (decode := specialMap.decodeExact "按照治安管理处罚法的规定执行（针对本法第六十条、第六十一条规定的治安管理处罚）"
      "但是，本法第六十条、第六十一条规定的治安管理处罚的决定机关，按照治安管理处罚法的规定执行")
    (prerequisites := ["本法第六十条、第六十一条规定的治安管理处罚"])

/-- general 只指本章其余行政处罚和行政措施。outside 包括民事、刑事责任。 -/
@[legal_model, legal_non_action] inductive Matter where
  | general | article59 | security60 | security61 | outside | pending
  deriving DecidableEq, Repr

attribute [legal_auxiliary "超出本条行政处罚和行政措施范围的输入"] Matter.outside
attribute [legal_auxiliary "事项归类尚无结论的证据状态"] Matter.pending

@[legal_model] def chapterMatters : LegalModel (List Matter) :=
  waterRoute.reading.source.literalModel
    "区分一般事项、第59条例外和但书所列两条的治安事项。"
    "一般事项扣除例外和但书，按具体处罚或措施分别查询。"
    [.general, .article59, .security60, .security61]
    (supporting := [⟨specialRoute.reading.source, .relatedProvision, "但书逐条限定治安处罚事项。"⟩])

@[legal_model] def chapterMatterMap : LegalModel.EnumerationMapping chapterMatters :=
  chapterMatters.mapEntries
    [("本章规定的行政处罚和行政措施", [.general]), ("本法第五十九条的规定", [.article59]),
     ("本法第六十条、第六十一条规定的治安管理处罚", [.security60, .security61])]

/-- 判断指定事项是否可走所问渠道，未定事项仍受已知机关资格限制。 -/
@[legal_model] def forum : LegalModel
    (Matter → FactStatus → FactStatus → Channel → FactStatus) :=
  waterRoute.reading.source.literalModel
    "先按事项排除第59条和治安但书，再分别查两种一般决定权限。"
    "仅核第63条指向，不要求两机关共同决定。"
    (fun matter waterQualified basinAuthorized channel =>
      let ordinary := match matter with
        | .general => FactStatus.established
        | .pending => .undetermined
        | _ => .negated
      if channel ∈ waterRoute.expected then ordinary.and waterQualified
      else if channel ∈ basinRoute.expected then ordinary.and basinAuthorized
      else if channel ∈ specialRoute.expected then
        match matter with
        | .security60 | .security61 => .established
        | .pending => .undetermined
        | _ => .negated
      else .negated)
    (supporting := [⟨basinRoute.reading.source, .relatedProvision, "流域决定权限。"⟩,
                    ⟨specialRoute.reading.source, .relatedProvision, "治安事项优先转致。"⟩])
    (externalFacts := ["事项归类", "县级以上人民政府水行政主管部门资格（含县级）",
      "流域管理机构在国务院水行政主管部门规定权限内"])

theorem ordinary_forum (w b : FactStatus) :
    forum.expected .general w b .water = w ∧ forum.expected .general w b .basin = b ∧
    forum.expected .general w b .securityLaw = .negated := by
  cases w <;> cases b <;> decide

theorem excluded_forum (w b : FactStatus) (q : Channel) :
    forum.expected .article59 w b q = .negated ∧
    forum.expected .outside w b q = .negated ∧
    forum.expected .pending w b q = FactStatus.undetermined.and
      (match q with | .water => w | .basin => b | .securityLaw => .established) := by
  cases q <;> exact ⟨rfl, rfl, rfl⟩

theorem security_priority (w b : FactStatus) (q : Channel) :
    forum.expected .security60 w b q = FactStatus.ofBool (decide (q = .securityLaw)) ∧
    forum.expected .security61 w b q = FactStatus.ofBool (decide (q = .securityLaw)) := by
  cases q <;> exact ⟨rfl, rfl⟩

/-- 两条分别给出治安转致状态。待定事项不能据此取得一般机关的治安决定权。 -/
theorem security_referrals (assetEvent staffEvent damage crime60 crime61 due60 due61 w b : FactStatus)
    (q : Channel) :
    let from60 := consequence.expected assetEvent damage due60 crime60 .publicOrder
    let from61 := dutyLiability.expected staffEvent crime61 due61 .publicOrder
    (from60.and (forum.expected .security60 w b q),
     from61.and (forum.expected .security61 w b q)) =
      if q = .securityLaw then (assetEvent.and due60, (staffEvent.and crime61.not).and due61)
      else (.negated, .negated) := by
  dsimp only
  rw [(security_priority w b q).1, (security_priority w b q).2,
      (consequences_exact assetEvent damage due60 crime60).2.2.2.2.1,
      (duty_branches staffEvent crime61 due61).2.1]
  cases q <;> simp [FactStatus.ofBool, FactStatus.and_negated, FactStatus.and_established]

/-- 同一事件中查拟处罚款能否由指定渠道决定。此处只查询已选择罚款的情形。 -/
@[legal_model] def proposedFine : LegalModel
    (Asset → Conduct → Nat → FactStatus → FactStatus → Channel → FactStatus) :=
  waterRoute.reading.source.literalModel
    "第60条罚款受一般决定权限和金额上限共同限制。"
    "只核条文所列权限和金额，不确认裁量适当性。"
    (fun a k fen w b q => (fineChoice.expected a k (some fen)).and (forum.expected .general w b q))
    (supporting := [⟨sanctions.reading.source, .relatedProvision, "处罚种类及上限。"⟩,
                    ⟨basinRoute.reading.source, .relatedProvision, "流域权限。"⟩,
                    ⟨specialRoute.reading.source, .relatedProvision, "但书仅指治安管理处罚。"⟩])
    (externalFacts := ["侵害对象及行为", "金额（分）", "机关资格及权限", "拟用渠道"])

theorem proposed_fine_status (a : Asset) (k : Conduct) (n : Nat) (w b : FactStatus) (q : Channel) :
    proposedFine.expected a k n w b q =
      if n ≤ 5000000 then
        (trigger.expected a k).and (match q with
          | .water => w
          | .basin => b
          | .securityLaw => .negated)
      else .negated := by
  change (fineChoice.expected a k (some n)).and (forum.expected .general w b q) = _
  simp only [(fine_cutoff a k n).2, show n < 5000001 ↔ n ≤ 5000000 by omega]
  split
  · obtain ⟨hw, hb, hs⟩ := ordinary_forum w b
    cases q <;> simp only [hw, hb, hs]
  · rfl

theorem basin_fine_iff (a : Asset) (k : Conduct) (n : Nat) (w b : FactStatus) :
    proposedFine.expected a k n w b .basin = .established ↔
      trigger.expected a k = .established ∧ n ≤ 5000000 ∧ b = .established := by
  rw [proposed_fine_status]
  by_cases h : n ≤ 5000000 <;> simp [h, FactStatus.and_eq_established_iff]

example :
    let request := proposedFine.expected .reserveMaterial (.known .occupy) 5000000
    request .established .undetermined .water = .established ∧
    request .established .undetermined .basin = .undetermined ∧
    request .established .established .securityLaw = .negated ∧
    request .negated .established .basin = .established := by decide

example :
    let event := obstruction.expected .negated .established .established .established
    dutyLiability.expected event .undetermined .established .publicOrder = .undetermined ∧
    dutyLiability.expected event .negated .established .publicOrder = .established ∧
    dutyLiability.expected event .established .established .publicOrder = .negated ∧
    obstruction.expected .established .negated .established .negated = .negated := by decide

end CnLaw.Semantics.FloodControl.Enforcement
