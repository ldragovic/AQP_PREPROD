from __future__ import annotations

import argparse
import csv
import json
import subprocess
import time
import urllib.error
import urllib.request
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Tuple


BASE_DIR = Path(__file__).resolve().parent
INPUT_DIR = BASE_DIR / "input"
OUTPUT_DIR = BASE_DIR / "output"
REJECTS_DIR = BASE_DIR / "rejects"

CONTACT_INSERT_FILE = OUTPUT_DIR / "1_contact_insert.csv"
ACR_INSERT_FILE = OUTPUT_DIR / "2_acr_insert.csv"
USER_INSERT_FILE = OUTPUT_DIR / "3_user_insert.csv"
CREATED_CONTACTS_FILE = OUTPUT_DIR / "created_contacts.csv"
CREATED_USERS_FILE = OUTPUT_DIR / "created_users.csv"
SUMMARY_FILE = OUTPUT_DIR / "riepilogo.txt"
REJECTS_CONTACT_FILE = REJECTS_DIR / "rejects_contact.csv"
REJECTS_ACR_FILE = REJECTS_DIR / "rejects_acr.csv"
REJECTS_USER_FILE = REJECTS_DIR / "rejects_user.csv"

PROFILE_ID = "00e9Q000007RKwHQAW"
USERNAME_SUFFIX = ".pcaqp"
COMMUNITY_NICKNAME_SUFFIX = ".MyAQP"
COMPANY_NAME = "AQP"
TIME_ZONE = "Europe/Rome"
LOCALE = "it_IT"
EMAIL_ENCODING = "UTF-8"
LANGUAGE = "it"
IS_ACTIVE = False
AQP_INIZIALI_OPERATORE = "Migrato da AQPFacile"
CONTACT_RECORD_TYPE_ID = "0129Q00000BOYQTQA5"
ACR_ROLE = "Titolare del contratto domestico"
TEST_LIMIT = 5
POLL_SECONDS = 5
POLL_TIMEOUT_SECONDS = 900


@dataclass
class SourceRow:
    row_index: int
    data: Dict[str, str]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Migratore Community Privati")
    parser.add_argument("--input", default=str(INPUT_DIR / "Privati_refactoredCSV_test.csv"))
    parser.add_argument("--target-org", default="l.dragovic@aqp.it.preprod")
    parser.add_argument(
        "--phase",
        choices=["phase0", "phase1-test", "phase2-test", "phase3-test", "all", "resume-phase23"],
        default="phase1-test",
    )
    parser.add_argument("--limit", type=int, default=TEST_LIMIT)
    return parser.parse_args()


def ensure_dirs() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    REJECTS_DIR.mkdir(parents=True, exist_ok=True)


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


def write_bulk_source(file_path: Path, rows: List[Dict[str, str]], headers: List[str]) -> None:
    with file_path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=headers, delimiter=",")
        writer.writeheader()
        for row in rows:
            writer.writerow({header: row.get(header, "") for header in headers})


def parse_csv_text(text: str, delimiter: str = ",") -> List[Dict[str, str]]:
    if not text.strip():
        return []
    reader = csv.DictReader(text.splitlines(), delimiter=delimiter)
    return [{key: (value or "") for key, value in row.items()} for row in reader]


def get_value(row: SourceRow, *names: str) -> str:
    for name in names:
        if name in row.data:
            return row.data[name]
    return ""


def build_alias(first_name: str, last_name: str, row_index: int) -> str:
    alias_base = f"{(first_name[:1])}{last_name}".replace(" ", "").replace("'", "").lower()
    suffix = str(row_index - 1).zfill(5)
    return f"{alias_base[:3]}{suffix}"[:8]


def build_reject_row(source_headers: List[str], source_row: SourceRow, motivo: str, dettaglio: str = "") -> Dict[str, str]:
    reject = {header: source_row.data.get(header, "") for header in source_headers}
    reject["MOTIVO_ERRORE"] = motivo
    reject["DETTAGLIO_ERRORE"] = dettaglio
    return reject


