public without sharing class AQP_PC_KnowledgeDetailController {
    @TestVisible
    private static List<Knowledge__kav> testArticles;

    public class ArticleDetailDTO {
        @AuraEnabled public Id id;
        @AuraEnabled public String title;
        @AuraEnabled public String summary;
        @AuraEnabled public String content;
        @AuraEnabled public String imageUrl;
        @AuraEnabled public Datetime lastPublishedDate;
        @AuraEnabled public String urlName;
    }

    @AuraEnabled(cacheable=true)
    public static ArticleDetailDTO getArticleDetail(String urlName, String articleLanguage) {
        if (String.isBlank(urlName)) {
            return null;
        }

        String normalizedLanguage = normalizeLanguage(articleLanguage);
        Knowledge__kav article = findArticle(urlName, normalizedLanguage);
        if (article == null && normalizedLanguage != 'it') {
            article = findArticle(urlName, 'it');
        }
        if (article == null && normalizedLanguage != 'en_US') {
            article = findArticle(urlName, 'en_US');
        }
        if (article == null) {
            article = findAnyArticle(urlName);
        }

        if (article == null) {
            return null;
        }

        ArticleDetailDTO dto = new ArticleDetailDTO();
        dto.id = article.Id;
        dto.title = article.Title;
        dto.summary = article.Summary;
        dto.content = article.AQP_Content__c;
        dto.imageUrl = article.AQP_Faq_Image_Url__c;
        dto.lastPublishedDate = article.LastPublishedDate;
        dto.urlName = article.UrlName;
        return dto;
    }

    private static Knowledge__kav findArticle(String urlName, String articleLanguage) {
        if (Test.isRunningTest() && testArticles != null) {
            for (Knowledge__kav article : testArticles) {
                if (article.UrlName == urlName && article.Language == articleLanguage) {
                    return article;
                }
            }
            return null;
        }

        List<Knowledge__kav> articles = [
            SELECT Id, Title, Summary, AQP_Content__c, AQP_Faq_Image_Url__c, LastPublishedDate, UrlName
            FROM Knowledge__kav
            WHERE PublishStatus = 'Online' AND UrlName = :urlName AND Language = :articleLanguage
            ORDER BY LastPublishedDate DESC
            LIMIT 1
        ];
        return articles.isEmpty() ? null : articles[0];
    }

    private static Knowledge__kav findAnyArticle(String urlName) {
        if (Test.isRunningTest() && testArticles != null) {
            for (Knowledge__kav article : testArticles) {
                if (article.UrlName == urlName) {
                    return article;
                }
            }
            return null;
        }

        List<Knowledge__kav> fallback = [
            SELECT Id, Title, Summary, AQP_Content__c, AQP_Faq_Image_Url__c, LastPublishedDate, UrlName
            FROM Knowledge__kav
            WHERE PublishStatus = 'Online' AND UrlName = :urlName
            ORDER BY LastPublishedDate DESC
            LIMIT 1
        ];
        return fallback.isEmpty() ? null : fallback[0];
    }

    private static String normalizeLanguage(String articleLanguage) {
        if (String.isBlank(articleLanguage)) {
            return 'it';
        }
        if (articleLanguage == 'en-US') {
            return 'en_US';
        }
        return articleLanguage;
    }
}