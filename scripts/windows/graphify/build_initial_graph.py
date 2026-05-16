from __future__ import annotations

import argparse
import sys
from pathlib import Path

from graphify.analyze import god_nodes, suggest_questions, surprising_connections
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.detect import detect
from graphify.export import to_html, to_json
from graphify.extract import extract
from graphify.report import generate


def _print_detection_summary(result: dict) -> None:
    files = result.get("files", {})
    total_files = result.get("total_files", 0)
    total_words = result.get("total_words", 0)
    print(f"Corpus: {total_files} files · ~{total_words:,} words")
    if files.get("code"):
        print(f"  code: {len(files['code'])} files")
    if files.get("document"):
        print(f"  docs: {len(files['document'])} files")
    if files.get("paper"):
        print(f"  papers: {len(files['paper'])} files")
    if files.get("image"):
        print(f"  images: {len(files['image'])} files")
    if files.get("video"):
        print(f"  video: {len(files['video'])} files")


def build_initial_graph(root: Path) -> None:
    root = root.resolve()
    if not root.exists():
        raise FileNotFoundError(f"path not found: {root}")

    out_dir = root / "graphify-out"
    out_dir.mkdir(parents=True, exist_ok=True)

    detection = detect(root)
    _print_detection_summary(detection)

    code_files = [Path(path) for path in detection.get("files", {}).get("code", [])]
    if not code_files:
        raise RuntimeError(f"no supported code files found in {root}")

    print(f"Extracting structural graph from {len(code_files)} code files...")
    extraction = extract(code_files, cache_root=root)
    graph = build_from_json(extraction, directed=True)

    print(f"Clustering graph with {graph.number_of_nodes()} nodes and {graph.number_of_edges()} edges...")
    communities = cluster(graph)
    cohesion = score_all(graph, communities)
    labels = {community_id: f"Community {community_id}" for community_id in communities}
    gods = god_nodes(graph)
    surprises = surprising_connections(graph, communities)
    questions = suggest_questions(graph, communities, labels)
    tokens = {
        "input": extraction.get("input_tokens", 0),
        "output": extraction.get("output_tokens", 0),
    }

    report = generate(
        graph,
        communities,
        cohesion,
        labels,
        gods,
        surprises,
        detection,
        tokens,
        str(root),
        suggested_questions=questions,
    )

    report_path = out_dir / "GRAPH_REPORT.md"
    json_path = out_dir / "graph.json"
    html_path = out_dir / "graph.html"

    report_path.write_text(report, encoding="utf-8")
    to_json(graph, communities, str(json_path), force=True)

    try:
        to_html(graph, communities, str(html_path), labels)
        html_status = f"written {html_path}"
    except ValueError as exc:
        html_status = f"skipped HTML visualization: {exc}"

    print("Graph complete.")
    print(f"  report: {report_path}")
    print(f"  json:   {json_path}")
    print(f"  html:   {html_status}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Build the initial Graphify artifacts for this repo.")
    parser.add_argument("path", nargs="?", default=".", help="Target project path. Defaults to current directory.")
    args = parser.parse_args()

    try:
        build_initial_graph(Path(args.path))
    except Exception as exc:  # pragma: no cover - CLI path
        print(f"error: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
