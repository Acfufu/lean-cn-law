import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Economic.Agriculture.FarmerBurdens

/-!
# 《中华人民共和国农业法》第72、90条 指定交易与侵权责任
2012-12-28 修正，2013-01-01 起施行，限于 2027-01-01 新修订本施行前。
https://nyt.hubei.gov.cn/bmdt/ztzl/wqzt/qwpf/201910/t20191029_118244.shtml
-/
namespace CnLaw.Semantics.Economic.Agriculture.ForcedTrade
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Economic.Agriculture.FarmerBurdens

@[legal_source] def art72 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", .ordinary 72, "1"⟩
  quotation := "各级人民政府、农村集体经济组织或者村民委员会在农业和农村经济结构调整、农业产业化经营和土地承包经营权流转等过程中，不得侵犯农民的土地承包经营权，不得干涉农民自主安排的生产经营项目，不得强迫农民购买指定的生产资料或者按指定的渠道销售农产品。"

@[legal_source] def art90p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", .ordinary 90, "1"⟩
  quotation := "违反本法规定，侵害农民和农业生产经营组织的土地承包经营权等财产权或者其他合法权益的，应当停止侵害，恢复原状；造成损失、损害的，依法承担赔偿责任。"

@[legal_source] def art90p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_015", "2012-12-28", .ordinary 90, "2"⟩
  quotation := "国家工作人员利用职务便利或者以其他名义侵害农民和农业生产经营组织的合法权益的，应当赔偿损失，并由其所在单位或者上级主管机关给予行政处分。"

/-- 同一行为、同一受害主体。列名主体归责和个人归责分别举证。
inProcess 包含经核定属于“等”的过程。两项 forced 分别指强迫购买生产资料和销售农产品。
otherRight 包含其他财产权与其他合法权益受侵。causedHarm 含损失或损害及其因果关系。 -/
@[legal_model] structure Record where
  victim : Option ProtectedSubject
  byGovernment : FactStatus
  byCollective : FactStatus
  byCommittee : FactStatus
  inProcess : FactStatus
  landInfringed : FactStatus
  projectInterference : FactStatus
  forcedPurchase : FactStatus
  inputsSpecified : FactStatus
  forcedSale : FactStatus
  channelSpecified : FactStatus
  otherViolation : FactStatus
  otherRight : FactStatus
  causedHarm : FactStatus
  byStateWorker : FactStatus
  usedOffice : FactStatus
  otherName : FactStatus

/-- 按条款分列可查询的法律问题。第90条第2款的赔偿损失仅指规范依据，不核定数额。 -/
@[legal_model, legal_non_action] inductive Issue where
  | land | project | purchase | sale
  | cessation | restoration | damages
  | workerCompensation | discipline
  deriving DecidableEq, Repr

@[legal_model] def assess (f : Record) : Issue → FactStatus :=
  let actor := f.byGovernment.or (f.byCollective.or f.byCommittee)
  let scope := (actor.and f.inProcess).and (isFarmerScope f.victim)
  let purchase := f.forcedPurchase.and f.inputsSpecified
  let sale := f.forcedSale.and f.channelSpecified
  let prohibited := scope.and ((f.landInfringed.or f.projectInterference).or (purchase.or sale))
  let injury := (isFarmerOrOrgScope f.victim).and (f.landInfringed.or f.otherRight)
  let general := (prohibited.or f.otherViolation).and injury
  let personal := (f.byStateWorker.and (f.usedOffice.or f.otherName)).and injury
  fun
    | .land => scope.and f.landInfringed
    | .project => scope.and f.projectInterference
    | .purchase => scope.and purchase
    | .sale => scope.and sale
    | .cessation | .restoration => general
    | .damages => general.and f.causedHarm
    | .workerCompensation | .discipline => personal

