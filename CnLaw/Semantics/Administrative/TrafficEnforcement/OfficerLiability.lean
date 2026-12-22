import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国道路交通安全法》收据、扣车与执法责任
2021-04-29 第三次修正。第108条第3款、第112条第2款和第115至118条的选定分支。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html

先查拒缴与保管，再查交警的两项处分事由、决定前停职、刑事追责及赔偿。
每次针对同一主体的一件事。事实三态分别表示成立、否定和待核。
否定仅排除所查分支。主体或场景未经确认时不据此判断法律后果。
-/

namespace CnLaw.Semantics.TrafficEnforcement.OfficerLiability
open CnLaw CnLaw.Organization

/-- 通用证据处理。只有适用范围确证时才报告内部判断。 -/
@[legal_auxiliary "三态证据的适用域保护，未确认适用时不输出肯定或否定"]
def scopedFact (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

/-- 在向当事人收缴罚款时，核对其能否因未获统一收据而拒缴。 -/
@[legal_model] def receiptRefusal : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 108 "3"
       "不出具财政部门统一制发的罚款收据的，当事人有权拒绝缴纳罚款。"
     methods := [.literal]
     conclusion := "拒缴权取决于是否出具统一制发的收据，不能用任意凭条替代。"
     scopeNote := "只查本句的拒缴理由，不判断罚款决定效力。"
     externalFacts := ["向当事人收缴罚款的场景、是否出具财政部门统一制发的罚款收据。"] },
   fun collection uniform => scopedFact collection uniform.not⟩

theorem traffic_receipt_refusal_cases (c u : FactStatus) :
    (receiptRefusal.expected c u = .established ↔ c = .established ∧ u = .negated) ∧
    (receiptRefusal.expected c u = .negated ↔ c = .established ∧ u = .established) := by
  cases c <;> cases u <;> decide

/-- 同一被扣车辆。分别报告未妥善保管和违反禁用要求。 -/
@[legal_model] def custodyBreaches :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 112 "2"
       "公安机关交通管理部门对被扣留的车辆应当妥善保管，不得使用。"
     methods := [.literal]
     conclusion := "保管不善与使用分开核查，不以车辆损坏作为使用的要件。"
     scopeNote := "只查交管部门对被扣车辆的行为，不判断扣留是否合法。"
     externalFacts := ["交管部门保管被扣车辆的场景、是否妥善保管、是否使用。"] },
   fun custody proper used => (scopedFact custody proper.not, scopedFact custody used)⟩

theorem traffic_custody_independent (p u : FactStatus) :
    custodyBreaches.expected .established p u = (p.not, u) := by
  cases p <;> cases u <;> rfl

theorem traffic_custody_outside (c p u : FactStatus) (h : c ≠ .established) :
    custodyBreaches.expected c p u = (.undetermined, .undetermined) := by
  cases c <;> first | contradiction | rfl

/-- 第八项只承接依法扣留的车辆。主体为交通警察时才输出该项处分事由。 -/
@[legal_model] def vehicleGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 115 "1.8"
       "（八）使用依法扣留的车辆的；"
     supporting := [⟨.inEdition ⟨"cn_04_044", "2021-04-29"⟩ 115 "1"
       "交通警察有下列行为之一的，依法给予行政处分：", .relatedProvision, "限定主体与处分后果。"⟩]
     methods := [.literal]
     conclusion := "交通警察使用该车且该车系依法扣留即具备本项处分事由。"
     scopeNote := "不以本项否定其他处分事由，不决定处分种类。"
     externalFacts := ["交通警察身份、车辆是否系依法扣留、本人是否使用。"] },
   fun officer lawful used => scopedFact officer (lawful.and used)⟩

theorem traffic_lawful_hold_ground (o l u : FactStatus) :
    (vehicleGround.expected o l u = .established ↔
      o = .established ∧ l = .established ∧ u = .established) ∧
    (vehicleGround.expected o l u = .negated ↔
      o = .established ∧ (l = .negated ∨ u = .negated)) := by
  cases o <;> cases l <;> cases u <;> decide

/-- 部门使用事实与交警本人使用均已证实，仍不能略过依法扣留这一项。 -/
theorem traffic_use_without_proven_lawfulness (p : FactStatus) :
    (custodyBreaches.expected .established p .established).2 = .established ∧
    vehicleGround.expected .established .undetermined .established = .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 第九项。未开具时无须再查所填金额。金额真实性仅在开具时有意义。 -/
@[legal_model] def spotReceiptGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 115 "1.9"
       "（九）当场收取罚款不开具罚款收据或者不如实填写罚款额的；"
     supporting := [⟨.inEdition ⟨"cn_04_044", "2021-04-29"⟩ 115 "1"
       "交通警察有下列行为之一的，依法给予行政处分：", .relatedProvision, "限定主体与处分后果。"⟩]
     methods := [.literal]
     conclusion := "当场收款时，未开收据或未如实填额任一成立即可。"
     scopeNote := "仅核本项。开具与向当事人出具统一收据分别取证。"
     externalFacts := ["交通警察身份、当场收款、是否开具罚款收据、如开具则是否如实填额。"] },
   fun officer spot issued accurate =>
     scopedFact officer (spot.and (issued.and accurate).not)⟩

