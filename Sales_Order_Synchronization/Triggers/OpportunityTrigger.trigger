trigger OpportunityTrigger on Opportunity (after insert, after update, before delete) {
    if (Trigger.isAfter && Trigger.isInsert) {
        OpportunityTriggerHandler.handleAfterInsert(Trigger.new);
    } else if (Trigger.isAfter && Trigger.isUpdate) {
        OpportunityTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isBefore && Trigger.isDelete) {
        OpportunityTriggerHandler.handleBeforeDelete(Trigger.oldMap);
    }
}
