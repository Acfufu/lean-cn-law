import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.FixedFine

/-!
# 中华人民共和国消防法第27、66、70条 电器产品、燃气用具的限改与停用
2021-04-29 第二次修正并施行。https://yjglj.gz.gov.cn/zwgk/zcfgk/yjgl/flfg/content/post_11081988.html
-/

namespace CnLaw.Semantics.FireProtection.ApplianceOrders
open CnLaw CnLaw.Organization CnLaw.Semantics.FixedFine

@[legal_model] def product : LegalModel
    (FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 27) "1"
         "电器产品、燃气用具的产品标准，应当符合消防安全的要求。"
     methods := [.literal]
     conclusion := "产品标准不符合消防安全要求独立构成第一款不合规。"
     scopeNote := "仅对电器产品、燃气用具的产品标准作判断。"
     externalFacts := ["产品标准是否符合消防安全要求。"] },
   fun meets => meets.not⟩

@[legal_model] def operation : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 27) "2"
         "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测，必须符合消防技术标准和管理规定。"
     methods := [.literal]
     conclusion := "适用作业必须同时符合消防技术标准和管理规定，缺一即不合规。"
     scopeNote := "逐项查询安装、使用或其线路管路设计、敷设、维护保养、检测。"
     externalFacts := ["是否属于列举作业、两类要求各自的符合性。"] },
   fun listed technical management => listed.and (technical.and management).not⟩

/-- 同一项作业在初次检查的事实与其后限期改正的证据。 -/
@[legal_model] structure Inspection where
  listed : FactStatus
  technical : FactStatus
  management : FactStatus
  ordered : FactStatus
  deadline : Option Nat
  now : Nat
  corrected : FactStatus

/-- 同一时间轴上的最后允许时点和核查时点。期限不明时保留待核。 -/
@[legal_model] def late (due : Option Nat) (now : Nat) : FactStatus :=
  match due with
  | none => .undetermined
  | some last => .ofBool (decide (last < now))

@[legal_model] def sanction : LegalModel
    (Inspection → Bool → Nat → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 66) "1"
         "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测不符合消防技术标准和管理规定的，责令限期改正；逾期不改正的，责令停止使用，可以并处一千元以上五千元以下罚款。"
     methods := [.literal, .systematic]
     supporting := [⟨operation.reading.source, .relatedProvision, "承接第二十七条第二款的作业要求。"⟩]
     conclusion := "作业违规须限改，限改逾期未改须停用，可并罚一千至五千元。"
     scopeNote := "三列依次查限改、停用与第二阶段方案。零分指不并罚。"
     externalFacts := ["同一作业、已下限改令、最后期限与核查时点、到期改正情况及拟案。"] },
   fun f stop fineFen =>
     let breach := operation.expected f.listed f.technical f.management
     let halt := breach.and (f.ordered.and ((late f.deadline f.now).and f.corrected.not))
     (breach, halt, halt.and (.ofBool (stop && accepts (.band true 1000 5000) fineFen)))⟩

/-- 已识别的一项决定的类别。类别未查清时不得用 other 代替。 -/
@[legal_model, legal_non_action] inductive OrderKind where
  | construction | use | business | other
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已确认不属第七十条第二、三款列举的三类决定，仅作范围外对照"] OrderKind.other

/-- 第二款与第三款列举顺序不同，报告与执行核对同一组决定。 -/
@[legal_model] def stopOrders : LegalModel (List OrderKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "2"
    "被责令停止施工、停止使用、停产停业的，应当在整改后向作出决定的部门或者机构报告，经检查合格，方可恢复施工、使用、生产、经营。").literalModel
    "停止施工、停止使用和停产停业均属本款明列的决定。"
    "仅确定决定种类，不推定已作出决定或已经履行。" [.construction, .use, .business]

@[legal_model] def stopOrdersMap : LegalModel.EnumerationMapping stopOrders :=
  { entries := [("停止施工", [.construction]), ("停止使用", [.use]), ("停产停业", [.business])] }

@[legal_model] def covered (kind : OrderKind) : FactStatus :=
  .ofBool (decide (kind ∈ stopOrders.expected))

