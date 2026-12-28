public class InactiveAccountManagementScheduler implements Schedulable {
    private static final Integer BATCH_SIZE = 200;

    public void execute(SchedulableContext schedulableContext) {
        Database.executeBatch(new InactiveAccountManagementBatch(), BATCH_SIZE);
    }
}
