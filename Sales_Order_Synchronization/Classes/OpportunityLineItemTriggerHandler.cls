public class OpportunityLineItemTriggerHandler {

    public static void handleAfterInsert(List<OpportunityLineItem> insertedLineItems) {
        if (insertedLineItems == null || insertedLineItems.isEmpty()) {
            return;
        }

        Set<Id> opportunityIds = new Set<Id>();
        Set<String> lineItemIds = new Set<String>();
        for (OpportunityLineItem lineItem : insertedLineItems) {
            opportunityIds.add(lineItem.OpportunityId);
            lineItemIds.add(String.valueOf(lineItem.Id));
        }

        Map<Id, Id> orderIdByOpportunityId = new Map<Id, Id>();
        for (Sales_Order__c order : [
            SELECT Id, Opportunity__c
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ]) {
            orderIdByOpportunityId.put(order.Opportunity__c, order.Id);
        }

        Set<String> existingLineItemIds = new Set<String>();
        for (Sales_Order_Line__c orderLine : [
            SELECT Opportunity_Line_Item_Id__c
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c IN :lineItemIds
        ]) {
            existingLineItemIds.add(orderLine.Opportunity_Line_Item_Id__c);
        }

        List<Sales_Order_Line__c> orderLinesToCreate = new List<Sales_Order_Line__c>();
        for (OpportunityLineItem lineItem : insertedLineItems) {
            String lineItemId = String.valueOf(lineItem.Id);
            Id parentOrderId = orderIdByOpportunityId.get(lineItem.OpportunityId);

            if (parentOrderId != null && !existingLineItemIds.contains(lineItemId)) {
                orderLinesToCreate.add(
                    mapLineItemToOrderLine(lineItem, new Sales_Order_Line__c(Sales_Order__c = parentOrderId))
                );
            }
        }

        if (!orderLinesToCreate.isEmpty()) {
            insert orderLinesToCreate;
        }
    }

    public static void handleAfterUpdate(List<OpportunityLineItem> updatedLineItems, Map<Id, OpportunityLineItem> oldLineItemMap) {
        if (updatedLineItems == null || updatedLineItems.isEmpty()) {
            return;
        }

        Set<Id> opportunityIds = new Set<Id>();
        Set<String> lineItemIds = new Set<String>();
        for (OpportunityLineItem lineItem : updatedLineItems) {
            opportunityIds.add(lineItem.OpportunityId);
            lineItemIds.add(String.valueOf(lineItem.Id));
        }

        Map<Id, Id> orderIdByOpportunityId = new Map<Id, Id>();
        for (Sales_Order__c order : [
            SELECT Id, Opportunity__c
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ]) {
            orderIdByOpportunityId.put(order.Opportunity__c, order.Id);
        }

        Map<String, Sales_Order_Line__c> orderLinesByLineItemId = new Map<String, Sales_Order_Line__c>();
        for (Sales_Order_Line__c orderLine : [
            SELECT Id, Sales_Order__c, Opportunity_Line_Item_Id__c, Quantity__c, Unit_Price__c, Total_Price__c
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c IN :lineItemIds
        ]) {
            orderLinesByLineItemId.put(orderLine.Opportunity_Line_Item_Id__c, orderLine);
        }

        List<Sales_Order_Line__c> orderLinesToUpsert = new List<Sales_Order_Line__c>();
        for (OpportunityLineItem lineItem : updatedLineItems) {
            String lineItemId = String.valueOf(lineItem.Id);
            Sales_Order_Line__c existingOrderLine = orderLinesByLineItemId.get(lineItemId);

            if (existingOrderLine != null) {
                orderLinesToUpsert.add(mapLineItemToOrderLine(lineItem, existingOrderLine));
            } else {
                Id parentOrderId = orderIdByOpportunityId.get(lineItem.OpportunityId);
                if (parentOrderId != null) {
                    orderLinesToUpsert.add(
                        mapLineItemToOrderLine(lineItem, new Sales_Order_Line__c(Sales_Order__c = parentOrderId))
                    );
                }
            }
        }

        if (!orderLinesToUpsert.isEmpty()) {
            upsert orderLinesToUpsert;
        }
    }

    public static void handleAfterDelete(Map<Id, OpportunityLineItem> oldLineItemMap) {
        if (oldLineItemMap == null || oldLineItemMap.isEmpty()) {
            return;
        }

        Set<String> deletedLineItemIds = new Set<String>();
        for (Id lineItemId : oldLineItemMap.keySet()) {
            deletedLineItemIds.add(String.valueOf(lineItemId));
        }

        List<Sales_Order_Line__c> orderLinesToDelete = [
            SELECT Id
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c IN :deletedLineItemIds
        ];

        if (!orderLinesToDelete.isEmpty()) {
            delete orderLinesToDelete;
        }
    }

    private static Sales_Order_Line__c mapLineItemToOrderLine(OpportunityLineItem lineItem, Sales_Order_Line__c orderLine) {
        orderLine.Opportunity_Line_Item_Id__c = String.valueOf(lineItem.Id);
        orderLine.Quantity__c = lineItem.Quantity;
        orderLine.Unit_Price__c = lineItem.UnitPrice;
        orderLine.Total_Price__c = lineItem.TotalPrice;
        return orderLine;
    }
}
