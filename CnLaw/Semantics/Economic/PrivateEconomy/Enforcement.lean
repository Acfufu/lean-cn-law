import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Economic.PrivateEconomy.MarketSafeguards

/-!
# 《中华人民共和国民营经济促进法》涉企执法与违法措施的责任
2025-04-30 通过，2025-05-20 施行。https://www.stats.gov.cn/gk/tjfg/xgfxfg/202506/t20250609_1960123.html

第50至52、54、60、72条。每次检查同一事件，适用性包括主体、对象与行为场景。
先查诉求处理、处罚和抽查，再查信用修复、人身自由限制及两类违法执法后果。
三值中的否定只排除所问条件。对主体不符或未核的输入不作个案判断。
-/

namespace CnLaw.Semantics.PrivateEconomy.Enforcement
open CnLaw CnLaw.Organization
open CnLaw.Semantics.AdministrativePenalty.DecisionRules
open CnLaw.Semantics.PrivateEconomy.MarketSafeguards

@[legal_auxiliary "仅在适用性确证时传递输入值，否则保留未定"]
private def scopedResult (a v : FactStatus) : FactStatus :=
  if a = .established then v else .undetermined

@[legal_auxiliary "适用性筛选后确证的充要条件"]
private theorem scoped_iff (a v : FactStatus) :
    scopedResult a v = .established ↔ a = .established ∧ v = .established := by
  cases a <;> cases v <;> decide

/-- 同一诉求，先判断及时响应、处置义务，再查已触发却未完整履行。 -/
@[legal_model] def requestHandling :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 50 "1"
        "行政机关开展执法活动应当避免或者尽量减少对民营经济组织正常生产经营活动的影响，并对其合理、合法诉求及时响应、处置。"
     methods := [.literal]
     conclusion := "合理且合法的诉求同时要求及时响应和及时处置，仅回复不足。"
     scopeNote := "限行政机关执法中民营经济组织的诉求。不判减扰义务或诉求应否获准。"
     externalFacts := ["主体和场景、合理性、合法性、是否及时响应、是否及时处置。"] },
   fun a reasonable lawful reply handle =>
     let duty := scopedResult a (reasonable.and lawful)
     (duty, scopedResult a (duty.and (reply.and handle).not))⟩

theorem request_duty (a r l p h : FactStatus) :
    (requestHandling.expected a r l p h).1 = .established ↔
      a = .established ∧ r = .established ∧ l = .established := by
  simp only [requestHandling, scoped_iff, FactStatus.and_eq_established_iff]

theorem request_gap_status (a r l p h : FactStatus) :
    (requestHandling.expected a r l p h).2 =
      if a = .established then (r.and l).and (p.not.or h.not) else .undetermined := by
  have missed : (p.and h).not = p.not.or h.not := by cases p <;> cases h <;> rfl
  simp only [requestHandling, missed]
  cases a <;> rfl

theorem request_gap_iff (a r l p h : FactStatus) :
    (requestHandling.expected a r l p h).2 = .established ↔
      a = .established ∧ r = .established ∧ l = .established ∧
        (p = .negated ∨ h = .negated) := by
  have missed : (p.and h).not = .established ↔ p = .negated ∨ h = .negated := by
    cases p <;> cases h <;> decide
  simp only [requestHandling, scoped_iff, FactStatus.and_eq_established_iff, missed,
    and_assoc, and_self_left]

-- 只查处置会漏掉未及时响应，第二项误为否定。
example : requestHandling.expected .established .established .established .negated
    .established = (.established, .established) := by rfl

theorem reply_alone (h : FactStatus) :
    (requestHandling.expected .established .established .established .established h).2 =
      h.not := by cases h <;> rfl

/-- 相当性综合评价的四个方面，均由外部评价，不对四者赋予分值。 -/
@[legal_model, legal_non_action] inductive Factor where
  | facts | nature | circumstances | harm
  deriving DecidableEq

@[legal_model] def factors : LegalModel (List Factor) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 51 "1"
        "对违法行为依法需要实施行政处罚或者采取其他措施的，应当与违法行为的事实、性质、情节以及社会危害程度相当。"
     methods := [.literal]
     conclusion := "社会危害程度与事实、性质、情节一并纳入相当性评价。"
     scopeNote := "依法需要行政处罚或其他措施时适用。" },
   [.facts, .nature, .circumstances, .harm]⟩

