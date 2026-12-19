import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国学前教育法》普惠认定、收费和经费监督
2024-11-08 通过，2025-06-01 施行。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html

第23、24、68、70条按同一时点的园别核验。第63、75条转到同一省份、
同一核查期的标准。未核定或相互冲突的证据记未定，否定只针对所问条件。
-/

namespace CnLaw.Semantics.Administrative.Preschool.FundingAndFees
open CnLaw CnLaw.Organization CnLaw.Semantics.Constitution.LocalOrgans

/-- 第23条两条普惠服务路径。 -/
@[legal_model, legal_non_action] inductive Provider where
  | publicGarden | inclusivePrivate
  deriving DecidableEq, Repr

@[legal_model] def providers : LegalModel (List Provider) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 23 "2"
       "公办幼儿园和普惠性民办幼儿园"
     methods := [.literal]
     conclusion := "两类园各自负担普惠服务义务。"
     scopeNote := "仅列普惠性幼儿园的组成。" },
   [.publicGarden, .inclusivePrivate]⟩

@[legal_model] def providerTerms : LegalModel.EnumerationMapping providers :=
  { entries := [("公办幼儿园", [.publicGarden]), ("普惠性民办幼儿园", [.inclusivePrivate])] }

/-- 按园别分别核实，同一园的公办与普惠性民办身份不能同时成立。 -/
@[legal_model] def service : LegalModel ((Provider → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 23 "2"
       "公办幼儿园和普惠性民办幼儿园为普惠性幼儿园，应当按照有关规定提供普惠性学前教育服务。"
     methods := [.literal]
     conclusion := "任一身份成立即应按规定提供普惠服务，但互斥身份同时确证时须重核。"
     scopeNote := "仅查义务是否触发，不查履行。"
     externalFacts := ["公办身份、已具备普惠性民办园身份。"] },
   fun k =>
     if k .publicGarden = .established ∧ k .inclusivePrivate = .established then .undetermined
     else (k .publicGarden).or (k .inclusivePrivate)⟩

theorem service_iff (k : Provider → FactStatus) :
    service.expected k = .established ↔
      (k .publicGarden = .established ∧ k .inclusivePrivate ≠ .established) ∨
      (k .inclusivePrivate = .established ∧ k .publicGarden ≠ .established) := by
  unfold service
  dsimp only
  cases k .publicGarden <;> cases k .inclusivePrivate <;> decide

/-- 两种标准分别核实制定机关。市限设区的市，授权须指向本次所查事项。 -/
@[legal_model, legal_non_action] inductive Maker where
  | province | districtCity
  deriving DecidableEq, Repr

@[legal_model] def recognitionMakers : LegalModel (List Maker) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 24 "3"
       "省级人民政府或者其授权的设区的市级人民政府"
     methods := [.literal]
     conclusion := "省级政府直接制定，设区的市级政府须获该省级政府授权。"
     scopeNote := "仅列普惠认定标准的制定层级。" },
   [.province, .districtCity]⟩

@[legal_model] def recognitionTerms : LegalModel.EnumerationMapping recognitionMakers :=
  { entries := [("省级人民政府", [.province]), ("其授权的设区的市级人民政府", [.districtCity])] }

@[legal_model, legal_organization_use] def recognitionRefs :
    OrganizationReferences recognitionTerms := ⟨fun _ => some (.organizationType localGovernmentType)⟩

@[legal_model] def priceMakers : LegalModel (List Maker) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 68 "1"
       "省级人民政府或者其授权的设区的市级人民政府"
     methods := [.literal]
     conclusion := "省级政府直接制定，设区的市级政府须获该省级政府授权。"
     scopeNote := "仅列收费标准的制定层级。" },
   [.province, .districtCity]⟩

@[legal_model] def priceTerms : LegalModel.EnumerationMapping priceMakers :=
  { entries := [("省级人民政府", [.province]), ("其授权的设区的市级人民政府", [.districtCity])] }

@[legal_model, legal_organization_use] def priceRefs :
    OrganizationReferences priceTerms := ⟨fun _ => some (.organizationType localGovernmentType)⟩

/-- 未确认属于所列机关（含主体不符）时不判断具体权限。 -/
@[legal_model] def competent (maker : Option Maker) (delegation : FactStatus) : FactStatus :=
  match maker with
  | some .province => .established
  | some .districtCity => delegation
  | none => .undetermined

