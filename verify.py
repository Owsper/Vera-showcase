#!/usr/bin/env python3
"""Re-derive the numbers this showcase quotes, from the files in this repository.

Standard library only. Nothing here imports the private application, and no
database connection is needed: the table count comes from the DDL, the endpoint
count from the FastAPI decorators in `api/routes/`.

    python verify.py            # print the table of counts
    python verify.py --check    # same, but exit 1 if a number has drifted

If a number disagrees with EXPECTED, either the code moved on (update this file
and the README together) or the README is wrong. Both are worth knowing.
"""

from __future__ import annotations

import argparse
import ast
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SCHEMA = ROOT / "db" / "schema.sql"
ROUTES_DIR = ROOT / "api" / "routes"

# Router module -> the prefix it mounts under.
ROUTER_PREFIX = {
    "login_routes": "/auth",
    "member_routes": "/member",
    "donation_routes": "/donation",
    "event_routes": "/event",
    "finance_routes": "/finance",
    "report_routes": "/report",
    "settings_routes": "/settings",
}

METHODS = {"get", "post", "put", "delete", "patch", "head", "options"}

EXPECTED = {
    "tables": 33,
    "endpoints": 80,
    "/finance": 41,
    "/settings": 14,
    "/member": 12,
    "/event": 5,
    "/donation": 4,
    "/report": 3,
    "/auth": 1,
}


def tables_from_schema(path: Path) -> list[str]:
    sql = path.read_text(encoding="utf-8", errors="replace")
    pattern = re.compile(
        r"CREATE\s+TABLE(?:\s+IF\s+NOT\s+EXISTS)?\s+([A-Za-z_][A-Za-z0-9_]*)",
        re.IGNORECASE,
    )
    seen: list[str] = []
    for name in pattern.findall(sql):
        lowered = name.lower()
        if lowered not in seen:
            seen.append(lowered)
    return seen


def endpoints_from_routes(path: Path) -> int:
    tree = ast.parse(path.read_text(encoding="utf-8", errors="replace"))
    count = 0
    for node in ast.walk(tree):
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        for decorator in node.decorator_list:
            target = decorator.func if isinstance(decorator, ast.Call) else decorator
            if (
                isinstance(target, ast.Attribute)
                and target.attr in METHODS
                and isinstance(target.value, ast.Name)
                and target.value.id == "router"
            ):
                count += 1
    return count


def build_rows() -> tuple[list[tuple[str, int, int, str]], int]:
    tables = tables_from_schema(SCHEMA)
    rows: list[tuple[str, int, int, str]] = [
        ("PostgreSQL tables", len(tables), EXPECTED["tables"], "db/schema.sql")
    ]

    total = 0
    for path in sorted(ROUTES_DIR.glob("*_routes.py")):
        count = endpoints_from_routes(path)
        total += count
        prefix = ROUTER_PREFIX.get(path.stem, path.stem)
        location = f"api/routes/{path.name}"
        rows.append((f"endpoints {prefix}", count, EXPECTED.get(prefix, count), location))

    rows.append(("REST endpoints, total", total, EXPECTED["endpoints"], "api/routes/*.py"))
    return rows, len(tables)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="exit 1 when a count disagrees with the expected value",
    )
    args = parser.parse_args()

    rows, table_count = build_rows()
    mismatches = 0

    print(f"{'what':<26}{'found':>7}{'expected':>10}  source")
    print("-" * 74)
    for label, got, expected, location in rows:
        status = "ok" if got == expected else "MISMATCH"
        if got != expected:
            mismatches += 1
        print(f"{label:<26}{got:>7}{expected:>10}  {location}  {status}")
    print("-" * 74)

    print(f"{len(rows)} rows checked against {table_count} tables.")

    if mismatches:
        print(f"\n{mismatches} count(s) disagree with this script.", file=sys.stderr)
        return 1
    print("All counts match the values recorded in this repository.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
