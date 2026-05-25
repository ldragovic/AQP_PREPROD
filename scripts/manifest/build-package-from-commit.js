const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

// LDRAGO - SF Package Generator

const REPO_ROOT = path.resolve(__dirname, "..", "..");
const DEFAULT_PACKAGE_DIR = "manifest";
const DEFAULT_API_VERSION = "64.0";
const SUPPORTED_METADATA_TYPES = [
    {
        typeName: "ApexClass",
        description: "Apex class",
        extractMember(normalizedPath) {
            const match = normalizedPath.match(/^force-app\/main\/default\/classes\/([^/]+)\.cls(?:-meta\.xml)?$/);
            return match ? match[1] : null;
        },
    },
    {
        typeName: "LightningComponentBundle",
        description: "LWC bundle",
        extractMember(normalizedPath) {
            const match = normalizedPath.match(/^force-app\/main\/default\/lwc\/([^/]+)\//);
            return match ? match[1] : null;
        },
    },
    {
        typeName: "AuraDefinitionBundle",
        description: "Aura bundle",
        extractMember(normalizedPath) {
            const match = normalizedPath.match(/^force-app\/main\/default\/aura\/([^/]+)\//);
            return match ? match[1] : null;
        },
    },
];

function parseArgs(argv) {
    const args = {
        positional: [],
    };

    for (let index = 0; index < argv.length; index += 1) {
        const token = argv[index];

        if (token === "--commit" || token === "-c") {
            args.commit = argv[index + 1];
            index += 1;
        } else if (token === "--output" || token === "-o") {
            args.output = argv[index + 1];
            index += 1;
        } else if (token === "--api-version" || token === "-a") {
            args.apiVersion = argv[index + 1];
            index += 1;
        } else if (token === "--help" || token === "-h") {
            args.help = true;
        } else {
            if (token.startsWith("-")) {
                throw new Error(`Argomento non riconosciuto: ${token}`);
            }
            args.positional.push(token);
        }
    }

    if (!args.commit && args.positional.length > 0) {
        args.commit = args.positional[0];
    }

    return args;
}

function printHelp() {
    const supportedTypeNames = SUPPORTED_METADATA_TYPES.map((typeConfig) => `  - ${typeConfig.typeName}`);
    console.log(
        [
            "Uso:",
            "  node scripts/manifest/build-package-from-commit.js <sha|ref>",
            "  node scripts/manifest/build-package-from-commit.js --commit <sha|ref>",
            "  node scripts/manifest/build-package-from-commit.js --commit <sha|ref> --output manifest/mio-package.xml",
            "",
            "Descrizione:",
            "  Legge i file modificati nel commit indicato e genera un package.xml con i soli type supportati:",
            ...supportedTypeNames,
            "",
            "Output di default:",
            "  manifest/<subject-del-commit>.xml",
            "",
            "Esempio:",
            "  node scripts/manifest/build-package-from-commit.js --commit 13c9e142",
        ].join("\n")
    );
}

function runGit(args) {
    try {
        return execFileSync("git", args, {
            cwd: REPO_ROOT,
            encoding: "utf8",
            stdio: ["ignore", "pipe", "pipe"],
        }).trim();
    } catch (error) {
        const stderr = error.stderr ? String(error.stderr).trim() : "";
        const stdout = error.stdout ? String(error.stdout).trim() : "";
        throw new Error(stderr || stdout || error.message);
    }
}

function getCommitSubject(commitRef) {
    return runGit(["log", "-1", "--format=%s", commitRef]);
}

function getCommitFiles(commitRef) {
    const output = runGit(["show", "--name-only", "--pretty=format:", commitRef]);
    return output
        .split(/\r?\n/)
        .map((line) => line.trim())
        .filter(Boolean);
}

function sanitizeFileName(value) {
    return value
        .replace(/[<>:"/\\|?*\x00-\x1F]/g, "_")
        .replace(/[. ]+$/g, "")
        .trim();
}

function getApiVersion(configuredVersion) {
    if (configuredVersion) {
        return configuredVersion;
    }

    const sfdxProjectPath = path.join(REPO_ROOT, "sfdx-project.json");
    if (!fs.existsSync(sfdxProjectPath)) {
        return DEFAULT_API_VERSION;
    }

    const sfdxProject = JSON.parse(fs.readFileSync(sfdxProjectPath, "utf8"));
    return sfdxProject.sourceApiVersion || DEFAULT_API_VERSION;
}

function createEmptyCollectedMembers() {
    return SUPPORTED_METADATA_TYPES.reduce((accumulator, typeConfig) => {
        accumulator[typeConfig.typeName] = new Set();
        return accumulator;
    }, {});
}

function collectMetadataMembers(files) {
    const collectedMembers = createEmptyCollectedMembers();

    files.forEach((filePath) => {
        const normalizedPath = filePath.replace(/\\/g, "/");

        SUPPORTED_METADATA_TYPES.forEach((typeConfig) => {
            const member = typeConfig.extractMember(normalizedPath);
            if (member) {
                collectedMembers[typeConfig.typeName].add(member);
            }
        });
    });

    return SUPPORTED_METADATA_TYPES.map((typeConfig) => ({
        typeName: typeConfig.typeName,
        description: typeConfig.description,
        members: Array.from(collectedMembers[typeConfig.typeName]).sort(),
    }));
}

function buildPackageXml({ metadataTypes, apiVersion }) {
    const lines = ['<?xml version="1.0" encoding="UTF-8"?>', '<Package xmlns="http://soap.sforce.com/2006/04/metadata">'];

    metadataTypes.forEach((typeConfig) => {
        if (typeConfig.members.length === 0) {
            return;
        }
        lines.push("    <types>");
        typeConfig.members.forEach((member) => {
            lines.push(`        <members>${member}</members>`);
        });
        lines.push(`        <name>${typeConfig.typeName}</name>`);
        lines.push("    </types>");
    });

    lines.push(`    <version>${apiVersion}</version>`);
    lines.push("</Package>");

    return `${lines.join("\n")}\n`;
}

function resolveOutputPath(commitSubject, explicitOutput) {
    if (explicitOutput) {
        return path.isAbsolute(explicitOutput) ? explicitOutput : path.resolve(REPO_ROOT, explicitOutput);
    }

    const safeCommitSubject = sanitizeFileName(commitSubject) || "package-from-commit";
    return path.join(REPO_ROOT, DEFAULT_PACKAGE_DIR, `${safeCommitSubject}.xml`);
}

function ensureDirectoryExists(filePath) {
    fs.mkdirSync(path.dirname(filePath), { recursive: true });
}

function hasCollectedMembers(metadataTypes) {
    return metadataTypes.some((typeConfig) => typeConfig.members.length > 0);
}

function printSummary(metadataTypes) {
    metadataTypes.forEach((typeConfig) => {
        console.log(`${typeConfig.typeName}: ${typeConfig.members.length}`);
        typeConfig.members.forEach((member) => console.log(`  - ${member}`));
    });
}

function main() {
    const args = parseArgs(process.argv.slice(2));

    if (args.help) {
        printHelp();
        return;
    }

    if (!args.commit) {
        throw new Error("Parametro obbligatorio mancante: --commit");
    }

    const commitSubject = getCommitSubject(args.commit);
    const files = getCommitFiles(args.commit);
    const metadataTypes = collectMetadataMembers(files);

    if (!hasCollectedMembers(metadataTypes)) {
        const supportedNames = SUPPORTED_METADATA_TYPES.map((typeConfig) => typeConfig.typeName).join(", ");
        throw new Error(`Nel commit indicato non ci sono componenti dei type supportati: ${supportedNames}.`);
    }

    const outputPath = resolveOutputPath(commitSubject, args.output);
    const apiVersion = getApiVersion(args.apiVersion);
    const packageXml = buildPackageXml({
        metadataTypes,
        apiVersion,
    });

    ensureDirectoryExists(outputPath);
    fs.writeFileSync(outputPath, packageXml, "utf8");

    console.log(`Commit: ${args.commit}`);
    console.log(`Subject: ${commitSubject}`);
    console.log(`Output: ${outputPath}`);
    console.log(`API version: ${apiVersion}`);
    printSummary(metadataTypes);
}

try {
    main();
} catch (error) {
    console.error(error.message);
    process.exit(1);
}
