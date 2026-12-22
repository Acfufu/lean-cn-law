import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》开户、交收与证券服务中的客户保护
2019-12-28 修订公布，2020-03-01 施行。第157至161、163条的选定款句。
先看投资者的开户路径，再查结算机构的要求与资产保护，最后区分服务准入与两种赔偿。
每次核对同一笔业务。主体或适用场景未确认时不对具体人下结论。
其余事实用成立、否定、待核三态，否定仅限所问条件。
-/

namespace CnLaw.Semantics.SecuritiesSettlement.ClientProtection
open CnLaw CnLaw.Organization
open FactStatus

/-- 第157条第1款首句。分别返回申请义务和未按该路径申请。 -/
@[legal_model] def accountRoute : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 157 "1"
       "投资者委托证券公司进行证券交易，应当通过证券公司申请在证券登记结算机构开立证券账户。"
     methods := [.literal]
     conclusion := "委托交易触发申请义务，已经按途径申请不消灭原有义务。"
     scopeNote := "不判断登记结算机构是否已开户。"
     externalFacts := ["投资者身份、委托证券公司交易、是否通过证券公司向登记结算机构申请开户。"] },
   fun investor entrusted applied =>
     if investor = .established then (entrusted, entrusted.and applied.not)
     else (.undetermined, .undetermined)⟩

theorem sec_account_route (i e a : FactStatus) :
    accountRoute.expected i e a =
      if i ≠ established then (undetermined, undetermined)
      else (e, if e = negated ∨ a = established then negated
               else if e = established ∧ a = negated then established else undetermined) := by
  cases i <;> cases e <;> cases a <;> decide

/-- 第158条第2款。检查机构向结算参与人提出的要求是否齐备。 -/
@[legal_model] def demandComplete : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 158 "2"
       "证券登记结算机构为证券交易提供净额结算服务时，应当要求结算参与人按照货银对付的原则，足额交付证券和资金，并提供交收担保。"
     methods := [.literal]
     conclusion := "货银对付、证券足额、资金足额、交收担保须一并要求。"
     scopeNote := "只查要求内容，实际交付另查。"
     externalFacts := ["按原文顺序分别核实四项要求是否提出。"] },
   fun dvp securities cash guarantee => FactStatus.all [dvp, securities, cash, guarantee]⟩

theorem sec_delivery_content (d s c g : FactStatus) :
    demandComplete.expected d s c g =
      if negated ∈ [d,s,c,g] then negated
      else if undetermined ∈ [d,s,c,g] then undetermined else established := by
  cases d <;> cases s <;> cases c <;> cases g <;> decide

/-- 义务触发与要求缺漏分列。 -/
@[legal_model] def netDuty : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := demandComplete.reading.source
     methods := [.literal]
     conclusion := "提供净额结算即须提出完整要求，无须等到交收违约。"
     scopeNote := "限证券登记结算机构。"
     externalFacts := ["机构身份、为证券交易提供净额结算、四项要求。"] },
   fun org net d s c g =>
     if org = .established then (net, net.and (demandComplete.expected d s c g).not)
     else (.undetermined, .undetermined)⟩

theorem sec_net_duty (o n d s c g : FactStatus) :
    netDuty.expected o n d s c g =
      if o ≠ established then (undetermined, undetermined)
      else (n, if n = negated ∨ demandComplete.expected d s c g = established then negated
               else if n = established ∧ demandComplete.expected d s c g = negated then established
               else undetermined) := by
  change (if o = established then (n, n.and (demandComplete.expected d s c g).not)
          else (undetermined, undetermined)) = _
  generalize demandComplete.expected d s c g = x
  cases o <;> cases n <;> cases x <;> decide

/-- 第159条按单笔资产核定。 -/
@[legal_model, legal_non_action] inductive Asset where
  | funds | securities
  deriving DecidableEq

@[legal_model] def assets : LegalModel (List Asset) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 159 "1"
       "证券登记结算机构按照业务规则收取的各类结算资金和证券"
     methods := [.literal]
     conclusion := "两类客体各受保护，无须同时收取。"
     scopeNote := "不从本句推及一切担保物。" },
   [.funds, .securities]⟩

