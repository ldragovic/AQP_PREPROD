import { LightningElement } from "lwc";
import isGuest from "@salesforce/user/isGuest";
import { withBasePath } from "c/aQP_urlUtils";

export default class AQP_PC_PagoPaBridge extends LightningElement {
    connectedCallback() {
        const currentUrl = new URL(window.location.href);
        const queryString = currentUrl.searchParams.toString();
        const esitoPath = withBasePath("/esitoPayment");
        const targetPath = queryString ? `${esitoPath}?${queryString}` : esitoPath;

        if (isGuest) {
            const loginPath = withBasePath("/login");
            const startUrlParam = encodeURIComponent(targetPath);
            window.location.replace(`${loginPath}?startURL=${startUrlParam}`);
            return;
        }

        window.location.replace(targetPath);
    }
}