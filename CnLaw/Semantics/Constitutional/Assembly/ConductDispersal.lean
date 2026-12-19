import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国集会游行示威法》举行与现场处置
2009-08-27 修正施行。https://www.gjxfj.gov.cn/2009-08/27/c_139952810.htm
第5、20、21、25条第1款、第26、27条。联读实施条例第23条
https://xzfg.moj.gov.cn/front/law/detail?LawID=345

限本法适用的同一活动。先核行为、交通职责和许可偏离，再核制止与后续处置。
事实须按各阶段分别核定，缺证或证据冲突记未定。仅判各条的特定条件。
-/

namespace CnLaw.Semantics.Assembly.ConductDispersal
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取的肯定条件，供各项证明复用"]
private theorem eitherFact (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 禁带物的类别，具体物品归类另核。 -/
@[legal_model, legal_non_action] inductive ObjectKind where
  | weapon | controlledKnife | explosive
  deriving DecidableEq, Repr

@[legal_model] def objects : LegalModel (List ObjectKind) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 5 "1" "武器、管制刀具和爆炸物"
     methods := [.literal]
     conclusion := "三类物品分别受禁带约束。"
     scopeNote := "不判断具体器械性质。" },
   [.weapon, .controlledKnife, .explosive]⟩

@[legal_model] def objectTerms : LegalModel.EnumerationMapping objects :=
  { entries := [("武器", [.weapon]), ("管制刀具", [.controlledKnife]), ("爆炸物", [.explosive])] }

/-- 只检测明文禁行行为，不以未命中推断和平。 -/
@[legal_model] def prohibited :
    LegalModel ((ObjectKind → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 5 "1"
       "不得携带武器、管制刀具和爆炸物，不得使用暴力或者煽动使用暴力。"
     methods := [.literal]
     conclusion := "携带任一类、使用暴力、煽动使用暴力分别足够。"
     scopeNote := "不判刑责。"
     externalFacts := ["逐类携带、使用暴力及煽动使用暴力。"] },
   fun carried force incite =>
     objects.expected.foldr (fun k rest => (carried k).or rest) (force.or incite)⟩

theorem assembly_prohibited_iff (c : ObjectKind → FactStatus) (v i : FactStatus) :
    prohibited.expected c v i = .established ↔
      c .weapon = .established ∨ c .controlledKnife = .established ∨
      c .explosive = .established ∨ v = .established ∨ i = .established := by
  simp only [prohibited, objects, List.foldr, eitherFact]

/-- 依次输入保障依法举行的游行行进这一目的、交通执勤人民警察身份。 -/
@[legal_model] def traffic : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 20 "1"
       "为了保障依法举行的游行的行进，负责维持交通秩序的人民警察可以临时变通执行交通规则的有关规定。"
     methods := [.literal]
     conclusion := "目的成立时由交通执勤人民警察临时变通。"
     scopeNote := "仅查本条授权，其他主体未决，不判具体措施必要性。" },
   fun purpose officer => if officer = .established then purpose else .undetermined⟩

theorem procession_traffic_iff (p o : FactStatus) :
    traffic.expected p o = .established ↔ p = .established ∧ o = .established := by
  cases p <;> cases o <;> decide

/-- 游行在行进中。第二项专指因该情况致原路线不能通行。 -/
@[legal_model] def reroute :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 21 "1"
       "游行在行进中遇有不可预料的情况，不能按照许可的路线行进时，人民警察现场负责人有权改变游行队伍的行进路线。"
     methods := [.literal]
     conclusion := "现场负责人须同时具备不可预料及由此不能按许可路线行进两项依据。"
     scopeNote := "其他主体未决，不推定已实际改线。"
     externalFacts := ["情况是否不可预料、对路线的实际影响、现场负责人身份。"] },
   fun unexpected blocked chief =>
     if chief = .established then unexpected.and blocked else .undetermined⟩

