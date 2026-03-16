global class AQP_ApexEngineFunctions implements Callable {
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>) args.get('input');
        Map<String, Object> output = (Map<String, Object>) args.get('output');
        Map<String, Object> options = (Map<String, Object>) args.get('options');
        //        System.debug('call');
        return invokeMethod(action, input, output, options);
    }

    global Boolean invokeMethod(String methodName, Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options) {
        //        System.debug('invokeMethod: ' + inputs);

        if (methodName == 'split') {
            List<Object> arguments = (List<Object>) inputs.get('arguments');
            output.put('result', split(arguments));
        } else if (methodName == 'sceltaMultipla') {
            System.debug('prima di sceltamultipla');
            List<Object> arguments = (List<Object>) inputs.get('arguments');
            //System.debug('scelta ' +scelta);
            output.put('result', sceltaMultipla(arguments));
        } else if (methodName == 'splitToList') {
            System.debug('prima di splitToList');
            List<Object> arguments = (List<Object>) inputs.get('arguments');
            //System.debug('scelta ' +scelta);
            output.put('result', splitToList((String) arguments[0]));
        } else if (methodName == 'sceltaFase') {
            //            System.debug('sceltaFase inizio ');
            List<Object> arguments = (List<Object>) inputs.get('arguments');
            //            System.debug('arguments: ' + arguments);
            Map<String, Object> listaInput = (Map<String, Object>) arguments[0];

            String scelta = (String) listaInput.get('azioneSceltaValue');
            String listaValori = (String) listaInput.get('listaScelta');
            String listaFasi = (String) listaInput.get('listaFase');
            String listaOperazioni = (String) listaInput.get('listaOperazione');

            //            System.debug('inputs: ' + inputs);
            //            System.debug('scelta: ' + scelta);
            //            System.debug('listaValori: ' + listaValori);
            //            System.debug('listaFasi: ' + listaFasi);
            //            System.debug('listaOperazioni: ' + listaOperazioni);

            output.put('result', sceltaFase(scelta, listaValori, listaFasi, listaOperazioni));

            //            System.debug('sceltaFase fine ');
        } else if (methodName == 'sceltaOperazione') {
            //            System.debug('sceltaOperazione inizio ');
            List<Object> arguments = (List<Object>) inputs.get('arguments');
            //            System.debug('arguments: ' + arguments);
            Map<String, Object> listaInput = (Map<String, Object>) arguments[0];

            String scelta = (String) listaInput.get('azioneSceltaValue');
            String listaValori = (String) listaInput.get('listaScelta');
            String listaFasi = (String) listaInput.get('listaFase');
            String listaOperazioni = (String) listaInput.get('listaOperazione');

            //            System.debug('inputs: ' + inputs);
            //            System.debug('scelta: ' + scelta);
            //            System.debug('listaValori: ' + listaValori);
            //            System.debug('listaFasi: ' + listaFasi);
            //            System.debug('listaOperazioni: ' + listaOperazioni);

            output.put('result', sceltaOperazione(scelta, listaValori, listaFasi, listaOperazioni));
            //            System.debug('sceltaOperazione fine ');
        } else if (methodName == 'listToString') {
            List<Object> arguments = (List<Object>) inputs.get('arguments');
            output.put('result', listToString(arguments));
        } else if (methodName == 'cleanMotivo') {
            List<Object> arguments = (List<Object>) inputs.get('arguments');
            output.put('result', cleanMotivo(inputs,output,options));
        }
        return true;
    }

    List<String> split(List<Object> arguments) {
        System.debug('split - arguments: ' + arguments);
        List<String> result = new List<String>();
        String toSplit = (String) arguments[0]; //"Mr John Doe"
        String splitter = (String) arguments[1];
        List<String> splitList = tosplit.split(splitter);
        return splitList;
    }

    String cleanMotivo(Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options) {
        String motivo;
        List<Object> opMatrixList = (List<Object>) inputs.get('OperationMatrixResponse');
        if (opMatrixList != null && !opMatrixList.isEmpty()) {
            Map<String,Object> firstOpMatrix = (Map<String,Object>) opMatrixList[0];
            Map<String,Object> caseInfo = (Map<String,Object>) firstOpMatrix.get('CaseInfo');
            if (caseInfo != null) {
                motivo = (String) caseInfo.get('AQP_Motivo_Riassegnazione__c');
                if (motivo != null && motivo.contains('%')) {
                    motivo = motivo.replace('%','&#37;');
                }
            }
        }
        return motivo;
    }

    List<String> splitToList(String arguments) {
        System.debug('splitToList - arguments: ' + arguments);
        //        List<String> result = new List<String>();
        //        String toSplit = (String) arguments[0]; //"Mr John Doe"
        //        String splitter = (String) arguments[1];
        List<String> splitList = arguments.split('#');
        return splitList;
    }

    String listToString(List<Object> ListaErrori) {
        String result = '';
        System.debug('listToString:' + ListaErrori);
        for (Object riga : ListaErrori) {
            if (riga != null) {
                String strRiga = (String) riga;
                result = result + '<li>' + strRiga + '</li>';
            }
        }

        if (result != '')
            result = '<ul>' + result + '</ul>';
        return result;
    }

    Map<String, String> sceltaMultipla(List<Object> arguments) {
        System.debug('Sceltamultipla');
        Map<String, String> result = new Map<String, String>();

        String scelta = (String) arguments[0];
        String listaValori = (String) arguments[1];
        String listaFasi = (String) arguments[2];
        String listaOperazioni = (String) arguments[3];

        String splitter = '#';

        List<String> splitListaValori = listaValori.split(splitter);
        List<String> splitListaFasi = listaFasi.split(splitter);
        List<String> splitListaOperazioni = listaOperazioni.split(splitter);
        //        System.debug('splitListaValori' + splitListaValori);
        //        System.debug('splitListaFasi' + splitListaFasi);
        //        System.debug('splitListaOperazioni' + splitListaOperazioni);

        for (Integer i = 0; i < splitListaValori.size(); i++) {
            if (splitListaValori[i] == scelta) {
                result.put('valore', scelta);
                result.put('fase', splitListaFasi[i]);
                result.put('operazione', splitListaOperazioni[i]);
                break;
            }
        }

        return result;
    }

    public String sceltaFase(String scelta, String listaValori, String listaFasi, String listaOperazioni) {
        System.debug('sceltaFase');
        Map<String, String> result = new Map<String, String>();

        String splitter = '#';

        List<String> splitListaValori = listaValori.split(splitter);
        List<String> splitListaFasi = listaFasi.split(splitter);

        System.debug('splitListaValori: ' + splitListaValori.size());
        System.debug('splitListaFasi: ' + splitListaFasi.size());
        if (splitListaValori.size() != splitListaFasi.size()) {
            return 'Errore#Numero di valori diversi tra Scelta e Fase';
        }
        for (Integer i = 0; i < splitListaValori.size(); i++) {
            if (splitListaValori[i] == scelta) {
                System.debug('sceltaFase: ' + splitListaFasi[i]);
                return splitListaFasi[i];
            }
        }

        return splitListaFasi[0];
    }

    public String sceltaOperazione(String scelta, String listaValori, String listaFasi, String listaOperazioni) {
        System.debug('sceltaOperazione');
        Map<String, String> result = new Map<String, String>();

        String splitter = '#';

        List<String> splitListaValori = listaValori.split(splitter);
        List<String> splitListaOperazioni = listaOperazioni.split(splitter);

        System.debug('splitListaValori: ' + splitListaValori.size());
        System.debug('splitListaOperazioni: ' + splitListaOperazioni.size());
        if (splitListaValori.size() != splitListaOperazioni.size()) {
            return 'Errore#Numero di valori diversi tra Scelta e Operazioni';
        }

        for (Integer i = 0; i < splitListaValori.size(); i++) {
            if (splitListaValori[i] == scelta) {
                System.debug('sceltaOperazione: ' + splitListaOperazioni[i]);
                return splitListaOperazioni[i];
            }
        }

        return splitListaOperazioni[0];
    }

}