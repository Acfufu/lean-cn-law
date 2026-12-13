/-!
# 全国 300 部现行法律语义体检与 Z3 发现：社会法部门纯 Lean 4.36.0 形式化证明

本模块对 `reports/national_300_semantic_audit/06_social.md`（共 29 项，含 12 项高优先级）
中尚未由仓内既有模块覆盖的全部可形式化候选（覆盖 8 项高优先级 + 11 项常规留存，另 4 项高优先级
#01《劳动合同法》第47条、#05《特种设备安全法》第90/91条、#06《矿山安全法》第45条、#08《劳动合同法》
第92条〔兼覆 Z3 `d506e155edea`〕已交叉链接至既有 Lean 证明模块）给出纯 Lean 4.36.0 形式化模型、
反例见证、全称刻画与修法补丁验证。

全部证明零 Mathlib、零 `sorry`、零 `admit`、零 `native_decide`、零 `set_option maxRecDepth`、
零自定义 `axiom`，仅依赖标准逻辑公理 `{propext, Classical.choice, Quot.sound}`。
-/

namespace CnLaw.Findings.NationalAudit.Social

/-! ## 1. 安全生产法第92条：10 万元临界点法定最低罚款跳升 10 万元（高优先级 #02） -/

/-- 《安全生产法》第92条第2款法定最低罚款（单位：分）：
- 没有违法所得或者违法所得不足 10 万元（`< 10,000,000` 分）：最低 10 万元（`10,000,000` 分）；
- 违法所得 10 万元以上（`≥ 10,000,000` 分）：最低为违法所得 2 倍（`2 * gainFen`）。 -/
def workSafetyArt92MinFineFen (gainFen : Nat) : Nat :=
  if gainFen < 10_000_000 then 10_000_000 else 2 * gainFen

/-- 精确断崖见证：违法所得 9.99 万元（`9,990,000` 分）最低罚 10 万元；恰达 10 万元时最低罚跃升至 20 万元
（仅多 100 元违法所得，法定最低罚款陡增 10 万元；在 `9,999,999 → 10,000,000` 处 +1 分亦跳升 10 万元）。 -/
theorem workSafety_art92_min_fine_cliff_witness :
    workSafetyArt92MinFineFen 9_990_000 = 10_000_000 ∧
    workSafetyArt92MinFineFen 9_999_999 = 10_000_000 ∧
    workSafetyArt92MinFineFen 10_000_000 = 20_000_000 ∧
    workSafetyArt92MinFineFen 9_990_000 + 10_000_000 = workSafetyArt92MinFineFen 10_000_000 := by
  decide

/-- 修法补丁：将下限切换分界对齐至 5 万元（`max 10_000_000 (2 * g)`），全称证明单调且单步增幅 `≤ 2` 分。 -/
def workSafetyArt92PatchedMinFineFen (gainFen : Nat) : Nat :=
  max 10_000_000 (2 * gainFen)

theorem workSafety_art92_patched_smooth_monotone (g : Nat) :
    workSafetyArt92PatchedMinFineFen g ≤ workSafetyArt92PatchedMinFineFen (g + 1) ∧
    workSafetyArt92PatchedMinFineFen (g + 1) ≤ workSafetyArt92PatchedMinFineFen g + 2 := by
  unfold workSafetyArt92PatchedMinFineFen
  omega

/-! ## 2. 母婴保健法第10条：但书援引已废止《婚姻法》且疾病禁婚制度已被《民法典》删除（高优先级 #03） -/

inductive MarriageStatuteRegime where
  | marriageLawRepealed2021   -- 原《婚姻法》（2021-01-01被《民法典》第1260条废止）：设疾病禁止结婚条款
  | civilCode2021             -- 现行《民法典》（第1051、1053条）：删除疾病禁婚，改采婚前告知+可撤销婚姻
  deriving DecidableEq, Repr

def marriageRegimeActive : MarriageStatuteRegime → Bool
  | .marriageLawRepealed2021 => false
  | .civilCode2021           => true

def hasDiseaseMarriageBan : MarriageStatuteRegime → Bool
  | .marriageLawRepealed2021 => true
  | .civilCode2021           => false

def maternalArt10CitedRegime : MarriageStatuteRegime := .marriageLawRepealed2021