theorem procession_reroute_iff (u b c : FactStatus) :
    reroute.expected u b c = .established ↔
      u = .established ∧ b = .established ∧ c = .established := by
  cases u <;> cases b <;> cases c <;> decide

theorem procession_distinct_roles (u b : FactStatus) :
    traffic.expected .established .established = .established ∧
    reroute.expected u b .negated = .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 许可事项。其他事项限确属许可内容者。 -/
@[legal_model, legal_non_action] inductive Term where
  | purpose | manner | banner | slogan | hours | place | route | other
  deriving DecidableEq, Repr

@[legal_model] def terms : LegalModel (List Term) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 25 "1"
       "目的、方式、标语、口号、起止时间、地点、路线及其他事项"
     methods := [.literal]
     conclusion := "其他事项独立保留，起止时间合为一项。"
     scopeNote := "不从申请书内容直接推定许可内容。" },
   [.purpose, .manner, .banner, .slogan, .hours, .place, .route, .other]⟩

@[legal_model] def termWords : LegalModel.EnumerationMapping terms :=
  { entries := [("目的", [.purpose]), ("方式", [.manner]), ("标语", [.banner]),
      ("口号", [.slogan]), ("起止时间", [.hours]), ("地点", [.place]),
      ("路线", [.route]), ("其他事项", [.other])] }

@[legal_model] def departure : LegalModel ((Term → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 25 "1"
       "集会、游行、示威应当按照许可的目的、方式、标语、口号、起止时间、地点、路线及其他事项进行。"
     methods := [.literal]
     conclusion := "任一许可事项有偏离即未按许可进行。"
     scopeNote := "逐项输入相对于适用许可的偏离，改线效力未核时路线项未定。" },
   fun d => terms.expected.foldr (fun k rest => (d k).or rest) .negated⟩

theorem assembly_departure_clear (d : Term → FactStatus) :
    departure.expected d = .negated ↔ ∀ k, d k = .negated := by
  simp only [departure, terms, List.foldr, FactStatus.or_eq_negated_iff, and_true]
  constructor
  · intro h k
    cases k <;> simp_all only
  · intro h
    simp only [h, and_self]

theorem assembly_departure_established_iff (d : Term → FactStatus) :
    departure.expected d = .established ↔ ∃ k, d k = .established := by
  simp only [departure, terms, List.foldr, eitherFact, reduceCtorEq, or_false]
  constructor
  · rintro (h | h | h | h | h | h | h | h)
    · exact ⟨.purpose, h⟩
    · exact ⟨.manner, h⟩
    · exact ⟨.banner, h⟩
    · exact ⟨.slogan, h⟩
    · exact ⟨.hours, h⟩
    · exact ⟨.place, h⟩
    · exact ⟨.route, h⟩
    · exact ⟨.other, h⟩
  · rintro ⟨k, h⟩
    cases k <;> simp [h]

/-- 无一项已证偏离，但尚未全部排除偏离时，结论待核。 -/
theorem assembly_departure_undetermined_iff (d : Term → FactStatus) :
    departure.expected d = .undetermined ↔
      (¬ ∃ k, d k = .established) ∧ ¬ (∀ k, d k = .negated) := by
  rw [← assembly_departure_established_iff, ← assembly_departure_clear]
  cases departure.expected d <;> decide

-- 仅路线明确偏离时，若改判待核，就违反肯定充要定理的反向蕴含。
example :
    departure.expected (fun | .route => .established | _ => .negated) = .established := by
  decide

@[legal_model] def publicOrder :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 26 "1"
       "举行集会、游行、示威，不得违反治安管理法规，不得进行犯罪活动或者煽动犯罪。"
     methods := [.literal]
     conclusion := "违反治安管理法规、进行犯罪活动、煽动犯罪各自独立触及禁止。"
     scopeNote := "三项事实外部核定，未据此判断制止或处罚。" },
   fun breach crime incite => breach.or (crime.or incite)⟩

