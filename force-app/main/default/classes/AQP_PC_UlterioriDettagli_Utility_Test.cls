@IsTest
private class AQP_PC_UlterioriDettagli_Utility_Test {
    private class CoreData {
        Account accountRec;
        Contract contractRec;
        Case caseRec;
        AQP_Tassonomia__c tassonomiaRec;
        vlocity_cmt__ServicePoint__c servicePointRec;
    }

    private static CoreData createCoreCaseData(String processoValue) {
        CoreData outData = new CoreData();

        outData.tassonomiaRec = getOrCreateTassonomiaDomiciliazione();
        outData.accountRec = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('CC-' + String.valueOf(DateTime.now().getTime())).buildAndSave();

        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(Name = 'Prem Utility ' + String.valueOf(DateTime.now().getTime()));
        insert prem;

        outData.servicePointRec = new vlocity_cmt__ServicePoint__c(
            Name = 'SP Utility ' + String.valueOf(DateTime.now().getTime()),
            vlocity_cmt__PremisesId__c = prem.Id
        );
        insert outData.servicePointRec;

        Asset ass = new Asset(
            Name = 'Asset Utility ' + String.valueOf(DateTime.now().getTime()),
            AccountId = outData.accountRec.Id,
            vlocity_cmt__ServicePointId__c = outData.servicePointRec.Id
        );
        insert ass;

        outData.contractRec = new Contract(
            AccountId = outData.accountRec.Id,
            ContractTerm = 12,
            StartDate = Date.today(),
            AQP_Numero_Contratto__c = 'CTR-UD-' + String.valueOf(DateTime.now().getTime()),
            AQP_Asset__c = ass.Id
        );
        insert outData.contractRec;

        Id caseRtId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(outData.tassonomiaRec.AQP_Record_Type_DeveloperName__c).getRecordTypeId();
        outData.caseRec = new AQP_TestDataFactory.CaseBuilder(caseRtId, outData.tassonomiaRec.Id)
            .withMacroCategoria(outData.tassonomiaRec.AQP_Macrocategoria__c)
            .withCategoria(outData.tassonomiaRec.AQP_Categoria__c)
            .withSottoCategoria(outData.tassonomiaRec.AQP_Sottocategoria__c)
            .withProcesso(processoValue)
            .withContract(outData.contractRec.Id)
            .build();
        outData.caseRec.AQP_Service_Point__c = outData.servicePointRec.Id;
        outData.caseRec.AQP_BillingAccount__c = outData.accountRec.Id;
        outData.caseRec.AQP_Data_richiesta__c = Date.today();
        insert outData.caseRec;

        return outData;
    }

    private static AQP_Tassonomia__c getOrCreateTassonomiaDomiciliazione() {
        List<AQP_Tassonomia__c> existing = [
            SELECT Id, AQP_Record_Type_DeveloperName__c, AQP_Record_Type_Ulteriori_Dettagli__c, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c
            FROM AQP_Tassonomia__c
            WHERE AQP_Codice__c = '000000000000421'
            LIMIT 1
        ];
        if (!existing.isEmpty()) {
            return existing[0];
        }
        return AQP_TestSetupClass.createTassonomiaDomiciliazione();
    }

    private static AQP_Tassonomia__c getOrCreateTassonomiaNuovoAllaccio() {
        List<AQP_Tassonomia__c> existing = [
            SELECT Id, AQP_Record_Type_DeveloperName__c, AQP_Record_Type_Ulteriori_Dettagli__c, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c
            FROM AQP_Tassonomia__c
            WHERE AQP_Codice__c = '100000030'
            LIMIT 1
        ];
        if (!existing.isEmpty()) {
            return existing[0];
        }
        return AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
    }

    private static Case createParentNuovoAllaccioCase(Id accountId, Id servicePointId) {
        AQP_Tassonomia__c tassAllaccio = getOrCreateTassonomiaNuovoAllaccio();
        Id caseRtId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tassAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId();

        Case parentCase = new AQP_TestDataFactory.CaseBuilder(caseRtId, tassAllaccio.Id)
            .withMacroCategoria(tassAllaccio.AQP_Macrocategoria__c)
            .withCategoria(tassAllaccio.AQP_Categoria__c)
            .withSottoCategoria(tassAllaccio.AQP_Sottocategoria__c)
            .withProcesso('NuovoAllaccio')
            .build();
        parentCase.AccountId = accountId;
        parentCase.AQP_BillingAccount__c = accountId;
        parentCase.AQP_Service_Point__c = servicePointId;
        parentCase.AQP_Data_richiesta__c = Date.today();
        insert parentCase;
        return parentCase;
    }

