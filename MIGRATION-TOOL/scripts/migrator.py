from __future__ import annotations

import argparse
import csv
import json
import secrets
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
from typing import Callable, Dict, List, Tuple


# ── Paths ──────────────────────────────────────────────────────────────────────

BASE_DIR = Path(__file__).resolve().parent
INPUT_DIR = BASE_DIR / "input"
OUTPUT_DIR = BASE_DIR / "output"
REJECTS_DIR = BASE_DIR / "rejects"

CONTACT_INSERT_FILE = OUTPUT_DIR / "1_contact_insert.csv"
ACR_INSERT_FILE = OUTPUT_DIR / "2_acr_insert.csv"
USER_INSERT_FILE = OUTPUT_DIR / "3_user_insert.csv"
CREATED_CONTACTS_FILE = OUTPUT_DIR / "created_contacts.csv"
CONTACT_RESULTS_FILE = OUTPUT_DIR / "contact_insert_results.csv"
CREATED_USERS_FILE = OUTPUT_DIR / "created_users.csv"
SUMMARY_FILE = OUTPUT_DIR / "riepilogo.txt"
REJECTS_CONTACT_FILE = REJECTS_DIR / "rejects_contact.csv"
REJECTS_ACR_FILE = REJECTS_DIR / "rejects_acr.csv"
REJECTS_USER_FILE = REJECTS_DIR / "rejects_user.csv"
LAST_BULK_JOB_FILE = OUTPUT_DIR / "_last_bulk_job.json"
INTEGRATED_JOBS_FILE = OUTPUT_DIR / "_integrated_jobs.json"
PHASE3_PROGRESS_FILE = OUTPUT_DIR / "_phase3_user_progress.json"

# ── Salesforce constants ───────────────────────────────────────────────────────

DEFAULT_PROFILE_ID = "00e9Q000007RKwHQAW"
PROD_PROFILE_ID = "00eTy00000aUrOlIAK"
PROFILE_ID = DEFAULT_PROFILE_ID
USERNAME_SUFFIX = ".pcaqp"
COMMUNITY_NICKNAME_SUFFIX = ".MyAQP"
COMMUNITY_NICKNAME_PREFIX = "MyAQP_A_"
COMPANY_NAME = "AQP"
TIME_ZONE = "Europe/Rome"
LOCALE = "it_IT"
EMAIL_ENCODING = "UTF-8"
LANGUAGE = "it"
IS_ACTIVE = False
AQP_INIZIALI_OPERATORE = "Migrato da AQPFacile"
DEFAULT_CONTACT_RECORD_TYPE_ID = "0129Q00000BOYQTQA5"
PROD_CONTACT_RECORD_TYPE_ID = "012Ty00000Xh9OVIAZ"
CONTACT_RECORD_TYPE_ID = DEFAULT_CONTACT_RECORD_TYPE_ID
AQP_NAZIONALITA = "IT"
ACR_ROLE = "Titolare del contratto domestico"

# ── Execution parameters ──────────────────────────────────────────────────────

TEST_LIMIT = 5
POLL_SECONDS = 5
POLL_TIMEOUT_SECONDS = 6 * 3600  # 6 hours — graceful exit, not crash
BULK_CHUNK_SIZE = 10_000
USER_BULK_CHUNK_SIZE = 200  # User inserts use smaller chunks to avoid Bulk API timeout
PHASE0_QUERY_CHUNK_SIZE = 200
JWT_REFRESH_SECONDS = 15 * 60
DEFAULT_API_VERSION = "66.0"

# Production-only JWT auth reused from Token refresh design.
AUTH_MODE = "sf"
JWT_REFRESH_SCRIPT = BASE_DIR.parent / "refreshTokenPROD.ps1"

# ── CSV header constants ──────────────────────────────────────────────────────

CONTACT_INSERT_HEADERS = [
    "FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c",
    "AccountId", "Email", "AQP_Key_WEB__c", "AQP_Nazionalita__c", "Phone", "MobilePhone", "RecordTypeId",
]
CONTACT_AUDIT_HEADERS = ["ROW_INDEX"] + CONTACT_INSERT_HEADERS

CREATED_CONTACTS_HEADERS = [
    "ROW_INDEX", "FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c",
    "AccountId", "Email", "AQP_Key_WEB__c", "__Status", "__Id", "__Action", "__Errors",
]

ACR_INSERT_HEADERS = ["AccountId", "ContactId", "AQP_As__c"]

USER_INSERT_HEADERS = [
    "FirstName", "LastName", "Email", "Username", "ContactId", "ProfileId",
    "Alias", "CommunityNickname", "CompanyName", "TimeZoneSidKey", "LocaleSidKey",
    "EmailEncodingKey", "LanguageLocaleKey", "IsActive", "AQP_Iniziali_Operatore__c",
]
USER_AUDIT_HEADERS = ["ROW_INDEX"] + USER_INSERT_HEADERS

CREATED_USERS_HEADERS = ["Email", "Username", "Alias", "__Status", "__Id", "__Action", "__Errors"]

REJECT_EXTRA_HEADERS = ["MOTIVO_ERRORE", "DETTAGLIO_ERRORE"]


# ── Data structures ───────────────────────────────────────────────────────────

@dataclass
class SourceRow:
    row_index: int
    data: Dict[str, str]


# ── CLI ────────────────────────────────────────────────────────────────────────

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Migratore Community Privati")
    parser.add_argument("--input", default=str(INPUT_DIR / "Privati_refactoredCSV_test.csv"))
    parser.add_argument("--target-org", default="l.dragovic@aqp.it.preprod")
    parser.add_argument("--auth-mode", choices=["sf", "jwt"], default="sf")
    parser.add_argument(
        "--phase",
        choices=[
            "phase0",
            "phase1-test", "phase2-test", "phase3-test",
            "phase3-only",
            "all",
            "resume-phase23",
            "resume-poll",
        ],
        default="phase1-test",
    )
    parser.add_argument("--limit", type=int, default=TEST_LIMIT)
    parser.add_argument("--job-id", default=None, help="Bulk job ID for resume-poll")
    return parser.parse_args()


# ── I/O helpers ────────────────────────────────────────────────────────────────

def ensure_dirs() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    REJECTS_DIR.mkdir(parents=True, exist_ok=True)


def log(message: str) -> None:
    print(f"[{datetime.now().strftime('%H:%M:%S')}] {message}", flush=True)


def load_json_dict(file_path: Path) -> Dict[str, object]:
    if file_path.exists():
        try:
            data = json.loads(file_path.read_text(encoding="utf-8"))
            if isinstance(data, dict):
                return data
        except json.JSONDecodeError:
            pass
    return {}


def save_json_dict(file_path: Path, payload: Dict[str, object]) -> None:
    file_path.write_text(json.dumps(payload), encoding="utf-8")


def read_csv_rows(file_path: Path) -> Tuple[List[str], List[SourceRow]]:
    last_error: Exception | None = None
    for encoding in ("utf-8-sig", "cp1252", "latin-1"):
        try:
            with file_path.open("r", encoding=encoding, newline="") as handle:
                reader = csv.DictReader(handle, delimiter=";")
                headers = reader.fieldnames or []
                rows = [
                    SourceRow(row_index=index, data={key: (value or "").strip() for key, value in row.items()})
                    for index, row in enumerate(reader, start=1)
                ]
            return headers, rows
        except UnicodeDecodeError as error:
            last_error = error
    raise last_error if last_error else RuntimeError(f"Unable to read CSV: {file_path}")


def write_csv(file_path: Path, headers: List[str], rows: List[Dict[str, str]], delimiter: str = ";") -> None:
    with file_path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=headers, delimiter=delimiter)
        writer.writeheader()
        for row in rows:
            writer.writerow({header: row.get(header, "") for header in headers})


def parse_csv_text(text: str, delimiter: str = ",") -> List[Dict[str, str]]:
    if not text.strip():
        return []
    reader = csv.DictReader(text.splitlines(), delimiter=delimiter)
    return [{key: (value or "") for key, value in row.items()} for row in reader]


def project_rows(rows: List[Dict[str, str]], headers: List[str]) -> List[Dict[str, str]]:
    return [{key: row.get(key, "") for key in headers} for row in rows]


