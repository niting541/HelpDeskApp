public inherited sharing class HelpDeskTicketListController {
    @AuraEnabled
    public static List<HelpDeskTicketDTO> searchTickets(
        String searchKey,
        List<String> statuses,
        List<String> priorities,
        String category,
        String slaStatus,
        Boolean escalatedOnly,
        Boolean myTicketsOnly,
        Integer rowLimit
    ) {
        if (!Case.SObjectType.getDescribe().isAccessible()) {
            throw new AuraHandledException('You do not have access to Cases.');
        }
        List<Case> rows = CaseSelector.searchTickets(
            searchKey,
            statuses,
            priorities,
            category,
            slaStatus,
            escalatedOnly,
            myTicketsOnly,
            rowLimit
        );
        List<HelpDeskTicketDTO> out = new List<HelpDeskTicketDTO>();
        for (Case c : rows) {
            out.add(new HelpDeskTicketDTO(c));
        }
        return out;
    }
}
