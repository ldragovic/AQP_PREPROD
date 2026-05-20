# AGENTS.md — Guida Operativa MyAQP

> Contesto essenziale per agenti AI che operano sul portale clienti MyAQP (AQP).  
> Leggi questo file prima di qualsiasi intervento. Non duplicare ciò che puoi derivare dal codice.

---

## 1. Progetto

**MyAQP** è il portale self-service clienti di Acquedotto Pugliese S.p.A., sviluppato da Almaviva su **Salesforce Experience Cloud (LWR)**.

- **Tipo:** Salesforce DX — `force-app/main/default/`
- **Frontend:** Lightning Web Components (LWC) — ~180 componenti, tutti in `force-app/main/default/lwc/`
- **Backend:** Apex Classes + Flows + Vlocity/OmniStudio Integration Procedures
- **Ambiente corrente:** UAT (`AQP_UAT`)

---

## 2. Testi e Traduzioni — Come Funziona

I testi visibili nel portale sono gestiti tramite **Custom Label** Salesforce.

- Ogni label ha un valore **inglese** (nome tecnico + testo EN) e una **traduzione italiana**
- I componenti LWC importano le label in inglese; Salesforce le risolve in italiano a runtime in base alla lingua dell'utente
- **Non esistono testi hardcoded** direttamente nell'HTML dei componenti (salvo rarissime eccezioni)

### File da conoscere

| File                | Percorso                                                      | Contenuto                           |
| ------------------- | ------------------------------------------------------------- | ----------------------------------- |
| Custom Labels       | `force-app/main/default/labels/CustomLabels.labels-meta.xml`  | Tutte le label (nome + valore EN)   |
| Traduzione IT       | `force-app/main/default/translations/it.translation-meta.xml` | Traduzioni italiane delle label     |
| Manifest labels     | `manifest/CustomLabel.xml`                                    | Deploy mirato label modificate      |
| Manifest traduzioni | `manifest/ittranslation.xml`                                  | Deploy mirato traduzioni modificate |

### Regole operative sui testi

- **Non creare** nuove custom label — usa solo quelle esistenti
- **Non modificare** i file sorgente (`CustomLabels.labels-meta.xml`, `it.translation-meta.xml`) direttamente: scrivi solo i file manifest in `/manifest/`
- I manifest devono contenere **solo le entry da aggiornare** (non il file completo)
- Verifica sempre il testo corrente prima di proporre una modifica
- Controlla encoding degli accenti italiani nell'output

### Formato manifest

`/manifest/CustomLabel.xml`:

```xml
<?xml version="1.0" encoding="UTF-8" ?>
<CustomLabels xmlns="http://soap.sforce.com/2006/04/metadata">
  <labels>
    <fullName>NOME_LABEL</fullName>
    <language>en_US</language>
    <protected>false</protected>
    <shortDescription>uguale al fullname</shortDescription>
    <value>testo inglese aggiornato</value>
  </labels>
</CustomLabels>
```

`/manifest/ittranslation.xml`:

```xml
<?xml version="1.0" encoding="UTF-8" ?>
<Translations xmlns="http://soap.sforce.com/2006/04/metadata">
  <customLabels>
    <label>testo italiano aggiornato</label>
    <name>NOME_LABEL</name>
  </customLabels>
</Translations>
```

---

## 3. Componenti LWC — Lista di Riferimento

Questi sono i componenti su cui si concentra la quasi totalità degli interventi sul portale MyAQP.

