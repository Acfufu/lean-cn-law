import CnLaw.Semantics.Economic.Tourism.ScenicEntry

/-!
# 《中华人民共和国旅游法》第29至34条 · 旅行社业务许可与经营行为

2018-10-26 第二次修正并施行，沿用 ScenicEntry 登记的版别。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html

先按业务核相应许可，再分别核许可流转、保证金用途、信息质量、活动安排和采购。
每次核同一主体的一项行为。矛盾证据在对应事实处记未定。主体不符或未核时
不对该主体作结论。各项否定只否定所查要件，不判处罚、合同效力或全面合规。
-/

namespace CnLaw.Semantics.Tourism.AgencyOperations
open CnLaw CnLaw.Organization

/-- 主体须经确认。本专题只在相应主体范围内报告所查事实的法律评价。 -/
@[legal_model] def withinRole (role result : FactStatus) : FactStatus :=
  if role = .established then result else .undetermined

/-- 第一款依次列出境内、出境、边境、入境及其他旅游业务。
其他业务须有归类依据，不能用来填补分类未知。 -/
@[legal_model, legal_non_action] inductive Business where
  | domestic | outbound | border | inbound | other
  deriving DecidableEq

@[legal_model] def businesses : LegalModel (List Business) :=
  ⟨{ source := ScenicEntry.family.source .v2018 29 "1" "旅行社可以经营下列业务："
     supporting := [
       ⟨ScenicEntry.family.source .v2018 29 "1.1" "（一）境内旅游；", .relatedProvision, "第一项。"⟩,
       ⟨ScenicEntry.family.source .v2018 29 "1.2" "（二）出境旅游；", .relatedProvision, "第二项。"⟩,
       ⟨ScenicEntry.family.source .v2018 29 "1.3" "（三）边境旅游；", .relatedProvision, "第三项。"⟩,
       ⟨ScenicEntry.family.source .v2018 29 "1.4" "（四）入境旅游；", .relatedProvision, "第四项。"⟩,
       ⟨ScenicEntry.family.source .v2018 29 "1.5" "（五）其他旅游业务。", .relatedProvision, "第五项。"⟩]
     methods := [.literal]
     conclusion := "按原序保留可经营的业务类别，供第二款按项号引用。"
     scopeNote := "列入业务范围不证明已取得许可。" },
   [.domestic, .outbound, .border, .inbound, .other]⟩

@[legal_model] def businessMap : LegalModel.EnumerationMapping businesses where
  entries := [("境内旅游", [.domestic]), ("出境旅游", [.outbound]),
    ("边境旅游", [.border]), ("入境旅游", [.inbound]), ("其他旅游业务", [.other])]

/-- 对每一类业务，依次返回相应许可义务和已经营却未取得相应许可的情形。 -/
@[legal_model] def licence :
    LegalModel (FactStatus → (Business → FactStatus) → (Business → FactStatus) →
      Business → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 29 "2"
       "旅行社经营前款第二项和第三项业务，应当取得相应的业务经营许可，具体条件由国务院规定。"
     supporting := [⟨businesses.reading.source, .relatedProvision, "第一款业务范围。"⟩] ++
       businesses.reading.supporting
     methods := [.literal, .systematic]
     conclusion := "相应许可按第二、三项逐项核定，不要求同时经营两项，也不能互相替代。"
     scopeNote := "仅核本款要求，不判具体发证条件。"
     externalFacts := ["旅行社身份、各类业务的经营事实及相应许可取得情况，分类不明的项记未定。"] },
   fun agency operates holds k =>
     let duty := (FactStatus.ofBool (decide (k ∈ (businesses.expected.drop 1).take 2))).and (operates k)
     (withinRole agency duty, withinRole agency (duty.and (holds k).not))⟩

theorem agency_permit_scope (o h : Business → FactStatus) (k : Business) :
    licence.expected .established o h k =
      if k = .outbound ∨ k = .border then (o k, (o k).and (h k).not)
      else (.negated, .negated) := by
  cases k <;> simp [licence, businesses, withinRole, FactStatus.ofBool, FactStatus.established_and] <;> exact ⟨rfl, rfl⟩

theorem agency_permit_missing (o h : Business → FactStatus) (k : Business) :
    (licence.expected .established o h k).2 = .established ↔
      (k = .outbound ∨ k = .border) ∧ o k = .established ∧ h k = .negated := by
  rw [agency_permit_scope]
  split <;> rename_i hk <;> simp [hk, FactStatus.and_eq_established_iff]
  cases h k <;> simp [FactStatus.not]

