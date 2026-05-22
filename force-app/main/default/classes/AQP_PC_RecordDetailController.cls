public without sharing class AQP_PC_RecordDetailController {
    @AuraEnabled
    public static Contract getContractDetailInfo(Id recordId) {
        System.debug('VIA CONTRACT: ' + recordId);
        return [
            SELECT
                Id,
                Account.Parent.RecordType.DeveloperName,
                Account.Parent.Name,
                Account.Parent.AQP_Business_Partner__c,
                Account.Parent.AQP_Nome__c,
                Account.Parent.AQP_Cognome__c,
                Account.Parent.AQP_Codice_Fiscale__c,
                Account.Parent.AQP_Partita_IVA__c,
                Account.Parent.AQP_Ragione_Sociale__c,
                AQP_Numero_Contratto__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__r.name,
                AQP_Settore_Industriale__c,
                //START 26/11/2025 AM - U51
                AQP_Stato_Contratto__c,
                //END 26/11/2025 AM - U51
                //START 26/11/2025 AM - U52
                AccountId,
                AQP_Asset__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__c,
                //END 26/11/2025 AM - U52
                AQP_Numero_Contatore__c,
                // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 56
                Account.AQP_Modalit_Pagamento_Entrata__c,
                AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.name,
                AQP_CustomerAccount__r.vlocity_cmt__PremisesId__r.name,
                Account.AQP_IBAN_Entrata__c
            FROM Contract
            WHERE Id = :recordId
        ];
    }

    @AuraEnabled
    public static Case getCaseDetailInfo(Id recordId) {
        System.debug('VIA CASE: ' + recordId);
        // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 15
        return [
            SELECT
                Id,
                CaseNumber,
                Status,
                Description,
                Tassonomia__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.Name,
                AQP_Testo_Tassonomia__c,
                Account.Name,
                Origin,
                CreatedDate,
                Owner.Name,
                Account.AQP_Business_Partner__c,
                Account.AQP_Codice_Fiscale__c,
                ContactPhone,
                ContactEmail,
                RecordType.DeveloperName,
                //START 03/12/2025 AM - U129
                AQP_Contract__c,
                AQP_Contract__r.AQP_Numero_Contratto__c,
                //END 03/12/2025 AM - U129
                AQP_Gruppo_Lavorazione__c,
                Esito__c,
                Steps__c,
                AQP_Step__c,
                AQP_Numero_Solleciti__c,
                AQP_Data_Ultimo_Sollecito__c,
                AQP_Data_richiesta__c,
                AQP_Data_Inizio__c,
                ClosedDate
            FROM Case
            WHERE Id = :recordId
        ];
    }

    @AuraEnabled
    public static Boolean sendEmailSollecito(Id caseId) {
        System.debug('VIA CASE: ' + caseId);
        Case c = [
            SELECT
                Id,
                CaseNumber,
                Status,
                Description,
                Tassonomia__c,
                AQP_Tassonomia__c,
                Account.Name,
                Origin,
                CreatedDate,
                Owner.Name,
                OwnerId,
                Account.AQP_Business_Partner__c,
                Account.AQP_Codice_Fiscale__c,
                ContactPhone,
                ContactEmail,
                RecordType.DeveloperName,
                AQP_Gruppo_Lavorazione__c,
                AQP_Numero_Solleciti__c,
                Esito__c,
                Steps__c,
                AQP_Step__c
            FROM Case
            WHERE Id = :caseId
        ];

        AQP_ScanARCO.ScanARCORequest scanArcReq = new AQP_ScanARCO.ScanARCORequest();
        scanArcReq.Ticket_ID = c.CaseNumber;
        scanArcReq.Operazione = 's';

        HttpRequest req = new HttpRequest();
        // Named Credential + path dell’endpoint REST
        req.setEndpoint('callout:AQP_DevNamedCredential/services/apexrest/scanARCO');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(scanArcReq));

        System.debug('BODYRAF: ' + req.getBody());
        Http http = new Http();
        HTTPResponse res = http.send(req);

        Integer sc = res.getStatusCode();
        System.debug('RESPRAF: ' + res.getBody());
        System.debug('RESPCODE: ' + res.getStatusCode());
        if (sc >= 200 && sc < 300) {
            System.debug('RESPRAF: ' + res.getBody());
            AQP_ScanARCO.ScanARCOResponse scanArcoResp = (AQP_ScanARCO.ScanARCOResponse) JSON.deserialize(res.getBody(), AQP_ScanARCO.ScanARCOResponse.class);
            if (scanArcoResp.IntegrationStatus == 'OK') {
                //AGGIORNO IL TICKET
                c.AQP_Data_Ultimo_Sollecito__c = System.now();
                Decimal numeroSolleciti = c.AQP_Numero_Solleciti__c != null ? c.AQP_Numero_Solleciti__c : 0;
                c.AQP_Numero_Solleciti__c = numeroSolleciti + 1;
                update c;
                return true;
            } else {
                return false;
            }
        }

        return false;
    }

    @AuraEnabled
    public static Boolean checkSollecitoCase(Id recordId) {
        Case c = [
            SELECT
                Id,
                CaseNumber,
                Status,
                Description,
                Tassonomia__c,
                AQP_Tassonomia__c,
                Account.Name,
                Origin,
                CreatedDate,
                Owner.Name,
                Account.AQP_Business_Partner__c,
                Account.AQP_Codice_Fiscale__c,
                ContactPhone,
                ContactEmail,
                RecordType.DeveloperName,
                AQP_Gruppo_Lavorazione__c,
                Esito__c,
                Steps__c,
                LastModifiedDate,
                AQP_Step__c,
                AQP_Numero_Solleciti__c,
                AQP_Data_Ultimo_Sollecito__c
            FROM Case
            WHERE Id = :recordId
        ];

        //START 19/11/2025 AM - U61
        Boolean checkLastActivity = false;
        //END 19/11/2025 AM - U61

        AQP_PC_Configurations__mdt pcConfig = AQP_PC_Configurations__mdt.getInstance('AQP_Gestione_Sollecito');
        Decimal maxSolleciti = (pcConfig != null && pcConfig.AQP_Solleciti_Max__c != null) ? pcConfig.AQP_Solleciti_Max__c : 0;
        Integer giorniLavorativiMax = (pcConfig != null && pcConfig.AQP_Giorni_Lavorativi_Sollecito__c != null) ? Integer.valueOf(pcConfig.AQP_Giorni_Lavorativi_Sollecito__c) : 0;

        //CONTROLLO SE SONO GIA STATI FATTI IL MAX DI SOLLECITI O SE IL CASE è CHIUSO
        if ((c.AQP_Numero_Solleciti__c != null && c.AQP_Numero_Solleciti__c == maxSolleciti) || c.Status == AQP_Constants.CASE_STATO_CHIUSO) {
            return false;
        }

        //CONTROLLO SE CI SONO MILESTONE SCADUTE - NE BASTA UNA SCADUTA
        List<AQP_AreraMilestoneItem__c> areraMilestoneList = [
            SELECT Id
            FROM AQP_AreraMilestoneItem__c
            WHERE Case__c = :recordId AND AQP_Expired__c = TRUE AND AQP_Is_Completed__c = FALSE
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        if (!areraMilestoneList.isEmpty()) {
            return true;
        }

        //CONTROLLO SE SONO STATI SUPERATI 30 GIORNI LAVORATIVI DA ULTIMA LAVORAZIONE TICKET
        List<Task> taskList = [
            SELECT Id, LastModifiedDate, CompletedDateTime
            FROM Task
            WHERE WhatId = :recordId AND AQP_Tipo_Azione__c = 'Manuale' AND Status = 'Completed'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        if (!taskList.isEmpty()) {
            DateTime lastActivityOnCase = taskList[0].CompletedDateTime;
            checkLastActivity = isOlderThanNBusinessDays(lastActivityOnCase, giorniLavorativiMax);
            System.debug('RITORNO CHECK: ' + checkLastActivity);
        }
        //START 19/11/2025 AM - U61
        else {
            Datetime lastActivityOnCase = c.LastModifiedDate;
            checkLastActivity = isOlderThanNBusinessDays(lastActivityOnCase, giorniLavorativiMax);
            System.debug('RITORNO CHECK: ' + checkLastActivity);
        }
        //END 19/11/2025 AM - U61

        //START 19/11/2025 AM - U61
        /*return false;*/
        return checkLastActivity;
        //END 19/11/2025 AM - U61
    }

    @AuraEnabled(cacheable=true)
    public static Integer getMaxNumeroSolleciti() {
        AQP_PC_Configurations__mdt pcConfig = AQP_PC_Configurations__mdt.getInstance('AQP_Gestione_Sollecito');
        if (pcConfig == null || pcConfig.AQP_Solleciti_Max__c == null) {
            return 0;
        }

        return pcConfig.AQP_Solleciti_Max__c.intValue();
    }

    @AuraEnabled
    public static Boolean isOlderThanNBusinessDays(Datetime lastActivity, Integer nBusinessDays) {
        List<BusinessHours> aqpBusinessCalendar = [
            SELECT Id
            FROM BusinessHours
            WHERE Name = 'AQP Calendar'
            LIMIT 1
        ];
        Id bhId = (!aqpBusinessCalendar.isEmpty()) ? aqpBusinessCalendar[0].Id : null;
        if (bhId == null) {
            return lastActivity.addDays(nBusinessDays) < System.now();
        }

        Date cursor = lastActivity.date();
        Integer counted = 0;

        while (counted < nBusinessDays) {
            cursor = cursor.addDays(1);
            Datetime dayStart = Datetime.newInstance(cursor, Time.newInstance(0, 0, 0, 0));
            Datetime dayEnd = dayStart.addDays(1);

            System.debug('dayStart ' + dayStart);
            System.debug('dayEnd ' + dayEnd);

            Datetime firstStart = BusinessHours.nextStartDate(bhId, dayStart);
            if (firstStart != null && firstStart < dayEnd) {
                counted++;
            }
        }

        Datetime nthDayStart = Datetime.newInstance(cursor, Time.newInstance(0, 0, 0, 0));
        Datetime nthDayEnd = nthDayStart.addDays(1);

        System.debug('COUNTED ' + nthDayEnd);
        Boolean checkBusinessDate = (System.now() >= nthDayEnd);
        System.debug('CHECK ' + checkBusinessDate);
        return checkBusinessDate;
    }

    //START 26/11/2025 AM - U52
    @AuraEnabled
    public static String getSerialNumberByServiceId(String serviceId) {
        List<vlocity_cmt__InventoryItem__c> listaContatori = [
            SELECT vlocity_cmt__SerialNumber__c, vlocity_cmt__ServicePointId__c
            FROM vlocity_cmt__InventoryItem__c
            WHERE vlocity_cmt__ServicePointId__c = :serviceId AND RecordTypeId = :AQP_Constants.CONTATORE_RT AND vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO
        ];

        if (listaContatori.isEmpty()) {
            return Label.AQP_PC_RecordDetail_NA;
        }

        return listaContatori[0].vlocity_cmt__SerialNumber__c;
    }
    //END 26/11/2025 AM - U52

    public class SectionFieldDTO {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;

        public SectionFieldDTO(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    public class SectionDTO {
        @AuraEnabled
        public String sectionName;
        @AuraEnabled
        public List<SectionFieldDTO> fields;

        public SectionDTO(String sectionName) {
            this.sectionName = sectionName;
            this.fields = new List<SectionFieldDTO>();
        }
    }

    @AuraEnabled
    public static List<SectionDTO> createUlterioriDettagliLayout(Id caseId) {
        try {
            List<AQP_Ulteriori_Dettagli__c> ultDettList = [
                SELECT
                    Id,
                    toLabel(AQP_Tipo_Uso__c),
                    AQP_Numero_Moduli_Contrattuali__c,
                    AQP_Nr_Componenti_familiari__c,
                    toLabel(AQP_Desc_Tipo_Impianto__c),
                    AQP_Non_Disalimentabile__c,
                    toLabel(AQP_Causale_Non_disalimentabilita__c),
                    AQP_Codice_Ateco__r.Name,
                    toLabel(AQP_Immobile__c),
                    AQP_Nr_Concessione_edilizia__c,
                    AQP_ComuneConcessione__c,
                    AQP_ComuneConcessione__r.Name,
                    AQP_Data_rilascio_concessione__c,
                    toLabel(AQP_Di_essere__c),
                    AQP_Essere_dal__c,
                    toLabel(AQP_Dichiarazione_muro_del_contatore__c),
                    AQP_Titolare__c,
                    AQP_Non_Accatastato__c,
                    AQP_Non_Accatastabile__c,
                    AQP_Comune__c,
                    AQP_Comune__r.Name,
                    AQP_Dal_Comune__c,
                    AQP_Dal_Comune__r.Name,
                    AQP_Codice__c,
                    AQP_Sezione_urbana__c,
                    AQP_Foglio_di_mappa__c,
                    AQP_Particella__c,
                    AQP_Subalterno_particella__c,
                    toLabel(AQP_Tipo_di_scarico__c),
                    toLabel(AQP_Tipo_Edificio__c),
                    AQP_Il__c,
                    AQP_Nr_Autorizzazione__c,
                    AQP_Nr_Autorizzazione_AUA__c,
                    AQP_Data_rilascio_AUA__c,
                    AQP_Dati_Sensibili__c,
                    AQP_Promo__c,
                    AQP_Domiciliazione_bancaria__c,
                    AQP_BIC_SWIFT__c
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
            ];

            List<SectionDTO> sections = new List<SectionDTO>();
            SectionDTO ultDettSection = new SectionDTO(Label.AQP_PC_More_Details);

            AQP_Ulteriori_Dettagli__c ultDett = ultDettList[0];
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Tipo_Uso__c.getDescribe().getLabel(), ultDett.AQP_Tipo_Uso__c));
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Numero_Moduli_Contrattuali__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Numero_Moduli_Contrattuali__c)));
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Nr_Componenti_familiari__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Nr_Componenti_familiari__c)));
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Desc_Tipo_Impianto__c.getDescribe().getLabel(), ultDett.AQP_Desc_Tipo_Impianto__c));
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Non_Disalimentabile__c.getDescribe().getLabel(), ultDett.AQP_Non_Disalimentabile__c));
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Causale_Non_disalimentabilita__c.getDescribe().getLabel(), ultDett.AQP_Causale_Non_disalimentabilita__c));
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Codice_Ateco__c.getDescribe().getLabel(), ultDett.AQP_Codice_Ateco__r.Name));
            ultDettSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Tipo_di_scarico__c.getDescribe().getLabel(), ultDett.AQP_Tipo_di_scarico__c));

            SectionDTO immobileSection = new SectionDTO(Label.AQP_PC_NuovoAllaccio_UltDett_Section_PropertyRealization);
            immobileSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Immobile__c.getDescribe().getLabel(), ultDett.AQP_Immobile__c));
            immobileSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Nr_Concessione_edilizia__c.getDescribe().getLabel(), ultDett.AQP_Nr_Concessione_edilizia__c));
            immobileSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Data_rilascio_concessione__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Data_rilascio_concessione__c)));
            // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 85 
            immobileSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_ComuneConcessione__c.getDescribe().getLabel(), ultDett.AQP_ComuneConcessione__c != null ? ultDett.AQP_ComuneConcessione__r.Name : null));

            SectionDTO titolareSection = new SectionDTO(Label.AQP_PC_Voltura_UltDett_Section_Ownership);
            titolareSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Di_essere__c.getDescribe().getLabel(), ultDett.AQP_Di_essere__c));
            titolareSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Essere_dal__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Essere_dal__c)));
            // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 85
            titolareSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Titolare__c.getDescribe().getLabel(), ultDett.AQP_Titolare__c));
            titolareSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Dichiarazione_muro_del_contatore__c.getDescribe().getLabel(), ultDett.AQP_Dichiarazione_muro_del_contatore__c));

            SectionDTO catastoSection = new SectionDTO(Label.AQP_PC_Voltura_UltDett_Section_CadastralData);
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Non_Accatastato__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Non_Accatastato__c) == 'true' ? 'SI' : 'NO'));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Non_Accatastabile__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Non_Accatastabile__c) == 'true' ? 'SI' : 'NO'));
            // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 85
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Comune__c.getDescribe().getLabel(), ultDett.AQP_Comune__r != null ? ultDett.AQP_Comune__r.Name : null));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Codice__c.getDescribe().getLabel(), ultDett.AQP_Codice__c));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Sezione_urbana__c.getDescribe().getLabel(), ultDett.AQP_Sezione_urbana__c));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Foglio_di_mappa__c.getDescribe().getLabel(), ultDett.AQP_Foglio_di_mappa__c));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Particella__c.getDescribe().getLabel(), ultDett.AQP_Particella__c));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Subalterno_particella__c.getDescribe().getLabel(), ultDett.AQP_Subalterno_particella__c));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Tipo_di_scarico__c.getDescribe().getLabel(), ultDett.AQP_Tipo_di_scarico__c));
            catastoSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Tipo_Edificio__c.getDescribe().getLabel(), ultDett.AQP_Tipo_Edificio__c));

            SectionDTO refluiSection = new SectionDTO(Label.AQP_PC_NuovoAllaccio_UltDett_Section_ImhoffAuthorization);
            refluiSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Dal_Comune__c.getDescribe().getLabel(), ultDett.AQP_Dal_Comune__r.Name));
            refluiSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Il__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Il__c)));
            refluiSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Nr_Autorizzazione__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Nr_Autorizzazione__c)));

            SectionDTO scaricoIndustrialeSection = new SectionDTO(Label.AQP_PC_NuovoAllaccio_UltDett_Section_IndustrialDischargeAuthorizationAua);
            scaricoIndustrialeSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Nr_Autorizzazione_AUA__c.getDescribe().getLabel(), ultDett.AQP_Nr_Autorizzazione_AUA__c));
            scaricoIndustrialeSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Data_rilascio_AUA__c.getDescribe().getLabel(), String.valueOf(ultDett.AQP_Data_rilascio_AUA__c)));

            SectionDTO privacySection = new SectionDTO(Label.AQP_PC_NuovoAllaccio_UltDett_Section_Privacy);
            privacySection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Dati_Sensibili__c.getDescribe().getLabel(), ultDett.AQP_Dati_Sensibili__c));
            privacySection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Promo__c.getDescribe().getLabel(), ultDett.AQP_Promo__c));

            SectionDTO domiciliazioneSection = new SectionDTO(Label.AQP_PC_Voltura_UltDett_Section_DirectDebit);
            domiciliazioneSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_Domiciliazione_bancaria__c.getDescribe().getLabel(), ultDett.AQP_Domiciliazione_bancaria__c));
            domiciliazioneSection.fields.add(new SectionFieldDTO(AQP_Ulteriori_Dettagli__c.AQP_BIC_SWIFT__c.getDescribe().getLabel(), ultDett.AQP_BIC_SWIFT__c));

            sections.add(ultDettSection);
            sections.add(immobileSection);
            sections.add(titolareSection);
            sections.add(catastoSection);
            sections.add(refluiSection);
            sections.add(scaricoIndustrialeSection);
            sections.add(privacySection);
            sections.add(domiciliazioneSection);
            return sections;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static String formatAppointmentTime(Datetime dateTimeValue) {
        return dateTimeValue == null ? null : dateTimeValue.format('HH:mm', 'Europe/Rome');
    }

    private static String formatAppointmentDate(Datetime dateTimeValue) {
        return dateTimeValue == null ? null : dateTimeValue.format('dd/MM/yyyy', 'Europe/Rome');
    }

    private static String formatDateOnly(Date dateValue) {
        return dateValue == null ? null : Datetime.newInstance(dateValue, Time.newInstance(0, 0, 0, 0)).format('dd/MM/yyyy', 'Europe/Rome');
    }

    @AuraEnabled
    public static List<SectionDTO> createLayoutByTaxonomy(Id caseId) {
        List<Case> caseList = [
            SELECT
                Id,
                AQP_Tassonomia__r.Name,
                Account.AQP_Indirizzo_Residenza__c,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                AQP_BillingAccount__r.AQP_Indirizzo_Fatturazione__c,
                Account.vlocity_cmt__PremisesId__r.Name,
                AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name,
                AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name,
                Parent.CaseNumber,
                AQP_Moroso__c,
                AQP_Lettura_contatore_SAP__c,
                AQP_Data_Ultima_lettura_SAP__c,
                AQP_Matricola_Contatore_Da_SP__c,
                AQP_Data_Inizio__c,
                AQP_PC_Input_Parameters__c
            FROM Case
            WHERE Id = :caseId
        ];

        if (caseList.isEmpty()) {
            return null;
        }

        List<SectionDTO> sections = new List<SectionDTO>();

        Case c = caseList[0];

        String tassonomiaNuovoAllaccio = 'Contrattualistica - Nuova Somministrazione - Nuovo Allaccio';
        String tassonomiaNuovoContratto = 'Contrattualistica - Nuova Somministrazione - Nuovo Contratto';
        String tassonomiaInnovazione = 'Contrattualistica - Innovazione - Con preventivo';
        String tassonomiaVoltura = 'Contrattualistica - Voltura - Servizio';
        String tassonomiaVariazioneNucleo = 'Variazione - Componenti Nucleo Familiare - Numero';
        String tassonomiaVariazioneUso = 'Variazione - Componenti Nucleo Familiare - Numero';
        String tassonomiaRateizzazione = 'Fatturazione - Fattura- Rateizzazione';
        Boolean isNuovoAllaccio = c.AQP_Tassonomia__r.Name.equalsIgnoreCase(tassonomiaNuovoAllaccio);

        List<String> layoutSpecialeInComune = new List<String>{ tassonomiaNuovoAllaccio, tassonomiaNuovoContratto, tassonomiaInnovazione, tassonomiaVoltura, tassonomiaVariazioneNucleo, tassonomiaVariazioneNucleo, tassonomiaRateizzazione };

        SectionDTO richiestaSection = new SectionDTO('Dati Richiesta');
        SectionDTO pianoRateizzazioneSection;
        if (layoutSpecialeInComune.contains(c.AQP_Tassonomia__r.Name)) {
            //   String indirizzoResidenza = c.Account.AQP_Indirizzo_Residenza__Street__s + ' ' + c.Account.AQP_Indirizzo_Residenza__City__s + ' ' + c.Account.AQP_Indirizzo_Residenza__StateCode__s + ' ' + c.Account.AQP_Indirizzo_Residenza__CountryCode__s;
            richiestaSection.fields.add(new SectionFieldDTO(Account.AQP_Indirizzo_Residenza__c.getDescribe().getLabel(), c.Account.vlocity_cmt__PremisesId__r.Name));

            // String indirizzoFatturazione = c.Account.AQP_Indirizzo_Residenza__Street__s + ' ' + c.Account.AQP_Indirizzo_Residenza__City__s + ' ' + c.Account.AQP_Indirizzo_Residenza__StateCode__s + ' ' + c.Account.AQP_Indirizzo_Residenza__CountryCode__s;
            richiestaSection.fields.add(new SectionFieldDTO(Account.AQP_Indirizzo_Fatturazione__c.getDescribe().getLabel(), c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name));

            // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 8
            String indirizzoFornitura = c.AQP_Contract__r != null && c.AQP_Contract__r.AQP_Asset__r != null && c.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__r != null ? c.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name : null;
            richiestaSection.fields.add(new SectionFieldDTO('Indirizzo di fornitura', indirizzoFornitura));
        }

        if (isNuovoAllaccio || c.AQP_Tassonomia__r.Name.equalsIgnoreCase(tassonomiaNuovoContratto)) {
            richiestaSection.fields.add(new SectionFieldDTO('Richiesta di allaccio', c.Parent.CaseNumber));

            if (isNuovoAllaccio) {
                List<AQP_Appuntamento__c> appointmentList = [
                    SELECT Id, AQP_Data_Da__c, AQP_Data_A__c
                    FROM AQP_Appuntamento__c
                    WHERE AQP_Case__c = :caseId
                    ORDER BY CreatedDate DESC
                    LIMIT 1
                ];

                if (!appointmentList.isEmpty()) {
                    AQP_Appuntamento__c appointment = appointmentList[0];
                    String appointmentDate = formatAppointmentDate(appointment.AQP_Data_Da__c);
                    String appointmentStart = formatAppointmentTime(appointment.AQP_Data_Da__c);
                    String appointmentEnd = formatAppointmentTime(appointment.AQP_Data_A__c);

                    richiestaSection.fields.add(new SectionFieldDTO('Data appuntamento', appointmentDate));
                    richiestaSection.fields.add(new SectionFieldDTO('Fascia Oraria', appointmentStart + ' - ' + appointmentEnd));
                }
            }
        } else if (c.AQP_Tassonomia__r.Name.equalsIgnoreCase(tassonomiaInnovazione)) {
            richiestaSection.fields.add(new SectionFieldDTO('Tipologia Intervento Selezionato', 'AUMENTO'));
        } else if (c.AQP_Tassonomia__r.Name.equalsIgnoreCase(tassonomiaVoltura)) {
            richiestaSection.fields.add(new SectionFieldDTO(Case.AQP_Moroso__c.getDescribe().getLabel(), c.AQP_Moroso__c));
            richiestaSection.fields.add(new SectionFieldDTO(Case.AQP_Lettura_contatore_SAP__c.getDescribe().getLabel(), String.valueOf(c.AQP_Lettura_contatore_SAP__c)));
            richiestaSection.fields.add(new SectionFieldDTO(Case.AQP_Data_Ultima_lettura_SAP__c.getDescribe().getLabel(), String.valueOf(c.AQP_Data_Ultima_lettura_SAP__c)));
            richiestaSection.fields.add(new SectionFieldDTO(Case.AQP_Matricola_Contatore_Da_SP__c.getDescribe().getLabel(), c.AQP_Matricola_Contatore_Da_SP__c));
        } else if (c.AQP_Tassonomia__r.Name.equalsIgnoreCase(tassonomiaVariazioneUso)) {
            List<AQP_Variazioni_Clienti__c> variazioneList = [
                SELECT Id, AQP_NUMERO_COMPONENTI_NUCLEO_FAMILIARE__c, AQP_BONUS_IDRICO__c
                FROM AQP_Variazioni_Clienti__c
                WHERE AQP_IDRICHIESTAASSOCIATA__c = :caseId
            ];

            if (!variazioneList.isEmpty()) {
                richiestaSection.fields.add(new SectionFieldDTO(AQP_Variazioni_Clienti__c.AQP_NUMERO_COMPONENTI_NUCLEO_FAMILIARE__c.getDescribe().getLabel(), String.valueOf(variazioneList[0].AQP_NUMERO_COMPONENTI_NUCLEO_FAMILIARE__c)));
                richiestaSection.fields.add(new SectionFieldDTO(AQP_Variazioni_Clienti__c.AQP_BONUS_IDRICO__c.getDescribe().getLabel(), variazioneList[0].AQP_BONUS_IDRICO__c));
            }
        } else if (c.AQP_Tassonomia__r.Name.equalsIgnoreCase(tassonomiaRateizzazione)) {
            List<Fattura__c> fattureList = [
                SELECT Id, AQP_Numero_Rate__c, AQP_Data_Inizio_PDR__c, AQP_Numero_Fattura__c, AQP_Modello_PDR__c, AQP_Periodicita__c, RecordTypeId, AQP_CheckedPDR__c
                FROM Fattura__c
                WHERE Case__c = :caseId
                    AND RecordTypeId IN (
                        :AQP_Constants.FATTURE_RATEIZZAZIONE_RECORDTYPEID,
                        :AQP_Constants.PDR_RATEIZZAZIONE_RECORDTYPEID
                    )
                ORDER BY CreatedDate ASC
            ];

            Fattura__c firstFattura = fattureList.isEmpty() ? null : fattureList[0];
            String dataDecorrenza = c.AQP_Data_Inizio__c == null ? Label.AQP_PC_Rateizz_Testo_data_proposta_piano : formatDateOnly(c.AQP_Data_Inizio__c);

            pianoRateizzazioneSection = new SectionDTO(Label.AQP_PC_Rateizz_Dettagli);
            pianoRateizzazioneSection.fields.add(new SectionFieldDTO(Case.AQP_Data_Inizio__c.getDescribe().getLabel(), dataDecorrenza));

            // Periodicita from AQP_PC_Input_Parameters__c JSON
            String periodicitaValue = null;
            if (String.isNotBlank(c.AQP_PC_Input_Parameters__c)) {
                Map<String, Object> inputParams = (Map<String, Object>) JSON.deserializeUntyped(c.AQP_PC_Input_Parameters__c);
                Object periodicitaObj = inputParams.get('Periodicita');
                periodicitaValue = periodicitaObj != null ? String.valueOf(periodicitaObj) : null;
            }
            pianoRateizzazioneSection.fields.add(new SectionFieldDTO(Fattura__c.AQP_Periodicita__c.getDescribe().getLabel(), periodicitaValue));

            if (!fattureList.isEmpty()) {
                for (Fattura__c fatt : fattureList) {
                    if (fatt.recordTypeId == AQP_Constants.PDR_RATEIZZAZIONE_RECORDTYPEID) {
                        pianoRateizzazioneSection.fields.add(new SectionFieldDTO(Fattura__c.AQP_Numero_Rate__c.getDescribe().getLabel(), fatt != null && fatt.AQP_Numero_Rate__c != null ? String.valueOf(fatt.AQP_Numero_Rate__c) : null));
                    }
                } 
            }
        }

        sections.add(richiestaSection);
        if (pianoRateizzazioneSection != null) {
            sections.add(pianoRateizzazioneSection);
        }
        return sections;
    }
}