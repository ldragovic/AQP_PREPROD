public with sharing class AQP_PC_TemporaryDownloadCleanupBatch implements Database.Batchable<SObject>, Schedulable {
    private static final Integer DEFAULT_RETENTION_HOURS = 12;
    private Integer retentionHours;

    public AQP_PC_TemporaryDownloadCleanupBatch() {
        this(DEFAULT_RETENTION_HOURS);
    }

    public AQP_PC_TemporaryDownloadCleanupBatch(Integer retentionHours) {
        this.retentionHours = (retentionHours == null || retentionHours < 1) ? DEFAULT_RETENTION_HOURS : retentionHours;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Datetime threshold = System.now().addHours(-retentionHours);
        return Database.getQueryLocator([
            SELECT Id, ContentDocumentId
            FROM ContentVersion
            WHERE IsLatest = true
                AND ContentDocumentId != null
                AND Description = :AQP_GetDocumentoFattura.TEMP_DOWNLOAD_MARKER
                AND CreatedDate < :threshold
        ]);
    }

    public void execute(Database.BatchableContext bc, List<ContentVersion> scope) {
        Set<Id> contentDocumentIds = new Set<Id>();
        for (ContentVersion cv : scope) {
            if (cv.ContentDocumentId != null) {
                contentDocumentIds.add(cv.ContentDocumentId);
            }
        }

        if (!contentDocumentIds.isEmpty()) {
            Database.delete([SELECT Id FROM ContentDocument WHERE Id IN :contentDocumentIds], false);
        }
    }

    public void finish(Database.BatchableContext bc) {
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new AQP_PC_TemporaryDownloadCleanupBatch(retentionHours), 200);
    }
}