@[legal_model] def assetTerms : LegalModel.EnumerationMapping assets :=
  { entries := [("各类结算资金", [.funds]), ("证券", [.securities])] }

/-- 仅查拟议用途是否落在限制以内，独立于收取和存放。 -/
@[legal_model] def useLimits : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 159 "1"
       "只能按业务规则用于已成交的证券交易的清算交收"
     methods := [.literal]
     conclusion := "按规则使用、证券交易已成交及用于该交易清算交收缺一不可。"
     scopeNote := "满足用途限制不构成独立授权。" },
   fun rules traded settlement => rules.and (traded.and settlement)⟩

theorem sec_use_limits (r t s : FactStatus) :
    useLimits.expected r t s =
      if negated ∈ [r,t,s] then negated
      else if undetermined ∈ [r,t,s] then undetermined else established := by
  cases r <;> cases t <;> cases s <;> decide

/-- 分列专户义务、拟议用途越界、禁止强制执行。 -/
@[legal_model] def safeguards : LegalModel (FactStatus → (Asset → FactStatus) →
    FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 159 "1"
       "证券登记结算机构按照业务规则收取的各类结算资金和证券，必须存放于专门的清算交收账户，只能按业务规则用于已成交的证券交易的清算交收，不得被强制执行。"
     methods := [.literal]
     conclusion := "按规则收取的所列资产同时受三项限制，用途越界不解除执行禁令。"
     scopeNote := "单一资产被同时认作资金与证券，或收取条件未确认，均退回核对。"
     externalFacts := ["登记结算机构按规则收取、资产归类及拟议用途事实。"] },
   fun receipt kind r t s =>
     if receipt = .established ∧ ¬ (kind .funds = .established ∧ kind .securities = .established) then
       let covered := (assets.expected.map kind).foldr FactStatus.or .negated
       (covered, covered.and (useLimits.expected r t s).not, covered)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem sec_asset_protection (a : FactStatus) (k : Asset → FactStatus) (r t s : FactStatus) :
    safeguards.expected a k r t s =
      if a ≠ established ∨ (k .funds = established ∧ k .securities = established) then
        (undetermined, undetermined, undetermined)
      else
        let c := if k .funds = established ∨ k .securities = established then established
                 else if k .funds = negated ∧ k .securities = negated then negated else undetermined
        (c, c.and (useLimits.expected r t s).not, c) := by
  change (if a = established ∧ ¬ (k .funds = established ∧ k .securities = established) then
            let c := (k .funds).or ((k .securities).or negated)
            (c, c.and (useLimits.expected r t s).not, c)
          else (undetermined, undetermined, undetermined)) = _
  cases a <;> cases k .funds <;> cases k .securities <;> rfl

/-- 第160条第2款。就一项证券服务业务，依次判断须核准、未经核准不得服务、须向两方备案。 -/
@[legal_model] def serviceEntry : LegalModel
    (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 160 "2"
       "从事证券投资咨询服务业务，应当经国务院证券监督管理机构核准；未经核准，不得为证券的交易及相关活动提供服务。从事其他证券服务业务，应当报国务院证券监督管理机构和国务院有关主管部门备案。"
     methods := [.literal]
     conclusion := "以所查业务区分投资咨询与其他证券服务，核准状态只影响未经核准的禁令。"
     scopeNote := "兼营逐业务核验，不判断备案履行或其他许可。"
     externalFacts := ["从事证券服务业务、该项是否证券投资咨询、是否已获国务院证券监督管理机构核准。"] },
   fun service advice approved =>
     if service = .established then (advice, advice.and approved.not, advice.not)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem sec_advice_entry (s a p : FactStatus) :
    serviceEntry.expected s a p =
      if s ≠ established then (undetermined, undetermined, undetermined)
      else if a = negated then (negated, negated, established)
      else if a = established then (established, p.not, negated)
      else (undetermined, if p = established then negated else undetermined, undetermined) := by
  cases s <;> cases a <;> cases p <;> decide

/-- 第160条第2款末句。只查其他证券服务业务的备案缺漏。 -/
@[legal_model] def filingGap : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 160 "2"
       "从事其他证券服务业务，应当报国务院证券监督管理机构和国务院有关主管部门备案。"
     methods := [.literal]
     conclusion := "任一方明确未报即可认定双报有缺漏。"
     scopeNote := "只查备案，不推断禁业。"
     externalFacts := ["从事证券服务、是否投资咨询、是否向证券监管机构及有关主管部门分别备案。"] },
   fun service advice regulator department =>
     if service = .established then advice.not.and (regulator.and department).not
     else .undetermined⟩

