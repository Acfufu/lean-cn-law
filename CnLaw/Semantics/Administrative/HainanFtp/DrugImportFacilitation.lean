import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Administrative.DrugAdministration.MarketAccess
import CnLaw.Semantics.Administrative.DrugAdministration.InspectionConclusion
import CnLaw.Semantics.Administrative.Customs.Clearance
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港药品进口便利化若干规定》进口备案、通关单证豁免与信用监管

- **正式法名**：《海南自由贸易港药品进口便利化若干规定》（海南自由贸易港法规，待补充全国目录键 `hainan_ftp_drug_import_2022`）
- **法源版本**：2022年9月29日海南省第六届人民代表大会常务委员会第三十八次会议通过，海南省人民代表大会常务委员会公告第128号公布，自2022年12月1日起施行
- **阅读导航**：
  1. 第2条：从指定海南自由贸易港药品进口口岸进口已获国务院药品监督管理部门药品注册证书并已在国内市场销售过的药品，须向口岸所在地药品监督管理部门备案，无须办理《进口药品通关单》，海关报关验放时无须验核；进口药材、疫苗、血液制品等法律法规规定需进口检验的药品除外；
  2. 第3条：启运后即可经中国国际贸易“单一窗口”提交备案材料；材料符合备案要求的于当日办结、交换备案电子信息至海关并告知企业，不予备案的发放《药品不予进口备案通知书》；
  3. 第4—5条：准予备案后依法向海关办理报关验放手续；口岸药品监督管理部门按企业需要免费提供进口药品通关凭证，便利境内其他地区流通销售；
  4. 第6—7条：流通、使用环节监督管理、抽查检验、企业信用档案与不良信用联合惩戒；信息化追溯、药物警戒、经营质量管理与违法分轨处理及刑事责任衔接；
  5. 上位法点对点桥接：《药品管理法》第33、76条（`MarketAccess.releaseCheck`、`preparation`）、第121条（`InspectionConclusion.duty121`、`narrowDuty121`），《海关法》第24、28、37条（`Clearance.importLate`、`inspection`、`prohibited`），《立法法》第84条第3款（`LocalLegislation.art84SpecialAuthorizedRegValid`、`art84_distinct_authorization_bases`）。

## 模型边界
- “当日办结”以自然日（收到材料之日同一公历日）建模，不以工作日折算；收到与办结日期采用 `Ymd`，日期无效或办结早于收到材料时 fail-closed 返回 `none`。
- 第2条第2款“已在国内市场销售过”以及是否属于进口药材、疫苗、血液制品或其他法定需进口检验药品均由外部事实核定；排除类别未决时 fail-closed 不进入便利化轨道。
- 本模型不替代口岸药品监督管理部门备案审查、海关归类估价与检验检疫的个案裁量。
-/

namespace CnLaw.Semantics.Administrative.HainanFtp.DrugImportFacilitation

open CnLaw CnLaw.LawSource CnLaw.Interpretation CnLaw.Organization CnLaw.TimePeriod

/-! ## 一、法源与基础分类 -/

@[legal_auxiliary "《海南自由贸易港药品进口便利化若干规定》（2022-12-01施行）待登记法源构造辅助"]
private def drugImportProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_drug_import_2022" "海南自由贸易港药品进口便利化若干规定",
   "2022-12-01", .ordinary article, paragraph⟩

/-- 第2条第2款排除适用便利化规则的药品类别。 -/
@[legal_auxiliary "第2条第2款排除适用药品类别分类枚举"]
inductive ExcludedDrugClass where
  | medicinalMaterial
  | vaccine
  | bloodProduct
  | otherImportInspectionRequired
  deriving DecidableEq, Repr

@[legal_model] def excludedDrugClasses : LegalModel (List ExcludedDrugClass) :=
  ⟨{ source := ⟨drugImportProvision 2 "2",
       "本规定所称药品，是指已获得国务院药品监督管理部门颁发的药品注册证书并已在国内市场销售过的药品，但进口药材以及疫苗、血液制品等法律法规规定需要进行进口检验的药品除外。"⟩
     methods := [.literal]
     conclusion := "第2条第2款将便利化适用药品限定为已获药品注册证书且已在国内市场销售过的药品，并排除进口药材、疫苗、血液制品以及法律法规规定需要进行进口检验的其他药品。"
     scopeNote := "排除类别是否存在由外部核定；其他法定需进口检验药品保留兜底类别，不扩张至未规定检验的药品。" },
   [.medicinalMaterial, .vaccine, .bloodProduct, .otherImportInspectionRequired]⟩

