import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国民办教育促进法》设立申请、分类扶持与变更
2018-12-29 修正施行。第10、12、13、15、16、47、51、53、54条。
https://hudong.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/202204/t20220421_620261.html
每次核对同一所民办学校的一次申请或项目。事实未核、证据矛盾均录为未定。
先核主体与报送，再区分两条正式设立路径。末节单独计算分立、合并的答复期。
-/

namespace CnLaw.Semantics.PrivateEducation.Setup
open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-- 第一项为相应举办者条件，第二项为学校自身法人条件。未知身份不选分支。 -/
@[legal_model] def sponsorCheck :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 10, "1"⟩,
        "举办民办学校的社会组织，应当具有法人资格。"⟩
     supporting := [⟨⟨⟨.registered "cn_04_040", "2018-12-29", 10, "2"⟩,
        "举办民办学校的个人，应当具有政治权利和完全民事行为能力。"⟩, .relatedProvision, "个人须兼具两项条件。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 10, "3"⟩,
        "民办学校应当具备法人条件。"⟩, .relatedProvision, "另核学校自身。"⟩]
     methods := [.literal]
     conclusion := "社会组织须有法人资格，个人的两项条件不能互相替代。"
     scopeNote := "逐个举办者核查。仅确认个人才将组织身份记为否，其他主体或身份冲突记未定。"
     externalFacts := ["组织或个人、法人资格、政治权利、完全民事行为能力、学校法人条件。"] },
   fun organization legal rights capacity school =>
     (match organization with
      | .established => legal
      | .negated => rights.and capacity
      | .undetermined => .undetermined, school)⟩

theorem setup_sponsor_branches (o l r c s : FactStatus) :
    (sponsorCheck.expected o l r c s).1 = .established ↔
      (o = .established ∧ l = .established) ∨
      (o = .negated ∧ r = .established ∧ c = .established) := by
  cases o <;> simp [sponsorCheck, FactStatus.and_eq_established_iff]

theorem setup_identity_pending (l r c s : FactStatus) :
    sponsorCheck.expected .undetermined l r c s = (.undetermined, s) := rfl

theorem setup_school_status_eq (o l r c school : FactStatus) :
    (sponsorCheck.expected o l r c school).2 = school := rfl

-- 组织有法人资格，学校自身不具备法人条件。复制举办者结论会误判学校达标。
example : sponsorCheck.expected .established .established .undetermined .undetermined .negated =
    (.established, .negated) := rfl

/-- 两类业务独立核对。
教育分支只输出审批核查，职业培训分支另列抄送。 -/
@[legal_model] def approvalRoute :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 12, "1"⟩,
        "举办实施学历教育、学前教育、自学考试助学及其他文化教育的民办学校，由县级以上人民政府教育行政部门按照国家规定的权限审批；举办实施以职业技能为主的职业资格培训、职业技能培训的民办学校，由县级以上人民政府人力资源社会保障行政部门按照国家规定的权限审批，并抄送同级教育行政部门备案。"⟩
     methods := [.literal]
     conclusion := "两条路径都要核部门层级和国家规定的权限。职业培训另核同级教育部门备案。"
     scopeNote := "分别核两类业务，未确认属于该类时该路径未定。混合办学不推定优先机关。"
     externalFacts := ["文化教育类、职业培训类，各自是否由县级以上相应部门审批及是否有权，是否抄送同级教育部门备案。"] },
   fun education vocational eduCounty eduPower hrCounty hrPower copy =>
     (if education = .established then eduCounty.and eduPower else .undetermined,
      if vocational = .established then hrCounty.and hrPower else .undetermined,
      if vocational = .established then copy else .undetermined)⟩

theorem setup_approval_dual_scope (e v a b c d f : FactStatus) :
    ((approvalRoute.expected e v a b c d f).1 = .established ↔
      e = .established ∧ a = .established ∧ b = .established) ∧
    ((approvalRoute.expected e v a b c d f).2.1 = .established ↔
      v = .established ∧ c = .established ∧ d = .established) := by
  cases e <;> cases v <;> simp [approvalRoute, FactStatus.and_eq_established_iff]

