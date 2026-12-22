import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政诉讼法》审理中的申请与法院处理
2017-07-01 施行版，第54、55、57、58、60、62条。按同一行政案件的同一程序事项核对。
先查公开审理例外、回避复议和先予执行，再查缺席、调解与申请撤诉。
事实未核定用未定值。许可只指本条提供裁量依据，不推断法院已如何决定。
https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf
-/

namespace CnLaw.Semantics.AdministrativeLitigation.HearingApplications
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive ExceptionGround where
  | secret -- 国家秘密
  | privacy -- 个人隐私
  | statute -- 法律另有规定
  deriving DecidableEq

@[legal_model] def publicExceptions : LegalModel (List ExceptionGround) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 54 "1" "国家秘密、个人隐私和法律另有规定"
     methods := [.literal]
     conclusion := "任一例外即可排除本款的一般公开要求。"
     scopeNote := "限本款明列范围，不判断个案归类。" },
   [.secret, .privacy, .statute]⟩

@[legal_model] def publicExceptionsMapping : LegalModel.EnumerationMapping publicExceptions :=
  { entries := [("国家秘密", [.secret]),
                ("个人隐私", [.privacy]),
                ("法律另有规定", [.statute])] }


/-- 第一项查一般公开规则的例外，第二项独立查商业秘密裁量依据。 -/
@[legal_model] def hearing :
    LegalModel ((ExceptionGround → FactStatus) → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 54 "1"
       "人民法院公开审理行政案件，但涉及国家秘密、个人隐私和法律另有规定的除外。"
     supporting := [⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 54 "2"
       "涉及商业秘密的案件，当事人申请不公开审理的，可以不公开审理。", .relatedProvision, "申请仅作用于商业秘密路径。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第一款例外不要求申请。第二款须同时涉及商业秘密且有当事人申请。"
     scopeNote := "两项可并存，第二项不能排除第一款例外。"
     externalFacts := ["各例外、商业秘密及当事人的不公开审理申请。"] },
   fun f trade request =>
     ((publicExceptions.expected.map f).foldr FactStatus.or .negated, trade.and request)⟩

theorem public_exception_test (f : ExceptionGround → FactStatus) (t r : FactStatus) :
    ((hearing.expected f t r).1 = .established ↔
      f .secret = .established ∨ f .privacy = .established ∨ f .statute = .established) ∧
    ((hearing.expected f t r).1 = .negated ↔
      f .secret = .negated ∧ f .privacy = .negated ∧ f .statute = .negated) := by
  change ((FactStatus.or (f .secret) ((f .privacy).or ((f .statute).or .negated)) = _ ↔ _) ∧
    (FactStatus.or (f .secret) ((f .privacy).or ((f .statute).or .negated)) = _ ↔ _))
  cases f .secret <;> cases f .privacy <;> cases f .statute <;> decide

theorem trade_closure_test (f : ExceptionGround → FactStatus) (t r : FactStatus) :
    ((hearing.expected f t r).2 = .established ↔ t = .established ∧ r = .established) ∧
    ((hearing.expected f t r).2 = .negated ↔ t = .negated ∨ r = .negated) := by
  simp only [hearing]
  cases t <;> cases r <;> decide

/-- 分别从当事人、审判人员本人的认识出发，不用前者的判断替代后者的判断。 -/
@[legal_model] def recusal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 55 "1"
       "当事人认为审判人员与本案有利害关系或者有其他关系可能影响公正审判，有权申请审判人员回避。"
     supporting := [⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 55 "2"
       "审判人员认为自己与本案有利害关系或者有其他关系，应当申请回避。", .relatedProvision, "另核本人义务。"⟩]
     methods := [.literal]
     conclusion := "按就近修饰，可能影响公正审判限定第一款其他关系，第二款未另列这一条件。"
     scopeNote := "仅审判人员。两项依次为当事人申请权和本人申请义务，均不决定回避结果。"
     externalFacts := ["当事人所认利害关系、其他关系及可能影响，本人所认利害关系和其他关系。"] },
   fun interest other risk selfInterest selfOther =>
     (interest.or (other.and risk), selfInterest.or selfOther)⟩

