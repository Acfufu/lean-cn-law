import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国枪支管理法》制造、配售与日常管理
2015-04-24 第二次修正并施行。第13至15、19、23、25至27条选段。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_03a88157bf8a49c19f6b35a2e3ce5c19.html

依次核制造资格、企业确定及发证、交易证件、保管和枪证去向。
每个判断的首参核实本法适用、所述主体和事项、同一记录的一致性。
范围外、矛盾或未核定均传非肯定值。否定只针对所问条件，不判处罚。
-/

namespace CnLaw.Semantics.FirearmsControl.ManufactureCustody
open CnLaw CnLaw.Organization

@[legal_auxiliary "通用三值保护，调用处指定主体及事实一致性的核实范围"]
private def checked (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_model] def unlicensed :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 13 "1"
       "国家对枪支的制造、配售实行特别许可制度。未经许可，任何单位或者个人不得制造、买卖枪支。"
     methods := [.literal]
     conclusion := "逐笔核对实施行为与相应许可，许可不明不能断为无证。"
     scopeNote := "任何单位或个人，每次只查制造、买卖中的一项。"
     externalFacts := ["是否实施该行为、是否具有该项许可。"] },
   fun s act permit => checked s (act.and permit.not)⟩

theorem firearm_prohibition_iff (s a p : FactStatus) :
    unlicensed.expected s a p = .established ↔
      s = .established ∧ a = .established ∧ p = .negated := by
  cases s <;> cases a <;> cases p <;> decide

@[legal_model] def officialMaker :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 14 "1"
       "公务用枪，由国家指定的企业制造。"
     methods := [.literal, .systematic]
     supporting := [⟨unlicensed.reading.source, .relatedProvision, "制造许可要求。"⟩]
     conclusion := "核制造主体为国家指定企业并另核制造许可。"
     scopeNote := "只查公务用枪制造的两个要求，不推定指定等同许可。"
     externalFacts := ["制造者是否为国家指定企业、制造许可是否成立。"] },
   fun s designated permit => checked s (designated.and permit)⟩

theorem firearm_designation_iff (s d p : FactStatus) :
    officialMaker.expected s d p = .established ↔
      s = .established ∧ d = .established ∧ p = .established := by
  cases s <;> cases d <;> cases p <;> decide

@[legal_model] def civilMaker :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 15 "1"
       "制造民用枪支的企业，由国务院有关主管部门提出，由国务院公安部门确定。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_030", "2015-04-24"⟩ 15 "3"
       "制造民用枪支的企业，由国务院公安部门核发民用枪支制造许可证件。", .relatedProvision, "制造发证机关。"⟩]
     conclusion := "分别核主管部门提出、公安部门确定及制造证件核发。"
     scopeNote := "民用枪支制造企业，只核法定机关与环节，不计算有效期。"
     externalFacts := ["国务院有关主管部门提出、国务院公安部门确定及该公安部门核发制造证件。"] },
   fun s proposed selected issued => checked s (proposed.and (selected.and issued))⟩

@[legal_model] def civilDealer :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 15 "2"
       "配售民用枪支的企业，由省级人民政府公安机关确定。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_030", "2015-04-24"⟩ 15 "3"
       "配售民用枪支的企业，由省级人民政府公安机关核发民用枪支配售许可证件。", .relatedProvision, "配售发证机关。"⟩]
     conclusion := "确定和发证均核省级公安机关，不套用制造企业的提出程序。"
     scopeNote := "民用枪支配售企业，只核两环节。"
     externalFacts := ["省级人民政府公安机关确定、该层级公安机关核发配售证件。"] },
   fun s selected issued => checked s (selected.and issued)⟩

theorem firearm_maker_steps (s p d i : FactStatus) :
    civilMaker.expected s p d i = .established ↔
      s = .established ∧ p = .established ∧ d = .established ∧ i = .established := by
  cases s <;> simp [civilMaker, checked, FactStatus.and_eq_established_iff]

theorem firearm_dealer_steps (s d i : FactStatus) :
    civilDealer.expected s d i = .established ↔
      s = .established ∧ d = .established ∧ i = .established := by
  cases s <;> cases d <;> cases i <;> decide

