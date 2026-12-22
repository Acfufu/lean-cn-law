import CnLaw.Semantics.CivilCommercial.Succession.WillFormalityRequirements
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# 遗书按自书遗嘱对待的条件及边界

规范依据（均自 2021 年 1 月 1 日起施行）：
- 《中华人民共和国民法典》第 1134 条。
- 最高人民法院关于适用《中华人民共和国民法典》继承编的解释（一）
  （法释〔2020〕23 号）第 27 条。

分别核验第 27 条明示条件及第 1134 条自书遗嘱形式条件。
保留可以对待的裁量性质，不判定遗嘱最终效力。

第 27 条未明示亲笔书写条件，但不能据此直接推断免除
第 1134 条的亲笔书写要求。两项核验结果不一致时交法学复核。

以遗书中的具体内容为核验单位，不将整份遗书当然视为遗嘱。
事实认定、证据采信、行为能力及其他实体效力问题均由外部审查。
-/

namespace CnLaw.Semantics.LastLetter

open CnLaw.Semantics.WillFormalityRequirements

/-- 外部事实核验状态：已确认、已否定、尚待核验。 -/
@[legal_auxiliary "三态证据核验载体，不是民法典第1134条明列类别"]
inductive Finding where
  | yes
  | no
  | pending
  deriving Repr, DecidableEq

/-- 合取核验：确定不满足优先于待核；全部满足才确认满足。 -/
@[legal_auxiliary "三态合取证据运算，不自行创设法律要件"]
def both : Finding → Finding → Finding
  | .no, _ => .no
  | _, .no => .no
  | .yes, .yes => .yes
  | _, _ => .pending

@[legal_auxiliary "将三态核验结果投影为布尔确认标志的通用转换"]
def confirmed : Finding → Bool
  | .yes => true
  | _ => false

/-- 遗书共享的形式事实。日期 none 表示已查明缺项。 -/
@[legal_model]
structure LetterForm where
  handwriting : Finding
  signed : Finding
  date : WillDate
  deriving Repr, DecidableEq

/-- 遗书中特定内容的事实与证据状态。

noContraryEvidence 的 yes 表示已核验无相反证据，
no 表示存在相反证据，pending 表示尚未完成相关核验。
相反证据是否成立及影响哪些内容，由外部审查确定。
-/
@[legal_model]
structure LetterContent where
  postDeathPersonalDisposition : Finding
  trueIntent : Finding
  noContraryEvidence : Finding
  deriving Repr, DecidableEq

/-- 复用既有年月日完整性核验，不验证公历日期合法性。 -/
@[legal_model]
def dateFact (d : WillDate) : Finding :=
  if hasCompleteYMD d then .yes else .no

/-- 第 27 条明示条件的独立核验。
yes 仅表示明示条件满足，不表示已认定遗嘱有效。 -/
@[legal_model]
def literal27 (f : LetterForm) (c : LetterContent) : Finding :=
  both c.postDeathPersonalDisposition
    (both c.trueIntent
      (both f.signed
        (both (dateFact f.date) c.noContraryEvidence)))

/-- 第 1134 条形式要件核验，复用既有自书遗嘱模型。
false 包含已确认不满足及尚未确认满足，不等于遗嘱无效。 -/
@[legal_model]
def formal1134 (f : LetterForm) : Bool :=
  isFormallyValidWill
    (.holographic (confirmed f.handwriting) (confirmed f.signed) f.date)

/-- 专题核验结果，而非遗嘱效力裁判。 -/
@[legal_auxiliary "遗书按自书遗嘱对待的四态核验输出，非民法典第1134条明列类别"]
inductive Treatment where
  | unmet
  | pending
  | mayTreat
  | legalReview
  deriving Repr, DecidableEq

/-- 明示条件满足后仍独立核验第 1134 条。

mayTreat 保留可以按自书遗嘱对待的裁量；
legalReview 保留亲笔条件未确认时的法学复核边界。
unmet 仅表示本专题路径的明示条件未满足。
-/
@[legal_model]
def assess (f : LetterForm) (c : LetterContent) : Treatment :=
  match literal27 f c with
  | .no => .unmet
  | .pending => .pending
  | .yes =>
      if formal1134 f then .mayTreat else .legalReview

/-- 逐项核验，不把符合条件的部分扩张至其他内容。 -/
@[legal_model]
def assessLetter (f : LetterForm)
    (items : List LetterContent) : List Treatment :=
  items.map (assess f)

/-! ## 基础核验定理 -/

@[legal_auxiliary "三态证据合取的纯代数引理，不另设法律命题"]
theorem both_yes_iff (a b : Finding) :
    both a b = .yes ↔ a = .yes ∧ b = .yes := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三态证据合取的纯代数引理，不另设法律命题"]
