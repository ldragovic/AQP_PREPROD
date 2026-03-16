const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const DEFAULTS = {
  targetOrg: 'l.dragovic@aqp.it.uat',
  inputFile: path.resolve('MISC/data-migration/input/Test_FC.csv'),
  okFile: path.resolve('MISC/data-migration/output/TEST_FC_OK.csv'),
  rejectFile: path.resolve('MISC/data-migration/rejects/TEST_FC_KO.csv'),
  chunkSize: 100,
  pollIntervalMs: 4000,
  pollTimeoutMs: 10 * 60 * 1000,
  execute: false,
};

function parseArgs(argv) {
  const options = { ...DEFAULTS };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];

    if (arg === '--execute') {
      options.execute = true;
    } else if (arg === '--target-org') {
      options.targetOrg = argv[i + 1];
      i += 1;
    } else if (arg === '--input') {
      options.inputFile = path.resolve(argv[i + 1]);
      i += 1;
    } else if (arg === '--ok') {
      options.okFile = path.resolve(argv[i + 1]);
      i += 1;
    } else if (arg === '--rejects') {
      options.rejectFile = path.resolve(argv[i + 1]);
      i += 1;
    } else if (arg === '--chunk-size') {
      options.chunkSize = Number.parseInt(argv[i + 1], 10);
      i += 1;
    } else if (arg === '--help' || arg === '-h') {
      printHelp();
      process.exit(0);
    } else {
      throw new Error(`Unknown argument: ${arg}`);
    }
  }

  if (!Number.isInteger(options.chunkSize) || options.chunkSize <= 0) {
    throw new Error('--chunk-size must be a positive integer.');
  }

  return options;
}

function printHelp() {
  console.log(`Usage:
  node .\\scripts\\data\\migrate-alert-forti-consumi.js [options]

Options:
  --execute              Executes the Account update. Without this flag, runs in dry-run mode.
  --target-org <alias>   Salesforce org alias or username. Default: ${DEFAULTS.targetOrg}
  --input <path>         Input CSV path. Default: ${DEFAULTS.inputFile}
  --ok <path>            Success CSV output path. Default: ${DEFAULTS.okFile}
  --rejects <path>       Reject CSV output path. Default: ${DEFAULTS.rejectFile}
  --chunk-size <n>       Number of values per SOQL IN query. Default: ${DEFAULTS.chunkSize}
  --help, -h             Show this help.
`);
}

function parseDelimited(text, delimiter) {
  const rows = [];
  let current = [];
  let value = '';
  let inQuotes = false;

  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    const next = text[i + 1];

    if (char === '"') {
      if (inQuotes && next === '"') {
        value += '"';
        i += 1;
      } else {
        inQuotes = !inQuotes;
      }
      continue;
    }

    if (!inQuotes && char === delimiter) {
      current.push(value);
      value = '';
      continue;
    }

    if (!inQuotes && char === '\n') {
      current.push(value.replace(/\r$/, ''));
      rows.push(current);
      current = [];
      value = '';
      continue;
    }

    value += char;
  }

  if (value.length > 0 || current.length > 0) {
    current.push(value.replace(/\r$/, ''));
    rows.push(current);
  }

  return rows.filter((row) => row.length > 0 && !(row.length === 1 && row[0] === ''));
}

function csvEscape(value, delimiter) {
  if (value === null || value === undefined) {
    return '';
  }

  const stringValue = String(value);
  const mustQuote =
    stringValue.includes('"') ||
    stringValue.includes('\n') ||
    stringValue.includes('\r') ||
    stringValue.includes(delimiter);

  if (!mustQuote) {
    return stringValue;
  }

  return `"${stringValue.replace(/"/g, '""')}"`;
}

function writeCsv(filePath, headers, records, delimiter) {
  const lines = [headers.map((header) => csvEscape(header, delimiter)).join(delimiter)];
  for (const record of records) {
    lines.push(headers.map((header) => csvEscape(record[header], delimiter)).join(delimiter));
  }

  fs.mkdirSync(path.dirname(filePath), { recursive: true });
  fs.writeFileSync(filePath, `${lines.join('\r\n')}\r\n`, 'utf8');
}

function readInputRows(inputFile) {
  const content = fs.readFileSync(inputFile, 'utf8');
  const parsed = parseDelimited(content, ';');

  if (parsed.length === 0) {
    throw new Error(`Input file is empty: ${inputFile}`);
  }

  const headers = parsed[0];
  const rows = parsed.slice(1).map((values, index) => {
    const record = {};
    headers.forEach((header, headerIndex) => {
      record[header] = values[headerIndex] ?? '';
    });

    return {
      rowNumber: index + 2,
      raw: record,
      vertrag: (record.VERTRAG || '').trim(),
      cellulare: (record.CELLULARE || '').trim(),
    };
  });

  return { headers, rows };
}