@[legal_model] def referral : LegalModel
    (OrderKind → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "4"
         "责令停产停业，对经济和社会生活影响较大的，由住房和城乡建设主管部门或者应急管理部门报请本级人民政府依法决定。"
     methods := [.literal]
     conclusion := "停产停业且对经济和社会生活影响较大，由住建或应急管理部门报请本级政府依法决定。"
     scopeNote := "仅判断特别报请程序的触发，停止使用不等于停产停业。"
     externalFacts := ["拟作决定类别与影响程度。"] },
   fun kind impact => if kind = .business then impact else .negated⟩

@[legal_model] def competence : LegalModel
    (FactStatus → FactStatus → OrderKind → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "1"
         "本法规定的行政处罚，除应当由公安机关依照《中华人民共和国治安管理处罚法》的有关规定决定的外，由住房和城乡建设主管部门、消防救援机构按照各自职权决定。"
     methods := [.literal, .systematic]
     supporting := [⟨referral.reading.source, .relatedProvision, "第四款特别决定程序优先。"⟩]
     conclusion := "公安机关依法决定的除外，住建或消防救援按职权决定，另扣除政府决定的特别情形。"
     scopeNote := "查本法行政处罚中某一住建部门或消防救援机构能否直接决定。"
     externalFacts := ["公安例外、该机关职权、决定类别及影响。"] },
   fun police empowered kind impact => police.not.and (empowered.and (referral.expected kind impact).not)⟩

@[legal_model] def reopening : LegalModel
    (OrderKind → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "2"
         "被责令停止施工、停止使用、停产停业的，应当在整改后向作出决定的部门或者机构报告，经检查合格，方可恢复施工、使用、生产、经营。"
     methods := [.literal]
     conclusion := "三类决定下整改后须向原决定机关报告，恢复还须经检查合格。"
     scopeNote := "首列为报告义务触发，次列为本款恢复程序条件齐备。"
     externalFacts := ["实际决定、整改、整改后向原决定机关报告、随后检查合格。"] },
   fun kind fixed reported passed =>
     let duty := (covered kind).and fixed
     (duty, (duty.and reported).and passed)⟩

@[legal_model] def execution : LegalModel
    (OrderKind → Option Nat → Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "3"
         "当事人逾期不执行停产停业、停止使用、停止施工决定的，由作出决定的部门或者机构强制执行。"
     methods := [.literal]
     conclusion := "三类决定逾期未执行，由作出决定的部门或者机构强制执行。"
     scopeNote := "另查执行期限和履行事实，不借用限改期限。"
     externalFacts := ["实际决定、执行最后时点、核查时点、是否执行、拟执行机关是否原决定机关。"] },
   fun kind due now obeyed issuer => ((covered kind).and ((late due now).and obeyed.not)).and issuer⟩

theorem product_breach (p : FactStatus) :
    product.expected p = (match p with
      | .established => .negated
      | .negated => .established
      | .undetermined => .undetermined) := by
  cases p <;> decide

theorem operation_breach (a t m : FactStatus) :
    operation.expected a t m = a.and (t.not.or m.not) := by
  cases t <;> cases m <;> rfl

theorem overdue (due : Option Nat) (now : Nat) :
    late due now = (match due with
      | none => .undetermined
      | some last => if now ≤ last then .negated else .established) := by
  cases due with
  | none => rfl
  | some last =>
    by_cases h : now ≤ last
    · simp [late, FactStatus.ofBool, h, Nat.not_lt.mpr h]
    · simp [late, FactStatus.ofBool, h, Nat.lt_of_not_ge h]

/-- 从作业证据直接检验两阶段命令和任意整分方案。 -/
theorem order_and_fine (f : Inspection) (stop : Bool) (fineFen : Nat) :
    sanction.expected f stop fineFen =
      let breach := f.listed.and (f.technical.not.or f.management.not)
      let halt := breach.and (f.ordered.and ((late f.deadline f.now).and f.corrected.not))
      (breach, halt, if stop = true ∧ (fineFen = 0 ∨ 100000 ≤ fineFen ∧ fineFen ≤ 500000)
        then halt else .negated) := by
  have h : (stop && accepts (.band true 1000 5000) fineFen) = true ↔
      stop = true ∧ (fineFen = 0 ∨ 100000 ≤ fineFen ∧ fineFen ≤ 500000) := by
    simp [accepts_band]
  simp only [sanction, operation_breach]
  by_cases ok : stop = true ∧ (fineFen = 0 ∨ 100000 ≤ fineFen ∧ fineFen ≤ 500000)
  · rw [h.mpr ok]
    simp [ok, FactStatus.ofBool, FactStatus.and_established]
  · have bad := Bool.eq_false_iff.mpr (mt h.mp ok)
    simp [bad, ok, FactStatus.ofBool, FactStatus.and_negated]

