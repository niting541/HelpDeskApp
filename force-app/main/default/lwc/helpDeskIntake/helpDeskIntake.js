import { LightningElement, track } from 'lwc';
import createTicket from '@salesforce/apex/HelpDeskIntakeController.createTicket';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

const CATEGORY_OPTIONS = [
    { label: 'IT', value: 'IT' },
    { label: 'HR', value: 'HR' },
    { label: 'Facilities', value: 'Facilities' },
    { label: 'General', value: 'General' }
];

const PRIORITY_OPTIONS = [
    { label: 'High', value: 'High' },
    { label: 'Medium', value: 'Medium' },
    { label: 'Low', value: 'Low' }
];

export default class HelpDeskIntake extends NavigationMixin(LightningElement) {
    categoryOptions = CATEGORY_OPTIONS;
    priorityOptions = PRIORITY_OPTIONS;

    subject = '';
    description = '';
    category = 'General';
    subcategory = '';
    priority = 'Medium';
    @track contactId;

    @track saving = false;

    handleSubject(event) {
        this.subject = event.target.value;
    }

    handleDescription(event) {
        this.description = event.target.value;
    }

    handleCategory(event) {
        this.category = event.detail.value;
    }

    handleSubcategory(event) {
        this.subcategory = event.target.value;
    }

    handlePriority(event) {
        this.priority = event.detail.value;
    }

    handleContact(event) {
        this.contactId = event.detail.recordId;
    }

    handleSubmit() {
        if (!this.subject || !this.subject.trim()) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Validation',
                    message: 'Subject is required.',
                    variant: 'warning'
                })
            );
            return;
        }
        this.saving = true;
        createTicket({
            subject: this.subject.trim(),
            description: this.description,
            category: this.category,
            subcategory: this.subcategory,
            priority: this.priority,
            contactId: this.contactId || null
        })
            .then((result) => {
                if (result.success) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Created',
                            message: result.message,
                            variant: 'success'
                        })
                    );
                    this[NavigationMixin.Navigate]({
                        type: 'standard__recordPage',
                        attributes: {
                            recordId: result.recordId,
                            objectApiName: 'Case',
                            actionName: 'view'
                        }
                    });
                    this.reset();
                } else {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Could not create',
                            message: result.message,
                            variant: 'error'
                        })
                    );
                }
            })
            .catch((error) => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error.body ? error.body.message : error.message,
                        variant: 'error'
                    })
                );
            })
            .finally(() => {
                this.saving = false;
            });
    }

    reset() {
        this.subject = '';
        this.description = '';
        this.subcategory = '';
        this.contactId = undefined;
    }
}
