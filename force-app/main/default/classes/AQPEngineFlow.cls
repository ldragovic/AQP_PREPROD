global without sharing class AQPEngineFlow {
    global class EngineInputs {
        @InvocableVariable(Required=true)
        public String ContextId;
        @InvocableVariable(Required=true)
        public String Azione;
        @InvocableVariable(Required=false)
        public String Fase;
        @InvocableVariable(Required=false)
        public String OrdineOperazione;
        @InvocableVariable(Required=true)
        public String FaseSuccessiva;
        @InvocableVariable(Required=true)
        public String OperazioneSuccessiva;
        @InvocableVariable(Required=true)
        public String Parametri;
        @InvocableVariable(Required=true)
        public String TipoAzione;
    }

    global class AssignmentResult {
        @InvocableVariable
        public Boolean success;

        @InvocableVariable
        public String result;
    }

    @InvocableMethod(Label='AQP_Engine' Description='AQP_Engine')
    public static List<AssignmentResult> runEngine(List<EngineInputs> input) {
        try {
            List<AssignmentResult> assList = new List<AssignmentResult>();
            map<String, Object> mapEngine = new Map<String, Object>();
            EngineInputs i = input[0];
            mapEngine.put('Azione', i.Azione);
            mapEngine.put('FaseSuccessiva', i.FaseSuccessiva);
            mapEngine.put('OperazioneSuccessiva', i.OperazioneSuccessiva);
            mapEngine.put('Parametri', i.Parametri);
            mapEngine.put('TipoAzione', i.TipoAzione);
            mapEngine.put('ContextId', i.ContextId);
            mapEngine.put('Fase', i.Fase);
            mapEngine.put('OrdineOperazione', i.OrdineOperazione);

            // String apexMethod = (String) input[0].get('Azione');
            AQP_ApexEngineCallable orchClass = new AQP_ApexEngineCallable();
            orchClass.call(i.Azione, mapEngine);
            AssignmentResult ass = new AssignmentResult();
            ass.success = true;
            assList.add(ass);
            return assList;
        } catch (Exception e) {
            system.debug('Eccezione: ' + e.getMessage());

            return null;
        }
    }
}