import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国证券法》信息披露的触发、程序与监督
2019-12-28 修订，2020-03-01 施行。第78、82、83、84、86、87条选款。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html

按同一证券、同一信息及同一时点判断。各条分开核对，主体身份和适用范围
由外部查明。证据冲突的事实输入未定。否定只针对所查条件，不推定免责。
-/

namespace CnLaw.Semantics.Securities.DisclosureDuties
open CnLaw CnLaw.Organization

/-- 外部未确认适用范围时，不对其作个案判断。 -/
@[legal_model] def inScope (subject result : FactStatus) : FactStatus :=
  if subject = .established then result else .undetermined

@[legal_model] def domesticRelease :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 78 "3"
       "证券同时在境内境外公开发行、交易的，其信息披露义务人在境外披露的信息，应当在境内同时披露。"
     methods := [.literal]
     conclusion := "境内外同时公开发行、交易的证券在境外披露某信息时，境内须同步披露该信息。"
     scopeNote := "只判同步义务，不反推境内实际发布。"
     externalFacts := ["依次核定信息披露义务人身份、法定跨境情形、该人在境外披露该信息。"] },
   fun subject dual overseas => inScope subject (dual.and overseas)⟩

theorem securities_domestic_trigger (d o : FactStatus) :
    domesticRelease.expected .established d o =
      (if d = .negated ∨ o = .negated then .negated
       else if d = .established ∧ o = .established then .established else .undetermined) := by
  cases d <;> cases o <;> decide

theorem securities_unverified_obligor (s d o : FactStatus) (h : s ≠ .established) :
    domesticRelease.expected s d o = .undetermined := by
  simp [domesticRelease, inScope, h]

/-- 任一所列职务均可进入书面意见程序。 -/
@[legal_model, legal_non_action] inductive Office where
  | director -- 董事
  | supervisor -- 监事
  | executive -- 高级管理人员
  deriving DecidableEq

@[legal_model] def officers :
    LegalModel (List Office) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 82 "4"
       "董事、监事和高级管理人员无法保证证券发行文件和定期报告内容的真实性、准确性、完整性或者有异议的，应当在书面确认意见中发表意见并陈述理由，发行人应当披露。"
     methods := [.literal]
     conclusion := "任一所列职务均可进入书面意见程序。"
     scopeNote := "仅限本款所列范围。" },
   [.director, .supervisor, .executive]⟩

@[legal_model] def officersTerms : LegalModel.EnumerationMapping officers where
  entries := [("董事", [.director]),
              ("监事", [.supervisor]),
              ("高级管理人员", [.executive])]

/-- 按当前文件所属类别核定程序范围。 -/
@[legal_model, legal_non_action] inductive Document where
  | issue -- 证券发行文件
  | periodic -- 定期报告
  deriving DecidableEq

@[legal_model] def documents :
    LegalModel (List Document) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 82 "4"
       "董事、监事和高级管理人员无法保证证券发行文件和定期报告内容的真实性、准确性、完整性或者有异议的，应当在书面确认意见中发表意见并陈述理由，发行人应当披露。"
     methods := [.literal]
     conclusion := "按当前文件所属类别核定程序范围。"
     scopeNote := "仅限本款所列范围。" },
   [.issue, .periodic]⟩

@[legal_model] def documentsTerms : LegalModel.EnumerationMapping documents where
  entries := [("证券发行文件", [.issue]),
              ("定期报告", [.periodic])]

@[legal_model] def opinionScope :
    LegalModel ((Office → FactStatus) → (Document → FactStatus) → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 82 "4"
       "董事、监事和高级管理人员无法保证证券发行文件和定期报告内容的真实性、准确性、完整性或者有异议的，应当在书面确认意见中发表意见并陈述理由，发行人应当披露。"
     methods := [.literal]
     conclusion := "任一所列职务与任一所列文件相配即可。"
     scopeNote := "只核人和文件，未确认范围时不得径作程序结论。"
     externalFacts := ["当前人员任职及文件类别逐项核定。"] },
   fun holds covers =>
     (officers.expected.foldr (fun x acc => (holds x).or acc) .negated).and
       (documents.expected.foldr (fun x acc => (covers x).or acc) .negated)⟩

theorem securities_opinion_scope (h : Office → FactStatus) (d : Document → FactStatus) :
    opinionScope.expected h d = .established ↔
      (h .director = .established ∨ h .supervisor = .established ∨ h .executive = .established) ∧
      (d .issue = .established ∨ d .periodic = .established) := by
  change ((h .director).or ((h .supervisor).or ((h .executive).or .negated))).and
    ((d .issue).or ((d .periodic).or .negated)) = .established ↔ _
  cases h .director <;> cases h .supervisor <;> cases h .executive <;>
    cases d .issue <;> cases d .periodic <;> decide