theorem sec_filing_gap (s a r d : FactStatus) :
    filingGap.expected s a r d =
      if s ≠ established then undetermined
      else if a = established ∨ (r = established ∧ d = established) then negated
      else if a = negated ∧ (r = negated ∨ d = negated) then established
      else undetermined := by
  cases s <;> cases a <;> cases r <;> cases d <;> decide

/-- 第161条第1款第2项。以约定为准，无须已实际分配。 -/
@[legal_model] def sharing : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 161 "1.2"
       "（二）与委托人约定分享证券投资收益或者分担证券投资损失；"
     methods := [.literal]
     conclusion := "与委托人有任一种约定就满足行为条件。"
     scopeNote := "只判断该项行为，不推断主体、损失或其他项。" },
   fun gain loss => gain.or loss⟩

theorem sec_sharing_terms (g l : FactStatus) :
    sharing.expected g l =
      if g = established ∨ l = established then established
      else if g = negated ∧ l = negated then negated else undetermined := by
  cases g <;> cases l <;> decide

/-- 仅沿第2项判断禁令命中及其赔偿。已否定约定却肯定其致损时退回核对。 -/
@[legal_model] def sharingClaim : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 161 "2"
       "有前款所列行为之一，给投资者造成损失的，应当依法承担赔偿责任。"
     supporting := [⟨.inEdition ⟨"cn_03_013", "2020-03-01"⟩ 161 "1"
       "证券投资咨询机构及其从业人员从事证券服务业务不得有下列行为：",
       .relatedProvision, "限定主体和业务。"⟩,
       ⟨sharing.reading.source, .relatedProvision, "只查第二项约定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "约定触及禁令后，还须该行为给投资者造成损失才沿此项赔偿。"
     scopeNote := "不排除其他项的责任。"
     externalFacts := ["从事证券服务的咨询机构或其从业人员身份、两种约定、该行为所致投资者损失。"] },
   fun actor gain loss damage =>
     if actor = .established then
       let hit := sharing.expected gain loss
       if hit = .negated ∧ damage = .established then (.undetermined, .undetermined)
       else (hit, hit.and damage)
     else (.undetermined, .undetermined)⟩

theorem sec_sharing_liability (a g l d : FactStatus) :
    sharingClaim.expected a g l d =
      if a ≠ established ∨ (sharing.expected g l = negated ∧ d = established) then
        (undetermined, undetermined)
      else
        let h := sharing.expected g l
        (h, if h = negated ∨ d = negated then negated
            else if h = established ∧ d = established then established else undetermined) := by
  change (if a = established then
            if sharing.expected g l = negated ∧ d = established then (undetermined, undetermined)
            else (sharing.expected g l, (sharing.expected g l).and d)
          else (undetermined, undetermined)) = _
  generalize sharing.expected g l = x
  cases a <;> cases x <;> cases d <;> decide

theorem sec_sharing_no_damage (l : FactStatus) :
    sharingClaim.expected established established l negated = (established, negated) ∧
    sharingClaim.expected established established l undetermined = (established, undetermined) ∧
    sharingClaim.expected established established l established = (established, established) := by
  cases l <;> decide

/-- 第163条第1款第二句。只列文件内容瑕疵。 -/
@[legal_model, legal_non_action] inductive Defect where
  | falseRecord | misleadingStatement | materialOmission
  deriving DecidableEq

@[legal_model] def defects : LegalModel (List Defect) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 163 "1"
       "其制作、出具的文件有虚假记载、误导性陈述或者重大遗漏"
     methods := [.literal]
     conclusion := "三种瑕疵为选择关系，遗漏项保留重大限定。"
     scopeNote := "文件是否属于本条另核。" },
   [.falseRecord, .misleadingStatement, .materialOmission]⟩

@[legal_model] def defectTerms : LegalModel.EnumerationMapping defects :=
  { entries := [("虚假记载", [.falseRecord]), ("误导性陈述", [.misleadingStatement]),
                ("重大遗漏", [.materialOmission])] }

