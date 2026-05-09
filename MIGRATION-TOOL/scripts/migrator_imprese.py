from __future__ import annotations

import argparse
from typing import Dict, List, Tuple

import migrator as base


ACCOUNT_RECORD_TYPE_DEVNAME = "AQP_Impresa"
ACR_ROLE = "Rappresentante Legale"
DEFAULT_INPUT_FILE = base.INPUT_DIR / "Imprese_refactoredCSV_test.csv"

CONTACT_INSERT_HEADERS = [
    "FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_CF_dell_account__c",
    "AQP_Partita_IVA__c", "AccountId", "Email", "AQP_Key_WEB__c",
    "AQP_Nazionalita__c", "Phone", "MobilePhone", "RecordTypeId",
]
CONTACT_AUDIT_HEADERS = ["ROW_INDEX"] + CONTACT_INSERT_HEADERS

CREATED_CONTACTS_HEADERS = [
    "ROW_INDEX", "FirstName", "LastName", "AQP_Codice_Fiscale__c", "AQP_Partita_IVA__c",
    "AccountId", "Email", "AQP_Key_WEB__c", "__Status", "__Id", "__Action", "__Errors",
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Migratore Community Imprese")
    parser.add_argument("--input", default=str(DEFAULT_INPUT_FILE))
    parser.add_argument("--target-org", default="l.dragovic@aqp.it.preprod")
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
    parser.add_argument("--limit", type=int, default=base.TEST_LIMIT)
    parser.add_argument("--job-id", default=None, help="Bulk job ID for resume-poll")
    return parser.parse_args()


def phase0_account_lookup(target_org: str, source_rows: List[base.SourceRow]) -> Tuple[Dict[str, str], Dict[str, str], Dict[str, str]]:
    bp_values = sorted({base.get_value(row, "ACCOUNTID", "ACCOUNID") for row in source_rows if base.get_value(row, "ACCOUNTID", "ACCOUNID")})
    account_map: Dict[str, str] = {}
    account_piva_by_id: Dict[str, str] = {}
    bp_status_map: Dict[str, str] = {bp: "BP_NOT_FOUND_IN_ORG" for bp in bp_values}
    records_found = 0
    total_chunks = (len(bp_values) + base.PHASE0_QUERY_CHUNK_SIZE - 1) // base.PHASE0_QUERY_CHUNK_SIZE if bp_values else 0
    base.log(f"Phase 0 - starting Account lookup for {len(bp_values)} BP keys")
    for start in range(0, len(bp_values), base.PHASE0_QUERY_CHUNK_SIZE):
        chunk_num = start // base.PHASE0_QUERY_CHUNK_SIZE + 1
        chunk = bp_values[start : start + base.PHASE0_QUERY_CHUNK_SIZE]
        base.log(f"Phase 0 - query chunk {chunk_num}/{total_chunks} ({len(chunk)} BP keys)")
        escaped_chunk = [value.replace("'", "\\'") for value in chunk]
        quoted = ",".join(f"'{value}'" for value in escaped_chunk)
        query = (
            "SELECT Id, AQP_Business_Partner__c, AQP_Partita_IVA__c, Account_RecordType_DevName__c "
            "FROM Account "
            f"WHERE AQP_Business_Partner__c IN ({quoted})"
        )
        response = base.sf_json(["data", "query", "--target-org", target_org, "--query", query])
        records = response.get("result", {}).get("records", [])
        records_found += len(records)
        for record in records:
            bp = (record.get("AQP_Business_Partner__c") or "").strip()
            account_id = (record.get("Id") or "").strip()
            account_piva = (record.get("AQP_Partita_IVA__c") or "").strip()
            record_type = (record.get("Account_RecordType_DevName__c") or "").strip()
            if not bp:
                continue
            if record_type != ACCOUNT_RECORD_TYPE_DEVNAME:
                bp_status_map[bp] = "BP_FOUND_WRONG_RECORDTYPE"
                continue
            if not account_piva:
                bp_status_map[bp] = "BP_FOUND_EXCLUDED_BY_FILTERS"
                continue
            if account_id:
                account_map[bp] = account_id
                bp_status_map[bp] = "BP_OK"
                account_piva_by_id[account_id] = account_piva
        base.log(
            "Phase 0 - partial progress: "
            f"accounts found={records_found}, account map={len(account_map)}, account PIVA map={len(account_piva_by_id)}"
        )
    base.log(f"Phase 0 - Source BP keys: {len(bp_values)}")
    base.log(f"Phase 0 - Accounts found: {records_found}")
    base.log(f"Phase 0 - Account map entries: {len(account_map)}")
    base.log(f"Phase 0 - Account PIVA map entries: {len(account_piva_by_id)}")
    base.log(f"Phase 0 - BP not found in org: {sum(1 for status in bp_status_map.values() if status == 'BP_NOT_FOUND_IN_ORG')}")
    base.log(f"Phase 0 - BP wrong record type: {sum(1 for status in bp_status_map.values() if status == 'BP_FOUND_WRONG_RECORDTYPE')}")
    base.log(f"Phase 0 - BP excluded by filters: {sum(1 for status in bp_status_map.values() if status == 'BP_FOUND_EXCLUDED_BY_FILTERS')}")
    return account_map, account_piva_by_id, bp_status_map


def prepare_contacts(
    source_headers: List[str],
    source_rows: List[base.SourceRow],
    account_map: Dict[str, str],
    account_piva_by_id: Dict[str, str],
    bp_status_map: Dict[str, str],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]]]:
    contacts: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    for source_row in source_rows:
        account_lookup_key = base.get_value(source_row, "ACCOUNTID", "ACCOUNID")
        account_id = account_map.get(account_lookup_key)
        account_piva = account_piva_by_id.get(account_id, "")
        if not account_lookup_key or not account_id:
            motivo = bp_status_map.get(account_lookup_key, "BP_NOT_FOUND_IN_ORG") if account_lookup_key else "BP_NOT_FOUND_IN_ORG"
            rejects.append(base.build_reject_row(source_headers, source_row, motivo, f"ACCOUNTID={account_lookup_key}"))
            continue
        source_fiscal_code = base.get_value(source_row, "AQP_Codice_Fiscale__c", "AQP_CODICE_FISCALE__C").upper()
        source_partita_iva = base.get_value(source_row, "AQP_Partita_IVA_CF__c", "AQP_PARTITA_IVA_CF__C")
        contacts.append(
            {
                "ROW_INDEX": str(source_row.row_index),
                "FirstName": base.to_title_case(base.get_value(source_row, "FirstName", "FIRSTNAME")),
                "LastName": base.to_title_case(base.get_value(source_row, "LastName", "LASTNAME")),
                "AQP_Codice_Fiscale__c": source_fiscal_code,
                "AQP_CF_dell_account__c": "",
                "AQP_Partita_IVA__c": source_partita_iva,
                "AccountId": account_id,
                "AccountPIVA": account_piva,
                "Email": base.get_value(source_row, "Email", "EMAIL"),
                "AQP_Key_WEB__c": base.build_aqp_key_web("Mgrimp", "AQP_Impresa", source_fiscal_code),
                "AQP_Nazionalita__c": base.AQP_NAZIONALITA,
                "Phone": base.get_value(source_row, "MobilePhone", "MOBILEPHONE"),
                "MobilePhone": base.get_value(source_row, "MobilePhone", "MOBILEPHONE"),
                "RecordTypeId": base.CONTACT_RECORD_TYPE_ID,
            }
        )
    return contacts, rejects


