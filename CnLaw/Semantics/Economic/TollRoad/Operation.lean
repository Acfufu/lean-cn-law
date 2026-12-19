import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国公路法》收费公路从竣工到期满
2017-11-05 施行文本第33、58至61、64、65条。配合《收费公路管理条例》
（2004-11-01 施行）第10、14、21、25、37条。先核交付、收费范围，再核
期限、转让备案、设站与期满后果。各项只判断所列条件，不合成收费许可。
同一事项的主体不符、证据冲突或尚待核实，相关事实输入未定。
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230721_3204633.html
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3a8fa21d3de2428cb198aa67b28b1031.html
-/

namespace CnLaw.Semantics.TollRoad
open CnLaw CnLaw.Organization

/-- 已竣工建设或修复项目。第二项输入仅在确有验收时表示该次验收是否合格。 -/
@[legal_model] def acceptance : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 33 "1" "公路建设项目和公路修复项目竣工后，应当按照国家有关规定进行验收；未经验收或者验收不合格的，不得交付使用。"
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 25, "1"⟩, "收费公路建成后，应当按照国家有关规定进行验收；验收合格的，方可收取车辆通行费。"⟩, .companionNorm, "收费另有合格要求。"⟩]
     conclusion := "未验或验收不合格均禁止交付。未验却报合格的记录须复核。"
     scopeNote := "只判交付禁令，未证实验收时不据成绩单认定已经验收。" },
   fun inspected passed => match inspected, passed with
    | .negated, .established => .undetermined
    | .negated, _ => .established
    | .established, p => p.not
    | .undetermined, _ => .undetermined⟩

theorem delivery_bar (i p : FactStatus) :
    acceptance.expected i p = .established ↔
      (i = .negated ∧ p ≠ .established) ∨ (i = .established ∧ p = .negated) := by
  cases i <;> cases p <;> decide

/-- 只有验收且合格才能否定交付禁令。未验却报合格与证据不足均待核。 -/
theorem delivery_bar_status (i p : FactStatus) :
    acceptance.expected i p =
      (if i = .established ∧ p = .established then .negated
       else if (i = .negated ∧ p ≠ .established) ∨ (i = .established ∧ p = .negated)
         then .established
       else .undetermined) := by
  cases i <;> cases p <;> decide

example : acceptance.expected .negated .established = .undetermined := by
  rw [delivery_bar_status]
  decide

/-- 三项按建设资金、权利来源划分。受让以第一项公路为对象。 -/
@[legal_model, legal_non_action] inductive Origin where
  | financed | assigned | invested
  deriving DecidableEq, Repr

@[legal_model] def origins : LegalModel (List Origin) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 59 "1.1" "（一）由县级以上地方人民政府交通主管部门利用贷款或者向企业、个人集资建成的公路；"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 59 "1" "符合国务院交通主管部门规定的技术等级和规模的下列公路，可以依法收取车辆通行费：", .relatedProvision, "三项共同前提。"⟩,
       ⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 59 "1.2" "（二）由国内外经济组织依法受让前项收费公路收费权的公路；", .relatedProvision, "依法受让第一项收费权。"⟩,
       ⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 59 "1.3" "（三）由国内外经济组织依法投资建成的公路。", .relatedProvision, "经济组织依法投资建成。"⟩]
     conclusion := "三项择一，第二项追溯原路。"
     scopeNote := "只列来源，技术等级与规模另核。" },
   [.financed, .assigned, .invested]⟩

@[legal_model] def originTerms : LegalModel.EnumerationMapping origins where
  entries := [("由县级以上地方人民政府交通主管部门利用贷款或者向企业、个人集资建成的公路", [.financed]),
              ("由国内外经济组织依法受让前项收费公路收费权的公路", [.assigned]),
              ("由国内外经济组织依法投资建成的公路", [.invested])]

@[legal_model] structure Road where
  grade : FactStatus
  scale : FactStatus
  /-- 县级以上地方政府交通主管部门建成。 -/
  department : FactStatus
  loan : FactStatus
  /-- 向企业或个人集资。 -/
  raised : FactStatus
  /-- 国内外经济组织依法受让该路收费权。 -/
  assignment : FactStatus
  /-- 国内外经济组织依法投资建成。 -/
  investment : FactStatus

