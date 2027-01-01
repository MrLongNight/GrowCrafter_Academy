#!/usr/bin/env python3
"""Read-only YAML, permissions, timeout and secret checks for GitHub workflows."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

try:
    import yaml
except ImportError:  # pragma: no cover - depends on the runner environment
    yaml = None

_SECRET_NAME = re.compile(
    r"(?:^|_)(?:api[_-]?key|access[_-]?key|client[_-]?secret|"
    r"password|passwd|secret|token|private[_-]?key)(?:$|_)",
    re.IGNORECASE,
)
_SECRET_TOKEN = re.compile(
    r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----|"
    r"\b(?:gh[pousr]_[A-Za-z0-9_]{20,}|github_pat_[A-Za-z0-9_]{20,}|"
    r"xox[baprs]-[A-Za-z0-9-]{20,}|AKIA[0-9A-Z]{16})\b"
)
_DYNAMIC_SECRET = re.compile(
    r"\$\{\{\s*(?:secrets\.|vars\.|github\.token)|"
    r"\$[A-Z_][A-Z0-9_]*|\*\*\*|<[^>]+>",
    re.IGNORECASE,
)


def _walk_mapping(value: Any, prefix: str = ""):
    if isinstance(value, dict):
        for key, child in value.items():
            name = str(key)
            path = f"{prefix}.{name}" if prefix else name
            yield from _walk_mapping(child, path)
    elif isinstance(value, list):
        for index, child in enumerate(value):
            yield from _walk_mapping(child, f"{prefix}[{index}]")
    else:
        yield prefix, value


def inspect_workflows(root: Path) -> dict[str, Any]:
    """Inspect workflow YAML files without changing repository contents."""
    workflow_dir = root.resolve() / ".github" / "workflows"
    violations: list[dict[str, str]] = []
    if not workflow_dir.is_dir():
        return {
            "schemaVersion": 1,
            "status": "failed",
            "filesScanned": 0,
            "violations": [{
                "path": ".github/workflows",
                "rule": "missing_directory",
                "detail": "workflow directory is missing",
            }],
        }
    files = sorted(workflow_dir.glob("*.yml"))
    if not files:
        violations.append({
            "path": ".github/workflows",
            "rule": "no_workflows",
            "detail": "no .yml workflow files found",
        })
    if yaml is None:
        violations.append({
            "path": ".github/workflows",
            "rule": "yaml_dependency_missing",
            "detail": "PyYAML is required to validate workflow syntax",
        })
        return {
            "schemaVersion": 1,
            "status": "failed",
            "filesScanned": len(files),
            "violations": violations,
        }

    for path in files:
        relative = path.relative_to(root.resolve()).as_posix()
        try:
            source = path.read_text(encoding="utf-8")
        except (OSError, UnicodeError) as error:
            violations.append({
                "path": relative,
                "rule": "read_error",
                "detail": str(error),
            })
            continue

        try:
            document = yaml.safe_load(source)
        except yaml.YAMLError as error:
            violations.append({
                "path": relative,
                "rule": "invalid_yaml",
                "detail": str(error).splitlines()[0],
            })
            continue

        if not isinstance(document, dict):
            violations.append({
                "path": relative,
                "rule": "invalid_root",
                "detail": "workflow root must be a YAML mapping",
            })
            continue

        permissions = document.get("permissions")
        valid_permissions = (
            permissions in {"read-all", "write-all"}
            if isinstance(permissions, str)
            else isinstance(permissions, dict) and bool(permissions)
        )

        jobs = document.get("jobs")
        if not valid_permissions and isinstance(jobs, dict) and jobs:
            valid_permissions = all(
                isinstance(job, dict)
                and (
                    job.get("permissions") in {"read-all", "write-all"}
                    if isinstance(job.get("permissions"), str)
                    else isinstance(job.get("permissions"), dict) and bool(job.get("permissions"))
                )
                for job in jobs.values()
            )
        if not valid_permissions:
            violations.append({
                "path": relative,
                "rule": "permissions_missing",
                "detail": "permissions must be set at workflow level or explicitly on every job",
            })

        if not isinstance(jobs, dict) or not jobs:
            violations.append({
                "path": relative,
                "rule": "jobs_missing",
                "detail": "workflow must define at least one job",
            })
        else:
            for job_name, job in jobs.items():
                if not isinstance(job, dict):
                    violations.append({
                        "path": relative,
                        "rule": "invalid_job",
                        "detail": f"job {job_name!r} must be a mapping",
                    })
                    continue
                if "uses" in job:
                    continue
                timeout = job.get("timeout-minutes")
                if not isinstance(timeout, int) or isinstance(timeout, bool) or timeout <= 0:
                    violations.append({
                        "path": relative,
                        "rule": "timeout_missing",
                        "detail": f"job {job_name!r} needs a positive timeout-minutes",
                    })

        for field, value in _walk_mapping(document):
            leaf = field.rsplit(".", 1)[-1].split("[", 1)[0]
            if not _SECRET_NAME.search(leaf) or not isinstance(value, (str, int)):
                continue
            literal = str(value).strip()
            if not literal or _DYNAMIC_SECRET.search(literal):
                continue
            if literal.lower() in {"changeme", "change-me", "example", "placeholder", "null", "none"}:
                continue
            violations.append({
                "path": relative,
                "rule": "hardcoded_secret",
                "detail": f"literal value assigned to secret-like field {field!r}",
            })

        if _SECRET_TOKEN.search(source):
            violations.append({
                "path": relative,
                "rule": "secret_token_pattern",
                "detail": "source contains a credential-shaped token or private-key header",
            })

    violations.sort(key=lambda item: (item["path"], item["rule"], item["detail"]))
    return {
        "schemaVersion": 1,
        "status": "failed" if violations else "passed",
        "filesScanned": len(files),
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--json", action="store_true", help="print a machine-readable JSON report")
    args = parser.parse_args(argv)
    report = inspect_workflows(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True))
    elif report["status"] == "passed":
        print(f"Workflow sanity check passed ({report['filesScanned']} files).")
    else:
        for item in report["violations"]:
            print(f"{item['path']}: {item['rule']}: {item['detail']}")
    return 2 if any(v["rule"] in {"missing_directory", "no_workflows", "yaml_dependency_missing", "read_error"} for v in report["violations"]) else (1 if report["violations"] else 0)


if __name__ == "__main__":
    sys.exit(main())
