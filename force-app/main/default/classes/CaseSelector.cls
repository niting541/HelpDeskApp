/**
 * Centralized Case SOQL for Help Desk features (sharing enforced via inherited sharing on callers).
 */
public inherited sharing class CaseSelector {
    private static final String BASE_FIELDS =
        'Id, CaseNumber, Subject, Status, Priority, OwnerId, Owner.Name, ' +
        'Contact.Name, HD_Category__c, HD_Subcategory__c, HD_Escalated__c, ' +
        'HD_SLA_Due__c, HD_SLA_Status__c, IsClosed, CreatedDate';

    public static List<Case> selectByIds(Set<Id> caseIds) {
        if (caseIds == null || caseIds.isEmpty()) {
            return new List<Case>();
        }
        String soql = 'SELECT ' + BASE_FIELDS + ' FROM Case WHERE Id IN :caseIds';
        List<Case> rows = Database.query(soql);
        return rows;
    }

    public static List<Case> searchTickets(
        String searchKey,
        List<String> statuses,
        List<String> priorities,
        String category,
        String slaStatus,
        Boolean escalatedOnly,
        Boolean myTicketsOnly,
        Integer rowLimit
    ) {
        Integer lim = rowLimit == null || rowLimit < 1 ? 50 : Math.min(rowLimit, 200);
        Id currentUserId = UserInfo.getUserId();
        String soql = 'SELECT ' + BASE_FIELDS + ' FROM Case WHERE Id != null';

        if (String.isNotBlank(searchKey)) {
            String key = String.escapeSingleQuotes(searchKey.trim());
            soql += ' AND (CaseNumber LIKE \'%' + key + '%\' OR Subject LIKE \'%' + key + '%\')';
        }
        if (statuses != null && !statuses.isEmpty()) {
            soql += ' AND Status IN :statuses';
        }
        if (priorities != null && !priorities.isEmpty()) {
            soql += ' AND Priority IN :priorities';
        }
        if (String.isNotBlank(category)) {
            soql += ' AND HD_Category__c = :category';
        }
        if (String.isNotBlank(slaStatus)) {
            soql += ' AND HD_SLA_Status__c = :slaStatus';
        }
        if (escalatedOnly == true) {
            soql += ' AND HD_Escalated__c = true';
        }
        if (myTicketsOnly == true) {
            soql += ' AND OwnerId = :currentUserId';
        }
        soql += ' ORDER BY CreatedDate DESC LIMIT ' + lim;

        List<Case> rows = Database.query(soql);
        return rows;
    }
}
