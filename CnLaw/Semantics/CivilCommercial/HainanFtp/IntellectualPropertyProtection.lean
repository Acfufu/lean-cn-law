import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Administrative.AdministrativePenalty.DecisionRules
import CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港知识产权保护条例》商标使用边界、展会合规、临时禁令与罚则阶梯

- **正式法名**：《海南自由贸易港知识产权保护条例》（海南自由贸易港法规，待全国目录补充登记键 `hainan_ftp_ip_protection_2022`）
- **法源版本**：2021年12月1日海南省第六届人民代表大会常务委员会第三十一次会议通过，海南省人民代表大会常务委员会公告第102号公布，自2022年1月1日起施行（第62条）
- **官方公布来源**：海南自由贸易港官方网站公布文本 PDF（`https://www.hnftp.gov.cn/attach/2023/3/10/20221124165529ae3eed2298be4ea585a075f3d3d9f450.pdf`），并经昌江人大网转载文本（`https://www.cjrd.gov.cn/hainanpc/28/detail/69ead4eb24a04.html`）核对
- **阅读导航**：
  1. 第29条：不相同或者不相类似商品或服务上使用未注册商标，构成对未在国内注册驰名商标的复制、摹仿或者翻译并误导公众、可能损害持有人利益的，在海南自由贸易港内禁止使用；
  2. 第30条：注册商标商品经注册人或被许可人售出后的平行进口、销售、使用边界，以及境外注册商标商品在自贸港内加工并直接出口的例外；
  3. 第32条：展会参展方提交未侵犯他人知识产权书面承诺或者证明文件的参展门槛，及第58条展会举办单位不履行管理义务的罚款幅度；
  4. 第50条：经申请、有侵权证据且不及时制止将造成难以弥补损害时可先行发布禁令；
  5. 第54、59条：五年内再次实施同类违法行为或拒不执行禁令经认定构成侵权的，按相应罚款数额双倍处罚（`2 * baseFineFen`）；
  6. 第55条：恶意申请商标注册的违法所得五倍且封顶五万元、无违法所得三万元以下罚款；
  7. 第57条：侵犯地理标志按违法经营额五万元以上处五倍以下、不足五万元或无违法经营额处二十五万元以下罚款，在五万元端点连续衔接。
## 共用计算口径与模型边界
- 金额统一采用人民币整数**分**（`Nat`，零浮点误差）：五万元 = `5_000_000`，十万元 = `10_000_000`，二十五万元 = `25_000_000`。
- 第五十四条“五年内”按整年数 `yearsSinceEffective ≤ 5` 计量，不折算为 1825 或 1826 个自然日；第 54、59 条双倍处罚系“可以”适用的加重幅度，模型输出可依法适用的双倍数额，不推定个案必处双倍。
- “以上”“以下”依中国制定法通例按含本数处理；“不足”按严格小于处理。
- 是否“恶意申请”、是否“容易导致混淆或者误导公众”、是否存在“难以弥补的损害”等属外部核定事实，未查明时保持 `none`（fail-closed）。
- 本模型仅刻画条文结构、数值临界与上位法点对点桥接，不替代行政执法裁量、司法认定或法学复核。
-/
namespace CnLaw.Semantics.CivilCommercial.HainanFtp.IntellectualPropertyProtection
open CnLaw CnLaw.LawSource

/-! ## 一、法源与处罚幅度表示 -/