@[legal_model] def route : LegalModel (Road → Origin → FactStatus) :=
  ⟨{ source := origins.reading.source
     supporting := origins.reading.supporting
     methods := [.literal]
     conclusion := "第一项的主体与资金须同时具备，受让还须证明原路符合第一项。"
     scopeNote := "按同一路段分别检查三个来源，不推定互斥。" },
   fun f o =>
     let original := f.department.and (f.loan.or f.raised)
     match o with
     | .financed => original
     | .assigned => original.and f.assignment
     | .invested => f.investment⟩

@[legal_model] def outsideBan : LegalModel (Road → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 58 "2" "除本法第五十九条规定可以收取车辆通行费的公路外，禁止任何公路收取车辆通行费。"
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 59 "1" "符合国务院交通主管部门规定的技术等级和规模的下列公路，可以依法收取车辆通行费：", .relatedProvision, "等级和规模共同限制全部来源。"⟩,
       ⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 10, "1"⟩, "县级以上地方人民政府交通主管部门利用贷款或者向企业、个人有偿集资建设的公路(以下简称政府还贷公路)，国内外经济组织投资建设或者依照公路法的规定受让政府还贷公路收费权的公路(以下简称经营性公路)，经依法批准后，方可收取车辆通行费。"⟩, .companionNorm, "实际收费另需依法批准，条例集资有偿性另核。"⟩]
     conclusion := "任一技术条件不符或三项均不成立，触发范围外禁令。"
     scopeNote := "仅检验第五十九条范围，不判实际获准收费。" },
   fun f =>
     let r := route.expected f
     ((f.grade.and f.scale).and ((r .financed).or ((r .assigned).or (r .invested)))).not⟩

theorem assigned_origin (f : Road) :
    route.expected f .assigned = .established ↔
      (f.department = .established ∧ (f.loan = .established ∨ f.raised = .established)) ∧
        f.assignment = .established := by
  simp only [route, FactStatus.and_eq_established_iff]
  have yes (x y : FactStatus) : x.or y = .established ↔ x = .established ∨ y = .established := by
    cases x <;> cases y <;> decide
  rw [yes]

theorem investment_route (f : Road) (h : f.investment = .established) :
    outsideBan.expected f = .negated ↔
      f.grade = .established ∧ f.scale = .established := by
  have yes (x : FactStatus) : x.or .established = .established := by cases x <;> rfl
  have inv (x : FactStatus) : x.not = .negated ↔ x = .established := by cases x <;> decide
  simp only [outsideBan, route, h, yes, FactStatus.and_established, inv,
    FactStatus.and_eq_established_iff]

theorem excluded_iff (f : Road) :
    outsideBan.expected f = .established ↔
      f.grade = .negated ∨ f.scale = .negated ∨
        (∀ o, route.expected f o = .negated) := by
  have inv (x : FactStatus) : x.not = .established ↔ x = .negated := by cases x <;> decide
  have no (x y : FactStatus) : x.and y = .negated ↔ x = .negated ∨ y = .negated := by
    cases x <;> cases y <;> decide
  simp only [outsideBan, inv, no, FactStatus.or_eq_negated_iff, or_assoc]
  apply or_congr_right
  apply or_congr_right
  exact ⟨fun ⟨a,b,c⟩ o => by cases o <;> assumption, fun h => ⟨h _, h _, h _⟩⟩

