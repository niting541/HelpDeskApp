@IsTest
private class HelpDeskSuiteTest {
    @IsTest
    static void insertCase_appliesSlaFromDefaultPolicy() {
        Case c = baseCase();
        c.HD_Category__c = 'General';
        c.Priority = 'Medium';
        CaseSLAService.applySla(new List<Case>{ c }, null, true);

        Test.startTest();
        insert c;
        Test.stopTest();

        c = [SELECT HD_SLA_Due__c, HD_SLA_Status__c FROM Case WHERE Id = :c.Id];
        System.assertNotEquals(null, c.HD_SLA_Due__c, 'SLA due should be populated');
        System.assert(
            c.HD_SLA_Due__c > System.now().addMinutes(2000),
            'Default policy should be ~2880 minutes'
        );
    }

    @IsTest
    static void insertCase_itHighUsesShorterSlaWindow() {
        Case c = baseCase();
        c.HD_Category__c = 'IT';
        c.Priority = 'High';
        CaseSLAService.applySla(new List<Case>{ c }, null, true);

        Test.startTest();
        insert c;
        Test.stopTest();

        c = [SELECT HD_SLA_Due__c FROM Case WHERE Id = :c.Id];
        System.assert(
            c.HD_SLA_Due__c <= System.now().addMinutes(300),
            'IT + High CMDT should use 240 minute window'
        );
    }

    @IsTest
    static void homeController_returnsPayload() {
        Case c = baseCase();
        CaseSLAService.applySla(new List<Case>{ c }, null, true);
        insert c;

        Test.startTest();
        HelpDeskHomeController.KpiPayload p = HelpDeskHomeController.getKpiPayload();
        Test.stopTest();

        System.assertNotEquals(null, p);
        System.assert(p.openCount >= 1);
        System.assertNotEquals(null, p.recentTickets);
    }

    @IsTest
    static void listController_searchTickets() {
        Case c = baseCase();
        c.HD_Category__c = 'General';
        CaseSLAService.applySla(new List<Case>{ c }, null, true);
        insert c;

        Test.startTest();
        List<HelpDeskTicketDTO> rows = HelpDeskTicketListController.searchTickets(
            null,
            null,
            null,
            'General',
            null,
            false,
            false,
            25
        );
        Test.stopTest();

        System.assert(!rows.isEmpty());
    }

    @IsTest
    static void intake_createsCase() {
        Test.startTest();
        HelpDeskResult r = HelpDeskIntakeController.createTicket(
            'Unit test intake',
            'Description body',
            'IT',
            'Laptop',
            'Medium',
            null
        );
        Test.stopTest();

        System.assertEquals(true, r.success, r.message);
        System.assertNotEquals(null, r.recordId);
    }

    @IsTest
    static void sla_recalculatesWhenCategoryAndPriorityChange() {
        Case c = baseCase();
        c.HD_Category__c = 'General';
        c.Priority = 'Medium';
        CaseSLAService.applySla(new List<Case>{ c }, null, true);
        insert c;

        Case toUpdate = [
            SELECT
                Id,
                IsClosed,
                CreatedDate,
                HD_Category__c,
                HD_Subcategory__c,
                HD_Escalated__c,
                HD_Resolved_Date__c,
                HD_SLA_Due__c,
                HD_SLA_Status__c,
                Priority,
                Status,
                Subject
            FROM Case
            WHERE Id = :c.Id
        ];
        Case oldSnap = toUpdate.clone(true, true, true, true);

        Test.startTest();
        toUpdate.HD_Category__c = 'IT';
        toUpdate.Priority = 'High';
        CaseSLAService.applySla(new List<Case>{ toUpdate }, new Map<Id, Case>{ toUpdate.Id => oldSnap }, false);
        update toUpdate;
        Test.stopTest();

        toUpdate = [SELECT HD_SLA_Due__c FROM Case WHERE Id = :toUpdate.Id];
        System.assert(
            toUpdate.HD_SLA_Due__c <= System.now().addMinutes(300),
            'After switching to IT + High, SLA window should match CMDT (240 min)'
        );
    }

    private static Case baseCase() {
        Case c = new Case();
        c.Subject = 'Help Desk unit test';
        c.Status = 'New';
        c.Origin = 'Web';
        c.Priority = 'Medium';
        return c;
    }
}
