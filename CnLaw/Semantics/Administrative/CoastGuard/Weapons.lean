import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国海警法》第六章（2021-02-01 施行）
全国人大常委会公报 https://wb.flk.npc.gov.cn/flfg/PDF/93b84b8fd97340bf86392e9d320131c3.pdf
国家行政法规库 https://xzfg.moj.gov.cn/front/law/detail?LawID=456

第46至48条分查事由，第49条只处理警告例外，第50条核查必要限度判断与减损努力。
第51条按具体事项转致。valid 表示海警机构工作人员身份、本法适用和同一事件
证据一致均经确认。事实有成立、否定、未定三值。否定仅指所查条件不成立。
-/

namespace CnLaw.Semantics.Administrative.CoastGuard.Weapons
open CnLaw CnLaw.Organization
open FactStatus (and_eq_established_iff)

@[legal_auxiliary "未确认输入适用且一致时不输出个案结论"]
private def checked (valid result : FactStatus) : FactStatus :=
  if valid = .established then result else .undetermined

@[legal_auxiliary "三值确证的必要充分条件"]
private theorem verified (x y : FactStatus) :
    checked x y = .established ↔ x = .established ∧ y = .established := by
  cases x <;> cases y <;> decide

@[legal_auxiliary "三值析取的确证条件"]
private theorem either (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 迫停、强制驱离或拖离、履职受阻、其他现场制止需要。 -/
@[legal_model, legal_non_action] inductive EquipmentGround where
  | halt | removal | interference | other
  deriving DecidableEq

@[legal_model] def grounds46 : LegalModel (List EquipmentGround) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 46 "1.1"
         "（一）依法登临、检查、拦截、紧追船舶时，需要迫使船舶停止航行的；"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_073", "2021-02-01"⟩ 46 "1.2"
         "（二）依法强制驱离、强制拖离船舶的；", .relatedProvision, "同款并列事由。"⟩,
       ⟨.inEdition ⟨"cn_04_073", "2021-02-01"⟩ 46 "1.3"
         "（三）依法执行职务过程中遭遇阻碍、妨害的；", .relatedProvision, "同款并列事由。"⟩,
       ⟨.inEdition ⟨"cn_04_073", "2021-02-01"⟩ 46 "1.4"
         "（四）需要现场制止违法犯罪行为的其他情形。", .relatedProvision, "同款并列事由。"⟩]
     conclusion := "各项分别取证，允许同时成立。"
     scopeNote := "迫停、强制驱离或拖离、履职受阻、其他现场制止需要。" },
   [.halt, .removal, .interference, .other]⟩

@[legal_model] def terms46 : LegalModel.EnumerationMapping grounds46 where
  entries := [("依法登临、检查、拦截、紧追船舶时，需要迫使船舶停止航行的", [.halt]),
              ("依法强制驱离、强制拖离船舶的", [.removal]),
              ("依法执行职务过程中遭遇阻碍、妨害的", [.interference]),
              ("需要现场制止违法犯罪行为的其他情形", [.other])]

/-- 首项的依法登临、检查、拦截或紧追与迫停需要分别查证。 -/
@[legal_model] structure Encounter where
  lawfulVesselOperation : FactStatus
  needHalt : FactStatus
  lawfulRemoval : FactStatus
  lawfulDuty : FactStatus
  obstructionOrHindrance : FactStatus
  otherOnSiteNeed : FactStatus

@[legal_model] def equipment : LegalModel (FactStatus → Encounter → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 46 "1"
         "有下列情形之一，海警机构工作人员可以使用警械或者现场的其他装备、工具："
     methods := [.literal]
     supporting := [⟨grounds46.reading.source, .relatedProvision, "按四项事由表分别判断。"⟩]
     conclusion := "任一项即可构成警械或现场其他装备、工具的使用事由。"
     scopeNote := "不据此认定可以使用武器。"
     externalFacts := ["各行动的合法性、迫停必要、履职所受阻碍或妨害及其他现场制止需要。"] },
   fun valid e => checked valid (grounds46.expected.foldr (fun g acc =>
     FactStatus.or (match g with
       | .halt => e.lawfulVesselOperation.and e.needHalt
       | .removal => e.lawfulRemoval
       | .interference => e.lawfulDuty.and e.obstructionOrHindrance
       | .other => e.otherOnSiteNeed) acc) .negated)⟩

