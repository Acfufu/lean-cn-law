import Init

/-! 第1156、1157条及继承编解释（一）第42条，均按2021年1月1日起施行文本。
只核验外部已认定的事实、方案要求和规范适用，不认定产权、份额或选择裁判方案。 -/
namespace CnLaw.Semantics.EstatePartitionMethods

inductive Evidence where
  | yes | no | pending | conflict
  deriving Repr, DecidableEq

-- 要求合取：冲突优先，其次明确不满足，再其次待核。
def meet (a b : Evidence) : Evidence :=
  match a, b with
  | .conflict, _ => .conflict
  | _, .conflict => .conflict
  | .no, _ => .no
  | _, .no => .no
  | .pending, _ => .pending
  | _, .pending => .pending
  | .yes, .yes => .yes

-- 适用域合取：已确认任一必要条件不成立，即排除本条适用；不裁判其他权利。
def scopeMeet (a b : Evidence) : Evidence :=
  match a, b with
  | .no, _ => .no
  | _, .no => .no
  | _, _ => meet a b

def allThree (a b c : Evidence) : Evidence := meet a (meet b c)

theorem meet_yes_iff (a b : Evidence) :
    meet a b = .yes ↔ a = .yes ∧ b = .yes := by
  cases a <;> cases b <;> decide

theorem meet_conflict_iff (a b : Evidence) :
    meet a b = .conflict ↔ a = .conflict ∨ b = .conflict := by
  cases a <;> cases b <;> decide

theorem scope_meet_yes_iff (a b : Evidence) :
    scopeMeet a b = .yes ↔ a = .yes ∧ b = .yes := by
  cases a <;> cases b <;> decide

theorem all_three_yes_iff (a b c : Evidence) :
    allThree a b c = .yes ↔ a = .yes ∧ b = .yes ∧ c = .yes := by
  simp only [allThree, meet_yes_iff]

-- 第1156条第1款：生产和生活需要作整体事实评价；不得损害遗产效用。
-- 输入已限定为遗产分割方案，不要求有法院介入。
def generalReview (needsBenefit preservesUtility : Evidence) : Evidence :=
  meet needsBenefit preservesUtility

theorem general_review_iff (n u : Evidence) :
    generalReview n u = .yes ↔ n = .yes ∧ u = .yes := by
  exact meet_yes_iff n u

inductive Method where
  | discount | compensation | coOwnership | other
  deriving Repr, DecidableEq

inductive MethodResult where
  | namedCandidate | openUnresolved | outside | pending | conflict
  | inappropriateCompensation
  deriving Repr, DecidableEq

-- 第1156条第2款：仅识别本款列举的备选方法，不选择方案，不作整体合法性判断。
-- unsuitable表示不宜分割；adequate仅在补偿方法下评价是否适当。
def methodRoute (unsuitable : Evidence) (m : Method)
    (adequate : Evidence) : MethodResult :=
  match unsuitable with
  | .no => .outside
  | .pending => .pending
  | .conflict => .conflict
  | .yes =>
    match m with
    | .discount => .namedCandidate
    | .coOwnership => .namedCandidate
    | .other => .openUnresolved
    | .compensation =>
      match adequate with
      | .yes => .namedCandidate
      | .no => .inappropriateCompensation
      | .pending => .pending
      | .conflict => .conflict

theorem method_named_iff (u : Evidence) (m : Method) (a : Evidence) :
    methodRoute u m a = .namedCandidate ↔
      u = .yes ∧ (m = .discount ∨ m = .coOwnership ∨
        (m = .compensation ∧ a = .yes)) := by
  cases u <;> cases m <;> cases a <;> decide

theorem method_outside_iff (u : Evidence) (m : Method) (a : Evidence) :
    methodRoute u m a = .outside ↔ u = .no := by
  cases u <;> cases m <;> cases a <;> decide

theorem method_open_iff (u : Evidence) (m : Method) (a : Evidence) :
    methodRoute u m a = .openUnresolved ↔ u = .yes ∧ m = .other := by
  cases u <;> cases m <;> cases a <;> decide

theorem method_evidence_boundaries (m : Method) (a : Evidence) :
    methodRoute .pending m a = .pending ∧
    methodRoute .conflict m a = .conflict := by
  cases m <;> cases a <;> decide

theorem compensation_evidence_boundaries :
    methodRoute .yes .compensation .no = .inappropriateCompensation ∧
    methodRoute .yes .compensation .pending = .pending ∧
    methodRoute .yes .compensation .conflict = .conflict := by
  decide

theorem named_method_not_general_compliance :
    methodRoute .yes .coOwnership .yes = .namedCandidate ∧
    generalReview .yes .no = .no ∧
    generalReview .pending .yes = .pending ∧
    generalReview .conflict .no = .conflict := by
  decide

-- 解释（一）第42条：类型为外部认定的适用域标签，三类可有交叉。
-- 已确认属于任一列举类别即可；other表示确认不属于三类。
inductive AssetKind where
  | house | production | occupational | other | pending | conflict
  deriving Repr, DecidableEq

def specialAsset (k : AssetKind) : Evidence :=
  match k with
  | .house => .yes
  | .production => .yes
  | .occupational => .yes
  | .other => .no
  | .pending => .pending
  | .conflict => .conflict

def courtScope (judicial : Evidence) (k : AssetKind) : Evidence :=
  scopeMeet judicial (specialAsset k)

-- none仅表示本条不适用；some内部保留证据四值。
def scopedReview (scope result : Evidence) : Option Evidence :=
  match scope with
  | .no => none
  | .pending => some .pending
  | .conflict => some .conflict
  | .yes => some result

