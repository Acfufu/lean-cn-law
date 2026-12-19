import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国妇女权益保障法》离婚财产处理与权益救济
2022-10-30 修订，2023-01-01 施行。全国人大网。
http://www.npc.gov.cn/npc/c2/c30834/202210/t20221030_320091.html

第67条仅查第2款末句。第68、69条分开核对两种协议。第72、73、76条区分
收件、答复和督促，第77条区分建议与诉讼。每次针对同一事项和引文指定主体，
证据未核或冲突记为未决。否定仅指所问条件不具备，不判断免责或诉讼结果。
-/

namespace CnLaw.Semantics.Social.WomenRightsRemedies.DivisionAndRelief
open CnLaw CnLaw.Organization

@[legal_auxiliary "对有限表逐项作三值析取，空表没有命中项"]
private def anyFact {α : Type} (xs : List α) (f : α → FactStatus) : FactStatus :=
  xs.foldr (fun x acc => (f x).or acc) .negated

@[legal_auxiliary "三值析取真值表"]
private theorem orYes (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "有限表三值析取成立的存在量词展开"]
private theorem anyYes {α : Type} (xs : List α) (f : α → FactStatus) :
    anyFact xs f = .established ↔ ∃ x ∈ xs, f x = .established := by
  induction xs with
  | nil => simp [anyFact]
  | cons a xs ih =>
    change (f a).or (anyFact xs f) = .established ↔ _
    simp [orYes, ih]

@[legal_model, legal_non_action] inductive AssetGround where
  | hidden -- 隐藏
  | transferred -- 转移
  | sold -- 变卖
  | damaged -- 损毁
  | squandered -- 挥霍
  deriving DecidableEq

@[legal_model] def assetGrounds :
    LegalModel (List AssetGround) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 67 "2"
        "隐藏、转移、变卖、损毁、挥霍夫妻共同财产"
     methods := [.literal]
     conclusion := "按同一方涉及夫妻共同财产的五种事实分类。"
     scopeNote := "不包括伪造债务的另一支。" },
   [.hidden, .transferred, .sold, .damaged, .squandered]⟩

@[legal_model] def assetGroundsTerms : LegalModel.EnumerationMapping assetGrounds :=
  { entries := [("隐藏", [.hidden]),
                ("转移", [.transferred]),
                ("变卖", [.sold]),
                ("损毁", [.damaged]),
                ("挥霍", [.squandered])] }

@[legal_model] def reducedShare :
    LegalModel (FactStatus → (AssetGround → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 67 "2"
        "一方隐藏、转移、变卖、损毁、挥霍夫妻共同财产，或者伪造夫妻共同债务企图侵占另一方财产的，在离婚分割夫妻共同财产时，对该方可以少分或者不分财产。"
     methods := [.literal]
     conclusion := "离婚分割时，任一共同财产事由或伪造共同债务且企图侵占另一方财产，可对该方少分或者不分。"
     scopeNote := "只核裁量前提，不计算份额。"
     externalFacts := ["离婚分割夫妻共同财产、该方各项事实、伪造共同债务及其侵占目的。"] },
   fun division facts forged intent =>
     division.and ((anyFact assetGrounds.expected facts).or (forged.and intent))⟩

theorem reduction_iff (d : FactStatus) (f : AssetGround → FactStatus) (debt intent : FactStatus) :
    reducedShare.expected d f debt intent = .established ↔
      d = .established ∧ ((∃ g, f g = .established) ∨
        (debt = .established ∧ intent = .established)) := by
  have allListed (g : AssetGround) : g ∈ assetGrounds.expected := by cases g <;> decide
  simp only [reducedShare, FactStatus.and_eq_established_iff, orYes, anyYes, allListed, true_and]

theorem forged_alone (i : FactStatus) :
    reducedShare.expected .established (fun _ => .negated) .established i = i := by
  cases i <;> rfl

@[legal_model, legal_non_action] inductive FamilyBasis where
  | child -- 抚育子女
  | elder -- 照料老人
  | work -- 协助男方工作
  deriving DecidableEq

@[legal_model] def familyBases :
    LegalModel (List FamilyBasis) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 68 "2"
        "抚育子女、照料老人、协助男方工作等"
     methods := [.literal]
     conclusion := "三种家庭负担来源是例示。"
     scopeNote := "其他可计入的来源另核，允许合并评价。" },
   [.child, .elder, .work]⟩

