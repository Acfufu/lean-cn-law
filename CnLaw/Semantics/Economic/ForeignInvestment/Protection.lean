import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国外商投资法》平等参与、资金汇兑与技术信息保护
2019-03-15通过，2020-01-01施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b8551debdf8a4ddd91a9cb1bdb80dd9e.html

第15、16条分别核参与机会和具体待遇，第21条按资金性质区分汇入与汇出。
第22、23、39条区分侵权追责、强制转让、保密及工作人员责任。
每次查同一主体和事项。否定仅表示该项要件不齐，主体不符或不明均不作个案结论。
-/

namespace CnLaw.Semantics.ForeignInvestment.Protection
open CnLaw CnLaw.Organization

/-- 两项分别核查。前者针对依法参加制定的企业，后者针对国家制定的强制性标准。 -/
@[legal_model] def standards :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 15 "1"
       "国家保障外商投资企业依法平等参与标准制定工作"
     supporting := [⟨.inEdition ⟨"cn_05_055", "2020-01-01"⟩ 15 "2"
       "国家制定的强制性标准平等适用于外商投资企业。", .relatedProvision, "另查标准适用阶段。"⟩]
     methods := [.literal]
     conclusion := "未平等参与制定和受到不平等适用可分别成立。适用阶段无需证明企业曾参与制定。"
     scopeNote := "不评价信息公开、社会监督或其他标准的效力。"
     externalFacts := ["外商投资企业身份、依法参与资格、制定中差别待遇、国家制定的强制性标准、适用中差别待遇。"] },
   fun enterprise eligible unequalVoice compulsory unequalUse =>
     if enterprise = .established then
       (eligible.and unequalVoice, compulsory.and unequalUse)
     else (.undetermined, .undetermined)⟩

theorem standard_application_independent (eligible voice compulsory use : FactStatus) :
    (standards.expected .established eligible voice compulsory use).2 = .established ↔
      compulsory = .established ∧ use = .established := by
  exact FactStatus.and_eq_established_iff _ _

theorem standard_voice_independent (eligible voice compulsory use : FactStatus) :
    (standards.expected .established eligible voice compulsory use).1 = .established ↔
      eligible = .established ∧ voice = .established := by
  exact FactStatus.and_eq_established_iff _ _

/-- 政府采购中两类标的，分别按生产地、提供地核查。 -/
@[legal_model, legal_non_action] inductive Supply where
  | product | service
  deriving DecidableEq

@[legal_model] def supplies : LegalModel (List Supply) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 16 "1"
       "在中国境内生产的产品、提供的服务"
     methods := [.literal]
     conclusion := "境内分别修饰生产和提供。"
     scopeNote := "不以企业注册地代替履行地点。" },
   [.product, .service]⟩

@[legal_model] def supplyTerms : LegalModel.EnumerationMapping supplies :=
  { entries := [("生产的产品", [.product]), ("提供的服务", [.service])] }

/-- 按标的类型查询对应地点事实。第一项查参与受阻，第二项查标的受差别待遇。 -/
@[legal_model] def procurement :
    LegalModel (FactStatus → FactStatus → FactStatus → Supply → (Supply → FactStatus) →
      FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 16 "1"
       "国家保障外商投资企业依法通过公平竞争参与政府采购活动。政府采购依法对外商投资企业在中国境内生产的产品、提供的服务平等对待。"
     methods := [.literal]
     conclusion := "第一句保障公平竞争机会，第二句对标的另查境内联系。"
     scopeNote := "限政府采购，不推断中标或境外标的可受歧视。"
     externalFacts := ["企业身份、依法参与竞争的资格、竞争受阻、标的类型、各类标的境内联系和不平等待遇。"] },
   fun enterprise eligible barrier kind domestic unequal =>
     if enterprise = .established then
       (eligible.and barrier, (domestic kind).and unequal)
     else (.undetermined, .undetermined)⟩

theorem procurement_domestic_test (e b u : FactStatus) (k : Supply) (d : Supply → FactStatus) :
    (procurement.expected .established e b k d u).2 = .established ↔
      d k = .established ∧ u = .established := by
  exact FactStatus.and_eq_established_iff _ _

theorem procurement_competition_test (e b u : FactStatus) (k : Supply) (d : Supply → FactStatus) :
    (procurement.expected .established e b k d u).1 = .established ↔
      e = .established ∧ b = .established := by
  exact FactStatus.and_eq_established_iff _ _

theorem procurement_barrier_without_origin (k : Supply) (u : FactStatus) :
    procurement.expected .established .established .established k
      (fun _ => .undetermined) u =
      (.established, FactStatus.undetermined.and u) := rfl

