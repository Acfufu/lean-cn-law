"""Generate and query the offline corpus citation index by target or source."""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import sys
from typing import Iterable

from parsers import Article, ArticleNumber, CIVIL_CODE_PARTS, DOTTED, ExtractedRef, article_sort_key


INDEX_PATH = Path("reports/citation_index.json")
SCHEMA_VERSION = 1
ARTICLE_KEY_RE = re.compile(rf"{DOTTED}|[1-9][0-9]*(?:_[1-9][0-9]*)?|unnumbered|missing")
INSTRUMENT_IDS = {
    **dict.fromkeys(CIVIL_CODE_PARTS, "civil_code"),
    "criminal_law_general": "criminal_law",
    "insurance_law_2015_article_56": "insurance_law",
}
Endpoint = tuple[str, ArticleNumber, int | None]


def article_key(number: ArticleNumber) -> str:
    return str(number) if number else "unnumbered"


def target_key(article: str, paragraph: int | None) -> str:
    return article if paragraph is None else f"{article}:{paragraph}"


def has_location(corpus: dict | None, article: str, paragraph: int | None) -> bool:
    paragraphs = corpus["articles"].get(article) if corpus is not None else None
    return paragraphs is not None and (paragraph is None or paragraph in paragraphs)


def describe_location(index: dict, corpus_id: str, article: str, paragraph: int | None) -> dict:
    corpus = index["corpora"].get(corpus_id)
    return {
        "corpus": corpus_id, "law_id": corpus["law_id"] if corpus is not None else None,
        "article": article, "paragraph": paragraph, "known": has_location(corpus, article, paragraph),
    }


def reference_order(ref: ExtractedRef) -> tuple:
    return (
        ref.target_law_id, *article_sort_key(ref.target_article),
        -1 if ref.target_para is None else ref.target_para,
        ref.source_law_id, *article_sort_key(ref.source_article), ref.source_para,
        ref.is_external, ref.resolved, ref.resolution_note,
    )


def render_citation_index(
    editions: list[dict],
    statutes: dict[str, dict[ArticleNumber, Article]],
    refs: Iterable[ExtractedRef],
    repealed_locations: set[Endpoint],
) -> str:
    """Project the existing parser records without extracting or deduplicating again."""
    corpora = {}
    paragraphs = {}
    for entry in sorted(editions, key=lambda entry: entry["id"]):
        corpus_id = entry["id"]
        articles = {}
        for number, article in sorted(statutes[corpus_id].items(), key=lambda item: article_sort_key(item[0])):
            articles[article_key(number)] = [] if article.reserved else sorted(p.para_no for p in article.paragraphs)
            for paragraph in article.paragraphs:
                paragraphs[corpus_id, number, paragraph.para_no] = (article.source_file, paragraph.line_no)
        instrument = entry.get("historical_edition_of", corpus_id)
        corpora[corpus_id] = {
            "law_id": INSTRUMENT_IDS.get(instrument, instrument),
            "title_zh": entry["title_zh"],
            "archived": "historical_edition_of" in entry,
            "articles": articles,
        }

    incoming: dict[str, dict[str, list[dict]]] = {}
    for ref in sorted(refs, key=reference_order):
        source = (ref.source_law_id, ref.source_article, ref.source_para)
        target = (ref.target_law_id, ref.target_article, ref.target_para)
        file, line = paragraphs[source]
        source_corpus = corpora[ref.source_law_id]
        target_corpus = corpora.get(ref.target_law_id)
        # Only the preceding-article branch uses article zero for a missing
        # target. Relative paragraph references can use the real unnumbered body.
        article = (
            "missing" if ref.target_article == 0 and not ref.resolved and ref.words.startswith("前条")
            else article_key(ref.target_article)
        )
        # An unresolved citation can retain a nominal address that exists
        # (for example, 前款 in paragraph 1). Its target was not established.
        known_target = ref.resolved and has_location(target_corpus, article, ref.target_para)
        status = "external" if ref.is_external else "resolved" if ref.resolved else "unresolved"
        rows = incoming.setdefault(ref.target_law_id, {}).setdefault(target_key(article, ref.target_para), [])
        rows.append({
            "source": {
                "corpus": ref.source_law_id,
                "article": article_key(ref.source_article),
                "paragraph": ref.source_para,
                "file": file,
                "line": line,
            },
            "words": ref.words,
            "status": status,
            "resolution_note": ref.resolution_note,
            "source_historical": source in repealed_locations or source_corpus["archived"],
            "target_historical": (
                target in repealed_locations or target_corpus["archived"] if known_target else None
            ),
        })

    # Keep one corpus inventory or incoming target per line for generated diffs.
    def row(key, value):
        return f"{json.dumps(key, ensure_ascii=False)}: {json.dumps(value, ensure_ascii=False)}"

    inventory = ",\n".join(f"    {row(key, value)}" for key, value in corpora.items())
    groups = []
    for corpus, targets in incoming.items():
        buckets = ",\n".join(f"      {row(key, value)}" for key, value in targets.items())
        groups.append(f"    {json.dumps(corpus, ensure_ascii=False)}: {{\n{buckets}\n    }}")
    buckets_by_corpus = ",\n".join(groups)
    return (
        f'{{\n  "schema_version": {SCHEMA_VERSION},\n'
        f'  "corpora": {{\n{inventory}\n  }},\n'
        f'  "incoming": {{\n{buckets_by_corpus}\n  }}\n}}\n'
    )