def filter_succeeded_rows(rows: List[Dict[str, str]]) -> List[Dict[str, str]]:
    return [row for row in rows if row.get("__Status") == "Succeeded" and row.get("__Id")]


# ── Data helpers ───────────────────────────────────────────────────────────────

def get_value(row: SourceRow, *names: str) -> str:
    for name in names:
        if name in row.data:
            return row.data[name]
    return ""


def build_alias(first_name: str, last_name: str, row_index: int) -> str:
    alias_base = f"{(first_name[:1])}{last_name}".replace(" ", "").replace("'", "").lower()
    suffix = str(row_index - 1).zfill(5)
    return f"{alias_base[:3]}{suffix}"[:8]


def build_aqp_key_web(prefix: str, record_type_name: str, source_fiscal_code: str) -> str:
    return f"{prefix}{secrets.token_hex(6)}{record_type_name}{source_fiscal_code.strip()}"


def to_title_case(value: str) -> str:
    """Capitalize each word, e.g. 'MARIA pia' -> 'Maria Pia'."""
    return value.strip().title()


def build_reject_row(source_headers: List[str], source_row: SourceRow, motivo: str, dettaglio: str = "") -> Dict[str, str]:
    reject = {header: source_row.data.get(header, "") for header in source_headers}
    reject["MOTIVO_ERRORE"] = motivo
    reject["DETTAGLIO_ERRORE"] = dettaglio
    return reject


def build_source_by_row(source_rows: List[SourceRow]) -> Dict[str, SourceRow]:
    return {str(row.row_index): row for row in source_rows}


def configure_auth_mode(auth_mode: str) -> None:
    global AUTH_MODE, PROFILE_ID, CONTACT_RECORD_TYPE_ID
    AUTH_MODE = auth_mode
    if auth_mode == "jwt":
        PROFILE_ID = PROD_PROFILE_ID
        CONTACT_RECORD_TYPE_ID = PROD_CONTACT_RECORD_TYPE_ID
    else:
        PROFILE_ID = DEFAULT_PROFILE_ID
        CONTACT_RECORD_TYPE_ID = DEFAULT_CONTACT_RECORD_TYPE_ID


# ── Salesforce CLI / REST ──────────────────────────────────────────────────────

def sf_json(args: List[str]) -> Dict[str, object]:
    command = subprocess.list2cmdline(["sf", *args, "--json"])
    result = subprocess.run(command, capture_output=True, text=True, check=False, shell=True)
    if result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "sf CLI command failed")
    return json.loads(result.stdout)


def get_jwt_org_credentials() -> Dict[str, str]:
    command = [
        "powershell.exe",
        "-NoProfile",
        "-ExecutionPolicy",
        "Bypass",
        "-File",
        str(JWT_REFRESH_SCRIPT),
    ]
    result = subprocess.run(
        command,
        capture_output=True,
        text=True,
        check=False,
        cwd=str(BASE_DIR.parent),
    )
    if result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "JWT refresh script failed")
    payload = json.loads(result.stdout.strip())
    return {
        "accessToken": payload["accessToken"],
        "instanceUrl": payload["instanceUrl"],
        "apiVersion": DEFAULT_API_VERSION,
        "targetOrg": "JWT_PROD",
        "authMode": "jwt",
        "lastRefreshTs": time.time(),
    }


def get_org_credentials(target_org: str) -> Dict[str, str]:
    if AUTH_MODE == "jwt":
        return get_jwt_org_credentials()
    result = sf_json(["org", "display", "--target-org", target_org]).get("result", {})
    return {
        "accessToken": result["accessToken"],
        "instanceUrl": result["instanceUrl"],
        "apiVersion": result["apiVersion"],
        "targetOrg": target_org,
        "authMode": "sf",
        "lastRefreshTs": time.time(),
    }


def refresh_credentials_if_needed(credentials: Dict[str, str], *, force: bool = False) -> Dict[str, str]:
    auth_mode = credentials.get("authMode", "sf")
    if auth_mode != "jwt":
        return credentials
    last_refresh = float(credentials.get("lastRefreshTs", 0))
    if not force and time.time() - last_refresh < JWT_REFRESH_SECONDS:
        return credentials
    refreshed = get_jwt_org_credentials()
    credentials.update(refreshed)
    return credentials


def query_soql(target_org: str, query: str) -> List[Dict[str, object]]:
    if AUTH_MODE == "jwt":
        credentials = get_org_credentials(target_org)
        return query_all_records(credentials, query)
    response = sf_json(["data", "query", "--target-org", target_org, "--query", query])
    return response.get("result", {}).get("records", [])


def rest_request(
    credentials: Dict[str, str],
    method: str,
    request_path: str,
    body: bytes | None = None,
    content_type: str = "application/json",
    accept: str = "application/json",
    retry_on_invalid_session: bool = True,
) -> str:
    refresh_credentials_if_needed(credentials)
    url = f"{credentials['instanceUrl']}{request_path}"
    headers = {"Authorization": f"Bearer {credentials['accessToken']}", "Accept": accept}
    if content_type:
        headers["Content-Type"] = content_type
    request = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            return response.read().decode("utf-8")
    except urllib.error.HTTPError as error:
        detail = error.read().decode("utf-8", errors="replace")
        if retry_on_invalid_session and "INVALID_SESSION_ID" in detail and credentials.get("targetOrg"):
            refreshed = get_org_credentials(credentials["targetOrg"])
            credentials.update(refreshed)
            return rest_request(
                credentials,
                method,
                request_path,
                body=body,
                content_type=content_type,
                accept=accept,
                retry_on_invalid_session=False,
            )
        raise RuntimeError(detail or f"HTTP {error.code} on {request_path}") from error


def rest_json(credentials: Dict[str, str], method: str, request_path: str, payload: Dict[str, object] | None = None) -> Dict[str, object]:
    body = json.dumps(payload).encode("utf-8") if payload is not None else None
    text = rest_request(credentials, method, request_path, body=body)
    return json.loads(text) if text else {}


def rest_csv(credentials: Dict[str, str], request_path: str) -> str:
    return rest_request(credentials, "GET", request_path, body=None, content_type="", accept="text/csv")


def query_all_records(credentials: Dict[str, str], soql: str) -> List[Dict[str, object]]:
    api = credentials["apiVersion"]
    request_path = f"/services/data/v{api}/query?q={urllib.parse.quote(soql)}"
    response = rest_json(credentials, "GET", request_path)
    records = list(response.get("records", []))
    next_url = response.get("nextRecordsUrl")
    while next_url:
        response = rest_json(credentials, "GET", str(next_url))
        records.extend(response.get("records", []))
        next_url = response.get("nextRecordsUrl")
    return records


# ── Bulk API ───────────────────────────────────────────────────────────────────

class BulkPollTimeoutError(RuntimeError):
    def __init__(self, job_id: str, elapsed: int):
        self.job_id = job_id
        self.elapsed = elapsed
        super().__init__(f"Bulk job {job_id} still running after {elapsed}s. Use --phase resume-poll --job-id {job_id} to resume.")


def _load_integrated_jobs() -> set:
    if INTEGRATED_JOBS_FILE.exists():
        try:
            return set(json.loads(INTEGRATED_JOBS_FILE.read_text(encoding="utf-8")))
        except (json.JSONDecodeError, TypeError):
            pass
    return set()


def _mark_job_integrated(job_id: str) -> None:
    integrated = _load_integrated_jobs()
    integrated.add(job_id)
    INTEGRATED_JOBS_FILE.write_text(json.dumps(sorted(integrated)), encoding="utf-8")


def load_phase3_progress() -> Dict[str, object]:
    return load_json_dict(PHASE3_PROGRESS_FILE)


def save_phase3_progress(progress: Dict[str, object]) -> None:
    save_json_dict(PHASE3_PROGRESS_FILE, progress)


def clear_phase3_progress() -> None:
    if PHASE3_PROGRESS_FILE.exists():
        PHASE3_PROGRESS_FILE.unlink()