theorem setup_copy_independent (e a b : FactStatus) :
    (approvalRoute.expected e .established a b .established .established .negated).2 =
      (.established, .negated) := rfl

theorem setup_vocational_copy_eq (e v a b c d copy : FactStatus) :
    (approvalRoute.expected e v a b c d copy).2.2 =
      (if v = .established then copy else .undetermined) := rfl

-- 混合业务两路均有权限且已抄送。职业路径恒报未抄送会把第三项改为否定。
example : approvalRoute.expected .established .established .established .established
    .established .established .established = (.established, .established, .established) := rfl

/-- 逐项录入举办者向审批机关提交的材料。报告主要内容和证明有效性由外部核实。 -/
@[legal_model] structure Preparation where
  report : FactStatus
  identityAndAddress : FactStatus
  assetsAndTitle : FactStatus
  donated : FactStatus
  agreementWithEvidence : FactStatus

@[legal_model] def preparationFile : LegalModel (Preparation → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 13, "1"⟩,
        "申请筹设民办学校，举办者应当向审批机关提交下列材料"⟩
     supporting := [⟨⟨⟨.registered "cn_04_040", "2018-12-29", 13, "1.1"⟩,
        "（一）申办报告，内容应当主要包括"⟩, .relatedProvision, "申办报告。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 13, "1.2"⟩,
        "（二）举办者的姓名、住址或者名称、地址；"⟩, .relatedProvision, "身份和地址。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 13, "1.3"⟩,
        "（三）资产来源、资金数额及有效证明文件，并载明产权；"⟩, .relatedProvision, "来源、数额、有效证明及产权。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 13, "1.4"⟩,
        "（四）属捐赠性质的校产须提交捐赠协议，载明捐赠人的姓名、所捐资产的数额、用途和管理方法及相关有效证明文件。"⟩, .relatedProvision, "捐赠协议及其记载。"⟩]
     methods := [.literal]
     conclusion := "前三项均需提交。第四项以存在捐赠性质校产为条件。"
     scopeNote := "仅核材料。报告各主要内容、捐赠协议各记载及相关证明按项整体核实。"
     externalFacts := ["逐项提交情况、是否涉及捐赠性质校产。"] },
   fun p => p.report.and (p.identityAndAddress.and
     (p.assetsAndTitle.and (p.donated.not.or p.agreementWithEvidence)))⟩

theorem setup_preparation_components (p : Preparation) :
    preparationFile.expected p = .established ↔
      p.report = .established ∧ p.identityAndAddress = .established ∧
      p.assetsAndTitle = .established ∧
      (p.donated = .negated ∨ p.agreementWithEvidence = .established) := by
  simp only [preparationFile, FactStatus.and_eq_established_iff]
  have h (d a : FactStatus) : d.not.or a = .established ↔
      d = .negated ∨ a = .established := by cases d <;> cases a <;> decide
  rw [h]

theorem setup_donation_uncertain (p : Preparation)
    (h : p.report = .established) (i : p.identityAndAddress = .established)
    (a : p.assetsAndTitle = .established) (d : p.donated = .undetermined) :
    preparationFile.expected { p with agreementWithEvidence := .negated } = .undetermined := by
  simp [preparationFile, h, i, a, d]
  <;> rfl

/-- 两条正式申请路径共同的第15条第3至5项，按同一次提交核对。 -/
@[legal_model] structure CommonFile where
  charter : FactStatus
  firstRoster : FactStatus
  assetProof : FactStatus
  principal : FactStatus
  teachers : FactStatus
  accountingStaff : FactStatus

@[legal_model] def commonComplete (f : CommonFile) : FactStatus :=
  FactStatus.all [f.charter, f.firstRoster, f.assetProof, f.principal, f.teachers, f.accountingStaff]