/-- 第30条的其他形式须另核非法性，不能由形式不同直接推定。 -/
@[legal_model] def prohibitedTransfer :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 30 "1"
       "旅行社不得出租、出借旅行社业务经营许可证，或者以其他形式非法转让旅行社业务经营许可。"
     methods := [.literal]
     conclusion := "出租、出借许可证或其他形式非法转让许可，任一足以命中禁令。"
     scopeNote := "不从持证状态反推转让行为。"
     externalFacts := ["旅行社身份、出租、出借及其他非法转让事实。"] },
   fun agency rent lend other => withinRole agency ((rent.or lend).or other)⟩

theorem agency_transfer_routes (r l x : FactStatus) :
    (prohibitedTransfer.expected .established r l x = .established ↔
      r = .established ∨ l = .established ∨ x = .established) ∧
    (prohibitedTransfer.expected .established r l x = .negated ↔
      r = .negated ∧ l = .negated ∧ x = .negated) := by
  cases r <;> cases l <;> cases x <;> decide

/-- 第31条的交纳履行和指定用途分别核对。后一项只判断拟用款目的。 -/
@[legal_model] def deposit :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 31 "1"
       "旅行社应当按照规定交纳旅游服务质量保证金，用于旅游者权益损害赔偿和垫付旅游者人身安全遇有危险时紧急救助的费用。"
     methods := [.literal]
     conclusion := "旅行社应按规定交纳。损害赔偿是一项用途，人身安全遇险限制紧急救助费用垫付这一项。"
     scopeNote := "不判实际划付程序、余额或金额。"
     externalFacts := ["旅行社身份、按规定交纳、旅游者权益损害赔偿用途、人身安全遇险、垫付紧急救助费用用途。"] },
   fun agency paid compensation danger advance =>
     (withinRole agency paid, withinRole agency (compensation.or (danger.and advance)))⟩

theorem agency_deposit_purpose (p c d a : FactStatus) :
    (deposit.expected .established p c d a).1 = p ∧
    ((deposit.expected .established p c d a).2 = .established ↔
      c = .established ∨ d = .established ∧ a = .established) ∧
    ((deposit.expected .established p c d a).2 = .negated ↔
      c = .negated ∧ (d = .negated ∨ a = .negated)) := by
  refine ⟨rfl, ?_⟩
  cases p <;> cases c <;> cases d <;> cases a <;> decide

theorem agency_rescue_uncertain (p : FactStatus) :
    deposit.expected .established p .negated .undetermined .established =
      (p, .undetermined) := rfl

/-- 第32条只核已发布信息的真实、准确要求。返回义务触发和质量不符。 -/
@[legal_model] def publication :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 32 "1"
       "旅行社为招徕、组织旅游者发布信息，必须真实、准确"
     methods := [.literal]
     conclusion := "招徕或组织目的均可触发。真实与准确分别要求，任一明确欠缺即可认定不符。"
     scopeNote := "以一则已发布信息为对象，不推断虚假宣传或误导事实。"
     externalFacts := ["旅行社身份、招徕目的、组织目的、真实性、准确性。"] },
   fun agency solicit organize truthful accurate =>
     let duty := solicit.or organize
     (withinRole agency duty, withinRole agency (duty.and (truthful.and accurate).not))⟩

theorem agency_publication_duty (s o t a : FactStatus) :
    (publication.expected .established s o t a).1 = s.or o ∧
    ((publication.expected .established s o t a).2 = .established ↔
      (s = .established ∨ o = .established) ∧ (t = .negated ∨ a = .negated)) ∧
    ((publication.expected .established s o t a).2 = .negated ↔
      (s = .negated ∧ o = .negated) ∨ (t = .established ∧ a = .established)) := by
  cases s <;> cases o <;> cases t <;> cases a <;> decide

/-- 真实不能弥补不准确，准确性未核也不能据此认定不符。 -/
theorem agency_accuracy_matters (o : FactStatus) :
    publication.expected .established .established o .established .negated =
      (.established, .established) ∧
    publication.expected .established .established o .established .undetermined =
      (.established, .undetermined) := by cases o <;> decide

/-- 第33条逐一核对参观或参与安排。分别核旅行社和其从业人员身份。 -/
@[legal_model] def arrangement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 33 "1"
       "旅行社及其从业人员组织、接待旅游者，不得安排参观或者参与违反我国法律、法规和社会公德的项目或者活动。"
     methods := [.literal]
     conclusion := "组织或接待均在范围内。安排行为与所涉项目或活动的禁止性质须同时具备。"
     scopeNote := "项目或活动是否属于条文禁止范围整体外核，不推定每项评价均已查明。"
     assumptions := ["每次只核一个行为人。机构与其工作人员身份同时被肯定时，先核清归属。"]
     externalFacts := ["旅行社身份、其从业人员身份、组织、接待、安排参观或参与、同一对象是否属于禁止范围。"] },
   fun agency staff organize receive arranged forbidden =>
     let role := if agency = .established ∧ staff = .established then
       FactStatus.undetermined else agency.or staff
     withinRole role ((organize.or receive).and (arranged.and forbidden))⟩