function chunkArray(items, chunkSize) {
  const chunks = [];
  for (let i = 0; i < items.length; i += chunkSize) {
    chunks.push(items.slice(i, i + chunkSize));
  }
  return chunks;
}

function sfJson(args) {
  const command = ['sf', ...args, '--json'].join(' ');
  const output = execSync(command, {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'pipe'],
    shell: true,
  });
  return JSON.parse(output);
}

function getOrgCredentials(targetOrg) {
  const response = sfJson(['org', 'display', '--target-org', targetOrg]);
  return response.result;
}

async function restRequest(credentials, method, requestPath, options = {}) {
  const url = `${credentials.instanceUrl}${requestPath}`;
  const headers = {
    Authorization: `Bearer ${credentials.accessToken}`,
    ...options.headers,
  };

  const response = await fetch(url, {
    method,
    headers,
    body: options.body,
  });

  const text = await response.text();
  if (!response.ok) {
    throw new Error(`HTTP ${response.status} on ${requestPath}: ${text}`);
  }

  if (options.raw) {
    return text;
  }

  return text ? JSON.parse(text) : {};
}

function soqlEscape(value) {
  return String(value).replace(/\\/g, '\\\\').replace(/'/g, "\\'");
}

async function queryContracts(credentials, values, chunkSize) {
  const byVertrag = new Map();
  const uniqueValues = [...new Set(values.filter(Boolean))];

  for (const chunk of chunkArray(uniqueValues, chunkSize)) {
    const inClause = chunk.map((value) => `'${soqlEscape(value)}'`).join(', ');
    const soql = `SELECT Id, AccountId, AQP_Numero_Contratto__c FROM Contract WHERE AQP_Numero_Contratto__c IN (${inClause})`;
    const query = encodeURIComponent(soql);
    const response = await restRequest(
      credentials,
      'GET',
      `/services/data/v${credentials.apiVersion}/query?q=${query}`
    );

    for (const record of response.records || []) {
      const key = record.AQP_Numero_Contratto__c;
      if (!byVertrag.has(key)) {
        byVertrag.set(key, []);
      }
      byVertrag.get(key).push(record);
    }
  }

  return byVertrag;
}

async function queryExistingAccounts(credentials, accountIds, chunkSize) {
  const existing = new Set();
  const uniqueIds = [...new Set(accountIds.filter(Boolean))];

  for (const chunk of chunkArray(uniqueIds, chunkSize)) {
    const inClause = chunk.map((value) => `'${soqlEscape(value)}'`).join(', ');
    const soql = `SELECT Id FROM Account WHERE Id IN (${inClause})`;
    const query = encodeURIComponent(soql);
    const response = await restRequest(
      credentials,
      'GET',
      `/services/data/v${credentials.apiVersion}/query?q=${query}`
    );

    for (const record of response.records || []) {
      existing.add(record.Id);
    }
  }

  return existing;
}

function buildProcessingPlan(rows, contractsByVertrag, existingAccountIds) {
  const rejects = [];
  const updates = [];

  for (const row of rows) {
    if (!row.vertrag) {
      rejects.push(buildReject(row, 'INVALID_INPUT', 'VERTRAG_EMPTY'));
      continue;
    }

    const contracts = contractsByVertrag.get(row.vertrag) || [];
    if (contracts.length === 0) {
      rejects.push(buildReject(row, 'CONTRACT_NOT_FOUND'));
      continue;
    }

    if (contracts.length > 1) {
      rejects.push(buildReject(row, 'DUPLICATE_CONTRACT'));
      continue;
    }

    const contract = contracts[0];
    if (!contract.AccountId || !existingAccountIds.has(contract.AccountId)) {
      rejects.push(buildReject(row, 'ACCOUNT_NOT_FOUND'));
      continue;
    }

    updates.push({
      row,
      accountId: contract.AccountId,
      updateRecord: {
        Id: contract.AccountId,
        AQP_Canale_Alert_Forti_Consumi__c: 'SMS',
        AQP_Cellulare_Alert_Forti_Consumi__c: row.cellulare,
        AQP_Stato_Alert_Forti_Consumi__c: 'Attivo',
      },
    });
  }

  return { updates, rejects };
}

function buildReject(row, reason, detail = '') {
  return {
    ...row.raw,
    MOTIVO_ERRORE: reason,
    DETTAGLIO_ERRORE: detail,
    ROW_NUMBER: row.rowNumber,
  };
}

function createUploadCsv(filePath, updates) {
  const headers = [
    'Id',
    'AQP_Canale_Alert_Forti_Consumi__c',
    'AQP_Cellulare_Alert_Forti_Consumi__c',
    'AQP_Stato_Alert_Forti_Consumi__c',
  ];

  writeCsv(
    filePath,
    headers,
    updates.map((item) => item.updateRecord),
    ','
  );
}

async function runBulkUpdate(credentials, uploadCsvPath) {
  const createJobResponse = await restRequest(
    credentials,
    'POST',
    `/services/data/v${credentials.apiVersion}/jobs/ingest`,
    {
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        object: 'Account',
        operation: 'update',
        lineEnding: 'CRLF',
        columnDelimiter: 'COMMA',
      }),
    }
  );

  const jobId = createJobResponse.id;
  const uploadBody = fs.readFileSync(uploadCsvPath, 'utf8');

  await restRequest(
    credentials,
    'PUT',
    `/services/data/v${credentials.apiVersion}/jobs/ingest/${jobId}/batches`,
    {
      headers: { 'Content-Type': 'text/csv' },
      body: uploadBody,
      raw: true,
    }
  );

  await restRequest(
    credentials,
    'PATCH',
    `/services/data/v${credentials.apiVersion}/jobs/ingest/${jobId}`,
    {
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ state: 'UploadComplete' }),
    }
  );

  const startedAt = Date.now();
  while (true) {
    const status = await restRequest(
      credentials,
      'GET',
      `/services/data/v${credentials.apiVersion}/jobs/ingest/${jobId}`
    );

    if (status.state === 'JobComplete') {
      return {
        jobId,
        status,
        successfulResultsCsv: await restRequest(
          credentials,
          'GET',
          `/services/data/v${credentials.apiVersion}/jobs/ingest/${jobId}/successfulResults`,
          { raw: true }
        ),
        failedResultsCsv: await restRequest(
          credentials,
          'GET',
          `/services/data/v${credentials.apiVersion}/jobs/ingest/${jobId}/failedResults`,
          { raw: true }
        ),
        unprocessedRecordsCsv: await restRequest(
          credentials,
          'GET',
          `/services/data/v${credentials.apiVersion}/jobs/ingest/${jobId}/unprocessedrecords`,
          { raw: true }
        ),
      };
    }

    if (status.state === 'Failed' || status.state === 'Aborted') {
      throw new Error(`Bulk job ${jobId} ended with state ${status.state}.`);
    }

    if (Date.now() - startedAt > DEFAULTS.pollTimeoutMs) {
      throw new Error(`Bulk job ${jobId} timed out after ${DEFAULTS.pollTimeoutMs}ms.`);
    }

    await new Promise((resolve) => {
      setTimeout(resolve, DEFAULTS.pollIntervalMs);
    });
  }
}

