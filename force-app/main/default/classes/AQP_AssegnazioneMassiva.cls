public class AQP_AssegnazioneMassiva {
    // Metodo per ottenere la lista di utenti
    @AuraEnabled(cacheable=true)
    public static List<User> getUserOptions() {
        return [SELECT Id, Name FROM User WHERE IsActive = true];
    }

    // Metodo per ottenere i case assegnati all'utente corrente, inclusi i numeri dei case e i nomi degli assegnatari
    @AuraEnabled(cacheable=true)
    public static List<Case> getCasesAssignedToMe() {
        return [
            SELECT Id, Subject, CaseNumber, OwnerId, Owner.Name 
            FROM Case 
            WHERE OwnerId = :UserInfo.getUserId()
        ];
    }

    // Metodo per riassegnare i case
    @AuraEnabled
    public static Integer reassignCases(Id newOwnerId, List<Id> caseIds) {
        List<Case> casesToReassign = [SELECT Id, OwnerId FROM Case WHERE Id IN :caseIds];
        
        for (Case c : casesToReassign) {
            c.OwnerId = newOwnerId;
        }

        update casesToReassign;
        return casesToReassign.size();
    }
}