global with sharing class AQP_ApexEngineValidation implements vlocity_cmt.VlocityOpenInterface {
    Case caso = null;
    Boolean casoCaricato = false;

    global Boolean invokeMethod(String methodName, Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options) {
        System.debug('AQP_ApexEngineValidation');
        List<Object> arguments = (List<Object>) inputs.get('arguments');
        String ritornoErrore = 'false';
        String caseId = (String) inputs.get('caseId');
        List<Map<String, Object>> risultati = new List<Map<String, Object>>();
        List<Validazione> listaValidazioni = parseValidazione((Map<String, Object>) inputs);
        List<String> azioniSkipValidazioni = new List<String>{
                'chiusuravoltura', 'chiudicase'
        };

        // verifica se è presente la chiave DM_Nuovo_Task in input
        List<Object> dm_Nuovi_Task = (List<Object>) inputs.get('DM_Nuovo_Task');
        if (dm_Nuovi_Task != null) {
            // prende il primo elemento dalla list DM_Nuovo_Task
            Map<String, Object> dm_Nuovo_Task = (Map<String, Object>) dm_Nuovi_Task[0];
            if (dm_Nuovo_Task != null) {
                // verifica se è presente la chiave Azione all'interno di DM_Nuovo_Task
                String azione = (String) dm_Nuovo_Task.get('Azione');
                if (azione != null) {
                    // verifica se è presente la chiave DR_Gestisci_Task in input
                    Map<String, Object> dr_Gestisci_Task = (Map<String, Object>) inputs.get('DR_Gestisci_Task');
                    if (dr_Gestisci_Task != null) {
                        // verifica se è presente la chiave task all'interno di DR_Gestisci_Task
                        Map<String, Object> dr_Gestisci_Task_task = (Map<String, Object>) dr_Gestisci_Task.get('task');
                        if (dr_Gestisci_Task_task != null) {
                            // verifica se è presente la chiave case all'interno di dr_Gestisci_Task_task_case
                            Map<String, Object> dr_Gestisci_Task_task_case = (Map<String, Object>) dr_Gestisci_Task_task.get('case');
                            if (dr_Gestisci_Task_task_case != null) {
                                // recupera l'esito da dr_Gestisci_Task_task_case
                                String esito = (String) dr_Gestisci_Task_task_case.get('Esito');
                                String causale = (String) dr_Gestisci_Task_task_case.get('Causale');

                                // se l'azione è ChiudiCase e l'esito del case è "Negativo" allora vengono saltate tutte le validazioni
                                //if (azione.toLowerCase() == 'ChiudiCase'.toLowerCase() && (esito != null || esito == AQP_Constants.CASE_ESITO_NEGATIVO)) {
                                system.debug('azione1: ' + azione);
                                system.debug('azioniSkipValidazioni.Contains(azione.toLowerCase()) 1 : ' + azioniSkipValidazioni.Contains(azione.toLowerCase()));
                                system.debug('esito: ' + esito);
                                if (azione.equalsIgnoreCase('chiamaIntegrazione')) {
                                    String parametri = (String) dm_Nuovo_Task.get('Parametri');
                                    if (String.isNotEmpty(parametri)) {
                                        List<String> splitPar = parametri.split('#');
                                        if (!splitPar.isEmpty() && splitPar[0].equalsIgnoreCase('chiusuravoltura')) {
                                            azione = splitPar[0];
                                        }
                                    }
                                }
                                system.debug('azione2: ' + azione);
                                system.debug('azioniSkipValidazioni.Contains(azione.toLowerCase()) 2 : ' + azioniSkipValidazioni.Contains(azione.toLowerCase()));
                                if (azioniSkipValidazioni.Contains(azione.toLowerCase()) && (esito != null && esito == AQP_Constants.CASE_ESITO_NEGATIVO) && String.isNotBlank(causale)) {
                                    output.put('bloccante', true);
                                    output.put('risultato', risultati);
                                    output.put('errore', 'FALSE');
                                    System.debug('output CHIUDICASE: ' + output);
                                    return true;
                                }
                            }
                        }
                    }
                }
            }
        }

        Boolean ritornoBloccante = false;
        Map<String, Object> Errori = new Map<String, Object>();
        System.debug('size: ' + listaValidazioni.size());

        for (Validazione valid : listaValidazioni) {
            System.debug('validazione: ' + valid.Validazione);
            if (valid.Validazione == 'contrattoPresenteSulCase') {
                risultati.add(contrattoPresenteSulCase(caseId));
            } else if (valid.Validazione == 'bpPresenteSulCase') {
                risultati.add(bpPresenteSulCase(caseId));
            } else if (valid.Validazione == 'caPresenteSulCase') {
                risultati.add(caPresenteSulCase(caseId));
            } else if (valid.Validazione == 'contactPresenteSulCase') {
                risultati.add(contactPresenteSulCase(caseId));
            } else if (valid.Validazione == 'chiusuraCase') {
                risultati.add(chiusuraCase(caseId));
            } else if (valid.Validazione == 'chiusuraCaseVolturaNegativa') {
                risultati.add(chiusuraCaseVolturaNegativa(caseId));
            } else if (valid.Validazione == 'chiusuraCaseVolturaPositiva') {
                risultati.add(chiusuraCaseVolturaPositiva(caseId));
            } else if (valid.Validazione == 'chiusuraCasePositiva') {
                risultati.add(chiusuraCasePositiva(caseId));
            } else if (valid.Validazione == 'checkRateizzazioneValidation') {
                risultati.add(checkRateizzazioneValidation(caseId));
            } else if (valid.Validazione == 'esistenzaAltroCaseSuBP') {
                risultati.add(esistenzaAltroCaseSuBP(caseId));
            } else if (valid.Validazione == 'esistenzaAltroCaseSuBPTipoRic') {
                risultati.add(esistenzaAltroCaseSuBPTipoRic(caseId));
            } else if (valid.Validazione == 'esistenzaAltroCaseSuBPTipoRicSottoC') {
                risultati.add(esistenzaAltroCaseSuBPTipoRicSottoC(caseId));
            } else if (valid.Validazione == 'esistenzaAltroCaseSuBPTipoRicSottoCSomm') {
                risultati.add(esistenzaAltroCaseSuBPTipoRicSottoCSomm(caseId));
            } else if (valid.Validazione == 'verificaAppuntamento') {
                risultati.add(verificaAppuntamento(caseId));
            } else if (valid.Validazione == 'segnalazioneSuContrattoTipoRich') {
                //Eleggibilità
                risultati.add(segnalazioneSuContrattoTipoRich(caseId));
            } else if (valid.Validazione == 'segnalazioneSuContrattoTipoRicSottoC') {
                //Eleggibilità
                risultati.add(segnalazioneSuContrattoTipoRicSottoC(caseId));
            } else if (valid.Validazione == 'segnalazioneSuContrattoTipoRicSottoCSomm') {
                //Eleggibilità
                risultati.add(segnalazioneSuContrattoTipoRicSottoCSomm(caseId));
            } else if (valid.Validazione == 'contrattoPresenteSulCaseSeContrattualizzato') {
                risultati.add(contrattoPresenteSulCaseSeContrattualizzato(caseId));
            } else if (valid.Validazione == 'indirizzoUbicazionePresenteSulCase') {
                risultati.add(indirizzoUbicazionePresenteSulCase(caseId));
            } else if (valid.Validazione == 'dataRichiestaPresenteSulCase') {
                risultati.add(dataRichiestaPresenteSulCase(caseId));
            } else if (valid.Validazione == 'verificaVerbale') {
                String tipoVerbale = (String) inputs.get('caseId');
                risultati.add(verificaVerbale(caseId));
            } else if (valid.Validazione == 'dataInvioParerePresenteSulCase') {
                risultati.add(dataInvioParerePresenteSulCase(caseId));
            } else if (valid.Validazione == 'tipologiaAutorizzazionePresenteSulCase') {
                risultati.add(tipologiaAutorizzazionePresenteSulCase(caseId));
            } else if (valid.Validazione == 'statoAutorizzazionePresenteSulCase') {
                risultati.add(statoAutorizzazionePresenteSulCase(caseId));
            } else if (valid.Validazione == 'numAutorizzazioneScaricoPresenteSulCase') {
                risultati.add(numAutorizzazioneScaricoPresenteSulCase(caseId));
            } else if (valid.Validazione == 'oneriDaAddebitarePresenteSulCase') {
                risultati.add(oneriDaAddebitarePresenteSulCase(caseId));
            } else if (valid.Validazione == 'itemChecklistObbligatoriAccettazione') {
                risultati.add(itemChecklistObbligatoriAccettazione(caseId));
            } else if (valid.Validazione == 'itemChecklistObbligatoriEsecuzione') {
                risultati.add(itemChecklistObbligatoriEsecuzione(caseId));
            } else if (valid.Validazione == 'statoCaseInLavorazione') {
                risultati.add(statoCaseInLavorazione(caseId));
            } else if (valid.Validazione == 'ulterioriDettagliPresenteEChiuso') {
                risultati.add(ulterioriDettagliPresenteEChiuso(caseId));
            } else if (valid.Validazione == 'checkNumeroM3Richiesti') {
                risultati.add(checkNumeroM3Richiesti(caseId));
            } else if (valid.Validazione == 'checkDescrizione') {
                risultati.add(checkDescrizione(caseId));
            } else if (valid.Validazione == 'preventivoInviatoEFirmato') {
                risultati.add(preventivoInviatoEFirmato(caseId));
            } else if (valid.Validazione == 'preventivoInviato') {
                risultati.add(preventivoInviato(caseId));
            } else if (valid.Validazione == 'leadPresenteSuCase') {
                risultati.add(leadPresenteSuCase(caseId));
            } else if (valid.Validazione == 'lavoriCompletatiValorizzato') {
                risultati.add(lavoriCompletatiValorizzato(caseId));
            } else if (valid.Validazione == 'servicePointPresenteSulCase') {
                risultati.add(servicePointPresenteSulCase(caseId));
            } else if (valid.Validazione == 'pagamentoAvvenutoCheck') {
                risultati.add(pagamentoAvvenutoCheck(caseId));
            } else if (valid.Validazione == 'verificaCampoStringa') {
                risultati.add(verificaCampoStringa(caseId, valid.Parametri));
            } else if (valid.Validazione == 'verificaCampoStringaLookup') {
                risultati.add(verificaCampoStringaLookup(caseId, valid.Parametri));
            } else if (valid.Validazione == 'checkSCMT') {
                risultati.add(checkSCMT(caseId));
            }
            /* START MOD 09/01/2024 Author:a.musto@almaviva.it */ else if (valid.Validazione == 'verificaCampoCheckbox') {
                risultati.add(verificaCampoCheckbox(caseId, valid.Parametri));
            }
            /* END MOD 09/01/2024 Author:a.musto@almaviva.it */
            /* START MOD 11/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/ else if (valid.Validazione == 'verificaDigitareFattureSD') {
                risultati.add(verificaDigitareFattureSD(caseId));
            }
            /* END MOD 11/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/
            /* START MOD 18/01/2024 Author:a.musto@almaviva.it BG-000578*/ else if (valid.Validazione == 'checkTipologiaCaseField') {
                risultati.add(checkTipologiaCaseField(caseId));
            }
            /* END MOD 18/01/2024 Author:a.musto@almaviva.it BG-000578*/
            /* START MOD 31/01/2024 Author:a.musto@almaviva.it BG-000663*/ else if (valid.Validazione == 'checkCategoriaContrattoSingolarizzazione') {
                risultati.add(checkCategoriaContrattoSingolarizzazione(caseId));
            }
            /* START MOD 31/01/2024 Author:a.musto@almaviva.it BG-000663*/ else if (valid.Validazione == 'chiusuraFatturaRateizzazione') {
                risultati.add(chiusuraFatturaRateizzazione(caseId));
            } else if (valid.Validazione == 'chiusuraNegataEsitoPositivo') {
                risultati.add(chiusuraNegataEsitoPositivo(caseId));
            } else if (valid.Validazione == 'statoPreventivoInUlti') {
                risultati.add(statoPreventivoInUlti(caseId));
            } else if (valid.Validazione == 'confrontoDate') {
                risultati.add(confrontoDate(caseId, valid.Parametri));
            } else if (valid.Validazione == 'verificaMCubioIllegibile') {
                risultati.add(verificaMCubioIllegibile(caseId));
            } else if (valid.Validazione == 'causaleChiusuraAttNonEseguibile') {
                risultati.add(causaleChiusuraAttNonEseguibile(caseId));
            } else if (valid.Validazione == 'checkLatitudineLongitudine') {
                risultati.add(checkLatitudineLongitudine(caseId));
            } else if (valid.Validazione == 'checkEmailDiRicontattoNuovoAllaccio') {
                risultati.add(checkEmailDiRicontattoNuovoAllaccio(caseId));
            } else if (valid.Validazione == 'checkScaricoMigrato') {
                risultati.add(checkScaricoMigrato(caseId));
            }
            /* START MOD 06/12/2023 Author:a.musto@almaviva.it BUG -> BG-000556*/ else if (valid.Validazione == 'bpOrLeadPresenteSulCase') {
                risultati.add(bpOrLeadPresenteSulCase(caseId));
            }
            /* END MOD 06/12/2023 Author:a.musto@almaviva.it */
            /* START MOD 15/01/2024 Author:a.musto@almaviva.it BUG BG-000651*/ else if (valid.Validazione == 'warningTextEleg') {
                //Eleggibilità
                risultati.add(warningTextEleg(caseId, valid.Parametri));
            }
            /* END MOD 15/01/2024 Author:a.musto@almaviva.it BUG BG-000651*/
            /* START MOD 25/07/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/ else if (valid.Validazione == 'maxNumFattureRelatedToCase') {
                risultati.add(maxNumFattureRelatedToCase(caseId, valid.Parametri));
            } else if (valid.Validazione == 'emissioneFatturaRequired') {
                risultati.add(emissioneFatturaRequired(caseId));
            } else if (valid.Validazione == 'checkPECLetteraOnClousure') {
                risultati.add(checkPECLetteraOnClousure(caseId));
            }else if (valid.Validazione == 'checkPianoRataStampaPdR') {
                risultati.add(checkPianoRataStampaPdR(caseId));
            }
            /* END MOD 25/07/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/ else if (valid.Validazione == 'checkComuniPerContoTerzi') {
                //D.M. - Eleggibilità
                risultati.add(checkComuniPerContoTerzi(caseId));
            } else if (valid.Validazione == 'checkEsistenzaCaseApertoDiInnovazioneSulContratto') {
                //[START MOD RM 16/10/2023]  @Author:r.mauriello@almaviva.it @Description: Modificato il recordType dell'innovazione
                risultati.add(checkEsistenzaAltroCaseDiInnovazioneSulContratto(caseId));
            } else if (valid.Validazione == 'checkContrattoNonCessato') {
                //LDRAGO Check contratto non cessato per innovazione
                risultati.add(checkContrattoNonCessato(caseId));
            } else if (valid.Validazione == 'warningComune') {
                risultati.add(warningComune());
            } else if (valid.Validazione == 'warningVisureCatastali') {
                risultati.add(warningVisureCatastali());
            } else if (valid.Validazione == 'checkEsistenzaCaseApertoDiVolturaSulContratto') {
                risultati.add(checkEsistenzaAltroCaseSpecificoSulContratto(caseId, 'Voltura', AQP_Constants.VOLTURA_RECORDTYPEID));
            } else if (valid.Validazione == 'checkEsistenzaCaseApertoDiRecessoSulContratto') {
                risultati.add(checkEsistenzaAltroCaseSpecificoSulContratto(caseId, 'Recesso', AQP_Constants.RECESSO_RECORDTYPEID));
            } else if (valid.Validazione == 'checkEsistenzaCaseApertoDiVerificaContatoreSulContratto') {
                risultati.add(checkEsistenzaAltroCaseSpecificoSulContratto(caseId, 'Verifica Contatore', AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID));
            } else if (valid.Validazione == 'checkEsistenzaServiceMeterContatoreSulCase') {
                risultati.add(checkEsistenzaServiceMeterContatoreSulCase(caseId));
            } else if (valid.Validazione == 'checkParereSascuChiuso') {
                risultati.add(checkParereSascuChiuso(caseId));
            } else if (valid.Validazione == 'checkEsistenzaUlterioreCaseSuStessoBPeStessaUbiFornitura') {
                risultati.add(checkEsistenzaUlterioreCaseSuStessoBPeStessaUbiFornitura(caseId));
            } else if (valid.Validazione == 'completamentoDatiPresenteEChiuso') {
                risultati.add(completamentoDatiPresenteEChiuso(caseId));
            } else if (valid.Validazione == 'preventivofirmatoCompletamentoDati') {
                risultati.add(preventivofirmatoCompletamentoDati(caseId));
            } else if (valid.Validazione == 'contrattoFirmatoCompletamentoDati') {
                risultati.add(contrattoFirmatoCompletamentoDati(caseId));
            } else if (valid.Validazione == 'checkVariazioniClienti') {
                risultati.add(checkVariazioniClienti(caseId));
            } else if (valid.Validazione == 'checkUbicazioneImpianto') {
                risultati.add(checkUbicazioneImpianto(caseId));
            } else if (valid.Validazione == 'dataEsecuzioneAppuntamentoPresenteSulCase') {
                risultati.add(dataEsecuzioneAppuntamentoPresenteSulCase(caseId));
            } else if (valid.Validazione == 'nuovoAllaccioPresenteSulCase') {
                risultati.add(nuovoAllaccioPresenteSulCase(caseId));
            } else if (valid.Validazione == 'nuovoAllaccioPadreChiusoPositivo') {
                risultati.add(nuovoAllaccioPadreChiusoPositivo(caseId));
            } else if (valid.Validazione == 'impiantoDelCasePadreSenzaContrattoAttivo') {
                risultati.add(impiantoDelCasePadreSenzaContrattoAttivo(caseId));
            } else if (valid.Validazione == 'checkCaseRecordRelazionati') {
                risultati.add(checkCaseRecordRelazionati(caseId, valid.Parametri));
            } else if (valid.Validazione == 'campiMutuaEsclusione') {
                risultati.add(campiMutuaEsclusione(caseId, valid.Parametri));
            } else if (valid.Validazione == 'checkViaUbicazioneImpianto') {
                risultati.add(checkViaUbicazioneImpianto(caseId));
            } else if (valid.Validazione == 'checkImpiantoAttivo') {
                risultati.add(checkImpiantoAttivo(caseId));
            } else if (valid.Validazione == 'controlliAccolloDebitoria') {//MMAGNA 20251605
                risultati.add(controlliAccolloDebitoria(caseId));
            } else if (valid.Validazione == 'controlliAccolloDebitoriaSC') {//MMAGNA 20251605
                risultati.add(controlliAccolloDebitoriaSC(caseId));
            }else if (valid.Validazione == 'checkDataInizio') {
                risultati.add(checkDataInizio(caseId));
            }
            //[START MOD RM 12/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR Modifiche Controlli Esito
            else if (valid.Validazione == 'checkEsitoNuovoAllaccio') {
                risultati.add(checkEsitoNuovoAllaccio(caseId));
            }
            //[START MOD RM 15/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR Nuovo Allaccio Figlio
            else if (valid.Validazione == 'checkCasePadreNuovoAllaccioFiglio') {
                risultati.add(checkCasePadreNuovoAllaccioFiglio(caseId));
            } else if (valid.Validazione == 'checkDataRispostaScritta') {
                risultati.add(checkDataRispostaScritta(caseId));
            } else if (valid.Validazione == 'checkCasePadreNuovoAllaccioFiglioStepBackOffice') {
                risultati.add(checkCasePadreNuovoAllaccioFiglioStepBackOffice(caseId));
            }
            //[END MOD RM 19/02/2024] @Author:r.mauriello@almaviva.it @Description: CR Nuovo Allaccio Figlio
            //[START MOD RM 05/03/2024]  @Author:r.mauriello@almaviva.it @Description: CR Abitato obbligatorio in mancanza contratto
            else if (valid.Validazione == 'checkLocalitaMancanzaContratto') {
                risultati.add(checkLocalitaMancanzaContratto(caseId));
            }
            //[START MOD RM 08/03/2024]  @Author:r.mauriello@almaviva.it @Description:
            else if (valid.Validazione == 'checkTicketNuovoContrattoManuale') {
                risultati.add(checkTicketNuovoContrattoManuale(caseId));
            }
            //[START MOD RM 22/04/2024]  @Author:r.mauriello@almaviva.it @Description: Controllo ubicazione insediamento
            else if (valid.Validazione == 'checkEsistenzaUbicazioneInsediamento') {
                risultati.add(checkEsistenzaUbicazioneInsediamento(caseId));
            } else if (valid.Validazione == 'checkStatoImpiantoLiberoNuovoContratto') {
                risultati.add(checkStatoImpiantoLiberoNuovoContratto(caseId));
            } else if (valid.Validazione == 'checkLetturaValidator') {
                risultati.add(checkLetturaValidator(caseId));
            }
            //[START MOD RM 02/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001202
            else if (valid.Validazione == 'coerenzaAbitatoUbicazioneImpianto') {
                risultati.add(coerenzaAbitatoUbicazioneImpianto(caseId));
            } else {
                Map<String, String> validErrata = new Map<String, String>();
                validErrata.put('result', 'false');
                validErrata.put('DescrErrore', 'Validazione ' + valid.Validazione + ' inesistente\n');
                risultati.add(validErrata);
            }

            // verifica se l'ultima operazione inserita ha dato esito negativo
            if (risultati[(risultati.size() - 1)].get('result') == 'false') {
                ritornoErrore = 'true';
                Map<String, Object> Errore = new Map<String, Object>();

                Errore.put('bloccante', valid.Bloccante);
                System.debug('valid.bloccante: ' + valid.Bloccante);
                if (valid.Bloccante != null && valid.Bloccante == true) {
                    ritornoBloccante = true;
                }
                System.debug('dopo valid.bloccante ');
                Errore.put('risultato', risultati[(risultati.size() - 1)]);
                Errore.put('nomeValidazione', valid.Validazione);
                Errori.put('Validazione', Errore);
                //                return true;
            }

            if (ritornoErrore == 'false') {
                Errori.put('bloccante', ritornoBloccante);
                Errori.put('errore', ritornoErrore);
            }
            //           System.debug('output: ' + output);
        }
        output.put('bloccante', ritornoBloccante);
        output.put('risultato', risultati);
        output.put('errore', ritornoErrore);
        System.debug('output: ' + output);
        return true;
    }

    private Map<String, String> checkImpiantoAttivo(Id caseId) {
        List<AQP_Stati_Impianti_Attivi__mdt> statiAttivi = [SELECT id, AQP_API_Stato__c FROM AQP_Stati_Impianti_Attivi__mdt WHERE AQP_Attivo__c = TRUE];
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'checkDataRispostaScritta');
        caricaCase(caseId);
        List<vlocity_cmt__ServicePoint__c> sp = [SELECT id, vlocity_cmt__Status__c FROM vlocity_cmt__ServicePoint__c WHERE id = :caso.AQP_Service_Point__c LIMIT 1];
        if (sp.size() > 0) {
            for (vlocity_cmt__ServicePoint__c s : sp) {
                Boolean find = false;
                for (AQP_Stati_Impianti_Attivi__mdt sa : statiAttivi) {
                    if (sa.AQP_API_Stato__c == s.vlocity_cmt__Status__c) {
                        find = true;
                    }
                }
                if (find) {
                    result.put('result', 'true');
                } else {
                    result.put('result', 'false');
                    result.put('DescrErrore', 'Lo stato dell\'impianto non è coerente con la richiesta.');
                }
            }
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'Non è collegato nessun Impianto al case.');
        }

        return result;
    }

    Map<String, String> checkDataRispostaScritta(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'checkDataRispostaScritta');
        caricaCase(caseId);
        if (caso.AQP_DataRispostaScrittaSend__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Compilare il campo "Data Risposta Scritta Inviata al Cliente".');
        } else if (caso.AQP_DataRispostaScrittaSend__c < caso.AQP_Data_richiesta__c) {
            result.put('result', 'false');
            result.put('DescrErrore', 'La "Data Risposta Scritta Inviata al Cliente" non può essere antecedente alla "Data Richiesta".');
        } else {
            result.put('result', 'true');
        }
        return result;
    }

    Map<String, String> chiusuraFatturaRateizzazione(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'chiusuraFatturaRateizzazione');
        caricaCase(caseId);
        if (caso.Esito__c == 'Positivo') {
            return verificaCampoStringa(caseId, 'AQP_Numero_Piano_Rata_Testo__c#null#Compilare il Numero Piano Rate');
        }
        result.put('result', 'true');
        return result;
    }

    Map<String, String> chiusuraNegataEsitoPositivo(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'chiusuraNegataEsitoPositivo');
        caricaCase(caseId);
        if (caso.Esito__c == AQP_Constants.CASE_ESITO_POSITIVO) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Non è possibile chiudere il case con esito Positivo in questa determinata fase del processo');
            return result;
        }
        result.put('result', 'true');
        return result;
    }

    Map<String, String> statoPreventivoInUlti(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'statoPreventivoInUlti');
        caricaCase(caseId);
        if (!caso.AQP_Stato_Preventivo__c.equalsIgnoreCase('ULTI')) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Non è possibile chiudere il case con esito Positivo, lo stato del preventivo non è in ULTI');
            return result;
        }
        result.put('result', 'true');
        return result;
    }

    Map<String, String> checkVariazioniClienti(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'checkVariazioniClienti');
        caricaCase(caseId);

        List<AQP_Variazioni_Clienti__c> variazioniClientiList = [SELECT Id FROM AQP_Variazioni_Clienti__c WHERE AQP_IDRICHIESTAASSOCIATA__c = :caseId];

        if (variazioniClientiList.size() > 0) {
            result.put('result', 'true');
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'E\'necessario censire l\'oggetto "Variazione Clienti"');
        }

        return result;
    }

    Map<String, String> dataEsecuzioneAppuntamentoPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('dataEsecuzioneAppuntamentoPresenteSulCase');

        result.put('Validazione', 'dataEsecuzioneAppuntamentoPresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Contatore_Accessibile__c == 'No') {
            if (caso.AQP_Data_esecuzione_appuntamento__c != null) {
                if (caso.AQP_Data_esecuzione_appuntamento__c < caso.AQP_Data_appuntamento_concordato__c) {
                    result.put('result', 'false');
                    result.put('DescrErrore', System.Label.AQP_Errore_DataEsecuzioneAppuntamento);
                } else {
                    result.put('result', 'true');
                }
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', System.Label.AQP_Errore_DataEsecuzioneAppuntamentoNonCompilata);
            }
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> pagamentoAvvenutoCheck(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('pagamentoAvvenutoCheck');
        result.put('Validazione', 'pagamentoAvvenutoCheck');
        caricaCase(caseId);

        System.debug('pagamentoAvvenutoCheck' + caso.AQP_Pagamento_avvenuto__c);
        if (caso.AQP_Pagamento_avvenuto__c == false) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il campo Pagamento avvenuto deve essere settato a "true" per avanzare il processo\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> contrattoPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('contrattoPresenteSulCase');

        result.put('Validazione', 'contrattoPresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Contract__c == null && caso.AQP_ContrattoOriginario__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_contrattoPresenteSulCase);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    //MMAGNA 20250516 START - Voltura
    Map<String, String> controlliAccolloDebitoria(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('controlliAccolloDebitoria');
        result.put('Validazione', 'controlliAccolloDebitoria');
        caricaCase(caseId);
        if (UserInfo.getUserType() != 'PowerPartner') {
            //Moroso non valorizzato
            if (String.isBlank(caso.AQP_Moroso__c)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Il campo Moroso è obbligatorio.');
            }
            //Se Moroso = NO allora AccolloDebitoria e DataAccollo devono essere vuoti
            else if ('NO'.equalsIgnoreCase(caso.AQP_Moroso__c)
                    && (String.isNotBlank(caso.AQP_AccolloDebitoria__c)
                    || caso.AQP_DataAccolloDebitoria__c != null)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per i non morosi, i campi Accollo Debitoria e Data Accollo devono rimanere vuoti.');
            }
            //Se Moroso = SI allora AccolloDebitoria è obbligatorio
            else if ('SI'.equalsIgnoreCase(caso.AQP_Moroso__c)
                    && String.isBlank(caso.AQP_AccolloDebitoria__c)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per i morosi, il campo Accollo Debitoria è obbligatorio.');
            }
            //Se AccolloDebitoria = PARZIALE allora DataAccollo è obbligatoria
            else if ('PARZIALE'.equalsIgnoreCase(caso.AQP_AccolloDebitoria__c)
                    && caso.AQP_DataAccolloDebitoria__c == null) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per Accollo Debitoria PARZIALE, la Data Accollo (Campo "Dal") è obbligatoria.');
            }
            //AccolloDebitoria ≠ PARZIALE allora DataAccollo NON deve essere valorizzata
            else if (!'PARZIALE'.equalsIgnoreCase(caso.AQP_AccolloDebitoria__c)
                    && caso.AQP_DataAccolloDebitoria__c != null) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Se Accollo Debitoria non è PARZIALE, la Data Accollo (Campo "Dal") deve rimanere vuota.');
            } else {
                result.put('result', 'true');
            }

            return result;
        } else {
            result.put('result', 'true');
            return result;
        }
    }//MMAGNA END 20250516

    Map<String, String> controlliAccolloDebitoriaSC(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('controlliAccolloDebitoriaSC');
        result.put('Validazione', 'controlliAccolloDebitoriaSC');
        caricaCase(caseId);
        if (UserInfo.getUserType() == 'PowerPartner') {
            if (String.isBlank(caso.AQP_Moroso__c)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Il campo Moroso è obbligatorio.');
            } else if ('SI'.equalsIgnoreCase(caso.AQP_Moroso__c)
                    && String.isBlank(caso.AQP_AccolloDebitoria__c)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per i morosi, il campo Accollo Debitoria è obbligatorio.');
            } else if ('PARZIALE'.equalsIgnoreCase(caso.AQP_AccolloDebitoria__c) || 'NO'.equalsIgnoreCase(caso.AQP_AccolloDebitoria__c)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per Accollo Debitoria "PARZIALE" o "NO", è necessario riclassificare il case con una tassonomia di “Informazione” e chiuderlo');
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }
        return result;
    }

    Map<String, String> checkDataInizio(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkDataInizio');
        result.put('Validazione', 'checkDataInizio');
        caricaCase(caseId);
        if (UserInfo.getUserType() != 'PowerPartner') {
            if (caso.AQP_Data_Inizio__c == null) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per poter proseguire è necessario censire la Data Inizio');
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }
        return result;
    }
    Map<String, String> nuovoAllaccioPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('nuovoAllaccioPresenteSulCase');

        result.put('Validazione', 'nuovoAllaccioPresenteSulCase');
        caricaCase(caseId);

        if (caso.parentId == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_nuovoAllaccioPresenteSulCase);
        } else {
            List<Case> nuoviAllacci = [SELECT id, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c FROM case WHERE id = :caso.ParentId];
            if (!nuoviAllacci.isEmpty()) {
                Case nuovoAllaccio = nuoviAllacci[0];
                if (!(nuovoAllaccio.AQP_Macrocategoria__c == 'Contrattualistica' && nuovoAllaccio.AQP_Categoria__c == 'Nuova Somministrazione' && (nuovoAllaccio.AQP_Sottocategoria__c == 'Nuovo Allaccio' || nuovoAllaccio.AQP_Sottocategoria__c == 'Nuovo Allaccio Migrato'))) {
                    result.put('result', 'false');
                    result.put('DescrErrore', System.Label.AQP_Errore_CasePadreNonDiNuovoAllaccio);
                } else {
                    result.put('result', 'true');
                }
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', System.Label.AQP_Errore_nuovoAllaccioPresenteSulCase);
            }
        }

        return result;
    }

    //LDRAGO 01/03/2024 Controllo che l'impianto del casePadre di un case di nuovo contratto non sia associato ad un contratto attivo - START
    Map<String, String> impiantoDelCasePadreSenzaContrattoAttivo(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('impiantoDelCasePadreSenzaContrattoAttivo');

        result.put('Validazione', 'impiantoDelCasePadreSenzaContrattoAttivo');
        caricaCase(caseId);

        List<Case> nuoviAllacci = [SELECT id, AQP_Service_Point__c FROM case WHERE id = :caso.ParentId];
        if (!nuoviAllacci.isEmpty()) {
            Case nuovoAllaccio = nuoviAllacci[0];
            List<Contract> contrattiAttivi = [SELECT AQP_Stato_Contratto__c FROM Contract WHERE AQP_Stato_Contratto__c = '03' AND AQP_Asset__c IN (SELECT id FROM Asset WHERE vlocity_cmt__ServicePointId__c = :nuovoAllaccio.AQP_Service_Point__c)];
            if (!contrattiAttivi.isEmpty()) {
                result.put('result', 'false');
                result.put('DescrErrore', 'L\'impianto selezionato è già associato ad un contratto attivo');
            } else {
                //è stato selezionato un impianto senza contratto attivo, si può procedere per un nuovo contratto
                result.put('result', 'true');
            }
        }
        return result;
    }
    //LDRAGO 01/03/2024 Controllo che l'impianto del casePadre di un case di nuovo contratto non sia associato ad un contratto attivo - END

    Map<String, String> nuovoAllaccioPadreChiusoPositivo(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('nuovoAllaccioPadreChiusoPositivo');

        result.put('Validazione', 'nuovoAllaccioPadreChiusoPositivo');
        caricaCase(caseId);

        if (caso.parentId == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_nuovoAllaccioPresenteSulCase);
        } else {
            List<Case> nuoviAllacci = [SELECT id, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c, Esito__c, Status FROM case WHERE id = :caso.ParentId];
            if (!nuoviAllacci.isEmpty()) {
                Case nuovoAllaccio = nuoviAllacci[0];
                if (!(nuovoAllaccio.AQP_Macrocategoria__c == 'Contrattualistica' && nuovoAllaccio.AQP_Categoria__c == 'Nuova Somministrazione' && (nuovoAllaccio.AQP_Sottocategoria__c == 'Nuovo Allaccio' || nuovoAllaccio.AQP_Sottocategoria__c == 'Nuovo Allaccio Migrato'))) {
                    result.put('result', 'false');
                    result.put('DescrErrore', System.Label.AQP_Errore_CasePadreNonDiNuovoAllaccio);
                } else if (nuovoAllaccio.Esito__c != AQP_Constants.CASE_ESITO_POSITIVO || nuovoAllaccio.Status != AQP_Constants.CASE_STATO_CHIUSO) {
                    result.put('result', 'false');
                    result.put('DescrErrore', System.Label.AQP_Errore_CasePadreNuovoAllaccioChiusoPositivo);
                } else {
                    result.put('result', 'true');
                }
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', System.Label.AQP_Errore_nuovoAllaccioPresenteSulCase);
            }
        }

        return result;
    }

    Map<String, String> causaleChiusuraAttNonEseguibile(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('causaleChiusuraAttNonEseguibile');

        result.put('Validazione', 'causaleChiusuraAttNonEseguibile');
        caricaCase(caseId);

        if (caso.Causale_chiusura__c != 'Attività non eseguibile') {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_causale_Attivit_non_Eseguibile);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> servicePointPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'servicePointPresenteSulCase');
        System.debug('servicePointPresenteSulCase');
        //        result.put('result', 'true');

        caricaCase(caseId);
        System.debug('dopo caricacase');

        if (caso.AQP_Service_Point__c == null) {
            System.debug('account null');

            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_servicePointPresenteSulCase);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> indirizzoUbicazionePresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('indirizzoUbicazionePresenteSulCase');

        result.put('Validazione', 'indirizzoUbicazionePresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Indirizzo_Ubicazione__City__s == null || caso.AQP_Indirizzo_Ubicazione__CountryCode__s == null || caso.AQP_Indirizzo_Ubicazione__PostalCode__s == null || caso.AQP_Indirizzo_Ubicazione__StateCode__s == null || caso.AQP_Indirizzo_Ubicazione__Street__s == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_indirizzoUbicazionePresenteSulCase);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> checkNumeroM3Richiesti(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkNumeroM3Richiesti');

        result.put('Validazione', 'checkNumeroM3Richiesti');
        caricaCase(caseId);

        if (caso.AQP_Numero_m3_richiesti__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_checkNumeroM3Richiesti);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> checkDescrizione(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkDescrizione');
        result.put('Validazione', 'checkDescrizione');
        caricaCase(caseId);

        if (caso.Description == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_checkDescrizione);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> itemChecklistObbligatoriAccettazione(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('itemChecklistObbligatoriAccettazione');
        result.put('Validazione', 'itemChecklistObbligatoriAccettazione');
        List<AQP_Checklist_Item__c> ckList = [SELECT Id, AQP_Obbligatorio_per_l_accettazione__c, AQP_Acquisito__c, AQP_Case__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :caseId];
        Boolean erroreCkt = false;

        if (!ckList.isEmpty()) {
            for (AQP_Checklist_Item__c ckt : ckList) {
                if (ckt.AQP_Obbligatorio_per_l_accettazione__c == 'Y' && !ckt.AQP_Acquisito__c) {
                    erroreCkt = true;
                }
            }
            if (erroreCkt) {
                result.put('result', 'false');
                result.put('DescrErrore', System.Label.AQP_Errore_itemChecklistObbligatoriAccettazione);
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }
        System.debug('itemChecklistObbligatoriAccettazione:7');
        return result;
    }

    Map<String, String> itemChecklistObbligatoriEsecuzione(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('itemChecklistObbligatoriEsecuzione');

        result.put('Validazione', 'itemChecklistObbligatoriEsecuzione');
        List<AQP_Checklist_Item__c> ckList = [SELECT Id, AQP_Obbligatorio_per_l_esecuzione__c, AQP_Acquisito__c, AQP_Case__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :caseId];
        Boolean erroreCkt = false;
        if (!ckList.isEmpty()) {
            for (AQP_Checklist_Item__c ckt : ckList) {
                if (ckt.AQP_Obbligatorio_per_l_esecuzione__c == 'Y' && !ckt.AQP_Acquisito__c) {
                    erroreCkt = true;
                }
            }
            if (erroreCkt) {
                result.put('result', 'false');
                result.put('DescrErrore', System.Label.AQP_Errore_itemChecklistObbligatoriEsecuzione);
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> contrattoPresenteSulCaseSeContrattualizzato(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('caseContrattualizzato');

        result.put('Validazione', 'contrattoPresenteSulCaseSeContrattualizzato');
        caricaCase(caseId);

        if (caso.AQP_Contrattualizzato__c == 'Si' && caso.AQP_Contract__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_contrattoPresenteSulCaseSeContrattualizzato);
        } else {
            result.put('result', 'true');
        }

        return result;
    }
    Map<String, String> dataRichiestaPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('dataRichiestaPresenteSulCase');

        result.put('Validazione', 'dataRichiestaPresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Data_richiesta__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_dataRichiestaPresenteSulCase);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> tipologiaAutorizzazionePresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('tipologiaAutorizzazionePresenteSulCase');

        result.put('Validazione', 'tipologiaAutorizzazionePresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Tipologia_Autorizzazione__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_tipologiaAutorizzazionePresenteSulCase);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> statoAutorizzazionePresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('statoAutorizzazionePresenteSulCase');

        result.put('Validazione', 'statoAutorizzazionePresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Stato_Richiesta_Autorizzazione__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_statoAutorizzazionePresenteSulCase);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> numAutorizzazioneScaricoPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('numAutorizzazioneScaricoPresenteSulCase');

        result.put('Validazione', 'numAutorizzazioneScaricoPresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Num_Autorizzazione_Sca__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_numAutorizzazioneScaricoPresenteSulCase);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> leadPresenteSuCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('leadPresenteSuCase');

        result.put('Validazione', 'leadPresenteSuCase');
        caricaCase(caseId);

        if (caso.AQP_Lead__c != null) {
            result.put('result', 'true');
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_leadPresenteSuCase);
        }

        return result;
    }

    Map<String, String> lavoriCompletatiValorizzato(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('lavoriCompletatiValorizzato');

        result.put('Validazione', 'lavoriCompletatiValorizzato');
        caricaCase(caseId);

        if (caso.AQP_Lavori_completati__c) {
            result.put('result', 'true');
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_lavoriCompletatiValorizzato);
        }

        return result;
    }

    Map<String, String> oneriDaAddebitarePresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('oneriDaAddebitarePresenteSulCase');

        result.put('Validazione', 'oneriDaAddebitarePresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Oneri_da_addebitare__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Oneri Da Addebitare non valorizzato\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> dataInvioParerePresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('dataInvioParerePresenteSulCase');

        result.put('Validazione', 'dataInvioParerePresenteSulCase');
        caricaCase(caseId);

        if (caso.AQP_Data_Invio_Parere__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Data Invio Parere non valorizzata\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> bpPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'bpPresenteSulCase');
        System.debug('bpPresenteSulCase');
        //        result.put('result', 'true');

        caricaCase(caseId);
        System.debug('dopo caricacase');

        if (caso.AccountId == null && caso.AQP_BP_Uscente__c == null) {
            System.debug('account null');

            result.put('result', 'false');
            result.put('DescrErrore', 'Account BP non valorizzato\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> bpOrLeadPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'bpOrLeadPresenteSulCase');
        System.debug('bpOrLeadPresenteSulCase');
        //        result.put('result', 'true');

        caricaCase(caseId);
        System.debug('dopo caricacase');

        if (caso.AccountId == null && caso.AQP_Lead__c == null) {
            System.debug('account or lead null');

            result.put('result', 'false');
            result.put('DescrErrore', System.Label.BP_or_Lead_Required);
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> caPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'caPresenteSulCase');
        System.debug('caPresenteSulCase');
        //        result.put('result', 'true');

        caricaCase(caseId);

        if (caso.AQP_BillingAccount__c == null && caso.AQP_CA_Uscente__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Account CA non valorizzato\n');
        } else {
            if (caso.AQP_BillingAccount__r.ParentId != caso.AccountId && caso.AQP_CA_Uscente__r.ParentId != caso.AQP_BP_Uscente__c) {
                result.put('result', 'false');
                result.put('DescrErrore', 'L\'Account CA non è collegato all\'Account BP selezionato\n');
            } else {
                result.put('result', 'true');
            }
        }

        return result;
    }

    Map<String, String> contactPresenteSulCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'contactPresenteSulCase');
        System.debug('contactPresenteSulCase');
        //        result.put('result', 'true');

        caricaCase(caseId);
        if(caso.Origin=='WEB' || caso.Origin=='APP'){            
                result.put('result', 'true');
                return result;
        }
        if (caso.ContactId == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Referente non valorizzato\n');
        } else {
            result.put('result', 'true');
            AggregateResult[] acr = [
                    SELECT count(id) conta
                    FROM AccountContactRelation
                    WHERE AccountId = :caso.AccountId AND contactId = :caso.ContactId 
            ];
            Integer conta = (Integer) acr[0].get('conta');
            if (conta == 0) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Il Contact non è collegato all\'Account BP selezionato\n');
            } else {
                result.put('result', 'true');
            }
        }

        return result;
    }

    Map<String, String> chiusuraCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('chiusuraCase');

        result.put('Validazione', 'chiusuraCase');
        caricaCase(caseId);
        if (caso.Esito__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il campo Esito deve essere valorizzato\n');
        } else if ((caso.Esito__c.equalsIgnoreCase('Negativo') && caso.Causale_chiusura__c == null)) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il campo Causale Chiusura deve essere valorizzato\n');
        } else {
            result.put('result', 'true');
        }
        return result;
    }
    Map<String, String> chiusuraCaseVolturaPositiva(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('chiusuraCaseVolturaPositiva');
        result.put('Validazione', 'chiusuraCaseVolturaPositiva');
        caricaCase(caseId);
        if (caso.Esito__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il campo Esito deve essere valorizzato\n');
            return result;
        } else if ((caso.Esito__c.equalsIgnoreCase('Positivo'))) {
            if (caso.AQP_Nuovo_Contratto__c == null) {
                result.put('result', 'false');
                result.put('DescrErrore', 'E necessario valorizzare il Nuovo Contratto per chiudere il case con esito Positivo');
                return result;
            }
            if (caso.AQP_Contract__c == caso.AQP_Nuovo_Contratto__c) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Errore nella selezione del contratto: scegliere un Nuovo Contratto Uscente diverso dal Contratto Entrante');
                return result;
            }
            if (String.isNotEmpty(caso.AQP_Service_Point__c) && String.isNotEmpty(caso.AQP_Nuovo_Contratto__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c)) {
                Boolean checkImpianto = caso.AQP_Service_Point__c != caso.AQP_Nuovo_Contratto__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c;
                if (checkImpianto) {
                    result.put('result', 'false');
                    result.put('DescrErrore', 'Errore nella selezione del contratto: l\'impianto presente sul case non corrisponde all\'impianto presente sul Nuovo Contratto inserito');
                    return result;
                }
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', 'Attenzione non è possibile associare il contratto per mancanza dell\'impianto sul case o dell\'impianto sul Nuovo Contratto');
                return result;
            }
            result.put('result', 'true');
            return result;
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'E necessario valorizzare valorizzare l Esito Positivo per chiudere il case');
            return result;
        }
    }
    Map<String, String> chiusuraCaseVolturaNegativa(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('chiusuraCaseVolturaNegativa');
        result.put('Validazione', 'chiusuraCaseVolturaNegativa');
        caricaCase(caseId);
        if (caso.Esito__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il campo Esito deve essere valorizzato\n');
            return result;
        } else if ((caso.Esito__c.equalsIgnoreCase('Negativo'))) {
            if (caso.Causale_chiusura__c == null) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Il campo Causale Chiusura deve essere valorizzato\n');
                return result;
            }
            result.put('result', 'true');
            return result;
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'E necessario valorizzare valorizzare l Esito Negativo e la causale di chiusura per chiudere il case');
            return result;
        }
    }
    Map<String, String> chiusuraCasePositiva(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('chiusuraCasePositiva');
        result.put('Validazione', 'chiusuraCasePositiva');
        caricaCase(caseId);
        if (caso.Esito__c == null) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il campo Esito deve essere valorizzato con Accolta\n');
            return result;
        } else if ((caso.Esito__c.equalsIgnoreCase('Positivo'))) {
            result.put('result', 'true');
            return result;
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'E necessario valorizzare valorizzare l\'Esito Positivo per chiudere il case');
            return result;
        }
    }

    Map<String, String> checkRateizzazioneValidation(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkRateizzazioneValidation');
        result.put('Validazione', 'checkRateizzazioneValidation');
        caricaCase(caseId);
        result.put('result', 'false');
        result.put('DescrErrore', 'Impossibile verificare la rateizzazione: Case non trovato.');
        if (caso != null) {
            List<Fattura__c> fatture = [SELECT Id, AQP_Tipo_PDR__c FROM Fattura__c WHERE Case__c = :caseId AND AQP_CheckedPDR__c = true];
            result.put('result', 'false');
            result.put('DescrErrore', 'Nessuna fattura selezionata per il piano di rateizzazione, selezionare almeno una fattura e riprovare');
            if (fatture.size() > 0) {
                String codErr = caso.AQP_EsitoAnalisiPDR_CodErr__c;
                Set<String> codiciUnici = new Set<String>();
                if (String.isNotBlank(codErr)) {
                    for (String cod : codErr.split(';')) {
                        String codTrimmed = cod?.trim();
                        if (String.isNotBlank(codTrimmed)) {
                            codiciUnici.add(codTrimmed);
                        }
                    }
                }
                List<AQP_ErroriSAP_AnalisPDR__mdt> listMsg = [
                        SELECT AQP_CodiceErrore__c, AQP_Origine__c, AQP_Messaggio__c, AQP_Bloccante__c
                        FROM AQP_ErroriSAP_AnalisPDR__mdt
                        WHERE AQP_Origine__c = :caso.Origin AND AQP_CodiceErrore__c IN :codiciUnici AND AQP_Bloccante__c = true LIMIT 1
                ];
                Boolean esitoPopolato = listMsg.size() > 0;
                Boolean esisteAcconto = false;
                Boolean tutteSenzaAcconto = true;
                Boolean fattureInMora = caso.AQP_Fatture_in_mora__c;
                for (Fattura__c f : fatture) {
                    if (f.AQP_Tipo_PDR__c == 'Acconto') esisteAcconto = true;
                    //check specifico per senza acconto per eventuali valorizzazioni aggiunte diverse da Acconto
                    if (f.AQP_Tipo_PDR__c != 'Senza Acconto') tutteSenzaAcconto = false;
                }
                // STANDARD
                if (esitoPopolato || esisteAcconto || fattureInMora) {
                    if (UserInfo.getUserType() == 'PowerPartner') {
                        result.put('result', 'false');
                        result.put('DescrErrore', 'È necessario riclassificare il case con tassonomia informazione e invitare il cliente a recarsi presso le strutture AQP');
                        return result;
                    }
                    if(String.isEmpty(caso.AQP_Tipologia__c)){
                        result.put('result', 'false');
                        result.put('DescrErrore', 'Rateizzazione Standard: è necessario censire il campo Tipologia');
                        return result;
                    }
                    result.put('result', 'true');
                    return result;
                }
                // AUTOMATICA
                else if (tutteSenzaAcconto && !esitoPopolato) {
                    if(String.isNotEmpty(caso.AQP_Tipologia__c)){
                        result.put('result', 'false');
                        result.put('DescrErrore', 'Rateizzazione Automatica: rimuovere la valorizzazione del campo Tipologia');
                        return result;
                    }
                    if (UserInfo.getUserType() != 'PowerPartner') {
                        if (caso.AQP_Data_Inizio__c == null) {
                            result.put('result', 'false');
                            result.put('DescrErrore', 'Rateizzazione Automatica: è necessario censire la Data Inizio');
                            return result;
                        }
                    }
                    result.put('result', 'true');
                    return result;
                }
                // NON DETERMINABILE
                else {
                    result.put('result', 'false');
                    result.put('DescrErrore', 'Configurazione fatture non coerente: non è possibile determinare se la rateizzazione è Standard o Automatica');
                }
            }
        }
        return result;
    }

    Map<String, String> checkEmailDiRicontattoNuovoAllaccio(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkEmailDiRicontattoNuovoAllaccio');
        result.put('Validazione', 'checkEmailDiRicontattoNuovoAllaccio');
        caricaCase(caseId);
        if (caso.AQP_Email_Ricontatto__c == null && !caso.AQP_Email_di_ricontatto_non_disponibile__c) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_email_ricontatto);
            return result;
        } else {
            result.put('result', 'true');
            return result;
        }
    }

    Map<String, String> statoCaseInLavorazione(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('statoCaseInLavorazione');

        result.put('Validazione', 'statoCaseInLavorazione');
        caricaCase(caseId);

        if (caso.Status != AQP_Constants.CASE_STATO_PRESO_IN_CARICO) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il case è nello stato ' + caso.Status + ' e non in "Preso in Carica", non è possibile avanzare il case\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> ulterioriDettagliPresenteEChiuso(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('ulterioriDettagliPresenteEChiuso');

        result.put('Validazione', 'ulterioriDettagliPresenteEChiuso');
        caricaCase(caseId);

        List<AQP_Ulteriori_Dettagli__c> ultDettList = [SELECT Id, AQP_Stato__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c = :AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO];
        if (ultDettList.size() > 0) {
            result.put('result', 'true');
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'E\'necessario censire e chiudere l\'oggetto "Ulteriori Dettagli", dedicato alla raccolta delle specifiche\n');
        }

        return result;
    }

    Map<String, String> preventivoInviatoEFirmato(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('preventivoInviatoEFirmato');

        result.put('Validazione', 'preventivoInviatoEFirmato');
        caricaCase(caseId);

        if (caso.AQP_Preventivo_firmato__c && caso.AQP_Preventivo_inviato__c && caso.AQP_Data_Invio_Preventivo__c != null && caso.AQP_Data_preventivo__c != null) {
            result.put('result', 'true');
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_preventivoInviatoEFirmato);
        }

        return result;
    }

    Map<String, String> preventivoInviato(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('preventivoInviato');

        result.put('Validazione', 'preventivoInviato');
        caricaCase(caseId);

        if (caso.AQP_Preventivo_inviato__c && caso.AQP_Data_Invio_Preventivo__c != null) {
            result.put('result', 'true');
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_preventivoInviato);
        }

        return result;
    }

    Map<String, String> verificaAppuntamento(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('verificaAppuntamento');

        result.put('Validazione', 'verificaAppuntamento');
        //    caricaCase(caseId);
        AggregateResult[] aggrCase = [
                SELECT count(Id) contaAppunt
                FROM AQP_Appuntamento__c
                WHERE AQP_Stato__c = 'APERTO' AND AQP_Case__c = :caseId
        ];

        Integer countAppunt = (Integer) aggrCase[0].get('contaAppunt');
        if (countAppunt == 0) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Non è stato preso nessun appuntamento\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> esistenzaAltroCaseSuBP(Id caseId) {
        caricaCase(caseId);
        return checkEsistenzaAltroCaseSuBP(caseId, '%', '%', '%');
    }

    Map<String, String> esistenzaAltroCaseSuBPTipoRic(Id caseId) {
        caricaCase(caseId);

        return checkEsistenzaAltroCaseSuBP(caseId, caso.AQP_Macrocategoria__c, '%', '%');
    }

    Map<String, String> esistenzaAltroCaseSuBPTipoRicSottoC(Id caseId) {
        caricaCase(caseId);
        return checkEsistenzaAltroCaseSuBP(caseId, caso.AQP_Macrocategoria__c, caso.AQP_Categoria__c, '%');
    }

    Map<String, String> esistenzaAltroCaseSuBPTipoRicSottoCSomm(Id caseId) {
        caricaCase(caseId);
        return checkEsistenzaAltroCaseSuBP(caseId, caso.AQP_Macrocategoria__c, caso.AQP_Categoria__c, caso.AQP_Sottocategoria__c);
    }

    private Map<String, String> checkEsistenzaAltroCaseSuBP(Id caseId, String tipoRichiesta, String sottoClasse, String sommario) {
        System.debug('esistenzaAltroCaseSuAccount');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'esistenzaAltroCaseSuAccount');
        if (!String.isBlank(caso.AccountId)) {
            AggregateResult[] aggrCase = [
                    SELECT count(Id) contaCasi
                    FROM CASE
                    WHERE
                            AQP_Macrocategoria__c LIKE :String.escapeSingleQuotes(tipoRichiesta)
                            AND AQP_Categoria__c LIKE :String.escapeSingleQuotes(sottoClasse)
                            AND AQP_Sottocategoria__c LIKE :String.escapeSingleQuotes(sommario)
                            AND AccountId = :caso.AccountId
                            AND Status != :AQP_Constants.CASE_STATO_CHIUSO
            ];

            Integer countCase = (Integer) aggrCase[0].get('contaCasi');
            if (countCase > 1) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Esistono altri casi aperti su questo Account\n');
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    private Map<String, String> checkLatitudineLongitudine(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkLatitudineLongitudine');
        result.put('result', 'true');

        //START MOD[16/02/2024] r.mauriello@almaviva.it Description: Controllo da skippare per Nuovo Allaccio Figlio
        List<String> valoriImpiantoMultiplo = new List<String>{
                'IDMA', 'IIMA'
        };
        //Recupero il record di ulteriori dettagli
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettagliAllaccio = [
                SELECT Id, AQP_Desc_Tipo_Impianto__c, AQP_Case__r.ParentId, AQP_Case__r.Parent.AQP_Processo__c, AQP_Case__r.Parent.AQP_Service_Point__c
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
        ];
        //** Quando sono in scenario di nuovo allaccio figlio l'ubicazione impianto è creata in automatico > skippo controllo */
        if (!ulterioriDettagliAllaccio.isEmpty()) {
            if (valoriImpiantoMultiplo.contains(ulterioriDettagliAllaccio[0].AQP_Desc_Tipo_Impianto__c)) {
                result.put('result', 'true');
                return result;
            }
        }
        //END MOD[16/02/2024] r.mauriello@almaviva.it Description: Controllo da skippare per Nuovo Allaccio Figlio

        List<AQP_Ubicazione_Impianto__c> ubiImpiantoList = [SELECT Id, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Stradario__c FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato') LIMIT 1];
        if (!ubiImpiantoList.isEmpty()) {
            if (String.isBlank(ubiImpiantoList[0].AQP_Latitudine__c) || String.isBlank(ubiImpiantoList[0].AQP_Longitutine__c) || String.isBlank(ubiImpiantoList[0].AQP_Stradario__c)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'E\'necessario recuperare dal SIT le coordinate e/o lo stradario per l\'ubicazione impianto');
            }
            //[START MOD RM 15/04/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001139
            else if (ubiImpiantoList[0].AQP_Latitudine__c == '0.0' || ubiImpiantoList[0].AQP_Longitutine__c == '0.0') {
                return validationResultHandler(result, false, 'Attenzione: longitudine/latitudine non consentita');
            }
            //[END MOD RM 15/04/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001139
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'Non esiste alcun ubicazione impianto di tipo Idrico o Integrato relazionato al case corrente');
        }
        return result;
    }

    private Map<String, String> checkViaUbicazioneImpianto(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'checkViaUbicazioneImpianto');
        result.put('result', 'true');
        List<AQP_Ubicazione_Impianto__c> ubiImpiantoList = [SELECT Id, AQP_Via__c FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND RecordTypeId = :AQP_Constants.UBICAZIONE_IMPIANTO_RECORDTYPEID LIMIT 1];
        if (!ubiImpiantoList.isEmpty()) {
            if (String.isBlank(ubiImpiantoList.get(0).AQP_Via__c)) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Il campo Via di Ubicazione Impianto non è valorizzato');
            }
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'Non esiste alcun ubicazione impianto relazionato all\'ulteriori dettagli');
        }
        return result;
    }

    private Map<String, String> checkPianoRataStampaPdR(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'checkPianoRataStampaPdR');
        result.put('result', 'true');
        caricaCase(caseId);
        List<Case> caseList = [
                SELECT Id
                FROM Case
                WHERE
                        AQP_Processo__c = 'StampaPDR'
                        AND AQP_Contract__c = :caso.AQP_Contract__c
                        AND Status != :AQP_Constants.CASE_STATO_CHIUSO
                        AND AQP_Numero_Piano_Rata_Testo__c =:caso.AQP_Numero_Piano_Rata_Testo__c
                        AND Id != :caseId
        ];
        if(!caseList.isEmpty()){
            result.put('result', 'false');
            result.put('DescrErrore', 'Esiste già un altro ticket aperto con la stessa tassonomia e lo stesso piano di rateizzazione.');
        }
        return result;
    }

    private Map<String, String> checkUbicazioneImpianto(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'checkUbicazioneImpianto');
        List<AggregateResult> ubiImpiantoAggrResultList = [SELECT Count(Id) numeroUbi, AQP_Tipo_Impianto__c FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND RecordTypeId = :AQP_Constants.UBICAZIONE_IMPIANTO_RECORDTYPEID GROUP BY AQP_Tipo_Impianto__c];

        //List<AQP_Ulteriori_Dettagli__c> ulterioriDettList = [SELECT Id, AQP_Tipo_Somministrazione__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId LIMIT 1];

        //START MOD[16/02/2024] r.mauriello@almaviva.it Description: Controllo da skippare per Nuovo Allaccio Figlio
        List<String> valoriImpiantoMultiplo = new List<String>{
                'IDMA', 'IIMA'
        };
        //Recupero il record di ulteriori dettagli
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettList = [
                SELECT Id, AQP_Desc_Tipo_Impianto__c, AQP_Case__r.ParentId, AQP_Case__r.Parent.AQP_Processo__c, AQP_Case__r.Parent.AQP_Service_Point__c, AQP_Tipo_Somministrazione__c
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
        ];
        //** Quando sono in scenario di nuovo allaccio figlio l'ubicazione impianto è creata in automatico > skippo controllo */
        if (!ulterioriDettList.isEmpty()) {
            if (valoriImpiantoMultiplo.contains(ulterioriDettList[0].AQP_Desc_Tipo_Impianto__c)) {
                result.put('result', 'true');
                return result;
            }
        }
        //END MOD[16/02/2024] r.mauriello@almaviva.it Description: Controllo da skippare per Nuovo Allaccio Figlio

        if (!ubiImpiantoAggrResultList.isEmpty() && !ulterioriDettList.isEmpty()) {
            Map<String, Integer> ubiImpiantoAggrResultMap = new Map<String, Integer>();
            for (AggregateResult a : ubiImpiantoAggrResultList) {
                ubiImpiantoAggrResultMap.put((String) a.get('AQP_Tipo_Impianto__c'), Integer.valueOf(a.get('numeroUbi')));
            }
            if (ulterioriDettList[0].AQP_Tipo_Somministrazione__c != null) {
                Map<String, String> picklistEntriesMap = new Map<String, String>();
                List<Schema.PicklistEntry> picklistEntries = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.fields.AQP_Tipo_Somministrazione__c.getPicklistValues();
                for (Schema.PicklistEntry ple : picklistEntries) {
                    picklistEntriesMap.put(ple.getValue(), ple.getLabel());
                }
                if (ulterioriDettList[0].AQP_Tipo_Somministrazione__c == '1' && ubiImpiantoAggrResultMap.get('Idrico') == 1) {
                    result.put('result', 'true');
                    return result;
                } else if (
                        (ulterioriDettList[0].AQP_Tipo_Somministrazione__c == '0' || ulterioriDettList[0].AQP_Tipo_Somministrazione__c == '4' || ulterioriDettList[0].AQP_Tipo_Somministrazione__c == '2') &&
                                (ubiImpiantoAggrResultMap.get('Integrato') > 0 || (ubiImpiantoAggrResultMap.get('Idrico')) == 1 && ubiImpiantoAggrResultMap.get('Fognante') > 0)
                ) {
                    result.put('result', 'true');
                    return result;
                } else {
                    result.put('result', 'false');
                    String labelValueMessage;
                    if (picklistEntriesMap.containsKey(ulterioriDettList[0].AQP_Tipo_Somministrazione__c)) {
                        labelValueMessage = picklistEntriesMap.get(ulterioriDettList[0].AQP_Tipo_Somministrazione__c);
                    }
                    result.put('DescrErrore', 'I record a sistema di ubicazione impianto non risultano coerenti con il tipo di somministrazione (' + labelValueMessage + ') dell\'ulteriori dettagli');
                }
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', 'Il sistema non è riuscito a recuperare correttamente il tipo di somministrazione dall\'ulteriori dettagli');
            }
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il sistema non è riuscito a recuperare correttamente le informazioni riguardo le ubicazioni impianto o l\'ulteriori dettagli');
        }
        return result;
    }

    private Map<String, String> verificaVerbale(Id caseId) {
        System.debug('verificaVerbale');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'verificaVerbale');
        AggregateResult[] aggrVerbale = null;
        Boolean ritorno = false;
        if (caso.AQP_Tassonomia__r.Verbale__c == 'Verbale Verifica Livello Pressione') {
            ritorno = aQP_GestioneAppUtilityController.CheckVerbaleLivelloPressione(caso);
        } else if (caso.AQP_Tassonomia__r.Verbale__c == 'Verbale S/R Contatore') {
            ritorno = aQP_GestioneAppUtilityController.CheckVerbaleSRContatore(caso);
        } else if (caso.AQP_Tassonomia__r.Verbale__c == 'Verbale Verifica Contatore') {
            ritorno = aQP_GestioneAppUtilityController.CheckVerbaleVerificaContatore(caso);
        } else if (caso.AQP_Tassonomia__r.Verbale__c == 'Verbale Installazione Lettura Contatore') {
            ritorno = aQP_GestioneAppUtilityController.CheckVerbaleInstallLettCont(caso);
        }

        if (ritorno == false) {
            result.put('result', 'false');
            if (caso.AQP_Tassonomia__r.Verbale__c == 'Verbale Installazione Lettura Contatore') {
                result.put('DescrErrore', 'Deve esistere un Verbale chiuso per proseguire.\n');
            } else if (caso.AQP_Tassonomia__r.Verbale__c == 'Verbale Verifica Contatore') {
                result.put('DescrErrore', 'Deve esistere uno ed un solo Verbale di Verifica Contatore\n');
            } else {
                result.put('DescrErrore', 'Deve esistere uno ed un solo Verbale\n');
            }
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    //*[START MOD RM 13/03/2024]  @Author:r.mauriello@almaviva.it @Description: Modificata eleggibilità per controllare la presenza di case con stesso BP e Stradario su UbImpianto
    private Map<String, String> checkEsistenzaUlterioreCaseSuStessoBPeStessaUbiFornitura(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkEsistenzaUlterioreCaseSuStessoBPeStessaUbiFornitura');
        Id stradarioIdDaControllare;
        Boolean stradarioTrovato = false;
        caricaCase(caseId);
        if (!String.isBlank(caso.AccountId)) {
            List<AQP_Ulteriori_Dettagli__c> ulterDettListCaseCorrente = [SELECT Id, AQP_Case__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId];
            if (!ulterDettListCaseCorrente.isEmpty()) {
                List<AQP_Ubicazione_Impianto__c> ubiListCaseCorrente = [
                        SELECT Id, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, AQP_Stradario__c
                        FROM AQP_Ubicazione_Impianto__c
                        WHERE AQP_Ulteriori_Dettagli__c = :ulterDettListCaseCorrente[0].Id AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
                ];
                if (!ubiListCaseCorrente.isEmpty()) {
                    stradarioIdDaControllare = ubiListCaseCorrente[0].AQP_Stradario__c != null ? ubiListCaseCorrente[0].AQP_Stradario__c : null;
                    if (stradarioIdDaControllare != null) {
                        List<Case> caseList = [
                                SELECT Id, Status, AccountId, RecordTypeId
                                FROM CASE
                                WHERE RecordTypeId = :caso.RecordTypeId AND AccountId = :caso.AccountId AND Status != :AQP_Constants.CASE_STATO_CHIUSO AND Id != :caseId
                        ];
                        if (!caseList.isEmpty()) {
                            List<AQP_Ulteriori_Dettagli__c> ulterDettList = [SELECT Id, AQP_Case__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c IN :caseList];
                            if (!ulterDettList.isEmpty()) {
                                List<AQP_Ubicazione_Impianto__c> ubiImpList = [
                                        SELECT Id, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, AQP_Stradario__c
                                        FROM AQP_Ubicazione_Impianto__c
                                        WHERE AQP_Ulteriori_Dettagli__c IN :ulterDettList AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
                                ];
                                if (!ubiImpList.isEmpty()) {
                                    for (AQP_Ubicazione_Impianto__c ubiImp : ubiImpList) {
                                        if (ubiImp.AQP_Stradario__c == stradarioIdDaControllare) {
                                            stradarioTrovato = true;
                                        }
                                    }
                                    if (stradarioTrovato) {
                                        return validationResultHandler(result, false, 'Esistono altri casi "In lavorazione" con questa Tassonomia,BP e ubicazione impianto\n');
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        return validationResultHandler(result, true, null);
    }

    Map<String, String> verificaMCubioIllegibile(Id caseId) {
        String parametriMcubi = 'AQP_MCubi__c#null#Compilare il campo mCubi o segnalare la lettura come illegibile';
        String parametriLetturaIllegibile = 'AQP_MCubi__c#false#Compilare il campo mCubi o segnalare la lettura come illegibile';
        Map<String, String> resMCubi = verificaCampoStringa(caseId, parametriMcubi);
        Map<String, String> resLetturaIllegibile = verificaCampoStringa(caseId, parametriLetturaIllegibile);

        System.debug('resMcubi : ' + resMCubi);
        System.debug('resLetturaIllegibile : ' + resLetturaIllegibile);

        Map<String, String> result = new Map<String, String>();
        if (resMCubi.get('result') == 'false' && resLetturaIllegibile.get('result') == 'false') {
            System.debug('---debug: nel doppio false');
            return resMCubi;
        }
        result.put('result', 'true');
        return result;
    }

    Map<String, String> completamentoDatiPresenteEChiuso(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'completamentoDatiPresenteEChiuso');
        AggregateResult[] aggrCompletamentoDati = [
                SELECT count(Id) contaRecordCompletamentoDati
                FROM AQP_Completamento_Dati__c
                WHERE AQP_Case__c = :caseId AND AQP_Stato__c = :AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO
        ];

        Integer countRecCompletamentoDati = (Integer) aggrCompletamentoDati[0].get('contaRecordCompletamentoDati');
        if (countRecCompletamentoDati == 0) {
            result.put('result', 'false');
            result.put('DescrErrore', System.Label.AQP_Errore_completamento_dati);
        } else {
            result.put('result', 'true');
        }
        return result;
    }

    Map<String, String> preventivofirmatoCompletamentoDati(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'preventivofirmatoCompletamentoDati');
        List<AQP_Completamento_Dati__c> complDatiList = [SELECT Id, AQP_Preventivo_firmato__c FROM AQP_Completamento_Dati__c WHERE AQP_Case__c = :caseId LIMIT 1];
        if (!complDatiList.isEmpty()) {
            if (complDatiList[0].AQP_Preventivo_firmato__c) {
                result.put('result', 'true');
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per avanzare con il completamento dati è necessario che il campo "Preventivo firmato" sia true');
            }
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il sistema non è riuscito a recuperare correttamente il record di completamento dati');
        }
        return result;
    }

    Map<String, String> contrattoFirmatoCompletamentoDati(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        result.put('Validazione', 'contrattoFirmatoCompletamentoDati');
        List<AQP_Appuntamento__c> taskEsitiGeoCall = [
                SELECT Id, AQP_ContrattoObbligatorio__c
                FROM AQP_Appuntamento__c
                WHERE AQP_Case__c = :caseId
                ORDER BY CreatedDate DESC
                LIMIT 1
        ];
        List<AQP_Completamento_Dati__c> complDatiList = [SELECT Id, AQP_Contratto_firmato__c FROM AQP_Completamento_Dati__c WHERE AQP_Case__c = :caseId LIMIT 1];

        if (!taskEsitiGeoCall.isEmpty() && !complDatiList.isEmpty()) {
            if (taskEsitiGeoCall[0].AQP_ContrattoObbligatorio__c == 'S' && !complDatiList[0].AQP_Contratto_firmato__c) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Per avanzare con il completamento dati è necessario che il campo "Contratto Firmato" sia true');
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'Il sistema non è riuscito a recuperare correttamente le informazioni riguardo l obbligatorietà del contratto');
        }
        return result;
    }

    Map<String, String> verificaCampoStringa(Id caseId, String parametri) {
        System.debug('verificaCampoStringa');
        List<SObject> sobjList = new List<SObject>();
        Map<String, String> result = new Map<String, String>();

        List<String> param = parametri.split('#');
        if (!(param.size() == 3)) {
            result.put('Validazione', 'verificaCampoStringa');
            result.put('result', 'false');
            result.put('DescrErrore', 'Numero parametri errato');
            return result;
        }

        String fieldApiName = param[0];
        String valore = param[1];
        String messaggioErrore = param[2];
        String queryString = 'SELECT Id,' + fieldApiName + ' FROM Case WHERE Id=:caseId LIMIT 1';
        //caricaCase(caseId);
        try {
            sobjList = Database.query(queryString);
        } catch (QueryException qrEx) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineValidation', 'verificaCampoStringa', JSON.serialize(parametri), qrEx.getMessage(), String.valueOf(qrEx.getLineNumber()), 'AQP_Log_RT');
        }
        result.put('Validazione', 'verificaCampoStringa');
        // Esempio: "AQP_OrdineOperazione__c#null#ciao a tutti" => se ordien operazione == null => mostrami l'errore ciao a tutti
        try {
            //String fieldValueFromCase = (String);
            String fieldValueFromCase = String.valueOf(sobjList[0].get(fieldApiName));
            Boolean ritorno = true;

            if (valore == 'null') {
                valore = null;
            }
            //system.debug('ValoreSulCampoInString: ' + fieldValueFromCase + ' -- Valore: ' + valore);
            if (fieldValueFromCase == valore) {
                ritorno = false;
            }

            if (ritorno == false) {
                result.put('result', 'false');
                result.put('DescrErrore', messaggioErrore + '\n');
            } else {
                result.put('result', 'true');
            }
        } catch (Exception err) {
            result.put('result', 'false');
            result.put('DescrErrore', err.getMessage());
        }

        return result;
    }

    /* START MOD 09/01/2024 Author:a.musto@almaviva.it */
    Map<String, String> verificaCampoCheckbox(Id caseId, String parametri) {
        System.debug('verificaCampoCheckbox');
        List<SObject> sobjList = new List<SObject>();
        Map<String, String> result = new Map<String, String>();

        List<String> param = parametri.split('#');
        if (!(param.size() == 3)) {
            result.put('Validazione', 'verificaCampoCheckbox');
            result.put('result', 'false');
            result.put('DescrErrore', 'Numero parametri errato');
            return result;
        }

        String fieldApiName = param[0];
        String valoreStr = param[1];
        Boolean valore = false;
        String messaggioErrore = param[2];
        String queryString = 'SELECT Id,' + fieldApiName + ' FROM Case WHERE Id=:caseId LIMIT 1';

        if (!valoreStr.equalsIgnoreCase('false') && !valoreStr.equalsIgnoreCase('true')) {
            result.put('Validazione', 'verificaCampoCheckbox');
            result.put('result', 'false');
            result.put('DescrErrore', 'Valore Booleano Errato, inserire o true o false!');
            return result;
        }
        //caricaCase(caseId);
        try {
            sobjList = Database.query(queryString);
        } catch (QueryException qrEx) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineValidation', 'verificaCampoCheckbox', JSON.serialize(parametri), qrEx.getMessage(), String.valueOf(qrEx.getLineNumber()), 'AQP_Log_RT');
        }
        result.put('Validazione', 'verificaCampoCheckbox');
        // Esempio: "AQP_OrdineOperazione__c#null#ciao a tutti" => se ordien operazione == null => mostrami l'errore ciao a tutti
        try {
            //String fieldValueFromCase = (String);
            Boolean fieldValueFromCase = Boolean.valueOf(sobjList[0].get(fieldApiName));
            Boolean ritorno = true;

            valore = Boolean.valueOf(valoreStr);

            //system.debug('ValoreSulCampoInString: ' + fieldValueFromCase + ' -- Valore: ' + valore);
            if (fieldValueFromCase == valore) {
                ritorno = false;
            }

            if (ritorno == false) {
                result.put('result', 'false');
                result.put('DescrErrore', messaggioErrore + '\n');
            } else {
                result.put('result', 'true');
            }
        } catch (Exception err) {
            result.put('result', 'false');
            result.put('DescrErrore', err.getMessage());
        }

        return result;
    }
    /* END MOD 09/01/2024 Author:a.musto@almaviva.it */

    Map<String, String> verificaCampoStringaLookup(Id caseId, String parametri) {
        List<SObject> sobjList = new List<SObject>();
        Map<String, String> result = new Map<String, String>();

        List<String> param = parametri.split('#');
        if (!(param.size() == 3)) {
            result.put('Validazione', 'verificaCampoStringa');
            result.put('result', 'false');
            result.put('DescrErrore', 'Numero parametri errato');
            return result;
        }

        String fieldApiName = param[0];
        String valore = param[1];
        String messaggioErrore = param[2];
        String queryString = 'SELECT Id,' + fieldApiName + ' FROM Case WHERE Id=:caseId LIMIT 1';
        //caricaCase(caseId);
        try {
            sobjList = Database.query(queryString);
        } catch (QueryException qrEx) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineValidation', 'verificaCampoStringa', JSON.serialize(parametri), qrEx.getMessage(), String.valueOf(qrEx.getLineNumber()), 'AQP_Log_RT');
        }
        result.put('Validazione', 'verificaCampoStringa');
        // Esempio: "AQP_OrdineOperazione__c#null#ciao a tutti" => se ordien operazione == null => mostrami l'errore ciao a tutti
        try {
            //String fieldValueFromCase = (String);
            Map<String, Object> fieldsToValue = sobjList[0].getPopulatedFieldsAsMap();
            System.debug('Result ' + fieldsToValue.get(fieldApiName));
            String fieldValueFromCase = null;
            if (fieldsToValue.get(fieldApiName) != null) {
                fieldValueFromCase = String.valueOf(sobjList[0].get(fieldApiName));
            }
            Boolean ritorno = true;

            if (valore == 'null') {
                valore = null;
            }
            //system.debug('ValoreSulCampoInString: ' + fieldValueFromCase + ' -- Valore: ' + valore);
            if (fieldValueFromCase == valore) {
                ritorno = false;
            }

            if (ritorno == false) {
                result.put('result', 'false');
                result.put('DescrErrore', messaggioErrore + '\n');
            } else {
                result.put('result', 'true');
            }
        } catch (Exception err) {
            result.put('result', 'false');
            result.put('DescrErrore', err.getMessage());
        }

        return result;
    }

    Map<String, String> confrontoDate(Id caseId, String parametri) {
        System.debug('confrontoDate');

        Map<String, String> result = new Map<String, String>();

        List<String> param = parametri.split('#');
        if (!(param.size() == 4)) {
            result.put('Validazione', 'confrontoDate');
            result.put('result', 'false');
            result.put('DescrErrore', 'Numero parametri errato');
            return result;
        }

        //api_data1#api_data2#operazione#messagio
        String fieldApiNameFirstDate = param[0];
        String fieldApiNameSecondDate = param[1];
        String operazioneConfronto = param[2];
        String messaggioErrore = param[3];

        caricaCase(caseId);
        result.put('Validazione', 'confrontoDate');

        try {
            Datetime firstDateFromCase = (Datetime) caso.get(fieldApiNameFirstDate);
            Datetime secondDateFromCase;
            if (fieldApiNameSecondDate.equalsIgnoreCase('TODAY')) {
                secondDateFromCase = Date.today();
            } else if (fieldApiNameSecondDate.equalsIgnoreCase('NOW')) {
                secondDateFromCase = Datetime.now();
            } else {
                secondDateFromCase = (Datetime) caso.get(fieldApiNameSecondDate);
            }
            Boolean ritorno = true;

            if (operazioneConfronto == '>') {
                if (firstDateFromCase > secondDateFromCase) {
                    ritorno = false;
                }
            } else if (operazioneConfronto == '<') {
                if (firstDateFromCase < secondDateFromCase) {
                    ritorno = false;
                }
            } else if (operazioneConfronto == '>=') {
                if (firstDateFromCase >= secondDateFromCase) {
                    ritorno = false;
                }
            } else if (operazioneConfronto == '<=') {
                if (firstDateFromCase <= secondDateFromCase) {
                    ritorno = false;
                }
            }

            if (ritorno == false) {
                result.put('result', 'false');
                result.put('DescrErrore', messaggioErrore + '\n');
            } else {
                result.put('result', 'true');
            }
        } catch (Exception err) {
            result.put('result', 'false');
            result.put('DescrErrore', err.getMessage());
        }

        return result;
    }

    //[START MOD 10/10/2023] @Author:do.migliaccio@almaviva.it @Description: Validazione per controllare l'esistenza di records relazionati al case
    Map<String, String> checkCaseRecordRelazionati(Id caseId, String parametri) {
        System.debug('checkCaseRecordRelazionati');
        Map<String, String> result = new Map<String, String>();
        //Parametri: object#apiNameDellaLookupACase#MessaggioErrore
        //Esempio: 'Fattura__c#Case__c#Non esistono Fatture per il corrente case.'
        List<String> param = parametri.split('#');
        if (!(param.size() == 3)) {
            result.put('Validazione', 'checkCaseRecordRelazionati');
            result.put('result', 'false');
            result.put('DescrErrore', 'Numero parametri errato');
            return result;
        }

        String objectName = param[0];
        String apiFieldLookupCase = param[1];
        String messaggioErrore = param[2];

        String queryString = 'SELECT Id FROM ' + objectName + ' WHERE ' + apiFieldLookupCase + '=:caseId';
        result.put('Validazione', 'checkCaseRecordRelazionati');
        List<SObject> sobjList = new List<SObject>();
        try {
            sobjList = Database.query(queryString);
        } catch (QueryException qrEx) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineValidation', 'checkCaseRecordRelazionati', JSON.serialize(parametri), qrEx.getMessage(), String.valueOf(qrEx.getLineNumber()), 'AQP_Log_RT');
        }

        try {
            //Se la query ti ritorna lista vuota vuol dire che non ha trovato records dell'oggetto indicato relazionati al case indicato.
            if (sobjList.isEmpty()) {
                result.put('result', 'false');
                result.put('DescrErrore', messaggioErrore + '\n');
            } else {
                result.put('result', 'true');
            }
        } catch (Exception err) {
            result.put('result', 'false');
            result.put('DescrErrore', err.getMessage());
        }
        return result;
    }
    //[END MOD 10/10/2023] @Author:do.migliaccio@almaviva.it @Description: Validazione per controllare l'esistenza di records relazionati al case

    //[START MOD 12/10/2023] @Author:do.migliaccio@almaviva.it @Description: Validazione per controllare campi popolati in mutua esclusione
    Map<String, String> campiMutuaEsclusione(Id caseId, String parametri) {
        System.debug('campiMutuaEsclusione');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        List<String> param = parametri.split('#');
        if ((param.size() < 3)) {
            result.put('Validazione', 'campiMutuaEsclusione');
            result.put('result', 'false');
            result.put('DescrErrore', 'Numero parametri errato');
            return result;
        }
        String message = param.remove(0);
        Integer noNullFields = 0;
        for (String s : param) {
            if (caso.get(s) != null && caso.get(s) != false) {
                noNullFields++;
            }
        }

        //Se esistono campi non compilati o più di un campo compilato, la mutua esclusione non è rispettata => errore
        if (noNullFields == 0 || noNullFields > 1) {
            result.put('result', 'false');
            result.put('DescrErrore', message + '\n');
        } else {
            result.put('result', 'true');
        }
        return result;
    }
    //[END MOD 12/10/2023] @Author:do.migliaccio@almaviva.it @Description: Validazione per controllare campi popolati in mutua esclusione

    /**
     * Eleggibilità - Start
     *
     * @param caseId
     *
     * @return
     **/
    Map<String, String> segnalazioneSuContratto(Id caseId) {
        caricaCase(caseId);
        return checkSegnalazioneSuContratto(caseId, '%', '%', '%');
    }

    //Per ora mi fermo qui perchè per ora le eleggibilità che ho visto ragionano per tipo richiesta
    Map<String, String> segnalazioneSuContrattoTipoRich(Id caseId) {
        caricaCase(caseId);
        return checkSegnalazioneSuContratto(caseId, caso.AQP_Macrocategoria__c, '%', '%');
    }

    Map<String, String> segnalazioneSuContrattoTipoRicSottoC(Id caseId) {
        caricaCase(caseId);
        return checkSegnalazioneSuContratto(caseId, caso.AQP_Macrocategoria__c, caso.AQP_Categoria__c, '%');
    }

    Map<String, String> segnalazioneSuContrattoTipoRicSottoCSomm(Id caseId) {
        caricaCase(caseId);
        return checkSegnalazioneSuContratto(caseId, caso.AQP_Macrocategoria__c, caso.AQP_Categoria__c, caso.AQP_Sottocategoria__c);
    }

    private Map<String, String> checkSegnalazioneSuContratto(Id caseId, String tipoRichiesta, String sottoClasse, String sommario) {
        //Se esiste segnalazione dello stesso tipo sul Contratto
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'esistenzaSegnalazioneStessoTipoSuContratto');

        if (String.isBlank(caso.AQP_Contract__c)) {
            result.put('result', 'true');
        } else {
            AggregateResult[] aggrCase = [
                    SELECT count(Id) contaCasi
                    FROM CASE
                    WHERE
                            AQP_Macrocategoria__c LIKE :String.escapeSingleQuotes(tipoRichiesta)
                            AND AQP_Categoria__c LIKE :String.escapeSingleQuotes(sottoClasse)
                            AND AQP_Sottocategoria__c LIKE :String.escapeSingleQuotes(sommario)
                            AND AQP_Contract__c = :caso.AQP_Contract__c
                            AND Status != :AQP_Constants.CASE_STATO_CHIUSO
            ];

            Integer countCase = (Integer) aggrCase[0].get('contaCasi');
            if (countCase > 1) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Esistono altri casi aperti di questo tipo su questo Contratto\n');
            } else {
                result.put('result', 'true');
            }
        }

        return result;
    }

    private Map<String, String> warningComune() {
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'warningComuni');
        result.put('result', 'false');
        result.put('DescrErrore', 'In caso di Comune inserire i campi CUU, CIG, CUP ed eventualmente allegare le delibere\n');
        return result;
    }
    private Map<String, String> warningVisureCatastali() {
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'warningVisureCatastali');
        result.put('result', 'false');
        result.put('DescrErrore', 'Se necessario, in base alla variazione dei dati effettuata, ricordarsi di allegare le Visure Catastali');
        return result;
    }

    private Map<String, String> checkComuniPerContoTerzi(Id caseId) {
        //Se il comune indicato sul contratto rientra nella tabella dei reparti e il flag 'Conto terzi fogna' = true
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkComuniPerContoTerzi');

        if (caso.AQP_Contract__c != null) {
            Contract c = null;
            c = [SELECT AQP_Comune_immobile_da_servire__c FROM Contract WHERE Id = :caso.AQP_Contract__c LIMIT 1];
            if (c != null && !String.isEmpty(c.AQP_Comune_immobile_da_servire__c)) {
                List<AQP_Reparti__c> repartiTerzeParti = new List<AQP_Reparti__c>([SELECT Id FROM AQP_Reparti__c WHERE AQP_Conto_Terzi_Fogna__c = TRUE AND AQP_Comune__c = :c.AQP_Comune_immobile_da_servire__c]);
                if (repartiTerzeParti.size() > 0) {
                    //Significa che ho messo sul contratto legato al case un comune per contro di terzi
                    result.put('result', 'false');
                    result.put(
                            'DescrErrore',
                            'Attenzione! \n' + 'Se la presente richiesta riguarda la componente “fognario” è necessario procedere con le nuove tassonomie “Richiesta Scritta - IA64 - Da utente a comune gestore fogn/dep ”, “Richiesta Scritta - IA65 - Da comune gestore fogn/dep a utente”. \n'
                    );
                } else {
                    result.put('result', 'true');
                }
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    private Map<String, String> checkEsistenzaServiceMeterContatoreSulCase(Id caseId) {
        System.debug('checkEsistenzaServiceMeterContatoreSulCase');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkEsistenzaServiceMeterContatoreSulCase:');
        if (!String.isBlank(caso.AQP_Service_Point__c)) {
            List<vlocity_cmt__InventoryItem__c> serviceMeterList = [SELECT Id, vlocity_cmt__ServicePointId__c, RecordTypeId FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__ServicePointId__c = :caso.AQP_Service_Point__c AND RecordTypeId = :AQP_Constants.CONTATORE_RT];
            if (serviceMeterList.size() > 0) {
                result.put('result', 'true');
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', System.Label.AQP_Errore_ServiceMeterContatore);
            }
        } else {
            result.put('result', 'true');
        }

        return result;
    }
    //il place è required a layout del service point vlocity
    /*private Map<String, String> checkEsistenzaPlace(Id caseId) {
        System.debug('checkEsistenzaPlace');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkEsistenzaPlace:');


        if (!String.isBlank(caso.AQP_Service_Point__c)) {
            if (!String.isBlank(caso.AQP_Service_Point__r.vlocity_cmt__PremisesId__c)) {
                result.put('result', 'true');
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', System.Label.AQP_Errore_Place);
            }
        } else {
            result.put('result', 'true');
        }

        return result;

    }*/

    private Map<String, String> checkEsistenzaAltroCaseSpecificoSulContratto(Id caseId, String tipologiaCaseString, String recordTypeCaseDaVerificareDevName) {
        System.debug('checkEsistenzaAltroCaseSpecificoSulContratto');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkEsistenzaAltroCaseSpecificoSulContratto: ' + tipologiaCaseString);

        if (!String.isBlank(caso.AQP_Contract__c)) {
            AggregateResult[] aggrCase = [
                    SELECT count(Id) contaCasi
                    FROM CASE
                    WHERE RecordTypeId = :recordTypeCaseDaVerificareDevName AND AQP_Contract__c = :caso.AQP_Contract__c AND Status != :AQP_Constants.CASE_STATO_CHIUSO AND Id != :caseId AND Id != :caso.parentId
            ];

            Integer countCase = (Integer) aggrCase[0].get('contaCasi');
            if (countCase > 0) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Esistono altri casi aperti di ' + tipologiaCaseString + ' su questo Contratto\n');
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }
        return result;
    }

    /**
     * Eleggibilità - End
     *
     * @param caseId
     **/

    void caricaCase(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('caricaCase');

        if (!casoCaricato) {
            System.debug('caricaCase Riuscito');
            caso = [
                    SELECT
                            Id,
                            AQP_Case_creato_automaticamente__c,
                            AQP_Abitato__c,
                            AQP_DataRispostaScrittaSend__c,
                            AQP_CA_Uscente__r.ParentId,
                            AQP_CA_Uscente__c,
                            AQP_BP_Uscente__c,
                            ParentId,
                            Status,
                            AQP_Processo__c,
                            AQP_MCubi__c,
                            AQP_ContrattoOriginario__c,
                            AQP_Lettura_Illegibile__c,
                            Description,
                            AccountId,
                            AQP_BillingAccount__c,
                            AQP_BillingAccount__r.ParentId,
                            AQP_Contract__c,
                            ContactId,
                            AQP_Lead__c,
                            Esito__c,
                            Causale_chiusura__c,
                            AQP_Macrocategoria__c,
                            AQP_Categoria__c,
                            AQP_Sottocategoria__c,
                            AQP_Contrattualizzato__c,
                            AQP_Data_richiesta__c,
                            AQP_Tassonomia__r.Verbale__c,
                            AQP_Data_Invio_Parere__c,
                            AQP_Tipologia_Autorizzazione__c,
                            AQP_Stato_Richiesta_Autorizzazione__c,
                            AQP_Num_Autorizzazione_Sca__c,
                            AQP_Oneri_da_addebitare__c,
                            AQP_Indirizzo_Ubicazione__City__s,
                            AQP_Indirizzo_Ubicazione__CountryCode__s,
                            AQP_Numero_m3_richiesti__c,
                            AQP_Indirizzo_Ubicazione__PostalCode__s,
                            AQP_Indirizzo_Ubicazione__StateCode__s,
                            AQP_Indirizzo_Ubicazione__Street__s,
                            AQP_Preventivo_inviato__c,
                            AQP_Preventivo_firmato__c,
                            AQP_Lavori_completati__c,
                            AQP_Service_Point__c,
                            AQP_Pagamento_avvenuto__c,
                            AQP_Data_PEC_A_Comune_IA64__c,
                            AQP_Data_Ricezione_PEC_Da_Comune_IA65__c,
                            AQP_Data_Invio_Pec_Cliente_IA65__c,
                            AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                            AQP_Emissione_Fattura_di_rettifica__c,
                            AQP_Data_Invio_Preventivo__c,
                            AQP_Data_preventivo__c,
                            AQP_checkPECLetteraAttached__c,
                            RecordTypeId,
                            AQP_Contatore_Accessibile__c,
                            AQP_Data_esecuzione_appuntamento__c,
                            AQP_Data_appuntamento_concordato__c,
                            AQP_Email_Ricontatto__c,
                            AQP_Email_di_ricontatto_non_disponibile__c,
                            AQP_Migrato__c,
                            Parent.AQP_Migrato__c,
                            AQP_Digitare_fatture_SD__c,
                            AQP_Tipologia__c,
                            AQP_Contract__r.AQP_Categoria_tariffa__c,
                            AQP_Contract__r.AQP_Operando_AF_NUMCO__c,
                            AQP_Moroso__c, AQP_AccolloDebitoria__c, AQP_DataAccolloDebitoria__c,//MMAGNA 20251605 - Voltura
                            AQP_Stato_Preventivo__c, AQP_Matricola_Contatore_Sub__c, AQP_Causale_Rilevazione_Lettura__c, AQP_Nuovo_Contratto__c, AQP_Nuovo_Contratto__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_EsitoAnalisiPDR_CodErr__c,AQP_Numero_Piano_Rata_Testo__c,Origin,AQP_Fatture_in_mora__c,AQP_Data_Inizio__c
                    FROM CASE
                    WHERE Id = :caseId AND Status != :AQP_Constants.CASE_STATO_CHIUSO
            ];
            casoCaricato = true;
        }

        return;
    }
    public List<Validazione> parseValidazione(Map<String, Object> input) {
        //        System.debug('Validazione Input: ' + JSON.serialize(input));
        Object listaVal = input.get('ListaValidazioni');
        String strJson = JSON.serialize(input.get('ListaValidazioni'));
        //        System.debug('ListaVal:' + listaVal);
        System.debug('strJson:' + strJson);
        List<Validazione> valInput = new List<Validazione>();
        try {
            if (!String.isBlank(strJson)) {
                valInput = (List<Validazione>) JSON.deserialize(strJson, List<Validazione>.class);
            }
        } catch (Exception e) {
            System.debug('Exc**: ' + e.getMessage());
        }
        /*        if(listaVal != null  ) {
            System.debug('strJson diverso da null' );
            System.debug('valinput:' + valInput);
        }
*/
        //        System.debug('valInput:' + valInput);

        return valInput;
    }

    /* START MOD 25/07/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
    Map<String, String> maxNumFattureRelatedToCase(Id caseId, String maxNumberStr) {
        Integer maxNumber = Integer.valueOf(maxNumberStr);
        Map<String, String> result = new Map<String, String>();
        System.debug('maxNumFattureRelatedToCase');
        result.put('Validazione', 'maxNumFattureRelatedToCase');
        caricaCase(caseId);

        List<Fattura__c> fList = [SELECT Id FROM Fattura__c WHERE Case__c = :caseId];

        if (fList.size() > maxNumber) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Per questo processo è consentito allegare al massimo ' + maxNumberStr + ' Fatture\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> emissioneFatturaRequired(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('emissioneFatturaRequired');
        result.put('Validazione', 'emissioneFatturaRequired');
        caricaCase(caseId);

        List<AQP_Fattura_di_Rettifica__c> fList = [SELECT Id FROM AQP_Fattura_di_Rettifica__c WHERE AQP_Case__c = :caseId];

        if (String.isEmpty(caso.AQP_Emissione_Fattura_di_rettifica__c)) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Per chiudere il Case il campo "Emissione Fattura di rettifica" deve essere compilato!\n');
        } else if (caso.AQP_Emissione_Fattura_di_rettifica__c.equalsIgnoreCase('Fattura di rettifica emessa e allegata') && fList.size() < 1 && !String.isEmpty(caso.Esito__c) && caso.Esito__c.equalsIgnoreCase('Positivo')) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Per chiudere il Case ci deve essere almeno una Fattura di rettifica allegata!!\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }

    Map<String, String> checkParereSascuChiuso(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkParereSascuChiuso');
        result.put('Validazione', 'checkParereSascuChiuso');

        List<AQP_Parere_SASCU__c> parereSASCUChiusiList = [SELECT Id, AQP_Case__c, AQP_Stato__c FROM AQP_Parere_SASCU__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c = :AQP_Constants.PARERE_STATO_CHIUSO];

        if (parereSASCUChiusiList.size() > 0) {
            result.put('result', 'true');
        } else {
            List<Case> caseList = [SELECT Id, AQP_Migrato__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                if (caseList[0].AQP_Migrato__c) {
                    result.put('result', 'true');
                } else {
                    result.put('result', 'false');
                    result.put('DescrErrore', System.Label.AQP_Errore_Parere_SASCU);
                }
            }
        }
        return result;
    }

    private Map<String, String> checkEsistenzaAltroCaseDiInnovazioneSulContratto(Id caseId) {
        System.debug('checkEsistenzaAltroDiInnovazioneSulContratto');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkEsistenzaAltroDiInnovazioneSulContratto');

        if (!String.isBlank(caso.AQP_Contract__c)) {
            AggregateResult[] aggrCase = [
                    SELECT count(Id) contaCasi
                    FROM CASE
                    WHERE
                            (RecordTypeId = :AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID
                            OR RecordTypeId = :AQP_Constants.INNOVAZIONE_SENZA_PREVENTIVO_RECORDTYPEID
                            OR RecordTypeId = :AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID)
                            AND AQP_Contract__c = :caso.AQP_Contract__c
                            AND Status != :AQP_Constants.CASE_STATO_CHIUSO
                            AND Id != :caseId
                            AND Id != :caso.parentId
            ];
            Integer countCase = (Integer) aggrCase[0].get('contaCasi');
            if (countCase > 0) {
                result.put('result', 'false');
                result.put('DescrErrore', 'Esistono altri casi aperti di Innovazione su questo Contratto\n');
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }
        return result;
    }

    Map<String, String> checkPECLetteraOnClousure(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkPECLetteraOnClousure');
        result.put('Validazione', 'checkPECLetteraOnClousure');
        caricaCase(caseId);

        if (!caso.AQP_checkPECLetteraAttached__c) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Per chiudere il Case bisogna assicurarsi che il campo "Allegata lettera di chiusura o PEC" sia spuntato!\n');
        } else {
            result.put('result', 'true');
        }

        return result;
    }
    /* END MOD 25/07/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/

    global class Validazione {
        public String Validazione;
        public String Name;
        public String Operazione;
        public String Fase;
        public String Processo;
        public String Id;
        public String Parametri;
        public Boolean Bloccante;
    }

    /*
    public class Wrp_DM_Nuovo_Task {
        public String IndicatoreArera;
        public String Parametri;
        public String Azione;
        public String OperazioneSuccessiva;
        public String FaseSuccessiva;
        public String Step;
        public String LabelAzione;
        public String TipoAzione;
    }

    public class WrpCase {
        public String AQP_Canale_di_ingresso__c;
        public String AQP_Processo__c;
        public String AQP_Data_richiesta__c;
        public String Esito;
        public Id id;
    }

    private class WrpTask {
        public String AQP_Operazione_Successiva__c;
        public String AQP_Tipo_Azione__c;
        public String Azione;
        public String AQP_Fase_Successiva__c;
        public String AQP_Azione__c;
        public String AQP_Parametri__c;
        public String AQP_Fase__c;
        public String AQP_OrdineOperazione__c;
        public Id id;
        public Id WhatId;
        public WrpCase case;        
    }

    private class Wrp_DR_Gestisci_Task {
        public WrpTask task;
    }
    */

    /* START MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/
    Map<String, String> verificaDigitareFattureSD(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('verificaDigitareFattureSD');
        result.put('Validazione', 'verificaDigitareFattureSD');
        caricaCase(caseId);

        if (String.isNotBlank(caso.AQP_Digitare_fatture_SD__c)) {
            result.put('result', 'true');
            return result;
        }

        if (String.isNotBlank(caso.Esito__c) && caso.Esito__c.equalsIgnoreCase('Negativo')) {
            result.put('result', 'true');
            return result;
        }

        List<Fattura__c> fList = [SELECT Id FROM Fattura__c WHERE Case__c = :caseId];
        if (fList.size() > 0) {
            result.put('result', 'true');
            return result;
        }

        result.put('result', 'false');
        result.put('DescrErrore', 'Per avanzare il Case è necessario allegare una fattura o compilare il campo "Digitare fatture SD"');

        return result;
    }
    /* END MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/

    /* START MOD 15/01/2024 Author:a.musto@almaviva.it BUG BG-000651*/
    Map<String, String> warningTextEleg(Id caseId, String warnText) {
        Map<String, String> result = new Map<String, String>();
        System.debug('warningTextEleg');
        result.put('Eleggibilità', 'warningTextEleg');
        caricaCase(caseId);

        result.put('result', 'false');
        result.put('DescrErrore', warnText + '\n');

        return result;
    }
    /* END MOD 15/01/2024 Author:a.musto@almaviva.it BUG BG-000651*/

    /* START MOD 18/01/2024 Author:a.musto@almaviva.it BG-000578*/
    Map<String, String> checkTipologiaCaseField(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkTipologiaCaseField');
        result.put('Validazione', 'checkTipologiaCaseField');
        caricaCase(caseId);

        if (String.isBlank(caso.AQP_Tipologia__c)) {
            result.put('result', 'true');
            return result;
        }

        String tipologia = caso.AQP_Tipologia__c;

        if (!tipologia.equalsIgnoreCase('Rateizzazione')) {
            result.put('result', 'true');
            return result;
        }

        List<Fattura__c> fList = [SELECT Id FROM Fattura__c WHERE Case__c = :caseId];

        if (String.isNotBlank(caso.Esito__c) && caso.Esito__c.equalsIgnoreCase('Negativo')) {
            result.put('result', 'true');
            return result;
        }

        if (fList.size() > 0) {
            result.put('result', 'true');
            return result;
        }

        result.put('result', 'false');
        result.put('DescrErrore', 'Per avanzare il Case è necessario allegare una fattura');

        return result;
    }
    /* END MOD 18/01/2024 Author:a.musto@almaviva.it BG-000578*/

    /* START MOD 31/01/2024 Author:a.musto@almaviva.it BG-000663*/
    Map<String, String> checkCategoriaContrattoSingolarizzazione(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkCategoriaContrattoSingolarizzazione');
        result.put('Validazione', 'checkCategoriaContrattoSingolarizzazione');
        caricaCase(caseId);

        if (String.isBlank(caso.AQP_Contract__c)) {
            result.put('result', 'true');
            return result;
        }

        String tipologia = caso.AQP_Contract__r.AQP_Categoria_tariffa__c;
        String numModuli = caso.AQP_Contract__r.AQP_Operando_AF_NUMCO__c;

        if (String.isNotBlank(tipologia) && (tipologia.equalsIgnoreCase('APD2') || tipologia.equalsIgnoreCase('APD2_C'))) {
            if (tipologia.equalsIgnoreCase('APD2')) {
                if (isIntegerValue(numModuli) && Integer.valueOf(numModuli) > 1) {
                    result.put('result', 'true');
                    return result;
                }
                result.put('result', 'false');
                result.put('DescrErrore', 'Il numero di moduli contrattuali non è adeguato per proseguire con il processo.');

                return result;
            }

            result.put('result', 'true');
            return result;
        }

        result.put('result', 'false');
        result.put('DescrErrore', 'Il processo può essere attivato solo su contratti esistenti ad uso Domestico');

        return result;
    }
    Boolean isIntegerValue(String valueStr) {
        try {
            Integer i = Integer.valueOf(valueStr);
        } catch (Exception e) {
            return false;
        }
        return true;
    }
    /* END MOD 31/01/2024 Author:a.musto@almaviva.it BG-000663*/

    //[START MOD RM 12/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR Controlli Nuovo Allaccio CheckEsistenza
    Map<String, String> checkEsitoNuovoAllaccio(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        try {
            List<Case> caseDaTicketList = [
                    SELECT id, AQP_Impianto_Padre__c, AQP_Case_Nuovo_Allaccio__c, ParentId, AQP_Abitato__c, AQP_Processo__c, Status, AQP_Service_Point__r.AQP_Stato__c
                    FROM Case
                    WHERE Id = :caseId
                    LIMIT 1
            ];

            //Il sistema verificherà che il case di nuovo allaccio inserito dall’operatore abbia:
            if (!caseDaTicketList.isEmpty()) {
                if (caseDaTicketList.get(0).ParentId != null) {
                    List<Case> caseNuovoAllaccioCorrelato = [
                            SELECT id, AQP_Case_Nuovo_Allaccio__c, ParentId, AQP_Abitato__c, AQP_Processo__c, Status, AQP_Service_Point__r.AQP_Stato__c
                            FROM Case
                            WHERE Id = :caseDaTicketList.get(0).ParentId
                            LIMIT 1
                    ];
                    if (!caseNuovoAllaccioCorrelato.isEmpty()) {
                        //*Controllo 1 Tassonomia Nuovo Allaccio
                        if (!caseNuovoAllaccioCorrelato.get(0).AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) && !caseNuovoAllaccioCorrelato.get(0).AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO)) {
                            result.put('result', 'false');
                            result.put('DescrErrore', 'Errore: il ticket associato non è di Nuovo Allaccio');
                            return result;
                        }

                        //*Controllo 2 Medesimo Territorio/Abitato
                        if (caseNuovoAllaccioCorrelato.get(0).AQP_Abitato__c != caseDaTicketList.get(0).AQP_Abitato__c) {
                            result.put('result', 'false');
                            result.put('DescrErrore', 'Errore: il ticket associato non fa riferimento allo stesso Abitato');
                            return result;
                        }

                        //*Controllo 3 Ticket in Stato “Chiuso”
                        if (!caseNuovoAllaccioCorrelato.get(0).Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO)) {
                            result.put('result', 'false');
                            result.put('DescrErrore', 'Errore: il ticket associato non è in stato Chiuso');
                            return result;
                        }

                        //* Controllo 4 Service Point libero con nessun’altra richiesta (case) di Nuovo Contratto in corso
                        if (caseNuovoAllaccioCorrelato.get(0).AQP_Service_Point__r.AQP_Stato__c.equalsIgnoreCase(AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO)) {
                            result.put('result', 'false');
                            result.put('DescrErrore', 'Errore: l\'impianto del ticket di nuovo allaccio selezionato è in fase di ricontrattualizzazione.');
                            return result;
                        }
                    }
                }
                //[START MOD RM 20/03/2024]  @Author:r.mauriello@almaviva.it @Description: nuovo allaccio figlio check impianto rastr mancante case padre
                else if (caseDaTicketList.get(0).AQP_Impianto_Padre__c != null) {
                    //*CERCO SE IMPIANTO PADRE HA TICKET
                    List<Case> ticketImpiantoPadreList = [
                            SELECT Id, CaseNumber
                            FROM Case
                            WHERE AQP_Service_Point__c = :caseDaTicketList.get(0).AQP_Impianto_Padre__c AND AQP_Processo__c = :AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO AND Status = :AQP_Constants.CASE_STATO_CHIUSO AND AQP_Abitato__c = :caseDaTicketList.get(0).AQP_Abitato__c
                    ];

                    if (!ticketImpiantoPadreList.isEmpty()) {
                        return validationResultHandler(result, false, 'Attenzione: per l\'impianto padre selezionato è stato trovato il ticket ' + ticketImpiantoPadreList[0].CaseNumber + ' . Associarlo al ticket corrente e proseguire.');
                    }

                    return validationResultHandler(result, true, 'Impianto popolato.');
                } else {
                    result.put('result', 'false');
                    result.put('DescrErrore', 'Non è stato associato alcun case od impianto: popolare il campo Caso Controllante/Impianto e riprovare');
                    return result;
                }
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', 'Non è stato trovato trovato alcun case');
                return result;
            }

            result.put('result', 'true');
            return result;
        } catch (Exception e) {
            return validationResultHandler(result, false, 'Errore inatteso. Contattare il system admin per supporto.');
        }
    }

    //[START MOD RM 15/02/2024]  @Author:r.mauriello@almaviva.it @Description: Validazione per verificare i valori di ult dettagli allaccio figlio
    Map<String, String> checkCasePadreNuovoAllaccioFiglio(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        List<String> valoriImpiantoMultiplo = new List<String>{
                'IDMA', 'IIMA'
        };
        //Recupero il record di ulteriori dettagli
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettagliAllaccio = [
                SELECT Id, AQP_Desc_Tipo_Impianto__c, AQP_Case__r.ParentId, AQP_Case__r.Parent.AQP_Processo__c, AQP_Case__r.Parent.AQP_Service_Point__c, AQP_Case__r.Parent.AQP_Abitato__c, AQP_Case__r.AQP_Abitato__c, AQP_Case__r.Parent.Status
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
        ];

        if (!ulterioriDettagliAllaccio.isEmpty()) {
            if (valoriImpiantoMultiplo.contains(ulterioriDettagliAllaccio[0].AQP_Desc_Tipo_Impianto__c)) {
                //*Condizione 1 - Verifico se ha associato il parent
                if (ulterioriDettagliAllaccio[0].AQP_Case__r.ParentId != null) {
                    //*Condizione 2 - Verifico se il ticket associato è di nuovo allaccio chiuso e service point presente
                    if ((ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) || ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) || ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.AQP_Processo__c.equalsIgnoreCase('Nuova Somministrazione')) &&
                            ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.AQP_Service_Point__c != null &&
                            ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO)
                    ) {
                        List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE AQP_Impianto_Padre__c = :ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO];
                        if (!impiantiFigliList.isEmpty() || ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) || ulterioriDettagliAllaccio[0].AQP_Case__r.Parent.AQP_Processo__c.equalsIgnoreCase('Nuova Somministrazione')) {
                            result.put('result', 'true');
                            return result;
                        } else {
                            result.put('result', 'false');
                            result.put('DescrErrore', 'Il ticket selezionato come case controllante non con Impianto Multiplo o non esistono impianti liberi');
                            return result;
                        }
                    } else {
                        result.put('result', 'false');
                        result.put('DescrErrore', 'E\' necessario associare un ticket di Nuovo Allaccio Chiuso nel campo Caso Controllante');
                        return result;
                    }
                } else {
                    result.put('result', 'false');
                    result.put('DescrErrore', 'E\' necessario associare un ticket di Nuovo Allaccio padre nel campo Case Controllante');
                    return result;
                }
            } else {
                //Caso Nuovo Allaccio Semplice -> No Validazione da eseguire
                result.put('result', 'true');
                return result;
            }
        }
        result.put('result', 'false');
        result.put('DescrErrore', 'Non è stato trovato alcun record di ulteriori dettagli: compilarlo e riprovare');
        return result;
    }

    //[START MOD RM 19/02/2024]  @Author:r.mauriello@almaviva.it @Description: checkCasePadre nel caso del BackOffice a step5
    Map<String, String> checkCasePadreNuovoAllaccioFiglioStepBackOffice(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        List<Case> caseDaTicketList = [
                SELECT id, AQP_Case_Nuovo_Allaccio__c, AQP_Impianto_Padre__c, AQP_Service_Point__c, ParentId, AQP_Abitato__c, AQP_Processo__c, Status, AQP_Service_Point__r.AQP_Stato__c, Parent.AQP_Service_Point__c, Parent.AQP_Processo__c
                FROM Case
                WHERE Id = :caseId
                LIMIT 1
        ];

        //Il sistema verificherà che il case di nuovo allaccio inserito dall’operatore abbia:
        if (!caseDaTicketList.isEmpty()) {
            if (caseDaTicketList.get(0).ParentId != null) {
                List<Case> caseNuovoAllaccioCorrelato = [
                        SELECT id, AQP_Case_Nuovo_Allaccio__c, ParentId, AQP_Abitato__c, AQP_Processo__c, Status, AQP_Service_Point__r.AQP_Stato__c
                        FROM Case
                        WHERE Id = :caseDaTicketList.get(0).ParentId
                        LIMIT 1
                ];
                if (!caseNuovoAllaccioCorrelato.isEmpty()) {
                    //*Controllo 1 Tassonomia Nuovo Allaccio
                    if (!caseNuovoAllaccioCorrelato.get(0).AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) && !caseNuovoAllaccioCorrelato.get(0).AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) && !caseNuovoAllaccioCorrelato.get(0).AQP_Processo__c.equalsIgnoreCase('Nuova Somministrazione')) {
                        result.put('result', 'false');
                        result.put('DescrErrore', 'Errore: il ticket associato non è di Nuovo Allaccio');
                        return result;
                    }

                    //*Controllo 2 Medesimo Territorio/Abitato
                    if (caseNuovoAllaccioCorrelato.get(0).AQP_Abitato__c != caseDaTicketList.get(0).AQP_Abitato__c) {
                        result.put('result', 'false');
                        result.put('DescrErrore', 'Errore: il ticket associato non fa riferimento allo stesso Abitato');
                        return result;
                    }

                    //*Controllo 3 Ticket in Stato “Chiuso”
                    if (!caseNuovoAllaccioCorrelato.get(0).Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO)) {
                        result.put('result', 'false');
                        result.put('DescrErrore', 'Errore: il ticket associato non è in stato Chiuso');
                        return result;
                    }

                    //* Controllo 4 ALmeno un Service Point libero con nessun’altra richiesta (case) di Nuovo Contratto in corso (ALMENO UNO IN STATO LIBERO)
                    if (caseDaTicketList[0].Parent.AQP_Service_Point__c != null) {
                        List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE AQP_Impianto_Padre__c = :caseDaTicketList[0].Parent.AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO];
                        if (!impiantiFigliList.isEmpty() || caseDaTicketList[0].Parent.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) || caseDaTicketList[0].Parent.AQP_Processo__c.equalsIgnoreCase('Nuova Somministrazione')) {
                            //VALIDAZIONE SUPERATA
                            result.put('result', 'true');
                            return result;
                        } else {
                            result.put('result', 'false');
                            result.put('DescrErrore', 'L\'impianto multiplo non ha alcun impianto figlio libero');
                            return result;
                        }
                    } else {
                        result.put('result', 'false');
                        result.put('DescrErrore', 'Il ticket controllante selezionato non ha alcun impianto associato');
                        return result;
                    }
                }
            }
            //[START MOD RM 20/03/2024]  @Author:r.mauriello@almaviva.it @Description: nuovo allaccio figlio check impianto rastr mancante case padre
            else if (caseDaTicketList.get(0).AQP_Impianto_Padre__c != null) {
                //*CERCO SE IMPIANTO PADRE HA TICKET
                List<Case> ticketImpiantoPadreList = [
                        SELECT Id, CaseNumber
                        FROM Case
                        WHERE AQP_Service_Point__c = :caseDaTicketList.get(0).AQP_Impianto_Padre__c AND AQP_Processo__c = :AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO AND Status = :AQP_Constants.CASE_STATO_CHIUSO AND AQP_Abitato__c = :caseDaTicketList.get(0).AQP_Abitato__c
                ];

                if (!ticketImpiantoPadreList.isEmpty()) {
                    return validationResultHandler(result, false, 'Attenzione: per l\'impianto padre selezionato è stato trovato il ticket ' + ticketImpiantoPadreList[0].CaseNumber + ' . Associarlo al ticket corrente e proseguire.');
                }

                return validationResultHandler(result, true, 'Impianto popolato.');
            } else {
                result.put('result', 'false');
                result.put('DescrErrore', 'Non è stato associato alcun case od impianto: popolare il campo Caso Controllante/Impianto e riprovare');
                return result;
            }
        } else {
            result.put('result', 'false');
            result.put('DescrErrore', 'Non è stato trovato trovato alcun case');
            return result;
        }

        result.put('result', 'true');
        return result;
    }

    private Map<String, String> checkContrattoNonCessato(Id caseId) {
        System.debug('checkContrattoNonCessato');
        caricaCase(caseId);
        Map<String, String> result = new Map<String, String>();
        result.put('Eleggibilità', 'checkContrattoNonCessato');

        if (!String.isBlank(caso.AQP_Contract__c)) {
            Contract contr = [SELECT Id, AQP_Stato_Contratto__c FROM Contract WHERE Id = :caso.AQP_Contract__c LIMIT 1];
            if (contr != null && contr.AQP_Stato_Contratto__c == '05') {
                result.put('result', 'false');
                result.put('DescrErrore', 'Il contratto è cessato e non può essere richiesta una innovazione');
            } else {
                result.put('result', 'true');
            }
        } else {
            result.put('result', 'true');
        }
        return result;
    }

    //[START MOD RM 05/03/2024]  @Author:r.mauriello@almaviva.it @Description:CR Obbligatorietà Località per mancanza contratto
    Map<String, String> checkLocalitaMancanzaContratto(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkLocalitaMancanzaContratto');
        result.put('Validazione', 'checkLocalitaMancanzaContratto');
        caricaCase(caseId);

        //NEL CASO IN CUI NON E' INSERITO IL CONTRATTO SI DEVE CONTROLLARE CHE L'ABITATO SIA POPOLATO
        if (String.isBlank(caso.AQP_Abitato__c)) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Attenzione: popolare il Reparto Comune per procedere');
            return result;
        } else {
            result.put('result', 'true');
            return result;
        }
    }
    Map<String, String> checkScaricoMigrato(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkScaricoMigrato');
        result.put('Validazione', 'checkScaricoMigrato');
        caricaCase(caseId);
        //NEL CASO IN CUI NON E' INSERITO IL CONTRATTO SI DEVE CONTROLLARE CHE L'ABITATO SIA POPOLATO
        if (caso.AQP_Migrato__c) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Attenzione: non è possibile riassegnare la singola attività in caso di Case migrato, procedere con una scelta diversa');
            return result;
        } else {
            result.put('result', 'true');
            return result;
        }
    }

    Map<String, String> checkSCMT(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        System.debug('checkSCMT');
        result.put('Validazione', 'checkSCMT');
        List<AQP_Scheda_Manutenzione_Impianto_Tronchi__c> smitList = [SELECT Id, AQP_Stato__c, AQP_Case__c FROM AQP_Scheda_Manutenzione_Impianto_Tronchi__c WHERE AQP_Stato__c = 'Chiuso' AND AQP_Case__c = :caseId];
        if (smitList.isEmpty()) {
            result.put('result', 'false');
            result.put('DescrErrore', 'Attenzione, non è possibile avanzare allo step successivo senza aver generato la Scheda Manutenzione');
            return result;
        } else {
            result.put('result', 'true');
            return result;
        }
    }


    //[START MOD RM 08/03/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001082 - Gestione nuovo allaccio/Nuovo Contratto
    // NUOVO CONTRATTO A MANO PUO' ESSERE APERTO SOLO SU IMPIANTO PADRE
    Map<String, String> checkTicketNuovoContrattoManuale(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        try {
            System.debug('checkTicketNuovoContrattoManuale');
            result.put('Validazione', 'checkTicketNuovoContrattoManuale');

            List<Case> caseList = [SELECT Id, AQP_Case_creato_automaticamente__c, ParentId, Parent.AQP_Service_Point__c, Parent.AQP_Service_Point__r.AQP_Impianto_Padre__c FROM Case WHERE Id = :caseId];

            if (!caseList.isEmpty()) {
                if (caseList[0].AQP_Case_creato_automaticamente__c == false) {
                    if (caseList[0].ParentId != null && caseList[0].Parent.AQP_Service_Point__c != null) {
                        //*CONDIZIONE - IL SERVICE POINT DEVE ESSERE UN IMPIANTO PADRE - IL CAMPO DEVE ESSERE VUOTO PER POTER PROCEDERE

                        List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [SELECT Id FROM vlocity_cmt__ServicePoint__c WHERE AQP_Impianto_Padre__c = :caseList[0].Parent.AQP_Service_Point__c];

                        if (String.isNotBlank(caseList[0].Parent.AQP_Service_Point__r.AQP_Impianto_Padre__c) || !impiantiFigliList.isEmpty()) {
                            return validationResultHandler(result, false, 'Non è possibile effettuare un Nuovo Contratto su una rastrelliera');
                        } else {
                            return validationResultHandler(result, true, null);
                        }
                    } else {
                        return validationResultHandler(result, false, 'Nessun impianto collegato al case');
                    }
                } else {
                    return validationResultHandler(result, true, null);
                }
            }
            return validationResultHandler(result, false, 'Errore: Ticket non trovato');
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            return validationResultHandler(result, false, 'Si è verificato un problema nel controllo checkTicketNuovoContrattoManuale');
        }
    }

    //[START MOD RM 07/03/2024]  @Author:r.mauriello@almaviva.it @Description: Validazione Stato Impianto Per Nuovo Contratto
    //IL LIBERO DEVE ESSERE GESTITO CON UNA VALIDAZIONE SUL NUOVO CONTRATTO
    Map<String, String> checkStatoImpiantoLiberoNuovoContratto(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        try {
            System.debug('checkStatoImpiantoLiberoNuovoContratto');
            result.put('Validazione', 'checkStatoImpiantoLiberoNuovoContratto');

            List<Case> caseList = [SELECT Parent.AQP_Service_Point__c, AQP_Service_Point__c, Parent.AQP_Service_Point__r.AQP_Stato__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty() && caseList[0].ParentId != null && caseList[0].Parent.AQP_Service_Point__c != null && caseList[0].Parent.AQP_Service_Point__r.AQP_Stato__c != null) {
                if (!caseList[0].Parent.AQP_Service_Point__r.AQP_Stato__c.equalsIgnoreCase(AQP_Constants.IMPIANTO_STATO_LIBERO)) {
                    return validationResultHandler(result, false, 'L\'impianto del Case Controllante non è in stato libero');
                } else {
                    return validationResultHandler(result, true, null);
                }
            } else {
                return validationResultHandler(result, false, 'Case Controllante non inserito o impianto non trovato/non presente');
            }
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            return validationResultHandler(result, false, 'Si è verificato un problema nel controllo checkStatoImpiantoLiberoNuovoContratto');
        }
    }
    Map<String, String> checkLetturaValidator(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        try {
            System.debug('checkLetturaValidator');
            result.put('Validazione', 'checkLetturaValidator');
            List<Case> caseList = [SELECT Id, AQP_Matricola_Contatore_Volt__c, AQP_Lettura_Volt__c, AQP_Service_Point__r.AQP_Codice_Impianto__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                if (String.isNotEmpty(caseList[0].AQP_Matricola_Contatore_Volt__c) && String.isNotEmpty(caseList[0].AQP_Lettura_Volt__c) && caseList[0].AQP_Service_Point__r != null && String.isNotEmpty(caseList[0].AQP_Service_Point__r.AQP_Codice_Impianto__c) && caseList[0].AQP_Matricola_Contatore_Volt__c.length() == 8) {
                    return validationResultHandler(result, true, null);
                } else {
                    return validationResultHandler(result, false, 'Per poter eseguire correttamente la verifica della lettura è necessario che siano valorizzati i campi Lettura Volt, Matricola Contatore Volt (8 caratteri) e che al Case sia associato un impianto.');
                }
            } else {
                return validationResultHandler(result, false, 'Si è verificato un problema nel recuperare il ticket in checkLetturaValidator');
            }

        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            return validationResultHandler(result, false, 'Si è verificato un problema nel controllo checkLetturaValidator');
        }
    }
    //[START MOD RM 22/04/2024]  @Author:r.mauriello@almaviva.it @Description:Controllo esistenza record ubicazione insediamento
    Map<String, String> checkEsistenzaUbicazioneInsediamento(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        try {
            System.debug('checkEsistenzaUbicazioneInsediamento');
            result.put('Validazione', 'checkEsistenzaUbicazioneInsediamento');

            List<AQP_Ubicazione_Impianto__c> ubInsediamentoList = [SELECT Id, AQP_Via__c FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND RecordTypeId = :AQP_Constants.UBICAZIONE_INSEDIAMENTO_RECORDTYPEID LIMIT 1];
            if (!ubInsediamentoList.isEmpty()) {
                if (String.isBlank(ubInsediamentoList.get(0).AQP_Via__c)) {
                    return validationResultHandler(result, false, 'Il campo Via dell\'Ubicazione Insediamento non è valorizzato');
                }
            } else {
                return validationResultHandler(result, false, 'Non esiste alcun ubicazione insediamento relazionato all\'ulteriori dettagli del case');
            }
            return validationResultHandler(result, true, null);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            return validationResultHandler(result, false, 'Si è verificato un problema nel controllo checkEsistenzaUbicazioneInsediamento');
        }
    }

    //[START MOD RM 02/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001202 CROSS - Controllo abitato ubicazione
    private static Map<String, String> coerenzaAbitatoUbicazioneImpianto(Id caseId) {
        Map<String, String> result = new Map<String, String>();
        try {
            System.debug('coerenzaAbitatoUbicazioneImpianto');
            result.put('Validazione', 'coerenzaAbitatoUbicazioneImpianto');
            List<AQP_Ubicazione_Impianto__c> ubInsediamentoList = [SELECT Id, AQP_Reparto__c, AQP_Via__c FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND RecordTypeId = :AQP_Constants.UBICAZIONE_IMPIANTO_RECORDTYPEID];
            String repartoAbitato;
            if (!ubInsediamentoList.isEmpty()) {
                for (Integer i = 0; i < ubInsediamentoList.size(); i++) {
                    if (String.isNotBlank(ubInsediamentoList[i].AQP_Reparto__c)) {
                        if (i == 0) {
                            repartoAbitato = ubInsediamentoList[i].AQP_Reparto__c;
                            continue;
                        } else if (!repartoAbitato.equals(ubInsediamentoList[i].AQP_Reparto__c)) {
                            return validationResultHandler(result, false, 'Assicurarsi che tutte le ubicazioni impianto abbiano lo stesso Abitato associato');
                        }
                    } else {
                        return validationResultHandler(result, false, 'Assicurarsi che tutte le ubicazioni impianto abbiano un Abitato associato');
                    }
                }
            }
            return validationResultHandler(result, true, null);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            return validationResultHandler(result, false, 'Si è verificato un problema nel controllo coerenzaAbitatoUbicazioneImpianto');
        }
    }

    //[START MOD RM 08/03/2024]  @Author:r.mauriello@almaviva.it @Description:Handler per settare ritorno validazione
    public static Map<String, String> validationResultHandler(Map<String, String> result, Boolean validationResult, String errorMessage) {
        //*QUANDO IL VALIDATION RESULT E' FALSE LA VALIDAZIONE SCATTA ALTRIMENTI VUOL DIRE CHE E' SUPERATA
        if (validationResult == false) {
            result.put('result', 'false');
            result.put('DescrErrore', errorMessage);
        } else {
            result.put('result', 'true');
        }
        return result;
    }
}