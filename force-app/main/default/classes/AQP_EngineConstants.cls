/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe contenente le costanti utilizzate dal motore
 *    *Data: 21/06/2024
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_EngineConstants {
    public static final String AZIONE = 'Azione';
    public static final String FASE_SUCCESSIVA = 'FaseSuccessiva';
    public static final String OPERAZIONE_SUCCESSIVA = 'OperazioneSuccessiva';
    public static final String PARAMETRI = 'Parametri';
    public static final String TIPO_AZIONE = 'TipoAzione';
    public static final String CONTEXT_ID = 'ContextId';
    public static final String FASE = 'Fase';
    public static final String ORDINE_OPERAZIONE = 'OrdineOperazione';
    public static final String MESSAGGIO = 'Messaggio';
    public static final String STATO_SOBJECT = 'StatoSobject';
    public static final String STATO = 'Stato';
    public static final String MOTIVO_ATTESA = 'MotivoAttesa';
    public static final String ARGUMENTS = 'arguments';
    public static final String CASE_ID = 'caseId';

    //TIPO AZIONI
    public static final String AZIONE_AUTOMATICA = 'Automatico';
    public static final String AZIONE_MANUALE = 'Manuale';

    //OPERAZIONI
    public static final String OPERAZIONE_NON_DEFINITA = 'Operazione non definita';
    public static final String TIPO_AZIONE_NON_DEFINITA = 'Tipo Azione non definita';
    public static final String OPERAZIONE_ESEGUITA_CORRETTAMENTE = 'Operazione eseguita correttamente';
    public static final String OPERAZIONE_NON_ESEGUITA = 'Operazione non eseguita';
    public static final String OPERAZIONE_PARAMETRI_NON_CORRETTI = 'Numero Parametri non corretto';
    public static final String RITORNO_OPERAZIONE = 'ritorno';
    public static final String AZIONE_CONDIZIONE = 'Condizione';

    //LISTA VALIDAZIONI
    public static final String VALIDAZIONE_CHIUSURA_CASE = 'chiusuraCase';

    //STATI CASE
    public static final STRING ABPM_CASE_STATO_CHIUSO = 'Chiuso';

    //INTEGRATION PROCEDURE NAMES
    public static final STRING ABPM_INTEGRATION_PROCEDURE_ENGINEIPMATRIX = 'AQP_Test_Engine';

    //CONFIG E RECORD OMNI MAP KEY
    public static final STRING ABPM_OMNI_OBJECT_ID_KEY = 'objectId';
    public static final STRING ABPM_OMNI_CONTEXT_ID_KEY = 'ContextId';
    public static final STRING ABPM_OMNI_RECORD_INFO_KEY = 'RecordInfo';
    public static final STRING ABPM_OMNI_RECORD_KEY = 'record';
}