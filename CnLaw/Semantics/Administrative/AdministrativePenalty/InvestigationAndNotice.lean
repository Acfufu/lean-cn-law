import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政处罚法》调查取证与决定书手续
2021年修订，2021-07-15施行。第52、54–56、59、61条的部分程序要件。
https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html

每次核对同一案件、同一程序行为。先确认各规则注明的主体和场景，未能确认
或证据相互矛盾的事实用未定表示。各结论只针对指定环节，不判断处罚整体效力。
-/

namespace CnLaw.Semantics.AdministrativePenalty.InvestigationAndNotice
open CnLaw CnLaw.Organization

/-- 已当场决定。依次返回拒签注明义务、该义务已发生但决定书上仍缺注明。 -/
@[legal_model] def refusalEntry :
    LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 52 "1"
        "当事人拒绝签收的，应当在行政处罚决定书上注明。"
     methods := [.literal]
     conclusion := "拒签触发注明义务，已经注明只消除遗漏。"
     scopeNote := "限执法人员当场作出的决定。不以缺签推断拒签。"
     externalFacts := ["当事人拒签、决定书上已有拒签记载。"] },
   fun refused noted => (refused, refused.and noted.not)⟩

theorem onsite_refusal_omission (r n : FactStatus) :
    (refusalEntry.expected r n).1 = r ∧
    ((refusalEntry.expected r n).2 = .established ↔ r = .established ∧ n = .negated) ∧
    ((refusalEntry.expected r n).2 = .negated ↔ r = .negated ∨ n = .established) := by
  cases r <;> cases n <;> decide

/-- 当场决定书上执法人员的签章。 -/
@[legal_model] def officerMark : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 52 "2"
        "并由执法人员签名或者盖章。"
     methods := [.literal]
     conclusion := "执法人员签名、盖章任一即满足本句要求。"
     scopeNote := "只核执法人员签章，不代替当事人签收。"
     externalFacts := ["执法人员签名、执法人员盖章。"] },
   fun signed stamped => signed.or stamped⟩

theorem onsite_officer_alternatives (s m : FactStatus) :
    (officerMark.expected s m = .established ↔ s = .established ∨ m = .established) ∧
    (officerMark.expected s m = .negated ↔ s = .negated ∧ m = .negated) := by
  cases s <;> cases m <;> decide

/-- 调查、收集有关证据的强制要求。可否当场作出由外部核定。 -/
@[legal_model] def mustInvestigate : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 54 "1"
        "除本法第五十一条规定的可以当场作出的行政处罚外，行政机关发现公民、法人或者其他组织有依法应当给予行政处罚的行为的，必须全面、客观、公正地调查，收集有关证据；"
     methods := [.literal]
     conclusion := "发现应罚行为与不属于可以当场作出的例外共同触发调查取证义务。"
     scopeNote := "仅核本句义务。例外成立不表示禁止调查。"
     externalFacts := ["行政机关发现应罚行为、该处罚可以依所引条文当场作出。"] },
   fun discovered eligible => discovered.and eligible.not⟩

theorem penalty_inquiry_exception (d e : FactStatus) :
    (mustInvestigate.expected d e = .established ↔ d = .established ∧ e = .negated) ∧
    (mustInvestigate.expected d e = .negated ↔ d = .negated ∨ e = .established) := by
  cases d <;> cases e <;> decide

/-- 普通程序调查中另查检查许可。 -/
@[legal_model] def inspectionPower : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 54 "1"
        "必要时，依照法律、法规的规定，可以进行检查。"
     methods := [.literal]
     conclusion := "检查须有必要且符合法律、法规的规定，具备两项仍只表示可以检查。"
     scopeNote := "限本款普通程序中的行政机关，不从应调查推出可以检查。"
     externalFacts := ["必要性、检查符合法律法规的规定。"] },
   fun necessary lawful => necessary.and lawful⟩

theorem penalty_inspection_conditions (n l : FactStatus) :
    (inspectionPower.expected n l = .established ↔ n = .established ∧ l = .established) ∧
    (inspectionPower.expected n l = .negated ↔ n = .negated ∨ l = .negated) := by
  cases n <;> cases l <;> decide

