/**
 * Normalized ticket row for Help Desk LWCs (list, home recent, etc.).
 */
public inherited sharing class HelpDeskTicketDTO {
    @AuraEnabled public Id id;
    @AuraEnabled public String caseNumber;
    @AuraEnabled public String subject;
    @AuraEnabled public String status;
    @AuraEnabled public String priority;
    @AuraEnabled public String ownerName;
    @AuraEnabled public String ownerId;
    @AuraEnabled public String contactName;
    @AuraEnabled public String category;
    @AuraEnabled public String subcategory;
    @AuraEnabled public Boolean escalated;
    @AuraEnabled public Datetime slaDue;
    @AuraEnabled public String slaStatus;
    @AuraEnabled public Boolean isClosed;
    @AuraEnabled public Datetime createdDate;

    public HelpDeskTicketDTO() {
    }

    public HelpDeskTicketDTO(Case c) {
        this.id = c.Id;
        this.caseNumber = c.CaseNumber;
        this.subject = c.Subject;
        this.status = c.Status;
        this.priority = c.Priority;
        this.ownerName = c.Owner != null ? String.valueOf(c.Owner.Name) : null;
        this.ownerId = c.OwnerId;
        this.contactName = c.Contact != null ? c.Contact.Name : null;
        this.category = c.HD_Category__c;
        this.subcategory = c.HD_Subcategory__c;
        this.escalated = c.HD_Escalated__c;
        this.slaDue = c.HD_SLA_Due__c;
        this.slaStatus = c.HD_SLA_Status__c;
        this.isClosed = c.IsClosed;
        this.createdDate = c.CreatedDate;
    }
}