theorem stop_iff (f : Inspection) (s : Bool) (n : Nat) :
    (sanction.expected f s n).2.1 = .established ↔
      f.listed = .established ∧ (f.technical = .negated ∨ f.management = .negated) ∧
      f.ordered = .established ∧ (∃ d, f.deadline = some d ∧ d < f.now) ∧
      f.corrected = .negated := by
  rw [order_and_fine]
  cases f.deadline <;>
    simp [late, FactStatus.ofBool, FactStatus.and_eq_established_iff,
      FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff, and_assoc] <;>
    split <;> simp_all

theorem referral_only_business (k : OrderKind) (i : FactStatus) :
    referral.expected k i = (match k with
      | .business => i
      | _ => .negated) := by
  cases k <;> cases i <;> decide

theorem direct_decision (p a : FactStatus) (k : OrderKind) (i : FactStatus) :
    competence.expected p a k i =
      if k = .business then (p.not.and a).and i.not else p.not.and a := by
  cases k <;> cases p <;> cases a <;> cases i <;> rfl

theorem restore_conditions (k : OrderKind) (f r c : FactStatus) :
    reopening.expected k f r c =
      if k = .other then (.negated, .negated) else (f, f.and (r.and c)) := by
  cases k <;> cases f <;> cases r <;> cases c <;> rfl

theorem enforcement_conditions (k : OrderKind) (due : Option Nat) (now : Nat)
    (obeyed issuer : FactStatus) :
    execution.expected k due now obeyed issuer =
      if k = .other then .negated else (late due now).and (obeyed.not.and issuer) := by
  simp only [execution]
  cases k <;> cases late due now <;> cases obeyed <;> cases issuer <;> rfl

/-- 停止使用可直接按职权决定，即使影响较大也不走停产停业特别程序。 -/
theorem use_decision (impact : FactStatus) :
    competence.expected .negated .established .use impact = .established ∧
    referral.expected .use impact = .negated := by
  exact ⟨rfl, rfl⟩

example :
    product.expected .negated = .established ∧
    sanction.expected ⟨.established, .established, .established, .established, some 5, 6,
      .negated⟩ true 100000 = (.negated, .negated, .negated) := by decide

example :
    let f : Inspection := ⟨.established, .undetermined, .negated, .established, some 5, 6, .negated⟩
    sanction.expected { f with now := 5 } true 0 = (.established, .negated, .negated) ∧
    sanction.expected { f with deadline := none } true 99999 =
      (.established, .undetermined, .negated) ∧
    sanction.expected { f with ordered := .negated } true 0 =
      (.established, .negated, .negated) ∧
    sanction.expected { f with ordered := .undetermined } true 0 =
      (.established, .undetermined, .undetermined) ∧
    sanction.expected { f with corrected := .undetermined } true 0 =
      (.established, .undetermined, .undetermined) ∧
    sanction.expected { f with corrected := .established } true 0 =
      (.established, .negated, .negated) ∧
    sanction.expected f true 0 = (.established, .established, .established) ∧
    sanction.expected f false 100000 = (.established, .established, .negated) ∧
    sanction.expected f true 99999 = (.established, .established, .negated) ∧
    sanction.expected f true 100000 = (.established, .established, .established) ∧
    sanction.expected f true 500000 = (.established, .established, .established) ∧
    sanction.expected f true 500001 = (.established, .established, .negated) := by decide

example :
    reopening.expected .use .established .undetermined .established =
      (.established, .undetermined) ∧
    reopening.expected .use .established .established .negated = (.established, .negated) ∧
    reopening.expected .construction .undetermined .established .established =
      (.undetermined, .undetermined) ∧
    reopening.expected .other .established .established .established = (.negated, .negated) ∧
    execution.expected .business none 10 .negated .established = .undetermined ∧
    execution.expected .use (some 9) 6 .negated .established = .negated ∧
    execution.expected .use (some 9) 10 .established .established = .negated := by decide

example :
    competence.expected .established .established .use .negated = .negated ∧
    competence.expected .negated .established .business .established = .negated ∧
    competence.expected .negated .established .business .undetermined = .undetermined ∧
    reopening.expected .use .established .established .undetermined =
      (.established, .undetermined) ∧
    reopening.expected .use .established .negated .established = (.established, .negated) ∧
    reopening.expected .use .established .established .established = (.established, .established) ∧
    execution.expected .use (some 9) 9 .negated .established = .negated ∧
    execution.expected .use (some 9) 10 .negated .established = .established ∧
    execution.expected .use (some 9) 10 .negated .negated = .negated := by decide

