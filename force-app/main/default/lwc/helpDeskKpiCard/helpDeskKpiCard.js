import { LightningElement, api } from 'lwc';

export default class HelpDeskKpiCard extends LightningElement {
    @api label;
    @api value;
    @api sublabel;
}
