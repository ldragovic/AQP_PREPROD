# Report Migrazione Produzione AQP

## Contesto

La presente analisi riassume la procedura di migrazione eseguita in Produzione sul perimetro utenti Impresa e utenti Privati.

L'ordine di esecuzione e' stato il seguente:

1. migrazione Imprese
2. migrazione Privati - primo run
3. migrazione Privati - secondo run dedicato ai casi inizialmente bloccati da logiche di duplicazione

Le sorgenti oggetto della procedura sono state:

- `Imprese_PROD.csv` per il perimetro Imprese
- `Privati_PROD.csv` per il primo run Privati
- `Privati_PROD_retry_duplicates.csv` per il secondo run Privati dedicato ai casi da riesaminare

Il secondo run Privati e' stato eseguito per completare la lavorazione dei casi coerenti con i requisiti progettuali ma inizialmente fermati da controlli di potenziale duplicazione. La consuntivazione finale dei Privati riportata in questo documento considera i due run in modo consolidato, senza duplicare i conteggi.

## Executive Summary

### Imprese

- righe sorgente elaborate: 229
- anagrafiche arrivate alla creazione Contact: 2
- Contact creati: 0
- scarti complessivi: 229
- durata complessiva: circa 0h 0m 7s

L'esito del perimetro Imprese e' stato fortemente condizionato dalla qualifica del Business Partner di riferimento: quasi tutti gli scarti si concentrano infatti prima della creazione del Contact.

### Privati

- righe sorgente originali: 70.940
- Contact creati a consuntivo finale: 63.091
- utenze portale create a consuntivo finale: 63.091
- scarti finali consolidati: 7.849
- incidenza finale degli scarti sul perimetro originario: 11,1%
- durata complessiva dei due run: circa 19h 53m 0s

Sul perimetro Privati, il primo run ha gia' consentito la creazione di 58.934 Contact e 58.934 utenze portale. All'interno degli scarti del primo run, 4.419 casi erano riconducibili a logiche di potenziale duplicazione; tali casi sono stati ripresi con un secondo run dedicato, che ha permesso di completare correttamente 4.157 ulteriori anagrafiche, pari al 94,1% del perimetro riesaminato.

Il quadro finale dei Privati evidenzia quindi un esito complessivo positivo, con un tasso di completamento pari all'88,9% del perimetro originario.

## 1. Migrazione Imprese

## 1.1 Volumi complessivi

- righe sorgente: 229
- anagrafiche con Business Partner idoneo alla creazione Contact: 2
- Contact creati: 0
- scarti complessivi: 229

L'incidenza delle anagrafiche effettivamente arrivate alla creazione Contact e' pari allo 0,9% del totale. Nessun Contact Impresa risulta creato a consuntivo.

## 1.2 Clusterizzazione degli scarti

Totale scarti: 229

- Business Partner trovato ma associato a tipologia non coerente con il perimetro Impresa: 223 casi, 97,4%
- Business Partner trovato ma escluso per assenza sia di Codice Fiscale sia di Partita IVA (`BP_FOUND_EXCLUDED_BY_FILTERS`): 3 casi, 1,3%
- Business Partner non trovato in organizzazione (`BP_NOT_FOUND_IN_ORG`): 1 caso, 0,4%
- errore di validazione per lunghezza del Codice Fiscale non valida in creazione Contact: 2 casi, 0,9%

## 1.3 Lettura sintetica

Il perimetro Imprese presenta un blocco quasi interamente concentrato nella fase di recupero e verifica del Business Partner. Il cluster dominante riguarda Business Partner esistenti ma non coerenti con il perimetro funzionale atteso.

I casi `BP_NOT_FOUND_IN_ORG`, pur numericamente molto limitati, devono essere letti come anomalie reali da analizzare. I casi `BP_FOUND_EXCLUDED_BY_FILTERS` corrispondono invece a Business Partner trovati ma esclusi perche' privi sia di Codice Fiscale sia di Partita IVA.

## 2. Migrazione Privati

## 2.1 Volumi complessivi consolidati

- righe sorgente originali: 70.940
- Contact creati a consuntivo finale: 63.091
- utenze portale create a consuntivo finale: 63.091
- scarti finali consolidati: 7.849

Indicatori sintetici:

- quota di completamento finale del perimetro originario: 88,9%
- incidenza finale degli scarti: 11,1%

## 2.2 Dettaglio funzionale dei due run

### Primo run

- righe sorgente elaborate: 70.940
- anagrafiche arrivate alla creazione Contact: 70.477
- Contact creati: 58.934
- utenze portale create: 58.934
- scarti del run: 12.006

Nel primo run e' stata completata la parte principale della migrazione. La procedura ha pero' evidenziato 4.419 casi bloccati da logiche di potenziale duplicazione, pari al 6,2% del perimetro originario e al 36,8% degli scarti del primo run.

### Secondo run dedicato ai casi di duplicazione

- righe riesaminate: 4.419
- Contact creati: 4.157
- utenze portale create: 4.157
- scarti residui del run: 262

Il secondo run ha permesso di chiudere correttamente il 94,1% del perimetro riesaminato. I 262 casi residui rappresentano il 5,9% del secondo run dedicato.

## 2.3 Numeri per fase

### Fase 0 - Recupero e verifica dei Business Partner

#### Primo run