/-! 全国语料中的主体补语只用于比对抽取字段，不能限定实体适用范围。 -/
@[legal_model, legal_non_action] inductive Clause where
  | product | operation | sanction | competence | reopening | execution | referral
  deriving DecidableEq, Repr

@[legal_model] def r27p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 27) "1"
    "电器产品、燃气用具的产品标准，应当符合消防安全的要求。").literalModel
    "产品标准不符合消防安全要求独立构成第一款不合规。"
    "核对第27条第1款的抽取记录，实体判断见 product。" [.product]

@[legal_model] def r27p1Map : LegalModel.EnumerationMapping r27p1 :=
  r27p1.mapSingle "电器产品、燃气用具的产品标准，应当符合消防安全的要求。"

@[norm_projection] def r27p1Projection : LegalModel.EnumerationProjection r27p1 :=
  r27p1Map.statement .duty "电器产品、燃气用具的生产者"
    (decode := r27p1Map.decodeExact "产品标准应当符合消防安全的要求"
      "电器产品、燃气用具的产品标准，应当符合消防安全的要求。")

@[legal_model] def r27p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 27) "2"
    "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测，必须符合消防技术标准和管理规定。").literalModel
    "适用作业必须同时符合消防技术标准和管理规定，缺一即不合规。"
    "核对第27条第2款的抽取记录，实体判断见 operation。" [.operation]

@[legal_model] def r27p2Map : LegalModel.EnumerationMapping r27p2 :=
  r27p2.mapSingle "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测，必须符合消防技术标准和管理规定。"

@[norm_projection] def r27p2Projection : LegalModel.EnumerationProjection r27p2 :=
  r27p2Map.statement .duty "电器产品、燃气用具的安装、使用单位及线路、管路的设计、敷设、维护保养、检测单位"
    (decode := r27p2Map.decodeExact "必须符合消防技术标准和管理规定"
      "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测，必须符合消防技术标准和管理规定。")

@[legal_model] def r66p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 66) "1"
    "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测不符合消防技术标准和管理规定的，责令限期改正；逾期不改正的，责令停止使用，可以并处一千元以上五千元以下罚款。").literalModel
    "作业违规须限改，限改逾期未改须停用，可并罚一千至五千元。"
    "核对第66条第1款的抽取记录，实体判断见 sanction。" [.sanction]

@[legal_model] def r66p1Map : LegalModel.EnumerationMapping r66p1 :=
  r66p1.mapSingle "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测不符合消防技术标准和管理规定的，责令限期改正；逾期不改正的，责令停止使用，可以并处一千元以上五千元以下罚款。"

@[norm_projection] def r66p1Projection : LegalModel.EnumerationProjection r66p1 :=
  r66p1Map.statement .penalty "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测不符合消防技术标准和管理规定的单位或个人"
    (decode := r66p1Map.decodeExact "责令限期改正；逾期不改正的，责令停止使用，可以并处一千元以上五千元以下罚款"
      "电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测不符合消防技术标准和管理规定的，责令限期改正；逾期不改正的，责令停止使用，可以并处一千元以上五千元以下罚款。")
    (prerequisites := ["电器产品、燃气用具的安装、使用及其线路、管路的设计、敷设、维护保养、检测不符合消防技术标准和管理规定"])
    (proceduralTiming := some "逾期不改正的")
    (quantityConstraint := some "一千元以上五千元以下罚款")

@[legal_model] def r70p1 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "1"
    "本法规定的行政处罚，除应当由公安机关依照《中华人民共和国治安管理处罚法》的有关规定决定的外，由住房和城乡建设主管部门、消防救援机构按照各自职权决定。").literalModel
    "公安机关依法决定的除外，住建或消防救援按职权决定，另扣除政府决定的特别情形。"
    "核对第70条第1款的抽取记录，实体判断见 competence。" [.competence]

@[legal_model] def r70p1Map : LegalModel.EnumerationMapping r70p1 :=
  r70p1.mapSingle "本法规定的行政处罚，除应当由公安机关依照《中华人民共和国治安管理处罚法》的有关规定决定的外，由住房和城乡建设主管部门、消防救援机构按照各自职权决定。"