def build_source_by_row(source_rows: List[SourceRow]) -> Dict[str, SourceRow]:
    return {str(row.row_index): row for row in source_rows}


def sf_json(args: List[str]) -> Dict[str, object]:
    command = subprocess.list2cmdline(["sf", *args, "--json"])
    result = subprocess.run(command, capture_output=True, text=True, check=False, shell=True)
    if result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "sf CLI command failed")
    return json.loads(result.stdout)


def get_org_credentials(target_org: str) -> Dict[str, str]:
    result = sf_json(["org", "display", "--target-org", target_org]).get("result", {})
    return {
        "accessToken": result["accessToken"],
        "instanceUrl": result["instanceUrl"],
        "apiVersion": result["apiVersion"],
    }


def rest_request(
    credentials: Dict[str, str],
    method: str,
    request_path: str,
    body: bytes | None = None,
    content_type: str = "application/json",
    accept: str = "application/json",
) -> str:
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
        raise RuntimeError(detail or f"HTTP {error.code} on {request_path}") from error


def rest_json(credentials: Dict[str, str], method: str, request_path: str, payload: Dict[str, object] | None = None) -> Dict[str, object]:
    body = json.dumps(payload).encode("utf-8") if payload is not None else None
    text = rest_request(credentials, method, request_path, body=body)
    return json.loads(text) if text else {}


def rest_csv(credentials: Dict[str, str], request_path: str) -> str:
    return rest_request(credentials, "GET", request_path, body=None, content_type="", accept="text/csv")


def bulk_insert(credentials: Dict[str, str], sobject: str, csv_path: Path) -> Dict[str, str]:
    job = rest_json(
        credentials,
        "POST",
        f"/services/data/v{credentials['apiVersion']}/jobs/ingest",
        {"object": sobject, "operation": "insert", "lineEnding": "LF", "columnDelimiter": "COMMA"},
    )
    job_id = job["id"]
    csv_body = csv_path.read_text(encoding="utf-8").encode("utf-8")
    rest_request(
        credentials,
        "PUT",
        f"/services/data/v{credentials['apiVersion']}/jobs/ingest/{job_id}/batches",
        body=csv_body,
        content_type="text/csv",
        accept="application/json",
    )
    rest_json(
        credentials,
        "PATCH",
        f"/services/data/v{credentials['apiVersion']}/jobs/ingest/{job_id}",
        {"state": "UploadComplete"},
    )
    started = time.time()
    while True:
        status = rest_json(credentials, "GET", f"/services/data/v{credentials['apiVersion']}/jobs/ingest/{job_id}")
        state = status.get("state", "")
        if state == "JobComplete":
            return {
                "jobId": job_id,
                "successfulResults": rest_csv(credentials, f"/services/data/v{credentials['apiVersion']}/jobs/ingest/{job_id}/successfulResults"),
                "failedResults": rest_csv(credentials, f"/services/data/v{credentials['apiVersion']}/jobs/ingest/{job_id}/failedResults"),
                "unprocessedRecords": rest_csv(credentials, f"/services/data/v{credentials['apiVersion']}/jobs/ingest/{job_id}/unprocessedrecords"),
            }
        if state in {"Failed", "Aborted"}:
            raise RuntimeError(f"Bulk job {job_id} ended with state {state}")
        if time.time() - started > POLL_TIMEOUT_SECONDS:
            raise RuntimeError(f"Bulk job {job_id} timed out")
        time.sleep(POLL_SECONDS)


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