- posizioni sorgente analizzate: 70.940
- posizioni idonee alla fase successiva: 70.477
- scarti iniziali: 463

Distribuzione degli scarti iniziali del primo run:

- Business Partner trovato ma associato a tipologia non coerente con il perimetro Privati: 451 casi
- Business Partner non trovato in organizzazione (`BP_NOT_FOUND_IN_ORG`): 11 casi
- Business Partner trovato ma escluso per assenza sia di Codice Fiscale sia di Partita IVA (`BP_FOUND_EXCLUDED_BY_FILTERS`): 1 caso

#### Secondo run

- posizioni riesaminate: 4.419
- posizioni idonee alla fase successiva: 4.419
- scarti iniziali: 0

### Fase 1 - Preparazione e creazione dei Contact

#### Primo run

- Contact preparati: 70.477
- Contact creati: 58.934
- Contact non creati: 11.543

#### Secondo run

- Contact preparati: 4.419
- Contact creati: 4.157
- Contact non creati: 262

### Fase 3 - Creazione delle utenze portale

A consuntivo finale risultano create 63.091 utenze portale, in coerenza con i 63.091 Contact creati complessivamente sul perimetro Privati. Nella lettura finale consolidata non risultano scarti funzionali residui su questa fase.

## 2.4 Clusterizzazione degli scarti Privati

La distribuzione seguente rappresenta il quadro finale consolidato, cioe' gli scarti effettivamente residui dopo il completamento del secondo run dedicato.

Totale scarti finali consolidati: 7.849

- email duplicata: 4.363 casi, 55,6%
- incoerenza tra Codice Fiscale e anagrafica: 2.822 casi, 36,0%
- Business Partner trovato ma associato a tipologia non coerente con il perimetro Privati: 451 casi, 5,7%
- email duplicata con contestuale incoerenza anagrafica: 149 casi, 1,9%
- lunghezza del Codice Fiscale non valida: 26 casi, 0,3%
- Codice Fiscale non valido: 13 casi, 0,2%
- Business Partner non trovato in organizzazione (`BP_NOT_FOUND_IN_ORG`): 11 casi, 0,1%
- telefono obbligatorio mancante: 9 casi, 0,1%
- altri errori di validazione: 4 casi, 0,1%
- Business Partner trovato ma escluso per assenza sia di Codice Fiscale sia di Partita IVA (`BP_FOUND_EXCLUDED_BY_FILTERS`): 1 caso, 0,0%

## 2.5 Lettura funzionale degli scarti

Il quadro degli scarti finali Privati e' dominato da due famiglie di problemi:

- conflitti su email, che da soli rappresentano oltre la meta' degli scarti finali
- incoerenze fra Codice Fiscale e dati anagrafici, che rappresentano poco piu' di un terzo del totale

Le anomalie legate alla reperibilita' o alla qualifica del Business Partner sono molto piu' contenute in valore assoluto, ma i casi `BP_NOT_FOUND_IN_ORG` devono essere considerati problemi reali da analizzare. I casi `BP_FOUND_EXCLUDED_BY_FILTERS` corrispondono invece a Business Partner trovati ma esclusi perche' privi sia di Codice Fiscale sia di Partita IVA.

La lavorazione dedicata ai casi inizialmente bloccati da logiche di duplicazione ha avuto un impatto rilevante sul risultato complessivo: senza il secondo run, il volume di scarti finali sarebbe rimasto sensibilmente piu' alto.

## 2.6 Tempi di esecuzione

- durata migrazione Imprese: circa 0h 0m 7s
- durata Privati - primo run: circa 18h 33m 54s
- durata Privati - secondo run dedicato: circa 1h 19m 6s
- durata complessiva Privati: circa 19h 53m 0s
- durata complessiva dell'intera procedura di Produzione: circa 19h 53m 7s

## 2.7 Lettura sintetica

La migrazione Privati si e' chiusa con un esito complessivamente positivo e con un volume finale di completamento vicino al 90% del perimetro originario. Il secondo run dedicato ha consentito di recuperare gran parte dei casi inizialmente bloccati da logiche di duplicazione, riducendo in modo sensibile il peso complessivo degli scarti.

Gli scarti finali residui restano concentrati soprattutto su problemi di univocita' dell'email e su incoerenze anagrafiche rispetto al Codice Fiscale. Per il cliente, questi sono i due cluster da leggere come piu' rilevanti per consistenza numerica e impatto sul totale.

## 3. Considerazioni finali

La procedura di migrazione in Produzione presenta due quadri molto diversi.

Sul perimetro Imprese, gli scarti sono quasi totalmente concentrati nella verifica preliminare del Business Partner e dipendono in larga prevalenza dalla non coerenza della tipologia associata al Business Partner stesso.

Sul perimetro Privati, invece, la procedura ha raggiunto un esito finale ampiamente positivo, con 63.091 anagrafiche portate a completamento. La lettura degli scarti finali evidenzia che i cluster piu' rilevanti per il cliente sono:

- email duplicate
- incoerenze tra Codice Fiscale e anagrafica
- casi residuali di Business Partner con tipologia non coerente o non reperibile

In sintesi, il risultato complessivo mostra che il principale elemento di attenzione non e' legato alla creazione delle utenze portale, ma alla qualita' e alla coerenza del dato anagrafico e identificativo nelle posizioni rimaste escluse dal completamento.