import CnLaw.Semantics.Constitutional.NationalDefense.Compensation
import CnLaw.Semantics.Constitution.GeneralPrinciples.StateOrgans

/-!
# 《中华人民共和国国防法》供应、资产管理与动员准备
2020-12-26 修订，2021-01-01 施行。https://xzca.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_b0172c706da44ac1a2b19ab25fb13a90.html

第38、54条对照科研生产和采购，第41、49条查管理和储备，第50、56条查动员与协助。
每次只核同一主体、事项与时点。事实冲突未解决时输入未定。适用范围未确认时，
不就个案履行给出肯定或否定。欠缺一项与已构成违法、应受处罚分开。
-/

namespace CnLaw.Semantics.NationalDefense.Readiness
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority

@[legal_auxiliary "对三值结果统一施加已核定的范围限制"]
private def scopedResult (s v : FactStatus) : FactStatus :=
  if s = .established then v else .undetermined

@[legal_auxiliary "范围限制的三值成立条件"]
private theorem scoped_ok (s v : FactStatus) :
    scopedResult s v = .established ↔ s = .established ∧ v = .established := by
  cases s <;> simp [scopedResult]

@[legal_auxiliary "三值析取的成立条件"]
private theorem either_ok (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "对给定列表逐项取三值析取"]
private def anyOf {α : Type} (xs : List α) (f : α → FactStatus) :=
  (xs.map f).foldr FactStatus.or .negated

/-- 组织和个人分别可以成为任务承担者。 -/
@[legal_model, legal_non_action] inductive Contractor where
  | organization | individual
  deriving DecidableEq