theorem inquiry_without_inspection (l : FactStatus) :
    mustInvestigate.expected .established .negated = .established ∧
    inspectionPower.expected .negated l = .negated := by
  cases l <;> decide

/-- 执法人员实际调查或检查时，分别核对要求出示证件和拒绝接受的权利。 -/
@[legal_model] def credentialRights :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 55 "1"
        "执法人员在调查或者进行检查时，应当主动向当事人或者有关人员出示执法证件。当事人或者有关人员有权要求执法人员出示执法证件。执法人员不出示执法证件的，当事人或者有关人员有权拒绝接受调查或者检查。"
     methods := [.literal]
     conclusion := "调查、检查任一发生即可要求出示。依本款拒绝还须不出示，无须先提出要求。"
     scopeNote := "权利人限当事人或有关人员。仅判断本款权利，不能推出可以阻挠。"
     externalFacts := ["实际调查、实际检查、执法人员实际出示证件。"] },
   fun inquiry inspection shown =>
     let active := inquiry.or inspection
     (active, active.and shown.not)⟩

theorem penalty_credential_rights (i c s : FactStatus) :
    ((credentialRights.expected i c s).1 = .established ↔ i = .established ∨ c = .established) ∧
    ((credentialRights.expected i c s).1 = .negated ↔ i = .negated ∧ c = .negated) ∧
    ((credentialRights.expected i c s).2 = .established ↔
      (i = .established ∨ c = .established) ∧ s = .negated) ∧
    ((credentialRights.expected i c s).2 = .negated ↔
      (i = .negated ∧ c = .negated) ∨ s = .established) := by
  cases i <;> cases c <;> cases s <;> decide

/-- 行政机关收集证据时，先行登记保存的许可，不代表已经采取。 -/
@[legal_model] def mayPreserve :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 56 "1"
        "在证据可能灭失或者以后难以取得的情况下，经行政机关负责人批准，可以先行登记保存"
     methods := [.literal]
     conclusion := "风险择一，另须行政机关负责人事先批准。"
     scopeNote := "限正在收集的证据，抽样取证不在此判断内。"
     externalFacts := ["可能灭失、以后难以取得、事前批准。"] },
   fun loss difficulty prior => (loss.or difficulty).and prior⟩

theorem preservation_risk_and_approval (l d a : FactStatus) :
    (mayPreserve.expected l d a = .established ↔
      (l = .established ∨ d = .established) ∧ a = .established) ∧
    (mayPreserve.expected l d a = .negated ↔
      (l = .negated ∧ d = .negated) ∨ a = .negated) := by
  cases l <;> cases d <;> cases a <;> decide

/-- 已先行登记保存并已作出处理决定。只查自保存至决定依法计入的工作日数。 -/
@[legal_model] def dispositionLimit : LegalModel (Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 56 "1"
        "并应当在七日内及时作出处理决定"
     methods := [.literal]
     conclusion := "七日内含第七日，超过才违反此上限。"
     scopeNote := "不从合限推出及时，也不以批准日替代实际保存。"
     externalFacts := ["依法核定起算、节假日和计入日数，无法核定时输入空值。"] },
   fun days => match days with
     | none => .undetermined
     | some n => if n ≤ 7 then .established else .negated⟩

theorem preservation_counted_days (n : Nat) :
    (dispositionLimit.expected (some n) = .established ↔ n ≤ 7) ∧
    (dispositionLimit.expected (some n) = .negated ↔ 8 ≤ n) := by
  simp only [dispositionLimit]
  split <;> simp <;> omega

theorem preservation_missing_count (d : Option Nat) :
    dispositionLimit.expected d = .undetermined ↔ d = none := by
  cases d with
  | none => decide
  | some n => simp only [dispositionLimit]; split <;> simp

theorem preservation_adjacent_days (n : Nat) (h : n = 7) :
    dispositionLimit.expected (some (n - 1)) = .established ∧
    dispositionLimit.expected (some n) = .established ∧
    dispositionLimit.expected (some (n + 1)) = .negated := by
  subst n
  decide

