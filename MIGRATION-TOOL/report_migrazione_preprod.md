# Report Migrazione Pre-Prod AQP

## Contesto

La presente analisi riassume l'esecuzione dei due migrator usati in ambiente di Pre-Produzione AQP su dati reali e con insert reali:

- `migrator.py` per la migrazione utenti di tipo Privato, con sorgente `MIGRATION-TOOL/scripts/input/Privati_officina.csv`
- `migrator_imprese.py` per la migrazione utenti di tipo Impresa, con sorgente `MIGRATION-TOOL/scripts/input/Imprese_officina.csv`

Per i Privati il report usa come fonti principali:

- log di esecuzione `MIGRATION-TOOL/cmd_logs_migrazione_PreProd.txt`
- output e reject prodotti in `MIGRATION-TOOL/scripts/output` e `MIGRATION-TOOL/scripts/rejects`

Per le Imprese il report usa:

- `MIGRATION-TOOL/scripts/output/imprese_contact_insert_results.csv`
- `MIGRATION-TOOL/scripts/rejects/imprese_rejects_contact.csv`

## Executive Summary

### Privati

- righe sorgente elaborate: 70.940
- contatti preparati: 62.387
- contatti creati: 55.383
- righe rigettate entro la Fase 1: 15.557
- ACR preparate: 55.383
- reject ACR finali: 0
- utenti preparati: 55.383
- utenti con esito positivo da log: 55.383
- reject User finali: 0
- durata complessiva stimata del giro, al netto del fermo notturno dovuto a `INVALID_SESSION_ID`: circa 17h 37m

L'esito della migrazione Privati e' complessivamente realistico per un test di pre-produzione su dati reali. La voce numericamente piu' pesante nei rigetti iniziali e' `BP_NOT_FOUND_IN_ORG`, coerente con il fatto che le anagrafiche BP presenti in Pre-Prod non siano perfettamente allineate a quelle di Produzione. Questo punto non e' da considerare preoccupante in ottica Prod, dove ci si attende una riduzione fino a valori prossimi allo zero.

Gli altri scarti, invece, sono quelli da considerare piu' rappresentativi di cio' che potrebbe ripresentarsi anche in Produzione, soprattutto sui controlli anagrafici e di qualita' del dato in fase di creazione Contact.

### Imprese

- righe sorgente elaborate: 229
- contatti preparati per insert: 2
- contatti creati: 0
- righe rigettate complessive: 229

La migrazione Imprese e' molto piu' piccola e mostra un esito netto: quasi tutti gli scarti avvengono prima dell'insert, principalmente per record type non coerente sul BP di riferimento.

## 1. Migrazione Privati

## 1.1 Volumi per fase

### Fase 0 - Lookup Account / BP

- BP key univoche lette dal file sorgente: 68.534
- Account trovati da query: 60.979
- BP non trovati in org: 7.555
- BP con record type errato: 660
- BP esclusi per filtri: 1

Nota: i numeri sopra sono a livello di BP key univoca. Quando si riportano gli stessi esiti a livello di righe sorgente, i reject della Fase 0 diventano 8.553, per effetto di BP ripetuti su piu' righe del file input.

### Fase 1 - Preparazione e insert Contact

- righe sorgente: 70.940
- Contact preparati: 62.387
- reject ereditati dalla Fase 0: 8.553
- insert Contact riusciti: 55.383
- insert Contact falliti: 7.004
- reject totali a fine Fase 1: 15.557

Indicatori sintetici:

- quota righe che arriva all'insert Contact: 87,9%
- quota Contact inseriti con successo sul totale sorgente: 78,1%
- tasso di successo sull'insert Contact: 88,8%
- tasso di fallimento sull'insert Contact: 11,2%

### Fase 2 - Insert AccountContactRelation

- ACR preparate: 55.383
- reject ACR finali registrati: 0

Nota di lettura: nel log Bulk i 6 job ACR riportano 55.378 record bulk processati e 55.378 record marcati `failed` lato ingest Salesforce; tuttavia il file finale dei reject ACR e il riepilogo applicativo riportano `0` reject. Quindi, per questa fase, il dato formalmente consolidato negli artefatti del migrator e' `0 reject`, ma il log tecnico Bulk segnala che la fase va letta con cautela e non come assenza di anomalie tecniche lato ingest.

### Fase 3 - Insert User community

- User preparati: 55.383
- insert User sincroni iniziali: 5, tutti riusciti
- job bulk User eseguiti: 277
- record bulk User processati da log: 55.378
- record bulk User falliti da log: 0
- esito complessivo User ricostruito dal log: 55.383 successi, 0 reject

Nota di lettura: il file `created_users.csv` contiene 43.978 righe, ma il log mostra chiaramente la chiusura del chunk `277/277`, il file `_phase3_user_progress.json` e' in stato `completed` e tutti i job User riportano `failed=0`. Per la consuntivazione del report, quindi, il log e' stato considerato la fonte primaria per l'esito finale della Fase 3, mentre `created_users.csv` va interpretato come audit incompleto dopo il resume.

## 1.2 Clusterizzazione dei rigetti - Privati

