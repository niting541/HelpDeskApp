import { LightningElement, api } from 'lwc';

export default class HelpDeskErrorPanel extends LightningElement {
    @api errors = [];

    get hasErrors() {
        return Array.isArray(this.errors) && this.errors.length > 0;
    }

    get errorLines() {
        return (this.errors || []).map((text, i) => ({ key: `e${i}`, text }));
    }
}
