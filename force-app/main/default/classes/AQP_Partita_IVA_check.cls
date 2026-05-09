public without sharing class AQP_Partita_IVA_check {
    
    //PARTITA IVA CHECK CONTANTS
    public static final String CONSTANT_KO = 'KO';
    public static final String CONSTANT_OK = 'OK';
    public static final String PIVA_NOT_VALID = 'Partita IVA o Codice Fiscale Numerico non valido';
    
    //lista delle regex partita Iva
    private static final String pIvaAtRegex = '(AT|at)?(U|u)[0-9]{8}';                            //Austria
    private static final String pIvaBeRegex = '(BE|be)?0[0-9]{9}';                              //Belgio
    private static final String pIvaBgRegex = '(BG|bg)?[0-9]{9,10}';                            //Bulgaria
    private static final String pIvaCyRegex = '(CY|cy)?[0-9]{8}[A-Z|a-z]';                           //Cyprus
    private static final String pIvaCzRegex = '(CZ|cz)?[0-9]{8,10}';                            //Czech Republic
    private static final String pIvaDeRegex = '(DE|de)?[0-9]{9}';                              //Germany
    private static final String pIvaDkRegex = '(DK|dk)?[0-9]{8}';                              //Denmark
    private static final String pIvaEeRegex = '(EE|ee)?[0-9]{9}';                              //Estonia
    private static final String pIvaElRegex = '(EL|GR|el|gr)?[0-9]{9}';                            //Greece
    private static final String pIvaEsRegex = '(ES|es)?[0-9|A-Z|a-z][0-9]{7}[0-9|A-Z|a-z]';                  //Spain
    private static final String pIvaFiRegex = '(FI|fi)?[0-9]{8}';                              //Finland
    private static final String pIvaFrRegex = '(FR|fr)?[0-9|A-Z|a-z]{2}[0-9]{9}';                      //France
    private static final String pIvaGbRegex = '(GB|gb)?([0-9]{9}([0-9]{3})?|[A-Z|a-z]{2}[0-9]{3})';              //United Kingdom
    private static final String pIvaHuRegex = '(HU|hu)?[0-9]{8}';                              //Hungary
    private static final String pIvaIeRegex = '(IE|ie)?([0-9]{1,2}[(A-Z)|(a-z)|(0-9)][0-9]{5}[Aa])|([0-9]{7}(A|a){2})';    //Ireland (regex vecchia'(IE)?[0-9]S[0-9]{5}L')
    private static final String pIvaItRegex = '(IT|it)?[0-9]{11}';                              //Italy 
    private static final String pIvaLtRegex = '(LT|lt)?([0-9]{9}|[0-9]{12})';                        //Lithuania
    private static final String pIvaLuRegex = '(LU|lu)?[0-9]{8}';                              //Luxembourg
    private static final String pIvaLvRegex = '(LV|lv)?[0-9]{11}';                              //Latvia
    private static final String pIvaMtRegex = '(MT|mt)?[0-9]{8}';                              //Malta
    private static final String pIvaNlRegex = '(NL|nl)?[0-9]{9}[B|b][0-9]{2}';                        //Netherlands
    private static final String pIvaPlRegex = '(PL|pl)?[0-9]{10}';                              //Poland
    private static final String pIvaPtRegex = '(PT|pt)?[0-9]{9}';                              //Portugal
    private static final String pIvaRoRegex = '(RO|ro)?[0-9]{2,10}';                            //Romania
    private static final String pIvaSeRegex = '(SE|se)?[0-9]{12}';                              //Sweden
    private static final String pIvaSiRegex = '(SI|si)?[0-9]{8}';                              //Slovenia
    private static final String pIvaSkRegex = '(SK|sk)?[0-9]{10}';                              //Slovakia
   

    //START 19/11/2025 AM - BugFix U56
    @TestVisible
    private static String chechPIVA(String vatNumber){
        return chechPIVA(vatNumber, false);
    }
    //END 19/11/2025 AM - BugFix U56


  @AuraEnabled
  //START 19/11/2025 AM - BugFix U56
  /*public static string chechPIVA ( string vatNumber) {*/
  public static String chechPIVA(String vatNumber, Boolean checkOnlyFormat) {
      checkOnlyFormat = checkOnlyFormat == null ? false : true;
      //END 19/11/2025 AM - BugFix U56
      System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - vatNumber : ' + vatNumber);
  String result = '';
    try {
      /* check digiti (c) is : 
      Sia X la somma delle prime cinque cifre in posizione dispari
      Sia Y la somma dei doppi delle cinque cifre in posizione pari, sottraendo 9 se il doppio della cifra è superiore a 9
      Sia T=(X+Y) mod 10 l'unità corrispondente alla somma dei numeri sopra calcolati
      Allora la cifra di controllo C = (10-T) mod 10
      */


          //START 19/11/2025 AM - BugFix U56
          if(!checkOnlyFormat){
              List<Account> acc = [SELECT Id FROM Account WHERE AQP_Partita_IVA__c = :vatNumber];
            if(acc.size()>0){
                return 'Esiste già un\'Account con la seguente partita IVA. Procedere con la ricerca per P.IVA.';
            }
          }
          //END 19/11/2025 AM - BugFix U56
      
          Integer primacifra = Integer.valueOf(vatNumber.substring(0, 1));
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - primacifra : ' + primacifra);
          Integer secondacrifa = Integer.valueOf(vatNumber.substring(1, 2)) * 2 > 9 ? Integer.valueOf(vatNumber.substring(1, 2)) * 2 - 9 : Integer.valueOf(vatNumber.substring(1, 2)) * 2;
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - secondacrifa : ' + secondacrifa);
          Integer terzacifra = Integer.valueOf(vatNumber.substring(2, 3));
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - terzacifra : ' + terzacifra);
          Integer quartacifra = Integer.valueOf(vatNumber.substring(3, 4)) * 2 > 9 ? Integer.valueOf(vatNumber.substring(3, 4)) * 2 - 9 : Integer.valueOf(vatNumber.substring(3, 4)) * 2;
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - quartacifra : ' + quartacifra);
          Integer quintacifra = Integer.valueOf(vatNumber.substring(4, 5));
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - quintacifra : ' + quintacifra);
          Integer sestacifra = Integer.valueOf(vatNumber.substring(5, 6)) * 2 > 9 ? Integer.valueOf(vatNumber.substring(5, 6)) * 2 - 9 : Integer.valueOf(vatNumber.substring(5, 6)) * 2;
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - sestacifra : ' + sestacifra);
          Integer settimacifra = Integer.valueOf(vatNumber.substring(6, 7));
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - settimacifra : ' + settimacifra);
          Integer ottavacifra = Integer.valueOf(vatNumber.substring(7, 8)) * 2 > 9 ? Integer.valueOf(vatNumber.substring(7, 8)) * 2 - 9 : Integer.valueOf(vatNumber.substring(7, 8)) * 2;
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - ottavacifra : ' + ottavacifra);
          Integer nonacifra = Integer.valueOf(vatNumber.substring(8, 9));
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - nonacifra : ' + nonacifra);
          Integer decimacifra = Integer.valueOf(vatNumber.substring(9, 10)) * 2 > 9 ? Integer.valueOf(vatNumber.substring(9, 10)) * 2 - 9 : Integer.valueOf(vatNumber.substring(9, 10)) * 2;
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - decimacifra : ' + decimacifra);
          Integer checkdigit = Integer.valueOf(vatNumber.substring(10, 11));
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - checkdigit : ' + checkdigit);

          Integer x = primacifra + terzacifra + quintacifra + settimacifra + nonacifra;
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - x : ' + x);
          Integer y = secondacrifa + quartacifra + sestacifra + ottavacifra + decimacifra;
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - y : ' + y);
          Integer t = Math.mod(x + y, 10);
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - t : ' + t);
          Integer c = Math.mod(10 - t, 10);
          System.debug(LoggingLevel.DEBUG, 'PartitaIVA_Helper - chechPIVA - c : ' + c);
          if (String.valueOf(checkdigit).equals(String.valueOf(c)))
        return CONSTANT_OK;
      else
        return PIVA_NOT_VALID;
      
    }
    catch(Exception e){
          System.debug(LoggingLevel.ERROR, 'Unandled exeption in PartitaIVA_Helper :' + e.getMessage());
      return e.getMessage();
    }
  
  }
    
    @AuraEnabled
    public static Boolean checkPIvaManager(String nazione, String pIva){
        try{
            if(String.isBlank(nazione))
            {
                return false;
            }
            
            pIva = pIva.replaceAll( '\\s+', '');
            if(nazione.equalsIgnoreCase('ita') || nazione.equalsIgnoreCase('italiana'))
                return checkPIvaItalia(pIva);
            else
                return checkPIvaEU(nazione, pIva);
        }catch(Exception e){
            System.debug(e.getStackTraceString());
        }
        return false;
    }
    
    public static Boolean checkPIvaItalia(String pIva){
        system.debug('Piva: '+pIva);
        system.debug('sintaxCheck(pIva, pIvaItRegex): '+sintaxCheck(pIva, pIvaItRegex));
        //se il controllo sintattico con regEx è ok passa alla validazione con la formula di Luhn
        if(sintaxCheck(pIva, pIvaItRegex)){  
            system.debug('Controllo sintattico OK!!!!!');
            //controllo con la Formula di Luhn 
            String pIvaSub = pIva.remove('IT');
            system.debug('Substring: '+pIvaSub);
            return luhnCheck(pIvaSub);
        }
        else{
            system.debug('Controllo sintattico KO =(');
            return false;
        }
          
    }
    
    
    public static Boolean checkPIvaEU(String nazione, String pIva){
        
        if(nazione.equalsIgnoreCase('aut') || nazione.equalsIgnoreCase('austriaca')){
            return sintaxCheck(pIva, pIvaAtRegex);
        }
        else if(nazione.equalsIgnoreCase('bel') || nazione.equalsIgnoreCase('belga')){
            return sintaxCheck(pIva, pIvaBeRegex);
        }
        
        else if(nazione.equalsIgnoreCase('bgr') || nazione.equalsIgnoreCase('bulgara')){
            return sintaxCheck(pIva, pIvaBgRegex);
        }
        
        else if(nazione.equalsIgnoreCase('cyp') || nazione.equalsIgnoreCase('cipriota')){
            return sintaxCheck(pIva, pIvaCyRegex);
        }
       
        else if(nazione.equalsIgnoreCase('cze') || nazione.equalsIgnoreCase('ceca')){
            return sintaxCheck(pIva, pIvaCzRegex);
        }
       
        else if(nazione.equalsIgnoreCase('deu') || nazione.equalsIgnoreCase('tedesca')){
            return sintaxCheck(pIva, pIvaDeRegex);
        }
        
        else if(nazione.equalsIgnoreCase('dnk') || nazione.equalsIgnoreCase('danese')){//
            return sintaxCheck(pIva, pIvaDkRegex);
        }
        
        else if(nazione.equalsIgnoreCase('est') || nazione.equalsIgnoreCase('estone')){
            return sintaxCheck(pIva, pIvaEeRegex);
        }
        
        else if(nazione.equalsIgnoreCase('grc') || nazione.equalsIgnoreCase('greca')){
            return sintaxCheck(pIva, pIvaElRegex);
        }
     
        else if(nazione.equalsIgnoreCase('esp') || nazione.equalsIgnoreCase('spagnola')){
            return sintaxCheck(pIva, pIvaEsRegex);
        }
      
        else if(nazione.equalsIgnoreCase('fin') || nazione.equalsIgnoreCase('finlandese')){
            return sintaxCheck(pIva, pIvaFiRegex);
        }
   
        else if(nazione.equalsIgnoreCase('fra') || nazione.equalsIgnoreCase('francese')){
            return sintaxCheck(pIva, pIvaFrRegex);
        }
      
        else if(nazione.equalsIgnoreCase('gbr') || nazione.equalsIgnoreCase('inglese')){
            return sintaxCheck(pIva, pIvaGbRegex);
        }
        
        else if(nazione.equalsIgnoreCase('hun') || nazione.equalsIgnoreCase('ungherese')){
            return sintaxCheck(pIva, pIvaHuRegex);
        }
        
        else if(nazione.equalsIgnoreCase('irl') || nazione.equalsIgnoreCase('irlandese')){
            return sintaxCheck(pIva, pIvaIeRegex);
        }
        
        else if(nazione.equalsIgnoreCase('ltu') || nazione.equalsIgnoreCase('lituana')){
            return sintaxCheck(pIva, pIvaLtRegex);
        }
    
        else if(nazione.equalsIgnoreCase('lux') || nazione.equalsIgnoreCase('lussemburghese')){
            return sintaxCheck(pIva, pIvaLuRegex);
        }
      
        else if(nazione.equalsIgnoreCase('lva') || nazione.equalsIgnoreCase('lettone')){
            return sintaxCheck(pIva, pIvaLvRegex);
        }
      
        else if(nazione.equalsIgnoreCase('mlt') || nazione.equalsIgnoreCase('maltese')){
            return sintaxCheck(pIva, pIvaMtRegex);
        }
   
        else if(nazione.equalsIgnoreCase('nld') || nazione.equalsIgnoreCase('olandese')){
            return sintaxCheck(pIva, pIvaNlRegex);
        }
        
        else if(nazione.equalsIgnoreCase('pol') || nazione.equalsIgnoreCase('polacca')){
            return sintaxCheck(pIva, pIvaPlRegex);
        }
        
        else if(nazione.equalsIgnoreCase('prt') || nazione.equalsIgnoreCase('portoghese')){
            return sintaxCheck(pIva, pIvaPtRegex);
        }
        
         else if(nazione.equalsIgnoreCase('rou') || nazione.equalsIgnoreCase('rumena')){
            return sintaxCheck(pIva, pIvaRoRegex);
        }
        
        else if(nazione.equalsIgnoreCase('swe') || nazione.equalsIgnoreCase('svedese')){
            return sintaxCheck(pIva, pIvaSeRegex);
        }
        
        else if(nazione.equalsIgnoreCase('svn') || nazione.equalsIgnoreCase('slovena')){
            return sintaxCheck(pIva, pIvaSiRegex);
        }
        
        else if(nazione.equalsIgnoreCase('svk') || nazione.equalsIgnoreCase('slovacca')){
            return sintaxCheck(pIva, pIvaSkRegex);
        }
   
        return true;
    }
    
    
  /*funzione di supporto per il check sintattico della partita IVA*/ 
    public static Boolean sintaxCheck(String pIva, String regEx){
        Pattern MyPattern = Pattern.compile(regEx);
        Matcher MyMatcher = MyPattern.matcher(pIva);
        return MyMatcher.matches();
        
    }
    
    public static Boolean luhnCheck(String card) {
        system.debug('card: '+card);
        system.debug('size: '+card.length());
    if (card == null)
      return false;
        system.debug('substring: '+Integer.valueof(card.substring(0,1)));
    
    return calculateCheckDigit(card); 
  }
  
  public static Boolean calculateCheckDigit(String card) {
        Integer x = 0;
        Integer y = 0;
        Integer c = Integer.valueof(card.substring(card.length()-1,card.length())); 
        Integer t=0;
        List <Integer> ivaInt = new List <Integer>();//inizializzo i dati per l'algoritmo
        for(Integer i=0; i<card.length()-1; i++){
            ivaInt.add(Integer.valueof(card.substring(i,i+1)));
            system.debug('---: '+Integer.valueof(card.substring(i,i+1)));
        }
        system.debug('ivaInt.size(): '+ivaInt.size());
        system.debug('C: '+c);
        //calcolo della X e Y
        for(Integer i=0; i<ivaInt.size(); i++){
            
            system.debug('ivaInt[i]: '+ivaInt[i]);
            if(math.mod(i,2) == 0)
                x+=ivaInt[i];
            else{
                if(ivaInt[i]*2 > 9)
                    y += ivaInt[i]*2 - 9;
                else
                    y += ivaInt[i]*2;
            }
            
        }
        system.debug('X: '+x);
        system.debug('Y: '+y);
        
        //calcolo della T=(X+Y+C) se T mod 10=0 PIva OK!!!
        t = x + y + c;
        if(math.mod(t,10)==0){
            return true;
        }
                     
        return false;
  }


}