```
aQP_MobileLwcTemplate
aQP_PC_AlertForteConsumi
aQP_PC_AutoLettura
aQP_PC_BollettaMail
aQP_PC_BonusIdrico
aQP_PC_BreadcrumbMenu
aQP_PC_CommunityLayout
aQP_PC_ContactsVerify
aQP_PC_CreaAnagraficaBpCa
aQP_PC_CredentialRecovery
aQP_PC_CustomLookupAteco
aQP_PC_CustomStyleLoader
aQP_PC_Custom_Header
aQP_PC_Documenti
aQP_PC_DomiciliazioneLwc
aQP_PC_DynamicBoxesCmp
aQP_PC_EmailRecovery
aQP_PC_EsitoReg
aQP_PC_EsitoUpdatePW
aQP_PC_EstrattoConto
aQP_PC_EventCardLwc
aQP_PC_EventCarouselLwc
aQP_PC_Footer
aQP_PC_FornitureListLwc
aQP_PC_InfoMessageBoxLwc
aQP_PC_Innovazione
aQP_PC_Innovazione_UltDett
aQP_PC_LoginForm
aQP_PC_LoginReCaptchaV3
aQP_PC_Maintenance
aQP_PC_NC_UltDett
aQP_PC_NuovoAllaccio
aQP_PC_NuovoAllaccio_UltDett
aQP_PC_NuovoContratto
aQP_PC_PasswordCreate
aQP_PC_PasswordRecovery
aQP_PC_PasswordUpdate
aQP_PC_PhoneVerify
aQP_PC_PresaAppuntamento
aQP_PC_PrivacyPolicy
aQP_PC_ProfileSelection
aQP_PC_QuietanzaPagamento
aQP_PC_ReactivateUser
aQP_PC_Recesso
aQP_PC_ReclamoDisassociazione
aQP_PC_RecordDetailCardLwc
aQP_PC_RecordInfoCardLwc
aQP_PC_RecordTilesCmp
aQP_PC_RecoverySelection
aQP_PC_RedirectVerificaDati
aQP_PC_RegistrationContainer
aQP_PC_RegistrationForm
aQP_PC_RichiestaRimborso
aQP_PC_RipartizioneImporti
aQP_PC_Segnalazione_Allaccio_Abusivo
aQP_PC_SelectBP
aQP_PC_SelezionaUtenza
aQP_PC_StampaPianoRateizzo
aQP_PC_TaxData
aQP_PC_VarDatiAnaProcessLwc
aQP_PC_VerificaPressione
aQP_PC_VisuraRequiredInfo
aQP_PC_Voltura
aQP_PC_Voltura_UltDett
aQP_PC_WidgetCommerciali
aQP_PC_WidgetServiziLwc
aQP_PC_esitoPagamento
aQP_PC_selectableCardList
aQP_PC_selezionaBozza
aQP_VerificaPuntoMap
aQP_lwrToastService
aQP_urlUtils
aqpPcCancellaProfilo
aqpPcModificaDatiAnagrafici
aqpPcModificaEmail
aqpPcModificaPassword
aqpPcMyAqpTabs
aqpPcPrivacyEConsensi
aqp_PC_AndamentoConsumi
aqp_PC_VerificaContatore
aqp_PC_associaBp
aqp_PC_rateizzazione
aqp_PC_variazioneNucleoFamiliare
aqp_PC_variazioneRecapito
aqp_PC_variazioneTipoUsoDomestico
aqp_Pc_HomePage
aqp_dissociaBP
aqp_pc_andamentoConsumiGraph
aqp_pc_bollWeb
aqp_PC_wizardCreateAccount
```

---

## 3bis. Componenti LWC — Wizard di processo

Questi sono i componenti che definiscono i wizard di processo che vengono utilizzati per la creazione dei case dal portale MyAQP.

# Functional Map - MYAQP Portal

Mappa funzionale costruita leggendo i file LWC in `force-app/main/default/lwc/*/*.js`.

## aQP_PC_DomiciliazioneLwc

Funzione: attivazione, revoca o aggiornamento domiciliazione bancaria del contratto.
Tassonomia: `Domiciliazione - Servizi - Autorizzazione` / `Domiciliazione - Servizi - Revoca`.
Wizard: 4 step.
Indizi frequenti: domiciliazione bancaria, IBAN, banca, revoca domiciliazione, aggiorna domiciliazione, autorizzazione addebito.

## aQP_PC_NuovoContratto

