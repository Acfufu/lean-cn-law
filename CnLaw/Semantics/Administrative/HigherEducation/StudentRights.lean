import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国高等教育法》学生资助、活动和学业结果
2018-12-29 第二次修正并施行。第54至58条、第20条第1款、第22条第2款。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html

先查申请和实际受助，再区分活动权限与限制，最后分别核验毕业、发证和学位申请。
每次核验同一人、同一事项。主体适用性包含证据一致性，材料冲突填未定。
否定只表示所查条件不具备。主体不适用或未核时不作实体结论。
-/

namespace CnLaw.Semantics.HigherEducation.StudentRights
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取取得肯定值的逻辑等价式"]
private theorem eitherKnown (x y : FactStatus) :
    x.or y = .established ↔ x = .established ∨ y = .established := by
  cases x <;> cases y <;> decide

/-- 按单项请求核对种类。两类请求可以分别提出。 -/
@[legal_model] def aidRequest :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 54 "2"
        "家庭经济困难的学生，可以申请补助或者减免学费。"
     methods := [.literal]
     conclusion := "家庭经济困难的学生可以申请补助，也可以申请学费减免。"
     scopeNote := "限高校学生，只判断请求有无本款依据，不判获批或免缴。"
     externalFacts := ["学生身份、家庭困难、请求是否属于补助或学费减免。"] },
   fun student hardship subsidy tuition =>
     if student = .established then hardship.and (subsidy.or tuition) else .undetermined⟩

theorem campus_aid_request_iff (h s t : FactStatus) :
    aidRequest.expected .established h s t = .established ↔
      h = .established ∧ (s = .established ∨ t = .established) := by
  cases h <;> cases s <;> cases t <;> decide

theorem campus_aid_scope (p h s t : FactStatus) (hp : p ≠ .established) :
    aidRequest.expected p h s t = .undetermined := by
  simp [aidRequest, hp]

/-- 奖励对象可重叠，核对的是列入范围，不是实际获奖。 -/
@[legal_model] def awardGroup :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 55 "1"
        "国家设立奖学金，并鼓励高等学校、企业事业组织、社会团体以及其他社会组织和个人按照国家有关规定设立各种形式的奖学金，对品学兼优的学生、国家规定的专业的学生以及到国家规定的地区工作的学生给予奖励。"
     methods := [.literal]
     conclusion := "品学兼优、就读国家规定专业、到国家规定地区工作分别构成奖励对象依据。"
     scopeNote := "只查学生是否属于所列对象，不推定具体奖学金的评选结果。"
     externalFacts := ["学生身份、品学、国家指定的专业和工作地区及个人符合情况。"] },
   fun student merit program work =>
     if student = .established then merit.or (program.or work) else .undetermined⟩

theorem campus_award_routes (m p w : FactStatus) :
    awardGroup.expected .established m p w = .established ↔
      m = .established ∨ p = .established ∨ w = .established := by
  cases m <;> cases p <;> cases w <;> decide

/-- 核对国家设立的三项是否齐备。社会助学金不能替代其中任一项。 -/
@[legal_model] def aidProvision : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 55 "2"
        "国家设立高等学校学生勤工助学基金和贷学金，并鼓励高等学校、企业事业组织、社会团体以及其他社会组织和个人设立各种形式的助学金，对家庭经济困难的学生提供帮助。"
     supporting := [⟨awardGroup.reading.source, .relatedProvision, "第1款另有国家设立奖学金的要求。"⟩]
     methods := [.literal]
     conclusion := "国家设立奖学金、勤工助学基金和贷学金，三者并列。对其他主体设立助学金用鼓励措辞。"
     scopeNote := "仅查国家设立事项，不推定学生已经得到帮助。"
     externalFacts := ["三项分别设立的事实。"] },
   fun award fund loans => award.and (fund.and loans)⟩

theorem campus_fund_and_loans (a f l : FactStatus) :
    aidProvision.expected a f l = .established ↔
      a = .established ∧ f = .established ∧ l = .established := by
  simp only [aidProvision, FactStatus.and_eq_established_iff]