def phase0_account_lookup(target_org: str, source_rows: List[SourceRow]) -> Dict[str, str]:
    bp_values = sorted({get_value(row, "ACCOUNTID", "ACCOUNID") for row in source_rows if get_value(row, "ACCOUNTID", "ACCOUNID")})
    account_map: Dict[str, str] = {}
    records_found = 0
    for start in range(0, len(bp_values), 200):
        chunk = bp_values[start : start + 200]
        escaped_chunk = [value.replace("'", "\\'") for value in chunk]
        quoted = ",".join(f"'{value}'" for value in escaped_chunk)
        query = (
            "SELECT Id, AQP_Business_Partner__c "
            "FROM Account "
            "WHERE Account_RecordType_DevName__c = 'AQP_Privato' "
            "AND (AQP_Codice_Fiscale__c != null OR AQP_Partita_IVA__c != null) "
            f"AND AQP_Business_Partner__c IN ({quoted})"
        )
        response = sf_json(["data", "query", "--target-org", target_org, "--query", query])
        records = response.get("result", {}).get("records", [])
        records_found += len(records)
        for record in records:
            bp = (record.get("AQP_Business_Partner__c") or "").strip()
            if bp:
                account_map[bp] = (record.get("Id") or "").strip()
    print(f"Phase 0 - Source BP keys: {len(bp_values)}")
    print(f"Phase 0 - Accounts found: {records_found}")
    print(f"Phase 0 - Account map entries: {len(account_map)}")
    return account_map


def prepare_contacts(source_headers: List[str], source_rows: List[SourceRow], account_map: Dict[str, str]) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    contacts: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    for source_row in source_rows:
        account_lookup_key = get_value(source_row, "ACCOUNTID", "ACCOUNID")
        account_id = account_map.get(account_lookup_key)
        if not account_lookup_key or not account_id:
            rejects.append(build_reject_row(source_headers, source_row, "ACCOUNT_NOT_FOUND", f"ACCOUNTID={account_lookup_key}"))
            continue
        contacts.append(
            {
                "ROW_INDEX": str(source_row.row_index),
                "FirstName": get_value(source_row, "FirstName", "FIRSTNAME"),
                "LastName": get_value(source_row, "LastName", "LASTNAME"),
                "AQP_Codice_Fiscale__c": get_value(source_row, "AQP_Codice_Fiscale__c", "AQP_CODICE_FISCALE__C"),
                "AQP_CF_dell_account__c": get_value(source_row, "AQP_Codice_Fiscale__c", "AQP_CODICE_FISCALE__C"),
                "AccountId": account_id,
                "Email": get_value(source_row, "Email", "EMAIL"),
                "Phone": get_value(source_row, "MobilePhone", "MOBILEPHONE"),
                "MobilePhone": get_value(source_row, "MobilePhone", "MOBILEPHONE"),
                "RecordTypeId": CONTACT_RECORD_TYPE_ID,
            }
        )
    return contacts, rejects


def test_insert_contacts(credentials: Dict[str, str], contact_rows: List[Dict[str, str]], source_by_row: Dict[str, SourceRow], source_headers: List[str]) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    contact_map: Dict[str, str] = {}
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
                "Email": row["Email"],
                "__Status": "Succeeded" if record_id else "Failed",
                "__Id": record_id,
                "__Action": "Inserted" if record_id else "Failed",
                "__Errors": error,
            }
        )
        if record_id:
            contact_map[row["Email"]] = record_id
        else:
            rejects.append(build_reject_row(source_headers, source_by_row[row["ROW_INDEX"]], "INSERT_FAILED", error))
    return created, rejects, contact_map


