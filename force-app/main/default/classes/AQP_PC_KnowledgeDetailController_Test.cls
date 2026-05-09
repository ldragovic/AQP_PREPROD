@IsTest
private class AQP_PC_KnowledgeDetailController_Test {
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
        Test.startTest();
        AQP_PC_KnowledgeDetailController.ArticleDetailDTO result =
            AQP_PC_KnowledgeDetailController.getArticleDetail('missing-article', 'it');
        Test.stopTest();

        System.assertEquals(null, result);
    }
}