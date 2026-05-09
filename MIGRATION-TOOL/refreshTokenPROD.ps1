$loginUrl = "https://login.salesforce.com"
$consumerKey = "3MVG9vvlaB0y1YsJU3Et.R0Fum81FY8JL1azf2X66hIM4IYM8Cm9Y1mmMQneJpgyRiXbLiZWa._vqnr7G.x5R"
$username = "m.magnaneschi@almaviva.it.aqp.prod"
$pfxPath = Join-Path $PSScriptRoot "certs\ANTConnectedAppCert.pfx"
$pfxPassword = "ANT4Almaviva!!"

function Convert-ToBase64Url {
    param([byte[]]$Bytes)
    return [Convert]::ToBase64String($Bytes).TrimEnd('=') -replace '\+', '-' -replace '/', '_'
}

$header = @{
    alg = "RS256"
    typ = "JWT"
}

$expirationDate = (Get-Date).ToUniversalTime().AddMinutes(10)
$exp = [math]::Floor([DateTimeOffset]$expirationDate).ToUnixTimeSeconds()

$payload = @{
    iss = $consumerKey
    sub = $username
    aud = $loginUrl
    exp = $exp
}

$headerBase64 = Convert-ToBase64Url ([Text.Encoding]::UTF8.GetBytes(($header | ConvertTo-Json -Compress)))
$payloadBase64 = Convert-ToBase64Url ([Text.Encoding]::UTF8.GetBytes(($payload | ConvertTo-Json -Compress)))
$jwtUnsigned = "$headerBase64.$payloadBase64"

$pfxCert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2
$pfxCert.Import($pfxPath, $pfxPassword, "Exportable,PersistKeySet")
$privateKey = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($pfxCert)
$signatureBytes = $privateKey.SignData(
    [Text.Encoding]::UTF8.GetBytes($jwtUnsigned),
    [System.Security.Cryptography.HashAlgorithmName]::SHA256,
    [System.Security.Cryptography.RSASignaturePadding]::Pkcs1
)
$signatureBase64 = Convert-ToBase64Url $signatureBytes
$jwtSigned = "$jwtUnsigned.$signatureBase64"

try {
    $accessTokenResponse = Invoke-RestMethod -Uri "$loginUrl/services/oauth2/token" -Method Post -Body @{
        grant_type = "urn:ietf:params:oauth:grant-type:jwt-bearer"
        assertion = $jwtSigned
        client_id = $consumerKey
    } -ContentType "application/x-www-form-urlencoded"

    [PSCustomObject]@{
        accessToken = $accessTokenResponse.access_token
        instanceUrl = $accessTokenResponse.instance_url
        issuedAt = $accessTokenResponse.issued_at
        expirationUtc = $expirationDate.ToString("o")
    } | ConvertTo-Json -Compress
}
catch {
    $detail = ""
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $reader.BaseStream.Position = 0
        $reader.DiscardBufferedData()
        $detail = $reader.ReadToEnd()
    }
    throw "JWT refresh failed. $detail"
}
