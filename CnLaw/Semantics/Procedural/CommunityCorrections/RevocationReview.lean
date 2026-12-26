import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Procedural.CommunityCorrections.Execution

/-!
# 社区矫正法第46至48条 · 撤销缓刑、假释的程序保障
2019-12-28通过，2020-07-01施行。
https://jyj.beijing.gov.cn/flfg/flfg/202103/t20210304_2299052.html

按事由核查路径，再按实际事件核查权利保障。复用 Execution 的分流、提请、
期间和立即释放函数。版别键取固定语料的通过日。各投影一一对应 i_69 至 i_77。
-/

namespace CnLaw.Semantics.CommunityCorrections.RevocationReview
open CnLaw CnLaw.Organization CnLaw.Semantics.CommunityCorrections.Execution

/-- 同一案件中分别核对的义务与提请权限。 -/
@[legal_model, legal_non_action] inductive Step where
  | revoke
  | trialRevocation | noticeCourt | noticeOffice
  | propose | copyProposal | reasons | evidence
  | requestArrest
  | decideArrest
  | executeArrest
  | custodyLimit
  | rule | serveOffice | servePolice | copyRuling
  | hearDefence | hearCounsel
  | transfer
  | credit
  | release
  deriving DecidableEq, Repr

@[legal_model] def revokeSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 46 "1"
    "社区矫正对象具有刑法规定的撤销缓刑、假释情形的，应当由人民法院撤销缓刑、假释。").literalModel
    "刑法事由成立，法院负撤销义务。"
    "第46条第1款。" [.revoke]

@[legal_model] def revokeMap : LegalModel.EnumerationMapping revokeSteps :=
  revokeSteps.mapSingleExplicit "社区矫正对象具有刑法规定的撤销缓刑、假释情形的，应当由人民法院撤销缓刑、假释"
    [.revoke]

@[norm_projection] def revokeProjection : LegalModel.EnumerationProjection revokeSteps :=
  revokeMap.statement .duty "人民法院"
    (decode := revokeMap.decodeWrapped "社区矫正对象具有刑法规定的撤销缓刑、假释情形的，应当由人民法院" "")
    (prerequisites := ["社区矫正对象具有刑法规定的撤销缓刑、假释情形"])

@[legal_model] def trialRevocationSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 46 "2"
    "对于在考验期限内犯新罪或者发现判决宣告以前还有其他罪没有判决的，应当由审理该案件的人民法院撤销缓刑、假释，并书面通知原审人民法院和执行地社区矫正机构。").literalModel
    "审案法院撤销并书面通知原审法院和执行地机构。"
    "第46条第2款。" [.trialRevocation, .noticeCourt, .noticeOffice]

@[legal_model] def trialRevocationMap : LegalModel.EnumerationMapping trialRevocationSteps :=
  trialRevocationSteps.mapSingleExplicit "对于在考验期限内犯新罪或者发现判决宣告以前还有其他罪没有判决的，应当由审理该案件的人民法院撤销缓刑、假释，并书面通知原审人民法院和执行地社区矫正机构"
    [.trialRevocation, .noticeCourt, .noticeOffice]

@[norm_projection] def trialRevocationProjection : LegalModel.EnumerationProjection trialRevocationSteps :=
  trialRevocationMap.statement .duty "审理该案件的人民法院"
    (decode := trialRevocationMap.decodeWrapped "对于在考验期限内犯新罪或者发现判决宣告以前还有其他罪没有判决的，应当由审理该案件的人民法院" "")
    (prerequisites := ["在考验期限内犯新罪或者发现判决宣告以前还有其他罪没有判决"])

@[legal_model] def proposeSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 46 "3"
    "对于有第二款规定以外的其他需要撤销缓刑、假释情形的，社区矫正机构应当向原审人民法院或者执行地人民法院提出撤销缓刑、假释建议，并将建议书抄送人民检察院。社区矫正机构提出撤销缓刑、假释建议时，应当说明理由，并提供有关证据材料。").literalModel
    "其他事由应向原审或执行地法院建议。提出时抄送检察院、说明理由并提供证据。"
    "第46条第3款。" [.propose, .copyProposal, .reasons, .evidence]