/-- 前项核申请人和受理去向，后项核认定标准制定权。 -/
@[legal_model] def recognition :
    LegalModel (FactStatus → FactStatus → Option Maker → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 24 "3"
       "非营利性民办幼儿园可以向县级人民政府教育行政部门申请认定为普惠性民办幼儿园，认定标准由省级人民政府或者其授权的设区的市级人民政府制定。"
     methods := [.literal]
     conclusion := "非营利性民办园可向县级政府教育行政部门申请，申请去向与标准制定权限分开。"
     scopeNote := "不由申请推定认定成功。"
     externalFacts := ["申请人性质、是否向法定部门申请、制定机关及认定事项授权。"] },
   fun nonprofit county m auth => (nonprofit.and county, competent m auth)⟩

theorem application_iff (n c a : FactStatus) (m : Option Maker) :
    (recognition.expected n c m a).1 = .established ↔
      n = .established ∧ c = .established :=
  FactStatus.and_eq_established_iff n c

/-- 同一民办园的认定状态决定第24条第一句所指的指导价管理依据。 -/
@[legal_model] def guidance : LegalModel ((Provider → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 24 "3"
       "普惠性民办幼儿园接受政府扶持，收费实行政府指导价管理。"
     methods := [.literal, .systematic]
     supporting := [⟨service.reading.source, .relatedProvision, "区分公办与普惠性民办两种身份。"⟩]
     conclusion := "本句只就普惠性民办园规定指导价管理，单有普惠服务义务不足以援引本句。"
     scopeNote := "不判断其他依据或具体项目的价格形式。"
     externalFacts := ["同一园的公办和普惠性民办身份。"] },
   fun k =>
     if k .publicGarden = .established ∧ k .inclusivePrivate = .established then .undetermined
     else k .inclusivePrivate⟩

theorem application_not_status (a r : FactStatus) (m : Option Maker) :
    let k : Provider → FactStatus := fun | .publicGarden => .negated | .inclusivePrivate => r
    (recognition.expected .established .established m a).1 = .established ∧
    service.expected k = r ∧ guidance.expected k = r := by
  cases r <;> exact ⟨rfl, rfl, rfl⟩

theorem conflicting_evidence (k : Provider → FactStatus)
    (h : k .publicGarden = .established) (p : k .inclusivePrivate = .established) :
    service.expected k = .undetermined ∧ guidance.expected k = .undetermined := by
  simp [service, guidance, h, p]

example : let k : Provider → FactStatus := fun
            | .publicGarden => .established
            | .inclusivePrivate => .negated
          service.expected k = .established ∧ guidance.expected k = .negated := by
  exact ⟨rfl, rfl⟩

/-- 第68条分别列明的收费标准适用对象和成本调查对象。 -/
@[legal_model, legal_non_action] inductive Garden where
  | publicGarden | nonprofit | forProfit
  deriving DecidableEq, Repr

@[legal_model] def regulated : LegalModel (List Garden) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 68 "1"
       "公办幼儿园和非营利性民办幼儿园"
     methods := [.literal]
     conclusion := "非营利性民办园不另限已认定普惠的园。"
     scopeNote := "第一款的收费标准对象。" },
   [.publicGarden, .nonprofit]⟩

@[legal_model] def regulatedTerms : LegalModel.EnumerationMapping regulated :=
  { entries := [("公办幼儿园", [.publicGarden]), ("非营利性民办幼儿园", [.nonprofit])] }

@[legal_model] def investigable : LegalModel (List Garden) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 68 "2"
       "营利性民办幼儿园"
     methods := [.literal]
     conclusion := "本款明列的调查对象为营利性民办园，市场调节价另核。"
     scopeNote := "仅成本调查对象的园别。" },
   [.forProfit]⟩

@[legal_model] def investigableTerms : LegalModel.EnumerationMapping investigable :=
  { entries := [("营利性民办幼儿园", [.forProfit])] }