theorem maternalHealth_art10_stale_marriage_law_ref :
    marriageRegimeActive maternalArt10CitedRegime = false ∧
    hasDiseaseMarriageBan maternalArt10CitedRegime = true ∧
    hasDiseaseMarriageBan .civilCode2021 = false := by
  decide

/-! ## 3. 特种设备安全法第72、73条（国务院层级无上级备案）、第69、83条（定期演练无罚则）、第95条（纯销售经营单位无证可吊）、第5、23条（自治州告知缺口）（高优先级 #04 #07 #11，常规 #15） -/

/-- #04 《特种设备安全法》第72、73条：四级事故调查层级与上一级政府映射。 -/
inductive GovTier where
  | stateCouncil
  | provincial
  | prefecture
  | county
  deriving DecidableEq, Repr

def superiorGov : GovTier → Option GovTier
  | .stateCouncil => none
  | .provincial   => some .stateCouncil
  | .prefecture   => some .provincial
  | .county       => some .prefecture

inductive SpecialEquipLevel where
  | general        -- 一般事故：设区的市级特种设备监管部门组织调查
  | larger         -- 较大事故：省级特种设备监管部门组织调查
  | major          -- 重大事故：国务院特种设备监管部门组织调查
  | extraordinary  -- 特别重大事故：国务院或授权部门组织调查
  deriving DecidableEq, Repr

def specialEquipInvestigatorTier : SpecialEquipLevel → GovTier
  | .general       => .prefecture
  | .larger        => .provincial
  | .major         => .stateCouncil
  | .extraordinary => .stateCouncil

/-- 第73条要求组织调查部门向“上一级人民政府负责特种设备安全监督管理的部门”备案。 -/
def specialEquipArt73FilingTarget (lvl : SpecialEquipLevel) : Option GovTier :=
  superiorGov (specialEquipInvestigatorTier lvl)

theorem specialEquip_art72_art73_major_and_extraordinary_no_superior :
    specialEquipArt73FilingTarget .major = none ∧
    specialEquipArt73FilingTarget .extraordinary = none ∧
    (specialEquipArt73FilingTarget .general).isSome = true ∧
    (specialEquipArt73FilingTarget .larger).isSome = true := by
  decide

/-- #07 《特种设备安全法》第69条第3款 × 第83条第（六）项：制定应急预案与定期演练并列，但第83条仅罚未制定。 -/
structure SpecialEquipEmergencyState where
  hasPlan         : Bool
  conductsDrills  : Bool
  deriving DecidableEq, Repr

def specialEquipArt69Compliant (s : SpecialEquipEmergencyState) : Bool :=
  s.hasPlan && s.conductsDrills

def specialEquipArt83Item6Penalized (s : SpecialEquipEmergencyState) : Bool :=
  !s.hasPlan

def specialEquipArt83Item6Patched (s : SpecialEquipEmergencyState) : Bool :=
  !s.hasPlan || !s.conductsDrills

theorem specialEquip_art69_art83_no_drill_penalty_gap :
    (∃ s : SpecialEquipEmergencyState,
      specialEquipArt69Compliant s = false ∧ specialEquipArt83Item6Penalized s = false) ∧
    (∀ s : SpecialEquipEmergencyState,
      specialEquipArt83Item6Patched s = !specialEquipArt69Compliant s) := by
  constructor
  · exact ⟨⟨true, false⟩, rfl, rfl⟩
  · intro ⟨a, b⟩
    cases a <;> cases b <;> rfl

/-- #11 《特种设备安全法》第95条第2款：主体包含生产、经营、使用单位，但情节严重资格罚仅列生产许可证与使用登记证书，
纯销售经营单位两者皆不持有，可执行资格罚集合为空。 -/
inductive SpecialEquipActor where
  | producer
  | pureSeller
  | user
  deriving DecidableEq, Repr

inductive SpecialEquipQualSanction where
  | revokeProductionLicense
  | cancelUsageRegistration
  deriving DecidableEq, Repr

def specialEquipArt95ApplicableQualSanctions : SpecialEquipActor → List SpecialEquipQualSanction
  | .producer   => [.revokeProductionLicense]
  | .pureSeller => []
  | .user       => [.cancelUsageRegistration]

theorem specialEquip_art95_pure_seller_no_qualification_penalty :
    specialEquipArt95ApplicableQualSanctions .pureSeller = [] ∧
    (specialEquipArt95ApplicableQualSanctions .producer).length = 1 ∧
    (specialEquipArt95ApplicableQualSanctions .user).length = 1 := by
  decide

