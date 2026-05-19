import argparse
import csv
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


DEFAULT_FIELD = "AQP_Conto_Contrattuale__c"
DEFAULT_FIELDS = ["Id", DEFAULT_FIELD]
DEFAULT_SOBJECT = "Account"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Query Salesforce records by values read from a CSV column."
    )
    parser.add_argument("--input", required=True, help="Input CSV path.")
    parser.add_argument(
        "--sobject",
        default=DEFAULT_SOBJECT,
        help=f"Salesforce object to query. Default: {DEFAULT_SOBJECT}",
    )
    parser.add_argument(
        "--column",
        default=DEFAULT_FIELD,
        help=f"CSV column containing filter values. Default: {DEFAULT_FIELD}",
    )
    parser.add_argument(
        "--where-field",
        help="Salesforce field to use in the WHERE IN filter. Default: same value as --column",
    )
    parser.add_argument(
        "--fields",
        default=",".join(DEFAULT_FIELDS),
        help=f"Comma-separated fields to select. Default: {','.join(DEFAULT_FIELDS)}",
    )
    parser.add_argument(
        "--target-org",
        default="vscodeOrg",
        help="Salesforce org alias/username for sf CLI. Default: vscodeOrg",
    )
    parser.add_argument(
        "--chunk-size",
        type=int,
        default=1000,
        help="Number of values per SOQL IN chunk. Default: 1000",
    )
    parser.add_argument(
        "--output",
        help="Optional output CSV path. Default: <input_stem>_<sobject>.csv in the same folder.",
    )
    parser.add_argument(
        "--query-mode",
        choices=["bulk", "standard"],
        default="bulk",
        help="Salesforce query mode. Use bulk to avoid URI/header limits. Default: bulk",
    )
    parser.add_argument(
        "--wait-minutes",
        type=int,
        default=5,
        help="Minutes to wait for each bulk export chunk. Default: 5",
    )
    return parser.parse_args()


def read_values(csv_path: Path, column: str) -> list[str]:
    with csv_path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        if not reader.fieldnames or column not in reader.fieldnames:
            raise ValueError(f"Column '{column}' not found in {csv_path}")

        values: list[str] = []
        seen: set[str] = set()
        for row in reader:
            raw_value = (row.get(column) or "").strip()
            if not raw_value or raw_value in seen:
                continue
            seen.add(raw_value)
            values.append(raw_value)
        return values


def chunked(values: list[str], size: int) -> list[list[str]]:
    return [values[index : index + size] for index in range(0, len(values), size)]


def quote_soql(value: str) -> str:
    return "'" + value.replace("\\", "\\\\").replace("'", "\\'") + "'"


def run_sf_query_standard(soql: str, target_org: str) -> list[dict[str, str]]:
    sf_executable = shutil.which("sf") or shutil.which("sf.cmd")
    if not sf_executable:
        raise RuntimeError("sf CLI not found in PATH")

    with tempfile.TemporaryDirectory(prefix="aqp_soql_") as temp_dir:
        temp_path = Path(temp_dir)
        query_file = temp_path / "query.soql"
        output_file = temp_path / "result.csv"
        query_file.write_text(soql, encoding="utf-8")

        command = [
            sf_executable,
            "data",
            "query",
            "--file",
            str(query_file),
            "--target-org",
            target_org,
            "--result-format",
            "csv",
            "--output-file",
            str(output_file),
            "--json",
        ]
        result = subprocess.run(command, capture_output=True, text=True, check=False)
        if result.returncode != 0:
            raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "sf query failed")

        payload = json.loads(result.stdout)
        if payload.get("status") != 0:
            raise RuntimeError(json.dumps(payload, ensure_ascii=True))

        if not output_file.exists():
            return []

        with output_file.open("r", encoding="utf-8", newline="") as handle:
            return list(csv.DictReader(handle))


def run_sf_query_bulk(soql: str, target_org: str, wait_minutes: int) -> list[dict[str, str]]:
    sf_executable = shutil.which("sf") or shutil.which("sf.cmd")
    if not sf_executable:
        raise RuntimeError("sf CLI not found in PATH")

    with tempfile.TemporaryDirectory(prefix="aqp_bulk_soql_") as temp_dir:
        temp_path = Path(temp_dir)
        query_file = temp_path / "query.soql"
        output_file = temp_path / "result.csv"
        query_file.write_text(soql, encoding="utf-8")

        command = [
            sf_executable,
            "data",
            "export",
            "bulk",
            "--query-file",
            str(query_file),
            "--output-file",
            str(output_file),
            "--result-format",
            "csv",
            "--wait",
            str(wait_minutes),
            "--target-org",
            target_org,
            "--json",
        ]
        result = subprocess.run(command, capture_output=True, text=True, check=False)
        if result.returncode != 0:
            raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "sf bulk export failed")

        payload = json.loads(result.stdout)
        if payload.get("status") != 0:
            raise RuntimeError(json.dumps(payload, ensure_ascii=True))

        if not output_file.exists():
            return []

        with output_file.open("r", encoding="utf-8", newline="") as handle:
            return list(csv.DictReader(handle))


def normalize_records(records: list[dict[str, object]], fields: list[str]) -> list[dict[str, str]]:
    normalized: list[dict[str, str]] = []
    for record in records:
        normalized.append({field: "" if record.get(field) is None else str(record.get(field)) for field in fields})
    return normalized


def write_csv(output_path: Path, fields: list[str], rows: list[dict[str, str]]) -> None:
    with output_path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


def main() -> int:
    args = parse_args()
    input_path = Path(args.input).resolve()
    where_field = args.where_field or args.column
    output_suffix = args.sobject.lower()
    output_path = Path(args.output).resolve() if args.output else input_path.with_name(f"{input_path.stem}_{output_suffix}.csv")
    fields = [field.strip() for field in args.fields.split(",") if field.strip()]

    values = read_values(input_path, args.column)
    if not values:
        raise ValueError(f"No values found in column '{args.column}'")

    all_rows: list[dict[str, str]] = []
    all_seen_ids: set[str] = set()
    total_chunks = len(chunked(values, args.chunk_size))

    for index, batch in enumerate(chunked(values, args.chunk_size), start=1):
        in_clause = ",".join(quote_soql(value) for value in batch)
        soql = f"SELECT {', '.join(fields)} FROM {args.sobject} WHERE {where_field} IN ({in_clause})"
        print(f"[{index}/{total_chunks}] Querying {len(batch)} values...", flush=True)
        if args.query_mode == "bulk":
            raw_records = run_sf_query_bulk(soql, args.target_org, args.wait_minutes)
        else:
            raw_records = run_sf_query_standard(soql, args.target_org)
        records = normalize_records(raw_records, fields)
        for record in records:
            record_id = record.get("Id", "")
            dedupe_key = record_id or json.dumps(record, sort_keys=True, ensure_ascii=True)
            if dedupe_key in all_seen_ids:
                continue
            all_seen_ids.add(dedupe_key)
            all_rows.append(record)

    write_csv(output_path, fields, all_rows)
    print(f"Input values: {len(values)}")
    print(f"Output rows : {len(all_rows)}")
    print(f"Saved to    : {output_path}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:  # pragma: no cover
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(1)