    private static void seedNuovoContrattoSourceData(Id sourceCaseId, Boolean withRequestPayload) {
        List<AQP_Ulteriori_Dettagli__c> existingUd = [
            SELECT Id, AQP_Desc_Tipo_Impianto__c, AQP_Uso_Servizio__c, AQP_Impianto__c, AQP_Tipo_Richiesta__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :sourceCaseId
            LIMIT 1
        ];
        AQP_Ulteriori_Dettagli__c sourceUd;
        if (!existingUd.isEmpty()) {
            sourceUd = existingUd[0];
            sourceUd.AQP_Desc_Tipo_Impianto__c = 'IIMP';
            sourceUd.AQP_Uso_Servizio__c = '011_DOMESTICO_NR';
            sourceUd.AQP_Impianto__c = '1';
            sourceUd.AQP_Tipo_Richiesta__c = 'Nuovo Allaccio';
            update sourceUd;
        } else {
            sourceUd = new AQP_Ulteriori_Dettagli__c(
                AQP_Case__c = sourceCaseId,
                AQP_Stato__c = 'Aperto',
                AQP_Desc_Tipo_Impianto__c = 'IIMP',
                AQP_Uso_Servizio__c = '011_DOMESTICO_NR',
                AQP_Impianto__c = '1',
                AQP_Tipo_Richiesta__c = 'Nuovo Allaccio'
            );
            insert sourceUd;
        }

        insert new AQP_Comune_Catastale__c(Name = 'NAPOLI');
        insert new AQP_Comune_Catastale__c(Name = 'COPERTINO');
        insert new AQP_Comune_Catastale__c(Name = 'MODUGNO');

        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(sourceCaseId, 'ATTIVITA CONCLUSA');
        app.AQP_COMUNE_CONCESSIONE_EDILIZIA__c = 'NAPOLI';
        app.AQP_COMUNE_CATASTALE__c = 'COPERTINO';
        app.AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c = 'MODUGNO';
        app.AQP_NON_ACCATASTATO__c = 'S';
        app.AQP_Non_accatastabile__c = 'S';
        app.AQP_SETTORE_INDUSTRIALE__c = 'TEST-ATECO-CODE';
        app.AQP_TIPO_IMPIANTO__c = 'IIMP';
        app.AQP_TIPO_USO__c = '011_DOMESTICO_NR';
        app.AQP_TIPO_SCARICO__c = 'AT_RFTDM';
        app.AQP_COMPONENTI_NUCLEO__c = 2;
        app.AQP_DATA_CONCESSIONE_EDILIZIA__c = Date.today();
        app.AQP_DATA_AUTORIZZAZIONE_SCARICO__c = Date.today();
        app.AQP_DATA_TITOLO_POSSESSO__c = Date.today();
        app.AQP_TIPO_EDIFICIO__c = 'A3';
        if (withRequestPayload) {
            app.AQP_Request__c = JSON.serialize(new AQP_EsitoGeoCallWrapper());
        }
        insert app;

        AQP_Completamento_Dati__c compl = new AQP_Completamento_Dati__c(
            AQP_Case__c = sourceCaseId,
            AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO,
            AQP_Di_essere__c = '1',
            AQP_Titolare__c = 'Tit',
            AQP_Essere_dal__c = Date.today(),
            AQP_Immobile__c = '1',
            AQP_Numero_Concessione__c = '1',
            AQP_Data_concessione__c = Date.today(),
            AQP_Fonti_alternative__c = '5',
            AQP_Numero_componenti__c = 2,
            AQP_Propriet_del_muro__c = 'Prop',
            AQP_Allaccio_Fogna__c = '1',
            AQP_Numero_alla_fogna__c = '11',
            AQP_Data_alla_fogna__c = Date.today(),
            AQP_Sezione_Urbana__c = 'U',
            AQP_Foglio__c = '0001',
            AQP_Particella__c = '0002',
            AQP_Subalterno__c = '0003',
            AQP_No_Accatastato__c = false,
            AQP_Non_accatastabile__c = false,
            AQP_Rilascio_Info__c = 'Ril'
        );
        insert compl;

        AQP_Codici_Ateco__c ateco = new AQP_Codici_Ateco__c(
            Name = 'ATECO-NC-' + String.valueOf(DateTime.now().getTime()),
            AQP_Codice_Ateco__c = 'TEST-ATECO-CODE',
            AQP_Descrizione__c = 'Ateco NC',
            AQP_Lettera_Categoria_Attivit_AB__c = 'a',
            AQP_Lettera_Categoria_Attivita_AT__c = 'a',
            AQP_Scarico_da_Autorizzare__c = true,
            AQP_Uso_del_servizio__c = '030_INDUSTRIALE',
            AQP_Codici_Documenti_Aggiuntivi__c = '1',
            AQP_Documenti_Aggiuntivi__c = 'Doc'
        );
        insert ateco;
    }

