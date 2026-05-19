@IsTest
private class AQP_PC_KnowledgeDetailController_Test {
    private static final String URL_NAME = 'test-article';

    @IsTest
    static void getArticleDetail_returnsNullWhenUrlNameMissing() {
        Test.startTest();
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO result =
            AQP_PC_KnowledgeDetailController.getArticleDetail(null, 'it');
        Test.stopTest();

        System.assertEquals(null, result);
    }

    @IsTest
    static void getArticleDetail_safeWhenNoArticleFound() {
        AQP_PC_KnowledgeDetailController.testArticles = new List<Knowledge__kav>();

        Test.startTest();
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO result =
            AQP_PC_KnowledgeDetailController.getArticleDetail('missing-article', 'it');
        Test.stopTest();

        System.assertEquals(null, result);
    }

    @IsTest
    static void getArticleDetail_readsRequestedLanguageAndMapsDto() {
        AQP_PC_KnowledgeDetailController.testArticles = new List<Knowledge__kav>{
            makeArticle(URL_NAME, 'it', 'Titolo IT')
        };

        Test.startTest();
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO result =
            AQP_PC_KnowledgeDetailController.getArticleDetail(URL_NAME, null);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('Titolo IT', result.title);
        System.assertEquals('Summary Titolo IT', result.summary);
        System.assertEquals('Content Titolo IT', result.content);
        System.assertEquals('https://example.com/Titolo IT.png', result.imageUrl);
        System.assertEquals(URL_NAME, result.urlName);
    }

    @IsTest
    static void getArticleDetail_normalizesEnUsLanguage() {
        AQP_PC_KnowledgeDetailController.testArticles = new List<Knowledge__kav>{
            makeArticle(URL_NAME, 'en_US', 'Title EN')
        };

        Test.startTest();
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO result =
            AQP_PC_KnowledgeDetailController.getArticleDetail(URL_NAME, 'en-US');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('Title EN', result.title);
    }

    @IsTest
    static void getArticleDetail_fallsBackToItalianThenEnglish() {
        AQP_PC_KnowledgeDetailController.testArticles = new List<Knowledge__kav>{
            makeArticle(URL_NAME, 'it', 'Titolo IT')
        };

        Test.startTest();
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO italianResult =
            AQP_PC_KnowledgeDetailController.getArticleDetail(URL_NAME, 'fr');

        AQP_PC_KnowledgeDetailController.testArticles = new List<Knowledge__kav>{
            makeArticle(URL_NAME, 'en_US', 'Title EN')
        };
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO englishResult =
            AQP_PC_KnowledgeDetailController.getArticleDetail(URL_NAME, 'fr');
        Test.stopTest();

        System.assertNotEquals(null, italianResult);
        System.assertEquals('Titolo IT', italianResult.title);
        System.assertNotEquals(null, englishResult);
        System.assertEquals('Title EN', englishResult.title);
    }

    @IsTest
    static void getArticleDetail_fallsBackToAnyLanguage() {
        AQP_PC_KnowledgeDetailController.testArticles = new List<Knowledge__kav>{
            makeArticle(URL_NAME, 'de', 'Titel DE')
        };

        Test.startTest();
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO result =
            AQP_PC_KnowledgeDetailController.getArticleDetail(URL_NAME, 'fr');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('Titel DE', result.title);
    }

    private static Knowledge__kav makeArticle(String urlName, String language, String title) {
        return new Knowledge__kav(
            UrlName = urlName,
            Language = language,
            Title = title,
            Summary = 'Summary ' + title,
            AQP_Content__c = 'Content ' + title,
            AQP_Faq_Image_Url__c = 'https://example.com/' + title + '.png'
        );
    }
}