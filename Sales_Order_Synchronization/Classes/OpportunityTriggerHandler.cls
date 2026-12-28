public class OpportunityTriggerHandler {
    public static void handleAfterInsert(List<Opportunity> insertedOpportunities) {
        if (insertedOpportunities == null || insertedOpportunities.isEmpty()) {
            return;
        }
        
        Set<Id> opportunityIds = new Set<Id>();
        for (Opportunity opp : insertedOpportunities) {
            opportunityIds.add(opp.Id);
        }
        
        Set<Id> opportunitiesWithOrders = new Set<Id>();
        for (Sales_Order__c order : [
            SELECT Opportunity__c
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ]) {
            opportunitiesWithOrders.add(order.Opportunity__c);
        }
        
        List<Sales_Order__c> ordersToCreate = new List<Sales_Order__c>();
        for (Opportunity opp : insertedOpportunities) {
            if (!opportunitiesWithOrders.contains(opp.Id)) {
                ordersToCreate.add(mapOppToSalesOrder(opp, new Sales_Order__c()));
            }
        }
        
        if (!ordersToCreate.isEmpty()) {
            insert ordersToCreate;
        }
    }
    
    public static void handleAfterUpdate(List<Opportunity> updatedOpportunities, Map<Id, Opportunity> oldOpportunityMap) {
        if (updatedOpportunities == null || updatedOpportunities.isEmpty()) {
            return;
        }
        
        Set<Id> opportunityIds = new Set<Id>();
        for (Opportunity opp : updatedOpportunities) {
            opportunityIds.add(opp.Id);
        }
        
        Map<Id, Sales_Order__c> ordersByOpportunityId = new Map<Id, Sales_Order__c>();
        for (Sales_Order__c order : [
            SELECT Id, Opportunity__c, Name, Amount__c, Stage__c, Closed_Date__c
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ]) {
            ordersByOpportunityId.put(order.Opportunity__c, order);
        }
        
        List<Sales_Order__c> ordersToUpsert = new List<Sales_Order__c>();
        for (Opportunity opp : updatedOpportunities) {
            Sales_Order__c existingOrder = ordersByOpportunityId.get(opp.Id);
            if (existingOrder != null) {
                ordersToUpsert.add(mapOppToSalesOrder(opp, existingOrder));
            } else {
                ordersToUpsert.add(mapOppToSalesOrder(opp, new Sales_Order__c()));
            }
        }
        
        if (!ordersToUpsert.isEmpty()) {
            upsert ordersToUpsert;
        }
    }
    
    public static void handleBeforeDelete(Map<Id, Opportunity> oldOpportunityMap) {
    if (oldOpportunityMap == null || oldOpportunityMap.isEmpty()) {
        return;
    }

    List<Sales_Order__c> ordersToDelete = [
        SELECT Id
        FROM Sales_Order__c
        WHERE Opportunity__c IN :oldOpportunityMap.keySet()
    ];

    if (ordersToDelete.isEmpty()) {
        return;
    }

    Set<Id> orderIds = new Set<Id>();
    for (Sales_Order__c order : ordersToDelete) {
        orderIds.add(order.Id);
    }

    List<Sales_Order_Line__c> orderLinesToDelete = [
        SELECT Id
        FROM Sales_Order_Line__c
        WHERE Sales_Order__c IN :orderIds
    ];

    if (!orderLinesToDelete.isEmpty()) {
        delete orderLinesToDelete;
    }

    delete ordersToDelete;
}
    
    private static Sales_Order__c mapOppToSalesOrder(Opportunity opp, Sales_Order__c order) {
        order.Name = opp.Name;
        order.Opportunity__c = opp.Id;
        order.Amount__c = opp.Amount;
        order.Stage__c = opp.StageName;
        order.Closed_Date__c = opp.CloseDate;
        return order;
    }
}