@[legal_model] def proposeMap : LegalModel.EnumerationMapping proposeSteps :=
  proposeSteps.mapSingleExplicit "对于有第二款规定以外的其他需要撤销缓刑、假释情形的，社区矫正机构应当向原审人民法院或者执行地人民法院提出撤销缓刑、假释建议，并将建议书抄送人民检察院。社区矫正机构提出撤销缓刑、假释建议时，应当说明理由，并提供有关证据材料"
    [.propose, .copyProposal, .reasons, .evidence]

@[norm_projection] def proposeProjection : LegalModel.EnumerationProjection proposeSteps :=
  proposeMap.statement .duty "社区矫正机构"
    (decode := proposeMap.decodeExact "向原审人民法院或者执行地人民法院提出撤销缓刑、假释建议，并将建议书抄送人民检察院；说明理由，并提供有关证据材料"
      "对于有第二款规定以外的其他需要撤销缓刑、假释情形的，社区矫正机构应当向原审人民法院或者执行地人民法院提出撤销缓刑、假释建议，并将建议书抄送人民检察院。社区矫正机构提出撤销缓刑、假释建议时，应当说明理由，并提供有关证据材料")
    (prerequisites := ["有第二款规定以外的其他需要撤销缓刑、假释情形"])

@[legal_model] def requestArrestSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 47 "1"
    "被提请撤销缓刑、假释的社区矫正对象可能逃跑或者可能发生社会危险的，社区矫正机构可以在提出撤销缓刑、假释建议的同时，提请人民法院决定对其予以逮捕。").literalModel
    "与建议同时且有任一风险，可提请逮捕。"
    "第47条第1款。" [.requestArrest]

@[legal_model] def requestArrestMap : LegalModel.EnumerationMapping requestArrestSteps :=
  requestArrestSteps.mapSingleExplicit "被提请撤销缓刑、假释的社区矫正对象可能逃跑或者可能发生社会危险的，社区矫正机构可以在提出撤销缓刑、假释建议的同时，提请人民法院决定对其予以逮捕"
    [.requestArrest]

@[norm_projection] def requestArrestProjection : LegalModel.EnumerationProjection requestArrestSteps :=
  requestArrestMap.statement .authority "社区矫正机构"
    (decode := requestArrestMap.decodeWrapped "被提请撤销缓刑、假释的社区矫正对象可能逃跑或者可能发生社会危险的，社区矫正机构可以" "")
    (prerequisites := ["被提请撤销缓刑、假释的社区矫正对象可能逃跑或者可能发生社会危险"])

@[legal_model] def decideArrestSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 47 "2"
    "人民法院应当在四十八小时内作出是否逮捕的决定。").literalModel
    "法院须在四十八小时内决定是否逮捕。"
    "第47条第2款。" [.decideArrest]

@[legal_model] def decideArrestMap : LegalModel.EnumerationMapping decideArrestSteps :=
  decideArrestSteps.mapSingleExplicit "人民法院应当在四十八小时内作出是否逮捕的决定"
    [.decideArrest]

@[norm_projection] def decideArrestProjection : LegalModel.EnumerationProjection decideArrestSteps :=
  decideArrestMap.statement .duty "人民法院"
    (decode := decideArrestMap.decodeWrapped "人民法院应当在四十八小时内" "")
    (proceduralTiming := some "四十八小时内")

@[legal_model] def executeArrestSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 47 "2"
    "决定逮捕的，由公安机关执行。").literalModel
    "法院决定逮捕后由公安机关执行。"
    "第47条第2款。" [.executeArrest]

@[legal_model] def executeArrestMap : LegalModel.EnumerationMapping executeArrestSteps :=
  executeArrestSteps.mapSingleExplicit "决定逮捕的，由公安机关执行"
    [.executeArrest]

@[norm_projection] def executeArrestProjection : LegalModel.EnumerationProjection executeArrestSteps :=
  executeArrestMap.statement .duty "公安机关"
    (decode := executeArrestMap.decodeExact "执行逮捕"
      "决定逮捕的，由公安机关执行")
    (prerequisites := ["人民法院决定逮捕"])

@[legal_model] def custodyLimitSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 47 "2"
    "逮捕后的羁押期限不得超过三十日。").literalModel
    "逮捕后羁押最长三十日。"
    "第47条第2款，抽取主体承接前句，不扩张羁押权限。" [.custodyLimit]

@[legal_model] def custodyLimitMap : LegalModel.EnumerationMapping custodyLimitSteps :=
  custodyLimitSteps.mapSingleExplicit "逮捕后的羁押期限不得超过三十日"
    [.custodyLimit]