@[legal_model] def afterPreparation :
    LegalModel (FactStatus → FactStatus → CommonFile → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 15, "1"⟩,
        "申请正式设立民办学校的，举办者应当向审批机关提交下列材料"⟩
     supporting := [⟨⟨⟨.registered "cn_04_040", "2018-12-29", 15, "1.1"⟩,
        "（一）筹设批准书；"⟩, .relatedProvision, "批准书。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 15, "1.2"⟩,
        "（二）筹设情况报告；"⟩, .relatedProvision, "筹设报告。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 15, "1.3"⟩,
        "（三）学校章程、首届学校理事会、董事会或者其他决策机构组成人员名单；"⟩, .relatedProvision, "章程和首届决策机构名单。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 15, "1.4"⟩,
        "（四）学校资产的有效证明文件；"⟩, .relatedProvision, "学校资产证明。"⟩,
       ⟨⟨⟨.registered "cn_04_040", "2018-12-29", 15, "1.5"⟩,
        "（五）校长、教师、财会人员的资格证明文件。"⟩, .relatedProvision, "三类人员资格证明。"⟩]
     methods := [.literal, .systematic]
     conclusion := "经筹设申请时，批准书、筹设情况报告和后三项缺一不可。"
     scopeNote := "核举办者向审批机关提交的材料。直接申请另按第16条。"
     externalFacts := ["批准书、筹设情况报告、章程、名单、有效资产证明和各类资格证明提交情况。"] },
   fun certificate report f => certificate.and (report.and (commonComplete f))⟩

theorem setup_after_preparation_iff (c r : FactStatus) (f : CommonFile) :
    afterPreparation.expected c r f = .established ↔
      c = .established ∧ r = .established ∧ f.charter = .established ∧
      f.firstRoster = .established ∧ f.assetProof = .established ∧
      f.principal = .established ∧ f.teachers = .established ∧ f.accountingStaff = .established := by
  simp [afterPreparation, commonComplete, FactStatus.and_eq_established_iff,
    FactStatus.all_eq_established_iff]

@[legal_model] def directFile :
    LegalModel (FactStatus → FactStatus → Preparation → CommonFile → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 16, "1"⟩,
        "具备办学条件，达到设置标准的，可以直接申请正式设立，并应当提交本法第十三条和第十五条（三）、（四）、（五）项规定的材料。"⟩
     supporting := [⟨preparationFile.reading.source, .relatedProvision, "第13条全部适用。"⟩,
       ⟨afterPreparation.reading.source, .relatedProvision, "第15条仅取后三项。"⟩]
     methods := [.literal, .systematic]
     conclusion := "分别输出可直接申请和材料齐备。筹设批准书与筹设情况报告不列入直接申请。"
     scopeNote := "不推定审批结果。第13条材料随直接申请提交。"
     externalFacts := ["办学条件、设置标准和本次申请的两组材料。"] },
   fun conditions standards p f =>
     (conditions.and standards, (preparationFile.expected p).and (commonComplete f))⟩

theorem setup_direct_eligibility_eq (conditions standards : FactStatus) (p : Preparation) (f : CommonFile) :
    (directFile.expected conditions standards p f).1 = conditions.and standards := rfl

theorem setup_direct_materials_eq (c s : FactStatus) (p : Preparation) (f : CommonFile) :
    (directFile.expected c s p f).2 = (preparationFile.expected p).and (commonComplete f) := rfl

-- 无捐赠时分别只缺申办报告、只缺办学条件。对调两列会颠倒以下两例的结论。
example : directFile.expected .established .established
    ⟨.negated, .established, .established, .negated, .negated⟩
    ⟨.established, .established, .established, .established, .established, .established⟩ =
    (.established, .negated) := rfl

example : directFile.expected .negated .established
    ⟨.established, .established, .established, .negated, .negated⟩
    ⟨.established, .established, .established, .established, .established, .established⟩ =
    (.negated, .established) := rfl

