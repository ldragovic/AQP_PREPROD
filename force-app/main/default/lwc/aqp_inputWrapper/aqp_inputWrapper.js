import { LightningElement, api } from 'lwc';

export default class Aqp_inputWrapper extends LightningElement {
    @api label;
    @api value;
    @api required;
    @api paramId;

    handleChange(event) {
        this.dispatchEvent(
            new CustomEvent('valuechange', {
                detail: {
                    id: this.paramId,
                    value: event.target.value
                }
            })
        );
    }
}