/-- 前项按每种资助分别发生相应义务，后项把两种资助同时取得作为触发条件。 -/
@[legal_model] def aidDuty :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 55 "3"
        "获得贷学金及助学金的学生，应当履行相应的义务。"
     methods := [.literal]
     conclusion := "按相应二字逐类对应，获得任一项即可触发相应义务。另检验将及理解为兼获的读法。"
     scopeNote := "仅比较本款触发范围，不选择读法，不判断合同义务、服务内容或实际履行。"
     externalFacts := ["学生身份、实际获得贷学金和助学金的情况。"] },
   fun student loan grant =>
     if student = .established then (loan.or grant, loan.and grant)
     else (.undetermined, .undetermined)⟩

/-- 逐项读法取三值析取。双获时仍成立，改成两项均否会违反本定理和下一定理。 -/
theorem campus_aid_either_result (l g : FactStatus) :
    (aidDuty.expected .established l g).1 = l.or g := by
  rfl

/-- 兼获读法取三值合取。已获一项而另一项待核时，兼获仍待核。 -/
theorem campus_aid_both_result (l g : FactStatus) :
    (aidDuty.expected .established l g).2 = l.and g := by
  rfl

/-- 只把两个确定且相反的结果算作分歧。 -/
theorem campus_aid_opposite_iff (l g : FactStatus) :
    aidDuty.expected .established l g = (.established, .negated) ↔
      (l = .established ∧ g = .negated) ∨ (l = .negated ∧ g = .established) := by
  have results : aidDuty.expected .established l g = (l.or g, l.and g) :=
    Prod.ext (campus_aid_either_result l g) (campus_aid_both_result l g)
  rw [results]
  cases l <;> cases g <;> decide

theorem campus_aid_disagreement :
    Interpretation.DisagreeOn
      (fun x : FactStatus × FactStatus => x.1 ≠ .undetermined ∧ x.2 ≠ .undetermined)
      (fun x => (aidDuty.expected .established x.1 x.2).1 = .established)
      (fun x => (aidDuty.expected .established x.1 x.2).2 = .established) := by
  refine ⟨(.established, .negated), by decide, Or.inl ?_⟩
  dsimp only
  rw [(campus_aid_opposite_iff .established .negated).mpr (by decide)]
  decide

theorem campus_request_before_receipt (h : FactStatus) :
    aidRequest.expected .established h .established .negated = h ∧
    aidDuty.expected .established .undetermined .negated = (.undetermined, .negated) := by
  cases h <;> decide

/-- 所查活动属于社会服务或勤工助学。分别给出符合参加条件、触及学业禁限。 -/
@[legal_model] def participation :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 56 "1"
        "高等学校的学生在课余时间可以参加社会服务和勤工助学活动，但不得影响学业任务的完成。"
     methods := [.literal]
     conclusion := "课余且不影响完成学业任务才符合参加条件。禁限另看对完成学业任务的影响。"
     scopeNote := "仅核高校学生参加这两类活动，不从课内参加直接推定学业受影响。"
     externalFacts := ["主体与活动是否适用、是否课余、是否影响学业任务完成。"] },
   fun applicable spare harms =>
     if applicable = .established then (spare.and harms.not, harms)
     else (.undetermined, .undetermined)⟩

theorem campus_activity_limits (s h : FactStatus) :
    ((participation.expected .established s h).1 = .established ↔
      s = .established ∧ h = .negated) ∧
    participation.expected .established .negated h = (.negated, h) := by
  cases s <;> cases h <;> decide

/-- 任何时段都据实核对影响。课余且确有影响时，第二项改否会漏报禁限。 -/
theorem campus_activity_harm (s h : FactStatus) :
    (participation.expected .established s h).2 = h := by
  rfl

theorem campus_activity_out_of_scope (app s h : FactStatus) (ha : app ≠ .established) :
    participation.expected app s h = (.undetermined, .undetermined) := by
  cases app <;> first | rfl | exact (ha rfl).elim

/-- 第一项查组织学生团体的校内范围，第二项查该团体活动的约束。 -/
@[legal_model] def association :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 57 "1"
        "高等学校的学生，可以在校内组织学生团体。学生团体在法律、法规规定的范围内活动，服从学校的领导和管理。"
     methods := [.literal]
     conclusion := "学生在校内组织团体的依据与团体活动受法律法规、学校领导和管理的约束分别检查。"
     scopeNote := "限高校学生及其学生团体。校内指组织地点，不额外限制活动地点。"
     externalFacts := ["主体适用、组织地点、活动是否在法定范围、是否服从领导和管理。"] },
   fun applicable campus lawful led managed =>
     if applicable = .established then (campus, lawful.and (led.and managed))
     else (.undetermined, .undetermined)⟩

