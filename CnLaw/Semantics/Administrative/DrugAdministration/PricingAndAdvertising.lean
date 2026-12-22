import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国药品管理法》药品价格、购销与广告
2019-08-26 修订，2019-12-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b73ec9dabb2d468281d6c994b4bcdaf8.html

第85至88条查同一主体的定价义务、信息提供与利益往来，第89、90条查同一广告。
事实未核实或同一事实证据矛盾填未定。只核指定要件，不判处罚、总体合规或发布许可。
-/

namespace CnLaw.Semantics.DrugAdministration.PricingAndAdvertising
open CnLaw CnLaw.Organization

/-- 同一主体可兼有多个身份。逐项核定，不以未查明代替明确否定。 -/
@[legal_model, legal_non_action] inductive Party where
  | holder -- 药品上市许可持有人
  | producer -- 药品生产企业
  | trader -- 药品经营企业
  | medical -- 医疗机构，含医院以外的医疗机构
  deriving DecidableEq

@[legal_model] def marketParties : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 85 "1"
        "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构"
     methods := [.literal]
     conclusion := "四类身份任一成立即在本款明列范围内。"
     scopeNote := "只列本款主体，另查行为条件。"
     externalFacts := ["主体实际具备的各项身份。"] },
   [.holder, .producer, .trader, .medical]⟩

@[legal_model] def marketPartiesTerms : LegalModel.EnumerationMapping marketParties :=
  { entries := [("药品上市许可持有人", [.holder]), ("药品生产企业", [.producer]),
                ("药品经营企业", [.trader]), ("医疗机构", [.medical])] }

/-- 只有至少一个身份已确认时才对该主体下判断。范围外与主体待核均不作结论。 -/
@[legal_model] def forParty (roles : List Party) (who : Party → FactStatus)
    (result : FactStatus) : FactStatus :=
  if roles.any (fun r => who r == .established) then result else .undetermined

@[legal_model] def marketDuty : LegalModel ((Party → FactStatus) → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 85 "1"
        "依法实行市场调节价的药品，药品上市许可持有人、药品生产企业、药品经营企业和医疗机构应当按照公平、合理和诚实信用、质价相符的原则制定价格，为用药者提供价格合理的药品。"
     methods := [.literal]
     conclusion := "依法实行市场调节价才触发本款的定价原则和合理供药价格要求。"
     scopeNote := "只判断这组义务是否触发，不设价格阈值。"
     externalFacts := ["四类身份、药品是否依法实行市场调节价。"] },
   fun who market => forParty marketParties.expected who market⟩

@[legal_model] def retailParties : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 85 "2"
        "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构"
     methods := [.literal]
     conclusion := "四类身份任一成立即在本款明列范围内。"
     scopeNote := "只列本款主体，另查行为条件。"
     externalFacts := ["主体实际具备的各项身份。"] },
   [.holder, .producer, .trader, .medical]⟩

@[legal_model] def retailPartiesTerms : LegalModel.EnumerationMapping retailParties :=
  { entries := [("药品上市许可持有人", [.holder]), ("药品生产企业", [.producer]),
                ("药品经营企业", [.trader]), ("医疗机构", [.medical])] }

@[legal_model] def retailOmissions : LegalModel ((Party → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 85 "2"
        "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构应当遵守国务院药品价格主管部门关于药品价格管理的规定，制定和标明药品零售价格，禁止暴利、价格垄断和价格欺诈等行为。"
     methods := [.literal]
     conclusion := "本款没有第一款的市场调节价限定。分别核对未制定、未标明零售价。"
     scopeNote := "不评价暴利等行为或其他价格管理规定。"
     externalFacts := ["四类身份、是否已制定及是否已标明零售价格。"] },
   fun who fixed marked =>
     (forParty retailParties.expected who fixed.not, forParty retailParties.expected who marked.not)⟩

/-- 逐一从身份事实推出两款不同的适用条件。 -/
theorem drug_pricing_routes (w : Party → FactStatus) (m f l : FactStatus) :
    (marketDuty.expected w m, retailOmissions.expected w f l) =
      if w .holder = .established ∨ w .producer = .established ∨
         w .trader = .established ∨ w .medical = .established
      then (m, f.not, l.not) else (.undetermined, .undetermined, .undetermined) := by
  simp [marketDuty, retailOmissions, forParty, marketParties, retailParties, List.any_cons]
  split <;> rfl

@[legal_model] def dataParties : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 86 "1"
        "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构"
     methods := [.literal]
     conclusion := "四类身份任一成立即在本款明列范围内。"
     scopeNote := "只列本款主体，另查行为条件。"
     externalFacts := ["主体实际具备的各项身份。"] },
   [.holder, .producer, .trader, .medical]⟩

@[legal_model] def dataPartiesTerms : LegalModel.EnumerationMapping dataParties :=
  { entries := [("药品上市许可持有人", [.holder]), ("药品生产企业", [.producer]),
                ("药品经营企业", [.trader]), ("医疗机构", [.medical])] }

