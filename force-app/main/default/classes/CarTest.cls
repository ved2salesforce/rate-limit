/**
 * Test class for the Car__c custom object.
 * Validates CRUD operations and FLS checks on the Car__c object.
 *
 * @description WI-000010: Create custom object Car with standard fields only
 */
@IsTest
private class CarTest {

    /**
     * Verifies that the running user has Create, Read, Update, and Delete
     * permissions on Car__c and that the Name field is accessible (FLS).
     */
    @IsTest
    static void testCrudAndFlsPermissions() {
        // CRUD checks
        System.assert(
            Schema.sObjectType.Car__c.isCreateable(),
            'Expected the running user to have Create permission on Car__c'
        );
        System.assert(
            Schema.sObjectType.Car__c.isAccessible(),
            'Expected the running user to have Read permission on Car__c'
        );
        System.assert(
            Schema.sObjectType.Car__c.isUpdateable(),
            'Expected the running user to have Update permission on Car__c'
        );
        System.assert(
            Schema.sObjectType.Car__c.isDeletable(),
            'Expected the running user to have Delete permission on Car__c'
        );

        // FLS check on the Name (record name) field
        Schema.DescribeFieldResult nameField =
            Schema.sObjectType.Car__c.fields.Name;
        System.assert(
            nameField.isAccessible(),
            'Expected the Name field to be readable'
        );
        System.assert(
            nameField.isCreateable(),
            'Expected the Name field to be createable'
        );
        System.assert(
            nameField.isUpdateable(),
            'Expected the Name field to be updateable'
        );
    }

    /**
     * Tests creating a Car__c record after verifying CRUD/FLS.
     */
    @IsTest
    static void testCreateCar() {
        // Guard: skip if permissions not available
        if (!Schema.sObjectType.Car__c.isCreateable() ||
            !Schema.sObjectType.Car__c.fields.Name.isCreateable()) {
            return;
        }

        Test.startTest();
        Car__c car = new Car__c(Name = 'Test Car');
        insert car;
        Test.stopTest();

        // Read back and validate
        if (Schema.sObjectType.Car__c.isAccessible() &&
            Schema.sObjectType.Car__c.fields.Name.isAccessible()) {
            Car__c retrieved = [
                SELECT Id, Name
                FROM Car__c
                WHERE Id = :car.Id
                LIMIT 1
            ];
            System.assertEquals('Test Car', retrieved.Name,
                'Car Name should match the inserted value');
        }
    }

    /**
     * Tests updating a Car__c record after verifying CRUD/FLS.
     */
    @IsTest
    static void testUpdateCar() {
        if (!Schema.sObjectType.Car__c.isCreateable() ||
            !Schema.sObjectType.Car__c.isUpdateable() ||
            !Schema.sObjectType.Car__c.fields.Name.isCreateable() ||
            !Schema.sObjectType.Car__c.fields.Name.isUpdateable()) {
            return;
        }

        Car__c car = new Car__c(Name = 'Original Name');
        insert car;

        Test.startTest();
        car.Name = 'Updated Name';
        update car;
        Test.stopTest();

        if (Schema.sObjectType.Car__c.isAccessible() &&
            Schema.sObjectType.Car__c.fields.Name.isAccessible()) {
            Car__c updated = [
                SELECT Id, Name
                FROM Car__c
                WHERE Id = :car.Id
                LIMIT 1
            ];
            System.assertEquals('Updated Name', updated.Name,
                'Car Name should reflect the update');
        }
    }

    /**
     * Tests deleting a Car__c record after verifying CRUD.
     */
    @IsTest
    static void testDeleteCar() {
        if (!Schema.sObjectType.Car__c.isCreateable() ||
            !Schema.sObjectType.Car__c.isDeletable() ||
            !Schema.sObjectType.Car__c.fields.Name.isCreateable()) {
            return;
        }

        Car__c car = new Car__c(Name = 'Car To Delete');
        insert car;
        Id carId = car.Id;

        Test.startTest();
        delete car;
        Test.stopTest();

        List<Car__c> remaining = [
            SELECT Id FROM Car__c WHERE Id = :carId LIMIT 1
        ];
        System.assertEquals(0, remaining.size(),
            'Car__c record should have been deleted');
    }
}
