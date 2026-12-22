import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国行政诉讼法》许可争议的受案、级别管辖和庭审保障
2017-07-01 施行版。先查第12、13条的特定事由，再对第一审行政案件
并列核对第14至16条，最后按第3、9条核对应诉和语言保障。
每次针对同一诉争对象。事实分成立、否定、未核三态，单项证据矛盾时标未核。
https://wb.flk.npc.gov.cn/flfg/PDF/23d1a3847d2440d88dda4ccc34f39ef2.pdf
-/

namespace CnLaw.Semantics.AdministrativeLitigation.LicensingJurisdiction
open CnLaw CnLaw.Organization

/-- 申请路径查申请、拒绝和法定期内未答复。其他决定路径查是否不服该决定。 -/
@[legal_model] def licenceGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 12 "1.3"
       "（三）申请行政许可，行政机关拒绝或者在法定期限内不予答复，或者对行政机关作出的有关行政许可的其他决定不服的；"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 12 "1"
         "人民法院受理公民、法人或者其他组织提起的下列诉讼：", .relatedProvision, "限定起诉主体。"⟩]
     conclusion := "拒绝或期内未答复均以申请为前提。不服其他许可决定另成一路，不要求起诉人自己曾申请。"
     scopeNote := "限公民、法人或者其他组织提起的诉讼。只查本项事由，不判断原告资格或立案。"
     assumptions := ["同一申请已否定却记录拒绝或期内未答复，整组记录待核。迟到的拒绝可与期内未答复并存。"]
     externalFacts := ["申请、行政机关拒绝、法定期内未答复、不服行政机关其他许可决定。"] },
   fun applied refused silence other =>
     let response := refused.or silence
     if applied = .negated ∧ response = .established then .undetermined
     else (applied.and response).or other⟩

theorem licence_ground_yes (a r s o : FactStatus) :
    licenceGround.expected a r s o = .established ↔
      (a = .established ∧ (r = .established ∨ s = .established)) ∨
      (o = .established ∧ (a ≠ .negated ∨ (r ≠ .established ∧ s ≠ .established))) := by
  cases a <;> cases r <;> cases s <;> cases o <;> decide

theorem licence_ground_no (a r s o : FactStatus) :
    licenceGround.expected a r s o = .negated ↔
      ((a = .negated ∧ r ≠ .established ∧ s ≠ .established) ∨
        (r = .negated ∧ s = .negated)) ∧ o = .negated := by
  cases a <;> cases r <;> cases s <;> cases o <;> decide

theorem licence_inconsistent_application (x o : FactStatus) :
    licenceGround.expected .negated .established x o = .undetermined ∧
    licenceGround.expected .negated x .established o = .undetermined := by
  cases x <;> cases o <;> decide

/-- 分列最终裁决排除事由和许可事由通过本项排除审查的结果。 -/
@[legal_model] def finalityScreen :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 13 "1.4"
       "（四）法律规定由行政机关最终裁决的行政行为。"
     methods := [.literal, .systematic]
     supporting := [
       ⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 13 "1"
         "人民法院不受理公民、法人或者其他组织对下列事项提起的诉讼：", .relatedProvision, "排除效果。"⟩,
       ⟨licenceGround.reading.source, .relatedProvision, "许可争议的正面依据。"⟩]
     conclusion := "须有法律规定行政机关最终裁决且所诉行为落入其范围。排除成立时，许可事由不能单独支持受理。"
     scopeNote := "同一主体范围。只筛本项，未通过不推断其他受案事由。"
     externalFacts := ["许可事由、法定最终裁决依据、所诉行为是否属于该依据所指种类。"] },
   fun ground statute covered =>
     let bar := statute.and covered
     (bar, ground.and bar.not)⟩

theorem licence_finality_results (g l c : FactStatus) :
    (finalityScreen.expected g l c).1 =
      (if l = .negated ∨ c = .negated then .negated
       else if l = .established ∧ c = .established then .established else .undetermined) ∧
    (finalityScreen.expected g l c).2 =
      (if g = .negated ∨ (l = .established ∧ c = .established) then .negated
       else if g = .established ∧ (l = .negated ∨ c = .negated) then .established
       else .undetermined) := by
  cases g <;> cases l <;> cases c <;> decide

/-- 合成对照，不能由机关自称终局推出有法律依据。 -/
theorem licence_silence_finality (r o : FactStatus) :
    let g := licenceGround.expected .established r .established o
    finalityScreen.expected g .negated .established = (.negated, .established) ∧
    finalityScreen.expected g .undetermined .established = (.undetermined, .undetermined) ∧
    finalityScreen.expected g .established .established = (.established, .negated) := by
  cases r <;> cases o <;> decide