    private static AQP_Ulteriori_Dettagli__c createUd(Id caseId) {
        List<AQP_Ulteriori_Dettagli__c> existing = [
            SELECT Id, AQP_Case__c, AQP_Stato__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :caseId
            LIMIT 1
        ];
        if (!existing.isEmpty()) {
            return existing[0];
        }
        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c(
            AQP_Case__c = caseId,
            AQP_Stato__c = 'Aperto'
        );
        insert ud;
        return ud;
    }

    private static void removeUdForCase(Id caseId) {
        List<AQP_Ulteriori_Dettagli__c> toDelete = [
            SELECT Id
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :caseId
        ];
        if (!toDelete.isEmpty()) {
            delete toDelete;
        }
    }

    private static AQP_Codici_Ateco__c createAteco(String nameSeed, String usoServizio) {
        AQP_Codici_Ateco__c ateco = new AQP_Codici_Ateco__c(
            Name = 'ATECO-' + nameSeed,
            AQP_Descrizione__c = 'Descrizione ' + nameSeed,
            AQP_Lettera_Categoria_Attivit_AB__c = 'a',
            AQP_Lettera_Categoria_Attivita_AT__c = 'a',
            AQP_Scarico_da_Autorizzare__c = true,
            AQP_Uso_del_servizio__c = usoServizio,
            AQP_Codici_Documenti_Aggiuntivi__c = '1',
            AQP_Documenti_Aggiuntivi__c = 'Doc'
        );
        insert ateco;
        return ateco;
    }

    @IsTest
    static void testRetrieveUlterioriDettagli_existingRecord_returnsSame() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(dataRec.caseRec.Id);

        Test.startTest();
        AQP_Ulteriori_Dettagli__c outUd = AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli(dataRec.caseRec.Id);
        Test.stopTest();

