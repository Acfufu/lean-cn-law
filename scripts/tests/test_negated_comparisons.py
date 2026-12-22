import re
import unittest

from scripts.legal_numeric_parse import CN_INT_N, CN_N, comparison_patterns, parse_at


# C1's caller value shape: preserve all five positional capture groups.
VAL_RE = (
    rf"(?:百分之({CN_N})|({CN_INT_N})分之({CN_INT_N})|"
    rf"({CN_N})(亿元|万元|千元|百元|十元|元|周岁|年|个月|日|天|小时|人|名|倍|%))"
)
DAY = (None, None, None, "十", "日")


def matches(text):
    return sorted(
        (m.start(), m.end(), op, m.group(0), m.groups())
        for pat, op in comparison_patterns(VAL_RE)
        for m in re.finditer(pat, text)
    )


class NegatedComparisonsTest(unittest.TestCase):
    def test_negated_strict_bounds_include_equality(self):
        for verbs, op, token_op in (
            (("超过", "高于", "多于", "大于"), "<=", "le"),
            (("低于", "少于", "小于"), ">=", "ge"),
        ):
            for verb in verbs:
                for negation in ("未", "不", "不得", "不能"):
                    quote = negation + verb + "十日"
                    text = "期限" + quote + "。"
                    end = 2 + len(quote)
                    with self.subTest(quote=quote):
                        self.assertEqual(matches(text), [(2, end, op, quote, DAY)])
                        token = parse_at(text, 2, end)
                        self.assertIsNotNone(token)
                        self.assertEqual((token.op, token.amount, token.unit, token.text, token.span),
                                         (token_op, 10, "calendarDay", quote, (2, end)))

    def test_negation_prevents_spurious_strict_gap(self):
        for left, left_op, right, right_op in (
            ("未超过十日", "<=", "少于十日", "<"),
            ("未低于十日", ">=", "超过十日", ">"),
            ("超过十日", ">", "少于十日", "<"),
        ):
            text = left + "，" + right
            with self.subTest(text=text):
                self.assertEqual(matches(text), [(0, len(left), left_op, left, DAY),
                                                 (len(left) + 1, len(text), right_op, right, DAY)])

    def test_negated_ratio_captures_and_compound_prefixes(self):
        for quote, op, groups in (
            ("未高于百分之十", "<=", ("十", None, None, None, None)),
            ("未少于三分之一", ">=", (None, "三", "一", None, None)),
        ):
            with self.subTest(quote=quote):
                self.assertEqual(matches(quote), [(0, len(quote), op, quote, groups)])
        for text in ("不得不超过十日", "不得不低于十日"):
            with self.subTest(text=text):
                self.assertEqual(matches(text), [])

    def test_cannot_is_one_prefix_and_does_not_hide_neighbors(self):
        for quote in ("不能不超过十日", "不能不少于十日", "不得不能超过十日",
                      "不能达到十日", "不能满十日"):
            with self.subTest(quote=quote):
                self.assertEqual(matches(quote), [])
        # 能 alone must not block an unrelated comparison.
        self.assertEqual(matches("产能超过十倍"), [(2, 6, ">", "超过十倍", (None, None, None, "十", "倍"))])

    def test_negated_prefixes(self):
        for prefix in ("不满", "未满", "未达到"):
            quote = prefix + "十日"
            with self.subTest(quote=quote):
                self.assertEqual(matches("期限" + quote + "。"),
                                 [(2, 2 + len(quote), "<", quote, DAY)])

    def test_no_positive_restart(self):
        # Suppression does not introduce new negative comparison vocabulary.
        for quote in ("不达到十日", "不得达到十日", "不得满十日",
                      "尚未年满十八周岁", "未已满十日"):
            with self.subTest(quote=quote):
                self.assertEqual(matches(quote), [])

    def test_positive_prefixes_and_captures(self):
        for quote, groups in (
            ("满十日", DAY), ("已满十日", DAY),
            ("年满十八周岁", (None, None, None, "十八", "周岁")),
            ("达到百分之十", ("十", None, None, None, None)),
            ("达到三分之一", (None, "三", "一", None, None)),
            ("达到10万元以上", (None, None, None, "10万", "元")),
        ):
            with self.subTest(quote=quote):
                # Explicit suffix '以上' retains its own existing match.
                expected = [(2, 2 + len(quote), ">=", quote, groups)]
                if quote.endswith("以上"):
                    expected.append((4, 2 + len(quote), ">=", quote[2:], groups))
                self.assertEqual(matches("条件" + quote + "。"), expected)

    def test_same_threshold_and_independent_neighbors(self):
        for negative in ("不满十日", "未满十日", "未达到十日"):
            for separator in ("，", ""):
                with self.subTest(negative=negative, separator=separator):
                    text = "超过十日" + separator + negative
                    start = 4 + len(separator)
                    expected = [(0, 4, ">", "超过十日", DAY),
                                (start, len(text), "<", negative, DAY)]
                    self.assertEqual(matches(text), expected)
                    # A genuine inclusive bound at the same threshold survives.
                    for positive in ("满十日", "已满十日", "达到十日", "十日以下"):
                        end = len(text)
                        op = "<=" if positive.endswith("以下") else ">="
                        self.assertEqual(matches(text + positive), expected + [
                            (end, end + len(positive), op, positive, DAY)])

    def test_existing_other_directions(self):
        for quote, op in (("不超过十日", "<="), ("不得超过十日", "<="),
                          ("不少于十日", ">="), ("不得少于十日", ">="),
                          ("十日以上", ">="), ("十日以内", "<=")):
            with self.subTest(quote=quote):
                self.assertEqual(matches(quote), [(0, len(quote), op, quote, DAY)])

    def test_parse_at_selected_span(self):
        for prefix, positive in (("不", "满十日"), ("未", "满十日"),
                                 ("未", "达到十日")):
            text = "期限" + prefix + positive + "。"
            end = len(text) - 1
            for start, op in ((2, "lt"), (3, "ge")):
                with self.subTest(text=text, start=start):
                    token = parse_at(text, start, end)
                    self.assertIsNotNone(token)
                    self.assertEqual((token.op, token.amount, token.unit,
                                      token.span, token.text),
                                     (op, 10, "calendarDay", (start, end), text[start:end]))