@[legal_model] def assessmentModel := LegalModel.mk
  { source := art72, methods := [.literal, .systematic]
    conclusion := "四类干预分别判断。违反本法并侵害受保护权益触发停止、恢复，造成损失或损害另触发一般赔偿。国家工作人员另核。"
    scopeNote := "不从指定推定强迫，不从机关行为推定个人责任。第90条第2款的行政处分由所在单位或者上级主管机关给予。"
    supporting := [⟨art90p1, .relatedProvision, "侵害权益的一般责任。"⟩,
      ⟨art90p2, .relatedProvision, "国家工作人员赔偿损失与行政处分。"⟩]
    externalFacts := ["主体及行为归属、过程范围、干预与强迫、其他违反本法情形、受侵权益、损害因果、职务便利或其他名义。"] } assess

/-! 投影的值直接用作 assess 的查询键。首句连同共用前提映射，后续并列项
在 assess 中共享同一适用范围。i_143 的事项保留过程而省去三个“不得”，
i_173、i_174 的事项从“应当”后开始。仅按另核的主体、前提和规范类型还原。 -/
@[legal_model] def art72Scope : LegalModel (List Issue) :=
  art72.literalModel "土地权利、项目自主、强制指定购买与销售分别核验。"
    "第72条第1款，指定修饰相应交易对象或渠道。" [.land, .project, .purchase, .sale]

@[legal_model] def art72Mapping : LegalModel.EnumerationMapping art72Scope :=
  art72Scope.mapEntries [
    ("各级人民政府、农村集体经济组织或者村民委员会在农业和农村经济结构调整、农业产业化经营和土地承包经营权流转等过程中，不得侵犯农民的土地承包经营权", [.land]),
    ("不得干涉农民自主安排的生产经营项目", [.project]),
    ("不得强迫农民购买指定的生产资料或者按指定的渠道销售农产品", [.purchase, .sale])]

@[norm_projection] def art72Projection : LegalModel.EnumerationProjection art72Scope :=
  let prerequisite := "在农业和农村经济结构调整、农业产业化经营和土地承包经营权流转等过程中"
  let actor := "各级人民政府、农村集体经济组织或者村民委员会"
  art72Mapping.statement .prohibition actor
    (prerequisites := [prerequisite])
    (decode := fun text => do
      let acts ← text.dropPrefix? (prerequisite ++ "，")
      art72Mapping.decodeParts "，"
        [actor ++ prerequisite ++ "，不得", "不得", "不得"] acts.toString)
    (variants := [(fun t => t.replace "强迫农民" "建议农民", none)])

@[legal_model] def art90p1Scope : LegalModel (List Issue) :=
  art90p1.literalModel "停止侵害与恢复原状并列，赔偿另核因果损害。"
    "第90条第1款，包括其他违反本法并侵权的行为。" [.cessation, .restoration, .damages]

@[legal_model] def art90p1Mapping : LegalModel.EnumerationMapping art90p1Scope :=
  art90p1Scope.mapEntries [
    ("违反本法规定，侵害农民和农业生产经营组织的土地承包经营权等财产权或者其他合法权益的，应当停止侵害，恢复原状", [.cessation, .restoration]),
    ("造成损失、损害的，依法承担赔偿责任", [.damages])]

@[norm_projection] def art90p1Projection : LegalModel.EnumerationProjection art90p1Scope :=
  let prerequisite := "违反本法规定，侵害农民和农业生产经营组织的土地承包经营权等财产权或者其他合法权益"
  art90p1Mapping.statement .penalty "违反本法规定侵害农民和农业生产经营组织的土地承包经营权等财产权或者其他合法权益的行为人"
    (prerequisites := [prerequisite])
    (decode := art90p1Mapping.decodeParts "；" [prerequisite ++ "的，应当", ""])
    (variants := [(fun t => t.replace "造成损失、损害的，" "", none)])

@[legal_model] def art90p2Scope : LegalModel (List Issue) :=
  art90p2.literalModel "赔偿损失并由所在单位或者上级主管机关给予行政处分。"
    "第90条第2款，个人侵权可利用职务便利或以其他名义实施。" [.workerCompensation, .discipline]

