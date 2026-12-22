import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.CivilCommercial.Company.Transactions
import CnLaw.Semantics.CivilCommercial.Company.CreditorNotice

/-!
# 股份公司为减资收购本公司股份时的证据交叉核对

《公司法》2023 年修订，2024 年 7 月 1 日起施行。只看同一非上市股份公司、
同一普通非同比减资事项、同一被通知债权人。核对所列证据是否全为正面，
不判断协议效力、债权人保护是否完成、减资完成或回购请求能否得到支持。
-/

namespace CnLaw.Semantics.CompanyLaw.ReductionRepurchase
open CreditorNotice

/-- 所有字段均须显式传入。适用范围、是否具备非同比减资依据及收购决议
均需另查。类别清单须涵盖章程要求，只有核明无需类别表决才填 some []。 -/
@[legal_model]
structure Evidence where
  applicableEdition : Option Bool
  unlistedStockCompany : Option Bool
  ordinaryNonProportionalReduction : Option Bool
  acquisitionForReduction : Option Bool
  statuteOrCharterException : Option Bool
  acquisitionApprovedByShareholders : Option Bool
  general : Option MeetingVotes
  requiredClasses : Option (List Nat)
  ballot : Nat → Option MeetingVotes
  notice : Option Event
  publicationEvent : Option Event

/-- S1 清单未明与核实清单为空有别。 -/
@[legal_model]
def votes (x : Evidence) : Option Bool :=
  x.requiredClasses.bind (fun ids => capitalReductionVotes x.general ids x.ballot)

/-- S2 针对普通减资，分别保留无记录、日期未决、迟延和及时。 -/
@[legal_model]
def times (x : Evidence) : Option Timing × Option Timing :=
  (x.notice.bind (individualNotice .reduction), x.publicationEvent.map (publication .reduction))

/-- S3 只问所列证据是否共同满足。false 含范围外、反证及未知，不作实体否定。
分别核查两项决议内容，不由减资票数推定收购获批。 -/
@[legal_model]
def documented (x : Evidence) : Bool :=
  decide (x.applicableEdition = some true ∧ x.unlistedStockCompany = some true ∧
    x.ordinaryNonProportionalReduction = some true ∧ x.acquisitionForReduction = some true ∧
    x.statuteOrCharterException = some true ∧ x.acquisitionApprovedByShareholders = some true ∧
    votes x = some true ∧ times x = (some .timely, some .timely))

theorem documented_iff (x : Evidence) :
    documented x = true ↔
      x.applicableEdition = some true ∧ x.unlistedStockCompany = some true ∧
      x.ordinaryNonProportionalReduction = some true ∧ x.acquisitionForReduction = some true ∧
      x.statuteOrCharterException = some true ∧ x.acquisitionApprovedByShareholders = some true ∧
      votes x = some true ∧ times x = (some .timely, some .timely) := by
  simp only [documented, decide_eq_true_eq]

theorem unknown_roster (x : Evidence) (h : x.requiredClasses = none) :
    votes x = none ∧ documented x = false := by
  simp [documented, votes, h]

theorem incomplete_ballot (x : Evidence) (ids : List Nat) (id : Nat)
    (hr : x.requiredClasses = some ids) (hm : id ∈ ids) (hb : x.ballot id = none) :
    votes x = none ∧ documented x = false := by
  simp [documented, votes, hr, missing_class_ballot x.general ids x.ballot id hm hb]

theorem each_meeting (x : Evidence) (ids : List Nat) (g : MeetingVotes)
    (cs : List MeetingVotes) (hr : x.requiredClasses = some ids) (hg : x.general = some g)
    (hn : ids.Nodup) (hm : ids.mapM x.ballot = some cs)
    (gv : g.consistent = true) (cv : cs.all MeetingVotes.consistent = true) :
    votes x = some true ↔
      ∀ v ∈ g :: cs, 0 < v.present ∧ 2 * v.present ≤ 3 * v.yes := by
  simpa [votes, hr, hg] using capital_reduction_all_classes g ids x.ballot cs hn hm gv cv

theorem clocks_required (x : Evidence) (h : documented x = true) :
    (∃ n, x.notice = some n ∧ individualNotice .reduction n = some .timely) ∧
    (∃ p, x.publicationEvent = some p ∧ publication .reduction p = .timely) := by
  have ht := ((documented_iff x).mp h).2.2.2.2.2.2.2
  cases hn : x.notice <;> cases hp : x.publicationEvent <;> simp_all [times]

theorem separate_approvals (x : Evidence)
    (h : x.acquisitionApprovedByShareholders ≠ some true ∨ x.statuteOrCharterException ≠ some true) :
    documented x = false := by
  rcases h with ha | hb
  · simp [documented, ha]
  · simp [documented, hb]

/-- S1–S3 同一组输入逐项变动。迟延、缺证、反证分别保留。 -/
theorem controls :
    let x : Evidence :=
      ⟨some true, some true, some true, some true, some true, some true,
       some ⟨120,90,60⟩, some [1], fun _ => some ⟨3,3,2⟩,
       some ⟨10,some 0,some false⟩, some ⟨30,some 0,some false⟩⟩
    documented x = true ∧
    documented {x with requiredClasses := some []} = true ∧
    documented {x with requiredClasses := none} = false ∧
    votes {x with requiredClasses := some [1,1]} = none ∧
    votes {x with ballot := fun _ => some ⟨3,3,1⟩} = some false ∧
    documented {x with acquisitionApprovedByShareholders := none} = false ∧
    documented {x with statuteOrCharterException := some false} = false ∧
    documented {x with applicableEdition := none} = false ∧
    documented {x with ordinaryNonProportionalReduction := some false} = false ∧
    documented {x with notice := some ⟨11,some 0,some false⟩} = false ∧
    documented {x with publicationEvent := some ⟨31,some 0,some false⟩} = false ∧
    times {x with notice := some ⟨10,some 0,none⟩} = (some .unresolved, some .timely) ∧
    times {x with publicationEvent := none} = (some .timely, none) := by decide

