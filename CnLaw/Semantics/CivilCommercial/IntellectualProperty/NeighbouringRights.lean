import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国著作权法》与著作权有关的权利及其保护
2020年第三次修正，2021-06-01施行。国家版权局正文
https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html

第33、34条核图书合同，第39、41、44条区分表演与制品，第48条核电视播放，
第49至51条区分技术措施与权利管理信息。适用版本另核。每次只查同一对象和行为，
事实冲突填未定，主体或场景不符不推定免责。期限只问是否已过法定末日。
-/
namespace CnLaw.Semantics.NeighbouringRights
open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_model] def exclusiveBook : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 33 "1"
        "图书出版者对著作权人交付出版的作品，按照合同约定享有的专有出版权受法律保护，他人不得出版该作品。"
     methods := [.literal]
     conclusion := "作品已交付出版且合同在所查范围和时点赋予专有出版权，才据此禁止他人出版。"
     scopeNote := "只核本条保护条件，不由交付推定专有或固定年限。"
     externalFacts := ["图书出版者身份、著作权人交付出版、合同专有约定覆盖本次出版。"] },
   fun publisher delivered grant =>
     if publisher = .established then delivered.and grant else .undetermined⟩

@[legal_model] def bookPerformance : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 34 "1"
        "著作权人应当按照合同约定期限交付作品。图书出版者应当按照合同约定的出版质量、期限出版图书。"
     methods := [.literal]
     conclusion := "交付期限约束著作权人，出版者还须同时符合约定质量和出版期限。"
     scopeNote := "分别检查双方履约，不从逾期推断专有权消灭。"
     externalFacts := ["图书出版合同关系、按期交付、出版质量合约、按期出版。"] },
   fun contract delivery quality timely =>
     if contract = .established then (delivery, quality.and timely)
     else (.undetermined, .undetermined)⟩

theorem book_exclusivity_iff (p d g : FactStatus) :
    exclusiveBook.expected p d g = .established ↔
      p = .established ∧ d = .established ∧ g = .established := by
  cases p <;> cases d <;> cases g <;> decide

theorem book_publisher_performance (d q t : FactStatus) :
    (bookPerformance.expected .established d q t).1 = d ∧
    ((bookPerformance.expected .established d q t).2 = .established ↔
      q = .established ∧ t = .established) :=
  ⟨rfl, FactStatus.and_eq_established_iff q t⟩

/-- 第39条第1款的权利类别，按印刷项号区分，同一项内的使用方式不拆成多个期限。 -/
@[legal_model, legal_non_action] inductive PerformerRight where
  | identity
  | integrity
  | liveTransmission
  | fixation
  | recordedCopies
  | network
  deriving DecidableEq, Repr

@[legal_model] def identityRight : LegalModel (List PerformerRight) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 39 "1.1"
        "（一）表明表演者身份；"
     methods := [.literal]
     conclusion := "本项保护表演者人格利益，未列许可获酬。"
     scopeNote := "限表演者对其表演的第1项权利。" },
   [.identity]⟩

@[legal_model] def identityTerms : LegalModel.EnumerationMapping identityRight :=
  { entries := [("表明表演者身份", [.identity])] }

@[legal_model] def integrityRight : LegalModel (List PerformerRight) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 39 "1.2"
        "（二）保护表演形象不受歪曲；"
     methods := [.literal]
     conclusion := "本项保护表演者人格利益，未列许可获酬。"
     scopeNote := "限表演者对其表演的第2项权利。" },
   [.integrity]⟩

@[legal_model] def integrityTerms : LegalModel.EnumerationMapping integrityRight :=
  { entries := [("保护表演形象不受歪曲", [.integrity])] }

@[legal_model] def liveTransmissionRight : LegalModel (List PerformerRight) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 39 "1.3"
        "（三）许可他人从现场直播和公开传送其现场表演，并获得报酬；"
     methods := [.literal]
     conclusion := "本项把特定使用方式的许可与获酬列在一起。"
     scopeNote := "限表演者对其表演的第3项权利。" },
   [.liveTransmission]⟩

@[legal_model] def liveTransmissionTerms : LegalModel.EnumerationMapping liveTransmissionRight :=
  { entries := [("许可他人从现场直播和公开传送其现场表演，并获得报酬", [.liveTransmission])] }

