/**
 * Computes Help Desk SLA due datetime and health status from Custom Metadata policies.
 */
public inherited sharing class CaseSLAService {
    public static final String SLA_ON_TRACK = 'On_Track';
    public static final String SLA_AT_RISK = 'At_Risk';
    public static final String SLA_BREACHED = 'Breached';

    public static void applySla(List<Case> newRows, Map<Id, Case> oldMap, Boolean isInsert) {
        if (newRows == null || newRows.isEmpty()) {
            return;
        }
        List<HD_SLA_Policy__mdt> policies = CaseSLARepository.getPolicies();
        Datetime nowTs = System.now();

        for (Case c : newRows) {
            Case old = oldMap == null ? null : oldMap.get(c.Id);

            if (c.IsClosed) {
                c.HD_SLA_Status__c = SLA_ON_TRACK;
                if (old != null && !old.IsClosed && c.HD_Resolved_Date__c == null) {
                    c.HD_Resolved_Date__c = nowTs;
                }
                continue;
            }

            if (old != null && old.IsClosed && !c.IsClosed) {
                c.HD_Resolved_Date__c = null;
            }

            if (shouldRecalcDue(c, old, isInsert)) {
                HD_SLA_Policy__mdt policy = matchPolicy(c, policies);
                Integer minutes = policy != null && policy.Resolution_Minutes__c != null
                    ? Integer.valueOf(policy.Resolution_Minutes__c.intValue())
                    : 2880;
                Datetime start = slaStart(c, isInsert);
                c.HD_SLA_Due__c = start.addMinutes(minutes);
            }

            c.HD_SLA_Status__c = computeStatus(c, nowTs, policies);
        }
    }

    private static Boolean shouldRecalcDue(Case c, Case old, Boolean isInsert) {
        if (isInsert) {
            return true;
        }
        if (old == null) {
            return true;
        }
        if (c.HD_SLA_Due__c == null) {
            return true;
        }
        if (c.HD_Category__c != old.HD_Category__c) {
            return true;
        }
        if (c.Priority != old.Priority) {
            return true;
        }
        if (old.IsClosed && !c.IsClosed) {
            return true;
        }
        return false;
    }

    private static Datetime slaStart(Case c, Boolean isInsert) {
        if (isInsert || c.CreatedDate == null) {
            return System.now();
        }
        return c.CreatedDate;
    }

    private static HD_SLA_Policy__mdt matchPolicy(Case c, List<HD_SLA_Policy__mdt> policies) {
        String cat = String.isBlank(c.HD_Category__c) ? '' : c.HD_Category__c;
        String pri = String.isBlank(c.Priority) ? '' : c.Priority;

        HD_SLA_Policy__mdt best = null;
        Integer bestScore = -1;

        for (HD_SLA_Policy__mdt p : policies) {
            Integer score = scorePolicy(p, cat, pri);
            if (score > bestScore) {
                bestScore = score;
                best = p;
            }
        }
        return best;
    }

    private static Integer scorePolicy(HD_SLA_Policy__mdt p, String cat, String pri) {
        Boolean catWild = isWildcard(p.Category__c);
        Boolean priWild = isWildcard(p.Priority__c);
        Boolean catMatch = catWild || (String.isNotBlank(p.Category__c) && p.Category__c.equals(cat));
        Boolean priMatch = priWild || (String.isNotBlank(p.Priority__c) && p.Priority__c.equals(pri));
        if (!catMatch || !priMatch) {
            return -1;
        }
        Integer score = 0;
        if (!catWild) {
            score += 2;
        }
        if (!priWild) {
            score += 2;
        }
        if (catWild && priWild) {
            score = 1;
        }
        return score;
    }

    private static Boolean isWildcard(String v) {
        return String.isBlank(v) || '*'.equals(v);
    }

    private static String computeStatus(Case c, Datetime nowTs, List<HD_SLA_Policy__mdt> policies) {
        if (c.IsClosed) {
            return SLA_ON_TRACK;
        }
        if (c.HD_SLA_Due__c == null) {
            return SLA_ON_TRACK;
        }
        if (nowTs > c.HD_SLA_Due__c) {
            return SLA_BREACHED;
        }

        HD_SLA_Policy__mdt policy = matchPolicy(c, policies);
        Integer atRisk = 80;
        if (policy != null && policy.At_Risk_Percent__c != null) {
            atRisk = Integer.valueOf(policy.At_Risk_Percent__c.intValue());
        }
        if (atRisk < 1) {
            atRisk = 1;
        }
        if (atRisk > 100) {
            atRisk = 100;
        }

        Datetime start = c.CreatedDate != null ? c.CreatedDate : nowTs;
        Long windowMs = c.HD_SLA_Due__c.getTime() - start.getTime();
        if (windowMs <= 0) {
            return SLA_BREACHED;
        }
        Long windowMin = windowMs / 60000L;
        if (windowMin <= 0) {
            return SLA_BREACHED;
        }
        Integer riskMin = (Integer) (windowMin * atRisk / 100);
        if (riskMin < 1) {
            riskMin = 1;
        }
        Datetime atRiskLine = start.addMinutes(riskMin);
        if (nowTs >= atRiskLine) {
            return SLA_AT_RISK;
        }
        return SLA_ON_TRACK;
    }
}
