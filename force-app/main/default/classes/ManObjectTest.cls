@isTest
private class ManObjectTest {
    
    @isTest
    static void testManObjectCRUDAndFLS() {
        Schema.DescribeSObjectResult manDescribe = Schema.SObjectType.Man__c;
        System.assert(manDescribe.isCreateable(), 'User should be able to create Man__c records');
        System.assert(manDescribe.isUpdateable(), 'User should be able to update Man__c records');
        System.assert(manDescribe.isAccessible(), 'User should be able to read Man__c records');
        System.assert(manDescribe.isDeletable(), 'User should be able to delete Man__c records');
        Schema.DescribeFieldResult nameField = Schema.SObjectType.Man__c.fields.Name;
        System.assert(nameField.isAccessible(), 'User should be able to read the Name field on Man__c');
        System.assert(nameField.isCreateable(), 'User should be able to create the Name field on Man__c');
    }
    
    @isTest
    static void testManObjectCreate() {
        if (!Schema.SObjectType.Man__c.isCreateable()) { return; }
        Man__c man = new Man__c(Name = 'Test Man');
        insert man;
        if (Schema.SObjectType.Man__c.isAccessible()) {
            List<Man__c> men = [SELECT Id, Name FROM Man__c WHERE Id = :man.Id];
            System.assertEquals(1, men.size(), 'Should have created one Man record');
            System.assertEquals('Test Man', men[0].Name, 'Man name should match');
        }
        if (Schema.SObjectType.Man__c.isUpdateable()) {
            man.Name = 'Updated Man';
            update man;
            Man__c updatedMan = [SELECT Name FROM Man__c WHERE Id = :man.Id];
            System.assertEquals('Updated Man', updatedMan.Name, 'Man name should be updated');
        }
        if (Schema.SObjectType.Man__c.isDeletable()) {
            delete man;
            List<Man__c> deletedMen = [SELECT Id FROM Man__c WHERE Id = :man.Id];
            System.assertEquals(0, deletedMen.size(), 'Man record should be deleted');
        }
    }
    
    @isTest
    static void testManObjectQueryable() {
        List<Man__c> men = [SELECT Id, Name FROM Man__c LIMIT 1];
        System.assertNotEquals(null, men, 'Query should return a list (empty is fine)');
    }
}