@[legal_model] def excludedDrugClassesMapping :
    LegalModel.EnumerationMapping excludedDrugClasses :=
  { entries :=
      [("进口药材", [.medicinalMaterial]),
       ("疫苗、血液制品", [.vaccine, .bloodProduct]),
       ("需要进行进口检验", [.otherImportInspectionRequired])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_auxiliary "第2条第1款进口药品通关义务与单证豁免输出结构"]
structure DrugImportClearance where
  filingRequired : Bool
  importClearanceFormRequired : Bool
  customsVerifiesClearanceForm : Bool
  deriving DecidableEq, Repr

/-! ## 二、第2条：适用范围与《进口药品通关单》豁免 -/

@[legal_model] def art2ScopeStatus (registrationCertificate domesticSale : FactStatus)
    (excluded : ExcludedDrugClass → FactStatus) : FactStatus :=
  registrationCertificate.and (domesticSale.and
    (FactStatus.all (excludedDrugClasses.expected.map (fun k => (excluded k).not))))

@[legal_model] def art2ScopeModel :
    LegalModel (FactStatus → FactStatus → (ExcludedDrugClass → FactStatus) → FactStatus) :=
  ⟨{ source := ⟨drugImportProvision 2 "2",
       "本规定所称药品，是指已获得国务院药品监督管理部门颁发的药品注册证书并已在国内市场销售过的药品，但进口药材以及疫苗、血液制品等法律法规规定需要进行进口检验的药品除外。"⟩
     methods := [.literal, .systematic]
     conclusion := "药品注册证书、国内市场销售历史两项均成立且全部法定排除类别均不成立时，药品属于本规定适用范围；任一排除类别成立即为否定，排除事实未决时待定。"
     scopeNote := "“国务院药品监督管理部门颁发的药品注册证书”按文义作为注册要件，是否已销售过由外部事实核定。"
     externalFacts := ["是否已取得药品注册证书；是否已在国内市场销售过；是否属于进口药材、疫苗、血液制品或其他法定需进口检验药品。"] },
   art2ScopeStatus⟩

@[legal_model] def art2Facilitation? (designatedPort : FactStatus)
    (registrationCertificate domesticSale : FactStatus)
    (excluded : ExcludedDrugClass → FactStatus) : Option DrugImportClearance :=
  if designatedPort = .established ∧
      art2ScopeStatus registrationCertificate domesticSale excluded = .established then
    some { filingRequired := true
           importClearanceFormRequired := false
           customsVerifiesClearanceForm := false }
  else none

@[legal_model] def art2FacilitationModel :
    LegalModel (FactStatus → FactStatus → FactStatus → (ExcludedDrugClass → FactStatus) →
      Option DrugImportClearance) :=
  ⟨{ source := ⟨drugImportProvision 2 "1",
       "进口药品的企业从指定的海南自由贸易港药品进口口岸进口药品，应当依法向口岸所在地药品监督管理部门备案，无须办理《进口药品通关单》，海关在办理报关验放手续时，无须验核《进口药品通关单》。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨drugImportProvision 2 "2",
          "本规定所称药品，是指已获得国务院药品监督管理部门颁发的药品注册证书并已在国内市场销售过的药品，但进口药材以及疫苗、血液制品等法律法规规定需要进行进口检验的药品除外。"⟩,
         .relatedProvision, "第2款限定第1款“药品”的范围并排除需进口检验品种。"⟩]
     conclusion := "从指定海南自由贸易港药品进口口岸进口且属于第2款规定范围时，依法向口岸所在地药品监督管理部门备案，无须办理《进口药品通关单》，海关验放无须验核该单证；指定口岸或范围内涵未成立、未决时返回 none。"
     scopeNote := "豁免仅针对《进口药品通关单》及其海关验核，不免除备案义务与海关其他监管、检验检疫义务。"
     assumptions := ["“指定的海南自由贸易港药品进口口岸”以经核定的指定口岸事实为前提。"]
     externalFacts := ["是否从指定口岸进口；药品注册证书、销售历史及排除类别事实。"] },
   art2Facilitation?⟩

theorem art2_facilitation_scope_boundary :
    art2Facilitation? .established .established .established (fun _ => .negated) =
      some ⟨true, false, false⟩ ∧
    art2Facilitation? .negated .established .established (fun _ => .negated) = none ∧
    art2Facilitation? .undetermined .established .established (fun _ => .negated) = none := by
  decide

theorem art2_scope_registration_sale_required :
    art2ScopeStatus .negated .established (fun _ => .negated) = .negated ∧
    art2ScopeStatus .established .negated (fun _ => .negated) = .negated ∧
    art2ScopeStatus .established .established (fun _ => .negated) = .established := by
  decide

theorem art2_scope_exclusions_and_undetermined :
    art2ScopeStatus .established .established
        (fun k => if k = .medicinalMaterial then .established else .negated) = .negated ∧
    art2ScopeStatus .established .established
        (fun k => if k = .vaccine then .established else .negated) = .negated ∧
    art2ScopeStatus .established .established
        (fun k => if k = .bloodProduct then .established else .negated) = .negated ∧
    art2ScopeStatus .established .established
        (fun k => if k = .otherImportInspectionRequired then .established else .negated) = .negated ∧
    art2ScopeStatus .established .established
        (fun k => if k = .vaccine then .undetermined else .negated) = .undetermined := by
  decide

theorem art2_facilitation_excluded_none :
    art2Facilitation? .established .established .established
        (fun k => if k = .vaccine then .established else .negated) = none ∧
    art2Facilitation? .established .established .established
        (fun k => if k = .vaccine then .undetermined else .negated) = none ∧
    art2Facilitation? .established .established .established
        (fun k => if k = .bloodProduct then .established else .negated) = none ∧
    art2Facilitation? .established .established .established
        (fun k => if k = .bloodProduct then .undetermined else .negated) = none := by
  decide

