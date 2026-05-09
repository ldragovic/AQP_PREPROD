# refreshTokenPROD.ps1

# Params
$consumerKey = "3MVG9vvlaB0y1YsJU3Et.R0Fum81FY8JL1azf2X66hIM4IYM8Cm9Y1mmMQneJpgyRiXbLiZWa._vqnr7G.x5R"
$jwtFirmato = "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJhdWQiOiJodHRwczovL2xvZ2luLnNhbGVzZm9yY2UuY29tIiwiaXNzIjoiM01WRzl2dmxhQjB5MVlzSlUzRXQuUjBGdW04MUZZOEpMMWF6ZjJYNjZoSU00SVlNOENtOVkxbW1NUW5lSnBneVJpWGJMaVpXYS5fdnFucjdHLng1UiIsInN1YiI6Im0ubWFnbmFuZXNjaGlAYWxtYXZpdmEuaXQuYXFwLnByb2QiLCJleHAiOjE3NzE2NzQ4MDU1MDcyN30=.Tk27_OObnIpi_YoaOzlMa48xKnsAq4cdvd5V9aPb-JMrXxfEVDBjrBR-V8D86Ws6yNGRTEjhkq8GYNiJIn8XMeWrglzpqz5pjn_SH-GEH_ieee-7ZgzA5N0KNrtxupoCQx3MLIlWYc7I5rkC4s1-SY3lCaq7Ow6pfcHnH_ciMK6DGX2bE1IQzJH5L7YrqX4tEM9pSytKbHUtMvO8raExa_bfZjNI7ltwfYLAXwsnGyrh35rE6NRn9R_bCGEwo5445K89l3orDBWrKAjeHq6lXP4cGUTC3szGFUJJgcksJFWW2BcbddTTQCUu5OfU0jkYiqGWeMRto7Ywsou7BAsG4g"   # Qui potresti avere una logica per rigenerarlo se necessario
#jwtFirmatoDiAntonio = eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJhdWQiOiJodHRwczovL2xvZ2luLnNhbGVzZm9yY2UuY29tIiwiaXNzIjoiM01WRzl2dmxhQjB5MVlzSlUzRXQuUjBGdW04MUZZOEpMMWF6ZjJYNjZoSU00SVlNOENtOVkxbW1NUW5lSnBneVJpWGJMaVpXYS5fdnFucjdHLng1UiIsInN1YiI6ImFsbWF2aXZhQGFxcC5pdC5wcm9kIiwiZXhwIjoxNzcxNjg2NTYzMzY0NzR9.PpKT9XD6GWK89vvKAqV2SMGieuVtnSLkHPZkIoM7fMyn_PIVRAa2-eOlOwzA6b7jAVL6F98hBYqXpdNrXCC8jm653O7KHxsfz58__yUH-zeeyqXoq3im7aOUJPydj1GEFLF3hFG8sdEqdGLRWiXvRheD8nkHrJZTDeQ5ODK6_uinbhchxrN8RagBLxKH8mI1w3xslSImn6qiua9HC4qlw5EZNaNuLUTWt1LZJCW2AU98_-NzTyIsB9gdsE1NrfDfNsy0XCf0BYPBQ3fX34xMKM1a8TnNP8sH3TIwMHlAi7GJJbbDieujUQUqm7xvuPfSZ_s34jLq9f_mAoh-LoCIiA

# chiamata OAuth per ottenere un nuovo access token
$accessTokenResponse = Invoke-RestMethod -Uri "https://login.salesforce.com/services/oauth2/token" -Method Post -Body @{
    grant_type = "urn:ietf:params:oauth:grant-type:jwt-bearer"
    assertion = $jwtFirmato
    client_id = $consumerKey
} -ContentType "application/x-www-form-urlencoded"

if ($accessTokenResponse.access_token) {
    $newAccessToken = $accessTokenResponse.access_token
    Write-Host "Nuovo Access Token: $newAccessToken"

    # update di build.properties
    $propertiesPath = "build.properties"
    (Get-Content $propertiesPath) -replace "sf.accesstokenPROD = .*", "sf.accesstokenPROD = $newAccessToken" | Set-Content $propertiesPath

    Write-Host "Il file build.properties è stato aggiornato."
} else {
    Write-Error "Token non ottenuto. Controlla la risposta: $($accessTokenResponse | ConvertTo-Json -Compress)"
}
