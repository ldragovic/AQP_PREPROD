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