theorem assembly_order_breach_iff (b c i : FactStatus) :
    publicOrder.expected b c i = .established ↔
      b = .established ∨ c = .established ∨ i = .established := by
  simp only [publicOrder, eitherFact]

/-! ## 制止义务与现场负责人的后续权限 -/

@[legal_model] def stopTerms : LegalModel (List Term) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 27 "1.2"
       "目的、方式、标语、口号、起止时间、地点、路线"
     methods := [.literal]
     conclusion := "按第二项列明的七类事项核对。"
     scopeNote := "不把第25条的其他事项补入本项。" },
   [.purpose, .manner, .banner, .slogan, .hours, .place, .route]⟩

@[legal_model] def stopWords : LegalModel.EnumerationMapping stopTerms :=
  { entries := [("目的", [.purpose]), ("方式", [.manner]), ("标语", [.banner]),
      ("口号", [.slogan]), ("起止时间", [.hours]), ("地点", [.place]), ("路线", [.route])] }

/-- 只核第一项。免申请时缺少申请或许可本身不构成本项理由。 -/
@[legal_model] def permitGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 27 "1.1"
       "未依照本法规定申请或者申请未获许可的"
     supporting := [⟨.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 7 "2" "下列活动不需申请",
       .relatedProvision, "先核是否有申请义务。"⟩]
     methods := [.literal, .systematic]
     conclusion := "须申请时，未依法申请、申请未获许可任一即可。"
     scopeNote := "只接收已按申请程序核实的事实，不以没有纸质许可推断未获许可。"
     externalFacts := ["申请义务、未依法申请、申请未获许可（含视为许可的核查）。"] },
   fun required failure unlicensed => required.and (failure.or unlicensed)⟩

theorem assembly_permit_ground (r f u : FactStatus) :
    permitGround.expected r f u = .established ↔
      r = .established ∧ (f = .established ∨ u = .established) := by
  simp only [permitGround, FactStatus.and_eq_established_iff, eitherFact]