theorem equipment_iff (v : FactStatus) (e : Encounter) :
    equipment.expected v e = .established ↔ v = .established ∧
      ((e.lawfulVesselOperation = .established ∧ e.needHalt = .established) ∨
       e.lawfulRemoval = .established ∨
       (e.lawfulDuty = .established ∧ e.obstructionOrHindrance = .established) ∨
       e.otherOnSiteNeed = .established) := by
  simp [equipment, grounds46, verified, either, and_eq_established_iff]

theorem halt_need (x : FactStatus) :
    equipment.expected .established ⟨.established, x, .negated, .negated, .negated, .negated⟩ = x := by
  cases x <;> rfl

/-- 载人载物证据与外国船舶非法生产作业是两条不同路径。 -/
@[legal_model, legal_non_action] inductive VesselGround where
  | evidence | production
  deriving DecidableEq

@[legal_model] def grounds47 : LegalModel (List VesselGround) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 47 "1.1"
         "（一）有证据表明船舶载有犯罪嫌疑人或者非法载运武器、弹药、国家秘密资料、毒品等物品，拒不服从停船指令的；"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_073", "2021-02-01"⟩ 47 "1.2"
         "（二）外国船舶进入我国管辖海域非法从事生产作业活动，拒不服从停船指令或者以其他方式拒绝接受登临、检查，使用其他措施不足以制止违法行为的。", .relatedProvision, "同款并列事由。"⟩]
     conclusion := "各项分别取证，允许同时成立。"
     scopeNote := "载人载物证据与外国船舶非法生产作业是两条不同路径。" },
   [.evidence, .production]⟩

@[legal_model] def terms47 : LegalModel.EnumerationMapping grounds47 where
  entries := [("有证据表明船舶载有犯罪嫌疑人或者非法载运武器、弹药、国家秘密资料、毒品等物品，拒不服从停船指令的", [.evidence]),
              ("外国船舶进入我国管辖海域非法从事生产作业活动，拒不服从停船指令或者以其他方式拒绝接受登临、检查，使用其他措施不足以制止违法行为的", [.production])]
  termsPresent := by decide +kernel
  distinctTerms := by decide +kernel

/-- 明示物品与“等”所及的其他物品分开取证。 -/
@[legal_model, legal_non_action] inductive Cargo where
  | weapons | ammunition | secretMaterials | drugs
  deriving DecidableEq

@[legal_model] def cargo : LegalModel (List Cargo) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 47 "1.1"
         "非法载运武器、弹药、国家秘密资料、毒品等物品"
     methods := [.literal]
     conclusion := "列出四类明示物品，其他物品须另有归入依据。"
     scopeNote := "仅核对非法载运的对象，不从持有推定非法。" },
   [.weapons, .ammunition, .secretMaterials, .drugs]⟩

@[legal_model] def cargoTerms : LegalModel.EnumerationMapping cargo where
  entries := [("武器", [.weapons]), ("弹药", [.ammunition]),
              ("国家秘密资料", [.secretMaterials]), ("毒品", [.drugs])]

/-- 各证据字段均指有证据表明相应事实，其他物品须另核“等”的范围。
两项共用同一次停船指令的拒绝事实。 -/
@[legal_model] structure Vessel where
  suspectEvidence : FactStatus
  illegalCargoEvidence : Cargo → FactStatus
  otherCoveredCargoEvidence : FactStatus
  refusedStop : FactStatus
  foreign : FactStatus
  enteredJurisdiction : FactStatus
  illegalProduction : FactStatus
  otherwiseRefusedBoardingOrInspection : FactStatus
  otherMeasuresInsufficient : FactStatus

/-- 警告无效指已经警告且无效。另查直接使用的两个例外。 -/
@[legal_model] structure Warning where
  ineffective : FactStatus
  noTime : FactStatus
  worseHarmPossible : FactStatus

@[legal_model] def direct : LegalModel (FactStatus → FactStatus → Warning → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 49 "1"
         "海警机构工作人员依法使用武器，来不及警告或者警告后可能导致更为严重危害后果的，可以直接使用武器。"
     methods := [.literal]
     conclusion := "其余用武条件具备时，两个警告例外任一成立即可直接使用。"
     scopeNote := "第二个参数为警告以外的合法使用条件。例外不创设用武事由。"
     externalFacts := ["是否来得及警告、警告后更严重危害的可能性。"] },
   fun valid basis w => checked valid (basis.and (w.noTime.or w.worseHarmPossible))⟩

