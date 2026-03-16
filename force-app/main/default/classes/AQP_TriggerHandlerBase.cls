/**
 * @description Avoid logic in triggers (Best Practices)
 * @author      Raffaele Granato
 * @since       2023-07-14
 */
public abstract class AQP_TriggerHandlerBase {
    @TestVisible
    private static Boolean forTestCoverage = false;

    public void handleTrigger() {
        if (forTestCoverage || (Trigger.isBefore && Trigger.isInsert)) {
            handleBeforeInsert();
        }
        if (forTestCoverage || (Trigger.isAfter && Trigger.isInsert)) {
            handleAfterInsert();
        }
        if (forTestCoverage || (Trigger.isBefore && Trigger.isUpdate)) {
            handleBeforeUpdate();
        }
        if (forTestCoverage || (Trigger.isAfter && Trigger.isUpdate)) {
            handleAfterUpdate();
        }
        if (forTestCoverage || (Trigger.isBefore && Trigger.isDelete)) {
            handleBeforeDelete();
        }
        if (forTestCoverage || (Trigger.isAfter && Trigger.isDelete)) {
            handleAfterDelete();
        }
        if (forTestCoverage || (Trigger.isAfter && Trigger.isUndelete)) {
            handleAfterUndelete();
        }
    }

    protected virtual void handleBeforeInsert() {
        System.debug('Default Implementation Of BeforeInsert.');
        return;
    }

    protected virtual void handleAfterInsert() {
        System.debug('Default Implementation Of AfterInsert.');
        return;
    }

    protected virtual void handleBeforeUpdate() {
        System.debug('Default Implementation Of BeforeUpdate.');
        return;
    }

    protected virtual void handleAfterUpdate() {
        System.debug('Default Implementation Of AfterUpdate.');
        return;
    }

    protected virtual void handleBeforeDelete() {
        System.debug('Default Implementation Of BeforeDelete.');
        return;
    }

    protected virtual void handleAfterDelete() {
        System.debug('Default Implementation Of AfterDelete.');
        return;
    }

    protected virtual void handleAfterUndelete() {
        System.debug('Default Implementation Of AfterUndelete.');
        return;
    }
}