@[legal_model] def factorsMapping : LegalModel.EnumerationMapping factors where
  entries := [("事实", [.facts]), ("性质", [.nature]), ("情节", [.circumstances]),
    ("社会危害程度", [.harm])]

@[legal_model] def proportionality :
    LegalModel (FactStatus → FactStatus → FactStatus → (Factor → FactStatus) → FactStatus) :=
  ⟨{ source := factors.reading.source
     methods := [.literal]
     conclusion := "依法需要任一类措施时，核查综合判断在全部列明方面是否相当。"
     scopeNote := "两类都不需要或需要性未明时不评价，不据相当性推导处罚权。"
     externalFacts := ["涉企违法场景、处罚需要、其他措施需要、同一拟采取措施在各方面的评价。"] },
   fun a penalty other fit =>
     scopedResult (a.and (penalty.or other)) (FactStatus.all (factors.expected.map fit))⟩

theorem proportion_iff (a p o : FactStatus) (f : Factor → FactStatus) :
    proportionality.expected a p o f = .established ↔
      a = .established ∧ (p = .established ∨ o = .established) ∧
      ∀ k, f k = .established := by
  have any (x y : FactStatus) : x.or y = .established ↔
      x = .established ∨ y = .established := by cases x <;> cases y <;> decide
  have mem (k : Factor) : k ∈ factors.expected := by cases k <;> decide
  simp [proportionality, scoped_iff, FactStatus.and_eq_established_iff,
    FactStatus.all_eq_established_iff, any, mem, and_assoc]

theorem other_measure_harm (v : FactStatus) :
    proportionality.expected .established .negated .established
      (fun k => if k = .harm then v else .established) = v := by cases v <;> rfl

/-- 第51条转引。核对已经作出的行政处罚是否抵触必须不罚规则，
另列仅有裁量不罚根据的情形。两项都不判断最终处罚是否合法。 -/
@[legal_model] def penaltyReview :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 51 "1"
        "违法行为具有《中华人民共和国行政处罚法》规定的从轻、减轻或者不予处罚情形的，依照其规定从轻、减轻或者不予处罚。"
     supporting := [⟨correction.reading.source, .relatedProvision, "改正后的两类不罚根据。"⟩,
       ⟨noFault.reading.source, .relatedProvision, "另核无过错举证及特别规定。"⟩]
     methods := [.systematic]
     conclusion := "已处罚且有强制不罚根据才标记抵触。仅可不罚时仍须另审裁量。"
     scopeNote := "限民营经济组织及其经营者的行政处罚审查，只查行政处罚法第33条前两款。"
     assumptions := ["沿用被引模型的实际轻微危害口径。矛盾的后果记录不作综合判断。"]
     externalFacts := ["主体与违法场景、是否已罚、行为轻微、初次、及时改正、无危害、实际轻微危害、无过错举证充分、特别规定。"] },
   fun a imposed minor first timely harmless slight proof special =>
     let g := correction.expected minor first timely harmless slight
     let must := g.1.or (noFault.expected proof special)
     if a = .established ∧ ¬ (harmless = .established ∧ slight = .established) then
       (imposed.and must, must.not.and g.2)
     else (.undetermined, .undetermined)⟩

theorem imposed_first (minor : FactStatus) :
    let review := penaltyReview.expected .established .established minor .established
      .established .negated .established
    review .negated .negated = (.negated, .established) ∧
    review .established .negated = (.established, .negated) ∧
    review .established .undetermined = (.undetermined, .undetermined) := by
  cases minor <;> exact ⟨rfl, rfl, rfl⟩

theorem mandatory_conflict (i f p s : FactStatus) :
    penaltyReview.expected .established i .established f .established .established
      .negated p s = (i, .negated) := by
  cases i <;> cases f <;> rfl

theorem conflicting_harm (a i m f t p s : FactStatus) :
    penaltyReview.expected a i m f t .established .established p s =
      (.undetermined, .undetermined) := by cases a <;> rfl

example : penaltyReview.expected .established .established .negated .established
    .negated .negated .established .negated .negated = (.negated, .negated) := by decide