theorem direct_iff (v b : FactStatus) (w : Warning) :
    direct.expected v b w = .established ↔ v = .established ∧ b = .established ∧
      (w.noTime = .established ∨ w.worseHarmPossible = .established) := by
  simp only [direct, verified, and_eq_established_iff, either]

@[legal_model] def handheld : LegalModel (FactStatus → Vessel → Warning → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 47 "1"
         "有下列情形之一，经警告无效的，海警机构工作人员可以使用手持武器："
     methods := [.literal, .systematic]
     supporting := [⟨grounds47.reading.source, .relatedProvision, "使用两项事由表。"⟩,
       ⟨direct.reading.source, .relatedProvision, "只免去警告环节。"⟩]
     conclusion := "两项均须警告无效或可直接使用。其他措施不足仅修饰第二项的两种拒绝方式。"
     scopeNote := "单查第47条和第49条组合，假定其余合法性条件具备。"
     externalFacts := ["犯罪嫌疑人或非法载运物品的证据、船籍、海域、作业违法性、拒绝方式和措施效果。"] },
   fun valid s w =>
     let basis := grounds47.expected.foldr (fun g acc =>
       FactStatus.or (match g with
         | .evidence => (s.suspectEvidence.or
             ((cargo.expected.map s.illegalCargoEvidence).foldr FactStatus.or
               s.otherCoveredCargoEvidence)).and s.refusedStop
         | .production => (s.foreign.and (s.enteredJurisdiction.and s.illegalProduction)).and
             ((s.refusedStop.or s.otherwiseRefusedBoardingOrInspection).and s.otherMeasuresInsufficient))
         acc) .negated
     checked valid ((basis.and w.ineffective).or (direct.expected valid basis w))⟩

theorem handheld_iff (v : FactStatus) (s : Vessel) (w : Warning) :
    handheld.expected v s w = .established ↔ v = .established ∧
      (((s.suspectEvidence = .established ∨ s.illegalCargoEvidence .weapons = .established ∨
         s.illegalCargoEvidence .ammunition = .established ∨
         s.illegalCargoEvidence .secretMaterials = .established ∨
         s.illegalCargoEvidence .drugs = .established ∨ s.otherCoveredCargoEvidence = .established) ∧
          s.refusedStop = .established) ∨
       ((s.foreign = .established ∧ s.enteredJurisdiction = .established ∧
          s.illegalProduction = .established) ∧
         (s.refusedStop = .established ∨ s.otherwiseRefusedBoardingOrInspection = .established) ∧
          s.otherMeasuresInsufficient = .established)) ∧
      (w.ineffective = .established ∨ w.noTime = .established ∨ w.worseHarmPossible = .established) := by
  simp [handheld, cargo, grounds47, verified, direct_iff, either, and_eq_established_iff]
  intro hv
  rw [and_iff_right hv]
  exact and_or_left.symm

/-- 同为拒不停船且警告无效，改变其他措施的充分性只影响单靠第二项的情形。 -/
theorem different_thresholds (x : FactStatus) :
    let w : Warning := ⟨.established, .negated, .negated⟩
    let s : Vessel := ⟨.negated, fun _ => .negated, .negated, .established, .established, .established,
      .established, .negated, x⟩
    handheld.expected .established s w = x ∧
    handheld.expected .established { s with suspectEvidence := .established } w = .established := by
  cases x <;> exact ⟨rfl, rfl⟩

theorem exception_pivotal (risk : FactStatus) :
    handheld.expected .established
      ⟨.established, fun _ => .negated, .negated, .established, .negated, .negated, .negated, .negated, .negated⟩
      ⟨.negated, .negated, risk⟩ = risk := by
  cases risk <;> rfl

/-- 海上反恐任务、海上严重暴力事件、执法船舶或航空器遇袭。 -/
@[legal_model, legal_non_action] inductive SeriousGround where
  | terror | violence | attack
  deriving DecidableEq

@[legal_model] def grounds48 : LegalModel (List SeriousGround) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 48 "1.1"
         "（一）执行海上反恐怖任务的；"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_04_073", "2021-02-01"⟩ 48 "1.2"
         "（二）处置海上严重暴力事件的；", .relatedProvision, "同款并列事由。"⟩,
       ⟨.inEdition ⟨"cn_04_073", "2021-02-01"⟩ 48 "1.3"
         "（三）执法船舶、航空器受到武器或者其他危险方式攻击的。", .relatedProvision, "同款并列事由。"⟩]
     conclusion := "各项分别取证，允许同时成立。"
     scopeNote := "海上反恐任务、海上严重暴力事件、执法船舶或航空器遇袭。" },
   [.terror, .violence, .attack]⟩

