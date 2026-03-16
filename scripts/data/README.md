# CSV data migration with `sf` CLI

This project includes a reusable wrapper around Salesforce CLI bulk data commands.

Script:

- [Invoke-SfCsvMigration.ps1](/c:/Users/L.Dragovic/Documents/VSCODE/Almaviva/AQP/AQP_UAT/scripts/data/Invoke-SfCsvMigration.ps1)

Supported operations:

- `import`: insert records from a CSV into one object
- `upsert`: insert or update records using `Id` or an external ID field
- `update`: update existing records from a CSV

## Expected CSV format

The CSV headers must match Salesforce API field names.

Examples:

```csv
Name,Phone,Website
Acme Italia,0801234567,https://acme.example
```

```csv
External_Id__c,Name,Status__c
ORD-001,Ordine 1,Attivo
```

## Usage

From the repository root:

```powershell
.\scripts\data\Invoke-SfCsvMigration.ps1 `
  -Operation import `
  -SObject Account `
  -File .\data\csv\accounts.csv
```

```powershell
.\scripts\data\Invoke-SfCsvMigration.ps1 `
  -Operation upsert `
  -SObject AQP_Object__c `
  -File .\data\csv\aqp_object.csv `
  -ExternalId External_Id__c
```

```powershell
.\scripts\data\Invoke-SfCsvMigration.ps1 `
  -Operation update `
  -SObject Contact `
  -File .\data\csv\contacts_to_update.csv `
  -TargetOrg AQP_PROD
```

Optional parameters:

- `-TargetOrg`: defaults to `l.dragovic@aqp.it.uat`
- `-WaitMinutes`: defaults to `5`
- `-LineEnding`: `CRLF` or `LF`
- `-ColumnDelimiter`: `COMMA`, `SEMICOLON`, `TAB`, and others supported by CLI

## Notes

- Use one CSV per Salesforce object.
- For `update`, include the `Id` column.
- For `upsert`, include the external ID column passed with `-ExternalId`.
- If the job exceeds the wait time, the CLI returns the job ID; you can resume it with `sf data import resume`, `sf data upsert resume`, or `sf data update resume`.
