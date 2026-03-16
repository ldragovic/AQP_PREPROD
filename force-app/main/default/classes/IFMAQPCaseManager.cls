@RestResource(urlMapping='/AQPCases/*')
global with sharing class IFMAQPCaseManager {
    @HttpPost
    global static ID createCase(String guid, String numTel, String contactid, String accountid, String leadid, String macroCategoria, 
        String categoria, String sottoCategoria, String caseOrigin) {
            
        System.debug('Receiving numTel: '+numTel+' contactid: '+contactid+' accountid: '+ accountid+' leadid: '+ leadid);
        Case thisCase = new Case(
            OwnerId = userinfo.getuserid()
        );
        
        if(String.isBlank(caseOrigin)) {
            thisCase.put('Origin', 'IVR/CTI');
        } else {
            thisCase.put('Origin', caseOrigin);
        }
            
        // optional fields
        if(contactid != '0') {
            thisCase.put('ContactId', contactid);
        }
        if(accountid != '0') {
            thisCase.put('AccountId', accountid);
        }
        if(leadid != '0') {
            thisCase.put('AQP_Lead__c', leadid);
        }

        thisCase.put('AQP_Id_Chiamata_IVR__c', guid);
        thisCase.put('AQP_Numero_telefonico_richiedente__c', numTel);
        thisCase.put('AQP_Macrocategoria__c', macroCategoria);
        thisCase.put('AQP_Categoria__c', categoria);
        thisCase.put('AQP_Sottocategoria__c', sottoCategoria);
        thisCase.put('AQP_Numero_Ricontatto__c', numTel);

        System.debug(thisCase);

        Database.insert(thisCase, AccessLevel.USER_MODE);
        return thisCase.Id;
    }   
    
    global static ID updateCase(String id, String guid, String numTel, String contactid, String accountid, String leadid, String macroCategoria, 
        String categoria, String sottoCategoria, String caseOrigin) {
            
        System.debug('updateCase Id '+id+'Receiving numTel: '+numTel+' contactid: '+contactid+' accountid: '+ accountid+' leadid: '+ leadid);
        Case thisCase = new Case(
            Id=id
        );
                   
        if(!String.isBlank(caseOrigin)) {
            thisCase.put('Origin', caseOrigin);
        }
        if(contactid != '0') {
            thisCase.put('ContactId', contactid);
        }
        if(accountid != '0') {
            thisCase.put('AccountId', accountid);
        }
        if(leadid != '0') {
            thisCase.put('AQP_Lead__c', leadid);
        }
        if(!String.isBlank(guid)) {
            thisCase.put('AQP_Id_Chiamata_IVR__c', guid);
        }                
        if(!String.isBlank(numTel)) {
            thisCase.put('AQP_Numero_telefonico_richiedente__c', numTel);
            thisCase.put('AQP_Numero_Ricontatto__c', numTel);
        }
        if(!String.isBlank(macroCategoria)) {
            thisCase.put('AQP_Macrocategoria__c', macroCategoria);
        }
        if(!String.isBlank(categoria)) {
            thisCase.put('AQP_Categoria__c', categoria);
        }
        if(!String.isBlank(sottoCategoria)) {
            thisCase.put('AQP_Sottocategoria__c', sottoCategoria);
        }
            
        System.debug('updateCase - updated case: ' + thisCase);
		System.debug('### OWNERID - updated case: ' + thisCase.OwnerId);
            
            
        Database.upsert(thisCase, AccessLevel.USER_MODE);
        return thisCase.Id;
    }   
    
    global static String getContactByCaseGuid(String guid) {
        List<Case> cases = new List<Case>();
        String param = 'AQP_Id_Chiamata_IVR__c';
        cases = Database.query('SELECT ContactId FROM Case WHERE '+param+' = :guid', AccessLevel.USER_MODE);
        if(cases.size() == 1) {
            return cases[0].ContactId;
        } else {
            return null;
        }
    } 
}