/-- #15 《特种设备安全法》第5条 × 第23条：第23条安装书面告知机关仅列直辖市和设区的市，遗漏自治州、盟及省直辖县级行政区。 -/
inductive PrefectureAdminDivision where
  | municipality
  | prefectureCity
  | autonomousPrefecture
  | league
  | provinceDirectCounty
  deriving DecidableEq, Repr

def specialEquipArt5Supervised (_ : PrefectureAdminDivision) : Bool := true

def specialEquipArt23NoticeOrgan : PrefectureAdminDivision → Option String
  | .municipality         => some "直辖市监管部门"
  | .prefectureCity       => some "设区的市级监管部门"
  | .autonomousPrefecture => none
  | .league               => none
  | .provinceDirectCounty => none

theorem specialEquip_art5_art23_autonomous_prefecture_notice_gap :
    specialEquipArt5Supervised .autonomousPrefecture = true ∧
    specialEquipArt23NoticeOrgan .autonomousPrefecture = none ∧
    specialEquipArt23NoticeOrgan .league = none ∧
    specialEquipArt23NoticeOrgan .provinceDirectCounty = none := by
  decide

/-! ## 4. 矿山安全法第37条 × 生产安全事故报告和调查处理条例第19条：伤亡一般事故调查主体互斥（高优先级 #09） -/

inductive AccidentInvestigator where
  | mineEnterprise
  | countyGovernment
  deriving DecidableEq, Repr

/-- 《矿山安全法》第37条字面规定：发生一般矿山事故，一律由矿山企业负责调查处理。 -/
def mineSafetyArt37Investigator (_casualties : Nat) : AccidentInvestigator :=
  .mineEnterprise

/-- 《生产安全事故报告和调查处理条例》第19条：一般事故由县级人民政府负责调查，仅未造成人员伤亡（`casualties = 0`）时可委托企业。 -/
def accidentRegArt19Investigator (casualties : Nat) : AccidentInvestigator :=
  if casualties = 0 then .mineEnterprise else .countyGovernment

theorem mineSafety_art37_clashes_with_reg_art19_when_casualties (c : Nat) (hPos : 0 < c) :
    mineSafetyArt37Investigator c = .mineEnterprise ∧
    accidentRegArt19Investigator c = .countyGovernment ∧
    mineSafetyArt37Investigator c ≠ accidentRegArt19Investigator c := by
  unfold mineSafetyArt37Investigator accidentRegArt19Investigator
  have hne : c ≠ 0 := by omega
  simp [hne]

/-! ## 5. 境外非政府组织境内活动管理法第31条：第三方意见无期限致 3 月 31 日报送义务无解（高优先级 #10，常规 #20） -/

/-- 平年年内日序：1 月 31 日 = 31，3 月 31 日 = 90，4 月 1 日 = 91。
第31条要求先“经业务主管单位出具意见后”（`opinionDay ≤ submitRegistryDay`），再“于 3 月 31 日前报送登记管理机关”
（`submitRegistryDay ≤ 90`），但未给业务主管单位设定意见期限。 -/
def ngoArt31ComplianceFeasible (opinionDay submitRegistryDay : Nat) : Prop :=
  opinionDay ≤ submitRegistryDay ∧ submitRegistryDay ≤ 90

/-- 严格无解定理：只要业务主管单位在 3 月 31 日之后出具意见（例如 4 月 1 日即第 91 日），
自然数域内不存在任何合法报送日可同时满足“先获意见”与“3 月 31 日前报送”。 -/
theorem ngo_art31_late_opinion_unsat (opinionDay : Nat) (hLate : 90 < opinionDay) :
    ∀ submitRegistryDay : Nat, ¬ ngoArt31ComplianceFeasible opinionDay submitRegistryDay := by
  intro d h
  unfold ngoArt31ComplianceFeasible at h
  omega

/-- 修法补丁：增补“业务主管单位逾期不出具意见或晚于 3 月 15 日出具意见的，报送期顺延至出具意见后 15 日”，
全称保证对任意 `opinionDay` 恒存在合规报送日。 -/
def ngoArt31PatchedFeasible (opinionDay submitRegistryDay : Nat) : Prop :=
  opinionDay ≤ submitRegistryDay ∧ submitRegistryDay ≤ max 90 (opinionDay + 15)