@[legal_auxiliary "地方性法规《海南自由贸易港知识产权保护条例》（2022-01-01施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_ip_protection_2022" "海南自由贸易港知识产权保护条例",
   "2022-01-01", .ordinary article, paragraph⟩
/-- 罚款幅度与附随裁量标记（金额单位：人民币分 `Nat`）。 -/
@[legal_auxiliary "结构化罚款幅度表示类型，非有限法条枚举"]
structure FineBand where
  minFineFen : Nat
  maxFineFen : Nat
  discretionary : Bool
  warningRequired : Bool
  deriving DecidableEq, Repr

/-! ## 二、第29条：未在国内注册驰名商标的复制、摹仿、翻译使用禁令 -/

@[legal_auxiliary "第29条禁止要件分解类型，非独立法定枚举"]
inductive WellKnownMarkBar where
  | dissimilarGoods
  | copyImitateOrTranslate
  | misleadsPublic
  | likelyHarmsHolder
  deriving DecidableEq, Repr
@[legal_model] def art29Bars : List WellKnownMarkBar :=
  [.dissimilarGoods, .copyImitateOrTranslate, .misleadsPublic, .likelyHarmsHolder]
@[legal_model] def art29BarsModel : LegalModel (List WellKnownMarkBar) :=
  ⟨{ source := ⟨hainanProvision 29 "1",
       "就不相同或者不相类似商品或服务使用的未注册商标是复制、摹仿或者翻译他人未在国内注册的驰名商标，误导公众，致使该驰名商标持有人的利益可能受到损害的，在海南自由贸易港内禁止使用。"⟩
     methods := [.literal]
     conclusion := "第29条由商品或服务不相同也不相类似、未注册商标系复制摹仿翻译、误导公众、可能损害驰名商标持有人利益四项要件共同构成自贸港内使用禁令。"
     scopeNote := "仅限他人未在国内注册的驰名商标；商标是否驰名、是否近似及损害可能性属外部核定事实。" },
   art29Bars⟩
@[legal_model] def art29BarsMapping : LegalModel.EnumerationMapping art29BarsModel :=
  { entries :=
      [("不相同或者不相类似", [.dissimilarGoods]),
       ("复制、摹仿或者翻译", [.copyImitateOrTranslate]),
       ("误导公众", [.misleadsPublic]),
       ("利益可能受到损害", [.likelyHarmsHolder])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
/-- 第29条禁令的合取判定：四项要件均成立时禁止在海南自由贸易港内使用。 -/
@[legal_model] def art29UseProhibited (dissimilar copyImitateTranslate misleads likelyHarm : Bool) : Bool :=
  dissimilar && copyImitateTranslate && misleads && likelyHarm
@[legal_model] def art29UseProhibitedModel : LegalModel (Bool → Bool → Bool → Bool → Bool) :=
  ⟨{ source := art29BarsModel.reading.source
     methods := [.literal]
     conclusion := "第29条四项要件为累积关系，缺一不构成该条禁止使用。"
     scopeNote := "未判断商标近似、驰名状态或损害可能性的个案认定。" },
   art29UseProhibited⟩
theorem art29_prohibited_iff (a b c d : Bool) :
    art29UseProhibited a b c d = true ↔ a = true ∧ b = true ∧ c = true ∧ d = true := by
  cases a <;> cases b <;> cases c <;> cases d <;> simp [art29UseProhibited]

/-! ## 三、第30条：注册商标商品平行进口与境外注册商标商品加工直接出口边界 -/

@[legal_auxiliary "第30条两条允许通道的分类类型，非独立法定枚举"]
inductive ParallelImportChannel where
  | importSellUse
  | processDirectExport
  deriving DecidableEq, Repr
@[legal_model] def art30Channels : List ParallelImportChannel :=
  [.importSellUse, .processDirectExport]
@[legal_model] def art30ChannelsModel : LegalModel (List ParallelImportChannel) :=
  ⟨{ source := ⟨hainanProvision 30 "1",
       "使用注册商标的商品，经商标注册人或者其许可使用注册商标的单位、个人售出后，除该商品使用有关注册商标会对该注册商标的显著特征或者声誉造成损害的以外，任何单位或者个人可以在海南自由贸易港内进口、销售、使用该商品。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 30 "2",
          "允许境外注册商标商品在海南自由贸易港内加工并直接出口，但因此容易导致商品来源混淆或者误导公众的除外。"⟩,
         .relatedProvision, "第30条第2款单独规定境外注册商标商品加工并直接出口通道。"⟩]
     conclusion := "第30条设“合法售出后进口、销售、使用”与“境外注册商标商品加工并直接出口”两条允许通道，各配一项损害例外。"
     scopeNote := "进口、销售、使用通道以注册人或被许可人售出为前置；加工直接出口通道以境外注册商标商品为对象。" },
   art30Channels⟩
@[legal_model] def art30ChannelsMapping : LegalModel.EnumerationMapping art30ChannelsModel :=
  { entries :=
      [("进口、销售、使用", [.importSellUse]),
       ("加工并直接出口", [.processDirectExport])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }
/-- 第30条两条通道的允许边界：`statutoryPrecondition` 在进口销售使用通道表示经注册人或被许可人合法售出，
在加工直接出口通道表示境外注册商标商品；`harmOrConfusion` 分别表示显著特征或声誉损害、来源混淆或误导公众。 -/
@[legal_model] def parallelImportAllowed? (_channel : ParallelImportChannel)
    (statutoryPrecondition : Bool) (harmOrConfusion : Option Bool) : Option Bool :=
  if !statutoryPrecondition then none
  else match harmOrConfusion with
  | none => none
  | some true => some false
  | some false => some true
@[legal_model] def parallelImportAllowedModel :
    LegalModel (ParallelImportChannel → Bool → Option Bool → Option Bool) :=
  ⟨{ source := art30ChannelsModel.reading.source
     methods := [.literal, .systematic]
     supporting := art30ChannelsModel.reading.supporting
     conclusion := "合法售出后进口、销售、使用为原则允许，显著特征或声誉受损为例外；境外注册商标商品加工并直接出口为原则允许，来源混淆或误导公众为例外。"
     scopeNote := "前置事实未成立或例外事实未核定时返回 none，不推定允许。" },
   parallelImportAllowed?⟩
theorem parallelImport_boundary_and_gap :
    parallelImportAllowed? .importSellUse true (some false) = some true ∧
    parallelImportAllowed? .importSellUse true (some true) = some false ∧
    parallelImportAllowed? .importSellUse true none = none ∧
    parallelImportAllowed? .processDirectExport true (some false) = some true ∧
    parallelImportAllowed? .processDirectExport true (some true) = some false ∧
    parallelImportAllowed? .importSellUse false (some false) = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-! ## 四、第32条：展会参展方合规承诺或知识产权证明文件门槛 -/

@[legal_model] def exhibitionAdmission? (writtenCommitment : Bool) (certificationDocs : Option Bool) : Option Bool :=
  if writtenCommitment then some true
  else match certificationDocs with
  | none => none
  | some true => some true
  | some false => some false
@[legal_model] def exhibitionAdmissionModel : LegalModel (Bool → Option Bool → Option Bool) :=
  ⟨{ source := ⟨hainanProvision 32 "1",
       "海南自由贸易港举办展览、交易等展会活动，展会举办单位应当要求参展方提交未侵犯他人知识产权的合规性书面承诺或者知识产权相关证明文件。未按照要求提交的，展会举办单位不得允许其参加展会相关活动。"⟩
     methods := [.literal]
     conclusion := "参展方提交合规性书面承诺或者知识产权相关证明文件任一即可；均未提交时展会举办单位不得允许其参加展会相关活动；证明文件事实未决时返回 none。"
     scopeNote := "第32条第3款投诉后限期提供未侵权证明及撤展、遮盖程序另属展会纠纷处理机制。" },
   exhibitionAdmission?⟩
theorem exhibitionAdmission_commitment_boundary :
    exhibitionAdmission? true none = some true ∧
    exhibitionAdmission? false (some true) = some true ∧
    exhibitionAdmission? false (some false) = some false ∧
    exhibitionAdmission? false none = none := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-! ## 五、第50条：知识产权侵权临时禁令的前置要件 -/

@[legal_model] def preliminaryInjunctionEligible? (application : Bool) (evidenceOfInfringement : Bool)
    (irreparableHarm : Option Bool) : Option Bool :=
  if !application || !evidenceOfInfringement then some false
  else match irreparableHarm with
  | none => none
  | some true => some true
  | some false => some false
@[legal_model] def preliminaryInjunctionEligibleModel :
    LegalModel (Bool → Bool → Option Bool → Option Bool) :=
  ⟨{ source := ⟨hainanProvision 50 "1",
       "权利人或者利害关系人投诉知识产权侵权行为，知识产权具体管理部门对有证据证明存在侵权事实，如不及时制止将使权利人或者利害关系人合法权益受到难以弥补的损害的，经权利人或者利害关系人申请，可以先行发布禁令，责令涉嫌侵权人立即停止涉嫌侵权行为，并依法处理。"⟩
     methods := [.literal]
     conclusion := "先行禁令以权利人或者利害关系人申请、有证据证明侵权事实、不及时制止将造成难以弥补损害为共同前提；满足时仅表明可裁量发布。"
     scopeNote := "仅核第50条第1款发布门槛，不处理第2款担保、解除禁令与赔偿及第3款复议诉讼救济。" },
   preliminaryInjunctionEligible?⟩
theorem preliminaryInjunction_boundary :
    preliminaryInjunctionEligible? true true (some true) = some true ∧
    preliminaryInjunctionEligible? true true (some false) = some false ∧
    preliminaryInjunctionEligible? true true none = none ∧
    preliminaryInjunctionEligible? true false (some true) = some false ∧
    preliminaryInjunctionEligible? false true (some true) = some false := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 六、第54条与第59条：五年内再犯或拒不执行禁令的双倍处罚 -/

@[legal_model] def doublePenaltyFine? (priorFineEffective : Bool) (yearsSinceEffective : Nat)
    (sameTypeViolation : Bool) (injunctionRefused : Bool) (confirmedInfringement : Bool)
    (baseFineFen : Nat) : Option Nat :=
  if (priorFineEffective && sameTypeViolation && decide (yearsSinceEffective ≤ 5)) ||
      (injunctionRefused && confirmedInfringement) then
    some (2 * baseFineFen)
  else none
@[legal_model] def doublePenaltyFineModel :
    LegalModel (Bool → Nat → Bool → Bool → Bool → Nat → Option Nat) :=
  ⟨{ source := ⟨hainanProvision 54 "1",
       "侵权人因侵犯知识产权受到罚款处罚后，自行政处罚决定书生效之日起五年内再次实施同类违法行为的，知识产权具体管理部门可以按照有关法律、法规规定的相应罚款数额予以双倍处罚。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 59 "1",
          "涉嫌侵权人违反本条例第五十条第一款规定，拒不执行禁令停止涉嫌侵权行为，经认定构成侵权的，由发布禁令的知识产权具体管理部门按照有关法律、法规规定的相应罚款数额予以双倍处罚。"⟩,
         .relatedProvision, "第59条对拒不执行禁令且经认定构成侵权设置与第54条同构的双倍处罚。"⟩]
     conclusion := "第54条五年内再犯同类违法行为与第59条拒不执行禁令经认定构成侵权，均按相应罚款数额双倍处罚（2 * baseFineFen）；其余情形返回 none。"
     scopeNote := "五年按整年数 yearsSinceEffective ≤ 5 计量，不折算为 1825 天；双倍处罚为可以适用的加重幅度，基础罚款数额须依有关法律、法规确定。"
     assumptions := ["yearsSinceEffective 为自行政处罚决定书生效之日起已经过的整年数。"] },
   doublePenaltyFine?⟩
theorem doublePenalty_year_five_boundary (base : Nat) :
    doublePenaltyFine? true 5 true false false base = some (2 * base) ∧
    doublePenaltyFine? true 6 true false false base = none ∧
    doublePenaltyFine? true 6 true true true base = some (2 * base) ∧
    doublePenaltyFine? false 0 false false false base = none ∧
    doublePenaltyFine? true 2 false true true base = some (2 * base) := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## 七、第55条：恶意申请商标注册的罚款幅度 -/

@[legal_model] def maliciousTrademarkFineBand? (malicious : Bool) (hasIllegalGains : Option Bool)
    (illegalGainsFen : Nat) : Option FineBand :=
  if !malicious then none
  else match hasIllegalGains with
  | none => none
  | some true =>
      some { minFineFen := 0
             maxFineFen := min (5 * illegalGainsFen) 5_000_000
             discretionary := true
             warningRequired := true }
  | some false =>
      some { minFineFen := 0
             maxFineFen := 3_000_000
             discretionary := true
             warningRequired := true }
@[legal_model] def maliciousTrademarkFineBandModel :
    LegalModel (Bool → Option Bool → Nat → Option FineBand) :=
  ⟨{ source := ⟨hainanProvision 55 "1",
       "申请人恶意申请商标注册的，由申请人所在地或者违法行为发生地县级以上知识产权具体管理部门给予警告，有违法所得的，可以处违法所得五倍最高不超过五万元的罚款；没有违法所得的，可以处三万元以下的罚款。"⟩
     methods := [.literal]
     conclusion := "恶意申请商标注册并给予警告；有违法所得时罚款上限为违法所得五倍与五万元（5_000_000 分）的较小者；无违法所得时上限三万元（3_000_000 分）。"
     scopeNote := "“恶意申请”须结合第12条不以使用为目的的恶意申请商标注册认定；罚款为“可以处”。" },
   maliciousTrademarkFineBand?⟩
theorem art55_malicious_trademark_fine_exact
    (malicious : Bool) (hasIllegalGains : Option Bool) (illegalGainsFen : Nat) :
    maliciousTrademarkFineBandModel.expected malicious hasIllegalGains illegalGainsFen =
      if !malicious then none
      else match hasIllegalGains with
      | none => none
      | some false => some ⟨0, 3_000_000, true, true⟩
      | some true =>
          if illegalGainsFen < 1_000_000 then
            some ⟨0, 5 * illegalGainsFen, true, true⟩
          else
            some ⟨0, 5_000_000, true, true⟩ := by
  cases malicious with
  | false => rfl
  | true =>
    cases hasIllegalGains with
    | none => rfl
    | some b =>
      cases b with
      | false => rfl
      | true =>
        by_cases h : illegalGainsFen < 1_000_000
        · simp [maliciousTrademarkFineBandModel, maliciousTrademarkFineBand?, h]
          omega
        · simp [maliciousTrademarkFineBandModel, maliciousTrademarkFineBand?, h]
          omega

theorem maliciousTrademark_fine_cap_boundary :
    maliciousTrademarkFineBandModel.expected true (some true) 999_999 = some ⟨0, 4_999_995, true, true⟩ ∧
    maliciousTrademarkFineBandModel.expected true (some true) 1_000_000 = some ⟨0, 5_000_000, true, true⟩ ∧
    maliciousTrademarkFineBandModel.expected true (some true) 1_200_000 = some ⟨0, 5_000_000, true, true⟩ ∧
    maliciousTrademarkFineBandModel.expected true (some true) 100_000 = some ⟨0, 500_000, true, true⟩ ∧
    maliciousTrademarkFineBandModel.expected true (some false) 0 = some ⟨0, 3_000_000, true, true⟩ ∧
    maliciousTrademarkFineBandModel.expected true none 100_000 = none ∧
    maliciousTrademarkFineBandModel.expected false (some true) 100_000 = none := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-! ## 八、第57条：侵犯地理标志的罚款幅度与五万元端点连续关系 -/

@[legal_model] def geographicalIndicationFineBand (operatingValueFen : Nat) : FineBand :=
  if 5_000_000 ≤ operatingValueFen then
    { minFineFen := 0
      maxFineFen := 5 * operatingValueFen
      discretionary := true
      warningRequired := false }
  else
    { minFineFen := 0
      maxFineFen := 25_000_000
      discretionary := true
      warningRequired := false }
@[legal_model] def geographicalIndicationFineBandModel : LegalModel (Nat → FineBand) :=
  ⟨{ source := ⟨hainanProvision 57 "1",
       "违反本条例第三十一条规定，由违法行为发生地县级以上知识产权具体管理部门责令立即停止侵权行为，没收、销毁侵权产品和伪造地理标志专用标志的工具，违法经营额五万元以上的，可以处违法经营额五倍以下的罚款；没有违法经营额或者违法经营额不足五万元的，可以处二十五万元以下的罚款。"⟩
     methods := [.literal]
     conclusion := "违法经营额五万元以上时罚款上限为经营额五倍；没有违法经营额或者不足五万元时上限二十五万元；在五万元（5_000_000 分）端点上限均为二十五万元，4_999_999 分与 5_000_000 分之间连续无断崖。"
     scopeNote := "第57条第2款销售者合法取得且说明提供者的免罚规则另定；第60条违法经营额计价方法不在本函数内展开。" },
   geographicalIndicationFineBand⟩
theorem geographicalIndication_fine_continuity :
    geographicalIndicationFineBand 4_999_999 = ⟨0, 25_000_000, true, false⟩ ∧
    geographicalIndicationFineBand 5_000_000 = ⟨0, 25_000_000, true, false⟩ ∧
    geographicalIndicationFineBand 5_000_001 = ⟨0, 25_000_005, true, false⟩ ∧
    (∀ v, 5_000_000 ≤ v → (geographicalIndicationFineBand v).maxFineFen = 5 * v) ∧
    (∀ v, v < 5_000_000 → (geographicalIndicationFineBand v).maxFineFen = 25_000_000) := by
  refine ⟨rfl, rfl, rfl, ?_, ?_⟩
  · intro v hv
    simp [geographicalIndicationFineBand, hv]
  · intro v hv
    have hnot : ¬ 5_000_000 ≤ v := by omega
    simp [geographicalIndicationFineBand, hnot]

/-! ## 九、第58条：展会举办单位不履行管理义务的罚款幅度 -/

@[legal_model] def exhibitionOrganizerFineBand? (failedManagementDuty : Bool) : Option FineBand :=
  if failedManagementDuty then
    some { minFineFen := 3_000_000
           maxFineFen := 10_000_000
           discretionary := true
           warningRequired := false }
  else none
@[legal_model] def exhibitionOrganizerFineBandModel : LegalModel (Bool → Option FineBand) :=
  ⟨{ source := ⟨hainanProvision 58 "1",
       "展会举办单位违反本条例第三十二条第一款、第三款规定，不履行管理义务的，由违法行为发生地县级以上知识产权主管部门责令改正，可以处三万元以上十万元以下的罚款。"⟩
     methods := [.literal]
     conclusion := "不履行第32条第1款参展准入审查或第3款投诉处理义务的，责令改正并可处三万元至十万元（3_000_000—10_000_000 分）罚款。"
     scopeNote := "是否履行管理义务及个案裁量属外部核定。" },
   exhibitionOrganizerFineBand?⟩
theorem exhibitionOrganizer_fine_band :
    exhibitionOrganizerFineBand? true = some ⟨3_000_000, 10_000_000, true, false⟩ ∧
    exhibitionOrganizerFineBand? false = none := by
  exact ⟨rfl, rfl⟩

/-! ## 十、法条级点对点上位法桥接定理 -/

/-- 桥接定理 1：第57、58条地方性法规罚款与没收条款经《行政处罚法》第12条地方性法规补充设定权限审查，无越权缺陷；
且地方性法规不得设定吊销营业执照（`localRegPenaltyKindAllowed .revokeBusinessLicense = false`）。 -/
theorem ip_penalty_clause_filing_review_bridge (d : FineBand)
    (hd : exhibitionOrganizerFineBand? true = some d) :
    let upperNone : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.UpperPenaltyFrame :=
      { upperAlreadyPrescribes := false
        allowedKinds := []
        upperFineMinFen := 0
        upperFineMaxFen := 0
        ruleFineCapFen := none }
    let fineClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .fine
        behaviorWithinUpper := true
        localFineMinFen := d.minFineFen
        localFineMaxFen := d.maxFineFen
        supplementalProcedureOk := true }
    let confiscationClause : CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.LocalPenaltyClause :=
      { kind := .confiscation
        behaviorWithinUpper := true
        localFineMinFen := 0
        localFineMaxFen := 0
        supplementalProcedureOk := true }
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone fineClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.checkPenaltyClause
      .provincialLocalRegulation upperNone confiscationClause = [] ∧
    CnLaw.Semantics.Administrative.FilingReview.LocalUltraViresContract.localRegPenaltyKindAllowed
      .revokeBusinessLicense = false := by
  simp [exhibitionOrganizerFineBand?] at hd
  cases hd
  exact ⟨by decide, by decide, by decide⟩
/-- 桥接定理 2：地方性法规已制定时，《行政处罚法》第14条第2款下地方政府规章不得再独立设定罚款
（`DecisionRules.creation` 后项恒为 `.negated`），不因省级人大常委会罚款限额高低而改变。 -/
theorem ip_local_rule_fine_creation_bridge (d : FineBand)
    (hd : exhibitionOrganizerFineBand? true = some d) :
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .established .established .fine (some d.maxFineFen) none (some 3_000_000) =
      (.undetermined, .negated) ∧
    CnLaw.Semantics.AdministrativePenalty.DecisionRules.creation.expected
      .negated .established .established .fine (some d.maxFineFen) none (some d.maxFineFen) =
      (.undetermined, .negated) := by
  simp [exhibitionOrganizerFineBand?] at hd
  cases hd
  exact ⟨by decide, by decide⟩
/-- 桥接定理 3：条例作为海南自由贸易港法规，依《立法法》第84条第3款须根据法律规定制定并在海南自由贸易港范围内实施；
欠缺法律规定授权时不得以经济特区授权决定或浦东新区授权决定替代。 -/
theorem hainan_ftp_legislation_law_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    geographicalIndicationFineBand 5_000_000 = ⟨0, 25_000_000, true, false⟩ := by
  exact ⟨rfl, rfl, rfl⟩
end CnLaw.Semantics.CivilCommercial.HainanFtp.IntellectualPropertyProtection