@[norm_projection] def custodyLimitProjection : LegalModel.EnumerationProjection custodyLimitSteps :=
  custodyLimitMap.statement .procedure "公安机关"
    (proceduralTiming := some "逮捕后")
    (quantityConstraint := some "三十日")

@[legal_model] def ruleSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 48 "1"
    "人民法院应当在收到社区矫正机构撤销缓刑、假释建议书后三十日内作出裁定，将裁定书送达社区矫正机构和公安机关，并抄送人民检察院。").literalModel
    "收建议书后三十日内裁定，裁定书送达两方并抄送检察院。"
    "第48条第1款。" [.rule, .serveOffice, .servePolice, .copyRuling]

@[legal_model] def ruleMap : LegalModel.EnumerationMapping ruleSteps :=
  ruleSteps.mapSingleExplicit "人民法院应当在收到社区矫正机构撤销缓刑、假释建议书后三十日内作出裁定，将裁定书送达社区矫正机构和公安机关，并抄送人民检察院"
    [.rule, .serveOffice, .servePolice, .copyRuling]

@[norm_projection] def ruleProjection : LegalModel.EnumerationProjection ruleSteps :=
  ruleMap.statement .duty "人民法院"
    (decode := ruleMap.decodeWrapped "人民法院应当在收到社区矫正机构撤销缓刑、假释建议书后三十日内" "")
    (prerequisites := ["收到社区矫正机构撤销缓刑、假释建议书"])
    (proceduralTiming := some "收到建议书后三十日内")

@[legal_model] def hearDefenceSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 48 "2"
    "人民法院拟撤销缓刑、假释的，应当听取社区矫正对象的申辩及其委托的律师的意见。").literalModel
    "拟撤销时听取本人申辩，有受托律师的还须听取其意见。"
    "第48条第2款。" [.hearDefence, .hearCounsel]

@[legal_model] def hearDefenceMap : LegalModel.EnumerationMapping hearDefenceSteps :=
  hearDefenceSteps.mapSingleExplicit "人民法院拟撤销缓刑、假释的，应当听取社区矫正对象的申辩及其委托的律师的意见"
    [.hearDefence, .hearCounsel]

@[norm_projection] def hearDefenceProjection : LegalModel.EnumerationProjection hearDefenceSteps :=
  hearDefenceMap.statement .duty "人民法院"
    (decode := hearDefenceMap.decodeWrapped "人民法院拟撤销缓刑、假释的，应当" "")
    (prerequisites := ["人民法院拟撤销缓刑、假释"])

@[legal_model] def transferSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 48 "3"
    "人民法院裁定撤销缓刑、假释的，公安机关应当及时将社区矫正对象送交监狱或者看守所执行。").literalModel
    "裁定撤销后公安机关须及时送交监狱或看守所执行。"
    "第48条第3款。" [.transfer]

@[legal_model] def transferMap : LegalModel.EnumerationMapping transferSteps :=
  transferSteps.mapSingleExplicit "人民法院裁定撤销缓刑、假释的，公安机关应当及时将社区矫正对象送交监狱或者看守所执行"
    [.transfer]

@[norm_projection] def transferProjection : LegalModel.EnumerationProjection transferSteps :=
  transferMap.statement .duty "公安机关"
    (decode := transferMap.decodeWrapped "人民法院裁定撤销缓刑、假释的，公安机关应当" "")
    (prerequisites := ["人民法院裁定撤销缓刑、假释"])

@[legal_model] def creditSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 48 "3"
    "执行以前被逮捕的，羁押一日折抵刑期一日。").literalModel
    "撤销分支中执行前被逮捕，羁押与折抵按日一比一。"
    "第48条第3款，公安机关沿用同款前句的抽取主体，不据此指定折抵核算机关。" [.credit]

@[legal_model] def creditMap : LegalModel.EnumerationMapping creditSteps :=
  creditSteps.mapSingleExplicit "执行以前被逮捕的，羁押一日折抵刑期一日"
    [.credit]

@[norm_projection] def creditProjection : LegalModel.EnumerationProjection creditSteps :=
  creditMap.statement .procedure "公安机关"
    (prerequisites := ["执行以前被逮捕"])
    (quantityConstraint := some "羁押一日折抵刑期一日")