/-- 按实际主张的一项核对开始收费所需的部分条件。路径未核或主体材料相互矛盾用 none。
条例分类另核，尤其须区分有偿集资与捐资。 -/
@[legal_model] def opening :
    LegalModel (Road → Option Origin → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 59 "1" "符合国务院交通主管部门规定的技术等级和规模的下列公路，可以依法收取车辆通行费："
     methods := [.systematic]
     supporting := [⟨route.reading.source, .relatedProvision, "按实际主张的来源核对。"⟩,
       ⟨acceptance.reading.source, .relatedProvision, "区分未验与不合格。"⟩,
       ⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 10, "1"⟩, "县级以上地方人民政府交通主管部门利用贷款或者向企业、个人有偿集资建设的公路(以下简称政府还贷公路)，国内外经济组织投资建设或者依照公路法的规定受让政府还贷公路收费权的公路(以下简称经营性公路)，经依法批准后，方可收取车辆通行费。"⟩, .companionNorm, "另核条例类别及依法批准。"⟩,
       ⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 25, "1"⟩, "收费公路建成后，应当按照国家有关规定进行验收；验收合格的，方可收取车辆通行费。"⟩, .companionNorm, "验收合格方可收费。"⟩]
     conclusion := "技术等级、规模、所主张来源、条例类别、审批和验收合格须并存。"
     scopeNote := "限同一已竣工项目，不能据此推定符合所有收费条件。"
     externalFacts := ["实际主张的路径及条例分类、收费批准、验收及合格记录。"] },
   fun f path classified approved inspected passed => match path with
     | none => .undetermined
     | some o =>
       (f.grade.and f.scale).and ((route.expected f o).and
         ((classified.and approved).and (acceptance.expected inspected passed).not))⟩

theorem opening_conditions (f : Road) (o : Origin) (c a i p : FactStatus) :
    opening.expected f none c a i p = .undetermined ∧
    (opening.expected f (some o) c a i p = .established ↔
      (f.grade = .established ∧ f.scale = .established) ∧
      route.expected f o = .established ∧ (c = .established ∧ a = .established) ∧
      i = .established ∧ p = .established) := by
  have checked : (acceptance.expected i p).not = .established ↔
      i = .established ∧ p = .established := by cases i <;> cases p <;> decide
  simp only [opening, FactStatus.and_eq_established_iff, checked, true_and]

/-- 即使原路满足第一项，也不能据此替受让人证明第二项。 -/
theorem assignment_matters (x : FactStatus) :
    let f : Road := ⟨.established, .established, .established, .established, .negated, x, .negated⟩
    outsideBan.expected f = .negated ∧
    opening.expected f (some .assigned) .established .established .established .established = x := by
  cases x <;> decide

/-- 仅限条例第十条两类公路。还贷类用第一项，受让后与投资类按经营性处理。 -/
@[legal_model] def ceiling : LegalModel (Origin → FactStatus → Option Nat) :=
  ⟨{ source := ⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 14, "1"⟩, "收费公路的收费期限，由省、自治区、直辖市人民政府按照下列标准审查批准："⟩
     methods := [.systematic]
     supporting := [⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 14, "1.1"⟩, "(一)政府还贷公路的收费期限，按照用收费偿还贷款、偿还有偿集资款的原则确定，最长不得超过15年。国家确定的中西部省、自治区、直辖市的政府还贷公路收费期限，最长不得超过20年。"⟩, .relatedProvision, "政府还贷上限。"⟩,
       ⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 14, "1.2"⟩, "(二)经营性公路的收费期限，按照收回投资并有合理回报的原则确定，最长不得超过25年。国家确定的中西部省、自治区、直辖市的经营性公路收费期限，最长不得超过30年。"⟩, .relatedProvision, "经营性上限。"⟩,
       ⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 10, "1"⟩, "县级以上地方人民政府交通主管部门利用贷款或者向企业、个人有偿集资建设的公路(以下简称政府还贷公路)，国内外经济组织投资建设或者依照公路法的规定受让政府还贷公路收费权的公路(以下简称经营性公路)，经依法批准后，方可收取车辆通行费。"⟩, .relatedProvision, "按现时收费性质归类。"⟩]
     conclusion := "国家确定的中西部地区适用较长上限，单位为年。"
     scopeNote := "核普通收费期限，地区未定不选择具体上限。转让时申请延长另核。" },
   fun o west => match o, west with
     | _, .undetermined => none
     | .financed, .established => some 20
     | .financed, .negated => some 15
     | _, .established => some 30
     | _, .negated => some 25⟩