/-- 市场监管领域相关部门的行政检查。分别输出通常抽查要求是否适用、
该要求下是否完成双随机、是否及时公开抽查事项及查处结果。 -/
@[legal_model] def inspection :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 52 "2"
        "除直接涉及公共安全和人民群众生命健康等特殊行业、重点领域依法依规实行全覆盖的重点监管外，市场监管领域相关部门的行政检查应当通过随机抽取检查对象、随机选派执法检查人员的方式进行，抽查事项及查处结果及时向社会公开。"
     methods := [.literal]
     conclusion := "特殊行业或重点领域还须依法依规实行全覆盖重点监管才进入例外。对象和人员均须随机。"
     scopeNote := "仅查通常抽查路径，例外下不推断公开义务消失。不穷尽特殊行业。"
     externalFacts := ["市场监管检查主体和场景、特殊行业或重点领域、依法依规全覆盖重点监管、对象随机、人员随机、两类信息各自及时公开。"] },
   fun a sector full target staff matters results =>
     let ordinary := scopedResult a (sector.and full).not
     (ordinary, scopedResult ordinary (target.and staff),
       scopedResult ordinary (matters.and results))⟩

theorem ordinary_check (a s f t i m r : FactStatus) :
    (inspection.expected a s f t i m r).1 = .established ↔
      a = .established ∧ (s = .negated ∨ f = .negated) := by
  simp only [inspection, scoped_iff]
  cases a <;> cases s <;> cases f <;> decide

theorem ordinary_random_status (a s f t i m r : FactStatus)
    (ho : (inspection.expected a s f t i m r).1 = .established) :
    (inspection.expected a s f t i m r).2.1 = t.and i := by
  simp only [inspection] at ho ⊢
  rw [ho]
  rfl

theorem ordinary_publication_status (a s f t i m r : FactStatus)
    (ho : (inspection.expected a s f t i m r).1 = .established) :
    (inspection.expected a s f t i m r).2.2 = m.and r := by
  simp only [inspection] at ho ⊢
  rw [ho]
  rfl

-- 普通行业只随机抽对象，若忽略选派人员会把第二项误判为肯定。
example : inspection.expected .established .negated .negated .established .negated
    .established .established = (.established, .negated, .established) := by rfl

theorem exception_pending (f t i m r : FactStatus) (h : f ≠ .negated) :
    (inspection.expected .established .established f t i m r).2 =
      (.undetermined, .undetermined) := by
  cases f <;> first | rfl | contradiction

theorem independent_checks (t i m r : FactStatus) :
    let result := (inspection.expected .established .established .negated t i m r).2
    (result.1 = .established ↔ t = .established ∧ i = .established) ∧
    (result.2 = .established ↔ m = .established ∧ r = .established) :=
  ⟨FactStatus.and_eq_established_iff t i, FactStatus.and_eq_established_iff m r⟩

/-- 信用修复申请权。资格仅指纠正、消除影响以外仍需核验的条件。 -/
@[legal_model] def repairApplication :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 54 "2"
        "民营经济组织及其经营者纠正失信行为、消除不良影响、符合信用修复条件的，可以提出信用修复申请。"
     methods := [.literal]
     conclusion := "纠正行为、消除不良影响并满足其余修复条件，才确认可提出申请。"
     scopeNote := "限民营经济组织及其经营者，不决定申请结果或解除时点。"
     externalFacts := ["主体、行为纠正、影响消除、其余修复条件。"] },
   fun a corrected cleared eligible => scopedResult a (corrected.and (cleared.and eligible))⟩

theorem application_iff (a c d e : FactStatus) :
    repairApplication.expected a c d e = .established ↔
      a = .established ∧ c = .established ∧ d = .established ∧ e = .established := by
  simp only [repairApplication, scoped_iff, FactStatus.and_eq_established_iff]

/-- 机关依法应当修复时的履行要求，单独核实义务已到履行阶段。 -/
@[legal_model] def repairSteps :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 54 "2"
        "有关国家机关应当依法及时解除惩戒措施，移除或者终止失信信息公示，并在相关公共信用信息平台实现协同修复。"
     methods := [.literal]
     conclusion := "移除与终止公示可择一，解除惩戒和相关平台协同修复另须落实。"
     scopeNote := "不从申请资格推定机关已经负有具体履行义务。"
     externalFacts := ["有关国家机关及履行阶段、依法及时解除、移除、终止公示、相关平台协同修复。"] },
   fun a lifted removed stopped synced =>
     scopedResult a (lifted.and ((removed.or stopped).and synced))⟩

theorem repair_iff (a l r t s : FactStatus) :
    repairSteps.expected a l r t s = .established ↔
      a = .established ∧ l = .established ∧
      (r = .established ∨ t = .established) ∧ s = .established := by
  have alt : r.or t = .established ↔ r = .established ∨ t = .established := by
    cases r <;> cases t <;> decide
  simp only [repairSteps, scoped_iff, FactStatus.and_eq_established_iff, alt]