def query(
    index: dict, corpus_id: str, article: str, paragraph: int | None, *, include_paragraphs: bool = False,
) -> dict:
    """Optionally include recorded paragraphs in numeric order after whole-article hits."""
    if include_paragraphs and not ARTICLE_KEY_RE.fullmatch(article):
        raise ValueError(f"invalid article: {article}")
    if include_paragraphs and paragraph is not None:
        raise ValueError("--include-paragraphs cannot be combined with --paragraph")
    corpus = index["corpora"].get(corpus_id)
    targets = index["incoming"].get(corpus_id, {})

    key = target_key(article, paragraph)
    requested = describe_location(index, corpus_id, article, paragraph)
    # Use recorded addresses, including unresolved paragraphs absent from the inventory.
    paragraphs = []
    if include_paragraphs:
        for address in targets:
            number, sep, suffix = address.partition(":")
            if number == article and sep and re.fullmatch(r"0|[1-9][0-9]*", suffix):
                paragraphs.append(int(suffix))
    if not requested["known"] and key not in targets and not paragraphs:
        if corpus is None and corpus_id not in index["incoming"]:
            raise ValueError(f"unknown corpus ID: {corpus_id}")
        raise ValueError(f"unknown target: {corpus_id} {key}")

    references = targets.get(key, [])
    if include_paragraphs:
        references = [
            {**row, "target": describe_location(index, corpus_id, article, para)}
            for para in [None, *sorted(paragraphs)]
            for row in targets.get(target_key(article, para), [])
        ]
    return {"target": requested, "references": references}


def query_outgoing(index: dict, corpus_id: str, article: str, paragraph: int | None) -> dict:
    """Return recorded citations from one source paragraph or all paragraphs of an article."""
    if corpus_id not in index["corpora"]:
        raise ValueError(f"unknown corpus ID: {corpus_id}")
    requested = describe_location(index, corpus_id, article, paragraph)
    if not requested["known"]:
        raise ValueError(f"unknown source: {corpus_id} {target_key(article, paragraph)}")

    references = []
    for target_corpus, targets in index["incoming"].items():
        for address, rows in targets.items():
            for row in rows:
                source = row["source"]
                if source["corpus"] != corpus_id or source["article"] != article:
                    continue
                if paragraph is not None and source["paragraph"] != paragraph:
                    continue
                number, sep, suffix = address.partition(":")
                target = describe_location(index, target_corpus, number, int(suffix) if sep else None)
                references.append({**row, "target": target})
    references.sort(key=lambda row: row["source"]["paragraph"])
    return {"source": requested, "references": references}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("corpus", help="corpus ID from corpus/manifest.json or a recorded citation")
    parser.add_argument("article", help="article (e.g. 55, 133_1 or 91.3), unnumbered, or a missing target")
    parser.add_argument("--outgoing", action="store_true",
                        help="show citations from this source; defaults to all its paragraphs")
    scope = parser.add_mutually_exclusive_group()
    scope.add_argument("--paragraph", type=int, help="exact paragraph or unnumbered section")
    scope.add_argument("--include-paragraphs", action="store_true",
                       help="include paragraph hits after whole-article hits and label each target")
    args = parser.parse_args()
    if args.outgoing and args.include_paragraphs:
        parser.error("--include-paragraphs is for incoming queries; --outgoing already includes all source paragraphs")
    if not ARTICLE_KEY_RE.fullmatch(args.article):
        parser.error("article must be a positive number, base_suffix, dotted, unnumbered, or missing")
    if args.paragraph is not None and args.paragraph < 0:
        parser.error("paragraph must be positive (0 can query a recorded unresolved target)")

    try:
        index = json.loads((Path(__file__).resolve().parents[1] / INDEX_PATH).read_text(encoding="utf-8"))
        if index["schema_version"] != SCHEMA_VERSION:
            raise ValueError("unsupported citation index schema; regenerate with scripts/build_skeleton.py")
        if args.outgoing:
            result = query_outgoing(index, args.corpus, args.article, args.paragraph)
        else:
            result = query(index, args.corpus, args.article, args.paragraph, include_paragraphs=args.include_paragraphs)
    except OSError as exc:
        parser.exit(1, f"Could not read the citation index: {exc}\nRun scripts/build_skeleton.py to regenerate it.\n")
    except (json.JSONDecodeError, KeyError) as exc:
        parser.exit(1, f"Invalid citation index: {exc}\nRun scripts/build_skeleton.py to regenerate it.\n")
    except ValueError as exc:
        parser.error(str(exc))
    # Emit UTF-8 consistently, including when Windows redirects stdout to a file.
    sys.stdout.buffer.write((json.dumps(result, ensure_ascii=False, indent=2) + "\n").encode("utf-8"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