@[legal_model] def saleCheck :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 19 "1"
       "配售民用枪支，必须核对配购证件，严格按照配购证件载明的品种、型号和数量配售；"
     methods := [.literal]
     conclusion := "核对配购证件及三项相符事实，缺一不能肯定。"
     scopeNote := "限民用枪支配售，不推导交易整体效力。"
     externalFacts := ["配购证件已核对、品种相符、型号相符、数量相符。"] },
   fun s purchase kind model quantity => checked s (purchase.and (kind.and (model.and quantity)))⟩

@[legal_model] def ammoCheck :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 19 "1"
       "配售弹药，必须核对持枪证件。"
     methods := [.literal]
     conclusion := "弹药核对持枪证件，不用配购证件代替。"
     scopeNote := "单独核配售弹药环节。"
     externalFacts := ["是否核对持枪证件。"] },
   fun s possession => checked s possession⟩

theorem firearm_sale_match (s p k m q : FactStatus) :
    saleCheck.expected s p k m q = .established ↔
      s = .established ∧ p = .established ∧ k = .established ∧
      m = .established ∧ q = .established := by
  cases s <;> simp [saleCheck, checked, FactStatus.and_eq_established_iff]

/-- 兼售时，仅核持枪证件，即使枪支三项全符也未完成枪支核验。 -/
theorem firearm_ammo_distinct (k m q : FactStatus) :
    ammoCheck.expected .established .established = .established ∧
    saleCheck.expected .established .negated k m q = .negated := by
  exact ⟨rfl, rfl⟩

@[legal_model] def safekeeping :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 23 "1"
       "配备、配置枪支的单位和个人必须妥善保管枪支，确保枪支安全。"
     methods := [.literal]
     conclusion := "妥善保管与确保安全合查，具体措施另核。"
     scopeNote := "配备、配置枪支的单位和个人。"
     externalFacts := ["是否妥善保管、是否确保安全。"] },
   fun s proper safe => checked s (proper.and safe)⟩

@[legal_model] def unitStorage :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 23 "2"
       "配备、配置枪支的单位，必须明确枪支管理责任，指定专人负责，应当有牢固的专用保管设施，枪支、弹药应当分开存放。"
     methods := [.literal]
     conclusion := "单位还须同时满足责任、专人、设施和分存要求。"
     scopeNote := "限配备、配置枪支的单位，不替代一般保管判断。"
     externalFacts := ["责任明确、指定专人、设施牢固专用、枪弹分存。"] },
   fun s responsible assigned facility separate => checked s (responsible.and (assigned.and (facility.and separate)))⟩

theorem firearm_unit_storage (s r a f d : FactStatus) :
    unitStorage.expected s r a f d = .established ↔
      s = .established ∧ r = .established ∧ a = .established ∧
      f = .established ∧ d = .established := by
  cases s <;> simp [unitStorage, checked, FactStatus.and_eq_established_iff]

theorem firearm_custody_scope (s p a : FactStatus) :
    safekeeping.expected s p a = .established ↔
      s = .established ∧ p = .established ∧ a = .established := by
  cases s <;> cases p <;> cases a <;> decide

@[legal_model] def carry :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 25 "1.1"
       "（一）携带枪支必须同时携带持枪证件，未携带持枪证件的，由公安机关扣留枪支；"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_030", "2015-04-24"⟩ 25 "1"
       "配备、配置枪支的单位和个人必须遵守下列规定", .relatedProvision, "本款共同主体。"⟩]
     conclusion := "携枪触发同时携证要求，确实未随身携证才触发本项公安机关扣留枪支。"
     scopeNote := "配备、配置枪支的单位和个人，不判断其他携带禁令。"
     externalFacts := ["携带枪支、同时携带持枪证件。"] },
   fun s carrying document => (checked s carrying, checked s (carrying.and document.not))⟩

theorem firearm_detain_iff (s c d : FactStatus) :
    (carry.expected s c d).2 = .established ↔
      s = .established ∧ c = .established ∧ d = .negated := by
  cases s <;> cases c <;> cases d <;> decide

example : carry.expected .established .established .undetermined =
    (.established, .undetermined) := rfl

/-- 三种失控事由，可同时有多项证据。 -/
@[legal_model, legal_non_action] inductive Incident where
  | theft
  | robbery
  | loss
  deriving DecidableEq, Repr

@[legal_model] def incidents : LegalModel (List Incident) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 25 "1.3"
       "枪支被盗、被抢或者丢失的"
     methods := [.literal]
     conclusion := "三项为选择关系。"
     scopeNote := "限本项报告事由。" },
   [.theft, .robbery, .loss]⟩

