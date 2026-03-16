const fs = require('fs');
const path = require('path');
const readline = require('readline');
const { execFileSync } = require('child_process');

function parseArgs(argv) {
  const args = {
    chunkSize: 250,
    resume: true,
    delimiter: 'auto',
    hasHeader: true,
  };

  for (let index = 0; index < argv.length; index += 1) {
    const token = argv[index];

    if (token === '--input' || token === '-i') {
      args.input = argv[index + 1];
      index += 1;
    } else if (token === '--output' || token === '-o') {
      args.output = argv[index + 1];
      index += 1;
    } else if (token === '--org' || token === '-u') {
      args.org = argv[index + 1];
      index += 1;
    } else if (token === '--chunk-size') {
      args.chunkSize = Number.parseInt(argv[index + 1], 10);
      index += 1;
    } else if (token === '--delimiter') {
      args.delimiter = argv[index + 1];
      index += 1;
    } else if (token === '--cf-column') {
      args.cfColumn = argv[index + 1];
      index += 1;
    } else if (token === '--first-name-column') {
      args.firstNameColumn = argv[index + 1];
      index += 1;
    } else if (token === '--last-name-column') {
      args.lastNameColumn = argv[index + 1];
      index += 1;
    } else if (token === '--no-header') {
      args.hasHeader = false;
    } else if (token === '--no-resume') {
      args.resume = false;
    } else if (token === '--help' || token === '-h') {
      args.help = true;
    } else {
      throw new Error(`Argomento non riconosciuto: ${token}`);
    }
  }

  return args;
}

function printHelp() {
  console.log(
    [
      'Uso:',
      '  node scripts/apex/check-fiscal-codes-with-name.js --input <file.csv> --cf-column <nome|indice> --first-name-column <nome|indice> --last-name-column <nome|indice> [--output <csv>] [--org <alias>] [--chunk-size <n>] [--delimiter ";"|","] [--no-header] [--no-resume]',
      '',
      'Descrizione:',
      '  Legge un CSV, invoca AQP_Codice_Fiscale_check.CheckFiscalCode(cf, nome, cognome)',
      '  e genera un report CSV e JSON con i soli KO.',
    ].join('\n')
  );
}

function ensureDirectory(filePath) {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
}

function escapeApexString(value) {
  return value.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
}

function escapeCsv(value) {
  const text = String(value ?? '');
  return `"${text.replace(/"/g, '""')}"`;
}

function detectDelimiter(line, configuredDelimiter) {
  if (configuredDelimiter !== 'auto') {
    return configuredDelimiter;
  }

  const semicolons = (line.match(/;/g) || []).length;
  const commas = (line.match(/,/g) || []).length;
  return semicolons >= commas ? ';' : ',';
}

function parseDelimitedLine(line, delimiter) {
  const values = [];
  let current = '';
  let insideQuotes = false;

  for (let index = 0; index < line.length; index += 1) {
    const char = line[index];
    const next = line[index + 1];

    if (char === '"') {
      if (insideQuotes && next === '"') {
        current += '"';
        index += 1;
      } else {
        insideQuotes = !insideQuotes;
      }
    } else if (char === delimiter && !insideQuotes) {
      values.push(current);
      current = '';
    } else {
      current += char;
    }
  }

  values.push(current);
  return values;
}

function normalizeHeader(value) {
  return value.trim().toLowerCase();
}

function resolveColumnIndex(headerValues, columnName, hasHeader, label) {
  if (!columnName) {
    throw new Error(`Per il CSV devi specificare ${label}.`);
  }

  const numericIndex = Number.parseInt(columnName, 10);
  if (Number.isInteger(numericIndex) && String(numericIndex) === String(columnName).trim()) {
    if (numericIndex <= 0) {
      throw new Error(`L indice di ${label} deve essere maggiore di zero.`);
    }

    return numericIndex - 1;
  }

  if (!hasHeader) {
    throw new Error(`Con --no-header, ${label} deve essere un indice 1-based.`);
  }

  const normalizedTarget = normalizeHeader(columnName);
  const index = headerValues.findIndex((value) => normalizeHeader(value) === normalizedTarget);
  if (index === -1) {
    throw new Error(`Colonna CSV non trovata per ${label}: ${columnName}`);
  }

  return index;
}