theorem recusal_views_distinct (i o r j k : FactStatus) :
    ((recusal.expected i o r j k).1 = .established ↔
      i = .established ∨ o = .established ∧ r = .established) ∧
    ((recusal.expected i o r j k).1 = .negated ↔
      i = .negated ∧ (o = .negated ∨ r = .negated)) ∧
    ((recusal.expected i o r j k).2 = .established ↔ j = .established ∨ k = .established) ∧
    ((recusal.expected i o r j k).2 = .negated ↔ j = .negated ∧ k = .negated) := by
  simp only [recusal]
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases i <;> cases o <;> cases r <;> decide
  · cases i <;> cases o <;> cases r <;> decide
  · cases j <;> cases k <;> decide
  · exact FactStatus.or_eq_negated_iff _ _

/-- 同一当事人对同一决定或裁定的既往复议申请次数。身份或对象不符时不作权限判断。 -/
@[legal_model] def oneReview (applicable objects : FactStatus) (used : Option Nat) : FactStatus :=
  if applicable = .established then
    objects.and (match used with
      | none => .undetermined
      | some n => .ofBool (decide (n < 1)))
  else .undetermined

@[legal_model] def recusalReview : LegalModel (FactStatus → FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 55 "4"
       "当事人对决定不服的，可以申请复议一次。"
     methods := [.literal]
     conclusion := "对回避决定不服且尚未申请，才有本次申请机会。"
     scopeNote := "只查复议次数，不判断决定机关或申请结果。"
     externalFacts := ["当事人及回避决定是否适格、不服与既往申请次数。"] },
   oneReview⟩

theorem recusal_review_count (a o : FactStatus) (n : Nat) :
    (recusalReview.expected a o (some n) = .established ↔
      a = .established ∧ o = .established ∧ n = 0) ∧
    (recusalReview.expected a o (some n) = .negated ↔
      a = .established ∧ (o = .negated ∨ 0 < n)) := by
  cases a <;> cases o <;> cases n <;> simp [recusalReview, oneReview, FactStatus.ofBool] <;> decide

@[legal_model, legal_non_action] inductive Benefit where
  | pension -- 抚恤金
  | subsistence -- 最低生活保障金
  | injury -- 工伤
  | medical -- 医疗社会保险金
  deriving DecidableEq

@[legal_model] def benefits : LegalModel (List Benefit) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 57 "1" "抚恤金、最低生活保障金和工伤、医疗社会保险金"
     methods := [.literal]
     conclusion := "工伤和医疗共用社会保险金后缀，按给付种类分别核对。"
     scopeNote := "限本款明列范围，不判断个案归类。" },
   [.pension, .subsistence, .injury, .medical]⟩

@[legal_model] def benefitsMapping : LegalModel.EnumerationMapping benefits :=
  { entries := [("抚恤金", [.pension]),
                ("最低生活保障金", [.subsistence]),
                ("工伤", [.injury]),
                ("医疗社会保险金", [.medical])] }


/-- 每类输入表示是否就行政机关未依法支付该类给付起诉，并非已经胜诉。 -/
@[legal_model] def advance :
    LegalModel ((Benefit → FactStatus) → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 57 "1"
       "人民法院对起诉行政机关没有依法支付抚恤金、最低生活保障金和工伤、医疗社会保险金的案件，权利义务关系明确、不先予执行将严重影响原告生活的，可以根据原告的申请，裁定先予执行。"
     methods := [.literal]
     conclusion := "至少一类给付符合，另须关系明确、生活受严重影响及原告申请。"
     scopeNote := "只核先予执行的裁量依据，不判给付请求成立。"
     externalFacts := ["起诉事项、权利义务关系、未先予执行的生活影响及原告申请。"] },
   fun f clear serious request =>
     ((benefits.expected.map f).foldr FactStatus.or .negated).and
       (clear.and (serious.and request))⟩

theorem advance_payment_scope (f : Benefit → FactStatus) (c s r : FactStatus) :
    advance.expected f c s r = .established ↔
      (f .pension = .established ∨ f .subsistence = .established ∨
       f .injury = .established ∨ f .medical = .established) ∧
      c = .established ∧ s = .established ∧ r = .established := by
  have h (x y : FactStatus) : x.or y = .established ↔ x = .established ∨ y = .established := by
    cases x <;> cases y <;> decide
  simp [advance, benefits, h, FactStatus.and_eq_established_iff]

