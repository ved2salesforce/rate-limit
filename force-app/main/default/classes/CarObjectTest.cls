/**
 * Test class for Car__c custom object.
 * Verifies the object exists, validates CRUD and FLS access.
 * WI-000016: Add Car__c custom object with standard fields only.
 */
@isTest
private class CarObjectTest {

    /**
     * Verifies CRUD permissions: insert, query, update, delete on Car__c.
     */
    @isTest
    static void testCarObjectCRUD() {
        // Verify Insert permission
        System.assert(Schema.SObjectType.Car__c.isCreateable(), 'Car__c should be createable');
        // Verify Read permission
        System.assert(Schema.SObjectType.Car__c.isAccessible(), 'Car__c should be accessible');
        // Verify Update permission
        System.assert(Schema.SObjectType.Car__c.isUpdateable(), 'Car__c should be updateable');
        // Verify Delete permission
        System.assert(Schema.SObjectType.Car__c.isDeletable(), 'Car__c should be deletable');

        // Create a Car record
        Car__c car = new Car__c(Name = 'Test Car');
        insert car;

        // Query the record
        Car__c queriedCar = [SELECT Id, Name FROM Car__c WHERE Id = :car.Id LIMIT 1];
        System.assertEquals('Test Car', queriedCar.Name, 'Car Name should match');

        // Update the record
        queriedCar.Name = 'Updated Car';
        update queriedCar;

        Car__c updatedCar = [SELECT Id, Name FROM Car__c WHERE Id = :queriedCar.Id LIMIT 1];
        System.assertEquals('Updated Car', updatedCar.Name, 'Car Name should be updated');

        // Delete the record
        delete updatedCar;

        List<Car__c> deletedCars = [SELECT Id FROM Car__c WHERE Id = :updatedCar.Id];
        System.assertEquals(0, deletedCars.size(), 'Car record should be deleted');
    }

    /**
     * Verifies FLS on the Name field of Car__c.
     */
    @isTest
    static void testCarNameFieldFLS() {
        Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Car__c.fields.getMap();
        Schema.SObjectField nameField = fieldMap.get('Name');
        System.assertNotEquals(null, nameField, 'Car__c.Name field should exist');

        Schema.DescribeFieldResult dfr = nameField.getDescribe();
        System.assert(dfr.isAccessible(), 'Car__c.Name field should be accessible');
        System.assert(dfr.isCreateable(), 'Car__c.Name field should be createable');
        System.assert(dfr.isUpdateable(), 'Car__c.Name field should be updateable');
    }

    /**
     * Verifies the Car__c object describe metadata.
     */
    @isTest
    static void testCarObjectDescribe() {
        Schema.DescribeSObjectResult describe = Car__c.SObjectType.getDescribe();
        System.assertEquals('Car__c', describe.getName(), 'Object API name should be Car__c');
        System.assertEquals('Car', describe.getLabel(), 'Object label should be Car');
        System.assertEquals('Cars', describe.getLabelPlural(), 'Object plural label should be Cars');
        System.assert(describe.isCreateable(), 'Car__c should be createable');
        System.assert(describe.isAccessible(), 'Car__c should be accessible');
    }
}