@[legal_model] def incidentTerms : LegalModel.EnumerationMapping incidents where
  entries := [("被盗", [.theft]), ("被抢", [.robbery]), ("丢失", [.loss])]

@[legal_model] def report :
    LegalModel (FactStatus → (Incident → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 25 "1.3"
       "（三）枪支被盗、被抢或者丢失的，立即报告公安机关。"
     methods := [.literal]
     supporting := carry.reading.supporting
     conclusion := "任一事由触发立即报告公安机关义务，另查已触发而未立即报告。"
     scopeNote := "配备、配置枪支的单位和个人，不设小时数，不推断处罚。"
     externalFacts := ["各事由是否发生、是否立即向公安机关报告。"] },
   fun s event immediate =>
     let trigger := (event .theft).or ((event .robbery).or (event .loss))
     (checked s trigger, checked s (trigger.and immediate.not))⟩

theorem firearm_report_trigger (s t r l i : FactStatus) :
    (report.expected s (fun | .theft => t | .robbery => r | .loss => l) i).1 = .established ↔
      s = .established ∧ (t = .established ∨ r = .established ∨ l = .established) := by
  change checked s (t.or (r.or l)) = .established ↔ _
  cases s <;> cases t <;> cases r <;> cases l <;> decide

theorem firearm_immediacy (e : Incident → FactStatus) (i : FactStatus)
    (h : (report.expected .established e i).1 = .established) :
    (report.expected .established e i).2 = i.not := by
  change (e .theft).or ((e .robbery).or (e .loss)) = .established at h
  change ((e .theft).or ((e .robbery).or (e .loss))).and i.not = _
  rw [h, FactStatus.established_and]

@[legal_model] def employerRecovery :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 26 "1"
       "配备公务用枪的人员不再符合持枪条件时，由所在单位收回枪支和持枪证件。"
     methods := [.literal]
     conclusion := "核所在单位收回义务已触发且枪证尚未收齐。"
     scopeNote := "配备公务用枪的人员。"
     externalFacts := ["不再符合持枪条件、所在单位已收回枪支、已收回持枪证件。"] },
   fun s lost gun document => checked s (lost.and (gun.and document).not)⟩

@[legal_model] def civilSurrender :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 26 "2"
       "配置民用枪支的单位和个人不再符合持枪条件时，必须及时将枪支连同持枪证件上缴核发持枪证件的公安机关；未及时上缴的，由公安机关收缴。"
     methods := [.literal]
     conclusion := "先核及时向发证公安机关上缴枪证的义务，再核未及时上缴触发的公安收缴。"
     scopeNote := "配置民用枪支的单位和个人。"
     externalFacts := ["不再符合持枪条件、是否已及时将枪证一并上缴核发持枪证件的公安机关。"] },
   fun s lost timely => (checked s lost, checked s (lost.and timely.not))⟩

theorem firearm_employer_pending (s l g d : FactStatus) :
    employerRecovery.expected s l g d = .established ↔
      s = .established ∧ l = .established ∧ (g = .negated ∨ d = .negated) := by
  cases s <;> cases l <;> cases g <;> cases d <;> decide

theorem firearm_civil_collection (s l t : FactStatus) :
    (civilSurrender.expected s l t).2 = .established ↔
      s = .established ∧ l = .established ∧ t = .negated := by
  cases s <;> cases l <;> cases t <;> decide

@[legal_model] def scrapSurrender :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 27 "1"
       "配备、持有枪支的单位和个人应当将报废的枪支连同持枪证件上缴核发持枪证件的公安机关；未及时上缴的，由公安机关收缴。"
     methods := [.literal]
     conclusion := "报废触发枪证一并上缴义务，未及时上缴再由公安机关收缴。"
     scopeNote := "配备、持有枪支的单位和个人，报废状态另核。"
     externalFacts := ["枪支已经报废、是否及时将枪证一并上缴核发持枪证件的公安机关。"] },
   fun s scrapped timely => (checked s scrapped, checked s (scrapped.and timely.not))⟩

