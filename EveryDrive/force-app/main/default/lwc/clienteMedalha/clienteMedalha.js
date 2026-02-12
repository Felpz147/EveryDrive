import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getMedalhaUrl from '@salesforce/apex/ClienteMedalhaController.getMedalhaUrl';

const FIELDS = [
    'Account.Name',
    'Account.Tipo_de_Cliente__c'
];

export default class ClienteMedalha extends LightningElement {

    @api recordId;

    nomeCliente;
    tipoCliente;
    medalhaUrl;


    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredAccount({ data, error }) {
        if (data) {
            this.nomeCliente = data.fields.Name.value;
            this.tipoCliente = data.fields.Tipo_de_Cliente__c.value;
        } else if (error) {
            console.error('Erro ao buscar Account', error);
        }
    }


    @wire(getMedalhaUrl, { tipoCliente: '$tipoCliente' })
    wiredMedalha({ data, error }) {
        if (data) {
            this.medalhaUrl = data;
        } else if (error) {
            console.error('Erro ao buscar medalha', error);
        }
    }
}
