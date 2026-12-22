## 集体合同的订立、生效、报酬底线与工会救济

模块 `CnLaw.Semantics.Social.CollectiveAgreements.FormationAndEffect`，命名空间 `CnLaw.Semantics.CollectiveAgreements.FormationAndEffect`。

[《中华人民共和国劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（`cn_06_018`）[2012-12-28 修正公布，2013-07-01 施行](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html)。2026-12-19 检索全国人大网和政府网站，未检出 2026-08-28 后通过的本法修改决定。第 51 至 56 条所引文字已逐字核对两处官方全文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/劳动合同法` 一致。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 51.1 | 提交和讨论通过须对应同一主体。职工代表大会与全体职工任一路完整即可，分别只完成一环不能拼成通过。 | `collective_draft_routes` |
| 51.2 | 已建会查本单位工会代表。未建会须有上级工会指导且由劳动者推举的代表订立。未建会却记载本单位工会签约，或建会情况不明，均待核。 | `collective_rep_selection` |
| 52 | 劳动安全卫生、女职工权益保护、工资调整机制各可作为专项，仍核第 51 条第 2 款代表方式。其他事项的归属另核。双方身份未确认时待核。 | `collective_special_listed`, `collective_special_open` |
| 53 | 限行业性合同。建筑业、采矿业、餐饮服务业仍须符合县级以下区域条件，其他行业另核归属。单列客观范围，工会和企业方面代表身份均确认后才对双方给出判断。 | `collective_industry_listed`, `collective_industry_open` |
| 54.1 | 从劳动行政部门收件起，以日终为观察点。无异议时满 14 日尚未满足，满 15 日满足。首次异议在第 15 日仍属期内，第 16 日已在期外。起算不明、异议日期在未来或届满后记录不明均待核。 | `collective_first_objection`, `collective_silence_record`, `collective_silence_boundary` |
| 55 | 同项目、同周期，以整数分分别比较集体约定与当地政府最低标准、个人约定与集体约定。相等达标。个人恰达当地底线，仍可能低于集体标准 1 分。缺少集体数值时两项待核，缺少任一外侧数值只影响相应比较。 | `collective_pay_comparisons`, `collective_pay_missing`, `collective_pay_one_fen` |
| 56 | 工会要求承担责任须单位违约且侵害职工劳动权益。申请仲裁、提起诉讼的本条共同条件是履行争议经协商未果。前一组成立、履行争议已确认而协商结果未知，后一组仍待核。工会身份未确认则两项待核。 | `collective_union_claims`, `collective_actor_unverified` |

各行分别判断，否定只表示相应条件不满足。并列必要条件中有一项已否即可否定，其余缺证且不能确定结论时待核。第 52、53 条的“等”保留开放范围。外部核定区域归属、法定日序和异议是否依法提出，收件当日记 0。第 54 条只核无异议生效路径。

[《集体合同规定》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388371.html)第 36、45、47、55 条提供表决、异议送达、生效及仲裁背景。表决人数见既有模块 `CnLaw.Semantics.Social.LaborContract.CollectiveContractVote`。本专题不计算票数、报送和送达期限，不判断区域性合同、约束对象、非金额劳动条件或诉讼受理。对两层报酬约定分别比较，不推断低于法定底线的条款实际生效。未据此认定法律缺陷。
