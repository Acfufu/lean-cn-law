import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国公路法》建设、养护中的通行安全与用地责任
2017-11-05 施行文本，第31、32、34、35、39、41条的下列判断。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230721_3204633.html

按条文指定的义务人核对同一工程、路段或地块。只判客观条件和指定履行项目，
不鉴定具体主体。证据缺失或冲突的事实填未定。第39条第3款复用第32条两端标志规则。
-/

namespace CnLaw.Semantics.HighwayMaintenance
open CnLaw CnLaw.Organization

/-- 第31条按受影响设施逐处核验，其他设施也在范围内。 -/
@[legal_model, legal_non_action] inductive Facility where
  | rail | water | power | postAndTelecom | other
  deriving DecidableEq, Repr

@[legal_model] def facilities : LegalModel (List Facility) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 31 "1"
       "因建设公路影响铁路、水利、电力、邮电设施和其他设施正常使用时，公路建设单位应当事先征得有关部门的同意；"
     methods := [.literal]
     conclusion := "其他设施与前列设施同受保护。"
     scopeNote := "具体设施归类及有关部门另核。" },
   [.rail, .water, .power, .postAndTelecom, .other]⟩

@[legal_model] def facilityTerms : LegalModel.EnumerationMapping facilities :=
  { entries := [("铁路", [.rail]), ("水利", [.water]), ("电力", [.power]),
                ("邮电设施", [.postAndTelecom]), ("其他设施", [.other])] }

/-- 分别查事先同意是否欠缺、损坏后是否仍缺法定补救。 -/
@[legal_model] def facilityDuties :
    LegalModel (Facility → (Facility → FactStatus) → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 31 "1"
       "因公路建设对有关设施造成损坏的，公路建设单位应当按照不低于该设施原有的技术标准予以修复，或者给予相应的经济补偿。"
     supporting := [⟨facilities.reading.source, .relatedProvision, "同条前段规定事先同意。"⟩]
     methods := [.literal]
     conclusion := "正常使用受影响和损坏分别触发义务。修复达到原标准即足，相应经济补偿也是补救路径。"
     scopeNote := "只查公路建设单位对同一设施的两项欠缺，不判赔偿金额。"
     externalFacts := ["建设影响正常使用、事先同意、建设导致损坏、达到或超过原标准的修复、相应补偿。"] },
   fun k impact prior damage restored compensated =>
     ((impact k).and prior.not, damage.and (restored.or compensated).not)⟩

theorem highway_prior_gap (k : Facility) (i : Facility → FactStatus) (p d r c : FactStatus) :
    ((facilityDuties.expected k i p d r c).1 = .established ↔
      i k = .established ∧ p = .negated) ∧
    ((facilityDuties.expected k i p d r c).1 = .negated ↔
      i k = .negated ∨ p = .established) := by
  change ((i k).and p.not = _ ↔ _) ∧ ((i k).and p.not = _ ↔ _)
  generalize i k = x
  cases x <;> cases p <;> decide

theorem highway_damage_gap (k i p) (d r c : FactStatus) :
    ((facilityDuties.expected k i p d r c).2 = .established ↔
      d = .established ∧ r = .negated ∧ c = .negated) ∧
    ((facilityDuties.expected k i p d r c).2 = .negated ↔
      d = .negated ∨ r = .established ∨ c = .established) := by
  change (d.and (r.or c).not = _ ↔ _) ∧ (d.and (r.or c).not = _ ↔ _)
  cases d <;> cases r <;> cases c <;> decide

/-- 两类标志分别查两端。每个输入均含明显性。 -/
@[legal_model] def endSigns :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 32 "1"
       "改建公路时，施工单位应当在施工路段两端设置明显的施工标志、安全标志。"
     methods := [.literal]
     conclusion := "施工标志与安全标志须在两端分别具备。"
     scopeNote := "核施工单位在适用路段的设置情况，绕行及临时道路另查。"
     externalFacts := ["起端施工、安全标志和末端施工、安全标志。"] },
   fun a b c d => (a.and b).and (c.and d)⟩

theorem highway_both_ends (a b c d : FactStatus) :
    (endSigns.expected a b c d = .established ↔
      a = .established ∧ b = .established ∧ c = .established ∧ d = .established) ∧
    (endSigns.expected a b c d = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- 每侧从法定外缘起算的精确毫米数，不四舍五入。 -/
@[legal_model] def strip : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 34 "1"
       "县级以上地方人民政府应当确定公路两侧边沟（截水沟、坡脚护坡道，下同）外缘起不少于一米的公路用地。"
     methods := [.literal]
     conclusion := "不少于包括一米本身。"
     scopeNote := "仅核县级以上地方人民政府确定的用地宽度，不推定实际权属或边界。"
     assumptions := ["外缘未明、数据冲突或无精确毫米值时用空值。"] },
   fun w => match w with
     | none => .undetermined
     | some mm => if 1000 ≤ mm then .established else .negated⟩