theorem advance_payment_denial (f : Benefit → FactStatus) (c s r : FactStatus) :
    advance.expected f c s r = .negated ↔
      (f .pension = .negated ∧ f .subsistence = .negated ∧
       f .injury = .negated ∧ f .medical = .negated) ∨
      c = .negated ∨ s = .negated ∨ r = .negated := by
  have h (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp [advance, benefits, h, FactStatus.or_eq_negated_iff]

/-- 复议期间是独立核定的程序事实。申请机会用尽不改变进行中复议的不停止效果。 -/
@[legal_model] def advanceReview :
    LegalModel (FactStatus → FactStatus → Option Nat → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 57 "2"
       "当事人对先予执行裁定不服的，可以申请复议一次。复议期间不停止裁定的执行。"
     methods := [.literal]
     conclusion := "分别查本人的申请机会与复议期间因复议停止执行是否违反本款。"
     scopeNote := "限已有先予执行裁定。复议可由另一当事人申请，不从本人的申请次数推定。"
     externalFacts := ["申请人是否为当事人、不服、本人已申请次数、该裁定是否在复议期间及是否以复议为由停执。"] },
   fun party objects used pending stopped => (oneReview party objects used, pending.and stopped)⟩

theorem advance_review_count (a o p s : FactStatus) (n : Nat) :
    (advanceReview.expected a o (some n) p s).1 = recusalReview.expected a o (some n) ∧
    ((advanceReview.expected a o (some n) p s).2 = .established ↔
      p = .established ∧ s = .established) ∧
    ((advanceReview.expected a o (some n) p s).2 = .negated ↔
      p = .negated ∨ s = .negated) := by
  refine ⟨rfl, FactStatus.and_eq_established_iff _ _, ?_⟩
  change p.and s = .negated ↔ _
  cases p <;> cases s <;> decide

theorem litigation_review_missing (a o p s : FactStatus) :
    recusalReview.expected a o none = (if a = .established ∧ o = .negated then .negated else .undetermined) ∧
    advanceReview.expected a o none p s = (recusalReview.expected a o none, p.and s) := by
  cases a <;> cases o <;> exact ⟨by decide, rfl⟩

theorem advance_review_exhausted (n : Nat) :
    advanceReview.expected .established .established (some (n+1)) .established .established =
      (.negated, .established) := by
  simp [advanceReview, oneReview, FactStatus.ofBool]
  exact ⟨rfl, rfl⟩

/-- 同一次开庭、同一方。分别核实传票、无正当理由拒不到庭、未经许可中途退庭。 -/
@[legal_model] structure Absence where
  summoned : FactStatus
  unjustifiedRefusal : FactStatus
  unpermittedExit : FactStatus

@[legal_model] def absenceGround (a : Absence) : FactStatus :=
  if a.unjustifiedRefusal = .established ∧ a.unpermittedExit = .established then .undetermined
  else a.summoned.and (a.unjustifiedRefusal.or a.unpermittedExit)

/-- 两个输入位置分别固定原告与被告。各查本方事由，不合成同案最终处理。 -/
@[legal_model] def nonappearance : LegalModel (Absence → Absence → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 58 "1"
       "经人民法院传票传唤，原告无正当理由拒不到庭，或者未经法庭许可中途退庭的，可以按照撤诉处理；被告无正当理由拒不到庭，或者未经法庭许可中途退庭的，可以缺席判决。"
     methods := [.literal]
     conclusion := "传票条件统摄双方。依次给出按撤诉处理和缺席判决的本条事由。"
     scopeNote := "不处理另有特别程序规则的最终裁判选择。"
     assumptions := ["同一场次同一人既拒不到庭又中途退庭的记录相互矛盾，留待核实。"]
     externalFacts := ["分别核对双方传唤、拒不到庭及其理由、中途退庭及许可。"] },
   fun plaintiff defendant => (absenceGround plaintiff, absenceGround defendant)⟩

theorem hearing_absence_routes (p d : Absence) :
    (nonappearance.expected p d).1 = absenceGround p ∧
    (nonappearance.expected p d).2 = absenceGround d ∧
    ((absenceGround p = .established ↔
      p.summoned = .established ∧
      (p.unjustifiedRefusal = .established ∨ p.unpermittedExit = .established) ∧
      ¬(p.unjustifiedRefusal = .established ∧ p.unpermittedExit = .established)) ∧
     (absenceGround p = .negated ↔
      (p.summoned = .negated ∨
        (p.unjustifiedRefusal = .negated ∧ p.unpermittedExit = .negated)) ∧
      ¬(p.unjustifiedRefusal = .established ∧ p.unpermittedExit = .established))) := by
  refine ⟨rfl, rfl, ?_⟩
  obtain ⟨s,r,e⟩ := p
  cases s <;> cases r <;> cases e <;> decide

theorem hearing_absence_conflict (s : FactStatus) (d : Absence) :
    nonappearance.expected ⟨s,.established,.established⟩ d = (.undetermined, absenceGround d) ∧
    nonappearance.expected d ⟨s,.established,.established⟩ = (absenceGround d, .undetermined) :=
  ⟨rfl, rfl⟩

@[legal_model, legal_non_action] inductive MediationCase where
  | damages -- 行政赔偿
  | compensation -- 补偿
  | discretion -- 行政机关行使法律、法规规定的自由裁量权的案件
  deriving DecidableEq

@[legal_model] def mediationCases : LegalModel (List MediationCase) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 60 "1" "行政赔偿、补偿以及行政机关行使法律、法规规定的自由裁量权的案件"
     methods := [.literal]
     conclusion := "三类案件择一，裁量权须有法律或法规规定。"
     scopeNote := "限本款明列范围，不判断个案归类。" },
   [.damages, .compensation, .discretion]⟩