@[legal_model] def defective : LegalModel ((Defect → FactStatus) → FactStatus) :=
  ⟨{ source := defects.reading.source
     methods := [.literal]
     conclusion := "一项成立即命中，只有三项均否定才排除。"
     scopeNote := "不以瑕疵直接认定过错。" },
   fun facts => (defects.expected.map facts).foldr FactStatus.or .negated⟩

theorem sec_document_defects (f : Defect → FactStatus) :
    defective.expected f =
      let xs := [f .falseRecord, f .misleadingStatement, f .materialOmission]
      if established ∈ xs then established
      else if undetermined ∈ xs then undetermined else negated := by
  change (f .falseRecord).or ((f .misleadingStatement).or ((f .materialOmission).or negated)) = _
  cases f .falseRecord <;> cases f .misleadingStatement <;> cases f .materialOmission <;> decide

/-- 先查文件瑕疵致损，再看无过错举证是否排除与委托人的连带赔偿。 -/
@[legal_model] def jointClaim : LegalModel (FactStatus → (Defect → FactStatus) →
    FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 163 "1"
       "其制作、出具的文件有虚假记载、误导性陈述或者重大遗漏，给他人造成损失的，应当与委托人承担连带赔偿责任，但是能够证明自己没有过错的除外。"
     methods := [.literal]
     conclusion := "无过错举证例外只改变连带赔偿结论，不抹去瑕疵致损。"
     scopeNote := "限本条首句所涉证券服务机构及其制作、出具的文件，不判断核查验证义务履行。"
     externalFacts := ["主体及文件适格、各类瑕疵、所查瑕疵致他人损失、机构能否证明自己没有过错。"] },
   fun scope facts damage proof =>
     if scope = .established then
       if defective.expected facts = .negated ∧ damage = .established then (.undetermined, .undetermined)
       else
         let basis := (defective.expected facts).and damage
         (basis, basis.and proof.not)
     else (.undetermined, .undetermined)⟩

theorem sec_document_joint (s : FactStatus) (f : Defect → FactStatus) (d p : FactStatus) :
    jointClaim.expected s f d p =
      if s ≠ established ∨ (defective.expected f = negated ∧ d = established) then
        (undetermined, undetermined)
      else
        let b := if defective.expected f = negated ∨ d = negated then negated
                 else if defective.expected f = established ∧ d = established then established
                 else undetermined
        (b, if b = negated ∨ p = established then negated
            else if b = established ∧ p = negated then established else undetermined) := by
  change (if s = established then
            if defective.expected f = negated ∧ d = established then (undetermined, undetermined)
            else
              let b := (defective.expected f).and d
              (b, b.and p.not)
          else (undetermined, undetermined)) = _
  generalize defective.expected f = x
  cases s <;> cases x <;> cases d <;> cases p <;> decide

theorem sec_no_fault_proof (f : Defect → FactStatus) (h : f .materialOmission = established) :
    jointClaim.expected established f established negated = (established, established) ∧
    jointClaim.expected established f established undetermined = (established, undetermined) ∧
    jointClaim.expected established f established established = (established, negated) := by
  have hit : defective.expected f = established := by
    rw [sec_document_defects]
    simp [h]
  simp only [jointClaim, hit]
  decide

example : safeguards.expected established (fun a => if a = .funds then established else negated)
    established negated established = (established, established, established) := by decide

example :
    [accountRoute.reading, demandComplete.reading, netDuty.reading, assets.reading,
     useLimits.reading, safeguards.reading, serviceEntry.reading, filingGap.reading, sharing.reading,
     sharingClaim.reading, defects.reading, defective.reading, jointClaim.reading].map (fun r =>
       (r.source :: r.supporting.map (·.source)).map (fun s =>
         (s.provision.article, s.provision.paragraph))) =
    [[(157,"1")], [(158,"2")], [(158,"2")], [(159,"1")], [(159,"1")], [(159,"1")],
     [(160,"2")], [(160,"2")], [(161,"1.2")], [(161,"2"), (161,"1"), (161,"1.2")],
     [(163,"1")], [(163,"1")], [(163,"1")]] := by rfl

end CnLaw.Semantics.SecuritiesSettlement.ClientProtection
