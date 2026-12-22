import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政诉讼法》履行、确认和变更判决
2017-07-01 施行版，第72、73条，第74条第2款第3项，第75至77条。
https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_58ff765df1624075b6da5507fe438b38.html

逐项核验人民法院在行政案件中对同一被告、同一争议的裁判依据。
先查履行与给付，再查确认及其后果，最后区分变更权限与不利变更限制。
各项只回答所列依据能否成立。事实以法院认定为准，未核定与明确否定分开。
-/

namespace CnLaw.Semantics.AdministrativeLitigation.JudgmentRelief
open CnLaw CnLaw.Organization

/-- 法定职责与未实施所请求行为分开核定。 -/
@[legal_model] def dutyOrder : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 72 "1"
       "人民法院经过审理，查明被告不履行法定职责的，判决被告在一定期限内履行。"
     methods := [.literal]
     conclusion := "经审理查明职责存在且被告未履行，具备限期履行的一般根据。"
     scopeNote := "期限长短、是否尚需调查裁量另核，判决履行无意义的情形见后。"
     externalFacts := ["被告是否负有该法定职责、是否未作所请求的行为。"] },
   fun duty omitted => duty.and omitted⟩

theorem dutyOrder_findings (d o : FactStatus) :
    (dutyOrder.expected d o = .established ↔ d = .established ∧ o = .established) ∧
    (dutyOrder.expected d o = .negated ↔ d = .negated ∨ o = .negated) := by
  cases d <;> cases o <;> decide

/-- 对一项给付分别查其法律根据和义务归属，不从一般不作为推定给付。 -/
@[legal_model] def paymentOrder : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 73 "1"
       "人民法院经过审理，查明被告依法负有给付义务的，判决被告履行给付义务。"
     methods := [.literal]
     conclusion := "给付依法应付且由本案被告承担时，具备判决被告给付的根据。"
     scopeNote := "审理中针对具体给付核定，不推算金额或期限。"
     externalFacts := ["本案给付是否依法应付、相应给付主体是否为被告。"] },
   fun payable defendant => payable.and defendant⟩

theorem paymentOrder_findings (p b : FactStatus) :
    (paymentOrder.expected p b = .established ↔ p = .established ∧ b = .established) ∧
    (paymentOrder.expected p b = .negated ↔ p = .negated ∨ b = .negated) := by
  cases p <;> cases b <;> decide

/-- 一般履职根据与给付根据可以分别成立，不能仅由一方推出另一方。 -/
theorem duty_payment_separation (x : FactStatus) :
    (dutyOrder.expected .established .established, paymentOrder.expected x .established) =
      (.established, x) ∧
    (dutyOrder.expected .established x, paymentOrder.expected .established .established) =
      (x, .established) := by
  cases x <;> decide

/-- 迟延即使已结束也可独立进入审查。共同前提与本项的履行无意义分别核实。 -/
@[legal_model] def futileOrder :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 74 "2"
       "行政行为有下列情形之一，不需要撤销或者判决履行的，人民法院判决确认违法："
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 74 "2.3"
         "（三）被告不履行或者拖延履行法定职责，判决履行没有意义的。", .relatedProvision, "本项的两种行为和共同限制。"⟩,
       ⟨dutyOrder.reading.source, .relatedProvision, "复用法定职责和未履行判断。"⟩]
     conclusion := "不履行或拖延履行法定职责，且判决履行无意义、无需撤销或判决履行时，判决确认违法。"
     scopeNote := "只核本款第三项，不由其不成立反推须判履行。"
     externalFacts := ["法定职责、未作、迟延、判决履行无意义、无需撤销或判决履行。"] },
   fun duty omitted delayed futile unnecessary =>
     ((dutyOrder.expected duty omitted).or (duty.and delayed)).and (futile.and unnecessary)⟩

theorem futileOrder_grounds (d o l f u : FactStatus) :
    futileOrder.expected d o l f u = .established ↔
      d = .established ∧ (o = .established ∨ l = .established) ∧
      f = .established ∧ u = .established := by
  cases d <;> cases o <;> cases l <;> cases f <;> cases u <;> decide

theorem futileOrder_exclusions (d o l f u : FactStatus) :
    futileOrder.expected d o l f u = .negated ↔
      d = .negated ∨ (o = .negated ∧ l = .negated) ∨ f = .negated ∨ u = .negated := by
  cases d <;> cases o <;> cases l <;> cases f <;> cases u <;> decide

/-- 一般履行根据成立也可能须确认违法。只改变履行是否无意义，确认根据随之变化。 -/
theorem futileOrder_overlap (l f : FactStatus) :
    dutyOrder.expected .established .established = .established ∧
    futileOrder.expected .established .established l f .established = f := by
  cases l <;> cases f <;> decide

example : futileOrder.expected .established .negated .established .established .established =
    .established := by decide

/-- 两个明示例子之外仍可有其他重大且明显违法。 -/
@[legal_model] def nullityClaim :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 75 "1"
       "行政行为有实施主体不具有行政主体资格或者没有依据等重大且明显违法情形，原告申请确认行政行为无效的，人民法院判决确认无效。"
     methods := [.literal]
     conclusion := "原告申请与至少一种重大且明显违法情形合取，列举不封闭。"
     scopeNote := "仅核申请确认无效路径，两个例子均按已达重大且明显程度输入。"
     externalFacts := ["主体不具资格、没有依据、其他重大且明显违法、原告申请。"] },
   fun unqualified baseless other requested =>
     requested.and ((unqualified.or baseless).or other)⟩