theorem both_no_iff (a b : Finding) :
    both a b = .no ↔ a = .no ∨ b = .no := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三态证据载体的纯代数引理，不另设法律命题"]
theorem finding_pending_iff (a : Finding) :
    a = .pending ↔ a ≠ .yes ∧ a ≠ .no := by
  cases a <;> decide

theorem dateFact_yes_iff (d : WillDate) :
    dateFact d = .yes ↔ hasCompleteYMD d = true := by
  cases h : hasCompleteYMD d <;> simp [dateFact, h]

theorem dateFact_no_iff (d : WillDate) :
    dateFact d = .no ↔ hasCompleteYMD d = false := by
  cases h : hasCompleteYMD d <;> simp [dateFact, h]

/-! ## 第 27 条与第 1134 条并列核验 -/

/-- 第 27 条全部明示条件的全称充要定理。 -/
theorem literal27_yes_iff (f : LetterForm) (c : LetterContent) :
    literal27 f c = .yes ↔
      c.postDeathPersonalDisposition = .yes ∧
      c.trueIntent = .yes ∧
      f.signed = .yes ∧
      hasCompleteYMD f.date = true ∧
      c.noContraryEvidence = .yes := by
  simp only [literal27, both_yes_iff, dateFact_yes_iff]

/-- 第 27 条任一明示条件确定不满足的全称充要定理。 -/
theorem literal27_no_iff (f : LetterForm) (c : LetterContent) :
    literal27 f c = .no ↔
      c.postDeathPersonalDisposition = .no ∨
      c.trueIntent = .no ∨
      f.signed = .no ∨
      hasCompleteYMD f.date = false ∨
      c.noContraryEvidence = .no := by
  simp only [literal27, both_no_iff, dateFact_no_iff]

/-- 明示条件待核，不能作为全部满足或者确定不满足处理。 -/
theorem literal27_pending_iff (f : LetterForm) (c : LetterContent) :
    literal27 f c = .pending ↔
      ¬ (c.postDeathPersonalDisposition = .yes ∧
         c.trueIntent = .yes ∧
         f.signed = .yes ∧
         hasCompleteYMD f.date = true ∧
         c.noContraryEvidence = .yes) ∧
      ¬ (c.postDeathPersonalDisposition = .no ∨
         c.trueIntent = .no ∨
         f.signed = .no ∨
         hasCompleteYMD f.date = false ∨
         c.noContraryEvidence = .no) := by
  simp only [finding_pending_iff, ne_eq, literal27_yes_iff, literal27_no_iff]

/-- 第 1134 条：亲笔书写、本人签名及完整年月日
三项均经确认，才通过自书遗嘱形式核验。 -/
theorem art1134_form_iff (f : LetterForm) :
    formal1134 f = true ↔
      f.handwriting = .yes ∧
      f.signed = .yes ∧
      hasCompleteYMD f.date = true := by
  cases hh : f.handwriting <;> cases hs : f.signed <;>
    simp [formal1134, isFormallyValidWill, confirmed, hh, hs]

/-- 第 27 条明示条件核验本身不随亲笔书写事实改变。
这不是免除第 1134 条亲笔要求的法律结论。 -/
theorem literal27_handwriting_independent
    (f : LetterForm) (c : LetterContent) (hw : Finding) :
    literal27 { f with handwriting := hw } c = literal27 f c := by
  rfl

/-- 可以对待仅在两项核验均通过时由本模型输出。 -/
theorem assessment_may_treat_iff (f : LetterForm) (c : LetterContent) :
    assess f c = .mayTreat ↔
      literal27 f c = .yes ∧ formal1134 f = true := by
  cases h : literal27 f c <;> cases hf : formal1134 f <;>
    simp [assess, h, hf]

theorem assessment_unmet_iff (f : LetterForm) (c : LetterContent) :
    assess f c = .unmet ↔ literal27 f c = .no := by
  cases h : literal27 f c <;> cases hf : formal1134 f <;>
    simp [assess, h, hf]

theorem assessment_pending_iff (f : LetterForm) (c : LetterContent) :
    assess f c = .pending ↔ literal27 f c = .pending := by
  cases h : literal27 f c <;> cases hf : formal1134 f <;>
    simp [assess, h, hf]

/-- 第 27 条明示条件满足但第 1134 条形式核验未通过，
必须保留为本模型的法学复核分支。 -/
theorem assessment_review_iff (f : LetterForm) (c : LetterContent) :
    assess f c = .legalReview ↔
      literal27 f c = .yes ∧ formal1134 f = false := by
  cases h : literal27 f c <;> cases hf : formal1134 f <;>
    simp [assess, h, hf]

