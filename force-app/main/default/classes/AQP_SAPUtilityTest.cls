/**
 * Created by Do.Migliaccio on 03/10/2024.
 */
@IsTest
public with sharing class AQP_SAPUtilityTest {
    @TestSetup
    public static void makedata(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .buildAndSave();



        vlocity_cmt__Premises__c pr = new vlocity_cmt__Premises__c(
                Name = 'pr01'
        );
        insert pr;

        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c(
                vlocity_cmt__PremisesId__c = pr.Id,
                Name = 'sp01'
        );
        insert sp;

        vlocity_cmt__InventoryItem__c vit = new vlocity_cmt__InventoryItem__c(
                Name='3M100399608',
                vlocity_cmt__SerialNumber__c='3M100399608',
                AQP_Codice_Apparecchiatura__c='000000000102631622',
                RecordTypeId = AQP_Constants.CONTATORE_RT,
                vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
                vlocity_cmt__ServicePointId__c = sp.Id
        );
        insert vit;
    }

    @IsTest
    public static void test_buildQueryString(){
        Map<String, Object> params = new Map<String, Object>();
        params.put('chiave01','oggetto01');
        params.put('chiave02','oggetto02');
        Test.startTest();
        AQP_SAPUtility.buildQueryString(params);
        Test.stopTest();
    }

    @IsTest
    public static void testConvertToMapList() {
        // Test 1: Mappa semplice
        Map<String, Object> simpleMap = new Map<String, Object>{
                'key1' => 'value1',
                'key2' => 2,
                'key3' => true
        };

        // Test 2: Mappa con lista
        Map<String, Object> mapWithList = new Map<String, Object>{
                'key1' => 'value1',
                'key2' => new List<Object>{ 'item1', 'item2', 'item3' }
        };

        // Test 3: Mappa innestata
        Map<String, Object> nestedMap = new Map<String, Object>{
                'key1' => 'value1',
                'nestedMap' => new Map<String, Object>{
                        'innerKey1' => 'innerValue1',
                        'innerKey2' => 3
                }
        };

        // Test 4: Lista di mappe
        List<Object> listOfMaps = new List<Object>{
                new Map<String, Object>{
                        'key1' => 'value1',
                        'key2' => 'value2'
                },
                new Map<String, Object>{
                        'key3' => 'value3',
                        'key4' => 'value4'
                }
        };

        List<Object> inputList = new List<Object>{ simpleMap, mapWithList, nestedMap, listOfMaps };

        Test.startTest();
        AQP_SAPUtility.convertToMapList(inputList);
        Test.stopTest();
    }

    @IsTest
    public static void testIsWSResponseOK() {
        // Caso 1: La risposta contiene un ESITO 'OK'
        List<Map<String, Object>> responseOK = new List<Map<String, Object>>();
        Map<String, Object> itemOK = new Map<String, Object>{
                'ESITO' => 'OK',
                'ESITO_MESSAGE' => 'Successo'
        };
        responseOK.add(itemOK);

        // Caso 2: La risposta contiene un ESITO 'KO' con messaggio di errore
        List<Map<String, Object>> responseKO = new List<Map<String, Object>>();
        Map<String, Object> itemKO = new Map<String, Object>{
                'ESITO' => 'KO',
                'ESITO_MESSAGE' => 'Errore nella richiesta'
        };
        responseKO.add(itemKO);

        // Caso 3: La risposta manca del campo ESITO
        List<Map<String, Object>> responseNoEsito = new List<Map<String, Object>>();
        Map<String, Object> itemNoEsito = new Map<String, Object>{
                'SOME_OTHER_FIELD' => 'value'
        };
        responseNoEsito.add(itemNoEsito);

        // Caso 4: La risposta contiene un ESITO 'KO' ma senza ESITO_MESSAGE
        List<Map<String, Object>> responseKOWithoutMessage = new List<Map<String, Object>>();
        Map<String, Object> itemKOWithoutMessage = new Map<String, Object>{
                'ESITO' => 'KO'
        };
        responseKOWithoutMessage.add(itemKOWithoutMessage);

        // Chiamata al metodo isWSResponseOK con un KO senza ESITO_MESSAGE
        Test.startTest();
        AQP_SAPUtility.isWSResponseOK(responseOK);
        AQP_SAPUtility.isWSResponseOK(responseKO);
        AQP_SAPUtility.isWSResponseOK(responseNoEsito);
        AQP_SAPUtility.isWSResponseOK(responseKOWithoutMessage);
        Test.stopTest();

    }

    @IsTest
    public static void testPrepareResultWithValidHttpResponse() {
        // Simula una risposta HTTP valida
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('[{"ESITO": "OK", "ESITO_MESSAGE": "Operazione riuscita"}, {"ESITO": "KO", "ESITO_MESSAGE": "Errore durante il processo"}]');
        mockResponse.setStatusCode(200);

        // Chiamata al metodo prepareResult con una risposta valida
        List<Map<String, Object>> result = AQP_SAPUtility.prepareResult(mockResponse);
    }

    @IsTest
    public static void testPrepareResultWithInvalidHttpResponse() {
        // Simula una risposta HTTP non valida (malformata)
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('{"invalid_json": "value"'); // JSON malformato
        mockResponse.setStatusCode(200);

        // Chiamata al metodo prepareResult con un JSON non valido
        Test.startTest();
        List<Map<String, Object>> result = AQP_SAPUtility.prepareResult(mockResponse);
        Test.stopTest();
    }

    @IsTest
    public static void testPrepareResultWithSingleObjectResponse() {
        // Simula una risposta con un singolo oggetto JSON
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('{"ESITO": "OK", "ESITO_MESSAGE": "Singolo oggetto"}');
        mockResponse.setStatusCode(200);

        // Chiamata al metodo prepareResult con un singolo oggetto JSON
        List<Map<String, Object>> result = AQP_SAPUtility.prepareResult(mockResponse);
    }

    @IsTest
    public static void testPrepareResultWithEmptyResponse() {
        // Simula una risposta HTTP vuota
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setBody('[]'); // Lista vuota
        mockResponse.setStatusCode(200);

        // Chiamata al metodo prepareResult con una lista vuota
        List<Map<String, Object>> result = AQP_SAPUtility.prepareResult(mockResponse);
    }

    @IsTest
    public static void test_getObjectTypeFromId() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        vlocity_cmt__ServicePoint__c sp = [SELECT Id From vlocity_cmt__ServicePoint__c LIMIT 1];
        Test.startTest();
        AQP_SAPUtility.getObjectTypeFromId(c.Id);
        AQP_SAPUtility.getCaseFromId(c.Id);
        AQP_SAPUtility.getSPFieldsFromCaseId(c.Id);
        AQP_SAPUtility.getInventoryItemFromServicePointId(sp.Id);
        AQP_SAPUtility.getMaterialeSAP('Puglia',sp.Id);
        Test.stopTest();
    }



}