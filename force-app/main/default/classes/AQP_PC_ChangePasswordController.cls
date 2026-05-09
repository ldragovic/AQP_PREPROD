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
                throw new AuraHandledException('Link di reset non valido o scaduto.');
            }
            if (String.isBlank(newPassword) || String.isBlank(confirmPassword)) {
                throw new AuraHandledException('Inserire e confermare la nuova password.');
            }
            if (newPassword != confirmPassword) {
                throw new AuraHandledException('Le password non coincidono.');
            }

            PageReference result = Site.changePassword(
                newPassword,
                confirmPassword,
                oldPassword   //token "c" dall'URL
            );

            if (result == null) {
                throw new AuraHandledException('Errore durante il cambio password. Il link potrebbe essere scaduto.');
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