def merge_contact_bulk_results(
    source_headers: List[str],
    source_by_email: Dict[str, SourceRow],
    successful_rows: List[Dict[str, str]],
    failed_rows: List[Dict[str, str]],
    unprocessed_rows: List[Dict[str, str]],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    contact_map: Dict[str, str] = {}
    for row in successful_rows:
        created.append(
            {
                "FirstName": row.get("FirstName", ""),
                "LastName": row.get("LastName", ""),
                "AQP_Codice_Fiscale__c": row.get("AQP_Codice_Fiscale__c", ""),
                "Email": row.get("Email", ""),
                "__Status": "Succeeded",
                "__Id": row.get("sf__Id", ""),
                "__Action": "Inserted",
                "__Errors": "",
            }
        )
        if row.get("Email") and row.get("sf__Id"):
            contact_map[row["Email"]] = row["sf__Id"]
    for row in failed_rows + unprocessed_rows:
        source_row = source_by_email.get(row.get("Email", ""))
        if source_row:
            rejects.append(build_reject_row(source_headers, source_row, "INSERT_FAILED", row.get("sf__Error", "")))
        created.append(
            {
                "FirstName": row.get("FirstName", ""),
                "LastName": row.get("LastName", ""),
                "AQP_Codice_Fiscale__c": row.get("AQP_Codice_Fiscale__c", ""),
                "Email": row.get("Email", ""),
                "__Status": "Failed",
                "__Id": "",
                "__Action": "Failed",
                "__Errors": row.get("sf__Error", ""),
            }
        )
    return created, rejects, contact_map


def prepare_acr(contact_rows: List[Dict[str, str]], contact_map: Dict[str, str]) -> List[Dict[str, str]]:
    acr_rows: List[Dict[str, str]] = []
    for row in contact_rows:
        contact_id = contact_map.get(row["Email"])
        if not contact_id:
            continue
        acr_rows.append(
            {
                "ROW_INDEX": row["ROW_INDEX"],
                "AccountId": row["AccountId"],
                "ContactId": contact_id,
                "AQP_As__c": ACR_ROLE,
            }
        )
    return acr_rows


def test_insert_acr(credentials: Dict[str, str], acr_rows: List[Dict[str, str]], source_by_row: Dict[str, SourceRow], source_headers: List[str]) -> List[Dict[str, str]]:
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


def prepare_users(source_headers: List[str], source_by_row: Dict[str, SourceRow], contact_rows: List[Dict[str, str]], contact_map: Dict[str, str]) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    users: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    for contact_row in contact_rows:
        source_row = source_by_row[contact_row["ROW_INDEX"]]
        email = contact_row["Email"]
        contact_id = contact_map.get(email)
        if not contact_id:
            rejects.append(build_reject_row(source_headers, source_row, "CONTACT_NOT_FOUND", f"EMAIL={email}"))
            continue
        first_name = contact_row["FirstName"]
        last_name = contact_row["LastName"]
        alias = build_alias(first_name, last_name, source_row.row_index)
        users.append(
            {
                "ROW_INDEX": str(source_row.row_index),
                "FirstName": first_name,
                "LastName": last_name,
                "Email": email,
                "Username": f"{email}{USERNAME_SUFFIX}",
                "ContactId": contact_id,
                "ProfileId": PROFILE_ID,
                "Alias": alias,
                "CommunityNickname": f"{alias}{COMMUNITY_NICKNAME_SUFFIX}",
                "CompanyName": COMPANY_NAME,
                "TimeZoneSidKey": TIME_ZONE,
                "LocaleSidKey": LOCALE,
                "EmailEncodingKey": EMAIL_ENCODING,
                "LanguageLocaleKey": LANGUAGE,
                "IsActive": "false",
                "AQP_Iniziali_Operatore__c": AQP_INIZIALI_OPERATORE,
            }
        )
    return users, rejects


def test_insert_users(credentials: Dict[str, str], user_rows: List[Dict[str, str]], source_by_row: Dict[str, SourceRow], source_headers: List[str]) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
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


def write_summary(total_rows: int, phase1_success: int, phase1_rejects: int, phase2_success: int, phase2_rejects: int, phase3_success: int, phase3_rejects: int) -> None:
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


def load_contact_map_from_created_contacts() -> Dict[str, str]:
    if not CREATED_CONTACTS_FILE.exists():
        raise RuntimeError(f"Missing file: {CREATED_CONTACTS_FILE}")
    rows = parse_csv_text(CREATED_CONTACTS_FILE.read_text(encoding="utf-8"), ";")
    contact_map: Dict[str, str] = {}
    for row in rows:
        if row.get("__Status") == "Succeeded" and row.get("Email") and row.get("__Id"):
            contact_map[row["Email"]] = row["__Id"]
    return contact_map


def load_contact_rows_from_insert_file() -> List[Dict[str, str]]:
    if not CONTACT_INSERT_FILE.exists():
        raise RuntimeError(f"Missing file: {CONTACT_INSERT_FILE}")
    return parse_csv_text(CONTACT_INSERT_FILE.read_text(encoding="utf-8"), ";")


def phase1_full(credentials: Dict[str, str], source_headers: List[str], source_rows: List[SourceRow], account_map: Dict[str, str]) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str]]:
    contact_rows, rejects_phase0 = prepare_contacts(source_headers, source_rows, account_map)
    write_csv(CONTACT_INSERT_FILE, ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c", "AccountId", "Email", "Phone", "MobilePhone", "RecordTypeId"], [{k: row[k] for k in ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c", "AccountId", "Email", "Phone", "MobilePhone", "RecordTypeId"]} for row in contact_rows])
    source_by_row = build_source_by_row(source_rows)
    source_by_email = {get_value(row, "Email", "EMAIL"): row for row in source_rows}

    created_test, rejects_test, contact_map_test = test_insert_contacts(credentials, contact_rows[:TEST_LIMIT], source_by_row, source_headers)
    created_bulk: List[Dict[str, str]] = []
    rejects_bulk: List[Dict[str, str]] = []
    contact_map_bulk: Dict[str, str] = {}
    remaining_rows = contact_rows[TEST_LIMIT:]
    bulk_source_path = OUTPUT_DIR / "_contacts_bulk_source.csv"
    write_bulk_source(bulk_source_path, remaining_rows, ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c", "AccountId", "Email", "Phone", "MobilePhone", "RecordTypeId"])
    if remaining_rows:
        bulk_result = bulk_insert(credentials, "Contact", bulk_source_path)
        created_bulk, rejects_bulk, contact_map_bulk = merge_contact_bulk_results(source_headers, source_by_email, parse_csv_text(bulk_result["successfulResults"]), parse_csv_text(bulk_result["failedResults"]), parse_csv_text(bulk_result["unprocessedRecords"]))

    created_contacts = created_test + created_bulk
    rejects_contact = rejects_phase0 + rejects_test + rejects_bulk
    contact_map = {**contact_map_test, **contact_map_bulk}
    write_csv(CREATED_CONTACTS_FILE, ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "Email", "__Status", "__Id", "__Action", "__Errors"], [{k: row.get(k, "") for k in ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "Email", "__Status", "__Id", "__Action", "__Errors"]} for row in created_contacts])
    write_csv(REJECTS_CONTACT_FILE, source_headers + ["MOTIVO_ERRORE", "DETTAGLIO_ERRORE"], rejects_contact)
    return contact_rows, rejects_contact, contact_map