@[legal_source] def art116p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_007", "2023-12-29", .ordinary 116, "3"⟩
  quotation := "股东会作出修改公司章程、增加或者减少注册资本的决议，以及公司合并、分立、解散或者变更公司形式的决议，应当经出席会议的股东所持表决权的三分之二以上通过。"

@[legal_source] def art146p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_007", "2023-12-29", .ordinary 146, "1"⟩
  quotation := "发行类别股的公司，有本法第一百一十六条第三款规定的事项等可能影响类别股股东权利的，除应当依照第一百一十六条第三款的规定经股东会决议外，还应当经出席类别股股东会议的股东所持表决权的三分之二以上通过。"

@[legal_source] def art146p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_007", "2023-12-29", .ordinary 146, "2"⟩
  quotation := "公司章程可以对需经类别股股东会议决议的其他事项作出规定。"

@[legal_source] def art162p1i1 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "1.1"⟩
  quotation := "（一）减少公司注册资本；"

@[legal_source] def art162p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "2"⟩
  quotation := "公司因前款第一项、第二项规定的情形收购本公司股份的，应当经股东会决议；公司因前款第三项、第五项、第六项规定的情形收购本公司股份的，可以按照公司章程或者股东会的授权，经三分之二以上董事出席的董事会会议决议。"

@[legal_source] def art224p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_007", "2023-12-29", .ordinary 224, "2"⟩
  quotation := "公司应当自股东会作出减少注册资本决议之日起十日内通知债权人，并于三十日内在报纸上或者国家企业信用信息公示系统公告。债权人自接到通知之日起三十日内，未接到通知的自公告之日起四十五日内，有权要求公司清偿债务或者提供相应的担保。"

@[legal_source] def art224p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_03_007", "2023-12-29", .ordinary 224, "3"⟩
  quotation := "公司减少注册资本，应当按照股东出资或者持有股份的比例相应减少出资额或者股份，法律另有规定、有限责任公司全体股东另有约定或者股份有限公司章程另有规定的除外。"

@[legal_model]
def votesBinding : LegalModel (Evidence → Option Bool) where
  reading := {
    source := art116p3
    methods := [.literal, .systematic]
    conclusion := "同一减资议案按股东会和各需表决类别分别核出席票权的三分之二。"
    supporting := [
      ⟨art146p1, .relatedProvision, "可能影响类别股权利的，另核类别表决。"⟩,
      ⟨art146p2, .relatedProvision, "需核章程增加的事项。"⟩]
    scopeNote := "只核法定票数门槛，已知零出席不算通过。"
    externalFacts := ["同一议案的全部应表决类别、合法票权及会议记录。"] }
  expected := votes

@[legal_model]
def timesBinding : LegalModel (Evidence → Option Timing × Option Timing) where
  reading := {
    source := art224p2
    methods := [.literal]
    conclusion := "同一普通减资决议日起分别核十日内通知和三十日内公告。"
    scopeNote := "单一债权人的通知与该次公告，沿用 CreditorNotice 的通常计日和末日规则。"
    assumptions := ["非弥亏减资，行为不早于决议，无特别计时规则。"]
    externalFacts := ["通知对象和行为、公告方式、日期、各自顺延日数与末日截止时刻。"] }
  expected := times

@[legal_model]
def documentedBinding : LegalModel (Evidence → Bool) where
  reading := {
    source := art162p2
    methods := [.literal, .systematic]
    conclusion := "为普通非同比减资收购本公司股份，分别核收购决议、非同比依据、减资票数和通知公告期限的正面证据。"
    supporting := [
      ⟨art162p1i1, .relatedProvision, "仅看为减少注册资本收购的情形。"⟩,
      ⟨art224p3, .relatedProvision, "股份公司偏离比例需核法律或章程另有规定。"⟩,
      ⟨art116p3, .relatedProvision, "减资议案的股东会特别多数。"⟩,
      ⟨art146p1, .relatedProvision, "可能影响类别股股东权利时另需类别表决。"⟩,
      ⟨art146p2, .relatedProvision, "保留章程增列情形。"⟩,
      ⟨art224p2, .relatedProvision, "仅核通知、公告两项时限。"⟩]
    scopeNote := "非上市股份公司同一事项，只核所列证据。未满足不推定违法，满足也不推定可履行。"
    assumptions := ["分别核查两项内容，不推断会议次数或决议形式。"]
    externalFacts := ["适法时点、主体、目的、减资类型、法律或章程依据、收购决议内容及两项子核验的事实。"] }
  expected := documented

/-! ## 逐条原文—规则机器核验投影（NormVerify：《公司法》第 116、146、162、224 条） -/

open CnLaw.LawSource CnLaw.LegalModel

/-- 《公司法》第 116 条（表决权与股东会普通/特别决议多数）逐款规范要素。 -/
@[legal_model, legal_non_action]
inductive Art116Clause where
  | attendanceShareholder
  | oneShareOneVote
  | classShareholderException
  | treasurySharesNoVote
  | generalMeetingActor
  | ordinaryMajorityResolution
  | specialMeetingActor
  | supermajorityResolution
  deriving DecidableEq, Repr