@[legal_model] def fixationRight : LegalModel (List PerformerRight) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 39 "1.4"
        "（四）许可他人录音录像，并获得报酬；"
     methods := [.literal]
     conclusion := "本项把特定使用方式的许可与获酬列在一起。"
     scopeNote := "限表演者对其表演的第4项权利。" },
   [.fixation]⟩

@[legal_model] def fixationTerms : LegalModel.EnumerationMapping fixationRight :=
  { entries := [("许可他人录音录像，并获得报酬", [.fixation])] }

@[legal_model] def recordedCopiesRight : LegalModel (List PerformerRight) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 39 "1.5"
        "（五）许可他人复制、发行、出租录有其表演的录音录像制品，并获得报酬；"
     methods := [.literal]
     conclusion := "本项把特定使用方式的许可与获酬列在一起。"
     scopeNote := "限表演者对其表演的第5项权利。" },
   [.recordedCopies]⟩

@[legal_model] def recordedCopiesTerms : LegalModel.EnumerationMapping recordedCopiesRight :=
  { entries := [("许可他人复制、发行、出租录有其表演的录音录像制品，并获得报酬", [.recordedCopies])] }

@[legal_model] def networkRight : LegalModel (List PerformerRight) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 39 "1.6"
        "（六）许可他人通过信息网络向公众传播其表演，并获得报酬。"
     methods := [.literal]
     conclusion := "本项把特定使用方式的许可与获酬列在一起。"
     scopeNote := "限表演者对其表演的第6项权利。" },
   [.network]⟩

@[legal_model] def networkTerms : LegalModel.EnumerationMapping networkRight :=
  { entries := [("许可他人通过信息网络向公众传播其表演，并获得报酬", [.network])] }

