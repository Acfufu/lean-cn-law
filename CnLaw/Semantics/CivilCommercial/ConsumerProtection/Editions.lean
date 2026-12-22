import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes

/-!
《中华人民共和国消费者权益保护法》2013 年 10 月 25 日第二次修正，
2014 年 3 月 15 日起施行。版本键取修正日期，适用起点另由正文元数据记录。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_615af9ed6bcd4974bf853dd2e02bc663.html
-/

namespace CnLaw.Semantics.ConsumerProtection.Editions
open CnLaw

inductive Revision where | v2013 deriving DecidableEq
@[legal_auxiliary "全国目录固定正文及本次修正版的施行起点，个案适用另查"]
def edition : Edition.Version :=
  ⟨"cn_03_006", "lexifina/china-law@8cfb75cf/法律/消费者权益保护法",
   "695d56db50e4d60c3d6e7e5be205543318f1e389da22b7f19155f0d88bba7581", 20140315, none⟩

@[legal_edition_family] def family : Edition.Family Revision :=
  let r : Edition.Reference := ⟨edition.instrument, "2013-10-25"⟩
  ⟨r.instrument, [(.v2013, ⟨r, "中华人民共和国消费者权益保护法"⟩)], by decide, by decide,
   by decide, by decide, [(.v2013, ⟨r, edition⟩)]⟩

end CnLaw.Semantics.ConsumerProtection.Editions
