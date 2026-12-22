import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》交易违法罚款及直接责任人员的幅度
2019-12-28 修订公布，2020-03-01 施行。第190至194条及第198条。
https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345

仅查罚款条款。金额用分，以上、以下含本数，不足不含本数。
每次查询同一行为。外部核定主体、转致要件和证据一致性，只有确立才给出幅度。
none 表示不能据本查询给出幅度，不能据此推断免罚。人员查询另核直接责任身份。
-/

namespace CnLaw.Semantics.SecuritiesTradingPenalties
open CnLaw CnLaw.Organization

/-- 第190条。适用前提包括违反转致规定及采用程序化交易。两种影响分别核定。
后两项为行为人和所查直接责任人员的罚款上下限。 -/
@[legal_model] def programTrading :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × Option (Nat × Nat) × Option (Nat × Nat)) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 190 "1"
       "违反本法第四十五条的规定，采取程序化交易影响证券交易所系统安全或者正常交易秩序的，责令改正，并处以五十万元以上五百万元以下的罚款。对直接负责的主管人员和其他直接责任人员给予警告，并处以十万元以上一百万元以下的罚款。"
     methods := [.literal]
     conclusion := "系统安全与正常交易秩序任一受影响即可，直接责任人员另有幅度。"
     scopeNote := "首项单查影响，后两项才合并适用前提。"
     externalFacts := ["适用前提、两种影响、所查者是否为直接负责的主管人员或其他直接责任人员。"] },
   fun scope safety order responsible =>
     let impact := safety.or order
     let applies := scope.and impact
     (impact, if applies = .established then some (50000000, 500000000) else none,
      if applies.and responsible = .established then some (10000000, 100000000) else none)⟩

theorem securities_program_impact (s a b r : FactStatus) :
    (programTrading.expected s a b r).1 =
      if a = .established ∨ b = .established then .established
      else if a = .negated ∧ b = .negated then .negated else .undetermined := by
  cases a <;> cases b <;> rfl

theorem securities_program_bands (s a b r : FactStatus) :
    let ok : Prop := s = .established ∧ (a = .established ∨ b = .established)
    (programTrading.expected s a b r).2 =
      (if ok then some (50000000, 500000000) else none,
       if ok ∧ r = .established then some (10000000, 100000000) else none) := by
  cases s <;> cases a <;> cases b <;> cases r <;> rfl

/-- 第191至194条。首项区分所得倍数档和固定档，另两项为闭区间端点。 -/
@[legal_model] structure GainBand where
  byGain : Bool
  lower : Nat
  upper : Nat
  deriving DecidableEq

/-- 无所得记已核定零分。所得未核定时不得套用固定档。 -/
@[legal_model] def gainBand (threshold : Nat) (scope : FactStatus)
    (gain : Option Nat) : Option GainBand :=
  if scope = .established then
    gain.map fun g =>
      if g < threshold then ⟨false, threshold, threshold * 10⟩ else ⟨true, g, g * 10⟩
  else none

@[legal_model] def insider : LegalModel (FactStatus → Option Nat → Option GainBand) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 191 "1"
       "证券交易内幕信息的知情人或者非法获取内幕信息的人违反本法第五十三条的规定从事内幕交易的，责令依法处理非法持有的证券，没收违法所得，并处以违法所得一倍以上十倍以下的罚款；没有违法所得或者违法所得不足五十万元的，处以五十万元以上五百万元以下的罚款。"
     methods := [.literal]
     conclusion := "无所得或不足50万元用固定档，达到即按所得一至十倍。"
     scopeNote := "只计算行为人的法定罚款幅度，不决定个案处罚。"
     externalFacts := ["知情人或非法获取者违反转致规定从事内幕交易的适用事实及违法所得。"] },
   gainBand 50000000⟩

theorem securities_insider_scale (g : Nat) :
    insider.expected .established (some g) =
      some ⟨decide (50000000 ≤ g), max g 50000000, 10 * max g 50000000⟩ := by
  by_cases h : g < 50000000
  · simp [insider, gainBand, h, Nat.not_le.mpr h, Nat.max_eq_right (Nat.le_of_lt h)]
  · simp [insider, gainBand, h, Nat.le_of_not_lt h, Nat.max_eq_left (Nat.le_of_not_lt h),
          Nat.mul_comm]

/-- 单位实施该违法行为、所查人员负直接责任，两项分别核定。 -/
@[legal_model] def insiderStaff :
    LegalModel (FactStatus → FactStatus → Option (Nat × Nat)) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 191 "1"
       "单位从事内幕交易的，还应当对直接负责的主管人员和其他直接责任人员给予警告，并处以二十万元以上二百万元以下的罚款。"
     methods := [.literal]
     conclusion := "人员罚款有独立幅度，无需以单位违法所得作为计算基数。"
     scopeNote := "限单位违法对应的人员罚款。"
     externalFacts := ["单位违法及所查者是否为直接负责的主管人员或其他直接责任人员。"] },
   fun unit person => if unit.and person = .established then some (20000000, 200000000) else none⟩

