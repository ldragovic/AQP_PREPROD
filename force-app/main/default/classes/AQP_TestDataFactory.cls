/**
 * @description Utility Class for Apex Class Test
 * @author      Raffaele Granato
 * @since       2023-07-14
 */
@isTest
public with sharing class AQP_TestDataFactory {
    /**
     * @description Builder for create Case
     * @author      Raffaele Granato
     */
    public class CaseBuilder {
        private Case record;

        public CaseBuilder() {
            this.record = new Case();
        }

        public CaseBuilder(Id tassonomiaId) {
            this.record = new Case(AQP_Tassonomia__c = tassonomiaId);
        }

        public CaseBuilder(Id accountId, Id recordTypeId, Id tassonomiaId) {
            this.record = new Case(AccountId = accountId, RecordTypeId = recordTypeId, AQP_Tassonomia__c = tassonomiaId);
        }

        public CaseBuilder(Id recordTypeId, Id tassonomiaId) {
            this.record = new Case(RecordTypeId = recordTypeId, AQP_Tassonomia__c = tassonomiaId, AQP_Gruppo_Lavorazione__c = 'Direzione Commerciale');
        }

        public CaseBuilder withAccount(Id accountId) {
            this.record.AccountId = accountId;
            return this;
        }

        public CaseBuilder withMacroCategoria(String macroCategoria) {
            this.record.AQP_Macrocategoria__c = macroCategoria;
            return this;
        }

        public CaseBuilder isMigrato() {
            this.record.AQP_Migrato__c = true;
            return this;
        }

        public CaseBuilder withCategoria(String categoria) {
            this.record.AQP_Categoria__c = categoria;
            return this;
        }

        public CaseBuilder withSottoCategoria(String sottoCategoria) {
            this.record.AQP_Sottocategoria__c = sottoCategoria;
            return this;
        }

        public CaseBuilder withTassonomia(String idTassonomia) {
            this.record.AQP_Tassonomia__c = idTassonomia;
            return this;
        }

        public CaseBuilder withOrigin(String origin) {
            this.record.Origin = origin;
            return this;
        }

        public CaseBuilder withContract(Id idContract) {
            this.record.AQP_Contract__c = idContract;
            return this;
        }

        public CaseBuilder withStatus(String status) {
            this.record.Status = status;
            return this;
        }

        public CaseBuilder withLead(Id idLead) {
            this.record.AQP_Lead__c = idLead;
            return this;
        }

        public CaseBuilder withProcesso(String processo) {
            this.record.AQP_Processo__c = processo;
            return this;
        }

        public CaseBuilder withOwner(Id ownerId) {
            this.record.OwnerId = ownerId;
            return this;
        }

        public CaseBuilder withBillingAccount(Id billingAccountId) {
            this.record.AQP_BillingAccount__c = billingAccountId;
            return this;
        }

        public CaseBuilder withStep(Decimal step) {
            this.record.AQP_Step__c = step;
            return this;
        }

        public CaseBuilder withIsAllowAssignCase(Boolean isAllow) {
            this.record.isAllowAssignCase__c = isAllow;
            return this;
        }

        public CaseBuilder withCheckScadenzaPreventivo(Boolean checkScadenzaPreventivo) {
            this.record.AQP_Check_Scadenza_Preventivo__c = checkScadenzaPreventivo;
            return this;
        }

        public CaseBuilder withDataScadenzaPreventivo(Date dataScadenzaPreventivo) {
            this.record.AQP_Data_Scadenza_Preventivo__c = dataScadenzaPreventivo;
            return this;
        }

        public CaseBuilder withServicePoint(Id idServicePoint) {
            this.record.AQP_Service_Point__c = idServicePoint;
            return this;
        }

        public CaseBuilder withGruppoLavorazione(String gruppoLavorazione) {
            this.record.AQP_Gruppo_Lavorazione__c = gruppoLavorazione;
            return this;
        }

        public CaseBuilder withTicketId(String ticketId) {
            this.record.AQP_TICKET_ID__c = ticketId;
            return this;
        }

        public CaseBuilder withTipoLavorazione(String tipoLavorazione) {
            this.record.AQP_Tipo_Lavorazione__c = tipoLavorazione;
            return this;
        }

        public CaseBuilder withAbitato() {
            this.record.AQP_Abitato__c = new AQP_TestDataFactory.RepartiBuilder().buildAndSave().Id;
            return this;
        }

        public CaseBuilder withAbitato(Id idAbitato) {
            this.record.AQP_Abitato__c = idAbitato;
            return this;
        }

        public CaseBuilder withFase(String fase) {
            this.record.AQP_Fase__c = fase;
            return this;
        }

        public CaseBuilder withOperazione(String ordineOperazione) {
            this.record.AQP_OrdineOperazione__c = ordineOperazione;
            return this;
        }

        public CaseBuilder withPreventivoScaduto(Boolean preventivoScaduto) {
            this.record.AQP_Preventivo_Scaduto__c = preventivoScaduto;
            return this;
        }

        public CaseBuilder withChiusuraSAP(Boolean chiusuraSAP) {
            this.record.AQP_ChiusuraSAP__c = chiusuraSAP;
            return this;
        }

        public CaseBuilder withChiusuraSapAvvenuta(Boolean chiusuraSapAvvenuta) {
            this.record.AQP_ChiusuraSapAvvenuta__c = chiusuraSapAvvenuta;
            return this;
        }

        public CaseBuilder withDataRichiesta(Datetime dataRichiesta) {
            this.record.AQP_Data_richiesta__c = dataRichiesta;
            return this;
        }

        public CaseBuilder withTipologia(String tipologia) {
            this.record.AQP_Tipologia__c = tipologia;
            return this;
        }

        public CaseBuilder withDataScadenzaAET(Date dataScadenza) {
            this.record.AQP_Data_scadenza_AET__c = dataScadenza;
            return this;
        }

        public CaseBuilder withDataScadenzaCIS(Date dataScadenza) {
            this.record.AQP_Data_scadenza_CIS__c = dataScadenza;
            return this;
        }

        public CaseBuilder withEsito(String esito) {
            this.record.Esito__c = esito;
            return this;
        }

        public CaseBuilder withParentCase(String parentId) {
            this.record.ParentId = parentId;
            return this;
        }

        public Case build() {
            return this.record;
        }

        public Case buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Reparti
     * @author      Raffaele Granato
     */
    public class RepartiBuilder {
        private AQP_Reparti__c record;

        public RepartiBuilder() {
            this.record = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'CAIVANO', AQP_Conto_Terzi_Idrico__c = true, AQP_Provincia__c = 'FG');
        }

        public RepartiBuilder(String regione, String comune) {
            this.record = new AQP_Reparti__c(AQP_Regione__c = regione, AQP_Comune__c = comune);
        }

        public AQP_Reparti__c build() {
            return this.record;
        }

        public AQP_Reparti__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Account
     * @author      Raffaele Granato
     */
    public class AccountBuilder {
        private Account record;

        public AccountBuilder() {
            this.record = new Account(Name = 'TestAccount', RecordTypeId = getRecordTypeIdForObject(Account.getSObjectType(), 'Billing'));
        }

        public AccountBuilder withPhone(String phone) {
            this.record.Phone = phone;
            return this;
        }

        public AccountBuilder withContoContrattuale(String contoContrattuale) {
            this.record.AQP_Conto_Contrattuale__c = contoContrattuale;
            return this;
        }

        public AccountBuilder withRecordType(String recordTypeName) {
            this.record.RecordTypeId = getRecordTypeIdForObject(this.record.getSObjectType(), recordTypeName);
            return this;
        }

        public AccountBuilder withBusinessPartner(String bp) {
            this.record.AQP_Business_Partner__c = bp;
            return this;
        }

        public AccountBuilder withName(String name) {
            this.record.Name = name;
            return this;
        }

        public AccountBuilder withParentId(Id parentId) {
            this.record.ParentId = parentId;
            return this;
        }

        public Account build() {
            return this.record;
        }

        public Account buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create VerbaleInstallLettCont
     * @author      Raffaele Granato
     */
    public class VerbaleInstallLettContBuilder {
        private AQP_VerbaleInstallLettCont__c record;

        public VerbaleInstallLettContBuilder() {
            this.record = new AQP_VerbaleInstallLettCont__c(AQP_Data_Lettura__c = Date.today(), AQP_Lettura_Contatore_Variazioni__c = 'Lettura', AQP_Data_Transazione__c = Date.today());
        }

        public VerbaleInstallLettContBuilder(Id idCase) {
            this.record = new AQP_VerbaleInstallLettCont__c(AQP_Case__c = idCase, AQP_Data_Lettura__c = Date.today(), AQP_Lettura_Contatore_Variazioni__c = 'Lettura', AQP_Data_Transazione__c = Date.today(), AQP_Tipo_Contatore__c = 'TipoContatore', AQP_Calibro__c = 'Calibro', AQP_Matricola_Contatore__c = '123', AQP_Data_Inizio_Fornitura__c = Date.today(), AQP_Lettura_Iniziale_Contatore__c = '123');
        }

        public VerbaleInstallLettContBuilder withStatus(String status) {
            this.record.AQP_Status__c = status;
            return this;
        }

        public AQP_VerbaleInstallLettCont__c build() {
            return this.record;
        }

        public AQP_VerbaleInstallLettCont__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Tassonomia
     * @author      Raffaele Granato
     */
    public class TassonomiaBuilder {
        private AQP_Tassonomia__c record;

        public TassonomiaBuilder() {
            this.record = new AQP_Tassonomia__c(Name = 'TassonomiaName');
        }

        public TassonomiaBuilder withName(String name) {
            this.record.Name = name;
            return this;
        }

        public TassonomiaBuilder withAttivo(Boolean attivo) {
            this.record.AQP_Attivo__c = attivo;
            return this;
        }

        public TassonomiaBuilder withSottoclasse(String sottoclasse) {
            this.record.AQP_Categoria__c = sottoclasse;
            return this;
        }

        public TassonomiaBuilder withTipoRichiesta(String tipoRichiesta) {
            this.record.AQP_Macrocategoria__c = tipoRichiesta;
            return this;
        }

        public TassonomiaBuilder withSommarioRichiesta(String sommarioRichiesta) {
            this.record.AQP_Sottocategoria__c = sommarioRichiesta;
            return this;
        }

        public TassonomiaBuilder withProcesso(String processo) {
            this.record.Processo__c = processo;
            return this;
        }

        public TassonomiaBuilder withRecordType(String recordType) {
            this.record.AQP_Record_Type_DeveloperName__c = recordType;
            return this;
        }

        public TassonomiaBuilder withDaDisattivare(Boolean disattivare) {
            this.record.AQP_Flag_Dis__c = disattivare;
            return this;
        }

        public TassonomiaBuilder withVerbale(String verbale) {
            this.record.Verbale__c = verbale;
            return this;
        }

        public TassonomiaBuilder withRecordTypeUlterioriDettagli(String recordTypeUlterioriDettagli) {
            this.record.AQP_Record_Type_Ulteriori_Dettagli__c = recordTypeUlterioriDettagli;
            return this;
        }

        public TassonomiaBuilder withinvioCaseSAP(Boolean invioCaseSAP) {
            this.record.AQP_Invio_Case_SAP__c = invioCaseSAP;
            return this;
        }

        public AQP_Tassonomia__c build() {
            return this.record;
        }

        public AQP_Tassonomia__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Indicatore Arera
     * @author      Raffaele Granato
     */
    public class IndicatoreAreraBuilder {
        private AQP_Indicatore_Arera__c record;

        public IndicatoreAreraBuilder(String name) {
            this.record = new AQP_Indicatore_Arera__c(Name = name);
        }

        public IndicatoreAreraBuilder withName(String name) {
            this.record.Name = name;
            return this;
        }

        public IndicatoreAreraBuilder withBusinessHours(Id idBuisinessHours) {
            this.record.AQP_Business_Hours__c = idBuisinessHours;
            return this;
        }

        public IndicatoreAreraBuilder withDescrizione(String descrizione) {
            this.record.Descrizione__c = descrizione;
            return this;
        }

        public IndicatoreAreraBuilder withDurata(Integer durata) {
            this.record.Durata__c = durata;
            return this;
        }

        public IndicatoreAreraBuilder withTempoNotificaScadenza(Integer scadenza) {
            this.record.Tempo_Notifica_Scadenza__c = scadenza;
            return this;
        }

        public IndicatoreAreraBuilder withUnitaDiTempo(String unitaDiTempo) {
            this.record.Unita_di_tempo__c = unitaDiTempo;
            return this;
        }

        public AQP_Indicatore_Arera__c build() {
            return this.record;
        }

        public AQP_Indicatore_Arera__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Contract
     * @author      Raffaele Granato
     */
    public class ContractBuilder {
        private Contract record;

        public ContractBuilder() {
            this.record = new Contract(AccountId = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave().Id);
        }

        public ContractBuilder(Id accountId) {
            this.record = new Contract(AccountId = accountId);
        }

        public ContractBuilder withAccount(Id accountId) {
            this.record.AccountId = accountId;
            return this;
        }

        public ContractBuilder withNumeroContratto(String numeroContratto) {
            this.record.AQP_Numero_Contratto__c = numeroContratto;
            return this;
        }

        public Contract build() {
            return this.record;
        }

        public Contract buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create User
     * @author      Raffaele Granato
     */
    public class UserBuilder {
        private User record;

        public UserBuilder() {
            this.record = new User(FirstName = 'Pippo', LastName = 'Pluto', Username = 'pippo_pluto@test.com', Alias = 'piplut', CommunityNickname = 'pippo_pluto', Email = 'pippopluto@test.com', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US', LocaleSidKey = 'it_IT', ProfileId = getProfileId('System Administrator'), TimeZoneSidKey = 'America/Los_Angeles', AQP_Utente__c = 'pippopluto@test.com', ManagerId = UserInfo.getUserId(), IsActive = true);
        }

        public UserBuilder withUserRole(String userRoleName) {
            this.record.UserRoleId = getUserRoleId(userRoleName);
            return this;
        }

        public UserBuilder withEmail(String email) {
            this.record.Email = email;
            return this;
        }

        public UserBuilder withProfile(String profileName) {
            this.record.ProfileId = getProfileId(profileName);
            return this;
        }

        public UserBuilder withContact(Contact con) {
            this.record.ContactId = con.Id;
            return this;
        }

        public UserBuilder withLastName(String lastName) {
            this.record.LastName = lastName;
            return this;
        }

        public UserBuilder withUsername(String username) {
            this.record.Username = username;
            return this;
        }

        public User build() {
            return this.record;
        }

        public User buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Vlocity Document Template
     * @author      Raffaele Granato
     */
    public class VlocityDocumentTemplate {
        private vlocity_cmt__DocumentTemplate__c record;

        public VlocityDocumentTemplate() {
            this.record = new vlocity_cmt__DocumentTemplate__c(Name = 'Test Template');
        }

        public VlocityDocumentTemplate(String nameTemplate) {
            this.record = new vlocity_cmt__DocumentTemplate__c(Name = nameTemplate);
        }

        public VlocityDocumentTemplate withName(String nameTemplate) {
            this.record.Name = nameTemplate;
            return this;
        }

        public vlocity_cmt__DocumentTemplate__c build() {
            return this.record;
        }

        public vlocity_cmt__DocumentTemplate__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_DettagliDocumentGeneration__c
     * @author      Raffaele Granato
     */
    public class DettagliDocumentGenerationBuilder {
        private AQP_DettagliDocumentGeneration__c record;

        public DettagliDocumentGenerationBuilder() {
            this.record = new AQP_DettagliDocumentGeneration__c();
        }

        public DettagliDocumentGenerationBuilder withReferenceObject(Id idObject) {
            this.record.Reference_Object__c = idObject;
            return this;
        }

        public DettagliDocumentGenerationBuilder withContentId(Id idContent) {
            this.record.ContentId__c = idContent;
            return this;
        }

        public DettagliDocumentGenerationBuilder withTemplateId(Id idTemplate) {
            this.record.TemplateId__c = idTemplate;
            return this;
        }

        public DettagliDocumentGenerationBuilder withTitle(String title) {
            this.record.Title__c = title;
            return this;
        }

        public DettagliDocumentGenerationBuilder withContextId(Id idContext) {
            this.record.ContextId__c = idContext;
            return this;
        }

        public AQP_DettagliDocumentGeneration__c build() {
            return this.record;
        }

        public AQP_DettagliDocumentGeneration__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Allegati_Lettera__c
     * @author      Raffaele Granato
     */
    public class AllegatiLetteraBuilder {
        private AQP_Allegati_Lettera__c record;

        public AllegatiLetteraBuilder() {
            this.record = new AQP_Allegati_Lettera__c(AQP_Approvazione_Lettera__c = new AQP_TestDataFactory.ApprovazioneLetteraBuilder().buildAndSave().Id);
        }

        public AllegatiLetteraBuilder(Id idApprovazioneLettera) {
            this.record = new AQP_Allegati_Lettera__c(AQP_Approvazione_Lettera__c = idApprovazioneLettera);
        }

        public AllegatiLetteraBuilder withContentId(String contentId) {
            this.record.AQP_ContentId__c = contentId;
            return this;
        }

        public AllegatiLetteraBuilder withIdContentVersion(Id idContentVersion) {
            this.record.AQP_idContentVersion__c = idContentVersion;
            return this;
        }

        public AQP_Allegati_Lettera__c build() {
            return this.record;
        }

        public AQP_Allegati_Lettera__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Approvazione_Lettera__c
     * @author      Raffaele Granato
     */
    public class ApprovazioneLetteraBuilder {
        private AQP_ApprovazioneLettera__c record;

        public ApprovazioneLetteraBuilder() {
            this.record = new AQP_ApprovazioneLettera__c();
        }

        public ApprovazioneLetteraBuilder(Id idCase) {
            this.record = new AQP_ApprovazioneLettera__c(AQP_Case__c = idCase);
        }

        public ApprovazioneLetteraBuilder withCase(Id idCase) {
            this.record.AQP_Case__c = idCase;
            return this;
        }

        public ApprovazioneLetteraBuilder withStatoRichiesta(String statoRichiesta) {
            this.record.AQP_Stato_Richiesta__c = statoRichiesta;
            return this;
        }

        public ApprovazioneLetteraBuilder withApprovatoreAlternativo(Id approvatoreAlternativo) {
            this.record.AQP_Approvatore_Alternativo__c = approvatoreAlternativo;
            return this;
        }

        public ApprovazioneLetteraBuilder withApprovatore(Id approvatore) {
            this.record.AQP_Approvatore__c = approvatore;
            return this;
        }

        public ApprovazioneLetteraBuilder withModalitaInvioAllegati(String modalitaInvioAllegati) {
            this.record.AQP_Modalita_Invio_Allegati__c = modalitaInvioAllegati;
            return this;
        }

        public AQP_ApprovazioneLettera__c build() {
            return this.record;
        }

        public AQP_ApprovazioneLettera__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Comunicazioni__c
     * @author      Raffaele Granato
     */
    public class ComunicazioniBuilder {
        private AQP_Comunicazioni__c record;

        public ComunicazioniBuilder() {
            this.record = new AQP_Comunicazioni__c();
        }

        public ComunicazioniBuilder(Id idCase) {
            this.record = new AQP_Comunicazioni__c(AQP_Case__c = idCase);
        }

        public ComunicazioniBuilder withCase(Id idCase) {
            this.record.AQP_Case__c = idCase;
            return this;
        }

        public ComunicazioniBuilder withStato(String stato) {
            this.record.AQP_Stato__c = stato;
            return this;
        }

        public AQP_Comunicazioni__c build() {
            return this.record;
        }

        public AQP_Comunicazioni__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create ContentVersion
     * @author      Raffaele Granato
     */
    public class ContentVersionBuilder {
        private ContentVersion record;

        public ContentVersionBuilder() {
            this.record = new ContentVersion(Title = 'Test', VersionData = Blob.valueOf('test'), PathOnClient = '/test.csv');
        }

        public ContentVersionBuilder withTitle(String title) {
            this.record.Title = title;
            return this;
        }

        public ContentVersionBuilder withVersionData(String versionData) {
            this.record.VersionData = Blob.valueOf(versionData);
            return this;
        }

        public ContentVersionBuilder withVersionData(Blob versionData) {
            this.record.VersionData = versionData;
            return this;
        }

        public ContentVersionBuilder withPathOnClient(String pathOnClient) {
            this.record.PathOnClient = pathOnClient;
            return this;
        }

        public ContentVersionBuilder withDescription(String description) {
            this.record.Description = description;
            return this;
        }

        // public ContentVersionBuilder withContentId(String contentId) {
        //     this.record.ContentId__c = contentId;
        //     return this;
        // }

        public ContentVersion build() {
            return this.record;
        }

        public ContentVersion buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Lead
     * @author      Raffaele Granato
     */
    public class LeadBuilder {
        private Lead record;

        public LeadBuilder() {
            this.record = new Lead(FirstName = 'Test', LastName = 'Test', AQP_IsDummy__c = true, Company = 'Test', AQP_isActiveBasketLead__c = true);
        }

        public LeadBuilder withFirstName(String firstName) {
            this.record.FirstName = firstName;
            return this;
        }

        public LeadBuilder withLastName(String lastName) {
            this.record.LastName = lastName;
            return this;
        }

        public LeadBuilder withIsDummy(Boolean isDummy) {
            this.record.AQP_IsDummy__c = isDummy;
            return this;
        }

        public LeadBuilder withIsActiveBasketLead(Boolean isActiveBasketLead) {
            this.record.AQP_isActiveBasketLead__c = isActiveBasketLead;
            return this;
        }

        public LeadBuilder withCompany(String company) {
            this.record.Company = company;
            return this;
        }

        public LeadBuilder withCodiceFiscale(String codiceFiscale) {
            this.record.AQP_Codice_Fiscale__c = codiceFiscale;
            return this;
        }

        public Lead build() {
            return this.record;
        }

        public Lead buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Motivo_Attesa__c
     * @author      Raffaele Granato
     */
    public class MotivoAttesaBuilder {
        private AQP_Motivo_Attesa__c record;

        public MotivoAttesaBuilder(Id idTassonomia, String stato, String causale, String responsabilita) {
            this.record = new AQP_Motivo_Attesa__c(AQP_Tassonomia__c = idTassonomia, AQP_Stato__c = stato, AQP_Causale__c = causale, AQP_Responsabilit__c = responsabilita);
        }

        public AQP_Motivo_Attesa__c build() {
            return this.record;
        }

        public AQP_Motivo_Attesa__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Integrazioni__c
     * @author      Raffaele Granato
     */
    public class IntegrazioniBuilder {
        private AQP_Integrazioni__c record;

        public IntegrazioniBuilder(String name, String path, String timeout, String method, String clientId, String clientSecret) {
            this.record = new AQP_Integrazioni__c(Name = name, AQP_Path__c = path, AQP_Timeout__c = timeout, AQP_Method__c = method, AQP_Client_Id__c = clientId, AQP_Client_Secret__c = clientSecret);
        }

        public AQP_Integrazioni__c build() {
            return this.record;
        }

        public AQP_Integrazioni__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Causale_d_attesa__c
     * @author      Raffaele Granato
     */
    public class CausaleDiAttesaBuilder {
        private AQP_Causale_d_attesa__c record;

        public CausaleDiAttesaBuilder(Id idMotivoAttesa, Id idCase) {
            this.record = new AQP_Causale_d_attesa__c(AQP_Motivo_Attesa__c = idMotivoAttesa, AQP_Case__c = idCase);
        }

        public AQP_Causale_d_attesa__c build() {
            return this.record;
        }

        public AQP_Causale_d_attesa__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create Fattura__c
     * @author      Raffaele Granato
     */
    public class FatturaBuilder {
        private Fattura__c record;

        public FatturaBuilder(Id idCase) {
            this.record = new Fattura__c(Case__c = idCase);
        }

        public FatturaBuilder withNumeroFattura(String numeroFattura) {
            this.record.AQP_Numero_Fattura__c = numeroFattura;
            return this;
        }

        public Fattura__c build() {
            return this.record;
        }

        public Fattura__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Verifica_Incassi__c
     * @author      Raffaele Granato
     */
    public class VerificaIncassiBuilder {
        private AQP_Verifica_Incassi__c record;

        public VerificaIncassiBuilder(Id idCase) {
            this.record = new AQP_Verifica_Incassi__c(AQP_CaseId__c = idCase);
        }

        public VerificaIncassiBuilder withVerificaIncasso(String verificaIncasso) {
            this.record.AQP_Verifica_Incasso__c = verificaIncasso;
            return this;
        }

        public VerificaIncassiBuilder withDataPagamento(Date dataPagamento) {
            this.record.AQP_Data_Pagamento__c = dataPagamento;
            return this;
        }

        public VerificaIncassiBuilder withCanalePagamento(String canalePagamento) {
            this.record.AQP_Canale_Pagamento__c = canalePagamento;
            return this;
        }

        public VerificaIncassiBuilder withImportoPagato(Decimal importoPagato) {
            this.record.AQP_Importo_Pagato__c = importoPagato;
            return this;
        }

        public VerificaIncassiBuilder withNumeroMAV(String numeroMAV) {
            this.record.AQP_Numero_MAV__c = numeroMAV;
            return this;
        }

        public VerificaIncassiBuilder withTipologiaPagamento(String tipologiaPagamento) {
            this.record.AQP_Tipologia_Pagamento__c = tipologiaPagamento;
            return this;
        }

        public VerificaIncassiBuilder withSportello(String sportello) {
            this.record.AQP_Sportello__c = sportello;
            return this;
        }

        public VerificaIncassiBuilder withConfigMenuCanalePagamenti() {
            this.record.AQP_Config_Menu_Canale_Pagamenti__c = new ConfigMenuCanalePagamentiBuilder().buildAndSave().Id;
            return this;
        }

        public VerificaIncassiBuilder withConfigMenuCanalePagamenti(Id idConfigMenuCanalePagamenti) {
            this.record.AQP_Config_Menu_Canale_Pagamenti__c = idConfigMenuCanalePagamenti;
            return this;
        }

        public VerificaIncassiBuilder withSezione(Decimal sezione) {
            this.record.AQP_Sezione__c = String.valueOf(sezione);
            return this;
        }

        public AQP_Verifica_Incassi__c build() {
            return this.record;
        }

        public AQP_Verifica_Incassi__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Config_Menu_Canale_Pagamenti__c
     * @author      Raffaele Granato
     */
    public class ConfigMenuCanalePagamentiBuilder {
        private AQP_Config_Menu_Canale_Pagamenti__c record;

        public ConfigMenuCanalePagamentiBuilder() {
            this.record = new AQP_Config_Menu_Canale_Pagamenti__c();
        }

        public AQP_Config_Menu_Canale_Pagamenti__c build() {
            return this.record;
        }

        public AQP_Config_Menu_Canale_Pagamenti__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Checklist_Item__c
     * @author      Raffaele Granato
     */
    public class ChecklistItemBuilder {
        private AQP_Checklist_Item__c record;

        public ChecklistItemBuilder(Id idCase) {
            this.record = new AQP_Checklist_Item__c(AQP_Case__c = idCase);
        }

        public ChecklistItemBuilder withAcquisito(Boolean isAcquisito) {
            this.record.AQP_Acquisito__c = isAcquisito;
            return this;
        }

        public ChecklistItemBuilder withNomeDocumento(String nomeDocumento) {
            this.record.AQP_Nome_Documento__c = nomeDocumento;
            return this;
        }

        public AQP_Checklist_Item__c build() {
            return this.record;
        }

        public AQP_Checklist_Item__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Ulteriori_Dettagli__c
     * @author      Raffaele Granato
     */
    public class UlterioriDettagliBuilder {
        private AQP_Ulteriori_Dettagli__c record;

        public UlterioriDettagliBuilder(Id idCase) {
            this.record = new AQP_Ulteriori_Dettagli__c(AQP_Case__c = idCase);
        }

        public AQP_Ulteriori_Dettagli__c build() {
            return this.record;
        }

        public AQP_Ulteriori_Dettagli__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Codici_Ateco__c
     * @author      Raffaele Granato
     */
    public class StradarioBuilder {
        private AQP_Stradario__c record;

        public StradarioBuilder(String houseNumL, String houseNumH, String street, String comune) {
            this.record = new AQP_Stradario__c(AQP_HOUSENUM_L__c = houseNumL, AQP_HOUSENUM_H__c = houseNumH, AQP_STREET__c = street, AQP_CITY_PART__c = comune, AQP_CITYP_PART__c = comune);
        }

        public AQP_Stradario__c build() {
            return this.record;
        }

        public AQP_Stradario__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_Codici_Ateco__c
     * @author      Raffaele Granato
     */
    public class CodiciAtecoBuilder {
        private AQP_Codici_Ateco__c record;

        public CodiciAtecoBuilder() {
            this.record = new AQP_Codici_Ateco__c();
        }

        public AQP_Codici_Ateco__c build() {
            return this.record;
        }

        public AQP_Codici_Ateco__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    /**
     * @description Builder for create AQP_authKeysAQPTech__c
     * @author      Raffaele Granato
     */
    public class AuthKeysAQPTechBuilder {
        private AQP_authKeysAQPTech__c record;

        public AuthKeysAQPTechBuilder(String name, String clientId, String clientSecret) {
            this.record = new AQP_authKeysAQPTech__c(Name = name, client_id__c = clientId, client_secret__c = clientSecret);
        }

        public AQP_authKeysAQPTech__c build() {
            return this.record;
        }

        public AQP_authKeysAQPTech__c buildAndSave() {
            insert this.record;
            return this.record;
        }
    }

    public static void createDummyLeadCapacity(String name, Integer capacity) {
        insert (new AQP_DummyLeadCapacity__c(Name = name, AQP_Capacity__c = capacity));
    }

    public static Id getRecordTypeIdForObject(SObjectType sObjectType, String recordTypeName) {
        Map<String, Schema.Recordtypeinfo> recordTypeInfoName = sObjectType.getDescribe().getRecordTypeInfosByName();
        Map<String, Schema.Recordtypeinfo> recordTypeInfoDeveloperName = sObjectType.getDescribe().getRecordTypeInfosByDeveloperName();
        if (!recordTypeInfoName.containsKey(recordTypeName) && !recordTypeInfoDeveloperName.containsKey(recordTypeName)) {
            return null;
        }
        return recordTypeInfoName.containsKey(recordTypeName) ? recordTypeInfoName.get(recordTypeName).getRecordTypeId() : recordTypeInfoDeveloperName.get(recordTypeName).getRecordTypeId();
    }

    public static Id getBusinessHours(String name) {
        List<BusinessHours> businessHours = [SELECT Id FROM BusinessHours WHERE Name = :name];
        return businessHours.isEmpty() ? null : businessHours.get(0).Id;
    }

    public static Id getProfileId(String profileName) {
        List<Profile> profiles = [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];
        return profiles.isEmpty() ? null : profiles.get(0).Id;
    }

    public static Id getUserRoleId(String userRoleName) {
        List<UserRole> userRoles = [SELECT Id FROM UserRole WHERE Name = :userRoleName LIMIT 1];
        return userRoles.isEmpty() ? null : userRoles.get(0).Id;
    }
}