theorem ngo_art31_patched_always_solvable (opinionDay : Nat) :
    ∃ submitRegistryDay : Nat, ngoArt31PatchedFeasible opinionDay submitRegistryDay := by
  refine ⟨opinionDay, ?_⟩
  unfold ngoArt31PatchedFeasible
  omega

/-! ## 6. 劳动合同法第97条第2款 × 第14条第3款、第82条第1款、第98条：施行前用工的月份边界（待复核 #12） -/

/-- 以“年份 * 12 + 月份”作为精确月序：`2008 年 1 月`（第98条施行月）= `24097`。
第82条第1款二倍工资窗口为 `[hireMonth + 1, hireMonth + 12)`，第14条第3款视为无固定期限节点为 `hireMonth + 12`；
这里仅比较月份，不推定具体日期、过渡规则的适用或给付责任。 -/
def laborLawEffectiveMonth : Nat := 2008 * 12 + 1

def inArt82DoubleWageWindow (hireMonth m : Nat) : Prop :=
  hireMonth + 1 ≤ m ∧ m < hireMonth + 12

/-- 按上述月序，2007 年 1 月及以前开始用工时，窗口内每个月均严格早于施行月。
满一年节点只保证不晚于施行月。2005 年 1 月开始用工时该节点在施行前，
2007 年 1 月开始用工时该节点恰在施行月。 -/
theorem laborContract_art97_legacy_employee_sanction_vacuum (hireMonth : Nat)
    (hLegacy : hireMonth + 12 ≤ laborLawEffectiveMonth) :
    (∀ m : Nat, inArt82DoubleWageWindow hireMonth m → m < laborLawEffectiveMonth) ∧
    hireMonth + 12 ≤ laborLawEffectiveMonth := by
  constructor
  · intro m hm
    unfold inArt82DoubleWageWindow at hm
    omega
  · exact hLegacy

/-- 给定任意起始月，分别刻画半开窗口和满一年节点相对施行月的界限。 -/
theorem laborContract_art97_month_boundary (hireMonth : Nat) :
    ((∀ m : Nat, inArt82DoubleWageWindow hireMonth m → m < laborLawEffectiveMonth) ↔
      hireMonth ≤ 2007 * 12 + 1) ∧
    (hireMonth + 12 < laborLawEffectiveMonth ↔ hireMonth < 2007 * 12 + 1) ∧
    (hireMonth + 12 = laborLawEffectiveMonth ↔ hireMonth = 2007 * 12 + 1) := by
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
  · intro h
    have last := h (hireMonth + 11) (by unfold inArt82DoubleWageWindow; omega)
    unfold laborLawEffectiveMonth at last
    omega
  · intro h m hm
    unfold inArt82DoubleWageWindow at hm
    unfold laborLawEffectiveMonth
    omega
  · unfold laborLawEffectiveMonth
    omega
  · unfold laborLawEffectiveMonth
    omega

/-- 假设把起算点改为 `max hireMonth laborLawEffectiveMonth`，
其后第 1 至 11 个月均不早于施行月。这是对照模型。 -/
def patchedDoubleWageStart (hireMonth : Nat) : Nat :=
  max hireMonth laborLawEffectiveMonth

theorem laborContract_art97_patched_restores_post_effective_window (hireMonth : Nat) :
    ∀ k : Nat, 1 ≤ k → k < 12 →
      laborLawEffectiveMonth ≤ patchedDoubleWageStart hireMonth + k := by
  intro k _ _
  unfold patchedDoubleWageStart
  omega

/-! ## 7. 反家庭暴力法第30、31、32条：作出即生效叠加送达无期限致 5 日复议期先于知悉届满（常规 #13） -/

/-- 保护令于 `issueDay` 作出即生效（第30条），5 日复议期为 `[issueDay, issueDay + 5]`（第31条），
但第32条送达无期限；只要实际送达日 `serviceDay > issueDay + 5`（如 1 月 1 日作出、1 月 8 日送达），
当事人在知悉之后的任意日期 `d ≥ serviceDay` 提出复议均已超期。 -/
def dvArt31ReconsiderTimely (issueDay applyDay : Nat) : Prop :=
  issueDay ≤ applyDay ∧ applyDay ≤ issueDay + 5