/-- 第一项取 permitGround 的核定结果。偏离限有效许可事项，无许可时第二项无比较对象。
最后两项是进行中出现的危险与严重破坏，不用事前预测替代。 -/
@[legal_model] def mustStop :
    LegalModel (FactStatus → (Term → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 27 "1"
       "举行集会、游行、示威，有下列情形之一的，人民警察应当予以制止"
     supporting := [⟨permitGround.reading.source, .relatedProvision, "第一项申请或许可事由。"⟩,
       ⟨.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 27 "1.2"
         "未按照主管机关许可的目的、方式、标语、口号、起止时间、地点、路线进行的",
         .relatedProvision, "第二项各自比对。"⟩,
       ⟨.inEdition ⟨"cn_02_015", "2009-08-27"⟩ 27 "1.3"
         "在进行中出现危害公共安全或者严重破坏社会秩序情况的",
         .relatedProvision, "第三项两个独立事由。"⟩]
     methods := [.literal]
     conclusion := "任一项即触发人民警察制止义务。"
     scopeNote := "仅判本款，不推定已经制止。" },
   fun first d danger disorder =>
     first.or (stopTerms.expected.foldr (fun k rest => (d k).or rest) (danger.or disorder))⟩

theorem assembly_stop_grounds (a p s : FactStatus) (d : Term → FactStatus) :
    mustStop.expected a d p s = .established ↔
      a = .established ∨ d .purpose = .established ∨ d .manner = .established ∨
      d .banner = .established ∨ d .slogan = .established ∨ d .hours = .established ∨
      d .place = .established ∨ d .route = .established ∨ p = .established ∨ s = .established := by
  simp only [mustStop, stopTerms, List.foldr, eitherFact]

/-- 其余事由均否定时，其他事项改变第25条结论，不改变本款制止义务。 -/
theorem assembly_other_only (x : FactStatus) :
    let d : Term → FactStatus := fun | .other => x | _ => .negated
    departure.expected d = x ∧
      mustStop.expected .negated d .negated .negated = .negated := by
  cases x <;> decide

theorem assembly_danger_despite_unknown (a s : FactStatus) (d : Term → FactStatus) :
    mustStop.expected a d .established s = .established := by
  simp only [assembly_stop_grounds, true_or, or_true]

/-- 各阶段独立取证。拒绝离去以实际明确告知的时间、通道为准。 -/
@[legal_model] structure Scene where
  /-- 第1款任一事由成立。 -/
  ground : FactStatus
  /-- 拟作决定者为人民警察现场负责人。 -/
  chief : FactStatus
  /-- 已实际制止且不听。 -/
  ignored : FactStatus
  /-- 现场负责人已命令解散，明确告知限时及指定通道。 -/
  notified : FactStatus
  /-- 限定时间内拒不离去。 -/
  refusal : FactStatus
  /-- 对象本人拒不服从且继续滞留。 -/
  remains : FactStatus

/-- 分别判断命令解散、决定依法采取必要手段强行驱散、对该人强行带离或立即拘留的条件。 -/
@[legal_model] structure Powers where
  order : FactStatus
  disperse : FactStatus
  individual : FactStatus

@[legal_model] def escalation : LegalModel (Scene → Powers) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 27 "2"
       "有前款所列情形之一，不听制止的，人民警察现场负责人有权命令解散；拒不解散的，人民警察现场负责人有权依照国家有关规定决定采取必要手段强行驱散，并对拒不服从的人员强行带离现场或者立即予以拘留。"
     supporting := [⟨mustStop.reading.source, .relatedProvision, "前款事由。"⟩,
       ⟨⟨⟨.pending "moj-345" "中华人民共和国集会游行示威法实施条例", "2011-01-08", 23, "1"⟩,
         "对不听制止，需要命令解散的，应当通过广播、喊话等明确方式告知在场人员在限定时间内按照指定通道离开现场。对在限定时间内拒不离去的，人民警察现场负责人有权依照国家有关规定，命令使用警械或者采用其他警用手段强行驱散；对继续滞留现场的人员，可以强行带离现场或者立即予以拘留。"⟩,
         .companionNorm, "明确告知、限时离去与继续滞留。"⟩]
     methods := [.literal, .systematic]
     conclusion := "命令权限不等于已经告知。强制阶段另核拒不离去，个人措施还须查本人。"
     scopeNote := "只核第二款程序条件，不判手段必要性及其他国家规定，不在两种个人措施间代选。"
     assumptions := ["未告知却认定拒绝该限时要求，按证据冲突处理。"] },
   fun x =>
     if x.chief = .established then
       let order := x.ground.and x.ignored
       if x.notified = .negated ∧ x.refusal = .established then
         ⟨order, .undetermined, .undetermined⟩
       else
         let force := order.and (x.notified.and x.refusal)
         ⟨order, force, force.and x.remains⟩
     else ⟨.undetermined, .undetermined, .undetermined⟩⟩

theorem assembly_order_authority (x : Scene) :
    (escalation.expected x).order = .established ↔
      x.chief = .established ∧ x.ground = .established ∧ x.ignored = .established := by
  simp only [escalation]
  split
  · rename_i h
    split <;> simp only [h, true_and, FactStatus.and_eq_established_iff]
  · rename_i h
    simp [h]

theorem assembly_dispersal_steps (x : Scene) :
    (escalation.expected x).disperse = .established ↔
      (escalation.expected x).order = .established ∧
      x.notified = .established ∧ x.refusal = .established := by
  simp only [escalation]
  split
  · split
    · rename_i h
      simp [h.1]
    · simp only [FactStatus.and_eq_established_iff]
  · simp

