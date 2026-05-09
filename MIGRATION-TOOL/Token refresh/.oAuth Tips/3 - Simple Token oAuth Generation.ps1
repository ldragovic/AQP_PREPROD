#PER GENERARE un token di autorizzazione oAuth 2.0
#GENERARE IL TOKEN ALBERO-->
curl -X POST https://login.salesforce.com/services/oauth2/token -d "grant_type=password" -d "client_id=3MVG9vvlaB0y1YsJU3Et.R0Fum74NBpKUoiEtklr2pwwUku00JEBSLFx0agLpDz7a8wcupbEQ_gxTVlqvTyRs" -d "client_secret=2EEB6375AC6301C4AEC048509933199085B837E7D9C117588377A6DC519BE237" -d "username=m.magnaneschi@almaviva.it.aqp.prod" -d "password=SonoAdminBravo25!AQP" 
#PER VALIDARE IL TOKEN -->
curl -H "Authorization: Bearer 00D6800000274mT!AQEAQONEihPsFAHwswgTYyKt3NS0S21Hh8gBu8qttw1tv.vt8QylMGXfeHSnMI6wcj9avdFPRoAhEtaw2SCaq1WhtXMfVxqH" -H "Content-Type: application/json" https://newcrm-aqp.my.salesforce.com/services/oauth2/userinfo
