# SF Package Generator

Utility interna per generare un `package.xml` Salesforce a partire dai file modificati in un commit Git.

Alias npm principale: `sf-pkg-gen`

Lo scopo del tool e' semplice:

- leggere un commit, branch o ref Git
- individuare solo i metadata type supportati
- generare un file XML in `manifest/`

Al momento il tool supporta:

- `ApexClass`
- `LightningComponentBundle`
- `AuraDefinitionBundle`

Il tool non prova a risolvere dipendenze funzionali o tecniche. Genera solo i componenti che riesce a riconoscere dai path presenti nel commit.

## File Del Tool

- `build-package-from-commit.js`
  Script principale che legge il commit e genera il `package.xml`
- `install-package-gen.ps1`
  Installer PowerShell per copiare lo script nel repo target e aggiornare `package.json`

## Installazione

Caso tipico: distribuzione tramite zip interno al team.

1. Estrai la cartella del tool in una posizione qualsiasi del PC.
2. Apri un terminale nella root del repo target.
3. Lancia il file `install-package-gen.ps1` dalla cartella appena estratta:

```powershell
powershell -ExecutionPolicy Bypass -File C:\percorso\tool\install-package-gen.ps1
```

Se vuoi, puoi anche indicare esplicitamente il repo target:

```powershell
powershell -ExecutionPolicy Bypass -File C:\percorso\tool\install-package-gen.ps1 -TargetRepoPath C:\percorso\repo
```

L'installer crea o aggiorna:

- copia `build-package-from-commit.js` in `scripts/manifest/`
- aggiorna `package.json`
- aggiunge gli script npm:

```json
"sf-pkg-gen": "node .\\scripts\\manifest\\build-package-from-commit.js"
"manifest:from-commit": "node .\\scripts\\manifest\\build-package-from-commit.js"
```

Per prudenza viene creato anche un file di backup:

```text
package.json.sf-pkg-gen.bak
```

Se verifichi che l'installazione e' corretta, il file `.bak` puo' essere eliminato.

Allo stesso modo, una volta completata l'installazione, la cartella esterna da cui hai lanciato `install-package-gen.ps1` non serve piu' e puo' essere eliminata per pulizia.

## Utilizzo

Dopo l'installazione:

```powershell
npm run sf-pkg-gen -- <sha-o-ref>
```

Esempi:

```powershell
npm run sf-pkg-gen -- 13c9e142
npm run sf-pkg-gen -- RevisioneTesti_260409
npm run sf-pkg-gen -- origin/RevisioneTesti_260409
```

Per scegliere manualmente il nome del file di output:

```powershell
npm run sf-pkg-gen -- 13c9e142 --output manifest\package-20260409.xml
```

Se non specifichi `--output`, il file viene creato in `manifest/` usando il subject del commit come nome file.

## Come Funziona

Lo script esegue chiamate Git sul ref passato, per esempio:

- `git log -1 --format=%s <ref>`
- `git show --name-only --pretty=format: <ref>`

Questo significa che puoi passare:

- hash commit
- branch locale
- branch remoto gia' fetchato
- ref Git validi come `HEAD~1`

## Come Estendere I Type Supportati

La configurazione dei metadata type supportati e' centralizzata nella costante:

```js
const SUPPORTED_METADATA_TYPES = [...]
```

Ogni type e' definito da un oggetto con:

- `typeName`
- `description`
- `extractMember(normalizedPath)`

### Esempio Attuale

```js
{
    typeName: "LightningComponentBundle",
    description: "LWC bundle",
    extractMember(normalizedPath) {
        const match = normalizedPath.match(/^force-app\/main\/default\/lwc\/([^/]+)\//);
        return match ? match[1] : null;
    },
}
```

### Come Aggiungere Un Nuovo Type

Per aggiungere un nuovo metadata type:

1. aggiungi una nuova voce in `SUPPORTED_METADATA_TYPES`
2. definisci una regex o una logica che estragga il member Salesforce corretto dal path del file
3. verifica l'output generato su un commit reale

### Esempio StaticResource

```js
{
    typeName: "StaticResource",
    description: "Static resource",
    extractMember(normalizedPath) {
        const match = normalizedPath.match(/^force-app\/main\/default\/staticresources\/([^/]+)\.resource(?:-meta\.xml)?$/);
        return match ? match[1] : null;
    },
}
```

### Nota Importante

Non tutti i metadata type sono semplici come LWC, Aura o Apex. Alcuni casi potrebbero richiedere logiche diverse, per esempio:

- file unici che rappresentano piu' elementi funzionali
- metadata con naming non ricavabile direttamente dal nome file
- tipi che richiedono filtri o normalizzazioni aggiuntive

Per questo motivo e' meglio aggiungere un type alla volta e testarlo su commit reali.

## Limiti Attuali

- non risolve dipendenze tra metadata
- non controlla se il package risultante e' semanticamente completo
- non cerca per message del commit: usa ref Git risolvibili
- se due commit hanno lo stesso subject e non usi `--output`, il nome file generato puo' collidere

## Verifica E Deploy

Una volta generato il file:

```powershell
sf project deploy start -x manifest\nomefile.xml -o <org-alias> --dry-run -l NoTestRun -w 30
```

Se la validazione va bene:

```powershell
sf project deploy start -x manifest\nomefile.xml -o <org-alias> -l NoTestRun -w 30
```

## Quando Usarlo

Utile quando serve:

- fare un deploy mirato a partire da un commit
- estrarre rapidamente bundle LWC, Aura e classi Apex toccati da una modifica
- preparare un manifest di partenza da rifinire manualmente

Meno utile quando serve un rilascio completo che includa molti metadata type non ancora supportati.