theorem assembly_personal_refusal (x : Scene) :
    (escalation.expected x).individual = .established ↔
      (escalation.expected x).disperse = .established ∧ x.remains = .established := by
  simp only [escalation]
  split
  · split
    · simp
    · exact FactStatus.and_eq_established_iff _ _
  · simp

theorem assembly_notice_conflict (x : Scene) :
    let y := escalation.expected { x with notified := .negated, refusal := .established }
    y.disperse = .undetermined ∧ y.individual = .undetermined := by
  simp only [escalation]
  split <;> exact ⟨rfl, rfl⟩

/-- 即使制止、告知、拒绝各环节都已核实，也不能只靠其他许可事项的偏离升级处置。 -/
theorem assembly_other_no_escalation (x : FactStatus) :
    let d : Term → FactStatus := fun | .other => x | _ => .negated
    let first := permitGround.expected .established .negated .negated
    let ground := mustStop.expected first d .negated .negated
    (escalation.expected ⟨ground, .established, .established, .established,
      .established, .established⟩).individual = .negated := by
  rfl

/-- 第三款独立路径。前两项为已经核定属于该款的越线、进入事实。
许可或批准的影响未明时不得只凭物理位置肯定。 -/
@[legal_model] def directMeasure :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_02_015", "2009-08-27"⟩ 27 "3"
       "参加集会、游行、示威的人员越过依照本法第二十二条规定设置的临时警戒线、进入本法第二十三条所列不得举行集会、游行、示威的特定场所周边一定范围或者有其他违法犯罪行为的，人民警察可以将其强行带离现场或者立即予以拘留。"
     methods := [.literal]
     conclusion := "对参加人，任一事由允许人民警察强行带离或立即拘留，无须另证第二款拒不解散。"
     scopeNote := "仅查第三款，非参加人未决。"
     externalFacts := ["参加人身份、符合本款的越线、进入特定范围、其他违法犯罪行为。"] },
   fun participant crossing entry other =>
     if participant = .established then crossing.or (entry.or other) else .undetermined⟩

theorem assembly_direct_grounds (p c e o : FactStatus) :
    directMeasure.expected p c e o = .established ↔
      p = .established ∧ (c = .established ∨ e = .established ∨ o = .established) := by
  simp only [directMeasure]
  split
  · rename_i h
    simp only [h, true_and, eitherFact]
  · rename_i h
    simp [h]

theorem assembly_nonparticipant (c e o : FactStatus) :
    directMeasure.expected .negated c e o = .undetermined ∧
    directMeasure.expected .undetermined c e o = .undetermined := by
  exact ⟨rfl, rfl⟩

theorem assembly_independent_paths (c e : FactStatus) :
    (escalation.expected ⟨.negated, .established, .negated, .negated,
      .negated, .negated⟩).individual = .negated ∧
    directMeasure.expected .established c e .established = .established := by
  exact ⟨rfl, (assembly_direct_grounds ..).2 ⟨rfl, Or.inr (Or.inr rfl)⟩⟩

-- 每组首项为主引，后续为辅引。条例第23条与本法第23条分属不同法源。
example :
    let readings := [objects.reading, prohibited.reading, traffic.reading, reroute.reading,
      terms.reading, departure.reading, publicOrder.reading, permitGround.reading,
      stopTerms.reading, mustStop.reading, escalation.reading, directMeasure.reading]
    readings.map (fun r => (r.source :: r.supporting.map (·.source)).map
      (fun s => (s.provision.article, s.provision.paragraph))) =
      [[(5, "1")], [(5, "1")], [(20, "1")], [(21, "1")], [(25, "1")], [(25, "1")],
       [(26, "1")], [(27, "1.1"), (7, "2")], [(27, "1.2")],
       [(27, "1"), (27, "1.1"), (27, "1.2"), (27, "1.3")],
       [(27, "2"), (27, "1"), (23, "1")], [(27, "3")]] := by rfl

end CnLaw.Semantics.Assembly.ConductDispersal