Funzione: richiesta di nuova somministrazione con nuovo contratto, inclusi controlli preliminari e documentazione.
Tassonomia: `Contrattualistica - Nuova Somministrazione - Nuovo Contratto`.
Wizard: 5 step.
Indizi frequenti: nuovo contratto, nuova somministrazione, dettaglio allaccio, dati personali, more details, upload documenti, morosita, check nuovo allaccio.

## aQP_PC_Innovazione

Funzione: innovazione contrattuale con varianti con/senza preventivo e raccolta dati tecnici.
Tassonomia: default `Contrattualistica - Innovazione - Senza preventivo`, con switch anche a `Contrattualistica - Innovazione - Con preventivo`.
Wizard: 4 step principali con sotto-flussi tecnici.
Indizi frequenti: innovazione, preventivo, lettura contatore, recupero lettura, ubicazione impianto, presa appuntamento, cambio moduli, cambio uso fornitura, attivazione allaccio fognario.

## aQP_PC_NuovoAllaccio

Funzione: richiesta nuovo allaccio idrico con dati tecnici, ubicazione impianto e allegati specifici.
Tassonomia: `Contrattualistica - Nuova Somministrazione - Nuovo Allaccio`.
Wizard: 6 step.
Indizi frequenti: nuovo allaccio, ubicazione impianto, dati catastali, tipo scarico, appuntamento, richiesta di nuovo allaccio, BP/CA, documenti tecnici.

## aQP_PC_Voltura

Funzione: voltura contrattuale con gestione subentro, controlli morosità e documenti obbligatori.
Tassonomia: `Contrattualistica - Voltura - Servizio`.
Wizard: 5 step logici (con label path fino a 7).
Indizi frequenti: voltura, contratto da volturare, BP entrante, CA entrante, lettura annua, data lettura, morosita totale/parziale/no, data accollo, documenti voltura.

## aqp_PC_rateizzazione

Funzione: processo di rateizzazione fatture con selezione fatture, modello PDR e numero rate.
Tassonomia: `Fatturazione - Fattura- Rateizzazione`.
Wizard: 5 step logici.
Indizi frequenti: rateizzazione, fatture rateizzabili, piano PDR, modello PDR, numero rate, acconto/con acconto, importo residuo, annulla piano, validate contract rateizzazione.

## aQP_PC_Recesso

Funzione: richiesta di recesso del servizio/contratto con verifica contatti tramite OTP.
Tassonomia: `Contrattualistica - Recesso - Servizio`.
Wizard: 5 step.
Indizi frequenti: recesso, cessazione servizio, OTP, conferma telefono, recap dati recesso.

## aqp_PC_variazioneRecapito

Funzione: variazione recapito bolletta/comunicazioni.
Tassonomia: `Variazione – Recapito – Recapito`.
Wizard: 4 step.
Indizi frequenti: variazione recapito, indirizzo recapito, motivazione richiesta, modifica recapito, case description con nuovo recapito.

## aQP_PC_VarDatiAnaProcessLwc

Funzione: variazione dati anagrafico-fiscali del cliente.
Tassonomia: `Variazione – Dati Fiscali – CF/P.IVA`.
Wizard: 5 step.
Indizi frequenti: variazione dati anagrafici, codice fiscale, partita IVA, persona fisica/giuridica, conferma dati fiscali.

## aqp_PC_variazioneNucleoFamiliare

Funzione: aggiornamento numero componenti nucleo familiare (anche per ISEE/DSU).
Tassonomia: `Variazione - Componenti Nucleo Familiare - Numero`.
Wizard: 4 step.
Indizi frequenti: nucleo familiare, numero componenti, componenti ISEE DSU, variazione componenti, uso domestico residente/non residente.

## aqp_PC_variazioneTipoUsoDomestico

Funzione: variazione tipo uso domestico (residente/non residente) con aggiornamento dati correlati.
Tassonomia: nel codice usa `Variazione - Componenti Nucleo Familiare - Numero` (stesso ramo tassonomico del nucleo familiare).
Wizard: 4 step.
Indizi frequenti: tipo uso domestico, residente, non residente, tipo uso precedente, numero componenti, bonus/ISEE.

## aQP_PC_StampaPianoRateizzo

