public inherited sharing class HelpDeskHomeController {
    public class KpiPayload {
        @AuraEnabled public Integer openCount;
        @AuraEnabled public Integer myOpenCount;
        @AuraEnabled public Integer overdueCount;
        @AuraEnabled public Integer escalatedCount;
        @AuraEnabled public Integer breachedCount;
        @AuraEnabled public List<HelpDeskTicketDTO> recentTickets;
    }

    @AuraEnabled(cacheable = true)
    public static KpiPayload getKpiPayload() {
        if (!Case.SObjectType.getDescribe().isAccessible()) {
            throw new AuraHandledException('You do not have access to Cases.');
        }

        Id userId = UserInfo.getUserId();
        Datetime nowTs = System.now();

        KpiPayload p = new KpiPayload();
        p.openCount = [SELECT COUNT() FROM Case WHERE IsClosed = FALSE];
        p.myOpenCount = [SELECT COUNT() FROM Case WHERE IsClosed = FALSE AND OwnerId = :userId];
        p.overdueCount = [
            SELECT COUNT()
            FROM Case
            WHERE IsClosed = FALSE AND HD_SLA_Due__c != NULL AND HD_SLA_Due__c < :nowTs
        ];
        p.escalatedCount = [SELECT COUNT() FROM Case WHERE IsClosed = FALSE AND HD_Escalated__c = TRUE];
        p.breachedCount = [
            SELECT COUNT()
            FROM Case
            WHERE IsClosed = FALSE AND HD_SLA_Status__c = 'Breached'
        ];

        List<Case> recent = CaseSelector.searchTickets(null, null, null, null, null, false, false, 8);
        p.recentTickets = toDto(recent);
        return p;
    }

    private static List<HelpDeskTicketDTO> toDto(List<Case> rows) {
        List<HelpDeskTicketDTO> out = new List<HelpDeskTicketDTO>();
        for (Case c : rows) {
            out.add(new HelpDeskTicketDTO(c));
        }
        return out;
    }
}