theorem unverified_enterprise_treatment (a e b x y : FactStatus) (h : a ≠ .established)
    (k : Supply) (d : Supply → FactStatus) :
    standards.expected a e b x y = (.undetermined, .undetermined) ∧
    procurement.expected a e b k d y = (.undetermined, .undetermined) := by
  simp [standards, procurement, h]

/-- 第21条明列的资金性质。补偿和赔偿均另核取得是否合法。 -/
@[legal_model, legal_non_action] inductive Fund where
  | contribution | profit | capitalGain | disposal | royalty | compensation | damages | liquidation
  deriving DecidableEq

@[legal_model] def funds : LegalModel (List Fund) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 21 "1"
       "出资、利润、资本收益、资产处置所得、知识产权许可使用费、依法获得的补偿或者赔偿、清算所得等"
     methods := [.literal]
     conclusion := "补偿、赔偿择一即可归类。“等”不赋予未列款项当然汇兑资格。"
     scopeNote := "只列明示类别，未归类时保留未定。" },
   [.contribution, .profit, .capitalGain, .disposal, .royalty, .compensation, .damages, .liquidation]⟩

@[legal_model] def fundTerms : LegalModel.EnumerationMapping funds :=
  { entries := [("出资", [.contribution]), ("利润", [.profit]), ("资本收益", [.capitalGain]),
                ("资产处置所得", [.disposal]), ("知识产权许可使用费", [.royalty]),
                ("依法获得的补偿或者赔偿", [.compensation, .damages]), ("清算所得", [.liquidation])] }

@[legal_model, legal_non_action] inductive Currency where
  | renminbi | foreignExchange
  deriving DecidableEq

@[legal_model] def currencies : LegalModel (List Currency) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 21 "1" "人民币或者外汇"
     methods := [.literal]
     conclusion := "两类币种可择一使用。"
     scopeNote := "不限定具体外币品种。" },
   [.renminbi, .foreignExchange]⟩

@[legal_model] def currencyTerms : LegalModel.EnumerationMapping currencies :=
  { entries := [("人民币", [.renminbi]), ("外汇", [.foreignExchange])] }

/-- 依次输出汇入与汇出。取得合法性仅指补偿或赔偿，汇兑本身的合法性按方向另核。 -/
@[legal_model] def remittance :
    LegalModel (FactStatus → FactStatus → Option Fund → FactStatus → Option Currency →
      FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 21 "1"
       "外国投资者在中国境内的出资、利润、资本收益、资产处置所得、知识产权许可使用费、依法获得的补偿或者赔偿、清算所得等，可以依法以人民币或者外汇自由汇入、汇出。"
     methods := [.literal]
     conclusion := "境内联系与依法汇兑须并存。依法获得修饰补偿和赔偿，不以此替代汇兑本身的合法性。"
     scopeNote := "只确认明列资金的本条依据，不裁判其他资金是否准予汇兑。"
     externalFacts := ["外国投资者身份、资金境内联系、款项性质、补偿赔偿取得合法性、币种、汇入和汇出的合法性。"] },
   fun investor domestic kind acquired currency inbound outbound =>
     match kind, currency with
     | some k, some _ =>
       if investor = .established then
         let origin := match k with
           | .compensation | .damages => domestic.and acquired
           | _ => domestic
         (origin.and inbound, origin.and outbound)
       else (.undetermined, .undetermined)
     | _, _ => (.undetermined, .undetermined)⟩

theorem remittance_missing_class (i d a x y : FactStatus) (k : Option Fund) (c : Option Currency) :
    remittance.expected i d none a c x y = (.undetermined, .undetermined) ∧
    remittance.expected i d k a none x y = (.undetermined, .undetermined) := by
  cases k <;> constructor <;> rfl

theorem remittance_investor_scope (i d a x y : FactStatus) (k : Option Fund) (c : Option Currency)
    (h : i ≠ .established) :
    remittance.expected i d k a c x y = (.undetermined, .undetermined) := by
  cases k <;> cases c <;> simp [remittance, h]

theorem remittance_award_outbound (k : Fund) (hk : k = .compensation ∨ k = .damages)
    (c : Currency) (d a x y : FactStatus) :
    (remittance.expected .established d (some k) a (some c) x y).2 = .established ↔
      (d = .established ∧ a = .established) ∧ y = .established := by
  rcases hk with rfl | rfl <;> cases c <;>
    change (d.and a).and y = .established ↔ _ <;> simp only [FactStatus.and_eq_established_iff]

