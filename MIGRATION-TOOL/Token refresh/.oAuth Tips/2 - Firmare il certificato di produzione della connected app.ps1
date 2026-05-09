# PRODUZIONE AQP
$header = @{
    alg = "RS256"
    typ = "JWT"
}
    $expirationDate = (Get-Date).AddYears(1)  # scadenza certificato settato a +1 anno
    $exp = [math]::Round((Get-Date $expirationDate -UFormat %s))

$payload = @{
    iss = "3MVG9vvlaB0y1YsJU3Et.R0Fum81FY8JL1azf2X66hIM4IYM8Cm9Y1mmMQneJpgyRiXbLiZWa._vqnr7G.x5R"  #Consumer Key della Connected App
    sub = "m.magnaneschi@almaviva.it.aqp.prod"  # Username che eseguirà il login
    aud = "https://login.salesforce.com"  # Enpoint"
    exp = $exp
}


# Convertire header e payload in Base64
$headerBase64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($header | ConvertTo-Json -Compress)))
$payloadBase64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($payload | ConvertTo-Json -Compress)))

# Concatenare header e payload
$jwtUnsigned = "$headerBase64.$payloadBase64"

Write-Host "JWT senza firma: $jwtUnsigned"
Write-Host "Scadenza JWT: $(Get-Date $expirationDate)"

# Carica il certificato PFX con la chiave privata
$pfxCert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2
$pfxCert.Import("C:\ANT\ANTConnectedAppCert.pfx", "ANT4Almaviva!!", "Exportable,PersistKeySet")

# Ottieni la chiave privata dal certificato
$privateKey = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($pfxCert)

# Firma il JWT con SHA256 + RSA
$signatureBytes = $privateKey.SignData([Text.Encoding]::UTF8.GetBytes($jwtUnsigned), [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)

# Converti la firma in Base64 e rimuovi eventuali caratteri non validi
$signatureBase64 = [Convert]::ToBase64String($signatureBytes) -replace '\+', '-' -replace '/', '_' -replace '=', ''

# Costruisci il JWT finale firmato
$jwtSigned = "$jwtUnsigned.$signatureBase64"

Write-Host "JWT firmato: $jwtSigned"


try {
    $accessTokenResponse = Invoke-RestMethod -Uri "https://login.salesforce.com/services/oauth2/token" -Method Post -Body @{
        grant_type = "urn:ietf:params:oauth:grant-type:jwt-bearer"
        assertion = $jwtSigned
        client_id = "3MVG9vvlaB0y1YsJU3Et.R0Fum81FY8JL1azf2X66hIM4IYM8Cm9Y1mmMQneJpgyRiXbLiZWa._vqnr7G.x5R"
    } -ContentType "application/x-www-form-urlencoded"
    
# Mostra il token di accesso ricevuto
Write-Host "Access Token: $($accessTokenResponse.access_token)"
}
catch {
    Write-Host "Errore dettagliato: $($_.Exception.Response.StatusCode)"
    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    $reader.BaseStream.Position = 0
    $reader.DiscardBufferedData()
    Write-Host "Messaggio di errore dettagliato: $($reader.ReadToEnd())"
}
