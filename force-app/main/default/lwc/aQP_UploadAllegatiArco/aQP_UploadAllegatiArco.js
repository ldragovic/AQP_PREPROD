/**
 * Created by fabriziocitro on 12/02/25.
 */

import {LightningElement, api, track, wire} from 'lwc';
import getChecklistItems from '@salesforce/apex/AQP_UploadDocumentiArcoController.getChecklistItems';
import deleteFile from '@salesforce/apex/AQP_UploadDocumentiArcoController.deleteFile';
import handleFileUpload from '@salesforce/apex/AQP_UploadDocumentiArcoController.handleFileUpload';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { publish, MessageContext } from 'lightning/messageService';
import customAlertsChannel from '@salesforce/messageChannel/AQP_RefreshChannel__c';
import validateFileSize from '@salesforce/apex/AQP_UploadDocumentiArcoController.validateFileSize';



export default class AQP_UploadAllegatiArco extends LightningElement {
    @api recordId; // ID del Case
    @track checklistItems = [];
    isDeleteModalOpen;
    isLoading;
    fileToDelete;
    @wire(MessageContext)
    messageContext;
    @track communityFileUlr = this.getCommunityFileUrl();

    connectedCallback() {
        this.loadChecklistItems();
    }
    

    loadChecklistItems() {
        getChecklistItems({ caseId: this.recordId })
            .then(data => {
                console.log('data: ', data);
                this.checklistItems = data.map(wrapper => ({
                    record: {
                        ...wrapper.item,
                        hasFiles: wrapper.files && wrapper.files.length > 0,
                        showAsterisk: wrapper.item.AQP_Obbligatorio_per_l_accettazione__c === 'Y'

                    },
                    files: wrapper.files || []
                }));
                this.checklistItems.forEach(item => {
                    item.files.forEach(file => {
                        file.communityContFileUrl = this.getCommunityFileUrl(file.contentVersionId);
                    });
                });
                // Forza il ri-rendering con una nuova copia dell'array
                this.checklistItems = [...this.checklistItems];
                console.log('itemList: '+ JSON.stringify(this.checklistItems));
                console.log('itemList: '+ JSON.stringify(this.checklistItems[0].record.Name));



            })
            .catch(error => {
                console.error('Errore nel recupero dati', error);
            });
    }

    handleUpload(event) {
        this.isLoading = true;
        const uploadedFiles = event.detail.files;
        if (uploadedFiles.length > 0) {
            const contentDocumentId = uploadedFiles[0].documentId;
            const contentVersionId = uploadedFiles[0].contentVersionId;
            const dataset = event.target.dataset;
            const idTitolo = dataset.idTitolo;
            const idClasse = dataset.idClasse;
            const nomeDocumento = dataset.idNomedocumento;
            const caseId = this.recordId;
            validateFileSize({ contentVersionId })
                .then(result => {
                    if (!result) {
                        this.showErrorToast(uploadedFiles[0].name);
                        this.isLoading=false;
                    } else {
                        handleFileUpload({ caseId, contentDocumentId, idTitolo, idClasse,nomeDocumento })
                            .then(() => {
                                //location.reload();
                                this.refreshEngine();
                                this.connectedCallback();
                                this.isLoading=false;

                            })
                            .catch(error => {
                                console.error('Errore durante l\'upload del file', error);
                            });
                    }
                })
                .catch(error => {
                    console.error('Errore nella validazione:', error);
                });
        }
    }

    handleDeleteFile(event) {
        this.isLoading = true;
        const contentVersionId = this.fileToDelete;

        deleteFile({ contentVersionId: contentVersionId })
            .then(() => {
                this.refreshEngine();
                this.connectedCallback();
                this.isLoading=false;
                this.handleCloseDeleteModal();
                //location.reload();
            })
            .catch(error => {
                console.error('Errore eliminazione file', error);
            });
    }

    handleCloseDeleteModal(){
        this.isDeleteModalOpen = false;
    }

    handleOpenDeleteModal(event){
        this.fileToDelete = event.target.dataset.id;
        this.isDeleteModalOpen = true;
    }

    refreshEngine(){
        publish(this.messageContext, customAlertsChannel, {
            recordId: this.recordId,
            actionToDo: 'refreshTab',
            text: 'Refresh'
        });
    }
    getCommunityFileUrl(contentDocumentId) {
        const origin = window.location.origin;
        const basePath = window.location.pathname.split('/s/')[0];
        const communityUrl = `${origin}${basePath}`;
        const pathViewFile = '/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId='+contentDocumentId;
        console.log('getCommunityFileUrl: '+communityUrl+pathViewFile)
        return communityUrl+pathViewFile;
    }
    showErrorToast(fileName) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Errore caricamento file',
                message: `Il file "${fileName}" supera la dimensione massima consentita di 5 MB.`,
                variant: 'error',
                mode: 'dismissable'
            })
        );
    }




}