/-- 只查海关和中院辖区内重大、复杂两项，各自足以提供中院依据。 -/
@[legal_model] def intermediateGround : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 15 "1.2" "（二）海关处理的案件；"
     methods := [.literal]
     supporting := [
       ⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 15 "1"
         "中级人民法院管辖下列第一审行政案件：", .relatedProvision, "第一审和法院层级。"⟩,
       ⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 15 "1.3"
         "（三）本辖区内重大、复杂的案件；", .relatedProvision, "另一个独立事由。"⟩]
     conclusion := "两项并列，海关处理的案件无需再满足本辖区重大、复杂条件。"
     scopeNote := "限第一审行政案件，不排除其他层级依据。"
     externalFacts := ["是否海关处理、是否在该中院辖区内达到重大、复杂标准。"] },
   fun customs significant => customs.or significant⟩

theorem licence_intermediate_routes (c m : FactStatus) :
    intermediateGround.expected c m =
      if c = .established ∨ m = .established then .established
      else if c = .negated ∧ m = .negated then .negated else .undetermined := by
  cases c <;> cases m <;> decide

/-- 对候选高院分别核对地域和以该辖区为尺度的案件性质。 -/
@[legal_model] def higherGround : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 16 "1"
       "高级人民法院管辖本辖区内重大、复杂的第一审行政案件。"
     methods := [.literal]
     conclusion := "地域和重大、复杂标准均须满足，不能沿用中院辖区的评价。"
     scopeNote := "限第一审行政案件，不设金额或人数标准。"
     externalFacts := ["是否在该高院辖区内、是否达到该层级重大、复杂标准。"] },
   fun localCase significant => localCase.and significant⟩

theorem licence_higher_limits (i h : FactStatus) :
    higherGround.expected i h =
      if i = .negated ∨ h = .negated then .negated
      else if i = .established ∧ h = .established then .established else .undetermined := by
  cases i <;> cases h <;> decide

/-- 对第一审行政案件核对基层一般规则。其他特别依据须独立核定。 -/
@[legal_model] def basicGround :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 14 "1"
       "基层人民法院管辖第一审行政案件。"
     methods := [.systematic]
     supporting := [
       ⟨intermediateGround.reading.source, .relatedProvision, "海关案件。"⟩,
       ⟨.inEdition ⟨"cn_09_002", "2017-07-01"⟩ 15 "1.3"
         "（三）本辖区内重大、复杂的案件；", .relatedProvision, "中院辖区标准。"⟩,
       ⟨higherGround.reading.source, .relatedProvision, "高院辖区标准。"⟩]
     conclusion := "只有各特别依据均明确不适用，才能单凭基层一般规则分流。"
     scopeNote := "不裁决中院与高院依据竞合，不指定具体法院。"
     externalFacts := ["中院两项、高院依据、其余排除基层一般规则的依据（含第15条第1、4项）。"] },
   fun middle higher other => ((middle.or higher).or other).not⟩

theorem licence_basic_residual (m h o : FactStatus) :
    basicGround.expected m h o =
      if m = .established ∨ h = .established ∨ o = .established then .negated
      else if m = .negated ∧ h = .negated ∧ o = .negated then .established
      else .undetermined := by
  cases m <;> cases h <;> cases o <;> decide

theorem licence_concurrent_grounds (m o : FactStatus) :
    let mid := intermediateGround.expected .established m
    let high := higherGround.expected .established .established
    (mid, high, basicGround.expected mid high o) = (.established, .established, .negated) := by
  cases m <;> cases o <;> decide

theorem licence_basic_pending (o : FactStatus) :
    basicGround.expected (intermediateGround.expected .negated .negated)
      (higherGround.expected .established .negated) o = o.not := by
  cases o <;> decide

/-- 限被诉行政机关的一次应诉。输出负责人本人出庭要求、委托义务及应委托而未委托。 -/
@[legal_model] def appearanceDuties :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 3 "3"
       "被诉行政机关负责人应当出庭应诉。不能出庭的，应当委托行政机关相应的工作人员出庭。"
     methods := [.literal]
     conclusion := "不能出庭才转入应委托路径。已委托影响履行判断，不消除该义务的触发。"
     scopeNote := "不能出庭须依法核定，不从缺席反推。仅核委托，不断定受托人实际到庭。"
     externalFacts := ["主体是否为被诉行政机关负责人、负责人不能出庭、已委托行政机关相应工作人员出庭。"] },
   fun head unable delegated =>
     if head = .established then (unable.not, unable, unable.and delegated.not)
     else (.undetermined, .undetermined, .undetermined)⟩

