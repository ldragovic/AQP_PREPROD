public with sharing class AQP_PC_PagoPaPaymentController {
	@AuraEnabled(cacheable=false)
	public static String processPagoPaPayment(String amount, String orderId, String bpId) {
		AQP_PagoPA__mdt cfg = AQP_PagoPA__mdt.getInstance('Paga_ad_AQP');
		AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType posizioni = buildPosizione(amount, orderId, bpId);

		AQP_PagoPA_servicesSiaEu.PaInviaCarrelloPosizioniPort port = new AQP_PagoPA_servicesSiaEu.PaInviaCarrelloPosizioniPort();

		port.endpoint_x = cfg.url__c;

		AQP_PagoPA_servicesSiaEuHead.paInviaCarrelloPosizioniHeader_element hdr = new AQP_PagoPA_servicesSiaEuHead.paInviaCarrelloPosizioniHeader_element();

		hdr.user_x = cfg.user_x__c;
		hdr.password = cfg.password__c;
		hdr.abiCode = cfg.abiCode__c;

		port.header = hdr;
		port.timeout_x = 60000;

		AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType output;

		String requestJson;
		try {
			List<AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType> posizioniList = new List<AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType>();
			posizioniList.add(posizioni);
			requestJson = sanitizeSoapJson(JSON.serialize(posizioniList));
			output = port.paInviaCarrelloPosizioni(posizioniList);
			String respJson = sanitizeSoapJson(JSON.serialize(output));
			AQP_ErrorLogUtility.createErrorLog('AQP_PC_PagoPaPaymentController', 'processPagoPaPayment [RESPONSE_OK 200 OK]', requestJson, 'OK', '0', 'AQP_Log_RT', respJson);
			System.debug('Output response from Server... ' + output);
			System.debug('Output response esito... ' + output.esito);
			System.debug('Output response url... ' + output.url);
			System.debug('Output response id transazione... ' + output.idTransazione);
		} catch (System.CalloutException ex) {
			String respJson = sanitizeSoapJson(JSON.serialize(new Map<String, Object>{ 'message' => ex.getMessage(), 'stackTrace' => ex.getStackTraceString() }));
			AQP_ErrorLogUtility.createErrorLog('AQP_PC_PagoPaPaymentController', 'processPagoPaPayment [RESPONSE_KO]', requestJson, 'KO', '1', 'AQP_Log_RT', respJson);
			System.debug('Errore SOAP PagoPA: ' + ex.getMessage());
			throw ex;
		}

		return JSON.serialize(output);
	}
	//BUTTARE DOPO I TEST START
	private static String sanitizeSoapJson(String rawJson) {
		try {
			Object parsed = JSON.deserializeUntyped(rawJson);
			Object cleaned = removeSoapTypeInfo(parsed);
			return JSON.serialize(cleaned);
		} catch (Exception ex) {
			return rawJson;
		}
	}

	private static Object removeSoapTypeInfo(Object value) {
		if (value == null) {
			return null;
		}
		if (value instanceof Map<String, Object>) {
			Map<String, Object> input = (Map<String, Object>) value;
			Map<String, Object> output = new Map<String, Object>();
			for (String key : input.keySet()) {
				if (key == null) {
					continue;
				}
				if (key.endsWith('_type_info') || key == 'field_order_type_info' || key == 'apex_schema_type_info') {
					continue;
				}
				output.put(key, removeSoapTypeInfo(input.get(key)));
			}
			return output;
		}
		if (value instanceof List<Object>) {
			List<Object> inputList = (List<Object>) value;
			List<Object> outputList = new List<Object>();
			for (Object item : inputList) {
				outputList.add(removeSoapTypeInfo(item));
			}
			return outputList;
		}
		return value;
	}
	//BUTTARE DOPO I TEST END

	public static AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType buildPosizione(String amount, String orderId, String bpId) {
		Decimal amountFix = Decimal.valueOf(amount);
		System.debug('AmountFix from frontend: ' + amountFix);
		AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType pos = new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType();

		AQP_PagoPA__mdt cfg = AQP_PagoPA__mdt.getInstance('Paga_ad_AQP');

		pos.spontaneo = cfg.spontaneo__c;
		pos.identificativoBeneficiario = cfg.identificativoBeneficiario__c;
		pos.codiceServizio = cfg.codiceServizio__c;
		pos.tipoFirmaRicevuta = cfg.tipoFirmaRicevuta__c;

		pos.codiceRiferimentoCreditore = orderId; //ID_Carrello
		pos.tipoRiferimentoCreditore = 'PORTALE AQP';

		Account bp = [
			SELECT Id, Name, RecordtypeId, Account_RecordType_DevName__c, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c, vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c, vlocity_cmt__PremisesId__r.vlocity_cmt__City__c, vlocity_cmt__PremisesId__r.vlocity_cmt__State__c, vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c, vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c
			FROM account
			WHERE id = :bpId
			LIMIT 1
		];

		pos.tipoIdPagatore = (bp.RecordtypeId == AQP_Constants.privatoAccountRecordTypeId) ? 'F' : 'G'; //il tipo pagatore è F solo per persona fisica.  Impresa, Condominio e PA passano G
		pos.identificativoPagatore = (pos.tipoIdPagatore == 'F') ? bp.AQP_Codice_Fiscale__c : (bp.AQP_Partita_IVA__c != null ? bp.AQP_Partita_IVA__c : bp.AQP_Codice_Fiscale__c);
		pos.anagraficaPagatore = bp.Name;

		pos.indirizzoPagatore = bp.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c;
		pos.civicoPagatore = bp.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
		pos.capPagatore = bp.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c;
		pos.localitaPagatore = bp.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c;
		pos.provinciaPagatore = bp.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c;
		pos.codiceNazionePagatore = bp.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c;

		pos.importoPagamento = amountFix;

		AQP_PagoPA_servicesSiaEu.datiSingoloVersamentoListaType singoloVersamento = new AQP_PagoPA_servicesSiaEu.datiSingoloVersamentoListaType();

		singoloVersamento.importoSingoloVersamento = amountFix;
		singoloVersamento.causaleVersamento = System.now().formatGMT('yyyyMMddHHmmss');

		pos.datiSingoloVersamento = new List<AQP_PagoPA_servicesSiaEu.datiSingoloVersamentoListaType>{ singoloVersamento };

		return pos;
	}
}