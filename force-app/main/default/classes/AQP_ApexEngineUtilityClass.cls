global with sharing class AQP_ApexEngineUtilityClass implements vlocity_cmt.VlocityOpenInterface {
    public class sceltaAzioneBlockWr {
        public String azioneScelta;
    }
    global Boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        Boolean b = true;
        System.debug('invokeMethod methodName: ' + methodName);
        System.debug('invokeMethod input: ' + JSON.serializePretty(input));
        System.debug('invokeMethod outMap: ' + outMap);
        System.debug('invokeMethod options: ' + JSON.serializePretty(options));
        if (methodName.equalsIgnoreCase('updateTaskStatusComplete')) {
            updateTaskStatusComplete(input, outMap, options);
        }else if (methodName.equalsIgnoreCase('getNextOperationAction')){
            getNextOperationAction(input, outMap, options);
        } 
        return b;
    }

    public void updateTaskStatusComplete(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        try{     
            List<Object> relatedTaskList = (List<Object>) input.get('relatedTask');
            if (!relatedTaskList.isEmpty()) {
                Map<String, Object> relatedTask = (Map<String, Object>) relatedTaskList[0]; 
                String taskId = (String) relatedTask.get('Id');
                Task t = new Task();
                t.Id = taskId;
                t.Status = 'Completed';
                update t;
                outMap.put('TaskUpdated', true);
                System.debug('Related: ' + relatedTask);
            } else {
                outMap.put('TaskUpdated', false);
            }
        }catch(Exception e){
            String err = e.getMessage();
            if(err.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                List<String> tempErr = err.split('FIELD_CUSTOM_VALIDATION_EXCEPTION');                
                err = tempErr[1];
                List<String> tempErr2  = err.split('You can look'); 
                err = tempErr2[0];
            }
            System.debug(e.getMessage());                
            outMap.put('errorTaskComplete', err);
            outMap.put('TaskUpdated', false);
        }
    }
    public void getNextOperationAction(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        Map<String, String> outputMap = new Map<String, String>();
        String operazioneSuccessiva = (String) input.get('OperazioneSuccessiva'); // INPUT 1:   operazione successiva es.#3#4
        String faseSuccessiva = (String) input.get('FaseSuccessiva'); // INPUT 2 fase successiva es. #3#3
        System.debug('faseSuccessivaList--pre: ' + faseSuccessiva);
        String actionListString = (String) input.get('Parametri'); //INPUT 3: Parametri es. AssegnaCoda#ChiudiCase
        String indicatoreArera = (String) input.get('IndicatoreArera'); //INPUT 4 : MILESTONE TO START
        map<String, Object> sceltaAzioneMap = (map<String, Object>) input.get('Scelta Azione');
        Object objMap = sceltaAzioneMap.get('azioneScelta-Block');
        String objStringSceltaAzione = JSON.serialize(objMap);
        sceltaAzioneBlockWr sceltaAcWr = new sceltaAzioneBlockWr();
        sceltaAcWr = (sceltaAzioneBlockWr) JSON.deserialize(objStringSceltaAzione, sceltaAzioneBlockWr.class);
        List<String> parametriList = actionListString.split('#');
        System.debug('Parametriiiiiiii 97: ' + parametriList);
        List<String> operazioneSuccessivaList = operazioneSuccessiva.split('#');
        System.debug('operazioneSuccessiva 97: ' + operazioneSuccessivaList);
        List<String> faseSuccessivaList = faseSuccessiva.split('#');
        System.debug('faseSuccessivaList--post: ' + faseSuccessiva);
        map<String, String> operazioneSuccessivaMap = new Map<String, String>();
        map<String, String> faseSuccessivaMap = new Map<String, String>();
        if(operazioneSuccessivaList.size() == parametriList.size() && operazioneSuccessivaList.size() ==parametriList.size()){
            for (integer i = 0; i < parametriList.size(); i++) {
                operazioneSuccessivaMap.put(parametriList[i], operazioneSuccessivaList[i]);
                faseSuccessivaMap.put(parametriList[i], faseSuccessivaList[i]);
            }
            outputMap.put('operazioneSuccessivaCalcolata', operazioneSuccessivaMap.get(sceltaAcWr.azioneScelta));
            outputMap.put('faseSuccessivaCalcolata', faseSuccessivaMap.get(sceltaAcWr.azioneScelta));
        }else{
            // ritorna un codice di errore
            outputMap.put('ERRORE!-operazioneSuccessivaCalcolata', 'Errore operazione successiva calcolata!');
            // aggiungere log di errore
        }

        outMap.put('NextOperation', outputMap);

    }
}