@[legal_model] def destruction :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_030", "2015-04-24"⟩ 27 "2"
       "销毁枪支，由省级人民政府公安机关负责组织实施。"
     methods := [.literal, .systematic]
     supporting := [⟨.inEdition ⟨"cn_04_030", "2015-04-24"⟩ 27 "1"
       "报废的枪支应当及时销毁。", .relatedProvision, "销毁对象与时间要求。"⟩]
     conclusion := "报废后核及时销毁及省级公安机关组织实施两项要求。"
     scopeNote := "只核报废枪支的销毁，不以收缴为必要前提。"
     externalFacts := ["是否报废、是否及时销毁、是否由省级人民政府公安机关组织实施。"] },
   fun s scrapped timely provincial => checked s (scrapped.and (timely.and provincial))⟩

theorem firearm_scrap_collection (s b t : FactStatus) :
    (scrapSurrender.expected s b t).2 = .established ↔
      s = .established ∧ b = .established ∧ t = .negated := by
  cases s <;> cases b <;> cases t <;> decide

theorem firearm_disposal_iff (s b t p : FactStatus) :
    destruction.expected s b t p = .established ↔
      s = .established ∧ b = .established ∧ t = .established ∧ p = .established := by
  cases s <;> simp [destruction, checked, FactStatus.and_eq_established_iff]

/-- 失格与报废分别触发上缴。及时性未核时，两条路径都不能直接判收缴。 -/
theorem firearm_surrender_uncertain (l b : FactStatus) :
    civilSurrender.expected .established l .undetermined =
      (l, l.and .undetermined) ∧
    scrapSurrender.expected .established b .undetermined =
      (b, b.and .undetermined) := by
  exact ⟨rfl, rfl⟩

example : civilSurrender.expected .established .negated .negated = (.negated, .negated) ∧
    scrapSurrender.expected .established .established .negated =
      (.established, .established) := by decide

/-- 第19条适用时，弹药核证如实保留已核、未核或证据不足三种状态。 -/
theorem firearm_ammo_status (s possession : FactStatus) :
    ammoCheck.expected s possession =
      if s = .established then possession else .undetermined := rfl

example : ammoCheck.expected .established .negated = .negated := rfl

/-- 第25条第（一）项的携证义务只看适用范围与携枪事实。 -/
theorem firearm_carry_duty (s carrying document : FactStatus) :
    (carry.expected s carrying document).1 =
      if s = .established then carrying else .undetermined := rfl

example : carry.expected .established .established .negated =
    (.established, .established) := rfl

/-- 第26条第二款的上缴义务由民用持枪资格丧失触发，及时履行不改变触发事实。 -/
theorem firearm_civil_surrender_duty (s lost timely : FactStatus) :
    (civilSurrender.expected s lost timely).1 =
      if s = .established then lost else .undetermined := rfl

example : civilSurrender.expected .established .established .established =
    (.established, .negated) := rfl

/-- 第27条第一款的上缴义务由报废触发，及时履行不改变触发事实。 -/
theorem firearm_scrap_surrender_duty (s scrapped timely : FactStatus) :
    (scrapSurrender.expected s scrapped timely).1 =
      if s = .established then scrapped else .undetermined := rfl

example : scrapSurrender.expected .established .established .established =
    (.established, .negated) := rfl

-- 按条文次序分别锁定主引及其全部辅引。
example :
    [unlicensed.reading,
     officialMaker.reading,
     civilMaker.reading,
     civilDealer.reading,
     saleCheck.reading,
     ammoCheck.reading,
     safekeeping.reading,
     unitStorage.reading,
     carry.reading,
     incidents.reading,
     report.reading,
     employerRecovery.reading,
     civilSurrender.reading,
     scrapSurrender.reading,
     destruction.reading].map (fun r =>
       ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun x => (x.source.provision.article, x.source.provision.paragraph)))) =
    [((13, "1"), []),
     ((14, "1"), [(13, "1")]),
     ((15, "1"), [(15, "3")]),
     ((15, "2"), [(15, "3")]),
     ((19, "1"), []),
     ((19, "1"), []),
     ((23, "1"), []),
     ((23, "2"), []),
     ((25, "1.1"), [(25, "1")]),
     ((25, "1.3"), []),
     ((25, "1.3"), [(25, "1")]),
     ((26, "1"), []),
     ((26, "2"), []),
     ((27, "1"), []),
     ((27, "2"), [(27, "1")])] := rfl

end CnLaw.Semantics.FirearmsControl.ManufactureCustody