@[legal_model] def dataGap : LegalModel ((Party → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 86 "1"
        "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构应当依法向药品价格主管部门提供其药品的实际购销价格和购销数量等资料。"
     methods := [.literal]
     conclusion := "向药品价格主管部门提供的资料中，实际购销价格和购销数量缺一即有明列资料缺口。"
     scopeNote := "仅查两项，等字所涉其他资料另核。"
     externalFacts := ["四类身份、向指定部门依法提供本主体实际购销价格、购销数量各自的事实。"] },
   fun who price quantity => forParty dataParties.expected who (price.and quantity).not⟩

theorem drug_price_data_gap (w : Party → FactStatus) (p q : FactStatus) :
    dataGap.expected w p q =
      if w .holder = .established ∨ w .producer = .established ∨
         w .trader = .established ∨ w .medical = .established
      then p.not.or q.not else .undetermined := by
  have h : (p.and q).not = p.not.or q.not := by cases p <;> cases q <;> decide
  simp [dataGap, forParty, dataParties, List.any_cons, h]

@[legal_model] def disclosureGaps : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 87 "1"
        "医疗机构应当向患者提供所用药品的价格清单，按照规定如实公布其常用药品的价格，加强合理用药管理。"
     methods := [.literal]
     conclusion := "对患者的用药价格清单与常用药价格公示的受众和对象不同，分别报告缺漏。"
     scopeNote := "仅查医疗机构两项价格披露，不评合理用药管理。"
     externalFacts := ["医疗机构身份、已向患者提供所用药品价格清单、已按规定如实公布常用药品价格。"] },
   fun medical itemized publicized =>
     if medical = .established then (itemized.not, publicized.not)
     else (.undetermined, .undetermined)⟩

theorem drug_disclosure_independent (i p : FactStatus) :
    disclosureGaps.expected .established i p = (i.not, p.not) ∧
    disclosureGaps.expected .negated i p = (.undetermined, .undetermined) ∧
    disclosureGaps.expected .undetermined i p = (.undetermined, .undetermined) := by
  cases i <;> cases p <;> decide

/-- 已向主管部门提供两类资料且给了患者清单，仍须单查公示。 -/
theorem drug_medical_reporting_channels (w : Party → FactStatus) (h : w .medical = .established)
    (p : FactStatus) :
    dataGap.expected w .established .established = .negated ∧
    disclosureGaps.expected (w .medical) .established p = (.negated, p.not) := by
  rw [drug_price_data_gap, h]
  simp [disclosureGaps, FactStatus.not]
  rfl

@[legal_model] def tradeParties : LegalModel (List Party) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 88 "1"
        "药品上市许可持有人、药品生产企业、药品经营企业和医疗机构"
     methods := [.literal]
     conclusion := "四类身份任一成立即在本款明列范围内。"
     scopeNote := "只列本款主体，另查行为条件。"
     externalFacts := ["主体实际具备的各项身份。"] },
   [.holder, .producer, .trader, .medical]⟩

@[legal_model] def tradePartiesTerms : LegalModel.EnumerationMapping tradeParties :=
  { entries := [("药品上市许可持有人", [.holder]), ("药品生产企业", [.producer]),
                ("药品经营企业", [.trader]), ("医疗机构", [.medical])] }

@[legal_model] def inducement : LegalModel ((Party → FactStatus) → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 88 "1"
        "禁止药品上市许可持有人、药品生产企业、药品经营企业和医疗机构在药品购销中给予、收受回扣或者其他不正当利益。"
     methods := [.literal]
     conclusion := "药品购销场景、给予或收受、回扣或其他不正当利益三组条件须同时成立。"
     scopeNote := "先输出行为和利益要件，再核主体及记录一致性。第二款另核。"
     assumptions := ["每条记录限一次单向转移的一项利益，同一主体方向互斥，其他指回扣以外。多次转移或混合利益逐项核对。"]
     externalFacts := ["四类身份、药品购销场景、就同一利益的给予、收受及其回扣或其他不正当利益属性。分别核对每一笔往来。"] },
   fun who trade give receive rebate other =>
     let elements := trade.and ((give.or receive).and (rebate.or other))
     let conflict := (give.and receive).or (rebate.and other)
     (elements, if conflict = .established then .undetermined
                else forParty tradeParties.expected who elements)⟩

