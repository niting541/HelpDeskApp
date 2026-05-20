/**
 * Loads SLA policy rows from Custom Metadata (cached per transaction).
 */
public inherited sharing class CaseSLARepository {
    private static List<HD_SLA_Policy__mdt> cachedPolicies;

    public static List<HD_SLA_Policy__mdt> getPolicies() {
        if (cachedPolicies == null) {
            cachedPolicies = [
                SELECT DeveloperName, Category__c, Priority__c, Resolution_Minutes__c, At_Risk_Percent__c
                FROM HD_SLA_Policy__mdt
            ];
        }
        return cachedPolicies;
    }
}