@[legal_model] def familyBasesTerms : LegalModel.EnumerationMapping familyBases :=
  { entries := [("抚育子女", [.child]),
                ("照料老人", [.elder]),
                ("协助男方工作", [.work])] }

@[legal_model] def compensation :
    LegalModel (FactStatus → (FamilyBasis → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 68 "2"
        "女方因抚育子女、照料老人、协助男方工作等负担较多义务的，有权在离婚时要求男方予以补偿。补偿办法由双方协议确定；协议不成的，可以向人民法院提起诉讼。"
     methods := [.literal]
     conclusion := "先核女方离婚时向男方请求补偿的条件，再核补偿办法协议不成时的起诉路径。"
     scopeNote := "较多按所计入来源整体核定，不要求每项单独达到较多。不推断其他主体无权。"
     externalFacts := ["离婚、各项来源、其他适格来源、因这些来源负担较多义务、补偿办法协议不成。"] },
   fun divorce bases other greater failed =>
     let claim := divorce.and (((anyFact familyBases.expected bases).or other).and greater)
     (claim, claim.and failed)⟩

theorem compensation_suit_iff (d : FactStatus) (f : FamilyBasis → FactStatus) (o g a : FactStatus) :
    (compensation.expected d f o g a).2 = .established ↔
      (d = .established ∧ (((∃ k, f k = .established) ∨ o = .established) ∧
        g = .established)) ∧ a = .established := by
  have allListed (k : FamilyBasis) : k ∈ familyBases.expected := by cases k <;> decide
  simp only [compensation, FactStatus.and_eq_established_iff, orYes, anyYes, allListed, true_and]

theorem claim_iff (d : FactStatus) (f : FamilyBasis → FactStatus) (o g a : FactStatus) :
    (compensation.expected d f o g a).1 = .established ↔
      d = .established ∧ (((∃ k, f k = .established) ∨ o = .established) ∧
        g = .established) := by
  have allListed (k : FamilyBasis) : k ∈ familyBases.expected := by cases k <;> decide
  simp only [compensation, FactStatus.and_eq_established_iff, orYes, anyYes, allListed, true_and]

theorem other_burden (a : FactStatus) :
    compensation.expected .established (fun _ => .negated) .established .established a =
      (.established, a) := by cases a <;> rfl

example : compensation.expected .established (fun _ => .established) .negated
    .undetermined .negated = (.undetermined, .negated) := by decide

@[legal_model, legal_non_action] inductive Housing where
  | owned -- 夫妻共有的房屋
  | rented -- 夫妻共同租住的房屋
  deriving DecidableEq

@[legal_model] def homes :
    LegalModel (List Housing) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 69 "1"
        "分割夫妻共有的房屋或者处理夫妻共同租住的房屋"
     methods := [.literal]
     conclusion := "分别核对共有房屋分割与共同租住房屋处理。"
     scopeNote := "共同租住不等于共有。" },
   [.owned, .rented]⟩

@[legal_model] def homesTerms : LegalModel.EnumerationMapping homes :=
  { entries := [("夫妻共有的房屋", [.owned]),
                ("夫妻共同租住的房屋", [.rented])] }

