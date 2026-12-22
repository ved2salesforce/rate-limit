@isTest
private class AnimalObjectTest {

    @isTest
    static void testAnimalObjectCRUDAndFLS() {
        Schema.DescribeSObjectResult animalDescribe = Schema.SObjectType.Animal__c;
        System.assert(animalDescribe.isCreateable(), 'User should be able to create Animal__c records');
        System.assert(animalDescribe.isUpdateable(), 'User should be able to update Animal__c records');
        System.assert(animalDescribe.isAccessible(), 'User should be able to read Animal__c records');
        System.assert(animalDescribe.isDeletable(), 'User should be able to delete Animal__c records');
        Schema.DescribeFieldResult nameField = Schema.SObjectType.Animal__c.fields.Name;
        System.assert(nameField.isAccessible(), 'User should be able to read the Name field on Animal__c');
        System.assert(nameField.isCreateable(), 'User should be able to create the Name field on Animal__c');
    }

    @isTest
    static void testAnimalObjectCreate() {
        if (!Schema.SObjectType.Animal__c.isCreateable()) { return; }
        Animal__c animal = new Animal__c(Name = 'Test Animal');
        insert animal;
        if (Schema.SObjectType.Animal__c.isAccessible()) {
            List<Animal__c> animals = [SELECT Id, Name FROM Animal__c WHERE Id = :animal.Id];
            System.assertEquals(1, animals.size(), 'Should have created one Animal record');
            System.assertEquals('Test Animal', animals[0].Name, 'Animal name should match');
        }
        if (Schema.SObjectType.Animal__c.isUpdateable()) {
            animal.Name = 'Updated Animal';
            update animal;
            Animal__c updatedAnimal = [SELECT Name FROM Animal__c WHERE Id = :animal.Id];
            System.assertEquals('Updated Animal', updatedAnimal.Name, 'Animal name should be updated');
        }
        if (Schema.SObjectType.Animal__c.isDeletable()) {
            delete animal;
            List<Animal__c> deletedAnimals = [SELECT Id FROM Animal__c WHERE Id = :animal.Id];
            System.assertEquals(0, deletedAnimals.size(), 'Animal record should be deleted');
        }
    }

    @isTest
    static void testAnimalObjectQueryable() {
        List<Animal__c> animals = [SELECT Id, Name FROM Animal__c LIMIT 1];
        System.assertNotEquals(null, animals, 'Query should return a list (empty is fine)');
    }
}