@[legal_auxiliary "三值析取肯定条件，供不同组合规则化简"]
private theorem eitherConfirmed (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

theorem drug_trade_benefit (w : Party → FactStatus) (t g r b o : FactStatus) :
    (inducement.expected w t g r b o).1 =
      (((g.and b).or (g.and o)).or ((r.and b).or (r.and o))).and t := by
  simp only [inducement]
  cases t <;> cases g <;> cases r <;> cases b <;> cases o <;> decide

theorem drug_trade_consistency (w : Party → FactStatus) (t g r b o : FactStatus) :
    (inducement.expected w t g r b o).2 =
      if (g = .established ∧ r = .established) ∨ (b = .established ∧ o = .established)
      then .undetermined
      else if w .holder = .established ∨ w .producer = .established ∨
         w .trader = .established ∨ w .medical = .established
      then t.and ((g.or r).and (b.or o)) else .undetermined := by
  simp [inducement, forParty, tradeParties, List.any_cons, eitherConfirmed,
    FactStatus.and_eq_established_iff]

@[legal_model] def adRelease : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 89 "1"
        "药品广告应当经广告主所在地省、自治区、直辖市人民政府确定的广告审查机关批准；未经批准的，不得发布。"
     methods := [.literal]
     conclusion := "对药品广告分别判断未经法定批准的发布禁令和实际触及禁令的情形。"
     scopeNote := "批准须来自广告主所在地省级人民政府确定的广告审查机关。不从批准推导内容合规。"
     externalFacts := ["是否药品广告、截至拟发布或实际发布时是否已有该机关的有效批准、是否实际发布。"] },
   fun drug approved released =>
     let barred := drug.and approved.not
     (barred, barred.and released)⟩

theorem drug_ad_release_stages (d a r : FactStatus) :
    (adRelease.expected d a r).1 = (a.not.and d) ∧
    ((adRelease.expected d a r).2 = .established ↔
      d = .established ∧ a = .negated ∧ r = .established) ∧
    ((adRelease.expected d a r).2 = .negated ↔
      d = .negated ∨ a = .established ∨ r = .negated) := by
  cases d <;> cases a <;> cases r <;> decide

theorem drug_ad_no_prior_approval (r : FactStatus) :
    adRelease.expected .established .negated r = (.established, r) ∧
    adRelease.expected .established .undetermined r = (.undetermined, FactStatus.undetermined.and r) := by
  cases r <;> decide

@[legal_model] def adClaims : LegalModel (FactStatus → FactStatus → FactStatus →
    FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 90 "2"
        "药品广告不得含有表示功效、安全性的断言或者保证；"
     methods := [.literal]
     conclusion := "同一表述涉及功效或安全性且构成断言或保证，即命中本句禁止内容。"
     scopeNote := "仅查药品广告中这一表述，不判断推荐证明或说明书一致性。"
     externalFacts := ["是否药品广告、该表述是否涉及功效、安全性，是否构成断言、保证。"] },
   fun drug efficacy safety assertion guarantee =>
     drug.and ((efficacy.or safety).and (assertion.or guarantee))⟩

@[legal_model] def nonDrugPromotion : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_007", "2019-12-01"⟩ 90 "3"
        "非药品广告不得有涉及药品的宣传。"
     methods := [.literal]
     conclusion := "非药品广告只要涉及药品宣传即命中本款，不要求含有保证。"
     scopeNote := "输入限广告，类别不明时不默认归入非药品广告。"
     externalFacts := ["是否药品广告，是否有涉及药品的宣传。"] },
   fun drug promotion => drug.not.and promotion⟩

theorem drug_claim_elements (d e s a g : FactStatus) :
    adClaims.expected d e s a g = .established ↔
      d = .established ∧ (e = .established ∨ s = .established) ∧
      (a = .established ∨ g = .established) := by
  simp only [adClaims, FactStatus.and_eq_established_iff, eitherConfirmed]

theorem drug_claim_excluded (d e s a g : FactStatus) :
    adClaims.expected d e s a g = .negated ↔
      d = .negated ∨ (e = .negated ∧ s = .negated) ∨
      (a = .negated ∧ g = .negated) := by
  have no (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp only [adClaims, no, FactStatus.or_eq_negated_iff]

theorem drug_promotion_class (p : FactStatus) :
    nonDrugPromotion.expected .negated p = p ∧
    nonDrugPromotion.expected .established p = .negated ∧
    nonDrugPromotion.expected .undetermined p = p.and .undetermined := by
  cases p <;> decide

/-- 即使提供已批准这一输入，也不能用它消去安全性保证的内容判断。 -/
theorem drug_approval_content_separate (r e a : FactStatus) :
    adRelease.expected .established .established r = (.negated, .negated) ∧
    adClaims.expected .established e .established a .established = .established := by
  cases r <;> cases e <;> cases a <;> decide

example :
    [marketParties.reading,
     marketDuty.reading,
     retailParties.reading,
     retailOmissions.reading,
     dataParties.reading,
     dataGap.reading,
     disclosureGaps.reading,
     tradeParties.reading,
     inducement.reading,
     adRelease.reading,
     adClaims.reading,
     nonDrugPromotion.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun x => (x.source.provision.article, x.source.provision.paragraph)))) =
      [((85, "1"), []),
       ((85, "1"), []),
       ((85, "2"), []),
       ((85, "2"), []),
       ((86, "1"), []),
       ((86, "1"), []),
       ((87, "1"), []),
       ((88, "1"), []),
       ((88, "1"), []),
       ((89, "1"), []),
       ((90, "2"), []),
       ((90, "3"), [])] := rfl

end CnLaw.Semantics.DrugAdministration.PricingAndAdvertising
