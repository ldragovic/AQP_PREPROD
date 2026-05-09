public without sharing class AQP_PC_EventCarouselController {
    @AuraEnabled
    public static List<Knowledge__kav> getKnowledgeArticles(String faqLanguage) {
        try {
            return [
                SELECT Id, Title, UrlName, Summary, AQP_Content__c, CreatedDate, AQP_Faq_Image_Url__c
                FROM Knowledge__kav
                WHERE PublishStatus = 'Online' AND Language = :faqLanguage AND Summary != NULL
                ORDER BY CreatedDate DESC
                LIMIT 5
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Knowledge__kav> searchKnowledgeFaq(String searchKey, String faqLanguage) {
        try {
            String key = '%' + searchKey + '%';

            return [
                SELECT Id, Title, UrlName, Summary, AQP_Content__c, CreatedDate, AQP_Faq_Image_Url__c
                FROM Knowledge__kav
                WHERE PublishStatus = 'Online' AND Language = :faqLanguage AND Summary != NULL AND (Summary LIKE :key OR Title LIKE :key)
                ORDER BY CreatedDate DESC
                LIMIT 5
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}