@[legal_model] def mediationCasesMapping : LegalModel.EnumerationMapping mediationCases :=
  { entries := [("行政赔偿", [.damages]),
                ("补偿", [.compensation]),
                ("行政机关行使法律、法规规定的自由裁量权的案件", [.discretion])] }


@[legal_model] def mediationAccess : LegalModel ((MediationCase → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 60 "1"
       "人民法院审理行政案件，不适用调解。但是，行政赔偿、补偿以及行政机关行使法律、法规规定的自由裁量权的案件可以调解。"
     methods := [.literal]
     conclusion := "命中任一例外即有调解空间，全部排除才适用一般禁令。"
     scopeNote := "只查案件类别，不判方案合法。"
     externalFacts := ["逐项核实案由及裁量权依据。"] },
   fun f => (mediationCases.expected.map f).foldr FactStatus.or .negated⟩

theorem mediation_case_exception (f : MediationCase → FactStatus) :
    (mediationAccess.expected f = .established ↔
      f .damages = .established ∨ f .compensation = .established ∨ f .discretion = .established) ∧
    (mediationAccess.expected f = .negated ↔
      f .damages = .negated ∧ f .compensation = .negated ∧ f .discretion = .negated) := by
  simp only [mediationAccess, mediationCases, List.map, List.foldr]
  cases f .damages <;> cases f .compensation <;> cases f .discretion <;> decide

@[legal_model, legal_non_action] inductive Interest where
  | state -- 国家利益
  | publicGood -- 社会公共利益
  | others -- 他人合法权益
  deriving DecidableEq

@[legal_model] def protectedInterests : LegalModel (List Interest) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 60 "2" "国家利益、社会公共利益和他人合法权益"
     methods := [.literal]
     conclusion := "任一利益受损即可违反不得损害的要求。"
     scopeNote := "限本款明列范围，不判断个案归类。" },
   [.state, .publicGood, .others]⟩

@[legal_model] def protectedInterestsMapping : LegalModel.EnumerationMapping protectedInterests :=
  { entries := [("国家利益", [.state]),
                ("社会公共利益", [.publicGood]),
                ("他人合法权益", [.others])] }


