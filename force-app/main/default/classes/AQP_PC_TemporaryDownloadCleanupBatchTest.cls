@IsTest
private class AQP_PC_TemporaryDownloadCleanupBatchTest {
    @IsTest
    static void testCleanupOnlyTemporaryDocuments() {
        String tmpB64 = EncodingUtil.base64Encode(Blob.valueOf('temp-file'));
        String tempDocId = AQP_GetDocumentoFattura.createTemporaryDownloadDocument('temp.pdf', tmpB64);

        ContentVersion keepVersion = new ContentVersion(
            Title = 'keep-file',
            PathOnClient = '/keep-file.pdf',
            VersionData = Blob.valueOf('keep-file'),
            Description = 'NOT_TEMP'
        );
        insert keepVersion;
        keepVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :keepVersion.Id LIMIT 1];

        ContentVersion tempVersion = [
            SELECT Id
            FROM ContentVersion
            WHERE ContentDocumentId = :tempDocId
            AND IsLatest = true
            LIMIT 1
        ];
        Test.setCreatedDate(tempVersion.Id, System.now().addHours(-3));
        Test.setCreatedDate(keepVersion.Id, System.now().addHours(-3));

        Test.startTest();
        Database.executeBatch(new AQP_PC_TemporaryDownloadCleanupBatch(1), 50);
        Test.stopTest();

        System.assertEquals(
            0,
            [SELECT COUNT() FROM ContentDocument WHERE Id = :tempDocId],
            'Il documento temporaneo deve essere eliminato'
        );
        System.assertEquals(
            1,
            [SELECT COUNT() FROM ContentDocument WHERE Id = :keepVersion.ContentDocumentId],
            'I documenti non temporanei non devono essere eliminati'
        );
    }
}