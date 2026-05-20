import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import searchTickets from '@salesforce/apex/HelpDeskTicketListController.searchTickets';
import assignToMe from '@salesforce/apex/HelpDeskCaseActionsController.assignToMe';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLS = [
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View', name: 'view' },
                { label: 'Assign to me', name: 'assign' }
            ]
        }
    },
    { label: 'Number', fieldName: 'caseUrl', type: 'url', typeAttributes: { label: { fieldName: 'caseNumber' }, target: '_self' } },
    { label: 'Subject', fieldName: 'subject', wrapText: true },
    { label: 'Status', fieldName: 'status' },
    { label: 'Priority', fieldName: 'priority' },
    { label: 'Category', fieldName: 'category' },
    { label: 'SLA', fieldName: 'slaStatus' },
    { label: 'Escalated', fieldName: 'escalated', type: 'boolean' }
];

const CATEGORY_OPTIONS = [
    { label: 'Any', value: '' },
    { label: 'IT', value: 'IT' },
    { label: 'HR', value: 'HR' },
    { label: 'Facilities', value: 'Facilities' },
    { label: 'General', value: 'General' }
];

const SLA_OPTIONS = [
    { label: 'Any', value: '' },
    { label: 'On Track', value: 'On_Track' },
    { label: 'At Risk', value: 'At_Risk' },
    { label: 'Breached', value: 'Breached' }
];

export default class HelpDeskTicketList extends NavigationMixin(LightningElement) {
    columns = COLS;
    categoryOptions = CATEGORY_OPTIONS;
    slaOptions = SLA_OPTIONS;

    @track rows = [];
    searchKey = '';
    category = '';
    slaStatus = '';
    escalatedOnly = false;
    myTicketsOnly = false;
    loading = false;
    errorList = [];

    connectedCallback() {
        this.runSearch();
    }

    handleSearchKey(event) {
        this.searchKey = event.target.value;
    }

    handleCategory(event) {
        this.category = event.detail.value;
    }

    handleSla(event) {
        this.slaStatus = event.detail.value;
    }

    handleEscalated(event) {
        this.escalatedOnly = event.target.checked;
    }

    handleMine(event) {
        this.myTicketsOnly = event.target.checked;
    }

    runSearch() {
        this.loading = true;
        this.errorList = [];
        searchTickets({
            searchKey: this.searchKey,
            statuses: null,
            priorities: null,
            category: this.category || null,
            slaStatus: this.slaStatus || null,
            escalatedOnly: this.escalatedOnly,
            myTicketsOnly: this.myTicketsOnly,
            rowLimit: 75
        })
            .then((data) => {
                this.rows = (data || []).map((row) => ({
                    ...row,
                    caseUrl: `/${row.id}`
                }));
            })
            .catch((error) => {
                this.rows = [];
                this.errorList = [this.reduceError(error)];
            })
            .finally(() => {
                this.loading = false;
            });
    }

    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;
        if (action.name === 'view') {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: row.id,
                    objectApiName: 'Case',
                    actionName: 'view'
                }
            });
        } else if (action.name === 'assign') {
            assignToMe({ caseId: row.id })
                .then((result) => {
                    if (result.success) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Assigned',
                                message: result.message,
                                variant: 'success'
                            })
                        );
                        this.runSearch();
                        return;
                    }
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Could not assign',
                            message: result.message,
                            variant: 'error'
                        })
                    );
                })
                .catch((error) => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: this.reduceError(error),
                            variant: 'error'
                        })
                    );
                });
        }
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