function buildAnonymousApex(chunk) {
  const cfValues = chunk.map((item) => `'${escapeApexString(item.cf)}'`).join(', ');
  const firstNames = chunk.map((item) => `'${escapeApexString(item.firstName)}'`).join(', ');
  const lastNames = chunk.map((item) => `'${escapeApexString(item.lastName)}'`).join(', ');
  const lineNumbers = chunk.map((item) => item.lineNumber).join(', ');

  return [
    `List<String> cfs = new List<String>{${cfValues}};`,
    `List<String> firstNames = new List<String>{${firstNames}};`,
    `List<String> lastNames = new List<String>{${lastNames}};`,
    `List<Integer> lineNumbers = new List<Integer>{${lineNumbers}};`,
    'List<Map<String, Object>> results = new List<Map<String, Object>>();',
    'for (Integer i = 0; i < cfs.size(); i++) {',
    '    String cf = cfs[i];',
    '    String firstName = firstNames[i];',
    '    String lastName = lastNames[i];',
    '    String status = AQP_Codice_Fiscale_check.CheckFiscalCode(cf, firstName, lastName);',
    '    if (status != AQP_Codice_Fiscale_check.CONSTANT_OK) {',
    '        results.add(new Map<String, Object>{',
    "            'lineNumber' => lineNumbers[i],",
    "            'cf' => cf,",
    "            'firstName' => firstName,",
    "            'lastName' => lastName,",
    "            'status' => status",
    '        });',
    '    }',
    '}',
    "System.debug('CF_CHECK_RESULTS::' + JSON.serialize(results));",
  ].join('\n');
}

function runAnonymousApex(apexCode, targetOrg) {
  try {
    let rawOutput;

    if (process.platform === 'win32') {
      const sfCommand = ['sf apex run --json'];
      if (targetOrg) {
        sfCommand.push(`--target-org "${targetOrg}"`);
      }

      rawOutput = execFileSync('cmd.exe', ['/d', '/s', '/c', sfCommand.join(' ')], {
        encoding: 'utf8',
        input: apexCode,
        stdio: ['pipe', 'pipe', 'pipe'],
        maxBuffer: 50 * 1024 * 1024,
      });
    } else {
      const commandArgs = ['apex', 'run', '--json'];
      if (targetOrg) {
        commandArgs.push('--target-org', targetOrg);
      }

      rawOutput = execFileSync('sf', commandArgs, {
        encoding: 'utf8',
        input: apexCode,
        stdio: ['pipe', 'pipe', 'pipe'],
        maxBuffer: 50 * 1024 * 1024,
      });
    }

    const jsonStart = rawOutput.indexOf('{');
    if (jsonStart === -1) {
      throw new Error(rawOutput.trim() || 'Output JSON non trovato nella risposta di sf apex run.');
    }

    return JSON.parse(rawOutput.slice(jsonStart));
  } catch (error) {
    const stdout = error.stdout ? String(error.stdout) : '';
    const stderr = error.stderr ? String(error.stderr) : '';
    const details = [stdout, stderr].filter(Boolean).join('\n').trim();
    throw new Error(details || error.message);
  }
}

function parseKoResults(cliResult) {
  if (!cliResult?.result?.success || !cliResult?.result?.compiled) {
    const problem =
      cliResult?.result?.compileProblem ||
      cliResult?.result?.exceptionMessage ||
      'Esecuzione Apex fallita';
    throw new Error(problem);
  }

  const logs = cliResult.result.logs || '';
  const match = logs.match(/CF_CHECK_RESULTS::(\[.*\])/);

  if (!match) {
    throw new Error('Impossibile leggere il payload dei risultati dai log Apex.');
  }

  return JSON.parse(match[1]);
}

function createRunPaths(args) {
  const inputPath = path.resolve(args.input);
  const inputBaseName = path.basename(inputPath, path.extname(inputPath));
  const outputCsvPath = path.resolve(
    args.output || path.join('output', `cf-check-name-ko-${inputBaseName}.csv`)
  );

  return {
    outputCsvPath,
    outputJsonPath: outputCsvPath.replace(/\.csv$/i, '.json'),
    progressPath: outputCsvPath.replace(/\.csv$/i, '.progress.json'),
  };
}

function initializeRunFiles(paths, inputPath, args) {
  ensureDirectory(paths.outputCsvPath);
  fs.writeFileSync(paths.outputCsvPath, 'lineNumber,cf,firstName,lastName,status\n', 'utf8');
  fs.writeFileSync(
    paths.progressPath,
    `${JSON.stringify(
      {
        version: 1,
        inputPath,
        chunkSize: args.chunkSize,
        delimiter: args.delimiter,
        hasHeader: args.hasHeader,
        cfColumn: args.cfColumn,
        firstNameColumn: args.firstNameColumn,
        lastNameColumn: args.lastNameColumn,
        startedAt: new Date().toISOString(),
        processedRecords: 0,
        totalRecords: 0,
        koCount: 0,
        batchCount: 0,
        completed: false,
      },
      null,
      2
    )}\n`,
    'utf8'
  );
}