@[legal_model] def releaseSteps : LegalModel (List Step) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_072", "2019-12-28"⟩ 48 "4"
    "人民法院裁定不予撤销缓刑、假释的，对被逮捕的社区矫正对象，公安机关应当立即予以释放。").literalModel
    "不予撤销时公安机关须立即释放被逮捕者。"
    "第48条第4款。" [.release]

@[legal_model] def releaseMap : LegalModel.EnumerationMapping releaseSteps :=
  releaseSteps.mapSingleExplicit "人民法院裁定不予撤销缓刑、假释的，对被逮捕的社区矫正对象，公安机关应当立即予以释放"
    [.release]

@[norm_projection] def releaseProjection : LegalModel.EnumerationProjection releaseSteps :=
  releaseMap.statement .duty "公安机关"
    (decode := releaseMap.decodeWrapped "人民法院裁定不予撤销缓刑、假释的，对被逮捕的社区矫正对象，公安机关应当" "")
    (prerequisites := ["人民法院裁定不予撤销缓刑、假释","对被逮捕的社区矫正对象"])

/-- 单一事由、同一次建议。rulingResult 的 some true/false 分别为撤销与不予撤销。
none 表示尚无可确认的方向，不能据此确认拒绝。arrested 取对应分支所问的实际逮捕，
即送交执行前被逮捕，或不予撤销时仍处于被逮捕状态。
simultaneous 指在提出撤销建议的同时提请逮捕这一时间条件，
arrestRequestReceived 指法院已收到提请逮捕文书及相关证据材料。 -/
@[legal_model] structure Review where
  criminalGround : FactStatus := .undetermined
  newCrime : FactStatus := .undetermined
  discovered : FactStatus := .undetermined
  otherGround : FactStatus := .undetermined
  proposalMade : FactStatus := .undetermined
  simultaneous : FactStatus := .undetermined
  flight : FactStatus := .undetermined
  danger : FactStatus := .undetermined
  arrestRequestReceived : FactStatus := .undetermined
  arrestOrdered : FactStatus := .undetermined
  arrested : FactStatus := .undetermined
  proposalReceived : FactStatus := .undetermined
  intendedRevocation : FactStatus := .undetermined
  retainedCounsel : FactStatus := .undetermined
  rulingResult : Option Bool := none

/-- 每项只问本条的义务是否触发，requestArrest 单问权限。已发生的程序行为
独立于前一环是否合法。送达、抄送按已收到建议书的案件核对裁定后的应办事项。 -/
@[legal_model] def triggered (r : Review) : Step → FactStatus
  | .revoke => r.criminalGround
  | .trialRevocation | .noticeCourt | .noticeOffice =>
      (routes.expected r.newCrime r.discovered r.otherGround).1
  | .propose => (routes.expected r.newCrime r.discovered r.otherGround).2
  | .copyProposal | .reasons | .evidence => r.proposalMade
  | .requestArrest => arrestRequest.expected r.simultaneous r.flight r.danger
  | .decideArrest => r.arrestRequestReceived
  | .executeArrest => r.arrestOrdered
  | .custodyLimit => r.arrested
  | .rule | .serveOffice | .servePolice | .copyRuling => r.proposalReceived
  | .hearDefence => r.intendedRevocation
  | .hearCounsel => r.intendedRevocation.and r.retainedCounsel
  | .transfer => (r.rulingResult.map FactStatus.ofBool).getD .undetermined
  | .credit => ((r.rulingResult.map FactStatus.ofBool).getD .undetermined).and r.arrested
  | .release => releaseDuty.expected
      ((r.rulingResult.map FactStatus.ofBool).getD .undetermined).not r.arrested

