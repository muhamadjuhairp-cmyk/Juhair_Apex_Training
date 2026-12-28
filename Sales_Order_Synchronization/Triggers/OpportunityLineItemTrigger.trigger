trigger OpportunityLineItemTrigger on OpportunityLineItem (after insert, after update, after delete) {
    if (Trigger.isAfter && Trigger.isInsert) {
        OpportunityLineItemTriggerHandler.handleAfterInsert(Trigger.new);
    } else if (Trigger.isAfter && Trigger.isUpdate) {
        OpportunityLineItemTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isAfter && Trigger.isDelete) {
        OpportunityLineItemTriggerHandler.handleAfterDelete(Trigger.oldMap);
    }
}