theorem art2_facilitation_iff
    (designatedPort registrationCertificate domesticSale : FactStatus)
    (excluded : ExcludedDrugClass → FactStatus) :
    art2Facilitation? designatedPort registrationCertificate domesticSale excluded =
      some ⟨true, false, false⟩ ↔
      designatedPort = .established ∧ registrationCertificate = .established ∧
        domesticSale = .established ∧ ∀ k : ExcludedDrugClass, excluded k = .negated := by
  have hScope :
      art2ScopeStatus registrationCertificate domesticSale excluded = .established ↔
        registrationCertificate = .established ∧ domesticSale = .established ∧
          ∀ k : ExcludedDrugClass, excluded k = .negated := by
    unfold art2ScopeStatus excludedDrugClasses
    constructor
    · intro h
      have h1 : registrationCertificate = .established ∧
          (domesticSale.and (FactStatus.all
            [(excluded .medicinalMaterial).not, (excluded .vaccine).not,
             (excluded .bloodProduct).not, (excluded .otherImportInspectionRequired).not])) =
            .established := by
        simpa [FactStatus.and_eq_established_iff] using h
      have h2 : domesticSale = .established ∧
          FactStatus.all
            [(excluded .medicinalMaterial).not, (excluded .vaccine).not,
             (excluded .bloodProduct).not, (excluded .otherImportInspectionRequired).not] =
            .established := by
        simpa [FactStatus.and_eq_established_iff] using h1.2
      refine ⟨h1.1, h2.1, ?_⟩
      intro k
      cases hM : excluded .medicinalMaterial <;> cases hV : excluded .vaccine <;>
        cases hB : excluded .bloodProduct <;> cases hO : excluded .otherImportInspectionRequired <;>
        cases k <;> simp_all [FactStatus.all, FactStatus.not, FactStatus.and]
    · rintro ⟨hReg, hSale, hEx⟩
      simp [hReg, hSale, hEx .medicinalMaterial, hEx .vaccine,
        hEx .bloodProduct, hEx .otherImportInspectionRequired,
        FactStatus.all, FactStatus.not, FactStatus.and]
  constructor
  · intro h
    by_cases hCond : designatedPort = .established ∧
        art2ScopeStatus registrationCertificate domesticSale excluded = .established
    · exact ⟨hCond.1, hScope.mp hCond.2⟩
    · simp [art2Facilitation?, hCond] at h
  · rintro ⟨hPort, hRest⟩
    have hCond : designatedPort = .established ∧
        art2ScopeStatus registrationCertificate domesticSale excluded = .established :=
      ⟨hPort, hScope.mpr hRest⟩
    simp [art2Facilitation?, hCond]

theorem art2_facilitation_none_iff
    (designatedPort registrationCertificate domesticSale : FactStatus)
    (excluded : ExcludedDrugClass → FactStatus) :
    art2Facilitation? designatedPort registrationCertificate domesticSale excluded = none ↔
      ¬ (designatedPort = .established ∧ registrationCertificate = .established ∧
        domesticSale = .established ∧ ∀ k : ExcludedDrugClass, excluded k = .negated) := by
  rw [← art2_facilitation_iff]
  unfold art2Facilitation?
  split <;> simp

/-! ## 三、第3条：单一窗口备案、当日办结与不予备案通知 -/

@[legal_model] def art3SubmissionEligible (departed viaSingleWindow : FactStatus) : FactStatus :=
  departed.and viaSingleWindow

@[legal_model] def art3SubmissionModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨drugImportProvision 3 "1",
       "进口药品启运后， 进口药品的企业即可通过中国国际贸易“单一窗口”提交进口药品备案所需材料。"⟩
     methods := [.literal]
     conclusion := "药品启运后，企业即可经中国国际贸易“单一窗口”提交备案材料；启运或经单一窗口提交事实任一否定则状态否定，未决则待定。"
     scopeNote := "仅核提交时点与渠道，不推断材料齐全或备案必然通过。"
     externalFacts := ["药品是否已启运；是否通过“单一窗口”提交备案材料。"] },
   art3SubmissionEligible⟩

@[legal_auxiliary "第3条第2款进口药品备案办理结果分类"]
inductive FilingDisposition where
  | completedSameDay
  | rejectedWithNotice
  deriving DecidableEq, Repr

@[legal_auxiliary "第3条第2款备案办理结果及附随交换、告知、通知输出结构"]
structure FilingDecision where
  disposition : FilingDisposition
  exchangeToCustoms : Bool
  notifyEnterprise : Bool
  issueRejectionNotice : Bool
  deriving DecidableEq, Repr

@[legal_auxiliary "第3条第2款“当日办结”的自然日截止日（收到材料之日同一公历日）"]
private def art3SameDayDeadline? (receivedDate : Ymd) : Option Ymd :=
  if receivedDate.valid then some receivedDate else none

@[legal_model] def art3FilingDecision? (departed materialsConform : FactStatus)
    (receivedDate decisionDate : Ymd) (rejectionNoticeIssued : FactStatus) :
    Option FilingDecision :=
  if departed ≠ .established then none
  else if !receivedDate.valid || !decisionDate.valid || decisionDate.lt receivedDate then none
  else match materialsConform with
  | .established =>
      match art3SameDayDeadline? receivedDate with
      | some deadline =>
          if decisionDate.le deadline then
            some { disposition := .completedSameDay
                   exchangeToCustoms := true
                   notifyEnterprise := true
                   issueRejectionNotice := false }
          else none
      | none => none
  | .negated =>
      if rejectionNoticeIssued = .established then
        some { disposition := .rejectedWithNotice
               exchangeToCustoms := false
               notifyEnterprise := true
               issueRejectionNotice := true }
      else none
  | .undetermined => none