/-- 依条文投影逐项查询，提请权限与法院、公安机关的后续义务分别判断。 -/
@[legal_model] def reviewSteps : LegalModel (Review → Step → FactStatus) :=
  revokeSteps.reading.source.literalModel "法院撤销的一般义务下，分别核对建议、逮捕与裁定各环节。"
    "同一事由逐项查询。裁定书的送达与抄送是收件后程序的后续要求，不据此判断何时逾期。"
    triggered
    (methods := [.literal, .systematic])
    (supporting := [
      ⟨trialRevocationSteps.reading.source, .relatedProvision, "审案法院撤销和通知。"⟩,
      ⟨proposeSteps.reading.source, .relatedProvision, "其他事由建议和随附要求。"⟩,
      ⟨requestArrestSteps.reading.source, .relatedProvision, "同时提请的权限。"⟩,
      ⟨decideArrestSteps.reading.source, .relatedProvision, "决定是否逮捕。"⟩,
      ⟨executeArrestSteps.reading.source, .relatedProvision, "公安机关执行。"⟩,
      ⟨custodyLimitSteps.reading.source, .relatedProvision, "逮捕后羁押上限。"⟩,
      ⟨ruleSteps.reading.source, .relatedProvision, "裁定和送达。"⟩,
      ⟨hearDefenceSteps.reading.source, .relatedProvision, "拟撤销时听取意见。"⟩,
      ⟨transferSteps.reading.source, .relatedProvision, "撤销后送交。"⟩,
      ⟨creditSteps.reading.source, .relatedProvision, "执行前逮捕的折抵。"⟩,
      ⟨releaseSteps.reading.source, .relatedProvision, "不撤销时释放。"⟩])
    (externalFacts := ["刑法事由、新罪漏罪、建议及提请的事实和风险、收件、决定与实际逮捕、拟撤销和委托事实、裁定方向。"])

/-- 只问已触发而未履行的缺口。未核实履行不等于已经遗漏。 -/
@[legal_auxiliary "通用三值差集，独立于具体条文"]
def omitted (required performed : FactStatus) := required.and performed.not

/-- 第46条第2款的两方书面通知不可相互替代。 -/
@[legal_model] def missingNotice : LegalModel (Review → FactStatus → FactStatus → FactStatus) :=
  trialRevocationSteps.reading.source.literalModel "审案法院须向两方书面通知，任一漏发即有缺口。"
    "只核第46条第2款书面通知。" (fun r court office =>
      (omitted (triggered r .noticeCourt) court).or
        (omitted (triggered r .noticeOffice) office))
    (externalFacts := ["新罪、漏罪，向原审法院及执行地社区矫正机构书面通知的事实。"])

/-- 第48条第2款，两项分别核。拟撤销是历史事实，不由最终裁定反推。 -/
@[legal_model] def missingHearing : LegalModel (Review → FactStatus → FactStatus → FactStatus) :=
  hearDefenceSteps.reading.source.literalModel
    "拟撤销须听取本人申辩，有受托律师时还须听取其意见。"
    "未查明委托关系时，不能只凭听过本人即确认两项均无遗漏。"
    (fun r personal lawyer =>
      (omitted (triggered r .hearDefence) personal).or
        (omitted (triggered r .hearCounsel) lawyer))
    (externalFacts := ["拟撤销、委托关系、实际听取本人申辩及受托律师意见。"])

/-- 第48条第3款，及时性与去向分别检验。 -/
@[legal_model] def missingTransfer :
    LegalModel (Review → FactStatus → FactStatus → FactStatus → FactStatus) :=
  transferSteps.reading.source.literalModel "撤销后公安机关须及时送交两类执行场所之一。"
    "仅核本款列举，不推定两处可任意选择。"
    (fun r timely prison jail => omitted (triggered r .transfer) (timely.and (prison.or jail)))
    (externalFacts := ["裁定方向、公安机关及时送交、送交监狱或看守所。"])

/-- 第48条第3款，先看适用状态，再读可确定的日数。none 不代表零日。 -/
@[legal_model] def creditDays : LegalModel (Review → Option Nat → Option Nat) :=
  creditSteps.reading.source.literalModel "执行以前被逮捕，羁押一日折抵刑期一日。"
    "仅给折抵量，不计算剩余刑期，不把合法羁押时限当作折抵上限。"
    (fun r days => if triggered r .credit = .established then days else none)
    (supporting := [⟨transferSteps.reading.source, .relatedProvision, "本款前句限定撤销后的执行。"⟩,
      ⟨custodyLimitSteps.reading.source, .relatedProvision, "羁押期限另核。"⟩])
    (methods := [.literal, .systematic])
    (externalFacts := ["撤销裁定、执行前被逮捕、本案核定的羁押日数。"])

theorem noticeGap_iff (r : Review) (court office : FactStatus) :
    missingNotice.expected r court office = .established ↔
      (r.newCrime = .established ∨ r.discovered = .established) ∧
      (court = .negated ∨ office = .negated) := by
  change ((omitted (r.newCrime.or r.discovered) court).or
    (omitted (r.newCrime.or r.discovered) office)) = .established ↔ _
  simp only [omitted, FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, and_or_left]