theorem domesticViolence_art30_art31_art32_expired_before_service
    (issueDay serviceDay : Nat) (hLate : issueDay + 5 < serviceDay) :
    ∀ applyDay : Nat, serviceDay ≤ applyDay → ¬ dvArt31ReconsiderTimely issueDay applyDay := by
  intro d hd htimely
  unfold dvArt31ReconsiderTimely at htimely
  omega

/-- 修法补丁：改为“自收到裁定书之日起五日内申请复议”，全称保证送达后恒有完整 5 日复议窗口。 -/
def dvArt31PatchedTimely (serviceDay applyDay : Nat) : Prop :=
  serviceDay ≤ applyDay ∧ applyDay ≤ serviceDay + 5

theorem domesticViolence_art31_patched_preserves_5day_window (serviceDay : Nat) :
    dvArt31PatchedTimely serviceDay serviceDay ∧
    dvArt31PatchedTimely serviceDay (serviceDay + 5) := by
  unfold dvArt31PatchedTimely
  omega

/-! ## 8. 工会法第16–18条（地方工会临时罢免召集空白）与第3、23条（机关职工交涉权缺口）（常规 #14 #17） -/

inductive TradeUnionTier where
  | grassroots
  | localFederation
  | industryFederation
  deriving DecidableEq, Repr

/-- #14 《工会法》第16、17、18条：第18条要求罢免任何层级工会主席须召开会员大会/代表大会，
但第17条临时召集权仅赋予基层工会。 -/
def unionArt18RecallRequiresAssembly (_ : TradeUnionTier) : Bool := true
def unionArt17InterimConvocationGranted : TradeUnionTier → Bool
  | .grassroots         => true
  | .localFederation    => false
  | .industryFederation => false

theorem tradeUnion_art17_art18_non_grassroots_interim_recall_gap :
    unionArt18RecallRequiresAssembly .localFederation = true ∧
    unionArt17InterimConvocationGranted .localFederation = false ∧
    unionArt18RecallRequiresAssembly .industryFederation = true ∧
    unionArt17InterimConvocationGranted .industryFederation = false := by
  decide

/-- #17 《工会法》第3条 × 第23条：第3条用人单位包含“机关”，但第23条维权交涉对象仅列企业、事业单位、社会组织。 -/
inductive EmployerKind4 where
  | enterprise
  | publicInstitution
  | stateOrgan
  | socialOrg
  deriving DecidableEq, Repr

def unionArt3Employer (_ : EmployerKind4) : Bool := true
def unionArt23NegotiationTarget : EmployerKind4 → Bool
  | .enterprise        => true
  | .publicInstitution => true
  | .socialOrg         => true
  | .stateOrgan        => false

theorem tradeUnion_art3_art23_state_organ_omitted :
    unionArt3Employer .stateOrgan = true ∧
    unionArt23NegotiationTarget .stateOrgan = false := by
  decide

/-! ## 9. 法律援助法第65条：零违法所得时 1–3 倍比例罚款坍缩为零（常规 #18） -/

def legalAidArt65FineValid (gain fine : Nat) : Prop :=
  gain ≤ fine ∧ fine ≤ 3 * gain

theorem legalAid_art65_zero_gain_no_positive_fine (fine : Nat) (hPos : 0 < fine) :
    ¬ legalAidArt65FineValid 0 fine := by
  intro h
  unfold legalAidArt65FineValid at h
  omega

/-! ## 10. 危险化学品安全法第71条（自产自用运输通行证材料空白）、预防未成年人犯罪法第45、46、59条（专门矫治教育退出评估空白）、慈善法第58条（“或者”德摩根冲突）与第16条（缓刑期禁任空档）、军人保险法第39、43、45条（配偶信息保密缺口）（常规 #19 #24 #26 #27 #29） -/

/-- #19 《危险化学品安全法》第71条第（四）项：仅列购买许可证件与海关进出口证明，未覆盖自产自用道路运输。 -/
inductive ToxicChemTransportSource where
  | purchased
  | importExport
  | selfProducedSelfUsed
  deriving DecidableEq, Repr

def hazchemArt71Item4Doc : ToxicChemTransportSource → Option String
  | .purchased            => some "剧毒化学品购买许可证件"
  | .importExport         => some "海关进出口证明文件"
  | .selfProducedSelfUsed => none