/-- 第60条两句分别核查。调查或要求协助调查时的减扰不能替代限制自由的法定手续。 -/
@[legal_model] def investigation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 60 "1"
        "国家机关及其工作人员依法开展调查或者要求协助调查，应当避免或者尽量减少对正常生产经营活动产生影响。实施限制人身自由的强制措施，应当严格依照法定权限、条件和程序进行。"
     methods := [.literal]
     conclusion := "调查或要求协助调查时核查减扰。实施限制人身自由的强制措施另查权限、条件与程序。"
     scopeNote := "限国家机关及其工作人员。第二句不以另有调查为前提。"
     externalFacts := ["主体、依法调查或要求协助调查、避免或尽量减少影响、实施限制自由措施、权限、条件、程序。"] },
   fun a inquiry minimized restriction power conditions procedure =>
     (scopedResult (a.and inquiry) minimized,
       scopedResult (a.and restriction) (power.and (conditions.and procedure)))⟩

theorem liberty_iff (a i m r p c d : FactStatus) :
    (investigation.expected a i m r p c d).2 = .established ↔
      a = .established ∧ r = .established ∧ p = .established ∧
      c = .established ∧ d = .established := by
  simp only [investigation, scoped_iff, FactStatus.and_eq_established_iff, and_assoc]

theorem minimal_disruption (d : FactStatus) :
    investigation.expected .established .established .established .established
      .established .established d = (.established, d) := by cases d <;> rfl

example (p c d : FactStatus) :
    investigation.expected .established .negated .negated .established p c d =
      (.undetermined, p.and (c.and d)) := by rfl

/-- 第72条第一款只取已实施的查封、扣押、冻结。依次判断有权机关责令改正、
依法赔偿及对所查人员处分的依据。其他违法指同一措施另有违反法律规定的事实。 -/
@[legal_model] def propertyRemedies :
    LegalModel (Restraint → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 72 "1"
        "违反法律规定实施征收、征用或者查封、扣押、冻结等措施的，由有权机关责令改正，造成损失的，依法予以赔偿；造成不良后果或者影响的，对负有责任的领导人员和直接责任人员依法给予处分。"
     supporting := [⟨safeguardsMet.reading.source, .relatedProvision, "复用财物措施限制。"⟩]
     methods := [.systematic]
     conclusion := "违反财物措施限制或另有违法即应责令改正。赔偿另查致损，处分另查不良后果或影响及人员责任。"
     scopeNote := "不涵盖征收、征用及其他措施，不计算赔偿额。"
     externalFacts := ["已实施措施的适用性和第62条事实、其他违法、造成损失、造成不良后果或影响、属负有责任的领导人员或直接责任人员。"] },
   fun x other loss adverse responsible =>
     let breach := (safeguardsMet.expected x).not.or other
     (scopedResult x.applicable breach, scopedResult x.applicable (breach.and loss),
       scopedResult x.applicable (breach.and (adverse.and responsible)))⟩

theorem excess_remedies (x : Restraint) (k : Excess) (a : x.applicable = .established)
    (h : x.exceeded k = .established) (o l b r : FactStatus) :
    propertyRemedies.expected x o l b r = (.established, l, b.and r) := by
  simp only [propertyRemedies, any_excess x a k h, a, scopedResult, ite_true]
  change (FactStatus.established, FactStatus.established.and l,
    FactStatus.established.and (b.and r)) = _
  rw [FactStatus.established_and, FactStatus.established_and]

theorem property_compensation_status (x : Restraint) (o l b r : FactStatus) :
    (propertyRemedies.expected x o l b r).2.1 =
      if x.applicable = .established then ((safeguardsMet.expected x).not.or o).and l
      else .undetermined := by rfl

theorem property_compensation_iff (x : Restraint) (o l b r : FactStatus) :
    (propertyRemedies.expected x o l b r).2.1 = .established ↔
      x.applicable = .established ∧
      (safeguardsMet.expected x = .negated ∨ o = .established) ∧ l = .established := by
  have alt (v : FactStatus) : v.not.or o = .established ↔
      v = .negated ∨ o = .established := by cases v <;> cases o <;> decide
  simp only [propertyRemedies, scoped_iff, FactStatus.and_eq_established_iff, alt]