/-- n/(d+1) 为经核定的精确年数，不从日数推算。 -/
@[legal_model] def withinTerm : LegalModel (Origin → FactStatus → Nat → Nat → FactStatus) :=
  ⟨{ source := ceiling.reading.source
     methods := [.literal]
     supporting := ceiling.reading.supporting
     conclusion := "不得超过包含上限本数。地区未知时，两套上限判断一致才确定。"
     scopeNote := "仅比较上界，零不表示可以批准零年。" },
   fun o w n d =>
     let test := fun k => if n ≤ k * (d+1) then FactStatus.established else .negated
     match ceiling.expected o w with
     | some k => test k
     | none =>
       let lo := (ceiling.expected o .negated).map test
       let hi := (ceiling.expected o .established).map test
       if lo = hi then lo.getD .undetermined else .undetermined⟩

/-- 按现时性质分别核一般地区和国家确定的中西部地区，直接用条例第14条的年限。 -/
theorem known_region_term_status (o : Origin) (n d : Nat) :
    withinTerm.expected o .negated n d =
      (if n ≤ (if o = .financed then 15 else 25) * (d+1) then .established else .negated) ∧
    withinTerm.expected o .established n d =
      (if n ≤ (if o = .financed then 20 else 30) * (d+1) then .established else .negated) := by
  cases o <;> simp [withinTerm, ceiling]

example : withinTerm.expected .financed .negated 10 0 = .established := by
  rw [(known_region_term_status .financed 10 0).1]
  decide

theorem term_edges (o : Origin) (w : FactStatus) (k d : Nat) (h : ceiling.expected o w = some k) :
    withinTerm.expected o w (k*(d+1)-1) d = .established ∧
    withinTerm.expected o w (k*(d+1)) d = .established ∧
    withinTerm.expected o w (k*(d+1)+1) d = .negated ∧
    withinTerm.expected o w 0 d = .established := by
  simp [withinTerm, h, Nat.sub_le, Nat.not_succ_le_self]

theorem regional_limits (o : Origin) (n d : Nat) :
    ceiling.expected o .undetermined = none ∧
    withinTerm.expected o .undetermined n d =
      (if n ≤ (if o = .financed then 15 else 25) * (d+1) then .established
       else if n ≤ (if o = .financed then 20 else 30) * (d+1) then .undetermined
       else .negated) := by
  cases o <;> simp [withinTerm, ceiling] <;> grind

example : ceiling.expected .financed .negated = some 15 ∧
    ceiling.expected .financed .established = some 20 ∧
    ceiling.expected .invested .negated = some 25 ∧
    ceiling.expected .assigned .established = some 30 := by decide

/-- 按对应路径核定。省级批准指收费期限，双方约定指该路径的合同期限。 -/
@[legal_model] structure TermEvidence where
  provincial : FactStatus
  repaymentBasis : FactStatus
  returnBasis : FactStatus
  investorAgreement : FactStatus
  transferAgreement : FactStatus
  /-- 转让期限符合国务院规定的年限，另核剩余期间及获准延长部分。 -/
  transferLimit : FactStatus

@[legal_model] def termReview : LegalModel (Origin → TermEvidence → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 60 "1" "县级以上地方人民政府交通主管部门利用贷款或者集资建成的收费公路的收费期限，按照收费偿还贷款、集资款的原则，由省、自治区、直辖市人民政府依照国务院交通主管部门的规定确定。"
     methods := [.systematic]
     supporting := [⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 60 "2" "有偿转让公路收费权的公路，收费权转让后，由受让方收费经营。收费权的转让期限由出让、受让双方约定，最长不得超过国务院规定的年限。", .relatedProvision, "转让期限由出让、受让双方约定。"⟩,
       ⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 60 "3" "国内外经济组织投资建设公路，必须按照国家有关规定办理审批手续；公路建成后，由投资者收费经营。收费经营期限按照收回投资并有合理回报的原则，由有关交通主管部门与投资者约定并按照国家有关规定办理审批手续，但最长不得超过国务院规定的年限。", .relatedProvision, "投资者与有关交通主管部门约定并办理审批。"⟩,
       ⟨ceiling.reading.source, .companionNorm, "省级政府审查批准收费期限。"⟩]
     conclusion := "还贷看偿债原则，投资看合理回报和约定，转让另查双方约定及年限。"
     scopeNote := "省级批准可沿用已核准的收费期限，不要求重新批准转让。普通收费年限另算。" },
   fun o f => f.provincial.and (match o with
     | .financed => f.repaymentBasis
     | .assigned => f.transferAgreement.and f.transferLimit
     | .invested => f.investorAgreement.and f.returnBasis)⟩