@[legal_model] def art3FilingDecisionModel :
    LegalModel (FactStatus → FactStatus → Ymd → Ymd → FactStatus → Option FilingDecision) :=
  ⟨{ source := ⟨drugImportProvision 3 "2",
       "口岸所在地药品监督管理部门收到进口药品备案申请材料后，经审查认为进口药品企业提交的材料符合备案要求的，于当日办结进口备案的相关手续，并将备案电子信息交换至海关，同时告知进口药品企业备案结果。不予进口备案的，由口岸所在地药品监督管理部门按照规定发放《药品不予进口备案通知书》。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨drugImportProvision 3 "1",
          "进口药品启运后， 进口药品的企业即可通过中国国际贸易“单一窗口”提交进口药品备案所需材料。"⟩,
         .relatedProvision, "第1款规定启运后方可提交，作为第2款收到申请材料的前提。"⟩]
     conclusion := "材料符合备案要求的，须于收到材料当日办结、交换备案电子信息至海关并告知企业（仅该准予备案分支在办结晚于当日时返回 none）；不符合的，须发放《药品不予进口备案通知书》（第3条第2款未对不予备案分支设定当日办结时限，且不向海关交换备案电子信息）；日期无效、办结早于收到日、未启运、材料是否合规未决或应发通知未发时返回 none。"
     scopeNote := "“当日”按自然日同一公历日建模，不折算工作日；不判断审查裁量实质。"
     assumptions := ["办结日不早于收到申请材料日；日期须为有效公历日。"]
     externalFacts := ["是否已启运；审查认定材料是否符合备案要求；收到材料日与办结日；不予备案通知是否发放。"] },
   art3FilingDecision?⟩

theorem art3_submission_boundary (v : FactStatus) :
    art3SubmissionEligible .established .established = .established ∧
    art3SubmissionEligible .negated v = .negated ∧
    art3SubmissionEligible .undetermined .established = .undetermined := by
  cases v <;> decide

theorem art3_completed_same_day_iff
    (departed : FactStatus) (receivedDate decisionDate : Ymd) (rejectionNoticeIssued : FactStatus) :
    art3FilingDecision? departed .established receivedDate decisionDate rejectionNoticeIssued =
      some { disposition := .completedSameDay
             exchangeToCustoms := true
             notifyEnterprise := true
             issueRejectionNotice := false } ↔
      departed = .established ∧ receivedDate.valid = true ∧ decisionDate = receivedDate := by
  have hEq : decisionDate.lt receivedDate = false ∧ decisionDate.le receivedDate = true ↔
      decisionDate = receivedDate := by
    cases receivedDate with | mk ry rm rd =>
    cases decisionDate with | mk dy dm dd =>
    simp [CnLaw.TimePeriod.Ymd.lt, CnLaw.TimePeriod.Ymd.le]
    omega
  constructor
  · intro h
    by_cases hDep : departed = .established
    · by_cases hInv : receivedDate.valid = true ∧ decisionDate.valid = true ∧
          decisionDate.lt receivedDate = false
      · cases hLe : decisionDate.le receivedDate with
        | true => exact ⟨hDep, hInv.1, hEq.mp ⟨hInv.2.2, hLe⟩⟩
        | false =>
          simp [art3FilingDecision?, art3SameDayDeadline?, hDep, hInv.1, hInv.2.1, hInv.2.2,
            hLe] at h
      · simp [art3FilingDecision?, hDep] at h
        by_cases hr : receivedDate.valid = true <;>
          by_cases hd : decisionDate.valid = true <;>
          by_cases hl : decisionDate.lt receivedDate = false <;>
          simp_all
    · simp [art3FilingDecision?, hDep] at h
  · rintro ⟨hDep, hVal, rfl⟩
    have hCmp := hEq.mpr rfl
    simp [art3FilingDecision?, art3SameDayDeadline?, hDep, hVal, hCmp.1, hCmp.2]

theorem art3_rejected_with_notice_iff
    (departed : FactStatus) (receivedDate decisionDate : Ymd) (rejectionNoticeIssued : FactStatus) :
    art3FilingDecision? departed .negated receivedDate decisionDate rejectionNoticeIssued =
      some { disposition := .rejectedWithNotice
             exchangeToCustoms := false
             notifyEnterprise := true
             issueRejectionNotice := true } ↔
      departed = .established ∧ receivedDate.valid = true ∧ decisionDate.valid = true ∧
        decisionDate.lt receivedDate = false ∧ rejectionNoticeIssued = .established := by
  constructor
  · intro h
    by_cases hDep : departed = .established
    · by_cases hr : receivedDate.valid = true
      · by_cases hd : decisionDate.valid = true
        · by_cases hl : decisionDate.lt receivedDate = false
          · by_cases hNot : rejectionNoticeIssued = .established
            · exact ⟨hDep, hr, hd, hl, hNot⟩
            · simp [art3FilingDecision?, hDep, hr, hd, hl, hNot] at h
          · simp [art3FilingDecision?, hDep, hr, hd, hl] at h
        · simp [art3FilingDecision?, hDep, hr, hd] at h
      · simp [art3FilingDecision?, hDep, hr] at h
    · simp [art3FilingDecision?, hDep] at h
  · rintro ⟨hDep, hr, hd, hl, hNot⟩
    simp [art3FilingDecision?, hDep, hr, hd, hl, hNot]

