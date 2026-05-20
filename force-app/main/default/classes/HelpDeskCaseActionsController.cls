public inherited sharing class HelpDeskCaseActionsController {
    @AuraEnabled
    public static HelpDeskResult assignToMe(Id caseId) {
        if (caseId == null) {
            return HelpDeskResult.fail('Case Id is required.');
        }
        if (!Case.SObjectType.getDescribe().isUpdateable()) {
            return HelpDeskResult.fail('You cannot update Cases.');
        }
        Case c = new Case(Id = caseId, OwnerId = UserInfo.getUserId());
        try {
            update c;
            return HelpDeskResult.ok('Assigned to you', caseId);
        } catch (Exception e) {
            return HelpDeskResult.fail(e.getMessage());
        }
    }

    @AuraEnabled
    public static HelpDeskResult setEscalated(Id caseId, Boolean escalated) {
        if (caseId == null) {
            return HelpDeskResult.fail('Case Id is required.');
        }
        if (!Case.SObjectType.getDescribe().isUpdateable()) {
            return HelpDeskResult.fail('You cannot update Cases.');
        }
        Case c = new Case(Id = caseId, HD_Escalated__c = escalated == true);
        try {
            update c;
            return HelpDeskResult.ok(escalated ? 'Escalated' : 'Escalation cleared', caseId);
        } catch (Exception e) {
            return HelpDeskResult.fail(e.getMessage());
        }
    }

    @AuraEnabled
    public static HelpDeskResult resolveCase(Id caseId, String resolutionSummary) {
        if (caseId == null) {
            return HelpDeskResult.fail('Case Id is required.');
        }
        if (!Case.SObjectType.getDescribe().isUpdateable()) {
            return HelpDeskResult.fail('You cannot update Cases.');
        }
        Case c = new Case(
            Id = caseId,
            Status = 'Closed',
            HD_Resolution_Summary__c = resolutionSummary
        );
        try {
            update c;
            return HelpDeskResult.ok('Case resolved', caseId);
        } catch (DmlException e) {
            return HelpDeskResult.fail(e.getDmlMessage(0));
        } catch (Exception e) {
            return HelpDeskResult.fail(e.getMessage());
        }
    }

    @AuraEnabled
    public static HelpDeskResult reopenCase(Id caseId) {
        if (caseId == null) {
            return HelpDeskResult.fail('Case Id is required.');
        }
        if (!Case.SObjectType.getDescribe().isUpdateable()) {
            return HelpDeskResult.fail('You cannot update Cases.');
        }
        Case c = new Case(Id = caseId, Status = 'New');
        try {
            update c;
            return HelpDeskResult.ok('Case reopened', caseId);
        } catch (DmlException e) {
            return HelpDeskResult.fail(e.getDmlMessage(0));
        } catch (Exception e) {
            return HelpDeskResult.fail(e.getMessage());
        }
    }
}
