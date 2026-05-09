# Guida operativa del migratore Privati

Questa guida descrive il comportamento reale di `MIGRATION-TOOL/scripts/migrator.py`.

Serve per la migrazione di anagrafiche dichiarate come `Privato`. Non copre il caso `Impresa`.

## Scopo dello strumento

Lo script costruisce ed esegue una migrazione in 3 fasi:

1. lookup degli Account Salesforce partendo dal Business Partner presente nel CSV sorgente
2. creazione dei Contact collegati agli Account trovati e validi
3. creazione delle AccountContactRelation e degli User Community per i Contact creati con successo

Regola importante:

- Fase 2 e Fase 3 non ripartono dal CSV sorgente
- Fase 2 e Fase 3 usano `created_contacts.csv`
- vengono considerati solo i Contact con `__Status = Succeeded`

## Struttura cartelle usata dallo script

```text
MIGRATION-TOOL/
|-- guida_migrator_privati.md
|-- migrazione_community_privati_specs.md
`-- scripts/
    |-- migrator.py
    |-- input/
    |   `-- Privati_refactoredCSV_test.csv
    |-- output/
    |   |-- 1_contact_insert.csv
    |   |-- 2_acr_insert.csv
    |   |-- 3_user_insert.csv
    |   |-- created_contacts.csv
    |   |-- created_users.csv
    |   |-- riepilogo.txt
    |   |-- _last_bulk_job.json
    |   |-- _integrated_jobs.json
    |   `-- _job_<jobId>/
    `-- rejects/
        |-- rejects_contact.csv
        |-- rejects_acr.csv
        `-- rejects_user.csv