theorem agency_arrangement_test (o r a f : FactStatus) :
    (arrangement.expected .established .negated o r a f = .established ↔
      (o = .established ∨ r = .established) ∧ a = .established ∧ f = .established) ∧
    (arrangement.expected .established .negated o r a f = .negated ↔
      (o = .negated ∧ r = .negated) ∨ a = .negated ∨ f = .negated) := by
  cases o <;> cases r <;> cases a <;> cases f <;> decide

/-- 只要身份不冲突，已确认其中一种即足以进入同一禁令。二者均未确认则待核。 -/
theorem agency_staff_scope (g s o r a f : FactStatus) :
    arrangement.expected g s o r a f =
      if (g = .established ∧ s ≠ .established) ∨ (s = .established ∧ g ≠ .established)
      then arrangement.expected .established .negated o r a f
      else .undetermined := by
  cases g <;> cases s <;> rfl

/-- 第34条逐笔检查产品或服务订单，不从供应商资质推断项目本身是否合法。 -/
@[legal_model] def procurement :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ScenicEntry.family.source .v2018 34 "1"
       "旅行社组织旅游活动应当向合格的供应商订购产品和服务。"
     methods := [.literal]
     conclusion := "旅行社组织旅游活动时负有选用合格供应商的义务。另查是否已向不合格供应商下单。"
     scopeNote := "逐个产品或服务核对，不要求同一笔兼含两者。"
     externalFacts := ["旅行社身份、组织旅游活动、实际订购、该供应商相应资格。"] },
   fun agency organize ordered qualified =>
     (withinRole agency organize, withinRole agency (organize.and (ordered.and qualified.not)))⟩

theorem agency_procurement_test (o b q : FactStatus) :
    (procurement.expected .established o b q).1 = o ∧
    ((procurement.expected .established o b q).2 = .established ↔
      o = .established ∧ b = .established ∧ q = .negated) ∧
    ((procurement.expected .established o b q).2 = .negated ↔
      o = .negated ∨ b = .negated ∨ q = .established) := by
  cases o <;> cases b <;> cases q <;> decide

/-- 同一旅行社只接待、不组织。禁止安排仍可命中，组织者采购义务未触发。 -/
theorem agency_reception_only (b q : FactStatus) :
    arrangement.expected .established .negated .negated .established .established .established =
      .established ∧
    procurement.expected .established .negated b q = (.negated, .negated) := by
  cases b <;> cases q <;> decide

/-- 旅行社身份为否或未定时不作旅行社评价。第33条此处固定为非从业人员。 -/
theorem agency_role_guard (s : FactStatus) (hs : s ≠ .established)
    (o h : Business → FactStatus) (k : Business) (a b c d : FactStatus) :
    licence.expected s o h k = (.undetermined, .undetermined) ∧
    prohibitedTransfer.expected s a b c = .undetermined ∧
    deposit.expected s a b c d = (.undetermined, .undetermined) ∧
    publication.expected s a b c d = (.undetermined, .undetermined) ∧
    arrangement.expected s .negated a b c d = .undetermined ∧
    procurement.expected s a b c = (.undetermined, .undetermined) := by
  cases s <;> first | contradiction | exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

-- 只有出境许可，不能覆盖正在经营的边境业务。
example : licence.expected .established (fun _ => .established)
    (fun k => if k = .outbound then .established else .negated) .border =
    (.established, .established) := rfl

-- 按主法源顺序锁定条款及所引各项。
example :
    [businesses.reading, licence.reading, prohibitedTransfer.reading, deposit.reading,
      publication.reading, arrangement.reading, procurement.reading].map (fun r =>
        let p := r.source.provision
        ((p.article, p.paragraph), r.supporting.map (fun s =>
          (s.source.provision.article, s.source.provision.paragraph)))) =
    [((29,"1"), [(29,"1.1"), (29,"1.2"), (29,"1.3"), (29,"1.4"), (29,"1.5")]),
     ((29,"2"), [(29,"1"), (29,"1.1"), (29,"1.2"), (29,"1.3"), (29,"1.4"), (29,"1.5")]),
     ((30,"1"), []), ((31,"1"), []), ((32,"1"), []), ((33,"1"), []), ((34,"1"), [])] := rfl

end CnLaw.Semantics.Tourism.AgencyOperations