/-- 在第 27 条明示条件满足时，复核分支精确对应
亲笔书写未获确认，包括确定非亲笔与亲笔事实待核。 -/
theorem handwriting_review_iff (f : LetterForm) (c : LetterContent) :
    assess f c = .legalReview ↔
      literal27 f c = .yes ∧ f.handwriting ≠ .yes := by
  rw [assessment_review_iff]
  constructor
  · rintro ⟨hl, hf⟩
    refine ⟨hl, ?_⟩
    intro hw
    have hc := (literal27_yes_iff f c).1 hl
    have ht := (art1134_form_iff f).2
      ⟨hw, hc.2.2.1, hc.2.2.2.1⟩
    simp [ht] at hf
  · rintro ⟨hl, hw⟩
    refine ⟨hl, ?_⟩
    cases hf : formal1134 f with
    | false => rfl
    | true => exact False.elim (hw ((art1134_form_iff f).1 hf).1)

/-! ## 证据变化、缺项与部分内容适用 -/

/-- 固定其他四项明示条件，仅改变相反证据核验状态，
分别产生满足、不满足和待核结果。 -/
theorem contrary_evidence_switch (f : LetterForm) (c : LetterContent)
    (hd : c.postDeathPersonalDisposition = .yes)
    (hi : c.trueIntent = .yes)
    (hs : f.signed = .yes)
    (ht : hasCompleteYMD f.date = true) :
    literal27 f { c with noContraryEvidence := .yes } = .yes ∧
    literal27 f { c with noContraryEvidence := .no } = .no ∧
    literal27 f { c with noContraryEvidence := .pending } = .pending := by
  simp [literal27, dateFact, both, hd, hi, hs, ht]

/-- 在第 1134 条形式条件确认满足时，仅改变相反证据
即可使对待路径在可以对待、不满足、待核之间切换。 -/
theorem contrary_evidence_treatment_switch
    (f : LetterForm) (c : LetterContent)
    (hd : c.postDeathPersonalDisposition = .yes)
    (hi : c.trueIntent = .yes)
    (hf : formal1134 f = true) :
    assess f { c with noContraryEvidence := .yes } = .mayTreat ∧
    assess f { c with noContraryEvidence := .no } = .unmet ∧
    assess f { c with noContraryEvidence := .pending } = .pending := by
  have hc := (art1134_form_iff f).1 hf
  have he := contrary_evidence_switch f c hd hi hc.2.1 hc.2.2
  exact ⟨
    (assessment_may_treat_iff _ _).2 ⟨he.1, hf⟩,
    (assessment_unmet_iff _ _).2 he.2.1,
    (assessment_pending_iff _ _).2 he.2.2⟩

/-- 年、月、日任一项确定缺失，两条规范的相关核验
均不能确认满足，不受其他事实状态影响。 -/
theorem missing_date_blocks_both (f : LetterForm) (c : LetterContent)
    (h : f.date.year = none ∨ f.date.month = none ∨ f.date.day = none) :
    literal27 f c = .no ∧ formal1134 f = false := by
  have hd : hasCompleteYMD f.date = false := by
    rcases h with hy | hm | hz <;>
      simp [hasCompleteYMD, *]
  simp [literal27_no_iff, formal1134, isFormallyValidWill, hd]

/-- 逐项核验支持任意列表拼接，结果不向其他内容扩张。 -/
theorem assessLetter_append (f : LetterForm)
    (xs ys : List LetterContent) :
    assessLetter f (xs ++ ys) =
      assessLetter f xs ++ assessLetter f ys := by
  simp [assessLetter, List.map_append]

/-- 在任意前后内容之间，符合两项核验的内容可以对待，
不涉及死后个人财产处分的另一项内容不因此纳入该路径。 -/
theorem partial_content_treatment (f : LetterForm)
    (a b : LetterContent) (beforeItems afterItems : List LetterContent)
    (ha : literal27 f a = .yes)
    (hf : formal1134 f = true)
    (hb : b.postDeathPersonalDisposition = .no) :
    assessLetter f (beforeItems ++ [a, b] ++ afterItems) =
      assessLetter f beforeItems ++
        [.mayTreat, .unmet] ++ assessLetter f afterItems := by
  have h1 : assess f a = .mayTreat :=
    (assessment_may_treat_iff f a).2 ⟨ha, hf⟩
  have h2 : assess f b = .unmet :=
    (assessment_unmet_iff f b).2
      ((literal27_no_iff f b).2 (Or.inl hb))
  simp [assessLetter, List.map_append, h1, h2]