@[legal_model] def roadsideWidths : LegalModel (Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := strip.reading.source
     methods := [.literal]
     conclusion := "两侧均须合限，宽侧不得抵补窄侧。"
     scopeNote := "同一断面，左右分别量取。" },
   fun l r => (strip.expected l).and (strip.expected r)⟩

theorem highway_strip_threshold (mm : Nat) :
    strip.expected none = .undetermined ∧
    (strip.expected (some mm) = .established ↔ 999 < mm) ∧
    (strip.expected (some mm) = .negated ↔ mm < 1000) := by
  simp only [strip]
  split <;> simp_all <;> omega

theorem highway_width_pair (l r : Nat) :
    roadsideWidths.expected (some l) (some r) =
      if min l r < 1000 then .negated else .established := by
  simp only [roadsideWidths, strip]
  split <;> split <;> split <;> first | rfl | omega

theorem highway_width_missing (w : Option Nat) :
    roadsideWidths.expected none w = roadsideWidths.expected w none ∧
    roadsideWidths.expected w none =
      (if ∃ n, w = some n ∧ n < 1000 then .negated else .undetermined) := by
  cases w with
  | none => simp [roadsideWidths, strip]; rfl
  | some n =>
    simp [roadsideWidths, strip]
    split <;> split <;> first | exact ⟨rfl, rfl⟩ | omega

theorem highway_width_edge (n : Nat) (h : 1000 ≤ n) :
    roadsideWidths.expected (some 999) (some n) = .negated ∧
    roadsideWidths.expected (some 1000) (some n) = .established ∧
    roadsideWidths.expected (some 1001) (some n) = .established := by
  simp only [highway_width_pair]
  split <;> split <;> split <;> first | exact ⟨rfl, rfl, rfl⟩ | omega

/-- 养护过程与经常保持良好技术状态分别核实。 -/
@[legal_model] def upkeep :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 35 "1"
       "公路管理机构应当按照国务院交通主管部门规定的技术规范和操作规程对公路进行养护，保证公路经常处于良好的技术状态。"
     methods := [.literal]
     conclusion := "过程并查技术规范与操作规程，综合核查还要看经常性的技术状态。"
     scopeNote := "只查公路管理机构的养护要求，不从一次检测推定经常状态或过错。"
     externalFacts := ["遵守指定技术规范、遵守指定操作规程、经常处于良好技术状态。"] },
   fun technical procedure condition =>
     let process := technical.and procedure
     (process, process.and condition)⟩

theorem highway_upkeep_checks (t p c : FactStatus) :
    ((upkeep.expected t p c).1 = .established ↔ t = .established ∧ p = .established) ∧
    ((upkeep.expected t p c).1 = .negated ↔ t = .negated ∨ p = .negated) ∧
    ((upkeep.expected t p c).2 = .established ↔
      t = .established ∧ p = .established ∧ c = .established) ∧
    ((upkeep.expected t p c).2 = .negated ↔
      t = .negated ∨ p = .negated ∨ c = .negated) := by
  cases t <;> cases p <;> cases c <;> decide

/-- 第39条第2款只解除路线、方向上的特定限制。 -/
@[legal_model] def routeException : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 39 "2"
       "公路养护车辆进行作业时，在不影响过往车辆通行的前提下，其行驶路线和方向不受公路标志、标线限制；"
     methods := [.literal]
     conclusion := "正在作业且不影响过往车辆通行，才具备本款路线和方向例外。"
     scopeNote := "限公路养护车辆，不判过往车辆避让或其他通行条件。"
     externalFacts := ["正在作业、影响过往车辆通行。"] },
   fun working interferes => working.and interferes.not⟩

theorem highway_route_limits (w i : FactStatus) :
    (routeException.expected w i = .established ↔ w = .established ∧ i = .negated) ∧
    (routeException.expected w i = .negated ↔ w = .negated ∨ i = .established) := by
  cases w <;> cases i <;> decide

/-- 通行影响限于该养护工程施工所致。输出两端设标义务及已触发而设置不全的情形。 -/
@[legal_model] def constructionSigns :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 39 "3"
       "公路养护工程施工影响车辆、行人通行时，施工单位应当依照本法第三十二条的规定办理。"
     supporting := [⟨endSigns.reading.source, .relatedProvision, "改建的直接依据和养护施工转引的标志要求。"⟩]
     methods := [.literal, .systematic]
     conclusion := "改建直接适用。养护施工影响任一类通行即转引，不要求车辆和行人同时受影响。"
     scopeNote := "施工单位两端设标义务。车辆行驶例外不免除此义务。"
     externalFacts := ["改建公路、养护施工影响车辆、养护施工影响行人、两端各两类标志。"] },
   fun rebuild vehicles pedestrians a b c d =>
     let duty := rebuild.or (vehicles.or pedestrians)
     (duty, duty.and (endSigns.expected a b c d).not)⟩

theorem highway_sign_trigger (r v p : FactStatus) (a b c d) :
    ((constructionSigns.expected r v p a b c d).1 = .established ↔
      r = .established ∨ v = .established ∨ p = .established) ∧
    ((constructionSigns.expected r v p a b c d).1 = .negated ↔
      r = .negated ∧ v = .negated ∧ p = .negated) := by
  change (r.or (v.or p) = _ ↔ _) ∧ (r.or (v.or p) = _ ↔ _)
  cases r <;> cases v <;> cases p <;> decide