theorem art3_filing_decision_exact
    (departed materialsConform : FactStatus) (receivedDate decisionDate : Ymd)
    (rejectionNoticeIssued : FactStatus) :
    art3FilingDecision? departed materialsConform receivedDate decisionDate rejectionNoticeIssued =
      if departed ≠ .established || !receivedDate.valid || !decisionDate.valid ||
          decisionDate.lt receivedDate then none
      else match materialsConform with
      | .established =>
          if decisionDate = receivedDate then
            some { disposition := .completedSameDay
                   exchangeToCustoms := true
                   notifyEnterprise := true
                   issueRejectionNotice := false }
          else none
      | .negated =>
          if rejectionNoticeIssued = .established then
            some { disposition := .rejectedWithNotice
                   exchangeToCustoms := false
                   notifyEnterprise := true
                   issueRejectionNotice := true }
          else none
      | .undetermined => none := by
  by_cases hDep : departed = .established
  · by_cases hr : receivedDate.valid = true
    · by_cases hd : decisionDate.valid = true
      · by_cases hl : decisionDate.lt receivedDate = false
        · cases materialsConform with
          | established =>
            have hEq : decisionDate.le receivedDate = true ↔ decisionDate = receivedDate := by
              cases receivedDate with | mk ry rm rd =>
              cases decisionDate with | mk dy dm dd =>
              simp [CnLaw.TimePeriod.Ymd.lt, CnLaw.TimePeriod.Ymd.le] at hl ⊢
              omega
            by_cases hSame : decisionDate = receivedDate
            · have hLe : decisionDate.le receivedDate = true := hEq.mpr hSame
              simp [art3FilingDecision?, art3SameDayDeadline?, hDep, hr, hd, hl, hLe]
              simp [hSame]
            · have hNotLe : decisionDate.le receivedDate = false := by
                cases hLe : decisionDate.le receivedDate with
                | true => exact False.elim (hSame (hEq.mp hLe))
                | false => rfl
              simp [art3FilingDecision?, art3SameDayDeadline?, hDep, hr, hd, hl, hSame, hNotLe]
          | negated =>
            by_cases hNot : rejectionNoticeIssued = .established <;>
              simp [art3FilingDecision?, hDep, hr, hd, hl, hNot]
          | undetermined =>
            simp [art3FilingDecision?, hDep, hr, hd, hl]
        · simp [art3FilingDecision?, hDep, hr, hd, hl]
      · simp [art3FilingDecision?, hDep, hr, hd]
    · simp [art3FilingDecision?, hDep, hr]
  · simp [art3FilingDecision?, hDep]

theorem art3_same_day_completion_boundary :
    art3FilingDecision? .established .established ⟨2022, 12, 1⟩ ⟨2022, 12, 1⟩ .negated =
      some { disposition := .completedSameDay, exchangeToCustoms := true,
             notifyEnterprise := true, issueRejectionNotice := false } ∧
    art3FilingDecision? .established .established ⟨2022, 12, 1⟩ ⟨2022, 12, 2⟩ .negated = none ∧
    art3FilingDecision? .established .established ⟨2024, 2, 29⟩ ⟨2024, 2, 29⟩ .negated =
      some { disposition := .completedSameDay, exchangeToCustoms := true,
             notifyEnterprise := true, issueRejectionNotice := false } ∧
    art3FilingDecision? .established .established ⟨2024, 2, 29⟩ ⟨2024, 3, 1⟩ .negated = none ∧
    art3FilingDecision? .established .established ⟨2023, 2, 29⟩ ⟨2023, 2, 29⟩ .negated = none ∧
    art3FilingDecision? .established .negated ⟨2022, 12, 1⟩ ⟨2022, 12, 1⟩ .established =
      some { disposition := .rejectedWithNotice, exchangeToCustoms := false,
             notifyEnterprise := true, issueRejectionNotice := true } ∧
    art3FilingDecision? .established .negated ⟨2024, 2, 29⟩ ⟨2024, 2, 29⟩ .established =
      some { disposition := .rejectedWithNotice, exchangeToCustoms := false,
             notifyEnterprise := true, issueRejectionNotice := true } ∧
    art3FilingDecision? .established .negated ⟨2024, 2, 29⟩ ⟨2024, 3, 1⟩ .established =
      some { disposition := .rejectedWithNotice, exchangeToCustoms := false,
             notifyEnterprise := true, issueRejectionNotice := true } ∧
    art3FilingDecision? .established .negated ⟨2024, 2, 29⟩ ⟨2024, 2, 29⟩ .undetermined = none ∧
    art3FilingDecision? .established .negated ⟨2022, 12, 1⟩ ⟨2022, 12, 1⟩ .negated = none ∧
    art3FilingDecision? .negated .established ⟨2022, 12, 1⟩ ⟨2022, 12, 1⟩ .negated = none := by
  decide

theorem art3_pending_or_undetermined_none :
    art3FilingDecision? .undetermined .established ⟨2022, 12, 1⟩ ⟨2022, 12, 1⟩ .established = none ∧
    art3FilingDecision? .established .undetermined ⟨2022, 12, 1⟩ ⟨2022, 12, 1⟩ .established = none := by
  decide

/-! ## 四、第4—5条：海关报关验放与免费通关凭证 -/

@[legal_auxiliary "第4条准予备案后海关报关验放义务输出结构"]
structure CustomsDeclarationDuty where
  fileWithCustoms : Bool
  customsReleaseRequired : Bool
  deriving DecidableEq, Repr

@[legal_model] def art4CustomsDuty (filingApproved : FactStatus) : Option CustomsDeclarationDuty :=
  match filingApproved with
  | .established => some { fileWithCustoms := true, customsReleaseRequired := true }
  | _ => none

