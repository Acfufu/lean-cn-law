import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Procedural.Arbitration.ForeignReview
import CnLaw.Semantics.Procedural.Arbitration.TribunalAndRecusal
import CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation

/-!
# 《海南自由贸易港国际商事仲裁发展若干规定》临时仲裁变通边界、裁决形式与协议效力（第16–19、21条）

- **正式法名**：《海南自由贸易港国际商事仲裁发展若干规定》（海南自由贸易港法规，待全国目录补充登记键 `hainan_ftp_intl_arbitration_2024`）
- **法源版本**：2024年5月29日海南省第七届人民代表大会常务委员会第十一次会议通过并公布（海南省人民代表大会常务委员会公告第36号），自2024年7月1日起施行（第27条）
- **阅读导航**：
  1. 第16条：临时仲裁适用主体与连结因素三元矩阵（海南注册企业之间 / 海南注册企业与外国或港澳台企业之间 / 外国或港澳台企业之间且选择海南自由贸易港为仲裁地），纯内地非海南注册企业间等未列组合排除；
  2. 第17条第1款：当事人可约定仲裁员人数；未约定时人数可为三人或者一人，与《仲裁法》第42条三人或者一人组庭规则对照；
  3. 第19条：临时仲裁裁决形式以当事人或仲裁庭确认适用的仲裁规则优先，规则无规定或规定不明时适用书面、签名（多数签名有效但须说明缺漏理由）、理由（当事人协议不写除外）、日期与仲裁地、送达等兜底要件；不能形成多数意见时按首席仲裁员意见作出；
  4. 第21条：机构仲裁协议须具有选定仲裁机构的内容，临时仲裁程序不需要选定仲裁机构；一方在仲裁中主张有仲裁协议而其他当事人不予否认的，视为存在仲裁协议。

## 模型边界
- 企业注册地、是否属于外国或香港特别行政区、澳门特别行政区、台湾地区企业，以及仲裁地是否选定为海南自由贸易港，均属外部查明事实。
- 临时仲裁对《仲裁法》的变通以第16条主体连结范围和第21条第1款免选机构为边界，不豁免仲裁协议其他法定要件，亦不改变仲裁地司法审查管辖。
- 本模型不替代对仲裁协议效力其他事由、仲裁员指定程序、仲裁规则适用争议及个案司法审查的实质认定。
-/

namespace CnLaw.Semantics.Procedural.HainanFtp.IntlCommercialArbitration

open CnLaw CnLaw.LawSource

/-! ## 一、法源定位辅助 -/

@[legal_auxiliary "地方性法规《海南自由贸易港国际商事仲裁发展若干规定》（2024-07-01施行）标准待登记法源构造辅助"]
private def hainanProvision (article : Nat) (paragraph : String) : Provision :=
  ⟨.pending "hainan_ftp_intl_arbitration_2024" "海南自由贸易港国际商事仲裁发展若干规定",
   "2024-07-01", .ordinary article, paragraph⟩

/-! ## 二、第16条：临时仲裁适用主体与连结因素三元矩阵 -/

/-- 企业注册地及涉外属性类别。 -/
@[legal_auxiliary "第16条临时仲裁适用主体的外部登记地与涉外属性输入分类，非有限法条枚举"] inductive PartyCategory where
  | hainanRegistered
  | mainlandOther
  | foreignOrHmt
  deriving DecidableEq, Repr

/-- 第16条明列的临时仲裁适用场景。 -/
@[legal_model, legal_non_action] inductive Art16Linkage where
  | hainanInner
  | hainanForeign
  | foreignWithHainanSeat
  deriving DecidableEq, Repr

@[legal_model] def art16Linkages : List Art16Linkage :=
  [.hainanInner, .hainanForeign, .foreignWithHainanSeat]