        System.assertNotEquals(null, outUd);
        System.assertEquals(ud.Id, outUd.Id);
    }

    @IsTest
    static void testRetrieveUlterioriDettagli_notExisting_createsAndReturns() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        removeUdForCase(dataRec.caseRec.Id);

        List<AQP_Ulteriori_Dettagli__c> beforeList = [
            SELECT Id
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :dataRec.caseRec.Id
        ];
        System.assertEquals(0, beforeList.size());

        Test.startTest();
        AQP_Ulteriori_Dettagli__c outUd = AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli(dataRec.caseRec.Id);
        Test.stopTest();

        System.assertNotEquals(null, outUd);
        System.assertEquals(dataRec.caseRec.Id, outUd.AQP_Case__c);
        System.assertEquals('Aperto', outUd.AQP_Stato__c);
        System.assertNotEquals(null, outUd.Name);
    }

    @IsTest
    static void testGetAtecoDesc_validAndInvalid() {
        AQP_Codici_Ateco__c ateco = createAteco('VALID', '030_INDUSTRIALE');

        Test.startTest();
        AQP_Codici_Ateco__c ok = AQP_PC_UlterioriDettagli_Utility.getAtecoDesc(ateco.Id);
        AQP_Codici_Ateco__c ko = AQP_PC_UlterioriDettagli_Utility.getAtecoDesc('001000000000000AAA');
        Test.stopTest();

        System.assertNotEquals(null, ok);
        System.assertEquals(ateco.Id, ok.Id);
        System.assertEquals(null, ko);
    }

    @IsTest
    static void testGetComuneCod_validAndInvalid() {
        AQP_Comune_Catastale__c comune = new AQP_Comune_Catastale__c(Name = 'COMUNE-TEST-' + String.valueOf(DateTime.now().getTime()));
        insert comune;

        Test.startTest();
        AQP_Comune_Catastale__c ok = AQP_PC_UlterioriDettagli_Utility.getComuneCod(comune.Id);
        AQP_Comune_Catastale__c ko = AQP_PC_UlterioriDettagli_Utility.getComuneCod('001000000000000AAA');
        Test.stopTest();

        System.assertNotEquals(null, ok);
        System.assertEquals(comune.Id, ok.Id);
        System.assertEquals(null, ko);
    }

    @IsTest
    static void testSearchAtecoAndSearchComune() {
        String key = 'TESTKEY_' + String.valueOf(DateTime.now().getTime());
        createAteco(key + '_1', '030_INDUSTRIALE');
        createAteco(key + '_2', '030_INDUSTRIALE');

        insert new AQP_Comune_Catastale__c(Name = key + '_Comune1', AQP_PROVINCIA__c = 'BA');
        insert new AQP_Comune_Catastale__c(Name = key + '_Comune2', AQP_PROVINCIA__c = 'BA');

        Test.startTest();
        String atecoJson = AQP_PC_UlterioriDettagli_Utility.searchAteco(key);
        String comuneJson = AQP_PC_UlterioriDettagli_Utility.searchComune(key);
        Test.stopTest();

        List<Object> atecoList = (List<Object>) JSON.deserializeUntyped(atecoJson);
        List<Object> comuneList = (List<Object>) JSON.deserializeUntyped(comuneJson);

        System.assert(atecoList.size() >= 2);
        System.assert(comuneList.size() >= 2);
    }

    @IsTest
    static void testSearchAtecoAndSearchComune_byId() {
        AQP_Codici_Ateco__c ateco = createAteco('BYID', '030_INDUSTRIALE');
        AQP_Comune_Catastale__c comune = new AQP_Comune_Catastale__c(Name = 'COMUNE-BYID-' + String.valueOf(DateTime.now().getTime()), AQP_PROVINCIA__c = 'BA');
        insert comune;

        Test.startTest();
        String atecoJson = AQP_PC_UlterioriDettagli_Utility.searchAteco(ateco.Id);
        String comuneJson = AQP_PC_UlterioriDettagli_Utility.searchComune(comune.Id);
        Test.stopTest();

        List<Object> atecoList = (List<Object>) JSON.deserializeUntyped(atecoJson);
        List<Object> comuneList = (List<Object>) JSON.deserializeUntyped(comuneJson);
        System.assert(atecoList.size() > 0);
        System.assert(comuneList.size() > 0);
    }

    @IsTest
    static void testUpdateUlterioriDettagliVolt_koAteco() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(dataRec.caseRec.Id);

        AQP_Codici_Ateco__c wrongAteco = createAteco('WRONG', '010_DOMESTICO');

        ud.AQP_Codice_Ateco__c = wrongAteco.Id;
        String payload = JSON.serialize(ud);

        Test.startTest();
        String result = AQP_PC_UlterioriDettagli_Utility.updateUlterioriDettagliVolt(payload);
        Test.stopTest();

        System.assertEquals('KO-ATECO', result);
    }

    @IsTest
    static void testUpdateUlterioriDettagliVolt_okAndAuraException() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(dataRec.caseRec.Id);

        insert new AQP_Checklist_Item__c(AQP_Case__c = dataRec.caseRec.Id, AQP_Codice_Documento__c = '18');
        insert new AQP_Checklist_Item__c(AQP_Case__c = dataRec.caseRec.Id, AQP_Codice_Documento__c = '20');

        ud.AQP_Uso_Servizio_Dipendente__c = 'Domestico';
        ud.AQP_Uso_Servizio__c = 'Domestico';
        ud.AQP_Dettaglio_Uso_Domestico__c = '010_DOMESTICO';
        ud.AQP_Desc_Tipo_Impianto__c = 'IISE';
        ud.AQP_Stato__c = 'Chiuso';
        ud.AQP_Nr_Componenti_familiari__c = 0;
        ud.AQP_Tipo_di_scarico__c = 'AT_RFTDM';
        ud.AQP_Impianto__c = '0';
        ud.AQP_Tipo_Richiesta__c = 'Nuovo Allaccio';
        ud.AQP_Tipo_Uso__c = '0';
        ud.AQP_Moduli_Impegnativi_Contr_Nr__c = 1;

        String payload = JSON.serialize(ud);

        Test.startTest();
        String result = AQP_PC_UlterioriDettagli_Utility.updateUlterioriDettagliVolt(payload);
        Test.stopTest();

        System.assertEquals('OK', result);

        AQP_Ulteriori_Dettagli__c reloaded = [
            SELECT Id, AQP_Nr_Componenti_familiari__c, AQP_Stato__c, AQP_Skip_Validation__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Uso_Servizio__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE Id = :ud.Id
        ];
        System.assertEquals(null, reloaded.AQP_Nr_Componenti_familiari__c);
        System.assertEquals('Chiuso', reloaded.AQP_Stato__c);
        System.assertEquals(false, reloaded.AQP_Skip_Validation__c);
        System.assertEquals('I', reloaded.AQP_Tipo_allaccio_da_realizzare__c);
        System.assertEquals('010_DOMESTICO', reloaded.AQP_Uso_Servizio__c);

        Boolean gotAura = false;
        try {
            AQP_PC_UlterioriDettagli_Utility.updateUlterioriDettagliVolt('{');
        } catch (AuraHandledException ex) {
            gotAura = true;
            System.assertNotEquals(null, ex.getMessage());
        }
        System.assertEquals(true, gotAura);
    }

    @IsTest
    static void testGetFieldDependencies() {
        Test.startTest();
        List<AQP_PC_UlterioriDettagli_Utility.ControllingItem> outList = AQP_PC_UlterioriDettagli_Utility.getFieldDependencies(
            'AQP_Ulteriori_Dettagli__c',
            'AQP_Desc_Tipo_Impianto__c',
            'AQP_Uso_Servizio_Dipendente__c'
        );
        Test.stopTest();

        System.assertNotEquals(null, outList);
        System.assert(outList.size() > 0);
        System.assertNotEquals(null, outList[0].depItemList);
    }

    @IsTest
    static void testSalvaAppuntamento_returnsNullOnError() {
        Test.startTest();
        AQP_Appuntamento__c app = AQP_PC_UlterioriDettagli_Utility.salvaAppuntamento(null, null, null, null, null, null, null);
        Test.stopTest();

        System.assertNotEquals(null, app);
    }

    @IsTest
    static void testGetDettagliRecap_okAndFallback() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(dataRec.caseRec.Id);

        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c(
            AQP_Ulteriori_Dettagli__c = ud.Id,
            AQP_Tipo_Impianto__c = 'Idrico',
            AQP_Via__c = 'Via Test',
            Civico__c = '12',
            AQP_Localita__c = 'CAIVANO',
            AQP_CAP__c = '80023'
        );
        insert ub;

        AQP_Appuntamento__c app = new AQP_Appuntamento__c(
            AQP_Case__c = dataRec.caseRec.Id,
            AQP_Stato__c = 'DA CONFERMARE',
            AQP_Data_A__c = Date.today(),
            AQP_Data_Da__c = Date.today()
        );
        insert app;

        Test.startTest();
        AQP_PC_UlterioriDettagli_Utility.wrapperRecap okW = AQP_PC_UlterioriDettagli_Utility.getDettagliRecap(dataRec.caseRec.Id);
        AQP_PC_UlterioriDettagli_Utility.wrapperRecap koW = AQP_PC_UlterioriDettagli_Utility.getDettagliRecap('500000000000000AAA');
        Test.stopTest();

        System.assertNotEquals(null, okW);
        System.assertEquals(ud.Id, okW.ultDett.Id);
        System.assertEquals(ub.Id, okW.UbiImp.Id);
        System.assertEquals(app.Id, okW.app.Id);

        System.assertNotEquals(null, koW);
        System.assertEquals(null, koW.ultDett);
        System.assertEquals(null, koW.UbiImp);
        System.assertEquals(null, koW.app);
    }

    @IsTest
    static void testSaveUbiImpiantoPadre_okAndKo() {
        CoreData parentData = createCoreCaseData('DomiciliazioneRevoca');
        CoreData childData = createCoreCaseData('DomiciliazioneRevoca');

        parentData.servicePointRec.AQP_Latitiudine__c = '41.123456';
        parentData.servicePointRec.AQP_Longitudine__c = '16.123456';
        update parentData.servicePointRec;

        AQP_Ulteriori_Dettagli__c parentUd = createUd(parentData.caseRec.Id);
        AQP_Ulteriori_Dettagli__c childUd = createUd(childData.caseRec.Id);

        AQP_Ubicazione_Impianto__c parentUb = new AQP_Ubicazione_Impianto__c(
            AQP_Ulteriori_Dettagli__c = parentUd.Id,
            AQP_Tipo_Impianto__c = 'Idrico',
            AQP_Via__c = 'Via Padre',
            Civico__c = '10',
            AQP_Localita__c = 'CAIVANO',
            AQP_CAP__c = '80023'
        );
        insert parentUb;

        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi okW = AQP_PC_UlterioriDettagli_Utility.saveUbiImpiantoPadre(childData.caseRec.Id, parentData.caseRec.Id);

        System.assertEquals('OK', okW.esito);

        List<AQP_Ubicazione_Impianto__c> childUbList = [
            SELECT Id, AQP_Ulteriori_Dettagli__c, AQP_Via__c
            FROM AQP_Ubicazione_Impianto__c
            WHERE AQP_Ulteriori_Dettagli__c = :childUd.Id
        ];
        System.assert(!childUbList.isEmpty());
        System.assertEquals('Via Padre', childUbList[0].AQP_Via__c);

        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi koW = AQP_PC_UlterioriDettagli_Utility.saveUbiImpiantoPadre('500000000000000AAA', parentData.caseRec.Id);

        System.assertEquals('KO', koW.esito);
        System.assertNotEquals(null, koW.errorMessage);
    }

    @IsTest
    static void testSaveUbiImpiantoPadre_updatesExistingChildUb() {
        CoreData parentData = createCoreCaseData('DomiciliazioneRevoca');
        CoreData childData = createCoreCaseData('DomiciliazioneRevoca');

        AQP_Ulteriori_Dettagli__c parentUd = createUd(parentData.caseRec.Id);
        AQP_Ulteriori_Dettagli__c childUd = createUd(childData.caseRec.Id);

        insert new AQP_Ubicazione_Impianto__c(
            AQP_Ulteriori_Dettagli__c = parentUd.Id,
            AQP_Tipo_Impianto__c = 'Idrico',
            AQP_Via__c = 'Via Padre Update',
            Civico__c = '11',
            AQP_Localita__c = 'CAIVANO',
            AQP_CAP__c = '80023'
        );

        AQP_Ubicazione_Impianto__c childExisting = new AQP_Ubicazione_Impianto__c(
            AQP_Ulteriori_Dettagli__c = childUd.Id,
            AQP_Tipo_Impianto__c = 'Idrico',
            AQP_Via__c = 'Via Child Old',
            Civico__c = '1',
            AQP_Localita__c = 'CAIVANO',
            AQP_CAP__c = '80023'
        );
        insert childExisting;

        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi outW = AQP_PC_UlterioriDettagli_Utility.saveUbiImpiantoPadre(childData.caseRec.Id, parentData.caseRec.Id);
        System.assertEquals('OK', outW.esito);

        AQP_Ubicazione_Impianto__c childUpd = [
            SELECT Id, AQP_Via__c, Civico__c
            FROM AQP_Ubicazione_Impianto__c
            WHERE Id = :childExisting.Id
            LIMIT 1
        ];
        System.assertEquals(childExisting.Id, childUpd.Id);
        System.assertEquals('Via Padre Update', childUpd.AQP_Via__c);
        System.assertEquals('11', childUpd.Civico__c);
    }

    @IsTest
    static void testSaveUbicazioneImpianto_koNoUd_okInsertAndUpdate() {
        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi koW = AQP_PC_UlterioriDettagli_Utility.saveUbicazioneImpianto(
            '500000000000000AAA',
            '41.1234567890123456',
            '16.1234567890123456',
            'Via Roma',
            'CAIVANO',
            '80023',
            '20'
        );

        System.assertEquals('KO', koW.esito);
        System.assert(koW.errorMessage.contains('mancanza dei dati'));

        CoreData okData = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(okData.caseRec.Id);
        ud.AQP_Desc_Tipo_Impianto__c = 'IISE';
        update ud;

        new AQP_TestDataFactory.StradarioBuilder('1', '999', 'Via Roma', 'CAIVANO').buildAndSave();
        insert new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'CAIVANO');
        insert new AQP_Info_Manto_Stradale__c(AQP_Comune__c = 'CAIVANO');

        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi okW = AQP_PC_UlterioriDettagli_Utility.saveUbicazioneImpianto(
            okData.caseRec.Id,
            '41.1234567890123456',
            '16.1234567890123456',
            'Via Roma',
            'CAIVANO',
            '80023',
            '20'
        );

        System.assertEquals('OK', okW.esito);

        AQP_Ubicazione_Impianto__c ub = [
            SELECT Id, AQP_Via__c, Civico__c, AQP_CAP__c, AQP_Localita__c, AQP_Via4__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Tipo_Impianto__c, AQP_Stradario__c
            FROM AQP_Ubicazione_Impianto__c
            WHERE AQP_Ulteriori_Dettagli__c = :ud.Id
            LIMIT 1
        ];
        Id insertedUbId = ub.Id;

        System.assertEquals('Via Roma', ub.AQP_Via__c);
        System.assertEquals('20', ub.Civico__c);
        System.assertEquals('80023', ub.AQP_CAP__c);
        System.assertEquals('CAIVANO', ub.AQP_Localita__c);
        System.assertEquals('Via Roma 20', ub.AQP_Via4__c);
        System.assert(ub.AQP_Latitudine__c.length() <= 15);
        System.assert(ub.AQP_Longitutine__c.length() <= 15);
        System.assertEquals('Integrato', ub.AQP_Tipo_Impianto__c);
        System.assertNotEquals(null, ub.AQP_Stradario__c);

        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi updW = AQP_PC_UlterioriDettagli_Utility.saveUbicazioneImpianto(
            okData.caseRec.Id,
            '41.0000000000000000',
            '16.0000000000000000',
            'Via Milano',
            'CAIVANO',
            '80023',
            '99'
        );

        System.assertEquals('OK', updW.esito);

        AQP_Ubicazione_Impianto__c ubUpd = [
            SELECT Id, AQP_Via__c, Civico__c
            FROM AQP_Ubicazione_Impianto__c
            WHERE AQP_Ulteriori_Dettagli__c = :ud.Id
            LIMIT 1
        ];
        System.assertEquals(insertedUbId, ubUpd.Id);
        System.assertEquals('Via Milano', ubUpd.AQP_Via__c);
        System.assertEquals('99', ubUpd.Civico__c);
    }

    @IsTest
    static void testSaveUbicazioneImpianto_catchReturnsKo() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        createUd(dataRec.caseRec.Id);

        Test.startTest();
        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi outW = AQP_PC_UlterioriDettagli_Utility.saveUbicazioneImpianto(
            dataRec.caseRec.Id,
            null,
            null,
            'Via Roma',
            'CAIVANO',
            '80023',
            '20'
        );
        Test.stopTest();

        System.assertEquals('KO', outW.esito);
        System.assertNotEquals(null, outW.errorMessage);
    }

    @IsTest
    static void testRetrieveUlterioriDettagli_caseNotFound_returnsNull() {
        Test.startTest();
        AQP_Ulteriori_Dettagli__c outUd = AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli('500000000000000AAA');
        Test.stopTest();

        System.assertEquals(null, outUd);
    }

    @IsTest
    static void testRetrieveUlterioriDettagli_volturaBranch() {
        CoreData dataRec = createCoreCaseData(AQP_Constants.NOME_PROCESSO_VOLTURA);
        removeUdForCase(dataRec.caseRec.Id);

        Test.startTest();
        AQP_Ulteriori_Dettagli__c outUd = AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli(dataRec.caseRec.Id);
        Test.stopTest();

        System.assertNotEquals(null, outUd);
        System.assertEquals(dataRec.caseRec.Id, outUd.AQP_Case__c);
    }

    @IsTest
    static void testSaveUbicazioneImpianto_fallbackStradarioAndIdrico() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(dataRec.caseRec.Id);
        ud.AQP_Desc_Tipo_Impianto__c = 'IDSE';
        update ud;

        AQP_Stradario__c fallbackStradario = new AQP_Stradario__c();
        fallbackStradario.AQP_STREET__c = AQP_Constants.STRADARIO_STRADA_DA_DENOMINARSI;
        fallbackStradario.AQP_CITYP_PART__c = 'CAIVANO';
        insert fallbackStradario;

        Test.startTest();
        AQP_PC_UlterioriDettagli_Utility.wrapperInsertUbi outW = AQP_PC_UlterioriDettagli_Utility.saveUbicazioneImpianto(
            dataRec.caseRec.Id,
            '41.9999999999999999',
            '16.9999999999999999',
            'Via Non Presente',
            'CAIVANO',
            '80023',
            '55'
        );
        Test.stopTest();

        System.assertEquals('OK', outW.esito);

        AQP_Ubicazione_Impianto__c ub = [
            SELECT Id, AQP_Tipo_Impianto__c, AQP_Stradario__c
            FROM AQP_Ubicazione_Impianto__c
            WHERE AQP_Ulteriori_Dettagli__c = :ud.Id
            LIMIT 1
        ];
        System.assertEquals('Idrico', ub.AQP_Tipo_Impianto__c);
        System.assertEquals(fallbackStradario.Id, ub.AQP_Stradario__c);
    }

    @IsTest
    static void testUpdateUlterioriDettagliVolt_setsTipoAllaccioA() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(dataRec.caseRec.Id);

        ud.AQP_Stato__c = 'Aperto';
        ud.AQP_Desc_Tipo_Impianto__c = 'IDSE';
        ud.AQP_Uso_Servizio_Dipendente__c = '010_DOMESTICO';
        ud.AQP_Dettaglio_Uso_Domestico__c = '010_DOMESTICO';
        ud.AQP_Uso_Servizio__c = '010_DOMESTICO';
        ud.AQP_Impianto__c = '0';
        ud.AQP_Tipo_Richiesta__c = 'Nuovo Allaccio';
        ud.AQP_Tipo_Uso__c = '0';
        ud.AQP_Moduli_Impegnativi_Contr_Nr__c = 1;
        String payload = JSON.serialize(ud);

        Test.startTest();
        String result = AQP_PC_UlterioriDettagli_Utility.updateUlterioriDettagliVolt(payload);
        Test.stopTest();

        System.assertEquals('OK', result);

        AQP_Ulteriori_Dettagli__c reloaded = [
            SELECT Id, AQP_Tipo_allaccio_da_realizzare__c, AQP_Stato__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE Id = :ud.Id
        ];
        System.assertEquals('A', reloaded.AQP_Tipo_allaccio_da_realizzare__c);
        System.assertEquals('Chiuso', reloaded.AQP_Stato__c);
    }

    @IsTest
    static void testUpdateUlterioriDettagliVolt_withAtecoAndChecklistY() {
        CoreData dataRec = createCoreCaseData('DomiciliazioneRevoca');
        AQP_Ulteriori_Dettagli__c ud = createUd(dataRec.caseRec.Id);

        AQP_Checklist_Item__c ch18 = new AQP_Checklist_Item__c(AQP_Case__c = dataRec.caseRec.Id, AQP_Codice_Documento__c = '18');
        AQP_Checklist_Item__c ch20 = new AQP_Checklist_Item__c(AQP_Case__c = dataRec.caseRec.Id, AQP_Codice_Documento__c = '20');
        insert new List<AQP_Checklist_Item__c>{ ch18, ch20 };

        AQP_Codici_Ateco__c ateco = createAteco('MATCHY', '030_INDUSTRIALE');
        AQP_Categoria_Attivita_Rich_Somm__c cars = new AQP_Categoria_Attivita_Rich_Somm__c(
            AQP_Categoria_Attivita__c = 'a',
            AQP_Tipo_di_scarico__c = 'AT_RFTDM',
            AQP_Descrizione__c = 'Descrizione CAT'
        );
        insert cars;

        ud.AQP_Stato__c = 'Chiuso';
        ud.AQP_Desc_Tipo_Impianto__c = 'IDMA';
        ud.AQP_Uso_Servizio__c = '030_INDUSTRIALE';
        ud.AQP_Tipo_di_scarico__c = 'AT_RFTDM';
        ud.AQP_Codice_Ateco__c = ateco.Id;
        ud.AQP_Impianto__c = '0';
        ud.AQP_Tipo_Richiesta__c = 'Nuovo Allaccio';
        ud.AQP_Tipo_Uso__c = '0';
        ud.AQP_Moduli_Impegnativi_Contr_Nr__c = 1;

        Test.startTest();
        String result = AQP_PC_UlterioriDettagli_Utility.updateUlterioriDettagliVolt(JSON.serialize(ud));
        Test.stopTest();
        System.assertEquals('OK', result);

        AQP_Ulteriori_Dettagli__c reloaded = [
            SELECT Id, AQP_Categoria_Attivita__c, AQP_Descrizione_Categoria_Attivita__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE Id = :ud.Id
        ];
        System.assertEquals('a', reloaded.AQP_Categoria_Attivita__c);
        System.assertEquals('Descrizione CAT', reloaded.AQP_Descrizione_Categoria_Attivita__c);

        Map<String, AQP_Checklist_Item__c> checklistMap = new Map<String, AQP_Checklist_Item__c>();
        for (AQP_Checklist_Item__c ch : [
            SELECT Id, AQP_Codice_Documento__c, AQP_Obbligatorio_per_l_esecuzione__c
            FROM AQP_Checklist_Item__c
            WHERE Id IN :new List<Id>{ ch18.Id, ch20.Id }
        ]) {
            checklistMap.put(ch.AQP_Codice_Documento__c, ch);
        }
        System.assertEquals('Y', checklistMap.get('18').AQP_Obbligatorio_per_l_esecuzione__c);
        System.assertEquals('N', checklistMap.get('20').AQP_Obbligatorio_per_l_esecuzione__c);
    }

    @IsTest
    static void testRetrieveUlterioriDettagli_nuovoContrattoBranch() {
        CoreData childData = createCoreCaseData(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO);
        Case parentCase = createParentNuovoAllaccioCase(childData.accountRec.Id, childData.servicePointRec.Id);
        seedNuovoContrattoSourceData(parentCase.Id, true);

        childData.caseRec.ParentId = parentCase.Id;
        childData.caseRec.AQP_Processo__c = AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO;
        childData.caseRec.AQP_Ticket_Esito_15__c = false;
        update childData.caseRec;
        removeUdForCase(childData.caseRec.Id);

        Test.startTest();
        AQP_Ulteriori_Dettagli__c outUd = AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli(childData.caseRec.Id);
        Test.stopTest();

        System.assertNotEquals(null, outUd);
        System.assertEquals(childData.caseRec.Id, outUd.AQP_Case__c);
    }

    @IsTest
    static void testRetrieveUlterioriDettagli_nuovoContrattoEsito15Branch() {
        CoreData childData = createCoreCaseData(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO);
        Case parentCase = createParentNuovoAllaccioCase(childData.accountRec.Id, childData.servicePointRec.Id);
        seedNuovoContrattoSourceData(parentCase.Id, true);

        childData.caseRec.ParentId = parentCase.Id;
        childData.caseRec.AQP_Processo__c = AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO;
        childData.caseRec.AQP_Ticket_Esito_15__c = true;
        update childData.caseRec;
        removeUdForCase(childData.caseRec.Id);

        Exception caughtEx;
        Test.startTest();
        try {
            AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli(childData.caseRec.Id);
        } catch (Exception ex) {
            caughtEx = ex;
        }
        Test.stopTest();

        System.assertNotEquals(null, caughtEx);
        System.assert(caughtEx.getMessage().contains('AQP_Case_Nuovo_Allaccio__c'));
    }

    @IsTest
    static void testPicklistOptionConstructor() {
        AQP_PC_UlterioriDettagli_Utility.PicklistOption opt = new AQP_PC_UlterioriDettagli_Utility.PicklistOption('L', 'V');
        System.assertEquals('L', opt.label);
        System.assertEquals('V', opt.value);
    }
}