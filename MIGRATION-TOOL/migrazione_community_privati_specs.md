# Migrazione Utenze Community — Tipologia Privati

## Contesto generale

Devi orchestrare una migrazione sequenziale in **4 fasi** su Salesforce.
Ogni fase dipende dagli ID prodotti dalla fase precedente: **non procedere mai alla fase successiva senza aver verificato i risultati di quella corrente.**

Il CSV sorgente si trova in `MIGRATION-TOOL/scripts/input/` e contiene i dati delle utenze da migrare.
Usa la **sf CLI** già autenticata per tutte le operazioni sulla org.

---

## Struttura cartelle di lavoro

```text
MIGRATION-TOOL/
└── scripts/
    ├── input/
    │   └── Privati_refactoredCSV_test.csv              ← dati sorgente, NON modificare mai
    ├── output/
    │   ├── 1_contact_insert.csv        ← CSV preparato per insert Contact
    │   ├── 2_acr_insert.csv            ← CSV preparato per insert ACR
    │   ├── 3_user_insert.csv           ← CSV preparato per insert User
    │   ├── created_contacts.csv        ← risultato Salesforce dopo insert Contact (con __Id)
    │   ├── created_users.csv           ← risultato Salesforce dopo insert User (con __Id)
    │   └── riepilogo.txt               ← riepilogo finale di tutte le fasi
    └── rejects/
        ├── rejects_contact.csv
        ├── rejects_acr.csv
        └── rejects_user.csv
```

Non modificare mai i file in `MIGRATION-TOOL/scripts/input/`.
Scrivi tutti gli output esclusivamente in `MIGRATION-TOOL/scripts/output/` e `MIGRATION-TOOL/scripts/rejects/`.

---

## Dati di riferimento fissi