Funzione: richiesta stampa piano di rateizzo/PdR con validazioni e OTP.
Tassonomia: `Fatturazione - PdR - Stampa PdR`.
Wizard: 4 step.
Indizi frequenti: stampa PdR, piano rateizzo, documento piano rate, OTP, conferma recapito.

## aQP_PC_QuietanzaPagamento

Funzione: richiesta quietanza/situazione pagamenti su fatture.
Tassonomia: `Informazione - Fattura - Situazione Pagamenti`.
Wizard: 4 step.
Indizi frequenti: quietanza pagamento, situazione pagamenti, fattura pagata/non pagata, richiesta attestazione.

## aQP_PC_RichiestaRimborso

Funzione: richiesta rimborso commerciale con dati IBAN/intestatario e recap completo.
Tassonomia: `Fatturazione - Rimborso Commerciale - Emissione Rimborso`.
Wizard: 5 step.
Indizi frequenti: rimborso, protocollo richiesta, IBAN conto, intestatario coincidente, CF/PIVA intestatario, recapito intestatario, emissione rimborso.

## aQP_PC_VerificaPressione

Funzione: richiesta verifica livello pressione con dati contatto, appuntamento e OTP.
Tassonomia: `Verifica - Livello - Pressione`.
Wizard: 4 step.
Indizi frequenti: verifica pressione, livello pressione, data proposta appuntamento, richiedente presente, telefono, OTP, motivazione.

## aqp_PC_VerificaContatore

Funzione: richiesta verifica contatore (montato/sostituito) con recupero dati contatore e OTP.
Tassonomia: default `Verifica - Contatore - Montato`, aggiornata dinamicamente in `Verifica - Contatore - [tipoRichiesta]`.
Wizard: 5 step.
Indizi frequenti: verifica contatore, contatore montato, contatore sostituito, matricola, foto misuratore, data appuntamento, presenza richiedente, OTP.

## aQP_PC_Segnalazione_Allaccio_Abusivo

Funzione: form pubblico per segnalazione allaccio abusivo con reCAPTCHA e allegato immagine.
Tassonomia: `Informazione - Di Altra Competenza - Allacci Abusivi`.
Wizard: no wizard multi-step classico (form singolo).
Indizi frequenti: allaccio abusivo, segnalazione anonima, indirizzo evento, descrizione, foto allegata, verifica reCAPTCHA.

---

## 4. Struttura Cartelle Rilevante

```
force-app/main/default/
├── lwc/              ← componenti LWC (una cartella per componente)
├── labels/           ← CustomLabels.labels-meta.xml
├── translations/     ← it.translation-meta.xml, en_US.translation-meta.xml
manifest/
├── CustomLabel.xml   ← manifest deploy label (da creare/aggiornare se ci sono modifiche)
├── ittranslation.xml ← manifest deploy traduzioni IT (da creare/aggiornare se ci sono modifiche)
MISC/
├── AI_prompt/        ← prompt base riutilizzabili (uso manuale)
├── docs/
│   └── segnalazioni_aprile_BSN/  ← file segnalazioni cliente (input analisi)
├── analisi-segnalazioni/         ← output analisi segnalazioni (generato da skill)
```

---

## 5. Skill Disponibili

| Skill                | Invocazione                          | Scopo                                                                |
| -------------------- | ------------------------------------ | -------------------------------------------------------------------- |
| Analisi segnalazioni | `/analizza-segnalazioni <path-file>` | Analizza un file di segnalazioni cliente e produce task list + stime |
| Modifica testi       | `/modifica-testi <istruzione>`       | Individua le label coinvolte e prepara i manifest di deploy          |

---

## 6. Vincoli Operativi

- **Non usare `sf` CLI per scrittura** — solo lettura
- **Non usare `git` per modifiche** — solo lettura/status
- **Non creare nuove custom label**
- **Non modificare logiche di processo** salvo richiesta esplicita
- Quando una segnalazione richiede sia modifiche testo che modifiche codice, tratta i due tipi separatamente nell'output
