const fs = require('fs');
const path = require('path');
const readline = require('readline');
const { execFileSync } = require('child_process');

function parseArgs(argv) {
  const args = {
    chunkSize: 1000,
    resume: true,
    inputType: 'auto',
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
    } else if (token === '--input-type') {
      args.inputType = argv[index + 1];
      index += 1;
    } else if (token === '--delimiter') {
      args.delimiter = argv[index + 1];
      index += 1;
    } else if (token === '--cf-column') {
      args.cfColumn = argv[index + 1];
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
      '  node scripts/apex/check-fiscal-codes.js --input <file> [--output <csv>] [--org <alias>] [--chunk-size <n>] [--no-resume]',
      '  node scripts/apex/check-fiscal-codes.js --input <file.csv> --cf-column <nome|indice> [--delimiter ";"|","] [--no-header]',
      '',
      'Descrizione:',
      '  Supporta file testo con un CF per riga e file CSV con colonna CF selezionabile.',
      '  Invoca AQP_Codice_Fiscale_check.CheckFiscalCode(cf) e genera un report CSV e JSON con i soli KO.',
      '',
      'Opzioni CSV:',
      '  --cf-column   Nome colonna header oppure indice 1-based.',
      '  --delimiter   Separatore CSV. Default: auto.',
      '  --no-header   Interpreta il CSV come privo di header; in questo caso --cf-column deve essere un indice.',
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

function detectInputType(inputPath, inputType) {
  if (inputType !== 'auto') {
    return inputType;
  }

  return path.extname(inputPath).toLowerCase() === '.csv' ? 'csv' : 'text';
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

function resolveColumnIndex(headerValues, cfColumn, hasHeader) {
  if (!cfColumn) {
    throw new Error('Per i file CSV devi specificare --cf-column.');
  }

  const numericIndex = Number.parseInt(cfColumn, 10);
  if (Number.isInteger(numericIndex) && String(numericIndex) === String(cfColumn).trim()) {
    if (numericIndex <= 0) {
      throw new Error('L indice di --cf-column deve essere maggiore di zero.');
    }

    return numericIndex - 1;
  }

  if (!hasHeader) {
    throw new Error('Con --no-header, --cf-column deve essere un indice 1-based.');
  }

  const normalizedTarget = normalizeHeader(cfColumn);
  const index = headerValues.findIndex((value) => normalizeHeader(value) === normalizedTarget);
  if (index === -1) {
    throw new Error(`Colonna CSV non trovata: ${cfColumn}`);
  }

  return index;
}

function buildAnonymousApex(chunk) {
  const cfValues = chunk.map((item) => `'${escapeApexString(item.cf)}'`).join(', ');
  const lineNumbers = chunk.map((item) => item.lineNumber).join(', ');

  return [
    `List<String> cfs = new List<String>{${cfValues}};`,
    `List<Integer> lineNumbers = new List<Integer>{${lineNumbers}};`,
    'List<Map<String, Object>> results = new List<Map<String, Object>>();',
    'for (Integer i = 0; i < cfs.size(); i++) {',
    '    String cf = cfs[i];',
    '    String status = AQP_Codice_Fiscale_check.CheckFiscalCode(cf);',
    '    if (status != AQP_Codice_Fiscale_check.CONSTANT_OK) {',
    '        results.add(new Map<String, Object>{',
    "            'lineNumber' => lineNumbers[i],",
    "            'cf' => cf,",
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
    args.output || path.join('output', `cf-check-ko-${inputBaseName}.csv`)
  );

  return {
    outputCsvPath,
    outputJsonPath: outputCsvPath.replace(/\.csv$/i, '.json'),
    progressPath: outputCsvPath.replace(/\.csv$/i, '.progress.json'),
  };
}

function initializeRunFiles(paths, inputPath, args, inputMode) {
  ensureDirectory(paths.outputCsvPath);
  fs.writeFileSync(paths.outputCsvPath, 'lineNumber,cf,status\n', 'utf8');
  fs.writeFileSync(
    paths.progressPath,
    `${JSON.stringify(
      {
        version: 2,
        inputPath,
        inputMode,
        chunkSize: args.chunkSize,
        cfColumn: args.cfColumn || null,
        delimiter: args.delimiter,
        hasHeader: args.hasHeader,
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
    [item.lineNumber, escapeCsv(item.cf), escapeCsv(item.status)].join(',')
  );
  fs.appendFileSync(outputCsvPath, `${lines.join('\n')}\n`, 'utf8');
}

async function iterateInputRecords(inputPath, inputMode, args, onRecord) {
  const stream = fs.createReadStream(inputPath, 'utf8');
  const rl = readline.createInterface({
    input: stream,
    crlfDelay: Infinity,
  });

  let physicalLineNumber = 0;
  let csvDelimiter = args.delimiter;
  let csvColumnIndex = null;
  let headerConsumed = false;

  for await (const rawLine of rl) {
    physicalLineNumber += 1;
    const line = physicalLineNumber === 1 ? rawLine.replace(/^\uFEFF/, '') : rawLine;

    if (inputMode === 'text') {
      const cf = line.trim();
      if (!cf) {
        continue;
      }

      await onRecord({
        lineNumber: physicalLineNumber,
        cf,
      });
      continue;
    }

    if (!line.trim()) {
      continue;
    }

    if (csvDelimiter === 'auto') {
      csvDelimiter = detectDelimiter(line, args.delimiter);
    }

    const columns = parseDelimitedLine(line, csvDelimiter);

    if (!headerConsumed && args.hasHeader) {
      csvColumnIndex = resolveColumnIndex(columns, args.cfColumn, true);
      headerConsumed = true;
      continue;
    }

    if (!headerConsumed && !args.hasHeader) {
      csvColumnIndex = resolveColumnIndex([], args.cfColumn, false);
      headerConsumed = true;
    }

    if (csvColumnIndex >= columns.length) {
      continue;
    }

    const cf = String(columns[csvColumnIndex] ?? '').trim();
    if (!cf) {
      continue;
    }

    await onRecord({
      lineNumber: physicalLineNumber,
      cf,
    });
  }
}

async function countRecords(inputPath, inputMode, args) {
  let total = 0;
  await iterateInputRecords(inputPath, inputMode, args, () => {
    total += 1;
  });
  return total;
}

async function processInputFile(inputPath, inputMode, progress, args, outputCsvPath) {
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

  await iterateInputRecords(inputPath, inputMode, args, async (record) => {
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
    const match = line.match(/^(\d+),"((?:[^"]|"")*)","((?:[^"]|"")*)"$/);
    if (!match) {
      throw new Error(`Riga CSV non valida nel report finale: ${line}`);
    }

    return {
      lineNumber: Number.parseInt(match[1], 10),
      cf: match[2].replace(/""/g, '"'),
      status: match[3].replace(/""/g, '"'),
    };
  });

  fs.writeFileSync(outputJsonPath, `${JSON.stringify(items, null, 2)}\n`, 'utf8');
}

function validateArgs(args, inputMode) {
  if (!Number.isInteger(args.chunkSize) || args.chunkSize <= 0) {
    throw new Error('Il valore di --chunk-size deve essere un intero positivo.');
  }

  if (!['auto', 'text', 'csv'].includes(args.inputType)) {
    throw new Error('Valore non valido per --input-type. Usa: auto, text, csv.');
  }

  if (!['auto', ';', ','].includes(args.delimiter)) {
    throw new Error('Valore non valido per --delimiter. Usa: auto, ; o ,.');
  }

  if (inputMode === 'csv' && !args.cfColumn) {
    throw new Error('Per i file CSV devi specificare --cf-column.');
  }
}

function ensureProgressCompatibility(progress, inputPath, args, inputMode) {
  if (progress.completed) {
    throw new Error(`Il run risulta gia completato: ${progress.progressPath}`);
  }

  if (progress.inputPath !== inputPath) {
    throw new Error('Il file input non corrisponde a quello salvato nel progress file.');
  }

  if (progress.inputMode !== inputMode) {
    throw new Error('Il tipo di input non corrisponde a quello salvato nel progress file.');
  }

  if (progress.chunkSize !== args.chunkSize) {
    throw new Error('Il chunk-size non corrisponde a quello salvato nel progress file.');
  }

  if ((progress.cfColumn || null) !== (args.cfColumn || null)) {
    throw new Error('Il valore di --cf-column non corrisponde a quello salvato nel progress file.');
  }

  if (progress.delimiter !== args.delimiter) {
    throw new Error('Il valore di --delimiter non corrisponde a quello salvato nel progress file.');
  }

  if (progress.hasHeader !== args.hasHeader) {
    throw new Error('Il flag header non corrisponde a quello salvato nel progress file.');
  }
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (args.help) {
    printHelp();
    return;
  }

  if (!args.input) {
    throw new Error('Parametro obbligatorio mancante: --input');
  }

  const inputPath = path.resolve(args.input);
  const inputMode = detectInputType(inputPath, args.inputType);
  validateArgs(args, inputMode);

  const paths = createRunPaths(args);
  let progress = null;
  if (args.resume) {
    progress = loadProgress(paths.progressPath);
  }

  if (!progress) {
    initializeRunFiles(paths, inputPath, args, inputMode);
    progress = loadProgress(paths.progressPath);
  } else {
    progress.progressPath = paths.progressPath;
    ensureProgressCompatibility(progress, inputPath, args, inputMode);
  }

  progress.progressPath = paths.progressPath;
  progress.startedAtEpochMs = Date.now();

  if (!progress.totalRecords || progress.totalRecords < progress.processedRecords) {
    progress.totalRecords = await countRecords(inputPath, inputMode, args);
    saveProgress(paths.progressPath, progress);
  }

  if (progress.totalRecords === 0) {
    throw new Error('Il file indicato non contiene record validi da processare.');
  }

  console.log(`Input: ${inputPath}`);
  console.log(`Tipo input: ${inputMode}`);
  if (inputMode === 'csv') {
    console.log(`Colonna CF: ${args.cfColumn}`);
    console.log(`Header: ${args.hasHeader ? 'si' : 'no'}`);
    console.log(`Delimiter: ${args.delimiter}`);
  }
  console.log(`CSV KO: ${paths.outputCsvPath}`);
  console.log(`Resume: ${paths.progressPath}`);
  console.log(`Chunk size: ${args.chunkSize}`);
  console.log(`Ripartenza da record ${progress.processedRecords + 1} di ${progress.totalRecords}`);

  await processInputFile(inputPath, inputMode, progress, args, paths.outputCsvPath);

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
