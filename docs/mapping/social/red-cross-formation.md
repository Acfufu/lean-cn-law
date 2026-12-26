---

## 地方或行业红十字会取得法人资格后，能否据此对外代表中国红十字会或设名誉职务？

[《中华人民共和国红十字会法》](https://wjw.wuxi.gov.cn/doc/2023/02/03/3874847.shtml)第7、9、10条。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23)列明2017年修订版。2017-02-24 修订，依第30条自 2017-05-08 施行。

模块与命名空间均为 `CnLaw.Semantics.Social.RedCrossSociety.Formation`。

仅凭法人资格不能。第10条规定法人资格，第7条第1款与第9条分别指定总会对外代表和设名誉职务。地方会即使尚未明确拟设职位，也不符合第9条的主体要求。反过来，若已确认职位不属于这两种名誉职务，即使机构身份待核，也能排除本条依据。聘请者已知为其他主体（`some .other`）与聘请者待核（`none`）同样须区分。

某全国性行业确有需要，第7条第3款允许设会。会已成立，依法取得法人资格的材料待核，资格仍未定。即使补证确认资格，该行业会也不符合第7条第1款指定的代表身份和第9条的设职主体要求。换成总会拟设名誉副会长，聘请者待核时，聘请方案未定。确认由总会理事会以外的主体聘请时，方案不符合本条。

| 条.款 | 核验边界 | 定理 |
|---|---|---|
| 7.1 | 全国建立总会。本款指定总会对外代表中国红十字会。 | `representation_iff`, `representation_excluded` |
| 7.2 | 按行政区域设会含县级本级及以上。专职配员另看实际需要。 | `local_iff`, `local_excluded`, `staffing_iff`, `staffing_excluded`, `county_boundary` |
| 7.3 | 全国性和需要须同时成立，获得的是设会许可。 | `industry_iff`, `industry_excluded` |
| 7.4 | 上级指导下级，同级或反向均不命中。 | `direction_iff`, `direction_excluded` |
| 9.1 | 总会可设名誉会长、名誉副会长，两职均由总会理事会聘请。 | `creation_iff`, `creation_excluded`, `appointment_rule` |
| 10.1 | 总会具有社会团体法人资格，地方和行业会另核依法取得。结合第7、9条检验代表和聘请依据。 | `status_paths`, `status_without_representation`, `status_and_appointment` |

第7条第2款的 `Ordering` 比较地方层级与县级，第4款则比较已核实组织关系中的指导方与受指导方。缺证或冲突用 `none` 或 `undetermined`。合取中一项确定不符即可排除。否定限于本条依据。委托、登记程序、配员人数、救济和实际任职另核。第8条治理沿用[既有专题](red-cross-rescue.md)。

[证明与算例](../../../CnLaw/Semantics/Social/RedCrossSociety/Formation.lean)。在依赖已构建的仓库根目录复现。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_009 --articles 7,9,10
lake env lean CnLaw/Semantics/Social/RedCrossSociety/Formation.lean
```