/-- 补偿与赔偿共用境内联系和取得合法性，汇入、汇出各核本方向。 -/
theorem remittance_award_directions (k : Fund) (hk : k = .compensation ∨ k = .damages)
    (c : Currency) (d a x y : FactStatus) :
    remittance.expected .established d (some k) a (some c) x y =
      ((d.and a).and x, (d.and a).and y) := by
  rcases hk with rfl | rfl <;> cases c <;> rfl

-- 若补偿汇入误读汇出，人民币这一例会变成两项均否定。
example : remittance.expected .established .established (some .compensation) .established
    (some .renminbi) .established .negated = (.established, .negated) := rfl

theorem remittance_ordinary_directions (k : Fund) (hc : k ≠ .compensation) (hd : k ≠ .damages)
    (c : Currency) (a x y : FactStatus) :
    remittance.expected .established .established (some k) a (some c) x y = (x, y) := by
  cases k <;> first | contradiction | (cases c <;> change (FactStatus.established.and x, FactStatus.established.and y) = (x, y) <;> simp only [FactStatus.established_and])

example (c : Currency) :
    remittance.expected .established .established (some .damages) .undetermined
      (some c) .established .established = (.undetermined, .undetermined) := by
  cases c <;> rfl

/-- 区分行政机关与其工作人员。无法归入两类的主体一律不作归责判断。 -/
@[legal_model, legal_non_action] inductive Actor where
  | agency | staff
  deriving DecidableEq

@[legal_model] def transferActors : LegalModel (List Actor) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 22 "2" "行政机关及其工作人员"
     methods := [.literal]
     conclusion := "禁令同时约束机关和其工作人员。"
     scopeNote := "不认定具体机关资格或任职事实。" },
   [.agency, .staff]⟩

@[legal_model] def transferActorTerms : LegalModel.EnumerationMapping transferActors :=
  { entries := [("行政机关", [.agency]), ("其工作人员", [.staff])] }

/-- 第一项核知识产权侵权追责条件，第二项核行政强制转让禁令。
即使行政主体未明，仍可独立核查同一事项是否构成知识产权侵权。 -/
@[legal_model] def technology :
    LegalModel (FactStatus → Option Actor → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 22 "2"
       "行政机关及其工作人员不得利用行政手段强制转让技术。"
     supporting := [⟨.inEdition ⟨"cn_05_055", "2020-01-01"⟩ 22 "1"
       "对知识产权侵权行为，严格依法追究法律责任。", .relatedProvision, "侵权追责依据单独核查。"⟩]
     methods := [.literal]
     conclusion := "禁令要求利用行政手段强制转让技术，不另以知识产权侵权成立为前提。"
     scopeNote := "限外商投资中的技术转让，不确定责任种类、协商效力或具体处罚。"
     externalFacts := ["知识产权侵权成立、主体类别、是否利用行政手段、是否强制转让技术。"] },
   fun infringement actor administrative forced =>
     (infringement, match actor with
       | some a => if a ∈ transferActors.expected then administrative.and forced else .undetermined
       | none => .undetermined)⟩

theorem forced_transfer_elements (a : Actor) (i m f : FactStatus) :
    (technology.expected i (some a) m f).2 = .established ↔
      m = .established ∧ f = .established := by
  cases a <;> exact FactStatus.and_eq_established_iff _ _

theorem forced_transfer_without_infringement (a : Actor) :
    technology.expected .negated (some a) .established .established = (.negated, .established) ∧
    technology.expected .established (some a) .negated .established = (.established, .negated) := by
  cases a <;> decide

@[legal_model] def secrecyActors : LegalModel (List Actor) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 23 "1" "行政机关及其工作人员"
     methods := [.literal]
     conclusion := "保密主体包括机关和工作人员。"
     scopeNote := "不凭机关知悉推定个人知悉。" },
   [.agency, .staff]⟩

@[legal_model] def secrecyActorTerms : LegalModel.EnumerationMapping secrecyActors :=
  { entries := [("行政机关", [.agency]), ("其工作人员", [.staff])] }

/-- 第23条权属可以重叠，逐类核实。 -/
@[legal_model, legal_non_action] inductive Holder where
  | investor | enterprise
  deriving DecidableEq

@[legal_model] def holders : LegalModel (List Holder) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 23 "1" "外国投资者、外商投资企业"
     methods := [.literal]
     conclusion := "任一类权属成立即可，无须两者共有。"
     scopeNote := "限第23条，不限定第39条的权属。" },
   [.investor, .enterprise]⟩

@[legal_model] def holderTerms : LegalModel.EnumerationMapping holders :=
  { entries := [("外国投资者", [.investor]), ("外商投资企业", [.enterprise])] }

