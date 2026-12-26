## 枪支管理法第4、20条 · 有定期检查义务就能驻厂监督吗？

模块 `CnLaw.Semantics.Administrative.FirearmsControl.Oversight`，定理命名空间 `CnLaw.Semantics.FirearmsControl.Oversight`。

[《中华人民共和国枪支管理法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_03a88157bf8a49c19f6b35a2e3ce5c19.html)第50条规定原法自1996-10-01施行。2009-08-27第一次修正，2015-04-24第二次修正，[修改决定](https://slhp.ezhou.gov.cn/zwgk/zc/qt/202110/t20211022_434577.html)当日施行。按该版（`cn_04_030`）核对第4、20条各自唯一一款。

某企业经核实只配售民用枪支，不制造民用枪支。即使必要性评价为肯定，第20条仍只给出定期检查义务，未给出对该企业驻厂监督检查的权限。若制造身份改为待核，定期检查义务仍成立，驻厂权限待核。若制造身份也获确认，驻厂权限随必要性判断变化，成立也只表示可以行使。两项身份同时肯定是测试输入，不判断经营是否合法。第17条第1款禁止制造企业自行销售所制造的民用枪支。

| 条款与投影 | 判断边界 | 定理 |
| --- | --- | --- |
| 第4条第1款第1、3句 national、hierarchy | 全国主管核国务院公安部门，监督核本机关相对于被监督公安机关的上级关系。 | `authority_roles` |
| 第4条第1款第2句 territorial | 地方政府公安机关、县级及以上、本区域须同时成立。县级含本级，低于县级或区域外即排除，其他条件成立但层级未明则待核。 | `local_limits`、`county_boundary` |
| 第20条第1款前后两段 periodicDuty、residentPower | 定期检查按制造或配售判断，驻厂须制造且必要。任何一项确证的企业身份足以支持前者。 | `inspection_limits`、`duty_without_power`、`mixed_business`、`seller_cases` |
| 第20条结合第4条 | 驻厂权限成立必属定期检查对象，仍须独立核对地方主管地域和上下级关系。 | `local_overlap`、`jurisdiction_independent` |

在已按第2条核实本法适用、公安机关身份已核的前提下，用 `applies.expected` 依次传入机关、企业和职权或义务类型。否定仅排除所问依据。定期检查涵盖制造、配售、储存和帐册登记等情况。模型不判断个别事项归类、具体承办机关、检查周期、履行情况或救济。第20条后段沿用前段主体。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_030 --articles 4 20`，对照五个分句。项目环境下用 `lake env lean CnLaw/Semantics/Administrative/FirearmsControl/Oversight.lean` 核对定理。
