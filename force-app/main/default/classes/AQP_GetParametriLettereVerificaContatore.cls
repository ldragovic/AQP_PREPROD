public class AQP_GetParametriLettereVerificaContatore {
    public static AQP_SAPUtility.retWrapper aggiornaVerbale(Id recordId) {
        //metodo che chiama il getParmas e ne usa i risultati per aggiornare il verbale
        String numContratto = AQP_SAPUtility.getNumeroContrattoFromRecordId(recordId);
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        result.esito = 'OK';

        List<AQP_Verbale_Verifica_Contatore__c> vvcList = [SELECT Id, AQP_Ricalcolo_Consumi_Dal__c, AQP_Ricalcolo_Consumi_Al__c, AQP_Lettura_Mcubi__c, AQP_Ditta__c, AQP_tipo__c, AQP_Matricola_Contatore__c FROM AQP_Verbale_Verifica_Contatore__c WHERE AQP_Case__c = :recordId LIMIT 1];
        if (vvcList.isEmpty()) {
            result.esito = 'KO';
            result.messaggio = 'Verbale Verifica Contatore non trovato';
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'aggiornaVerbale', recordId, result.messaggio, '0', 'AQP_Log_RT');
            return result;
        }
        AQP_Verbale_Verifica_Contatore__c vvc = vvcList[0];
        AQP_SAPUtility.retWrapper getParamResult = getParams(recordId, numContratto, null, vvc);
        if (getParamResult.esito == 'KO') {
            return getParamResult;
        }
        Map<String, Object> params = getParamResult.body[0];
        vvc.AQP_Ricalcolo_Consumi_Dal__c = (Date) params.get('Ricalcolo_Consumi_Dal');
        vvc.AQP_Ricalcolo_Consumi_Al__c = (Date) params.get('Ricalcolo_Consumi_Al');
        //vvc.AQP_Lettura_Mcubi__c = (Decimal) params.get('Lettura_Mcubi');
        vvc.AQP_Matricola__c = (String) params.get('Matricola');
        //vvc.AQP_Data_Sostituzione_Contatore__c = (Date) params.get('Data_Sostituzione_Contatore');
        vvc.AQP_Importo_da_addebitare__c = (Decimal) params.get('Addebito');
        try {
            update vvc;
        } catch (Exception e) {
            result.esito = 'KO';
            result.messaggio = e.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getRicalcoloConsumiAl', recordId, result.messaggio, String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return result;
        }
        return result;
    }

    public static AQP_SAPUtility.retWrapper getParams(Id recordId, String numContratto, Date dataFineValidita, AQP_Verbale_Verifica_Contatore__c vvc) {
        //metodo che chiama sap e costruisce un wrapper contenente i parametri calcolati e informazioni sull'esito del calcolo
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        result.esito = 'OK';

        Case c = AQP_SAPUtility.getSPFieldsFromCaseId(recordId);
        Decimal codiceImpiantoNum = Decimal.valueOf(c.AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c); // LDRAGO
        String codiceImpianto = String.valueOf(codiceImpiantoNum); // LDRAGO
        String matricola = c.AQP_Contatore_in_verifica__r.AQP_Matricola_Contatore_Cliente__c;
        //chiamata integrazioni
        //AQP_SAPUtility.retWrapper numeratoriWrapper = AQP_SAPIntegrazioneLettere.getNumeratoriStart(recordId, numContratto, dataFineValidita);
        System.debug('getParams - getLettureStart');
        //if (numeratoriWrapper.esito == 'KO') {
        //    return numeratoriWrapper;
        //}
        /*AQP_SAPUtility.retWrapper lettureWrapper = AQP_SAPIntegrazioneLettere.getLettureStart(recordId, numContratto, dataFineValidita);
        if (lettureWrapper.esito == 'KO') {
            return lettureWrapper;
        }*/
        AQP_TL_GetLetture.getLettureOutput lettureWrapper = AQP_TL_GetLetture.callGetLetture(numContratto, '', String.valueOf(dataFineValidita), '28');
        if (lettureWrapper.Status == 'KO') {
            result.esito = 'KO';
            result.messaggio = lettureWrapper.error.message;
            return result;
        }
        AQP_SAPUtility.retWrapper addebitiIntWrapper = AQP_SAPIntegrazioneLettere.getAddebitoStart(recordId);
        //getione errori integrazioni
        if (addebitiIntWrapper.esito == 'KO') {
            return addebitiIntWrapper;
        }
        //calcolo parametri
        Map<String, Object> paramMap = new Map<String, Object>();
        AQP_SAPUtility.retWrapper rCAWrapper = getRicalcoloConsumiAl(lettureWrapper.readings, codiceImpianto, matricola);
        Date RCA;
        if (rCAWrapper.body.size() > 0) {
            RCA = (Date) rCAWrapper.body[0].get('Ricalcolo_Consumi_Al');
            paramMap.put('Ricalcolo_Consumi_Al', RCA);
            Decimal lettura = (Decimal) rCAWrapper.body[0].get('Lettura_Mcubi');
            paramMap.put('Lettura_Mcubi', lettura);
        }
        AQP_SAPUtility.retWrapper rCDWrapper = getRicalcoloConsumiDal(lettureWrapper.readings, codiceImpianto, matricola, RCA);
        if (rCDWrapper.body.size() > 0) {
            Date RCD = (Date) rCDWrapper.body[0].get('Ricalcolo_Consumi_Dal');
            paramMap.put('Ricalcolo_Consumi_Dal', RCD);
        }
        /*AQP_SAPUtility.retWrapper matDatSostWrapper = getMatricolaAndDataInizioValidita(recordId, vvc, numeratoriWrapper.body, codiceImpianto);
        if (matDatSostWrapper.esito == 'KO') {
            return matDatSostWrapper;
        }
        */
        String mat = matricola;
        List<vlocity_cmt__InventoryItem__c> vIt = [SELECT id, vlocity_cmt__InstallDate__c FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO AND vlocity_cmt__ServicePointId__c = :c.AQP_Service_Point__c];
        Date dataSost;
        if (c.AQP_Contatore_in_verifica__c != vIt[0].id) {
            dataSost = vIt[0].vlocity_cmt__InstallDate__c;
        }
        paramMap.put('Matricola', mat);
        paramMap.put('Data_Sostituzione_Contatore', dataSost);

        AQP_SAPUtility.retWrapper addebitoWrapper = getAddebito(addebitiIntWrapper.body);
        if (addebitoWrapper.esito == 'KO') {
            return addebitoWrapper;
        }
        String addebitoString = (String) addebitoWrapper.body[0].get('Addebito');
        Decimal addebito = Decimal.valueOf(addebitoString);
        paramMap.put('Addebito', addebito);
        result.body.add(paramMap);
        System.debug('result: ' + result);
        return result;
    }

    public static AQP_SAPUtility.retWrapper getRicalcoloConsumiAl(List<AQP_TL_GetLetture.getLettureReadingsOutput> letture, String codiceImpianto, String matricola) {
        //metodo che calcola i parametri Ricalcolo_Consumi_Al e Lettura_Mcubi
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        System.debug('codiceImpianto: ' + codiceImpianto);
        System.debug('matricola: ' + matricola);
        Date resultDate = null;
        Decimal valLett = null;
        System.debug('letture: ' + letture);
        for (AQP_TL_GetLetture.getLettureReadingsOutput lettura : letture) {
            if (lettura.Ciu == codiceImpianto && lettura.meterSerialNumber == matricola && lettura.readingDate != null && lettura.Reading != null) {
                Date newDate = Date.valueOf(lettura.readingDate);
                if (resultDate == null || newDate > resultDate) {
                    resultDate = newDate;
                    valLett = Decimal.valueOf(lettura.Reading);
                }
            }
        }

        if (resultDate == null) {
            result.esito = 'OK';
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getRicalcoloConsumiAl', JSON.serialize(letture), result.messaggio, '0', 'AQP_Log_RT');
            return result;
        }
        result.esito = 'OK';
        Map<String, Object> resBody = new Map<String, Object>();
        resBody.put('Ricalcolo_Consumi_Al', resultDate);
        resBody.put('Lettura_Mcubi', valLett);
        result.body.add(resBody);
        return result;
    }

    public static AQP_SAPUtility.retWrapper getRicalcoloConsumiDal(List<AQP_TL_GetLetture.getLettureReadingsOutput> letture, String codiceImpianto, String matricola, Date ricalcoloConsumiAl) {
        //metodo che calcola il parametro Ricalcolo_Consumi_Dal
        //le indicazioni di AQP indicavano --> select max(adat)from table (SAPH_ZFOVW_Z7.get_data_filtered('VERTRAG = ''3962077443'' and ANLAGE =''0000926264'' and matricola_cnt =''00210471'' and adat <''20211207'' '))
        //20240514 ad oggi prendiamo la data delle letture più vicina a RicalcoloConsumiAl
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        //List<Map<String,Object>> lettFiltrate = new List<Map<String,Object>>();
        Date resultDate = null;
        /*List<String> tex40Values = new List<String>();
        tex40Values.add('Lettura reale AQP');
        tex40Values.add('Lettura derivata per interpolazione');
        tex40Values.add('Lettura GALO');
        tex40Values.add('Autolettura reale');
        tex40Values.add('Lettura mod 131');
        tex40Values.add('Lettura Walk-by');
        lettura.containsKey('text40_tipo') && tex40Values.contains((String) lettura.get('text40_tipo'))*/
        for (AQP_TL_GetLetture.getLettureReadingsOutput lettura : letture) {
            if (lettura.Ciu == codiceImpianto && lettura.meterSerialNumber == matricola && lettura.readingDate != null && lettura.Reading != null) {
                Date newDate = Date.valueOf(lettura.readingDate);
                if (newDate < ricalcoloConsumiAl && (resultDate == null || newDate > resultDate)) {
                    resultDate = newDate;
                }
            }
        }

        if (resultDate == null) {
            result.esito = 'OK';
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getRicalcoloConsumiDal', JSON.serialize(letture), result.messaggio, '0', 'AQP_Log_RT');
            return result;
        }
        result.esito = 'OK';
        Map<String, Object> resBody = new Map<String, Object>();
        resBody.put('Ricalcolo_Consumi_Dal', resultDate);
        result.body.add(resBody);
        return result;
    }

    public static AQP_SAPUtility.retWrapper getAddebito(List<Map<String, Object>> addebiti) {
        Map<String, Object> addebito = addebiti[0];
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        if (!addebito.containsKey('Totale_IVA_Inclusa')) {
            result.esito = 'KO';
            result.messaggio = 'Addebito totale non trovato';
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getAddebito', JSON.serialize(addebiti), result.messaggio, '0', 'AQP_Log_RT');
            return result;
        }

        result.esito = 'OK';
        Map<String, Object> resBody = new Map<String, Object>();
        resBody.put('Addebito', addebito.get('Totale_IVA_Inclusa'));
        result.body.add(resBody);
        return result;
    }

    public static AQP_SAPUtility.retWrapper getMatricolaAndDataInizioValidita(Id recordId, AQP_Verbale_Verifica_Contatore__c vvc, List<Map<String, Object>> numeratori, String codiceImpianto) {
        AQP_SAPUtility.retWrapper result = new AQP_SAPUtility.retWrapper();
        List<Case> caseList = [SELECT Id, AQP_Testo_Tassonomia__c FROM Case WHERE Id = :recordId];
        /*
            //Per fare i TEST della LETTERA LDRAGO START - cancellare
            boolean ldrago = true;
            if(ldrago){
                AQP_SAPUtility.retWrapper resultLett = new AQP_SAPUtility.retWrapper();
                resultLett = AQP_SAPIntegrazioneLettere.getNumeratoriTESTLDRAGO(); 
                Map<String, Object> numeratoreScelto = numeratori[0];
                Map<String, Object> resBody = new Map<String, Object>();
                resBody.put('Data_Sostituzione_Contatore', Date.valueOf('2022-12-28'));
                String matricolaDaInserire = '3D200053819';
                resBody.put('Matricola', matricolaDaInserire);
                result.esito = 'OK';
                result.body.add(resBody);
                return result;
            }
            //Per fare i TEST della LETTERA LDRAGO END - cancellare
            */
        if (caseList.isEmpty()) {
            result.esito = 'KO';
            result.messaggio = 'Case non trovato';
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getMatricolaAndDataInizioValidita', recordId, result.messaggio, '0', 'AQP_Log_RT');
            return result;
        }
        Case c = caseList[0];
        Date maxData;
        Integer index = 0;
        Integer i = 0;
        for (Map<String, Object> num : numeratori) {
            if (num.containsKey('Anlage') && (String) num.get('Anlage') == codiceImpianto && num.containsKey('Data_Fine_Validit1')) {
                if (Date.valueOf((String) num.get('Data_Fine_Validit1')) > maxData || maxData == null) {
                    i = index;
                }
            }
            index++;
        }
        Map<String, Object> numeratoreScelto = numeratori[i];

        if (!numeratoreScelto.containsKey('Data_Inizio_Validit')) {
            result.esito = 'KO';
            result.messaggio = 'data inizio validità non trovata';
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getMatricolaAndDataInizioValidita', JSON.serialize(numeratoreScelto), result.messaggio, '0', 'AQP_Log_RT');
            return result;
        }
        Map<String, Object> resBody = new Map<String, Object>();
        resBody.put('Data_Sostituzione_Contatore', Date.valueOf((String) numeratoreScelto.get('Data_Inizio_Validit')));

        if (c.AQP_Testo_Tassonomia__c != AQP_Constants.TASSONOMIA_VCM) {
            if (!numeratoreScelto.containsKey('ditta_cnt') || !numeratoreScelto.containsKey('tipo_cnt') || !numeratoreScelto.containsKey('matricola_cnt')) {
                result.esito = 'KO';
                result.messaggio = 'ditta, tipo o matricola non trovati';
                AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getMatricolaAndDataInizioValidita', JSON.serialize(numeratoreScelto), result.messaggio, '0', 'AQP_Log_RT');
                return result;
            }

            String matricolaDaInserire = (String) numeratoreScelto.get('ditta_cnt') + (String) numeratoreScelto.get('tipo_cnt') + ltrimZeros((String) numeratoreScelto.get('matricola_cnt')); //sarà da modificare SICURO
            resBody.put('Matricola', matricolaDaInserire);

            result.esito = 'OK';
            result.body.add(resBody);

            return result;
        }

        if (vvc.AQP_tipo__c == null || vvc.AQP_Ditta__c == null || vvc.AQP_Matricola_Contatore__c == null) {
            result.esito = 'KO';
            result.messaggio = 'ditta, tipo o matricola non trovati sul vvc';
            AQP_ErrorLogUtility.createErrorLog('AQP_GetParametriLettereVerificaContatore', 'getMatricolaAndDataInizioValidita', vvc.Id, result.messaggio, '0', 'AQP_Log_RT');
            return result;
        }

        String matricolaDaInserire = vvc.AQP_Ditta__c + vvc.AQP_tipo__c + vvc.AQP_Matricola_Contatore__c;
        resBody.put('Matricola', matricolaDaInserire);

        result.esito = 'OK';
        result.body.add(resBody);

        return result;
    }

    public static String ltrimZeros(String inputString) {
        Integer startIndex = 0;
        List<String> chars = inputString.split('');
        while (startIndex < inputString.length() && chars[startIndex] == '0') {
            startIndex++;
        }
        return inputString.substring(startIndex);
    }
}