@[legal_model] def workClearance : LegalModel (FactStatus → PerformerRight → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 39 "2"
        "被许可人以前款第三项至第六项规定的方式使用作品，还应当取得著作权人许可，并支付报酬。"
     supporting := [ ⟨liveTransmissionRight.reading.source,
        .relatedProvision, "确定所援引的许可使用范围。"⟩,
       ⟨fixationRight.reading.source,
        .relatedProvision, "确定所援引的许可使用范围。"⟩,
       ⟨recordedCopiesRight.reading.source,
        .relatedProvision, "确定所援引的许可使用范围。"⟩,
       ⟨networkRight.reading.source,
        .relatedProvision, "确定所援引的许可使用范围。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "第三至六项的被许可人使用作品还要取得著作权人许可并支付报酬，两项都满足才齐备。"
     scopeNote := "前两项不作许可使用判断。只核本款要求，不裁判其他例外。"
     externalFacts := ["被许可人按相应方式使用作品、所涉权利、著作权人许可与付酬。"] },
   fun covered right licence paid =>
     if covered = .established && right ∈
         liveTransmissionRight.expected ++ fixationRight.expected ++
         recordedCopiesRight.expected ++ networkRight.expected then licence.and paid
     else .undetermined⟩

theorem performer_additional_clearance (r : PerformerRight) (l p : FactStatus) :
    workClearance.expected .established r l p = .established ↔
      r ≠ .identity ∧ r ≠ .integrity ∧ l = .established ∧ p = .established := by
  cases r <;> cases l <;> cases p <;> decide

@[legal_model] def unlimitedPerformance : LegalModel (PerformerRight → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 41 "1"
        "本法第三十九条第一款第一项、第二项规定的权利的保护期不受限制。"
     supporting := [ ⟨identityRight.reading.source,
        .relatedProvision, "定位不受限制的权利。"⟩,
       ⟨integrityRight.reading.source,
        .relatedProvision, "定位不受限制的权利。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "不受期限限制的仅为表明身份和保护表演形象不受歪曲两项。"
     scopeNote := "只分类，不判断职务表演归属。"
     externalFacts := ["已识别权利项别。"] },
   fun r => decide (r ∈ identityRight.expected ++ integrityRight.expected)⟩

/-- 已核实起算日和查询日后，比较查询年与末年即包含该年12月31日全天。
查询早于事件、缺日期或公历日期非法时，不给出保护结论。 -/
@[legal_model] def throughFiftiethYear (event query : Option Ymd) : FactStatus :=
  match event, query with
  | some d, some q =>
    if d.valid && q.valid && d.le q then .ofBool (decide (q.year ≤ d.year + 50))
    else .undetermined
  | _, _ => .undetermined

@[legal_model] def performanceTerm : LegalModel (PerformerRight → Option Ymd → Option Ymd → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 41 "2"
        "本法第三十九条第一款第三项至第六项规定的权利的保护期为五十年，截止于该表演发生后第五十年的12月31日。"
     supporting := [ ⟨unlimitedPerformance.reading.source,
        .relatedProvision, "区分不受年限限制的权利。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "第三至六项以表演发生年加五十为末年。前两项在日期有效且表演已发生时不因年限届满。"
     scopeNote := "只核期限。缺失日期不影响单独的无限期分类。"
     externalFacts := ["权利项别、表演发生日和查询日。"] },
   fun r d q =>
     let finite := throughFiftiethYear d q
     if unlimitedPerformance.expected r && finite != .undetermined then .established else finite⟩

@[legal_model] def recordingTerm : LegalModel (Option Ymd → Option Ymd → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 44 "1"
        "录音录像制作者对其制作的录音录像制品，享有许可他人复制、发行、出租、通过信息网络向公众传播并获得报酬的权利；权利的保护期为五十年，截止于该制品首次制作完成后第五十年的12月31日。"
     methods := [.literal]
     conclusion := "以制品首次制作完成年加五十为末年，区别于表演发生年。"
     scopeNote := "限本款制作者权利的期限，不判断权属。"
     externalFacts := ["首次制作完成日与查询日。"] },
   throughFiftiethYear⟩

theorem performer_unlimited_items (r : PerformerRight) :
    unlimitedPerformance.expected r = true ↔ r = .identity ∨ r = .integrity := by
  cases r <;> decide

theorem performer_or_recording_expiry (r : PerformerRight) (d q : Ymd)
    (hd : d.valid) (hq : q.valid) (h : d.le q) :
    (recordingTerm.expected (some d) (some q) = .negated ↔ d.year + 50 < q.year) ∧
    (performanceTerm.expected r (some d) (some q) = .negated ↔
      r ≠ .identity ∧ r ≠ .integrity ∧ d.year + 50 < q.year) := by
  by_cases hy : q.year ≤ d.year + 50
  · simp [performanceTerm, recordingTerm, throughFiftiethYear, hd, hq, h, hy,
      FactStatus.ofBool, Nat.not_lt.mpr hy]
  · cases r <;> simp [performanceTerm, recordingTerm, throughFiftiethYear, hd, hq, h,
      hy, FactStatus.ofBool, Nat.lt_of_not_ge hy, unlimitedPerformance, identityRight, integrityRight]

theorem performance_economic_matches_recording (r : PerformerRight)
    (hi : r ≠ .identity) (hp : r ≠ .integrity) (d q : Option Ymd) :
    performanceTerm.expected r d q = recordingTerm.expected d q := by
  have h : unlimitedPerformance.expected r = false := by
    cases r <;> first | rfl | contradiction
  simp [performanceTerm, recordingTerm, h]

theorem neighbouring_missing_dates (r : PerformerRight) (x : Option Ymd) :
    performanceTerm.expected r none x = .undetermined ∧
    performanceTerm.expected r x none = .undetermined ∧
    recordingTerm.expected none x = .undetermined ∧
    recordingTerm.expected x none = .undetermined := by
  cases x <;> simp [performanceTerm, recordingTerm, throughFiftiethYear]

theorem neighbouring_bad_dates (r : PerformerRight) (d q : Ymd)
    (bad : (d.valid && q.valid && d.le q) = false) :
    performanceTerm.expected r (some d) (some q) = .undetermined ∧
    recordingTerm.expected (some d) (some q) = .undetermined := by
  simp only [performanceTerm, recordingTerm, throughFiftiethYear, bad]
  simp

theorem neighbouring_december_boundary (d : Ymd) (hd : d.valid) :
    let check := recordingTerm.expected (some d)
    check (some ⟨d.year + 50, 12, 30⟩) = .established ∧
    check (some ⟨d.year + 50, 12, 31⟩) = .established ∧
    check (some ⟨d.year + 51, 1, 1⟩) = .negated := by
  have later : ∀ q : Ymd, d.year < q.year → d.le q := by
    intro q h
    simp [Ymd.le, Ymd.lt, h]
  have validEnd : ∀ day, 1 ≤ day → day ≤ 31 → Ymd.valid ⟨d.year + 50, 12, day⟩ := by
    intro day lo hi
    simp [Ymd.valid, daysInMonth, lo, hi]
  have validNext : Ymd.valid ⟨d.year + 51, 1, 1⟩ := by simp [Ymd.valid, daysInMonth]
  simp [recordingTerm, throughFiftiethYear, hd, validEnd, validNext, later, FactStatus.ofBool]

-- 同一表演次年才首次制作完成制品，表演的录制许可权先到期。
example :
    performanceTerm.expected .fixation (some ⟨2024, 2, 29⟩) (some ⟨2075, 1, 1⟩) = .negated ∧
    recordingTerm.expected (some ⟨2025, 1, 1⟩) (some ⟨2075, 1, 1⟩) = .established ∧
    recordingTerm.expected (some ⟨2025, 2, 29⟩) (some ⟨2075, 1, 1⟩) = .undetermined := by decide

@[legal_model, legal_non_action] inductive TelevisionObject where
  | audiovisualWork
  | videoRecording
  deriving DecidableEq, Repr

@[legal_model] def tvObjects : LegalModel (List TelevisionObject) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 48 "1"
        "电视台播放他人的视听作品、录像制品"
     methods := [.literal]
     conclusion := "按播放对象确定首先应取得谁的许可。"
     scopeNote := "限电视台播放他人作品或制品。" },
   [.audiovisualWork, .videoRecording]⟩

@[legal_model] def tvTerms : LegalModel.EnumerationMapping tvObjects :=
  { entries := [("视听作品", [.audiovisualWork]), ("录像制品", [.videoRecording])] }

@[legal_model] def tvClearance : LegalModel (Option TelevisionObject → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 48 "1"
        "电视台播放他人的视听作品、录像制品，应当取得视听作品著作权人或者录像制作者许可，并支付报酬；播放他人的录像制品，还应当取得著作权人许可，并支付报酬。"
     methods := [.literal]
     conclusion := "视听作品核著作权人许可和付酬，录像制品另须同时满足录像制作者一侧的许可与付酬。"
     scopeNote := "只核本条手续是否齐备。未知、主体不符、分类冲突均传空。"
     externalFacts := ["电视台播放他人客体的分类、著作权人许可及付酬、录像制作者许可及付酬。"] },
   fun object licence fee producer payment => match object with
     | some .audiovisualWork => licence.and fee
     | some .videoRecording => (licence.and fee).and (producer.and payment)
     | none => .undetermined⟩

theorem tv_video_both_clearances (l f p t : FactStatus) :
    tvClearance.expected (some .videoRecording) l f p t = .established ↔
      (l = .established ∧ f = .established) ∧ p = .established ∧ t = .established := by
  simp only [tvClearance, FactStatus.and_eq_established_iff]

theorem tv_object_changes_requirements (l f p t : FactStatus) :
    tvClearance.expected (some .audiovisualWork) l f .negated t = l.and f ∧
    tvClearance.expected (some .videoRecording) l f .negated t = .negated ∧
    tvClearance.expected none l f p t = .undetermined := by
  cases l <;> cases f <;> cases p <;> cases t <;> decide

-- 第48条视听作品的三值结果只取决于著作权人许可与付酬。
theorem tv_audiovisual_owner_only (l f p t : FactStatus) :
    tvClearance.expected (some .audiovisualWork) l f p t = l.and f := by
  rfl

-- 若在制作者已许可时再要求向其付酬，此例会误判为手续不齐。
example :
    tvClearance.expected (some .audiovisualWork) .established .established
      .established .negated = .established := by
  rfl

@[legal_model] def mayProtect : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 49 "1"
        "为保护著作权和与著作权有关的权利，权利人可以采取技术措施。"
     supporting := [ ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 49 "3"
        "本法所称的技术措施，是指用于防止、限制未经权利人许可浏览、欣赏作品、表演、录音录像制品或者通过信息网络向公众提供作品、表演、录音录像制品的有效技术、装置或者部件。",
        .relatedProvision, "有效性和作用对象依本款另核。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "权利人为保护著作权或相关权利可采取技术措施。"
     scopeNote := "限已核属第三款技术措施的对象，主体不符或未核不推论禁止。"
     externalFacts := ["权利人身份、是否为保护上述权利。"] },
   fun holder purpose => if holder = .established then purpose else .undetermined⟩

theorem protective_purpose_required (h p : FactStatus) :
    mayProtect.expected h p = .established ↔ h = .established ∧ p = .established := by
  cases h <;> cases p <;> decide

/-- 两条作品获取路径共用发表及正常途径事实。其余三项按具体法定场景分别取证。 -/
@[legal_model] structure BypassFacts where
  published : FactStatus
  normalAccess : FactStatus
  classroomOrResearch : FactStatus
  smallQuantity : FactStatus
  teachingOrResearchStaff : FactStatus
  nonprofit : FactStatus
  accessibleToReadingDisabled : FactStatus
  officialProcedure : FactStatus
  securityTest : FactStatus
  encryptionOrReverseResearch : FactStatus

@[legal_model] def bypassGrounds : LegalModel (BypassFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "1"
        "下列情形可以避开技术措施，但不得向他人提供避开技术措施的技术、装置或者部件，不得侵犯权利人依法享有的其他权利："
     supporting := [ ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "1.1"
        "（一）为学校课堂教学或者科学研究，提供少量已经发表的作品，供教学或者科研人员使用，而该作品无法通过正常途径获取；",
        .relatedProvision, "课堂教学或科研。"⟩,
       ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "1.2"
        "（二）不以营利为目的，以阅读障碍者能够感知的无障碍方式向其提供已经发表的作品，而该作品无法通过正常途径获取；",
        .relatedProvision, "无障碍提供。"⟩,
       ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "1.3"
        "（三）国家机关依照行政、监察、司法程序执行公务；",
        .relatedProvision, "依法执行公务。"⟩,
       ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "1.4"
        "（四）对计算机及其系统或者网络的安全性能进行测试；",
        .relatedProvision, "安全性能测试。"⟩,
       ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "1.5"
        "（五）进行加密研究或者计算机软件反向工程研究。",
        .relatedProvision, "加密或软件反向工程研究。"⟩,
       ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "2"
        "前款规定适用于对与著作权有关的权利的限制。",
        .relatedProvision, "同样适用于相关权利限制。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "五项择一。仅前两项要求作品已发表且无法正常获取，少量与非营利分属不同路径。"
     scopeNote := "只核可避开事由，不把向他人提供工具或侵犯其他权利一并许可。"
     externalFacts := ["各项事实分别核定，公务须核国家机关及法定程序，测试及研究限引文对象。"] },
   fun x =>
     let teaching := (x.classroomOrResearch.and x.smallQuantity).and x.teachingOrResearchStaff
     let access := x.nonprofit.and x.accessibleToReadingDisabled
     let works := (x.published.and x.normalAccess.not).and (teaching.or access)
     works.or (x.officialProcedure.or (x.securityTest.or x.encryptionOrReverseResearch))⟩

@[legal_model] def intentionalBypassBar : LegalModel (BypassFacts → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 49 "2"
        "未经权利人许可，任何组织或者个人不得故意避开或者破坏技术措施，不得以避开或者破坏技术措施为目的制造、进口或者向公众提供有关装置或者部件，不得故意为他人避开或者破坏技术措施提供技术服务。但是，法律、行政法规规定可以避开的情形除外。"
     supporting := [ ⟨bypassGrounds.reading.source,
        .relatedProvision, "本法可避开情形。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "未经许可故意避开且无第五十条或其他法律、行政法规例外才命中禁令。"
     scopeNote := "已核属技术措施且发生避开行为，不判断破坏、装置流通或技术服务。"
     externalFacts := ["各项事由、许可、故意、其他法定可避开情形。"] },
   fun x permission intent other =>
     (permission.not.and intent).and ((bypassGrounds.expected x).or other).not⟩

@[legal_model] def bypassLimits : LegalModel (BypassFacts → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 50 "1"
        "下列情形可以避开技术措施，但不得向他人提供避开技术措施的技术、装置或者部件，不得侵犯权利人依法享有的其他权利："
     supporting := [ ⟨bypassGrounds.reading.source,
        .relatedProvision, "适用五项事由。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "另查有避开事由时是否同时遵守不得提供和不得侵权两项限制。"
     scopeNote := "无已核事由时不评本条附随限制，不倒推避开事由消失。"
     externalFacts := ["五项事由、向他人提供避开技术或装置或部件、侵犯其他权利。"] },
   fun x supply infringe =>
     if bypassGrounds.expected x = .established then supply.not.and infringe.not
     else .undetermined⟩

theorem five_bypass_grounds (x : BypassFacts) :
    bypassGrounds.expected x = .established ↔
      ((x.published = .established ∧ x.normalAccess = .negated) ∧
        (((x.classroomOrResearch = .established ∧ x.smallQuantity = .established) ∧
          x.teachingOrResearchStaff = .established) ∨
          (x.nonprofit = .established ∧ x.accessibleToReadingDisabled = .established))) ∨
      x.officialProcedure = .established ∨ x.securityTest = .established ∨
      x.encryptionOrReverseResearch = .established := by
  have disj (p q : FactStatus) : p.or q = .established ↔
      p = .established ∨ q = .established := by cases p <;> cases q <;> decide
  have neg (p : FactStatus) : p.not = .established ↔ p = .negated := by cases p <;> decide
  simp only [bypassGrounds, disj, FactStatus.and_eq_established_iff, neg]

theorem bypass_limits_both (x : BypassFacts) (s i : FactStatus) :
    bypassLimits.expected x s i = .established ↔
      bypassGrounds.expected x = .established ∧ s = .negated ∧ i = .negated := by
  simp only [bypassLimits]
  cases bypassGrounds.expected x <;> cases s <;> cases i <;> decide

theorem bypass_bar_conditions (x : BypassFacts) (p i o : FactStatus) :
    intentionalBypassBar.expected x p i o = .established ↔
      (p = .negated ∧ i = .established) ∧
      bypassGrounds.expected x = .negated ∧ o = .negated := by
  simp only [intentionalBypassBar, FactStatus.and_eq_established_iff]
  cases bypassGrounds.expected x <;> cases p <;> cases o <;> cases i <;> decide

theorem bypass_test_no_supply (x : BypassFacts) (i : FactStatus) :
    let y := { x with securityTest := .established }
    intentionalBypassBar.expected y .negated .established .negated = .negated ∧
    bypassLimits.expected y .established i = .negated := by
  have hor (s : FactStatus) : s.or .established = .established := by cases s <;> rfl
  simp only [intentionalBypassBar, bypassLimits, bypassGrounds, FactStatus.not]
  simp [show ∀ s : FactStatus, FactStatus.established.or s = .established from
    fun _ => rfl, hor]
  cases i <;> decide

-- 单独检验教学与无障碍路径。正常可得排除这两项，证据欠缺则保持未定。
example :
    let x : BypassFacts := ⟨.established, .negated, .established, .established,
      .established, .negated, .negated, .negated, .negated, .negated⟩
    bypassGrounds.expected x = .established ∧
    bypassGrounds.expected { x with normalAccess := .established } = .negated ∧
    bypassGrounds.expected { x with normalAccess := .undetermined } = .undetermined ∧
    bypassGrounds.expected { x with smallQuantity := .negated } = .negated ∧
    bypassGrounds.expected { x with smallQuantity := .negated, nonprofit := .established, accessibleToReadingDisabled := .established } = .established := by decide

@[legal_model] def informationBars : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_004", "2021-06-01"⟩ 51 "1"
        "未经权利人许可，不得进行下列行为："
     supporting := [ ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 51 "1.1"
        "（一）故意删除或者改变作品、版式设计、表演、录音录像制品或者广播、电视上的权利管理信息，但由于技术上的原因无法避免的除外；",
        .relatedProvision, "技术原因例外。"⟩,
       ⟨.inEdition ⟨"cn_03_004", "2021-06-01"⟩ 51 "1.2"
        "（二）知道或者应当知道作品、版式设计、表演、录音录像制品或者广播、电视上的权利管理信息未经许可被删除或者改变，仍然向公众提供。",
        .relatedProvision, "另核向公众提供。"⟩ ]
     methods := [.literal, .systematic]
     conclusion := "技术上无法避免只排除第一项。第二项独立核对知道或应知未经许可删改及仍向公众提供。"
     scopeNote := "两项可涉及不同删改事件。若指同一事件且许可事实矛盾，先将冲突事实记为未定。"
     externalFacts := ["删改许可、故意删改、技术不可避免、提供许可、知道或应知未经许可删改、仍向公众提供。"] },
   fun editConsent deliberate unavoidable supplyConsent notice publicSupply =>
     ((editConsent.not.and deliberate).and unavoidable.not,
      (supplyConsent.not.and notice).and publicSupply)⟩

theorem information_edit_exception (e d u p k s : FactStatus) :
    (informationBars.expected e d u p k s).1 = .established ↔
      (e = .negated ∧ d = .established) ∧ u = .negated := by
  simp only [informationBars, FactStatus.and_eq_established_iff]
  cases e <;> cases d <;> cases u <;> decide

theorem information_supply_independent (d p k s : FactStatus) :
    (informationBars.expected .negated d .established p k s).1 = .negated ∧
    ((informationBars.expected .negated d .established p k s).2 = .established ↔
      (p = .negated ∧ k = .established) ∧ s = .established) := by
  cases d <;> cases p <;> cases k <;> cases s <;> decide

-- 第51条第二项对任意删改事实均只核提供一侧的三项事实。
theorem information_public_supply_iff (e d u p k s : FactStatus) :
    (informationBars.expected e d u p k s).2 = .established ↔
      (p = .negated ∧ k = .established) ∧ s = .established := by
  simp only [informationBars, FactStatus.and_eq_established_iff]
  cases p <;> cases k <;> cases s <;> decide

theorem information_public_supply_status (e d u p k s : FactStatus) :
    (informationBars.expected e d u p k s).2 = (p.not.and k).and s := by
  rfl

-- 删改在技术上可避免。若第二项也要求技术上不可避免，结果会变成（肯定，否定）。
example :
    informationBars.expected .negated .established .negated .negated .established .established =
      (.established, .established) := by
  rfl

-- 按条款顺序锁定主引和每组辅引的位置。
example :
    [exclusiveBook.reading.source,
     bookPerformance.reading.source,
     identityRight.reading.source,
     integrityRight.reading.source,
     liveTransmissionRight.reading.source,
     fixationRight.reading.source,
     recordedCopiesRight.reading.source,
     networkRight.reading.source,
     workClearance.reading.source,
     unlimitedPerformance.reading.source,
     performanceTerm.reading.source,
     recordingTerm.reading.source,
     tvObjects.reading.source,
     tvClearance.reading.source,
     mayProtect.reading.source,
     intentionalBypassBar.reading.source,
     bypassGrounds.reading.source,
     bypassLimits.reading.source,
     informationBars.reading.source].map
      (fun s => (s.provision.article, s.provision.paragraph)) =
    [(33, "1"), (34, "1"), (39, "1.1"), (39, "1.2"), (39, "1.3"), (39, "1.4"), (39, "1.5"), (39, "1.6"), (39, "2"), (41, "1"), (41, "2"), (44, "1"), (48, "1"), (48, "1"), (49, "1"), (49, "2"), (50, "1"), (50, "1"), (51, "1")] := rfl

example :
    [exclusiveBook.reading.supporting,
     bookPerformance.reading.supporting,
     identityRight.reading.supporting,
     integrityRight.reading.supporting,
     liveTransmissionRight.reading.supporting,
     fixationRight.reading.supporting,
     recordedCopiesRight.reading.supporting,
     networkRight.reading.supporting,
     workClearance.reading.supporting,
     unlimitedPerformance.reading.supporting,
     performanceTerm.reading.supporting,
     recordingTerm.reading.supporting,
     tvObjects.reading.supporting,
     tvClearance.reading.supporting,
     mayProtect.reading.supporting,
     intentionalBypassBar.reading.supporting,
     bypassGrounds.reading.supporting,
     bypassLimits.reading.supporting,
     informationBars.reading.supporting].map
      (fun xs => xs.map (fun x => (x.source.provision.article, x.source.provision.paragraph))) =
    [[],
     [],
     [],
     [],
     [],
     [],
     [],
     [],
     [(39, "1.3"), (39, "1.4"), (39, "1.5"), (39, "1.6")],
     [(39, "1.1"), (39, "1.2")],
     [(41, "1")],
     [],
     [],
     [],
     [(49, "3")],
     [(50, "1")],
     [(50, "1.1"), (50, "1.2"), (50, "1.3"), (50, "1.4"), (50, "1.5"), (50, "2")],
     [(50, "1")],
     [(51, "1.1"), (51, "1.2")]] := rfl

end CnLaw.Semantics.NeighbouringRights
