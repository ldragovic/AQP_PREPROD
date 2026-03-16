@isTest
public class AQP_ServiceSkillTriggerHandlerTest {
    @testSetup
    static void setupTestData() {
        UserRole capoRole = [SELECT Id FROM UserRole WHERE DeveloperName = 'Team_Leader_Direzione_Commerciale'];
        UserRole operatoreRole = [SELECT Id FROM UserRole WHERE DeveloperName = 'Operatore_Direzione_Commerciale'];
        Profile p = [SELECT Id FROM Profile WHERE Name = 'AQP Operatore' LIMIT 1];
        // Crea un nuovo utente
        User testUser = new User(
            Username = 'capo@example.com',
            Email = 'testuser@example.com',
            Alias = 'tuser',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            FirstName = 'capo',
            LastName = 'capo',
            IsActive = true,
            UserRoleId = capoRole.Id
        );
        insert testUser;
        User testUser2 = new User(
            Username = 'operatore@example.com',
            Email = 'testuser2@example.com',
            Alias = 'tuser2',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            FirstName = 'operatore',
            LastName = 'operatore',
            IsActive = true,
            UserRoleId = operatoreRole.Id
        );
        insert testUser2;
    }
    @isTest
    static void testBefore() {
        User user = [SELECT Id, UserRoleId FROM User WHERE Username = :'capo@example.com'];
        User user2 = [SELECT Id, UserRoleId FROM User WHERE Username = :'operatore@example.com'];
        System.debug('userRole ' + user.UserRoleId);
        System.debug('userRole2 ' + user2.UserRoleId);
        System.runAs(user) {
            ServiceResource serviceResource = new ServiceResource(Name = 'Operatore', RelatedRecordId = user2.Id, IsActive = true, ResourceType = 'A');
            insert serviceResource;
            Skill sk = [SELECT Id FROM Skill LIMIT 1];
            ServiceResourceSkill skill = new ServiceResourceSkill(ServiceResourceId = serviceResource.Id, EffectiveStartDate = System.today(), SkillId = sk.Id);

            Test.startTest();
            try {
                insert skill;
                skill.EffectiveStartDate = System.today().addDays(1);
                update skill;
                delete skill;
            } catch (DmlException e) {
                System.assert(e.getMessage().contains('Non è possibile eliminare/inserire/aggiornare la skill'), 'Expected delete error message not found');
            }
            Test.stopTest();
        }
    }
}