function loadProgress(progressPath) {
  if (!fs.existsSync(progressPath)) {
    return null;
  }

  return JSON.parse(fs.readFileSync(progressPath, 'utf8'));
}

function saveProgress(progressPath, progress) {
  fs.writeFileSync(progressPath, `${JSON.stringify(progress, null, 2)}\n`, 'utf8');
}

function appendKoRows(outputCsvPath, batchKo) {
  if (batchKo.length === 0) {
    return;
  }

  const lines = batchKo.map((item) =>
    [
      item.lineNumber,
      escapeCsv(item.cf),
      escapeCsv(item.firstName),
      escapeCsv(item.lastName),
      escapeCsv(item.status),
    ].join(',')
  );
  fs.appendFileSync(outputCsvPath, `${lines.join('\n')}\n`, 'utf8');
}

async function iterateInputRecords(inputPath, args, onRecord) {
  const stream = fs.createReadStream(inputPath, 'utf8');
  const rl = readline.createInterface({
    input: stream,
    crlfDelay: Infinity,
  });

  let physicalLineNumber = 0;
  let delimiter = args.delimiter;
  let indexes = null;

  for await (const rawLine of rl) {
    physicalLineNumber += 1;
    const line = physicalLineNumber === 1 ? rawLine.replace(/^\uFEFF/, '') : rawLine;

    if (!line.trim()) {
      continue;
    }

    if (delimiter === 'auto') {
      delimiter = detectDelimiter(line, args.delimiter);
    }

    const columns = parseDelimitedLine(line, delimiter);

    if (!indexes && args.hasHeader) {
      indexes = {
        cf: resolveColumnIndex(columns, args.cfColumn, true, '--cf-column'),
        firstName: resolveColumnIndex(columns, args.firstNameColumn, true, '--first-name-column'),
        lastName: resolveColumnIndex(columns, args.lastNameColumn, true, '--last-name-column'),
      };
      continue;
    }

    if (!indexes && !args.hasHeader) {
      indexes = {
        cf: resolveColumnIndex([], args.cfColumn, false, '--cf-column'),
        firstName: resolveColumnIndex([], args.firstNameColumn, false, '--first-name-column'),
        lastName: resolveColumnIndex([], args.lastNameColumn, false, '--last-name-column'),
      };
    }

    const cf = String(columns[indexes.cf] ?? '').trim();
    const firstName = String(columns[indexes.firstName] ?? '').trim();
    const lastName = String(columns[indexes.lastName] ?? '').trim();

    if (!cf && !firstName && !lastName) {
      continue;
    }

    await onRecord({
      lineNumber: physicalLineNumber,
      cf,
      firstName,
      lastName,
    });
  }
}

async function countRecords(inputPath, args) {
  let total = 0;
  await iterateInputRecords(inputPath, args, async () => {
    total += 1;
  });
  return total;
}

async function processInputFile(inputPath, progress, args, outputCsvPath) {
  let currentChunk = [];
  let skippedRecords = 0;
  const alreadyProcessedRecords = progress.processedRecords;

  async function flushChunk() {
    if (currentChunk.length === 0) {
      return;
    }

    const apexCode = buildAnonymousApex(currentChunk);
    const cliResult = runAnonymousApex(apexCode, args.org);
    const batchKo = parseKoResults(cliResult);

    appendKoRows(outputCsvPath, batchKo);

    progress.processedRecords += currentChunk.length;
    progress.koCount += batchKo.length;
    progress.batchCount += 1;
    progress.updatedAt = new Date().toISOString();
    saveProgress(progress.progressPath, progress);

    const elapsedMs = Date.now() - progress.startedAtEpochMs;
    const rate = progress.processedRecords > 0 ? elapsedMs / progress.processedRecords : 0;
    const remaining = progress.totalRecords - progress.processedRecords;
    const remainingMinutes = remaining > 0 ? Math.round((remaining * rate) / 60000) : 0;

    console.log(
      `Batch ${progress.batchCount}: +${currentChunk.length} record, KO batch ${batchKo.length}, processati ${progress.processedRecords}/${progress.totalRecords}, ETA ~${remainingMinutes} min`
    );

    currentChunk = [];
  }

  await iterateInputRecords(inputPath, args, async (record) => {
    if (skippedRecords < alreadyProcessedRecords) {
      skippedRecords += 1;
      return;
    }

    currentChunk.push(record);
    if (currentChunk.length >= args.chunkSize) {
      await flushChunk();
    }
  });

  await flushChunk();
}