/-- 前项只问园别，后项独立核制定机关。 -/
@[legal_model] def price :
    LegalModel (Option Garden → Option Maker → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 68 "1"
       "省级人民政府或者其授权的设区的市级人民政府根据办园成本、经济发展水平和群众承受能力等因素，合理确定公办幼儿园和非营利性民办幼儿园的收费标准，并建立定期调整机制。"
     methods := [.literal]
     conclusion := "公办与非营利性民办均在列，市级制定收费标准须有针对收费的授权。"
     scopeNote := "未核具体收费项目、标准合理性或定期调整机制。"
     externalFacts := ["园别、制定机关与收费事项授权。"] },
   fun k m a =>
     (match k with
      | none => .undetermined
      | some g => .ofBool (regulated.expected.contains g), competent m a)⟩

theorem separate_delegations (n c r f : FactStatus) (k : Option Garden) :
    (recognition.expected n c (some .districtCity) r).2 = r ∧
    (price.expected k (some .districtCity) f).2 = f := by
  exact ⟨rfl, rfl⟩

theorem maker_boundary (n c r f : FactStatus) (k : Option Garden) :
    (recognition.expected n c none r).2 = .undetermined ∧
    (price.expected k none f).2 = .undetermined ∧
    (recognition.expected n c (some .province) r).2 = .established ∧
    (price.expected k (some .province) f).2 = .established := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 核实调查条件后再问特定机关能否据此调查。 -/
@[legal_model] def investigation :
    LegalModel (Option Garden → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 68 "2"
       "县级以上地方人民政府及有关部门应当加强对幼儿园收费的监管，必要时可以对收费实行市场调节价的营利性民办幼儿园开展成本调查，引导合理收费，遏制过高收费。"
     methods := [.literal]
     conclusion := "营利性民办、实行市场调节价且确有必要时，法定主体可以调查。"
     scopeNote := "不将一般监管职责等同于必须调查。"
     externalFacts := ["园别、价格形式、必要性、县级以上地方政府或有关部门的具体职责。"] },
   fun k market necessary actor =>
     let grounds := match k with
       | none => FactStatus.undetermined
       | some g => (FactStatus.ofBool (investigable.expected.contains g)).and (market.and necessary)
     (grounds, if actor = .established then grounds else .undetermined)⟩

theorem investigation_iff (k : Option Garden) (p n a : FactStatus) :
    (investigation.expected k p n a).2 = .established ↔
      a = .established ∧ k = some .forProfit ∧ p = .established ∧ n = .established := by
  cases k with
  | none => cases a <;> simp [investigation]
  | some g => cases g <;> cases a <;> cases p <;> cases n <;> decide

theorem investigation_actor (p n a : FactStatus) (h : a ≠ .established) :
    (investigation.expected (some .forProfit) p n a) = (p.and n, .undetermined) := by
  cases a <;> first | contradiction | exact Prod.ext (FactStatus.established_and _) rfl

theorem price_scope (g : Garden) (m : Option Maker) (a : FactStatus) :
    (price.expected (some g) m a).1 = .established ↔
      g = .publicGarden ∨ g = .nonprofit := by
  cases g <;> simp [price, regulated, FactStatus.ofBool] <;> decide

/-- 在同一年度分别核对依法审计和向法定部门提交经审计报告。 -/
@[legal_model] def annual :
    LegalModel (Option Garden → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 70 "2"
       "民办幼儿园每年应当依法进行审计，并向县级人民政府教育行政部门提交经审计的财务会计报告。"
     methods := [.literal]
     conclusion := "民办园两项均须完成，营利性质不改变要求。"
     scopeNote := "不以民办园程序评价公办园，不推算具体截止日。"
     externalFacts := ["园别、本年度依法审计、向县级政府教育行政部门提交经审计的本期报告。"] },
   fun k audit report =>
     match k with
     | some .nonprofit | some .forProfit => audit.and report
     | _ => .undetermined⟩

theorem annual_iff (k : Option Garden) (a r : FactStatus) :
    annual.expected k a r = .established ↔
      (k = some .nonprofit ∨ k = some .forProfit) ∧ a = .established ∧ r = .established := by
  cases k with
  | none => simp [annual]
  | some g => cases g <;> simp [annual, FactStatus.and_eq_established_iff]

/-- 两类民办园已依法审计时，年度核验结果逐一保留报告提交的三种状态。 -/
theorem annual_after_private_audit (g : Garden) (r : FactStatus)
    (h : g = .nonprofit ∨ g = .forProfit) :
    annual.expected (some g) .established r = r := by
  rcases h with rfl | rfl <;> cases r <;> rfl

