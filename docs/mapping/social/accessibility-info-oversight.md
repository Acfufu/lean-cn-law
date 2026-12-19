## 数字服务如何达标，谁来检查和公开结果

[《中华人民共和国无障碍环境建设法》](https://gxca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_340a68cb6a8e45ae81c121630dd37346.html)（`cn_06_029`），2023-06-28 通过，2023-09-01 施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=97038)标注现行有效。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/无障碍环境建设法` 一致。

模块 `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccess`，命名空间 `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccess`。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 32.1 | 建立网站、服务平台或移动应用时利用财政资金，任一类别即可纳入。核验逐步履行时，网站设计和国家信息无障碍两类标准都要查。资金未核定，即使有人认定未履行，也不能据这条路径确认改正事由。 | `fiscal_media_scope`、`progressive_dual_test`、`digital_funding_unresolved` |
| 51.2 | 地方标准逐项对照国家标准相关技术要求，持平算达到。清单核全且各项均达到才能确认符合。已有一项低于要求，其他项不能抵销。 | `local_floor_complete`、`local_floor_no_offset` |
| 58 | 县级以上政府及其有关主管部门可以核查一般监督检查依据。工作需要只影响联合检查。县级在内，低于县级不据此确定权限。对适格机关，一般检查依据始终成立，联合检查依据随工作需要取肯定、否定或未定。其余情形两项均未定。 | `access_inspection_outcomes`、`joint_access_inspection`、`county_inspection_need` |
| 60 | 县级以上地方政府有关主管部门须定期委托第三方评估。仅委托还不能证明已向社会公布该次结果并接受监督。对县级及以上地方政府有关主管部门，委托项保留定期委托事实的肯定、否定或未定，不受公布和接受监督情况影响。其他主体或身份不明时该项未定。 | `access_assessment_commission`、`assessment_public_steps` |
| 61 | 县级以上政府须建立信息公示制度并定期发布建设情况。主管部门公布评估结果不能单独证明政府履行了这两项要求。 | `government_access_reports` |
| 58、60、61 | 机关或层级不明时，检查依据、评估履行和政府公示履行均未定。 | `access_actor_unknown` |
| 66 | 分开核实义务适用、违法不履行及个案职权。网信、工业和信息化、电信、广播电视、新闻出版或其他相关主管部门都须核实职权。职权未确证时保留实体事由判断，改正与通报依据未定。义务成立时，实体事由取违法不履行事实的核定结果，否则未定。职权和改正经过不影响该项。 | `access_correction_ground`、`access_order_basis`、`access_missing_power` |
| 66 | 通报批评还须已经责令限期改正且逾期未改。期限未过不能确认通报依据。未下令却称该令已逾期，通报依据未定。 | `access_criticism_sequence`、`access_before_expiry`、`access_impossible_expiry` |

按同一事项核定事实，证据不足或冲突记为未定。逐步履行、技术要求是否可比及是否达到、定期履行、违法性和实际期限经过均由外部核定。没有可比项时首项填未定。第32条第2款的鼓励不能代替资金条件。当前未全面达标不直接推出违法。第66条不在此推导违法名单公示，也不处理第67条电信业务经营者的专门责任。

第29条的应急信息同步方式和第30条的电视节目字幕、手语已有专题。前者以具备条件为限，后者按财政资金设立电视台判断，网络视频加配属于鼓励范围。本专题不重复登记。