@[legal_model] def art16LinkagesBinding : LegalModel (List Art16Linkage) :=
  ⟨{ source := ⟨hainanProvision 16 "1",
       "在海南自由贸易港注册的企业之间，海南自由贸易港注册的企业与外国或者香港特别行政区、澳门特别行政区、台湾地区的企业之间的商事纠纷，可以在海南自由贸易港进行临时仲裁。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 16 "2",
          "外国或者香港特别行政区、澳门特别行政区、台湾地区的企业之间的商事纠纷，选择海南自由贸易港为仲裁地的，可以适用前款规定。"⟩,
         .relatedProvision, "第16条第2款将境外企业间纠纷限于选择海南自由贸易港为仲裁地时适用临时仲裁。"⟩]
     conclusion := "第16条以主体注册地及涉外属性结合仲裁地选择，构成临时仲裁适用的三元连结矩阵。"
     scopeNote := "限于商事纠纷；纯内地企业之间（双方均非海南注册企业）及其他未列主体组合不在本条明文适用范围。"
     externalFacts := ["当事人企业注册地及涉外属性；是否选择海南自由贸易港为仲裁地。"] },
   art16Linkages⟩

@[legal_model] def art16LinkagesMapping :
    LegalModel.EnumerationMapping art16LinkagesBinding :=
  { entries :=
      [("注册的企业之间", [.hainanInner]),
       ("与外国或者香港", [.hainanForeign]),
       ("自由贸易港为仲裁地", [.foreignWithHainanSeat])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

/-- 第16条临时仲裁适用范围判定：
- 海南注册企业之间：可以在海南自由贸易港临时仲裁；
- 海南注册企业与外国或港澳台企业之间：可以；
- 外国或港澳台企业之间：仅在选择海南自由贸易港为仲裁地时为 `some true`，否则不适用；
- 其他组合（含纯内地企业之间、内地企业与境外企业之间而未在海南注册）：不适用 `none`。 -/
@[legal_model] def temporaryArbitrationPermitted?
    (first second : PartyCategory) (hainanSeatChosen : Bool) : Option Bool :=
  match first, second with
  | .hainanRegistered, .hainanRegistered => some true
  | .hainanRegistered, .foreignOrHmt => some true
  | .foreignOrHmt, .hainanRegistered => some true
  | .foreignOrHmt, .foreignOrHmt =>
      if hainanSeatChosen then some true else none
  | _, _ => none

@[legal_model] def temporaryArbitrationPermittedModel :
    LegalModel (PartyCategory → PartyCategory → Bool → Option Bool) :=
  ⟨{ source := art16LinkagesBinding.reading.source
     methods := [.literal, .systematic]
     supporting := art16LinkagesBinding.reading.supporting
     conclusion := "海南注册企业参与的所列两类组合当然可在海南自由贸易港临时仲裁；境外企业间组合以选择海南自由贸易港为仲裁地为条件；纯内地非海南注册企业之间及其他未列组合返回 none。"
     scopeNote := "主体是否属于“在海南自由贸易港注册的企业”及是否属于外国或港澳台企业，须依企业登记与涉外认定事实查明。"
     assumptions := ["同一商事纠纷，仲裁地为海南自由贸易港是第16条第2款适用的连结条件。"]
     externalFacts := ["当事人注册地；当事人涉外属性；是否选择海南自由贸易港为仲裁地。"] },
   temporaryArbitrationPermitted?⟩

theorem art16_hainan_pair_permitted (seat : Bool) :
    temporaryArbitrationPermitted? .hainanRegistered .hainanRegistered seat = some true := by
  rfl

theorem art16_hainan_foreign_pair_permitted (seat : Bool) :
    temporaryArbitrationPermitted? .hainanRegistered .foreignOrHmt seat = some true ∧
    temporaryArbitrationPermitted? .foreignOrHmt .hainanRegistered seat = some true := by
  exact ⟨rfl, rfl⟩

theorem art16_foreign_pair_requires_hainan_seat :
    temporaryArbitrationPermitted? .foreignOrHmt .foreignOrHmt true = some true ∧
    temporaryArbitrationPermitted? .foreignOrHmt .foreignOrHmt false = none := by
  exact ⟨rfl, rfl⟩

theorem art16_mainland_non_hainan_excluded :
    temporaryArbitrationPermitted? .mainlandOther .mainlandOther true = none ∧
    temporaryArbitrationPermitted? .mainlandOther .hainanRegistered true = none ∧
    temporaryArbitrationPermitted? .mainlandOther .foreignOrHmt true = none := by
  exact ⟨rfl, rfl, rfl⟩

/-! ## 三、第17条第1款：临时仲裁庭人数约定与默认三人或一人 -/

/-- 第17条第1款临时仲裁庭人数模型：
- 当事人已约定人数的，按约定人数（须为正整数）；
- 未约定人数的，法定备选为三人或者一人；
- 其他默认人数返回 `none`。 -/
@[legal_model] def temporaryTribunalSize? (agreedCount : Option Nat) (defaultChoice : Nat) :
    Option Nat :=
  match agreedCount with
  | some n => if 0 < n then some n else none
  | none => if defaultChoice = 1 ∨ defaultChoice = 3 then some defaultChoice else none

@[legal_model] def temporaryTribunalSizeModel :
    LegalModel (Option Nat → Nat → Option Nat) :=
  ⟨{ source := ⟨hainanProvision 17 "1",
       "当事人约定临时仲裁的，可以约定仲裁员的人数；没有约定人数的，仲裁员人数可以为三人或者一人。"⟩
     methods := [.literal, .systematic]
     conclusion := "有约定时从其约定人数（正整数）；无约定时法定选择限于三人或一人，二人等其他人数不属默认备选。"
     scopeNote := "仅核对人数配置；仲裁员指定程序、首席仲裁员产生及回避规则不在本函数范围。"
     assumptions := ["当事人已约定人数时，约定人数须为正整数方为有效配置。"]
     externalFacts := ["当事人是否约定仲裁员人数及约定人数；未约定时是否选择一人或三人庭。"] },
   temporaryTribunalSize?⟩

theorem art17_default_size_one_or_three :
    temporaryTribunalSize? none 1 = some 1 ∧
    temporaryTribunalSize? none 3 = some 3 ∧
    temporaryTribunalSize? none 2 = none := by
  decide

theorem art17_agreed_size_preserved :
    temporaryTribunalSize? (some 5) 1 = some 5 ∧
    temporaryTribunalSize? (some 2) 1 = some 2 ∧
    temporaryTribunalSize? (some 0) 1 = none := by
  decide

/-! ## 四、第19条：临时仲裁裁决形式要件与多数决／首席决 -/

/-- 第19条裁决形式要件输入事实包。 -/
@[legal_auxiliary "第19条仲裁裁决形式、理由与送达要件的结构化事实输入"]
structure AwardFormFacts where
  rulesPrescribeForm : Bool
  rulesCompliant : Bool
  writtenForm : Bool
  allSigned : Bool
  majorityOfAllSigned : Bool
  missingSignatureReason : Bool
  reasonsStated : Bool
  partiesAgreedNoReasons : Bool
  dateAndSeatStated : Bool
  servedToParties : Bool
  deriving DecidableEq, Repr

/-- 第19条裁决形式合规判定：
- 第1款：规则有形式规定的，按规则执行（合规性由外部规则核定）；
- 第2款兜底：书面作出；全体签名或全体成员多数签名且说明缺漏签名理由；说明理由（当事人协议不写除外）；
- 第3款：写明裁决日期和仲裁地；
- 第4款：经签名的裁决书送达各方当事人各一份。 -/
@[legal_model] def awardFormCompliant (f : AwardFormFacts) : Bool :=
  if f.rulesPrescribeForm then f.rulesCompliant
  else
    f.writtenForm &&
    (f.allSigned || (f.majorityOfAllSigned && f.missingSignatureReason)) &&
    (f.reasonsStated || f.partiesAgreedNoReasons) &&
    f.dateAndSeatStated && f.servedToParties

@[legal_model] def awardFormCompliantModel : LegalModel (AwardFormFacts → Bool) :=
  ⟨{ source := ⟨hainanProvision 19 "2",
       "适用的仲裁规则对仲裁裁决形式没有规定或者规定不明的，仲裁裁决应当以书面形式作出，并应当由仲裁员签名。在有一名以上仲裁员的仲裁程序中，由仲裁庭全体成员的多数签名有效，但需要说明缺漏签名的理由。仲裁裁决应当说明其所依据的理由；当事人协议不愿写明裁决理由的，可以不写。"⟩
     methods := [.literal, .systematic]
     supporting :=
       [⟨⟨hainanProvision 19 "1",
          "临时仲裁当事人或者仲裁庭确认适用的仲裁规则对仲裁裁决形式有规定的，按照仲裁规则执行。"⟩,
         .relatedProvision, "第19条第1款确立仲裁规则形式规定的优先适用。"⟩,
        ⟨⟨hainanProvision 19 "3",
          "裁决书应当写明裁决日期和仲裁地。"⟩,
         .relatedProvision, "第19条第3款要求记载裁决日期与仲裁地。"⟩,
        ⟨⟨hainanProvision 19 "4",
          "裁决作出后，经仲裁员签名的裁决书应当送达各方当事人各一份。"⟩,
         .relatedProvision, "第19条第4款要求签署裁决书送达各方当事人。"⟩]
     conclusion := "规则对裁决形式有规定时优先按规则执行；规则无规定或规定不明时，须满足书面、有效签名、理由说明（协议不写除外）、日期与仲裁地记载及送达五项兜底要件。"
     scopeNote := "规则有规定时的实体合规性留待外部规则核定；本函数仅判断第19条第2至4款兜底要件是否齐备。"
     assumptions := ["有一名以上仲裁员的程序中，多数签名须以说明缺漏签名理由为补充要件。"]
     externalFacts := ["适用仲裁规则是否规定裁决形式及其合规性；是否书面作出、由全体或多数签名并说明缺漏理由、说明理由或协议不写、载明日期仲裁地、送达各方。"] },
   awardFormCompliant⟩

/-- 第19条第5款裁决作出依据：多数意见或不能形成多数时的首席仲裁员意见。 -/
@[legal_auxiliary "第19条第5款裁决作出依据输出分类，非有限法条枚举"] inductive AwardDecisionBasis where
  | majorityOpinion
  | chiefOpinionOnDeadlock
  deriving DecidableEq, Repr

@[legal_model] def awardDecisionBasis (majorityFormed : Bool) : AwardDecisionBasis :=
  if majorityFormed then .majorityOpinion else .chiefOpinionOnDeadlock

@[legal_model] def awardDecisionBasisModel : LegalModel (Bool → AwardDecisionBasis) :=
  ⟨{ source := ⟨hainanProvision 19 "5",
       "裁决应当按照多数仲裁员的意见作出，少数仲裁员的不同意见可以记入笔录。仲裁庭不能形成多数意见时，裁决应当按照首席仲裁员的意见作出。"⟩
     methods := [.literal]
     conclusion := "形成多数意见时按多数仲裁员意见作出；不能形成多数意见时按首席仲裁员意见作出，少数意见可记入笔录。"
     scopeNote := "仅刻画裁决依据来源；少数意见记入笔录属“可以”性程序记载，不在布尔要件中强制。"
     externalFacts := ["仲裁庭是否形成多数意见。"] },
   awardDecisionBasis⟩

theorem award_rules_priority (rulesCompliant : Bool) (written : Bool) :
    awardFormCompliant ⟨true, rulesCompliant, written, false, false, false, false, false,
      false, false⟩ = rulesCompliant := by
  simp [awardFormCompliant]

theorem award_default_form_boundaries :
    awardFormCompliant ⟨false, false, true, false, true, true, true, false, true, true⟩ = true ∧
    awardFormCompliant ⟨false, false, true, false, true, false, true, false, true, true⟩ = false ∧
    awardFormCompliant ⟨false, false, true, true, false, false, false, true, true, true⟩ = true ∧
    awardFormCompliant ⟨false, false, false, true, false, false, true, false, true, true⟩ = false := by
  decide

theorem award_no_majority_chief_decides :
    awardDecisionBasis true = .majorityOpinion ∧
    awardDecisionBasis false = .chiefOpinionOnDeadlock := by
  exact ⟨rfl, rfl⟩

/-! ## 五、第21条：机构仲裁与临时仲裁的协议内容要件及默示仲裁协议 -/

/-- 仲裁程序轨道：机构仲裁或临时仲裁。 -/
@[legal_model, legal_non_action] inductive ArbitrationTrack where
  | institutional
  | adHoc
  deriving DecidableEq, Repr

@[legal_model] def arbitrationTracks : List ArbitrationTrack := [.institutional, .adHoc]

@[legal_model] def arbitrationTracksBinding : LegalModel (List ArbitrationTrack) :=
  ⟨{ source := ⟨hainanProvision 21 "1",
       "当事人约定由仲裁机构仲裁的，仲裁协议应当具有选定仲裁机构的内容；当事人约定适用临时仲裁程序的，不需要选定仲裁机构。"⟩
     methods := [.literal, .systematic]
     conclusion := "第21条第1款对机构仲裁要求仲裁协议具有选定仲裁机构的内容，对临时仲裁明确免除该内容要件。"
     scopeNote := "仅比较选定仲裁机构这一内容要件，不改变仲裁协议其他法定成立与有效要件。"
     externalFacts := ["当事人约定适用机构仲裁程序还是临时仲裁程序。"] },
   arbitrationTracks⟩

@[legal_model] def arbitrationTracksMapping :
    LegalModel.EnumerationMapping arbitrationTracksBinding :=
  { entries :=
      [("选定仲裁机构", [.institutional]),
       ("不需要选定仲裁机构", [.adHoc])]
    termsPresent := by decide
    distinctTerms := by decide
    distinctValues := by decide
    complete := by decide }

@[legal_model] def requiresDesignatedInstitution : ArbitrationTrack → Bool
  | .institutional => true
  | .adHoc => false

/-- 仲裁协议在特定轨道下是否满足选定机构要求（其他要件另行查明）。 -/
@[legal_model] def clauseValidUnderTrack (track : ArbitrationTrack)
    (otherRequisitesMet designatedInstitutionPresent : Bool) : Bool :=
  otherRequisitesMet &&
    (!(requiresDesignatedInstitution track) || designatedInstitutionPresent)

@[legal_model] def clauseValidUnderTrackModel :
    LegalModel (ArbitrationTrack → Bool → Bool → Bool) :=
  ⟨{ source := arbitrationTracksBinding.reading.source
     methods := [.literal, .systematic]
     conclusion := "其他法定要件具备时，机构仲裁未选定仲裁机构即不满足协议内容要求；临时仲裁无须选定仲裁机构，缺此内容仍可通过。"
     scopeNote := "第21条第1款仅解决选定机构要件；临时仲裁协议仍须满足书面形式、请求仲裁意思及可仲裁性等其他要件。"
     externalFacts := ["仲裁协议其他法定要件是否具备；是否已选定仲裁机构。"] },
   clauseValidUnderTrack⟩

/-- 第21条第2款默示仲裁协议：一方在仲裁中主张有仲裁协议，其他当事人不予否认。 -/
@[legal_model] def deemedArbitrationAgreement
    (assertedByOneParty otherPartyDenied : Bool) : Bool :=
  assertedByOneParty && !otherPartyDenied

@[legal_model] def deemedArbitrationAgreementModel : LegalModel (Bool → Bool → Bool) :=
  ⟨{ source := ⟨hainanProvision 21 "2",
       "一方当事人在仲裁中主张有仲裁协议，其他当事人不予否认，视为当事人之间存在仲裁协议。"⟩
     methods := [.literal]
     conclusion := "一方在仲裁中主张存在仲裁协议且其他当事人不予否认的，视为存在仲裁协议；其他当事人否认或无人主张时不当然成立。"
     scopeNote := "以一方在仲裁程序中提出主张为前提，且以其他当事人未予否认为默示认定条件。"
     externalFacts := ["一方是否在仲裁中主张有仲裁协议；其他当事人是否不予否认。"] },
   deemedArbitrationAgreement⟩

theorem art21_track_institution_requirement :
    clauseValidUnderTrack .institutional true false = false ∧
    clauseValidUnderTrack .institutional true true = true ∧
    clauseValidUnderTrack .adHoc true false = true ∧
    clauseValidUnderTrack .adHoc false false = false := by
  decide

theorem art21_implied_agreement :
    deemedArbitrationAgreement true false = true ∧
    deemedArbitrationAgreement true true = false ∧
    deemedArbitrationAgreement false false = false := by
  decide

/-! ## 六、点对点上位法桥接定理（《仲裁法》第29条、第42条与《立法法》第84条第3款） -/

/-- 对照《仲裁法》第82条涉外自贸港特别仲裁路径样本：在海南自由贸易港注册的企业之间订立书面仲裁协议且约定中国仲裁地时，
按全国《仲裁法》第82条须具备“涉外因素”（`foreignElement = .established`）方成立特别路径，否则为 `.negated`。 -/
@[legal_auxiliary "对照《仲裁法》第82条涉外要件与海南第16条纯港内临时仲裁变通边界的比较样本构造"]
private def foreignReviewChoice (foreignElement : CnLaw.Organization.FactStatus) :
    CnLaw.Semantics.Arbitration.ForeignReview.Choice :=
  { foreignElement := foreignElement
    maritime := .negated
    first := fun z => if z = .hainan then .established else .negated
    second := fun z => if z = .hainan then .established else .negated
    clause := .established
    preDispute := .negated
    postDispute := .negated
    chinaSeat := .established
    qualifiedPanel := .established
    followsAgreedRules := .established }

/-- 点对点桥接定理 1（第21条第1款、第16条 ↔ 《仲裁法》第82条涉外特别路径与免选机构变通）：
在全国《仲裁法》第82条下，纯内资海南注册企业之间（无涉外因素）不满足涉外特别路径；
而在海南第16条第1款与第21条第1款下，海南注册企业之间亦可在无选定仲裁机构时适用临时仲裁，构成明确变通边界。 -/
theorem art21_adHoc_waiver_bridge :
    (CnLaw.Semantics.Arbitration.ForeignReview.options.expected (foreignReviewChoice .negated)).2 = .negated ∧
    (CnLaw.Semantics.Arbitration.ForeignReview.options.expected (foreignReviewChoice .established)).2 = .established ∧
    clauseValidUnderTrack .institutional true false = false ∧
    clauseValidUnderTrack .adHoc true false = true ∧
    temporaryArbitrationPermitted? .hainanRegistered .hainanRegistered true = some true ∧
    temporaryArbitrationPermitted? .hainanRegistered .foreignOrHmt true = some true := by
  decide

/-- 点对点桥接定理 2（第17条第1款 ↔ 《仲裁法》第42条仲裁庭人数）：
普通《仲裁法》下仲裁庭仅能由一人或三人组成（三人庭须设首席）；海南临时仲裁未约定人数时同样为三人或一人，
但当事人约定人数时优先尊重其约定（例如五人、二人），体现第17条第1款在人数约定上的变通。 -/
theorem art17_size_bridge :
    CnLaw.Semantics.Arbitration.TribunalAndRecusal.size.expected 1 .undetermined = .established ∧
    CnLaw.Semantics.Arbitration.TribunalAndRecusal.size.expected 3 .established = .established ∧
    CnLaw.Semantics.Arbitration.TribunalAndRecusal.size.expected 2 .established = .negated ∧
    temporaryTribunalSize? none 1 = some 1 ∧
    temporaryTribunalSize? none 3 = some 3 ∧
    temporaryTribunalSize? (some 5) 1 = some 5 := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 点对点桥接定理 3（《立法法》第84条第3款 ↔ 第16条临时仲裁主体连结边界）：
本规定作为海南自由贸易港法规，须依法律规定制定并限于海南自由贸易港范围内实施方满足特殊授权要件；
在此范围内，第16条仅向海南注册企业及选择海南自由贸易港为仲裁地的境外企业组合开放临时仲裁，纯内地非海南注册企业间仍不适用。 -/
theorem art84_hainan_ftp_local_legislation_bridge :
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .negated, .negated, .established, .established⟩ = .established ∧
    CnLaw.Semantics.Constitutional.LegislationLaw.LocalLegislation.art84SpecialAuthorizedRegValid.expected
      ⟨.hainanFreeTradePort, .established, .established, .negated, .established⟩ = .negated ∧
    temporaryArbitrationPermitted? .mainlandOther .mainlandOther true = none ∧
    clauseValidUnderTrack .adHoc true false = true := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-! ## 七、全称防变异充要刻画（第16、17、19、21条核心入口） -/

theorem art16_temp_arb_permitted_exact
    (first second : PartyCategory) (hainanSeat : Bool) :
    temporaryArbitrationPermitted? first second hainanSeat =
      match first, second with
      | .hainanRegistered, .hainanRegistered => some true
      | .hainanRegistered, .foreignOrHmt => some true
      | .foreignOrHmt, .hainanRegistered => some true
      | .foreignOrHmt, .foreignOrHmt => if hainanSeat then some true else none
      | _, _ => none := by
  cases first <;> cases second <;> cases hainanSeat <;> rfl

theorem art17_temp_tribunal_size_exact (agreed : Option Nat) (defChoice : Nat) :
    temporaryTribunalSize? agreed defChoice =
      match agreed with
      | some n => if 0 < n then some n else none
      | none => if defChoice = 1 ∨ defChoice = 3 then some defChoice else none := by
  cases agreed <;> rfl

theorem art19_award_form_compliant_iff (f : AwardFormFacts) :
    awardFormCompliant f = true ↔
      if f.rulesPrescribeForm then f.rulesCompliant = true
      else
        f.writtenForm = true ∧
        (f.allSigned = true ∨ (f.majorityOfAllSigned = true ∧ f.missingSignatureReason = true)) ∧
        (f.reasonsStated = true ∨ f.partiesAgreedNoReasons = true) ∧
        f.dateAndSeatStated = true ∧ f.servedToParties = true := by
  cases f with | mk rp rc wf as ms mr rs pa ds sv =>
  cases rp <;> simp [awardFormCompliant, Bool.and_eq_true, Bool.or_eq_true, and_assoc]

theorem art19_decision_basis_exact (maj : Bool) :
    awardDecisionBasis maj = if maj then .majorityOpinion else .chiefOpinionOnDeadlock := by
  cases maj <;> rfl

theorem art21_clause_valid_iff (track : ArbitrationTrack) (other desig : Bool) :
    clauseValidUnderTrack track other desig = true ↔
      other = true ∧ (track = .adHoc ∨ desig = true) := by
  cases track <;> cases other <;> cases desig <;>
    simp [clauseValidUnderTrack, requiresDesignatedInstitution]

theorem art21_deemed_agreement_iff (asserted denied : Bool) :
    deemedArbitrationAgreement asserted denied = true ↔
      asserted = true ∧ denied = false := by
  cases asserted <;> cases denied <;> simp [deemedArbitrationAgreement]

end CnLaw.Semantics.Procedural.HainanFtp.IntlCommercialArbitration