@[legal_model] def housingSuit :
    LegalModel (FactStatus → (Housing → FactStatus) → (Housing → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 69 "1"
        "离婚时，分割夫妻共有的房屋或者处理夫妻共同租住的房屋，由双方协议解决；协议不成的，可以向人民法院提起诉讼。"
     methods := [.literal]
     conclusion := "离婚时须有同一房屋事项且该事项协议不成才进入本条诉讼路径。"
     scopeNote := "不以其他房屋争议或补偿争议的协商结果替代。"
     externalFacts := ["离婚、两类房屋事项及各自的协议不成事实。"] },
   fun divorce issue failed =>
     divorce.and (anyFact homes.expected fun k => (issue k).and (failed k))⟩

theorem housing_iff (d : FactStatus) (i a : Housing → FactStatus) :
    housingSuit.expected d i a = .established ↔ d = .established ∧
      ((i .owned = .established ∧ a .owned = .established) ∨
       (i .rented = .established ∧ a .rented = .established)) := by
  simp [housingSuit, anyFact, homes, orYes, FactStatus.and_eq_established_iff]

example : housingSuit.expected .established
    (fun k => if k = .owned then .established else .negated)
    (fun k => if k = .rented then .established else .negated) = .negated := by decide

@[legal_model, legal_non_action] inductive Charge where
  | accusation -- 控告
  | information -- 检举
  deriving DecidableEq

@[legal_model] def charges :
    LegalModel (List Charge) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 72 "1"
        "有关部门接到控告或者检举后"
     methods := [.literal]
     conclusion := "两类来件均可触发处理和保密义务。"
     scopeNote := "限涉及侵害妇女合法权益行为的来件。" },
   [.accusation, .information]⟩

@[legal_model] def chargesTerms : LegalModel.EnumerationMapping charges :=
  { entries := [("控告", [.accusation]),
                ("检举", [.information])] }

@[legal_model] def chargeReview :
    LegalModel ((Charge → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 72 "1"
        "有关部门接到控告或者检举后，应当依法及时处理，并为控告人、检举人保密。"
     methods := [.literal]
     conclusion := "接到任一来件即应依法及时处理并保密。第二项核查两项义务是否已有缺失。"
     scopeNote := "限同一有关部门同一事项，不把及时换算为天数。"
     externalFacts := ["收件、依法及时处理、为相应控告人或检举人保密。"] },
   fun received timely confidential =>
     let duty := anyFact charges.expected received
     (duty, duty.and (timely.and confidential).not)⟩

@[legal_auxiliary "三值否定的成立条件"]
private theorem notYes (a : FactStatus) : a.not = .established ↔ a = .negated := by
  cases a <;> decide

theorem charge_duty_by_receipt (r : Charge → FactStatus) (t c : FactStatus) :
    (chargeReview.expected r t c).1 = (r .accusation).or (r .information) := by
  change (r .accusation).or ((r .information).or .negated) = _
  cases r .information <;> rfl

-- 只认检举会漏掉单独收到的控告，即使处理和保密情况尚未查明。
example : (chargeReview.expected (fun k => if k = .accusation then .established else .negated)
    .undetermined .undetermined).1 = .established := by rfl

theorem charge_lapse_iff (r : Charge → FactStatus) (t c : FactStatus) :
    (chargeReview.expected r t c).2 = .established ↔
      (r .accusation = .established ∨ r .information = .established) ∧
        (t = .negated ∨ c = .negated) := by
  have neg : t.and c = .negated ↔ t = .negated ∨ c = .negated := by
    cases t <;> cases c <;> decide
  simp [chargeReview, charges, anyFact, orYes, FactStatus.and_eq_established_iff, notYes, neg]

theorem secrecy_still_required (x : FactStatus) :
    chargeReview.expected (fun k => if k = .information then .established else x)
      .established .negated = (.established, .established) := by cases x <;> rfl

@[legal_model] def response :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 73 "1"
        "有关部门或者单位应当依法查处，并予以答复；"
     methods := [.literal]
     conclusion := "本款查处事项中，依法查处与答复均须完成。输出已确认的履行缺失。"
     scopeNote := "不把所有热线来件直接当成本款查处事项。"
     externalFacts := ["属于本款妇女组织维权中的查处事项、已依法查处、已答复。"] },
   fun matter investigated replied => matter.and (investigated.and replied).not⟩

theorem response_lapse_by_performance (investigated replied : FactStatus) :
    response.expected .established investigated replied =
      if investigated = .negated ∨ replied = .negated then .established
      else if investigated = .established ∧ replied = .established then .negated
      else .undetermined := by
  cases investigated <;> cases replied <;> rfl

