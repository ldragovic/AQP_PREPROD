public class AQP_SAPIntegrazioneLettere {
    //SIMONE PICCINELLI
    public static AQP_SAPUtility.retWrapper getAddebitoStart(Id recordId){
        System.debug('getAddebitoStart');
        Integer requestTimeout = 2000;
        HttpRequest req = AQP_SchedaClienteRequestGenerator.addebbitoLettereRequest(recordId);
        req.setTimeout(requestTimeout);
        System.debug('request: ' + req);
        try {
            HttpResponse response = new Http().send(req);
            return getAddebitoEnd(response);
            
        } catch (Exception e) {
            System.debug('catch getAddebitoStart');
            AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getAddebitoStart', recordId , e.getMessage(), String.valueOf(e.getLineNumber()),'AQP_Integration_Log');
            AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
            result.esito = 'KO';
            result.messaggio = e.getMessage();
            return result;
            
        }    
    }

    public static AQP_SAPUtility.retWrapper getAddebitoEnd(HttpResponse res){
        System.debug('getAddebitoEnd');

        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        result.esito = 'OK';
        List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(res);
        try {
            
            System.debug('resList: ' + JSON.serializePretty(resList));
            Integer statusCode = res.getStatusCode();
            //getione errori
            if (statusCode<200 || statusCode>=300) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getAddebitoEnd', JSON.serializePretty(resList), 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log');
                result.esito  ='KO';
                result.messaggio = 'status code error: ' + String.valueOf(statusCode);
                return result;
            }

            Map<String, Object> response = resList[0];

            if (!response.containsKey('ESITO') || !response.containsKey('ESITO_MESSAGE')) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getAddebitoEnd', JSON.serializePretty(resList), 'La struttura della Response è diversa da quella attesa', '0', 'AQP_Integration_Log');
                result.esito  ='KO';
                result.messaggio = 'La struttura della Response è diversa da quella attesa';
                return result;
                
            }

            if (response.get('ESITO')=='KO') {
                AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getAddebitoEnd', JSON.serializePretty(resList), (String)response.get('ESITO_MESSAGE'), '0', 'AQP_Integration_Log');
                result.esito  ='KO';
                result.messaggio = (String)response.get('ESITO_MESSAGE');
                return result;
                
            }

            List<Map<String, Object>> listElaborata =  AQP_SAPUtility.convertToMapList(resList);
            System.debug('listElaborata: ' + JSON.serializePretty(listElaborata));
            result.body = listElaborata;
            return result;

            
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getAddebitoEnd', JSON.serializePretty(resList), e.getMessage(), '0', 'AQP_Integration_Log');
            result.esito  ='KO';
            result.messaggio = e.getMessage();
            return result;
            
        }

        

    }

    public static AQP_SAPUtility.retWrapper getNumeratoriStart(Id recordId, String numContratto, Date dataFineValidita){

        //metodo che chiama la get del ws dei numeratori
        Integer requestTimeout = 2000;
        HttpRequest req = AQP_SchedaClienteRequestGenerator.numeratoriRequest(recordId, null, numContratto,dataFineValidita);
        req.setTimeout(requestTimeout);
        System.debug('request: ' + req);

        try {
            
            HttpResponse response = new Http().send(req);
            //Per fare i TEST della LETTERA LDRAGO START - cancellare
            //return getNumeratoriTESTLDRAGO();
            //Per fare i TEST della LETTERA LDRAGO END - cancellare
           return getNumeratoriEnd(response);
            
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getNumeratoriStart', recordId + ' - ' + numContratto + ' - ' + String.valueOf(dataFineValidita), e.getMessage(), String.valueOf(e.getLineNumber()),'AQP_Integration_Log');
            AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
            result.esito = 'KO';
            result.messaggio = e.getMessage();
            return result;
            
        }
        

    }


    public static AQP_SAPUtility.retWrapper getNumeratoriEnd(HttpResponse response){
        System.debug('END getNumeratori');
        //argsWrapper args = (argsWrapper)state;
        
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        result.esito = 'OK';
        List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(response);
        try {
            
            System.debug('resList: ' + JSON.serializePretty(resList));
            Integer statusCode = response.getStatusCode();

            //getione errori
            if (statusCode<200 || statusCode>=300) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getNumeratoriEnd', JSON.serializePretty(resList), 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log');
                result.esito  ='KO';
                result.messaggio = 'status code error: ' + String.valueOf(statusCode);
                return result;
            }

            AQP_SAPUtility.retWrapper isEsitoOK = AQP_SAPUtility.isWSResponseOK(resList);
            if(isEsitoOK.esito =='KO'){
                //esito = 'KO';
                AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getNumeratoriEnd', JSON.serializePretty(resList), isEsitoOK.messaggio, '0', 'AQP_Integration_Log');
                
                return isEsitoOK;

            }


            List<Map<String, Object>> listElaborata =  AQP_SAPUtility.convertToMapList(resList);
            System.debug('listElaborata: ' + JSON.serializePretty(listElaborata));
            result.body = listElaborata;
            
            
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getNumeratoriEnd', JSON.serializePretty(resList), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log');
            result.esito  ='KO';
            result.messaggio = e.getMessage();
            return result;
        }        
        
        return result;
    }

    public static AQP_SAPUtility.retWrapper getLettureStart(Id recordId, String numContratto, Date dataFineValidita){
        //metodo che chiama la get del ws dei letture
        Integer requestTimeout = 2000;
        HttpRequest req = AQP_SchedaClienteRequestGenerator.lettureRequest(recordId, null, numContratto,dataFineValidita);
        req.setTimeout(requestTimeout);
        System.debug('request: ' + req);
        try {
            HttpResponse response = new Http().send(req);
            //Per fare i TEST della LETTERA LDRAGO START - cancellare
            //return getLettureTESTLDRAGO();
            //Per fare i TEST della LETTERA LDRAGO END - cancellare
            return getLettureEnd(response);
            
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getLettureStart', recordId + ' - ' + numContratto + ' - ' + String.valueOf(dataFineValidita), e.getMessage(), String.valueOf(e.getLineNumber()),'AQP_Integration_Log');
            AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
            result.esito = 'KO';
            result.messaggio = e.getMessage();
            return result;
            
        }
        

    }

    public static AQP_SAPUtility.retWrapper getLettureEnd(HttpResponse response){
        System.debug('END getLetture');
        //argsWrapper args = (argsWrapper)state;
        
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        result.esito = 'OK';
        List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(response);
        try {
            
            System.debug('resList: ' + JSON.serializePretty(resList));
            Integer statusCode = response.getStatusCode();

            //getione errori
            if (statusCode<200 || statusCode>=300) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getLettureEnd', JSON.serializePretty(resList), 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log');
                result.esito  ='KO';
                result.messaggio = 'status code error: ' + String.valueOf(statusCode);
                return result;
            }

            AQP_SAPUtility.retWrapper isEsitoOK = AQP_SAPUtility.isWSResponseOK(resList);
            if(isEsitoOK.esito =='KO'){
                //esito = 'KO';
                AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getLettureEnd', JSON.serializePretty(resList), isEsitoOK.messaggio, '0', 'AQP_Integration_Log');
                
                return isEsitoOK;

            }


            List<Map<String, Object>> listElaborata =  AQP_SAPUtility.convertToMapList(resList);
            System.debug('listElaborata: ' + JSON.serializePretty(listElaborata));
            result.body = listElaborata;
            
            
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAPIntegrazioneLettere', 'getLettureEnd', JSON.serializePretty(resList), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log');
            result.esito  ='KO';
            result.messaggio = e.getMessage();
            return result;
        }        
        
        return result;
    }

    
    /*public static AQP_SAPUtility.retWrapper getNumeratoriTESTLDRAGO(){
    
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        // Definisci il corpo JSON come stringa
        String jsonBody = '{'+
            '"ESITO": "OK",'+
            '"ESITO_MESSAGE": "",'+
            '"NUMERATORI": ['+
                '{'+
                    '"NUMERO_CONTRATTO": "3871022135",'+
                    '"DATA_FINE_VALIDITA_APP": "2023-04-17",'+
                    '"BAUFORM": "Statico Ultrasuoni MID R800",'+
                    '"MATNR": "5001-2USO72",'+
                    '"SERGE": "",'+
                    '"SERNR": "3D200053",'+
                    '"HERST": "D-Abb - WaterTech",'+
                    '"BAUTXT": "Q3 4",'+
                    '"BIS_NUM": "9999-12-31",'+
                    '"Anlage": "0000852987",'+
                    '"ditta_cnt": "D",'+
                    '"tipo_cnt": "2",'+
                    '"matricola_cnt": "3D200053819",'+
                    '"Data_Fine_validit1": "9999-12-31",'+
                    '"Data_Inizio_validit": "2022-12-28",'+
                    '"EINBDAT": "00000000"'+
                '}'+
            ']'+
    '}';

        // Deserializza la stringa JSON in un oggetto Apex usando la classe System.JSON
        Map<String, Object> parsedJson = (Map<String, Object>)JSON.deserializeUntyped(jsonBody);

        // Imposta i valori ESITO e ESITO_MESSAGE
        result.esito = (String)parsedJson.get('ESITO');
        result.messaggio = (String)parsedJson.get('ESITO_MESSAGE');
        // Ottieni il campo CONT_LETT come lista di oggetti
        List<Object> contLettObjects = (List<Object>)parsedJson.get('NUMERATORI');

        // Aggiungi le mappe della lista al campo body della classe retWrapper
        for (Object contLettObj : contLettObjects) {
            // Verifica che l'oggetto sia una mappa
            if (contLettObj instanceof Map<String, Object>) {
                Map<String, Object> contLettMap = (Map<String, Object>)contLettObj;
                result.body.add(contLettMap);
            }
        }
        // Ora hai costruito l'oggetto retWrapper con i valori dal corpo JSON
        System.debug(result);
        return result;

    }

    public static AQP_SAPUtility.retWrapper getAddebitoTESTLDRAGO(){
    
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        // Definisci il corpo JSON come stringa
        String jsonBody = '{'+
            '"Totale_IVA_Inclusa" : "1008.62",'+
            '"Percentuale_IVA" : "0.10",'+
            '"Prezzo_IVA_esclusa" : " 916.93",'+
            '"ESITO_MESSAGE" : "200",'+
            '"ESITO" : "OK"'+
         ' }';

        // Deserializza la stringa JSON in un oggetto Apex usando la classe System.JSON
        Map<String, Object> parsedJson = (Map<String, Object>)JSON.deserializeUntyped(jsonBody);

        // Imposta i valori ESITO e ESITO_MESSAGE
        result.esito = (String)parsedJson.get('ESITO');
        result.messaggio = (String)parsedJson.get('ESITO_MESSAGE');
        
    Map<String, String> infoMap = new Map<String, String>();
    infoMap.put('Totale_IVA_Inclusa', (String)parsedJson.get('Totale_IVA_Inclusa'));
    infoMap.put('Percentuale_IVA', (String)parsedJson.get('Percentuale_IVA'));
    infoMap.put('Prezzo_IVA_esclusa', (String)parsedJson.get('Prezzo_IVA_esclusa'));

    // Aggiungi la mappa al campo body della classe retWrapper
    result.body.add(infoMap);

        System.debug(result);
        return result;

    }

    
    public static AQP_SAPUtility.retWrapper getLettureTESTLDRAGO(){
    
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        // Definisci il corpo JSON come stringa
        String jsonBody = '{'+
        '"ESITO": "OK",'+
        '"ESITO_MESSAGE": "",'+
        '"CONT_LETT": ['+
            '{'+
                '"NUMERO_CONTRATTO": "3871022135",'+
                '"DATA_FINE_VALIDITA": "9999-12-31",'+
                '"desc_stato_lettura": "Attivo",'+
                '"ditta_cnt": "D",'+
                '"tipo_cnt": "2",'+
                '"matricola_cnt": "3D200053819",'+
                '"ablestyp": "03",'+
                '"v_zwstand": "34",'+
                '"text40_tipo": "Lettura ricostruzione consumi art. 28",'+
                '"aktiv": "1",'+
                '"stanzvor": "06",'+
                '"info_fermo_contatore": "",'+
                '"anlage": "0000852987",'+
                '"erdat": "2023-07-07",'+
                '"adat": "2023-07-11"'+
            '},'+
            '{'+
                '"NUMERO_CONTRATTO": "3871022135",'+
                '"DATA_FINE_VALIDITA": "9999-12-31",'+
                '"desc_stato_lettura": "Attivo",'+
                '"ditta_cnt": "D",'+
                '"tipo_cnt": "2",'+
                '"matricola_cnt": "3D200053819",'+
                '"ablestyp": "03",'+
                '"v_zwstand": "34",'+
                '"text40_tipo": "Lettura reale AQP",'+
                '"aktiv": "1",'+
                '"stanzvor": "06",'+
                '"info_fermo_contatore": "",'+
                '"anlage": "0000852987",'+
                '"erdat": "2023-07-07",'+
                '"adat": "2023-05-11"'+
            '}'+
        ']'+
    '}';

        // Deserializza la stringa JSON in un oggetto Apex usando la classe System.JSON
        Map<String, Object> parsedJson = (Map<String, Object>)JSON.deserializeUntyped(jsonBody);

        // Imposta i valori ESITO e ESITO_MESSAGE
        result.esito = (String)parsedJson.get('ESITO');
        result.messaggio = (String)parsedJson.get('ESITO_MESSAGE');
        // Ottieni il campo CONT_LETT come lista di oggetti
        List<Object> contLettObjects = (List<Object>)parsedJson.get('CONT_LETT');

        // Aggiungi le mappe della lista al campo body della classe retWrapper
        for (Object contLettObj : contLettObjects) {
            // Verifica che l'oggetto sia una mappa
            if (contLettObj instanceof Map<String, Object>) {
                Map<String, Object> contLettMap = (Map<String, Object>)contLettObj;
                result.body.add(contLettMap);
            }
        }
        // Ora hai costruito l'oggetto retWrapper con i valori dal corpo JSON
        System.debug(result);
        return result;

    }*/
    
}