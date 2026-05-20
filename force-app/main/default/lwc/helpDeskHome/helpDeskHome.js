import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getKpiPayload from '@salesforce/apex/HelpDeskHomeController.getKpiPayload';

const COLS = [
    { label: 'Number', fieldName: 'caseUrl', type: 'url', typeAttributes: { label: { fieldName: 'caseNumber' }, target: '_self' }, hideDefaultActions: true },
    { label: 'Subject', fieldName: 'subject', wrapText: true },
    { label: 'Status', fieldName: 'status' },
    { label: 'Priority', fieldName: 'priority' },
    { label: 'SLA', fieldName: 'slaStatus' },
    { label: 'Due', fieldName: 'slaDue', type: 'date', typeAttributes: { month: 'short', day: '2-digit', hour: '2-digit', minute: '2-digit' } }
];

export default class HelpDeskHome extends LightningElement {
    wiredKpiResult;
    kpis;
    errorList = [];
    columns = COLS;

    @wire(getKpiPayload)
    wiredKpis(result) {
        this.wiredKpiResult = result;
        const { data, error } = result;
        if (data) {
            this.kpis = data;
            this.errorList = [];
        } else if (error) {
            this.kpis = null;
            this.errorList = [this.reduceError(error)];
        }
    }

    get kpiCards() {
        if (!this.kpis) {
            return [];
        }
        const p = this.kpis;
        return [
            { id: 'open', label: 'Open tickets', value: p.openCount },
            { id: 'mine', label: 'My open', value: p.myOpenCount },
            { id: 'overdue', label: 'SLA overdue', value: p.overdueCount },
            { id: 'esc', label: 'Escalated', value: p.escalatedCount },
            { id: 'br', label: 'SLA breached', value: p.breachedCount }
        ];
    }

    get recentRows() {
        if (!this.kpis || !this.kpis.recentTickets) {
            return [];
        }
        return this.kpis.recentTickets.map((row) => ({
            ...row,
            caseUrl: `/${row.id}`
        }));
    }

    get hasRecent() {
        return this.recentRows.length > 0;
    }

    get showSpinner() {
        return !this.kpis && this.errorList.length === 0;
    }

    handleRefresh() {
        return refreshApex(this.wiredKpiResult);
    }

    reduceError(error) {
        if (Array.isArray(error.body)) {
            return error.body.map((e) => e.message).join(', ');
        }
        if (error.body && typeof error.body.message === 'string') {
            return error.body.message;
        }
        return error.message || 'Unknown error';
    }
}