/-- 同一信息及行为。提供指向他人提供，违法性指若按所查方式提供是否违法，独立于实际有无提供。 -/
@[legal_model] structure Disclosure where
  secret : FactStatus
  learnedOnDuty : FactStatus
  leaked : FactStatus
  provided : FactStatus
  unlawful : FactStatus

/-- 两条共同的事实条件。泄露独立成立，提供须另有非法性。 -/
@[legal_model] def exposure (d : Disclosure) : FactStatus :=
  (d.secret.and d.learnedOnDuty).and (d.leaked.or (d.provided.and d.unlawful))

/-- 分别核保密义务和明禁行为。权属仅影响本条的保护范围。 -/
@[legal_model] def confidentiality :
    LegalModel (Option Actor → (Holder → FactStatus) → Disclosure → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 23 "1"
       "行政机关及其工作人员对于履行职责过程中知悉的外国投资者、外商投资企业的商业秘密，应当依法予以保密，不得泄露或者非法向他人提供。"
     methods := [.literal]
     conclusion := "保密义务不以已经泄露为条件。泄露和非法向他人提供任一项即可触犯明文禁令。"
     scopeNote := "不由未发现这两项行为推定已尽全部保密义务。"
     externalFacts := ["主体、是否属于外国投资者或外商投资企业的秘密、商业秘密属性、履职知悉和披露事实。"] },
   fun actor owns d =>
     let owner := (owns .investor).or (owns .enterprise)
     match actor with
     | some a => if a ∈ secrecyActors.expected then
         (owner.and (d.secret.and d.learnedOnDuty), owner.and (exposure d))
       else (.undetermined, .undetermined)
     | none => (.undetermined, .undetermined)⟩

theorem investment_secrecy_duty (a : Actor) (o : Holder → FactStatus) (d : Disclosure) :
    (confidentiality.expected (some a) o d).1 = .established ↔
      (o .investor = .established ∨ o .enterprise = .established) ∧
      d.secret = .established ∧ d.learnedOnDuty = .established := by
  have h (x y : FactStatus) : x.or y = .established ↔ x = .established ∨ y = .established := by
    cases x <;> cases y <;> decide
  cases a <;>
    change ((o .investor).or (o .enterprise)).and (d.secret.and d.learnedOnDuty) = .established ↔ _ <;>
    simp only [FactStatus.and_eq_established_iff, h]

theorem investment_illegal_supply (a : Actor) (p u : FactStatus) :
    (confidentiality.expected (some a) (fun _ => .established)
      ⟨.established, .established, .negated, p, u⟩).2 = .established ↔
        p = .established ∧ u = .established := by
  cases a <;> cases p <;> cases u <;> decide

/-- 权属与履职知悉决定保密义务。违反禁令另查泄露或非法提供。 -/
theorem investment_confidentiality_facts (a : Actor) (o : Holder → FactStatus) (d : Disclosure) :
    let owner := (o .investor).or (o .enterprise)
    let learned := d.secret.and d.learnedOnDuty
    let conduct := d.leaked.or (d.provided.and d.unlawful)
    confidentiality.expected (some a) o d = (owner.and learned, owner.and (learned.and conduct)) := by
  cases a <;> rfl

theorem investment_unknown_actor (i m f : FactStatus) (o : Holder → FactStatus) (d : Disclosure) :
    technology.expected i none m f = (i, .undetermined) ∧
    confidentiality.expected none o d = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl⟩

/-- 只核第39条商业秘密分支。处分与追究刑责分列，不把第23条权属限定移植到本条。 -/
@[legal_model] def staffLiability :
    LegalModel (Option Actor → Disclosure → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_055", "2020-01-01"⟩ 39 "1"
       "行政机关工作人员在外商投资促进、保护和管理工作中滥用职权、玩忽职守、徇私舞弊的，或者泄露、非法向他人提供履行职责过程中知悉的商业秘密的，依法给予处分；构成犯罪的，依法追究刑事责任。"
     methods := [.literal]
     conclusion := "工作人员泄露或非法向他人提供履职知悉的商业秘密触发处分，追究刑责另须构成犯罪。"
     scopeNote := "限外商投资工作中的商业秘密分支。不核其他失职行为或罪名，不由机关行为推定个人责任。若该分支事实已否定却称该行为构成犯罪，两项均待核。"
     externalFacts := ["工作人员身份、商业秘密和履职知悉、泄露或非法提供、是否构成犯罪。"] },
   fun actor d crime =>
     match actor with
     | some .staff =>
       if exposure d = .negated ∧ crime = .established then (.undetermined, .undetermined)
       else (exposure d, (exposure d).and crime)
     | _ => (.undetermined, .undetermined)⟩