theorem highway_missing_signs (r v p a b c d : FactStatus) :
    let trigger := r.or (v.or p)
    let signs := endSigns.expected a b c d
    ((constructionSigns.expected r v p a b c d).2 = .established ↔
      trigger = .established ∧ signs = .negated) ∧
    ((constructionSigns.expected r v p a b c d).2 = .negated ↔
      trigger = .negated ∨ signs = .established) := by
  simp only [constructionSigns]
  generalize r.or (v.or p) = t
  generalize endSigns.expected a b c d = s
  cases t <;> cases s <;> decide

/-- 仅行人受影响且末端缺安全标志。作业车的路线例外与施工单位设标欠缺并存。 -/
theorem highway_pedestrian_only (a b c : FactStatus) :
    routeException.expected .established .negated = .established ∧
    constructionSigns.expected .negated .negated .established a b c .negated =
      (.established, .established) := by
  cases a <;> cases b <;> cases c <;> decide

@[legal_model, legal_non_action] inductive Terrain where
  | slope | wasteland
  deriving DecidableEq, Repr

@[legal_model] def terrainList : LegalModel (List Terrain) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 41 "1"
       "公路用地范围内的山坡、荒地，由公路管理机构负责水土保持。"
     methods := [.literal]
     conclusion := "山坡、荒地各自可构成适用对象。"
     scopeNote := "限第41条的地形范围。" },
   [.slope, .wasteland]⟩

@[legal_model] def terrainTerms : LegalModel.EnumerationMapping terrainList :=
  { entries := [("山坡", [.slope]), ("荒地", [.wasteland])] }

@[legal_model] def conservation :
    LegalModel (FactStatus → (Terrain → FactStatus) → FactStatus) :=
  ⟨{ source := terrainList.reading.source
     methods := [.literal]
     conclusion := "公路管理机构负责水土保持须有用地范围与地形两方面依据。"
     scopeNote := "只查本条责任范围，不认定其他法上的义务或责任履行。"
     externalFacts := ["该地块是否在公路用地内，是否为山坡、荒地。"] },
   fun inside kind => inside.and ((kind .slope).or (kind .wasteland))⟩

theorem highway_terrain_scope (i : FactStatus) (k : Terrain → FactStatus) :
    (conservation.expected i k = .established ↔
      i = .established ∧ (k .slope = .established ∨ k .wasteland = .established)) ∧
    (conservation.expected i k = .negated ↔
      i = .negated ∨ (k .slope = .negated ∧ k .wasteland = .negated)) := by
  change (i.and ((k .slope).or (k .wasteland)) = _ ↔ _) ∧
    (i.and ((k .slope).or (k .wasteland)) = _ ↔ _)
  generalize k .slope = s
  generalize k .wasteland = w
  cases i <;> cases s <;> cases w <;> decide

theorem highway_width_not_boundary (l r : Nat) (hl : 1000 ≤ l) (hr : 1000 ≤ r)
    (k : Terrain → FactStatus) (hs : k .slope = .established) :
    roadsideWidths.expected (some l) (some r) = .established ∧
    conservation.expected .undetermined k = .undetermined := by
  rw [highway_width_pair, ite_eq_right (by omega)]
  change _ ∧ FactStatus.and .undetermined ((k .slope).or (k .wasteland)) = _
  rw [hs]
  cases k .wasteland <;> exact ⟨rfl, rfl⟩

example : facilityDuties.expected .other (fun _ => .established) .negated
    .established .undetermined .established = (.established, .negated) := rfl

example : constructionSigns.expected .negated .undetermined .negated
    .established .established .established .negated = (.undetermined, .undetermined) := rfl

-- 按原文次序锁定主法源及支持条款。
example :
    [facilities.reading.source.provision, facilityDuties.reading.source.provision,
     endSigns.reading.source.provision, strip.reading.source.provision,
     roadsideWidths.reading.source.provision, upkeep.reading.source.provision,
     routeException.reading.source.provision, constructionSigns.reading.source.provision,
     terrainList.reading.source.provision, conservation.reading.source.provision].map
       (fun p => (p.article, p.paragraph)) =
    [(31, "1"), (31, "1"), (32, "1"), (34, "1"), (34, "1"), (35, "1"),
     (39, "2"), (39, "3"), (41, "1"), (41, "1")] := rfl

example :
    [facilities.reading.supporting, facilityDuties.reading.supporting,
     endSigns.reading.supporting, strip.reading.supporting,
     roadsideWidths.reading.supporting, upkeep.reading.supporting,
     routeException.reading.supporting, constructionSigns.reading.supporting,
     terrainList.reading.supporting, conservation.reading.supporting].map
       (fun xs => xs.map (fun s => (s.source.provision.article, s.source.provision.paragraph))) =
    [[], [(31, "1")], [], [], [], [], [], [(32, "1")], [], []] := rfl

end CnLaw.Semantics.HighwayMaintenance