def phase2_full(credentials: Dict[str, str], source_headers: List[str], source_rows: List[SourceRow], contact_rows: List[Dict[str, str]], contact_map: Dict[str, str]) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    acr_rows = prepare_acr(contact_rows, contact_map)
    write_csv(ACR_INSERT_FILE, ["AccountId", "ContactId", "AQP_As__c"], [{k: row[k] for k in ["AccountId", "ContactId", "AQP_As__c"]} for row in acr_rows])
    source_by_row = build_source_by_row(source_rows)
    source_by_contact = {row["ContactId"]: source_by_row[row["ROW_INDEX"]] for row in acr_rows if row["ROW_INDEX"] in source_by_row}
    rejects_test = test_insert_acr(credentials, acr_rows[:TEST_LIMIT], source_by_row, source_headers)
    rejects_bulk: List[Dict[str, str]] = []
    remaining_rows = acr_rows[TEST_LIMIT:]
    bulk_source_path = OUTPUT_DIR / "_acr_bulk_source.csv"
    write_bulk_source(bulk_source_path, remaining_rows, ["AccountId", "ContactId", "AQP_As__c"])
    if remaining_rows:
        bulk_result = bulk_insert(credentials, "AccountContactRelation", bulk_source_path)
        for row in parse_csv_text(bulk_result["failedResults"]) + parse_csv_text(bulk_result["unprocessedRecords"]):
            source_row = source_by_contact.get(row.get("ContactId", ""))
            if source_row and "This contact already has a relationship with this account" not in row.get("sf__Error", ""):
                rejects_bulk.append(build_reject_row(source_headers, source_row, "INSERT_FAILED", row.get("sf__Error", "")))
    rejects = rejects_test + rejects_bulk
    write_csv(REJECTS_ACR_FILE, source_headers + ["MOTIVO_ERRORE", "DETTAGLIO_ERRORE"], rejects)
    return acr_rows, rejects


