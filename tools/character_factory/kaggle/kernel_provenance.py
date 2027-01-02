#!/usr/bin/env python3
"""Provenance helpers for the CHAR Kaggle kernel (CHARACTER_PIPELINE_REVIEW F2/F3).

- Compute the SHA-256 of the staged input image.
- Inject the expected SHA-256 and the dispatch request_id into trellis2_infer.py
  before the kernel is pushed.
- Verify a downloaded infer_report.json matches the dispatched request.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path
from typing import Any

SHA256_PLACEHOLDER = "__EXPECTED_SHA__"
REQUEST_PLACEHOLDER = "__REQUEST_ID__"
_SHA256_RE = re.compile(r"^[0-9a-f]{64}$")
_REQUEST_ID_RE = re.compile(r"^[A-Za-z0-9._:-]+$")


def sha256_file(path: str | Path) -> str:
    digest = hashlib.sha256()
    with Path(path).open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def inject_provenance(source: str, *, expected_sha: str, request_id: str) -> str:
    """Replace the single SHA/request placeholders in the kernel source."""
    sha = (expected_sha or "").strip().lower()
    req = (request_id or "").strip()
    if not _SHA256_RE.fullmatch(sha):
        raise ValueError("expected_sha must be a 64-character lowercase hex SHA-256")
    if not req or not _REQUEST_ID_RE.fullmatch(req):
        raise ValueError("request_id must be non-empty and use [A-Za-z0-9._:-] only")
    for token in (SHA256_PLACEHOLDER, REQUEST_PLACEHOLDER):
        count = source.count(token)
        if count != 1:
            raise ValueError(f"expected exactly one {token} placeholder in kernel source, found {count}")
    return source.replace(SHA256_PLACEHOLDER, sha).replace(REQUEST_PLACEHOLDER, req)


def verify_report(
    report: dict[str, Any], *, expected_request_id: str, expected_sha: str = ""
) -> dict[str, Any]:
    """Raise ValueError when the report belongs to a different dispatch."""
    expected_req = (expected_request_id or "").strip()
    got_req = str(report.get("request_id") or "").strip()
    if not expected_req:
        raise ValueError("expected_request_id must not be empty")
    if got_req != expected_req:
        raise ValueError(f"request_id mismatch: expected {expected_req!r}, got {got_req!r}")
    if expected_sha:
        expected = expected_sha.strip().lower()
        got_sha = str(report.get("input_sha256") or "").strip().lower()
        if got_sha != expected:
            raise ValueError(f"input_sha256 mismatch: expected {expected!r}, got {got_sha!r}")
    return report


def _cmd_sha256(args: argparse.Namespace) -> int:
    path = Path(args.path)
    if not path.is_file():
        print(f"::error::Input image not found: {path}", file=sys.stderr)
        return 1
    print(sha256_file(path))
    return 0


def _cmd_inject(args: argparse.Namespace) -> int:
    src = Path(args.source)
    out = Path(args.out)
    if not src.is_file():
        print(f"::error::Kernel source not found: {src}", file=sys.stderr)
        return 1
    try:
        injected = inject_provenance(
            src.read_text(encoding="utf-8"),
            expected_sha=args.expected_sha,
            request_id=args.request_id,
        )
    except ValueError as exc:
        print(f"::error::{exc}", file=sys.stderr)
        return 1
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(injected, encoding="utf-8")
    print(f"Injected request_id={args.request_id} expected_sha={args.expected_sha.lower()[:12]}...")
    return 0


def _cmd_check_report(args: argparse.Namespace) -> int:
    report_path = Path(args.report)
    if not report_path.is_file():
        print(f"::error::infer_report.json not found: {report_path}", file=sys.stderr)
        return 1
    try:
        report = json.loads(report_path.read_text(encoding="utf-8"))
        verify_report(
            report,
            expected_request_id=args.request_id,
            expected_sha=args.expected_sha or "",
        )
    except (ValueError, json.JSONDecodeError) as exc:
        print(f"::error::{exc}", file=sys.stderr)
        return 1
    print(
        f"Report provenance OK: request_id={report.get('request_id')} "
        f"input_sha256={str(report.get('input_sha256') or '')[:12]}..."
    )
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)

    p_sha = sub.add_parser("sha256", help="Print the SHA-256 of a file.")
    p_sha.add_argument("path")
    p_sha.set_defaults(func=_cmd_sha256)

    p_inject = sub.add_parser("inject", help="Inject SHA-256 and request_id into the kernel source.")
    p_inject.add_argument("source")
    p_inject.add_argument("--out", required=True)
    p_inject.add_argument("--expected-sha", required=True)
    p_inject.add_argument("--request-id", required=True)
    p_inject.set_defaults(func=_cmd_inject)

    p_check = sub.add_parser("check-report", help="Verify infer_report.json provenance.")
    p_check.add_argument("report")
    p_check.add_argument("--request-id", required=True)
    p_check.add_argument("--expected-sha", default="")
    p_check.set_defaults(func=_cmd_check_report)

    args = parser.parse_args(argv)
    return int(args.func(args))


if __name__ == "__main__":
    sys.exit(main())
