// Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID72
public with sharing class AQP_ContactPortalBadgeController {

    /**
     * Restituisce il primo User collegato a un Contact con username terminante in '.PCAQP',
     * ovvero un utente registrato sul Portale Clienti MyAQP.
     * Restituisce null se non esiste alcun utente portale associato al Contact indicato.
     */
    @AuraEnabled(cacheable=true)
    public static User getPortalUser(Id contactId) {
        if (contactId == null) {
            return null;
        }
        List<User> users = [
            SELECT Id, Username, Name, IsActive
            FROM User
            WHERE ContactId = :contactId
              AND Username LIKE '%.PCAQP'
            LIMIT 1
        ];
        return users.isEmpty() ? null : users[0];
    }
}