def phase3_full(credentials: Dict[str, str], source_headers: List[str], source_rows: List[SourceRow], contact_rows: List[Dict[str, str]], contact_map: Dict[str, str]) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], List[Dict[str, str]]]:
    source_by_row = build_source_by_row(source_rows)
    user_rows, rejects_pre = prepare_users(source_headers, source_by_row, contact_rows, contact_map)
    write_csv(USER_INSERT_FILE, ["FirstName", "LastName", "Email", "Username", "ContactId", "ProfileId", "Alias", "CommunityNickname", "CompanyName", "TimeZoneSidKey", "LocaleSidKey", "EmailEncodingKey", "LanguageLocaleKey", "IsActive", "AQP_Iniziali_Operatore__c"], [{k: row[k] for k in ["FirstName", "LastName", "Email", "Username", "ContactId", "ProfileId", "Alias", "CommunityNickname", "CompanyName", "TimeZoneSidKey", "LocaleSidKey", "EmailEncodingKey", "LanguageLocaleKey", "IsActive", "AQP_Iniziali_Operatore__c"]} for row in user_rows])
    source_by_username = {row["Username"]: source_by_row[row["ROW_INDEX"]] for row in user_rows if row["ROW_INDEX"] in source_by_row}
    created_test, rejects_test = test_insert_users(credentials, user_rows[:TEST_LIMIT], source_by_row, source_headers)
    created_bulk: List[Dict[str, str]] = []
    rejects_bulk: List[Dict[str, str]] = []
    remaining_rows = user_rows[TEST_LIMIT:]
    bulk_source_path = OUTPUT_DIR / "_users_bulk_source.csv"
    write_bulk_source(bulk_source_path, remaining_rows, ["FirstName", "LastName", "Email", "Username", "ContactId", "ProfileId", "Alias", "CommunityNickname", "CompanyName", "TimeZoneSidKey", "LocaleSidKey", "EmailEncodingKey", "LanguageLocaleKey", "IsActive", "AQP_Iniziali_Operatore__c"])
    if remaining_rows:
        bulk_result = bulk_insert(credentials, "User", bulk_source_path)
        for row in parse_csv_text(bulk_result["successfulResults"]):
            created_bulk.append({"Email": row.get("Email", ""), "Username": row.get("Username", ""), "Alias": row.get("Alias", ""), "__Status": "Succeeded", "__Id": row.get("sf__Id", ""), "__Action": "Inserted", "__Errors": ""})
        for row in parse_csv_text(bulk_result["failedResults"]) + parse_csv_text(bulk_result["unprocessedRecords"]):
            created_bulk.append({"Email": row.get("Email", ""), "Username": row.get("Username", ""), "Alias": row.get("Alias", ""), "__Status": "Failed", "__Id": "", "__Action": "Failed", "__Errors": row.get("sf__Error", "")})
            source_row = source_by_username.get(row.get("Username", ""))
            if source_row:
                rejects_bulk.append(build_reject_row(source_headers, source_row, "INSERT_FAILED", row.get("sf__Error", "")))
    created_users = created_test + created_bulk
    rejects_users = rejects_pre + rejects_test + rejects_bulk
    write_csv(CREATED_USERS_FILE, ["Email", "Username", "Alias", "__Status", "__Id", "__Action", "__Errors"], [{k: row.get(k, "") for k in ["Email", "Username", "Alias", "__Status", "__Id", "__Action", "__Errors"]} for row in created_users])
    write_csv(REJECTS_USER_FILE, source_headers + ["MOTIVO_ERRORE", "DETTAGLIO_ERRORE"], rejects_users)
    return user_rows, created_users, rejects_users