theorem scoped_review_yes_iff (s r : Evidence) :
    scopedReview s r = some .yes ↔ s = .yes ∧ r = .yes := by
  cases s <;> cases r <;> decide

theorem special_asset_iff (k : AssetKind) :
    specialAsset k = .yes ↔
      k = .house ∨ k = .production ∨ k = .occupational := by
  cases k <;> decide

theorem court_scope_iff (j : Evidence) (k : AssetKind) :
    courtScope j k = .yes ↔ j = .yes ∧
      (k = .house ∨ k = .production ∨ k = .occupational) := by
  simp only [courtScope, scope_meet_yes_iff, special_asset_iff]

-- useBasis：以有利于发挥使用效益为依据；needsBasis：以继承人实际需要为依据；
-- interests：兼顾各继承人的利益。均由外部评价，不是自动打分或选方法。
def courtReview (j : Evidence) (k : AssetKind)
    (useBasis needsBasis interests : Evidence) : Option Evidence :=
  scopedReview (courtScope j k) (allThree useBasis needsBasis interests)

theorem court_review_iff (j : Evidence) (k : AssetKind) (u n i : Evidence) :
    courtReview j k u n i = some .yes ↔
      (j = .yes ∧ (k = .house ∨ k = .production ∨ k = .occupational)) ∧
      (u = .yes ∧ n = .yes ∧ i = .yes) := by
  simp only [courtReview, scoped_review_yes_iff, court_scope_iff, all_three_yes_iff]

theorem court_nonjudicial (k : AssetKind) (u n i : Evidence) :
    courtReview .no k u n i = none := by
  cases k <;> rfl

theorem court_other_asset (j u n i : Evidence) :
    courtReview j .other u n i = none := by
  cases j <;> rfl

theorem court_interests_omission (k : AssetKind) (h : courtScope .yes k = .yes) :
    courtReview .yes k .yes .yes .no = some .no ∧
    courtReview .yes k .yes .yes .pending = some .pending ∧
    courtReview .yes k .yes .yes .conflict = some .conflict := by
  simp [courtReview, h, scopedReview, allThree, meet]

theorem court_scope_boundaries :
    courtReview .pending .house .yes .yes .yes = some .pending ∧
    courtReview .yes .conflict .yes .yes .yes = some .conflict ∧
    courtReview .yes .production .yes .yes .yes = some .yes ∧
    courtReview .yes .occupational .yes .yes .yes = some .yes ∧
    courtReview .yes .house .yes .yes .yes = some .yes := by
  decide

-- 第1157条：d为配偶死亡，r为生存配偶在死亡后再婚，i为标的系其已继承财产。
def spouseScope (d r i : Evidence) : Evidence := scopeMeet d (scopeMeet r i)

inductive Actor where
  | organization | individual
  deriving Repr, DecidableEq

-- 两个规范效果分别输出；none不表示没有其他处分权。
def dispositionRight (d r i : Evidence) : Option Evidence :=
  scopedReview (spouseScope d r i) .yes

def nonInterferenceDuty (d r i : Evidence) (_who : Actor) : Option Evidence :=
  scopedReview (spouseScope d r i) .yes

-- act为该主体干涉上述处分的事实；some yes表示本条禁止的干涉已确认。
-- some no表示本条适用但确认没有干涉；不输出责任或救济。
def interferenceReview (d r i : Evidence) (_who : Actor)
    (act : Evidence) : Option Evidence :=
  scopedReview (spouseScope d r i) act

theorem spouse_scope_iff (d r i : Evidence) :
    spouseScope d r i = .yes ↔ d = .yes ∧ r = .yes ∧ i = .yes := by
  simp only [spouseScope, scope_meet_yes_iff]

theorem disposition_right_iff (d r i : Evidence) :
    dispositionRight d r i = some .yes ↔ d = .yes ∧ r = .yes ∧ i = .yes := by
  simp [dispositionRight, scoped_review_yes_iff, spouse_scope_iff]

theorem noninterference_duty_iff (d r i : Evidence) (who : Actor) :
    nonInterferenceDuty d r i who = some .yes ↔
      d = .yes ∧ r = .yes ∧ i = .yes := by
  simp [nonInterferenceDuty, scoped_review_yes_iff, spouse_scope_iff]

theorem interference_prohibited_iff (d r i : Evidence) (who : Actor) (act : Evidence) :
    interferenceReview d r i who act = some .yes ↔
      (d = .yes ∧ r = .yes ∧ i = .yes) ∧ act = .yes := by
  simp only [interferenceReview, scoped_review_yes_iff, spouse_scope_iff]

theorem no_remarriage_outside (d i : Evidence) (who : Actor) :
    dispositionRight d .no i = none ∧ nonInterferenceDuty d .no i who = none := by
  cases d <;> cases i <;> cases who <;> decide

theorem protected_without_interference (who : Actor) :
    dispositionRight .yes .yes .yes = some .yes ∧
    nonInterferenceDuty .yes .yes .yes who = some .yes ∧
    interferenceReview .yes .yes .yes who .no = some .no ∧
    interferenceReview .yes .yes .yes who .pending = some .pending ∧
    interferenceReview .yes .yes .yes who .conflict = some .conflict := by
  cases who <;> decide

theorem inherited_property_boundaries (who : Actor) :
    dispositionRight .yes .yes .no = none ∧
    dispositionRight .yes .yes .pending = some .pending ∧
    dispositionRight .yes .yes .conflict = some .conflict ∧
    interferenceReview .yes .yes .no who .yes = none ∧
    interferenceReview .yes .yes .yes who .yes = some .yes := by
  cases who <;> decide

end CnLaw.Semantics.EstatePartitionMethods
