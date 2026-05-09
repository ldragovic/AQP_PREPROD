@isTest
public class MockHttpResponseGenerator {
    // Implement this interface method
    //public HTTPResponse respond(HTTPRequest req) {
    //// Optionally, only send a mock response for a specific endpoint
    //// and method.
    //System.assertEquals('https://example.com/example/test', req.getEndpoint());
    //System.assertEquals('GET', req.getMethod());
    //
    //// Create a fake response
    //HttpResponse res = new HttpResponse();
    //res.setHeader('Content-Type', 'application/json');
    //res.setBody('{"example":"test"}');
    //res.setStatusCode(200);
    //return res;
    //}

    public class MockResponseDomiciliazioneEsitoOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Optionally, only send a mock response for a specific endpoint
            // and method.
            //System.assertEquals('https://example.com/example/test', req.getEndpoint());
            //System.assertEquals('GET', req.getMethod());

            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"DESCRIZIONE_ESITO":"IBAN inserito con successo"}');
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseDomiciliazioneEsitoKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"DESCRIZIONE_ESITO":"KO"}');
            res.setStatusCode(404);
            return res;
        }
    }

    public class MockResponseWorkflowSapZOC implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            AQP_WFSap_AttivitaPreventivazione.Response resp = new AQP_WFSap_AttivitaPreventivazione.Response();
            resp.ACK = '';
            resp.codEsito = '';
            resp.esito = '';
            resp.IdCallout = '';
            resp.Messaggio = '';
            resp.numeroODV = '';
            resp.numeroPreventivo = '';
            resp.utenteSAP = '';
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class AQP_SITRestIntegrationWSMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setBody(
                '{"ErrorMessage": "string", "Integrationmessage": "string", "BatchRecordID": "string", "Candidates": [{"Address": "string", "CandidateId": "string", "Civic": "string", "City": "string", "CityId": "string", "District": "string", "DistrictId": "string", "IstatCode": "string", "Latitude": "string", "Longitude": "string", "Province": "string", "ProvinceId": "string", "Region": "string", "StreetId": "string", "StreetName": "string", "StreetNumber": "string", "Toponymy": "string", "ZipCode": "string"}]}'
            );
            response.setStatusCode(200);
            return response;
        }
    }

    public class AQP_DeleteFile implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setBody('OK');
            response.setStatusCode(200);
            return response;
        }
    }

    public class MockResponseAdbLettere implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().indexOf('https://example.com/apiAdb')>=0) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"ESITO": "OK","ESITO_MESSAGE": "200","Prezzo_IVA_esclusa": " 98.39","Percentuale_IVA": "0.10","Totale_IVA_Inclusa": "108.23"}');
                res.setStatusCode(200);
            } else {
                res.setHeader('Content-Type', 'application/json');
                String mockJson = '{'+
                    '"Status":"KO",'+
                    '"isNowInAlarm":true,'+
                    '"error" : {"message":"messaggio"},'+
                    '"readings":[{'+
                    '"Reading":"12345",'+
                    '"meterSerialNumber":"MTR001",'+
                    '"Ciu":"CIU1",'+
                    '"waterSystemCode":"WS1",'+
                    '"contractCode":"C123",'+
                    '"clientCode":"CL001",'+
                    '"clientName":"Mario Rossi",'+
                    '"readingDate":"2024-09-01",'+
                    '"readingType":"34",'+
                    '"readingTypeDesc":"Automatico",'+
                    '"readingTypeSAP":"34",'+
                    '"categoryTypeSAP":"CAT1",'+
                    '"acquisitionMode":"Remote",'+
                    '"isInAlarm":false,'+
                    '"photos":[{'+
                    '"Name":"foto1.jpg",'+
                    '"Photo":"YmFzZTY0X2RhdGE="' + // fake base64
                    '}]'+
                    '}]'+
                    '}';
                res.setBody(mockJson);
                res.setStatusCode(200);
            }
            return res;
        }
    }

    public class MockResponseGetCalendario implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            aQP_GeoCallSchemaController.resposeGetSlot response = new aQP_GeoCallSchemaController.resposeGetSlot();

            // Valori dei campi *'oggetto
            response.result = new aQP_GeoCallSchemaController.Esito();
            response.result.code = 'test';
            response.result.message = 'test';
            response.result.severita = 'test';

            response.elencoFasce = new List<aQP_GeoCallSchemaController.FasciaOraria>();
            for (Integer i = 0; i < 5; i++) {
                aQP_GeoCallSchemaController.FasciaOraria fascia = new aQP_GeoCallSchemaController.FasciaOraria();
                fascia.idApp = '' + 21231 + i;
                fascia.idFascia = '' + 1321231 + i;
                fascia.flagMultiplo = 'test' + i;
                fascia.dataAppuntamento = '20241213';
                fascia.fasciaAApp = '1800';
                fascia.fasciaDaApp = '0900';
                response.elencoFasce.add(fascia);
            }

            response.fasciaPrimaData = new aQP_GeoCallSchemaController.FasciaOraria();
            response.fasciaPrimaData.idApp = '1321231132';
            response.fasciaPrimaData.idFascia = '132123111';
            response.fasciaPrimaData.flagMultiplo = 'test';
            response.fasciaPrimaData.dataAppuntamento = '20241212';
            response.fasciaPrimaData.fasciaAApp = '1800';
            response.fasciaPrimaData.fasciaDaApp = '0900';

            response.CodiceErrore = '000000';
            response.DescrizioneErrore = 'test';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(response));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseAnnullaAppuntamento implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            aQP_GeoCallSchemaController.responseAnnullaAppuntamento response = new aQP_GeoCallSchemaController.responseAnnullaAppuntamento();
            response.esito = 'OK';
            response.descrizioneEsito = 'test';
            response.descrizione = 'test';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(response));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseGetDocumentoFattura implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_GetDocumentoFattura.ResponseGetFattura response = new AQP_GetDocumentoFattura.ResponseGetFattura();
            response.descrizione = 'OK';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(response));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseGetAppAuto implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint() == 'primaData') {
                aQP_GeoCallSchemaController.responsePrimaData response = new aQP_GeoCallSchemaController.responsePrimaData();
                response.IdticketACS = 'test';
                response.IdTicketSOL = 'test';
                response.IdAppuntamentoAgenda = '1111';
                response.FasciaDaAppuntamento = '1800';
                response.FasciaAAppuntamento = '0900';
                response.DataAppuntamento = '20241212';
                response.CodiceErrore = '000000';
                response.DescrizioneErrore = 'test';
                response.Severita = 'test';
                response.IntegrationStatus = 'test';
                response.IntegrationMessage = 'test';
                res.setHeader('Content-Type', 'application/json');
                res.setBody(JSON.serialize(response));
                res.setStatusCode(200);
            } else {
                aQP_GeoCallSchemaController.responseConfermaAppuntamento response = new aQP_GeoCallSchemaController.responseConfermaAppuntamento();
                response.IdticketACS = 'test';
                response.IdTicketSOL = 'test';
                response.IdAppuntamento = '1111';
                response.CodiceErrore = '000000';
                response.DescrizioneErrore = 'test';
                response.Severita = 'test';
                res.setHeader('Content-Type', 'application/json');
                res.setBody(JSON.serialize(response));
                res.setStatusCode(200);
            }

            return res;
        }
    }

    public class MockResponseWizardAnagrafica implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_WizardAnagraficaController.valuesWrapper vwrp = new AQP_WizardAnagraficaController.valuesWrapper();
            vwrp.label = 'label';
            vwrp.value = 'value';
            AQP_WizardAnagraficaController.responseWrapper rwrp = new AQP_WizardAnagraficaController.responseWrapper();
            rwrp.values = new List<AQP_WizardAnagraficaController.valuesWrapper>{ vwrp };
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(rwrp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseCallContrattoAttivo implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_VolturaUtility.responseGetContrattoByImpianto vwrp = new AQP_VolturaUtility.responseGetContrattoByImpianto();
            vwrp.ESITO = 'OK';
            vwrp.ESITO_MESSAGE = '';
            vwrp.Numero_Contratto = '';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(vwrp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseCallContrattoAttivoSchedulableAction implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_VolturaUtility.responseGetContrattoByImpianto vwrp = new AQP_VolturaUtility.responseGetContrattoByImpianto();
            vwrp.ESITO = 'OK';
            vwrp.ESITO_MESSAGE = '';
            vwrp.Numero_Contratto = '123';
            vwrp.Codice_CA = '';
            vwrp.Codice_BP = '';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(vwrp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseCallContrattoAttivoSchedulableActionWithCodiceCA implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_VolturaUtility.responseGetContrattoByImpianto vwrp = new AQP_VolturaUtility.responseGetContrattoByImpianto();
            vwrp.ESITO = 'OK';
            vwrp.ESITO_MESSAGE = '';
            vwrp.Numero_Contratto = '123';
            vwrp.Codice_CA = '123456789';
            vwrp.Codice_BP = null;
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(vwrp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseCallContrattoAttivoSchedulableActionWithCodiceCAAndContract implements HttpCalloutMock {
        public String accountId;
        public MockResponseCallContrattoAttivoSchedulableActionWithCodiceCAAndContract(Id accountId) {
            this.accountId = accountId;
        }
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_VolturaUtility.responseGetContrattoByImpianto vwrp = new AQP_VolturaUtility.responseGetContrattoByImpianto();
            vwrp.ESITO = 'OK';
            vwrp.ESITO_MESSAGE = '';
            vwrp.Numero_Contratto = '123';
            vwrp.Codice_CA = '123456789';
            vwrp.Codice_BP = null;
            vwrp.ctr = new AQP_TestDataFactory.ContractBuilder(this.accountId).withNumeroContratto('159753').build();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(vwrp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseBloccoContratto implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_BloccoSbloccoSAP.bsContrattoResponse resp = new AQP_BloccoSbloccoSAP.bsContrattoResponse();
            resp.Contratto = '';
            resp.ESITO = '';
            resp.MESSAGES = new List<AQP_BloccoSbloccoSAP.bsContrattoRespMESSAGES>{ new AQP_BloccoSbloccoSAP.bsContrattoRespMESSAGES() };
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseSbloccoContratto implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_BloccoSbloccoSAP.bsContrattoResponse resp = new AQP_BloccoSbloccoSAP.bsContrattoResponse();
            resp.Contratto = '';
            resp.ESITO = '';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseBloccoContoContrattuale implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_BloccoSbloccoSAP.bsContoContrattualeResponse resp = new AQP_BloccoSbloccoSAP.bsContoContrattualeResponse();
            resp.CONTRACTACCOUNT = '';
            resp.ESITO = '';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseBloccoFatturazione implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_BloccoSbloccoSAP.bsFatturaResponse resp = new AQP_BloccoSbloccoSAP.bsFatturaResponse();
            resp.DOCUMENTOFATTURA = '';
            resp.ESITO = '';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseScadenzaFatturaMAVBatch implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_Chiusura_Anticipata_WS__mdt chiusuraAnticipataSAP = AQP_Chiusura_Anticipata_WS__mdt.getInstance('ChiusuraAnticipata');
            AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_AnnullaLavori');
            if (req.getEndpoint() == chiusuraAnticipataSAP.Endpoint__c) {
                AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse resp = new AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse();
                AQP_ChiusuraAnticipataSapWS.chiusuraResponse ppp = new AQP_ChiusuraAnticipataSapWS.chiusuraResponse();
                ppp.ESITO = '';
                /*ppp.CODESITO = '';
                 ppp.MESSAGGIO = '';*/
                ppp.CASENUMBER = '';
                resp.ChiusuraResponse = new List<AQP_ChiusuraAnticipataSapWS.chiusuraResponse>{ ppp };
                res.setHeader('Content-Type', 'application/json');
                res.setBody(JSON.serialize(resp));
                res.setStatusCode(200);
            } else if (req.getEndpoint() == integrazione.AQP_Path__c) {
                AQP_AnnullamentoLavoriAqpTech.Response resp = new AQP_AnnullamentoLavoriAqpTech.Response();
                resp.IntegrationMessage = '';
                resp.IntegrationStatus = '';
                res.setHeader('Content-Type', 'application/json');
                res.setBody(JSON.serialize(resp));
                res.setStatusCode(200);
            }
            return res;
        }
    }

    public class MockResponseSchedaClienti implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_Chiusura_Anticipata_WS__mdt chiusuraAnticipataSAP = AQP_Chiusura_Anticipata_WS__mdt.getInstance('ChiusuraAnticipata');
            AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_AnnullaLavori');
            if (req.getEndpoint().contains('Fatture')) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"DESCRIZIONE_ESITO":"OK"}');
                res.setStatusCode(200);
            }
            if (req.getEndpoint().contains('Numeratori')) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"DESCRIZIONE_ESITO":"OK"}');
                res.setStatusCode(200);
            }
            if (req.getEndpoint().contains('Rimborsi')) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"DESCRIZIONE_ESITO":"OK"}');
                res.setStatusCode(200);
            }
            if (req.getEndpoint().contains('Letture')) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"DESCRIZIONE_ESITO":"OK"}');
                res.setStatusCode(200);
            }
            if (req.getEndpoint().contains('Domiciliazione')) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"DESCRIZIONE_ESITO":"OK"}');
                res.setStatusCode(200);
            }
            if (req.getEndpoint().contains('Preventivo')) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"DESCRIZIONE_ESITO":"OK"}');
                res.setStatusCode(200);
            }
            if (req.getEndpoint().contains('Z_BAPI_ESTRATTO_CONTO')) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"DESCRIZIONE_ESITO":"OK"}');
                res.setStatusCode(200);
            }
            return res;
        }
    }

    public class MockResponseSchedaClientiAddebitoOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            // HttpResponse res = new HttpResponse();
            // Create a fake response
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().indexOf('https://example.com/apiAdb')>=0) {
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"ESITO": "OK","ESITO_MESSAGE": "200","Prezzo_IVA_esclusa": " 98.39","Percentuale_IVA": "0.10","Totale_IVA_Inclusa": "108.23"}');
                res.setStatusCode(200);
            } else {
            res.setHeader('Content-Type', 'application/json');
                String mockJson = '{'+
                    '"Status":"OK",'+
                    '"isNowInAlarm":true,'+
                    '"error" : {"message":"messaggio"},'+
                    '"readings":[{'+
                    '"Reading":"12345",'+
                    '"meterSerialNumber":"MTR001",'+
                    '"Ciu":"CIU1",'+
                    '"waterSystemCode":"WS1",'+
                    '"contractCode":"C123",'+
                    '"clientCode":"CL001",'+
                    '"clientName":"Mario Rossi",'+
                    '"readingDate":"2024-09-01",'+
                    '"readingType":"28",'+
                    '"readingTypeDesc":"Automatico",'+
                    '"readingTypeSAP":"28",'+
                    '"categoryTypeSAP":"CAT1",'+
                    '"acquisitionMode":"Remote",'+
                    '"isInAlarm":false,'+
                    '"photos":[{'+
                    '"Name":"foto1.jpg",'+
                    '"Photo":"YmFzZTY0X2RhdGE="' + // fake base64
                    '}]'+
                    '}]'+
                    '}';
                res.setBody(mockJson);
            res.setStatusCode(200);
            }
            return res;
        }
    }

      public class MockResponsegetLettura implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
              String body = '{"Status":"OK","isNowInAlarm":false,"error":null,"readings":[{' +
                '"Reading":"1500",' +
                '"meterSerialNumber":"MSN001",' +
                '"Ciu":"CIU456",' +
                '"waterSystemCode":"WSC789",' +
                '"contractCode":"CTR123",' +
                '"clientCode":"CLT456",' +
                '"clientName":"Mario Rossi",' +
                '"readingDate":"2023-06-02",' +
                '"readingType":"RT02",' +
                '"readingTypeDesc":"Descrizione Lettura",' +
                '"readingTypeSAP":"SAP99",' +
                '"categoryTypeSAP":"CAT-A",' +
                '"acquisitionMode":"Manual",' +
                '"isInAlarm":true,' +
                '"photos":[{"Name":"Photo1","Photo":"base64string"}]' +
                ']}] }';

            res.setHeader('Content-Type', 'application/json');
           res.setBody(body);
            res.setStatusCode(200);
            return res;
        }
    }


    public class MockResponseSchedaClientiAddebitoKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO","ESITO_MESSAGE":""}');
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseSchedaClientiAddebitoNoEsitoMessage implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO"}');
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseSchedaClientiAddebitoWrongStatusCode implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO"}');
            res.setStatusCode(404);
            return res;
        }
    }

    public class MockResponseVerificaIncassi implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_VerificaIncassiController.responseStructure respStru = new AQP_VerificaIncassiController.responseStructure();
            respStru.AUGBL = '';
            respStru.GPART = '';
            respStru.KEYZ1 = '';
            respStru.POSZA = null;
            respStru.VKONT = '';
            respStru.XBLNR = '123456789';
            AQP_VerificaIncassiController.verificaIncassoResponse resp = new AQP_VerificaIncassiController.verificaIncassoResponse();
            resp.codicePagamento = '';
            resp.MESSAGE = '';
            resp.T_OUTPUT = new List<AQP_VerificaIncassiController.responseStructure>{ respStru };
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseDocumentiArco implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            aQP_DocumentiArcoController.Documento doc = new aQP_DocumentiArcoController.Documento();
            doc.cartaceoConservato = '';
            doc.classeDocumento = '';
            doc.codiceCliente = '';
            doc.documentoAllegato = '';
            doc.idDocumento = '';
            doc.idFascicolo = '';
            doc.titoloDocumento = '';
            aQP_DocumentiArcoController.Esito esito = new aQP_DocumentiArcoController.Esito();
            esito.code = '';
            esito.message = '';
            aQP_DocumentiArcoController.Documents docs = new aQP_DocumentiArcoController.Documents();
            docs.listaDocumenti = new List<aQP_DocumentiArcoController.Documento>{ doc };
            docs.result = esito;
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(docs));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseLetturaContatoreOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_RecuperoLetturaRestWS.letturaObj obj = new AQP_RecuperoLetturaRestWS.letturaObj();
            obj.adat = '';
            obj.Motivazione = '';
            obj.v_zwstand = '';
            AQP_RecuperoLetturaRestWS.letturaResponse resp = new AQP_RecuperoLetturaRestWS.letturaResponse();
            resp.Lettura = new List<AQP_RecuperoLetturaRestWS.letturaObj>{ obj };
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseLetturaContatoreKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_RecuperoLetturaRestWS.letturaObj obj = new AQP_RecuperoLetturaRestWS.letturaObj();
            obj.adat = '';
            obj.Motivazione = '';
            obj.v_zwstand = '';
            AQP_RecuperoLetturaRestWS.letturaResponse resp = new AQP_RecuperoLetturaRestWS.letturaResponse();
            resp.Lettura = new List<AQP_RecuperoLetturaRestWS.letturaObj>{ obj };
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(404);
            return res;
        }
    }

    public class bloccoSbloccoMockClass implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{\n' + '"ESITO":"OK",\n' + '"CONTRATTO " : "test",\n' + '"DOCUMENTOFATTURA" : "test",\n' + '"CONTRATTO " : "test"\n' + '}');
            return res;
        }
    }

    public class createBPCAClass implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{\n' + '"ESITO":"OK",\n' + '"RISPOSTA" : "test",\n' + '"CA" : "test"\n' + '}');
            return res;
        }
    }

    public class createBPCAClassKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(500);
            res.setBody('{\n' + '"ESITO":"KO",\n' + '"RISPOSTA" : "test",\n' + '"CA" : "test"\n' + '}');
            return res;
        }
    }

    public class MockResponseChiusuraAnticipata implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_ChiusuraAnticipataSapWS.chiusuraResponse obj = new AQP_ChiusuraAnticipataSapWS.chiusuraResponse();
            obj.ESITO = 'OK';
            obj.T_MSG = new List<AQP_ChiusuraAnticipataSapWS.T_MSG>();
            /*obj.MESSAGGIO = '';
             obj.CODESITO = '';*/
            obj.CASENUMBER = 'XXX';
            AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse resp = new AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse();
            resp.ChiusuraResponse = new List<AQP_ChiusuraAnticipataSapWS.chiusuraResponse>{ obj };
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseChiusuraAnticipataKO implements HttpCalloutMock {
        public String caseNumber;
        public MockResponseChiusuraAnticipataKO(String caseNumber) {
            this.caseNumber = casenumber;
        }
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_ChiusuraAnticipataSapWS.chiusuraResponse obj = new AQP_ChiusuraAnticipataSapWS.chiusuraResponse();
            obj.ESITO = 'KO';
            /*obj.MESSAGGIO = '';
             obj.CODESITO = '';*/
            obj.CASENUMBER = this.caseNumber;
            AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse resp = new AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse();
            resp.ChiusuraResponse = new List<AQP_ChiusuraAnticipataSapWS.chiusuraResponse>{ obj };
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseGetGPSCoordinate implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_SITRestIntegrationWS.Candidates cand = new AQP_SITRestIntegrationWS.Candidates();
            cand.Cap = '';
            cand.Citta = '';
            cand.CodiceIstat = '';
            cand.Comune = '';
            cand.Frazione = '';
            cand.Indirizzo = '';
            cand.InseritoDa = '';
            /*cand.Latitudine = '';
             cand.Longitudine = '';*/
            cand.NumeroCivico = '';
            cand.Provincia = '';
            AQP_SITRestIntegrationWS.gpsResponse gps = new AQP_SITRestIntegrationWS.gpsResponse();
            gps.BatchRecordID = '';
            gps.Candidates = new List<AQP_SITRestIntegrationWS.Candidates>{ cand };
            gps.ErrorMessage = '';
            gps.Integrationmessage = '';
            /*gps.IsRastrelliera = '';
gps.Nr_Canne_Disponibili = '';
gps.Quantita_Canne = '';*/
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(gps));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseCreazioneLavoro implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            Map<String, List<AQP_sendCaseToAQPTech.responseWrapper>> mapResp = new Map<String, List<AQP_sendCaseToAQPTech.responseWrapper>>();
            AQP_sendCaseToAQPTech.responseWrapper resp = new AQP_sendCaseToAQPTech.responseWrapper();
            resp.IntegrationMessage = '';
            resp.IntegrationStatus = '';
            resp.Pro_Intervento = '';
            resp.SquadraIntervento = '';
            mapResp.put('Case', new List<AQP_sendCaseToAQPTech.responseWrapper>{ resp });
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(mapResp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockAnnullamentoLavoriAqpTech implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            AQP_AnnullamentoLavoriAqpTech.Response resp = new AQP_AnnullamentoLavoriAqpTech.Response();
            resp.IntegrationMessage = '';
            resp.IntegrationStatus = '';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            return res;
        }
    }

    public class AQP_SendSmsRestWSMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');

            // Create a mock JSON response
            AQP_SendSmsRestWS.smsOutput output = new AQP_SendSmsRestWS.smsOutput();
            output.Esito = '1'; // You can set whatever you want as Esito, 1=OK, 2=KO
            output.Descrizione = 'Richiesta registrata correttamente';

            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);

            // Set the response body
            res.setBody(jsonResponse);

            return res;
        }
    }

    public class AQP_SendSmsRestWSMockWithStatus500 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(500);
            res.setStatus('KO');

            // Create a mock JSON response
            AQP_SendSmsRestWS.smsOutput output = new AQP_SendSmsRestWS.smsOutput();
            output.Esito = '2'; // You can set whatever you want as Esito, 1=OK, 2=KO
            output.Descrizione = 'Richiesta non registrata correttamente';

            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);

            // Set the response body
            res.setBody(jsonResponse);

            return res;
        }
    }

    public class AQP_BAPI_INS_TICKET_ACS_OK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');
            AQP_BAPI_INS_TICKET_ACS.ResponseInsTicket output = new AQP_BAPI_INS_TICKET_ACS.ResponseInsTicket();
            output.ESITO = 'OK';
            output.MESSAGE = 'OK';
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }

    public class AQP_BAPI_INS_TICKET_ACS_KO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');
            AQP_BAPI_INS_TICKET_ACS.ResponseInsTicket output = new AQP_BAPI_INS_TICKET_ACS.ResponseInsTicket();
            output.ESITO = 'KO';
            output.MESSAGE = 'KO';
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }

    public class AQP_BatchInsTicket_OK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');
            AQP_BatchInsTicket.responseBapiInsTicket output = new AQP_BatchInsTicket.responseBapiInsTicket();
            output.ESITO = 'S';
            output.MESSAGE = 'S';
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }

    public class AQP_BatchInsTicket_KO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');
            AQP_BatchInsTicket.responseBapiInsTicket output = new AQP_BatchInsTicket.responseBapiInsTicket();
            output.ESITO = 'N';
            output.MESSAGE = 'N';
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }
    public class AQP_CompletamentoDatiWSOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');
            AQP_CompletamentoDatiWS.completamentoDatiResponse output = new AQP_CompletamentoDatiWS.completamentoDatiResponse();
            output.ESITO = 'OK';
            output.success = true;
            output.ID_OGGETTO = 'Id_OGGETTO';
            AQP_CompletamentoDatiWS.T_MSG tmsg = new AQP_CompletamentoDatiWS.T_MSG();
            tmsg.CODESITO = 'OK';
            tmsg.MSGNR = 'MSGN';
            tmsg.TEXT = 'Text';
            tmsg.TEXT = 'Text';
            List<AQP_CompletamentoDatiWS.T_MSG> tmsgList = new List<AQP_CompletamentoDatiWS.T_MSG>();
            tmsgList.add(tmsg);
            output.T_MSG = tmsgList;
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }
    public class AQP_CompletamentoDatiWSKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('KO');
            AQP_CompletamentoDatiWS.completamentoDatiResponse output = new AQP_CompletamentoDatiWS.completamentoDatiResponse();
            output.ESITO = 'KO';
            output.success = true;
            output.ID_CALLOUT = 'testIdCall';
            output.ID_OGGETTO = 'Id_OGGETTO';
            AQP_CompletamentoDatiWS.T_MSG tmsg = new AQP_CompletamentoDatiWS.T_MSG();
            tmsg.CODESITO = 'OK';
            tmsg.MSGNR = 'MSGN';
            tmsg.TEXT = 'Text';
            List<AQP_CompletamentoDatiWS.T_MSG> tmsgList = new List<AQP_CompletamentoDatiWS.T_MSG>();
            tmsgList.add(tmsg);
            output.T_MSG = tmsgList;
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }
    public class AQP_CompletamentoDatiWS400KO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');
            AQP_CompletamentoDatiWS.completamentoDatiResponse output = new AQP_CompletamentoDatiWS.completamentoDatiResponse();
            output.ESITO = 'KO';
            output.success = true;
            output.ID_CALLOUT = 'testIdCall';
            output.ID_OGGETTO = 'Id_OGGETTO';
            AQP_CompletamentoDatiWS.T_MSG tmsg = new AQP_CompletamentoDatiWS.T_MSG();
            tmsg.CODESITO = 'OK';
            tmsg.MSGNR = 'MSGN';
            tmsg.TEXT = 'Text';
            List<AQP_CompletamentoDatiWS.T_MSG> tmsgList = new List<AQP_CompletamentoDatiWS.T_MSG>();
            tmsgList.add(tmsg);
            output.T_MSG = tmsgList;
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }

     public class AQP_CheckLetturaMockOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');

            AQP_CheckLetturaService.CheckLetturaOutput output = new AQP_CheckLetturaService.CheckLetturaOutput();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.errorMessage = null;

            AQP_CheckLetturaService.T_MSG tmsg = new AQP_CheckLetturaService.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Lettura completata con successo';
            output.T_MSG = new List<AQP_CheckLetturaService.T_MSG>{ tmsg };

            res.setBody(JSON.serialize(output));
            return res;
        }
    }
    
    public class AQP_CheckLetturaMockKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');

            AQP_CheckLetturaService.CheckLetturaOutput output = new AQP_CheckLetturaService.CheckLetturaOutput();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.errorMessage = null;

            AQP_CheckLetturaService.T_MSG tmsg = new AQP_CheckLetturaService.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Lettura non completata';
            output.T_MSG = new List<AQP_CheckLetturaService.T_MSG>{ tmsg };

            res.setBody(JSON.serialize(output));
            return res;
        }
    }
    
    public class AQP_EseguiLetturaMockKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');

            AQP_EseguiVolturaService.EseguiVolturaResponse output = new AQP_EseguiVolturaService.EseguiVolturaResponse();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.message = null;

            AQP_EseguiVolturaService.T_MSG tmsg = new AQP_EseguiVolturaService.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Lettura non completata';
            output.T_MSG = new List<AQP_EseguiVolturaService.T_MSG>{ tmsg };

            res.setBody(JSON.serialize(output));
            return res;
        }
    }

     public class AQP_EseguiLetturaMockOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');

            AQP_EseguiVolturaService.EseguiVolturaResponse output = new AQP_EseguiVolturaService.EseguiVolturaResponse();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.message = null;

            AQP_EseguiVolturaService.T_MSG tmsg = new AQP_EseguiVolturaService.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Lettura completata con successo';
            output.T_MSG = new List<AQP_EseguiVolturaService.T_MSG>{ tmsg };

            res.setBody(JSON.serialize(output));
            return res;
        }
    }
    public class AQP_RegistrazionePdRMockOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');

            AQP_RegistrazionePdRWS.RegistrazionePdRResponse output = new AQP_RegistrazionePdRWS.RegistrazionePdRResponse();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.message = null;

            AQP_RegistrazionePdRWS.T_MSG tmsg = new AQP_RegistrazionePdRWS.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Registrazione completata con successo';
            output.T_MSG = new List<AQP_RegistrazionePdRWS.T_MSG>{ tmsg };
            res.setBody(JSON.serialize(output));
            return res;
        }
    }
    public class AQP_StampaPdRMockOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');

            AQP_RegistrazionePdRWS.RegistrazionePdRResponse output = new AQP_RegistrazionePdRWS.RegistrazionePdRResponse();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.message = null;

            AQP_RegistrazionePdRWS.T_MSG tmsg = new AQP_RegistrazionePdRWS.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Stampa completata con successo';
            output.T_MSG = new List<AQP_RegistrazionePdRWS.T_MSG>{ tmsg };
            res.setBody(JSON.serialize(output));
            return res;
        }
    }
    public class AQP_RegistrazionePdRMockKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');

            AQP_RegistrazionePdRWS.RegistrazionePdRResponse output = new AQP_RegistrazionePdRWS.RegistrazionePdRResponse();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.message = null;

            AQP_RegistrazionePdRWS.T_MSG tmsg = new AQP_RegistrazionePdRWS.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Registrazione non completata';
            output.T_MSG = new List<AQP_RegistrazionePdRWS.T_MSG>{ tmsg };
            res.setBody(JSON.serialize(output));
            return res;
        }
    }
    public class AQP_StampaPdRMockKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setStatus('KO');

            AQP_RegistrazionePdRWS.RegistrazionePdRResponse output = new AQP_RegistrazionePdRWS.RegistrazionePdRResponse();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ456';
            output.message = null;

            AQP_RegistrazionePdRWS.T_MSG tmsg = new AQP_RegistrazionePdRWS.T_MSG();
            tmsg.CODESITO = '200';
            tmsg.MSGNR = '001';
            tmsg.TEXT = 'Stampa non completata';
            output.T_MSG = new List<AQP_RegistrazionePdRWS.T_MSG>{ tmsg };
            res.setBody(JSON.serialize(output));
            return res;
        }
    }

    public class AQP_AvanzamentoLavoriController implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');
            AQP_AvanzamentoLavoriController.Informazioni inf = new AQP_AvanzamentoLavoriController.Informazioni();
            inf.Data = '';
            inf.Descrizione = '';
            AQP_AvanzamentoLavoriController.Response output = new AQP_AvanzamentoLavoriController.Response();
            output.Informazioni = inf;
            output.IntegrationMessage = '';
            output.IntegrationStatus = '';
            output.Stato = '';
            res.setBody(JSON.serialize(output));
            return res;
        }
    }

    public class AQP_sendBPandCASAPWSBatch implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');
            if (req.getEndpoint().contains('CreaBusinessPartner')) {
                AQP_callSAPWS.SAPBPResponse sapResp = new AQP_callSAPWS.SAPBPResponse();
                sapResp.DESCRIZIONE_ESITO = '';
                sapResp.ESITO = '';
                sapResp.RISPOSTA = 'OK';
                res.setBody(JSON.serialize(sapResp));
            } else {
                AQP_callSAPWS.SAPCAMsgResp msg = new AQP_callSAPWS.SAPCAMsgResp();
                msg.CODESITO = '';
                msg.MSGNR = '';
                msg.TEXT = '';
                AQP_callSAPWS.SAPCAResponse caResp = new AQP_callSAPWS.SAPCAResponse();
                caResp.ESITO = '';
                caResp.ID_OGGETTO = '';
                caResp.T_MSG = new List<AQP_callSAPWS.SAPCAMsgResp>{ msg };
                res.setBody(JSON.serialize(caResp));
            }
            return res;
        }
    }

    public class AQP_GetSynch_SAP implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setStatus('OK');
            if (req.getEndpoint().contains('AQPTech_SAP')) {
                AQP_GetSynch_SAP.Indirizzo indirizzo = new AQP_GetSynch_SAP.Indirizzo();
                indirizzo.ADDRNUMBER = '';
                indirizzo.StreetAddress = '';
                indirizzo.Presso_c_o = '';
                indirizzo.AlternateStreetAddress = '';
                indirizzo.Address1 = '';
                indirizzo.Address = '';
                indirizzo.Country = '';
                indirizzo.City = '';
                indirizzo.Frazione = '';
                indirizzo.PostalCode = '';
                indirizzo.State = '';
                indirizzo.UnitNumber = '';
                indirizzo.Floor = '';
                indirizzo.Casella_Postale = '';
                indirizzo.Email = '';
                indirizzo.Phone = '';
                indirizzo.MobilePhone = '';
                indirizzo.Fax = '';
                indirizzo.Ind_Standard = '';
                indirizzo.Ind_Postale = '';
                indirizzo.Ind_di_Consegna = '';
                indirizzo.Ind_Assegni = '';
                indirizzo.Jurisdiction = '';
                indirizzo.Mod_Comunicaz_Std = '';
                indirizzo.Osservazioni = '';
                AQP_GetSynch_SAP.ContoContrattuale conto = new AQP_GetSynch_SAP.ContoContrattuale();
                conto.ParentId = '';
                conto.IBAN_Uscita = '';
                conto.Modalit_Pagamento_Uscita = '';
                conto.Beneficiario_Alternativo_Pagamento = '';
                conto.Esecutore_Alternativo_Pagamento = '';
                conto.PremisesId = '';
                conto.Grp_controllo_escl_fatturazione = '';
                conto.IBAN_Entrata = '';
                conto.Modalit_Pagamento_Entrata = '';
                conto.Chiave_Interessi = '';
                conto.Carat_Determina_Conti = '';
                conto.Classe_conto = '';
                conto.Procedura_Sollecito = '';
                conto.Mandante = '';
                conto.Raggrupp_Sollecciti = '';
                conto.Modalit_Racapito_Bolletta = '';
                conto.Cat_Compens_Regist_Pareggio = '';
                conto.Conto_Contrattuale = '';
                conto.Condizioni_Pagamento = '';
                conto.Codice_RID = '';
                conto.Bonus_Idrico = '';
                conto.Bonus_Idrico_Fine = '';
                conto.Bonus_Idrico_Inizio = '';
                conto.CIG = '';
                conto.CUP = '';
                conto.Data_Attivazione_FEPA = '';
                conto.Codice_Univoco_PA = '';
                conto.Codice_Univoco_Privati_B2B = '';
                conto.Blocco_Sollecito = '';
                conto.Desc_Blocco_Sollecito = '';
                conto.Fattura_Divergente = '';
                conto.Dest_Alternativo = '';
                conto.Def_Conto_Contr = '';
                conto.INDIRIZZI = new List<AQP_GetSynch_SAP.Indirizzo>{ indirizzo };
                AQP_GetSynch_SAP.Impianto impianto = new AQP_GetSynch_SAP.Impianto();
                impianto.Numero_Contratto = '';
                impianto.Edificio = '';
                impianto.Oggetto_Allacciamento = '';
                impianto.Sede_Allacciamento = '';
                impianto.Installation_Type = '';
                impianto.Codice_Impianto = '';
                impianto.Categoria_Tariffa = '';
                impianto.Codice_Desc_Sede_Tecnica = '';
                impianto.Desc_Sede_Tecnica = '';
                impianto.Posizione_Contatore = '';
                impianto.Access_Contatore = '';
                impianto.Classe_Rubinetto = '';
                impianto.Data_Installazione_Limitatore = '';
                impianto.Stato = '';
                impianto.Sezione_Urbana = '';
                impianto.Foglio_Catastale = '';
                impianto.Particella_Catastale = '';
                impianto.Subparticella_Catastale = '';
                impianto.Codice_Catastale_Ubicazione = '';
                impianto.Comune_Catastale = '';
                impianto.Business_Partner_Attuale = '';
                impianto.ADDRNUMBER = '';
                impianto.StreetAddress = '';
                impianto.Presso_c_o = '';
                impianto.AlternateStreetAddress = '';
                impianto.Address1 = '';
                impianto.Address = '';
                impianto.Country = '';
                impianto.City = '';
                impianto.Frazione = '';
                impianto.PostalCode = '';
                impianto.State = '';
                impianto.UnitNumber = '';
                impianto.Floor = '';
                impianto.Casella_Postale = '';
                impianto.Email = '';
                impianto.Phone = '';
                impianto.MobilePhone = '';
                impianto.Fax = '';
                impianto.Ind_Standard = '';
                impianto.Ind_Postale = '';
                impianto.Ind_di_Consegna = '';
                impianto.Ind_Assegni = '';
                impianto.Jurisdiction = '';
                impianto.Mod_Comunicaz_Std = '';
                impianto.Osservazioni = '';
                AQP_GetSynch_SAP.ResponseGetSynch sapResp = new AQP_GetSynch_SAP.ResponseGetSynch();
                sapResp.CA = conto;
                sapResp.ESITO = 'OK';
                sapResp.ESITO_MESSAGE = '';
                sapResp.IMPIANTO = impianto;
                res.setBody(JSON.serialize(sapResp));
            }
            if (req.getEndpoint().contains('upsertCAasAdmin')) {
                res.setBody('"DESCRIZIONE_ESITO":"IBAN inserito con successo"}');
            }
            return res;
        }
    }

    public class AQP_CheckOdVRFISUBatch implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(201);
            res.setStatus('KO');
            AQP_CheckOdVRFISUBatch.Risultati result = new AQP_CheckOdVRFISUBatch.Risultati();
            result.ID_TICKET_ACS = '';
            result.ID_APPUNTAMENTO = '';
            result.DATA_TICKET_ACS = '';
            result.DATA_CREAZIONE = '';
            result.DATA_MODIFICA = '';
            result.CODICE_BP = '';
            result.VKONT = '';
            result.VERTRAG = '';
            result.STREET = '';
            result.HOUSE_NUM1 = '';
            result.CITY2 = '';
            result.ANLAGE = '';
            result.VBELN = '';
            result.VBELN_F = '';
            result.CAUSALE_ESITO = '';
            result.OPERATORE = '';
            result.MESSAGGIO = '';
            result.ERRORE = '';
            result.STATO_ACS = '';
            AQP_CheckOdVRFISUBatch.ResponseWrapper output = new AQP_CheckOdVRFISUBatch.ResponseWrapper();
            output.ESITO = 'OK';
            output.T_RISULTATI = new List<AQP_CheckOdVRFISUBatch.Risultati>{ result };
            // Serialize the mock response to JSON
            String jsonResponse = JSON.serialize(output);
            // Set the response body
            res.setBody(jsonResponse);
            return res;
        }
    }
    public class MockResponseCheckLettura implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            AQP_CheckLetturaService.CheckLetturaOutput output = new AQP_CheckLetturaService.CheckLetturaOutput();
            output.ESITO = 'OK';
            output.ID_CALLOUT = 'CALL123';
            output.ID_OGGETTO = 'OBJ123';
            output.T_MSG = new List<AQP_CheckLetturaService.T_MSG>();
            output.errorMessage = '';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(output));
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockResponseCheckLetturaKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            AQP_CheckLetturaService.CheckLetturaOutput output = new AQP_CheckLetturaService.CheckLetturaOutput();
            output.ESITO = 'KO';
            output.ID_CALLOUT = 'CALL456';
            output.ID_OGGETTO = 'OBJ456';
            AQP_CheckLetturaService.T_MSG tmsg= new AQP_CheckLetturaService.T_MSG();
            tmsg.CODESITO='1';
            tmsg.MSGNR='x';
            tmsg.TEXT='y';
            List<AQP_CheckLetturaService.T_MSG> ListMs = new List<AQP_CheckLetturaService.T_MSG>();
            ListMs.add(tmsg);
            output.T_MSG = ListMs;
            output.errorMessage = 'Errore simulato';
            res.setHeader('Content-Type', 'application/json');
            res.setBody(JSON.serialize(output));
            res.setStatusCode(200);
            return res;
        }
    }

}