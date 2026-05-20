Id jobId = Database.executeBatch(
    new AQP_PC_UserMigrationBatch(),
    100
);
System.debug('AQP_PC_UserMigrationBatch jobId=' + jobId);