theorem term_requirements (o : Origin) (f : TermEvidence) :
    termReview.expected o f = .established ↔ f.provincial = .established ∧
      match o with
      | .financed => f.repaymentBasis = .established
      | .assigned => f.transferAgreement = .established ∧ f.transferLimit = .established
      | .invested => f.investorAgreement = .established ∧ f.returnBasis = .established := by
  cases o <;> simp [termReview, FactStatus.and_eq_established_iff]

/-- 按转让前性质检查申请增加的年数 n/(d+1)，不据此推定获批。 -/
@[legal_model] def extension : LegalModel (Origin → Nat → Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 21, "1"⟩, "转让政府还贷公路权益中的收费权，可以申请延长收费期限，但延长的期限不得超过5年。"⟩
     methods := [.literal]
     supporting := [⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 21, "2"⟩, "转让经营性公路权益中的收费权，不得延长收费期限。"⟩, .relatedProvision, "经营性收费权转让不能延长。"⟩,
       ⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 10, "1"⟩, "县级以上地方人民政府交通主管部门利用贷款或者向企业、个人有偿集资建设的公路(以下简称政府还贷公路)，国内外经济组织投资建设或者依照公路法的规定受让政府还贷公路收费权的公路(以下简称经营性公路)，经依法批准后，方可收取车辆通行费。"⟩, .relatedProvision, "分类以转让前为准。"⟩]
     conclusion := "政府还贷类延长至多五年，经营性类只能不延长。"
     scopeNote := "只查增量，累计上限和实际批准另核。" },
   fun o n d => if n ≤ (if o = .financed then 5 else 0) * (d+1)
     then .established else .negated⟩

/-- 按转让前性质核可申请的延长幅度。限内不代表获准，累计期限另核。 -/
theorem transfer_extension_status (o : Origin) (n d : Nat) :
    extension.expected o n d =
      (if (if o = .financed then n ≤ 5 * (d+1) else n = 0)
       then .established else .negated) := by
  cases o <;> simp [extension]

example : extension.expected .financed 3 0 = .established := by
  rw [transfer_extension_status]
  decide

theorem extension_edges (d : Nat) :
    extension.expected .financed (5*(d+1)-1) d = .established ∧
    extension.expected .financed (5*(d+1)) d = .established ∧
    extension.expected .financed (5*(d+1)+1) d = .negated ∧
    ∀ o, extension.expected o 0 d = .established ∧
      (o ≠ .financed → ∀ n, extension.expected o (n+1) d = .negated) := by
  simp [extension, Nat.sub_le, Nat.not_succ_le_self]
  intro o
  cases o <;> simp

/-- 签约后已报送。日数为自签约起依法计入的工作日，未核日历用 none。
国道一栏表示路线属性，后两项分别为报国务院交通主管部门、报省级政府。 -/
@[legal_model] def filing :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 61 "1" "本法第五十九条第一款第一项规定的公路中的国道收费权的转让，应当在转让协议签订之日起三十个工作日内报国务院交通主管部门备案；国道以外的其他公路收费权的转让，应当在转让协议签订之日起三十个工作日内报省、自治区、直辖市人民政府备案。"
     methods := [.literal]
     conclusion := "在三十个工作日内向相应机关备案。"
     scopeNote := "限第五十九条第一款第一项公路转让，路线未核不选机关。"
     externalFacts := ["协议签订、工作日计算及两机关收件事实。"] },
   fun national days ministry provincial =>
     match days with
     | none => .undetermined
     | some n => if n ≤ 30 then
         match national with
         | .established => ministry
         | .negated => provincial
         | .undetermined => .undetermined
       else .negated⟩