-- 若只核答复，未查处但已答复会被误判为无缺失。
example : response.expected .established .negated .established = .established := by rfl

theorem reply_independent (r : FactStatus) :
    response.expected .established .established r = r.not := by cases r <;> rfl

@[legal_model] def oversight :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 73 "1"
        "不予处理或者处理不当的，县级以上人民政府负责妇女儿童工作的机构、妇女联合会可以向其提出督促处理意见，必要时可以提请同级人民政府开展督查。"
     methods := [.literal]
     conclusion := "两类主体均可就不予处理或处理不当提出督促处理意见，必要时可提请同级政府督查。"
     scopeNote := "只核本款同一事项同一处理阶段。主体不符或两种互斥事实同时被肯定时均不作权限结论。"
     externalFacts := ["主体是县级以上人民政府负责妇女儿童工作的机构或妇联、不予处理、处理不当、督查必要性。"] },
   fun competent refused improper necessary =>
     if competent = .established then
       if refused = .established ∧ improper = .established then (.undetermined, .undetermined)
       else
         let ground := refused.or improper
         (ground, ground.and necessary)
     else (.undetermined, .undetermined)⟩

theorem supervision_iff (s r i n : FactStatus) :
    (oversight.expected s r i n).2 = .established ↔
      s = .established ∧ ¬(r = .established ∧ i = .established) ∧
        (r = .established ∨ i = .established) ∧ n = .established := by
  cases s <;> cases r <;> cases i <;> cases n <;> decide

theorem outside_oversight (s r i n : FactStatus) (h : s ≠ .established) :
    oversight.expected s r i n = (.undetermined, .undetermined) := by
  simp [oversight, h]

theorem oversight_limits (s n : FactStatus) :
    oversight.expected s .established .established n = (.undetermined, .undetermined) ∧
    oversight.expected .established .negated .established n = (.established, n) := by
  cases s <;> cases n <;> decide

@[legal_model] def litigationHelp :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 73 "2"
        "受害妇女进行诉讼需要帮助的，妇女联合会应当给予支持和帮助。"
     methods := [.literal]
     conclusion := "受害妇女进行诉讼且需要帮助时，妇联负支持和帮助义务。"
     scopeNote := "不以处理不当或先行督促为条件，不扩张到所有妇女组织。"
     externalFacts := ["受害妇女身份、进行诉讼、需要帮助。"] },
   fun victim litigation need => victim.and (litigation.and need)⟩

theorem help_iff (v l n : FactStatus) :
    litigationHelp.expected v l n = .established ↔
      v = .established ∧ l = .established ∧ n = .established := by
  simp only [litigationHelp, FactStatus.and_eq_established_iff]

@[legal_model, legal_non_action] inductive HotlineMatter where
  | complaint -- 投诉
  | tip -- 举报
  deriving DecidableEq

@[legal_model] def hotlineMatters :
    LegalModel (List HotlineMatter) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 76 "1"
        "有关部门或者单位接到投诉、举报后"
     methods := [.literal]
     conclusion := "两类来件均按实际接收核定。"
     scopeNote := "限本款妇女权益保护服务热线事项。" },
   [.complaint, .tip]⟩

@[legal_model] def hotlineMattersTerms : LegalModel.EnumerationMapping hotlineMatters :=
  { entries := [("投诉", [.complaint]),
                ("举报", [.tip])] }

@[legal_model] def hotlineReview :
    LegalModel ((HotlineMatter → FactStatus) → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 76 "1"
        "有关部门或者单位接到投诉、举报后，应当及时予以处置。"
     methods := [.literal]
     conclusion := "接收投诉或举报触发及时处置义务。另核是否已违反及时要求。"
     scopeNote := "限接收部门或单位，未将移送等同于收到。"
     externalFacts := ["两类收件及处置及时性。"] },
   fun received timely =>
     let duty := anyFact hotlineMatters.expected received
     (duty, duty.and timely.not)⟩