theorem securities_insider_staff (u r : FactStatus) :
    insiderStaff.expected u r =
      if u = .established ∧ r = .established then some (20000000, 200000000) else none := by
  cases u <;> cases r <;> rfl

@[legal_model] def manipulation : LegalModel (FactStatus → Option Nat → Option GainBand) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 192 "1"
       "违反本法第五十五条的规定，操纵证券市场的，责令依法处理其非法持有的证券，没收违法所得，并处以违法所得一倍以上十倍以下的罚款；没有违法所得或者违法所得不足一百万元的，处以一百万元以上一千万元以下的罚款。"
     methods := [.literal]
     conclusion := "无所得或不足100万元用固定档，达到即按所得一至十倍。"
     scopeNote := "只计算行为人的法定罚款幅度，不决定个案处罚。"
     externalFacts := ["违反转致规定操纵证券市场的适用事实及违法所得。"] },
   gainBand 100000000⟩

theorem securities_manipulation_scale (g : Nat) :
    manipulation.expected .established (some g) =
      some ⟨decide (100000000 ≤ g), max g 100000000, 10 * max g 100000000⟩ := by
  by_cases h : g < 100000000
  · simp [manipulation, gainBand, h, Nat.not_le.mpr h, Nat.max_eq_right (Nat.le_of_lt h)]
  · simp [manipulation, gainBand, h, Nat.le_of_not_lt h, Nat.max_eq_left (Nat.le_of_not_lt h),
          Nat.mul_comm]

/-- 单位实施该违法行为、所查人员负直接责任，两项分别核定。 -/
@[legal_model] def manipulationStaff :
    LegalModel (FactStatus → FactStatus → Option (Nat × Nat)) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 192 "1"
       "单位操纵证券市场的，还应当对直接负责的主管人员和其他直接责任人员给予警告，并处以五十万元以上五百万元以下的罚款。"
     methods := [.literal]
     conclusion := "人员罚款有独立幅度，无需以单位违法所得作为计算基数。"
     scopeNote := "限单位违法对应的人员罚款。"
     externalFacts := ["单位违法及所查者是否为直接负责的主管人员或其他直接责任人员。"] },
   fun unit person => if unit.and person = .established then some (50000000, 500000000) else none⟩

theorem securities_manipulation_staff (u r : FactStatus) :
    manipulationStaff.expected u r =
      if u = .established ∧ r = .established then some (50000000, 500000000) else none := by
  cases u <;> cases r <;> rfl

@[legal_model] def misinformation : LegalModel (FactStatus → Option Nat → Option GainBand) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 193 "1"
       "违反本法第五十六条第一款、第三款的规定，编造、传播虚假信息或者误导性信息，扰乱证券市场的，没收违法所得，并处以违法所得一倍以上十倍以下的罚款；没有违法所得或者违法所得不足二十万元的，处以二十万元以上二百万元以下的罚款。"
     methods := [.literal]
     conclusion := "无所得或不足20万元用固定档，达到即按所得一至十倍。"
     scopeNote := "只计算行为人的法定罚款幅度，不决定个案处罚。"
     externalFacts := ["违反转致规定编造、传播虚假信息或者误导性信息并扰乱证券市场的适用事实及违法所得。"] },
   gainBand 20000000⟩

theorem securities_misinformation_scale (g : Nat) :
    misinformation.expected .established (some g) =
      some ⟨decide (20000000 ≤ g), max g 20000000, 10 * max g 20000000⟩ := by
  by_cases h : g < 20000000
  · simp [misinformation, gainBand, h, Nat.not_le.mpr h, Nat.max_eq_right (Nat.le_of_lt h)]
  · simp [misinformation, gainBand, h, Nat.le_of_not_lt h, Nat.max_eq_left (Nat.le_of_not_lt h),
          Nat.mul_comm]

@[legal_model] def clientHarm : LegalModel (FactStatus → Option Nat → Option GainBand) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 194 "1"
       "证券公司及其从业人员违反本法第五十七条的规定，有损害客户利益的行为的，给予警告，没收违法所得，并处以违法所得一倍以上十倍以下的罚款；没有违法所得或者违法所得不足十万元的，处以十万元以上一百万元以下的罚款"
     methods := [.literal]
     conclusion := "无所得或不足10万元用固定档，达到即按所得一至十倍。"
     scopeNote := "只计算行为人的法定罚款幅度，不决定个案处罚。"
     externalFacts := ["证券公司或其从业人员违反转致规定且有损害客户利益的行为的适用事实及违法所得。"] },
   gainBand 10000000⟩