def sync_insert_contacts(
    credentials: Dict[str, str],
    contact_rows: List[Dict[str, str]],
    source_by_row: Dict[str, base.SourceRow],
    source_headers: List[str],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str], Dict[str, str]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    contact_map_by_email: Dict[str, str] = {}
    contact_map_by_account_piva: Dict[str, str] = {}
    for row in contact_rows:
        record_id, error = base.create_record(
            credentials,
            "Contact",
            {
                "FirstName": row["FirstName"],
                "LastName": row["LastName"],
                "AQP_Codice_Fiscale__c": row["AQP_Codice_Fiscale__c"],
                "AQP_CF_dell_account__c": row["AQP_CF_dell_account__c"],
                "AQP_Partita_IVA__c": row["AQP_Partita_IVA__c"],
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
                "AQP_Partita_IVA__c": row["AQP_Partita_IVA__c"],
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
            if row["AQP_Partita_IVA__c"]:
                contact_map_by_account_piva[row["AQP_Partita_IVA__c"]] = record_id
        else:
            rejects.append(base.build_reject_row(source_headers, source_by_row[row["ROW_INDEX"]], "INSERT_FAILED", error))
    return created, rejects, contact_map_by_email, contact_map_by_account_piva


def merge_contact_bulk_results(
    source_headers: List[str],
    source_by_row: Dict[str, base.SourceRow],
    prepared_by_email: Dict[str, Dict[str, str]],
    successful_rows: List[Dict[str, str]],
    failed_rows: List[Dict[str, str]],
    unprocessed_rows: List[Dict[str, str]],
) -> Tuple[List[Dict[str, str]], List[Dict[str, str]], Dict[str, str], Dict[str, str]]:
    created: List[Dict[str, str]] = []
    rejects: List[Dict[str, str]] = []
    contact_map_by_email: Dict[str, str] = {}
    contact_map_by_account_piva: Dict[str, str] = {}
    for row in successful_rows:
        prepared_row = prepared_by_email.get(row.get("Email", ""), {})
        created.append(
            {
                "ROW_INDEX": prepared_row.get("ROW_INDEX", ""),
                "FirstName": row.get("FirstName", ""),
                "LastName": row.get("LastName", ""),
                "AQP_Codice_Fiscale__c": row.get("AQP_Codice_Fiscale__c", ""),
                "AQP_Partita_IVA__c": row.get("AQP_Partita_IVA__c", ""),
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
        if row.get("AQP_Partita_IVA__c") and row.get("sf__Id"):
            contact_map_by_account_piva[row["AQP_Partita_IVA__c"]] = row["sf__Id"]
    for row in failed_rows + unprocessed_rows:
        prepared_row = prepared_by_email.get(row.get("Email", ""), {})
        source_row = source_by_row.get(prepared_row.get("ROW_INDEX", ""))
        if source_row:
            rejects.append(base.build_reject_row(source_headers, source_row, "INSERT_FAILED", row.get("sf__Error", "")))
        created.append(
            {
                "ROW_INDEX": prepared_row.get("ROW_INDEX", ""),
                "FirstName": row.get("FirstName", ""),
                "LastName": row.get("LastName", ""),
                "AQP_Codice_Fiscale__c": row.get("AQP_Codice_Fiscale__c", ""),
                "AQP_Partita_IVA__c": row.get("AQP_Partita_IVA__c", ""),
                "AccountId": row.get("AccountId", prepared_row.get("AccountId", "")),
                "Email": row.get("Email", ""),
                "AQP_Key_WEB__c": row.get("AQP_Key_WEB__c", prepared_row.get("AQP_Key_WEB__c", "")),
                "__Status": "Failed",
                "__Id": "",
                "__Action": "Failed",
                "__Errors": row.get("sf__Error", ""),
            }
        )
    return created, rejects, contact_map_by_email, contact_map_by_account_piva


def configure_variant() -> None:
    base.parse_args = parse_args
    base.phase0_account_lookup = phase0_account_lookup
    base.prepare_contacts = prepare_contacts
    base.sync_insert_contacts = sync_insert_contacts
    base.merge_contact_bulk_results = merge_contact_bulk_results
    base.CONTACT_INSERT_HEADERS = CONTACT_INSERT_HEADERS
    base.CONTACT_AUDIT_HEADERS = CONTACT_AUDIT_HEADERS
    base.CREATED_CONTACTS_HEADERS = CREATED_CONTACTS_HEADERS
    base.ACR_ROLE = ACR_ROLE


def run() -> None:
    configure_variant()
    base.run()


if __name__ == "__main__":
    run()