theorem filing_iff (r n m p) :
    filing.expected r (some n) m p = .established ↔ n ≤ 30 ∧
      ((r = .established ∧ m = .established) ∨ (r = .negated ∧ p = .established)) := by
  cases r <;> by_cases h : n ≤ 30 <;> simp [filing, h]

theorem filing_edges (r m p : FactStatus) :
    filing.expected r none m p = .undetermined ∧
    filing.expected r (some 31) m p = .negated ∧
    filing.expected .established (some 29) m p = m ∧
    filing.expected .negated (some 30) m p = p := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 旧规文字对照，不能据此恢复审批。 -/
@[legal_model] def oldApproval : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "toll-rights-transfer" "收费公路权益转让办法", "2008-10-01", 26, "1"⟩,
       "转让国道（包括国道主干线和国家高速公路网项目，下同）收费权，应当经国务院交通运输主管部门批准。转让国道以外的其他公路收费权，应当经省级交通运输主管部门审核同意，报省级人民政府批准。"⟩
     methods := [.literal]
     conclusion := "旧文区分国道的部批与其他公路的省级审核、批准。"
     scopeNote := "仅对照2008年文本。现行第六十一条按备案处理。" },
   fun national ministry reviewed approved => match national with
     | .established => ministry
     | .negated => reviewed.and approved
     | .undetermined => .undetermined⟩

/-- 签约后及时向相应机关备案，即使未取得旧文要求的批准。 -/
theorem filing_without_approval (n : Nat) (h : n ≤ 30) (x : FactStatus) :
    (filing.expected .established (some n) .established x = .established ∧
     oldApproval.expected .established .negated x x = .negated) ∧
    (filing.expected .negated (some n) x .established = .established ∧
     oldApproval.expected .negated x x .negated = .negated) := by
  cases x <;> simp [filing, h, oldApproval] <;> decide

/-- 第一个输入为是否跨省级区域。协商不成须经核实，未有结论不等于协商失败。 -/
@[legal_model] def station :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 64 "1" "收费公路设置车辆通行费的收费站，应当报经省、自治区、直辖市人民政府审查批准。跨省、自治区、直辖市的收费公路设置车辆通行费的收费站，由有关省、自治区、直辖市人民政府协商确定；协商不成的，由国务院交通主管部门决定。同一收费公路由不同的交通主管部门组织建设或者由不同的公路经营企业经营的，应当按照“统一收费、按比例分成”的原则，统筹规划，合理设置收费站。"
     methods := [.literal]
     conclusion := "一般查省级政府审批，跨区查有关省级政府协商，协商不成才查国务院交通主管部门决定。"
     scopeNote := "只核设站决定路径，站距与统筹规划另查。" },
   fun cross provincial agreed ministry => match cross with
     | .negated => provincial
     | .established => match agreed with
       | .established => .established
       | .negated => ministry
       | .undetermined => .undetermined
     | .undetermined => .undetermined⟩

theorem station_paths (c p a m : FactStatus) :
    station.expected c p a m = .established ↔
      (c = .negated ∧ p = .established) ∨
      (c = .established ∧ (a = .established ∨ (a = .negated ∧ m = .established))) := by
  cases c <;> cases a <;> simp [station]

theorem negotiation_pending (p m : FactStatus) :
    station.expected .established p .undetermined m = .undetermined ∧
    station.expected .established p .negated m = m := by exact ⟨rfl,rfl⟩