@[legal_model] def art4CustomsDutyModel : LegalModel (FactStatus → Option CustomsDeclarationDuty) :=
  ⟨{ source := ⟨drugImportProvision 4 "1",
       "准予备案的进口药品企业应当依法向海关办理报关验放手续。"⟩
     methods := [.literal]
     conclusion := "准予备案的进口药品企业应当依法向海关办理报关验放手续；备案是否准予未决或否定时返回 none。"
     scopeNote := "仅核第4条报关验放义务，不替代海关对申报单证、归类估价及检验检疫的实质审核。"
     externalFacts := ["进口备案是否准予。"] },
   art4CustomsDuty⟩

@[legal_auxiliary "第5条免费提供进口药品通关凭证结果输出结构"]
structure ClearanceCertificateBenefit where
  provided : Bool
  freeOfCharge : Bool
  facilitatesDomesticCirculation : Bool
  deriving DecidableEq, Repr

@[legal_model] def art5CertificateBenefit? (requested feeCharged : Bool) :
    Option ClearanceCertificateBenefit :=
  if !requested then none
  else if feeCharged then none
  else some { provided := true, freeOfCharge := true, facilitatesDomesticCirculation := true }

@[legal_model] def art5CertificateBenefitModel :
    LegalModel (Bool → Bool → Option ClearanceCertificateBenefit) :=
  ⟨{ source := ⟨drugImportProvision 5 "1",
       "口岸所在地药品监督管理部门应当根据进口药品企业的需要，免费为企业提供进口药品通关凭证，以便利进口药品在境内其他地区流通销售。"⟩
     methods := [.literal]
     conclusion := "企业有需要时，口岸药品监督管理部门应当免费提供进口药品通关凭证，以便利进口药品在境内其他地区流通销售；企业不需要返回 none，收费则不符合“免费”要求返回 none。"
     scopeNote := "“需要”与否由企业申请等外部事实核定；通关凭证便利境内流通销售，不替代境内经营质量管理规范等义务。"
     externalFacts := ["进口药品企业是否提出需要；是否收取费用。"] },
   art5CertificateBenefit?⟩

theorem art4_customs_duty_boundary :
    art4CustomsDuty .established = some ⟨true, true⟩ ∧
    art4CustomsDuty .negated = none ∧
    art4CustomsDuty .undetermined = none := by
  decide

theorem art5_certificate_boundary :
    art5CertificateBenefit? true false = some ⟨true, true, true⟩ ∧
    art5CertificateBenefit? true true = none ∧
    art5CertificateBenefit? false false = none := by
  decide

/-! ## 五、第6—7条：信用监管、追溯与违法分轨处理 -/

@[legal_auxiliary "第6条流通使用环节监督管理、抽查检验与信用档案事实"]
structure Art6SupervisionFacts where
  circulationSupervision : FactStatus
  useSupervision : FactStatus
  samplingInspection : FactStatus
  creditFile : FactStatus
  recordsKept : FactStatus
  publicDisclosure : FactStatus
  timelyUpdate : FactStatus

@[legal_model] def art6SupervisionStatus (f : Art6SupervisionFacts) : FactStatus :=
  FactStatus.all [f.circulationSupervision, f.useSupervision, f.samplingInspection,
    f.creditFile, f.recordsKept, f.publicDisclosure, f.timelyUpdate]

@[legal_model] def art6SupervisionModel : LegalModel (Art6SupervisionFacts → FactStatus) :=
  ⟨{ source := ⟨drugImportProvision 6 "1",
       "县级以上人民政府药品监督管理部门应当加强对进口药品流通、使用环节的监督管理，依法进行抽查检验，建立进口药品的企业信用档案，记录日常监督检查结果、违法行为查处等情况，依法向社会公布并及时更新；对有不良信用记录的进口药品企业，增加监督检查频次，与相关部门依法实施联合惩戒。"⟩
     methods := [.literal, .systematic]
     conclusion := "流通与使用环节监管、抽查检验、信用档案建立、检查与查处记录、社会公布及及时更新七项均为第6条监管职责内容，全部成立方为合规；不良信用记录另行触发增加检查频次与联合惩戒。"
     scopeNote := "仅核监管职责结构与信用记录后果触发，不判断抽查检验结论的实体正确性。"
     externalFacts := ["流通、使用环节监管是否实施；是否依法抽查检验；信用档案建立、记录、公布、更新及不良信用记录事实。"] },
   art6SupervisionStatus⟩

@[legal_model] def art6BadCreditMeasures (badCreditRecord increasedFrequency jointPunishment : FactStatus) :
    FactStatus :=
  match badCreditRecord with
  | .established => increasedFrequency.and jointPunishment
  | .negated => .established
  | .undetermined => .undetermined

@[legal_model] def art6BadCreditModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨drugImportProvision 6 "1",
       "县级以上人民政府药品监督管理部门应当加强对进口药品流通、使用环节的监督管理，依法进行抽查检验，建立进口药品的企业信用档案，记录日常监督检查结果、违法行为查处等情况，依法向社会公布并及时更新；对有不良信用记录的进口药品企业，增加监督检查频次，与相关部门依法实施联合惩戒。"⟩
     methods := [.literal]
     conclusion := "存在不良信用记录时，增加监督检查频次与协同联合惩戒两项措施均须落实；无不良信用记录时不触发该两项措施；记录是否成立未决时待定。"
     scopeNote := "“相关部门”的具体范围与联合惩戒措施由其他规范确定。"
     externalFacts := ["是否存在不良信用记录；是否增加监督检查频次；是否依法实施联合惩戒。"] },
   art6BadCreditMeasures⟩