theorem traffic_spot_receipt_alternatives (o s i a : FactStatus) :
    (spotReceiptGround.expected o s i a = .established ↔
      o = .established ∧ s = .established ∧ (i = .negated ∨ a = .negated)) ∧
    (spotReceiptGround.expected o s i a = .negated ↔
      o = .established ∧ (s = .negated ∨ (i = .established ∧ a = .established))) := by
  cases o <;> cases s <;> cases i <;> cases a <;> decide

/-- 统一收据已开具并出示，但金额失实。 -/
theorem traffic_false_amount_with_receipt :
    receiptRefusal.expected .established .established = .negated ∧
    spotReceiptGround.expected .established .established .established .negated =
      .established := by decide

/-- 停止执行职务的时间窗口。实际处分程序另行核实。 -/
@[legal_model] def stopDutyWindow :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 116 "1"
       "依照本法第一百一十五条的规定，给予交通警察行政处分的，在作出行政处分决定前，可以停止其执行职务；"
     methods := [.literal]
     conclusion := "须属依第115条给予行政处分的情形且决定尚未作出，才有本句停职选择。"
     scopeNote := "不由单项行为自动推定处分程序，不判断禁闭。"
     externalFacts := ["交通警察身份、是否依第115条给予处分、截至核查时是否已作出决定。"] },
   fun officer proceeding decided => scopedFact officer (proceeding.and decided.not)⟩

theorem traffic_predecision_stop (o p d : FactStatus) :
    (stopDutyWindow.expected o p d = .established ↔
      o = .established ∧ p = .established ∧ d = .negated) ∧
    (stopDutyWindow.expected o p d = .negated ↔
      o = .established ∧ (p = .negated ∨ d = .established)) := by
  cases o <;> cases p <;> cases d <;> decide

/-- 第117条只取滥用职权分支。构成犯罪须就同一行为另行核定。 -/
@[legal_model] def abuseProsecution :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 117 "1"
       "交通警察利用职权非法占有公共财物，索取、收受贿赂，或者滥用职权、玩忽职守，构成犯罪的，依法追究刑事责任。"
     methods := [.literal]
     conclusion := "仅就滥用职权核验，必须同时构成犯罪才触发该分支刑事追责。"
     scopeNote := "不判断罪名或刑罚，不从行政处分推定犯罪。"
     externalFacts := ["交通警察身份、是否滥用职权、该行为是否构成犯罪。"] },
   fun officer abuse crime => scopedFact officer (abuse.and crime)⟩

theorem traffic_abuse_crime_required (o b c : FactStatus) :
    (abuseProsecution.expected o b c = .established ↔
      o = .established ∧ b = .established ∧ c = .established) ∧
    (abuseProsecution.expected o b c = .negated ↔
      o = .established ∧ (b = .negated ∨ c = .negated)) := by
  cases o <;> cases b <;> cases c <;> decide

/-- 从第八项原始事实追到赔偿。因果事实指该次使用给当事人造成损失。 -/
@[legal_model] def vehicleCompensation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_044", "2021-04-29"⟩ 118 "1"
       "公安机关交通管理部门及其交通警察有本法第一百一十五条所列行为之一，给当事人造成损失的，应当依法承担赔偿责任。"
     supporting := [⟨vehicleGround.reading.source, .relatedProvision, "使用依法扣留车辆的行为。"⟩]
     methods := [.literal, .systematic]
     conclusion := "交警有第八项行为且该行为致当事人损失，才触发本路径的赔偿责任。"
     scopeNote := "仅核交警使用车辆一路，不分配最终赔偿主体或数额，不要求已有处分决定。"
     assumptions := ["否认使用与确认该次使用致损同时输入时，赔偿待核。"]
     externalFacts := ["交警身份、依法扣留、本人使用、该次使用致当事人损失。"] },
   fun officer lawful used causedLoss =>
     if used = .negated ∧ causedLoss = .established then .undetermined
     else scopedFact officer ((vehicleGround.expected officer lawful used).and causedLoss)⟩

theorem traffic_vehicle_loss_required (o l u h : FactStatus) :
    (vehicleCompensation.expected o l u h = .established ↔
      o = .established ∧ l = .established ∧ u = .established ∧ h = .established) ∧
    (vehicleCompensation.expected o l u h = .negated ↔
      o = .established ∧ ¬ (u = .negated ∧ h = .established) ∧
      (l = .negated ∨ u = .negated ∨ h = .negated)) := by
  cases o <;> cases l <;> cases u <;> cases h <;> decide

theorem traffic_ground_before_loss_review (h : FactStatus) :
    vehicleGround.expected .established .established .established = .established ∧
    vehicleCompensation.expected .established .established .established h = h := by
  cases h <;> exact ⟨rfl, rfl⟩

theorem traffic_conflicting_use_evidence (o l : FactStatus) :
    vehicleCompensation.expected o l .negated .established = .undetermined := by rfl

example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    let refs := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (pos r.source, r.supporting.map (fun x => pos x.source))
    [refs receiptRefusal.reading, refs custodyBreaches.reading, refs vehicleGround.reading,
     refs spotReceiptGround.reading, refs stopDutyWindow.reading, refs abuseProsecution.reading,
     refs vehicleCompensation.reading] =
    [((108,"3"), []), ((112,"2"), []), ((115,"1.8"), [(115,"1")]),
     ((115,"1.9"), [(115,"1")]), ((116,"1"), []), ((117,"1"), []),
     ((118,"1"), [(115,"1.8")])] := by rfl

end CnLaw.Semantics.TrafficEnforcement.OfficerLiability