@[legal_model] def terms48 : LegalModel.EnumerationMapping grounds48 where
  entries := [("执行海上反恐怖任务的", [.terror]),
              ("处置海上严重暴力事件的", [.violence]),
              ("执法船舶、航空器受到武器或者其他危险方式攻击的", [.attack])]

@[legal_model, legal_non_action] inductive Weapon where
  | handheld | shipborne | airborne
  deriving DecidableEq

@[legal_model] def weapons : LegalModel (List Weapon) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 48 "1"
         "有下列情形之一，海警机构工作人员除可以使用手持武器外，还可以使用舰载或者机载武器："
     methods := [.literal]
     conclusion := "除手持武器外增加舰载、机载两类。"
     scopeNote := "只列本条的武器种类。" },
   [.handheld, .shipborne, .airborne]⟩

@[legal_model] def weaponTerms : LegalModel.EnumerationMapping weapons where
  entries := [("手持武器", [.handheld]), ("舰载", [.shipborne]), ("机载武器", [.airborne])]

/-- 第三项要求受攻击的是执法船舶或航空器，攻击手段另核。 -/
@[legal_model] structure Incident where
  maritimeCounterterror : FactStatus
  maritimeSeriousViolence : FactStatus
  enforcementVesselOrAircraftAttacked : FactStatus
  weaponOrOtherDangerousMeans : FactStatus

@[legal_model] def serious : LegalModel (FactStatus → Incident → Weapon → FactStatus) :=
  ⟨{ source := weapons.reading.source
     methods := [.literal]
     supporting := [⟨grounds48.reading.source, .relatedProvision, "三项事由择一。"⟩]
     conclusion := "三种武器共用本条事由，不附加第47条船舶条件或先用手持武器无效的条件。"
     scopeNote := "只查本条事由与种类，不裁断警告程序。"
     externalFacts := ["任务、事件、遇袭对象与危险方式。"] },
   fun valid i k => checked valid ((FactStatus.ofBool (decide (k ∈ weapons.expected))).and
     (grounds48.expected.foldr (fun g acc => FactStatus.or (match g with
       | .terror => i.maritimeCounterterror
       | .violence => i.maritimeSeriousViolence
       | .attack => i.enforcementVesselOrAircraftAttacked.and i.weaponOrOtherDangerousMeans)
       acc) .negated))⟩

theorem serious_iff (v : FactStatus) (i : Incident) (k : Weapon) :
    serious.expected v i k = .established ↔ v = .established ∧
      (i.maritimeCounterterror = .established ∨ i.maritimeSeriousViolence = .established ∨
       i.enforcementVesselOrAircraftAttacked = .established ∧
       i.weaponOrOtherDangerousMeans = .established) := by
  have hk : FactStatus.ofBool (decide (k ∈ weapons.expected)) = .established := by
    cases k <;> rfl
  simp [serious, verified, hk, FactStatus.established_and, grounds48, either, and_eq_established_iff]

theorem independent_grounds (k : Weapon) (w : Warning) :
    serious.expected .established ⟨.established, .negated, .negated, .negated⟩ k = .established ∧
    handheld.expected .established
      ⟨.negated, fun _ => .negated, .negated, .negated, .negated, .negated, .negated, .negated, .negated⟩ w =
        .negated := by
  cases k <;> exact ⟨rfl, rfl⟩

/-- 分别检验第48条明示条件与体系上另要求警告无效的读法。 -/
@[legal_model] def procedure : LegalModel
    (FactStatus → Incident → Weapon → FactStatus → Warning → FactStatus) :=
  ⟨{ source := serious.reading.source
     methods := [.literal, .systematic]
     supporting := [⟨handheld.reading.source, .relatedProvision, "相邻条文明示警告无效。"⟩,
       ⟨direct.reading.source, .relatedProvision, "直接使用的例外未限定武器种类。"⟩]
     conclusion := "以是否另须警告无效为参数。须警告时仍可适用直接使用例外。"
     scopeNote := "只比较警告前提对第48条的影响，其他用武条件另核。"
     assumptions := ["否定表示仅检验本条明示事由，未定表示未选择读法。"] },
   fun valid i k required w =>
     let b := serious.expected valid i k
     checked valid ((b.and (required.not.or w.ineffective)).or (direct.expected valid b w))⟩