/-- 顺次输出发表意见并陈述理由的义务、发行人披露该意见的义务、直接申请权限。
拒绝披露按针对已提交意见的事实核定，和明确未提交并存时后两项待核。 -/

@[legal_model] def opinionSteps :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 82 "4"
       "董事、监事和高级管理人员无法保证证券发行文件和定期报告内容的真实性、准确性、完整性或者有异议的，应当在书面确认意见中发表意见并陈述理由，发行人应当披露。发行人不予披露的，董事、监事和高级管理人员可以直接申请披露。"
     methods := [.literal]
     conclusion := "不能保证或有异议即须说明；有该意见供披露时核发行人义务，不予披露才可直接申请。"
     scopeNote := "仅追踪本款意见；不要求发行人先认可理由，也不判申请结果。"
     externalFacts := ["依次为前述范围、无法保证真实性准确性完整性、有异议、已在书面确认意见中发表意见、发行人不予披露。"] },
   fun scope unable objection given refusal =>
     let duty := inScope scope (unable.or objection)
     let disclose := if given = .negated ∧ refusal = .established then FactStatus.undetermined
                     else inScope scope (duty.and given)
     (duty, disclose, inScope scope (disclose.and refusal))⟩

theorem securities_explain_either (u o g r : FactStatus) :
    (opinionSteps.expected .established u o g r).1 =
      (if u = .established ∨ o = .established then .established
       else if u = .negated ∧ o = .negated then .negated else .undetermined) := by
  cases u <;> cases o <;> rfl

theorem securities_opinion_conflict (u o : FactStatus) :
    opinionSteps.expected .established u o .negated .established =
      (u.or o, .undetermined, .undetermined) := by
  cases u <;> cases o <;> rfl

/-- 未证实范围时，即便声称已经拒绝披露，也不推定申请权限或排除该权限。 -/
theorem securities_opinion_outside (h : Office → FactStatus) (d : Document → FactStatus)
    (u o g r : FactStatus) (hs : opinionScope.expected h d ≠ .established) :
    opinionSteps.expected (opinionScope.expected h d) u o g r =
      (.undetermined, .undetermined, .undetermined) := by
  simp [opinionSteps, inScope, hs]

/-- 从任职和文件证据一直核到直接申请。拒绝本身不能替代意见的提出。 -/
theorem securities_direct_application (h : Office → FactStatus) (d : Document → FactStatus)
    (u o g r : FactStatus) :
    (opinionSteps.expected (opinionScope.expected h d) u o g r).2.2 = .established ↔
      (h .director = .established ∨ h .supervisor = .established ∨ h .executive = .established) ∧
      (d .issue = .established ∨ d .periodic = .established) ∧
      (u = .established ∨ o = .established) ∧ g = .established ∧ r = .established := by
  rw [← and_assoc, ← securities_opinion_scope]
  by_cases hs : opinionScope.expected h d = .established
  · rw [hs]
    cases u <;> cases o <;> cases g <;> cases r <;> decide
  · rw [securities_opinion_outside h d u o g r hs]
    simp [hs]

theorem securities_opinion_evidence (u o g r : FactStatus)
    (consistent : g ≠ .negated ∨ r ≠ .established) :
    (opinionSteps.expected .established u o g r).2 =
      (g.and (u.or o), r.and (g.and (u.or o))) := by
  cases u <;> cases o <;> cases g <;> cases r <;> first | rfl | simp at consistent

/-- 另有规定须分义务核定其来源与适用。 -/
@[legal_model, legal_non_action] inductive ExceptionSource where
  | law -- 法律
  | regulation -- 行政法规
  deriving DecidableEq

@[legal_model] def exceptions :
    LegalModel (List ExceptionSource) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 83 "1"
       "但是，法律、行政法规另有规定的除外。"
     methods := [.literal]
     conclusion := "另有规定须分义务核定其来源与适用。"
     scopeNote := "仅限本款所列范围。" },
   [.law, .regulation]⟩

@[legal_model] def exceptionsTerms : LegalModel.EnumerationMapping exceptions where
  entries := [("法律", [.law]),
              ("行政法规", [.regulation])]