-- 若把提交待核一律判为未交，第一项会与第二项同为否定。
example :
    annual.expected (some .nonprofit) .established .undetermined = .undetermined ∧
    annual.expected (some .nonprofit) .established .negated = .negated := ⟨rfl, rfl⟩

theorem unknown_garden (m : Option Maker) (a p n r : FactStatus) :
    (price.expected none m a).1 = .undetermined ∧
    investigation.expected none p n a = (.undetermined, .undetermined) ∧
    annual.expected none a r = .undetermined := by
  cases a <;> exact ⟨rfl, rfl, rfl⟩

example : annual.expected (some .nonprofit) .established .negated = .negated ∧
    annual.expected (some .forProfit) .established .undetermined = .undetermined := by
  exact ⟨rfl, rfl⟩

/-- 各标准均以生均为单位。公办两种标准可择一，民办补助另查。 -/
@[legal_model, legal_non_action] inductive Standard where
  | appropriation | operating | subsidy
  deriving DecidableEq, Repr

@[legal_model] def standards : LegalModel (List Standard) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 63 "2"
       "公办幼儿园生均财政拨款标准或者生均公用经费标准，以及普惠性民办幼儿园生均财政补助标准"
     methods := [.literal]
     conclusion := "前两项对应公办，第三项对应普惠性民办。"
     scopeNote := "仅列标准类别，不确定金额。" },
   [.appropriation, .operating, .subsidy]⟩

@[legal_model] def standardTerms : LegalModel.EnumerationMapping standards :=
  { entries := [("公办幼儿园生均财政拨款标准", [.appropriation]),
                ("生均公用经费标准", [.operating]),
                ("普惠性民办幼儿园生均财政补助标准", [.subsidy])] }

/-- 同一标准按规定制定、按规定落实分别取证。 -/
@[legal_model] structure Record where
  adopted : FactStatus
  implemented : FactStatus

@[legal_model] def funding : LegalModel ((Standard → Record) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 63 "2"
       "省级人民政府制定并落实公办幼儿园生均财政拨款标准或者生均公用经费标准，以及普惠性民办幼儿园生均财政补助标准。"
     methods := [.literal]
     conclusion := "制定与落实须落在同一标准上，公办任一路径完整还须民办补助标准完整。"
     scopeNote := "仅第一句的省级标准组合，不判具体拨付或残疾学前儿童标准的提高幅度。"
     externalFacts := ["各项制定与落实是否分别符合规定。"] },
   fun x =>
     let complete := fun i => (x i).adopted.and (x i).implemented
     ((complete .appropriation).or (complete .operating)).and (complete .subsidy)⟩

theorem funding_iff (x : Standard → Record) :
    funding.expected x = .established ↔
      ((x .appropriation).adopted = .established ∧ (x .appropriation).implemented = .established ∨
       (x .operating).adopted = .established ∧ (x .operating).implemented = .established) ∧
      (x .subsidy).adopted = .established ∧ (x .subsidy).implemented = .established := by
  have either (a b : FactStatus) :
      a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> decide
  simp only [funding, FactStatus.and_eq_established_iff, either]

/-- 只制定拨款标准、只落实公用经费标准，不能拼出一条完整公办路径。 -/
theorem split_steps (s : Record) :
    funding.expected (fun
      | .appropriation => ⟨.established, .negated⟩
      | .operating => ⟨.negated, .established⟩
      | .subsidy => s) = .negated := by
  rfl

/-- 第四项所涉标准缺口独立于归责，缺口不自动归给某一机关。 -/
@[legal_model] def shortfall : LegalModel ((Standard → Record) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 75 "1.4"
       "（四）未按照规定制定并落实公办幼儿园生均财政拨款标准或者生均公用经费标准、普惠性民办幼儿园生均财政补助标准；"
     methods := [.literal, .systematic]
     supporting := [⟨funding.reading.source, .relatedProvision, "按第63条第二款第一句的标准组合核对。"⟩]
     conclusion := "公办两路均不完整或普惠性民办补助不完整即可构成所查缺口。"
     scopeNote := "仅查第63条第二款第一句所涉事实，其他不合规情形另核。" },
   fun x => (funding.expected x).not⟩