/-- 组织依据只看是否校内。即使活动完全合规，校外组织时第一项恒为是也会误判。 -/
theorem campus_group_location (c l a m : FactStatus) :
    (association.expected .established c l a m).1 = c := by
  rfl

theorem campus_group_out_of_scope (app c l a m : FactStatus) (ha : app ≠ .established) :
    association.expected app c l a m = (.undetermined, .undetermined) := by
  cases app <;> first | rfl | exact (ha rfl).elim

theorem campus_group_requirements (c l a m : FactStatus) :
    (association.expected .established c l a m).2 = .established ↔
      l = .established ∧ a = .established ∧ m = .established := by
  exact (FactStatus.and_eq_established_iff l _).trans
    (and_congr_right fun _ => FactStatus.and_eq_established_iff a m)

theorem campus_group_management_pending (a : FactStatus) :
    association.expected .established .established .established .established a =
      (.established, a) := by cases a <;> rfl

/-- 同一学生的毕业审查。期限核对的是学完规定课程是否在适用期限内。 -/
@[legal_model] structure Study where
  conduct : FactStatus
  withinTerm : FactStatus
  courses : FactStatus
  grades : FactStatus
  credits : FactStatus

@[legal_model] def graduation : LegalModel (FactStatus → Study → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 58 "1"
        "高等学校的学生思想品德合格，在规定的修业年限内学完规定的课程，成绩合格或者修满相应的学分，准予毕业。"
     methods := [.literal]
     conclusion := "品德合格、在规定年限内学完规定课程是共同条件。成绩合格和修满相应学分择一。"
     scopeNote := "只查高校学生毕业条件。未完成课程时不需要假设一个完成日期。"
     externalFacts := ["学生身份、品德、适用修业期限及课程完成情况、成绩和学分。"] },
   fun student r =>
     if student = .established then
       (r.conduct.and (r.withinTerm.and r.courses)).and (r.grades.or r.credits)
     else .undetermined⟩

theorem campus_graduation_iff (r : Study) :
    graduation.expected .established r = .established ↔
      (r.conduct = .established ∧ r.withinTerm = .established ∧ r.courses = .established) ∧
      (r.grades = .established ∨ r.credits = .established) := by
  simp only [graduation, ite_true, FactStatus.and_eq_established_iff, eitherKnown]

theorem campus_credits_and_term (t g : FactStatus) :
    graduation.expected .established ⟨.established, t, .established, g, .established⟩ = t := by
  cases t <;> cases g <;> decide

/-- 所在高校或承担研究生教育任务的科研机构。后者的批准事实另核。 -/
@[legal_model, legal_non_action] inductive Issuer where
  | school | institute
  deriving DecidableEq, Repr

@[legal_model] def issuers : LegalModel (List Issuer) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 20 "1"
        "所在高等学校或者经批准承担研究生教育任务的科学研究机构"
     methods := [.literal]
     conclusion := "区分高校和科研机构两类发证路径。"
     scopeNote := "仅列类别，实际归属与科研机构获批情况另核。" },
   [.school, .institute]⟩

@[legal_model] def issuerTerms : LegalModel.EnumerationMapping issuers :=
  { entries := [("所在高等学校", [.school]),
                ("经批准承担研究生教育任务的科学研究机构", [.institute])] }

/-- 拟发证方案。年限、成绩是否纳入考量与是否符合国家规定分别核实。 -/
@[legal_model] structure Issue where
  durationConsidered : FactStatus
  performanceConsidered : FactStatus
  nationalRulesIncludingOtherFactors : FactStatus