theorem setup_direct_two_tests (c s : FactStatus) (p : Preparation) (f : CommonFile) :
    directFile.expected c s p f = (.established, .established) ↔
      (c = .established ∧ s = .established) ∧
      preparationFile.expected p = .established ∧ commonComplete f = .established := by
  simp [directFile, FactStatus.and_eq_established_iff]

theorem setup_certificate_contrast (p : Preparation) (f : CommonFile) (r : FactStatus)
    (hp : preparationFile.expected p = .established) (hf : commonComplete f = .established) :
    directFile.expected .established .established p f = (.established, .established) ∧
    afterPreparation.expected .negated r f = .negated := by
  simp [directFile, afterPreparation, hp, hf]
  exact ⟨rfl, rfl⟩

example : directFile.expected .established .established
    ⟨.established, .established, .established, .negated, .negated⟩
    ⟨.established, .established, .established, .established, .established, .established⟩ =
    (.established, .established) := rfl

/-- 已正式批准设立的学校。按细则原称依次核民政、事业单位登记管理、工商登记路径。
2016-12-30 为文件落款。https://hudong.moe.gov.cn/srcsite/A03/s3014/201701/t20170118_295142.html -/
@[legal_model] def registrars :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus →
      FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.pending "private-school-registration-rules" "民办学校分类登记实施细则",
        "2016-12-30", 7, "1"⟩,
        "正式批准设立的非营利性民办学校，符合《民办非企业单位登记管理暂行条例》等民办非企业单位登记管理有关规定的到民政部门登记为民办非企业单位，符合《事业单位登记管理暂行条例》等事业单位登记管理有关规定的到事业单位登记管理机关登记为事业单位。"⟩
     supporting := [⟨⟨⟨.pending "private-school-registration-rules" "民办学校分类登记实施细则",
        "2016-12-30", 9, "1"⟩,
        "正式批准设立的营利性民办学校,依据法律法规规定的管辖权限到工商行政管理部门办理登记。"⟩,
        .relatedProvision, "营利性路径另核管辖。"⟩]
     methods := [.literal]
     conclusion := "非营利性分核两类登记条件，营利性核工商登记管辖。"
     scopeNote := "只查路径条件，不选择唯一机关，不判断现实机构承继、级别或登记结果。"
     externalFacts := ["是否非营利性、民办非企业单位条件、事业单位条件、工商管辖。分类否仅指营利性。"] },
   fun nonprofit civil institution jurisdiction =>
     match nonprofit with
     | .established => (civil, institution, .negated)
     | .negated => (.negated, .negated, jurisdiction)
     | .undetermined => (.undetermined, .undetermined, .undetermined)⟩

theorem setup_registrar_partition (n c i j : FactStatus) :
    ((registrars.expected n c i j).1 = .established ↔ n = .established ∧ c = .established) ∧
    ((registrars.expected n c i j).2.1 = .established ↔ n = .established ∧ i = .established) ∧
    ((registrars.expected n c i j).2.2 = .established ↔ n = .negated ∧ j = .established) := by
  cases n <;> simp [registrars]

/-- 分别问国家优惠政策和公办同等待遇条款是否适用。 -/
@[legal_model] def taxBasis : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 47, "1"⟩,
        "民办学校享受国家规定的税收优惠政策；其中，非营利性民办学校享受与公办学校同等的税收优惠政策。"⟩
     methods := [.literal]
     conclusion := "国家规定的优惠面向民办学校，同等待遇另须非营利性。"
     scopeNote := "未确认民办学校身份不作判断。未触发同等待遇不推出实际待遇较低。"
     externalFacts := ["是否民办学校、是否非营利性。"] },
   fun school nonprofit => if school = .established then (.established, nonprofit)
     else (.undetermined, .undetermined)⟩

