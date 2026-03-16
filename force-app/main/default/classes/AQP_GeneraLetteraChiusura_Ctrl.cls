public with sharing class AQP_GeneraLetteraChiusura_Ctrl {
    @AuraEnabled
    public static String createPDFCase(Id caseId) {
        try {
            List<Case> cList = [
                SELECT Id, CaseNumber, AQP_Contract__c, AQP_Tassonomia__r.AQP_Template_Chiusura__r.name, AQP_Testo_Lettera__c, AQP_Data_sostituzione_Contatore__c, AQP_Ricalcolo_Consumi_Dal__c, AQP_Ricalcolo_Consumi_Al__c, AQP_tipoconsumo__c, AQP_Categoria_Tariffa__c, AQP_MCubi__c, AQP_Lettura_Mcubi__c, AQP_Data_Consumo_Dal__c, AQP_Lettura_Mcubi_Dal__c, AQP_Data_Consumo_Al__c, AQP_Lettura_Mcubi_Al__c, AQP_Media_MCubi__c, AQP_Riscontro_Segnalazione_Guasto__c, AQP_Data_Sopralluogo__c, AQP_Lettura_Mcubi_Sopralluogo__c, AQP_Data_richiesta__c, Esito__c, (SELECT AQP_Pressione_Misurata_Atm__c FROM Verbale_Livello_Pressione__r LIMIT 1)
                FROM Case
                WHERE Id = :caseId
            ];
            if (String.isEmpty(cList[0].AQP_Testo_Lettera__c)) {
                Case caseRec = cList[0];
                String messaggio = '';
                Decimal consumoAnnuale = Decimal.valueOf([SELECT AQP_Operando_AQ_CONSANN__c FROM Contract WHERE Id = :caseRec.AQP_Contract__c LIMIT 1].AQP_Operando_AQ_CONSANN__c);
                if (cList[0].AQP_Tassonomia__r.AQP_Template_Chiusura__r.name == 'LetteraCA') {
                    Date dataSostContatore = caseRec.AQP_Data_sostituzione_Contatore__c;
                    Date ricalcoloConsumiDal = caseRec.AQP_Ricalcolo_Consumi_Dal__c;
                    Date ricalcoloConsumiAl = caseRec.AQP_Ricalcolo_Consumi_Al__c;
                    String tipoConsumo = caseRec.AQP_tipoconsumo__c;
                    String categoriaTariffa = caseRec.AQP_Categoria_Tariffa__c;
                    Decimal mcubiPrec = caseRec.AQP_MCubi__c;
                    Decimal letturaMcubi = caseRec.AQP_Lettura_Mcubi__c;

                    String dataSostContatoreStr = dataSostContatore != null ? dataSostContatore.format() : ' ';
                    String ricalcoloConsumiDalStr = ricalcoloConsumiDal != null ? ricalcoloConsumiDal.format() : ' ';
                    String ricalcoloConsumiAlStr = ricalcoloConsumiAl != null ? ricalcoloConsumiAl.format() : ' ';

                    String fraseTipoConsumo = '';
                    if (tipoConsumo == '1') {
                        Integer consumoMCubi = Math.round(consumoAnnuale);
                        Integer consumoLitriGiorno = Math.round((consumoAnnuale / 365) * 1000);
                        fraseTipoConsumo = 'calcolato per l’anno corrente pari a metri cubi ' + consumoMCubi + ' ovvero ' + consumoLitriGiorno + ' litri/giorno';
                    } else if (tipoConsumo == '0') {
                        if (categoriaTariffa == 'APD2_NR') {
                            fraseTipoConsumo = 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi 27 ovvero 74 litri/giorno per modulo contrattuale';
                        } else {
                            fraseTipoConsumo = 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi 27 ovvero 74 litri/giorno per ogni componente del nucleo familiare';
                        }
                    } else if (tipoConsumo == '2') {
                        fraseTipoConsumo = 'della tipologia d’utenza di appartenenza (uso COMMERCIALE) pari a metri cubi 158 ovvero 433 litri/giorno per ogni modulo contrattuale';
                    }

                    messaggio = 'Questa Azienda ha provveduto in data ' + dataSostContatoreStr + ' alla sostituzione del contatore posto al servizio della Sua utenza perché risultato malfunzionante come da verbale allegato.\n' + 'Pertanto, per il periodo dal ' + ricalcoloConsumiDalStr + ' al ' + ricalcoloConsumiAlStr + ', sono stati ricostruiti i consumi non correttamente misurati in base a quanto previsto dalla Deliberazione ARERA (Autorità di Regolazione per Energia Reti e Ambiente) n. 218/2016 e della vigente Carta del Servizio Idrico Integrato di AQP, adottando come consumo di riferimento il consumo medio annuo (Ca) ' + fraseTipoConsumo + '.\n' + 'Ciò ha determinato il riposizionamento della lettura di sostituzione del contatore da ' + (mcubiPrec != null ? mcubiPrec : 0) + ' metri cubi a ' + (letturaMcubi != null ? letturaMcubi : 0) + ' metri cubi.\n' + 'Gli importi calcolati sulla base della ricostruzione effettuata saranno considerati nella prossima fattura utile.';
                } else if (cList[0].AQP_Tassonomia__r.AQP_Template_Chiusura__r.name == 'Raccomandata_AR') {
                    Date dataSostContatore = caseRec.AQP_Data_sostituzione_Contatore__c;
                    Date ricalcoloConsumiDal = caseRec.AQP_Ricalcolo_Consumi_Dal__c;
                    Date ricalcoloConsumiAl = caseRec.AQP_Ricalcolo_Consumi_Al__c;
                    String tipoConsumo = caseRec.AQP_tipoconsumo__c;
                    String categoriaTariffa = caseRec.AQP_Categoria_Tariffa__c;
                    Decimal mcubiPrec = caseRec.AQP_MCubi__c;
                    Decimal letturaMcubi = caseRec.AQP_Lettura_Mcubi__c;

                    Date dataConsumiDal = caseRec.AQP_Data_Consumo_Dal__c;
                    Decimal letturaMCubiDal = caseRec.AQP_Lettura_Mcubi_Dal__c;
                    Date dataConsumiAl = caseRec.AQP_Data_Consumo_Al__c;
                    Decimal letturaMCubiAl = caseRec.AQP_Lettura_Mcubi_Al__c;
                    String mediaMCubi = caseRec.AQP_Media_MCubi__c;

                    String fraseRiscontro = '';
                    if (caseRec.AQP_Riscontro_Segnalazione_Guasto__c) {
                        String dataSopr = (caseRec.AQP_Data_Sopralluogo__c != null ? caseRec.AQP_Data_Sopralluogo__c.format() : '');
                        fraseRiscontro = 'I nostri incaricati, in data ' + dataSopr + ' hanno effettuato un sopralluogo riscontrando che il contatore segnava ' + (caseRec.AQP_Lettura_Mcubi_Sopralluogo__c != null ? caseRec.AQP_Lettura_Mcubi_Sopralluogo__c : 0) + ' metri cubi.\n';
                    }

                    String dataSostContatoreStr = dataSostContatore != null ? dataSostContatore.format() : '';
                    String ricalcoloConsumiDalStr = ricalcoloConsumiDal != null ? ricalcoloConsumiDal.format() : '';
                    String ricalcoloConsumiAlStr = ricalcoloConsumiAl != null ? ricalcoloConsumiAl.format() : '';
                    String dataConsumiDalStr = dataConsumiDal != null ? dataConsumiDal.format() : '';
                    String dataConsumiAlStr = dataConsumiAl != null ? dataConsumiAl.format() : '';

                    messaggio = 'Questa Azienda ha rilevato, in sede di controlli preliminari alla fatturazione ed a seguito delle periodiche letture accertate, un forte consumo nel periodo dal ' + dataConsumiDalStr + ' (lettura ' + (letturaMCubiDal != null ? letturaMCubiDal : 0) + ' metri cubi) al ' + dataConsumiAlStr + ' (lettura ' + (letturaMCubiAl != null ? letturaMCubiAl : 0) + ' metri cubi) pari ad una media di ' + (mediaMCubi != 'null' ? mediaMCubi : '') + ' litri per giorno.\n' + fraseRiscontro + 'In relazione all’accaduto, La invitiamo a verificare la Sua rete di distribuzione idrica interna a valle del contatore AQP.\n' + 'I relativi addebiti dei consumi saranno inclusi nella prossima fattura che potrà eventualmente richiedere di rateizzare.\n' + 'In ogni caso i nostri Uffici Commerciali restano a Sua completa disposizione per qualsiasi chiarimento in ordine alla situazione fattuale ivi compresa la valutazione di una eventuale perdita interna.';
                } else if (cList[0].AQP_Tassonomia__r.AQP_Template_Chiusura__r.name == 'Chiusura Verifica Livello Pressione') {
                    // Recuperiamo i dati per la formattazione
                    String dataRicezione = caseRec.AQP_Data_richiesta__c != null ? caseRec.AQP_Data_richiesta__c.format('dd/MM/yyyy') : '';
                    String oraRicezione = caseRec.AQP_Data_richiesta__c != null ? caseRec.AQP_Data_richiesta__c.format('HH:mm') : '';

                    // Recuperiamo la pressione misurata dal verbale
                    Decimal pressioneMisurata = 0;
                    if (!caseRec.Verbale_Livello_Pressione__r.isEmpty()) {
                        pressioneMisurata = caseRec.Verbale_Livello_Pressione__r[0].AQP_Pressione_Misurata_Atm__c != null ? caseRec.Verbale_Livello_Pressione__r[0].AQP_Pressione_Misurata_Atm__c : 0;
                    }

                    // Recuperiamo il valore di accoglimento
                    Boolean accolta = (caseRec.Esito__c == 'Positivo');

                    // Componiamo il messaggio dinamico
                    messaggio = 'In relazione alla richiesta in oggetto, in data ' + dataRicezione + ' alle ore ' + oraRicezione + ' ' + 'questa Società ha rilevato una pressione pari a ' + String.valueOf(pressioneMisurata) + ' bar, ';

                    if (!accolta) {
                        messaggio += 'non ';
                    }

                    messaggio += 'inferiore al livello di servizio previsto dal Regolamento del Servizio Idrico integrato, pari a 0,5 bar. ' + 'Pertanto le comunichiamo che con la prossima fattura ';

                    if (accolta) {
                        messaggio += 'non ';
                    }

                    messaggio += 'Le sarà addebitato il costo della verifica secondo la tariffa vigente.';

                    // Ora 'messaggio' contiene il testo formattato che può essere inviato o visualizzato
                }
                caseRec.AQP_Testo_Lettera__c = messaggio;
                caseRec.AQP_Template_Dinamico__c = cList[0].AQP_Tassonomia__r.AQP_Template_Chiusura__r.name;
                update caseRec;
            } else {
                Id documentTemplateIdSingle = [
                    SELECT Id
                    FROM vlocity_cmt__DocumentTemplate__c
                    WHERE Name = :cList[0].AQP_Tassonomia__r.AQP_Template_Chiusura__r.Name AND vlocity_cmt__IsActive__c = TRUE
                ]
                .Id;
                System.debug('cList: ' + cList);
                System.debug('cList: ' + documentTemplateIdSingle);
                if (!cList.isEmpty()) {
                    Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => cList[0].Id, 'returnAsPdf' => false, 'templateId' => documentTemplateIdSingle, 'title' => 'Lettera di Chiusura: ' + cList[0].CaseNumber, 'outputFileFormat' => 'pdf', 'contextId' => cList[0].Id }, new Map<String, Object>());
                    System.debug('Response ' + response);
                    System.debug('Parameters ' + cList[0].Id + ' ' + cList[0].CaseNumber + ' ' + documentTemplateIdSingle);
                    if (response.get('isSuccessfulTransaction') == true || Test.isRunningTest()) {
                        AQP_DettagliDocumentGeneration__c dettagli = new AQP_DettagliDocumentGeneration__c(Reference_Object__c = caseId, Title__c = 'Lettera di Chiusura: ' + cList[0].CaseNumber, ContextId__c = caseId, Job_Id__c = (String) response.get('jobId'), TemplateId__c = documentTemplateIdSingle);
                        insert dettagli;
                        List<ContentDocumentLink> linkOfDocument = [
                            SELECT id, ContentDocument.createdDate, ContentDocument.FileExtension, ContentDocument.Title, LinkedEntityId, ShareType, ContentDocumentId, ContentDocument.LatestPublishedVersionId, ContentDocument.LatestPublishedVersion.ContentId__c
                            FROM ContentDocumentLink
                            WHERE LinkedEntityId = :caseId AND contentDocument.Title = :dettagli.Title__c
                        ];
                        ContentDocument cd = new ContentDocument();
                        DateTime tempDT;
                        for (ContentDocumentLink cdl : linkOfDocument) {
                            if (cd.Id == null) {
                                cd.Id = cdl.ContentDocumentId;
                                tempDT = cdl.ContentDocument.createdDate;
                            } else {
                                if (tempDT < cdl.ContentDocument.createdDate) {
                                    cd.Id = cdl.ContentDocumentId;
                                }
                            }
                        }
                        if (cd.Id != null) {
                            //delete cd;
                            futuredeletefile(cd.Id);
                        }
                    } else {
                        return (String) response.get('errorMessage');
                    }
                }
            }

            return 'OK';
        } catch (Exception e) {
            return e.getMessage();
        }
    }

    @Future(Callout=true)
    public static void futuredeletefile(string cdId) {
        String AQP_DevNamedCredential = 'callout:AQP_DevNamedCredential';
        Http http = new Http();
        map<string, string> request = new Map<string, string>();
        request.put('fileId', cdId);

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(AQP_DevNamedCredential + '/services/apexrest/deleteFileAsAdmin');
        req.setBody(JSON.serialize(request));
        req.setHeader('Content-type', 'application/json;charset=UTF-8;');
        HttpResponse res = http.send(req);
        string esito = res.getBody();
    }
}