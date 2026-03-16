public with sharing class AQP_AssegnazioneMassivaController {


     // Metodo per ottenere gli utenti attivi
     @AuraEnabled(cacheable=true)
     public static List<User> getUsers() {
         // Recupera gli utenti attivi
         return [SELECT Id, Name FROM User WHERE IsActive = TRUE ORDER BY Name];
     }

    // Metodo per ottenere i Case appartenenti all'utente attuale con paginazione
    @AuraEnabled(cacheable=true)
    public static List<Case> getCases(Integer pageNumber, Integer pageSize, String caseNumberFilter) {
        // Ottieni l'ID dell'utente attuale
        String currentUserId = UserInfo.getUserId();
        String filter = '%' + (caseNumberFilter != null ? caseNumberFilter : '') + '%';
        
        // Calcolo dell'offset per la paginazione
        Integer offsetValue = (pageNumber - 1) * pageSize;

        // Query per ottenere i Case con i parametri corretti
        List<Case> caseList = [SELECT Id, CaseNumber, Owner.Name 
                               FROM Case 
                               WHERE OwnerId = :currentUserId 
                               AND (CaseNumber LIKE :filter)
                               ORDER BY CreatedDate DESC
                               LIMIT :pageSize 
                               OFFSET :offsetValue];
        return caseList;
    }

    // Metodo per ottenere il conteggio totale dei Case (per la paginazione)
    @AuraEnabled(cacheable=true)
    public static Integer getTotalCaseCount(String caseNumberFilter) {
        // Ottieni l'ID dell'utente attuale
        String currentUserId = UserInfo.getUserId();
        String filter = '%' + (caseNumberFilter != null ? caseNumberFilter : '') + '%';

        // Query per contare il numero di Case con il filtro applicato
        Integer count = [SELECT COUNT() 
                         FROM Case 
                         WHERE OwnerId = :currentUserId 
                         AND (CaseNumber LIKE :filter)];
        return count;
    }

    // Metodo per aggiornare l'assegnatario dei Case selezionati
    @AuraEnabled
    public static void updateCaseOwner(List<Id> caseIds, Id newOwnerId) {
        // Verifica che la lista di caseIds non sia nulla o vuota
        if (caseIds == null || caseIds.isEmpty() || newOwnerId == null) {
            throw new AuraHandledException('Nessun Case selezionato o nuovo Owner non valido.');
        }
        
        // Query per ottenere i Case da aggiornare
        List<Case> casesToUpdate = [SELECT Id FROM Case WHERE Id IN :caseIds];
        
        // Aggiornamento dell'OwnerId per ogni Case
        for (Case c : casesToUpdate) {
            c.OwnerId = newOwnerId;
        }
        update casesToUpdate;
    }
}