# Quickstart migrator da CMD

Apri `cmd`, vai nella root del repo e attiva il venv:

```bat
cd /d C:\Users\L.Dragovic\Documents\VSCODE\Almaviva\AQP\AQP_PREPROD
.venv\Scripts\activate
```

Login Salesforce CLI e verifica org target:

```bat
sf org login web --instance-url https://test.salesforce.com --alias l.dragovic@aqp.it.preprod --set-default
sf org display --target-org l.dragovic@aqp.it.preprod
```

Metti i CSV sorgenti in `MIGRATION-TOOL\scripts\input\`.
Se usi i nomi di default: `Privati_refactoredCSV_test.csv` per Privati, `Imprese_refactoredCSV_test.csv` per Imprese. Se usi un altro nome, passa `--input`.

Privati, primo test e poi esecuzione completa:

```bat
python MIGRATION-TOOL\scripts\migrator.py --phase phase1-test --limit 5
python MIGRATION-TOOL\scripts\migrator.py --phase all
```

Imprese, primo test e poi esecuzione completa:

```bat
python MIGRATION-TOOL\scripts\migrator_imprese.py --phase phase1-test --limit 5
python MIGRATION-TOOL\scripts\migrator_imprese.py --phase all
```

Se vuoi usare un file diverso da quello di default:

```bat
python MIGRATION-TOOL\scripts\migrator.py --phase phase1-test --limit 5 --input MIGRATION-TOOL\scripts\input\Imprese_officina.csv

python MIGRATION-TOOL\scripts\migrator_imprese.py --phase phase1-test --limit 5 --input MIGRATION-TOOL\scripts\input\mio_file.csv
```

Produzione con autenticazione JWT:

- non serve login `sf` interattivo
- usa `--auth-mode jwt`
- il token viene ottenuto e rinnovato dal migrator
- il refresh JWT viene eseguito tramite `MIGRATION-TOOL\refreshTokenPROD.ps1`
- lo script PowerShell rigenera il JWT firmato a runtime e restituisce `accessToken` e `instanceUrl`
- in modalita' `jwt` il `--target-org` non e' necessario per l'autenticazione Prod

Privati, test e run completo in produzione:

```bat
python MIGRATION-TOOL\scripts\migrator.py --auth-mode jwt --phase phase1-test --limit 5 --input MIGRATION-TOOL\scripts\input\Privati_officina.csv
python MIGRATION-TOOL\scripts\migrator.py --auth-mode jwt --phase all --input MIGRATION-TOOL\scripts\input\Privati_officina.csv
```

Imprese, test e run completo in produzione:

```bat
python MIGRATION-TOOL\scripts\migrator_imprese.py --auth-mode jwt --phase phase1-test --limit 5 --input MIGRATION-TOOL\scripts\input\Imprese_officina.csv
python MIGRATION-TOOL\scripts\migrator_imprese.py --auth-mode jwt --phase all --input MIGRATION-TOOL\scripts\input\Imprese_officina.csv
```

Ripresa polling di un job bulk in produzione:

```bat
python MIGRATION-TOOL\scripts\migrator.py --auth-mode jwt --phase resume-poll --input MIGRATION-TOOL\scripts\input\Privati_officina.csv
python MIGRATION-TOOL\scripts\migrator_imprese.py --auth-mode jwt --phase resume-poll --input MIGRATION-TOOL\scripts\input\Imprese_officina.csv
```
