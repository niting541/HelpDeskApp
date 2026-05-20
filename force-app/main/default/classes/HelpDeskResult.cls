/**
 * Standard LWC response wrapper for imperative Apex calls.
 */
public inherited sharing class HelpDeskResult {
    @AuraEnabled public Boolean success;
    @AuraEnabled public String message;
    @AuraEnabled public Id recordId;

    public static HelpDeskResult ok(String message, Id recordId) {
        HelpDeskResult r = new HelpDeskResult();
        r.success = true;
        r.message = message;
        r.recordId = recordId;
        return r;
    }

    public static HelpDeskResult fail(String message) {
        HelpDeskResult r = new HelpDeskResult();
        r.success = false;
        r.message = message;
        return r;
    }
}