theorem setup_tax_distinction (s n : FactStatus) :
    ((taxBasis.expected s n).1 = .established ↔ s = .established) ∧
    ((taxBasis.expected s n).2 = .established ↔ s = .established ∧ n = .established) := by
  cases s <;> simp [taxBasis]

/-- 对民办学校，分别核同等原则的用地优惠和营利性学校按国家规定供地的适用条件。 -/
@[legal_model] def landBasis :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 51, "1"⟩,
        "新建、扩建非营利性民办学校，人民政府应当按照与公办学校同等原则，以划拨等方式给予用地优惠。新建、扩建营利性民办学校，人民政府应当按照国家规定供给土地。"⟩
     methods := [.literal]
     conclusion := "新建或扩建才触发本款分类供地规则。划拨只是优惠方式之一。"
     scopeNote := "仅核本款适用条件，不判具体供地方式和面积。"
     externalFacts := ["新建、扩建、非营利性。分类否仅指营利性。"] },
   fun build expand nonprofit =>
     let project := build.or expand
     (project.and nonprofit, project.and nonprofit.not)⟩

theorem setup_land_routes (b e n : FactStatus) :
    ((landBasis.expected b e n).1 = .established ↔
      (b = .established ∨ e = .established) ∧ n = .established) ∧
    ((landBasis.expected b e n).2 = .established ↔
      (b = .established ∨ e = .established) ∧ n = .negated) := by
  cases b <;> cases e <;> cases n <;> decide

theorem setup_tax_without_land (b e : FactStatus) :
    ((taxBasis.expected .established .established).2 = .established ∧
      (landBasis.expected b e .established).1 = .negated) ↔
      b = .negated ∧ e = .negated := by
  cases b <;> cases e <;> decide

/-- 分立或合并。按同一报批行为核查清算在先、报送主体和审批机关批准。 -/
@[legal_model] def reorganization :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 53, "1"⟩,
        "民办学校的分立、合并，在进行财务清算后，由学校理事会或者董事会报审批机关批准。"⟩
     methods := [.literal]
     conclusion := "理事会或董事会报批，清算须在报批之前，另须审批机关批准。"
     scopeNote := "仅核本款手续，批准不反推清算。"
     externalFacts := ["报批前已清算、理事会报审批机关、董事会报审批机关、该机关批准。"] },
   fun prior council board approved => prior.and ((council.or board).and approved)⟩

theorem setup_reorganization_steps (p c b a : FactStatus) :
    reorganization.expected p c b a = .established ↔
      p = .established ∧ (c = .established ∨ b = .established) ∧ a = .established := by
  cases p <;> cases c <;> cases b <;> cases a <;> decide

/-- 已受理的分立、合并申请。只核审批机关书面答复，不将答复等同批准。 -/
@[legal_model] def reply :
    LegalModel (Ymd → Ymd → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 53, "2"⟩,
        "申请分立、合并民办学校的，审批机关应当自受理之日起三个月内以书面形式答复；其中申请分立、合并民办高等学校的，审批机关也可以自受理之日起六个月内以书面形式答复。"⟩
     methods := [.literal]
     conclusion := "三个月内均可，超过三个月至六个月仅民办高校可用。"
     scopeNote := "核原始月限和书面形式，不处理顺延、扣除。日期无效或答复早于受理则未定。"
     assumptions := ["受理日加公历月，无对应日取月末。按内含届满日，日序比较。"]
     externalFacts := ["受理日、答复日、是否民办高校、是否书面。"] },
   fun a b higher written =>
     match a.addMonthsClamped? 3, a.addMonthsClamped? 6 with
     | some x, some y =>
       if !b.valid || b.toOrdinal < a.toOrdinal then .undetermined
       else if b.toOrdinal ≤ x.toOrdinal then written
       else if b.toOrdinal ≤ y.toOrdinal then higher.and written
       else .negated
     | _, _ => .undetermined⟩