```

Regole pratiche:

- il sorgente viene letto da `scripts/input/`
- i file di lavoro e i risultati vengono scritti in `scripts/output/`
- gli scarti vengono scritti in `scripts/rejects/`
- lo script crea automaticamente le cartelle mancanti

## Argomenti supportati

Lo script supporta questi argomenti CLI:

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

## Costanti applicative fissate nel codice

### Contact

- `RecordTypeId = 0129Q00000BOYQTQA5`
- `AQP_Nazionalita__c = IT`
- `AQP_Key_WEB__c` viene generato come:
  - `Mgrprv`
  - stringa esadecimale random di 12 caratteri
  - `AQP_Privato`
  - valore sorgente di `AQP_CODICE_FISCALE__C`

### AccountContactRelation

- `AQP_As__c = Titolare del contratto domestico`

### User Community

- `ProfileId = 00e9Q000007RKwHQAW`
- `Username` viene costruito come `email + .pcaqp`
- `CommunityNickname` viene costruito come `MyAQP_A_<indice progressivo>`
- `CompanyName = AQP`
- `TimeZoneSidKey = Europe/Rome`
- `LocaleSidKey = it_IT`
- `EmailEncodingKey = UTF-8`
- `LanguageLocaleKey = it`
- `IsActive = false`
- `AQP_Iniziali_Operatore__c = Migrato da AQPFacile`

### Parametri tecnici

- `TEST_LIMIT = 5`
- `POLL_SECONDS = 5`
- `POLL_TIMEOUT_SECONDS = 6 ore`
- `BULK_CHUNK_SIZE = 10000`
- `USER_BULK_CHUNK_SIZE = 200`
- `PHASE0_QUERY_CHUNK_SIZE = 200`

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

Lo script usa esplicitamente solo queste colonne del sorgente, con alcune alternative di naming:

| Significato | Header accettati |
| --- | --- |
| Nome | `FIRSTNAME` oppure `FirstName` |
| Cognome | `LASTNAME` oppure `LastName` |
| Codice fiscale | `AQP_CODICE_FISCALE__C` oppure `AQP_Codice_Fiscale__c` |
| Business Partner | `ACCOUNTID` oppure `ACCOUNID` |
| Email | `EMAIL` oppure `Email` |
| Cellulare | `MOBILEPHONE` oppure `MobilePhone` |

Osservazioni importanti:

- `ACCOUNTID` nel CSV non e' il Salesforce AccountId
- `ACCOUNTID` e' il Business Partner usato per il lookup su `Account.AQP_Business_Partner__c`
- il codice gestisce anche il refuso `ACCOUNID`
- eventuali altre colonne vengono conservate nei file di reject, ma non sono usate per costruire Contact, ACR o User

### Requisiti minimi pratici del sorgente

Per evitare scarti precoci, il sorgente dovrebbe avere sempre valorizzati almeno:

- `FIRSTNAME` o `FirstName`
- `LASTNAME` o `LastName`
- `AQP_CODICE_FISCALE__C` o `AQP_Codice_Fiscale__c`
- `ACCOUNTID` o `ACCOUNID`
- `EMAIL` o `Email`
- `MOBILEPHONE` o `MobilePhone`

Il codice non fa validazioni preventive forti su questi campi. Se il record passa la Fase 0 ma poi Salesforce non accetta il Contact, lo scarto avviene come `INSERT_FAILED` durante l'insert.

## Flusso reale dello script

## Fase 0 - Lookup Account

Lo script estrae dal sorgente tutti i Business Partner distinti e lancia query Salesforce a chunk da 200.

Query eseguita:

```sql
SELECT Id, AQP_Business_Partner__c, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, Account_RecordType_DevName__c
FROM Account
WHERE AQP_Business_Partner__c IN (...)
```

Da qui costruisce 3 mappe:

- `account_map`
  chiave: Business Partner
  valore: Salesforce `AccountId`

- `account_cf_by_id`
  chiave: `AccountId`
  valore: `AQP_Codice_Fiscale__c` dell'Account, se presente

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
2. se il BP esiste ma l'Account non ha `Account_RecordType_DevName__c = AQP_Privato`, diventa `BP_FOUND_WRONG_RECORDTYPE`
3. se il BP esiste, e' `AQP_Privato`, ma l'Account non ha ne' `AQP_Codice_Fiscale__c` ne' `AQP_Partita_IVA__c`, diventa `BP_FOUND_EXCLUDED_BY_FILTERS`
4. solo in caso valido viene salvata la mappatura su `account_map` e lo stato diventa `BP_OK`

Questa fase e' il filtro chiave che rende il migratore adatto ai `Privati`.

## Fase 1 - Preparazione Contact

Per ogni riga sorgente valida, lo script prepara un record Contact con questi campi:

| Campo Contact | Fonte |
| --- | --- |
| `FirstName` | `FIRSTNAME` o `FirstName` |
| `LastName` | `LASTNAME` o `LastName` |
| `AQP_Codice_Fiscale__c` | `AQP_CODICE_FISCALE__C` o `AQP_Codice_Fiscale__c` |
| `AQP_CF_dell_account__c` | stesso valore del codice fiscale del sorgente |
| `AccountId` | da `account_map` |
| `Email` | `EMAIL` o `Email` |
| `AQP_Key_WEB__c` | generato internamente |
| `AQP_Nazionalita__c` | valore fisso `IT` |
| `Phone` | `MOBILEPHONE` o `MobilePhone` |
| `MobilePhone` | `MOBILEPHONE` o `MobilePhone` |
| `RecordTypeId` | valore fisso Contact Privato |

Nota importante:

- `AQP_CF_dell_account__c` non viene valorizzato col CF reale dell'Account trovato in org
- viene valorizzato con il codice fiscale della riga sorgente
- il CF reale dell'Account viene recuperato e tenuto solo come dato tecnico interno `AccountCF`, che poi non viene scritto nel CSV finale di insert
- `AQP_Key_WEB__c` viene generato con `build_aqp_key_web()` e cambia per ogni Contact

Il file generato in questa fase e':

- `scripts/output/1_contact_insert.csv`

Contiene `ROW_INDEX` piu' i campi di insert Contact.

## Fase 1 - Insert Contact

### Modalita' `phase1-test`

- considera solo le prime `--limit` righe del sorgente
- esegue insert sincroni record per record
- aggiorna:
  - `created_contacts.csv`
  - `rejects_contact.csv`
  - `riepilogo.txt`

### Modalita' `all`

- prepara tutti i Contact validi
- inserisce in sincrono i primi `5` record
- inserisce in Bulk API i restanti record
- ricompone i risultati di sync e bulk dentro `created_contacts.csv` e `rejects_contact.csv`

Il file `created_contacts.csv` contiene l'esito record per record:

- `ROW_INDEX`
- `FirstName`
- `LastName`
- `AQP_Codice_Fiscale__c`
- `AQP_CF_dell_account__c`
- `AccountId`
- `Email`
- `AQP_Key_WEB__c`
- `__Status`
- `__Id`
- `__Action`
- `__Errors`

Solo le righe con:

- `__Status = Succeeded`
- `__Id` valorizzato

vengono usate nelle fasi successive.

## Scarti possibili sui Contact

Gli scarti contact finiscono in:

- `scripts/rejects/rejects_contact.csv`

Il file mantiene tutte le colonne originali del sorgente e aggiunge:

- `MOTIVO_ERRORE`
- `DETTAGLIO_ERRORE`

### Tipologie di scarto previste dal codice

#### `BP_NOT_FOUND_IN_ORG`

Si verifica quando:

- il `Business Partner` del sorgente e' vuoto
- oppure il valore in `ACCOUNTID` o `ACCOUNID` non trova nessun `Account.AQP_Business_Partner__c` in org

Nel dettaglio compare tipicamente:

- `ACCOUNTID=<valore>`

#### `BP_FOUND_WRONG_RECORDTYPE`

Si verifica quando:

- il Business Partner esiste in Salesforce
- ma l'Account trovato non ha `Account_RecordType_DevName__c = AQP_Privato`

In pratica:

- il BP esiste
- ma non rientra nel perimetro del migratore Privati

#### `BP_FOUND_EXCLUDED_BY_FILTERS`

Si verifica quando:

- il Business Partner esiste
- il record type Account e' corretto per i Privati
- ma l'Account non ha ne' `AQP_Codice_Fiscale__c` ne' `AQP_Partita_IVA__c`

Questa casistica e' rara, ma prevista esplicitamente dal codice.

#### `INSERT_FAILED`

Si verifica dopo la preparazione, durante l'insert effettivo del Contact, sia in modalita' sincrona sia in Bulk API.

In questo caso il dettaglio errore arriva direttamente da Salesforce.

Esempi possibili:

- validation rule
- duplicate rule
- campo obbligatorio mancante
- formato non accettato su email o telefono
- vincoli di unicita'
- altri errori lato piattaforma

### Tipologie di scarto osservate nel file attuale

Nel file `scripts/rejects/rejects_contact.csv` presente oggi risultano queste causali:

| MOTIVO_ERRORE | Occorrenze |
| --- | ---: |
| `INSERT_FAILED` | 6983 |
| `BP_NOT_FOUND_IN_ORG` | 6456 |
| `BP_FOUND_WRONG_RECORDTYPE` | 579 |
| `BP_FOUND_EXCLUDED_BY_FILTERS` | 1 |

Quindi:

- le causali effettivamente presenti nel campione sono 4
- la causa dominante e' `INSERT_FAILED`
- il secondo blocco rilevante e' la mancata risoluzione del Business Partner

## Fase 2 - Creazione AccountContactRelation

La Fase 2 legge `created_contacts.csv` e costruisce `scripts/output/2_acr_insert.csv` usando solo i Contact creati con successo.

Campi ACR prodotti:

- `AccountId`
- `ContactId`
- `AQP_As__c = Titolare del contratto domestico`

Comportamento importante:

- se Salesforce restituisce il messaggio `This contact already has a relationship with this account`, lo script non lo tratta come reject reale
- gli altri errori vengono scritti in `rejects_acr.csv` con `MOTIVO_ERRORE = INSERT_FAILED`

## Fase 3 - Creazione User Community

La Fase 3 legge `created_contacts.csv` e costruisce `scripts/output/3_user_insert.csv` usando solo i Contact con esito positivo.

Campi principali prodotti:

- `FirstName`
- `LastName`
- `Email`
- `Username = Email + .pcaqp`
- `ContactId`
- `ProfileId`
- `Alias`
- `CommunityNickname`
- parametri di localizzazione e attivazione fissati dal codice

Dettagli implementativi utili:

- `Alias` viene costruito con iniziale del nome + cognome + suffisso numerico basato su `ROW_INDEX`
- il `CommunityNickname` usa un progressivo letto dalla org, partendo da `MyAQP_A_`
- in modalita' bulk gli User vengono inviati a chunk da `200`

I risultati finiscono in:

- `scripts/output/created_users.csv`
- `scripts/rejects/rejects_user.csv`

## Modalita' operative consigliate

### Solo controllo anagrafiche e BP

Usare:

```bash
python MIGRATION-TOOL/scripts/migrator.py --phase phase0 --input <file.csv>
```

Serve per capire quanti BP:

- esistono
- sono fuori record type
- vengono esclusi dai filtri

### Test rapido su pochi record

Usare:

```bash
python MIGRATION-TOOL/scripts/migrator.py --phase phase1-test --limit 5 --input <file.csv>
```

Serve per validare:

- formato del CSV
- lookup Account
- creazione Contact
- primo set di scarti contact

### Esecuzione completa

Usare:

```bash
python MIGRATION-TOOL/scripts/migrator.py --phase all --input <file.csv>
```

Flusso:

1. Contact
2. ACR
3. User

### Ripartenza da Contact gia' creati

Usare:

```bash
python MIGRATION-TOOL/scripts/migrator.py --phase resume-phase23 --input <file.csv>
```

Serve quando:

- `created_contacts.csv` esiste gia'
- vuoi ripartire da ACR e User senza reinserire i Contact

### Ripresa polling di un job bulk

Usare:

```bash
python MIGRATION-TOOL/scripts/migrator.py --phase resume-poll --job-id <bulkJobId> --input <file.csv>
```

Comportamento:

- scarica i risultati raw del job in `scripts/output/_job_<jobId>/`
- se possibile ricostruisce anche `created_contacts.csv` o `created_users.csv`
- evita doppie integrazioni dei risultati usando `_integrated_jobs.json`

## Cosa controllare sempre prima di lanciare il migratore

1. il CSV sia separato da `;`
2. le intestazioni siano compatibili con quelle attese dal codice
3. `ACCOUNTID` contenga il Business Partner e non un Salesforce Id
4. il file contenga solo anagrafiche `Privato`
5. la org target sia quella corretta
6. esista autenticazione `sf` valida verso la org

## Sintesi finale

Questo strumento non e' un migratore generico.

E' un migratore per `Privati` che:

- risolve il Business Partner su Account `AQP_Privato`
- scarta i record fuori perimetro gia' in Fase 0 o Fase 1
- crea Contact, poi ACR, poi User
- genera anche `AQP_Key_WEB__c` sui Contact
- usa come punto di continuita' `created_contacts.csv`
- registra sempre i reject con motivazione e dettaglio

Se in futuro verra' creato un migratore per `Imprese`, andra' trattato come strumento separato: qui le regole sono costruite esplicitamente attorno ai `Privati`.
