#SCRIPT POWERSHELL PER GENERARE UN CERTIFICATO DA USARE PER AUTENTICAZIONI TRAMITE TOKEN JWT
# 1️⃣ Genera un certificato autofirmato nel CertStore dell'utente corrente
$cert = New-SelfSignedCertificate -DnsName "JWT-TEST-Cert" -CertStoreLocation "Cert:\CurrentUser\My"

# 2️⃣ Esporta il certificato pubblico (.crt) per Salesforce
Export-Certificate -Cert $cert -FilePath "C:\ANT\JWT-TEST-Cert.crt"

# 3️⃣ Esporta il certificato con la chiave privata (.pfx) per firmare il JWT
Export-PfxCertificate -Cert $cert -FilePath "C:\ANT\JWT-TEST-Cert.pfx" -Password (ConvertTo-SecureString -String "ScegliPassword" -Force -AsPlainText)

# 4️⃣ Verifica il certificato esportato
$pfxCert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2
$pfxCert.Import("C:\ANT\JWT-TEST-Cert.pfx", "ScegliPassword", "Exportable,PersistKeySet")
Write-Host "Certificato creato con Thumbprint: $($pfxCert.Thumbprint)"

# 5️⃣ Istruzioni finali
Write-Host "✅ Certificati generati!"
Write-Host "🔹 Carica 'C:\ANT\JWT-TEST-Cert.crt' sulla Connected App in Salesforce"
Write-Host "🔹 Usa 'C:\ANT\JWT-TEST-Cert.pfx' per firmare il JWT --> lo fai utilizzando lo Script che sta nel file '2 - Firmare il certificato di produzione della connected app.ps1' "
Write-Host "**** OCCHIO: Su SF va usata una connected app che come OAuth Policies usa Permitted Users --> Admin approved users are pre-authorized "
Write-Host "La connected app va assegnata agli utenti tramite permission set "