@[legal_model] def certification :
    LegalModel (FactStatus → Option Issuer → FactStatus → Issue → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 20 "1"
        "接受高等学历教育的学生，由所在高等学校或者经批准承担研究生教育任务的科学研究机构根据其修业年限、学业成绩等，按照国家有关规定，发给相应的学历证书或者其他学业证书。"
     methods := [.literal]
     conclusion := "所在高校发证不套用科研机构的批准要件。两类均须考虑年限、学业成绩等并依国家规定。"
     scopeNote := "限高等学历教育学生及所在机构。查拟发证方案，不据成绩决定具体证书种类。"
     externalFacts := ["教育类别与机构归属是否适用、机构类别、承担研究生教育任务的批准、考虑因素及国家规定符合情况。"] },
   fun applicable issuer approved i =>
     if applicable = .established then
       match issuer with
       | none => .undetermined
       | some kind =>
         let authority := if kind = .institute then approved else FactStatus.established
         authority.and (i.durationConsidered.and
           (i.performanceConsidered.and i.nationalRulesIncludingOtherFactors))
     else .undetermined⟩

theorem campus_certificate_iff (k : Issuer) (a : FactStatus) (i : Issue) :
    certification.expected .established (some k) a i = .established ↔
      (k = .school ∨ a = .established) ∧ i.durationConsidered = .established ∧
      i.performanceConsidered = .established ∧ i.nationalRulesIncludingOtherFactors = .established := by
  cases k <;> simp [certification, FactStatus.and_eq_established_iff]

theorem campus_unknown_issuer (s a : FactStatus) (i : Issue) :
    certification.expected s none a i = .undetermined := by
  cases s <;> rfl

theorem campus_graduate_certificate_pending (g a : FactStatus) :
    graduation.expected .established ⟨.established, .established, .established, g, .established⟩ =
      .established ∧
    certification.expected .established (some .school) a
      ⟨.established, .established, .undetermined⟩ = .undetermined := by
  cases g <;> exact ⟨rfl, rfl⟩

example : certification.expected .established (some .institute) .undetermined
    ⟨.established, .established, .established⟩ = .undetermined := by decide

/-- 向所查单位提出相应学位申请。 -/
@[legal_model] def degreeRequest :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_04_035", "2018-12-29"⟩ 22 "2"
        "公民通过接受高等教育或者自学，其学业水平达到国家规定的学位标准，可以向学位授予单位申请授予相应的学位。"
     methods := [.literal]
     conclusion := "高等教育和自学均可通向申请，仍须达到国家学位标准并向学位授予单位提出。"
     scopeNote := "限公民，只查本款申请依据，不推定实际授予。"
     externalFacts := ["公民身份、学习途径、相应学位标准是否达到、所向单位的授予资格。"] },
   fun citizen education selfStudy standard unit =>
     if citizen = .established then (education.or selfStudy).and (standard.and unit)
     else .undetermined⟩

theorem campus_degree_request_iff (e s a u : FactStatus) :
    degreeRequest.expected .established e s a u = .established ↔
      (e = .established ∨ s = .established) ∧ a = .established ∧ u = .established := by
  simp only [degreeRequest, ite_true, FactStatus.and_eq_established_iff, eitherKnown]

theorem campus_self_study_standard (a : FactStatus) :
    degreeRequest.expected .established .negated .established a .established = a := by
  cases a <;> rfl

example : graduation.expected .negated ⟨.negated, .negated, .negated, .negated, .negated⟩ =
    .undetermined := by decide

-- 逐项核对条款位置，防止相邻条文或同条不同款误绑。
example :
    (aidRequest.reading.source.provision.article, aidRequest.reading.source.provision.paragraph) = (54, "2") ∧
    (awardGroup.reading.source.provision.article, awardGroup.reading.source.provision.paragraph) = (55, "1") ∧
    (aidProvision.reading.source.provision.article, aidProvision.reading.source.provision.paragraph) = (55, "2") ∧
    (aidDuty.reading.source.provision.article, aidDuty.reading.source.provision.paragraph) = (55, "3") ∧
    (participation.reading.source.provision.article, participation.reading.source.provision.paragraph) = (56, "1") ∧
    (association.reading.source.provision.article, association.reading.source.provision.paragraph) = (57, "1") ∧
    (graduation.reading.source.provision.article, graduation.reading.source.provision.paragraph) = (58, "1") ∧
    (issuers.reading.source.provision.article, issuers.reading.source.provision.paragraph) = (20, "1") ∧
    (certification.reading.source.provision.article, certification.reading.source.provision.paragraph) = (20, "1") ∧
    (degreeRequest.reading.source.provision.article, degreeRequest.reading.source.provision.paragraph) = (22, "2") := by
  decide

end CnLaw.Semantics.HigherEducation.StudentRights