-- 冻结满足第62条所查要求，但同一冻结另有违法且致损。只查超限会漏判赔偿。
example : propertyRemedies.expected
    ⟨.established, .established, .established, fun _ => .established, fun _ => .negated⟩
    .established .established .negated .negated =
    (.established, .established, .negated) := by rfl

theorem property_discipline (x : Restraint) (o l b r : FactStatus) :
    (propertyRemedies.expected x o l b r).2.2 = .established ↔
      x.applicable = .established ∧
      (safeguardsMet.expected x = .negated ∨ o = .established) ∧
      b = .established ∧ r = .established := by
  have alt (v : FactStatus) : v.not.or o = .established ↔
      v = .negated ∨ o = .established := by cases v <;> cases o <;> decide
  simp only [propertyRemedies, scoped_iff, FactStatus.and_eq_established_iff, alt]

theorem outside_restraint (x : Restraint) (h : x.applicable ≠ .established)
    (o l b r : FactStatus) :
    propertyRemedies.expected x o l b r = (.undetermined, .undetermined, .undetermined) := by
  simp [propertyRemedies, scopedResult, h]

/-- 第72条第二款不单列赔偿。对同一异地财物措施可同时核查第一款。 -/
@[legal_model] def remoteRemedies :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_068", "2025-04-30"⟩ 72 "2"
        "违反法律规定实施异地执法的，由有权机关责令改正，造成不良后果或者影响的，对负有责任的领导人员和直接责任人员依法给予处分。"
     supporting := [⟨remoteCompliance.reading.source, .relatedProvision, "复用异地执法权限、条件、程序判断。"⟩]
     methods := [.systematic]
     conclusion := "违法实施异地执法应责令改正，处分还须有不良后果或者影响且人员负有责任。"
     scopeNote := "限已实施的异地执法。需要性未核或不成立时，仍核其他违法，但不推定符合第64条。"
     externalFacts := ["主体与实施、办案需要、权限、条件、程序、其他违法、不良后果或影响及个人责任。"] },
   fun a need power conditions procedure other adverse responsible =>
     let breach := (remoteCompliance.expected need power conditions procedure).not.or other
     (scopedResult a breach, scopedResult a (breach.and (adverse.and responsible)))⟩

theorem remote_correction (a n p c d o b r : FactStatus) :
    (remoteRemedies.expected a n p c d o b r).1 = .established ↔
      a = .established ∧ ((n = .established ∧
        (p = .negated ∨ c = .negated ∨ d = .negated)) ∨ o = .established) := by
  simp only [remoteRemedies, scoped_iff]
  have route : (remoteCompliance.expected n p c d).not.or o = .established ↔
      (n = .established ∧ (p = .negated ∨ c = .negated ∨ d = .negated)) ∨
        o = .established := by
    cases n <;> cases p <;> cases c <;> cases d <;> cases o <;> decide
  rw [route]

theorem other_remote_breach (n p c d b r : FactStatus) :
    remoteRemedies.expected .established n p c d .established b r =
      (.established, b.and r) := by
  have absorb (v : FactStatus) : v.or .established = .established := by cases v <;> rfl
  simp only [remoteRemedies, absorb, FactStatus.established_and]
  rfl

theorem overlapping_measures (x : Restraint) (k : Excess) (a : x.applicable = .established)
    (h : x.exceeded k = .established) (l b r : FactStatus) :
    propertyRemedies.expected x .negated l b r = (.established, l, b.and r) ∧
    remoteRemedies.expected x.applicable .established .established .established
      .negated .negated b r = (.established, b.and r) := by
  refine ⟨excess_remedies x k a h _ _ _ _, ?_⟩
  rw [a]
  cases b <;> cases r <;> rfl

-- 防止相邻条号或同条不同款误绑，尤其区分两款的赔偿依据。
example :
    [requestHandling.reading.source, proportionality.reading.source, penaltyReview.reading.source,
     inspection.reading.source, repairApplication.reading.source, repairSteps.reading.source,
     investigation.reading.source, propertyRemedies.reading.source, remoteRemedies.reading.source].map
      (fun s => (s.provision.article, s.provision.paragraph)) =
    [(50, "1"), (51, "1"), (51, "1"), (52, "2"), (54, "2"), (54, "2"),
     (60, "1"), (72, "1"), (72, "2")] := by decide

end CnLaw.Semantics.PrivateEconomy.Enforcement