@[legal_auxiliary "第7条第1款信息化追溯、药物警戒、经营质量管理与质量安全可追溯事实"]
structure Art7EnterpriseFacts where
  traceabilitySystem : FactStatus
  pharmacovigilanceSystem : FactStatus
  gspCompliance : FactStatus
  qualitySafetyAndTraceable : FactStatus

@[legal_model] def art7EnterpriseCompliance (f : Art7EnterpriseFacts) : FactStatus :=
  FactStatus.all [f.traceabilitySystem, f.pharmacovigilanceSystem, f.gspCompliance,
    f.qualitySafetyAndTraceable]

@[legal_model] def art7EnterpriseModel : LegalModel (Art7EnterpriseFacts → FactStatus) :=
  ⟨{ source := ⟨drugImportProvision 7 "1",
       "进口药品的企业应当建立并实施进口药品信息化追溯、药物警戒等管理制度，遵守药品经营质量管理规范要求，保证进口药品质量安全和可追溯。"⟩
     methods := [.literal]
     conclusion := "建立并实施信息化追溯、药物警戒制度，遵守经营质量管理规范，保证药品质量安全与可追溯四项须同时成立；任一否定即不合规，未决则待定。"
     scopeNote := "“等管理制度”保留其他法定管理制度要求，本模型仅列明示四项。"
     externalFacts := ["信息化追溯制度是否建立并实施；药物警戒制度是否建立并实施；是否遵守经营质量管理规范；质量安全与可追溯是否得到保证。"] },
   art7EnterpriseCompliance⟩

@[legal_auxiliary "第7条第2款责任追究轨道分类"]
inductive EnforcementTrack where
  | drugAuthority
  | customsAuthority
  | criminalLiability
  deriving DecidableEq, Repr

@[legal_model] def art7EnforcementTracks : LegalModel (List EnforcementTrack) :=
  ⟨{ source := ⟨drugImportProvision 7 "2",
       "进口药品的企业违反药品管理、海关监管等法律法规规定的，由药品监督管理、海关等部门分别依法处理；构成犯罪的，依法追究刑事责任。"⟩
     methods := [.literal]
     conclusion := "第7条第2款区分药品监督管理处理、海关处理两条行政轨道，并明确构成犯罪时追究刑事责任。"
     scopeNote := "仅列明示责任轨道，不设定具体处罚种类、幅度或管辖分工。" },
   [.drugAuthority, .customsAuthority, .criminalLiability]⟩