theorem securities_clientharm_scale (g : Nat) :
    clientHarm.expected .established (some g) =
      some ⟨decide (10000000 ≤ g), max g 10000000, 10 * max g 10000000⟩ := by
  by_cases h : g < 10000000
  · simp [clientHarm, gainBand, h, Nat.not_le.mpr h, Nat.max_eq_right (Nat.le_of_lt h)]
  · simp [clientHarm, gainBand, h, Nat.le_of_not_lt h, Nat.max_eq_left (Nat.le_of_not_lt h),
          Nat.mul_comm]

/-- 四档均要求适用事实确立、所得已核，任一缺失均不给出区间。 -/
theorem securities_gain_missing (s : FactStatus) (g : Option Nat) :
    (insider.expected s g = none ↔ s ≠ .established ∨ g = none) ∧
    (manipulation.expected s g = none ↔ s ≠ .established ∨ g = none) ∧
    (misinformation.expected s g = none ↔ s ≠ .established ∨ g = none) ∧
    (clientHarm.expected s g = none ↔ s ≠ .established ∨ g = none) := by
  cases s <;> cases g <;>
    simp [insider, manipulation, misinformation, clientHarm, gainBand]

/-- 每一法定门槛的前一分、等值和后一分。等值时金额相同，计罚依据已变。 -/
theorem securities_gain_switch (f : FactStatus → Option Nat → Option GainBand) (t : Nat)
    (h : (f, t) ∈ [(insider.expected, 50000000), (manipulation.expected, 100000000),
                   (misinformation.expected, 20000000), (clientHarm.expected, 10000000)]) :
    f .established (some (t - 1)) = some ⟨false, t, 10 * t⟩ ∧
    f .established (some t) = some ⟨true, t, 10 * t⟩ ∧
    f .established (some (t + 1)) = some ⟨true, t + 1, 10 * t + 10⟩ := by
  simp only [List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at h
  rcases h with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ <;> decide

/-- 第198条。同一项义务完全未履行与已有履行但不合规定互斥。
首项单查履行缺陷。后两项分别给出证券公司幅度、直接责任人员上限。 -/
@[legal_model] def suitability :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × Option (Nat × Nat) × Option Nat) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 198 "1"
       "证券公司违反本法第八十八条的规定未履行或者未按照规定履行投资者适当性管理义务的，责令改正，给予警告，并处以十万元以上一百万元以下的罚款。对直接负责的主管人员和其他直接责任人员给予警告，并处以二十万元以下的罚款。"
     methods := [.literal]
     conclusion := "两种失履方式任一足够。人员条款仅给上限，不能套用公司下限。"
     scopeNote := "按同一项具体履行事实查询，两种互斥记录同时肯定退回核对。"
     assumptions := ["将未按规定履行中的完全未履行归入第一项。"]
     externalFacts := ["证券公司及转致规定适用前提、完全未履行、履行不合规定、直接责任人员身份。"] },
   fun scope omitted defective responsible =>
     let failure := if omitted.and defective = .established then FactStatus.undetermined
                    else omitted.or defective
     let applies := scope.and failure
     (failure, if applies = .established then some (10000000, 100000000) else none,
      if applies.and responsible = .established then some 20000000 else none)⟩

theorem securities_suitability_failure (s a b r : FactStatus) :
    (suitability.expected s a b r).1 =
      if (a = .established ∧ b ≠ .established) ∨ (b = .established ∧ a ≠ .established)
      then .established else if a = .negated ∧ b = .negated then .negated else .undetermined := by
  cases a <;> cases b <;> rfl

theorem securities_suitability_bands (s a b r : FactStatus) :
    let ok := s = .established ∧
      ((a = .established ∧ b ≠ .established) ∨ (b = .established ∧ a ≠ .established))
    (suitability.expected s a b r).2 =
      (if ok then some (10000000, 100000000) else none,
       if ok ∧ r = .established then some 20000000 else none) := by
  cases s <;> cases a <;> cases b <;> cases r <;> rfl

example : suitability.expected .established .established .established .established =
    (.undetermined, none, none) := rfl
example : programTrading.expected .undetermined .established .negated .established =
    (.established, none, none) := rfl
example : insider.expected .established (some 0) = some ⟨false, 50000000, 500000000⟩ := rfl

example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun s =>
        (s.provision.article, s.provision.paragraph)
    [programTrading.reading, insider.reading, insiderStaff.reading, manipulation.reading,
     manipulationStaff.reading, misinformation.reading, clientHarm.reading,
     suitability.reading].map positions =
      [[(190,"1")], [(191,"1")], [(191,"1")], [(192,"1")], [(192,"1")],
       [(193,"1")], [(194,"1")], [(198,"1")]] := rfl

end CnLaw.Semantics.SecuritiesTradingPenalties
