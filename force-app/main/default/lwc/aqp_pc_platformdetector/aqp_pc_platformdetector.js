const isSalesforceApp = () => {
    const ua = navigator.userAgent || "";
    return /SalesforceMobileSDK/i.test(ua) || /HybridRemote/i.test(ua) || /Salesforce1/i.test(ua) || (/Cordova/i.test(ua) && /Salesforce/i.test(ua));
};

export const getCaseOrigin = () => isSalesforceApp() ? "APP" : "WEB";