function mapUpdatesByKey(updates) {
  const map = new Map();
  for (const item of updates) {
    const key = `${item.accountId}||${item.row.cellulare}`;
    if (!map.has(key)) {
      map.set(key, []);
    }
    map.get(key).push(item);
  }
  return map;
}

function shiftByKey(map, id, cellulare) {
  const key = `${id}||${cellulare || ''}`;
  const queue = map.get(key) || [];
  return queue.shift();
}

function parseResultCsv(text) {
  if (!text || !text.trim()) {
    return [];
  }

  const rows = parseDelimited(text, ',');
  if (rows.length === 0) {
    return [];
  }

  const headers = rows[0];
  return rows.slice(1).map((values) => {
    const record = {};
    headers.forEach((header, index) => {
      record[header] = values[index] ?? '';
    });
    return record;
  });
}

function buildFinalOutputs(inputHeaders, preValidationRejects, updates, bulkResult, okFile, rejectFile) {
  const okRows = [];
  const rejectRows = [...preValidationRejects];
  const byKey = mapUpdatesByKey(updates);
  const processedTimestamp = new Date().toISOString();

  for (const row of parseResultCsv(bulkResult.successfulResultsCsv)) {
    const matched = shiftByKey(
      byKey,
      row.Id || row['sf__Id'],
      row.AQP_Cellulare_Alert_Forti_Consumi__c
    );

    if (!matched) {
      continue;
    }

    okRows.push({
      VERTRAG: matched.row.vertrag,
      AccountId: matched.accountId,
      TIMESTAMP: processedTimestamp,
    });
  }

  for (const row of parseResultCsv(bulkResult.failedResultsCsv)) {
    const matched = shiftByKey(
      byKey,
      row.Id || row['sf__Id'],
      row.AQP_Cellulare_Alert_Forti_Consumi__c
    );

    if (!matched) {
      continue;
    }

    rejectRows.push({
      ...matched.row.raw,
      MOTIVO_ERRORE: 'API_ERROR',
      DETTAGLIO_ERRORE: row['sf__Error'] || '',
      ROW_NUMBER: matched.row.rowNumber,
    });
  }

  for (const row of parseResultCsv(bulkResult.unprocessedRecordsCsv)) {
    const matched = shiftByKey(
      byKey,
      row.Id || row['sf__Id'],
      row.AQP_Cellulare_Alert_Forti_Consumi__c
    );

    if (!matched) {
      continue;
    }

    rejectRows.push({
      ...matched.row.raw,
      MOTIVO_ERRORE: 'API_ERROR',
      DETTAGLIO_ERRORE: row['sf__Error'] || 'UNPROCESSED_RECORD',
      ROW_NUMBER: matched.row.rowNumber,
    });
  }

  for (const queue of byKey.values()) {
    for (const unmatched of queue) {
      rejectRows.push({
        ...unmatched.row.raw,
        MOTIVO_ERRORE: 'API_ERROR',
        DETTAGLIO_ERRORE: 'RESULT_MAPPING_MISMATCH',
        ROW_NUMBER: unmatched.row.rowNumber,
      });
    }
  }

  writeCsv(
    okFile,
    ['VERTRAG', 'AccountId', 'TIMESTAMP'],
    okRows,
    ';'
  );

  writeCsv(
    rejectFile,
    [...inputHeaders, 'MOTIVO_ERRORE', 'DETTAGLIO_ERRORE', 'ROW_NUMBER'],
    rejectRows,
    ';'
  );

  return { okRows, rejectRows };
}

