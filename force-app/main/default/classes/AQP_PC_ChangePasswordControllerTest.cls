@IsTest
private class AQP_PC_ChangePasswordControllerTest {
    @IsTest
    static void changePassword_throwsWhenTokenMissing() {
        try {
            AQP_PC_ChangePasswordController.changePassword('Password!1', 'Password!1', '', '');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Link di reset non valido'));
        }
    }

    @IsTest
    static void changePassword_throwsWhenMismatch() {
        try {
            AQP_PC_ChangePasswordController.changePassword('Password!1', 'Password!2', 'fakeExpId', 'fakeToken');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Le password non coincidono'));
        }
    }

    @IsTest
    static void changePassword_throwsWhenPasswordsMissing() {
        try {
            AQP_PC_ChangePasswordController.changePassword('', '', 'fakeExpId', 'fakeToken');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Inserire e confermare la nuova password'));
        }
    }

    @IsTest
    static void changePassword_throwsWhenSiteReturnsNull() {
        try {
            AQP_PC_ChangePasswordController.changePassword('Password!1', 'Password!1', 'fakeExpId', 'fakeToken');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Errore durante il cambio password'));
        }
    }
}