@[norm_projection] def r70p1Projection : LegalModel.EnumerationProjection r70p1 :=
  r70p1Map.statement .authority "住房和城乡建设主管部门、消防救援机构"
    (decode := r70p1Map.decodeExact "按照各自职权决定本法规定的行政处罚"
      "本法规定的行政处罚，除应当由公安机关依照《中华人民共和国治安管理处罚法》的有关规定决定的外，由住房和城乡建设主管部门、消防救援机构按照各自职权决定。")
    (prerequisites := ["除应当由公安机关依照《中华人民共和国治安管理处罚法》的有关规定决定的外"])
    (exceptions := ["应当由公安机关依照《中华人民共和国治安管理处罚法》的有关规定决定的"])

@[legal_model] def r70p2 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "2"
    "被责令停止施工、停止使用、停产停业的，应当在整改后向作出决定的部门或者机构报告，经检查合格，方可恢复施工、使用、生产、经营。").literalModel
    "三类决定下整改后须向原决定机关报告，恢复还须经检查合格。"
    "核对第70条第2款的抽取记录，实体判断见 reopening。" [.reopening]

@[legal_model] def r70p2Map : LegalModel.EnumerationMapping r70p2 :=
  r70p2.mapSingle "被责令停止施工、停止使用、停产停业的，应当在整改后向作出决定的部门或者机构报告，经检查合格，方可恢复施工、使用、生产、经营。"

@[norm_projection] def r70p2Projection : LegalModel.EnumerationProjection r70p2 :=
  r70p2Map.statement .procedure "被责令停止施工、停止使用、停产停业的当事人"
    (decode := r70p2Map.decodeExact "应当在整改后向作出决定的部门或者机构报告，经检查合格，方可恢复施工、使用、生产、经营"
      "被责令停止施工、停止使用、停产停业的，应当在整改后向作出决定的部门或者机构报告，经检查合格，方可恢复施工、使用、生产、经营。")
    (prerequisites := ["被责令停止施工、停止使用、停产停业"])
    (proceduralTiming := some "整改后")

@[legal_model] def r70p3 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "3"
    "当事人逾期不执行停产停业、停止使用、停止施工决定的，由作出决定的部门或者机构强制执行。").literalModel
    "三类决定逾期未执行，由作出决定的部门或者机构强制执行。"
    "核对第70条第3款的抽取记录，实体判断见 execution。" [.execution]

@[legal_model] def r70p3Map : LegalModel.EnumerationMapping r70p3 :=
  r70p3.mapSingle "当事人逾期不执行停产停业、停止使用、停止施工决定的，由作出决定的部门或者机构强制执行。"

@[norm_projection] def r70p3Projection : LegalModel.EnumerationProjection r70p3 :=
  r70p3Map.statement .authority "作出决定的部门或者机构"
    (decode := r70p3Map.decodeExact "强制执行"
      "当事人逾期不执行停产停业、停止使用、停止施工决定的，由作出决定的部门或者机构强制执行。")
    (prerequisites := ["当事人逾期不执行停产停业、停止使用、停止施工决定"])
    (proceduralTiming := some "逾期")

@[legal_model] def r70p4 : LegalModel (List Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_034", "2021-04-29"⟩ (.ordinary 70) "4"
    "责令停产停业，对经济和社会生活影响较大的，由住房和城乡建设主管部门或者应急管理部门报请本级人民政府依法决定。").literalModel
    "停产停业且对经济和社会生活影响较大，由住建或应急管理部门报请本级政府依法决定。"
    "核对第70条第4款的抽取记录，实体判断见 referral。" [.referral]

@[legal_model] def r70p4Map : LegalModel.EnumerationMapping r70p4 :=
  r70p4.mapSingle "责令停产停业，对经济和社会生活影响较大的，由住房和城乡建设主管部门或者应急管理部门报请本级人民政府依法决定。"

@[norm_projection] def r70p4Projection : LegalModel.EnumerationProjection r70p4 :=
  r70p4Map.statement .procedure "住房和城乡建设主管部门或者应急管理部门"
    (decode := r70p4Map.decodeExact "报请本级人民政府依法决定"
      "责令停产停业，对经济和社会生活影响较大的，由住房和城乡建设主管部门或者应急管理部门报请本级人民政府依法决定。")
    (prerequisites := ["责令停产停业，对经济和社会生活影响较大"])

end CnLaw.Semantics.FireProtection.ApplianceOrders