/-- 未经警告且无例外时两种检验不同。未选择时保留未定。 -/
theorem warning_difference (i : Incident) (k : Weapon)
    (h : serious.expected .established i k = .established) :
    let check := fun r => procedure.expected .established i k r ⟨.negated, .negated, .negated⟩
    check .negated = .established ∧ check .established = .negated ∧
      check .undetermined = .undetermined := by
  simp only [procedure, h]
  exact ⟨rfl, rfl, rfl⟩

/-- 以海上反恐任务为非空见证。两种假设在同一事件和同一武器上比较。 -/
theorem warning_disagreement (k : Weapon) :
    Interpretation.DisagreeOn
      (fun i : Incident => serious.expected .established i k = .established)
      (fun i => procedure.expected .established i k .negated
        ⟨.negated, .negated, .negated⟩ = .established)
      (fun i => procedure.expected .established i k .established
        ⟨.negated, .negated, .negated⟩ = .established) := by
  let i : Incident := ⟨.established, .negated, .negated, .negated⟩
  have h : serious.expected .established i k = .established := by cases k <;> rfl
  obtain ⟨a,b,_⟩ := warning_difference i k h
  exact ⟨i, h, Or.inl ⟨a, fun he => FactStatus.noConfusion (b.symm.trans he)⟩⟩

theorem urgent_agreement (i : Incident) (k : Weapon) (r risk : FactStatus)
    (h : serious.expected .established i k = .established) :
    procedure.expected .established i k r ⟨.negated, .established, risk⟩ = .established := by
  simp only [procedure, h]
  cases r <;> rfl

/-- 主体不符或材料相互矛盾时，即使存在紧急事由也不确定个案权限。 -/
theorem scope_pending (v : FactStatus) (h : v ≠ .established) (e : Encounter)
    (s : Vessel) (i : Incident) (k : Weapon) (r : FactStatus) (w : Warning) :
    equipment.expected v e = .undetermined ∧ handheld.expected v s w = .undetermined ∧
      serious.expected v i k = .undetermined ∧ procedure.expected v i k r w = .undetermined := by
  exact ⟨ite_eq_right h, ite_eq_right h, ite_eq_right h, ite_eq_right h⟩

-- 只有其他方式拒绝检查，不能替代第一项的拒不停船。
example : handheld.expected .established
    ⟨.negated, fun _ => .established, .negated, .negated, .established, .negated,
      .established, .established, .established⟩ ⟨.negated, .established, .negated⟩ = .negated := rfl

-- 外国船舶非法生产的第二项允许另一种拒绝方式。
example : handheld.expected .established
    ⟨.negated, fun _ => .negated, .negated, .negated, .established, .established,
      .established, .established, .established⟩ ⟨.negated, .established, .negated⟩ = .established := rfl

/-! ## 用武限度 -/

/-- 各危险因素均就行为与行为人两方面核实是否已纳入判断。 -/
@[legal_model, legal_non_action] inductive Factor where
  | nature | degree | urgency
  deriving DecidableEq

@[legal_model] def factors : LegalModel (List Factor) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 50 "1" "危险性质、程度和紧迫性"
     methods := [.literal]
     conclusion := "三个判断因素并列。"
     scopeNote := "不规定各因素权重。" },
   [.nature, .degree, .urgency]⟩

@[legal_model] def factorTerms : LegalModel.EnumerationMapping factors where
  entries := [("性质", [.nature]), ("程度", [.degree]), ("紧迫性", [.urgency])]