### A. Rigetti di Fase 0 riportati a livello riga sorgente

Totale: 8.553 righe

- `BP_NOT_FOUND_IN_ORG`: 7.856 righe, 91,9%
- `BP_FOUND_WRONG_RECORDTYPE`: 696 righe, 8,1%
- `BP_FOUND_EXCLUDED_BY_FILTERS`: 1 riga, 0,0%

L'insieme `BP_NOT_FOUND_IN_ORG` e' il cluster dominante. In questo test di Pre-Prod e' atteso e non rappresenta un elemento di preoccupazione in vista della Produzione, proprio per il noto disallineamento anagrafico fra Pre-Prod e Prod.

### B. Rigetti di insert Contact

Totale: 7.004 righe

- email duplicata: 3.698 righe, 52,8%
- mismatch tra codice fiscale e nome/cognome: 2.619 righe, 37,4%
- duplicate detected Salesforce: 257 righe, 3,7%
- email non valida: 252 righe, 3,6%
- email duplicata piu' mismatch CF/nome: 136 righe, 1,9%
- lunghezza codice fiscale non valida: 22 righe, 0,3%
- codice fiscale non valido: 11 righe, 0,2%
- telefono obbligatorio mancante: 8 righe, 0,1%
- altro: 1 riga, trascurabile

Lettura sintetica:

- il primo blocco di errore e' legato a conflitti sull'email
- il secondo blocco e' legato ai controlli di coerenza fra codice fiscale e anagrafica
- esiste poi una coda molto piu' piccola di problemi di qualita' dato, soprattutto email formalmente invalide e codice fiscale non valido

### C. Rigetti complessivi Privati

Totale righe rigettate entro il perimetro Contact: 15.557

- rigetti di lookup / eligibility iniziale: 8.553, pari al 55,0% del totale rigetti
- rigetti di insert Contact: 7.004, pari al 45,0% del totale rigetti

## 1.3 Tempi di esecuzione - Privati

La stima temporale sotto esclude il fermo fra il down dovuto a `INVALID_SESSION_ID` e la ripartenza del giorno successivo.

- Fase 0: circa 17m 21s
- Fase 1: circa 55m 48s
- Fase 2: circa 5m 53s
- Fase 3: circa 16h 18m 21s
- fermo escluso dal conteggio: circa 8h 48m 47s
- durata complessiva netta della migrazione: circa 17h 37m 23s

La Fase 3 e' di gran lunga la componente temporale dominante del run. L'interruzione per `INVALID_SESSION_ID` si colloca durante il polling del chunk User `58/277`; dopo il resume la lavorazione prosegue fino al chunk finale `277/277`.

## 1.4 Considerazioni finali - Privati

Il test puo' essere considerato significativo e realistico, perche' eseguito in ambiente di Pre-Produzione con dati reali e insert reali.

In sintesi:

- la componente numericamente piu' alta fra gli scarti e' dovuta ai `BP_NOT_FOUND_IN_ORG`, fenomeno coerente con il disallineamento Pre-Prod vs Prod e quindi non prioritario
- il nucleo di errori piu' rappresentativo ai fini qualitativi e' nei rigetti di insert Contact, soprattutto su email duplicate e incoerenza fra codice fiscale e anagrafica
- la Fase User, dal punto di vista del log operativo, si chiude senza fallimenti

## 2. Migrazione Imprese

## 2.1 Volumi sintetici

- righe sorgente: 229
- righe rigettate prima dell'insert: 227
- Contact effettivamente preparati per insert: 2
- Contact creati: 0
- insert Contact falliti: 2
- righe rigettate complessive: 229

## 2.2 Clusterizzazione degli scarti - Imprese

### A. Scarti pre-insert

Totale: 227 righe

- `BP_FOUND_WRONG_RECORDTYPE`: 208 righe, 91,6%
- `BP_NOT_FOUND_IN_ORG`: 16 righe, 7,0%
- `BP_FOUND_EXCLUDED_BY_FILTERS`: 3 righe, 1,3%

### B. Scarti in insert Contact

Totale: 2 righe

- lunghezza codice fiscale non valida: 2 righe, 100,0%

## 2.3 Lettura sintetica - Imprese

La migrazione Imprese mostra un esito sostanzialmente bloccato a monte:

- il problema dominante e' la non coerenza del record type del BP di riferimento
- gli errori di insert veri e propri sono residuali e limitati a 2 casi di codice fiscale di lunghezza non valida
- non risultano Contact Impresa creati con successo negli artefatti analizzati

## 3. Conclusione generale

Sul perimetro Privati, la migrazione ha prodotto un esito complessivamente consistente con un test realistico in Pre-Produzione: circa il 78% delle righe sorgente arriva alla creazione Contact, il volume dei `BP_NOT_FOUND_IN_ORG` e' spiegabile con il contesto ambiente, mentre i rigetti piu' significativi da monitorare in ottica Prod si concentrano sugli errori di validazione e duplicazione in fase Contact.

Sul perimetro Imprese, il run e' numericamente molto piu' piccolo e il risultato e' quasi interamente assorbito da problemi di eligibility iniziale, con peso dominante del record type BP non coerente.