@[legal_model] def art116p1Clauses : LegalModel (List Art116Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 116, "1"⟩,
      "股东出席股东会会议，所持每一股份有一表决权，类别股股东除外。公司持有的本公司股份没有表决权。"⟩
    "第116条第1款明确同股同表决权原则、类别股例外及公司库存股无表决权。"
    "仅对应第1款表决权基础规则，不替代第146条类别股会议表决核验。"
    [.attendanceShareholder, .oneShareOneVote, .classShareholderException, .treasurySharesNoVote]

@[legal_model] def art116p1Mapping : EnumerationMapping art116p1Clauses :=
  art116p1Clauses.mapAtoms
    [("股东出席股东会会议", .attendanceShareholder),
     ("所持每一股份有一表决权", .oneShareOneVote),
     ("类别股股东除外", .classShareholderException),
     ("公司持有的本公司股份没有表决权", .treasurySharesNoVote)]

@[norm_projection] def art116p1Projection : EnumerationProjection art116p1Clauses :=
  art116p1Mapping.statement .right "股东"
    (exceptions := ["类别股股东"])
    (decode := fun text => do
      let [first, second] := text.splitOn "。" | none
      let head ← art116p1Mapping.decodeSplit "，" "" "" first
      let tail ← art116p1Mapping.decode second
      let lead ← art116p1Mapping.decode "股东出席股东会会议"
      return lead ++ head ++ tail)
    (variants := [(fun t => t.replace "没有表决权" "享有表决权", none)])
    (wrongActors := ["董事会"])

@[legal_model] def art116p2Clauses : LegalModel (List Art116Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 116, "2"⟩,
      "股东会作出决议，应当经出席会议的股东所持表决权过半数通过。"⟩
    "第116条第2款规定股东会普通决议须经出席股东所持表决权过半数通过。"
    "仅对应一般决议过半数门槛，特别决议由第3款另行规定。"
    [.generalMeetingActor, .ordinaryMajorityResolution]

@[legal_model] def art116p2Mapping : EnumerationMapping art116p2Clauses :=
  art116p2Clauses.mapAtoms
    [("股东会", .generalMeetingActor),
     ("作出决议，应当经出席会议的股东所持表决权过半数通过", .ordinaryMajorityResolution)]

@[norm_projection] def art116p2Projection : EnumerationProjection art116p2Clauses :=
  art116p2Mapping.statement .procedure "股东会"
    (quantityConstraint := some "过半数")
    (decode := fun text => do
      let core ← art116p2Mapping.decode text
      let actor ← art116p2Mapping.decode "股东会"
      return actor ++ core)
    (variants := [(fun t => t.replace "过半数" "三分之一以上", none)])
    (wrongActors := ["监事会"])

@[legal_model] def art116p3Clauses : LegalModel (List Art116Clause) :=
  art116p3.literalModel
    "第116条第3款规定修改章程、增减资及合并分立解散变更公司形式须经出席股东所持表决权三分之二以上通过。"
    "与本模块 votesBinding 共享第116条第3款特别多数法源。"
    [.specialMeetingActor, .supermajorityResolution]

@[legal_model] def art116p3Mapping : EnumerationMapping art116p3Clauses :=
  art116p3Clauses.mapAtoms
    [("股东会", .specialMeetingActor),
     ("作出修改公司章程、增加或者减少注册资本的决议，以及公司合并、分立、解散或者变更公司形式的决议，应当经出席会议的股东所持表决权的三分之二以上通过",
      .supermajorityResolution)]

@[norm_projection] def art116p3Projection : EnumerationProjection art116p3Clauses :=
  art116p3Mapping.statement .procedure "股东会"
    (prerequisites := ["修改公司章程", "增加或者减少注册资本", "公司合并、分立、解散或者变更公司形式"])
    (quantityConstraint := some "三分之二以上")
    (decode := fun text => do
      let core ← art116p3Mapping.decode text
      let actor ← art116p3Mapping.decode "股东会"
      return actor ++ core)
    (variants := [(fun t => t.replace "三分之二以上" "过半数", none)])
    (wrongActors := ["董事会"])

/-- 《公司法》第 146 条（类别股股东会议特别多数与章程补充事项）逐款规范要素。 -/
@[legal_model, legal_non_action]
inductive Art146Clause where
  | classShareCompanyLead
  | generalMeetingBasis
  | besidesGeneralResolution
  | classMeetingTwoThirds
  | charterActor
  | charterAdditionalMatters
  deriving DecidableEq, Repr

@[legal_model] def art146p1LeadClauses : LegalModel (List Art146Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 146, "1"⟩,
      "发行类别股的公司，有本法第一百一十六条第三款规定的事项等可能影响类别股股东权利的，"⟩
    "第146条第1款前半句限定适用主体为发行类别股的公司以及可能影响类别股股东权利的事项。"
    "补齐全国库抽取节录之外的前置主语与触发条件文本映射，不替代完整类别清审核。"
    [.classShareCompanyLead]

@[legal_model] def art146p1LeadMapping : EnumerationMapping art146p1LeadClauses :=
  art146p1LeadClauses.mapSingle
    "发行类别股的公司，有本法第一百一十六条第三款规定的事项等可能影响类别股股东权利的"

@[legal_model] def art146p1Clauses : LegalModel (List Art146Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 146, "1"⟩,
      "除应当依照第一百一十六条第三款的规定经股东会决议外，还应当经出席类别股股东会议的股东所持表决权的三分之二以上通过。"⟩
    "第146条第1款要求在股东会特别多数之外另经出席类别股股东会议所持表决权三分之二以上通过。"
    "与本模块 votesBinding 的类别表决规则相对应。"
    [.generalMeetingBasis, .besidesGeneralResolution, .classMeetingTwoThirds]

@[legal_model] def art146p1Mapping : EnumerationMapping art146p1Clauses :=
  art146p1Clauses.mapAtoms
    [("除应当依照第一百一十六条第三款的规定", .generalMeetingBasis),
     ("经股东会决议外", .besidesGeneralResolution),
     ("还应当经出席类别股股东会议的股东所持表决权的三分之二以上通过", .classMeetingTwoThirds)]

@[norm_projection] def art146p1Projection : EnumerationProjection art146p1Clauses :=
  art146p1Mapping.statement .procedure "发行类别股的公司"
    (prerequisites := ["有本法第一百一十六条第三款规定的事项等可能影响类别股股东权利"])
    (quantityConstraint := some "三分之二以上")
    (decode := fun text => do
      let rest ← art146p1Mapping.decodeSplit "，" "" "" text
      let basis ← art146p1Mapping.decode "除应当依照第一百一十六条第三款的规定"
      return basis ++ rest)
    (variants := [(fun t => t.replace "三分之二以上" "过半数", none)])
    (wrongActors := ["未发行类别股的公司"])

@[legal_model] def art146p2Clauses : LegalModel (List Art146Clause) :=
  art146p2.literalModel
    "第146条第2款允许公司章程规定需经类别股股东会议决议的其他事项。"
    "对应本模块 requiredClasses 对章程增列类别表决事项的保留。"
    [.charterActor, .charterAdditionalMatters]

@[legal_model] def art146p2Mapping : EnumerationMapping art146p2Clauses :=
  art146p2Clauses.mapAtoms
    [("公司章程", .charterActor),
     ("可以对需经类别股股东会议决议的其他事项作出规定", .charterAdditionalMatters)]

@[norm_projection] def art146p2Projection : EnumerationProjection art146p2Clauses :=
  art146p2Mapping.statement .permission "公司章程"
    (decode := fun text => do
      let core ← art146p2Mapping.decodeExact "规定需经类别股股东会议决议的其他事项"
        "可以对需经类别股股东会议决议的其他事项作出规定" text
      let actor ← art146p2Mapping.decode "公司章程"
      return actor ++ core)
    (variants := [(fun t => t.replace "类别股股东会议" "董事会", none)])
    (wrongActors := ["董事会"])

/-- 《公司法》第 162 条（股份回购禁令、六项例外、决议机构、持股上限、处置期限与禁质）规范要素。 -/
@[legal_model, legal_non_action]
inductive Art162Clause where
  | companyActor
  | buybackProhibition
  | exceptionProviso
  | exceptionLead
  | excCapitalReduction
  | excMerger
  | excEmployeeIncentive
  | excDissentingShareholder
  | excConvertibleBond
  | excListedValueMaintenance
  | p2Items12Cond
  | p2ShareholdersResolution
  | p2Items356Cond
  | p2CharterOrMeetingAuth
  | p2BoardTwoThirdsResolution
  | p3LeadAfterBuyback
  | p3Item1Cond
  | p3Cancel10Days
  | p3Items24Cond
  | p3TransferOrCancel6Months
  | p3Items356CapCond
  | p3TenPercentCap
  | p3TransferOrCancel3Years
  | p4ListedDisclosureActorCond
  | p4SecuritiesLawDisclosure
  | p4ListedTradingActorCond
  | p4PublicCentralizedTrading
  | p5PledgeProhibitionActor
  | p5NoSelfSharePledge
  deriving DecidableEq, Repr

@[legal_model] def art162p1Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "1"⟩,
      "公司不得收购本公司股份。但是，有下列情形之一的除外"⟩
    "第162条第1款确立公司原则不得收购本公司股份及六项法定例外。"
    "对应全国库第162条第1款主句记录；六项列举原文在下方 1.1–1.6 逐项映射。"
    [.companyActor, .buybackProhibition, .exceptionProviso, .exceptionLead]

@[legal_model] def art162p1Mapping : EnumerationMapping art162p1Clauses :=
  art162p1Clauses.mapAtoms
    [("公司", .companyActor),
     ("不得收购本公司股份", .buybackProhibition),
     ("但是", .exceptionProviso),
     ("有下列情形之一的除外", .exceptionLead)]

@[norm_projection] def art162p1Projection : EnumerationProjection art162p1Clauses :=
  art162p1Mapping.statement .prohibition "公司"
    (exceptions := [
      "减少公司注册资本",
      "与持有本公司股份的其他公司合并",
      "将股份用于员工持股计划或者股权激励",
      "股东因对股东会作出的公司合并、分立决议持异议，要求公司收购其股份",
      "将股份用于转换公司发行的可转换为股票的公司债券",
      "上市公司为维护公司价值及股东权益所必需"])
    (decode := fun text => do
      let core ← art162p1Mapping.decodeWrapped "不得" "" text
      let actor ← art162p1Mapping.decode "公司"
      let prov ← art162p1Mapping.decode "但是"
      let lead ← art162p1Mapping.decode "有下列情形之一的除外"
      return actor ++ core ++ prov ++ lead)
    (variants := [(fun t => t.replace "本公司股份" "子公司债券", none)])
    (wrongActors := ["债权人"])

@[legal_model] def art162p1i1Clauses : LegalModel (List Art162Clause) :=
  art162p1i1.literalModel "第162条第1款第1项：减少公司注册资本。" "第1款六项法定例外之第1项。" [.excCapitalReduction]

@[legal_model] def art162p1i1Mapping : EnumerationMapping art162p1i1Clauses :=
  art162p1i1Clauses.mapSingle "减少公司注册资本"

@[legal_model] def art162p1i2Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "1.2"⟩, "（二）与持有本公司股份的其他公司合并；"⟩
    "第162条第1款第2项：与持有本公司股份的其他公司合并。" "第1款六项法定例外之第2项。" [.excMerger]

@[legal_model] def art162p1i2Mapping : EnumerationMapping art162p1i2Clauses :=
  art162p1i2Clauses.mapSingle "与持有本公司股份的其他公司合并"

@[legal_model] def art162p1i3Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "1.3"⟩, "（三）将股份用于员工持股计划或者股权激励；"⟩
    "第162条第1款第3项：将股份用于员工持股计划或者股权激励。" "第1款六项法定例外之第3项。" [.excEmployeeIncentive]

@[legal_model] def art162p1i3Mapping : EnumerationMapping art162p1i3Clauses :=
  art162p1i3Clauses.mapSingle "将股份用于员工持股计划或者股权激励"

@[legal_model] def art162p1i4Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "1.4"⟩, "（四）股东因对股东会作出的公司合并、分立决议持异议，要求公司收购其股份；"⟩
    "第162条第1款第4项：异议股东请求回购。" "第1款六项法定例外之第4项。" [.excDissentingShareholder]

@[legal_model] def art162p1i4Mapping : EnumerationMapping art162p1i4Clauses :=
  art162p1i4Clauses.mapSingle "股东因对股东会作出的公司合并、分立决议持异议，要求公司收购其股份"

@[legal_model] def art162p1i5Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "1.5"⟩, "（五）将股份用于转换公司发行的可转换为股票的公司债券；"⟩
    "第162条第1款第5项：用于可转债转股。" "第1款六项法定例外之第5项。" [.excConvertibleBond]

@[legal_model] def art162p1i5Mapping : EnumerationMapping art162p1i5Clauses :=
  art162p1i5Clauses.mapSingle "将股份用于转换公司发行的可转换为股票的公司债券"

@[legal_model] def art162p1i6Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "1.6"⟩, "（六）上市公司为维护公司价值及股东权益所必需。"⟩
    "第162条第1款第6项：上市公司维护公司价值及股东权益。" "第1款六项法定例外之第6项。" [.excListedValueMaintenance]

@[legal_model] def art162p1i6Mapping : EnumerationMapping art162p1i6Clauses :=
  art162p1i6Clauses.mapSingle "上市公司为维护公司价值及股东权益所必需"

@[legal_model] def art162p2r0Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "2"⟩,
      "公司因前款第一项、第二项规定的情形收购本公司股份的，应当经股东会决议"⟩
    "第162条第2款前段规定减资与合并情形收购本公司股份应当经股东会决议。"
    "对应本模块 documentedBinding 对收购决议的独立核验。"
    [.p2Items12Cond, .p2ShareholdersResolution]

@[legal_model] def art162p2r0Mapping : EnumerationMapping art162p2r0Clauses :=
  art162p2r0Clauses.mapAtoms
    [("公司因前款第一项、第二项规定的情形收购本公司股份的", .p2Items12Cond),
     ("应当经股东会决议", .p2ShareholdersResolution)]

@[norm_projection] def art162p2r0Projection : EnumerationProjection art162p2r0Clauses :=
  art162p2r0Mapping.statement .procedure "公司"
    (prerequisites := ["因前款第一项、第二项规定的情形收购本公司股份"])
    (decode := fun text => do
      let core ← art162p2r0Mapping.decodeExact "经股东会决议收购本公司股份" "应当经股东会决议" text
      let cond ← art162p2r0Mapping.decode "公司因前款第一项、第二项规定的情形收购本公司股份的"
      return cond ++ core)
    (variants := [(fun t => t.replace "股东会" "董事会", none)])
    (wrongActors := ["监事会"])

@[legal_model] def art162p2r1Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "2"⟩,
      "公司因前款第三项、第五项、第六项规定的情形收购本公司股份的，可以按照公司章程或者股东会的授权，经三分之二以上董事出席的董事会会议决议"⟩
    "第162条第2款后段规定第3、5、6项情形可依章程或股东会授权经三分之二以上董事出席的董事会决议。"
    "区分第1、2项必须经股东会决议的程序边界。"
    [.p2Items356Cond, .p2CharterOrMeetingAuth, .p2BoardTwoThirdsResolution]

@[legal_model] def art162p2r1Mapping : EnumerationMapping art162p2r1Clauses :=
  art162p2r1Clauses.mapAtoms
    [("公司因前款第三项、第五项、第六项规定的情形收购本公司股份的", .p2Items356Cond),
     ("可以按照公司章程或者股东会的授权", .p2CharterOrMeetingAuth),
     ("经三分之二以上董事出席的董事会会议决议", .p2BoardTwoThirdsResolution)]

@[norm_projection] def art162p2r1Projection : EnumerationProjection art162p2r1Clauses :=
  art162p2r1Mapping.statement .procedure "公司"
    (prerequisites := ["因前款第三项、第五项、第六项规定的情形收购本公司股份"])
    (quantityConstraint := some "经三分之二以上董事出席")
    (decode := fun text => do
      let core ← art162p2r1Mapping.decodeStripped "" "收购本公司股份" "" "" text
      let cond ← art162p2r1Mapping.decode "公司因前款第三项、第五项、第六项规定的情形收购本公司股份的"
      let auth ← art162p2r1Mapping.decode "可以按照公司章程或者股东会的授权"
      return cond ++ auth ++ core)
    (variants := [(fun t => t.replace "三分之二以上" "过半数", none)])
    (wrongActors := ["监事会"])

@[legal_model] def art162p3LeadClauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "3"⟩,
      "公司依照本条第一款规定收购本公司股份后，"⟩
    "第162条第3款统领句限定回购后续注销、转让与持股上限的适用前提。"
    "补齐全国库抽取节录之外的第3款统领前提文本映射。"
    [.p3LeadAfterBuyback]

@[legal_model] def art162p3LeadMapping : EnumerationMapping art162p3LeadClauses :=
  art162p3LeadClauses.mapSingle "公司依照本条第一款规定收购本公司股份后"

@[legal_model] def art162p3r0Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "3"⟩,
      "属于第一项情形的，应当自收购之日起十日内注销"⟩
    "第162条第3款规定因减资收购本公司股份应当自收购之日起十日内注销。"
    "仅对应减资回购后的十日注销期限。"
    [.p3Item1Cond, .p3Cancel10Days]

@[legal_model] def art162p3r0Mapping : EnumerationMapping art162p3r0Clauses :=
  art162p3r0Clauses.mapAtoms
    [("属于第一项情形的", .p3Item1Cond),
     ("应当自收购之日起十日内注销", .p3Cancel10Days)]

@[norm_projection] def art162p3r0Projection : EnumerationProjection art162p3r0Clauses :=
  art162p3r0Mapping.statement .duty "公司"
    (prerequisites := ["属于第一项情形"])
    (proceduralTiming := some "自收购之日起十日内")
    (decode := fun text => do
      let core ← art162p3r0Mapping.decodeWrapped "应当" "" text
      let cond ← art162p3r0Mapping.decode "属于第一项情形的"
      return cond ++ core)
    (variants := [(fun t => t.replace "十日内" "三十日内", none)])
    (wrongActors := ["股东"])

@[legal_model] def art162p3r1Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "3"⟩,
      "属于第二项、第四项情形的，应当在六个月内转让或者注销"⟩
    "第162条第3款规定合并与异议股东回购情形应当在六个月内转让或者注销。"
    "仅对应第2、4项情形的六个月处置期限。"
    [.p3Items24Cond, .p3TransferOrCancel6Months]

@[legal_model] def art162p3r1Mapping : EnumerationMapping art162p3r1Clauses :=
  art162p3r1Clauses.mapAtoms
    [("属于第二项、第四项情形的", .p3Items24Cond),
     ("应当在六个月内转让或者注销", .p3TransferOrCancel6Months)]

@[norm_projection] def art162p3r1Projection : EnumerationProjection art162p3r1Clauses :=
  art162p3r1Mapping.statement .duty "公司"
    (prerequisites := ["属于第二项、第四项情形"])
    (proceduralTiming := some "六个月内")
    (decode := fun text => do
      let core ← art162p3r1Mapping.decodeWrapped "应当" "" text
      let cond ← art162p3r1Mapping.decode "属于第二项、第四项情形的"
      return cond ++ core)
    (variants := [(fun t => t.replace "六个月内" "三年内", none)])
    (wrongActors := ["股东"])

@[legal_model] def art162p3r2Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "3"⟩,
      "属于第三项、第五项、第六项情形的，公司合计持有的本公司股份数不得超过本公司已发行股份总数的百分之十"⟩
    "第162条第3款规定第3、5、6项情形公司合计持股不得超过已发行股份总数的百分之十。"
    "仅对应持股比例上限禁令。"
    [.p3Items356CapCond, .p3TenPercentCap]

@[legal_model] def art162p3r2Mapping : EnumerationMapping art162p3r2Clauses :=
  art162p3r2Clauses.mapAtoms
    [("属于第三项、第五项、第六项情形的", .p3Items356CapCond),
     ("公司合计持有的本公司股份数不得超过本公司已发行股份总数的百分之十", .p3TenPercentCap)]

@[norm_projection] def art162p3r2Projection : EnumerationProjection art162p3r2Clauses :=
  art162p3r2Mapping.statement .prohibition "公司"
    (prerequisites := ["属于第三项、第五项、第六项情形"])
    (quantityConstraint := some "不得超过本公司已发行股份总数的百分之十")
    (decode := fun text => do
      let core ← art162p3r2Mapping.decodeExact
        "合计持有的本公司股份数超过本公司已发行股份总数的百分之十"
        "公司合计持有的本公司股份数不得超过本公司已发行股份总数的百分之十" text
      let cond ← art162p3r2Mapping.decode "属于第三项、第五项、第六项情形的"
      return cond ++ core)
    (variants := [(fun t => t.replace "百分之十" "百分之二十", none)])
    (wrongActors := ["股东"])

@[legal_model] def art162p3r3Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "3"⟩,
      "并应当在三年内转让或者注销"⟩
    "第162条第3款规定第3、5、6项情形所购股份应当在三年内转让或者注销。"
    "仅对应第3、5、6项情形的三年处置期限。"
    [.p3TransferOrCancel3Years]

@[legal_model] def art162p3r3Mapping : EnumerationMapping art162p3r3Clauses :=
  art162p3r3Clauses.mapSingle "并应当在三年内转让或者注销"

@[norm_projection] def art162p3r3Projection : EnumerationProjection art162p3r3Clauses :=
  art162p3r3Mapping.statement .duty "公司"
    (prerequisites := ["属于第三项、第五项、第六项情形"])
    (proceduralTiming := some "三年内")
    (decode := art162p3r3Mapping.decodeWrapped "并应当" "")
    (variants := [(fun t => t.replace "三年内" "一年内", none)])
    (wrongActors := ["股东"])

@[legal_model] def art162p4r0Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "4"⟩,
      "上市公司收购本公司股份的，应当依照《中华人民共和国证券法》的规定履行信息披露义务"⟩
    "第162条第4款第1句规定上市公司回购股份应当依照证券法履行信息披露义务。"
    "仅适用于上市公司回购的信息披露义务。"
    [.p4ListedDisclosureActorCond, .p4SecuritiesLawDisclosure]

@[legal_model] def art162p4r0Mapping : EnumerationMapping art162p4r0Clauses :=
  art162p4r0Clauses.mapAtoms
    [("上市公司收购本公司股份的", .p4ListedDisclosureActorCond),
     ("应当依照《中华人民共和国证券法》的规定履行信息披露义务", .p4SecuritiesLawDisclosure)]

@[norm_projection] def art162p4r0Projection : EnumerationProjection art162p4r0Clauses :=
  art162p4r0Mapping.statement .duty "上市公司"
    (prerequisites := ["收购本公司股份"])
    (decode := fun text => do
      let core ← art162p4r0Mapping.decodeWrapped "应当" "" text
      let lead ← art162p4r0Mapping.decode "上市公司收购本公司股份的"
      return lead ++ core)
    (variants := [(fun t => t.replace "信息披露义务" "保密义务", none)])
    (wrongActors := ["非上市股份公司"])

@[legal_model] def art162p4r1Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "4"⟩,
      "上市公司因本条第一款第三项、第五项、第六项规定的情形收购本公司股份的，应当通过公开的集中交易方式进行"⟩
    "第162条第4款第2句规定上市公司第3、5、6项情形回购应当通过公开的集中交易方式进行。"
    "仅对应上市公司特定回购情形的交易方式要求。"
    [.p4ListedTradingActorCond, .p4PublicCentralizedTrading]

@[legal_model] def art162p4r1Mapping : EnumerationMapping art162p4r1Clauses :=
  art162p4r1Clauses.mapAtoms
    [("上市公司因本条第一款第三项、第五项、第六项规定的情形收购本公司股份的", .p4ListedTradingActorCond),
     ("应当通过公开的集中交易方式进行", .p4PublicCentralizedTrading)]

@[norm_projection] def art162p4r1Projection : EnumerationProjection art162p4r1Clauses :=
  art162p4r1Mapping.statement .procedure "上市公司"
    (prerequisites := ["因本条第一款第三项、第五项、第六项规定的情形收购本公司股份"])
    (decode := fun text => do
      let core ← art162p4r1Mapping.decodeStripped "" "收购" "应当" "" text
      let lead ← art162p4r1Mapping.decode "上市公司因本条第一款第三项、第五项、第六项规定的情形收购本公司股份的"
      return lead ++ core)
    (variants := [(fun t => t.replace "公开的集中交易方式" "私下协议方式", none)])
    (wrongActors := ["非上市股份公司"])

@[legal_model] def art162p5Clauses : LegalModel (List Art162Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 162, "5"⟩,
      "公司不得接受本公司的股份作为质权的标的"⟩
    "第162条第5款禁止公司接受本公司股份作为质权标的。"
    "独立于第1款回购禁令的质权标的禁止规则。"
    [.p5PledgeProhibitionActor, .p5NoSelfSharePledge]

@[legal_model] def art162p5Mapping : EnumerationMapping art162p5Clauses :=
  art162p5Clauses.mapAtoms
    [("公司", .p5PledgeProhibitionActor),
     ("不得接受本公司的股份作为质权的标的", .p5NoSelfSharePledge)]

@[norm_projection] def art162p5Projection : EnumerationProjection art162p5Clauses :=
  art162p5Mapping.statement .prohibition "公司"
    (decode := fun text => do
      let core ← art162p5Mapping.decodeWrapped "不得" "" text
      let actor ← art162p5Mapping.decode "公司"
      return actor ++ core)
    (variants := [(fun t => t.replace "质权的标的" "抵押的标的", none)])
    (wrongActors := ["债权人"])

/-- 《公司法》第 224 条（减资资产负债表、债权人通知公告与同比例减资规则）规范要素。 -/
@[legal_model, legal_non_action]
inductive Art224Clause where
  | p1ReductionCond
  | p1BalanceSheetInventory
  | p2CompanyActor
  | p2NoticeAndPublication
  | p2CreditorTimingLead
  | p2CreditorPaymentOrSecurity
  | p3ReductionCond
  | p3ProportionalReduction
  | p3NonProportionalExceptions
  deriving DecidableEq, Repr

@[legal_model] def art224p1Clauses : LegalModel (List Art224Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 224, "1"⟩,
      "公司减少注册资本，应当编制资产负债表及财产清单。"⟩
    "第224条第1款要求公司减少注册资本时编制资产负债表及财产清单。"
    "对应减资前期财务清查义务。"
    [.p1ReductionCond, .p1BalanceSheetInventory]

@[legal_model] def art224p1Mapping : EnumerationMapping art224p1Clauses :=
  art224p1Clauses.mapAtoms
    [("公司减少注册资本", .p1ReductionCond),
     ("应当编制资产负债表及财产清单", .p1BalanceSheetInventory)]

@[norm_projection] def art224p1Projection : EnumerationProjection art224p1Clauses :=
  art224p1Mapping.statement .duty "公司"
    (prerequisites := ["公司减少注册资本"])
    (decode := fun text => do
      let core ← art224p1Mapping.decodeWrapped "应当" "" text
      let cond ← art224p1Mapping.decode "公司减少注册资本"
      return cond ++ core)
    (variants := [(fun t => t.replace "财产清单" "股东名册", none)])
    (wrongActors := ["债权人"])

@[legal_model] def art224p2r0Clauses : LegalModel (List Art224Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 224, "2"⟩,
      "公司应当自股东会作出减少注册资本决议之日起十日内通知债权人，并于三十日内在报纸上或者国家企业信用信息公示系统公告。"⟩
    "第224条第2款第1句规定减资决议后十日内通知债权人及三十日内公告的双时钟义务。"
    "与本模块 timesBinding 共享同一通知与公告期限规范。"
    [.p2CompanyActor, .p2NoticeAndPublication]

@[legal_model] def art224p2r0Mapping : EnumerationMapping art224p2r0Clauses :=
  art224p2r0Clauses.mapAtoms
    [("公司", .p2CompanyActor),
     ("应当自股东会作出减少注册资本决议之日起十日内通知债权人，并于三十日内在报纸上或者国家企业信用信息公示系统公告",
      .p2NoticeAndPublication)]

@[norm_projection] def art224p2r0Projection : EnumerationProjection art224p2r0Clauses :=
  art224p2r0Mapping.statement .duty "公司"
    (prerequisites := ["公司减少注册资本"])
    (proceduralTiming := some "自股东会作出减少注册资本决议之日起十日内通知债权人，三十日内公告")
    (decode := fun text => do
      let core ← art224p2r0Mapping.decodeWrapped "应当" "" text
      let actor ← art224p2r0Mapping.decode "公司"
      return actor ++ core)
    (variants := [(fun t => t.replace "十日内" "十五日内", none)])
    (wrongActors := ["债权人"])

@[legal_model] def art224p2r1Clauses : LegalModel (List Art224Clause) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_007", "2023-12-29", .ordinary 224, "2"⟩,
      "债权人自接到通知之日起三十日内，未接到通知的自公告之日起四十五日内，有权要求公司清偿债务或者提供相应的担保。"⟩
    "第224条第2款第2句规定债权人在法定异议期内有权要求清偿债务或提供相应担保。"
    "与第2款第1句的通知公告义务相衔接，不自行裁断债权实体成立。"
    [.p2CreditorTimingLead, .p2CreditorPaymentOrSecurity]

@[legal_model] def art224p2r1Mapping : EnumerationMapping art224p2r1Clauses :=
  art224p2r1Clauses.mapAtoms
    [("债权人自接到通知之日起三十日内，未接到通知的自公告之日起四十五日内", .p2CreditorTimingLead),
     ("有权要求公司清偿债务或者提供相应的担保", .p2CreditorPaymentOrSecurity)]

@[norm_projection] def art224p2r1Projection : EnumerationProjection art224p2r1Clauses :=
  art224p2r1Mapping.statement .right "债权人"
    (prerequisites := ["公司减少注册资本"])
    (proceduralTiming := some "自接到通知之日起三十日内，未接到通知的自公告之日起四十五日内")
    (decode := fun text => do
      let core ← art224p2r1Mapping.decodeWrapped "有权" "" text
      let lead ← art224p2r1Mapping.decode "债权人自接到通知之日起三十日内，未接到通知的自公告之日起四十五日内"
      return lead ++ core)
    (variants := [(fun t => t.replace "提供相应的担保" "分配利润", none)])
    (wrongActors := ["公司"])

@[legal_model] def art224p3Clauses : LegalModel (List Art224Clause) :=
  art224p3.literalModel
    "第224条第3款规定公司减资原则上应当按出资或持股比例相应减少，并列明三类例外。"
    "与本模块 documentedBinding 对非同比减资依据的核验相对应。"
    [.p3ReductionCond, .p3ProportionalReduction, .p3NonProportionalExceptions]

@[legal_model] def art224p3Mapping : EnumerationMapping art224p3Clauses :=
  art224p3Clauses.mapAtoms
    [("公司减少注册资本", .p3ReductionCond),
     ("应当按照股东出资或者持有股份的比例相应减少出资额或者股份", .p3ProportionalReduction),
     ("法律另有规定、有限责任公司全体股东另有约定或者股份有限公司章程另有规定的除外", .p3NonProportionalExceptions)]

@[norm_projection] def art224p3Projection : EnumerationProjection art224p3Clauses :=
  art224p3Mapping.statement .duty "公司"
    (prerequisites := ["公司减少注册资本"])
    (exceptions := ["法律另有规定", "有限责任公司全体股东另有约定", "股份有限公司章程另有规定"])
    (decode := fun text => do
      let core ← art224p3Mapping.decodeWrapped "应当" "" text
      let cond ← art224p3Mapping.decode "公司减少注册资本"
      let exc ← art224p3Mapping.decode "法律另有规定、有限责任公司全体股东另有约定或者股份有限公司章程另有规定的除外"
      return cond ++ core ++ exc)
    (variants := [(fun t => t.replace "相应减少出资额或者股份" "任意减少出资额", none)])
    (wrongActors := ["债权人"])

end CnLaw.Semantics.CompanyLaw.ReductionRepurchase