/-- 同为未报折抵量，实际逮捕待核与已排除必须可区分。 -/
theorem creditStatus (r : Review) :
    triggered r .credit =
      (match r.rulingResult with
       | some true => r.arrested
       | some false => .negated
       | none => if r.arrested = .negated then .negated else .undetermined) := by
  cases h : r.rulingResult with
  | none => cases a : r.arrested <;> simp [triggered, h, a, FactStatus.and]
  | some b => cases b <;> cases a : r.arrested <;>
      simp [triggered, h, a, FactStatus.and, FactStatus.ofBool]

/-- 无法给出折抵量时，区分适用依据未获确认与计数缺失。 -/
theorem creditDays_none_iff (r : Review) (d : Option Nat) :
    creditDays.expected r d = none ↔
      triggered r .credit ≠ .established ∨ d = none := by
  change (if triggered r .credit = .established then d else none) = none ↔ _
  split <;> simp_all

/-- 即使尚未实际逮捕也可已有执行义务，决定本身不能启动折抵。 -/
theorem orderBeforeArrest (r : Review) (h : r.arrestOrdered = .established)
    (a : r.arrested = .negated) (d : Option Nat) :
    reviewSteps.expected r .executeArrest = .established ∧
    reviewSteps.expected r .custodyLimit = .negated ∧
    creditDays.expected r d = none := by
  refine ⟨h, a, ?_⟩
  rw [creditDays_none_iff]
  simp [triggered, a, FactStatus.and_eq_established_iff]

theorem hearingGap_iff (r : Review) (personal lawyer : FactStatus) :
    missingHearing.expected r personal lawyer = .established ↔
      r.intendedRevocation = .established ∧
        (personal = .negated ∨ (r.retainedCounsel = .established ∧ lawyer = .negated)) := by
  change ((omitted r.intendedRevocation personal).or
    (omitted (r.intendedRevocation.and r.retainedCounsel) lawyer)) = .established ↔ _
  simp only [omitted, FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, and_assoc, and_or_left]