theorem licence_appearance_switch (d : FactStatus) :
    appearanceDuties.expected .established .negated d = (.established, .negated, .negated) ∧
    appearanceDuties.expected .established .established d = (.negated, .established, d.not) ∧
    appearanceDuties.expected .established .undetermined d =
      (.undetermined, .undetermined, if d = .established then .negated else .undetermined) := by
  cases d <;> decide

theorem licence_wrong_capacity (head u d : FactStatus) (h : head ≠ .established) :
    appearanceDuties.expected head u d = (.undetermined, .undetermined, .undetermined) := by
  cases head <;> first | contradiction | rfl

/-- 地区条件触发共同要求。分别检查审理和文书发布有无遗漏。 -/
@[legal_model] def localLanguage :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 9 "2"
       "在少数民族聚居或者多民族共同居住的地区，人民法院应当用当地民族通用的语言、文字进行审理和发布法律文书。"
     methods := [.literal]
     conclusion := "两类地区任一即足。审理使用当地民族通用语言文字不能代替发布法律文书时使用。"
     scopeNote := "两项履行分别在相应环节核对，尚未核实时不推定违反。"
     externalFacts := ["少数民族聚居、多民族共同居住、审理已使用、发布法律文书已使用。"] },
   fun concentrated mixed hearing document =>
     let duty := concentrated.or mixed
     (duty, duty.and hearing.not, duty.and document.not)⟩

theorem licence_language_dual (a b h d : FactStatus) :
    localLanguage.expected a b h d =
      if a = .established ∨ b = .established then (.established, h.not, d.not)
      else if a = .negated ∧ b = .negated then (.negated, .negated, .negated)
      else (.undetermined, if h = .established then .negated else .undetermined,
            if d = .established then .negated else .undetermined) := by
  cases a <;> cases b <;> cases h <;> cases d <;> decide

/-- 对已确认的诉讼参与人核对翻译义务及应提供而未提供。 -/
@[legal_model] def translationDuty : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_09_002", "2017-07-01"⟩ 9 "3"
       "人民法院应当对不通晓当地民族通用的语言、文字的诉讼参与人提供翻译。"
     methods := [.literal, .systematic]
     supporting := [⟨localLanguage.reading.source, .relatedProvision, "地区限制仅见于前款。"⟩]
     conclusion := "本款看个人通晓情况，不附加前款地区条件。"
     scopeNote := "只核对该参与人的翻译保障，不推断整个庭审效力。"
     externalFacts := ["是否通晓当地民族通用的语言、文字、法院是否已提供翻译。"] },
   fun proficient provided => (proficient.not, proficient.not.and provided.not)⟩

theorem licence_translation_gap (p t : FactStatus) :
    translationDuty.expected p t =
      if p = .established then (.negated, .negated)
      else if p = .negated then (.established, t.not)
      else (.undetermined, if t = .established then .negated else .undetermined) := by
  cases p <;> cases t <;> decide

theorem licence_translation_independent (h d : FactStatus) :
    (localLanguage.expected .negated .negated h d).1 = .negated ∧
    translationDuty.expected .negated .negated = (.established, .established) ∧
    localLanguage.expected .negated .established .established .negated =
      (.established, .negated, .established) ∧
    translationDuty.expected .established .negated = (.negated, .negated) := by
  exact ⟨rfl, rfl, rfl, rfl⟩

-- 按条文顺序核对主引与全部辅引，含无辅引的情形。
example :
    let loc := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [appearanceDuties.reading, localLanguage.reading, translationDuty.reading,
     licenceGround.reading, finalityScreen.reading, basicGround.reading,
     intermediateGround.reading, higherGround.reading].map
      (fun r => (loc r.source, r.supporting.map (fun s => loc s.source))) =
      [((3,"3"), []), ((9,"2"), []), ((9,"3"), [(9,"2")]),
       ((12,"1.3"), [(12,"1")]), ((13,"1.4"), [(13,"1"), (12,"1.3")]),
       ((14,"1"), [(15,"1.2"), (15,"1.3"), (16,"1")]),
       ((15,"1.2"), [(15,"1"), (15,"1.3")]), ((16,"1"), [])] := by rfl

end CnLaw.Semantics.AdministrativeLitigation.LicensingJurisdiction
