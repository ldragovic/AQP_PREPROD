# Guida operativa del migratore Imprese

Questa guida descrive il comportamento reale di `MIGRATION-TOOL/scripts/migrator_imprese.py`.

Serve per la migrazione di anagrafiche dichiarate come `Impresa`.

## Scopo dello strumento

Lo script riusa il flusso generale del migratore Privati ma applica regole specifiche per le Imprese:

1. lookup degli Account Salesforce partendo dal Business Partner presente nel CSV sorgente
2. creazione dei Contact collegati agli Account Impresa trovati e validi
3. creazione delle AccountContactRelation e degli User Community per i Contact creati con successo

Regola importante:

- Fase 2 e Fase 3 usano `created_contacts.csv`
- vengono considerati solo i Contact con `__Status = Succeeded`
- `migrator_imprese.py` si appoggia a `migrator.py` per tutta la parte comune del flusso

## Struttura cartelle usata dallo script

```text
MIGRATION-TOOL/
|-- guida_migrator_imprese.md
`-- scripts/
    |-- migrator.py
    |-- migrator_imprese.py
    |-- input/
    |   `-- Imprese_refactoredCSV_test.csv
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

## Argomenti supportati

Lo script supporta gli stessi argomenti del migratore Privati:

- `--input`
  Default: `scripts/input/Imprese_refactoredCSV_test.csv`

- `--target-org`
  Default: `l.dragovic@aqp.it.preprod`

- `--auth-mode`
  Valori ammessi:
  - `sf`
  - `jwt`

- `--phase`
  Valori ammessi:
  - `phase0`
  - `phase1-test`
  - `phase2-test`
  - `phase3-test`
  - `phase3-only`
  - `all`
  - `resume-phase23`
  - `resume-poll`

- `--limit`
  Default: `5`

- `--job-id`
  Usato solo con `resume-poll`

Modalita' di default:

- `phase1-test`

## Autenticazione

Lo script supporta 2 modalita':

- `--auth-mode sf`
  usa la sessione Salesforce CLI dell'org indicata da `--target-org`

- `--auth-mode jwt`
  usa autenticazione JWT per la produzione senza login `sf` interattivo

In modalita' `jwt` il token viene ottenuto e rinnovato tramite:

- `MIGRATION-TOOL/refreshTokenPROD.ps1`

Comportamento pratico della modalita' `jwt`:

1. il migrator invoca `refreshTokenPROD.ps1`
2. lo script PowerShell genera un JWT firmato a runtime
3. chiama `/services/oauth2/token`
4. restituisce `accessToken` e `instanceUrl`
5. il migrator aggiorna le credenziali in memoria

Note importanti:

- non viene piu' usata una JWT assertion statica hardcoded
- il refresh e' proattivo durante il run, soprattutto sui chunk User
- il retry su `INVALID_SESSION_ID` resta comunque attivo
- in modalita' `jwt`, per la Prod, `--target-org` non e' necessario per autenticarsi

## Costanti applicative fissate nel codice

### Contact

- `RecordTypeId = 0129Q00000BOYQTQA5`
- `AQP_Nazionalita__c = IT`
- `AQP_Key_WEB__c` viene generato come:
  - `Mgrimp`
  - stringa esadecimale random di 12 caratteri
  - `AQP_Impresa`
  - valore sorgente di `AQP_CODICE_FISCALE__C`

### AccountContactRelation

- `AQP_As__c = Rappresentante Legale`

### User Community

- riusa le stesse costanti del migratore Privati
- `Username = email + .pcaqp`
- `CommunityNickname = MyAQP_A_<indice progressivo>`
- `IsActive = false`

## Come deve essere formattato il file sorgente

### Formato CSV

Il file sorgente deve essere:

- un CSV separato da `;`
- letto con una di queste codifiche, in quest'ordine:
  1. `utf-8-sig`
  2. `cp1252`
  3. `latin-1`

Ogni riga dati viene numerata internamente con `ROW_INDEX`, a partire da `1`.

### Colonne lette davvero dal codice

Le colonne usate dal migratore Imprese sono:

| Significato | Header accettati |
| --- | --- |
| Nome | `FIRSTNAME` oppure `FirstName` |
| Cognome | `LASTNAME` oppure `LastName` |
| Codice fiscale | `AQP_CODICE_FISCALE__C` oppure `AQP_Codice_Fiscale__c` |
| Partita IVA | `AQP_PARTITA_IVA_CF__C` oppure `AQP_Partita_IVA_CF__c` |
| Business Partner | `ACCOUNTID` oppure `ACCOUNID` |
| Email | `EMAIL` oppure `Email` |
| Cellulare | `MOBILEPHONE` oppure `MobilePhone` |

Osservazioni importanti:

- `ACCOUNTID` nel CSV non e' il Salesforce AccountId
- `ACCOUNTID` e' il Business Partner usato per il lookup su `Account.AQP_Business_Partner__c`
- `AQP_PARTITA_IVA_CF__C` e' obbligatorio di fatto per produrre il Contact Impresa atteso

### Requisiti minimi pratici del sorgente

Per evitare scarti o record incompleti, il sorgente dovrebbe avere sempre valorizzati almeno:

- `FIRSTNAME` o `FirstName`
- `LASTNAME` o `LastName`
- `AQP_CODICE_FISCALE__C` o `AQP_Codice_Fiscale__c`
- `AQP_PARTITA_IVA_CF__C` o `AQP_Partita_IVA_CF__c`
- `ACCOUNTID` o `ACCOUNID`
- `EMAIL` o `Email`
- `MOBILEPHONE` o `MobilePhone`

## Flusso reale dello script

## Fase 0 - Lookup Account

Lo script estrae dal sorgente tutti i Business Partner distinti e lancia query Salesforce a chunk da 200.

Query eseguita:

```sql
SELECT Id, AQP_Business_Partner__c, AQP_Partita_IVA__c, Account_RecordType_DevName__c
FROM Account
WHERE AQP_Business_Partner__c IN (...)
```

Da qui costruisce 3 mappe:

- `account_map`
  chiave: Business Partner
  valore: Salesforce `AccountId`

- `account_piva_by_id`
  chiave: `AccountId`
  valore: `AQP_Partita_IVA__c` dell'Account, se presente

- `bp_status_map`
  chiave: Business Partner
  valore di stato per capire perche' una riga potra' essere scartata

Stati possibili in `bp_status_map`:

- `BP_OK`
- `BP_NOT_FOUND_IN_ORG`
- `BP_FOUND_WRONG_RECORDTYPE`
- `BP_FOUND_EXCLUDED_BY_FILTERS`

Regole di classificazione:

1. se il BP non viene trovato in org, resta `BP_NOT_FOUND_IN_ORG`
2. se il BP esiste ma l'Account non ha `Account_RecordType_DevName__c = AQP_Impresa`, diventa `BP_FOUND_WRONG_RECORDTYPE`
3. se il BP esiste, e' `AQP_Impresa`, ma l'Account non ha `AQP_Partita_IVA__c`, diventa `BP_FOUND_EXCLUDED_BY_FILTERS`
4. solo in caso valido viene salvata la mappatura su `account_map` e lo stato diventa `BP_OK`

## Fase 1 - Preparazione Contact

Per ogni riga sorgente valida, lo script prepara un record Contact con questi campi:

| Campo Contact | Fonte |
| --- | --- |
| `FirstName` | `FIRSTNAME` o `FirstName` |
| `LastName` | `LASTNAME` o `LastName` |
| `AQP_Codice_Fiscale__c` | `AQP_CODICE_FISCALE__C` o `AQP_Codice_Fiscale__c` |
| `AQP_CF_dell_account__c` | vuoto |
| `AQP_Partita_IVA__c` | `AQP_PARTITA_IVA_CF__C` o `AQP_Partita_IVA_CF__c` |
| `AccountId` | da `account_map` |
| `Email` | `EMAIL` o `Email` |
| `AQP_Key_WEB__c` | generato internamente |
| `AQP_Nazionalita__c` | valore fisso `IT` |
| `Phone` | `MOBILEPHONE` o `MobilePhone` |
| `MobilePhone` | `MOBILEPHONE` o `MobilePhone` |
| `RecordTypeId` | valore fisso attuale del codice |

Note importanti:

- il valore tecnico di riferimento dell'Account non e' il CF account ma la sua `AQP_Partita_IVA__c`
- il Contact Impresa viene valorizzato con `AQP_Partita_IVA__c` presa dal sorgente
- `AQP_Key_WEB__c` viene generato con `build_aqp_key_web()` del modulo base, usando prefisso `Mgrimp`

Il file generato in questa fase e':

- `scripts/output/1_contact_insert.csv`

## Fase 1 - Insert Contact

### Modalita' `phase1-test`

- considera solo le prime `--limit` righe del sorgente
- esegue insert sincroni record per record

### Modalita' `all`

- prepara tutti i Contact validi
- inserisce in sincrono i primi `5` record
- inserisce in Bulk API i restanti record

Il file `created_contacts.csv` contiene l'esito record per record con queste colonne:

- `ROW_INDEX`
- `FirstName`
- `LastName`
- `AQP_Codice_Fiscale__c`
- `AQP_Partita_IVA__c`
- `AccountId`
- `Email`
- `AQP_Key_WEB__c`
- `__Status`
- `__Id`
- `__Action`
- `__Errors`

## Scarti possibili sui Contact

Gli scarti contact finiscono in:

- `scripts/rejects/rejects_contact.csv`

Le tipologie previste dal codice sono:

- `BP_NOT_FOUND_IN_ORG`
- `BP_FOUND_WRONG_RECORDTYPE`
- `BP_FOUND_EXCLUDED_BY_FILTERS`
- `INSERT_FAILED`

Significato pratico:

- `BP_NOT_FOUND_IN_ORG`: il Business Partner non esiste o non e' valorizzato
- `BP_FOUND_WRONG_RECORDTYPE`: il BP esiste ma non punta a un Account `AQP_Impresa`
- `BP_FOUND_EXCLUDED_BY_FILTERS`: il BP esiste, e' `AQP_Impresa`, ma l'Account non ha `AQP_Partita_IVA__c`
- `INSERT_FAILED`: Salesforce ha rifiutato il Contact in fase di insert

## Fase 2 - Creazione AccountContactRelation

La Fase 2 riusa il comportamento del migratore base, ma con ruolo diverso:

- `AQP_As__c = Rappresentante Legale`

Vale la stessa tolleranza del base script per l'errore:

- `This contact already has a relationship with this account`

## Fase 3 - Creazione User Community

La Fase 3 riusa la stessa logica del migratore Privati.

Per ogni Contact creato con successo prepara uno User Community con:

- `Username = Email + .pcaqp`
- `Alias` calcolato da nome, cognome e `ROW_INDEX`
- `CommunityNickname` progressivo basato su `MyAQP_A_`

## Modalita' operative consigliate

### Solo controllo BP e coerenza Account

```bash
python MIGRATION-TOOL/scripts/migrator_imprese.py --phase phase0 --input <file.csv>
```

### Test rapido su pochi record

```bash
python MIGRATION-TOOL/scripts/migrator_imprese.py --phase phase1-test --limit 5 --input <file.csv>
```

### Esecuzione completa

```bash
python MIGRATION-TOOL/scripts/migrator_imprese.py --phase all --input <file.csv>
```

### Esecuzione completa in produzione con JWT

```bash
python MIGRATION-TOOL/scripts/migrator_imprese.py --auth-mode jwt --phase all --input <file.csv>
```

### Ripartenza da Contact gia' creati

```bash
python MIGRATION-TOOL/scripts/migrator_imprese.py --phase resume-phase23 --input <file.csv>
```

### Ripresa polling di un job bulk

```bash
python MIGRATION-TOOL/scripts/migrator_imprese.py --phase resume-poll --job-id <bulkJobId> --input <file.csv>
```

### Ripresa polling di un job bulk in produzione con JWT

```bash
python MIGRATION-TOOL/scripts/migrator_imprese.py --auth-mode jwt --phase resume-poll --job-id <bulkJobId> --input <file.csv>
```

## Cosa controllare sempre prima di lanciare il migratore

1. il CSV sia separato da `;`
2. le intestazioni includano anche `AQP_PARTITA_IVA_CF__C`
3. `ACCOUNTID` contenga il Business Partner e non un Salesforce Id
4. il file contenga solo anagrafiche `Impresa`
5. la org target sia quella corretta
6. esista autenticazione `sf` valida verso la org se usi `--auth-mode sf`
7. `MIGRATION-TOOL/refreshTokenPROD.ps1` e il certificato PFX siano presenti se usi `--auth-mode jwt`

## Sintesi finale

Questo strumento non e' un migratore generico.

E' un migratore per `Imprese` che:

- risolve il Business Partner su Account `AQP_Impresa`
- usa la Partita IVA account come riferimento tecnico lato lookup
- crea Contact con `AQP_Partita_IVA__c` valorizzata dal sorgente
- genera `AQP_Key_WEB__c` sui Contact con prefisso `Mgrimp`
- crea ACR con ruolo `Rappresentante Legale`
- poi crea gli User Community come nel flusso base
