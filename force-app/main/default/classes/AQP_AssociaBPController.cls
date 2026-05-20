/**
 * @description       :
 * @author            : s.piccinelli@almaviva.it
 * @group             :
 * @last modified on  : 11-13-2025
 * @last modified by  : s.piccinelli@almaviva.it
 **/
public without sharing class AQP_AssociaBPController {
	public static final Map<String, Set<String>> PROFILO_TO_CLASSE = new Map<String, Set<String>>{ 'Persona Fisica' => new Set<String>{ 'Z010' }, 'Impresa' => new Set<String>{ 'Z022', 'Z012', 'Z014', 'Z011' }, 'Condominio' => new Set<String>{ 'Z006', 'Z007', 'Z008', 'Z009' }, 'Pubblica Amministrazione' => new Set<String>{ 'Z001', 'Z002', 'Z003', 'Z004', 'Z005', 'Z013' } };

	public static final Map<String, String> CLASSE_TO_PROFILO = new Map<String, String>{ 'Z010' => 'Persona Fisica', 'Z011' => 'Impresa', 'Z022' => 'Impresa', 'Z012' => 'Impresa', 'Z014' => 'Impresa', 'Z006' => 'Condominio', 'Z007' => 'Condominio', 'Z008' => 'Condominio', 'Z009' => 'Condominio', 'Z001' => 'Pubblica Amministrazione', 'Z002' => 'Pubblica Amministrazione', 'Z003' => 'Pubblica Amministrazione', 'Z004' => 'Pubblica Amministrazione', 'Z005' => 'Pubblica Amministrazione', 'Z013' => 'Pubblica Amministrazione' };

	public static final Map<String, String> QUALITA_FE_TO_BE = new Map<String, String>{ 'Titolare del Contratto' => 'Titolare del contratto domestico', 'Referente' => 'Rappresentante Legale', 'Amministratore' => 'Amm. di condominio', 'Rappresentante Legale' => 'Rappresentante Legale', 'Altro' => 'Altro' };

	public static final Map<String, String> PROFILO_TO_RT_WEB = new Map<String, String>{ 'Condominio' => 'AQP_Condominio_WEB', 'Impresa' => 'AQP_Impresa_WEB', 'Pubblica Amministrazione' => 'AQP_PA_WEB', 'Persona Fisica' => 'AQP_Persona_Fisica_WEB' };

	public class UploadedFile {
		@AuraEnabled
		public String name { get; set; }

		@AuraEnabled
		public String id { get; set; }
	}

	public class UploadedFilesListWrapper {
		@AuraEnabled
		public UploadedFile certificatoFiscale { get; set; }
		@AuraEnabled
		public UploadedFile dichiarazioneSostitutiva { get; set; }
		@AuraEnabled
		public UploadedFile verbaleNomina { get; set; }
	}

	public class BPCreationPrecheckResponse {
		@AuraEnabled
		public Boolean canProceed { get; set; }
		@AuraEnabled
		public String message { get; set; }
	}

	public class BPDirectCreationResponse {
		@AuraEnabled
		public Boolean success { get; set; }
		@AuraEnabled
		public String message { get; set; }
		@AuraEnabled
		public Id businessPartnerId { get; set; }
	}

	public class FiscalCodeDecodedData {
		@AuraEnabled
		public String gender { get; set; }
		@AuraEnabled
		public String birthDate { get; set; }
		@AuraEnabled
		public String birthPlace { get; set; }
		@AuraEnabled
		public String birthProvince { get; set; }
	}

	public class AddressInputWrapper {
		@AuraEnabled
		public String street { get; set; }
		@AuraEnabled
		public String city { get; set; }
		@AuraEnabled
		public String province { get; set; }
		@AuraEnabled
		public String postalCode { get; set; }
		@AuraEnabled
		public String country { get; set; }
		@AuraEnabled
		public String frazione { get; set; }
		@AuraEnabled
		public String civicNumber { get; set; }
	}

	public class FlowAssociateCaseContactToBPRequest {
		@InvocableVariable(required=true)
		public Id caseId;
		@InvocableVariable(required=true)
		public Id businessPartnerId;
	}

	@AuraEnabled(cacheable=true)
	public static String getAccountRecordTypeForCurrentUser() {
		Id userId = UserInfo.getUserId();

		User u = [
			SELECT ContactId
			FROM User
			WHERE Id = :userId
			LIMIT 1
		];
		if (u.ContactId == null) {
			return null;
		}

		AccountContactRelation acr = [
			SELECT Account.RecordType.DeveloperName
			FROM AccountContactRelation
			WHERE ContactId = :u.ContactId
			ORDER BY CreatedDate ASC
			LIMIT 1
		];

		return acr.Account.RecordType.DeveloperName;
	}

	@InvocableMethod(Label='AQP_AssociaCaseContactToBP' Description='Associa il Contact del Case al BP selezionato per processi interni')
	public static void associaCaseContactToBusinessPartner(List<FlowAssociateCaseContactToBPRequest> requests) {
		if (requests == null || requests.isEmpty()) {
			return;
		}

		Set<Id> caseIds = new Set<Id>();
		Set<Id> bpIds = new Set<Id>();
		for (FlowAssociateCaseContactToBPRequest req : requests) {
			if (req == null || req.caseId == null || req.businessPartnerId == null) {
				throw new AuraHandledException('Input non valido: Case o Business Partner mancanti.');
			}
			caseIds.add(req.caseId);
			bpIds.add(req.businessPartnerId);
		}

		Map<Id, Case> caseById = new Map<Id, Case>(
			[
				SELECT Id, AccountId, ContactId
				FROM Case
				WHERE Id IN :caseIds
			]
		);

		Set<Id> contactIds = new Set<Id>();
		for (Case c : caseById.values()) {
			if (c.ContactId != null) {
				contactIds.add(c.ContactId);
			}
		}

		Map<String, AccountContactRelation> existingRelationByPair = new Map<String, AccountContactRelation>();
		if (!contactIds.isEmpty()) {
			for (AccountContactRelation acr : [
				SELECT Id, AccountId, ContactId, AQP_As__c
				FROM AccountContactRelation
				WHERE ContactId IN :contactIds AND AccountId IN :bpIds
			]) {
				existingRelationByPair.put(String.valueOf(acr.ContactId) + '-' + String.valueOf(acr.AccountId), acr);
			}
		}

		Set<Id> sourceAccountIds = new Set<Id>();
		for (Case c : caseById.values()) {
			if (c.AccountId != null && c.ContactId != null) {
				sourceAccountIds.add(c.AccountId);
			}
		}

		Map<String, AccountContactRelation> sourceRelationByPair = new Map<String, AccountContactRelation>();
		if (!sourceAccountIds.isEmpty() && !contactIds.isEmpty()) {
			for (AccountContactRelation acr : [
				SELECT Id, AccountId, ContactId, AQP_As__c
				FROM AccountContactRelation
				WHERE ContactId IN :contactIds AND AccountId IN :sourceAccountIds
			]) {
				sourceRelationByPair.put(String.valueOf(acr.ContactId) + '-' + String.valueOf(acr.AccountId), acr);
			}
		}

		Map<Id, AccountContactRelation> webRelationByContactId = new Map<Id, AccountContactRelation>();
		if (!contactIds.isEmpty()) {
			for (AccountContactRelation acr : [
				SELECT AccountId, ContactId, Account.RecordType.DeveloperName, Account.AQP_Sesso__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Codice_Fiscale_Numerico__c, Account.AQP_Partita_IVA__c, Account.AQP_Data_di_nascita__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Cognome__c, Account.AQP_Nome__c, Account.AQP_Nazionalita__c
				FROM AccountContactRelation
				WHERE ContactId IN :contactIds AND Account.RecordType.DeveloperName IN :PROFILO_TO_RT_WEB.values()
				ORDER BY CreatedDate ASC
			]) {
				if (!webRelationByContactId.containsKey(acr.ContactId)) {
					webRelationByContactId.put(acr.ContactId, acr);
				}
			}
		}

		List<AccountContactRelation> toInsert = new List<AccountContactRelation>();
		List<Contact> contactsToUpdate = new List<Contact>();
		Set<Id> webAccountIdsToDelete = new Set<Id>();
		Set<Id> updatedContactIds = new Set<Id>();
		for (FlowAssociateCaseContactToBPRequest req : requests) {
			Case caseRecord = caseById.get(req.caseId);
			if (caseRecord == null) {
				throw new AuraHandledException('Case non trovato: ' + String.valueOf(req.caseId));
			}
			if (caseRecord.ContactId == null) {
				throw new AuraHandledException('Il Case non ha un Contact associato. Impossibile completare l\'assegnazione BP.');
			}

			String targetPairKey = String.valueOf(caseRecord.ContactId) + '-' + String.valueOf(req.businessPartnerId);
			if (!existingRelationByPair.containsKey(targetPairKey)) {
				String sourcePairKey = String.valueOf(caseRecord.ContactId) + '-' + String.valueOf(caseRecord.AccountId);
				String qualificaDaCopiare = sourceRelationByPair.containsKey(sourcePairKey) ? sourceRelationByPair.get(sourcePairKey).AQP_As__c : null;

				AccountContactRelation newRel = new AccountContactRelation();
				newRel.AccountId = req.businessPartnerId;
				newRel.ContactId = caseRecord.ContactId;
				newRel.IsActive = true;
				if (!String.isBlank(qualificaDaCopiare)) {
					newRel.AQP_As__c = qualificaDaCopiare;
				}
				toInsert.add(newRel);
			}

			AccountContactRelation webRel = webRelationByContactId.get(caseRecord.ContactId);
			if (webRel != null && webRel.AccountId != req.businessPartnerId && !updatedContactIds.contains(caseRecord.ContactId)) {
				Contact contToUpdate = new Contact(Id = caseRecord.ContactId);
				if (webRel.Account.AQP_Codice_Fiscale_Numerico__c != null) {
					contToUpdate.AQP_CF_dell_account__c = webRel.Account.AQP_Codice_Fiscale_Numerico__c;
				} else if (webRel.Account.RecordType.DeveloperName != 'AQP_Persona_Fisica_WEB' && webRel.Account.AQP_Codice_Fiscale__c != null) {
					contToUpdate.AQP_CF_dell_account__c = webRel.Account.AQP_Codice_Fiscale__c;
				}
				if (webRel.Account.AQP_Ragione_Sociale__c != null) {
					contToUpdate.AQP_Ragione_Sociale__c = webRel.Account.AQP_Ragione_Sociale__c;
				}
				if (webRel.Account.AQP_Partita_IVA__c != null) {
					contToUpdate.AQP_Partita_IVA__c = webRel.Account.AQP_Partita_IVA__c;
				}
				if (webRel.Account.AQP_Nome__c != null) {
					contToUpdate.FirstName = webRel.Account.AQP_Nome__c;
				}
				if (webRel.Account.AQP_Cognome__c != null) {
					contToUpdate.LastName = webRel.Account.AQP_Cognome__c;
				}
				if (webRel.Account.AQP_Data_di_nascita__c != null) {
					contToUpdate.AQP_Data_di_nascita__c = webRel.Account.AQP_Data_di_nascita__c;
				}
				if (webRel.Account.AQP_Sesso__c != null) {
					contToUpdate.AQP_Sesso__c = webRel.Account.AQP_Sesso__c;
				}
				if (webRel.Account.AQP_Luogo_di_nascita__c != null) {
					contToUpdate.AQP_Luogo_di_nascita__c = webRel.Account.AQP_Luogo_di_nascita__c;
				}
				if (webRel.Account.AQP_Nazionalita__c != null) {
					contToUpdate.AQP_Nazionalita_account__c = webRel.Account.AQP_Nazionalita__c;
				}
				contToUpdate.AccountId = req.businessPartnerId;
				contactsToUpdate.add(contToUpdate);
				webAccountIdsToDelete.add(webRel.AccountId);
				updatedContactIds.add(caseRecord.ContactId);
			}
		}

		if (!toInsert.isEmpty()) {
			insert toInsert;
		}
		if (!contactsToUpdate.isEmpty()) {
			update contactsToUpdate;
		}
		for (Id webAccountId : webAccountIdsToDelete) {
			if (webAccountId != null) {
				deleteAccountWeb(String.valueOf(webAccountId));
			}
		}
	}

	@AuraEnabled
	public static void deleteContentDocument(Id contentDocumentId) {
		if (contentDocumentId != null) {
			delete [SELECT Id FROM ContentDocument WHERE Id = :contentDocumentId];
		}
	}

	@AuraEnabled
	public static String disassociaBPInterface(String bpId) {
		try {
			Id testUserId = UserInfo.getUserId();
			// Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID74
			User u = [
				SELECT Id, ContactId, Name, LastName, FirstName, Contact.AQP_Forma_Giuridica__c, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Partita_IVA__c, Contact.AQP_Nazionalita_account__c, Contact.AQP_Nazionalita__c, Contact.AQP_Ragione_Sociale__c, Contact.AQP_CF_dell_account__c, Contact.AccountId
				FROM User
				WHERE Id = :testUserId
				LIMIT 1
			];

			List<AccountContactRelation> acrList = [
				SELECT Id, Contact.Email, Contact.Phone, IsDirect, AccountId, Account.AQP_Business_Partner__c
				FROM AccountContactRelation
				WHERE AccountId = :bpId AND ContactId = :u.ContactId
				LIMIT 1
			];

			System.debug('u.ContactId: ' + u.ContactId);
			System.debug('bpId: ' + bpId);

			Map<String, String> codiceAndProfilo = getCFadProfiloByBP(bpId);

			if (codiceAndProfilo == null) {
				throw new AuraHandledException('Non è stato possibile ricavare la profilazione del BP selezionato');
			}

			// Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID74
			// Disattivazione servizi prima della dissociazione: collect (solo query), poi callout, poi DML
			List<String> contractsToDeactivate = new List<String>();
			Map<Id, Account> billingAccountsToUpdate = new Map<Id, Account>();
			AQP_MyProfileController.collectBollettaMailAndFortiConsumiUpdates(u, contractsToDeactivate, billingAccountsToUpdate);

			// Fix CalloutException: pre-computa newDirectId via callout PRIMA di qualsiasi DML.
			// Salesforce non consente callout dopo DML non committato nella stessa transazione.
			Id precomputedNewDirectId = null;
			if (!acrList.isEmpty() && acrList[0].IsDirect) {
				List<AccountContactRelation> otherACRs = [
					SELECT Id, AccountId
					FROM AccountContactRelation
					WHERE ContactId = :u.ContactId AND AccountId != :bpId
				];
				if (otherACRs.isEmpty()) {
					precomputedNewDirectId = restoreAccountWEB(u, codiceAndProfilo.get('profilo'));
					if (precomputedNewDirectId == null) {
						throw new AuraHandledException('Non è stato possibile ripristinare l\'Account WEB dell\'utente.');
					}
				}
			}

			if (!contractsToDeactivate.isEmpty()) {
				try {
					AQP_BollettaMailBatchUtil.ResponseWrapper bollResp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMailBatch(contractsToDeactivate);
					if (!AQP_PC_BollettaMail_Controller.isResponseOk(bollResp)) {
						//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'disassociaBPInterface', JSON.serialize(new Map<String, Object>{ 'bpId' => bpId }), 'KO funzionale disattivazione BollettaMail per utente ' + u.Id, '0', 'AQP_Log_RT');
					}
				} catch (Exception exBoll) {
					//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'disassociaBPInterface', JSON.serialize(new Map<String, Object>{ 'bpId' => bpId }), 'Errore callout disattivazione BollettaMail: ' + exBoll.getMessage(), '0', 'AQP_Log_RT');
				}
			}
			if (!billingAccountsToUpdate.isEmpty()) {
				update billingAccountsToUpdate.values();
			}
			if (!disassociaBp(acrList, acrList[0].Account.AQP_Business_Partner__c, codiceAndProfilo.get('profilo'), u, false, precomputedNewDirectId)) {
				throw new AuraHandledException('C\'è stato un errore nella disassociazione del BP dal vecchio Utente.');
			}
			// Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 61
			// Pulizia bozze riferite al BP dissociato dall'utente corrente
			Id draftRtId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();
			List<Case> draftCases = [
				SELECT Id FROM Case
				WHERE RecordTypeId = :draftRtId
				  AND CreatedById = :UserInfo.getUserId()
				  AND AccountId = :bpId
			];
			if (!draftCases.isEmpty()) {
				AQP_PC_ProcessiController.deleteDraftCases(new Map<Id, Case>(draftCases).keySet());
			}
			return 'Dissociazione Completata!';
		} catch (Exception e) {
			System.debug('Exception: ' + e.getMessage() + e.getStackTraceString());
			throw new AuraHandledException(e.getMessage());
		}
	}

	@AuraEnabled(cacheable=false)
	public static String findBusinessPartner(String bpCode, String codice, String profilo, String qualifica, UploadedFilesListWrapper uploadedFiles) {
		System.debug('---------------START FIND BUSINESS PARTNER------------------');
		String normalizedProfilo = normalizeProfiloToItalian(profilo);

		System.debug('uploadedFiles: ' + uploadedFiles);
		if (String.isBlank(bpCode) || String.isBlank(normalizedProfilo)) {
			System.debug('RETURN NULL 1');
			return null;
		}

		List<ContentDocumentLink> cdlToInsert = new List<ContentDocumentLink>();

		if (uploadedFiles.certificatoFiscale != null) {
			cdlToInsert.add(new ContentDocumentLink(ContentDocumentId = uploadedFiles.certificatoFiscale.id));
		}

		if (uploadedFiles.dichiarazioneSostitutiva != null) {
			cdlToInsert.add(new ContentDocumentLink(ContentDocumentId = uploadedFiles.dichiarazioneSostitutiva.id));
		}
		if (uploadedFiles.verbaleNomina != null) {
			cdlToInsert.add(new ContentDocumentLink(ContentDocumentId = uploadedFiles.verbaleNomina.id));
		}

		// Mappa profilo -> RecordType.DeveloperName
		Map<String, String> profiloToRt = new Map<String, String>{ 'Condominio' => 'AQP_Condominio', 'Impresa' => 'AQP_Impresa', 'Pubblica Amministrazione' => 'AQP_PA', 'Persona Fisica' => 'AQP_Privato' };
		String rtDev = profiloToRt.get(normalizedProfilo);
		if (String.isBlank(rtDev)) {
			System.debug('RETURN NULL 2');
			return null;
		}

		// Query: RT coerente + BP code + (PIVA = codice OR CF = codice)

		System.debug('rt: ' + rtDev);
		System.debug('codice: ' + codice);
		System.debug('bpCode: ' + bpCode);

		//20251102 LDRAGO MOD START
		// ho aggiunto anche la classe contabile Z011 a PROFILO_TO_CLASSE e a CLASSE_TO_PROFILO anche se la BBP non li nomina perché gli account impresa a db sono tutti Z011 --> da segnalare a IT
		User u = [
			SELECT Id, ContactId, Name, LastName, FirstName, Contact.AQP_Forma_Giuridica__c, Contact.AQP_Partita_IVA__c, Contact.AQP_Ragione_Sociale__c, Contact.AQP_CF_dell_account__c, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Nazionalita_account__c, Contact.AQP_Nazionalita__c
			FROM User
			WHERE Id = :UserInfo.getUserId()
			LIMIT 1
		];

		List<Account> accs = new List<Account>();

		if (rtDev == 'AQP_Impresa' || rtDev == 'AQP_PA') {
			if (u.Contact.AQP_Partita_IVA__c == null) {
				accs = [
					SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
					FROM Account
					WHERE RecordType.DeveloperName = :rtDev AND AQP_Business_Partner__c = :bpCode AND (AQP_Partita_IVA__c = :u.Contact.AQP_CF_dell_account__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_CF_dell_account__c)
					LIMIT 1
				];
			} else {
				accs = [
					SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
					FROM Account
					WHERE RecordType.DeveloperName = :rtDev AND AQP_Business_Partner__c = :bpCode AND (AQP_Partita_IVA__c = :u.Contact.AQP_CF_dell_account__c OR AQP_Partita_IVA__c = :u.Contact.AQP_Partita_IVA__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_CF_dell_account__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_Partita_IVA__c)
					LIMIT 1
				];
			}
		}
		if (rtDev == 'AQP_Privato') {
			accs = [
				SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
				FROM Account
				WHERE RecordType.DeveloperName = :rtDev AND AQP_Business_Partner__c = :bpCode AND (AQP_Partita_IVA__c = :u.Contact.AQP_Codice_Fiscale__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_Codice_Fiscale__c)
				LIMIT 1
			];
		}
		if (rtDev == 'AQP_Condominio') {
			accs = [
				SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
				FROM Account
				WHERE RecordType.DeveloperName = :rtDev AND AQP_Business_Partner__c = :bpCode AND (AQP_Partita_IVA__c = :codice OR AQP_Codice_Fiscale__c = :codice)
				LIMIT 1
			];
		}

		if (accs.isEmpty())
			throw new AuraHandledException('Non vi è corrispondenza tra codice cliente e dato fiscale, ti preghiamo di verificare i dati inseriti.');

		//20251102 LDRAGO MOD END

		//DISASSOCIAZIONE DEL BP DA EVENTUALI UTENTI PRECEDENTI

		List<AccountContactRelation> acrList = [
			SELECT Id, Contact.Email, Contact.Phone, IsDirect, AccountId, ContactId, Account.AQP_Classe_Contabile_BP__c
			FROM AccountContactRelation
			WHERE AccountId = :accs[0].Id AND ContactId != :u.ContactId AND Contact.RecordType.DeveloperName = 'AQP_Persona_WEB' //LDRAGO 2021104 aggiunto contactRT per pescare solo contact di community
			LIMIT 1
		];
		if (!acrList.isEmpty()) {
			// Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID74
			User prevUser = [
				SELECT Id, ContactId, Name, LastName, FirstName, Contact.AQP_Forma_Giuridica__c, Contact.AQP_Partita_IVA__c, Contact.AQP_Ragione_Sociale__c, Contact.AQP_CF_dell_account__c, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Nazionalita_account__c, Contact.AQP_Nazionalita__c, Contact.AccountId
				FROM User
				WHERE ContactId = :acrList[0].ContactId
				LIMIT 1
			][0];
			String prevProfilo = CLASSE_TO_PROFILO.get(acrList[0].Account.AQP_Classe_Contabile_BP__c);

			// Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID74
			// Disattivazione servizi sul vecchio utente prima della dissociazione
			List<String> prevContractsToDeactivate = new List<String>();
			Map<Id, Account> prevBillingAccountsToUpdate = new Map<Id, Account>();
			AQP_MyProfileController.collectBollettaMailAndFortiConsumiUpdates(prevUser, prevContractsToDeactivate, prevBillingAccountsToUpdate);
			if (!prevContractsToDeactivate.isEmpty()) {
				try {
					AQP_BollettaMailBatchUtil.ResponseWrapper prevResp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMailBatch(prevContractsToDeactivate);
					if (!AQP_PC_BollettaMail_Controller.isResponseOk(prevResp)) {
						//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'findBusinessPartner', JSON.serialize(new Map<String, Object>{ 'bpCode' => bpCode }), 'KO funzionale disattivazione BollettaMail per utente ' + prevUser.Id, '0', 'AQP_Log_RT');
					}
				} catch (Exception exBoll) {
					//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'findBusinessPartner', JSON.serialize(new Map<String, Object>{ 'bpCode' => bpCode }), 'Errore callout disattivazione BollettaMail: ' + exBoll.getMessage(), '0', 'AQP_Log_RT');
				}
			}
			if (!prevBillingAccountsToUpdate.isEmpty()) {
				update prevBillingAccountsToUpdate.values();
			}
			if (!disassociaBp(acrList, bpCode, prevProfilo, prevUser)) {
				throw new AuraHandledException('C\'è stato un errore nella disassociazione del BP dal vecchio Utente.');
			}
		}
		//ASSOCIAZIONE DEL BP ALL'UTENTE CORRENTE
		String classeContabile = accs[0].AQP_Classe_Contabile_BP__c;

		if (PROFILO_TO_CLASSE.containsKey(normalizedProfilo)) {
			if (!PROFILO_TO_CLASSE.get(normalizedProfilo).contains(classeContabile)) {
				List<AQP_Tassonomia__c> tassList = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = 'Multicanale - Richiesta - Verifica Associazione BP'];
				if (!tassList.isEmpty()) {
					List<Case> casePresenti = [
						SELECT Id
						FROM Case
						WHERE AQP_Tassonomia__c = :tassList[0].Id AND ContactId = :u.ContactId AND AccountId = :accs[0].Id
					];
					if (!casePresenti.isEmpty()) {
						return 'Abbiamo già preso in carico la tua richiesta di associazione. Riceverai un riscontro sull\'email con cui ti sei registrato.';
					}
					Case caseToInsert = new Case();
					caseToInsert.Subject = 'Associazione BP ' + bpCode + ' - ' + u.Name;
					caseToInsert.Description = 'Si richede la verifica per l\'associazione richesta dall\' utente ' + u.Name + ' al BP con codice ' + bpCode;
					caseToInsert.AQP_Tassonomia__c = tassList[0].Id;
					caseToInsert.Status = 'Creato';
					caseToInsert.ContactId = u.ContactId;
					caseToInsert.Origin = 'WEB';
					caseToInsert.AccountId = accs[0].Id;
					map<string, string> mapParams = new Map<string, string>();
					mapParams.put('profilo', normalizedProfilo);
					mapParams.put('qualifica', qualifica);
					caseToInsert.AQP_PC_Input_Parameters__c = JSON.serialize(mapParams);
					if (Test.isRunningTest()) {
						caseToInsert.AQP_TechSkip__c = true;
						caseToInsert.AQP_SkipTrigger__c = true;
						caseToInsert.AQP_Skip_Engine__c = true;
					}
					
					String codaBackOffice = [SELECT id FROM Group WHERE DeveloperName = 'Compartimento_BackOffice' LIMIT 1].Id;
					caseToInsert.OwnerId = codaBackOffice;
					insert caseToInsert;

					if (!cdlToInsert.isEmpty()) {
						for (ContentDocumentLink cdl : cdlToInsert) {
							cdl.LinkedEntityId = caseToInsert.Id;
						}
						insert cdlToInsert;
					}
					return 'Abbiamo preso in carico la tua richiesta di associazione. Riceverai un riscontro sull\'email con cui ti sei registrato.';
				}

				return 'Abbiamo trovato il BP, ma la sua classe contabile non è coerente con la tua profilazione e abbiamo riscontrato un problema nell\' avviare il processo di verifica dell\' associazione richiesta.';
			}
		}

		System.debug('qualifica: ' + qualifica);
		System.debug('contactId: ' + u.ContactId);
		if (u.ContactId != null && QUALITA_FE_TO_BE.containsKey(qualifica)) {
			AccountContactRelation acr = new AccountContactRelation();
			List<AccountContactRelation> acrWithAnagrafica = [
				SELECT AccountId, Account.AQP_Sesso__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Codice_Fiscale_Numerico__c, Account.AQP_Partita_IVA__c, Account.AQP_Data_di_nascita__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Cognome__c, Account.AQP_Nome__c, Account.AQP_Nazionalita__c
				FROM AccountContactRelation
				WHERE ContactId = :u.ContactId AND Account.RecordType.DeveloperName = :PROFILO_TO_RT_WEB.get(normalizedProfilo)
				ORDER BY CreatedDate ASC
				LIMIT 2
			];

			/*AccountShare acShare =  new  AccountShare();
            acShare.AccountId =  accs[0].Id;
            acShare.UserOrGroupId = u.Id;
            acShare.AccountAccessLevel = 'Read';
            acShare.RowCause =  'Manual';*/

			System.debug('BP TROVATO: ' + accs[0].Id);
			acr.AccountId = accs[0].Id;
			acr.ContactId = u.ContactId;
			acr.AQP_As__c = QUALITA_FE_TO_BE.get(qualifica);
			acr.isActive = true;
			Contact contToUpdate = new Contact(Id = u.ContactId);
			Account AccToDelete = new Account();

			if (!acrWithAnagrafica.isEmpty()) {
				if (acrWithAnagrafica[0].Account.AQP_Codice_Fiscale_Numerico__c != null) {
					contToUpdate.AQP_CF_dell_account__c = acrWithAnagrafica[0].Account.AQP_Codice_Fiscale_Numerico__c;
				} else if (normalizedProfilo != 'Persona Fisica' && acrWithAnagrafica[0].Account.AQP_Codice_Fiscale__c != null) {
					contToUpdate.AQP_CF_dell_account__c = acrWithAnagrafica[0].Account.AQP_Codice_Fiscale__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Ragione_Sociale__c != null) {
					contToUpdate.AQP_Ragione_Sociale__c = acrWithAnagrafica[0].Account.AQP_Ragione_Sociale__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Partita_IVA__c != null) {
					contToUpdate.AQP_Partita_IVA__c = acrWithAnagrafica[0].Account.AQP_Partita_IVA__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Nome__c != null) {
					contToUpdate.FirstName = acrWithAnagrafica[0].Account.AQP_Nome__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Cognome__c != null) {
					contToUpdate.LastName = acrWithAnagrafica[0].Account.AQP_Cognome__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Data_di_nascita__c != null) {
					contToUpdate.AQP_Data_di_nascita__c = acrWithAnagrafica[0].Account.AQP_Data_di_nascita__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Sesso__c != null) {
					contToUpdate.AQP_Sesso__c = acrWithAnagrafica[0].Account.AQP_Sesso__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Luogo_di_nascita__c != null) {
					contToUpdate.AQP_Luogo_di_nascita__c = acrWithAnagrafica[0].Account.AQP_Luogo_di_nascita__c;
				}

				if (acrWithAnagrafica[0].Account.AQP_Nazionalita__c != null) {
					contToUpdate.AQP_Nazionalita_account__c = acrWithAnagrafica[0].Account.AQP_Nazionalita__c;
				}

				contToUpdate.AccountId = accs[0].Id;
				AccToDelete.Id = acrWithAnagrafica[0].AccountId;
			}

			if (!cdlToInsert.isEmpty()) {
				for (ContentDocumentLink cdl : cdlToInsert) {
					cdl.LinkedEntityId = contToUpdate.Id;
				}
			}

			try {
				insert acr;
				if (!cdlToInsert.isEmpty()) {
					insert cdlToInsert;
				}
				if (!acrWithAnagrafica.isEmpty()) {
					update contToUpdate;
					deleteAccountWeb(AccToDelete.Id);
				}
			} catch (DmlException dmlEx) {
				if (dmlEx.getMessage().contains('Questo referente ha già una relazione con questo account')) {
					return 'La tua utenza è già associata col BP inserito.';
				} else {
					Map<String, Object> inputMap = new Map<String, Object>{ 'bpCode' => bpCode, 'codice' => codice, 'profilo' => normalizedProfilo, 'qualifica' => qualifica };

					//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'findBusinessPartner', JSON.serialize(inputMap), dmlEx.getMessage(), String.valueOf(dmlEx.getLineNumber()), 'AQP_Log_RT');
					throw new AuraHandledException('C\'è stato un errore nell\'associazione della tua utenza al Codice Cliente');
				}
			} catch (Exception e) {
				Map<String, Object> inputMap = new Map<String, Object>{ 'bpCode' => bpCode, 'codice' => codice, 'profilo' => normalizedProfilo, 'qualifica' => qualifica };

				//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'findBusinessPartner', JSON.serialize(inputMap), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
				throw new AuraHandledException('C\'è stato un errore nell\'associazione della tua utenza al Codice Cliente');
			}
		}

		if (u.ContactId != null) {
			sendAssociationConfirmationEmail(u.Id, u.ContactId, bpCode);
		}

		return 'Associazione completata. Ora hai pieno accesso alle tue forniture.';
	}

	@future
	public static void deleteAccountWeb(String accId) {
		Account a = new Account();
		a.Id = accId;
		try {
			delete a;
		} catch (Exception e) {
			Map<String, Object> inputMap = new Map<String, Object>{ 'accId' => accId };
		}
	}

	public static Boolean disassociaBp(List<AccountContactRelation> acrList, String bpCode, String profilo, User u) {
		return disassociaBp(acrList, bpCode, profilo, u, true);
	}

	public static Boolean disassociaBp(List<AccountContactRelation> acrList, String bpCode, String profilo, User u, Boolean sendNotificationEmail) {
		return disassociaBp(acrList, bpCode, profilo, u, sendNotificationEmail, null);
	}

	public static Boolean disassociaBp(List<AccountContactRelation> acrList, String bpCode, String profilo, User u, Boolean sendNotificationEmail, Id precomputedNewDirectId) {
		if (!acrList.isEmpty()) {
			//LDRAGO Disattiva servizi
			/*Prima di implementare la Queuable era fatto così ma andava in errore per uncommitted work pending. SENTI ANTO
            Boolean deactivationResult = AQP_PC_ProcessiController.deactivateAllServices(bpCode);
            if(!deactivationResult){
                system.debug('Errore nella disattivazione dei servizi');
                return false;
            }*/
			//System.enqueueJob(new AQP_PC_ProcessiController.DeactivateServicesJob(bpCode));
			//LDRAGO Disattiva servizi
			if (acrList[0].IsDirect) {
				Id newDirectId;
				if (precomputedNewDirectId != null) {
					newDirectId = precomputedNewDirectId;
				} else {
					List<AccountContactRelation> contactPrecedenteBPRelationList = [
						SELECT Id, IsDirect, ContactId, AccountId
						FROM AccountContactRelation
						WHERE ContactId = :acrList[0].contactId AND AccountId != :acrList[0].AccountId
					];
					if (!contactPrecedenteBPRelationList.isEmpty()) {
						newDirectId = contactPrecedenteBPRelationList[0].AccountId;
					} else {
						newDirectId = restoreAccountWEB(u, profilo);
						if (newDirectId == null) {
							return false;
						}
					}
				}

				Contact conToUpdate = new Contact(Id = acrList[0].ContactId, AccountId = newDirectId);
				try {
					update conToUpdate;
				} catch (DmlException dmlEx) {
					Map<String, Object> inputMap = new Map<String, Object>{ 'bpCode' => bpCode, 'profilo' => profilo };
					//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'disassociaBp', JSON.serialize(inputMap), dmlEx.getMessage(), String.valueOf(dmlEx.getLineNumber()), 'AQP_Log_RT');
					return false;
				} catch (Exception ex) {
					Map<String, Object> inputMap = new Map<String, Object>{ 'bpCode' => bpCode, 'profilo' => profilo };
					//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'disassociaBP', JSON.serialize(inputMap), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
					return false;
				}
			}
			try {
				delete acrList;
				if (sendNotificationEmail) {
					User userPrev = [SELECT id FROM User WHERE ContactId = :acrList[0].ContactId];
					callSendEmail(userPrev.Id, acrList[0].ContactId, bpCode);
				}
			} catch (Exception ex) {
				Map<String, Object> inputMap = new Map<String, Object>{ 'bpCode' => bpCode, 'profilo' => profilo };
				//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'disassociaBP', JSON.serialize(inputMap), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
				return false;
			}

			return true;
		}
		return true;
	}

	@Future(Callout=true)
	public static void callSendEmail(string userId, string contactId, string codiceBP) {
		AQP_PC_ProcessiController.valueReplMap.put('{{%%CodiceBP%%}}', codiceBP);
		List<Account> a = [SELECT id FROM Account WHERE AQP_Business_Partner__c = :codiceBP LIMIT 1];
		if (a.size() > 0) {
			AQP_PC_ProcessiController.valueReplMap.put('{{%%AccId%%}}', a[0].Id);
			AQP_PC_ProcessiController.valueReplMap.put('{{%%ContId%%}}', contactId);
		}
		AQP_PC_ProcessiController.Comunicazione comunicazione = AQP_PC_ProcessiController.mergeFieldEmailTemplate('AQP_PC_BP_Dissociation_Notification', null, contactId);
		Map<String, Object> parMap = new Map<String, Object>();
		parMap.put('isAlert', false);
		parMap.put('recordId', userId);
		parMap.put('subject', comunicazione.subject);
		parMap.put('bodyEmail', comunicazione.body);
		parMap.put('emailApi', 'Email');
		AQP_PC_AdminOperationsClient.call('send_email', parMap);
	}

	@Future(Callout=true)
	public static void sendAssociationConfirmationEmail(String userId, String contactId, String codiceBP) {
		try {
			if (String.isBlank(userId) || String.isBlank(contactId) || String.isBlank(codiceBP)) {
				return;
			}

			Contact targetContact = [
				SELECT Id, Email
				FROM Contact
				WHERE Id = :contactId
				LIMIT 1
			];
			if (String.isBlank(targetContact.Email)) {
				return;
			}

			AQP_PC_ProcessiController.Comunicazione comunicazione = AQP_PC_ProcessiController.mergeFieldEmailTemplate('AQP_Conferma_Associazione_BP', null, contactId);
			if (comunicazione == null || String.isBlank(comunicazione.subject) || String.isBlank(comunicazione.body)) {
				return;
			}

			Map<String, Object> parMap = new Map<String, Object>();
			parMap.put('isAlert', false);
			parMap.put('recordId', userId);
			parMap.put('subject', comunicazione.subject.replace('{0}', codiceBP));
			parMap.put('bodyEmail', comunicazione.body.replace('{0}', codiceBP));
			parMap.put('emailTo', targetContact.Email);
			parMap.put('emailApi', 'Email');
			AQP_PC_AdminOperationsClient.call('send_email', parMap);
		} catch (Exception ex) {
			Map<String, Object> inputMap = new Map<String, Object>{ 'userId' => userId, 'contactId' => contactId, 'codiceBP' => codiceBP };
			//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'sendAssociationConfirmationEmail', JSON.serialize(inputMap), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
		}
	}
	public static Map<String, String> getCFadProfiloByBP(Id bpId) {
		Map<String, String> cfAndProfilo = new Map<String, String>();
		if (bpId == null) {
			return null;
		}
		List<Account> accList = [SELECT AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, AQP_Classe_Contabile_BP__c FROM Account WHERE Id = :bpId LIMIT 1];
		if (accList.isEmpty()) {
			return null;
		}
		Account acc = accList[0];
		String profilo = CLASSE_TO_PROFILO.containsKey(acc.AQP_Classe_Contabile_BP__c) ? CLASSE_TO_PROFILO.get(acc.AQP_Classe_Contabile_BP__c) : null;
		if (String.isBlank(profilo)) {
			return null;
		}
		String codice = profilo == 'Pubblica Amministrazione' || profilo == 'Impresa' ? acc.AQP_Partita_IVA__c : acc.AQP_Codice_Fiscale__c;
		cfAndProfilo.put('codice', codice);
		cfAndProfilo.put('profilo', profilo);
		return cfAndProfilo;
	}

	private static Id restoreAccountWEB(User u, String profilo) {
		Account acc = new Account();
		acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(PROFILO_TO_RT_WEB.get(profilo)).getRecordTypeId();
		String keyWEBAccount = PROFILO_TO_RT_WEB.get(profilo) + '-' + u.Contact.AQP_Codice_Fiscale__c;
		if (profilo == 'Persona Fisica' || profilo == 'Condominio') {
			acc.AQP_Codice_Fiscale__c = u.Contact.AQP_Codice_Fiscale__c;
			acc.Name = u.Name;
			acc.AQP_Nome__c = u.FirstName;
			acc.AQP_Cognome__c = u.LastName;
			acc.AQP_Nazionalita__c = u.Contact.AQP_Nazionalita_account__c;
			//acc.AQP_Indirizzo_Residenza__StateCode__s = nazionalita;
			//acc.AQP_Codice_Fiscale__c = codice;
		} else {
			acc.AQP_Ragione_Sociale__c = u.Contact.AQP_Ragione_Sociale__c;
			acc.AQP_Partita_IVA__c = u.Contact.AQP_Partita_IVA__c;
			acc.AQP_Codice_Fiscale_Numerico__c = u.Contact.AQP_CF_dell_account__c;
			acc.Name = u.Name;
			acc.AQP_Nome__c = u.FirstName;
			acc.AQP_Cognome__c = u.LastName;
			acc.AQP_Nazionalita__c = u.Contact.AQP_Nazionalita_account__c;
			//acc.AQP_Indirizzo_Residenza__StateCode__s = nationalityBusiness;
			//acc.AQP_Data__Verify__s = dataVerify;
			if (profilo == 'Impresa') {
				acc.AQP_Forma_Giuridica__c = u.Contact.AQP_Forma_Giuridica__c;
			}
		}
		acc.AQP_Key_WEB__c = keyWEBAccount;
		try {
			Map<String, Object> params = new Map<String, Object>();
			params.put('account', acc);
			Map<String, Object> resp = AQP_PC_AdminOperationsClient.call('insert_account', params);
			System.debug('RESP ADMIN OPERATIONS: ' + JSON.serialize(resp));
			Map<String, Object> data = (Map<String, Object>) (resp.get('data'));
			return ((Id) data.get('accountId'));
		} catch (Exception ex) {
			Map<String, Object> inputMap = new Map<String, Object>{ 'user' => u.Id, 'profilo' => profilo };
			//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'restoreAccountWEB', JSON.serialize(inputMap), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
			return null;
		}
	}
	// Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 53
	@AuraEnabled
	public static String restrictFileUpload(Id contentDocumentId, String bpCode) {
		try {
			if (contentDocumentId == null) {
				return 'KO';
			}

			ContentVersion cv = [
				SELECT Id, ContentDocumentId, ContentSize, VersionData
				FROM ContentVersion
				WHERE ContentDocumentId = :contentDocumentId AND IsLatest = TRUE
				LIMIT 1
			];

			if (cv == null) {
				return 'Nessuna ContentVersion trovata per il ContentDocumentId fornito.';
			}

			Integer sizeBytes = 0;
			if (cv.ContentSize != null) {
				sizeBytes = Integer.valueOf(cv.ContentSize);
			} else if (cv.VersionData != null) {
				sizeBytes = cv.VersionData.size();
			}

			Integer maxBytes = 5 * 1024 * 1024;

			if (sizeBytes > maxBytes) {
				ContentDocument cd = [SELECT Id FROM ContentDocument WHERE Id = :contentDocumentId LIMIT 1];
				delete cd;
				return 'KO';
			}

			// Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 53
			// Rinomina il documento con prefisso <codiceBP>_ se il codice BP è disponibile
			if (!String.isBlank(bpCode)) {
				ContentDocument cdToRename = [SELECT Id, Title FROM ContentDocument WHERE Id = :contentDocumentId LIMIT 1];
				if (!cdToRename.Title.startsWith(bpCode + '_')) {
					cdToRename.Title = bpCode + '_' + cdToRename.Title;
					update cdToRename;
				}
			}

			return 'OK';
		} catch (Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
	}

	@AuraEnabled
	public static BPCreationPrecheckResponse requestBPCreation(String profilo) {
		BPCreationPrecheckResponse response = new BPCreationPrecheckResponse();
		response.canProceed = false;
		response.message = 'Si e verificato un errore';

		try {
			String normalizedProfilo = normalizeProfiloToItalian(profilo);
			Map<String, String> profiloToRt = new Map<String, String>{ 'Condominio' => 'AQP_Condominio', 'Impresa' => 'AQP_Impresa', 'Pubblica Amministrazione' => 'AQP_PA', 'Persona Fisica' => 'AQP_Privato' };
			String rtDev = profiloToRt.get(normalizedProfilo);
			if (String.isBlank(rtDev)) {
				return response;
			}

			User u = [
				SELECT Id, ContactId, Name, LastName, FirstName, Contact.AccountId, Contact.Account.RecordType.DeveloperName, Contact.AQP_Forma_Giuridica__c, Contact.AQP_Partita_IVA__c, Contact.AQP_Ragione_Sociale__c, Contact.AQP_CF_dell_account__c, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Nazionalita_account__c, Contact.AQP_Nazionalita__c
				FROM User
				WHERE Id = :UserInfo.getUserId()
				LIMIT 1
			];

			if (u.ContactId == null || u.Contact == null) {
				response.message = 'Si e verificato un errore';
				return response;
			}

			if (u.Contact.Account != null && u.Contact.Account.RecordType != null && u.Contact.Account.RecordType.DeveloperName == rtDev) {
				response.message = 'Hai gia effettuato l\'associazione del tuo codice cliente al profilo MyAQP';
				return response;
			}

			List<Account> accs = new List<Account>();

			if (rtDev == 'AQP_Impresa' || rtDev == 'AQP_PA') {
				if (u.Contact.AQP_Partita_IVA__c == null) {
					accs = [
						SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
						FROM Account
						WHERE RecordType.DeveloperName = :rtDev AND (AQP_Partita_IVA__c = :u.Contact.AQP_CF_dell_account__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_CF_dell_account__c)
						LIMIT 1
					];
				} else {
					accs = [
						SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
						FROM Account
						WHERE RecordType.DeveloperName = :rtDev AND (AQP_Partita_IVA__c = :u.Contact.AQP_CF_dell_account__c OR AQP_Partita_IVA__c = :u.Contact.AQP_Partita_IVA__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_CF_dell_account__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_Partita_IVA__c)
						LIMIT 1
					];
				}
			} else if (rtDev == 'AQP_Privato') {
				accs = [
					SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
					FROM Account
					WHERE RecordType.DeveloperName = :rtDev AND (AQP_Partita_IVA__c = :u.Contact.AQP_Codice_Fiscale__c OR AQP_Codice_Fiscale__c = :u.Contact.AQP_Codice_Fiscale__c)
					LIMIT 1
				];
			}

			if (accs.isEmpty()) {
				List<AQP_Tassonomia__c> tassList = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = 'Multicanale - Richiesta - Assegnazione Codice Cliente (BP)' LIMIT 1];
				if (tassList.isEmpty()) {
					response.message = 'Si e verificato un errore, non e stato possibile creare la richiesta';
					return response;
				}

				List<Case> casePresenti = [
					SELECT Id
					FROM Case
					WHERE AQP_Tassonomia__c = :tassList[0].Id AND ContactId = :u.ContactId AND AccountId = :u.Contact.AccountId
					LIMIT 1
				];
				if (!casePresenti.isEmpty()) {
					response.message = 'Abbiamo gia preso in carico la tua richiesta di creazione anagrafica una volta. Appena possibile ti daremo un riscontro.';
					return response;
				}

				response.canProceed = true;
				response.message = '';
				return response;
			}

			response.message = 'Esiste gia un codice cliente associabile con i tuoi dati.';
			return response;
		} catch (Exception e) {
			Map<String, Object> inputMap = new Map<String, Object>{ 'profilo' => profilo };
			//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'requestBPCreation', JSON.serialize(inputMap), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
			throw new AuraHandledException('Si e verificato un errore');
		}
	}

	@AuraEnabled
	public static String insertBPcreationCase(String profilo, AddressInputWrapper residenceOrLegalAddress, Boolean billingDifferent, AddressInputWrapper billingAddress, String origin) {
		try {
			String normalizedProfilo = normalizeProfiloToItalian(profilo);
			if (String.isBlank(normalizedProfilo) || !isAddressValid(residenceOrLegalAddress)) {
				throw new AuraHandledException('Compila tutti i campi obbligatori dell\'indirizzo.');
			}
			if (billingDifferent == true && !isAddressValid(billingAddress)) {
				throw new AuraHandledException('Compila tutti i campi obbligatori dell\'indirizzo di fatturazione.');
			}

			User u = [
				SELECT Id, ContactId, Name, LastName, FirstName, Contact.AccountId, Contact.Email, Contact.Phone, Contact.MobilePhone, Contact.AQP_Forma_Giuridica__c, Contact.AQP_Partita_IVA__c, Contact.AQP_Ragione_Sociale__c, Contact.AQP_CF_dell_account__c, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Luogo_di_nascita__c
				FROM User
				WHERE Id = :UserInfo.getUserId()
				LIMIT 1
			];

			if (u.ContactId == null || u.Contact == null || u.Contact.AccountId == null) {
				throw new AuraHandledException('Si e verificato un errore, non e stato possibile creare la richiesta');
			}

			List<AQP_Tassonomia__c> tassList = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = 'Multicanale - Richiesta - Assegnazione Codice Cliente (BP)' LIMIT 1];
			if (tassList.isEmpty()) {
				throw new AuraHandledException('Si e verificato un errore, non e stato possibile creare la richiesta');
			}

			List<Case> casePresenti = [
				SELECT Id
				FROM Case
				WHERE AQP_Tassonomia__c = :tassList[0].Id AND ContactId = :u.ContactId AND AccountId = :u.Contact.AccountId
				LIMIT 1
			];
			if (!casePresenti.isEmpty()) {
				return 'Abbiamo gia preso in carico la tua richiesta di creazione anagrafica una volta. Appena possibile ti daremo un riscontro.';
			}

			String inQualitaDi = 'Altro';
			if (normalizedProfilo == 'Persona Fisica') {
				inQualitaDi = 'Titolare del contratto domestico';
			} else if (normalizedProfilo == 'Impresa') {
				inQualitaDi = 'Rappresentante Legale';
			} else if (normalizedProfilo == 'Pubblica Amministrazione') {
				inQualitaDi = QUALITA_FE_TO_BE.containsKey('Altro') ? QUALITA_FE_TO_BE.get('Altro') : 'Altro';
			}

			List<String> introLines = new List<String>{ 'L\'utente richiede la creazione di un codice cliente e relativa associazione.' };
			addLabelValueLine(introLines, 'Tipo Cliente', normalizedProfilo);
			addLabelValueLine(introLines, 'In qualita di', inQualitaDi);

			List<String> sections = new List<String>();
			sections.add(String.join(introLines, '\n'));

			if (normalizedProfilo == 'Persona Fisica') {
				String cf = String.valueOf(u.Contact.AQP_Codice_Fiscale__c);
				Date birthDate = getBirthDateFromFiscalCode(cf);
				String birthPlace = resolveBirthPlaceFromCatastoCode(u.Contact);
				List<String> personalDataLines = new List<String>{ 'Dati Persona Fisica' };
				addLabelValueLine(personalDataLines, 'Nome', u.FirstName);
				addLabelValueLine(personalDataLines, 'Cognome', u.LastName);
				addLabelValueLine(personalDataLines, 'CF', u.Contact.AQP_Codice_Fiscale__c);
				addLabelValueLine(personalDataLines, 'Sesso', getGenderFromFiscalCode(cf));
				addLabelValueLine(personalDataLines, 'Data di nascita', String.valueof(Date.valueof(birthDate)));
				addLabelValueLine(personalDataLines, 'Luogo di nascita', birthPlace);
				addLabelValueLine(personalDataLines, 'Cellulare', (u.Contact.MobilePhone != null ? u.Contact.MobilePhone : u.Contact.Phone));
				addLabelValueLine(personalDataLines, 'Email', u.Contact.Email);

				sections.add(String.join(personalDataLines, '\n'));
			} else {
				List<String> legalDataLines = new List<String>{ 'Dati Persona Giuridica' };
				addLabelValueLine(legalDataLines, 'Ragione Sociale', u.Contact.AQP_Ragione_Sociale__c);
				if (normalizedProfilo == 'Impresa') {
					addLabelValueLine(legalDataLines, 'Forma Giuridica', u.Contact.AQP_Forma_Giuridica__c);
				}
				addLabelValueLine(legalDataLines, 'Codice Fiscale Account', u.Contact.AQP_CF_dell_account__c);
				addLabelValueLine(legalDataLines, 'Partita IVA', u.Contact.AQP_Partita_IVA__c);
				addLabelValueLine(legalDataLines, 'Cellulare', (u.Contact.MobilePhone != null ? u.Contact.MobilePhone : u.Contact.Phone));
				addLabelValueLine(legalDataLines, 'Email', u.Contact.Email);
				sections.add(String.join(legalDataLines, '\n'));
			}

			String residenceTitle = normalizedProfilo == 'Persona Fisica' ? 'Indirizzo di Residenza' : 'Indirizzo Sede Legale';
			sections.add(residenceTitle + '\n' + formatAddressForDescription(residenceOrLegalAddress));

			if (billingDifferent == true) {
				sections.add('Indirizzo di Fatturazione\n' + formatAddressForDescription(billingAddress));
			} else {
				sections.add('Indirizzo di Fatturazione\nCoincide con indirizzo di residenza/sede legale.');
			}

			Case caseToInsert = new Case();
			caseToInsert.Subject = 'Creazione Anagrafica e Associazione BP per ' + u.Name;
			caseToInsert.Description = String.join(sections, '\n\n');
			caseToInsert.AQP_Tassonomia__c = tassList[0].Id;
			caseToInsert.Status = 'Creato';
			caseToInsert.Origin = String.isNotBlank(origin) ? origin : 'WEB';
			caseToInsert.ContactId = u.ContactId;
			caseToInsert.AccountId = u.Contact.AccountId;
			Map<String, Object> mapParams = new Map<String, Object>();
			mapParams.put('profilo', normalizedProfilo);
			mapParams.put('billingDifferent', billingDifferent == true);
			caseToInsert.AQP_PC_Input_Parameters__c = JSON.serialize(mapParams);
			if (Test.isRunningTest()) {
				caseToInsert.AQP_TechSkip__c = true;
				caseToInsert.AQP_SkipTrigger__c = true;
				caseToInsert.AQP_Skip_Engine__c = true;
			}
			String codaBackOffice = [SELECT id FROM Group WHERE DeveloperName = 'Compartimento_BackOffice' LIMIT 1].Id;
			caseToInsert.OwnerId = codaBackOffice;
			insert caseToInsert;

			return 'Abbiamo preso in carico la tua richiesta di creazione anagrafica. Appena possibile ti daremo un riscontro.';
		} catch (AuraHandledException ahe) {
			throw ahe;
		} catch (Exception e) {
			Map<String, Object> inputMap = new Map<String, Object>{ 'profilo' => profilo, 'billingDifferent' => billingDifferent };
			//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'insertBPcreationCase', JSON.serialize(inputMap), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
			throw new AuraHandledException('Si e verificato un errore, non e stato possibile creare la richiesta');
		}
	}

	@AuraEnabled
	public static BPDirectCreationResponse createAndAssignBusinessPartner(String profilo, AddressInputWrapper residenceOrLegalAddress, Boolean billingDifferent, AddressInputWrapper billingAddress) {
		BPDirectCreationResponse response = new BPDirectCreationResponse();
		response.success = false;
		response.message = 'Si e verificato un errore';

		try {
			String normalizedProfilo = normalizeProfiloToItalian(profilo);
			if (String.isBlank(normalizedProfilo) || !isAddressValid(residenceOrLegalAddress)) {
				throw new AuraHandledException('Compila tutti i campi obbligatori dell\'indirizzo.');
			}
			if (billingDifferent == true && !isAddressValid(billingAddress)) {
				throw new AuraHandledException('Compila tutti i campi obbligatori dell\'indirizzo di fatturazione.');
			}

			User u = [
				SELECT Id, FirstName, LastName, Name, ContactId, Contact.AccountId, Contact.Email, Contact.Phone, Contact.MobilePhone, Contact.AQP_Forma_Giuridica__c, Contact.AQP_Partita_IVA__c, Contact.AQP_Ragione_Sociale__c, Contact.AQP_CF_dell_account__c, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Luogo_di_nascita__c, Contact.AQP_Data_di_nascita__c, Contact.AQP_Sesso__c
				FROM User
				WHERE Id = :UserInfo.getUserId()
				LIMIT 1
			];

			if (u.ContactId == null || u.Contact == null) {
				throw new AuraHandledException('Non e stato possibile individuare il contatto dell\'utente.');
			}

			String cfpiva = getCodiceInputByProfilo(u.Contact, normalizedProfilo);
			if (String.isBlank(cfpiva)) {
				throw new AuraHandledException('Non e stato possibile determinare il codice fiscale/partita IVA necessario per la creazione del BP.');
			}

			Map<String, Object> calloutInput = buildCreateBPCalloutInput(normalizedProfilo, u, residenceOrLegalAddress, billingDifferent == true ? billingAddress : residenceOrLegalAddress, cfpiva, billingDifferent == true);

			AQP_callSAPWS.wrapperChiamateSAP createBpResult = AQP_callSAPWS.createBPfromFlow(JSON.serialize(calloutInput), null);
			Id businessPartnerId;

			if (createBpResult != null && 'UnfreezeBP'.equalsIgnoreCase(createBpResult.esito)) {
				businessPartnerId = unfreezeBPAndGetAccountIdAsAdmin(cfpiva.toUpperCase());
			} else if (createBpResult != null && ('OK'.equalsIgnoreCase(createBpResult.esito) || 'ERROR'.equalsIgnoreCase(createBpResult.esito)) && !String.isBlank(createBpResult.bp)) {
				Map<String, Object> accountInput = buildInsertBPInput(normalizedProfilo, u, residenceOrLegalAddress, billingDifferent == true ? billingAddress : residenceOrLegalAddress, cfpiva, createBpResult.bp);
				String createdBpId = insertBPAndCAAsAdmin(JSON.serialize(accountInput));
				if (String.isBlank(createdBpId)) {
					throw new AuraHandledException('Errore in creazione BP.');
				}
				businessPartnerId = Id.valueOf(createdBpId);
			} else if (createBpResult != null && 'KO'.equalsIgnoreCase(createBpResult.esito)) {
				throw new AuraHandledException(String.isBlank(createBpResult.errore) ? 'Errore in creazione BP.' : createBpResult.errore);
			} else {
				throw new AuraHandledException('Errore in creazione BP.');
			}

			associateContactToBusinessPartner(u.ContactId, u.Contact.AccountId, businessPartnerId);

			response.success = true;
			response.businessPartnerId = businessPartnerId;
			response.message = 'Creazione e associazione BP completata con successo.';
			return response;
		} catch (AuraHandledException ahe) {
			throw ahe;
		} catch (Exception e) {
			Map<String, Object> inputMap = new Map<String, Object>{ 'profilo' => profilo, 'billingDifferent' => billingDifferent };
			//AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'createAndAssignBusinessPartner', JSON.serialize(inputMap), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
			throw new AuraHandledException('Si e verificato un errore');
		}
	}

	@AuraEnabled(cacheable=true)
	public static FiscalCodeDecodedData decodeFiscalCodePersonalData(String fiscalCode) {
		return decodeFiscalCodePersonalDataInternal(fiscalCode);
	}

	public static FiscalCodeDecodedData decodeFiscalCodePersonalDataInternal(String fiscalCode) {
		FiscalCodeDecodedData out = new FiscalCodeDecodedData();
		if (String.isBlank(fiscalCode)) {
			return out;
		}

		String normalizedFiscalCode = fiscalCode.trim().toUpperCase();
		out.gender = getGenderFromFiscalCode(normalizedFiscalCode);
		Date birthDate = getBirthDateFromFiscalCode(normalizedFiscalCode);
		out.birthDate = birthDate != null ? String.valueOf(birthDate) : null;
		populateBirthLocationFromFiscalCode(out, normalizedFiscalCode);
		return out;
	}

	private static Boolean isAddressValid(AddressInputWrapper addressData) {
		if (addressData == null) {
			return false;
		}
		return !String.isBlank(addressData.street) && !String.isBlank(addressData.city) && !String.isBlank(addressData.province) && !String.isBlank(addressData.postalCode) && !String.isBlank(addressData.country) && !String.isBlank(addressData.frazione) && !String.isBlank(addressData.civicNumber);
	}

	private static String formatAddressForDescription(AddressInputWrapper addressData) {
		List<String> lines = new List<String>();
		addLabelValueLine(lines, 'Via', addressData.street);
		addLabelValueLine(lines, 'Civico', addressData.civicNumber);
		addLabelValueLine(lines, 'Frazione/Localita', addressData.frazione);
		addLabelValueLine(lines, 'Citta', addressData.city);
		addLabelValueLine(lines, 'Provincia', addressData.province);
		addLabelValueLine(lines, 'CAP', addressData.postalCode);
		addLabelValueLine(lines, 'Nazione', addressData.country);
		return String.join(lines, '\n');
	}

	private static Map<String, Object> buildCreateBPCalloutInput(String normalizedProfilo, User u, AddressInputWrapper residenceAddress, AddressInputWrapper billingAddressData, String cfpiva, Boolean billingDifferent) {
		Map<String, String> profileToCategory = new Map<String, String>{ 'Persona Fisica' => 'Z010', 'Impresa' => 'Z011', 'Condominio' => 'Z006', 'Pubblica Amministrazione' => 'Z001' };

		Map<String, Object> out = new Map<String, Object>();
		out.put('isResidenzaDifferentFatturazione', billingDifferent == true ? 'S' : 'N');
		out.put('newAccResidenzaStreet', residenceAddress.street);
		out.put('newAccresidenzaNcivico', residenceAddress.civicNumber);
		out.put('newAccResidenzaCity', residenceAddress.city);
		out.put('newAccResidenzaPostalCode', residenceAddress.postalCode);
		out.put('newAccresidenzaLocalita', residenceAddress.frazione);
		out.put('newAccResidenzaCountry', residenceAddress.country);
		out.put('newAccResidenzaProvince', residenceAddress.province);

		out.put('newAccFatturazioneStreet', billingAddressData.street);
		out.put('newAccfatturazioneNcivico', billingAddressData.civicNumber);
		out.put('newAccFatturazioneCity', billingAddressData.city);
		out.put('newAccFatturazionePostalCode', billingAddressData.postalCode);
		out.put('newAccfatturazioneLocalita', billingAddressData.frazione);
		out.put('newAccFatturazioneCountry', billingAddressData.country);
		out.put('newAccFatturazioneProvince', billingAddressData.province);
		out.put('newAccFatturazionePresso', '');

		String firstNameForSap = normalizedProfilo == 'Persona Fisica' ? u.FirstName : '';
		String lastNameForSap = normalizedProfilo == 'Persona Fisica' ? u.LastName : '';
		out.put('newAccFirstName', firstNameForSap);
		out.put('newAccLastName', lastNameForSap);
		out.put('newAccSesso', getSessoByProfilo(normalizedProfilo, u.Contact));
		// Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
		// CLM01 solo per Persona Fisica, CLM02 solo per Pubblica Amministrazione; CLM01 come default per gli altri profili
		String ivaInUsoCallout = normalizedProfilo == 'Persona Fisica' ? 'CLM01' : (normalizedProfilo == 'Pubblica Amministrazione' ? 'CLM02' : 'CLM01');
		out.put('newAccIvaInUso', ivaInUsoCallout);
		out.put('otp_newRefEmail', u.Contact.Email);
		out.put('otp_newRefMobilePhone', u.Contact.MobilePhone);
		out.put('newAccPhone', u.Contact.Phone);
		out.put('newAccNumIdIscrizione', '');
		out.put('newAccTipoRegistro', '');
		out.put('newAccCF_PIVA', cfpiva);
		out.put('newAccCategoria', profileToCategory.get(normalizedProfilo));
		// Per Persona Fisica non va inviato il campo Ragione Sociale verso SAP.
		out.put('newAccRagSoc', normalizedProfilo == 'Persona Fisica' ? '' : u.Contact.AQP_Ragione_Sociale__c);
		out.put('newAccLuogoNascita', getLuogoNascitaByProfilo(normalizedProfilo, u.Contact));
		out.put('newAccDataNascita', getDataNascitaByProfilo(normalizedProfilo, u.Contact));
		out.put('newAccProvImpianto', null);
		out.put('newAccIPA_B2B', null);
		out.put('newAccIPA_B2G', null);
		out.put('newAccCIG', null);
		out.put('newAccCUP', null);
		out.put('newAcc_dataDetermina', null);
		out.put('newAcc_numeroDetermina', null);
		out.put('newAccTipoCFPI', normalizedProfilo == 'Persona Fisica' ? 'IT1' : 'IT2');
		return out;
	}

	private static Map<String, Object> buildInsertBPInput(String normalizedProfilo, User u, AddressInputWrapper residenceAddress, AddressInputWrapper billingAddressData, String cfpiva, String bpCode) {
		Map<String, String> profileToRt = new Map<String, String>{ 'Persona Fisica' => 'AQP_Privato', 'Impresa' => 'AQP_Impresa', 'Condominio' => 'AQP_Condominio', 'Pubblica Amministrazione' => 'AQP_PA' };
		Map<String, String> profileToCategory = new Map<String, String>{ 'Persona Fisica' => 'Z010', 'Impresa' => 'Z011', 'Condominio' => 'Z006', 'Pubblica Amministrazione' => 'Z001' };

		Map<String, Object> indirizzoResidenza = new Map<String, Object>{ 'street' => residenceAddress.street, 'city' => residenceAddress.city, 'country' => residenceAddress.country, 'postalCode' => residenceAddress.postalCode, 'province' => residenceAddress.province, 'localita' => residenceAddress.frazione, 'numCivico' => residenceAddress.civicNumber };
		Map<String, Object> indirizzoFatturazione = new Map<String, Object>{ 'street' => billingAddressData.street, 'city' => billingAddressData.city, 'country' => billingAddressData.country, 'postalCode' => billingAddressData.postalCode, 'province' => billingAddressData.province, 'localita' => billingAddressData.frazione, 'numCivico' => billingAddressData.civicNumber };

		Date birthDate = normalizedProfilo == 'Persona Fisica' ? getBirthDateByContact(u.Contact) : null;
		String birthDateString = birthDate != null ? String.valueOf(birthDate) : null;

		Map<String, Object> out = new Map<String, Object>();
		out.put('skipCAForFlow', true);
		out.put('accountRTDevName', profileToRt.get(normalizedProfilo));
		out.put('BPCodeWS', bpCode);
		out.put('AQP_Nome__c', u.FirstName);
		out.put('AQP_Cognome__c', u.LastName);
		out.put('AQP_Codice_Fiscale__c', u.Contact.AQP_Codice_Fiscale__c);
		out.put('AQP_Sesso__c', getSessoByProfilo(normalizedProfilo, u.Contact));
		out.put('AQP_Luogo_di_nascita__c', getLuogoNascitaByProfilo(normalizedProfilo, u.Contact));
		out.put('AQP_Data_di_nascita__c', birthDateString);
		out.put('AQP_Numero_Identificativo_Iscrizione__c', null);
		out.put('AQP_Ragione_Sociale__c', normalizedProfilo == 'Persona Fisica' ? (u.FirstName + ' ' + u.LastName) : u.Contact.AQP_Ragione_Sociale__c);
		out.put('AQP_Codice_Fiscale_P_iva__c', cfpiva);
		out.put('AQP_Partita_IVA__c', u.Contact.AQP_Partita_IVA__c);
		out.put('AQP_Forma_giuridica__c', u.Contact.AQP_Forma_Giuridica__c);
		out.put('AQP_Tipo_Registro__c', null);
		out.put('AQP_Email__c', u.Contact.Email);
		out.put('AQP_Telefono__c', u.Contact.Phone);
		out.put('AQP_Cellulare__c', u.Contact.MobilePhone);
		// Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
		// CLM01 solo per Persona Fisica, CLM02 solo per Pubblica Amministrazione; CLM01 come default per gli altri profili
		String ivaInUsoInsert = normalizedProfilo == 'Persona Fisica' ? 'CLM01' : (normalizedProfilo == 'Pubblica Amministrazione' ? 'CLM02' : 'CLM01');
		out.put('AQP_IVA_in_uso__c', ivaInUsoInsert);
		out.put('AQP_Categoria__c', profileToCategory.get(normalizedProfilo));
		out.put('Indirizzo', indirizzoResidenza);
		out.put('IndirizzoFatturazione', indirizzoFatturazione);
		return out;
	}

	private static String getCodiceInputByProfilo(Contact c, String normalizedProfilo) {
		if (normalizedProfilo == 'Persona Fisica') {
			return c.AQP_Codice_Fiscale__c;
		}
		if (!String.isBlank(c.AQP_Partita_IVA__c)) {
			return c.AQP_Partita_IVA__c;
		}
		return c.AQP_CF_dell_account__c;
	}

	private static Date getBirthDateByContact(Contact c) {
		if (c.AQP_Data_di_nascita__c != null) {
			return c.AQP_Data_di_nascita__c;
		}
		return getBirthDateFromFiscalCode(c.AQP_Codice_Fiscale__c);
	}

	private static String getDataNascitaByProfilo(String normalizedProfilo, Contact c) {
		Date d = normalizedProfilo == 'Persona Fisica' ? getBirthDateByContact(c) : null;
		return d != null ? String.valueOf(d) : null;
	}

	private static String getLuogoNascitaByProfilo(String normalizedProfilo, Contact c) {
		if (normalizedProfilo != 'Persona Fisica') {
			return '';
		}
		if (!String.isBlank(c.AQP_Luogo_di_nascita__c)) {
			return c.AQP_Luogo_di_nascita__c;
		}
		String birthPlaceFromContact = resolveBirthPlaceFromCatastoCode(c);
		if (!String.isBlank(birthPlaceFromContact)) {
			return birthPlaceFromContact;
		}
		FiscalCodeDecodedData decodedFiscalCode = decodeFiscalCodePersonalDataInternal(c.AQP_Codice_Fiscale__c);
		return decodedFiscalCode != null ? AQP_PC_CreaAnagraficaController.toCapitalCase(decodedFiscalCode.birthPlace) : null; 
	}

	private static String getSessoByProfilo(String normalizedProfilo, Contact c) {
		if (normalizedProfilo != 'Persona Fisica') {
			return '';
		}
		if (!String.isBlank(c.AQP_Sesso__c)) {
			return c.AQP_Sesso__c;
		}
		return getGenderFromFiscalCode(c.AQP_Codice_Fiscale__c);
	}

	private static void associateContactToBusinessPartner(Id contactId, Id sourceAccountId, Id businessPartnerId) {
		if (contactId == null || businessPartnerId == null) {
			throw new AuraHandledException('Input non valido: Contact o Business Partner mancanti.');
		}

		AccountContactRelation existingRel = null;
		List<AccountContactRelation> existingRelList = [
			SELECT Id
			FROM AccountContactRelation
			WHERE ContactId = :contactId AND AccountId = :businessPartnerId
			LIMIT 1
		];
		if (!existingRelList.isEmpty()) {
			existingRel = existingRelList[0];
		}

		String qualificaDaCopiare;
		if (sourceAccountId != null) {
			List<AccountContactRelation> sourceRelList = [
				SELECT Id, AQP_As__c
				FROM AccountContactRelation
				WHERE ContactId = :contactId AND AccountId = :sourceAccountId
				LIMIT 1
			];
			if (!sourceRelList.isEmpty()) {
				qualificaDaCopiare = sourceRelList[0].AQP_As__c;
			}
		}

		List<AccountContactRelation> webRelationList = [
			SELECT AccountId, ContactId, Account.RecordType.DeveloperName, Account.AQP_Sesso__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Codice_Fiscale_Numerico__c, Account.AQP_Partita_IVA__c, Account.AQP_Data_di_nascita__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Cognome__c, Account.AQP_Nome__c, Account.AQP_Nazionalita__c
			FROM AccountContactRelation
			WHERE ContactId = :contactId AND Account.RecordType.DeveloperName IN :PROFILO_TO_RT_WEB.values()
			ORDER BY CreatedDate ASC
			LIMIT 1
		];
		AccountContactRelation webRel = webRelationList.isEmpty() ? null : webRelationList[0];
		Id webAccountToDeleteId;
		if (webRel != null && webRel.AccountId != businessPartnerId) {
			webAccountToDeleteId = webRel.AccountId;
		} else if (sourceAccountId != null && sourceAccountId != businessPartnerId) {
			List<Account> sourceAccountList = [
				SELECT Id, RecordType.DeveloperName
				FROM Account
				WHERE Id = :sourceAccountId
				LIMIT 1
			];
			if (!sourceAccountList.isEmpty() && !String.isBlank(sourceAccountList[0].RecordType.DeveloperName) && sourceAccountList[0].RecordType.DeveloperName.toUpperCase().endsWith('_WEB')) {
				webAccountToDeleteId = sourceAccountId;
			}
		}

		if (existingRel == null) {
			AccountContactRelation newRel = new AccountContactRelation();
			newRel.AccountId = businessPartnerId;
			newRel.ContactId = contactId;
			newRel.IsActive = true;
			if (!String.isBlank(qualificaDaCopiare)) {
				newRel.AQP_As__c = qualificaDaCopiare;
			}
			insert newRel;
		}

		if (webRel != null && webRel.AccountId != businessPartnerId) {
			Contact contToUpdate = new Contact(Id = contactId);
			if (webRel.Account.AQP_Codice_Fiscale_Numerico__c != null) {
				contToUpdate.AQP_CF_dell_account__c = webRel.Account.AQP_Codice_Fiscale_Numerico__c;
			} else if (webRel.Account.RecordType.DeveloperName != 'AQP_Persona_Fisica_WEB' && webRel.Account.AQP_Codice_Fiscale__c != null) {
				contToUpdate.AQP_CF_dell_account__c = webRel.Account.AQP_Codice_Fiscale__c;
			}
			if (webRel.Account.AQP_Ragione_Sociale__c != null) {
				contToUpdate.AQP_Ragione_Sociale__c = webRel.Account.AQP_Ragione_Sociale__c;
			}
			if (webRel.Account.AQP_Partita_IVA__c != null) {
				contToUpdate.AQP_Partita_IVA__c = webRel.Account.AQP_Partita_IVA__c;
			}
			if (webRel.Account.AQP_Nome__c != null) {
				contToUpdate.FirstName = webRel.Account.AQP_Nome__c;
			}
			if (webRel.Account.AQP_Cognome__c != null) {
				contToUpdate.LastName = webRel.Account.AQP_Cognome__c;
			}
			if (webRel.Account.AQP_Data_di_nascita__c != null) {
				contToUpdate.AQP_Data_di_nascita__c = webRel.Account.AQP_Data_di_nascita__c;
			}
			if (webRel.Account.AQP_Sesso__c != null) {
				contToUpdate.AQP_Sesso__c = webRel.Account.AQP_Sesso__c;
			}
			if (webRel.Account.AQP_Luogo_di_nascita__c != null) {
				contToUpdate.AQP_Luogo_di_nascita__c = webRel.Account.AQP_Luogo_di_nascita__c;
			}
			if (webRel.Account.AQP_Nazionalita__c != null) {
				contToUpdate.AQP_Nazionalita_account__c = webRel.Account.AQP_Nazionalita__c;
			}
			contToUpdate.AccountId = businessPartnerId;
			update contToUpdate;
		} else {
			update new Contact(Id = contactId, AccountId = businessPartnerId);
		}

		if (webAccountToDeleteId != null) {
			deleteAccountWeb(String.valueOf(webAccountToDeleteId));
		}
	}

	private static Id unfreezeBPAndGetAccountIdAsAdmin(String cfpiva) {
		AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse rawResponse = AQP_SAP_SynchIntegrazioni.getUnfreezeBusinessPartnerRaw(cfpiva);
		if (rawResponse == null || rawResponse.Status_Code != 'OK' || String.isBlank(rawResponse.BUT000_BUSINESS_PARTNER)) {
			throw new AuraHandledException('Errore durante UnfreezeBP.');
		}

		Map<String, Object> params = new Map<String, Object>{ 'cfpiva' => cfpiva, 'payload' => JSON.serialize(rawResponse) };
		Map<String, Object> responseMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call('unfreeze_bp_get_account', params);
		if (responseMap == null) {
			throw new AuraHandledException('Errore durante UnfreezeBP.');
		}

		Object dataObj = responseMap.get('data');
		if (!(dataObj instanceof Map<String, Object>)) {
			throw new AuraHandledException('Errore durante UnfreezeBP.');
		}

		Map<String, Object> dataMap = (Map<String, Object>) dataObj;
		String accountId = (String) dataMap.get('accountId');
		if (String.isBlank(accountId)) {
			throw new AuraHandledException('Unfreeze completato ma BP non trovato su Salesforce.');
		}
		return Id.valueOf(accountId);
	}

	private static String insertBPAndCAAsAdmin(String accountInputJson) {
		Map<String, Object> params = new Map<String, Object>{ 'accountInputJson' => accountInputJson };
		Map<String, Object> responseMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call('insert_bp_and_ca', params);
		if (responseMap == null) {
			throw new AuraHandledException('Errore in creazione BP.');
		}

		Object dataObj = responseMap.get('data');
		if (!(dataObj instanceof Map<String, Object>)) {
			throw new AuraHandledException('Errore in creazione BP.');
		}
		Map<String, Object> dataMap = (Map<String, Object>) dataObj;
		String bpId = (String) dataMap.get('accountId');
		if (String.isBlank(bpId)) {
			throw new AuraHandledException('Errore in creazione BP.');
		}
		return bpId;
	}

	private static void addLabelValueLine(List<String> lines, String label, Object value) {
		if (lines == null || String.isBlank(label)) {
			return;
		}
		String valueString = value == null ? null : String.valueOf(value).trim();
		if (String.isBlank(valueString)) {
			return;
		}
		lines.add(label + ' = ' + valueString);
	}

	private static String normalizeProfiloToItalian(String profilo) {
		if (String.isBlank(profilo)) {
			return null;
		}
		String key = profilo.trim().toLowerCase();
		Map<String, String> aliases = new Map<String, String>{ 'persona fisica' => 'Persona Fisica', 'individual' => 'Persona Fisica', 'private individual' => 'Persona Fisica', 'condominio' => 'Condominio', 'condominium' => 'Condominio', 'impresa' => 'Impresa', 'business' => 'Impresa', 'company' => 'Impresa', 'pubblica amministrazione' => 'Pubblica Amministrazione', 'public administration' => 'Pubblica Amministrazione' };
		return aliases.containsKey(key) ? aliases.get(key) : null;
	}

	private static String getGenderFromFiscalCode(String fiscalCode) {
		if (String.isBlank(fiscalCode) || fiscalCode.length() < 11) {
			return null;
		}
		try {
			Integer day = Integer.valueOf(fiscalCode.substring(9, 11));
			return day > 40 ? 'F' : 'M';
		} catch (Exception e) {
			return null;
		}
	}

	private static Date getBirthDateFromFiscalCode(String fiscalCode) {
		if (String.isBlank(fiscalCode) || fiscalCode.length() < 11) {
			return null;
		}
		try {
			Integer yy = Integer.valueOf(fiscalCode.substring(6, 8));
			String monthCode = fiscalCode.substring(8, 9);
			Integer day = Integer.valueOf(fiscalCode.substring(9, 11));
			if (day > 40) {
				day = day - 40;
			}

			Map<String, Integer> monthMap = new Map<String, Integer>{ 'A' => 1, 'B' => 2, 'C' => 3, 'D' => 4, 'E' => 5, 'H' => 6, 'L' => 7, 'M' => 8, 'P' => 9, 'R' => 10, 'S' => 11, 'T' => 12 };
			Integer mm = monthMap.containsKey(monthCode) ? monthMap.get(monthCode) : null;
			if (mm == null) {
				return null;
			}

			Integer currentYY = Date.today().year() - 2000;
			Integer fullYear = yy > currentYY ? 1900 + yy : 2000 + yy;
			return Date.newInstance(fullYear, mm, day);
		} catch (Exception e) {
			return null;
		}
	}

	private static String resolveBirthPlaceFromCatastoCode(Contact c) {
		String fallback = c != null ? c.AQP_Luogo_di_nascita__c : null;
		if (c == null) {
			return fallback;
		}

		String comuneCode = getContactFieldValue(c, 'AQP_CODICE_COMUNE__c');
		if (String.isBlank(comuneCode)) {
			comuneCode = getContactFieldValue(c, 'AQP_CODICE_COMUNE_CATASTALE__c');
		}
		if (String.isBlank(comuneCode)) {
			return fallback;
		}

		List<AQP_Comune_Catastale__c> comuni = [
			SELECT Id, Name, AQP_COMUNE__c
			FROM AQP_Comune_Catastale__c
			WHERE AQP_CODICE_COMUNE__c = :comuneCode
			LIMIT 1
		];
		if (comuni.isEmpty()) {
			return fallback;
		}
		return String.isBlank(comuni[0].Name) ? comuni[0].AQP_COMUNE__c : comuni[0].Name;
	}

	private static void populateBirthLocationFromFiscalCode(FiscalCodeDecodedData out, String fiscalCode) {
		if (out == null || String.isBlank(fiscalCode) || fiscalCode.length() < 15) {
			return;
		}

		try {
			String comuneCode = fiscalCode.substring(11, 15);
			List<AQP_Comune_Catastale__c> comuni = [
				SELECT Name, AQP_COMUNE__c, AQP_PROVINCIA__c
				FROM AQP_Comune_Catastale__c
				WHERE AQP_CODICE_COMUNE__c = :comuneCode
				LIMIT 1
			];
			if (!comuni.isEmpty()) {
				AQP_Comune_Catastale__c comune = comuni[0];
				out.birthPlace = String.isBlank(comune.Name) ? comune.AQP_COMUNE__c : comune.Name;
				out.birthProvince = comune.AQP_PROVINCIA__c;
			}
		} catch (Exception e) {
			// Se non trovo il comune catastale, mantengo i dati gia decodificati.
		}
	}

	private static String getContactFieldValue(Contact c, String fieldApiName) {
		try {
			if (c == null || String.isBlank(fieldApiName)) {
				return null;
			}
			if (!Schema.SObjectType.Contact.fields.getMap().containsKey(fieldApiName)) {
				return null;
			}
			Object rawValue = c.get(fieldApiName);
			return rawValue == null ? null : String.valueOf(rawValue);
		} catch (Exception e) {
			return null;
		}
	}
}