- **ProfileId per gli User:** `00e9Q000007RKwHQAW`
- **Suffisso Username:** `.pcaqp` (concatenato all'email del contact)
- **Suffisso CommunityNickname:** `.MyAQP` (concatenato all'Alias)
- **CompanyName:** `AQP`
- **TimeZoneSidKey:** `Europe/Rome`
- **LocaleSidKey:** `it_IT`
- **EmailEncodingKey:** `UTF-8`
- **LanguageLocaleKey:** `it`
- **IsActive:** `false`
- **AQP_Iniziali_Operatore__c:** `Migrato da AQPFacile`

---

## FASE 0 — Query degli Account esistenti

Prima di tutto, interroga Salesforce per costruire una mappa di lookup degli Account.

**Query SOQL da eseguire:**

```sql
SELECT AQP_Codice_Fiscale__c, Id, AQP_Business_Partner__c 
FROM Account
WHERE Account_RecordType_DevName__c = 'AQP_Privato'
AND AQP_Codice_Fiscale__c != null OR AQP_Partita_IVA__c != null
```

Costruisci un dizionario in memoria:

- chiave: `AQP_Business_Partner__c`
- valore: `Id`

Questa mappa sarà usata nella Fase 1 per risolvere l'`AccountId` di ogni Contact.

---

## FASE 1 — Preparazione e Insert dei Contact

### Logica di costruzione del CSV (`scripts/output/1_contact_insert.csv`)

Per ogni riga del CSV sorgente, costruisci un record Contact con questi campi:

| Campo Contact | Fonte |
| --- | --- |
| `FirstName` | colonna `FirstName` del sorgente |
| `LastName` | colonna `LastName` del sorgente |
| `AQP_Codice_Fiscale__c` | colonna `AQP_Codice_Fiscale__c` del sorgente |
| `AQP_CF_dell_account__c` | uguale a `AQP_Codice_Fiscale__c` del sorgente |
| `AccountId` | risolto dalla mappa Account (Fase 0): cerca nel dizionario il valore `AQP_Business_Partner__c` usando il valore `ACCOUNID` del sorgente |
| `Email` | colonna `Email` del sorgente |
| `MobilePhone` | colonna `MobilePhone` del sorgente |
| `AQP_Nazionalita__c` | assumi `Italia` sempre |
| `RecordTypeId` | `0129Q00000BOYQTQA5` sempre |

**Regola di lookup AccountId:**

```
IF AQP_Business_Partner__c != "" AND esiste in mappa → usa quell'AccountId
ELSE → riga in scripts/rejects/rejects_contact.csv con motivo ACCOUNT_NOT_FOUND
```

### Insert su Salesforce

Esegui l'insert del file `scripts/output/1_contact_insert.csv` tramite Bulk API.
Salva il risultato in `scripts/output/created_contacts.csv` — questo file dovrà contenere almeno:
`FirstName, LastName, AQP_Codice_Fiscale__c, Email, __Status, __Id, __Action, __Errors`

Sposta le righe con `__Status != Succeeded` in `scripts/rejects/rejects_contact.csv` con motivo `INSERT_FAILED` e se possibile specifica un motivo.

**Costruisci in memoria la mappa Contact:**

- chiave: `Email`
- valore: `__Id` (Salesforce ContactId)

Questa mappa serve nelle Fasi 2 e 3.

---

## FASE 2 — Preparazione e Insert delle AccountContactRelation (ACR)

### Logica di costruzione del CSV (`scripts/output/2_acr_insert.csv`)

Per ogni Contact inserito con successo in Fase 1, costruisci un record ACR:

| Campo ACR | Fonte |
| --- | --- |
| `AccountId` | `AccountId` usato nel Contact (dalla mappa Account, Fase 0) |
| `ContactId` | `__Id` del Contact (dalla mappa Contact, Fase 1) |
| `AQP_As__c` | `Titolare del contratto domestico` (fisso) |

### Insert su Salesforce

Esegui l'insert del file `scripts/output/2_acr_insert.csv` tramite Bulk API.
Le righe in errore vanno in `scripts/rejects/rejects_acr.csv` con motivo `INSERT_FAILED` e se possibile specifica un motivo.

Non è necessario raccogliere gli ID delle ACR per le fasi successive.

---

## FASE 3 — Preparazione e Insert degli User

### Logica di costruzione del CSV (`scripts/output/3_user_insert.csv`)

Per ogni Contact inserito con successo in Fase 1, costruisci un record User:

| Campo User | Fonte / Regola di calcolo |
| --- | --- |
| `FirstName` | `FirstName` dal Contact (Fase 1) |
| `LastName` | `LastName` dal Contact (Fase 1) |
| `Email` | `Email` dal Contact (Fase 1) |
| `Username` | `Email + ".pcaqp"` |
| `ContactId` | `__Id` del Contact (dalla mappa Contact, Fase 1), cercato per `Email` |
| `ProfileId` | `00e9Q000007RKwHQAW` (fisso) |
| `Alias` | primi 3 caratteri di `(iniziale FirstName + LastName)` normalizzato in minuscolo, + numero riga a 5 cifre (es. `rmi00001`) |
| `CommunityNickname` | `Alias + ".MyAQP"` |
| `CompanyName` | `AQP` (fisso) |
| `TimeZoneSidKey` | `Europe/Rome` (fisso) |
| `LocaleSidKey` | `it_IT` (fisso) |
| `EmailEncodingKey` | `UTF-8` (fisso) |
| `LanguageLocaleKey` | `it` (fisso) |
| `IsActive` | `false` (fisso) |
| `AQP_Iniziali_Operatore__c` | `Migrato da AQPFacile` (fisso) |

**Regola Alias dettagliata:**

```
alias_base = (FirstName[0] + LastName).replace(" ", "").replace("'", "").lower()
alias = alias_base[:3] + str(row_index - 1).zfill(5)
```

dove `row_index` parte da 1 (riga dati, non header).

Questa regola mantiene l'Alias lungo al massimo `8` caratteri ed è compatibile con caricamenti fino a `100000` record.

**Nota:** il `ContactId` viene risolto tramite la mappa `Email → __Id` costruita in Fase 1.
Se per una riga l'Email non è presente nella mappa (il Contact non è stato inserito con successo), sposta la riga in `scripts/rejects/rejects_user.csv` con motivo `CONTACT_NOT_FOUND` e se possibile specifica un motivo.

### Insert su Salesforce

Esegui l'insert del file `scripts/output/3_user_insert.csv` tramite Bulk API.
Salva il risultato in `scripts/output/created_users.csv`.
Le righe in errore vanno in `scripts/rejects/rejects_user.csv` con motivo `INSERT_FAILED` e se possibile specifica un motivo.

---

## Gestione errori trasversale

| Caso | File di destinazione | Motivo |
| --- | --- | --- |
| Account non trovato per BP | `scripts/rejects/rejects_contact.csv` | `ACCOUNT_NOT_FOUND` |
| Insert Contact fallito | `scripts/rejects/rejects_contact.csv` | `INSERT_FAILED` |
| Insert ACR fallito | `scripts/rejects/rejects_acr.csv` | `INSERT_FAILED` |
| Contact non trovato per User | `scripts/rejects/rejects_user.csv` | `CONTACT_NOT_FOUND` |
| Insert User fallito | `scripts/rejects/rejects_user.csv` | `INSERT_FAILED` |

Ogni file rejects deve includere **tutte le colonne della riga originale** più una colonna `MOTIVO_ERRORE` e se possibile il dettaglio.

---

## Vincoli operativi

1. **Ordine operativo:** le fasi sono logicamente sequenziali (`Contact` → `ACR` → `User`) e possono essere eseguite in continuità nella modalità completa dello script.
2. **Non modificare mai** i file nella cartella `input/`.
3. **Usa la Bulk API** per gli insert massivi; per i test limitati lo script può usare create sincrone sulle prime righe.
4. La logica Alias deve restare compatibile con caricamenti fino a `100000` record, mantenendo lunghezza `<= 8` caratteri.
5. Al termine di tutte le fasi, scrivi un `scripts/output/riepilogo.txt` con: totale righe sorgente, successi e rejects per ogni fase.
