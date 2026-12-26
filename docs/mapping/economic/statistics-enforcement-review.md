## 统计违法由谁查处，处罚后向谁申请复议？

模块 `CnLaw.Semantics.Economic.Statistics.EnforcementReview`，命名空间 `CnLaw.Semantics.Economic.Statistics.EnforcementReview`

[《中华人民共和国统计法》](https://www.stats.gov.cn/xxgk/zcfggz/tjfl2020/202410/P020241211632705411409.pdf)第36、49、51条，见第9、14页。根据[主席令第三十一号](https://www.stats.gov.cn/gk/tjfg/tjfl/202409/t20240920_1956601.html)和[国家统计局施行时间说明](https://www.stats.gov.cn/gk/tjfg/tjfl/202410/t20241024_1957127.html)，本次修改的内容自2024-09-13起施行，未修改的内容仍按第53条所列2010-01-01施行。

某企业在国家统计局派出调查机构组织实施的调查中发生统计违法。先看调查材料，确认是哪家机构组织实施。再看处罚决定，确认谁作出处罚。当事人不服该派出调查机构的处罚，可以依法向国家统计局申请行政复议，也可依法提起行政诉讼。如果决定出自县政府统计机构，两种救济仍可选择，第49条没有为这种情况指定复议机关。

下表按第36条第1、2款判断个案查处依据时，均已排除法律、行政法规对所问事项另有规定的情形。全国监督检查的组织管理单独核对。

| 条文与证明 | 核对事项 | 定理 |
| --- | --- | --- |
| [第36条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L180) | 第3款适用于所问查处事项时转查特别规定。适用性未明时保留待查。 | `priority` |
| [第36条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L185) | 第1款的全国监督检查组织管理不以案件重大为条件。重大性待核时仅该项查处依据待核。 | `national_scope` |
| [第36条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L190) | 第2款属地查处须在辖区内且排除派出调查例外。已知辖区外即排除此依据。 | `local_iff` |
| [第36条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L198) | 属地依据待核恰有两种情形。已排除调查例外但发生地待核，或调查例外未明且尚未确认在辖区外。两者均不回到第3款另查特别规定。 | `local_pending_iff` |
| [第36条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L204) | 第2款但书只命中组织实施该调查的派出机构。 | `organizer_identity` |
| [第36条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L208) | 已知属于派出调查但组织者编号未明，可排除属地一般依据，具体派出机构待核。 | `partial_origin` |
| [第36条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L215) | 重大案件发生于7号派出机构组织实施的调查，保留国家统计局与7号机构的依据，排除8号机构。 | `concurrent_grounds` |
| [第49条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L274) | 当事人不服第51条范围内机关作出的行政处罚决定，依法有两种救济。仅派出调查机构处罚有本条指定的复议机关。只确认在范围内而类别未明时，复议机关待核。 | `options_iff` |
| [第49条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L287) | 已排除当事人对行政处罚决定不服这一条件，或已知机关在定义外，本条不触发。 | `outside_iff` |
| [第49条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L293) | 区分救济条件待核和仅复议机关待核。 | `pending_iff` |
| [第49条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L301) | 机关范围未知、已知在内、已知在外三种证据产生不同结果。 | `partial_issuer` |
| [第49条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L309) | 组织者相同，实际处罚者若为派出调查机构则向国家统计局复议，若为地方统计机构则本句未指定。 | `decision_controls` |
| [第51条](../../../CnLaw/Semantics/Economic/Statistics/EnforcementReview.lean#L229) | 国家统计局、其派出调查机构、县级以上地方人民政府统计机构三类穷尽定义。 | `covered_iff` |

重大性、地域联系、调查来源、法律或行政法规特别规定的适用性及实际决定均须外部认定。编号仅用于比较机构身份。两项依据并存时如何协调留待复核。模型不判断处罚效力、受理条件、复议前置或期限。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_003 --articles 36 49 51`，用 Lean 检查 `CnLaw.Semantics.Economic.Statistics.EnforcementReview`。依次对照 i_62 至 i_64、i_85[0–1]、i_87 与六个投影。

投影注意事项：第36条第2款的职权标签对应属地查处，例外字段保留“负责查处”的职责。第3款“有关部门”是查处行为的主体，另有规定须来自法律或行政法规。第51条整句映射保留“本法所称”，定义限本法。

另有四组词项映射，分别核对全国职能、属地与派出调查两种情形、特别规定转致和派出调查机构处罚后的救济。7 号仅举例说明机构同一性。证据未齐、本条未触发或未指定机关等状态只说明核对进度与适用范围，不增加法定类别。
