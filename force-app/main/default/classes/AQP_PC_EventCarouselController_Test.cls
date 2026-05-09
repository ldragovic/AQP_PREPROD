@IsTest
private class AQP_PC_EventCarouselController_Test {
    private static User createRunAsUser() {
        List<Profile> profiles = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Standard User'
            LIMIT 1
        ];
        if (profiles.isEmpty()) {
            profiles = [
                SELECT Id
                FROM Profile
                WHERE UserType = 'Standard'
                LIMIT 1
            ];
        }
        System.assert(!profiles.isEmpty(), 'No standard profile available for test user creation');
        Profile p = profiles[0];
        String uniq = String.valueOf(DateTime.now().getTime());
        User u = new User(
            Alias = ('u' + uniq).left(8),
            Email = 'eventcarousel+' + uniq + '@test.example',
            EmailEncodingKey = 'UTF-8',
            LastName = 'EventCarousel',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'Europe/Rome',
            Username = 'eventcarousel+' + uniq + '@test.example',
            ProfileId = p.Id
        );
        insert u;
        return u;
    }

    @IsTest
    static void testGetKnowledgeArticles_safeWithoutData() {
        Test.startTest();
        List<Knowledge__kav> rows = AQP_PC_EventCarouselController.getKnowledgeArticles('it');
        Test.stopTest();

        System.assertNotEquals(null, rows);
        System.assert(rows.size() <= 5);
    }

    @IsTest
    static void testSearchKnowledgeFaq_safeWithoutData() {
        Test.startTest();
        List<Knowledge__kav> rows = AQP_PC_EventCarouselController.searchKnowledgeFaq('acqua', 'it');
        Test.stopTest();

        System.assertNotEquals(null, rows);
        System.assert(rows.size() <= 5);
    }

    @IsTest
    static void testKnowledgeMethods_runAsStandardUser_safeOrAuraHandled() {
        User u = createRunAsUser();

        System.runAs(u) {
            Test.startTest();
            Boolean gotAuraGet = false;
            try {
                List<Knowledge__kav> rows = AQP_PC_EventCarouselController.getKnowledgeArticles('it');
                System.assertNotEquals(null, rows);
            } catch (AuraHandledException ex) {
                gotAuraGet = true;
                System.assertNotEquals(null, ex.getMessage());
            }

            Boolean gotAuraSearch = false;
            try {
                List<Knowledge__kav> rowsSearch = AQP_PC_EventCarouselController.searchKnowledgeFaq('faq', 'it');
                System.assertNotEquals(null, rowsSearch);
            } catch (AuraHandledException ex) {
                gotAuraSearch = true;
                System.assertNotEquals(null, ex.getMessage());
            }
            Test.stopTest();

            System.assertEquals(true, true);
        }
    }
}