/-- 已裁定撤销时，漏送的肯定判断须有迟延或两个去向均排除的依据。 -/
theorem transferGap_iff (r : Review) (h : r.rulingResult = some true)
    (timely prison jail : FactStatus) :
    missingTransfer.expected r timely prison jail = .established ↔
      timely = .negated ∨ (prison = .negated ∧ jail = .negated) := by
  change omitted (triggered r .transfer) (timely.and (prison.or jail)) = .established ↔ _
  simp [triggered, h, FactStatus.ofBool, omitted, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 明确无遗漏的条件与肯定遗漏的条件一起区分其余待核情形。 -/
theorem noticeClear_iff (r : Review) (court office : FactStatus) :
    missingNotice.expected r court office = .negated ↔
      (r.newCrime = .negated ∧ r.discovered = .negated) ∨
      (court = .established ∧ office = .established) := by
  change ((omitted (r.newCrime.or r.discovered) court).or
    (omitted (r.newCrime.or r.discovered) office)) = .negated ↔ _
  simp only [omitted, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, or_and_left]

theorem hearingClear_iff (r : Review) (personal lawyer : FactStatus) :
    missingHearing.expected r personal lawyer = .negated ↔
      r.intendedRevocation = .negated ∨ (personal = .established ∧
        (r.retainedCounsel = .negated ∨ lawyer = .established)) := by
  change ((omitted r.intendedRevocation personal).or
    (omitted (r.intendedRevocation.and r.retainedCounsel) lawyer)) = .negated ↔ _
  simp only [omitted, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, or_assoc, or_and_left]

theorem transferClear_iff (r : Review) (timely prison jail : FactStatus) :
    missingTransfer.expected r timely prison jail = .negated ↔
      r.rulingResult = some false ∨
      (timely = .established ∧ (prison = .established ∨ jail = .established)) := by
  change omitted (triggered r .transfer) (timely.and (prison.or jail)) = .negated ↔ _
  cases h : r.rulingResult with
  | none => simp [triggered, h, omitted, FactStatus.and_eq_negated_iff,
      FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]
  | some b => cases b <;> simp [triggered, h, omitted, FactStatus.ofBool,
      FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
      FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

theorem creditDays_iff (r : Review) (d : Option Nat) (n : Nat) :
    creditDays.expected r d = some n ↔
      r.rulingResult = some true ∧ r.arrested = .established ∧ d = some n := by
  change (if triggered r .credit = .established then d else none) = some n ↔ _
  cases h : r.rulingResult with
  | none => simp [triggered, h, FactStatus.and_eq_established_iff]
  | some b => cases b <;> cases a : r.arrested <;>
      simp [triggered, h, a, FactStatus.ofBool, FactStatus.and]

/-- 对同一核定羁押日数，超限与足额折抵可同时成立。 -/
theorem excessiveCustodyCredit (r : Review) (days : Nat) (h : 30 < days) :
    (arrestLimits.expected none (some days)).2 = .negated ∧
    (creditDays.expected r (some days) = some days ↔
      r.rulingResult = some true ∧ r.arrested = .established) := by
  constructor
  · change within 30 (some days) = .negated
    simp [within, Nat.not_le.mpr h]
  · simp [creditDays_iff]

theorem releaseExcludesTransfer (r : Review) (h : triggered r .release = .established)
    (d : Option Nat) :
    triggered r .transfer = .negated ∧ creditDays.expected r d = none := by
  change (((r.rulingResult.map FactStatus.ofBool).getD .undetermined).not.and
    r.arrested) = .established at h
  have hn := (FactStatus.not_eq_established_iff _).mp
    ((FactStatus.and_eq_established_iff _ _).mp h).1
  refine ⟨hn, ?_⟩
  rw [creditDays_none_iff]
  simp [triggered, hn, FactStatus.and_eq_established_iff]

-- 从模型入口查到的状态也必须保留全部三态。
example (r : Review) (step : Step) : reviewSteps.expected r step = triggered r step := rfl

-- 尚不能确认裁定方向时，即使两个去向均已排除，也不能确认漏送。
example (r : Review) (h : r.rulingResult = none) (timely prison jail : FactStatus) :
    missingTransfer.expected r timely prison jail ≠ .established := by
  change omitted (triggered r .transfer) (timely.and (prison.or jail)) ≠ .established
  simp [triggered, h, omitted, FactStatus.and_eq_established_iff]

-- 同一新罪事由不能用建议程序代替审案法院对两方的书面通知。
example : let r : Review := { newCrime := .established, otherGround := .established }
    triggered r .propose = .negated ∧
    missingNotice.expected r .established .negated = .established ∧
    missingNotice.expected r .established .established = .negated := by decide

-- 风险支持提请，不产生公安执行义务。决定未核时仍待定。
example : let r : Review := { simultaneous := .established, danger := .established }
    triggered r .requestArrest = .established ∧ triggered r .executeArrest = .undetermined ∧
    triggered { r with simultaneous := .negated } .requestArrest = .negated := by decide

-- 最终不撤销也不能消去此前拟撤销时的听取义务。
example : let r : Review := { intendedRevocation := .established, rulingResult := some false, arrested := .established }
    missingHearing.expected r .negated .undetermined = .established ∧
    missingHearing.expected r .established .negated = .undetermined ∧
    missingHearing.expected { r with retainedCounsel := .established }
      .established .negated = .established ∧
    missingHearing.expected { r with retainedCounsel := .negated }
      .established .negated = .negated ∧
    triggered r .release = .established ∧ creditDays.expected r (some 1) = none := by decide

example : let r : Review := { rulingResult := some true, arrested := .established }
    missingTransfer.expected r .established .negated .established = .negated ∧
    missingTransfer.expected r .negated .established .negated = .established ∧
    missingTransfer.expected r .established .negated .negated = .established ∧
    creditDays.expected r none = none ∧ creditDays.expected r (some 0) = some 0 ∧
    creditDays.expected r (some 31) = some 31 ∧
    arrestLimits.expected (some 48) (some 30) = (.established, .established) ∧
    arrestLimits.expected (some 49) (some 31) = (.negated, .negated) := by decide

example : let r : Review := { arrested := .established }
    triggered r .release = .undetermined ∧ triggered r .transfer = .undetermined ∧
    triggered r .credit = .undetermined ∧ creditDays.expected r (some 8) = none := by decide

end CnLaw.Semantics.CommunityCorrections.RevocationReview