theorem hazchem_art71_self_produced_transport_missing_doc :
    hazchemArt71Item4Doc .selfProducedSelfUsed = none ∧
    (hazchemArt71Item4Doc .purchased).isSome = true ∧
    (hazchemArt71Item4Doc .importExport).isSome = true := by
  decide

/-- #24 《预防未成年人犯罪法》第45、46、59条：第59条明确区分“专门教育”与“专门矫治教育”，
但第46条每学期评估与转回退出程序仅覆盖前者。 -/
inductive JuvenileSpecializedTrack where
  | specializedEducation
  | specializedCorrectionalEducation
  deriving DecidableEq, Repr

def juvenileArt46ExitEvaluationApplies : JuvenileSpecializedTrack → Bool
  | .specializedEducation             => true
  | .specializedCorrectionalEducation => false

theorem juvenilePrevention_art45_art46_correctional_exit_gap :
    juvenileArt46ExitEvaluationApplies .specializedEducation = true ∧
    juvenileArt46ExitEvaluationApplies .specializedCorrectionalEducation = false := by
  decide

/-- #26 《慈善法》第58条：首句允许按“募捐方案或者捐赠协议”处理（`plan ∨ agreement`），
次句字面却写“募捐方案未规定或者捐赠协议未约定的”（`¬plan ∨ ¬agreement`）强制转用，
导致仅一方有明确约定时两句直接矛盾；修法改为合取“均未规定/约定”（`¬plan ∧ ¬agreement`）后全称互斥完备。 -/
def charityArt58FollowDocument (planSpec agreeSpec : Bool) : Bool :=
  planSpec || agreeSpec

def charityArt58LiteralDivert (planSpec agreeSpec : Bool) : Bool :=
  !planSpec || !agreeSpec

def charityArt58PatchedDivert (planSpec agreeSpec : Bool) : Bool :=
  !planSpec && !agreeSpec

theorem charity_art58_or_de_morgan_conflict_and_patch :
    (charityArt58FollowDocument true false = true ∧ charityArt58LiteralDivert true false = true) ∧
    (charityArt58FollowDocument false true = true ∧ charityArt58LiteralDivert false true = true) ∧
    (∀ p a : Bool,
      (charityArt58FollowDocument p a = true ∨ charityArt58PatchedDivert p a = true) ∧
      ¬ (charityArt58FollowDocument p a = true ∧ charityArt58PatchedDivert p a = true)) := by
  refine ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, ?_⟩
  intro p a
  cases p <;> cases a <;> decide

/-- #27 《军人保险法》第39、43、45条：第39条建档覆盖军人及随军未就业配偶，第43/45(5)条保密仅列军队单位和军人。 -/
inductive MilitaryInsuranceDataSubject where
  | militaryUnit
  | servicemember
  | accompanyingUnemployedSpouse
  deriving DecidableEq, Repr

def militaryInsArt39RecordCovered (_ : MilitaryInsuranceDataSubject) : Bool := true
def militaryInsArt43Confidential : MilitaryInsuranceDataSubject → Bool
  | .militaryUnit                 => true
  | .servicemember                => true
  | .accompanyingUnemployedSpouse => false

theorem militaryInsurance_art39_art43_spouse_confidentiality_gap :
    militaryInsArt39RecordCovered .accompanyingUnemployedSpouse = true ∧
    militaryInsArt43Confidential .accompanyingUnemployedSpouse = false := by
  decide

/-- #29 《慈善法》第16条第（二）项：“自刑罚执行完毕之日起未逾五年”的字面区间遗漏判决生效后尚在服刑或缓刑考验期的阶段。 -/
inductive IntentionalCrimeStatus where
  | servingOrProbation
  | within5YearsAfterCompletion
  | over5YearsAfterCompletion
  deriving DecidableEq, Repr

def charityArt16LiteralDisqualified : IntentionalCrimeStatus → Bool
  | .within5YearsAfterCompletion => true
  | _                            => false

def charityArt16PatchedDisqualified : IntentionalCrimeStatus → Bool
  | .servingOrProbation          => true
  | .within5YearsAfterCompletion => true
  | .over5YearsAfterCompletion   => false

theorem charity_art16_probation_period_disqualification_gap :
    charityArt16LiteralDisqualified .servingOrProbation = false ∧
    charityArt16LiteralDisqualified .within5YearsAfterCompletion = true ∧
    charityArt16PatchedDisqualified .servingOrProbation = true := by
  decide

end CnLaw.Findings.NationalAudit.Social