theorem hotline_duty_by_receipt (r : HotlineMatter → FactStatus) (t : FactStatus) :
    (hotlineReview.expected r t).1 = (r .complaint).or (r .tip) := by
  change (r .complaint).or ((r .tip).or .negated) = _
  cases r .tip <;> rfl

-- 若第一项只认投诉，仅收到举报时就会漏掉义务，即使第二项仍正确地待核。
example : hotlineReview.expected (fun k => if k = .tip then .established else .negated)
    .undetermined = (.established, .undetermined) := by rfl

theorem hotline_lapse_iff (r : HotlineMatter → FactStatus) (t : FactStatus) :
    (hotlineReview.expected r t).2 = .established ↔
      (r .complaint = .established ∨ r .tip = .established) ∧ t = .negated := by
  simp [hotlineReview, hotlineMatters, anyFact, orYes, notYes, FactStatus.and_eq_established_iff]

theorem uncertain_timeliness (x : FactStatus) :
    hotlineReview.expected (fun k => if k = .complaint then .established else x)
      .undetermined = (.established, .undetermined) := by cases x <;> rfl

@[legal_model] def recommendation :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 77 "1"
        "侵害妇女合法权益，导致社会公共利益受损的，检察机关可以发出检察建议；"
     methods := [.literal]
     conclusion := "检察建议要求侵权及其导致的社会公共利益损害。"
     scopeNote := "只判断检察机关的本条建议事由，不要求另入后列五项。"
     externalFacts := ["侵害妇女合法权益、社会公共利益受损及其与该行为的因果联系。"] },
   fun infringement publicImpact => infringement.and publicImpact⟩

theorem advice_iff (v h : FactStatus) :
    recommendation.expected v h = .established ↔ v = .established ∧ h = .established :=
  FactStatus.and_eq_established_iff _ _

@[legal_model, legal_non_action] inductive PublicGround where
  | membership -- 确认农村妇女集体经济组织成员身份时侵害妇女权益
  | ruralRights -- 侵害妇女享有的农村土地承包和集体收益、土地征收征用补偿分配权益和宅基地使用权益
  | employment -- 侵害妇女平等就业权益
  | harassment -- 相关单位未采取合理措施预防和制止性骚扰
  | dignity -- 通过大众传播媒介或者其他方式贬低损害妇女人格
  | residual -- 其他严重侵害妇女权益的情形
  deriving DecidableEq

@[legal_model] def publicGrounds :
    LegalModel (List PublicGround) :=
  ⟨{ source := .inEdition ⟨"cn_06_007", "2023-01-01"⟩ 77 "1"
        "有下列情形之一的，检察机关可以依法提起公益诉讼:"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_06_007", "2023-01-01"⟩ 77 "1.1"
        "（一）确认农村妇女集体经济组织成员身份时侵害妇女权益或者侵害妇女享有的农村土地承包和集体收益、土地征收征用补偿分配权益和宅基地使用权益；", .relatedProvision, "第1项。"⟩,
       ⟨.inEdition ⟨"cn_06_007", "2023-01-01"⟩ 77 "1.2"
        "（二）侵害妇女平等就业权益；", .relatedProvision, "第2项。"⟩,
       ⟨.inEdition ⟨"cn_06_007", "2023-01-01"⟩ 77 "1.3"
        "（三）相关单位未采取合理措施预防和制止性骚扰；", .relatedProvision, "第3项。"⟩,
       ⟨.inEdition ⟨"cn_06_007", "2023-01-01"⟩ 77 "1.4"
        "（四）通过大众传播媒介或者其他方式贬低损害妇女人格；", .relatedProvision, "第4项。"⟩,
       ⟨.inEdition ⟨"cn_06_007", "2023-01-01"⟩ 77 "1.5"
        "（五）其他严重侵害妇女权益的情形。", .relatedProvision, "第5项。"⟩]
     conclusion := "第1项的两个分支任选其一，第2至5项各自独立。"
     scopeNote := "各项按完整事实核定，第4项不限大众传播媒介，第5项限其他严重侵权。" },
   [.membership, .ruralRights, .employment, .harassment, .dignity, .residual]⟩