@[legal_model] def art7EnforcementTracksMapping :
    LegalModel.EnumerationMapping art7EnforcementTracks :=
  { entries :=
      [("药品监督管理", [.drugAuthority]),
       ("海关等部门", [.customsAuthority]),
       ("追究刑事责任", [.criminalLiability])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_auxiliary "第7条第2款分轨处理与刑事责任衔接结果结构"]
structure Art7Enforcement where
  drugAuthorityHandling : FactStatus
  customsHandling : FactStatus
  criminalLiability : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art7Enforcement (drugViolation customsViolation crime : FactStatus) :
    Art7Enforcement :=
  { drugAuthorityHandling := drugViolation
    customsHandling := customsViolation
    criminalLiability := crime }

@[legal_model] def art7EnforcementModel :
    LegalModel (FactStatus → FactStatus → FactStatus → Art7Enforcement) :=
  ⟨{ source := ⟨drugImportProvision 7 "2",
       "进口药品的企业违反药品管理、海关监管等法律法规规定的，由药品监督管理、海关等部门分别依法处理；构成犯罪的，依法追究刑事责任。"⟩
     methods := [.literal, .systematic]
     conclusion := "违反药品管理法规由药品监督管理部门处理，违反海关监管法规由海关处理，构成犯罪时追究刑事责任；三项分别核定，不相互替代。"
     scopeNote := "具体罚则与刑事罪名依《药品管理法》《海关法》《刑法》等另行适用；未查明的事实保持未定。"
     externalFacts := ["是否违反药品管理法律法规；是否违反海关监管法律法规；是否构成犯罪。"] },
   art7Enforcement⟩

theorem art6_supervision_iff (f : Art6SupervisionFacts) :
    art6SupervisionStatus f = .established ↔
      f.circulationSupervision = .established ∧ f.useSupervision = .established ∧
      f.samplingInspection = .established ∧ f.creditFile = .established ∧
      f.recordsKept = .established ∧ f.publicDisclosure = .established ∧
      f.timelyUpdate = .established := by
  simp [art6SupervisionStatus, FactStatus.all, FactStatus.and_eq_established_iff]

theorem art6_bad_credit_boundary (i j : FactStatus) :
    art6BadCreditMeasures .established i j = i.and j ∧
    art6BadCreditMeasures .negated i j = .established ∧
    art6BadCreditMeasures .undetermined i j = .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

theorem art7_enterprise_iff (f : Art7EnterpriseFacts) :
    art7EnterpriseCompliance f = .established ↔
      f.traceabilitySystem = .established ∧ f.pharmacovigilanceSystem = .established ∧
      f.gspCompliance = .established ∧ f.qualitySafetyAndTraceable = .established := by
  simp [art7EnterpriseCompliance, FactStatus.all, FactStatus.and_eq_established_iff]

theorem art7_enforcement_boundary (a b c : FactStatus) :
    (art7Enforcement a b c).drugAuthorityHandling = a ∧
    (art7Enforcement a b c).customsHandling = b ∧
    (art7Enforcement a b c).criminalLiability = c := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 六、法条级点对点上位法桥接定理 -/

/-- 桥接定理1（第2条、第5条 ↔ 《药品管理法》第33条、第76条）：
第2条免除《进口药品通关单》及海关验核，不减损《药品管理法》第33条上市放行规程审核、质量受权人签字及符合国家药品标准要求；
第5条提供通关凭证便利境内其他地区流通销售，亦不改变第76条医疗机构配制制剂凭处方在本单位使用、不得在市场销售的限制。 -/
theorem art2_art5_market_access_bridge (p r s c : FactStatus) :
    ((CnLaw.Semantics.DrugAdministration.MarketAccess.releaseCheck.expected p r s c).1 = .established ↔
      p = .established ∧ r = .established ∧ s = .established ∧ c = .established) ∧
    ((CnLaw.Semantics.DrugAdministration.MarketAccess.preparation.expected p r s c).1 = .established ↔
      p = .established ∧ r = .established ∧ s = .established) ∧
    art2Facilitation? .established .established .established (fun _ => .negated) =
      some ⟨true, false, false⟩ ∧
    art5CertificateBenefit? true false = some ⟨true, true, true⟩ := by
  exact ⟨CnLaw.Semantics.DrugAdministration.MarketAccess.release_iff p r s c,
    CnLaw.Semantics.DrugAdministration.MarketAccess.local_iff p r s c, by decide, by decide⟩

/-- 桥接定理2（第2条第2款、第6条 ↔ 《药品管理法》第121条）：
对假药、劣药的处罚决定，第121条全称触发载明质量检验结论义务；限缩候选解释另要求依法需要并已实际检验。
疫苗等被第2条第2款排除而须进口检验的药品，在检验事实成立时两读均触发载明义务；非法进口或需检验而未实际检验时，两读分歧仍由第121条候选解释模型显式保留。 -/
theorem art2_art6_inspection_conclusion_bridge
    (d : CnLaw.Semantics.DrugAdministrationInspection.Decision121) :
    (CnLaw.Semantics.DrugAdministrationInspection.duty121 d = .established ↔
      d.fakeOrSubstandard = .established ∧ d.penaltyDecision = .established) ∧
    (CnLaw.Semantics.DrugAdministrationInspection.narrowDuty121 d = .established ↔
      d.fakeOrSubstandard = .established ∧ d.penaltyDecision = .established ∧
      d.inspectionRequired = .established ∧ d.inspectionPerformed = .established) ∧
    art2ScopeStatus .established .established
      (fun k => if k = .vaccine then .established else .negated) = .negated ∧
    art6BadCreditMeasures .established .established .established = .established := by
  exact ⟨CnLaw.Semantics.DrugAdministrationInspection.duty121_iff d,
    CnLaw.Semantics.DrugAdministrationInspection.narrowDuty121_iff d, by decide, rfl⟩

/-- 桥接定理3（第4条、第7条 ↔ 《海关法》第24、28、37条）：
准予备案后仍须依法向海关办理报关验放，进口申报十四日内（含第十四日）不征滞报金、第十五日起触发第24条第3款滞报金条件；
海关查验时报关企业到场义务及海关径行开验等权限依第28条处理；海关监管货物未经许可不得开拆，违反海关监管的依第7条第2款由海关处理。 -/
theorem art4_art7_customs_clearance_bridge :
    art4CustomsDuty .established = some ⟨true, true⟩ ∧
    CnLaw.Semantics.Customs.Clearance.importLate.expected 14 = .negated ∧
    CnLaw.Semantics.Customs.Clearance.importLate.expected 15 = .established ∧
    CnLaw.Semantics.Customs.Clearance.inspection.expected .established .established
      (fun _ => .negated) .openGoods = (.established, .negated) ∧
    CnLaw.Semantics.Customs.Clearance.prohibited.expected .unpack .established .negated .negated =
      .established ∧
    (art7Enforcement .established .established .established).criminalLiability = .established := by
  exact ⟨rfl, by decide, by decide, by decide, by decide, rfl⟩

/-- 桥接定理4（本规定作为海南自由贸易港法规 ↔ 《立法法》第84条第3款）：
本规定以《海南自由贸易港法》等法律为制定依据，并在海南自由贸易港范围内实施，满足第84条第3款海南自由贸易港法规特别授权有效性要件；
欠缺法律规定依据或超出海南自由贸易港范围实施时不成立，且不能以经济特区法规或浦东新区法规的授权决定替代。 -/
theorem hainan_ftp_drug_import_art84_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .negated, .established⟩ = .negated ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .negated⟩ = .negated ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    art2Facilitation? .established .established .established (fun _ => .negated) =
      some ⟨true, false, false⟩ := by
  exact ⟨rfl, rfl, rfl, rfl, by decide⟩

/-- 桥接定理5（《立法法》第84条三类特殊授权法规授权来源不可混用）：直接复用第84条授权基础互斥定理，
经济特区法规、浦东新区法规与海南自由贸易港法规各自法定授权来源缺失时均不成立。 -/
theorem art84_authorization_bases_not_interchangeable :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.specialEconomicZone, .negated, .established, .established, .established⟩ = .negated ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.pudongNewArea, .established, .negated, .established, .established⟩ = .negated ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated := by
  exact CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84_distinct_authorization_bases
    .established

end CnLaw.Semantics.Administrative.HainanFtp.DrugImportFacilitation
