import { LightningElement, api } from 'lwc';

export default class HelpDeskStatusBadge extends LightningElement {
    @api slaStatus;

    get pillClass() {
        switch (this.slaStatus) {
            case 'On_Track':
                return 'slds-badge slds-theme_success';
            case 'At_Risk':
                return 'slds-badge slds-theme_warning';
            case 'Breached':
                return 'slds-badge slds-theme_error';
            default:
                return 'slds-badge';
        }
    }

    get label() {
        if (!this.slaStatus) {
            return '—';
        }
        return this.slaStatus.replaceAll('_', ' ');
    }
}
