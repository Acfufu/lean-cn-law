## 公共文化设施运行与基层服务

模块 `CnLaw.Semantics.Administrative.PublicCulture.FacilityOperations`，命名空间 `CnLaw.Semantics.Administrative.PublicCulture.FacilityOperations`。

[《中华人民共和国公共文化服务保障法》](https://zwfw.mct.gov.cn/flagship/zcfg/zcfgDetail?uuid=3)（`cn_04_064`）于 2016-12-25 通过，2017-03-01 施行。文化和旅游部所载下列条款与固定镜像 `lexifina/china-law@8cfb75cf/法律/公共文化服务保障法` 一致。检索 2026-08-28 后的修改决定，未发现本法修废。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 20 | 内容和设备都须按国家标准配置、更新，另查经常维护、正常使用和运转。 | `culture_operation_iff` |
| 21 | 即使运行正常且管理制度、服务规范和资产统计报告制度齐备，服务年报制度未核实，制度建设仍待定。 | `culture_governance_iff`、`culture_operation_without_annual_system` |
| 22 | 安全制度、设施评价、依法配备设备和人员及两方面安全保障均落实时，公众活动评价决定结果。第20至22条均先核管理单位身份。 | `culture_protection_iff`、`culture_manager_scope`、`culture_activity_review_pivotal` |
| 23 | 各级政府须建立有公众参与的设施使用效能考核评价制度。政府身份未确证时，第一列待核。管理单位身份或评价结果可用性未确证时，第二列待核，即使政府未落实公众参与也一样。具备判断条件后，政府查制度建立和公众参与，管理单位查据结果改进工作和提高服务质量。各自两项均落实才肯定，任一项明确欠缺即否定，其余待核。 | `culture_evaluation_roles`、`culture_no_evaluation_result`、`culture_evaluation_manager_pending`、`culture_evaluation_government_pending`、`culture_evaluation_government_status`、`culture_evaluation_manager_status` |
| 33(3) | 地方各级政府加强基层设施数字化和网络建设，还须提高数字化和网络服务能力。 | `culture_digital_service_iff` |
| 34 | 即使数字服务要求都已落实，实际以多种方式提供流动服务仍要核实是否因地制宜。 | `culture_mobile_service_iff`、`culture_digital_mobile_independent` |
| 36 | 逐地查大客流公共场所、务工人员集中区或留守妇女儿童集中农村地区，允许重叠。非农村的务工人员集中区也须结合实际配备必要设施、采取多种形式并提供便利可及的服务。地点未确证只保留地点判断。第33、34、36条另核地方政府身份。 | `culture_site_scope_iff`、`culture_site_service_iff`、`culture_site_pending`、`culture_local_scope`、`culture_worker_area_facilities` |

按同一事项和考察期核对。主体不符或未核实时，相应履行判断待定。缺证或相互抵触的事实由输入方记为未定。适用范围已确认后，任一必要条件明确欠缺即未满足，其余条件均满足但仍有缺证则待定。国家标准、方式是否多样、人员是否集中等须另行核定。模型不设人数或次数门槛，不判断处罚。

第19条拆改、第31条免费或优惠开放及公示沿用已有专题。第31条第2款针对开放收费设施，要求每月定期向中小学生免费开放。错时开放另见[《公共文化体育设施条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=617&Query=)第17条第1款（2003-08-01 施行），适用范围另核。
