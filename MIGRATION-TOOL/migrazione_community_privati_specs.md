# Migrazione Utenze Community - Tipologia Privati

## Scopo

Questo documento descrive il comportamento reale dello script [migrator.py].

La spec va letta come aderente all'implementazione corrente, non come descrizione generica del processo.

---

## Struttura cartelle

```text
MIGRATION-TOOL/
|-- migrazione_community_privati_specs.md
`-- scripts/
    |-- input/
    |   `-- Privati_refactoredCSV_test.csv
    |-- output/
    |   |-- 1_contact_insert.csv
    |   |-- 2_acr_insert.csv
    |   |-- 3_user_insert.csv
    |   |-- created_contacts.csv
    |   |-- created_users.csv
    |   `-- riepilogo.txt
    `-- rejects/
        |-- rejects_contact.csv
        |-- rejects_acr.csv
        `-- rejects_user.csv
```

Regole operative:

- non modificare mai il file in `scripts/input/`
- tutti i file generati vanno in `scripts/output/` e `scripts/rejects/`

---

## Argomenti dello script

Lo script supporta:

- `--input`
  Default: `scripts/input/Privati_refactoredCSV_test.csv`

- `--target-org`
  Default: `l.dragovic@aqp.it.preprod`

- `--phase`
  Valori ammessi:
  - `phase0`
  - `phase1-test`
  - `phase2-test`
  - `phase3-test`
  - `all`
  - `resume-phase23`

- `--limit`
  Default: `5`

Modalita' di default:

- `phase1-test`

---

## Dati fissi usati dallo script

### Contact

- `RecordTypeId`: `0129Q00000BOYQTQA5`
- `AQP_Nazionalita__c`: `IT`

### User

- `ProfileId`: `00e9Q000007RKwHQAW`
- `Username` suffix: `.pcaqp`
- `CommunityNickname` suffix: `.MyAQP`
- `CompanyName`: `AQP`
- `TimeZoneSidKey`: `Europe/Rome`
- `LocaleSidKey`: `it_IT`
- `EmailEncodingKey`: `UTF-8`
- `LanguageLocaleKey`: `it`
- `IsActive`: `false`
- `AQP_Iniziali_Operatore__c`: `Migrato da AQPFacile`

### AccountContactRelation

- `AQP_As__c`: `Titolare del contratto domestico`

### Parametri di esecuzione

- `TEST_LIMIT = 5`
- `POLL_SECONDS = 5`
- `POLL_TIMEOUT_SECONDS = 900`

---

## Formato del sorgente

Lo script legge un CSV separato da `;`.

Le colonne usate esplicitamente sono:

- `FIRSTNAME` oppure `FirstName`
- `LASTNAME` oppure `LastName`
- `AQP_CODICE_FISCALE__C` oppure `AQP_Codice_Fiscale__c`
- `ACCOUNTID` oppure `ACCOUNID`
- `EMAIL` oppure `Email`
- `MOBILEPHONE` oppure `MobilePhone`

Il file viene letto provando queste codifiche nell'ordine:

1. `utf-8-sig`
2. `cp1252`
3. `latin-1`

Ogni riga viene arricchita internamente con:

- `ROW_INDEX`

`ROW_INDEX` parte da `1` sulla prima riga dati.

---

## Flusso generale

Il flusso implementato e':

1. leggere il sorgente
2. fare il lookup degli Account richiesti dal sorgente
3. preparare i Contact
4. creare i Contact
5. usare solo i Contact creati con successo per preparare ACR
6. usare solo i Contact creati con successo per preparare User

Principio funzionale:

- il sorgente serve solo per Fase 1
- Fase 2 e Fase 3 partono da `created_contacts.csv`

---

## FASE 0 - Lookup Account

### Input

- insieme dei `Business Partner` presenti nel sorgente, letti dalla colonna `ACCOUNTID` o `ACCOUNID`

### Query eseguita

Lo script non interroga tutta la org.
Interroga solo i BP presenti nel file, in chunk da `200`.

Query base:

```sql
SELECT Id, AQP_Business_Partner__c, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, Account_RecordType_DevName__c
FROM Account
WHERE AQP_Business_Partner__c IN (...)
```

### Mappe costruite

- `account_map`
  chiave: `Business Partner`
  valore: `AccountId`

- `account_cf_by_id`
  chiave: `AccountId`
  valore: `AQP_Codice_Fiscale__c` dell'Account, se presente

- `bp_status_map`
  chiave: `Business Partner`
  valore tra:
  - `BP_NOT_FOUND_IN_ORG`
  - `BP_FOUND_WRONG_RECORDTYPE`
  - `BP_FOUND_EXCLUDED_BY_FILTERS`
  - `BP_OK`

### Regole di classificazione BP

- default iniziale: `BP_NOT_FOUND_IN_ORG`
- se l'Account trovato ha `Account_RecordType_DevName__c != 'AQP_Privato'`
  allora `BP_FOUND_WRONG_RECORDTYPE`
- se l'Account trovato non ha ne' `AQP_Codice_Fiscale__c` ne' `AQP_Partita_IVA__c`
  allora `BP_FOUND_EXCLUDED_BY_FILTERS`
- altrimenti:
  - mappa il BP all'`AccountId`
  - marca `BP_OK`

### Output console

La Fase 0 stampa:

- numero BP distinti nel sorgente
- numero record Account trovati
- numero entry valide in `account_map`
- numero entry in `account_cf_by_id`
- conteggi dei BP per stato

---

## FASE 1 - Preparazione Contact

### Fonte dati

- solo il CSV sorgente

### Regole di scarto prima dell'insert

Per ogni riga:

- legge il BP da `ACCOUNTID` o `ACCOUNID`
- cerca l'`AccountId` in `account_map`

Se il BP e' vuoto o non mappa ad alcun `AccountId`, la riga va in `rejects_contact.csv` con:

- `MOTIVO_ERRORE = BP_NOT_FOUND_IN_ORG`
  oppure il valore presente in `bp_status_map`

Quindi i motivi possibili di reject in preparazione sono:

- `BP_NOT_FOUND_IN_ORG`
- `BP_FOUND_WRONG_RECORDTYPE`
- `BP_FOUND_EXCLUDED_BY_FILTERS`

### Campi preparati per Contact

Per ogni riga valida, lo script costruisce:

| Campo Contact | Fonte |
| --- | --- |
| `ROW_INDEX` | indice riga del sorgente |
| `FirstName` | `FIRSTNAME` / `FirstName` |
| `LastName` | `LASTNAME` / `LastName` |
| `AQP_Codice_Fiscale__c` | `AQP_CODICE_FISCALE__C` / `AQP_Codice_Fiscale__c` |
| `AQP_CF_dell_account__c` | stesso valore del codice fiscale sorgente |
| `AccountId` | da `account_map` |
| `AccountCF` | da `account_cf_by_id`, se presente |
| `Email` | `EMAIL` / `Email` |
| `AQP_Nazionalita__c` | `IT` |
| `Phone` | `MOBILEPHONE` / `MobilePhone` |
| `MobilePhone` | `MOBILEPHONE` / `MobilePhone` |
| `RecordTypeId` | valore fisso |

Nota importante:

- `AQP_CF_dell_account__c` viene popolato col valore del CF della riga sorgente
- `AccountCF` e' un metadato tecnico usato internamente, non viene scritto in `1_contact_insert.csv`

### File generato

`output/1_contact_insert.csv` contiene:

- `FirstName`
- `LastName`
- `AQP_Codice_Fiscale__c`
- `AQP_CF_dell_account__c`
- `AccountId`
- `Email`
- `AQP_Nazionalita__c`
- `Phone`
- `MobilePhone`
- `RecordTypeId`

---

## FASE 1 - Insert Contact

### Modalita' test

`phase1-test`:

- lavora solo sulle prime `limit` righe del sorgente
- esegue create sincrone, non bulk

### Modalita' full

`phase1_full`:

- esegue create sincrone sui primi `5` Contact
- esegue bulk insert sui restanti

### Risultati Contact

Lo script produce `output/created_contacts.csv` con queste colonne:

- `ROW_INDEX`
- `FirstName`
- `LastName`
- `AQP_Codice_Fiscale__c`
- `AQP_CF_dell_account__c`
- `AccountId`
- `Email`
- `__Status`
- `__Id`
- `__Action`
- `__Errors`

`__Status` puo' essere:

- `Succeeded`
- `Failed`

### Reject Contact

`rejects/rejects_contact.csv` contiene:

- tutte le colonne originali del sorgente
- `MOTIVO_ERRORE`
- `DETTAGLIO_ERRORE`

I reject Contact possono nascere da:

- esclusione in preparazione BP
- errore di insert Contact (`INSERT_FAILED`)

### Mappe restituite internamente

La Fase 1 costruisce anche:

- mappa `Email -> ContactId`
- mappa `AQP_CF_dell_account__c -> ContactId`

Per le fasi successive la fonte di verità usata dallo script è `created_contacts.csv`.

---

## FASE 2 - Preparazione ACR

### Fonte dati

- `created_contacts.csv`
- solo righe con:
  - `__Status = Succeeded`
  - `__Id` valorizzato

Questa estrazione e' implementata in `load_created_contacts_succeeded()`.

### Regola di costruzione

Per ogni Contact creato con successo, prepara una ACR con:

| Campo ACR | Fonte |
| --- | --- |
| `ROW_INDEX` | dal Contact creato |
| `AccountId` | dal Contact creato |
| `ContactId` | `__Id` del Contact creato |
| `AQP_As__c` | valore fisso |

### File generato

`output/2_acr_insert.csv` contiene:

- `AccountId`
- `ContactId`
- `AQP_As__c`

### Insert ACR

`phase2-test`:

- carica solo i primi `limit` record ACR
- usa create sincrone

`phase2_full`:

- create sincrone sui primi `5`
- bulk insert sui restanti

### Gestione errori ACR

In `test_insert_acr()`:

- se l'errore contiene `This contact already has a relationship with this account`, non viene scritto reject
- ogni altro errore produce `INSERT_FAILED`

In bulk:

- vengono scartati da reject gli errori con lo stesso messaggio di relazione gia' esistente
- gli altri record presenti in `failedResults` o `unprocessedRecords` finiscono in `rejects/rejects_acr.csv`

`rejects/rejects_acr.csv` contiene:

- colonne del sorgente originale
- `MOTIVO_ERRORE`
- `DETTAGLIO_ERRORE`

La ricostruzione della riga sorgente avviene tramite `ROW_INDEX`.

---

## FASE 3 - Preparazione User

### Fonte dati

- `created_contacts.csv`
- solo righe con:
  - `__Status = Succeeded`
  - `__Id` valorizzato

### Regola di costruzione

Per ogni Contact creato con successo, prepara uno User con:

| Campo User | Fonte |
| --- | --- |
| `ROW_INDEX` | dal Contact creato |
| `FirstName` | dal Contact creato |
| `LastName` | dal Contact creato |
| `Email` | dal Contact creato |
| `Username` | `Email + ".pcaqp"` |
| `ContactId` | `__Id` del Contact creato |
| `ProfileId` | valore fisso |
| `Alias` | da `build_alias()` |
| `CommunityNickname` | `Alias + ".MyAQP"` |
| `CompanyName` | valore fisso |
| `TimeZoneSidKey` | valore fisso |
| `LocaleSidKey` | valore fisso |
| `EmailEncodingKey` | valore fisso |
| `LanguageLocaleKey` | valore fisso |
| `IsActive` | `false` |
| `AQP_Iniziali_Operatore__c` | valore fisso |

### Regola Alias

Implementazione reale:

```text
alias_base = (FirstName[0] + LastName).replace(" ", "").replace("'", "").lower()
suffix = str(row_index - 1).zfill(5)
alias = (alias_base[:3] + suffix)[:8]
```

Caratteristiche:

- usa il `ROW_INDEX`
- massimo `8` caratteri
- prefisso alfabetico di massimo `3` caratteri
- suffisso numerico a `5` cifre

### File generato

`output/3_user_insert.csv` contiene:

- `FirstName`
- `LastName`
- `Email`
- `Username`
- `ContactId`
- `ProfileId`
- `Alias`
- `CommunityNickname`
- `CompanyName`
- `TimeZoneSidKey`
- `LocaleSidKey`
- `EmailEncodingKey`
- `LanguageLocaleKey`
- `IsActive`
- `AQP_Iniziali_Operatore__c`

---

## FASE 3 - Insert User

`phase3-test`:

- lavora sui primi `limit` User preparati
- usa create sincrone

`phase3_full`:

- create sincrone sui primi `5`
- bulk insert sui restanti

### Risultati User

`output/created_users.csv` contiene:

- `Email`
- `Username`
- `Alias`
- `__Status`
- `__Id`
- `__Action`
- `__Errors`

### Reject User

`rejects/rejects_user.csv` contiene:

- colonne del sorgente originale
- `MOTIVO_ERRORE`
- `DETTAGLIO_ERRORE`

Ogni errore User viene scritto come:

- `INSERT_FAILED`

La ricostruzione della riga sorgente avviene tramite `Username -> ROW_INDEX -> SourceRow`.

Nota importante:

- nello stato attuale non c'e' una query preventiva sugli User gia' esistenti
- quindi errori tipo `PORTAL_USER_ALREADY_EXISTS_FOR_CONTACT` emergono direttamente in fase di insert

---

## Resume mode

`resume-phase23`:

- rilegge il sorgente per ricostruire i reject Contact di contesto e le strutture base
- ricarica i Contact creati tramite `load_contact_map_from_created_contacts()`
- ricalcola ACR e User usando `created_contacts.csv`
- non riesegue la Fase 1 di insert Contact

---

## File di riepilogo

Alla fine delle esecuzioni che scrivono il summary, viene creato:

- `output/riepilogo.txt`

Contenuto:

- totale righe sorgente
- successi e reject Fase 1
- successi e reject Fase 2
- successi e reject Fase 3

---

## Motivazioni di errore realmente usate

### Reject Contact in preparazione

- `BP_NOT_FOUND_IN_ORG`
- `BP_FOUND_WRONG_RECORDTYPE`
- `BP_FOUND_EXCLUDED_BY_FILTERS`

### Reject Contact in insert

- `INSERT_FAILED`

### Reject ACR

- `INSERT_FAILED`

con eccezione:

- l'errore `This contact already has a relationship with this account` non viene riportato come reject

### Reject User

- `INSERT_FAILED`

---

## Modalita' di polling bulk

La funzione `bulk_insert()`:

1. crea il job bulk ingest
2. carica il CSV
3. chiude il job con `UploadComplete`
4. fa polling ogni `5` secondi
5. attende al massimo `900` secondi
6. a `JobComplete` scarica:
   - `successfulResults`
   - `failedResults`
   - `unprocessedRecords`

Se il job va oltre `900` secondi:

- lo script alza eccezione di timeout locale

Questa e' una caratteristica reale dell'implementazione corrente.

---

## Sintesi architetturale

La logica effettiva dello script e':

- il sorgente determina quali Contact tentare
- i Contact riusciti determinano quali ACR tentare
- gli stessi Contact riusciti determinano quali User tentare

Il punto di verita' tra Fase 1 e Fasi successive e':

- `created_contacts.csv`

Qualsiasi analisi o troubleshooting del processo deve partire da questo file.