/-- 普通程序已作出的处罚决定书，核对履行事项与决定机关印章。 -/
@[legal_model] def ordinaryFormalities :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 59 "1.4"
        "（四）行政处罚的履行方式和期限；"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 59 "1"
        "行政处罚决定书应当载明下列事项：", .relatedProvision, "第四项的载明义务。"⟩,
       ⟨.inEdition ⟨"cn_04_026", "2021-07-15"⟩ 59 "2"
        "行政处罚决定书必须盖有作出行政处罚决定的行政机关的印章。", .relatedProvision, "另核决定机关印章。"⟩]
     conclusion := "先核履行方式与期限是否均已载明，再核该项和决定机关印章是否同时具备。"
     scopeNote := "仅限依本条制作的普通程序处罚决定书，其余记载事项另核。"
     externalFacts := ["载明履行方式、载明期限、盖有决定机关印章。"] },
   fun manner term agencySeal =>
     let content := manner.and term
     (content, content.and agencySeal)⟩

theorem ordinary_performance_and_seal (m t s : FactStatus) :
    ((ordinaryFormalities.expected m t s).1 = .established ↔
      m = .established ∧ t = .established) ∧
    ((ordinaryFormalities.expected m t s).1 = .negated ↔ m = .negated ∨ t = .negated) ∧
    ((ordinaryFormalities.expected m t s).2 = .established ↔
      m = .established ∧ t = .established ∧ s = .established) ∧
    ((ordinaryFormalities.expected m t s).2 = .negated ↔
      m = .negated ∨ t = .negated ∨ s = .negated) := by
  cases m <;> cases t <;> cases s <;> decide

/-- 对照两份不同程序的文书。当场决定书只签名即可满足签章句，
普通程序决定书即便履行事项齐备，缺决定机关印章也不能通过两项合查。 -/
theorem penalty_distinct_marks (stamp : FactStatus) :
    officerMark.expected .established stamp = .established ∧
    ordinaryFormalities.expected .established .established .negated =
      (.established, .negated) := by
  cases stamp <;> decide

/-- 仅查采用本款送达方式的共同前提。 -/
@[legal_model] def serviceConsent : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_026", "2021-07-15"⟩ 61 "2"
        "当事人同意并签订确认书的，行政机关可以采用传真、电子邮件等方式，将行政处罚决定书等送达当事人。"
     methods := [.literal]
     conclusion := "同意和签订确认书须兼具，具备时行政机关有选择权。"
     scopeNote := "仅查本款共同前提，不裁定其他方式是否属于等列范围或送达已经完成。"
     externalFacts := ["当事人同意本次送达方式、签订相应确认书。"] },
   fun consent confirmed => consent.and confirmed⟩

theorem penalty_service_dual_consent (c f : FactStatus) :
    (serviceConsent.expected c f = .established ↔ c = .established ∧ f = .established) ∧
    (serviceConsent.expected c f = .negated ↔ c = .negated ∨ f = .negated) := by
  cases c <;> cases f <;> decide

example : credentialRights.expected .established .undetermined .undetermined =
    (.established, .undetermined) := by decide

example : mayPreserve.expected .undetermined .established .negated = .negated := by decide

example : serviceConsent.expected .established .undetermined = .undetermined := by decide

-- 逐一锁定主引和辅引条款，保持声明顺序。
example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [refusalEntry.reading, officerMark.reading, mustInvestigate.reading,
     inspectionPower.reading, credentialRights.reading, mayPreserve.reading,
     dispositionLimit.reading, ordinaryFormalities.reading, serviceConsent.reading].map
      (fun r => (loc r.source, r.supporting.map (fun e => loc e.source))) =
    [((52, "1"), []), ((52, "2"), []), ((54, "1"), []), ((54, "1"), []),
     ((55, "1"), []), ((56, "1"), []), ((56, "1"), []),
     ((59, "1.4"), [(59, "1"), (59, "2")]), ((61, "2"), [])] := by rfl

end CnLaw.Semantics.AdministrativePenalty.InvestigationAndNotice
