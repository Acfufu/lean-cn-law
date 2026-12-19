## 野生动物交易中的广告、服务和随附凭证

模块 `CnLaw.Semantics.Ecology.WildlifeProtection.TradeControl`，命名空间 `CnLaw.Semantics.WildlifeProtection.TradeControl`。

[《中华人民共和国野生动物保护法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202302/t20230220_1016885.shtml)（`cn_07_008`）于 2022-12-30 修订，依第64条自 2023-05-01 施行。所引六条的生态环境部文本与固定镜像 `lexifina/china-law@8cfb75cf/法律/野生动物保护法` 一致。2026-11-06 [关于修改《中华人民共和国突发事件应对法》等十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)自公布之日起施行，第六部分只改本法第5、63条，与所引条款无关。

每次针对同一对象和环节，分别问禁令或义务是否触发、文件是否具备。未核定或证据冲突的事实输入待核。对象、行为类别是待查场景，类别不明时须分情形核对，不能直接选定一类。否定只涉及表内条件。

| 条款 | 条件与边界 | 定理 |
| --- | --- | --- |
| 32(1) | 为出售、购买、利用发布广告，动物和禁用猎捕工具不另问行为违法性。制品须同时证实发布与基础行为违法。食用本身未列作广告目的。 | `wildlife_ad_split`, `wildlife_product_ad_iff` |
| 33(1) | 网络平台、商品交易市场、餐饮场所为违法出售、购买、食用或利用提供展示、交易或消费服务，须核实服务与违法行为的关联。其他主体归属未定或已否定时保留未决。 | `wildlife_service_iff`, `wildlife_other_provider` |
| 34(1)–(3) | 县内运输、携带或寄递现列动物时，两种读法对一般凭证义务结论相反。两类调出动物均随是否出县判断。五组动物出县均须另附检疫证明。出县制品仅第一款两组有一般凭证要求，第三款未列制品。 | `wildlife_county_readings`, `wildlife_removed_crossing`, `wildlife_animal_crossing`, `wildlife_product_crossing` |
| 34(1)–(3) | 动物出县时，第一款核相应许可证、批准文件副本或专用标识，第二款核合法来源证明或专用标识。仅有第二款其他合法来源证明不能满足第一款。标识不能替代检疫证明。两款均须另附检疫证明，只有相应批准文件副本和检疫证明也能满足第一款动物出县的凭证要求。 | `wildlife_crossing_evidence`, `wildlife_mark_no_substitute`, `wildlife_origin_routes` |
| 34(4) | 铁路、道路、水运、民航、邮政、快递等企业遇托运、携带或交寄动物或制品须查验，未查清是否合规时禁运结论待核。 | `wildlife_carrier_split` |
| 37(1)–(2) | 公约名录内的动物或制品进出口均触发手续，国家重点身份单独只触发出口。国务院野生动物保护主管部门或国务院批准之外，还须取得国家濒危物种进出口管理机构核发的允许进出口证明书。 | `wildlife_border_direction`, `wildlife_border_documents` |
| 40(1) | 境外引种须主管部门批准，列名另须证明书。只有进口批准文件时，虽有海关办理进境检疫所列文件之一，列名引种仍缺证，名录归属待核且已获批准时手续待核。已获批准但列名未明且两种文件均缺时，引种手续待核，海关列举文件确定欠缺。 | `wildlife_introduction_status`, `wildlife_introduction_listed`, `wildlife_introduction_unlisted`, `wildlife_customs_insufficient` |
| 42(1)–(2) | 伪造、变造、买卖、转让、租借任一行为即可触发凭证禁令。全部排除才可否定。另核有依法应公开的发放情况而未公开，不能由凭证被滥用推定。逐证件核对发放类别，狩猎证应查许可证书的发放情况。 | `wildlife_instrument_status`, `wildlife_disclosure_pending`, `wildlife_mark_transfer`, `wildlife_document_clear` |

### 待复核的修饰范围

第34条前两款的“出县境”接在调出名录对象之后。按并列结构及第3款回指，可理解为同时限定前后两组。若只修饰就近的调出组，县内携带现列国家重点保护动物也须持有或附有一般凭证。两种读法均未由模型选定，亦未认定立法缺陷。调出仅指依第29条第2款调出。第3款结论限本款，未判断其他法律对制品的检疫要求。

[猎捕、繁育和交易许可专题](wildlife-permits.md)另查批准、取标和食用目的。本专题不由第33条推出一般事前审核义务，不判断实际通关、处罚或证件真伪。第42条将允许进出口证明书归入许可证书核发放信息，公开范围由外部核定。
