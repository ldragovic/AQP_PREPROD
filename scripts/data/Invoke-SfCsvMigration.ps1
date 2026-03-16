param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('import', 'upsert', 'update')]
    [string]$Operation,

    [Parameter(Mandatory = $true)]
    [string]$SObject,

    [Parameter(Mandatory = $true)]
    [string]$File,

    [string]$TargetOrg = 'l.dragovic@aqp.it.uat',

    [string]$ExternalId,

    [ValidateSet('CRLF', 'LF')]
    [string]$LineEnding = 'CRLF',

    [ValidateSet('BACKQUOTE', 'CARET', 'COMMA', 'PIPE', 'SEMICOLON', 'TAB')]
    [string]$ColumnDelimiter = 'COMMA',

    [int]$WaitMinutes = 5
)

$resolvedFile = Resolve-Path -Path $File -ErrorAction Stop

if (($Operation -eq 'upsert') -and [string]::IsNullOrWhiteSpace($ExternalId)) {
    throw 'The -ExternalId parameter is required when Operation is upsert.'
}

$command = @(
    'sf',
    'data',
    $Operation,
    'bulk',
    '--sobject',
    $SObject,
    '--file',
    $resolvedFile.Path,
    '--target-org',
    $TargetOrg,
    '--line-ending',
    $LineEnding,
    '--column-delimiter',
    $ColumnDelimiter,
    '--wait',
    $WaitMinutes
)

if ($Operation -eq 'upsert') {
    $command += @('--external-id', $ExternalId)
}

Write-Host "Executing: $($command -join ' ')" -ForegroundColor Cyan
& $command[0] $command[1..($command.Length - 1)]
$exitCode = $LASTEXITCODE

if ($exitCode -ne 0) {
    throw "sf CLI command failed with exit code $exitCode."
}