/-- 返回限期改正依据与对所查人员的处分依据。 -/
@[legal_model] def response :
    LegalModel ((Standard → Record) → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_080", "2025-06-01"⟩ 75 "1"
       "地方各级人民政府及有关部门有下列情形之一的，由上级机关或者有关部门按照职责分工责令限期改正；情节严重的，对负有责任的领导人员和直接责任人员依法给予处分："
     methods := [.literal, .systematic]
     supporting := [⟨shortfall.reading.source, .relatedProvision, "只接入第四项的标准缺口。"⟩]
     conclusion := "缺口归属于法定主体时由上级机关或有关部门依职责责令限期改正。处分还须情节严重且对象为负有责任的领导人员或直接责任人员。"
     scopeNote := "仅判断所查事由，主体或职责归属不符、未明时均不判断处理。"
     externalFacts := ["地方各级政府或有关部门对所查事项的职责归属、严重程度、个人责任身份。"] },
   fun x responsible serious person =>
     if responsible = .established then
       (shortfall.expected x, (shortfall.expected x).and (serious.and person))
     else (.undetermined, .undetermined)⟩

theorem subsidy_pivotal (x : Standard → Record)
    (h : x .operating = ⟨.established, .established⟩)
    (d : (x .subsidy).adopted = .established) :
    shortfall.expected x = (x .subsidy).implemented.not := by
  simp only [shortfall, funding, h, d, FactStatus.established_and]
  have absorb (a : FactStatus) : a.or .established = .established := by
    cases a <;> rfl
  rw [absorb, FactStatus.established_and]

theorem attribution_pending (x : Standard → Record) (a s p : FactStatus) (h : a ≠ .established) :
    response.expected x a s p = (.undetermined, .undetermined) := by
  simp [response, h]

/-- 归属已核实时，严重程度和人员责任身份均不改变限期改正的依据。 -/
theorem attributed_correction_eq_shortfall (x : Standard → Record) (s p : FactStatus) :
    (response.expected x .established s p).1 = shortfall.expected x := by
  rfl

-- 公用经费标准完整、民办补助已制定却未落实。若严重时跳过改正，首项会误为否定。
example :
    response.expected (fun
      | .appropriation => ⟨.undetermined, .undetermined⟩
      | .operating => ⟨.established, .established⟩
      | .subsidy => ⟨.established, .negated⟩)
      .established .established .established = (.established, .established) := rfl

theorem discipline_iff (x : Standard → Record) (a s p : FactStatus) :
    (response.expected x a s p).2 = .established ↔
      a = .established ∧ funding.expected x = .negated ∧
      s = .established ∧ p = .established := by
  have neg (b : FactStatus) : b.not = .established ↔ b = .negated := by
    cases b <;> decide
  by_cases h : a = .established <;> simp [response, h, shortfall, FactStatus.and_eq_established_iff, neg]

theorem correction_only (x : Standard → Record) (p : FactStatus)
    (h : funding.expected x = .negated) :
    response.expected x .established .negated p = (.established, .negated) := by
  simp only [response, shortfall, h, ite_true]
  rfl

-- 同名的制定机关分属两款，防止误接条号、款次或漏掉地方政府类别。
example (m : Maker) :
    recognitionRefs.referent m = some (.organizationType localGovernmentType) ∧
    priceRefs.referent m = some (.organizationType localGovernmentType) := ⟨rfl, rfl⟩

example :
    [providers.reading.source, service.reading.source, recognitionMakers.reading.source,
     recognition.reading.source, guidance.reading.source, priceMakers.reading.source,
     regulated.reading.source, price.reading.source, investigable.reading.source,
     investigation.reading.source, annual.reading.source, standards.reading.source,
     funding.reading.source, shortfall.reading.source, response.reading.source].map
      (fun s => (s.provision.article, s.provision.paragraph)) =
    [(23,"2"), (23,"2"), (24,"3"), (24,"3"), (24,"3"), (68,"1"), (68,"1"), (68,"1"),
     (68,"2"), (68,"2"), (70,"2"), (63,"2"), (63,"2"), (75,"1.4"), (75,"1")] := rfl

end CnLaw.Semantics.Administrative.Preschool.FundingAndFees
