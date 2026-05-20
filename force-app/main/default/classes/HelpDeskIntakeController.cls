public inherited sharing class HelpDeskIntakeController {
    @AuraEnabled
    public static HelpDeskResult createTicket(
        String subject,
        String description,
        String category,
        String subcategory,
        String priority,
        Id contactId
    ) {
        if (!Case.SObjectType.getDescribe().isCreateable()) {
            return HelpDeskResult.fail('You cannot create Cases.');
        }
        if (String.isBlank(subject)) {
            return HelpDeskResult.fail('Subject is required.');
        }

        Case c = new Case();
        c.Subject = subject;
        c.Description = description;
        c.HD_Category__c = category;
        c.HD_Subcategory__c = subcategory;
        c.Priority = String.isBlank(priority) ? 'Medium' : priority;
        c.Origin = 'Web';
        c.Status = 'New';
        if (contactId != null) {
            c.ContactId = contactId;
        }

        try {
            insert c;
            return HelpDeskResult.ok('Case created', c.Id);
        } catch (DmlException e) {
            return HelpDeskResult.fail(e.getDmlMessage(0));
        } catch (Exception e) {
            return HelpDeskResult.fail(e.getMessage());
        }
    }
}
