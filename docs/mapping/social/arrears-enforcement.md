## 农民工欠薪查处中，何时须审批或移送，何时可申请执行？

模块 `CnLaw.Semantics.Social.WagePayment.ArrearsEnforcement`，命名空间 `CnLaw.Semantics.WagePayment.ArrearsEnforcement`。

[保障农民工工资支付条例](https://gn.mofcom.gov.cn/zcfg/art/2020/art_d02c56bec97a4d07a5c471f53e7c7022.html)第40至42条，国务院令第724号，2019年12月30日公布，2020年5月1日起施行。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 40 | 查处欠薪案须依法查询相关账户或财产时核对报批要求。只有同一份批准的层级、部门、负责人及查询对象均符合时，才按本模型确认配合义务。 | `approval_iff`、`inquiry_iff`、`approval_level` |
| 41(1) | 拒不配合、法定主体无法联系或其他法定困难可分别触发请求协助的权限。 | `assistance_iff` |
| 41(2) | 发现欠薪违法行为涉嫌构成拒不支付劳动报酬罪须及时移送。即便没有请求协助的事由也可能须移送。 | `referral_iff`、`independent_routes` |
| 42 | 责令支付决定作出后，相关单位不支付可依法申请强制执行。尚未查明是否支付不能当作未支付。 | `application_iff`、`payment_unresolved` |
| 法源定位 | 核对三条四款。 | `provision_locations` |

第40条将适格批准视为本条配合义务的前提，此点请复核。个案时间效力、查询范围、涉嫌犯罪的认定和其他法定程序另核，模型不直接作出执行或定罪决定。
