/**
 * Created by A.Musto on 18/05/2023.
 */

public without sharing class AQP_WizardAnagraficaController {
    public static string nameBP { get; set; }

    @AuraEnabled
    public static Case getCaseInfo(String caseId) {
        return [SELECT Id, AccountId, Account.AQP_Tipologia_Cliente__c, vlocity_cmt__BillingAccountId__c, AQP_BillingAccount__c, ContactId, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c, AQP_Processo__c FROM Case WHERE Id = :caseId LIMIT 1];
    }

    @AuraEnabled
    public static wizardReturnWrapper getInfoForWizard(String caseId) {
        wizardReturnWrapper wrw = new wizardReturnWrapper();

        wrw.caseToRet = getCaseInfo(caseId);
        wrw.privatoIvaInUso = getPicklistValueByRecordType('Account', 'AQP_IVA_in_uso__c', 'AQP_Privato');
        wrw.noPrivatoIvaInUso = getPicklistValueByRecordType('Account', 'AQP_IVA_in_uso__c', 'AQP_Impresa');

        wrw.condominioCategoria = getPicklistValueByRecordType('Account', 'AQP_Categoria__c', 'AQP_Condominio');
        wrw.impresaCategoria = getPicklistValueByRecordType('Account', 'AQP_Categoria__c', 'AQP_Impresa');
        wrw.paCategoria = getPicklistValueByRecordType('Account', 'AQP_Categoria__c', 'AQP_PA');
        wrw.privatoCategoria = getPicklistValueByRecordType('Account', 'AQP_Categoria__c', 'AQP_Privato');

        wrw.impresaTipoRegistro = getPicklistValueByRecordType('Account', 'AQP_Tipo_Registro__c', 'AQP_Impresa');
        wrw.condominioTipoRegistro = getPicklistValueByRecordType('Account', 'AQP_Tipo_Registro__c', 'AQP_Condominio');

        wrw.formaGiuridica = getPicklistValueByRecordType('Account', 'AQP_Forma_giuridica__c', 'AQP_Impresa');

        wrw.confRecord = AQP_WizardCustomMetadata__mdt.getInstance('Record_di_configurazione');

        return wrw;
    }

    @AuraEnabled
    public static List<valuesWrapper> getPicklistValueByRecordType(String objectName, String fieldName, String recordTypeDevName) {
        String recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = :recordTypeDevName AND SobjectType = :objectName LIMIT 1].Id;

        String AQP_DevNamedCredential = 'callout:AQP_DevNamedCredential';

        Http http = new Http();

        HttpRequest req = new HttpRequest();

        req.setMethod('GET');
        req.setEndpoint(AQP_DevNamedCredential + '/services/data/v56.0/ui-api/object-info/' + objectName + '/picklist-values/' + recordTypeId + '/' + fieldName);
        req.setHeader('Content-type', 'application/json;charset=UTF-8;');

        System.debug(req);

        HttpResponse res = http.send(req);

        if (res.getStatusCode() < 200 || res.getStatusCode() > 299) {
            throw new AuraHandledException('Errore per la retrieve della picklist (' + objectName + '.' + fieldName + ') => ' + res.getBody());
        }

        System.debug('ResponseBODY => ');
        System.debug(res.getBody());

        responseWrapper rwTemp = (responseWrapper) JSON.deserialize(res.getBody(), responseWrapper.class);

        responseWrapper rw = new responseWrapper();
        List<valuesWrapper> valuesWr = new List<valuesWrapper>();
        for (valuesWrapper v : rwTemp.values) {
            if (v.label == '-Nessuno-') {
                continue;
            }
            v.value = v.value.unescapeHtml4();
            v.label = v.label.unescapeHtml4();
            valuesWr.add(v);
        }

        rw.values = valuesWr;

        System.debug('###################################################################################\nAfter PARSING\n');
        System.debug(rw);

        return rw.values;
    }

    public class wizardReturnWrapper {
        @AuraEnabled
        public Case caseToRet;
        @AuraEnabled
        public List<valuesWrapper> privatoIvaInUso;
        @AuraEnabled
        public List<valuesWrapper> noPrivatoIvaInUso;
        @AuraEnabled
        public List<valuesWrapper> impresaCategoria;
        @AuraEnabled
        public List<valuesWrapper> condominioCategoria;
        @AuraEnabled
        public List<valuesWrapper> paCategoria;
        @AuraEnabled
        public List<valuesWrapper> privatoCategoria;
        @AuraEnabled
        public List<valuesWrapper> impresaTipoRegistro;
        @AuraEnabled
        public List<valuesWrapper> condominioTipoRegistro;
        @AuraEnabled
        public List<valuesWrapper> formaGiuridica;
        @AuraEnabled
        public AQP_WizardCustomMetadata__mdt confRecord;
    }

    public class responseWrapper {
        @AuraEnabled
        public List<valuesWrapper> values;
    }

    public class valuesWrapper {
        @AuraEnabled
        public String value;
        @AuraEnabled
        public String label;
    }

    @AuraEnabled
    public static Case getInfoForWizardAttributzioniLavori(String caseId) {
        return [SELECT Id, AQP_Customer_account_Attribuzione_Lavori__c, AQP_Billing_account_Attribuzione_Lavori__c FROM Case WHERE Id = :caseId LIMIT 1];
    }

    @AuraEnabled
    public static void updateLeadInfo(String leadStr) {
        Lead l = (Lead) JSON.deserialize(leadStr, Lead.class);
        update l;
    }

    @AuraEnabled
    public static List<LeadWrapper> getLeadsList(String nameInput, String cf, String pIva) {
        nameInput = String.isBlank(nameInput) ? 'ND' : '%' + nameInput + '%';
        nameInput = nameInput.trim();
        cf = String.isBlank(cf) ? 'ND' : cf;
        pIva = String.isBlank(pIva) ? 'ND' : pIva;

        System.debug('###NameInput => ' + nameInput);

        List<Lead> lList = [SELECT Id, AQP_fullNameLead__c, AQP_countLastMonthsUpdate__c, FirstName, LastName, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c FROM Lead WHERE Name LIKE :nameInput OR AQP_Codice_Fiscale__c = :cf OR AQP_Partita_IVA__c = :pIva];
        List<LeadWrapper> lwList = new List<LeadWrapper>();

        System.debug('###lList => ' + lList);

        for (Lead l : lList) {
            LeadWrapper lw = new LeadWrapper();
            lw.label = l.AQP_fullNameLead__c;
            lw.fullName = l.AQP_fullNameLead__c;
            lw.Id = l.Id;
            lw.LastName = l.LastName;
            lw.monthsNumber = (Integer) l.AQP_countLastMonthsUpdate__c;
            lw.FirstName = l.FirstName;
            lw.fiscalCode = l.AQP_Codice_Fiscale__c;
            lw.pIva = l.AQP_Partita_IVA__c;
            lw.value = l.Id;
            lwList.add(lw);
        }

        return lwList;
    }

    public class LeadWrapper {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;
        @AuraEnabled
        public String Id;
        @AuraEnabled
        public String LastName;
        @AuraEnabled
        public String fullName;
        @AuraEnabled
        public Integer monthsNumber;
        @AuraEnabled
        public String FirstName;
        @AuraEnabled
        public String fiscalCode;
        @AuraEnabled
        public String pIva;
    }

    @AuraEnabled
    public static List<vlocity_cmt__Premises__c> getAllAddressByBP(String bpId) {
        List<Account> aList = [
                SELECT Id, vlocity_cmt__PremisesId__c, Parent.vlocity_cmt__PremisesId__c, Parent.AQP_Indirizzo_Fatturazione__City__s, Parent.AQP_Indirizzo_Residenza__CountryCode__s, Parent.AQP_Indirizzo_Fatturazione__PostalCode__s, Parent.AQP_Indirizzo_Fatturazione__StateCode__s, Parent.AQP_Indirizzo_Fatturazione__Street__s
                FROM Account
                WHERE Id = :bpId OR ParentId = :bpId
        ];

        List<String> prmIdList = new List<String>();

        Account aNoSync = new Account();
        Boolean noSync = false;
        for (Account a : aList) {
            prmIdList.add(a.vlocity_cmt__PremisesId__c);
            if (a.ParentId != null && a.Parent.vlocity_cmt__PremisesId__c == null) {
                noSync = true;
                aNoSync = a;
            }
        }

        List<vlocity_cmt__Premises__c> prmList = [SELECT Id, AQP_Indirizzo__c, vlocity_cmt__PremisesIdentifier__c FROM vlocity_cmt__Premises__c WHERE Id IN :prmIdList];

        if (noSync) {
            vlocity_cmt__Premises__c fattAddress = new vlocity_cmt__Premises__c();
            fattAddress.vlocity_cmt__City__c = aNoSync.Parent.AQP_Indirizzo_Fatturazione__City__s;
            fattAddress.vlocity_cmt__StreetAddress__c = aNoSync.Parent.AQP_Indirizzo_Fatturazione__Street__s;
            fattAddress.vlocity_cmt__Country__c = aNoSync.Parent.AQP_Indirizzo_Residenza__CountryCode__s;
            fattAddress.vlocity_cmt__PostalCode__c = aNoSync.Parent.AQP_Indirizzo_Fatturazione__PostalCode__s;
            fattAddress.vlocity_cmt__State__c = aNoSync.Parent.AQP_Indirizzo_Fatturazione__StateCode__s;
            fattAddress.AQP_Frazione__c = aNoSync.Parent.AQP_Indirizzo_Fatturazione__City__s;
            fattAddress.vlocity_cmt__PremisesIdentifier__c = 'TBD';
            prmList.add(fattAddress);
        }

        return prmList;
    }

    //[START MOD 22/11/2023] @Author:do.migliaccio@almaviva.it @Description:
    @AuraEnabled
    public static List<BPWrapper> getBPWrapper(String accountFromFlow, string caseId) {
        //Metodo utilizzato nel ramo di Ricerca per ottenere/mostrare le info mergate da mostrare nella tabella finale per la selezione
        List<BPWrapper> listWrapperReturn = new List<BPWrapper>();

        //L'account dal flow ci arriva in formato json, in particolare in array. Perchè dal flow passiamo la collection per semplicità
        //Quindi togliamo la prima [ e l'ultima ] dalla stringa
        String accountTemp = accountFromFlow.removeStart('[');
        String singleBPToDeserialize = accountTemp.removeEnd(']');
        Account accountBP = (Account) JSON.deserialize(singleBPToDeserialize, Account.class);

        //Nella lista da mostrare ci andranno sia i CA associati al BP senza contratto che quelli col contratto.
        //1- Troviamo i Contratti associati al BP selezionato da cui poi andiamo a ricavare anche le info sul CA, SP ecc
        List<Contract> contractList = new List<Contract>();
        List<Case> cases = [SELECT AQP_Processo__c FROM case WHERE id = :caseId];
        string rt = '';
        if (cases.size() > 0) {
            rt = cases[0].AQP_Processo__c;
        }
        if (skipContractCessati.indexOf(rt) >= 0) {
            contractList = [
                    SELECT Id, AQP_Numero_Contratto__c, AQP_Stato_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name,Status
                    FROM Contract
                    WHERE AQP_CustomerAccount__c = :accountBP.Id AND AQP_Stato_Contratto__c != '05'
            ];
        } else {
            contractList = [
                    SELECT Id, AQP_Numero_Contratto__c, AccountId, AQP_Stato_Contratto__c, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__c, AQP_Asset__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c,Status
                    FROM Contract
                    WHERE AQP_CustomerAccount__c = :accountBP.Id
            ]; //La query dovrebbe ritornare un singolo risultato;
        }

        Set<Id> caAssociatiAContratto = new Set<Id>();
        if (!contractList.isEmpty()) {
            //system.debug('Contratti: '+contractList);
            Set<Id> spIdsSet = new Set<Id>();
            //Solo alla fine farò la costruzione del wrapper
            for (Contract c : contractList) {
                spIdsSet.add(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
                caAssociatiAContratto.add(c.AccountId);
            }

            Map<Id, List<String>> mapSpIdListaContatori = new Map<Id, List<String>>();
            List<vlocity_cmt__InventoryItem__c> listaContatoriDB = new List<vlocity_cmt__InventoryItem__c>();
            listaContatoriDB = [SELECT vlocity_cmt__SerialNumber__c, vlocity_cmt__ServicePointId__c FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__ServicePointId__c IN :spIdsSet AND RecordTypeId = :AQP_Constants.CONTATORE_RT];
            if (!listaContatoriDB.isEmpty()) {
                for (vlocity_cmt__InventoryItem__c meter : listaContatoriDB) {
                    string spId = meter.vlocity_cmt__ServicePointId__c;
                    if (mapSpIdListaContatori.containsKey(spId)) {
                        mapSpIdListaContatori.get(spId).add(meter.vlocity_cmt__SerialNumber__c);
                    } else {
                        List<String> matricoleList = new List<String>();
                        matricoleList.add(meter.vlocity_cmt__SerialNumber__c);
                        mapSpIdListaContatori.put(spId, matricoleList);
                    }
                }
            }
            //Quindi arrivo qui che avrò una mappa dove ad un SP è associata una lista di Matricole Contatori con RT Contatore
            //mapSpIdListaContatori : <SpId> : [Matr1, Matr2]
            //Ora posso creare le righe del searchBP
            for (Contract c : contractList) {
                BPWrapper bp = new BPWrapper();
                //Valori che mostriamo a video nella tabella dei risultati - Start
                bp.CodiceBP = accountBP.AQP_Business_Partner__c;
                bp.NomeBP = accountBP.Name;
                bp.CodiceFiscale = accountBP.AQP_Codice_Fiscale__c;
                bp.PartitaIva = accountBP.AQP_Partita_IVA__c;
                bp.CodiceCA = c.Account.AQP_Conto_Contrattuale__c;
                bp.NumeroContratto = c.AQP_Numero_Contratto__c;
                bp.statoContratto = c.Status;
                bp.Indirizzo = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name;
                //bp.MatricolaContatoreEsercizio = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c; //OLD
                bp.TipologiaServizio = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c;
                bp.TipologiaUso = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c;
                //Valori che mostriamo a video nella tabella dei risultati - End
                //Id che andrebbero a popolare il case in caso di selezione anagrafica, quindi li passiamo al flow - Start
                bp.ContractId = c.Id;
                bp.BusinessPartnerId = c.AQP_CustomerAccount__c;
                bp.BillingAccountId = c.AccountId;
                //Id che andrebbero a popolare il case in caso di selezione anagrafica, quindi li passiamo al flow - End
                //Usato nel momento di CreaReferente - Start
                bp.BPAccountRecordTypeId = accountBP.RecordTypeId;
                //Usato nel momento di CreaReferente - End
                //Popolo matricola contatore
                if (mapSpIdListaContatori.containsKey(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c)) {
                    List<String> listaMatricole = new List<String>();
                    listaMatricole = mapSpIdListaContatori.get(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
                    for (String s : listaMatricole) {
                        BPWrapper bpConMatricola = bp;
                        bpConMatricola.MatricolaContatoreEsercizio = s;
                        listWrapperReturn.add(bpConMatricola);
                    }
                } else {
                    //Se non contiene l'SP (cosa improbabile) comunque ti inserisco la riga
                    listWrapperReturn.add(bp);
                }
            }
        }

        //2- CA associati al BP selezionato che non hanno il contratto. Per fare questa query sfruttiamo, per escludere, i CA trovati nella prima query altrimenti potrei ritrovarmeli nella lista dato
        //che sto partendo dall'account e non dal contratto.
        List<Account> caSenzaContratto = new List<Account>();
        caSenzaContratto = [SELECT AQP_Business_Partner__c, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, AQP_Conto_Contrattuale__c FROM Account WHERE ParentId = :accountBP.Id AND RecordTypeId = :AQP_Constants.billingAccountRecordTypeId AND Id NOT IN :caAssociatiAContratto];
        if (!caSenzaContratto.isEmpty()) {
            system.debug('caSenzaContratto: ' + caSenzaContratto);
            for (Account a : caSenzaContratto) {
                //In questo caso si riesce a fare il merge soltanto dei dati tra BP e CA. Le altre info dipendono dal contratto.
                BPWrapper bp = new BPWrapper();
                bp.CodiceBP = accountBP.AQP_Business_Partner__c;
                bp.NomeBP = accountBP.Name;
                bp.CodiceFiscale = accountBP.AQP_Codice_Fiscale__c;
                bp.PartitaIva = a.AQP_Partita_IVA__c;
                bp.CodiceCA = a.AQP_Conto_Contrattuale__c;
                bp.BusinessPartnerId = accountBP.Id;
                bp.BillingAccountId = a.Id;
                bp.BPAccountRecordTypeId = accountBP.RecordTypeId;
                listWrapperReturn.add(bp);
            }
        }

        if (listWrapperReturn.size() == 0) {
            BPWrapper bp = new BPWrapper();
            bp.CodiceBP = accountBP.AQP_Business_Partner__c;
            bp.CodiceFiscale = accountBP.AQP_Codice_Fiscale__c;
            bp.BusinessPartnerId = accountBP.Id;
            bp.BPAccountRecordTypeId = accountBP.RecordTypeId;
            listWrapperReturn.add(bp);
        }

        return listWrapperReturn;
    }

    public class BPWrapper {
        @AuraEnabled
        public String CodiceBP;
        @AuraEnabled
        public String NomeBP;
        @AuraEnabled
        public String CodiceFiscale;
        @AuraEnabled
        public String PartitaIva;
        @AuraEnabled
        public String CodiceCA;
        @AuraEnabled
        public String NumeroContratto;
        @AuraEnabled
        public String Indirizzo;
        @AuraEnabled
        public String MatricolaContatoreEsercizio;
        @AuraEnabled
        public String statoContratto;
        @AuraEnabled
        public String TipologiaServizio;
        @AuraEnabled
        public String TipologiaUso;
        //Questi li usiamo per popolare le lookup del case - Start
        @AuraEnabled
        public String ContractId;
        @AuraEnabled
        public String BusinessPartnerId;
        @AuraEnabled
        public String BillingAccountId;
        //Questi li usiamo per popolare le lookup del case - End
        //Usato nel momento di CreaReferente - Start
        @AuraEnabled
        public String BPAccountRecordTypeId;
        //Usato nel momento di CreaReferente - End
    }

    public class ContrattoWrapper {
        @AuraEnabled
        public String CodiceBP;
        @AuraEnabled
        public String CodiceFiscale; //penso del BP
        @AuraEnabled
        public String PartitaIVA; //sempre BP penso
        @AuraEnabled
        public String CodiceCA;
        @AuraEnabled
        public String NumeroContratto;
        /*@AuraEnabled public String Comune;              //dove?*/
        @AuraEnabled
        public String IndirizzoFornitura;
        @AuraEnabled
        public String MatricolaContatoreEsercizio;
        @AuraEnabled
        public String TipologiaServizio;
        @AuraEnabled
        public String TipologiaUso;
        //Per popolare le variabili di output che aggiorneranno il case - start
        @AuraEnabled
        public String AccountBPId;
        @AuraEnabled
        public String AccountCAId;
        @AuraEnabled
        public String ContractId;
        //Per popolare le variabili di output che aggiorneranno il case - start
    }

    public static List<String> skipContractCessati = new List<String>{ 'InnovazionePreventivo', 'InnovazioneSenzaPreventivo', 'InnovazioneVoltura', 'Voltura', 'RecessoServizio', 'RecessoUfficio', 'Manutenzione Impianti e Tronchi', 'Singolarizzazione' };

    @AuraEnabled
    public static List<ContrattoWrapper> getContracts(String codiceContratto, String matricolaContatore, String caseId) {
        codiceContratto = (String.isBlank(codiceContratto)) ? 'N/A' : codiceContratto;
        matricolaContatore = (String.isBlank(matricolaContatore)) ? 'N/A' : matricolaContatore;
        List<ContrattoWrapper> wrapperListToReturn = new List<ContrattoWrapper>();
        try {
            List<Case> cases = [SELECT AQP_Processo__c, AQP_Tassonomia__c FROM case WHERE id = :caseId];
            if (codiceContratto != 'N/A') {
                List<Contract> contractList = new List<Contract>();
                string rt = '';
                if (cases.size() > 0) {
                    rt = cases[0].AQP_Processo__c;
                }
                if (UserInfo.getUserType() == 'PowerPartner') {
                    User u = [SELECT AccountId FROM User WHERE id = :UserInfo.getUserId()];
                    List<vlocity_cmt__Application__c> appComuni = [SELECT id, AQP_Tassonomia__c, AQP_Uso_Servizio__c FROM vlocity_cmt__Application__c WHERE vlocity_cmt__AccountId__c = :u.AccountId AND AQP_Tassonomia__c = :cases[0].AQP_Tassonomia__c];
                    if (appComuni.size() > 0) {
                        List<String> listaUsi = appComuni[0].AQP_Uso_Servizio__c.split(';');
                        if (skipContractCessati.indexOf(rt) >= 0) {
                            contractList = [
                                    SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                                    FROM Contract
                                    WHERE AQP_Numero_Contratto__c = :codiceContratto AND AQP_Stato_Contratto__c != '05' AND AQP_Uso_Servizio__c IN :listaUsi
                            ];
                        } else {
                            contractList = [
                                    SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                                    FROM Contract
                                    WHERE AQP_Numero_Contratto__c = :codiceContratto AND AQP_Uso_Servizio__c IN :listaUsi
                            ]; //La query dovrebbe ritornare un singolo risultato;
                        }
                    }
                } else {
                    if (skipContractCessati.indexOf(rt) >= 0) {
                        contractList = [
                                SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                                FROM Contract
                                WHERE AQP_Numero_Contratto__c = :codiceContratto AND AQP_Stato_Contratto__c != '05'
                        ];
                    } else {
                        contractList = [
                                SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                                FROM Contract
                                WHERE AQP_Numero_Contratto__c = :codiceContratto
                        ]; //La query dovrebbe ritornare un singolo risultato;
                    }
                }

                if (!contractList.isEmpty()) {
                    Set<Id> spIdsSet = new Set<Id>();
                    for (Contract c : contractList) {
                        spIdsSet.add(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
                    }

                    //Nel caso abbiamo matricola contatore, facciamo la query puntuale.
                    List<vlocity_cmt__InventoryItem__c> listaContatori = new List<vlocity_cmt__InventoryItem__c>();
                    if (matricolaContatore != 'N/A') {
                        listaContatori = [SELECT vlocity_cmt__SerialNumber__c, vlocity_cmt__ServicePointId__c FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__ServicePointId__c IN :spIdsSet AND RecordTypeId = :AQP_Constants.CONTATORE_RT AND vlocity_cmt__SerialNumber__c = :matricolaContatore];
                    } else {
                        //Mi aspetto che il valore sia unico.
                        listaContatori = [SELECT vlocity_cmt__SerialNumber__c, vlocity_cmt__ServicePointId__c FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__ServicePointId__c IN :spIdsSet AND RecordTypeId = :AQP_Constants.CONTATORE_RT];
                    }

                    Map<Id, List<String>> mapSpIdListaContatori = new Map<Id, List<String>>();
                    if (!listaContatori.isEmpty()) {
                        for (vlocity_cmt__InventoryItem__c meter : listaContatori) {
                            string spId = meter.vlocity_cmt__ServicePointId__c;
                            if (mapSpIdListaContatori.containsKey(spId)) {
                                mapSpIdListaContatori.get(spId).add(meter.vlocity_cmt__SerialNumber__c);
                            } else {
                                List<String> matricoleList = new List<String>();
                                matricoleList.add(meter.vlocity_cmt__SerialNumber__c);
                                mapSpIdListaContatori.put(spId, matricoleList);
                            }
                        }
                    }

                    for (Contract c : contractList) {
                        ContrattoWrapper cw = new ContrattoWrapper();
                        //Contact c = new Contact();
                        cw.AccountBPId = c.AQP_CustomerAccount__c;
                        cw.ContractId = c.Id;
                        cw.AccountCAId = c.AccountId;
                        cw.CodiceBP = c.AQP_CustomerAccount__r.AQP_Business_Partner__c;
                        cw.CodiceFiscale = c.AQP_CustomerAccount__r.AQP_Codice_Fiscale__c;
                        cw.PartitaIVA = c.AQP_CustomerAccount__r.AQP_Partita_IVA__c;
                        cw.CodiceCA = c.Account.AQP_Conto_Contrattuale__c;
                        cw.NumeroContratto = c.AQP_Numero_Contratto__c;
                        /*cw.Comune = 'BHO';      //vlocity_cmt__PremisesId__r.vlocity_cmt__City__c*/
                        cw.IndirizzoFornitura = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name;
                        /*cw.MatricolaContatoreEsercizio = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c;*/
                        cw.TipologiaServizio = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c;
                        cw.TipologiaUso = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c;

                        if (mapSpIdListaContatori.containsKey(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c)) {
                            List<String> listaMatricole = new List<String>();
                            listaMatricole = mapSpIdListaContatori.get(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
                            for (String s : listaMatricole) {
                                ContrattoWrapper contrattoConMatricola = cw;
                                contrattoConMatricola.MatricolaContatoreEsercizio = s;
                                wrapperListToReturn.add(contrattoConMatricola);
                            }
                        } else {
                            //Se non contiene l'SP (cosa improbabile) comunque ti inserisco la riga
                            wrapperListToReturn.add(cw);
                        }
                    }
                }
            } //CodiceContratto e matricola si o no
            if (codiceContratto == 'N/A' && matricolaContatore != 'N/A') {
                //Cambia il punto di partenza del giro.
                List<vlocity_cmt__InventoryItem__c> listaContatori = new List<vlocity_cmt__InventoryItem__c>();
                listaContatori = [SELECT vlocity_cmt__SerialNumber__c, vlocity_cmt__ServicePointId__c FROM vlocity_cmt__InventoryItem__c WHERE RecordTypeId = :AQP_Constants.CONTATORE_RT AND vlocity_cmt__SerialNumber__c = :matricolaContatore];

                if (!listaContatori.isEmpty()) {
                    Set<Id> spIdsSet = new Set<Id>();
                    for (vlocity_cmt__InventoryItem__c m : listaContatori) {
                        spIdsSet.add(m.vlocity_cmt__ServicePointId__c);
                    }

                    List<Contract> contractList = new List<Contract>();

                    if (UserInfo.getUserType() == 'PowerPartner') {
                        User u = [SELECT AccountId FROM User WHERE id = :UserInfo.getUserId()];
                        List<vlocity_cmt__Application__c> appComuni = [SELECT id, AQP_Tassonomia__c, AQP_Uso_Servizio__c FROM vlocity_cmt__Application__c WHERE vlocity_cmt__AccountId__c = :u.AccountId AND AQP_Tassonomia__c = :cases[0].AQP_Tassonomia__c];
                        if (appComuni.size() > 0) {
                            List<String> listaUsi = appComuni[0].AQP_Uso_Servizio__c.split(';');
                            contractList = [
                                    SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                                    FROM Contract
                                    WHERE AQP_Asset__r.vlocity_cmt__ServicePointId__c IN :spIdsSet AND AQP_Uso_Servizio__c IN :listaUsi
                            ];
                        }
                    } else {
                        contractList = [
                                SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                                FROM Contract
                                WHERE AQP_Asset__r.vlocity_cmt__ServicePointId__c IN :spIdsSet
                        ]; //La query dovrebbe ritornare un singolo risultato;
                    }

                    Map<Id, List<Contract>> mapSpIdListaContratti = new Map<Id, List<Contract>>();
                    if (!contractList.isEmpty()) {
                        for (Contract c : contractList) {
                            string spId = c.AQP_Asset__r.vlocity_cmt__ServicePointId__c;
                            if (mapSpIdListaContratti.containsKey(spId)) {
                                mapSpIdListaContratti.get(spId).add(c);
                            } else {
                                List<Contract> contractListForMap = new List<Contract>();
                                contractListForMap.add(c);
                                mapSpIdListaContratti.put(spId, contractListForMap);
                            }
                        }
                    }

                    for (vlocity_cmt__InventoryItem__c m : listaContatori) {
                        ContrattoWrapper cwm = new ContrattoWrapper();
                        cwm.MatricolaContatoreEsercizio = m.vlocity_cmt__SerialNumber__c;
                        if (mapSpIdListaContratti.containsKey(m.vlocity_cmt__ServicePointId__c)) {
                            List<Contract> listaContrattiFromMap = new List<Contract>();
                            listaContrattiFromMap = mapSpIdListaContratti.get(m.vlocity_cmt__ServicePointId__c);
                            for (Contract c : listaContrattiFromMap) {
                                ContrattoWrapper cw = cwm;
                                cw.AccountBPId = c.AQP_CustomerAccount__c;
                                cw.ContractId = c.Id;
                                cw.AccountCAId = c.AccountId;
                                cw.CodiceBP = c.AQP_CustomerAccount__r.AQP_Business_Partner__c;
                                cw.CodiceFiscale = c.AQP_CustomerAccount__r.AQP_Codice_Fiscale__c;
                                cw.PartitaIVA = c.AQP_CustomerAccount__r.AQP_Partita_IVA__c;
                                cw.CodiceCA = c.Account.AQP_Conto_Contrattuale__c;
                                cw.NumeroContratto = c.AQP_Numero_Contratto__c;
                                cw.IndirizzoFornitura = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name;
                                cw.TipologiaServizio = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c;
                                cw.TipologiaUso = c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c;
                                wrapperListToReturn.add(cw);
                            }
                        } else {
                            //Torna la riga solo con la matricola... improbabile.
                            wrapperListToReturn.add(cwm);
                        }
                    }
                }
            } //Solo matricola
        } catch (Exception e) {
            system.debug('Exception Wizard GetContracts: ' + e.getMessage());
        }
        return wrapperListToReturn;
    }
    //Metodo per passare semplicemente da AccountContactRelation
    //@InvocableMethod(Label='getActiveContactsOfBP')
    @AuraEnabled
    public static List<ContactWrapper> getActiveContactsOfBP(String bpIdFromFlow, String bpCFFromFlow, Integer limitSize, Integer offset) {
        //Dal flow popoliamo questa lista con UN solo valore: l'accountId del BP selezionato nella ricerca.
        //Se è andato tutto bene deve essere lo stesso del metodo getBpWrapper

        /*system.debug('lista: '+listBpIdFromFlow);
         System.debug('idBP: '+bpIdFromFlow);*/
        System.debug('getActiveContactsOfBP --> [bpIdFromFlow]: ' + bpIdFromFlow + ' [bpCFFromFlow]: ' + bpCFFromFlow);
        List<AccountContactRelation> acRelationList = new List<AccountContactRelation>();
        if (bpIdFromFlow != '' && bpCFFromFlow == null) {
            //Qui ci arrivo alla semplice ricerca del contatto
            acRelationList = [
                    SELECT Id, ContactId, Contact.FirstName, Contact.LastName, Contact.MiddleName, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Luogo_di_nascita__c, Contact.AQP_Data_di_nascita__c, Contact.Email, Contact.MobilePhone, AQP_As__c, Contact.AQP_EmailVerificata__c, Contact.AQP_NumberoMobileVerificato__c
                    FROM AccountContactRelation
                    WHERE AccountId = :bpIdFromFlow AND IsActive = TRUE
                    /*ORDER BY CreatedDate
                LIMIT :limitSize
                OFFSET :offset*/
            ];
        } else if (bpIdFromFlow == null && bpCFFromFlow != '') {
            //Qui ci arrivo dopo aver cliccato 'cerca referente' ed ho appena insertio un CF. Se da quel Cf trovo contatti allora devo passare poi alla modifica del referente
            acRelationList = [
                    SELECT Id, ContactId, Contact.FirstName, Contact.LastName, Contact.MiddleName, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Luogo_di_nascita__c, Contact.AQP_Data_di_nascita__c, Contact.Email, Contact.MobilePhone, AQP_As__c, Contact.AQP_EmailVerificata__c, Contact.AQP_NumberoMobileVerificato__c
                    FROM AccountContactRelation
                    WHERE Contact.AQP_Codice_Fiscale__c = :bpCFFromFlow AND IsActive = TRUE
                    /*ORDER BY CreatedDate
                LIMIT :limitSize
                OFFSET :offset*/
            ];
        }
        //List<List<Contact>> contactCollectionToReturn = new List<List<Contact>>();

        //List<Contact> contactListToPopulate = new List<Contact>();
        List<ContactWrapper> contactWrapperListToReturn = new List<ContactWrapper>();
        if (!acRelationList.isEmpty()) {
            for (AccountContactRelation acr : acRelationList) {
                ContactWrapper cw = new ContactWrapper();
                //Contact c = new Contact();
                cw.ContactId = acr.ContactId;
                cw.ACRelationshipId = acr.Id;
                cw.FirstName = acr.Contact.FirstName;
                cw.LastName = acr.Contact.LastName;
                cw.MiddleName = acr.Contact.MiddleName;
                cw.CodiceFiscale = acr.Contact.AQP_Codice_Fiscale__c;
                cw.LuogoDiNascita = acr.Contact.AQP_Luogo_di_nascita__c;
                cw.DataDiNascita = acr.Contact.AQP_Data_di_nascita__c;
                cw.Email = acr.Contact.Email;
                cw.MobilePhone = acr.Contact.MobilePhone;
                cw.QualitaDi = acr.AQP_As__c;
                cw.IsEmailVerified = acr.Contact.AQP_EmailVerificata__c;
                cw.IsMobilePhoneVerified = acr.Contact.AQP_NumberoMobileVerificato__c;
                contactWrapperListToReturn.add(cw);
                //contactListTcoPopulate.add(c);
            }
        }
        //contactCollectionToReturn.add(contactListToPopulate);

        return contactWrapperListToReturn;
    }

    public class ContactWrapper {
        @AuraEnabled
        public String FirstName;
        @AuraEnabled
        public String LastName;
        @AuraEnabled
        public String MiddleName;
        @AuraEnabled
        public String CodiceFiscale;
        @AuraEnabled
        public String LuogoDiNascita;
        @AuraEnabled
        public Date DataDiNascita;
        @AuraEnabled
        public String Email;
        @AuraEnabled
        public String MobilePhone;
        @AuraEnabled
        public String QualitaDi;
        @AuraEnabled
        public String Sesso;
        @AuraEnabled
        public String ProvinciaNascita;
        //Questi li usiamo per popolare le lookup del case - Start
        @AuraEnabled
        public String ContactId;
        @AuraEnabled
        public String ACRelationshipId;
        @AuraEnabled
        public String AccountBPId; //Settato solo in caso in cui devo creare un ACR attiva
        //Questi li usiamo per popolare le lookup del case - End
        //Campi dell'otp oltre a email e phone - Start
        @AuraEnabled
        public Boolean IsEmailVerified;
        @AuraEnabled
        public Boolean IsMobilePhoneVerified;
        //Campi dell'otp oltre a email e phone - Start
    }

    @AuraEnabled
    public static List<String> getPicklistValueACRelQualitaDi() {
        List<String> pickListValuesList = new List<String>();
        Schema.DescribeFieldResult fieldResult = AccountContactRelation.AQP_As__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry pickListVal : ple) {
            pickListValuesList.add(pickListVal.getLabel());
        }
        return pickListValuesList;
    }

    @AuraEnabled
    public static List<String> getSobjectPicklistValues(String sobjectName, String fieldApiName) {
        List<String> pickListValuesList = new List<String>();

        if (sobjectName.equalsIgnoreCase('Account')) {
            if (fieldApiName.equalsIgnoreCase('AQP_Tipo_Registro__c')) {
                Schema.DescribeFieldResult fieldResult = Account.AQP_Tipo_Registro__c.getDescribe();
                List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                for (Schema.PicklistEntry pickListVal : ple) {
                    pickListValuesList.add(pickListVal.getLabel());
                }
            } else if (fieldApiName.equalsIgnoreCase('AQP_Forma_giuridica__c')) {
                Schema.DescribeFieldResult fieldResult = Account.AQP_Forma_giuridica__c.getDescribe();
                List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                for (Schema.PicklistEntry pickListVal : ple) {
                    pickListValuesList.add(pickListVal.getLabel());
                }
            }
        } else if (sobjectName.equalsIgnoreCase('AccountContactRelation')) {
            if (fieldApiName.equalsIgnoreCase('AQP_As__c')) {
                Schema.DescribeFieldResult fieldResult = AccountContactRelation.AQP_As__c.getDescribe();
                List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                for (Schema.PicklistEntry pickListVal : ple) {
                    pickListValuesList.add(pickListVal.getLabel());
                }
            }
        }

        return pickListValuesList;
    }

    @AuraEnabled
    public static String updateContactWrapper(String jsonWrapper) {
        //Aggiorna il contatto e AccountContactRelation
        //Oppure, se si arriva dal ramo Crea Contatto -> Contatto trovato tramite CF => Creare nuovo ACR con gli Id diversi
        String esitoUpdate;

        /*system.debug('jsonPt1: '+jsonPt1);
         system.debug('jsonPt2: '+jsonPt2);*/
        ContactWrapper cwParteUno = (ContactWrapper) Json.deserialize(jsonWrapper, ContactWrapper.class);
        //ContactWrapper cwParteDue = (ContactWrapper) Json.deserialize(jsonPt2,ContactWrapper.class);

        AccountContactRelation acr = new AccountContactRelation();
        if (cwParteUno.ACRelationshipId == null || cwParteUno.ACRelationshipId == '') {
            //Creiamo ACRelationship
            acr.ContactId = cwParteUno.ContactId;
            acr.AQP_As__c = cwParteUno.QualitaDi;
            acr.AccountId = cwParteUno.AccountBPId;
            acr.IsActive = true;
        } else {
            //Aggiorniamo Account Contact Relation
            acr.Id = cwParteUno.ACRelationshipId;
            acr.AQP_As__c = cwParteUno.QualitaDi;
        }

        //Aggiorniamo Account Contact Relation
        Contact c = new Contact();
        c.Id = cwParteUno.ContactId;
        //c.FirstName = cwParteUno.FirstName;
        //c.LastName = cwParteUno.LastName;
        //c.MiddleName = cwParteUno.MiddleName;
        //c.AQP_Luogo_di_nascita__c = cwParteUno.LuogoDiNascita;

        //Da parte 2 la sezione dell'Otp
        c.Email = cwParteUno.Email;
        c.MobilePhone = cwParteUno.MobilePhone;
        c.AQP_EmailVerificata__c = cwParteUno.IsEmailVerified;
        c.AQP_NumberoMobileVerificato__c = cwParteUno.IsMobilePhoneVerified;

        /* START MOD 18/03/2024 Author:a.musto@almaviva.it BG-001047*/
        /*try{
            system.debug('Contatto to update: '+c);
            system.debug('ACR to insert/update: '+acr);
            update c;
            upsert acr;
            esitoUpdate = 'True';
        }catch(Exception e){
            System.debug('AQP_WizardAnagraficaController.updateContactWrapper Exception: '+ e.getMessage());
            esitoUpdate = e.getMessage();
        }*/

        try {
            system.debug('Contatto to update: ' + c);
            update c;
        } catch (Exception e) {
            System.debug('AQP_WizardAnagraficaController.updateContactWrapper Exception: ' + e.getMessage());
            esitoUpdate = e.getMessage();
            return esitoUpdate;
        }

        try {
            system.debug('Contatto to update: ' + c);
            upsert acr;
            esitoUpdate = 'True';
        } catch (Exception e) {
            System.debug('AQP_WizardAnagraficaController.updateContactWrapper Exception: ' + e.getMessage());
            if (e.getMessage().contains('; first error: DUPLICATE_VALUE,')) {
                esitoUpdate = 'DUPLICATE_VALUE_ERROR';
            } else {
                esitoUpdate = e.getMessage();
            }
            return esitoUpdate;
        }
        /* END MOD 18/03/2024 Author:a.musto@almaviva.it BG-001047*/
        return esitoUpdate;
    }

    @AuraEnabled
    public static Boolean isBPAccountPrivato(String bpAccountRecordTypeId) {
        return (bpAccountRecordTypeId == AQP_Constants.privatoAccountRecordTypeId) ? true : false;
    }

    @AuraEnabled
    public static String isBPAccountPrivatoById(String recordId) {
        try {
            Account bp = [SELECT RecordTypeId, AQP_Codice_Fiscale__c FROM Account WHERE Id = :recordId LIMIT 1];
            return (bp.RecordTypeId == AQP_Constants.privatoAccountRecordTypeId) ? bp.AQP_Codice_Fiscale__c : '';
        } catch (Exception e) {
            System.debug('Errore durante il recupero del recordTypeId: ' + e.getMessage());
            return '';
        }
    }

    @AuraEnabled
    public static List<String> insertWrapper(String jsonWrapper) {
        //Creo il contatto e AccountContactRelation
        //Oppure, se si arriva dal ramo Crea Contatto -> Contatto trovato tramite CF => Creare nuovo ACR con gli Id diversi
        List<String> esitoInsert = new List<String>();
        system.debug('jsonWrappers: ' + jsonWrapper);

        ContactWrapper cw = (ContactWrapper) Json.deserialize(jsonWrapper, ContactWrapper.class);
        //Creiamo Contact
        Contact c = new Contact();
        c.FirstName = cw.FirstName;
        c.LastName = cw.LastName;
        c.MiddleName = cw.MiddleName;
        c.AQP_Codice_Fiscale__c = cw.CodiceFiscale;
        c.Email = cw.Email;
        c.AQP_EmailVerificata__c = cw.IsEmailVerified;
        c.AQP_NumberoMobileVerificato__c = cw.IsMobilePhoneVerified;
        c.MobilePhone = cw.MobilePhone;
        c.AccountId = cw.AccountBPId;
        c.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('AQP_Contact').getRecordTypeId();
        c.AQP_Luogo_di_nascita__c = cw.LuogoDiNascita;
        c.AQP_Data_di_nascita__c = cw.DataDiNascita;
        c.AQP_Sesso__c = cw.Sesso;
        c.AQP_Provincia_di_nascita__c = cw.ProvinciaNascita;

        /*//Parte restante del Contact la ricaviamo dal CF - Start -- TODO : Spostare a FE
        Map<String,String> mapCalcoliDalCF = new Map<String, String>();
        mapCalcoliDalCF =decodeFiscalCode(cw.CodiceFiscale);
        String dataDiNascitaString = mapCalcoliDalCF.get('dataNascita');      //Dovrebbe ritornare un YYYYY-MM-DD
        Integer year = Integer.valueOf(dataDiNascitaString.split('-')[0]);
        Integer month = Integer.valueOf(dataDiNascitaString.split('-')[1]);
        Integer day = Integer.valueOf(dataDiNascitaString.split('-')[2]);
        //Parte restante del Contact la ricaviamo dal CF - End
        c.AQP_Luogo_di_nascita__c = mapCalcoliDalCF.get('comune');
        c.AQP_Data_di_nascita__c = Date.newInstance(year,month,day);
        c.AQP_Sesso__c = mapCalcoliDalCF.get('sesso');*/

        try {
            system.debug('Contatto to Insert: ' + c);
            insert c;
            if (cw.QualitaDi != 'Titolare del contratto domestico' && cw.QualitaDi != '' && cw.QualitaDi != null) {
                AccountContactRelation acrToUpdate = new AccountContactRelation();
                acrToUpdate = [SELECT Id, AQP_As__c FROM AccountContactRelation WHERE ContactId = :c.Id AND AccountId = :c.AccountId LIMIT 1][0];
                //system.debug('acrToUpdate: '+acrToUpdate);
                acrToUpdate.AQP_As__c = cw.QualitaDi;
                update acrToUpdate;
            }
            esitoInsert.add(c.Id);
        } catch (Exception e) {
            System.debug('AQP_WizardAnagraficaController.updateContactWrapper Exception: ' + e.getMessage());
            System.debug('TEST' + e.getCause());
            String errorMessage = 'Errore: ' + e.getMessage();
            esitoInsert.add(errorMessage);
        }
        return esitoInsert;
    }

    @AuraEnabled
    public static ContactWrapper getAccountBPPrivatoWrapper(String selectedBpId, String fiscalCode) {
        //Usiamo questo metodo quando la ricerca per CF non fornisce risultati e quindi dobbiamo creare un nuovo referente
        //In più abbiamo selezionato un BP di tipo privato. Quindi il form di creazione deve essere prevalorizzato con i dati sul BP
        //Per questo il valore di ritorno è un ContactWrapper
        ContactWrapper cwReturn = new ContactWrapper();
        List<Account> bpList = new List<Account>();
        if (selectedBpId != null) {
            bpList = [SELECT Id, AQP_Nome__c, AQP_Cognome__c, AQP_Codice_Fiscale__c, AQP_Luogo_di_nascita__c, AQP_Data_di_nascita__c, AQP_Cellulare__c, AQP_Email__c FROM Account WHERE Id = :selectedBpId AND RecordTypeId = :AQP_Constants.privatoAccountRecordTypeId];
        } else {
            bpList = [SELECT Id, AQP_Nome__c, AQP_Cognome__c, AQP_Codice_Fiscale__c, AQP_Luogo_di_nascita__c, AQP_Data_di_nascita__c, AQP_Cellulare__c, AQP_Email__c FROM Account WHERE AQP_Codice_Fiscale__c = :fiscalCode AND RecordTypeId = :AQP_Constants.privatoAccountRecordTypeId];
        }

        if (!bpList.isEmpty()) {
            Account bp = bpList.get(0);
            cwReturn.FirstName = bp.AQP_Nome__c;
            cwReturn.LastName = bp.AQP_Cognome__c;
            cwReturn.CodiceFiscale = bp.AQP_Codice_Fiscale__c;
            cwReturn.LuogoDiNascita = bp.AQP_Luogo_di_nascita__c;
            cwReturn.DataDiNascita = bp.AQP_Data_di_nascita__c;
            cwReturn.MobilePhone = bp.AQP_Cellulare__c;
            cwReturn.Email = bp.AQP_Email__c;
        } else {
            return null;
        }

        return cwReturn;
    }

    @AuraEnabled
    public static String checkConguenzaCF(String nome, String cognome, String cf) {
        String esitoCheck = 'Esiste un incongruenza tra i seguenti dati: Nome, Cognome, Codice Fiscale';
        try {
            List<Account> acc = [SELECT id FROM Account WHERE AQP_Codice_Fiscale__c = :cF];
            if (acc.size() > 0) {
                return 'Esiste già un\'Account con il seguente codice fiscale. Procedere con la ricerca per CF.';
            }
            String cfValid = AQP_Codice_Fiscale_check.CheckFiscalCode(cf, nome, cognome);
            if (cfValid == 'OK') {
                if (nome != null && nome != '' && cognome != null && cognome != '') {
                    String primaParteCF = AQP_Codice_Fiscale_check.calcNomeCognomeCF(nome, cognome);
                    if (cf.startsWithIgnoreCase(primaParteCF)) {
                        esitoCheck = 'OK';
                    }
                }
            } else {
                //Il metodo mi restituisce il valore del messaggio
                esitoCheck = cfValid;
            }
        } catch (Exception e) {
            system.debug('AQP_checkCongruenzaCF Exception ==> ' + e.getMessage());
            esitoCheck = e.getMessage();
        }
        return esitoCheck;
    }

    @AuraEnabled
    public static String checkConguenzaCFContact(String nome, String cognome, String cf) {
        String esitoCheck = 'Esiste un incongruenza tra i seguenti dati: Nome, Cognome, Codice Fiscale';
        try {
            String cfValid = AQP_Codice_Fiscale_check.CheckFiscalCode(cf, nome, cognome);
            if (cfValid == 'OK') {
                if (nome != null && nome != '' && cognome != null && cognome != '') {
                    String primaParteCF = AQP_Codice_Fiscale_check.calcNomeCognomeCF(nome, cognome);
                    if (cf.startsWithIgnoreCase(primaParteCF)) {
                        esitoCheck = 'OK';
                    }
                }
            } else {
                //Il metodo mi restituisce il valore del messaggio
                esitoCheck = cfValid;
            }
        } catch (Exception e) {
            system.debug('AQP_checkCongruenzaCF Exception ==> ' + e.getMessage());
            esitoCheck = e.getMessage();
        }
        return esitoCheck;
    }
    public static map<string, string> mapCountry;
    public static map<string, string> mapProvince;
    public static map<string, string> mapProvinceNomi;
    @AuraEnabled
    public static Map<String, String> insertBPandCA(String jsonAccount, Boolean noBP_CA) {
        List<AQP_Regioni_Estere__mdt> regEster = getAllMetadata();
        mapCountry = new Map<string, string>();
        mapProvince = new Map<string, string>();
        for (AQP_Regioni_Estere__mdt r_e : regEster) {
            mapCountry.put(r_e.Sigla_Paese__c, r_e.Nome_Paese__c.toUpperCase());
            string key = r_e.Sigla_Paese__c + r_e.Sigla_Regione__c;
            mapProvince.put(key, r_e.Nome_Regione__c.toUpperCase());
        }

        Map<String, Object> mapAccount = new Map<String, Object>();
        Map<String, String> mapIdsToReturn = new Map<String, String>();
        mapAccount = (Map<String, Object>) JSON.deserializeUntyped(jsonAccount);

        if (!mapAccount.keySet().isEmpty()) {
            Account bpa = new Account();
            //Devo capire che RT è, perchè in base all'RT popolo o meno dei campi.
            String rtAccount = String.valueOf(mapAccount.get('accountRTDevName'));
            bpa.AQP_Business_Partner__c = String.valueOf(mapAccount.get('BPCodeWS'));

            //Check se già esiste il codiceBP (se lo ha creato il synch rt degli account)

            List<Account> accountBpList = new List<Account>([SELECT Id FROM Account WHERE AQP_Business_Partner__c = :bpa.AQP_Business_Partner__c LIMIT 1]);
            if (!accountBpList.isEmpty()) {
                system.debug('[BP] Creato da synch RT: ' + accountBpList.get(0).Id);
                /*     mapIdsToReturn.put('IdBusinessPartner', accountBpList.get(0).Id);
                mapAccount.put('IdBusinessPartner', accountBpList.get(0).Id);
                String jsonToCreateCA = JSON.serialize(mapAccount);
                String idCA = insertCA(jsonToCreateCA);
                mapIdsToReturn.put('IdBillingAccount', idCA);
                return mapIdsToReturn;*/
            }
            //bpa.checkboxCellulare  = String.valueOf(mapAccount.get('checkboxCellulare '));
            //bpa.checkboxEmail  = String.valueOf(mapAccount.get('checkboxEmail '));
            //bpa.provinciaNascita  = String.valueOf(mapAccount.get('provinciaNascita '));
            if (rtAccount == 'AQP_Privato') {
                bpa.RecordTypeId = AQP_Constants.privatoAccountRecordTypeId;
                bpa.AQP_Nome__c = String.valueOf(mapAccount.get('AQP_Nome__c'));
                bpa.AQP_Cognome__c = String.valueOf(mapAccount.get('AQP_Cognome__c'));
                bpa.Name = bpa.AQP_Nome__c + ' ' + bpa.AQP_Cognome__c;
                bpa.AQP_Codice_Fiscale__c = String.valueOf(mapAccount.get('AQP_Codice_Fiscale__c'));
                bpa.AQP_Codice_Fiscale_P_iva__c = String.valueOf(mapAccount.get('AQP_Codice_Fiscale__c'));
                bpa.AQP_Sesso__c = String.valueOf(mapAccount.get('AQP_Sesso__c'));
                bpa.AQP_Luogo_di_nascita__c = String.valueOf(mapAccount.get('AQP_Luogo_di_nascita__c'));
                bpa.AQP_Data_di_nascita__c = getDateFromString(String.valueOf(mapAccount.get('AQP_Data_di_nascita__c')));
            } else {
                bpa.AQP_Numero_Identificativo_Iscrizione__c = String.valueOf(mapAccount.get('AQP_Numero_Identificativo_Iscrizione__c'));
                bpa.AQP_Ragione_Sociale__c = String.valueOf(mapAccount.get('AQP_Ragione_Sociale__c'));
                bpa.Name = bpa.AQP_Ragione_Sociale__c;
                bpa.AQP_Codice_Fiscale_P_iva__c = String.valueOf(mapAccount.get('AQP_Codice_Fiscale_P_iva__c'));
                String cfOrIva = String.valueOf(mapAccount.get('AQP_Codice_Fiscale_P_iva__c'));

                if (rtAccount == 'AQP_Impresa') {
                    if (cfOrIva.length() == 16) {
                        bpa.AQP_Codice_Fiscale__c = cfOrIva;
                    } else {
                        bpa.AQP_Partita_IVA__c = cfOrIva;
                    }
                    bpa.RecordTypeId = AQP_Constants.impresaAccountRecordTypeId;
                    bpa.AQP_Forma_giuridica__c = String.valueOf(mapAccount.get('AQP_Forma_giuridica__c'));
                    bpa.AQP_Tipo_Registro__c = String.valueOf(mapAccount.get('AQP_Tipo_Registro__c'));
                } else if (rtAccount == 'AQP_PA') {
                    if (cfOrIva.startsWithIgnoreCase('8') || cfOrIva.startsWithIgnoreCase('9')) {
                        bpa.AQP_Codice_Fiscale__c = cfOrIva;
                    } else {
                        bpa.AQP_Partita_IVA__c = cfOrIva;
                    }
                    bpa.RecordTypeId = AQP_Constants.paAccountRecordTypeId;
                    bpa.AQP_Forma_giuridica__c = String.valueOf(mapAccount.get('AQP_Forma_giuridica__c'));
                } else if (rtAccount == 'AQP_Condominio') {
                    if (cfOrIva.length() == 16) {
                        bpa.AQP_Codice_Fiscale__c = cfOrIva;
                    } else {
                        bpa.AQP_Partita_IVA__c = cfOrIva;
                    }
                    bpa.RecordTypeId = AQP_Constants.condominioAccountRecordTypeId;
                    bpa.AQP_Tipo_Registro__c = String.valueOf(mapAccount.get('AQP_Tipo_Registro__c'));
                }
            }
            bpa.AQP_Email__c = String.valueOf(mapAccount.get('AQP_Email__c'));
            bpa.AQP_Telefono__c = String.valueOf(mapAccount.get('AQP_Telefono__c'));
            bpa.AQP_Cellulare__c = String.valueOf(mapAccount.get('AQP_Cellulare__c'));
            bpa.AQP_IVA_in_uso__c = String.valueOf(mapAccount.get('AQP_IVA_in_uso__c'));
            bpa.AQP_Categoria__c = String.valueOf(mapAccount.get('AQP_Categoria__c'));
            bpa.AQP_SkipTech__c = true;
            bpa.AQP_Classe_conto__c = String.valueOf(mapAccount.get('AQP_Categoria__c'));
            // Sezione Indirizzi
            Map<String, Object> mapIndirizzoResidenza = (Map<String, Object>) mapAccount.get('Indirizzo');
            if (String.valueOf(mapIndirizzoResidenza.get('country')) == 'IT') {
                bpa.AQP_Indirizzo_Residenza__City__s = String.valueOf(mapIndirizzoResidenza.get('city'));
                bpa.AQP_Indirizzo_Residenza__Street__s = String.valueOf(mapIndirizzoResidenza.get('street'));
                bpa.AQP_Indirizzo_Residenza__CountryCode__s = String.valueOf(mapIndirizzoResidenza.get('country'));
                bpa.AQP_Indirizzo_Residenza__PostalCode__s = String.valueOf(mapIndirizzoResidenza.get('postalCode'));
                bpa.AQP_Indirizzo_Residenza__StateCode__s = String.valueOf(mapIndirizzoResidenza.get('province'));
            }

            Map<String, Object> mapIndirizzoFatturazione = (Map<String, Object>) mapAccount.get('IndirizzoFatturazione');
            if (String.valueOf(mapIndirizzoFatturazione.get('country')) == 'IT') {
                bpa.AQP_Indirizzo_Fatturazione__City__s = String.valueOf(mapIndirizzoFatturazione.get('city'));
                bpa.AQP_Indirizzo_Fatturazione__Street__s = String.valueOf(mapIndirizzoFatturazione.get('street'));
                bpa.AQP_Indirizzo_Fatturazione__CountryCode__s = String.valueOf(mapIndirizzoFatturazione.get('country'));
                bpa.AQP_Indirizzo_Fatturazione__PostalCode__s = String.valueOf(mapIndirizzoFatturazione.get('postalCode'));
                bpa.AQP_Indirizzo_Fatturazione__StateCode__s = String.valueOf(mapIndirizzoFatturazione.get('province'));
            }

            /* START MOD 28/02/2024 Author:a.musto@almaviva.it BG-001015*/
            vlocity_cmt__Premises__c resAddress = new vlocity_cmt__Premises__c();
            vlocity_cmt__Premises__c fattAddress = new vlocity_cmt__Premises__c();

            resAddress.vlocity_cmt__City__c = String.valueOf(mapIndirizzoResidenza.get('city')).toUpperCase();
            resAddress.vlocity_cmt__StreetAddress__c = String.valueOf(mapIndirizzoResidenza.get('street')).toUpperCase();
            resAddress.vlocity_cmt__Country__c = String.valueOf(mapIndirizzoResidenza.get('country')).toUpperCase();
            resAddress.vlocity_cmt__PostalCode__c = String.valueOf(mapIndirizzoResidenza.get('postalCode')).toUpperCase();
            resAddress.vlocity_cmt__State__c = String.valueOf(mapIndirizzoResidenza.get('province')).toUpperCase();
            resAddress.AQP_Frazione__c = String.valueOf(mapIndirizzoResidenza.get('localita')).toUpperCase();
            resAddress.vlocity_cmt__UnitNumber__c = String.valueOf(mapIndirizzoResidenza.get('numCivico')).toUpperCase();
            resAddress.vlocity_cmt__PremisesIdentifier__c = 'TBD_' + String.valueOf(Datetime.now()) + '_res';
            if (resAddress.vlocity_cmt__Country__c != 'IT') {
                string key = resAddress.vlocity_cmt__Country__c + resAddress.vlocity_cmt__State__c;
                resAddress.vlocity_cmt__State__c = mapProvince.get(key);
                resAddress.vlocity_cmt__Country__c = mapCountry.get(resAddress.vlocity_cmt__Country__c);
            }

            String concatNameRes = resAddress.vlocity_cmt__StreetAddress__c + ' ' + resAddress.vlocity_cmt__City__c + ' ' + resAddress.vlocity_cmt__State__c + ' ' + resAddress.vlocity_cmt__PostalCode__c + ' ' + resAddress.vlocity_cmt__Country__c;
            String namePremiseRes = (concatNameRes.length() > 80) ? concatNameRes.substring(0, 80) : concatNameRes;
            resAddress.Name = namePremiseRes;

            fattAddress.vlocity_cmt__City__c = String.valueOf(mapIndirizzoFatturazione.get('city')).toUpperCase();
            fattAddress.vlocity_cmt__StreetAddress__c = String.valueOf(mapIndirizzoFatturazione.get('street')).toUpperCase();
            fattAddress.vlocity_cmt__Country__c = String.valueOf(mapIndirizzoFatturazione.get('country')).toUpperCase();
            fattAddress.vlocity_cmt__PostalCode__c = String.valueOf(mapIndirizzoFatturazione.get('postalCode')).toUpperCase();
            fattAddress.vlocity_cmt__State__c = String.valueOf(mapIndirizzoFatturazione.get('province')).toUpperCase();
            fattAddress.AQP_Frazione__c = String.valueOf(mapIndirizzoFatturazione.get('localita')).toUpperCase();
            fattAddress.vlocity_cmt__UnitNumber__c = String.valueOf(mapIndirizzoFatturazione.get('numCivico')).toUpperCase();
            fattAddress.vlocity_cmt__PremisesIdentifier__c = 'TBD_' + String.valueOf(Datetime.now()) + '_fatt';
            if (fattAddress.vlocity_cmt__Country__c != 'IT') {
                string key = fattAddress.vlocity_cmt__Country__c + fattAddress.vlocity_cmt__State__c;
                fattAddress.vlocity_cmt__State__c = mapProvince.get(key);
                fattAddress.vlocity_cmt__Country__c = mapCountry.get(fattAddress.vlocity_cmt__Country__c);
            }

            String concatNameFatt = fattAddress.vlocity_cmt__StreetAddress__c + ' ' + fattAddress.vlocity_cmt__City__c + ' ' + fattAddress.vlocity_cmt__State__c + ' ' + fattAddress.vlocity_cmt__PostalCode__c + ' ' + fattAddress.vlocity_cmt__Country__c;
            String namePremiseFatt = (concatNameFatt.length() > 80) ? concatNameFatt.substring(0, 80) : concatNameFatt;
            fattAddress.Name = namePremiseFatt;

            String isFattDiffRes = String.valueOf(mapIndirizzoFatturazione.get('isDiffResidenza'));

            System.debug('#####isFattDiffRes => ' + isFattDiffRes);

            insert resAddress;
            if (isFattDiffRes.equalsIgnoreCase('Y')) {
                insert fattAddress;
            }
            String regimeIVA = '';
            if (bpa.AQP_IVA_in_uso__c.equalsIgnoreCase('CLM02')) {
                regimeIVA = 'B';
            } else if (bpa.AQP_IVA_in_uso__c.equalsIgnoreCase('CLM01')) {
                regimeIVA = '2';
            }

            bpa.AQP_Regime_IVA__c = regimeIVA;
            bpa.vlocity_cmt__PremisesId__c = resAddress.Id;
            if (isFattDiffRes.equalsIgnoreCase('Y')) {
                mapAccount.put('IdFatturazioneAddress', fattAddress.Id);
            } else {
                mapAccount.put('IdFatturazioneAddress', resAddress.Id);
            }

            /* END MOD 28/02/2024 Author:a.musto@almaviva.it BG-001015*/

            //fraz - numcivico - solo a sap
            //bpa.Indirizzo  = String.valueOf(mapAccount.get('Indirizzo '));
            //bpa.IndirizzoFatturazione  = String.valueOf(mapAccount.get('IndirizzoFatturazione '));
            system.debug('Account BP da Inserire: ' + bpa);
            if (noBP_CA != null && noBP_CA) {
                nameBP = bpa.Name;
                bpa.RecordTypeId = AQP_Constants.bozzaAccountRecordTypeId;
                bpa.AQP_Record_Type_Bozza__c = rtAccount;
            }
            try {
                if (noBP_CA != null && noBP_CA) {
                    insert bpa;
                } else {
                    upsert bpa AQP_Business_Partner__c;
                }
                //upsert bpa;
                mapIdsToReturn.put('IdBusinessPartner', bpa.Id);
                mapAccount.put('IdBusinessPartner', bpa.Id);
                String jsonToCreateCA = JSON.serialize(mapAccount);
                String idCA = insertCA(jsonToCreateCA, noBP_CA);
                mapIdsToReturn.put('IdBillingAccount', idCA);
            } catch (Exception e) {
                system.debug('#Wizard inserBPandCA Error: ' + e.getMessage());
                mapIdsToReturn.put('Errore IdBusinessPartner ', e.getMessage());
            }
        } else {
            mapIdsToReturn.put('Error', 'Errore nella creazione degli account');
        }
        return mapIdsToReturn;
    }

    @AuraEnabled
    public static String insertCA(String jsonAccount, Boolean noBP_CA) {
        List<AQP_Regioni_Estere__mdt> regEster = getAllMetadata();
        mapCountry = new Map<string, string>();
        mapProvince = new Map<string, string>();
        for (AQP_Regioni_Estere__mdt r_e : regEster) {
            mapCountry.put(r_e.Sigla_Paese__c, r_e.Nome_Paese__c.toUpperCase());
            string key = r_e.Sigla_Paese__c + r_e.Sigla_Regione__c;
            mapProvince.put(key, r_e.Nome_Regione__c.toUpperCase());
        }

        Map<String, Object> mapAccount = new Map<String, Object>();
        mapAccount = (Map<String, Object>) JSON.deserializeUntyped(jsonAccount);
        String IdBillingAccount;
        Account caa = new Account();
        caa.RecordTypeId = AQP_Constants.billingAccountRecordTypeId;

        caa.AQP_Conto_Contrattuale__c = String.valueOf(mapAccount.get('CACodeWS'));

        //Check se già esiste il codiceCA (se lo ha creato il synch rt degli account)
        List<Account> accountCaList = new List<Account>([SELECT Id FROM Account WHERE AQP_Conto_Contrattuale__c = :caa.AQP_Conto_Contrattuale__c LIMIT 1]);
        if (!accountCaList.isEmpty()) {
            system.debug('[CA] Creato da synch RT: ' + accountCaList.get(0).Id);
            //IdBillingAccount = accountCaList.get(0).Id;
            //return IdBillingAccount;
        }

        caa.Name = String.valueOf(mapAccount.get('CACodeWS'));
        caa.ParentId = String.valueOf(mapAccount.get('IdBusinessPartner'));
        if (nameBP == null) {
            nameBP = [SELECT id, Name FROM Account WHERE Id = :caa.ParentId LIMIT 1].Name;
        }

        caa.AQP_Codice_Univoco_Privati_B2B__c = String.valueOf(mapAccount.get('AQP_Codice_Univoco_Privati_B2B__c'));
        caa.AQP_Codice_Univoco_PA__c = String.valueOf(mapAccount.get('AQP_Codice_Univoco_PA__c'));
        caa.AQP_CIG__c = String.valueOf(mapAccount.get('AQP_CIG__c'));
        caa.AQP_CUP__c = String.valueOf(mapAccount.get('AQP_CUP__c'));
        caa.AQP_Provincia_impianto__c = String.valueOf(mapAccount.get('AQP_Provincia_impianto__c'));
        caa.AQP_Numero_Determina__c = String.valueOf(mapAccount.get('AQP_Numero_Determina__c'));
        if (mapAccount.get('AQP_Data_Determina__c') != null) {
            caa.AQP_Data_Determina__c = getDateFromString(String.valueOf(mapAccount.get('AQP_Data_Determina__c')));
        }
        caa.AQP_SkipTech__c = true;
        Map<String, Object> mapIndirizzoFatturazione = (Map<String, Object>) mapAccount.get('IndirizzoFatturazione');

        if (!mapAccount.containsKey('vlocity_cmt__PremisesId__c')) {
            if (mapIndirizzoFatturazione.get('country') == 'IT') {
                caa.AQP_Indirizzo_Fatturazione__City__s = String.valueOf(mapIndirizzoFatturazione.get('city'));
                caa.AQP_Indirizzo_Fatturazione__Street__s = String.valueOf(mapIndirizzoFatturazione.get('street'));
                caa.AQP_Indirizzo_Fatturazione__CountryCode__s = String.valueOf(mapIndirizzoFatturazione.get('country'));
                caa.AQP_Indirizzo_Fatturazione__PostalCode__s = String.valueOf(mapIndirizzoFatturazione.get('postalCode'));
                caa.AQP_Indirizzo_Fatturazione__StateCode__s = String.valueOf(mapIndirizzoFatturazione.get('province'));
            }
        } else {
            caa.vlocity_cmt__PremisesId__c = String.valueOf(mapAccount.get('vlocity_cmt__PremisesId__c'));
        }

        /* START MOD 28/02/2024 Author:a.musto@almaviva.it BG-001015*/
        if (mapAccount.get('IdFatturazioneAddress') != null) {
            caa.vlocity_cmt__PremisesId__c = String.valueOf(mapAccount.get('IdFatturazioneAddress'));
        } else {
            vlocity_cmt__Premises__c fattAddress = new vlocity_cmt__Premises__c();
            fattAddress.vlocity_cmt__City__c = String.valueOf(mapIndirizzoFatturazione.get('city')).toUpperCase();
            fattAddress.vlocity_cmt__StreetAddress__c = String.valueOf(mapIndirizzoFatturazione.get('street')).toUpperCase();
            fattAddress.vlocity_cmt__Country__c = String.valueOf(mapIndirizzoFatturazione.get('country')).toUpperCase();
            fattAddress.vlocity_cmt__PostalCode__c = String.valueOf(mapIndirizzoFatturazione.get('postalCode')).toUpperCase();
            fattAddress.vlocity_cmt__State__c = String.valueOf(mapIndirizzoFatturazione.get('province')).toUpperCase();
            fattAddress.AQP_Frazione__c = String.valueOf(mapIndirizzoFatturazione.get('localita')).toUpperCase();
            fattAddress.vlocity_cmt__UnitNumber__c = String.valueOf(mapIndirizzoFatturazione.get('numCivico')).toUpperCase();
            fattAddress.vlocity_cmt__PremisesIdentifier__c = 'TBD_' + String.valueOf(Datetime.now()) + '_fatt';

            if (fattAddress.vlocity_cmt__Country__c != 'IT') {
                string key = fattAddress.vlocity_cmt__Country__c + fattAddress.vlocity_cmt__State__c;
                System.debug('CHIAVE PROVINCIA CA ' + key);
                fattAddress.vlocity_cmt__State__c = mapProvince.get(key);
                fattAddress.vlocity_cmt__Country__c = mapCountry.get(fattAddress.vlocity_cmt__Country__c);
            }

            String concatNameFatt = fattAddress.vlocity_cmt__StreetAddress__c + ' ' + fattAddress.vlocity_cmt__City__c + ' ' + fattAddress.vlocity_cmt__State__c + ' ' + fattAddress.vlocity_cmt__PostalCode__c + ' ' + fattAddress.vlocity_cmt__Country__c;
            String namePremiseFatt = (concatNameFatt.length() > 80) ? concatNameFatt.substring(0, 80) : concatNameFatt;
            fattAddress.Name = namePremiseFatt;
            insert fattAddress;
            caa.vlocity_cmt__PremisesId__c = fattAddress.Id;
        }
        /* END MOD 28/02/2024 Author:a.musto@almaviva.it BG-001015*/

        system.debug('Billing Account (CA) da inserire: ' + caa);
        if (noBP_CA != null && noBP_CA) {
            caa.RecordTypeId = AQP_Constants.bozzaAccountRecordTypeId;
            caa.AQP_Record_Type_Bozza__c = 'Billing';
            caa.Name = nameBP + ' - Fatturazione';
        }
        try {
            //insert caa;
            if (noBP_CA != null && noBP_CA) {
                insert caa;
            } else {
                upsert caa AQP_Conto_Contrattuale__c;
            }
            IdBillingAccount = caa.Id;
        } catch (Exception e) {
            system.debug('#Wizard inserCA Error: ' + e.getMessage());
            IdBillingAccount = 'Errore IdBillingAccount ' + e.getMessage();
        }
        return IdBillingAccount;
    }

    private static Date getDateFromString(String dataInput) {
        //Dovrebbe arrivare qualcosa così - 1998-6-9
        Integer anno = Integer.valueOf(dataInput.split('-')[0]);
        Integer mese = Integer.valueOf(dataInput.split('-')[1]);
        Integer giorno = Integer.valueOf(dataInput.split('-')[2]);
        Date dataToReturn = Date.newInstance(anno, mese, giorno);
        return dataToReturn;
    }

    @AuraEnabled
    public static Account businessPartnerInfo(String IdBp) {
        Account bp = new Account();

        bp = [SELECT Id, RecordTypeId, Account_RecordType_DevName__c, Indirizzo_Di_Fatturazione__c FROM Account WHERE Id = :IdBp LIMIT 1];

        return bp;
    }

    //[END MOD 22/11/2023] @Author:do.migliaccio@almaviva.it @Description:

    /* START MOD 04/12/2023 Author:a.musto@almaviva.it */

    @AuraEnabled
    public static Map<String, String> decodeFiscalCode(String fc) {
        try {
            fc = fc.toUpperCase();
            Map<String, String> mapToRet = new Map<String, String>();
            String sex = '';
            String dateOfBirth = '';
            Map<String, String> placeAndProvMap = new Map<String, String>();

            String dayOfBirth = fc.substring(9, 11);
            String dateBirthBlock = fc.substring(6, 11);
            String placeBirthBlock = fc.substring(11, 15);

            sex = getSexByDayOfBirth(dayOfBirth);

            dateOfBirth = getDateOfBirth(dateBirthBlock);

            placeAndProvMap = getPlaceOfBirth(placeBirthBlock);

            mapToRet.put('sesso', sex);
            mapToRet.put('dataNascita', dateOfBirth);

            /* START MOD 12/03/2024 Author:a.musto@almaviva.it BG-001047*/
            /*mapToRet.put('comune',placeAndProvMap.get('comune'));
             mapToRet.put('provincia',placeAndProvMap.get('provincia'));*/
            if (placeAndProvMap.get('error') == 'y') {
                mapToRet.put('comune', 'N/A');
                mapToRet.put('provincia', 'N/A');
            } else {
                mapToRet.put('comune', placeAndProvMap.get('comune'));
                mapToRet.put('provincia', placeAndProvMap.get('provincia'));
            }
            /* END MOD 12/03/2024 Author:a.musto@almaviva.it BG-001047*/

            return mapToRet;
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_WizardAnagraficaController', 'decodeFiscalCode', fc, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            return null;
        }
    }

    public static String getSexByDayOfBirth(String dayOfBirth) {
        String sex;
        Integer dayB = Integer.valueOf(dayOfBirth);
        if (dayB > 40) {
            sex = 'F';
        } else {
            sex = 'M';
        }

        return sex;
    }

    public static String getDateOfBirth(String dateBirthBlock) {
        String birthDate;
        List<String> monthMap = new List<String>{ 'A', 'B', 'C', 'D', 'E', 'H', 'L', 'M', 'P', 'R', 'S', 'T' };

        Integer dayOfBirth = Integer.valueOf(dateBirthBlock.substring(3, 5));
        Integer day = dayOfBirth > 40 ? dayOfBirth - 40 : dayOfBirth;

        Integer month = monthMap.indexOf(dateBirthBlock.substring(2, 3)) + 1;

        Integer year = getYearOfBirth(dateBirthBlock.substring(0, 2));

        //birthDate = String.valueOf(day)+'-'+String.valueOf(month)+'-'+String.valueOf(year);
        birthDate = String.valueOf(year) + '-' + String.valueOf(month) + '-' + String.valueOf(day);

        return birthDate;
    }

    public static Integer getYearOfBirth(String yearCode) {
        Integer currentYear = Date.today().year();
        String yearStr = String.valueOf(currentYear).substring(0, 2) + yearCode;
        Integer year = Integer.valueOf(yearStr);

        if (year > currentYear) {
            year -= 100;
        }

        return year;
    }

    @AuraEnabled
    public static Map<String, String> getPlaceOfBirth(String placeCode) {
        Map<String, String> mapToRet = new Map<String, String>();
        /* START MOD 06/03/2024 Author:a.musto@almaviva.it BG-001047*/
        /*AQP_Mappa_Comuni_CS__c mcs = AQP_Mappa_Comuni_CS__c.getValues(placeCode);
        mapToRet.put('comune',mcs.Comune__c);
        mapToRet.put('provincia',mcs.Provincia__c);*/

        List<AQP_Wizard_Comuni_Catastali__c> mcsList = [SELECT Id, AQP_Provincia__c, AQP_Comune__c FROM AQP_Wizard_Comuni_Catastali__c WHERE AQP_Codice_Catastale__c = :placeCode];
        if (mcsList.size() == 0) {
            mapToRet.put('error', 'y');
            return mapToRet;
        }
        AQP_Wizard_Comuni_Catastali__c mcs = mcsList[0];
        mapToRet.put('comune', mcs.AQP_Comune__c);
        mapToRet.put('provincia', mcs.AQP_Provincia__c);
        mapToRet.put('error', 'n');

        /* END MOD 06/03/2024 Author:a.musto@almaviva.it BG-001047*/
        return mapToRet;
    }
    /* END MOD 04/12/2023 Author:a.musto@almaviva.it */

    @AuraEnabled
    public static List<AQP_Regioni_Estere__mdt> getAllMetadata() {
        return [SELECT MasterLabel, Nome_Paese__c, Nome_Regione__c, Sigla_Paese__c, Sigla_Regione__c FROM AQP_Regioni_Estere__mdt];
    }
}