@[legal_model] def contractors : LegalModel (List Contractor) :=
  ⟨{ source := defenseFamily.source .revised2020 38 "3" "组织和个人"
     methods := [.literal]
     conclusion := "组织和个人分别可以成为任务承担者。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.organization, .individual]⟩

@[legal_model] def contractorsMapping : LegalModel.EnumerationMapping contractors :=
  { entries := [("组织", [.organization]),
                ("个人", [.individual])] }

/-- 第一项是任务条件，第二项是四项要求是否全部履行。 -/
@[legal_model] def performance : LegalModel
    (FactStatus → (Contractor → FactStatus) → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := defenseFamily.source .revised2020 38 "3"
       "承担国防科研生产任务和接受军事采购的组织和个人应当保守秘密，及时高效完成任务，保证质量，提供相应的服务保障。"
     supporting := [⟨defenseFamily.source .revised2020 54 "1"
       "企业事业组织和个人承担国防科研生产任务或者接受军事采购，应当按照要求提供符合质量标准的武器装备或者物资、工程、服务。",
       .relatedProvision, "对照质量规定明示的择一条件，不移植其主体范围。"⟩]
     methods := [.literal, .systematic]
     conclusion := "比较分列两类承担者和要求同一主体兼具两种任务的读法。进入范围后，各项要求累计。"
     assumptions := ["择一参数成立表示分列两类，否定表示要求兼具，未定时保留两者共同结论。"]
     scopeNote := "兼具是待核对照假设，不据此免除单项承担者的义务。"
     externalFacts := ["主体、科研生产、接受采购、保密、及时高效完成、质量和相应服务保障。"] },
   fun separate who research purchase secret timely quality service =>
     let task := (research.and purchase).or (separate.and (research.or purchase))
     (task, scopedResult ((anyOf contractors.expected who).and task)
       (FactStatus.all [secret, timely, quality, service]))⟩

theorem defense_task_readings (s r p : FactStatus) (w : Contractor → FactStatus)
    (c t q b : FactStatus) :
    (performance.expected s w r p c t q b).1 = .established ↔
      (r = .established ∧ p = .established) ∨
        (s = .established ∧ (r = .established ∨ p = .established)) := by
  simp [performance, either_ok, FactStatus.and_eq_established_iff]

theorem defense_performance_bundle (s r p : FactStatus) (w : Contractor → FactStatus)
    (c t q b : FactStatus) :
    (performance.expected s w r p c t q b).2 = .established ↔
      ((w .organization = .established ∨ w .individual = .established) ∧
        (performance.expected s w r p c t q b).1 = .established) ∧
      c = .established ∧ t = .established ∧ q = .established ∧ b = .established := by
  simp [performance, scoped_ok, contractors, anyOf, either_ok, FactStatus.all,
    FactStatus.and_eq_established_iff]


/-- 按管理机构、占有单位、使用单位分别核实职责。 -/
@[legal_model, legal_non_action] inductive Custodian where
  | manager | holder | user
  deriving DecidableEq

@[legal_model] def custodians : LegalModel (List Custodian) :=
  ⟨{ source := defenseFamily.source .revised2020 41 "2" "管理机构和占有、使用单位"
     methods := [.literal]
     conclusion := "按管理机构、占有单位、使用单位分别核实职责。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.manager, .holder, .user]⟩

@[legal_model] def custodiansMapping : LegalModel.EnumerationMapping custodians :=
  { entries := [("管理机构", [.manager]),
                ("占有", [.holder]),
                ("使用单位", [.user])] }

@[legal_model] def stewardship : LegalModel
    (FactStatus → (Custodian → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := defenseFamily.source .revised2020 41 "2"
       "国防资产的管理机构和占有、使用单位，应当依法管理国防资产，充分发挥国防资产的效能。"
     methods := [.literal]
     conclusion := "同一资产上具任一所列身份，须同时满足依法管理和充分发挥效能。"
     scopeNote := "不据管理职责推出处分权。"
     externalFacts := ["国防资产属性、各项身份、管理合法性和效能发挥情况。"] },
   fun asset role lawful effective =>
     scopedResult (asset.and (anyOf custodians.expected role)) (lawful.and effective)⟩

theorem defense_stewardship_iff (a l e : FactStatus) (w : Custodian → FactStatus) :
    stewardship.expected a w l e = .established ↔
      (a = .established ∧ (w .manager = .established ∨ w .holder = .established ∨
        w .user = .established)) ∧ l = .established ∧ e = .established := by
  simp [stewardship, custodians, anyOf, scoped_ok, FactStatus.and_eq_established_iff, either_ok]

theorem defense_asset_unconfirmed (a l e : FactStatus) (w : Custodian → FactStatus)
    (h : a ≠ .established) :
    stewardship.expected a w l e = .undetermined := by
  simp [stewardship, scopedResult, FactStatus.and_eq_established_iff, h]

/-- 逐项检验储备规模、储存、调用和更换四项标准。 -/
@[legal_model, legal_non_action] inductive ReserveCriterion where
  | scale | safety | access | rotation
  deriving DecidableEq

@[legal_model] def reserveCriteria : LegalModel (List ReserveCriterion) :=
  ⟨{ source := defenseFamily.source .revised2020 49 "1" "规模适度、储存安全、调用方便、定期更换"
     methods := [.literal]
     conclusion := "逐项检验储备规模、储存、调用和更换四项标准。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.scale, .safety, .access, .rotation]⟩

@[legal_model] def reserveCriteriaMapping : LegalModel.EnumerationMapping reserveCriteria :=
  { entries := [("规模适度", [.scale]),
                ("储存安全", [.safety]),
                ("调用方便", [.access]),
                ("定期更换", [.rotation])] }

@[legal_model] def stock : LegalModel
    (FactStatus → (ReserveCriterion → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := defenseFamily.source .revised2020 49 "1"
       "战略物资储备应当规模适度、储存安全、调用方便、定期更换，保障战时的需要。"
     methods := [.literal]
     conclusion := "先查四项明列要求，再合并核查战时需要是否得到保障。"
     scopeNote := "不从四项合格自动推定达到保障目的，不设置统一更换周期。"
     externalFacts := ["战略物资储备属性、各项达标情况及战时保障评价。"] },
   fun reserve meets wartime =>
     let checks := FactStatus.all (reserveCriteria.expected.map meets)
     (scopedResult reserve checks, scopedResult reserve (checks.and wartime))⟩

theorem defense_stock_criteria_result (r t : FactStatus) (f : ReserveCriterion → FactStatus) :
    (stock.expected r f t).1 =
      if r = .established then FactStatus.all [f .scale, f .safety, f .access, f .rotation]
      else .undetermined := rfl

theorem defense_stock_criteria_iff (r t : FactStatus) (f : ReserveCriterion → FactStatus) :
    (stock.expected r f t).1 = .established ↔
      r = .established ∧ f .scale = .established ∧ f .safety = .established ∧
        f .access = .established ∧ f .rotation = .established := by
  simp [stock, reserveCriteria, scoped_ok, FactStatus.all, FactStatus.and_eq_established_iff]

theorem defense_stock_wartime_independent (r t u : FactStatus) (f : ReserveCriterion → FactStatus) :
    (stock.expected r f t).1 = (stock.expected r f u).1 := by
  rw [defense_stock_criteria_result, defense_stock_criteria_result]

theorem defense_stock_conditions (r t : FactStatus) (f : ReserveCriterion → FactStatus) :
    (stock.expected r f t).2 = .established ↔
      r = .established ∧ (f .scale = .established ∧ f .safety = .established ∧
        f .access = .established ∧ f .rotation = .established) ∧ t = .established := by
  simp [stock, reserveCriteria, scoped_ok, FactStatus.all, FactStatus.and_eq_established_iff]

theorem defense_stock_purpose (f : ReserveCriterion → FactStatus)
    (h : (stock.expected .established f .undetermined).1 = .established) :
    (stock.expected .established f .undetermined).2 = .undetermined := by
  change FactStatus.all (reserveCriteria.expected.map f) = .established at h
  simp [stock, h, scopedResult, FactStatus.established_and]

theorem defense_stock_purpose_of_criteria (f : ReserveCriterion → FactStatus)
    (hs : f .scale = .established) (hh : f .safety = .established)
    (ha : f .access = .established) (hr : f .rotation = .established) :
    (stock.expected .established f .undetermined).2 = .undetermined := by
  exact defense_stock_purpose f
    ((defense_stock_criteria_iff .established .undetermined f).mpr ⟨rfl, hs, hh, ha, hr⟩)

-- 若保留综合评价却把第一项恒置待核，此例会得到（待核，待核），违反四项肯定充要条件。
example : stock.expected .established (fun _ => .established) .undetermined =
    (.established, .undetermined) := rfl

/-- 准备和令后任务适用同一组主体。 -/
@[legal_model, legal_non_action] inductive Participant where
  | organ | forces | party | group | institution | social | other | citizen
  deriving DecidableEq

@[legal_model] def participants : LegalModel (List Participant) :=
  ⟨{ source := defenseFamily.source .revised2020 50 "2" "一切国家机关和武装力量、各政党和各人民团体、企业事业组织、社会组织、其他组织和公民"
     methods := [.literal]
     conclusion := "准备和令后任务适用同一组主体。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.organ, .forces, .party, .group, .institution, .social, .other, .citizen]⟩

@[legal_model] def participantsMapping : LegalModel.EnumerationMapping participants :=
  { entries := [("国家机关", [.organ]),
                ("武装力量", [.forces]),
                ("政党", [.party]),
                ("人民团体", [.group]),
                ("企业事业组织", [.institution]),
                ("社会组织", [.social]),
                ("其他组织", [.other]),
                ("公民", [.citizen])] }

@[legal_model, legal_organization_use] def participantRefs : OrganizationReferences participantsMapping :=
  ⟨fun
    | .forces => some (.organizationType Constitution.StateInstitutions.armedForcesType)
    | _ => none⟩

example : participantRefs.referent .forces =
    some (.organizationType Constitution.StateInstitutions.armedForcesType) := rfl

/-- 逐一核定主体所属类别。两项输出分别查准备未完成、令后规定任务未完成。 -/
@[legal_model] def mobilization : LegalModel
    (Participant → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := defenseFamily.source .revised2020 50 "2"
       "一切国家机关和武装力量、各政党和各人民团体、企业事业组织、社会组织、其他组织和公民，都必须依照法律规定完成国防动员准备工作；在国家发布动员令后，必须完成规定的国防动员任务。"
     methods := [.literal]
     conclusion := "发布动员令的时间限制只修饰后段。具体任务须核定系该主体的规定任务。"
     scopeNote := "仅查未完成状态，不判断是否逾期，也不由动员决定推定已经发布命令。"
     externalFacts := ["候选类别及归属、依法完成准备、已处国家发布相应动员令后、任务归属、任务完成。"] },
   fun kind memberOf prepared afterOrder prescribed finished =>
     let scope := memberOf.and (.ofBool (participants.expected.contains kind))
     (scopedResult scope prepared.not,
      scopedResult scope (afterOrder.and (prescribed.and finished.not)))⟩

theorem mobilization_preparation_independent (k : Participant) (p a d f : FactStatus) :
    (mobilization.expected k .established p a d f).1 = .established ↔ p = .negated := by
  have hp : p.not = .established ↔ p = .negated := by cases p <;> decide
  cases k <;> exact hp

theorem mobilization_outstanding_task (k : Participant) (s p a d f : FactStatus) :
    (mobilization.expected k s p a d f).2 = .established ↔
      s = .established ∧ a = .established ∧ d = .established ∧ f = .negated := by
  have hk : FactStatus.ofBool (participants.expected.contains k) = .established := by
    cases k <;> rfl
  have hn : f.not = .established ↔ f = .negated := by cases f <;> decide
  simp only [mobilization, hk, scoped_ok, FactStatus.and_established, FactStatus.and_eq_established_iff, hn]

theorem mobilization_scope_pending (k : Participant) (s p a d f : FactStatus)
    (h : s ≠ .established) :
    mobilization.expected k s p a d f = (.undetermined, .undetermined) := by
  simp [mobilization, scopedResult, FactStatus.and_eq_established_iff, h]

example (p : FactStatus) :
    mobilization.expected .citizen .established p .undetermined .established .negated =
      (p.not, .undetermined) := rfl

/-- 本款分别列企业事业组织和个人。 -/
@[legal_model, legal_non_action] inductive Supplier where
  | institution | individual
  deriving DecidableEq

@[legal_model] def suppliers : LegalModel (List Supplier) :=
  ⟨{ source := defenseFamily.source .revised2020 54 "1" "企业事业组织和个人"
     methods := [.literal]
     conclusion := "本款分别列企业事业组织和个人。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.institution, .individual]⟩

@[legal_model] def suppliersMapping : LegalModel.EnumerationMapping suppliers :=
  { entries := [("企业事业组织", [.institution]),
                ("个人", [.individual])] }


/-- 逐件区分武器装备、物资、工程和服务。 -/
@[legal_model, legal_non_action] inductive Deliverable where
  | equipment | materials | works | services
  deriving DecidableEq

@[legal_model] def deliverables : LegalModel (List Deliverable) :=
  ⟨{ source := defenseFamily.source .revised2020 54 "1" "武器装备或者物资、工程、服务"
     methods := [.literal]
     conclusion := "逐件区分武器装备、物资、工程和服务。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.equipment, .materials, .works, .services]⟩

@[legal_model] def deliverablesMapping : LegalModel.EnumerationMapping deliverables :=
  { entries := [("武器装备", [.equipment]),
                ("物资", [.materials]),
                ("工程", [.works]),
                ("服务", [.services])] }

@[legal_model] def supply : LegalModel
    ((Supplier → FactStatus) → FactStatus → FactStatus → (Deliverable → FactStatus) →
      FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := defenseFamily.source .revised2020 54 "1"
       "企业事业组织和个人承担国防科研生产任务或者接受军事采购，应当按照要求提供符合质量标准的武器装备或者物资、工程、服务。"
     methods := [.literal]
     conclusion := "任一任务即可。对同一标的查按要求提供及符合质量标准。"
     scopeNote := "逐项评价，不要求一次供应全部类别。"
     externalFacts := ["主体类别、承担科研生产、接受采购、标的类别、按要求提供、符合质量标准。"] },
   fun who research purchase item supplied standard =>
     scopedResult ((anyOf suppliers.expected who).and
       ((research.or purchase).and (anyOf deliverables.expected item))) (supplied.and standard)⟩

theorem defense_supply_quality (w : Supplier → FactStatus) (r p : FactStatus)
    (i : Deliverable → FactStatus) (d q : FactStatus) :
    supply.expected w r p i d q = .established ↔
      ((w .institution = .established ∨ w .individual = .established) ∧
       (r = .established ∨ p = .established) ∧
       (i .equipment = .established ∨ i .materials = .established ∨
        i .works = .established ∨ i .services = .established)) ∧
      d = .established ∧ q = .established := by
  simp [supply, suppliers, deliverables, anyOf, scoped_ok, FactStatus.and_eq_established_iff, either_ok]

/-- 个人只承担科研生产且质量不合格。兼具读法不能据第38条判断履行，
第54条仍能判断该项供应不满足要求。 -/
theorem defense_single_task_contrast (c t b d : FactStatus) :
    let w : Contractor → FactStatus := fun x => .ofBool (x == .individual)
    let v : Supplier → FactStatus := fun x => .ofBool (x == .individual)
    let i : Deliverable → FactStatus := fun x => .ofBool (x == .equipment)
    let check := fun s => performance.expected s w .established .negated c t .negated b
    check .established = (.established, .negated) ∧
    check .negated = (.negated, .undetermined) ∧
    check .undetermined = (.undetermined, .undetermined) ∧
    supply.expected v .established .negated i d .negated = .negated := by
  cases c <;> cases t <;> cases b <;> cases d <;> decide

/-- 同时承担两类任务时，交付合格不消除保密要求。 -/
theorem defense_quality_without_secrecy (s t b : FactStatus) :
    let w : Contractor → FactStatus := fun x => .ofBool (x == .individual)
    let v : Supplier → FactStatus := fun x => .ofBool (x == .individual)
    let i : Deliverable → FactStatus := fun x => .ofBool (x == .services)
    supply.expected v .established .established i .established .established = .established ∧
    (performance.expected s w .established .established .negated t .established b).2 =
      .negated := by
  cases s <;> cases t <;> cases b <;> decide

/-- 公民、组织均可承担协助义务。 -/
@[legal_model, legal_non_action] inductive Helper where
  | citizen | organization
  deriving DecidableEq

@[legal_model] def helpers : LegalModel (List Helper) :=
  ⟨{ source := defenseFamily.source .revised2020 56 "1" "公民和组织"
     methods := [.literal]
     conclusion := "公民、组织均可承担协助义务。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.citizen, .organization]⟩

@[legal_model] def helpersMapping : LegalModel.EnumerationMapping helpers :=
  { entries := [("公民", [.citizen]),
                ("组织", [.organization])] }


/-- 区分四类明列活动与另经核定的其他适用活动。 -/
@[legal_model, legal_non_action] inductive Activity where
  | training | readiness | defense | nonWar | further
  deriving DecidableEq

@[legal_model] def activities : LegalModel (List Activity) :=
  ⟨{ source := defenseFamily.source .revised2020 56 "1" "军事训练、战备勤务、防卫作战、非战争军事行动等活动"
     methods := [.literal]
     conclusion := "区分四类明列活动与另经核定的其他适用活动。"
     scopeNote := "仅识别本款所列类别，个案归类另核。" },
   [.training, .readiness, .defense, .nonWar, .further]⟩

@[legal_model] def activitiesMapping : LegalModel.EnumerationMapping activities :=
  { entries := [("军事训练", [.training]),
                ("战备勤务", [.readiness]),
                ("防卫作战", [.defense]),
                ("非战争军事行动", [.nonWar]),
                ("等活动", [.further])] }

@[legal_model] def assistance : LegalModel
    ((Helper → FactStatus) → FactStatus → (Activity → FactStatus) →
      FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := defenseFamily.source .revised2020 56 "1"
       "公民和组织应当支持国防建设，为武装力量的军事训练、战备勤务、防卫作战、非战争军事行动等活动提供便利条件或者其他协助。"
     methods := [.literal]
     conclusion := "为武装力量的适用活动提供便利或其他协助，任一路径成立即可。"
     scopeNote := "只查协助部分，不以动员令为前提，不把未列活动自动纳入。"
     externalFacts := ["主体、活动是否属于武装力量、活动类别及其他活动的适用性、便利条件、其他协助。"] },
   fun who forces activity convenience other =>
     scopedResult ((anyOf helpers.expected who).and (forces.and (anyOf activities.expected activity)))
       (convenience.or other)⟩

theorem defense_assistance_routes (w : Helper → FactStatus) (f : FactStatus)
    (a : Activity → FactStatus) (c o : FactStatus) :
    assistance.expected w f a c o = .established ↔
      ((w .citizen = .established ∨ w .organization = .established) ∧ f = .established ∧
       (a .training = .established ∨ a .readiness = .established ∨ a .defense = .established ∨
        a .nonWar = .established ∨ a .further = .established)) ∧
      (c = .established ∨ o = .established) := by
  simp [assistance, helpers, activities, anyOf, scoped_ok, FactStatus.and_eq_established_iff, either_ok]

theorem defense_unlisted_pending (w : Helper → FactStatus) (f c o : FactStatus) :
    assistance.expected w f (fun x => if x = .further then .undetermined else .negated)
      c o = .undetermined := by
  simp [assistance, scopedResult, FactStatus.and_eq_established_iff, activities, anyOf, either_ok]

example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [contractors.reading, performance.reading, custodians.reading, stewardship.reading,
     reserveCriteria.reading, stock.reading, participants.reading, mobilization.reading,
     suppliers.reading, deliverables.reading, supply.reading, helpers.reading,
     activities.reading, assistance.reading].map
      (fun r => loc r.source :: r.supporting.map (fun e => loc e.source)) =
    [[(38,"3")], [(38,"3"), (54,"1")], [(41,"2")], [(41,"2")],
     [(49,"1")], [(49,"1")], [(50,"2")], [(50,"2")],
     [(54,"1")], [(54,"1")], [(54,"1")], [(56,"1")], [(56,"1")], [(56,"1")]] := rfl

end CnLaw.Semantics.NationalDefense.Readiness