function writeDryRunOutputs(inputHeaders, updates, rejects, okFile, rejectFile) {
  const now = new Date().toISOString();
  writeCsv(
    okFile,
    ['VERTRAG', 'AccountId', 'TIMESTAMP'],
    updates.map((item) => ({
      VERTRAG: item.row.vertrag,
      AccountId: item.accountId,
      TIMESTAMP: now,
    })),
    ';'
  );

  writeCsv(
    rejectFile,
    [...inputHeaders, 'MOTIVO_ERRORE', 'DETTAGLIO_ERRORE', 'ROW_NUMBER'],
    rejects,
    ';'
  );
}

async function main() {
  const options = parseArgs(process.argv.slice(2));
  const { headers, rows } = readInputRows(options.inputFile);
  const credentials = getOrgCredentials(options.targetOrg);

  const contractsByVertrag = await queryContracts(
    credentials,
    rows.map((row) => row.vertrag),
    options.chunkSize
  );

  const accountIds = [];
  for (const contracts of contractsByVertrag.values()) {
    for (const contract of contracts) {
      if (contract.AccountId) {
        accountIds.push(contract.AccountId);
      }
    }
  }

  const existingAccountIds = await queryExistingAccounts(credentials, accountIds, options.chunkSize);
  const { updates, rejects } = buildProcessingPlan(rows, contractsByVertrag, existingAccountIds);

  if (!options.execute) {
    writeDryRunOutputs(headers, updates, rejects, options.okFile, options.rejectFile);
    console.log(`Dry run completed.
Total rows: ${rows.length}
Would update: ${updates.length}
Rejects: ${rejects.length}
OK file: ${options.okFile}
Reject file: ${options.rejectFile}`);
    return;
  }

  const uploadCsvPath = path.resolve('MISC/data-migration/output/TEST_FC_ACCOUNT_UPDATE_UPLOAD.csv');
  createUploadCsv(uploadCsvPath, updates);
  const bulkResult = await runBulkUpdate(credentials, uploadCsvPath);
  const finalOutputs = buildFinalOutputs(
    headers,
    rejects,
    updates,
    bulkResult,
    options.okFile,
    options.rejectFile
  );

  console.log(`Migration completed.
Job ID: ${bulkResult.jobId}
Total rows: ${rows.length}
Successes: ${finalOutputs.okRows.length}
Rejects: ${finalOutputs.rejectRows.length}
OK file: ${options.okFile}
Reject file: ${options.rejectFile}`);
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
