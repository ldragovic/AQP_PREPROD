public without sharing class AQP_MyProfileController {
	@AuraEnabled
	public static Contact getUserContactData() {
		try {
			Id userId = UserInfo.getUserId();
			System.debug('userId: ' + userId);

			User u = [SELECT ContactId FROM User WHERE Id = :userId LIMIT 1];
			if (u.ContactId == null) {
				// Nessun contact associato
				return null;
			}

			Contact c = [
				SELECT Id, FirstName, LastName, Phone, Email, AQP_PEC__c, AQP_Numero_Dipendenti__c, AQP_Ragione_Sociale__c, AQP_Codice_Fiscale__c, AQP_CF_dell_account__c, AQP_Partita_IVA__c, AQP_Iscr_Registro_Imprese__c, AQP_Numero_REA__c, AQP_Data_Visura__c, AQP_Forma_Giuridica__c, AQP_Camera_Commercio__c, AQP_Nazionalita__c, AQP_Nazionalita_account__c, Account.AQP_Ragione_Sociale__c, Account.RecordType.DeveloperName, AQP_Consenso_Privacy_1__c, AQP_Consenso_Privacy_2__c, AQP_Consenso_Privacy_3__c, AQP_PC_TipoIdentita__c, AQP_PC_NumeroIdentita__c, AQP_PC_DataRilascioId__c, AQP_PC_DataScadenzaId__c, AQP_PC_AutoritaRilascianteId__c
				FROM Contact
				WHERE Id = :u.ContactId
				LIMIT 1
			];
			System.debug('retrieved contact: ' + c);

			return c;
		} catch (AuraHandledException aex) {
			throw aex;
		} catch (Exception ex) {
			System.debug('Errore in AQP_MyProfileController.getUserContactData: ' + ex);
			throw new AuraHandledException('Errore durante il recupero dei dati del profilo: ' + ex.getMessage());
		}
	}

	@AuraEnabled
	public static Contact updateUserContactData(Map<String, Object> data) {
		try {
			String firstName = data.containsKey('FirstName') ? (String) data.get('FirstName') : '';
			String lastName = data.containsKey('LastName') ? (String) data.get('LastName') : '';
			String phone = (data.containsKey('Phone') && data.get('Phone') != null) ? (String) data.get('Phone') : '';
			String ragioneSociale = data.containsKey('ragioneSociale') ? (String) data.get('ragioneSociale') : '';
			String pec = data.containsKey('pec') ? (String) data.get('pec') : '';
			//String numeroDipendenti = data.containsKey('numeroDipendenti') ? (String)data.get('numeroDipendenti') : '';
			String numeroDipendenti = data.containsKey('numeroDipendenti') && data.get('numeroDipendenti') != null ? String.valueOf(data.get('numeroDipendenti')) : '';

			Id userId = UserInfo.getUserId();
			User u = [SELECT Id, FirstName, LastName, ContactId FROM User WHERE Id = :userId LIMIT 1];

			if (u.ContactId == null) {
				throw new AuraHandledException('Nessun contatto associato a questo utente.');
			}

			Contact c = [
				SELECT Id, FirstName, LastName, Phone, AccountId, AQP_PEC__c, AQP_Numero_Dipendenti__c, AQP_Ragione_Sociale__c, AQP_Codice_Fiscale__c, AQP_CF_dell_account__c, AQP_Partita_IVA__c, AQP_Iscr_Registro_Imprese__c, AQP_Numero_REA__c, AQP_Data_Visura__c, AQP_Forma_Giuridica__c, AQP_Camera_Commercio__c, AQP_Nazionalita__c, AQP_Nazionalita_account__c, Account.AQP_Ragione_Sociale__c, Account.RecordType.DeveloperName
				FROM Contact
				WHERE Id = :u.ContactId
				LIMIT 1
			];

			String esito = 'OK';
			if (String.isNotBlank(c.AQP_Codice_Fiscale__c) && String.isNotBlank(firstName) && String.isNotBlank(lastName)) {
				esito = AQP_Codice_Fiscale_check.CheckFiscalCode(c.AQP_Codice_Fiscale__c, firstName, lastName);
			}

			if (esito != 'OK') {
				throw new AuraHandledException('Il nome e il cognome inseriti non risultano coerenti con il codice fiscale presente a sistema.');
			}

			Account acc = [
				SELECT Id, AQP_Ragione_Sociale__c, RecordType.DeveloperName
				FROM Account
				WHERE Id = :c.AccountId
				LIMIT 1
			];

			List<SObject> objToUpdate = new List<SObject>();
			Boolean isToUpdate = false;
			Boolean shouldUpdateUserName = String.isNotBlank(firstName) && String.isNotBlank(lastName) && (u.FirstName != firstName || u.LastName != lastName);

			if (shouldUpdateUserName) {
				updateUserNameAsAdmin(u.Id, firstName, lastName);
			}

			if (String.isNotBlank(firstName)) {
				c.FirstName = firstName;
				isToUpdate = true;
			}
			if (String.isNotBlank(lastName)) {
				c.LastName = lastName;
				isToUpdate = true;
			}
			if (String.isNotBlank(phone)) {
				c.Phone = phone;
				isToUpdate = true;
			}
			//if (acc.RecordType.DeveloperName == 'AQP_Impresa_WEB') {

			if (c.AQP_PEC__c != pec) {
				c.AQP_PEC__c = pec;
				isToUpdate = true;
			}

			String numeroDipString = c.AQP_Numero_Dipendenti__c != null ? String.valueOf(c.AQP_Numero_Dipendenti__c) : '';
			if (numeroDipString != numeroDipendenti) {
				c.AQP_Numero_Dipendenti__c = String.isNotBlank(numeroDipendenti) ? Integer.valueOf(numeroDipendenti) : null;
				isToUpdate = true;
			}
			//}

			if (isToUpdate) {
				objToUpdate.add(c);
			}

			if (String.isNotBlank(ragioneSociale)) {
				if (acc.RecordType.DeveloperName == 'AQP_Impresa_WEB' || acc.RecordType.DeveloperName == 'AQP_PA_WEB') {
					acc.AQP_Ragione_Sociale__c = ragioneSociale;
					objToUpdate.add(acc);
				}
				c.AQP_Ragione_Sociale__c = ragioneSociale;
				isToUpdate = true;
			}

			if (objToUpdate.size() > 0) {
				update objToUpdate;
			}

			// Ricarico il Contact aggiornato (con Account)
			Contact updatedContact = [
				SELECT Id, FirstName, LastName, Phone, AQP_PEC__c, AQP_Numero_Dipendenti__c, AQP_Ragione_Sociale__c, AQP_Codice_Fiscale__c, AQP_CF_dell_account__c, AQP_Partita_IVA__c, AQP_Iscr_Registro_Imprese__c, AQP_Numero_REA__c, AQP_Data_Visura__c, AQP_Forma_Giuridica__c, AQP_Camera_Commercio__c, AQP_Nazionalita__c, AQP_Nazionalita_account__c, Account.AQP_Ragione_Sociale__c, Account.RecordType.DeveloperName
				FROM Contact
				WHERE Id = :c.Id
				LIMIT 1
			];

			return updatedContact;
		} catch (AuraHandledException aex) {
			throw aex;
		} catch (Exception ex) {
			System.debug('Errore in updateUserContactData: ' + ex.getMessage());
			throw new AuraHandledException('Errore durante l\'aggiornamento dei dati: ' + ex.getMessage());
		}
	}

	@TestVisible
	private static void updateUserNameAsAdmin(Id userId, String firstName, String lastName) {
		Map<String, Object> parMap = new Map<String, Object>{
			'userId' => userId,
			'firstName' => firstName,
			'lastName' => lastName
		};
		Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call('update_user_admin', parMap);
		Boolean callSuccess = true;
		if (returnMap != null && returnMap.containsKey('success')) {
			callSuccess = 'true'.equalsIgnoreCase(String.valueOf(returnMap.get('success')));
		}
		if (returnMap == null || !callSuccess) {
			throw new AuraHandledException('Errore durante l\'aggiornamento dei dati utente.');
		}

		Map<String, Object> dataReturn = returnMap.get('data') instanceof Map<String, Object> ? (Map<String, Object>) returnMap.get('data') : null;
		Boolean operationSuccess = true;
		if (dataReturn != null && dataReturn.containsKey('operationSuccess')) {
			operationSuccess = 'true'.equalsIgnoreCase(String.valueOf(dataReturn.get('operationSuccess')));
		}
		if (!operationSuccess) {
			String errorMessage = dataReturn != null && dataReturn.containsKey('errorMessage') ? (String) dataReturn.get('errorMessage') : 'Errore durante l\'aggiornamento dei dati utente.';
			throw new AuraHandledException(errorMessage);
		}
	}

	@AuraEnabled
	public static void updateEmailData(Map<String, Object> data) {
		try {
			String email = data.containsKey('Email') ? (String) data.get('Email') : '';

			if (String.isNotBlank(email)) {
				Id userId = UserInfo.getUserId();
				User u = [SELECT Id, Email, FirstName, LastName, ContactId FROM User WHERE Id = :userId LIMIT 1];

				if (u.ContactId == null) {
					throw new AuraHandledException('Nessun contatto associato a questo utente.');
				}
				/*
                Contact c = [
                    SELECT Id, FirstName, LastName, Phone, AccountId, Email,
                        Account.AQP_Ragione_Sociale__c
                    FROM Contact
                    WHERE Id = :u.ContactId
                    LIMIT 1
                ];
                
                
                Account acc = [
                    SELECT Id, AQP_Ragione_Sociale__c, AQP_Email__c
                    FROM Account
                    WHERE Id = :c.AccountId
                    LIMIT 1
                ];
                 */

				List<User> existingUsers = [SELECT Id FROM User WHERE Profile.Name = 'AQP Portale Cliente Profile' AND isActive = TRUE AND Email = :email LIMIT 1];

				if (!existingUsers.isEmpty()) {
					throw new AuraHandledException(Label.AQP_PC_Email_Already_Used);
				}
				Map<String, Object> parMap = new Map<String, Object>();
				parMap.put('userId', u.Id);
				parMap.put('userEmail', email);
				Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call('update_user_email', parMap);
				Boolean callSuccess = true;
				if (returnMap != null && returnMap.containsKey('success')) {
					callSuccess = 'true'.equalsIgnoreCase(String.valueOf(returnMap.get('success')));
				}
				if (returnMap == null || !callSuccess) {
					throw new AuraHandledException(Label.AQP_PC_Email_Update_Admin_Service_Error);
				}

				Map<String, Object> dataReturn = returnMap.get('data') instanceof Map<String, Object> ? (Map<String, Object>) returnMap.get('data') : null;
				Boolean operationSuccess = true;
				if (dataReturn != null && dataReturn.containsKey('operationSuccess')) {
					operationSuccess = 'true'.equalsIgnoreCase(String.valueOf(dataReturn.get('operationSuccess')));
				}
				if (!operationSuccess) {
					String errorMessage = dataReturn != null && dataReturn.containsKey('errorMessage') ? (String) dataReturn.get('errorMessage') : Label.AQP_PC_Email_Update_Generic_Error;
					throw new AuraHandledException(errorMessage);
				}

				//eventualmente inserisco log di success

				// Aggiorno User/Contact in transazione separata
				//System.enqueueJob(new AQP_UpdateUserJob(u.Id, email));
				//System.enqueueJob(new AQP_UpdateContactJob(c.Id, email));
			} else {
				throw new AuraHandledException('Email non presente.');
			}
		} catch (AuraHandledException aex) {
			throw aex;
		} catch (Exception ex) {
			System.debug('Errore in updateUserContactData: ' + ex.getMessage() + ' -- Stack Trace : ' + ex.getStackTraceString());
			//AQP_ErrorLogUtility.createErrorLog('AQP_MyProfileController', 'updateEmailData', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
			String exMsg = ex.getMessage();
			if (exMsg != null && (exMsg.contains('DUPLICATE_USERNAME') || exMsg.contains('Nome utente duplicato'))) {
				throw new AuraHandledException(Label.AQP_PC_Email_Already_Used);
			}
			throw new AuraHandledException('Errore durante l\'aggiornamento dei dati: ' + exMsg);
		}
	}

	@AuraEnabled
	public static Contact updateContactAccountData(Map<String, Object> data) {
		try {
			String email = data.containsKey('Email') ? (String) data.get('Email') : '';
			//String contactId = data.containsKey('contactId') ? (String)data.get('contactId') : '';

			Id userId = UserInfo.getUserId();
			User u = [SELECT Id, Email, FirstName, LastName, ContactId FROM User WHERE Id = :userId LIMIT 1];

			if (u.ContactId == null) {
				throw new AuraHandledException('Nessun contatto associato a questo utente.');
			}

			Contact c = [SELECT Id, Email, AccountId FROM Contact WHERE Id = :u.contactId LIMIT 1];

			if (email.equalsIgnoreCase(c.Email)) {
				throw new AuraHandledException('Email già impostata per questo profilo, nessun cambiamento apportato.');
			}

			List<User> existingUsers = [SELECT Id FROM User WHERE Profile.Name = 'AQP Portale Cliente Profile' AND isActive = TRUE AND Email = :email LIMIT 1];

			if (!existingUsers.isEmpty()) {
				throw new AuraHandledException(Label.AQP_PC_Email_Already_Used);
			}

			List<Account> acc = [SELECT Id, AQP_Ragione_Sociale__c, AQP_Email__c FROM Account WHERE Id = :c.AccountId AND RecordType.DeveloperName IN ('AQP_Persona_Fisica_WEB', 'AQP_Impresa_WEB', 'AQP_Condominio_WEB', 'AQP_PA_WEB') LIMIT 1];
			if (acc.size() > 0) {
				acc[0].AQP_Email__c = email;
				update acc[0];
			}

			c.Email = email;
			update c;
			//update acc;

			// Ricarico il Contact aggiornato (con Account)
			Contact updatedContact = [
				SELECT Id, FirstName, LastName, Phone, Email, Account.AQP_Ragione_Sociale__c, AQP_Ragione_Sociale__c
				FROM Contact
				WHERE Id = :c.Id
				LIMIT 1
			];

			return updatedContact;
		} catch (AuraHandledException aex) {
			throw aex;
		} catch (Exception ex) {
			System.debug('Errore in updateContactAccountData: ' + ex.getMessage());
			throw new AuraHandledException('Errore durante l\'aggiornamento dei dati: ' + ex.getMessage());
		}
	}

	@AuraEnabled
	public static void rollbackContactAccountEmail(Map<String, Object> dataRollback) {
		String emailMemo = dataRollback.containsKey('emailMemo') ? (String) dataRollback.get('emailMemo') : '';
		try {
			Id userId = UserInfo.getUserId();
			User u = [SELECT Id, ContactId FROM User WHERE Id = :userId LIMIT 1];

			if (u.ContactId == null) {
				throw new AuraHandledException('Nessun contatto associato a questo utente.');
			}

			Contact c = [SELECT Id, AccountId FROM Contact WHERE Id = :u.ContactId LIMIT 1];
			Account acc = [SELECT Id FROM Account WHERE Id = :c.AccountId LIMIT 1];

			c.Email = emailMemo;
			acc.AQP_Email__c = emailMemo;

			update c;
			update acc;
		} catch (AuraHandledException aex) {
			throw aex;
		} catch (Exception ex) {
			System.debug('Errore in rollbackContactAccountEmail: ' + ex.getMessage());
			throw new AuraHandledException('Errore durante il rollback: ' + ex.getMessage());
		}
	}

	@AuraEnabled
	public static void updatePw(Map<String, Object> pwData) {
		System.debug('In updatePw - cambio password');
		try {
			String oldPassword = (String) pwData.get('oldPassword');
			String newPassword = (String) pwData.get('newPassword');
			String confNewPassword = (String) pwData.get('confNewPassword');

			if (String.isBlank(oldPassword) || String.isBlank(newPassword)) {
				throw new AuraHandledException('Password vecchia o nuova mancanti.');
			}

			Site.changePassword(newPassword, confNewPassword, oldPassword);

			System.debug('Password aggiornata correttamente per utente: ' + UserInfo.getUserId());
		} catch (Exception e) {
			System.debug('Errore durante la modifica della password: ' + e.getMessage() + ' - Line: ' + e.getLineNumber());
			throw new AuraHandledException('Errore durante la modifica della password: ' + e.getMessage());
		}
	}

	@AuraEnabled
	public static void privacySave(Map<String, Object> privacyData) {
		try {
			Id userId = UserInfo.getUserId();
			User u = [SELECT Id, Email, FirstName, LastName, ContactId FROM User WHERE Id = :userId LIMIT 1];

			if (u.ContactId == null) {
				throw new AuraHandledException('Nessun contatto associato a questo utente.');
			}

			Contact c = new Contact();
			c.Id = u.ContactId;

			if (privacyData.containsKey('consenso1'))
				c.AQP_Consenso_Privacy_1__c = (Boolean) privacyData.get('consenso1');
			if (privacyData.containsKey('consenso2'))
				c.AQP_Consenso_Privacy_2__c = (Boolean) privacyData.get('consenso2');
			if (privacyData.containsKey('consenso3'))
				c.AQP_Consenso_Privacy_3__c = (Boolean) privacyData.get('consenso3');

			update c;

			//eventualmente inserisco log di success
		} catch (AuraHandledException aex) {
			throw aex;
		} catch (Exception ex) {
			System.debug('Errore in updateUserContactData: ' + ex.getMessage());
			//AQP_ErrorLogUtility.createErrorLog('AQP_MyProfileController', 'updateEmailData', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
			throw new AuraHandledException('Errore durante l\'aggiornamento dei dati: ' + ex.getMessage());
		}
	}

	@AuraEnabled(cacheable=false)
	public static Map<String, Object> getDocumentContactData() {
		Map<String, Object> result = new Map<String, Object>();
		try {
			/*
            User u = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (u.ContactId == null) throw new AuraHandledException('Nessun contatto associato.');
             */
			Id userId = UserInfo.getUserId();
			System.debug('userId: ' + userId);

			User u = [SELECT ContactId FROM User WHERE Id = :userId LIMIT 1];
			if (u.ContactId == null) {
				// Nessun contact associato
				return null;
			}

			Contact c = [
				SELECT Id, AQP_PC_TipoIdentita__c, AQP_PC_NumeroIdentita__c, AQP_PC_DataRilascioId__c, AQP_PC_DataScadenzaId__c, AQP_PC_AutoritaRilascianteId__c
				FROM Contact
				WHERE Id = :u.ContactId
				LIMIT 1
			];

			result.put('contactId', c.Id);
			result.put('tipoDoc', c.AQP_PC_TipoIdentita__c);
			result.put('numeroDoc', c.AQP_PC_NumeroIdentita__c);
			result.put('rilascioDoc', c.AQP_PC_DataRilascioId__c != null ? String.valueOf(c.AQP_PC_DataRilascioId__c) : '');
			result.put('scadenzaDoc', c.AQP_PC_DataScadenzaId__c != null ? String.valueOf(c.AQP_PC_DataScadenzaId__c) : '');
			result.put('rilascianteDoc', c.AQP_PC_AutoritaRilascianteId__c);

			// Recupera eventuale file associato
			List<ContentDocumentLink> docLinks = [
				SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.FileExtension, ContentDocument.LatestPublishedVersionId
				FROM ContentDocumentLink
				WHERE LinkedEntityId = :c.Id AND ContentDocument.Title LIKE '1-3%' AND ContentDocument.FileExtension IN ('pdf', 'docx', 'jpg', 'jpeg', 'png')
				LIMIT 1
			];

			if (!docLinks.isEmpty()) {
				ContentDocumentLink link = docLinks[0];
				String versionId = link.ContentDocument.LatestPublishedVersionId;
				String baseUrl = URL.getOrgDomainUrl().toExternalForm();
				String fileUrl = baseUrl + '/sfc/servlet.shepherd/version/download/' + versionId;

				//result.put('fileName', link.ContentDocument.Title + '.' + link.ContentDocument.FileExtension);
				result.put('fileName', link.ContentDocument.Title);
				result.put('fileDownloadUrl', fileUrl);
				result.put('documentId', link.ContentDocumentId);
			}
			return result;
		} catch (Exception ex) {
			throw new AuraHandledException('Errore in getDocumentContactData: ' + ex.getMessage());
		}
	}

	@AuraEnabled
	public static Map<String, Object> updateDocumentData(Map<String, Object> data) {
		try {
			Id userId = UserInfo.getUserId();
			User u = [SELECT Id, Email, FirstName, LastName, ContactId FROM User WHERE Id = :userId LIMIT 1];

			if (u.ContactId == null) {
				throw new AuraHandledException('Nessun contatto associato a questo utente.');
			}

			String tipoDoc = data.containsKey('tipoDoc') ? (String) data.get('tipoDoc') : '';
			String numeroDoc = data.containsKey('numeroDoc') ? (String) data.get('numeroDoc') : '';
			String rilascioDoc = data.containsKey('rilascioDoc') ? (String) data.get('rilascioDoc') : '';
			String scadenzaDoc = data.containsKey('scadenzaDoc') ? (String) data.get('scadenzaDoc') : '';
			String rilascianteDoc = data.containsKey('rilascianteDoc') ? (String) data.get('rilascianteDoc') : '';

			Contact c = new Contact();
			c.Id = u.ContactId;
			if (String.isNotBlank(tipoDoc))
				c.AQP_PC_TipoIdentita__c = tipoDoc;
			if (String.isNotBlank(numeroDoc))
				c.AQP_PC_NumeroIdentita__c = numeroDoc;
			if (String.isNotBlank(rilascioDoc))
				c.AQP_PC_DataRilascioId__c = Date.valueOf(rilascioDoc);
			if (String.isNotBlank(scadenzaDoc))
				c.AQP_PC_DataScadenzaId__c = Date.valueOf(scadenzaDoc);
			if (String.isNotBlank(rilascianteDoc))
				c.AQP_PC_AutoritaRilascianteId__c = rilascianteDoc;

			update c;

			//if (data.containsKey('fileId') && String.isNotBlank((String)data.get('fileId'))) {
			//Id newFileId = (String)data.get('fileId');

			if (data.containsKey('fileBase64') && String.isNotBlank((String) data.get('fileBase64'))) {
				String fileName = (String) data.get('fileName');
				String fileBody = (String) data.get('fileBase64');

				System.debug('fileName: ' + fileName);
				System.debug('fileBody: ' + fileBody);

				// Elimino eventuali documenti identita legacy sia dal Contact sia dallo User.
				List<ContentDocument> docsToDelete = new List<ContentDocument>();
				Set<Id> docsToDeleteIds = new Set<Id>();
				List<ContentDocumentLink> existingLinks = new List<ContentDocumentLink>();
				if (u.ContactId != null) {
					existingLinks.addAll([
						SELECT Id, ContentDocumentId
						FROM ContentDocumentLink
						WHERE LinkedEntityId = :u.ContactId
						AND ContentDocument.Title LIKE '1-3%'
						AND ContentDocument.FileExtension IN ('pdf', 'docx', 'jpg', 'jpeg', 'png')
					]);
				}
				existingLinks.addAll([
					SELECT Id, ContentDocumentId
					FROM ContentDocumentLink
					WHERE LinkedEntityId = :u.Id
					AND ContentDocument.Title LIKE '1-3%'
					AND ContentDocument.FileExtension IN ('pdf', 'docx', 'jpg', 'jpeg', 'png')
				]);
				for (ContentDocumentLink ctl : existingLinks) {
					if (docsToDeleteIds.add(ctl.ContentDocumentId)) {
						ContentDocument ct = new ContentDocument();
						ct.Id = ctl.ContentDocumentId;
						docsToDelete.add(ct);
					}
				}

				//delete existingLinks;
				if (!docsToDelete.isEmpty())
					delete docsToDelete;

				/*
                    ContentDocumentLink newLink = new ContentDocumentLink(
                        ContentDocumentId = newFileId,
                    LinkedEntityId = u.ContactId,
                    ShareType = 'V',
                    Visibility = 'AllUsers'
                        );
                    insert newLink;
                     */

				// Creo nuovo file
				ContentVersion cv = new ContentVersion(Title = fileName, PathOnClient = fileName, VersionData = EncodingUtil.base64Decode(fileBody));
				insert cv;

				Id cdId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

				insert new ContentDocumentLink(ContentDocumentId = cdId, LinkedEntityId = u.ContactId, ShareType = 'V', Visibility = 'AllUsers');
			}

			return getDocumentContactData();

			//eventualmente inserisco log di success
		} catch (AuraHandledException aex) {
			throw aex;
		} catch (Exception ex) {
			System.debug('Errore in updateDocumentData: ' + ex.getMessage());
			System.debug('Exception in updateDocumentData: ' + ex);
			//AQP_ErrorLogUtility.createErrorLog('AQP_MyProfileController', 'updateEmailData', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
			if (ex.getMessage() != null && ex.getMessage().contains('FILE_EXTENSION_NOT_ALLOWED')) {
				throw new AuraHandledException('È possibile caricare solo questi tipi di file: pdf, docx, jpg, jpeg, png, doc, mp4.');
			}
			throw new AuraHandledException('Errore durante l\'aggiornamento dei dati: ' + ex.getMessage());
		}
	}

	@AuraEnabled(cacheable=true)
	public static List<String> getTipoDocPicklistValues() {
		List<String> values = new List<String>();
		try {
			Schema.DescribeFieldResult fieldResult = Contact.AQP_PC_TipoIdentita__c.getDescribe();
			for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
				values.add(entry.getLabel());
			}
			return values;
		} catch (Exception e) {
			throw new AuraHandledException('Errore recupero valori picklist: ' + e.getMessage());
		}
	}

	@AuraEnabled
	public static void userDeactivation() {
		try {
			Id userId = UserInfo.getUserId();
			User u = [SELECT Id, IsActive, ContactId, Contact.AccountId, Email FROM User WHERE Id = :userId AND Profile.Name = 'AQP Portale Cliente Profile' LIMIT 1];

			if (u.ContactId == null) {
				throw new AuraHandledException('Nessun contatto associato a questo utente.');
			}

			if (!u.IsActive) {
				throw new AuraHandledException('L\'utente risulta già disattivo.');
			}

			String token = generateRandomToken(64);
			Date deactivationDate = Date.today();
			Date reactivationExpiration = Date.today().addDays(15);

			List<String> contractsToDeactivate = new List<String>();
			Map<Id, Account> billingAccountsToUpdate = new Map<Id, Account>();
			collectBollettaMailAndFortiConsumiUpdates(u, contractsToDeactivate, billingAccountsToUpdate);

			String reactivateLink = buildReactivationLink(token);

			//al momento uso send email - da capire se richiamare un flow generico a cui passare il body per tutte le comunicazioni via mail/SMS
			sendDeactivationEmail(u.Id, u.Email, reactivateLink, u.ContactId);
			deactivateUserAsAdmin(u.Id, token, deactivationDate, reactivationExpiration);

			if (!contractsToDeactivate.isEmpty()) {
				AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMailBatch(contractsToDeactivate);
				if (!AQP_PC_BollettaMail_Controller.isResponseOk(resp)) {
					throw new AuraHandledException('KO funzionale disattivazione BollettaMail per user ' + u.Id);
				}
			}

			if (!billingAccountsToUpdate.isEmpty()) {
				update billingAccountsToUpdate.values();
			}
		} catch (Exception ex) {
			System.debug('Errore in userDeactivation: ' + ex.getMessage());
			throw new AuraHandledException('Errore durante la disattivazione utente: ' + ex.getMessage());
		}
	}

	// Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID74
	public static void collectBollettaMailAndFortiConsumiUpdates(User u, List<String> contractsToDeactivate, Map<Id, Account> billingAccountsToUpdate) {
		if (u == null || u.ContactId == null || u.Contact.AccountId == null) {
			return;
		}

		List<Contract> relatedContracts = [
			SELECT Id, AccountId, AQP_CustomerAccount__c, Account.AQP_Stato_BollettaMail__c, Account.AQP_Stato_Alert_Forti_Consumi__c
			FROM Contract
			WHERE AQP_CustomerAccount__c = :u.Contact.AccountId
		];

		for (Contract c : relatedContracts) {
			if (c.Account != null) {
				if (c.Account.AQP_Stato_BollettaMail__c == 'Attivo') {
					contractsToDeactivate.add(c.Id);
				}
				if (c.Account.AQP_Stato_Alert_Forti_Consumi__c == 'Attivo' && c.AccountId != null && !billingAccountsToUpdate.containsKey(c.AccountId)) {
					billingAccountsToUpdate.put(
						c.AccountId,
						new Account(
							Id = c.AccountId,
							AQP_Canale_Alert_Forti_Consumi__c = null,
							AQP_Cellulare_Alert_Forti_Consumi__c = null,
							AQP_Email_Alert_Forti_Consumi__c = null,
							AQP_Stato_Alert_Forti_Consumi__c = 'Disattivo'
						)
					);
				}
			}
		}
	}

	@AuraEnabled
	public static void userReactivation(String token) {
		try {
			Date today = Date.today();

			User u = [
				SELECT Id, Email, ContactId, IsActive, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c, AQP_PC_DeactivationDate__c
				FROM User
				WHERE AQP_PC_ReactivationToken__c = :token
				LIMIT 1
			];

			if (u == null) {
				throw new AuraHandledException('Token non valido.');
			}

			if (u.AQP_PC_ReactivationExpiration__c == null || u.AQP_PC_ReactivationExpiration__c < today) {
				throw new AuraHandledException('Il link di riattivazione è scaduto. Effettua una nuova registrazione.');
			}

			/*EmailTemplate template = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'AQP_ReactivationUserConfirmation' LIMIT 1];
                
                Map<String, Object> params = new Map<String, Object>{
                    'emailTemplateId' => template.Id,
                    'recipientEmail' => u.Email,
                    'recordId' => u.Id,
                    'subject' => null,
                    'bodyText' => null
                };
                Flow.Interview.AQP_PC_SendEmail flowRun = new Flow.Interview.AQP_PC_SendEmail(params);
                flowRun.start();*/

			AQP_PC_ProcessiController.Comunicazione comunicazione = AQP_PC_ProcessiController.mergeFieldEmailTemplate('AQP_ReactivationUserConfirmation', null, u.ContactId);
			Map<String, Object> parMap = new Map<String, Object>();
			parMap.put('isAlert', false);
			parMap.put('recordId', u.Id);
			parMap.put('subject', comunicazione.subject);
			parMap.put('bodyEmail', comunicazione.body);
			parMap.put('emailApi', 'Email');
			AQP_PC_AdminOperationsClient.call('send_email', parMap);
			reactivateUserAsAdmin(u.Id);
		} catch (Exception ex) {
			System.debug('Errore in userReactivation: ' + ex.getMessage());
			throw new AuraHandledException('Errore durante la riattivazione: ' + ex.getMessage());
		}
	}

	@AuraEnabled(cacheable=true)
	public static Boolean validateReactivationToken(String token) {
		try {
			if (String.isBlank(token)) {
				return false;
			}

			Date today = Date.today();

			User u = [SELECT Id FROM User WHERE AQP_PC_ReactivationToken__c = :token AND AQP_PC_ReactivationExpiration__c >= :today LIMIT 1];

			return (u != null);
		} catch (Exception e) {
			return false;
		}
	}

	public static AQP_PC_UserDeactivationToken__c getValidToken(String token) {
		//devo implementare gestione eccezioni
		AQP_PC_UserDeactivationToken__c rec = [SELECT Id, AQP_PC_User__c, AQP_PC_ExpirationDate__c FROM AQP_PC_UserDeactivationToken__c WHERE Name = :token LIMIT 1];

		if (rec.AQP_PC_ExpirationDate__c < System.now()) {
			throw new AuraHandledException('Token non valido o scaduto.');
		}
		return rec;
	}

	@TestVisible
	private static String generateRandomToken(Integer len) {
		if (len == null || len <= 0)
			return '';
		String hex = '';
		while (hex.length() < len) {
			Blob b = Crypto.generateAesKey(256);
			hex += EncodingUtil.convertToHex(b);
		}
		return hex.substring(0, len);
	}

	@TestVisible
	private static String buildReactivationLink(String token) {
		String safeToken = EncodingUtil.urlEncode(String.valueOf(token), 'UTF-8');
		String baseUrl = getCommunityBaseUrl();
		return baseUrl + '/reactivateuserpage?token=' + safeToken;
	}

	@TestVisible
	private static String getCommunityBaseUrl() {
		String networkId = Network.getNetworkId();
		if (!String.isBlank(networkId)) {
			String loginUrl = Network.getLoginUrl(networkId);
			if (!String.isBlank(loginUrl)) {
				return extractUrlOrigin(loginUrl);
			}
		}

		try {
			Url currentReq = URL.getCurrentRequestUrl();
			if (currentReq != null) {
				return extractUrlOrigin(currentReq.toExternalForm());
			}
		} catch (Exception ex) {
		}

		String baseUrl = Site.getDomain();
		if (String.isBlank(baseUrl)) {
			baseUrl = URL.getOrgDomainUrl().toExternalForm();
		}
		return extractUrlOrigin(baseUrl);
	}

	@TestVisible
	private static String extractUrlOrigin(String rawUrl) {
		String url = String.valueOf(rawUrl).trim();
		if (!url.toLowerCase().startsWith('http://') && !url.toLowerCase().startsWith('https://')) {
			url = 'https://' + url;
		}
		Integer schemeSep = url.indexOf('://');
		Integer hostStart = schemeSep > -1 ? schemeSep + 3 : 0;
		Integer hostEnd = url.indexOf('/', hostStart);
		String origin = hostEnd > -1 ? url.substring(0, hostEnd) : url;
		return origin.replaceAll('/+$', '');
	}

	@TestVisible
	private static void reactivateUserAsAdmin(Id userId) {
		Map<String, Object> parMap = new Map<String, Object>{ 'userId' => userId };
		Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call('reactivate_user_admin', parMap);
		Boolean callSuccess = true;
		if (returnMap != null && returnMap.containsKey('success')) {
			callSuccess = 'true'.equalsIgnoreCase(String.valueOf(returnMap.get('success')));
		}
		if (returnMap == null || !callSuccess) {
			throw new AuraHandledException('Errore durante la riattivazione del profilo.');
		}

		Map<String, Object> dataReturn = returnMap.get('data') instanceof Map<String, Object> ? (Map<String, Object>) returnMap.get('data') : null;
		Boolean operationSuccess = true;
		if (dataReturn != null && dataReturn.containsKey('operationSuccess')) {
			operationSuccess = 'true'.equalsIgnoreCase(String.valueOf(dataReturn.get('operationSuccess')));
		}
		if (!operationSuccess) {
			String errorMessage = dataReturn != null && dataReturn.containsKey('errorMessage') ? (String) dataReturn.get('errorMessage') : 'Errore durante la riattivazione del profilo.';
			throw new AuraHandledException(errorMessage);
		}
	}

	@TestVisible
	private static void deactivateUserAsAdmin(Id userId, String token, Date deactivationDate, Date reactivationExpiration) {
		Map<String, Object> parMap = new Map<String, Object>{
			'userId' => userId,
			'token' => token,
			'deactivationDate' => String.valueOf(deactivationDate),
			'reactivationExpiration' => String.valueOf(reactivationExpiration)
		};
		Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call('deactivate_user_admin', parMap);
		Boolean callSuccess = true;
		if (returnMap != null && returnMap.containsKey('success')) {
			callSuccess = 'true'.equalsIgnoreCase(String.valueOf(returnMap.get('success')));
		}
		if (returnMap == null || !callSuccess) {
			throw new AuraHandledException('Errore durante la disattivazione del profilo.');
		}

		Map<String, Object> dataReturn = returnMap.get('data') instanceof Map<String, Object> ? (Map<String, Object>) returnMap.get('data') : null;
		Boolean operationSuccess = true;
		if (dataReturn != null && dataReturn.containsKey('operationSuccess')) {
			operationSuccess = 'true'.equalsIgnoreCase(String.valueOf(dataReturn.get('operationSuccess')));
		}
		if (!operationSuccess) {
			String errorMessage = dataReturn != null && dataReturn.containsKey('errorMessage') ? (String) dataReturn.get('errorMessage') : 'Errore durante la disattivazione del profilo.';
			throw new AuraHandledException(errorMessage);
		}
	}

	public static void sendDeactivationEmail(String userId, String userEmail, String reactivateLink, string contactId) {
		try {
			AQP_PC_ProcessiController.valueReplMap.put('{{%%ReactivationLink%%}}', reactivateLink);
			AQP_PC_ProcessiController.Comunicazione comunicazione = AQP_PC_ProcessiController.mergeFieldEmailTemplate('AQP_DeactivationEmail', null, contactId);
			Map<String, Object> parMap = new Map<String, Object>();
			parMap.put('isAlert', false);
			parMap.put('recordId', userId);
			parMap.put('subject', comunicazione.subject);
			parMap.put('bodyEmail', comunicazione.body);
			parMap.put('emailApi', 'Email');
			AQP_PC_AdminOperationsClient.call('send_email', parMap);
		} catch (Exception e) {
			System.debug('Errore nell\'invio email di disattivazione: ' + e.getMessage());
			throw new AuraHandledException('Errore durante l\'invio email di disattivazione: ' + e.getMessage());
		}
		/*
            try {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(new String[] { userEmail });
                mail.setSubject('Conferma disattivazione profilo');
                mail.setPlainTextBody(
                    'Ciao, hai richiesto la disattivazione del tuo account.' +
                    '\nHai 15 giorni di tempo per riattivarlo, cliccando sul link seguente:' +
                    '\n' + reactivateLink +
                    '\nTrascorsi i 15 giorni, l\'Account verrà eliminato definitivamente.' +
                    '\nL\'eliminazione definitiva comprenderà: ' +
                    '\n- Eliminazione di tutte le pratiche in stato di Bozza (non ancora completate).' +
                    '\n- Eliminazione dei documenti caricati nel portale (escludendo quelli archiviati in ARCO ed associati ai case).' +
                    '\n- Disattivazione del servizio Bollett@Mail.' +
                    '\n- Disattivazione del servizio Alert Forti Consumi.' +
                    '\n\nGrazie per aver utilizzato il servizio.'
                    );
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            } catch (Exception e) {
                System.debug('Errore nell\'invio email di disattivazione: ' + e.getMessage());
            }
             */
	}
}