/-! ## 非空边界及反例 -/

/-- 固定同一遗书的形式及内容，只改变相反证据状态。
无相反证据与尚未核验相反证据并不等价。 -/
theorem contrary_evidence_examples :
    let f : LetterForm := ⟨.yes, .yes, ⟨some 2021, some 6, some 1⟩⟩
    let c : LetterContent := ⟨.yes, .yes, .yes⟩
    assess f c = .mayTreat ∧
    assess f { c with noContraryEvidence := .no } = .unmet ∧
    assess f { c with noContraryEvidence := .pending } = .pending := by
  decide

/-- 反例：第 27 条明示条件满足不蕴含第 1134 条形式满足。
明确非亲笔与亲笔待核均保留复核，不推导遗嘱有效或无效。 -/
theorem handwriting_boundary_examples :
    let f : LetterForm := ⟨.no, .yes, ⟨some 2021, some 6, some 1⟩⟩
    let c : LetterContent := ⟨.yes, .yes, .yes⟩
    literal27 f c = .yes ∧
    formal1134 f = false ∧
    assess f c = .legalReview ∧
    assess { f with handwriting := .pending } c = .legalReview ∧
    assess { f with handwriting := .yes } c = .mayTreat := by
  decide

/-- 其他条件全部满足时，分别缺年、缺月、缺日仍不满足。 -/
theorem missing_date_examples :
    let c : LetterContent := ⟨.yes, .yes, .yes⟩
    assess ⟨.yes, .yes, ⟨none, some 6, some 1⟩⟩ c = .unmet ∧
    assess ⟨.yes, .yes, ⟨some 2021, none, some 1⟩⟩ c = .unmet ∧
    assess ⟨.yes, .yes, ⟨some 2021, some 6, none⟩⟩ c = .unmet := by
  decide

/-- 反例：同一遗书中可对待、不适用及待核内容可以并存。
空内容列表也不会生成任何可以对待的内容。 -/
theorem mixed_content_examples :
    let f : LetterForm := ⟨.yes, .yes, ⟨some 2021, some 6, some 1⟩⟩
    let c : LetterContent := ⟨.yes, .yes, .yes⟩
    assessLetter f
      [c, { c with postDeathPersonalDisposition := .no },
        { c with trueIntent := .pending }] =
      [.mayTreat, .unmet, .pending] ∧
    assessLetter f [] = [] := by
  decide

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 1134 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def lastLetterBinding :
    LegalModel ((WillDate → Finding) × (LetterForm → LetterContent → Finding) ×
      (LetterForm → Bool) × (LetterForm → LetterContent → Treatment) ×
      (LetterForm → List LetterContent → List Treatment)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 1134, "1"⟩,
      "自书遗嘱由遗嘱人亲笔书写，签名，注明年、月、日。"⟩
    "第1134条规定自书遗嘱须亲笔书写、签名并注明年月日；本模块并列核验继承编解释（一）第27条遗书条款与第1134条形式要件。"
    "亲笔书写未确认时保留 legalReview 分支，不自行认定遗嘱有效或无效。"
    (dateFact, literal27, formal1134, assess, assessLetter)
    (methods := [.literal, .systematic])
    (externalFacts := ["亲笔书写、本人签名、年月日完整性及遗书内容真实意思与相反证据。"])

/-- 《民法典》第 1134 条（自书遗嘱三项法定形式要件）的规范要素。 -/
@[legal_model, legal_non_action]
inductive Art1134NormClause where
  | handwrittenByTestator
  | testatorSignature
  | ymdDateNotation
  deriving DecidableEq, Repr

@[legal_model] def art1134Clauses : LegalModel (List Art1134NormClause) :=
  lastLetterBinding.withExpected
    [.handwrittenByTestator, .testatorSignature, .ymdDateNotation]
    "第1134条明列自书遗嘱由遗嘱人亲笔书写、签名、注明年月日三项要件。"
    "对应全国库第1134条第1款义务记录。"

@[legal_model] def art1134Mapping : EnumerationMapping art1134Clauses :=
  art1134Clauses.mapAtoms
    [("自书遗嘱由遗嘱人亲笔书写", .handwrittenByTestator),
     ("签名", .testatorSignature),
     ("注明年、月、日", .ymdDateNotation)]

@[norm_projection] def art1134Projection : EnumerationProjection art1134Clauses :=
  art1134Mapping.statement .duty "遗嘱人"
    (decode := art1134Mapping.decodeSplit "，" "" "")
    (variants := [(fun t => t.replace "亲笔书写" "他人代书", none)])
    (wrongActors := ["见证人"])

end CnLaw.Semantics.LastLetter