/-- 收费届满与提前清偿为独立依据。两项清偿输入表示该类债务已无余额。 -/
@[legal_model] def stop :
    LegalModel (Origin → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 37, "1"⟩, "收费公路的收费期限届满，必须终止收费。"⟩
     methods := [.literal]
     supporting := [⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 37, "2"⟩, "政府还贷公路在批准的收费期限届满前已经还清贷款、还清有偿集资款的，必须终止收费。"⟩, .relatedProvision, "提前清偿仅针对还贷公路。"⟩,
       ⟨⟨⟨.pending "toll-road-regulations" "收费公路管理条例", "2004-11-01", 10, "1"⟩, "县级以上地方人民政府交通主管部门利用贷款或者向企业、个人有偿集资建设的公路(以下简称政府还贷公路)，国内外经济组织投资建设或者依照公路法的规定受让政府还贷公路收费权的公路(以下简称经营性公路)，经依法批准后，方可收取车辆通行费。"⟩, .relatedProvision, "按当前收费性质归类。"⟩]
     conclusion := "届满一律停收，政府还贷类还须在提前清偿时停收。"
     scopeNote := "核法定停收事由，不确定实际停收日。"
     externalFacts := ["收费期限是否届满、贷款及有偿集资款是否分别在期限届满前清偿完毕。"] },
   fun o expired loan raised =>
     if o = .financed then expired.or (loan.and raised) else expired⟩

theorem stop_iff (o : Origin) (e l r : FactStatus) :
    stop.expected o e l r = .established ↔
      e = .established ∨ (o = .financed ∧ l = .established ∧ r = .established) := by
  cases o <;> cases e <;> cases l <;> cases r <;> decide

/-- 两组输入分别核有偿转让合同期限届满、依法投资建成经营的约定经营期限届满。
两项输出分别为出让方收回收费权、国家无偿收回公路并由有关交通主管部门管理。 -/
@[legal_model] def recovery :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_026", "2017-11-05"⟩ 65 "1" "有偿转让公路收费权的公路，转让收费权合同约定的期限届满，收费权由出让方收回。"
     methods := [.literal]
     supporting := [⟨.inEdition ⟨"cn_05_026", "2017-11-05"⟩ 65 "2" "由国内外经济组织依照本法规定投资建成并经营的收费公路，约定的经营期限届满，该公路由国家无偿收回，由有关交通主管部门管理。", .relatedProvision, "投资经营期满收回公路本身。"⟩]
     conclusion := "分别核有偿转让及投资经营事实，再核各自约定期限。"
     scopeNote := "判断两种收回事由，不能用收费期限代替合同期限。" },
   fun assigned transferEnd invested operationEnd =>
     (assigned.and transferEnd, invested.and operationEnd)⟩

theorem recovery_triggers (a t i e : FactStatus) :
    ((recovery.expected a t i e).1 = .established ↔ a = .established ∧ t = .established) ∧
    ((recovery.expected a t i e).2 = .established ↔ i = .established ∧ e = .established) := by
  simp [recovery, FactStatus.and_eq_established_iff]

theorem stop_with_unknown_contract (l r : FactStatus) :
    stop.expected .assigned .established l r = .established ∧
    (recovery.expected .established .undetermined .negated .undetermined).1 = .undetermined := by
  exact ⟨rfl, rfl⟩

-- 核对主引、辅引的条款项次，防止相邻条文错置而计算结果不变。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map
        (fun s => (s.provision.article, s.provision.paragraph))
    [acceptance.reading, origins.reading, outsideBan.reading, opening.reading, ceiling.reading,
     termReview.reading, extension.reading, filing.reading, oldApproval.reading,
     station.reading, stop.reading, recovery.reading].map positions =
    [[(33,"1"), (25,"1")],
     [(59,"1.1"), (59,"1"), (59,"1.2"), (59,"1.3")],
     [(58,"2"), (59,"1"), (10,"1")],
     [(59,"1"), (59,"1.1"), (33,"1"), (10,"1"), (25,"1")],
     [(14,"1"), (14,"1.1"), (14,"1.2"), (10,"1")],
     [(60,"1"), (60,"2"), (60,"3"), (14,"1")],
     [(21,"1"), (21,"2"), (10,"1")],
     [(61,"1")], [(26,"1")], [(64,"1")],
     [(37,"1"), (37,"2"), (10,"1")], [(65,"1"), (65,"2")]] := by rfl

end CnLaw.Semantics.TollRoad