theorem nullityClaim_routes (a b c r : FactStatus) :
    (nullityClaim.expected a b c r = .established ↔
      r = .established ∧ (a = .established ∨ b = .established ∨ c = .established)) ∧
    (nullityClaim.expected a b c r = .negated ↔
      r = .negated ∨ (a = .negated ∧ b = .negated ∧ c = .negated)) := by
  cases a <;> cases b <;> cases c <;> cases r <;> decide

/-- 已有确认违法或无效判决，分别核对同时责令补救的权限、依法赔偿的条件。 -/
@[legal_model] def declaratoryRelief :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 76 "1"
       "人民法院判决确认违法或者无效的，可以同时判决责令被告采取补救措施；给原告造成损失的，依法判决被告承担赔偿责任。"
     methods := [.literal]
     conclusion := "确认判决即可同时责令补救，赔偿分支另查是否给原告造成损失。"
     scopeNote := "按实际判决核验，不以具备确认条件代替已判决，不裁定赔偿数额或是否一并审理。"
     externalFacts := ["已判决确认违法或无效、被诉行为给原告造成损失。"] },
   fun declared causedLoss => (declared, declared.and causedLoss)⟩

theorem declaratoryRelief_effects (j l : FactStatus) :
    (declaratoryRelief.expected j l).1 = j ∧
    ((declaratoryRelief.expected j l).2 = .established ↔ j = .established ∧ l = .established) ∧
    ((declaratoryRelief.expected j l).2 = .negated ↔ j = .negated ∨ l = .negated) := by
  cases j <;> cases l <;> decide

theorem declaratoryRelief_loss_pending (l : FactStatus) :
    declaratoryRelief.expected .established l = (.established, l) := by
  cases l <;> decide

/-- 同一行政行为按处罚或其他行为分流。行为类别待核时不套用任一路径。 -/
@[legal_model] def variationPower :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 77 "1"
       "行政处罚明显不当，或者其他行政行为涉及对款额的确定、认定确有错误的，人民法院可以判决变更。"
     methods := [.literal]
     conclusion := "处罚查明显不当，其他行政行为查款额事项及其错误，满足时可以变更。"
     scopeNote := "只核权限，未确定行为类别时暂不选择审查标准。"
     assumptions := ["各分支仅采属于该类行为的事实。"]
     externalFacts := ["是否行政处罚、明显不当、涉及款额确定或认定、该款额判断确有错误。"] },
   fun penalty improper monetary erroneous =>
     match penalty with
     | .established => improper
     | .negated => monetary.and erroneous
     | .undetermined => .undetermined⟩

theorem variationPower_categories (i m e : FactStatus) :
    variationPower.expected .established i m e = i ∧
    variationPower.expected .undetermined i m e = .undetermined ∧
    (variationPower.expected .negated i m e = .established ↔
      m = .established ∧ e = .established) ∧
    (variationPower.expected .negated i m e = .negated ↔
      m = .negated ∨ e = .negated) := by
  cases i <;> cases m <;> cases e <;> decide

/-- 对拟作出的变更逐一审查不利效果。例外只解除本款禁止。 -/
@[legal_model] def adverseVariation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 77 "2"
       "人民法院判决变更，不得加重原告的义务或者减损原告的权益。但利害关系人同为原告，且诉讼请求相反的除外。"
     methods := [.literal]
     conclusion := "任一不利效果即受禁止，除非利害关系人同为原告且请求相反。"
     scopeNote := "针对具体变更内容，不从禁止解除推出有变更权限。"
     externalFacts := ["加重义务、减损权益、利害关系人同为原告、诉讼请求相反。"] },
   fun burden impairment joined opposed =>
     (burden.or impairment).and (joined.and opposed).not⟩

theorem adverseVariation_limits (b i j o : FactStatus) :
    (adverseVariation.expected b i j o = .established ↔
      (b = .established ∨ i = .established) ∧ (j = .negated ∨ o = .negated)) ∧
    (adverseVariation.expected b i j o = .negated ↔
      (b = .negated ∧ i = .negated) ∨ (j = .established ∧ o = .established)) := by
  cases b <;> cases i <;> cases j <;> cases o <;> decide

/-- 已具备变更权限仍可能禁止具体方案，例外也不能补足权限。 -/
theorem variationPower_not_permission_for_harm (m e i : FactStatus) :
    variationPower.expected .established .established m e = .established ∧
    adverseVariation.expected .established i .established .negated = .established ∧
    variationPower.expected .established .negated m e = .negated ∧
    adverseVariation.expected .established i .established .established = .negated := by
  cases i <;> exact ⟨rfl, rfl, rfl, rfl⟩

example : adverseVariation.expected .negated .established .established .undetermined =
    .undetermined := by decide

-- 同时固定主引与全部辅引的条款位置。
example :
    [dutyOrder.reading, paymentOrder.reading, futileOrder.reading, nullityClaim.reading,
      declaratoryRelief.reading, variationPower.reading, adverseVariation.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((72,"1"), []), ((73,"1"), []), ((74,"2"), [(74,"2.3"), (72,"1")]),
     ((75,"1"), []), ((76,"1"), []), ((77,"1"), []), ((77,"2"), [])] := rfl

end CnLaw.Semantics.AdministrativeLitigation.JudgmentRelief