def phase1_test_only(credentials: Dict[str, str], source_headers: List[str], source_rows: List[SourceRow], account_map: Dict[str, str]) -> None:
    contact_rows, rejects_phase0 = prepare_contacts(source_headers, source_rows, account_map)
    write_csv(CONTACT_INSERT_FILE, ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c", "AccountId", "Email", "Phone", "MobilePhone", "RecordTypeId"], [{k: row[k] for k in ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c", "AccountId", "Email", "Phone", "MobilePhone", "RecordTypeId"]} for row in contact_rows])
    created, rejects_insert, _ = test_insert_contacts(credentials, contact_rows, build_source_by_row(source_rows), source_headers)
    write_csv(CREATED_CONTACTS_FILE, ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "Email", "__Status", "__Id", "__Action", "__Errors"], [{k: row.get(k, "") for k in ["FirstName", "LastName", "AQP_Codice_Fiscale__c", "Email", "__Status", "__Id", "__Action", "__Errors"]} for row in created])
    rejects = rejects_phase0 + rejects_insert
    write_csv(REJECTS_CONTACT_FILE, source_headers + ["MOTIVO_ERRORE", "DETTAGLIO_ERRORE"], rejects)
    write_summary(len(source_rows), sum(1 for row in created if row["__Status"] == "Succeeded"), len(rejects), 0, 0, 0, 0)
    print("Dry run: no")
    print(f"Input rows: {len(source_rows)}")
    print(f"Phase 1 - Contact prepared: {len(contact_rows)}")
    print(f"Phase 1 - Contact rejects: {len(rejects)}")


def phase2_test_only(credentials: Dict[str, str], source_headers: List[str], source_rows: List[SourceRow], limit: int) -> None:
    source_by_row = build_source_by_row(source_rows)
    contact_rows = load_contact_rows_from_insert_file()
    contact_map = load_contact_map_from_created_contacts()
    acr_rows = prepare_acr(contact_rows, contact_map)[:limit]
    write_csv(ACR_INSERT_FILE, ["AccountId", "ContactId", "AQP_As__c"], [{k: row[k] for k in ["AccountId", "ContactId", "AQP_As__c"]} for row in acr_rows])
    rejects = test_insert_acr(credentials, acr_rows, source_by_row, source_headers)
    write_csv(REJECTS_ACR_FILE, source_headers + ["MOTIVO_ERRORE", "DETTAGLIO_ERRORE"], rejects)
    print("Dry run: no")
    print(f"Phase 2 - ACR prepared: {len(acr_rows)}")
    print(f"Phase 2 - ACR rejects: {len(rejects)}")


def phase3_test_only(credentials: Dict[str, str], source_headers: List[str], source_rows: List[SourceRow], limit: int) -> None:
    source_by_row = build_source_by_row(source_rows)
    contact_rows = load_contact_rows_from_insert_file()
    contact_map = load_contact_map_from_created_contacts()
    user_rows, rejects_pre = prepare_users(source_headers, source_by_row, contact_rows, contact_map)
    user_rows = user_rows[:limit]
    write_csv(USER_INSERT_FILE, ["FirstName", "LastName", "Email", "Username", "ContactId", "ProfileId", "Alias", "CommunityNickname", "CompanyName", "TimeZoneSidKey", "LocaleSidKey", "EmailEncodingKey", "LanguageLocaleKey", "IsActive", "AQP_Iniziali_Operatore__c"], [{k: row[k] for k in ["FirstName", "LastName", "Email", "Username", "ContactId", "ProfileId", "Alias", "CommunityNickname", "CompanyName", "TimeZoneSidKey", "LocaleSidKey", "EmailEncodingKey", "LanguageLocaleKey", "IsActive", "AQP_Iniziali_Operatore__c"]} for row in user_rows])
    created, rejects_insert = test_insert_users(credentials, user_rows, source_by_row, source_headers)
    rejects = rejects_pre + rejects_insert
    write_csv(CREATED_USERS_FILE, ["Email", "Username", "Alias", "__Status", "__Id", "__Action", "__Errors"], [{k: row.get(k, "") for k in ["Email", "Username", "Alias", "__Status", "__Id", "__Action", "__Errors"]} for row in created])
    write_csv(REJECTS_USER_FILE, source_headers + ["MOTIVO_ERRORE", "DETTAGLIO_ERRORE"], rejects)
    print("Dry run: no")
    print(f"Phase 3 - User prepared: {len(user_rows)}")
    print(f"Phase 3 - User rejects: {len(rejects)}")


