public with sharing class AQP_PC_ChangePasswordController {
    @AuraEnabled
    public static void changePassword(
        String newPassword,
        String confirmPassword,
        String expId,
        String oldPassword
    ) {
        try {
            if (String.isBlank(expId) || String.isBlank(oldPassword)) {
                AuraHandledException e = new AuraHandledException('Link di reset non valido o scaduto.');
                e.setMessage('Link di reset non valido o scaduto.');
                throw e;
            }
            if (String.isBlank(newPassword) || String.isBlank(confirmPassword)) {
                AuraHandledException e = new AuraHandledException('Inserire e confermare la nuova password.');
                e.setMessage('Inserire e confermare la nuova password.');
                throw e;
            }
            if (newPassword != confirmPassword) {
                AuraHandledException e = new AuraHandledException('Le password non coincidono.');
                e.setMessage('Le password non coincidono.');
                throw e;
            }

            PageReference result = Site.changePassword(
                newPassword,
                confirmPassword,
                oldPassword   //token "c" dall'URL
            );

            if (result == null) {
                AuraHandledException e = new AuraHandledException('Errore durante il cambio password. Il link potrebbe essere scaduto.');
                e.setMessage('Errore durante il cambio password. Il link potrebbe essere scaduto.');
                throw e;
            }

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException(
                String.isBlank(e.getMessage())
                    ? 'Errore durante il cambio password.'
                    : e.getMessage()
            );
        }
    }
}