function finalizeJson(outputCsvPath, outputJsonPath) {
  const csvContent = fs.readFileSync(outputCsvPath, 'utf8').trimEnd();
  const lines = csvContent.split(/\r?\n/).slice(1).filter(Boolean);
  const items = lines.map((line) => {
    const match = line.match(/^(\d+),"((?:[^"]|"")*)","((?:[^"]|"")*)","((?:[^"]|"")*)","((?:[^"]|"")*)"$/);
    if (!match) {
      throw new Error(`Riga CSV non valida nel report finale: ${line}`);
    }

    return {
      lineNumber: Number.parseInt(match[1], 10),
      cf: match[2].replace(/""/g, '"'),
      firstName: match[3].replace(/""/g, '"'),
      lastName: match[4].replace(/""/g, '"'),
      status: match[5].replace(/""/g, '"'),
    };
  });

  fs.writeFileSync(outputJsonPath, `${JSON.stringify(items, null, 2)}\n`, 'utf8');
}

function validateArgs(args) {
  if (!args.input) {
    throw new Error('Parametro obbligatorio mancante: --input');
  }

  if (!Number.isInteger(args.chunkSize) || args.chunkSize <= 0) {
    throw new Error('Il valore di --chunk-size deve essere un intero positivo.');
  }

  if (!['auto', ';', ','].includes(args.delimiter)) {
    throw new Error('Valore non valido per --delimiter. Usa: auto, ; o ,.');
  }

  if (!args.cfColumn || !args.firstNameColumn || !args.lastNameColumn) {
    throw new Error('Devi specificare --cf-column, --first-name-column e --last-name-column.');
  }
}

function ensureProgressCompatibility(progress, inputPath, args) {
  if (progress.completed) {
    throw new Error(`Il run risulta gia completato: ${progress.progressPath}`);
  }

  if (progress.inputPath !== inputPath) {
    throw new Error('Il file input non corrisponde a quello salvato nel progress file.');
  }

  if (progress.chunkSize !== args.chunkSize) {
    throw new Error('Il chunk-size non corrisponde a quello salvato nel progress file.');
  }

  if (progress.delimiter !== args.delimiter) {
    throw new Error('Il valore di --delimiter non corrisponde a quello salvato nel progress file.');
  }

  if (progress.hasHeader !== args.hasHeader) {
    throw new Error('Il flag header non corrisponde a quello salvato nel progress file.');
  }

  if (progress.cfColumn !== args.cfColumn) {
    throw new Error('Il valore di --cf-column non corrisponde a quello salvato nel progress file.');
  }

  if (progress.firstNameColumn !== args.firstNameColumn) {
    throw new Error('Il valore di --first-name-column non corrisponde a quello salvato nel progress file.');
  }

  if (progress.lastNameColumn !== args.lastNameColumn) {
    throw new Error('Il valore di --last-name-column non corrisponde a quello salvato nel progress file.');
  }
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (args.help) {
    printHelp();
    return;
  }

  validateArgs(args);

  const inputPath = path.resolve(args.input);
  const paths = createRunPaths(args);
  let progress = null;

  if (args.resume) {
    progress = loadProgress(paths.progressPath);
  }

  if (!progress) {
    initializeRunFiles(paths, inputPath, args);
    progress = loadProgress(paths.progressPath);
  } else {
    progress.progressPath = paths.progressPath;
    ensureProgressCompatibility(progress, inputPath, args);
  }

  progress.progressPath = paths.progressPath;
  progress.startedAtEpochMs = Date.now();

  if (!progress.totalRecords || progress.totalRecords < progress.processedRecords) {
    progress.totalRecords = await countRecords(inputPath, args);
    saveProgress(paths.progressPath, progress);
  }

  if (progress.totalRecords === 0) {
    throw new Error('Il file indicato non contiene record validi da processare.');
  }

  console.log(`Input: ${inputPath}`);
  console.log(`Colonna CF: ${args.cfColumn}`);
  console.log(`Colonna Nome: ${args.firstNameColumn}`);
  console.log(`Colonna Cognome: ${args.lastNameColumn}`);
  console.log(`CSV KO: ${paths.outputCsvPath}`);
  console.log(`Resume: ${paths.progressPath}`);
  console.log(`Chunk size: ${args.chunkSize}`);
  console.log(`Ripartenza da record ${progress.processedRecords + 1} di ${progress.totalRecords}`);

  await processInputFile(inputPath, progress, args, paths.outputCsvPath);

  progress.completed = true;
  progress.updatedAt = new Date().toISOString();
  saveProgress(paths.progressPath, progress);

  finalizeJson(paths.outputCsvPath, paths.outputJsonPath);

  console.log(`Record letti: ${progress.totalRecords}`);
  console.log(`KO trovati: ${progress.koCount}`);
  console.log(`Report CSV: ${paths.outputCsvPath}`);
  console.log(`Report JSON: ${paths.outputJsonPath}`);
  console.log(`Progress file: ${paths.progressPath}`);
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