@[legal_model] def equalAccess :
    LegalModel (FactStatus → (ExceptionSource → FactStatus) → (ExceptionSource → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 83 "1"
       "信息披露义务人披露的信息应当同时向所有投资者披露，不得提前向任何单位和个人泄露。但是，法律、行政法规另有规定的除外。"
     methods := [.literal]
     conclusion := "分别核定向全体投资者同时披露、禁止提前泄露两项一般规则是否适用。"
     scopeNote := "仅核一般规则，例外成立不推导可以泄露。"
     externalFacts := ["披露主体适格性、按来源分别核定两项义务是否有适用的特别规定。"] },
   fun subject access leak =>
     let applies := fun ex : ExceptionSource → FactStatus =>
       inScope subject (exceptions.expected.foldr (fun x acc => (ex x).or acc) .negated).not
     (applies access, applies leak)⟩

theorem securities_access_exceptions (a l : ExceptionSource → FactStatus) :
    equalAccess.expected .established a l =
      ((a .law).not.and (a .regulation).not, (l .law).not.and (l .regulation).not) := by
  have h (e : ExceptionSource → FactStatus) :
      inScope .established
        (exceptions.expected.foldr (fun x acc => (e x).or acc) FactStatus.negated).not =
        (e .law).not.and (e .regulation).not := by
    change inScope .established ((e .law).or ((e .regulation).or .negated)).not = _
    cases e .law <;> cases e .regulation <;> rfl
  exact Prod.ext (h a) (h l)

@[legal_model] def confidential :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 83 "2"
       "任何单位和个人不得非法要求信息披露义务人提供依法需要披露但尚未披露的信息。任何单位和个人提前获知的前述信息，在依法披露前应当保密。"
     methods := [.literal]
     conclusion := "依法须披露的信息在依法披露前，提前获知者负保密义务。"
     scopeNote := "适用于任何单位和个人，只核保密，不判非法索取。"
     externalFacts := ["依法须披露、已依法披露、曾提前获知。"] },
   fun required released learned => required.and (released.not.and learned)⟩

theorem securities_secrecy_window (m p k : FactStatus) :
    confidential.expected m p k =
      (if m = .negated ∨ p = .established ∨ k = .negated then .negated
       else if m = .established ∧ p = .negated ∧ k = .established then .established
       else .undetermined) := by
  cases m <;> cases p <;> cases k <;> decide

@[legal_model] def voluntary :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 84 "1"
       "除依法需要披露的信息之外，信息披露义务人可以自愿披露与投资者作出价值判断和投资决策有关的信息，但不得与依法披露的信息相冲突，不得误导投资者。"
     methods := [.literal]
     conclusion := "区分自愿披露的对象范围与同时满足不冲突、不误导的结果。"
     scopeNote := "限本款路径，范围外不推定禁止或免于强制披露。"
     externalFacts := ["义务人资格、依法须披露、与投资者价值判断和投资决策有关、冲突、误导。"] },
   fun subject required relevant conflict misleading =>
     let eligible := required.not.and relevant
     (inScope subject eligible, inScope subject (eligible.and (conflict.or misleading).not))⟩

theorem securities_voluntary_limits (m v c i : FactStatus) :
    voluntary.expected .established m v c i =
      (v.and m.not, (v.and m.not).and (c.not.and i.not)) := by
  cases m <;> cases v <;> cases c <;> cases i <;> rfl

/-- 强制披露信息不能走自愿路径，即使没有误导或冲突。提前获知者仍须保密。 -/
theorem securities_required_before_release (v c i : FactStatus) :
    voluntary.expected .established .established v c i = (.negated, .negated) ∧
    confidential.expected .established .negated .established = .established := by
  cases v <;> cases c <;> cases i <;> decide

/-- 发布须覆盖两类渠道。 -/
@[legal_model, legal_non_action] inductive Channel where
  | website -- 证券交易场所的网站
  | media -- 符合国务院证券监督管理机构规定条件的媒体
  deriving DecidableEq

@[legal_model] def channels :
    LegalModel (List Channel) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 86 "1"
       "依法披露的信息，应当在证券交易场所的网站和符合国务院证券监督管理机构规定条件的媒体发布"
     methods := [.literal]
     conclusion := "发布须覆盖两类渠道。"
     scopeNote := "仅限本款所列范围。" },
   [.website, .media]⟩

@[legal_model] def channelsTerms : LegalModel.EnumerationMapping channels where
  entries := [("证券交易场所的网站", [.website]),
              ("符合国务院证券监督管理机构规定条件的媒体", [.media])]