def mark_phase3_pending_job(progress: Dict[str, object], job_id: str, next_bulk_offset: int, chunk_size: int) -> None:
    progress["status"] = "running"
    progress["nextBulkOffset"] = next_bulk_offset
    progress["pendingJobId"] = job_id
    progress["pendingChunkSize"] = chunk_size
    save_phase3_progress(progress)


def complete_phase3_pending_job(job_id: str) -> bool:
    progress = load_phase3_progress()
    if not progress or progress.get("pendingJobId") != job_id:
        return False
    progress["nextBulkOffset"] = int(progress.get("nextBulkOffset", 0)) + int(progress.get("pendingChunkSize", 0))
    progress["pendingJobId"] = ""
    progress["pendingChunkSize"] = 0
    save_phase3_progress(progress)
    return True


def save_bulk_job_info(job_id: str, sobject: str) -> None:
    LAST_BULK_JOB_FILE.write_text(
        json.dumps({"jobId": job_id, "sobject": sobject, "timestamp": time.strftime("%Y-%m-%dT%H:%M:%S")}),
        encoding="utf-8",
    )
    print(f"  Bulk job ID saved: {job_id} ({sobject})")


def collect_bulk_results(credentials: Dict[str, str], job_id: str) -> Dict[str, str]:
    api = credentials["apiVersion"]
    return {
        "jobId": job_id,
        "successfulResults": rest_csv(credentials, f"/services/data/v{api}/jobs/ingest/{job_id}/successfulResults"),
        "failedResults": rest_csv(credentials, f"/services/data/v{api}/jobs/ingest/{job_id}/failedResults"),
        "unprocessedRecords": rest_csv(credentials, f"/services/data/v{api}/jobs/ingest/{job_id}/unprocessedrecords"),
    }


def poll_bulk_job(credentials: Dict[str, str], job_id: str, timeout: int = POLL_TIMEOUT_SECONDS) -> Dict[str, str]:
    api = credentials["apiVersion"]
    started = time.time()
    poll_count = 0
    while True:
        refresh_credentials_if_needed(credentials)
        status = rest_json(credentials, "GET", f"/services/data/v{api}/jobs/ingest/{job_id}")
        state = status.get("state", "")
        poll_count += 1
        elapsed = int(time.time() - started)
        processed = status.get("numberRecordsProcessed", "?")
        failed = status.get("numberRecordsFailed", "?")
        if poll_count % 12 == 0:
            print(f"  Polling job {job_id} — {elapsed}s elapsed, state={state}, processed={processed}, failed={failed}")
        if state == "JobComplete":
            print(f"  Job {job_id} completed in {elapsed}s — processed={processed}, failed={failed}")
            return collect_bulk_results(credentials, job_id)
        if state in {"Failed", "Aborted"}:
            raise RuntimeError(f"Bulk job {job_id} ended with state {state}")
        if timeout and elapsed > timeout:
            print(f"  WARNING: Job {job_id} still running after {elapsed}s — exiting poll gracefully.")
            print(f"  Resume with: python migrator.py --phase resume-poll --job-id {job_id}")
            raise BulkPollTimeoutError(job_id, elapsed)
        time.sleep(POLL_SECONDS)


def bulk_insert(
    credentials: Dict[str, str],
    sobject: str,
    csv_path: Path,
    job_created_hook: Callable[[str], None] | None = None,
) -> Dict[str, str]:
    refresh_credentials_if_needed(credentials, force=True)
    api = credentials["apiVersion"]
    job = rest_json(
        credentials,
        "POST",
        f"/services/data/v{api}/jobs/ingest",
        {"object": sobject, "operation": "insert", "lineEnding": "LF", "columnDelimiter": "COMMA"},
    )
    job_id = job["id"]
    save_bulk_job_info(job_id, sobject)
    if job_created_hook:
        job_created_hook(job_id)
    csv_body = csv_path.read_text(encoding="utf-8").encode("utf-8")
    rest_request(
        credentials,
        "PUT",
        f"/services/data/v{api}/jobs/ingest/{job_id}/batches",
        body=csv_body,
        content_type="text/csv",
        accept="application/json",
    )
    rest_json(
        credentials,
        "PATCH",
        f"/services/data/v{api}/jobs/ingest/{job_id}",
        {"state": "UploadComplete"},
    )
    return poll_bulk_job(credentials, job_id)


def bulk_insert_chunked(
    credentials: Dict[str, str],
    sobject: str,
    rows: List[Dict[str, str]],
    headers: List[str],
    chunk_size: int = BULK_CHUNK_SIZE,
) -> List[Dict[str, str]]:
    all_results: List[Dict[str, str]] = []
    total_chunks = (len(rows) + chunk_size - 1) // chunk_size
    for chunk_start in range(0, len(rows), chunk_size):
        chunk_num = chunk_start // chunk_size + 1
        chunk = rows[chunk_start : chunk_start + chunk_size]
        start_row = chunk_start + 1
        end_row = chunk_start + len(chunk)
        log(f"Bulk chunk {chunk_num}/{total_chunks} ({sobject}) - rows {start_row}-{end_row}, {len(chunk)} records")
        print(f"  Bulk chunk {chunk_num}/{total_chunks} — {len(chunk)} records")
        chunk_path = OUTPUT_DIR / f"_bulk_{sobject.lower()}_chunk_{chunk_num}.csv"
        write_csv(chunk_path, headers, chunk, delimiter=",")
        result = bulk_insert(credentials, sobject, chunk_path)
        all_results.append(result)
    return all_results


# ── Single-record create ──────────────────────────────────────────────────────

def create_record(credentials: Dict[str, str], sobject: str, fields: Dict[str, object]) -> Tuple[str, str]:
    try:
        response = rest_json(credentials, "POST", f"/services/data/v{credentials['apiVersion']}/sobjects/{sobject}", fields)
        return str(response.get("id", "")), ""
    except RuntimeError as error:
        try:
            parsed = json.loads(str(error))
            if isinstance(parsed, list):
                parts = []
                for item in parsed:
                    code = item.get("errorCode", "")
                    message = item.get("message", "")
                    parts.append(f"{code}: {message}".strip(": "))
                return "", " | ".join(parts)
        except json.JSONDecodeError:
            pass
        return "", str(error)


# ── Phase 0 — Account lookup ──────────────────────────────────────────────────

def phase0_account_lookup(target_org: str, source_rows: List[SourceRow]) -> Tuple[Dict[str, str], Dict[str, str], Dict[str, str]]:
    bp_values = sorted({get_value(row, "ACCOUNTID", "ACCOUNID") for row in source_rows if get_value(row, "ACCOUNTID", "ACCOUNID")})
    account_map: Dict[str, str] = {}
    account_cf_by_id: Dict[str, str] = {}
    bp_status_map: Dict[str, str] = {bp: "BP_NOT_FOUND_IN_ORG" for bp in bp_values}
    records_found = 0
    total_chunks = (len(bp_values) + PHASE0_QUERY_CHUNK_SIZE - 1) // PHASE0_QUERY_CHUNK_SIZE if bp_values else 0
    log(f"Phase 0 - starting Account lookup for {len(bp_values)} BP keys")
    for start in range(0, len(bp_values), PHASE0_QUERY_CHUNK_SIZE):
        chunk_num = start // PHASE0_QUERY_CHUNK_SIZE + 1
        chunk = bp_values[start : start + PHASE0_QUERY_CHUNK_SIZE]
        log(f"Phase 0 - query chunk {chunk_num}/{total_chunks} ({len(chunk)} BP keys)")
        escaped_chunk = [value.replace("'", "\\'") for value in chunk]
        quoted = ",".join(f"'{value}'" for value in escaped_chunk)
        query = (
            "SELECT Id, AQP_Business_Partner__c, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, Account_RecordType_DevName__c "
            "FROM Account "
            f"WHERE AQP_Business_Partner__c IN ({quoted})"
        )
        records = query_soql(target_org, query)
        records_found += len(records)
        for record in records:
            bp = (record.get("AQP_Business_Partner__c") or "").strip()
            account_id = (record.get("Id") or "").strip()
            account_cf = (record.get("AQP_Codice_Fiscale__c") or "").strip()
            account_piva = (record.get("AQP_Partita_IVA__c") or "").strip()
            record_type = (record.get("Account_RecordType_DevName__c") or "").strip()
            if not bp:
                continue
            if record_type != "AQP_Privato":
                bp_status_map[bp] = "BP_FOUND_WRONG_RECORDTYPE"
                continue
            if not account_cf and not account_piva:
                bp_status_map[bp] = "BP_FOUND_EXCLUDED_BY_FILTERS"
                continue
            if account_id:
                account_map[bp] = account_id
                bp_status_map[bp] = "BP_OK"
            if account_id and account_cf:
                account_cf_by_id[account_id] = account_cf
        log(
            "Phase 0 - partial progress: "
            f"accounts found={records_found}, account map={len(account_map)}, account CF map={len(account_cf_by_id)}"
        )
    log(f"Phase 0 - Source BP keys: {len(bp_values)}")
    log(f"Phase 0 - Accounts found: {records_found}")
    log(f"Phase 0 - Account map entries: {len(account_map)}")
    log(f"Phase 0 - Account CF map entries: {len(account_cf_by_id)}")
    log(f"Phase 0 - BP not found in org: {sum(1 for s in bp_status_map.values() if s == 'BP_NOT_FOUND_IN_ORG')}")
    log(f"Phase 0 - BP wrong record type: {sum(1 for s in bp_status_map.values() if s == 'BP_FOUND_WRONG_RECORDTYPE')}")
    log(f"Phase 0 - BP excluded by filters: {sum(1 for s in bp_status_map.values() if s == 'BP_FOUND_EXCLUDED_BY_FILTERS')}")
    return account_map, account_cf_by_id, bp_status_map


