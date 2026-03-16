/**
 * @description Class for IFM
 *              Test Class: AQP_ConnectorIFM_Test
 * @author      Raffaele Granato
 * @since       2023-08-01
 */
public with sharing class AQP_ConnectorIFM {
    public static WrapperObjectIFM getObjectByTelephone(String numTel) {
        try {
            List<List<SObject>> result = [FIND :numTel IN PHONE FIELDS RETURNING Account(Id), Contact(Id), Lead(Id)];
            List<SObject> allResult = new List<SObject>();
            Iterator<List<SObject>> iter = result.iterator();
            while (iter.hasNext()) {
                allResult.addAll((List<SObject>) iter.next());
            }
            if (allResult.isEmpty()) {
                return null;
            }
            return buildWrapper(numTel, allResult);
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ConnectorIFM', 'getObjectByTelephone', JSON.serialize(numTel), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            return null;
        }
    }

    public static WrapperObjectIFM buildWrapper(String numTel, List<SObject> allResult) {
        WrapperObjectIFM wrp = new WrapperObjectIFM();
        wrp.numeroTel = numTel;
        wrp.occorrenzeMultiple = allResult.size() > 1;
        wrp.occorrenze = buildOccorrenze(allResult);
        return wrp;
    }

    public static List<WrapperOccorrenze> buildOccorrenze(List<SObject> allResult) {
        List<WrapperOccorrenze> allOccorrenze = new List<WrapperOccorrenze>();
        for (SObject obj : allResult) {
            WrapperOccorrenze wrpOcc = new WrapperOccorrenze();
            wrpOcc.Id = obj.Id;
            wrpOcc.oggetto = obj.getSObjectType().getDescribe().label;
            allOccorrenze.add(wrpOcc);
        }
        return allOccorrenze;
    }

    public class WrapperObjectIFM {
        public String numeroTel { get; set; }
        public Boolean occorrenzeMultiple { get; set; }
        public List<WrapperOccorrenze> occorrenze { get; set; }
    }

    public class WrapperOccorrenze {
        public String Id { get; set; }
        public String oggetto { get; set; }
    }
}