/-- 供公众查阅的置备地点须齐全。 -/
@[legal_model, legal_non_action] inductive Location where
  | domicile -- 公司住所
  | venue -- 证券交易场所
  deriving DecidableEq

@[legal_model] def locations :
    LegalModel (List Location) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 86 "1"
       "同时将其置备于公司住所、证券交易场所，供社会公众查阅。"
     methods := [.literal]
     conclusion := "供公众查阅的置备地点须齐全。"
     scopeNote := "仅限本款所列范围。" },
   [.domicile, .venue]⟩

@[legal_model] def locationsTerms : LegalModel.EnumerationMapping locations where
  entries := [("公司住所", [.domicile]),
              ("证券交易场所", [.venue])]

@[legal_model] def availability :
    LegalModel (FactStatus → (Channel → FactStatus) → (Location → FactStatus) → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 86 "1"
       "依法披露的信息，应当在证券交易场所的网站和符合国务院证券监督管理机构规定条件的媒体发布，同时将其置备于公司住所、证券交易场所，供社会公众查阅。"
     methods := [.literal]
     conclusion := "分别核发布是否齐全及是否在发布同时于两处置备供公众查阅。"
     scopeNote := "限依法披露的信息。发布可发生在其他渠道，置备时间按实际发布核实，时点无法确定时相应事实待核。"
     externalFacts := ["适用范围、逐渠道发布、逐地点同步置备供查阅。"] },
   fun scope posted available =>
     (inScope scope (FactStatus.all (channels.expected.map posted)),
      inScope scope (FactStatus.all (locations.expected.map available)))⟩

theorem securities_publication_pair (p : Channel → FactStatus) (a : Location → FactStatus) :
    availability.expected .established p a =
      ((p .media).and (p .website), (a .venue).and (a .domicile)) := by
  change (inScope .established ((p .website).and ((p .media).and .established)),
          inScope .established ((a .domicile).and ((a .venue).and .established))) = _
  cases p .website <;> cases p .media <;> cases a .domicile <;> cases a .venue <;> rfl

theorem securities_missing_site (p : Channel → FactStatus) (h : p .website = .negated) :
    availability.expected .established p (fun _ => .established) =
      (.negated, .established) := by
  rw [securities_publication_pair, h]
  cases p .media <;> rfl

@[legal_model] def venueOversight :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_03_013", "2020-03-01"⟩ 87 "2"
       "证券交易场所应当对其组织交易的证券的信息披露义务人的信息披露行为进行监督，督促其依法及时、准确地披露信息。"
     methods := [.literal]
     conclusion := "对本场所组织交易的证券，场所须监督相应义务人的披露行为并督促其依法及时、准确披露。"
     scopeNote := "只核该项监督和督促义务的共同触发，不以已经发现违规为条件。"
     externalFacts := ["证券交易场所身份、是否由其组织交易、所查行为是否属于该证券信息披露义务人的披露行为。"] },
   fun venue organized conduct => inScope venue (organized.and conduct)⟩

theorem securities_venue_scope (v o c : FactStatus) :
    venueOversight.expected v o c =
      (if v ≠ .established then .undetermined
       else if o = .negated ∨ c = .negated then .negated
       else if o = .established ∧ c = .established then .established else .undetermined) := by
  cases v <;> cases o <;> cases c <;> decide

example : equalAccess.expected .established (fun _ => .negated)
    (fun _ => .undetermined) = (.established, .undetermined) := by decide

example : opinionSteps.expected .established .undetermined .established .established
    .undetermined = (.established, .established, .undetermined) := by decide

-- 按法条顺序锁定主引和所有辅引的位置。
example :
    let pos := fun src : LawSource.SourceText => (src.provision.article, src.provision.paragraph)
    [domesticRelease.reading,
     officers.reading,
     documents.reading,
     opinionScope.reading,
     opinionSteps.reading,
     exceptions.reading,
     equalAccess.reading,
     confidential.reading,
     voluntary.reading,
     channels.reading,
     locations.reading,
     availability.reading,
     venueOversight.reading].map
      (fun r => (pos r.source, r.supporting.map (fun e => pos e.source))) =
    [((78, "3"), []),
     ((82, "4"), []),
     ((82, "4"), []),
     ((82, "4"), []),
     ((82, "4"), []),
     ((83, "1"), []),
     ((83, "1"), []),
     ((83, "2"), []),
     ((84, "1"), []),
     ((86, "1"), []),
     ((86, "1"), []),
     ((86, "1"), []),
     ((87, "2"), [])] := by rfl

end CnLaw.Semantics.Securities.DisclosureDuties