@[legal_model] def art90p2Mapping : LegalModel.EnumerationMapping art90p2Scope :=
  art90p2Scope.mapEntries [
    ("国家工作人员利用职务便利或者以其他名义侵害农民和农业生产经营组织的合法权益的，应当赔偿损失", [.workerCompensation]),
    ("并由其所在单位或者上级主管机关给予行政处分", [.discipline])]

@[norm_projection] def art90p2Projection : LegalModel.EnumerationProjection art90p2Scope :=
  let prerequisite := "利用职务便利或者以其他名义侵害农民和农业生产经营组织的合法权益"
  let actor := "国家工作人员"
  art90p2Mapping.statement .penalty actor
    (prerequisites := [prerequisite])
    (decode := art90p2Mapping.decodeParts "，" [actor ++ prerequisite ++ "的，应当", ""])
    (wrongActors := ["村民委员会"])

/-! 用独立的否决与充分证据优先表检查全部三态。 -/
@[legal_auxiliary "证明用的三态合取真值表"]
def both (a b : FactStatus) : FactStatus :=
  if a = .negated ∨ b = .negated then .negated
  else if a = .established ∧ b = .established then .established else .undetermined

@[legal_auxiliary "证明用的三态析取真值表"]
def either (a b : FactStatus) : FactStatus :=
  if a = .established ∨ b = .established then .established
  else if a = .negated ∧ b = .negated then .negated else .undetermined

@[legal_auxiliary "三态真值表及分配律的纯逻辑引理"]
private theorem meet (a b : FactStatus) : a.and b = both a b := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三态真值表及分配律的纯逻辑引理"]
private theorem joinStatus (a b : FactStatus) : a.or b = either a b := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三态真值表及分配律的纯逻辑引理"]
private theorem distribute (a b c : FactStatus) :
    a.and (b.or c) = (a.and b).or (a.and c) := by
  cases a <;> cases b <;> cases c <;> decide

theorem art72_all_branches (f : Record) :
    let applies := both (both (either f.byGovernment (either f.byCollective f.byCommittee))
      f.inProcess) (isFarmerScope f.victim)
    assess f .land = both applies f.landInfringed ∧
    assess f .project = both applies f.projectInterference ∧
    assess f .purchase = both applies (both f.forcedPurchase f.inputsSpecified) ∧
    assess f .sale = both applies (both f.forcedSale f.channelSpecified) := by
  simp only [assess, meet, joinStatus, and_self]

/-- 从四项分别判定的禁令合成一般责任。即便四项全否，其他违反本法的路径仍保留。 -/
theorem art90_general_routes (f : Record) :
    let violation := either (either (either (assess f .land) (assess f .project))
      (either (assess f .purchase) (assess f .sale))) f.otherViolation
    let injury := both (isFarmerOrOrgScope f.victim) (either f.landInfringed f.otherRight)
    assess f .cessation = both violation injury ∧
    assess f .restoration = both violation injury ∧
    assess f .damages = both (both violation injury) f.causedHarm := by
  simp only [← meet, ← joinStatus, assess, distribute, and_self]

theorem art90_worker_routes (f : Record) :
    let personal := both (both f.byStateWorker (either f.usedOffice f.otherName))
      (both (isFarmerOrOrgScope f.victim) (either f.landInfringed f.otherRight))
    assess f .workerCompensation = personal ∧ assess f .discipline = personal := by
  simp only [assess, meet, joinStatus, and_self]