# ── Phase 1 — Contact preparation & insert ────────────────────────────────────

def prepare_contacts(
    source_headers: List[str],
    source_rows: List[SourceRow],
    account_map: Dict[str, str],
    account_cf_by_id: Dict[str, str],
    bp_status_map: Dict[str, str],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    contacts: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    for source_row in source_rows:
        account_lookup_key = get_value(source_row, "ACCOUNTID", "ACCOUNID")
        account_id = account_map.get(account_lookup_key)
        account_cf = account_cf_by_id.get(account_id, "")
        if not account_lookup_key or not account_id:
            motivo = bp_status_map.get(account_lookup_key, "BP_NOT_FOUND_IN_ORG") if account_lookup_key else "BP_NOT_FOUND_IN_ORG"
            rejects.append(build_reject_row(source_headers, source_row, motivo, f"ACCOUNTID={account_lookup_key}"))
            continue
        fiscal_code = get_value(source_row, "AQP_Codice_Fiscale__c", "AQP_CODICE_FISCALE__C").upper()
        contacts.append(
            {
                "ROW_INDEX": str(source_row.row_index),
                "FirstName": to_title_case(get_value(source_row, "FirstName", "FIRSTNAME")),
                "LastName": to_title_case(get_value(source_row, "LastName", "LASTNAME")),
                "AQP_Codice_Fiscale__c": fiscal_code,
                "AQP_CF_dell_account__c": fiscal_code,
                "AccountId": account_id,
                "AccountCF": account_cf,
                "Email": get_value(source_row, "Email", "EMAIL"),
                "AQP_Key_WEB__c": build_aqp_key_web(
                    "Mgrprv",
                    "AQP_Privato",
                    get_value(source_row, "AQP_Codice_Fiscale__c", "AQP_CODICE_FISCALE__C"),
                ),
                "AQP_Nazionalita__c": AQP_NAZIONALITA,
                "Phone": get_value(source_row, "MobilePhone", "MOBILEPHONE"),
                "MobilePhone": get_value(source_row, "MobilePhone", "MOBILEPHONE"),
                "RecordTypeId": CONTACT_RECORD_TYPE_ID,
            }
        )
    return contacts, rejects


def sync_insert_contacts(
    credentials: Dict[str, str],
    contact_rows: List[Dict[str, str]],
    source_by_row: Dict[str, SourceRow],
    source_headers: List[str],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str], Dict[str, str]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    contact_map_by_email: Dict[str, str] = {}
    contact_map_by_account_cf: Dict[str, str] = {}
    for row in contact_rows:
        record_id, error = create_record(
            credentials,
            "Contact",
            {
                "FirstName": row["FirstName"],
                "LastName": row["LastName"],
                "AQP_Codice_Fiscale__c": row["AQP_Codice_Fiscale__c"],
                "AQP_CF_dell_account__c": row["AQP_CF_dell_account__c"],
                "AccountId": row["AccountId"],
                "Email": row["Email"],
                "AQP_Key_WEB__c": row["AQP_Key_WEB__c"],
                "AQP_Nazionalita__c": row["AQP_Nazionalita__c"],
                "Phone": row["Phone"],
                "MobilePhone": row["MobilePhone"],
                "RecordTypeId": row["RecordTypeId"],
            },
        )
        created.append(
            {
                "ROW_INDEX": row["ROW_INDEX"],
                "FirstName": row["FirstName"],
                "LastName": row["LastName"],
                "AQP_Codice_Fiscale__c": row["AQP_Codice_Fiscale__c"],
                "AQP_CF_dell_account__c": row["AQP_CF_dell_account__c"],
                "AccountId": row["AccountId"],
                "Email": row["Email"],
                "AQP_Key_WEB__c": row["AQP_Key_WEB__c"],
                "__Status": "Succeeded" if record_id else "Failed",
                "__Id": record_id,
                "__Action": "Inserted" if record_id else "Failed",
                "__Errors": error,
            }
        )
        if record_id:
            contact_map_by_email[row["Email"]] = record_id
            if row["AQP_CF_dell_account__c"]:
                contact_map_by_account_cf[row["AQP_CF_dell_account__c"]] = record_id
        else:
            rejects.append(build_reject_row(source_headers, source_by_row[row["ROW_INDEX"]], "INSERT_FAILED", error))
    return created, rejects, contact_map_by_email, contact_map_by_account_cf


def merge_contact_bulk_results(
    source_headers: List[str],
    source_by_row: Dict[str, SourceRow],
    prepared_by_email: Dict[str, Dict[str, str]],
    successful_rows: List[Dict[str, str]],
    failed_rows: List[Dict[str, str]],
    unprocessed_rows: List[Dict[str, str]],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str], Dict[str, str]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    contact_map_by_email: Dict[str, str] = {}
    contact_map_by_account_cf: Dict[str, str] = {}
    for row in successful_rows:
        prepared_row = prepared_by_email.get(row.get("Email", ""), {})
        created.append(
            {
                "ROW_INDEX": prepared_row.get("ROW_INDEX", ""),
                "FirstName": row.get("FirstName", ""),
                "LastName": row.get("LastName", ""),
                "AQP_Codice_Fiscale__c": row.get("AQP_Codice_Fiscale__c", ""),
                "AQP_CF_dell_account__c": row.get("AQP_CF_dell_account__c", ""),
                "AccountId": row.get("AccountId", prepared_row.get("AccountId", "")),
                "Email": row.get("Email", ""),
                "AQP_Key_WEB__c": row.get("AQP_Key_WEB__c", prepared_row.get("AQP_Key_WEB__c", "")),
                "__Status": "Succeeded",
                "__Id": row.get("sf__Id", ""),
                "__Action": "Inserted",
                "__Errors": "",
            }
        )
        if row.get("Email") and row.get("sf__Id"):
            contact_map_by_email[row["Email"]] = row["sf__Id"]
        if row.get("AQP_CF_dell_account__c") and row.get("sf__Id"):
            contact_map_by_account_cf[row["AQP_CF_dell_account__c"]] = row["sf__Id"]
    for row in failed_rows + unprocessed_rows:
        prepared_row = prepared_by_email.get(row.get("Email", ""), {})
        source_row = source_by_row.get(prepared_row.get("ROW_INDEX", ""))
        if source_row:
            rejects.append(build_reject_row(source_headers, source_row, "INSERT_FAILED", row.get("sf__Error", "")))
        created.append(
            {
                "ROW_INDEX": prepared_row.get("ROW_INDEX", ""),
                "FirstName": row.get("FirstName", ""),
                "LastName": row.get("LastName", ""),
                "AQP_Codice_Fiscale__c": row.get("AQP_Codice_Fiscale__c", ""),
                "AQP_CF_dell_account__c": row.get("AQP_CF_dell_account__c", ""),
                "AccountId": row.get("AccountId", prepared_row.get("AccountId", "")),
                "Email": row.get("Email", ""),
                "AQP_Key_WEB__c": row.get("AQP_Key_WEB__c", prepared_row.get("AQP_Key_WEB__c", "")),
                "__Status": "Failed",
                "__Id": "",
                "__Action": "Failed",
                "__Errors": row.get("sf__Error", ""),
            }
        )
    return created, rejects, contact_map_by_email, contact_map_by_account_cf


# ── Phase 2 — ACR preparation & insert ────────────────────────────────────────

def prepare_acr(created_contact_rows: List[Dict[str, str]]) -> List[Dict[str, str]]:
    return [
        {
            "ROW_INDEX": row["ROW_INDEX"],
            "AccountId": row["AccountId"],
            "ContactId": row["__Id"],
            "AQP_As__c": ACR_ROLE,
        }
        for row in created_contact_rows
    ]


def sync_insert_acr(
    credentials: Dict[str, str],
    acr_rows: List[Dict[str, str]],
    source_by_row: Dict[str, SourceRow],
    source_headers: List[str],
) -> List[Dict[str, str]]:
    rejects: List[Dict[str, str]] = []
    for row in acr_rows:
        record_id, error = create_record(
            credentials,
            "AccountContactRelation",
            {"AccountId": row["AccountId"], "ContactId": row["ContactId"], "AQP_As__c": row["AQP_As__c"]},
        )
        if not record_id and "This contact already has a relationship with this account" not in error:
            rejects.append(build_reject_row(source_headers, source_by_row[row["ROW_INDEX"]], "INSERT_FAILED", error))
    return rejects


# ── Phase 3 — User preparation & insert ───────────────────────────────────────

def get_next_community_nickname_index(credentials: Dict[str, str]) -> int:
    prefix = COMMUNITY_NICKNAME_PREFIX.replace("'", "\\'")
    records = query_all_records(
        credentials,
        f"SELECT CommunityNickname FROM User WHERE CommunityNickname LIKE '{prefix}%'",
    )
    max_index = 0
    for record in records:
        nickname = str(record.get("CommunityNickname") or "")
        if not nickname.startswith(COMMUNITY_NICKNAME_PREFIX):
            continue
        suffix = nickname[len(COMMUNITY_NICKNAME_PREFIX) :]
        if suffix.isdigit():
            max_index = max(max_index, int(suffix))
    next_index = max_index + 1
    log(f"Phase 3 - CommunityNickname next index: {next_index}")
    return next_index


def prepare_users(created_contact_rows: List[Dict[str, str]], community_nickname_start: int) -> List[Dict[str, str]]:
    users: List[Dict[str, str]] = []
    for offset, contact_row in enumerate(created_contact_rows):
        row_index = int(contact_row["ROW_INDEX"])
        first_name = to_title_case(contact_row["FirstName"])
        last_name = to_title_case(contact_row["LastName"])
        email = contact_row["Email"]
        alias = build_alias(first_name, last_name, row_index)
        community_nickname = f"{COMMUNITY_NICKNAME_PREFIX}{community_nickname_start + offset}"
        users.append(
            {
                "ROW_INDEX": contact_row["ROW_INDEX"],
                "FirstName": first_name,
                "LastName": last_name,
                "Email": email,
                "Username": f"{email}{USERNAME_SUFFIX}",
                "ContactId": contact_row["__Id"],
                "ProfileId": PROFILE_ID,
                "Alias": alias,
                "CommunityNickname": community_nickname,
                "CompanyName": COMPANY_NAME,
                "TimeZoneSidKey": TIME_ZONE,
                "LocaleSidKey": LOCALE,
                "EmailEncodingKey": EMAIL_ENCODING,
                "LanguageLocaleKey": LANGUAGE,
                "IsActive": "false",
                "AQP_Iniziali_Operatore__c": AQP_INIZIALI_OPERATORE,
            }
        )
    return users


def sync_insert_users(
    credentials: Dict[str, str],
    user_rows: List[Dict[str, str]],
    source_by_row: Dict[str, SourceRow],
    source_headers: List[str],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    for row in user_rows:
        record_id, error = create_record(
            credentials,
            "User",
            {
                "FirstName": row["FirstName"],
                "LastName": row["LastName"],
                "Email": row["Email"],
                "Username": row["Username"],
                "ContactId": row["ContactId"],
                "ProfileId": row["ProfileId"],
                "Alias": row["Alias"],
                "CommunityNickname": row["CommunityNickname"],
                "CompanyName": row["CompanyName"],
                "TimeZoneSidKey": row["TimeZoneSidKey"],
                "LocaleSidKey": row["LocaleSidKey"],
                "EmailEncodingKey": row["EmailEncodingKey"],
                "LanguageLocaleKey": row["LanguageLocaleKey"],
                "IsActive": IS_ACTIVE,
                "AQP_Iniziali_Operatore__c": row["AQP_Iniziali_Operatore__c"],
            },
        )
        created.append(
            {
                "ROW_INDEX": row["ROW_INDEX"],
                "Email": row["Email"],
                "Username": row["Username"],
                "Alias": row["Alias"],
                "__Status": "Succeeded" if record_id else "Failed",
                "__Id": record_id,
                "__Action": "Inserted" if record_id else "Failed",
                "__Errors": error,
            }
        )
        if not record_id:
            rejects.append(build_reject_row(source_headers, source_by_row[row["ROW_INDEX"]], "INSERT_FAILED", error))
    return created, rejects


def parse_user_bulk_results(
    result: Dict[str, str],
    source_headers: List[str],
    source_by_username: Dict[str, SourceRow],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    for row in parse_csv_text(result["successfulResults"]):
        created.append({
            "Email": row.get("Email", ""),
            "Username": row.get("Username", ""),
            "Alias": row.get("Alias", ""),
            "__Status": "Succeeded",
            "__Id": row.get("sf__Id", ""),
            "__Action": "Inserted",
            "__Errors": "",
        })
    for row in parse_csv_text(result["failedResults"]) + parse_csv_text(result["unprocessedRecords"]):
        created.append({
            "Email": row.get("Email", ""),
            "Username": row.get("Username", ""),
            "Alias": row.get("Alias", ""),
            "__Status": "Failed",
            "__Id": "",
            "__Action": "Failed",
            "__Errors": row.get("sf__Error", ""),
        })
        source_row = source_by_username.get(row.get("Username", ""))
        if source_row:
            rejects.append(build_reject_row(source_headers, source_row, "INSERT_FAILED", row.get("sf__Error", "")))
    return created, rejects


def write_user_outputs(
    source_headers: List[str],
    created_users: List[Dict[str, str]],
    rejects_users: List[Dict[str, str]],
) -> None:
    write_csv(CREATED_USERS_FILE, CREATED_USERS_HEADERS, project_rows(created_users, CREATED_USERS_HEADERS))
    write_csv(REJECTS_USER_FILE, source_headers + REJECT_EXTRA_HEADERS, rejects_users)


def continue_phase3_user_bulk(
    credentials: Dict[str, str],
    source_headers: List[str],
    source_rows: List[SourceRow],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], bool]:
    progress = load_phase3_progress()
    if not progress or progress.get("status") == "completed":
        return [], [], False
    if not USER_INSERT_FILE.exists():
        print("  WARNING: Cannot continue User bulk run - 3_user_insert.csv not found")
        return [], [], False

    user_rows = parse_csv_text(USER_INSERT_FILE.read_text(encoding="utf-8"), ";")
    sync_count = int(progress.get("syncCount", TEST_LIMIT))
    next_bulk_offset = int(progress.get("nextBulkOffset", 0))
    bulk_rows = user_rows[sync_count:]
    total_bulk_rows = len(bulk_rows)
    if next_bulk_offset >= total_bulk_rows:
        progress["status"] = "completed"
        progress["pendingJobId"] = ""
        progress["pendingChunkSize"] = 0
        save_phase3_progress(progress)
        return [], [], False

    created_users = parse_csv_text(CREATED_USERS_FILE.read_text(encoding="utf-8"), ";") if CREATED_USERS_FILE.exists() else []
    rejects_users = parse_csv_text(REJECTS_USER_FILE.read_text(encoding="utf-8"), ";") if REJECTS_USER_FILE.exists() else []
    source_by_row = build_source_by_row(source_rows)
    source_by_username = {
        row["Username"]: source_by_row[row["ROW_INDEX"]]
        for row in user_rows
        if row.get("ROW_INDEX") in source_by_row and row.get("Username")
    }

    remaining_rows = bulk_rows[next_bulk_offset:]
    total_chunks = (total_bulk_rows + USER_BULK_CHUNK_SIZE - 1) // USER_BULK_CHUNK_SIZE if total_bulk_rows else 0
    for relative_start in range(0, len(remaining_rows), USER_BULK_CHUNK_SIZE):
        absolute_offset = next_bulk_offset + relative_start
        chunk_num = absolute_offset // USER_BULK_CHUNK_SIZE + 1
        chunk = remaining_rows[relative_start : relative_start + USER_BULK_CHUNK_SIZE]
        start_row = absolute_offset + 1
        end_row = absolute_offset + len(chunk)
        log(f"Bulk chunk {chunk_num}/{total_chunks} (User) - rows {start_row}-{end_row}, {len(chunk)} records")
        print(f"  Bulk chunk {chunk_num}/{total_chunks} — {len(chunk)} records")
        chunk_path = OUTPUT_DIR / f"_bulk_user_chunk_{chunk_num}.csv"
        write_csv(chunk_path, USER_INSERT_HEADERS, chunk, delimiter=",")
        result = bulk_insert(
            credentials,
            "User",
            chunk_path,
            job_created_hook=lambda job_id, absolute_offset=absolute_offset, chunk_size=len(chunk): mark_phase3_pending_job(
                progress, job_id, absolute_offset, chunk_size
            ),
        )
        chunk_created, chunk_rejects = parse_user_bulk_results(result, source_headers, source_by_username)
        created_users.extend(chunk_created)
        rejects_users.extend(chunk_rejects)
        write_user_outputs(source_headers, created_users, rejects_users)
        progress["nextBulkOffset"] = absolute_offset + len(chunk)
        progress["pendingJobId"] = ""
        progress["pendingChunkSize"] = 0
        save_phase3_progress(progress)

    progress["status"] = "completed"
    progress["pendingJobId"] = ""
    progress["pendingChunkSize"] = 0
    save_phase3_progress(progress)
    return created_users, rejects_users, True


# ── Summary ────────────────────────────────────────────────────────────────────

def write_summary(
    total_rows: int,
    phase1_success: int, phase1_rejects: int,
    phase2_success: int, phase2_rejects: int,
    phase3_success: int, phase3_rejects: int,
) -> None:
    lines = [
        f"Totale righe sorgente: {total_rows}",
        f"Fase 1 Contact - Successi insert: {phase1_success}",
        f"Fase 1 Contact - Rejects: {phase1_rejects}",
        f"Fase 2 ACR - Successi insert: {phase2_success}",
        f"Fase 2 ACR - Rejects: {phase2_rejects}",
        f"Fase 3 User - Successi insert: {phase3_success}",
        f"Fase 3 User - Rejects: {phase3_rejects}",
    ]
    SUMMARY_FILE.write_text("\n".join(lines) + "\n", encoding="utf-8")


# ── File loaders ───────────────────────────────────────────────────────────────

def load_contact_map_from_created_contacts() -> Dict[str, str]:
    if not CREATED_CONTACTS_FILE.exists():
        raise RuntimeError(f"Missing file: {CREATED_CONTACTS_FILE}")
    rows = parse_csv_text(CREATED_CONTACTS_FILE.read_text(encoding="utf-8"), ";")
    return {row["Email"]: row["__Id"] for row in rows if row.get("Email") and row.get("__Id")}


def load_created_contacts_succeeded() -> List[Dict[str, str]]:
    if not CREATED_CONTACTS_FILE.exists():
        raise RuntimeError(f"Missing file: {CREATED_CONTACTS_FILE}")
    rows = parse_csv_text(CREATED_CONTACTS_FILE.read_text(encoding="utf-8"), ";")
    return filter_succeeded_rows(rows)


# ── Unified phase runners ─────────────────────────────────────────────────────

def run_phase1(
    credentials: Dict[str, str],
    source_headers: List[str],
    source_rows: List[SourceRow],
    account_map: Dict[str, str],
    account_cf_by_id: Dict[str, str],
    bp_status_map: Dict[str, str],
    *,
    bulk: bool = False,
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str], Dict[str, str]]:
    log(f"Phase 1 - preparing Contacts from {len(source_rows)} source rows")
    contact_rows, rejects_phase0 = prepare_contacts(source_headers, source_rows, account_map, account_cf_by_id, bp_status_map)
    log(f"Phase 1 - prepared {len(contact_rows)} Contacts, phase0 rejects={len(rejects_phase0)}")
    write_csv(CONTACT_INSERT_FILE, CONTACT_AUDIT_HEADERS, project_rows(contact_rows, CONTACT_AUDIT_HEADERS))
    source_by_row = build_source_by_row(source_rows)

    if bulk:
        sync_rows = contact_rows[:TEST_LIMIT]
        remaining = contact_rows[TEST_LIMIT:]
    else:
        sync_rows = contact_rows
        remaining = []

    log(f"Phase 1 - sync insert Contacts: {len(sync_rows)}")
    created_sync, rejects_sync, cmap_email, cmap_cf = sync_insert_contacts(credentials, sync_rows, source_by_row, source_headers)
    log(f"Phase 1 - sync Contacts done: created={sum(1 for row in created_sync if row['__Status'] == 'Succeeded')}, failed={len(rejects_sync)}")

    created_bulk: List[Dict[str, str]] = []
    rejects_bulk: List[Dict[str, str]] = []
    cmap_email_bulk: Dict[str, str] = {}
    cmap_cf_bulk: Dict[str, str] = {}

    if remaining:
        prepared_by_email = {row["Email"]: row for row in contact_rows if row.get("Email")}
        for result in bulk_insert_chunked(credentials, "Contact", project_rows(remaining, CONTACT_INSERT_HEADERS), CONTACT_INSERT_HEADERS):
            c, r, ce, cc = merge_contact_bulk_results(
                source_headers, source_by_row, prepared_by_email,
                parse_csv_text(result["successfulResults"]),
                parse_csv_text(result["failedResults"]),
                parse_csv_text(result["unprocessedRecords"]),
            )
            created_bulk.extend(c)
            rejects_bulk.extend(r)
            cmap_email_bulk.update(ce)
            cmap_cf_bulk.update(cc)

    all_created = created_sync + created_bulk
    created_success = filter_succeeded_rows(all_created)
    all_rejects = rejects_phase0 + rejects_sync + rejects_bulk
    contact_map = {**cmap_email, **cmap_email_bulk}
    contact_map_cf = {**cmap_cf, **cmap_cf_bulk}

    write_csv(CREATED_CONTACTS_FILE, CREATED_CONTACTS_HEADERS, project_rows(created_success, CREATED_CONTACTS_HEADERS))
    write_csv(CONTACT_RESULTS_FILE, CREATED_CONTACTS_HEADERS, project_rows(all_created, CREATED_CONTACTS_HEADERS))
    write_csv(REJECTS_CONTACT_FILE, source_headers + REJECT_EXTRA_HEADERS, all_rejects)

    log(f"Phase 1 - Contact prepared: {len(contact_rows)}")
    log(f"Phase 1 - Contact rejects: {len(all_rejects)}")
    return contact_rows, all_rejects, contact_map, contact_map_cf


def run_phase2(
    credentials: Dict[str, str],
    source_headers: List[str],
    source_rows: List[SourceRow],
    *,
    bulk: bool = False,
    limit: int | None = None,
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    source_by_row = build_source_by_row(source_rows)
    acr_rows = prepare_acr(load_created_contacts_succeeded())
    if limit is not None:
        acr_rows = acr_rows[:limit]

    log(f"Phase 2 - preparing ACR from {len(acr_rows)} created Contacts")
    write_csv(ACR_INSERT_FILE, ACR_INSERT_HEADERS, project_rows(acr_rows, ACR_INSERT_HEADERS))

    if bulk:
        sync_rows = acr_rows[:TEST_LIMIT]
        remaining = acr_rows[TEST_LIMIT:]
    else:
        sync_rows = acr_rows
        remaining = []

    log(f"Phase 2 - sync insert ACR: {len(sync_rows)}")
    rejects_sync = sync_insert_acr(credentials, sync_rows, source_by_row, source_headers)
    rejects_bulk: List[Dict[str, str]] = []

    if remaining:
        source_by_contact = {row["ContactId"]: source_by_row[row["ROW_INDEX"]] for row in remaining if row["ROW_INDEX"] in source_by_row}
        for result in bulk_insert_chunked(credentials, "AccountContactRelation", project_rows(remaining, ACR_INSERT_HEADERS), ACR_INSERT_HEADERS):
            for row in parse_csv_text(result["failedResults"]) + parse_csv_text(result["unprocessedRecords"]):
                source_row = source_by_contact.get(row.get("ContactId", ""))
                if source_row and "This contact already has a relationship with this account" not in row.get("sf__Error", ""):
                    rejects_bulk.append(build_reject_row(source_headers, source_row, "INSERT_FAILED", row.get("sf__Error", "")))

    all_rejects = rejects_sync + rejects_bulk
    write_csv(REJECTS_ACR_FILE, source_headers + REJECT_EXTRA_HEADERS, all_rejects)

    log(f"Phase 2 - ACR prepared: {len(acr_rows)}")
    log(f"Phase 2 - ACR rejects: {len(all_rejects)}")
    return acr_rows, all_rejects


def run_phase3(
    credentials: Dict[str, str],
    source_headers: List[str],
    source_rows: List[SourceRow],
    *,
    bulk: bool = False,
    limit: int | None = None,
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], List[Dict[str, str]]]:
    source_by_row = build_source_by_row(source_rows)
    community_nickname_start = get_next_community_nickname_index(credentials)
    user_rows = prepare_users(load_created_contacts_succeeded(), community_nickname_start)
    if limit is not None:
        user_rows = user_rows[:limit]

    log(f"Phase 3 - preparing Users from {len(user_rows)} created Contacts")
    write_csv(USER_INSERT_FILE, USER_AUDIT_HEADERS, project_rows(user_rows, USER_AUDIT_HEADERS))
    source_by_username = {row["Username"]: source_by_row[row["ROW_INDEX"]] for row in user_rows if row["ROW_INDEX"] in source_by_row}

    if bulk:
        sync_rows = user_rows[:TEST_LIMIT]
        remaining = user_rows[TEST_LIMIT:]
    else:
        sync_rows = user_rows
        remaining = []

    log(f"Phase 3 - sync insert Users: {len(sync_rows)}")
    created_sync, rejects_sync = sync_insert_users(credentials, sync_rows, source_by_row, source_headers)
    log(f"Phase 3 - sync Users done: created={sum(1 for row in created_sync if row['__Status'] == 'Succeeded')}, failed={len(rejects_sync)}")
    created_users = list(created_sync)
    rejects_users = list(rejects_sync)
    write_user_outputs(source_headers, created_users, rejects_users)

    if remaining:
        progress = {
            "status": "running",
            "syncCount": len(sync_rows),
            "nextBulkOffset": 0,
            "pendingJobId": "",
            "pendingChunkSize": 0,
            "totalUserRows": len(user_rows),
            "bulkChunkSize": USER_BULK_CHUNK_SIZE,
        }
        save_phase3_progress(progress)
        created_users, rejects_users, _ = continue_phase3_user_bulk(credentials, source_headers, source_rows)
        if not created_users and not rejects_users:
            created_users = list(created_sync)
            rejects_users = list(rejects_sync)
    else:
        clear_phase3_progress()

    log(f"Phase 3 - User prepared: {len(user_rows)}")
    log(f"Phase 3 - User rejects: {len(rejects_users)}")
    return user_rows, created_users, rejects_users


# ── Resume poll ────────────────────────────────────────────────────────────────

def _reconstruct_contact_outputs(
    result: Dict[str, str],
    source_headers: List[str],
    source_rows: List[SourceRow],
    contact_rows: List[Dict[str, str]],
) -> None:
    source_by_row = build_source_by_row(source_rows)
    prepared_by_email = {row["Email"]: row for row in contact_rows if row.get("Email")}
    created, rejects, _, _ = merge_contact_bulk_results(
        source_headers, source_by_row, prepared_by_email,
        parse_csv_text(result["successfulResults"]),
        parse_csv_text(result["failedResults"]),
        parse_csv_text(result["unprocessedRecords"]),
    )
    # Append to existing created_contacts.csv if present
    existing_success: List[Dict[str, str]] = []
    if CREATED_CONTACTS_FILE.exists():
        existing_success = filter_succeeded_rows(parse_csv_text(CREATED_CONTACTS_FILE.read_text(encoding="utf-8"), ";"))
    all_created = existing_success + filter_succeeded_rows(created)
    write_csv(CREATED_CONTACTS_FILE, CREATED_CONTACTS_HEADERS, project_rows(all_created, CREATED_CONTACTS_HEADERS))
    existing_results: List[Dict[str, str]] = []
    if CONTACT_RESULTS_FILE.exists():
        existing_results = parse_csv_text(CONTACT_RESULTS_FILE.read_text(encoding="utf-8"), ";")
    write_csv(CONTACT_RESULTS_FILE, CREATED_CONTACTS_HEADERS, project_rows(existing_results + created, CREATED_CONTACTS_HEADERS))
    # Append to existing rejects if present
    existing_rejects: List[Dict[str, str]] = []
    if REJECTS_CONTACT_FILE.exists():
        existing_rejects = parse_csv_text(REJECTS_CONTACT_FILE.read_text(encoding="utf-8"), ";")
    write_csv(REJECTS_CONTACT_FILE, source_headers + REJECT_EXTRA_HEADERS, existing_rejects + rejects)
    print(f"  Reconstructed Contact outputs: {len(filter_succeeded_rows(created))} created rows, {len(rejects)} rejects")


def _reconstruct_user_outputs(
    result: Dict[str, str],
    source_headers: List[str],
    source_rows: List[SourceRow],
    user_rows: List[Dict[str, str]],
) -> None:
    source_by_row = build_source_by_row(source_rows)
    source_by_username = {
        row["Username"]: source_by_row.get(row["ROW_INDEX"])
        for row in user_rows
        if row.get("ROW_INDEX") in source_by_row and row.get("Username")
    }
    created, rejects = parse_user_bulk_results(result, source_headers, source_by_username)
    # Append to existing files
    existing: List[Dict[str, str]] = []
    if CREATED_USERS_FILE.exists():
        existing = parse_csv_text(CREATED_USERS_FILE.read_text(encoding="utf-8"), ";")
    combined_created = existing + created
    existing_rejects: List[Dict[str, str]] = []
    if REJECTS_USER_FILE.exists():
        existing_rejects = parse_csv_text(REJECTS_USER_FILE.read_text(encoding="utf-8"), ";")
    write_user_outputs(source_headers, combined_created, existing_rejects + rejects)
    print(f"  Reconstructed User outputs: {len(created)} created rows, {len(rejects)} rejects")


def run_resume_poll(
    credentials: Dict[str, str],
    job_id: str,
    source_headers: List[str] | None = None,
    source_rows: List[SourceRow] | None = None,
) -> None:
    info: Dict[str, str] = {}
    if LAST_BULK_JOB_FILE.exists():
        try:
            info = json.loads(LAST_BULK_JOB_FILE.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            pass

    sobject = info.get("sobject", "")
    print(f"Polling job {job_id}...")
    if sobject:
        print(f"  Object: {sobject}")

    # Poll with no timeout — this is an explicit user action
    result = poll_bulk_job(credentials, job_id, timeout=0)

    successful = parse_csv_text(result["successfulResults"])
    failed = parse_csv_text(result["failedResults"])
    unprocessed = parse_csv_text(result["unprocessedRecords"])

    print(f"Job {job_id} results:")
    print(f"  Successful: {len(successful)}")
    print(f"  Failed: {len(failed)}")
    print(f"  Unprocessed: {len(unprocessed)}")

    # Always save raw results
    results_dir = OUTPUT_DIR / f"_job_{job_id}"
    results_dir.mkdir(parents=True, exist_ok=True)
    if result["successfulResults"].strip():
        (results_dir / "successful.csv").write_text(result["successfulResults"], encoding="utf-8")
    if result["failedResults"].strip():
        (results_dir / "failed.csv").write_text(result["failedResults"], encoding="utf-8")
    if result["unprocessedRecords"].strip():
        (results_dir / "unprocessed.csv").write_text(result["unprocessedRecords"], encoding="utf-8")
    print(f"  Raw results saved to: {results_dir}")

    # Guard against double integration
    already_integrated = job_id in _load_integrated_jobs()
    if already_integrated:
        print(f"  Job {job_id} already integrated into output files. Skipping reconstruction.")
        print(f"  To force re-integration, remove {job_id} from {INTEGRATED_JOBS_FILE}")

    # Reconstruct phase outputs if we have source context
    if source_headers and source_rows and sobject:
        if sobject == "Contact":
            if already_integrated:
                return
            if CONTACT_INSERT_FILE.exists():
                contact_rows_from_file = parse_csv_text(CONTACT_INSERT_FILE.read_text(encoding="utf-8"), ";")
                if contact_rows_from_file:
                    _reconstruct_contact_outputs(result, source_headers, source_rows, contact_rows_from_file)
                    _mark_job_integrated(job_id)
                    return
            print("  WARNING: Cannot reconstruct Contact outputs — 1_contact_insert.csv not found")
        elif sobject == "User":
            if already_integrated:
                if complete_phase3_pending_job(job_id):
                    print("  User chunk integrated. Continuing with remaining User chunks...")
                _, _, continued = continue_phase3_user_bulk(credentials, source_headers, source_rows)
                return
            elif USER_INSERT_FILE.exists():
                user_rows_from_file = parse_csv_text(USER_INSERT_FILE.read_text(encoding="utf-8"), ";")
                if user_rows_from_file:
                    _reconstruct_user_outputs(result, source_headers, source_rows, user_rows_from_file)
                    _mark_job_integrated(job_id)
                if complete_phase3_pending_job(job_id):
                    print("  User chunk integrated. Continuing with remaining User chunks...")
                _, _, continued = continue_phase3_user_bulk(credentials, source_headers, source_rows)
                return
            else:
                print("  WARNING: Cannot reconstruct User outputs - 3_user_insert.csv not found")
                return
            if USER_INSERT_FILE.exists():
                user_rows_from_file = parse_csv_text(USER_INSERT_FILE.read_text(encoding="utf-8"), ";")
                if user_rows_from_file:
                    _reconstruct_user_outputs(result, source_headers, source_rows, user_rows_from_file)
                    _mark_job_integrated(job_id)
                    return
            print("  WARNING: Cannot reconstruct User outputs — 3_user_insert.csv not found")
        elif sobject == "AccountContactRelation":
            _mark_job_integrated(job_id)
            print("  ACR results collected. Rejects for ACR are reconstructed only in normal flow.")
        else:
            print(f"  Unknown sobject '{sobject}' — raw results only.")
    elif not source_headers:
        print("  No source file context — raw results only. Re-run with --input to reconstruct outputs.")


# ── Main ───────────────────────────────────────────────────────────────────────

def run() -> None:
    args = parse_args()
    configure_auth_mode(args.auth_mode)
    ensure_dirs()

    if args.phase == "resume-poll":
        credentials = get_org_credentials(args.target_org)
        job_id = args.job_id
        if not job_id and LAST_BULK_JOB_FILE.exists():
            job_id = json.loads(LAST_BULK_JOB_FILE.read_text(encoding="utf-8")).get("jobId")
        if not job_id:
            raise RuntimeError("No --job-id provided and no saved job info found")
        # Load source for output reconstruction if available
        input_path = Path(args.input).resolve()
        src_headers: List[str] | None = None
        src_rows: List[SourceRow] | None = None
        if input_path.exists():
            src_headers, src_rows = read_csv_rows(input_path)
        run_resume_poll(credentials, job_id, src_headers, src_rows)
        return

    source_headers, source_rows = read_csv_rows(Path(args.input).resolve())

    if args.phase == "phase3-only":
        credentials = get_org_credentials(args.target_org)
        user_rows, created_users, rejects_user = run_phase3(credentials, source_headers, source_rows, bulk=True)
        created_contacts = load_created_contacts_succeeded()
        write_summary(
            len(source_rows),
            len(created_contacts),
            0,
            0,
            0,
            sum(1 for row in created_users if row["__Status"] == "Succeeded"),
            len(rejects_user),
        )
        print(f"Input rows: {len(source_rows)}")
        print(f"Phase 3 only - Users prepared: {len(user_rows)}")
        print(f"Phase 3 only - User rejects: {len(rejects_user)}")
        return

    lookup_rows = source_rows[: args.limit] if args.phase == "phase1-test" else source_rows
    account_map, account_cf_by_id, bp_status_map = phase0_account_lookup(args.target_org, lookup_rows)

    if args.phase == "phase0":
        return

    credentials = get_org_credentials(args.target_org)

    if args.phase == "phase1-test":
        limited_rows = source_rows[: args.limit]
        _, rejects, _, _ = run_phase1(credentials, source_headers, limited_rows, account_map, account_cf_by_id, bp_status_map, bulk=False)
        created = parse_csv_text(CREATED_CONTACTS_FILE.read_text(encoding="utf-8"), ";")
        successes = sum(1 for r in created if r.get("__Status") == "Succeeded")
        write_summary(len(limited_rows), successes, len(rejects), 0, 0, 0, 0)
        print(f"Input rows: {len(limited_rows)}")
        return

    if args.phase == "phase2-test":
        run_phase2(credentials, source_headers, source_rows, bulk=False, limit=args.limit)
        return

    if args.phase == "phase3-test":
        run_phase3(credentials, source_headers, source_rows, bulk=False, limit=args.limit)
        return

    if args.phase == "resume-phase23":
        _, rejects_contact = prepare_contacts(source_headers, source_rows, account_map, account_cf_by_id, bp_status_map)
        contact_map = load_contact_map_from_created_contacts()
        acr_rows, rejects_acr = run_phase2(credentials, source_headers, source_rows, bulk=True)
        user_rows, created_users, rejects_user = run_phase3(credentials, source_headers, source_rows, bulk=True)
        write_summary(
            len(source_rows), len(contact_map), len(rejects_contact),
            len(acr_rows) - len(rejects_acr), len(rejects_acr),
            sum(1 for r in created_users if r.get("__Status") == "Succeeded"), len(rejects_user),
        )
        print(f"Input rows: {len(source_rows)}")
        print(f"Resume mode - Contacts already loaded: {len(contact_map)}")
        return

    # ── phase "all" ──
    _, rejects_contact, _, _ = run_phase1(credentials, source_headers, source_rows, account_map, account_cf_by_id, bp_status_map, bulk=True)
    acr_rows, rejects_acr = run_phase2(credentials, source_headers, source_rows, bulk=True)
    _, created_users, rejects_user = run_phase3(credentials, source_headers, source_rows, bulk=True)
    created_contacts = parse_csv_text(CREATED_CONTACTS_FILE.read_text(encoding="utf-8"), ";")
    write_summary(
        len(source_rows),
        sum(1 for r in created_contacts if r.get("__Status") == "Succeeded"), len(rejects_contact),
        len(acr_rows) - len(rejects_acr), len(rejects_acr),
        sum(1 for r in created_users if r.get("__Status") == "Succeeded"), len(rejects_user),
    )
    print(f"Input rows: {len(source_rows)}")


if __name__ == "__main__":
    run()
