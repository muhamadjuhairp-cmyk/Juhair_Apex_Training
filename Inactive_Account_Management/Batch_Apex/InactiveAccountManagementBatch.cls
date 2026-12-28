public class InactiveAccountManagementBatch implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext batchContext) {
        Date cutoffDate = Date.today().addDays(-90);

        return Database.getQueryLocator([
            SELECT Id, Account_Status__c, LastActivityDate
            FROM Account
            WHERE Account_Status__c = 'Active'
              AND LastActivityDate != NULL
              AND LastActivityDate < :cutoffDate
        ]);
    }

    public void execute(Database.BatchableContext batchContext, List<Account> activeAccounts) {
        if (activeAccounts == null || activeAccounts.isEmpty()) {
            return;
        }

        List<Account> accountsToUpdate = new List<Account>();
        for (Account accountRecord : activeAccounts) {
            accountRecord.Account_Status__c = 'Inactive';
            accountsToUpdate.add(accountRecord);
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }

    public void finish(Database.BatchableContext batchContext) {
        System.debug('InactiveAccountManagementBatch completed. Job ID: ' + batchContext.getJobId());
    }
}
