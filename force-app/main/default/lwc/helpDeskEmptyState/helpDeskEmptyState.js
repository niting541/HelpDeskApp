import { LightningElement, api } from 'lwc';

export default class HelpDeskEmptyState extends LightningElement {
    @api titleText;
    @api hint;
}
