/**
 * Created by A.Musto on 28/06/2023.
 */

public with sharing class AQP_LogQueueable implements Queueable, Database.AllowsCallouts{

    public String nomeClasseCstr;
    public String nomeMetodoCstr;
    public String variabiliIngressoCstr;
    public String causaErroreCstr;
    public String lineaErroreCstr;
    public String recordTypeDevNameCstr;


    public AQP_LogQueueable(String nomeClasse,String nomeMetodo,String variabiliIngresso, String causaErrore,String lineaErrore, String recordTypeDevName) {
        nomeClasseCstr = nomeClasse;
        nomeMetodoCstr = nomeMetodo;
        variabiliIngressoCstr =variabiliIngresso;
        causaErroreCstr = causaErrore;
        lineaErroreCstr = lineaErrore;
        recordTypeDevNameCstr = recordTypeDevName;
    }

    public void execute(QueueableContext context) {
        AQP_ErrorLogUtility.createErrorLog(nomeClasseCstr, nomeMetodoCstr, variabiliIngressoCstr, causaErroreCstr, lineaErroreCstr, recordTypeDevNameCstr);
    }

}