@[legal_model] def restraint : LegalModel
    (FactStatus → (Factor → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 50 "1"
         "海警机构工作人员应当根据违法犯罪行为和违法犯罪行为人的危险性质、程度和紧迫性，合理判断使用武器的必要限度，尽量避免或者减少不必要的人员伤亡、财产损失。"
     methods := [.literal]
     conclusion := "核查三因素、必要限度判断的合理性及人身和财产两方面减损努力。"
     scopeNote := "针对使用武器。发生损失本身不能证明没有尽力。"
     externalFacts := ["各因素是否纳入、判断是否合理、是否尽量避免或减少两类不必要损害。"] },
   fun valid considered reasonable persons property => checked valid
     ((FactStatus.all (factors.expected.map considered)).and (reasonable.and (persons.and property)))⟩

theorem restraint_iff (v : FactStatus) (c : Factor → FactStatus) (r p a : FactStatus) :
    restraint.expected v c r p a = .established ↔ v = .established ∧
      (∀ f, c f = .established) ∧ r = .established ∧ p = .established ∧ a = .established := by
  have hall : (∀ f, c f = .established) ↔ c .nature = .established ∧
      c .degree = .established ∧ c .urgency = .established := by
    exact ⟨fun h => ⟨h _, h _, h _⟩, fun h f => by cases f <;> simp [h]⟩
  simp [restraint, factors, verified, FactStatus.all, and_eq_established_iff, hall]

/-! ## 第51条逐事项转致
条例指《中华人民共和国人民警察使用警械和武器条例》（1996-01-16 施行）。
按事项分别核定本法是否未规定、补充规定是否适用。不能从本法沉默直接推定。 -/

@[legal_model] structure Referral where
  valid : FactStatus
  unprovided : FactStatus
  applicable : FactStatus

@[legal_model] def referral : LegalModel (Referral → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_073", "2021-02-01"⟩ 51 "1"
         "海警机构工作人员使用警械和武器，本法未作规定的，依照人民警察使用警械和武器的规定以及其他有关法律、法规的规定执行。"
     methods := [.literal]
     conclusion := "只有本法对所查事项未规定且确认补充规则适用时，才采用该规则的判断。"
     scopeNote := "不适用时保留未定，不能排除其他依据。"
     externalFacts := ["主体、事项、适用范围和材料一致性。"] },
   fun r result => checked (r.valid.and (r.unprovided.and r.applicable)) result⟩

theorem referral_pending (r : Referral) (result : FactStatus)
    (h : r.valid ≠ .established ∨ r.unprovided ≠ .established ∨ r.applicable ≠ .established) :
    referral.expected r result = .undetermined := by
  have hn : r.valid.and (r.unprovided.and r.applicable) ≠ .established := by
    rw [Ne, and_eq_established_iff, and_eq_established_iff]
    intro ⟨a,b,c⟩
    exact h.elim (· a) (fun t => t.elim (· b) (· c))
  exact ite_eq_right hn

/-- 条例第7条第2款只处理依前款使用的警械。 -/
@[legal_model] def stopEquipment : LegalModel (Referral → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := referral.reading.source
     methods := [.systematic]
     supporting := [⟨⟨⟨.pending "moj-456" "中华人民共和国人民警察使用警械和武器条例",
       "1996-01-16", 7, "2"⟩,
       "人民警察依照前款规定使用警械，应当以制止违法犯罪行为为限度；当违法犯罪行为得到制止时，应当立即停止使用。"⟩,
       .companionNorm, "前款使用范围与行为得到制止分别核实。"⟩]
     conclusion := "依前款使用警械且行为得到制止时立即停止。"
     scopeNote := "不推及全部现场装备。" },
   fun r underFirstPara suppressed => referral.expected r (underFirstPara.and suppressed)⟩

theorem equipment_stop_iff (r : Referral) (u s : FactStatus) :
    stopEquipment.expected r u s = .established ↔
      (r.valid = .established ∧ r.unprovided = .established ∧ r.applicable = .established) ∧
        u = .established ∧ s = .established := by
  simp only [stopEquipment, referral, verified, and_eq_established_iff]

/-- 条例第11条的两个停止事由。 -/
@[legal_model, legal_non_action] inductive StopGround where
  | compliance | incapacity
  deriving DecidableEq

@[legal_model] def stopGrounds : LegalModel (List StopGround) :=
  ⟨{ source := ⟨⟨.pending "moj-456" "中华人民共和国人民警察使用警械和武器条例",
       "1996-01-16", 11, "1.1"⟩, "犯罪分子停止实施犯罪，服从人民警察命令的；"⟩
     methods := [.literal]
     supporting := [⟨⟨⟨.pending "moj-456" "中华人民共和国人民警察使用警械和武器条例",
       "1996-01-16", 11, "1.2"⟩, "犯罪分子失去继续实施犯罪能力的。"⟩,
       .companionNorm, "失能独立触发。"⟩]
     conclusion := "停止并服从与失能各自构成一项。"
     scopeNote := "限于条例规定的犯罪分子。" },
   [.compliance, .incapacity]⟩

@[legal_model] def stopTerms : LegalModel.EnumerationMapping stopGrounds where
  entries := [("停止实施犯罪，服从人民警察命令", [.compliance]),
              ("失去继续实施犯罪能力", [.incapacity])]

/-- 在用武器时查同一犯罪分子。停止犯罪、服从命令和失去能力分别核实。 -/
@[legal_model] def stopWeapon : LegalModel
    (Referral → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := referral.reading.source
     methods := [.systematic]
     supporting := [⟨⟨⟨.pending "moj-456" "中华人民共和国人民警察使用警械和武器条例",
       "1996-01-16", 11, "1"⟩, "人民警察遇有下列情形之一的，应当立即停止使用武器："⟩,
       .companionNorm, "两项择一。"⟩,
       ⟨stopGrounds.reading.source, .companionNorm, "依两项事由表核实。"⟩]
     conclusion := "停止犯罪且服从命令，或失去继续犯罪能力，须立即停止使用武器。"
     scopeNote := "仅查条例第11条，不成立不代表可以继续使用。" },
   fun r ceased obeyed unable => referral.expected r
     (stopGrounds.expected.foldr (fun g acc => FactStatus.or (match g with
       | .compliance => ceased.and obeyed
       | .incapacity => unable) acc) .negated)⟩

theorem weapon_stop_iff (r : Referral) (c o u : FactStatus) :
    stopWeapon.expected r c o u = .established ↔
      (r.valid = .established ∧ r.unprovided = .established ∧ r.applicable = .established) ∧
      ((c = .established ∧ o = .established) ∨ u = .established) := by
  simp [stopWeapon, stopGrounds, referral, verified, and_eq_established_iff, either]

theorem cessation_alone (o : FactStatus) :
    let r : Referral := ⟨.established, .established, .established⟩
    stopWeapon.expected r .established o .negated = o ∧
    stopWeapon.expected r .negated o .established = .established := by
  cases o <;> exact ⟨rfl, rfl⟩

/-- 两项报告分开核定转致。伤亡专指用武造成犯罪分子或无辜人员伤亡。
已否定用武却肯定因用武伤亡时，两项均未定。 -/
@[legal_model] def reports : LegalModel
    (Referral → Referral → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := referral.reading.source
     methods := [.systematic]
     supporting := [⟨⟨⟨.pending "moj-456" "中华人民共和国人民警察使用警械和武器条例",
       "1996-01-16", 12, "1"⟩,
       "人民警察使用武器造成犯罪分子或者无辜人员伤亡的，应当及时抢救受伤人员，保护现场，并立即向当地公安机关或者该人民警察所属机关报告。"⟩,
       .companionNorm, "只取伤亡时立即报告的触发条件。"⟩,
       ⟨⟨⟨.pending "moj-456" "中华人民共和国人民警察使用警械和武器条例",
       "1996-01-16", 13, "1"⟩, "人民警察使用武器的，应当将使用武器的情况如实向所属机关书面报告。"⟩,
       .companionNorm, "书面报告不以伤亡为要件。"⟩]
     conclusion := "第一项为立即向当地公安机关或所属机关报告，第二项为如实向所属机关书面报告。"
     scopeNote := "只查两项义务的触发，不核验实际履行或机关对应关系。"
     externalFacts := ["用武与因果关系分别取证，转致按两项独立核定。"] },
   fun immediate written used casualty =>
     if used = .negated ∧ casualty = .established then (.undetermined, .undetermined)
     else (referral.expected immediate (used.and casualty), referral.expected written used)⟩

theorem report_split (c : FactStatus) :
    let r : Referral := ⟨.established, .established, .established⟩
    reports.expected r r .established c = (c, .established) := by
  cases c <;> rfl

theorem inconsistent_reports (a b : Referral) :
    reports.expected a b .negated .established = (.undetermined, .undetermined) := by
  rfl

/-- 非矛盾输入下，立即报告只查本项转致、用武和法定伤亡。 -/
theorem immediate_report_status (a b : Referral) (u c : FactStatus)
    (h : ¬ (u = .negated ∧ c = .established)) :
    (reports.expected a b u c).1 =
      if a.valid = .established ∧ a.unprovided = .established ∧ a.applicable = .established
      then u.and c else .undetermined := by
  simp only [reports, ite_eq_right h, referral, checked, and_eq_established_iff]

/-- 非矛盾输入下，书面报告只查本项转致和用武，不受伤亡及立即报告转致影响。 -/
theorem written_report_status (a b : Referral) (u c : FactStatus)
    (h : ¬ (u = .negated ∧ c = .established)) :
    (reports.expected a b u c).2 =
      if b.valid = .established ∧ b.unprovided = .established ∧ b.applicable = .established
      then u else .undetermined := by
  simp only [reports, ite_eq_right h, referral, checked, and_eq_established_iff]

-- 互换两项转致会把已确认的立即报告与待核的书面报告颠倒。
example :
    let yes : Referral := ⟨.established, .established, .established⟩
    let pending : Referral := ⟨.established, .established, .undetermined⟩
    reports.expected yes pending .established .established = (.established, .undetermined) ∧
    reports.expected pending yes .established .established = (.undetermined, .established) :=
  ⟨rfl, rfl⟩

/-- 主体与材料已核实时，三类事由和警告程序分别取三值。紧急例外只替代警告。 -/
theorem coast_procedure_status (i : Incident) (k : Weapon) (r : FactStatus) (w : Warning) :
    procedure.expected .established i k r w =
      (i.maritimeCounterterror.or (i.maritimeSeriousViolence.or
        (i.enforcementVesselOrAircraftAttacked.and i.weaponOrOtherDangerousMeans))).and
        ((r.not.or w.ineffective).or (w.noTime.or w.worseHarmPossible)) := by
  have hk : FactStatus.ofBool (decide (k ∈ weapons.expected)) = .established := by
    cases k <;> rfl
  have last (x : FactStatus) : x.or .negated = x := by cases x <;> rfl
  have dist (x y z : FactStatus) : (x.and y).or (x.and z) = x.and (y.or z) := by
    cases x <;> cases y <;> cases z <;> rfl
  simp [procedure, direct, checked, serious, hk, FactStatus.established_and, grounds48, last, dist]

/-- 另须警告时，警告无效或任一例外各自足够，但仍须具备第48条事由。 -/
theorem coast_procedure_iff (v : FactStatus) (i : Incident) (k : Weapon)
    (r : FactStatus) (w : Warning) :
    procedure.expected v i k r w = .established ↔ v = .established ∧
      (i.maritimeCounterterror = .established ∨ i.maritimeSeriousViolence = .established ∨
       i.enforcementVesselOrAircraftAttacked = .established ∧
       i.weaponOrOtherDangerousMeans = .established) ∧
      (r = .negated ∨ w.ineffective = .established ∨ w.noTime = .established ∨
       w.worseHarmPossible = .established) := by
  have hn : r.not = .established ↔ r = .negated := by cases r <;> decide
  by_cases hv : v = .established
  · subst v
    simp only [coast_procedure_status, and_eq_established_iff, either, hn, or_assoc, true_and]
  · simp [procedure, checked, hv]

/-- 事由成立、另须警告且无例外时，警告无效尚未查明的，程序待核。 -/
theorem coast_warning_pending (i : Incident) (k : Weapon)
    (h : serious.expected .established i k = .established) :
    procedure.expected .established i k .established
      ⟨.undetermined, .negated, .negated⟩ = .undetermined := by
  simp only [procedure, h]
  rfl

-- 将警告无效固定为否会把第一项改判为否。仅此项证据不足时应待核。
example :
    let check := fun x => procedure.expected .established
      ⟨.established, .negated, .negated, .negated⟩ .shipborne .established ⟨x, .negated, .negated⟩
    check .established = .established ∧ check .negated = .negated ∧
      check .undetermined = .undetermined := ⟨rfl, rfl, rfl⟩

-- 即使两个例外都成立，也不能补足全部缺失的用武事由。
example (k : Weapon) (r : FactStatus) :
    procedure.expected .established ⟨.negated, .negated, .negated, .negated⟩ k r
      ⟨.negated, .established, .established⟩ = .negated := by
  rw [coast_procedure_status]
  rfl

-- 条号错移不改变计算结果。独立核对各组主引及同款分项、转致所指条例条号。
example :
    [equipment.reading, grounds46.reading, handheld.reading, grounds47.reading, cargo.reading,
     weapons.reading, grounds48.reading, direct.reading, factors.reading, restraint.reading,
     referral.reading, stopGrounds.reading].map (fun r => r.source.provision.article) =
      [46, 46, 47, 47, 47, 48, 48, 49, 50, 50, 51, 11] := rfl

example :
    [grounds46.reading, grounds47.reading, grounds48.reading, stopEquipment.reading,
     stopGrounds.reading, stopWeapon.reading, reports.reading].map
      (fun r => r.supporting.map (fun s => s.source.provision.article)) =
      [[46, 46, 46], [47], [48, 48], [7], [11], [11, 11], [12, 13]] := rfl

end CnLaw.Semantics.Administrative.CoastGuard.Weapons