theorem investment_staff_leak (p u c : FactStatus) :
    staffLiability.expected (some .staff) ⟨.established, .established, .established, p, u⟩ c =
      (.established, c) := by
  cases p <;> cases u <;> cases c <;> decide

theorem investment_staff_crime (d : Disclosure) (c : FactStatus) :
    (staffLiability.expected (some .staff) d c).2 = .established ↔
      ((confidentiality.expected (some .staff) (fun _ => .established) d).2 = .established ∧
        c = .established) := by
  change (if exposure d = .negated ∧ c = .established then
    (FactStatus.undetermined, FactStatus.undetermined) else (exposure d, (exposure d).and c)).2 =
    .established ↔ FactStatus.established.and (exposure d) = .established ∧ c = .established
  cases exposure d <;> cases c <;> decide

theorem investment_staff_discipline_facts (d : Disclosure) (c : FactStatus) :
    let act := (d.secret.and d.learnedOnDuty).and (d.leaked.or (d.provided.and d.unlawful))
    (staffLiability.expected (some .staff) d c).1 =
      if act = .negated ∧ c = .established then .undetermined else act := by
  by_cases h : exposure d = .negated ∧ c = .established
  · simp only [staffLiability, ite_eq_left h]
    exact (ite_eq_left h).symm
  · simp only [staffLiability, ite_eq_right h]
    exact (ite_eq_right h).symm

theorem investment_staff_criminal_facts (d : Disclosure) (c : FactStatus) :
    let act := (d.secret.and d.learnedOnDuty).and (d.leaked.or (d.provided.and d.unlawful))
    (staffLiability.expected (some .staff) d c).2 =
      if act = .negated ∧ c = .established then .undetermined else act.and c := by
  by_cases h : exposure d = .negated ∧ c = .established
  · simp only [staffLiability, ite_eq_left h]
    exact (ite_eq_left h).symm
  · simp only [staffLiability, ite_eq_right h]
    exact (ite_eq_right h).symm

theorem investment_staff_conflict (d : Disclosure) (h : exposure d = .negated) :
    staffLiability.expected (some .staff) d .established = (.undetermined, .undetermined) := by
  simp [staffLiability, h]

theorem investment_secret_owner_pending (p u : FactStatus) :
    let d : Disclosure := ⟨.established, .established, .established, p, u⟩
    confidentiality.expected (some .staff) (fun _ => .undetermined) d =
      (.undetermined, .undetermined) ∧
    staffLiability.expected (some .staff) d .undetermined = (.established, .undetermined) := by
  cases p <;> cases u <;> decide

/-- 非法提供已查明时，权属待核不妨碍对已知工作人员分别核查处分和刑责。 -/
theorem investment_supply_owner_pending (c : FactStatus) :
    let d : Disclosure := ⟨.established, .established, .negated, .established, .established⟩
    confidentiality.expected (some .staff) (fun _ => .undetermined) d =
      (.undetermined, .undetermined) ∧
    staffLiability.expected (some .staff) d c = (.established, c) := by
  cases c <;> decide

-- 若处分只看泄露，未泄露但非法提供且不构罪时会漏掉处分。
example : staffLiability.expected (some .staff)
    ⟨.established, .established, .negated, .established, .established⟩ .negated =
    (.established, .negated) := rfl

theorem investment_agency_no_attribution (d : Disclosure) (c : FactStatus) :
    staffLiability.expected (some .agency) d c = (.undetermined, .undetermined) ∧
    staffLiability.expected none d c = (.undetermined, .undetermined) := by
  exact ⟨rfl, rfl⟩

example : confidentiality.expected (some .agency) (fun _ => .established)
    ⟨.established, .established, .negated, .established, .undetermined⟩ =
    (.established, .undetermined) := rfl

example : staffLiability.expected (some .staff)
    ⟨.established, .negated, .established, .negated, .undetermined⟩ .established =
    (.undetermined, .undetermined) := rfl

-- 主引与辅助依据按法条顺序核对，含所有明列范围。
example :
    [standards.reading, supplies.reading, procurement.reading, funds.reading, currencies.reading,
     remittance.reading, transferActors.reading, technology.reading, secrecyActors.reading, holders.reading,
     confidentiality.reading, staffLiability.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph) ::
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph))) =
      [[(15,"1"),(15,"2")],[(16,"1")],[(16,"1")],[(21,"1")],[(21,"1")],[(21,"1")],
       [(22,"2")],[(22,"2"),(22,"1")],[(23,"1")],[(23,"1")],[(23,"1")],[(39,"1")]] := rfl

end CnLaw.Semantics.ForeignInvestment.Protection