/-- 任意有效答复日，按两个截止日的次日分段，含两端点及相邻日。 -/
theorem setup_reply_intervals (a b x y : Ymd) (h w : FactStatus)
    (hx : a.addMonthsClamped? 3 = some x) (hy : a.addMonthsClamped? 6 = some y)
    (v : b.valid) (ord : a.toOrdinal ≤ b.toOrdinal) :
    reply.expected a b h w =
      if b.toOrdinal < x.toOrdinal + 1 then w
      else if b.toOrdinal < y.toOrdinal + 1 then h.and w else .negated := by
  simp [reply, hx, hy, v, Nat.not_lt.mpr ord, Nat.lt_succ_iff]

theorem setup_reply_invalid (a b : Ymd) (h w : FactStatus)
    (bad : a.valid = false ∨ b.valid = false ∨ b.toOrdinal < a.toOrdinal) :
    reply.expected a b h w = .undetermined := by
  rcases bad with ha | hb | ho
  · simp [reply, Ymd.addMonthsClamped?, ha]
  · simp [reply, Ymd.addMonthsClamped?, hb]; split <;> rfl
  · simp [reply, Ymd.addMonthsClamped?, ho]; split <;> rfl

example : reply.expected ⟨2023,8,31⟩ ⟨2024,2,29⟩ .established .established = .established := by decide
example : reply.expected ⟨2023,8,31⟩ ⟨2024,3,1⟩ .established .established = .negated := by decide

/-- 按办理顺序核对。两种同意均指清算后、报核准前作出。 -/
@[legal_model] def changeSponsor :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_04_040", "2018-12-29", 54, "1"⟩,
        "民办学校举办者的变更，须由举办者提出，在进行财务清算后，经学校理事会或者董事会同意，报审批机关核准。"⟩
     methods := [.literal]
     conclusion := "须举办者提出，清算后经理事会或董事会同意，再报审批机关核准。"
     scopeNote := "只核变更程序，不移用分立、合并答复期。"
     externalFacts := ["举办者提出、同一变更已进行财务清算、按序取得理事会或董事会同意、报审批机关并获核准。"] },
   fun sponsor cleared council board confirmed =>
     sponsor.and (cleared.and ((council.or board).and confirmed))⟩

theorem setup_change_sequence (s p c b a : FactStatus) :
    changeSponsor.expected s p c b a = .established ↔
      s = .established ∧ p = .established ∧
      (c = .established ∨ b = .established) ∧ a = .established := by
  have alt (u v : FactStatus) : u.or v = .established ↔
      u = .established ∨ v = .established := by cases u <;> cases v <;> decide
  simp only [changeSponsor, FactStatus.and_eq_established_iff, alt]

theorem setup_change_no_substitution (s p c b : FactStatus)
    (missing : s = .negated ∨ p = .negated) :
    changeSponsor.expected s p c b .established = .negated := by
  rcases missing with hs | hp
  · subst s; rfl
  · subst p; cases s <;> rfl

-- 分开核对统领句、各项和不同款，防止计算不变却误引邻条。
example :
    [sponsorCheck.reading, approvalRoute.reading, preparationFile.reading,
     afterPreparation.reading, directFile.reading, registrars.reading, taxBasis.reading,
     landBasis.reading, reorganization.reading, reply.reading, changeSponsor.reading].map
      (fun r => (r.source :: r.supporting.map (·.source)).map
        (fun s => (s.provision.article, s.provision.paragraph))) =
    [[(10,"1"), (10,"2"), (10,"3")], [(12,"1")],
     [(13,"1"), (13,"1.1"), (13,"1.2"), (13,"1.3"), (13,"1.4")],
     [(15,"1"), (15,"1.1"), (15,"1.2"), (15,"1.3"), (15,"1.4"), (15,"1.5")],
     [(16,"1"), (13,"1"), (15,"1")], [(7,"1"), (9,"1")], [(47,"1")],
     [(51,"1")], [(53,"1")], [(53,"2")], [(54,"1")]] := by decide

end CnLaw.Semantics.PrivateEducation.Setup