/-- 土地承包经营权受侵一项已命中时，不用再证明其他权益受侵。 -/
theorem art90_land_suffices (f : Record) (h : assess f .land = .established) :
    assess f .cessation = .established ∧ assess f .restoration = .established ∧
    assess f .damages = f.causedHarm := by
  simp only [assess, FactStatus.and_eq_established_iff] at h
  have protectedVictim : isFarmerOrOrgScope f.victim = .established := by
    have farmer := h.1.2
    cases hv : f.victim with
    | none => rw [hv] at farmer; contradiction
    | some s => rw [hv] at farmer; cases s <;> first | rfl | contradiction
  simp only [assess, h.2, protectedVictim, h.1.1, h.1.2]
  cases f.causedHarm <;> exact ⟨rfl, rfl, rfl⟩

/-- 产业化经营中村委会指定销售渠道。强迫、项目干涉、权益侵害、损害分别取证。 -/
@[legal_auxiliary "第72、90条合成对照事实，无真实案件指向"]
def channelCase (force interference right harm : FactStatus) : Record where
  victim := some .farmer
  byGovernment := .negated
  byCollective := .negated
  byCommittee := .established
  inProcess := .established
  landInfringed := .negated
  projectInterference := interference
  forcedPurchase := .negated
  inputsSpecified := .undetermined
  forcedSale := force
  channelSpecified := .established
  otherViolation := .negated
  otherRight := right
  causedHarm := harm
  byStateWorker := .negated
  usedOffice := .undetermined
  otherName := .undetermined

/-- 销售路径不依赖另一项干预是否查明，销售自愿也不能排除项目干涉。 -/
theorem art72_channel_independence (force interference right harm : FactStatus) :
    let f := channelCase force interference right harm
    assess f .sale = force ∧ assess f .project = interference ∧
    assess f .purchase = .negated ∧
    assess { f with channelSpecified := .negated } .sale = .negated := by
  cases force <;> cases interference <;> exact ⟨rfl, rfl, rfl, rfl⟩

/-- 项目干涉待核时，已证实的强迫足以确定违反本法，赔偿仍须核实权益和损害。 -/
theorem art90_channel_relief (right harm : FactStatus) :
    let f := channelCase .established .undetermined right harm
    assess f .cessation = right ∧ assess f .restoration = right ∧
    assess f .damages = both right harm ∧ assess f .discipline = .negated := by
  cases right <;> cases harm <;> decide

example :
    let f := channelCase .negated .negated .established .established
    assess f .sale = .negated ∧ assess f .damages = .negated ∧
    assess { f with projectInterference := .established } .damages = .established ∧
    assess { f with forcedSale := .undetermined } .damages = .undetermined := by decide

example :
    let f := { channelCase .negated .negated .established .negated with
      victim := some .stateFarmContractWorker
      forcedPurchase := .established
      inputsSpecified := .established }
    assess f .purchase = .established ∧ assess f .sale = .negated ∧
    assess f .restoration = .established ∧ assess f .damages = .negated ∧
    assess { f with inProcess := .negated } .purchase = .negated := by decide

example :
    let f := { channelCase .established .negated .established .undetermined with
      victim := some .agriculturalOrganization
      byStateWorker := .established
      usedOffice := .negated
      otherName := .established }
    assess f .sale = .negated ∧ assess f .cessation = .negated ∧
    assess f .workerCompensation = .established ∧ assess f .discipline = .established ∧
    assess { f with otherName := .undetermined } .discipline = .undetermined ∧
    assess { f with otherViolation := .established } .cessation = .established ∧
    assess { f with victim := none } .discipline = .undetermined := by decide

/-- 已证强迫指定销售不能替代权益受侵的证据，未查明的村委会归责也不能补足。 -/
example :
    let f := channelCase .established .negated .undetermined .established
    assess f .sale = .established ∧ assess f .cessation = .undetermined ∧
    assess { f with otherRight := .negated } .cessation = .negated ∧
    assess { f with otherRight := .established, byCommittee := .undetermined } .cessation =
      .undetermined ∧
    assess { f with otherRight := .established, byCommittee := .negated } .sale = .negated := by
  decide

end CnLaw.Semantics.Economic.Agriculture.ForcedTrade