@[legal_model] def publicGroundsTerms : LegalModel.EnumerationMapping publicGrounds :=
  { entries := [("确认农村妇女集体经济组织成员身份时侵害妇女权益", [.membership]),
                ("侵害妇女享有的农村土地承包和集体收益、土地征收征用补偿分配权益和宅基地使用权益", [.ruralRights]),
                ("侵害妇女平等就业权益", [.employment]),
                ("相关单位未采取合理措施预防和制止性骚扰", [.harassment]),
                ("通过大众传播媒介或者其他方式贬低损害妇女人格", [.dignity]),
                ("其他严重侵害妇女权益的情形", [.residual])] }

/-- 第5项输入分别表示其他侵权及其严重性。前四项按各分支完整事实核定。 -/
@[legal_model] def publicSuit :
    LegalModel ((PublicGround → FactStatus) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := publicGrounds.reading.source
     methods := [.literal]
     supporting := publicGrounds.reading.supporting
     conclusion := "先核五项之一，严重性只限定其他侵权。再核相应公益要件和其余法定起诉条件。"
     scopeNote := "限检察机关。不得从列举推定公益要件或诉前程序完成，也不把建议一概设为前置。"
     externalFacts := ["前四项各分支、其他侵权、该侵权的严重性、公益要件、其余实体及程序条件。"] },
   fun facts serious publicInterest remaining =>
     let listed := anyFact publicGrounds.expected fun g =>
       if g = .residual then (facts g).and serious else facts g
     (listed, listed.and (publicInterest.and remaining))⟩

theorem public_suit_iff (f : PublicGround → FactStatus) (s p r : FactStatus) :
    (publicSuit.expected f s p r).2 = .established ↔
      (∃ g, f g = .established ∧ (g = .residual → s = .established)) ∧
        p = .established ∧ r = .established := by
  have allListed (g : PublicGround) : g ∈ publicGrounds.expected := by cases g <;> decide
  simp only [publicSuit, FactStatus.and_eq_established_iff, anyYes, allListed, true_and]
  apply and_congr_left
  intro _
  apply exists_congr
  intro g
  by_cases h : g = .residual <;> simp [h, FactStatus.and_eq_established_iff]

/-- 第1项任一分支或第2至4项单独成立，无须再证明第5项的严重性。 -/
theorem one_ground (g : PublicGround) (h : g ≠ .residual) (s p r : FactStatus) :
    publicSuit.expected (fun k => if k = g then .established else .negated) s p r =
      (.established, p.and r) := by
  cases g <;> first | contradiction | cases s <;> rw [← FactStatus.established_and (p.and r)] <;> rfl

theorem residual_severity (s p r : FactStatus) :
    publicSuit.expected (fun k => if k = .residual then .established else .negated) s p r =
      (s, s.and (p.and r)) := by cases s <;> rfl

example : recommendation.expected .established .undetermined = .undetermined ∧
    publicSuit.expected (fun k => if k = .employment then .established else .negated)
      .negated .undetermined .established = (.established, .undetermined) := by decide

-- 单独核对主引与列举项，防止计算仍能通过却误引相邻条款。
example :
    let readings := [assetGrounds.reading, reducedShare.reading, familyBases.reading,
      compensation.reading, homes.reading, housingSuit.reading, charges.reading,
      chargeReview.reading, response.reading, oversight.reading, litigationHelp.reading,
      hotlineMatters.reading, hotlineReview.reading, recommendation.reading, publicGrounds.reading]
    let sources := readings.flatMap fun r => r.source :: r.supporting.map (·.source)
    sources.map (fun s => (s.provision.article, s.provision.paragraph)) =
      [(67, "2"), (67, "2"), (68, "2"), (68, "2"), (69, "1"), (69, "1"),
       (72, "1"), (72, "1"), (73, "1"), (73, "1"), (73, "2"), (76, "1"),
       (76, "1"), (77, "1"), (77, "1"), (77, "1.1"), (77, "1.2"),
       (77, "1.3"), (77, "1.4"), (77, "1.5")] := by decide

end CnLaw.Semantics.Social.WomenRightsRemedies.DivisionAndRelief