def run() -> None:
    args = parse_args()
    ensure_dirs()
    source_headers, source_rows = read_csv_rows(Path(args.input).resolve())
    lookup_rows = source_rows[: args.limit] if args.phase == "phase1-test" else source_rows
    account_map = phase0_account_lookup(args.target_org, lookup_rows)
    if args.phase == "phase0":
        return
    credentials = get_org_credentials(args.target_org)
    if args.phase == "phase1-test":
        phase1_test_only(credentials, source_headers, source_rows[: args.limit], account_map)
        return
    if args.phase == "phase2-test":
        phase2_test_only(credentials, source_headers, source_rows, args.limit)
        return
    if args.phase == "phase3-test":
        phase3_test_only(credentials, source_headers, source_rows, args.limit)
        return
    if args.phase == "resume-phase23":
        contact_rows, rejects_contact = prepare_contacts(source_headers, source_rows, account_map)
        contact_map = load_contact_map_from_created_contacts()
        acr_rows, rejects_acr = phase2_full(credentials, source_headers, source_rows, contact_rows, contact_map)
        user_rows, created_users, rejects_user = phase3_full(credentials, source_headers, source_rows, contact_rows, contact_map)
        write_summary(len(source_rows), len(contact_map), len(rejects_contact), len(acr_rows) - len(rejects_acr), len(rejects_acr), sum(1 for row in created_users if row["__Status"] == "Succeeded"), len(rejects_user))
        print("Dry run: no")
        print(f"Input rows: {len(source_rows)}")
        print(f"Resume mode - Contacts already loaded: {len(contact_map)}")
        print(f"Phase 2 - ACR prepared: {len(acr_rows)}")
        print(f"Phase 2 - ACR rejects: {len(rejects_acr)}")
        print(f"Phase 3 - User prepared: {len(user_rows)}")
        print(f"Phase 3 - User rejects: {len(rejects_user)}")
        return

    contact_rows, rejects_contact, contact_map = phase1_full(credentials, source_headers, source_rows, account_map)
    acr_rows, rejects_acr = phase2_full(credentials, source_headers, source_rows, contact_rows, contact_map)
    user_rows, created_users, rejects_user = phase3_full(credentials, source_headers, source_rows, contact_rows, contact_map)
    created_contacts = parse_csv_text(CREATED_CONTACTS_FILE.read_text(encoding="utf-8"), ";")
    write_summary(len(source_rows), sum(1 for row in created_contacts if row["__Status"] == "Succeeded"), len(rejects_contact), len(acr_rows) - len(rejects_acr), len(rejects_acr), sum(1 for row in created_users if row["__Status"] == "Succeeded"), len(rejects_user))
    print("Dry run: no")
    print(f"Input rows: {len(source_rows)}")
    print(f"Phase 1 - Contact prepared: {len(contact_rows)}")
    print(f"Phase 1 - Contact rejects: {len(rejects_contact)}")
    print(f"Phase 2 - ACR prepared: {len(acr_rows)}")
    print(f"Phase 2 - ACR rejects: {len(rejects_acr)}")
    print(f"Phase 3 - User prepared: {len(user_rows)}")
    print(f"Phase 3 - User rejects: {len(rejects_user)}")


if __name__ == "__main__":
    run()
