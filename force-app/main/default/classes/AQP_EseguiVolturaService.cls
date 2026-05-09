public with sharing class AQP_EseguiVolturaService {
	public class EseguiVolturaRequest {
		public String IdCallout;
		public String CaseNumberVoltura;
		public String CaseNumberAccollo;
		public String BP_Uscente;
		public String CA_Uscente;
		public String Contratto_Volturare;
		public String Tassonomia;
		public String Diessere;
		public String Titolare;
		public String EssereDal;
		public Integer Immobile;
		public String NumConc;
		public String DataConc;
		public String ComuneConc;
		public String FontiAlternative;
		public Integer NumComponenti;
		public String PropMuro;
		public String AllaccioFogna;
		public String NumAllaFo;
		public String DataAllaFo;
		public String ComuneAllaFO;
		public String SezUrbana;
		public String Foglio;
		public String Particella;
		public String Subalterno;
		public String NoAccatastato;
		public String NoAccatastabile;
		public String RilascioInfo;
		public String NON_DISALIMENTABILE;
		public String tipo_uso;
		public String settore_industriale;
		public String Causale_disalimentabilit;
		public String Tipologia_refluo;
		public String Data_fine_contratto;
		public String n_moduli_contrattuali;
		public String Tipo_edificio;
		public String IMPIANTO_Volturare;
		public String DATA_TICKET;
		public String ACCOLLO;
		public String DAL;
		public String LETTURA_CLIENTE;
		public String DATA_LETTURA;
		public String DATA_ATTIVAZIONE;
		public String BP_ENTRANTE;
		public String CATEGORIA_BP;
		public String NOME;
		public String COGNOME;
		public String LUOGO_NASCITA;
		public String DATA_NASCITA;
		public String SESSO;
		public IndirizzoResidenza IndirizzoResidenza;
		public IndirizzoFatturazione IndirizzoFatturazione;
		public String CLASSE_MODELLO;
		public String TELEFONO;
		public String CELLULARE;
		public String EMAIL;
		public String RAGIONE_SOCIALE;
		//public String AQP_Tipo_di_tassa;
		public String CODICE_FISCALE_PIVA;
		public String TIPO_REGISTRO;
		public String NUMERO_ID_ISCRIZIONE;
		public String CLASSE_CONTO;
		public String CA_Entrante;
		public String PROVINCIA_IMPIANTO;
		public String ADRNUMBER;
		public String VIA;
		public String CIVICO;
		public String CAP;
		public String LOCALITA;
		public String PAESE;
		public String REGIONE;
		public String IPA_B2G;
		public String IPA_B2B;
		public String CIG;
		public String CUP;
		public String Inizio_FEPA;
		public String DestSollAltern;
		public String DeterminaDirigenziale;
		public String DataDetermina;
		public String FederationID;
		public String MatricolaContatore;
		public String FrazioneCA;
	}

	public class EseguiVolturaResponse {
		public String ESITO;
		public String ID_CALLOUT;
		public String ID_OGGETTO;
		public List<T_MSG> T_MSG;
		public Boolean success { get; set; }
		public String message { get; set; }
	}

	public class IndirizzoResidenza {
		public String VIA;
		public String NUMERO_CIVICO;
		public String LOCALITA;
		public String CAP;
		public String FRAZIONE;
		public String PAESE;
		public String PROVINCIA;
	}

	public class IndirizzoFatturazione {
		public String VIA;
		public String NUMERO_CIVICO;
		public String LOCALITA;
		public String CAP;
		public String FRAZIONE;
		public String PAESE;
		public String PROVINCIA;
		public String PRESSO;
	}

	public class T_MSG {
		public String CODESITO;
		public String MSGNR;
		public String TEXT;
	}

	public static String AQP_Tipo_di_tassa;
	public static List<String> missingFieldList;

	public static EseguiVolturaResponse sendEseguiVolturaRequest(Id caseId) {
		EseguiVolturaResponse response = new EseguiVolturaResponse();
		EseguiVolturaRequest request = createReqEseguiVoltura(caseId);
		try {
			if (hasMissingRequiredFields(request)) {
				response.ESITO = 'KO';
				response.success = false;
				response.message = 'Informazioni per la chiamata Esegui Voltura incomplete o non disponibili ' + missingFieldList;
				return response;
			}
			Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(request));
			jsonMap.put('AQP_Tipo_di_tassa__c', AQP_Tipo_di_tassa); // rimappa con __c
			String requestBody = JSON.serialize(jsonMap);
			HttpRequest httpRequest = new HttpRequest();
			Http http = new Http();
			AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_EseguiLettura');
			httpRequest.setEndpoint(settings.AQP_Path__c);
			httpRequest.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
			httpRequest.setMethod(settings.AQP_Method__c);
			if (settings.isMock__c) {
				httpRequest.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
			} else {
				httpRequest.setHeader('Content-Type', 'application/json');
				httpRequest.setHeader('client_id', settings.AQP_Client_Id__c);
				httpRequest.setHeader('client_secret', settings.AQP_Client_Secret__c);
			}
			httpRequest.setBody(requestBody);
			httpResponse httpResponse = http.send(httpRequest);
			if (httpResponse.getStatusCode() >= 200 && httpResponse.getStatusCode() <= 299) {
				String responseBody = httpResponse.getBody();
				EseguiVolturaResponse responseApi = (EseguiVolturaResponse) JSON.deserialize(responseBody, EseguiVolturaResponse.class);
				if (responseApi.ESITO == 'OK') {
					responseApi.success = true;
					responseApi.message = createTaskWFSAP(caseId, requestBody, JSON.serialize(responseApi), responseApi);
					AQP_ErrorLogUtility.createErrorLog('AQP_EseguiVolturaService', 'sendEseguiVolturaRequest', requestBody, JSON.serialize(responseApi), '0', 'AQP_Log_RT');
					return responseApi;
				} else {
					responseApi.success = false;
					responseApi.message = createTaskWFSAP(caseId, requestBody, JSON.serialize(responseApi), responseApi);
					AQP_ErrorLogUtility.createErrorLog('AQP_EseguiVolturaService', 'sendEseguiVolturaRequest', requestBody, JSON.serialize(responseApi), '0', 'AQP_Log_RT');
					return responseApi;
				}
			} else {
				AQP_ErrorLogUtility.createErrorLog('AQP_EseguiVolturaService', 'sendEseguiVolturaRequest', requestBody, httpResponse.getBody(), '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
				EseguiVolturaResponse responseError = new EseguiVolturaResponse();
				responseError.ESITO = 'KO';
				responseError.success = false;
				responseError.message = createTaskWFSAP(caseId, requestBody, httpResponse.getBody(), responseError);
				return responseError;
			}
		} catch (Exception e) {
			AQP_ErrorLogUtility.createErrorLog('AQP_EseguiVolturaService', 'sendEseguiVolturaRequest', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
			response.ESITO = 'KO';
			response.success = false;
			response.message = createTaskWFSAP(caseId, JSON.serialize(request), JSON.serialize(response), response);
			return response;
		}
	}

	private static EseguiVolturaRequest createReqEseguiVoltura(Id caseId) {
		EseguiVolturaRequest req = new EseguiVolturaRequest();
		List<AQP_Regioni_Estere__mdt> regEster = getAllMetadata();
		Map<String, String> mapCountry = new Map<String, String>();
		Map<String, String> mapProvince = new Map<String, String>();
		for (AQP_Regioni_Estere__mdt r_e : regEster) {
			String nomePaese = normalize(r_e.Nome_Paese__c);
			String nomeRegione = normalize(r_e.Nome_Regione__c);

			if (!mapCountry.containsKey(nomePaese)) {
				mapCountry.put(nomePaese, r_e.Sigla_Paese__c); // es. SPAGNA, ES
			}
			String key = nomePaese + '|' + nomeRegione;
			if (!mapProvince.containsKey(key)) {
				mapProvince.put(key, r_e.Sigla_Regione__c); // es. SPAGNABARCELLONA, 08
			}
		}
		Case c = [
			SELECT
				Id,
				Origin,
				CaseNumber,
				AQP_Ticket_ID__c,
				AQP_Processo__c,
				ParentId,
				AQP_contract__r.EndDate,
				AQP_BP_Uscente__r.AQP_Business_Partner__c,
				AQP_Data_richiesta__c,
				AQP_CA_Uscente__r.AQP_Conto_Contrattuale__c,
				AQP_contract__r.AQP_Numero_Contratto__c,
				AQP_Service_Point__r.AQP_Codice_Impianto__c,
				AQP_AccolloDebitoria__c,
				AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
				AQP_BillingAccount__r.AQP_Provincia_impianto__c,
				AQP_BillingAccount__r.AQP_CIG__c,
				AQP_BillingAccount__r.AQP_CUP__c,
				AQP_BillingAccount__r.AQP_Data_Attivazione_FEPA__c,
				AQP_BillingAccount__r.AQP_Data_Determina__c,
				Account.AQP_Business_Partner__c,
				Account.AQP_Categoria__c,
				Account.AQP_Nome__c,
				Account.AQP_Cognome__c,
				Account.AQP_Ragione_Sociale__c,
				Account.AQP_Luogo_di_nascita__c,
				Account.AQP_Data_di_nascita__c,
				Account.AQP_Sesso__c,
				Account.AQP_CL_modello__c,
				Account.AQP_Telefono__c,
				Account.AQP_Cellulare__c,
				Account.AQP_Email__c,
				AQP_BillingAccount__r.AQP_Numero_Determina__c,
				Account.AQP_Codice_Fiscale_P_iva__c,
				Account.AQP_Tipo_Registro__c,
				Account.AQP_Numero_Identificativo_Iscrizione__c,
				Account.AQP_Classe_conto__c,
				Account.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
				Account.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
				Account.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
				Account.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
				Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c,
				AQP_DataAccolloDebitoria__c,
				AQP_Lettura_Contatore__c,
				AQP_Data_Ultima_Lettura_Contatore__c,
				Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
				AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c,
				AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_ADDRNUMBER__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Presso_c_o__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
				OwnerId,
				Account.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
				AQP_Lettura_contatore_SAP__c,
				AQP_Data_Ultima_lettura_SAP__c,
				AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
				AQP_contract__r.StartDate,
				Account.RecordTypeId,
				Account.AQP_Record_Type_Bozza__c,
				Account.AQP_IVA_in_uso__c,
				AQP_Email_Ricontatto__c,
				AQP_Data_Lettura_Volturante__c,
				AQP_Lettura_Volt__c,
				AQP_Data_Lettura_Rilevata__c,
				AQP_Lettura_Rilevata__c,
				AQP_MatricolaTech__c
			FROM Case
			WHERE Id = :caseId
			LIMIT 1
		];
		List<Case> caseAccollo = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'RecuperoCreditiAccollo' AND ParentId = :c.Id];
		List<AQP_Ulteriori_Dettagli__c> dettagli = [
			SELECT Id, AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Nr_Concessione_edilizia__c, AQP_Qualita__c, AQP_Dati_Sensibili__c, AQP_Data_rilascio_concessione__c, AQP_ComuneConcessione__r.Name, AQP_Promo__c, AQP_Tipo_fonte_idrica__c, AQP_Nr_Componenti_familiari__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Tipo_Allaccio_fogna__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Il__c, AQP_Dal__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Non_Disalimentabile__c, AQP_Uso_Servizio__c, AQP_Codice_Ateco__r.AQP_Codice_Ateco__c, AQP_Causale_Non_disalimentabilita__c, AQP_Tipo_di_scarico__c, AQP_Moduli_Impegnativi_Contr_Nr__c, AQP_Tipo_Edificio__c, AQP_Uso_Servizio_Dipendente__c, AQP_Data_Fine_Contratto__c
			FROM AQP_Ulteriori_Dettagli__c
			WHERE AQP_Case__c = :c.Id AND AQP_Stato__c = 'Chiuso'
			LIMIT 1
		];
		req.IdCallout = createIdCallout(c.AQP_Ticket_ID__c);
		req.CaseNumberVoltura = c.AQP_Ticket_ID__c;
		req.CaseNumberAccollo = caseAccollo.isEmpty() ? '' : caseAccollo[0].CaseNumber;
		req.BP_Uscente = c.AQP_BP_Uscente__r?.AQP_Business_Partner__c;
		req.CA_Uscente = c.AQP_CA_Uscente__r?.AQP_Conto_Contrattuale__c;
		req.Contratto_Volturare = c.AQP_contract__r?.AQP_Numero_Contratto__c;
		req.IMPIANTO_Volturare = c.AQP_Service_Point__r?.AQP_Codice_Impianto__c;
		req.DATA_TICKET = formatDateManual(c.AQP_Data_richiesta__c?.date());
		if (String.isNotEmpty(c.AQP_AccolloDebitoria__c) && (c.AQP_AccolloDebitoria__c.equalsIgnoreCase('TOTALE') || c.AQP_AccolloDebitoria__c.equalsIgnoreCase('PARZIALE'))) {
			req.ACCOLLO = 'SI';
		} else {
			req.ACCOLLO = 'NO';
		}
		req.DAL = formatDateManual(c.AQP_DataAccolloDebitoria__c);
		if (String.isNotEmpty(c.AQP_Lettura_Rilevata__c)) {
			req.LETTURA_CLIENTE = String.valueOf(c.AQP_Lettura_Rilevata__c);
		} else {
			req.LETTURA_CLIENTE = String.valueOf(c.AQP_Lettura_Volt__c);
		}
		if (c.AQP_Data_Lettura_Rilevata__c != null) {
			req.DATA_LETTURA = formatDateManual(c.AQP_Data_Lettura_Rilevata__c);
		} else {
			req.DATA_LETTURA = formatDateManual(c.AQP_Data_Lettura_Volturante__c);
		}
		req.CA_Entrante = c.AQP_BillingAccount__r?.AQP_Conto_Contrattuale__c;
		req.PROVINCIA_IMPIANTO = c.AQP_BillingAccount__r?.AQP_Provincia_impianto__c;
		req.ADRNUMBER = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_ADDRNUMBER__c;
		req.VIA = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
		req.CIVICO = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c;
		req.CAP = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
		req.LOCALITA = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
		req.REGIONE = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__State__c;
		req.IPA_B2G = c.AQP_BillingAccount__r?.AQP_Codice_Univoco_PA__c;
		req.IPA_B2B = c.AQP_BillingAccount__r?.AQP_Codice_Univoco_Privati_B2B__c;
		req.CIG = c.AQP_BillingAccount__r?.AQP_CIG__c;
		req.CUP = c.AQP_BillingAccount__r?.AQP_CUP__c;
		req.Inizio_FEPA = formatDateManual(c.AQP_BillingAccount__r?.AQP_Data_Attivazione_FEPA__c);
		req.DataDetermina = formatDateManual(c.AQP_BillingAccount__r?.AQP_Data_Determina__c);
		req.BP_ENTRANTE = c.Account?.AQP_Business_Partner__c;
		req.CATEGORIA_BP = c.Account?.AQP_Categoria__c;
		req.NOME = c.Account?.AQP_Nome__c;
		req.COGNOME = c.Account?.AQP_Cognome__c;
		req.LUOGO_NASCITA = c.Account?.AQP_Luogo_di_nascita__c;
		req.DATA_NASCITA = formatDateManual(c.Account?.AQP_Data_di_nascita__c);
		req.SESSO = c.Account?.AQP_Sesso__c;
		req.Tassonomia = 'S';
		IndirizzoResidenza ire = new IndirizzoResidenza();
		ire.VIA = c.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
		ire.NUMERO_CIVICO = c.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c;
		ire.LOCALITA = c.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
		ire.CAP = c.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
		ire.FRAZIONE = c.Account?.vlocity_cmt__PremisesId__r?.AQP_Frazione__c;
		if (String.isNotEmpty(c.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c) && String.isNotEmpty(c.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c)) {
			if (c.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c != 'IT') {
				String nomePaese = normalize(c.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c);
				String nomeRegione = normalize(c.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c);
				String key = nomePaese + '|' + nomeRegione;
				ire.PROVINCIA = mapProvince.get(key);
				ire.PAESE = mapCountry.get(nomePaese);
			} else {
				ire.PAESE = c.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c;
				ire.PROVINCIA = c.Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c;
			}
		}
		IndirizzoFatturazione ifa = new IndirizzoFatturazione();
		ifa.VIA = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
		ifa.NUMERO_CIVICO = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c;
		ifa.LOCALITA = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
		ifa.CAP = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
		ifa.FRAZIONE = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Frazione__c;
		req.FrazioneCA = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Frazione__c;
		if (String.isNotEmpty(c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c) && String.isNotEmpty(c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c)) {
			if (c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c != 'IT') {
				String nomePaese = normalize(c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c);
				String nomeRegione = normalize(c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c);
				String key = nomePaese + '|' + nomeRegione;
				ifa.PROVINCIA = mapProvince.get(key);
				req.REGIONE = mapProvince.get(key);
				ifa.PAESE = mapCountry.get(nomePaese);
				req.PAESE = mapCountry.get(nomePaese);
			} else {
				ifa.PAESE = c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c;
				ifa.PROVINCIA = c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c;
				req.PAESE = c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c;
				req.REGIONE = c.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c;
			}
		}
		ifa.PRESSO = c.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Presso_c_o__c;
		if (areAddressesEqual(ire, ifa)) {
			ifa.VIA = '';
			ifa.NUMERO_CIVICO = '';
			ifa.LOCALITA = '';
			ifa.CAP = '';
			ifa.FRAZIONE = '';
			ifa.PAESE = '';
			ifa.PROVINCIA = '';
			ifa.PRESSO = '';
		}
		req.IndirizzoResidenza = ire;
		req.IndirizzoFatturazione = ifa;
		req.CLASSE_MODELLO = c.Account?.AQP_IVA_in_uso__c;
		req.TELEFONO = c.Account?.AQP_Telefono__c;
		req.CELLULARE = c.Account?.AQP_Cellulare__c;
		if (String.isNotEmpty(c.Account.AQP_Email__c)) {
			req.EMAIL = c.Account.AQP_Email__c;
		} else if (String.isNotEmpty(c.AQP_Email_Ricontatto__c)) {
			req.EMAIL = c.AQP_Email_Ricontatto__c;
		}
		req.RAGIONE_SOCIALE = c.Account?.AQP_Ragione_Sociale__c;
		req.CODICE_FISCALE_PIVA = c.Account?.AQP_Codice_Fiscale_P_iva__c;
		req.TIPO_REGISTRO = c.Account?.AQP_Tipo_Registro__c;
		req.NUMERO_ID_ISCRIZIONE = c.Account?.AQP_Numero_Identificativo_Iscrizione__c;
		req.CLASSE_CONTO = c.Account?.AQP_Classe_conto__c;
		if (!dettagli.isEmpty()) {
			AQP_Ulteriori_Dettagli__c dettaglio = dettagli[0];
			req.Diessere = dettaglio.AQP_Di_essere__c;
			req.Titolare = dettaglio.AQP_Titolare__c;
			req.EssereDal = formatDateManual(dettaglio.AQP_Essere_dal__c);
			req.Immobile = String.isNotBlank(dettaglio.AQP_Immobile__c) ? Integer.valueOf(dettaglio.AQP_Immobile__c) : null;
			req.NumComponenti = dettaglio.AQP_Nr_Componenti_familiari__c != null ? Integer.valueOf(dettaglio.AQP_Nr_Componenti_familiari__c) : null;
			req.NumConc = dettaglio.AQP_Nr_Concessione_edilizia__c;
			req.DataConc = formatDateManual(dettaglio.AQP_Data_rilascio_concessione__c);
			req.ComuneConc = dettaglio.AQP_ComuneConcessione__r?.Name;
			req.FontiAlternative = dettaglio.AQP_Tipo_fonte_idrica__c != null ? dettaglio.AQP_Tipo_fonte_idrica__c : '5';
			req.PropMuro = dettaglio.AQP_Dichiarazione_muro_del_contatore__c;
			req.AllaccioFogna = dettaglio.AQP_Tipo_Allaccio_fogna__c != null ? dettaglio.AQP_Tipo_Allaccio_fogna__c : '5';
			req.NumAllaFo = dettaglio.AQP_Nr_Autorizzazione_AUA__c;
			req.DataAllaFo = formatDateManual(dettaglio.AQP_Il__c);
			req.ComuneAllaFO = dettaglio.AQP_Dal__c;
			req.SezUrbana = dettaglio.AQP_Sezione_urbana__c;
			req.Foglio = dettaglio.AQP_Foglio_di_mappa__c;
			req.Particella = dettaglio.AQP_Particella__c;
			req.Subalterno = dettaglio.AQP_Subalterno_particella__c;
			req.NoAccatastato = dettaglio.AQP_Non_Accatastato__c ? 'S' : 'N';
			req.NoAccatastabile = dettaglio.AQP_Non_Accatastabile__c ? 'S' : 'N';

			String RIToPass;
			Map<String, AQP_Rilascio_Info__mdt> mcsRilasciMap = AQP_Rilascio_Info__mdt.getAll();
			for (String s : mcsRilasciMap.keySet()) {
				dettagli[0].AQP_Qualita__c = true; //LDRAGO Qualità è sempre true
				if (mcsRilasciMap.get(s).AQP_Qualita__c == (dettagli[0].AQP_Qualita__c ? 'S' : 'N') && mcsRilasciMap.get(s).AQP_Comunicazione__c == (dettagli[0].AQP_Dati_Sensibili__c == 'SI' ? 'S' : 'N') && mcsRilasciMap.get(s).AQP_Societa_terzi__c == (dettagli[0].AQP_Promo__c == 'SI' ? 'S' : 'N')) {
					RIToPass = mcsRilasciMap.get(s).AQP_RI__c;
				}
			}
			req.RilascioInfo = RIToPass;
			req.NON_DISALIMENTABILE = dettaglio.AQP_Non_Disalimentabile__c;
			req.tipo_uso = dettaglio.AQP_Uso_Servizio__c;
			req.settore_industriale = dettaglio.AQP_Codice_Ateco__r?.AQP_Codice_Ateco__c;
			req.Causale_disalimentabilit = String.valueOf(dettaglio.AQP_Causale_Non_disalimentabilita__c);
			req.Tipologia_refluo = dettaglio.AQP_Tipo_di_scarico__c;
			if (dettaglio.AQP_Uso_Servizio_Dipendente__c == '080_OCCASIONALE') {
				req.data_fine_contratto = formatDateManual(dettaglio.AQP_Data_Fine_Contratto__c);
			}
			if (c.AQP_Data_Lettura_Rilevata__c != null) {
				req.DATA_ATTIVAZIONE = formatDateManual(c.AQP_Data_Lettura_Rilevata__c);
			} else if (c.AQP_Data_Lettura_Volturante__c != null) {
				req.DATA_ATTIVAZIONE = formatDateManual(c.AQP_Data_Lettura_Volturante__c);
			}
			req.n_moduli_contrattuali = String.valueOf(dettaglio.AQP_Moduli_Impegnativi_Contr_Nr__c);
			req.Tipo_edificio = dettaglio.AQP_Tipo_Edificio__c;
			req.DeterminaDirigenziale = c.AQP_BillingAccount__r?.AQP_Numero_Determina__c;
			req.DestSollAltern = null;
		}
		if (c.OwnerId != null && String.valueOf(c.OwnerId).startsWith('005') && UserInfo.getUserType() != 'PowerPartner') {
			List<User> userList = [SELECT Id, Name, FederationIdentifier FROM User WHERE Id = :c.OwnerId LIMIT 1];
			if (!userList.isEmpty() && String.isNotEmpty(userList[0].FederationIdentifier)) {
				req.FederationID = userList[0].FederationIdentifier;
			}
		}
		if (UserInfo.getUserType() == 'PowerPartner' || c.Origin == 'WEB') {
			req.FederationID = 'EXT_IDRO';
		}
		AQP_Tipo_di_tassa = c.Account.AQP_Record_Type_Bozza__c == 'AQP_Privato' ? 'IT1' : 'IT2';
		req.MatricolaContatore = String.isNotBlank(c.AQP_MatricolaTech__c) ? c.AQP_MatricolaTech__c : null;
		return req;
	}

	public static String createIdCallout(String ticketId) {
		String idCallout;
		Blob b = Crypto.GenerateAESKey(128);
		String h = EncodingUtil.ConvertTohex(b);
		idCallout = ticketId + h.substring(0, 10);
		return idCallout;
	}

	public static String formatDateManual(Date dateField) {
		if (dateField == null)
			return null;
		return DateTime.newInstance(dateField, Time.newInstance(0, 0, 0, 0)).format('yyyy-MM-dd');
	}

	public static Boolean hasMissingRequiredFields(EseguiVolturaRequest req) {
		Map<String, Object> fieldsToCheck = new Map<String, Object>{
			'IdCallout' => req.IdCallout,
			'CaseNumberVoltura' => req.CaseNumberVoltura,
			'BP_Uscente' => req.BP_Uscente,
			'CA_Uscente' => req.CA_Uscente,
			'Contratto_Volturare' => req.Contratto_Volturare,
			'Tassonomia' => req.Tassonomia,
			'Diessere' => req.Diessere,
			//'Titolare' => req.Titolare,
			'EssereDal' => req.EssereDal,
			//'Immobile' => req.Immobile,
			'FontiAlternative' => req.FontiAlternative,
			//'NumComponenti' => req.NumComponenti,
			//'PropMuro' => req.PropMuro,
			//'AllaccioFogna' => req.AllaccioFogna,
			'SezUrbana' => req.SezUrbana,
			'Foglio' => req.Foglio,
			'Particella' => req.Particella,
			//'Subalterno' => req.Subalterno,
			'NoAccatastato' => req.NoAccatastato,
			'NoAccatastabile' => req.NoAccatastabile,
			'RilascioInfo' => req.RilascioInfo,
			'NON_DISALIMENTABILE' => req.NON_DISALIMENTABILE,
			'IMPIANTO_Volturare' => req.IMPIANTO_Volturare,
			'ACCOLLO' => req.ACCOLLO,
			'LETTURA_CLIENTE' => req.LETTURA_CLIENTE,
			'DATA_LETTURA' => req.DATA_LETTURA
		};

		List<String> missingFields = new List<String>();

		for (String fieldName : fieldsToCheck.keySet()) {
			Object val = fieldsToCheck.get(fieldName);
			if (val == null || (val instanceof String && String.isBlank((String) val))) {
				missingFields.add(fieldName);
			}
		}

		if (!missingFields.isEmpty()) {
			System.debug('Missing required fields: ' + missingFields);
			missingFieldList = missingFields;
			return true;
		} else {
			return false;
		}
	}

	public static String createTaskWFSAP(Id caseId, String req, String resp, EseguiVolturaResponse respEseVolt) {
		String messageRet = '';
		Task_WFSAP__c ts = new Task_WFSAP__c();
		ts.AQP_Request__c = req;
		ts.AQP_Response__c = resp;
		ts.AQP_idCallout__c = respEseVolt.ID_CALLOUT;
		ts.AQP_Case__c = caseId;
		ts.AQP_Esito__c = respEseVolt.ESITO;
		ts.AQP_Nome_WFSAP__c = 'Esegui Voltura';
		insert ts;
		if (respEseVolt.ESITO.equalsIgnoreCase('KO') && respEseVolt.T_MSG != null) {
			messageRet = 'Sono stati rilevati i seguenti errori:<br/><br/><ul>';
			for (T_MSG tmsg : respEseVolt.T_MSG) {
				messageRet += '<li>' + tmsg.TEXT + '</li>';
			}
			messageRet += '</ul>';
			messageRet += '<br/>Visualizzare il task WF SAP per visualizzare i dettagli della chiamata effettuata';
		}
		return messageRet;
	}
	public static List<AQP_Regioni_Estere__mdt> getAllMetadata() {
		return [SELECT MasterLabel, Nome_Paese__c, Nome_Regione__c, Sigla_Paese__c, Sigla_Regione__c FROM AQP_Regioni_Estere__mdt];
	}
	private static String normalize(String value) {
		if (String.isBlank(value)) {
			return '';
		}
		value = value.toUpperCase();
		value = value.replaceAll('[ÁÀÂÃÄÅĀĂĄ]', 'A').replaceAll('[ÉÈÊËĒĖĘ]', 'E').replaceAll('[ÍÌÎÏĪĮİ]', 'I').replaceAll('[ÓÒÔÕÖŌŎŐ]', 'O').replaceAll('[ÚÙÛÜŪŬŮŰŲ]', 'U').replaceAll('[ÇĆĈĊČ]', 'C').replaceAll('[ÑŃŅŇ]', 'N').replaceAll('[ÝŸ]', 'Y');
		return value.trim();
	}
	public static Boolean areAddressesEqual(IndirizzoResidenza res, IndirizzoFatturazione fatt) {
		if (res == null && fatt == null)
			return true;
		if (res == null || fatt == null)
			return false;

		return res.VIA == fatt.VIA && res.NUMERO_CIVICO == fatt.NUMERO_CIVICO && res.LOCALITA == fatt.LOCALITA && res.CAP == fatt.CAP && res.FRAZIONE == fatt.FRAZIONE && res.PAESE == fatt.PAESE && res.PROVINCIA == fatt.PROVINCIA;
	}
}