@[legal_model] def mediationTerms :
    LegalModel (FactStatus → FactStatus → (Interest → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 60 "2"
       "调解应当遵循自愿、合法原则，不得损害国家利益、社会公共利益和他人合法权益。"
     methods := [.literal]
     conclusion := "自愿、合法和三类利益均未受损须同时成立。"
     scopeNote := "独立核对拟议调解，不由符合本款推定案件可调解。"
     externalFacts := ["自愿性、合法性及对各类利益的损害。"] },
   fun voluntary lawful harm =>
     voluntary.and (lawful.and ((protectedInterests.expected.map harm).foldr FactStatus.or .negated).not)⟩

theorem mediation_terms_limits (v l : FactStatus) (h : Interest → FactStatus) :
    (mediationTerms.expected v l h = .established ↔
      v = .established ∧ l = .established ∧ h .state = .negated ∧
      h .publicGood = .negated ∧ h .others = .negated) ∧
    (mediationTerms.expected v l h = .negated ↔
      v = .negated ∨ l = .negated ∨ h .state = .established ∨
      h .publicGood = .established ∨ h .others = .established) := by
  have a (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  have b (x y : FactStatus) : x.or y = .established ↔ x = .established ∨ y = .established := by
    cases x <;> cases y <;> decide
  have c (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  have d (x : FactStatus) : x.not = .negated ↔ x = .established := by cases x <;> decide
  simp [mediationTerms, protectedInterests, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_negated_iff, a, b, c, d]

theorem mediation_private_harm (f : MediationCase → FactStatus) (v l : FactStatus)
    (h : Interest → FactStatus) (hc : f .compensation = .established)
    (hh : h .others = .established) :
    mediationAccess.expected f = .established ∧ mediationTerms.expected v l h = .negated :=
  ⟨(mediation_case_exception f).1.mpr (.inr (.inl hc)),
   (mediation_terms_limits v l h).2.mpr (.inr (.inr (.inr (.inr hh))))⟩

/-- 第一项为申请交法院裁定的共同条件，第二项另识别改变行为后的同意申请。 -/
@[legal_model] def withdrawal :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 62 "1"
       "人民法院对行政案件宣告判决或者裁定前，原告申请撤诉的，或者被告改变其所作的行政行为，原告同意并申请撤诉的，是否准许，由人民法院裁定。"
     methods := [.literal]
     conclusion := "一般申请未限定被告未改变行为。特列情形还须被告改变行为、原告同意。"
     scopeNote := "仅查宣告前的原告申请及其特列情形，不判断是否准许。"
     externalFacts := ["是否在宣告前、原告申请、被告改变行为、原告对改变的同意。"] },
   fun before request changed consent =>
     let common := before.and request
     (common, common.and (changed.and consent))⟩

theorem withdrawal_court_referral (b r c a : FactStatus) :
    ((withdrawal.expected b r c a).1 = .established ↔ b = .established ∧ r = .established) ∧
    ((withdrawal.expected b r c a).1 = .negated ↔ b = .negated ∨ r = .negated) ∧
    ((withdrawal.expected b r c a).2 = .established ↔
      b = .established ∧ r = .established ∧ c = .established ∧ a = .established) ∧
    ((withdrawal.expected b r c a).2 = .negated ↔
      b = .negated ∨ r = .negated ∨ c = .negated ∨ a = .negated) := by
  have h (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp [withdrawal, FactStatus.and_eq_established_iff, h, and_assoc, or_assoc]

theorem absence_without_application (d : Absence) (c a : FactStatus) :
    (nonappearance.expected ⟨.established,.negated,.established⟩ d).1 = .established ∧
    withdrawal.expected .established .negated c a = (.negated, .negated) := ⟨rfl, rfl⟩

example : recusal.expected .negated .established .undetermined .negated .established =
    (.undetermined, .established) := rfl

example : advance.expected (fun b => if b = .medical then .established else .undetermined)
    .established .established .undetermined = .undetermined := rfl

example : nonappearance.expected ⟨.negated,.established,.negated⟩
    ⟨.established,.established,.negated⟩ = (.negated,.established) := rfl

example : withdrawal.expected .established .established .established .undetermined =
    (.established, .undetermined) := rfl

-- 逐个锁定主引及全部辅引的位置。
example :
    [publicExceptions.reading, hearing.reading, recusal.reading, recusalReview.reading, benefits.reading,
     advance.reading, advanceReview.reading, nonappearance.reading, mediationCases.reading,
     mediationAccess.reading, protectedInterests.reading, mediationTerms.reading, withdrawal.reading].map
      (fun r => ((r.source.provision.article, r.source.provision.paragraph),
        r.supporting.map (fun s => (s.source.provision.article, s.source.provision.paragraph)))) =
    [((54,"1"),[]), ((54,"1"),[(54,"2")]), ((55,"1"),[(55,"2")]), ((55,"4"),[]), ((57,"1"),[]),
     ((57,"1"),[]), ((57,"2"),[]), ((58,"1"),[]), ((60,"1"),[]),
     ((60,"1"),[]), ((60,"2"),[]), ((60,"2"),[]), ((62,"1"),[])] := rfl

end CnLaw.Semantics.AdministrativeLitigation.HearingApplications
